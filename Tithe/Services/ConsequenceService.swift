import Foundation

// MARK: - ConsequenceServiceProtocol

/// Abstraction for triggering consequences — allows SessionService to depend on this
/// interface without coupling to the concrete ConsequenceService.
protocol ConsequenceServiceProtocol {
    func trigger(method: TitheMethod?, titheAmount: Double, fitnessGoal: CompoundFitnessGoal?, sessionScheduledEnd: Date, userId: String) async
}

// MARK: - NoOpConsequenceService

/// No-op implementation of ConsequenceServiceProtocol for backward-compatible injection.
/// Used as the default in SessionService.init() so existing tests don't need to provide a real service.
final class NoOpConsequenceService: ConsequenceServiceProtocol {
    func trigger(method: TitheMethod?, titheAmount: Double, fitnessGoal: CompoundFitnessGoal?, sessionScheduledEnd: Date, userId: String) async {
        // No-op — does nothing. Used when no consequence service is injected.
    }
}

// MARK: - ConsequencePhase

/// Tracks the current state of a consequence execution.
enum ConsequencePhase: Equatable {
    case idle
    case executing
    case awaitingDonation
    case confirmingSavings
    case confirmed(ConsequenceOutcome)
}

// MARK: - ConsequenceService

/// Orchestrates consequence dispatch based on the user's TitheMethod.
///
/// Routes:
///   .future   → savings handler (bank transfer via SavingsConsequenceService)
///   .cause    → charity handler (Every.org donation via DonationService)
///   .wellbeing → fitness handler (workout goal via HealthKitService)
///   nil       → records consequence as .owed, no dispatch
///
/// Supports two usage modes:
///   1. Closure-injected (legacy/test): pass onTriggerSavings/onTriggerCharity/onTriggerFitness closures
///   2. Service-injected (production): pass savingsService and donationService via init
///
/// Duplicate trigger guard prevents double-recording for the same session.
@MainActor
final class ConsequenceService: ObservableObject, ConsequenceServiceProtocol {

    // MARK: - Published State

    @Published private(set) var lastOutcome: ConsequenceOutcome?
    @Published private(set) var consequencePhase: ConsequencePhase = .idle

    // MARK: - Dependencies

    private let consequenceStore: ConsequenceStore
    private let linkedAccountStore: LinkedAccountStore
    private let savingsService: SavingsConsequenceService?
    private let donationService: DonationService?
    private let onTriggerSavings: (Double) async -> Void
    private let onTriggerCharity: (Double) async -> Void
    private let onTriggerFitness: (CompoundFitnessGoal?, Date) async -> Void

    // MARK: - Donation Timeout

    /// Maximum time the consequence may sit in `.awaitingDonation` before being
    /// auto-recorded as `.owed`. Five minutes matches the typical attention window
    /// for completing a donation in Every.org's hosted flow; longer suggests Safari
    /// was force-quit, the deep link failed, or the user abandoned without exiting.
    static let donationTimeoutInterval: TimeInterval = 300

    /// Background task that fires after `donationTimeoutInterval` if `.awaitingDonation`
    /// has not resolved. Cancelled on success, exit, or `resetForNewSession`.
    private var donationTimeoutTask: Task<Void, Never>?

    // MARK: - Duplicate Guard

    /// Stores the session UUID for which a consequence has already been triggered.
    /// Persisted across app restarts via App Group.
    private var hasTriggeredForSession: UUID? {
        get {
            guard let uuidString = AppGroup.defaults.string(forKey: AppGroup.Keys.consequenceTriggeredSessionId) else { return nil }
            return UUID(uuidString: uuidString)
        }
        set {
            if let uuid = newValue {
                AppGroup.defaults.set(uuid.uuidString, forKey: AppGroup.Keys.consequenceTriggeredSessionId)
            } else {
                AppGroup.defaults.removeObject(forKey: AppGroup.Keys.consequenceTriggeredSessionId)
            }
        }
    }

    // MARK: - Initializer (closure-injected — for tests and legacy code)

    init(
        consequenceStore: ConsequenceStore = ConsequenceStore(),
        linkedAccountStore: LinkedAccountStore = LinkedAccountStore(),
        savingsService: SavingsConsequenceService? = nil,
        donationService: DonationService? = nil,
        onTriggerSavings: @escaping (Double) async -> Void = { _ in },
        onTriggerCharity: @escaping (Double) async -> Void = { _ in },
        onTriggerFitness: @escaping (CompoundFitnessGoal?, Date) async -> Void = { _, _ in }
    ) {
        self.consequenceStore = consequenceStore
        self.linkedAccountStore = linkedAccountStore
        self.savingsService = savingsService
        self.donationService = donationService
        self.onTriggerSavings = onTriggerSavings
        self.onTriggerCharity = onTriggerCharity
        self.onTriggerFitness = onTriggerFitness
    }

    // MARK: - Trigger

    /// Dispatches the consequence based on the user's TitheMethod and records the outcome.
    /// Duplicate trigger guard prevents double-recording for the same session.
    ///
    /// - Parameters:
    ///   - method: The TitheMethod selected during onboarding. Nil is handled defensively.
    ///   - titheAmount: The dollar amount configured for savings/charity paths.
    ///   - fitnessGoal: The compound fitness target for the wellbeing path (ignored for other methods).
    ///   - sessionScheduledEnd: The wall-clock end time of the session (used by fitness path).
    func trigger(method: TitheMethod?, titheAmount: Double, fitnessGoal: CompoundFitnessGoal?, sessionScheduledEnd: Date, userId: String) async {
        // Dedup guard — prevent duplicate consequence for same early exit
        guard hasTriggeredForSession == nil else { return }
        hasTriggeredForSession = UUID()

        // Founder-approved 2026-07-07 (PROPOSAL-consequence-telemetry.md):
        // observation only, post-dedup so exactly once per early exit,
        // pre-dispatch so it can never alter rail behavior.
        ConsequenceTelemetry.recordFired(method: method)

        guard let method = method else {
            // Nil method — record as owed and return without crashing
            let record = ConsequenceRecord(
                id: UUID(),
                triggeredAt: Date(),
                method: .future,  // fallback — no method selected
                amountOrGoal: titheAmount,
                goalType: nil,
                outcome: .owed
            )
            consequenceStore.append(record)
            lastOutcome = .owed
            consequencePhase = .confirmed(.owed)
            return
        }

        switch method {
        case .future:
            await triggerSavings(amount: titheAmount, userId: userId)

        case .cause:
            await triggerCharity(amount: titheAmount)

        case .wellbeing:
            consequencePhase = .executing
            await onTriggerFitness(fitnessGoal, sessionScheduledEnd)
            // Record the primary metric as the headline goal and capture the
            // optional secondary so the ledger reflects the full compound target.
            let record = ConsequenceRecord(
                id: UUID(),
                triggeredAt: Date(),
                method: .wellbeing,
                amountOrGoal: fitnessGoal?.primary.target ?? 0,
                goalType: fitnessGoal?.primary.type,
                secondaryGoalType: fitnessGoal?.secondary?.type,
                secondaryAmountOrGoal: fitnessGoal?.secondary?.target,
                outcome: .pending
            )
            consequenceStore.append(record)
            lastOutcome = .pending
        }
    }

    // MARK: - Savings Path

    /// Triggers the savings transfer flow.
    ///
    /// When `savingsService` is injected (production mode):
    ///   - If no bank account is linked, records .owed without attempting transfer.
    ///   - If a linked account exists, initiates transfer via SavingsConsequenceService.
    ///
    /// When no `savingsService` is present (closure/test mode):
    ///   - Calls the injected `onTriggerSavings` closure directly (bypasses bank account guard).
    ///   - This preserves backward compatibility with existing closure-injected tests.
    func triggerSavings(amount: Double, userId: String) async {
        consequencePhase = .executing

        // Closure path: no savingsService injected — use legacy closure (no bank account guard)
        guard let savingsService = savingsService else {
            await onTriggerSavings(amount)
            let record = ConsequenceRecord(
                id: UUID(),
                triggeredAt: Date(),
                method: .future,
                amountOrGoal: amount,
                goalType: nil,
                outcome: .pending
            )
            consequenceStore.append(record)
            lastOutcome = .pending
            consequencePhase = .confirmed(.pending)
            return
        }

        // Service path: check for linked bank account first
        guard linkedAccountStore.load() != nil else {
            TitheLog.savings.warning("No linked bank account — recording savings consequence as .owed")
            let record = ConsequenceRecord(
                id: UUID(),
                triggeredAt: Date(),
                method: .future,
                amountOrGoal: amount,
                goalType: nil,
                outcome: .owed
            )
            consequenceStore.append(record)
            lastOutcome = .owed
            consequencePhase = .confirmed(.owed)
            return
        }

        consequencePhase = .confirmingSavings

        // Use the session dedup UUID as sessionId; fall back to a fresh UUID if not set
        let sessionId = AppGroup.defaults.string(forKey: AppGroup.Keys.consequenceTriggeredSessionId) ?? UUID().uuidString

        // Compliance: never debit on a generic/absent authorization. If the POA text
        // the user accepted is missing, record the obligation as .owed (it stands and
        // can be settled later once authorization is re-established) rather than
        // debiting on boilerplate text, which would be a non-compliant ACH authorization.
        guard let authorizationText = UserDefaults.standard.string(forKey: "tithe.poa.authorizationText"),
              !authorizationText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            TitheLog.savings.warning("Missing debit authorization — recording savings consequence as .owed")
            let record = ConsequenceRecord(
                id: UUID(),
                triggeredAt: Date(),
                method: .future,
                amountOrGoal: amount,
                goalType: nil,
                outcome: .owed
            )
            consequenceStore.append(record)
            lastOutcome = .owed
            consequencePhase = .confirmed(.owed)
            return
        }

        let transferResult = await savingsService.initiateTransfer(
            userId: userId,
            amount: amount,
            sessionId: sessionId,
            authorizationText: authorizationText
        )

        // ACH transfers do not actually complete at initiation — Dwolla holds them
        // in "pending" for hours or days before settling. The user-facing record
        // reflects this: `.pending` outcome with a "pending" transferStatus until
        // `checkPendingTransfers()` reconciles the terminal state on a future
        // app foreground. A `false` success means the request itself failed; that
        // is recorded as `.owed` with no transferId to poll.
        // A "pending" record with no transferId is UNRECONCILABLE: checkPendingTransfers
        // filters on `transferId != nil`, so nothing ever polls it — it is not
        // outstanding, not settleable, never surfaced as an error, and sits pending
        // forever. Only claim pending when there is something to poll; otherwise the
        // honest state is `.owed`, which stays visible in the ledger and can be
        // settled. (audit P1)
        let hasPollableTransfer = transferResult.success && transferResult.transferId != nil
        let outcome: ConsequenceOutcome = hasPollableTransfer ? .pending : .owed
        if transferResult.success && transferResult.transferId == nil {
            TitheLog.savings.error("transfer reported success with no transferId — recording .owed rather than an unpollable pending")
        }
        let record = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .future,
            amountOrGoal: amount,
            goalType: nil,
            outcome: outcome,
            transferId: transferResult.transferId,
            transferStatus: hasPollableTransfer ? "pending" : "failed",
            // task #1: persist the attempted sessionId so a later settle of a
            // response-loss `.owed` record (success at Dwolla, reply lost →
            // transferId nil here) replays the SAME idempotency key instead of
            // double-debiting under a fresh "settle-" key.
            transferSessionId: sessionId
        )
        consequenceStore.append(record)
        lastOutcome = outcome
        consequencePhase = .confirmed(outcome)
    }

    // MARK: - Transfer Reconciliation

    /// Polls Dwolla for the current status of every persisted record stuck in
    /// "pending" with a non-nil `transferId`, then updates the record in place
    /// via `ConsequenceStore.update`:
    ///   - "processed" → `.completed`
    ///   - "failed" or "cancelled" → `.owed`
    ///   - anything else → leave alone, retry next foreground
    ///
    /// Called from the `TitheApp` scenePhase `.active` handler. Idempotent —
    /// repeated calls with no terminal-state change are harmless. Network
    /// failures (status nil) leave records untouched so the next foreground retries.
    func checkPendingTransfers() async {
        guard let savingsService else { return }
        let records = consequenceStore.loadAll()
        let pending = records.filter { record in
            record.transferStatus == "pending" && record.transferId != nil
        }
        for record in pending {
            guard let transferId = record.transferId else { continue }
            guard let status = await savingsService.checkTransferStatus(transferId: transferId) else { continue }
            switch status {
            case "processed":
                consequenceStore.update(id: record.id) {
                    $0.updatingTransferStatus("processed", outcome: .completed)
                }
            case "failed", "cancelled":
                // If the record was previously settled (settledAt != nil), this is
                // a settlement attempt whose Dwolla transfer failed on the rail.
                // Revert to outstanding so the obligation re-surfaces — settlement
                // is integrity-bound: if the money didn't actually move, the price
                // isn't real and the user owes again.
                consequenceStore.update(id: record.id) { fresh in
                    // Compute from the FRESH record, not the loop's pre-await
                    // snapshot — settledAt could have changed while the status
                    // check was in flight (2026-07 audit hardening).
                    fresh.updatingTransferStatus(status, outcome: .owed, clearSettled: fresh.settledAt != nil)
                }
            default:
                // "pending" or unknown — leave as-is, retry next foreground
                break
            }
        }
    }

    // MARK: - Charity Path

    /// Triggers the charity donation flow.
    /// Sets phase to .awaitingDonation. Outcome is recorded when handleDonationCallback is called,
    /// or auto-recorded as .owed if the 5-minute timeout expires (e.g. Safari force-quit).
    func triggerCharity(amount: Double) async {
        // A fresh consequence is never a settlement. Any `settlingRecordId` still
        // present belongs to an abandoned fulfil attempt, and leaving it set would
        // route THIS donation's callback into the settlement branch — closing an
        // old record and never writing the new one (audit P0-2 companion).
        clearSettlingPersistence()
        consequencePhase = .awaitingDonation

        // Nil-charity guard (build 23, founder-approved 2026-08-03 — the charity
        // P0). Before this, a .cause member with no charity selected fell through
        // to the legacy closure path below and was recorded as a silent `.pending`
        // — not `.owed`, so invisible to every settle surface: no Safari, no
        // confirmation, no ledger debt. The member slid through the money gate and
        // nothing happened, invisibly, forever. Now the obligation is recorded
        // VISIBLY as `.owed` — it appears in the ledger and the unsettled standing
        // line, and settles through the normal Settlement flow once a cause is
        // chosen (Settings → Your Tithe → Cause). The picker (Screen9C) makes this
        // guard unreachable for members who onboard on build 23+; it protects
        // members who onboarded on earlier builds with no way to pick.
        if let donationService = donationService, donationService.selectedCharity == nil {
            let record = ConsequenceRecord(
                id: UUID(),
                triggeredAt: Date(),
                method: .cause,
                amountOrGoal: amount,
                goalType: nil,
                outcome: .owed
            )
            consequenceStore.append(record)
            lastOutcome = .owed
            consequencePhase = .confirmed(.owed)
            return
        }

        if let donationService = donationService,
           let charity = donationService.selectedCharity {
            // Delegate to DonationService for live/mock flow
            await donationService.startDonation(charity: charity, amount: amount)

            // In mock mode, donation completes immediately — record the outcome
            if case .completed(let result) = donationService.donationState {
                let record = ConsequenceRecord(
                    id: UUID(),
                    triggeredAt: Date(),
                    method: .cause,
                    amountOrGoal: result.amount,
                    goalType: nil,
                    outcome: .completed
                )
                consequenceStore.append(record)
                lastOutcome = .completed
                consequencePhase = .confirmed(.completed)
            } else if donationService.donationState == .failed {
                let record = ConsequenceRecord(
                    id: UUID(),
                    triggeredAt: Date(),
                    method: .cause,
                    amountOrGoal: amount,
                    goalType: nil,
                    outcome: .owed
                )
                consequenceStore.append(record)
                lastOutcome = .owed
                consequencePhase = .confirmed(.owed)
            } else {
                // Live mode — phase stays .awaitingDonation until the deep link arrives.
                // Persist start time + amount so app-kill mid-flow can recover on relaunch,
                // and schedule an in-process timeout for force-quit-of-Safari recovery.
                AppGroup.defaults.set(Date().timeIntervalSince1970, forKey: AppGroup.Keys.awaitingDonationSince)
                AppGroup.defaults.set(amount, forKey: AppGroup.Keys.awaitingDonationAmount)
                startDonationTimeout(amount: amount)
            }
        } else {
            // Closure path (used in legacy/test injection)
            await onTriggerCharity(amount)
            let record = ConsequenceRecord(
                id: UUID(),
                triggeredAt: Date(),
                method: .cause,
                amountOrGoal: amount,
                goalType: nil,
                outcome: .pending
            )
            consequenceStore.append(record)
            lastOutcome = .pending
        }
    }

    /// Schedules the in-process donation timeout. Cancels any prior task first.
    /// On expiry, records `.owed` only if phase is still `.awaitingDonation` —
    /// a successful or exit callback will have already cancelled the task and
    /// transitioned the phase, making expiry a no-op.
    private func startDonationTimeout(amount: Double) {
        donationTimeoutTask?.cancel()
        donationTimeoutTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(Self.donationTimeoutInterval))
            guard let self else { return }
            guard !Task.isCancelled else { return }
            guard case .awaitingDonation = self.consequencePhase else { return }
            self.recordDonationOwed(amount: amount)
        }
    }

    /// Writes a `.owed` record for an unresolved donation, clears persistence,
    /// and transitions the phase. Shared by the in-process timeout, the
    /// foreground stale-state check, and the cold-launch recovery path.
    ///
    /// Settlement branch: if `settlingRecordId` is set, this awaitingDonation
    /// state belongs to a charity settlement attempt, not a fresh consequence.
    /// The user abandoned the settle flow — clear the settling persistence
    /// and leave the original record outstanding. Do NOT write a new owed
    /// record (that would double-count the obligation in the ledger).
    private func recordDonationOwed(amount: Double) {
        if AppGroup.defaults.string(forKey: AppGroup.Keys.settlingRecordId) != nil {
            clearSettlingPersistence()
            clearAwaitingDonationPersistence()
            donationService?.reset()
            return
        }

        let record = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .cause,
            amountOrGoal: amount,
            goalType: nil,
            outcome: .owed
        )
        consequenceStore.append(record)
        lastOutcome = .owed
        consequencePhase = .confirmed(.owed)
        clearAwaitingDonationPersistence()
        ConsequenceTelemetry.recordOutcome(settled: false, method: .cause)
        donationService?.reset()
    }

    private func clearAwaitingDonationPersistence() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.awaitingDonationSince)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.awaitingDonationAmount)
    }

    /// Removes the settling-state discriminator key. Called when a settle
    /// attempt resolves (completed / exited / timed out). Mirror of the
    /// helper in `SettlementService` — they share the App Group state.
    private func clearSettlingPersistence() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.settlingRecordId)
    }

    // MARK: - Foreground Recovery

    /// Called from the scenePhase `.active` handler. Three recovery paths:
    ///
    /// 1. **Active fresh-consequence phase**: phase is `.awaitingDonation` and
    ///    elapsed time exceeds the timeout. iOS suspended our in-process Task
    ///    while backgrounded; record `.owed` now.
    /// 2. **Settlement in progress**: `settlingRecordId` is set. Do NOT touch
    ///    persistence while elapsed is under the timeout — the user may still
    ///    return to Every.org and complete the donation. Only on timeout do
    ///    we clear settling state; the original record stays outstanding.
    /// 3. **Cold-launch with stale fresh-consequence flag**: no active phase,
    ///    no settlement state. Existing eager-clear behavior: a fresh deep link
    ///    that arrives after this clear no-ops (phase guard in handleDonationComplete).
    func recoverFromStaleAwaitingDonation() {
        let since = AppGroup.defaults.double(forKey: AppGroup.Keys.awaitingDonationSince)
        let amount = AppGroup.defaults.double(forKey: AppGroup.Keys.awaitingDonationAmount)
        guard since > 0 else { return }
        let elapsed = Date().timeIntervalSince1970 - since
        let isSettlement = AppGroup.defaults.string(forKey: AppGroup.Keys.settlingRecordId) != nil

        if case .awaitingDonation = consequencePhase {
            // Path 1: active fresh-consequence — only on timeout.
            guard elapsed >= Self.donationTimeoutInterval else { return }
            donationTimeoutTask?.cancel()
            recordDonationOwed(amount: amount)
            return
        }

        if isSettlement {
            // Path 2: settlement in progress. Leave persistence intact while
            // the deep link might still arrive. On timeout, clear settling
            // state but DON'T mark the record settled — the obligation stays
            // outstanding because no money moved.
            guard elapsed >= Self.donationTimeoutInterval else { return }
            clearSettlingPersistence()
            clearAwaitingDonationPersistence()
            donationService?.reset()
            return
        }

        // Path 3: cold-launch recovery for a stale fresh consequence. Always
        // reconcile — even if the donation actually completed, we never
        // received the callback and the user's record-of-truth should reflect
        // "owed" rather than a silent loss.
        clearAwaitingDonationPersistence()
        guard elapsed >= Self.donationTimeoutInterval else {
            // Less than 5 minutes elapsed and no phase / no settlement — the
            // user likely reopened the app quickly. Clear and stay silent;
            // a late deep link no-ops via the phase guard.
            return
        }
        recordDonationOwed(amount: amount)
    }

    // MARK: - Donation Callbacks

    /// Called when the Every.org deep link returns tithe://donation-complete.
    ///
    /// Routes by `settlingRecordId` presence:
    ///   - **Settlement branch**: a previously outstanding charity owed record
    ///     is marked settled. The settledAt timestamp closes the obligation.
    ///     This branch bypasses the `.awaitingDonation` phase guard because
    ///     the user initiated this from the ledger, not from a fresh
    ///     consequence — there may be no active consequence phase at all.
    ///   - **Fresh-consequence branch**: original behavior — write a new
    ///     `.completed` record. Phase guard prevents double-write when the
    ///     timeout or a prior callback already resolved.
    func handleDonationComplete() {
        if let settlingId = AppGroup.defaults.string(forKey: AppGroup.Keys.settlingRecordId),
           let recordId = UUID(uuidString: settlingId) {
            donationTimeoutTask?.cancel()
            consequenceStore.update(id: recordId) { record in
                // No new transferId/transferStatus — charity has no Dwolla
                // rail to reconcile against. settledAt is the sole closure.
                record.markingSettled(at: Date())
            }
            clearSettlingPersistence()
            clearAwaitingDonationPersistence()
            ConsequenceTelemetry.recordOutcome(settled: true, method: .cause)
            donationService?.handleDonationComplete()
            return
        }

        // Neither a settlement nor a live fresh consequence: a late or duplicate
        // callback. Nothing to record, but DonationService still owns its own
        // state machine and must be allowed to resolve — this is the behaviour
        // the deep-link router used to provide by calling it directly, and it
        // moved here when the router became unconditional (audit P0-2).
        guard case .awaitingDonation = consequencePhase else {
            donationService?.handleDonationComplete()
            return
        }
        donationTimeoutTask?.cancel()
        // The amount is what Tithe ASKED for, not necessarily what the member gave:
        // Every.org's amount field is a user-editable prefill and the success
        // redirect carries no verified figure. This is a known limitation of the
        // hosted-donation model, recorded here so "Given to date" is read as
        // "obligations we asked for and the member completed" — not as a verified
        // total. Falling back to the persisted awaiting-donation amount rather than
        // 0 keeps a nil donationService from writing a $0.00 completed record. (audit P1)
        let persistedAmount = AppGroup.defaults.double(forKey: AppGroup.Keys.awaitingDonationAmount)
        let amount = donationService?.pendingAmount ?? (persistedAmount > 0 ? persistedAmount : 0)
        if amount <= 0 {
            TitheLog.general.error("handleDonationComplete: no amount available — recording a $0 completed record would overstate nothing but understate the obligation")
        }
        let record = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .cause,
            amountOrGoal: amount,
            goalType: nil,
            outcome: .completed
        )
        consequenceStore.append(record)
        lastOutcome = .completed
        consequencePhase = .confirmed(.completed)
        clearAwaitingDonationPersistence()
        ConsequenceTelemetry.recordOutcome(settled: true, method: .cause)
        donationService?.handleDonationComplete()
    }

    /// Called when the user exits Every.org without donating (tithe://donation-exit).
    ///
    /// Settlement branch: the user abandoned the fulfill flow. Clear the
    /// settling persistence and leave the original record outstanding —
    /// the obligation isn't fulfilled and stays visible in the ledger.
    ///
    /// Fresh-consequence branch: original behavior — record `.owed`.
    func handleDonationExit() {
        if AppGroup.defaults.string(forKey: AppGroup.Keys.settlingRecordId) != nil {
            donationTimeoutTask?.cancel()
            clearSettlingPersistence()
            clearAwaitingDonationPersistence()
            donationService?.handleDonationExit()
            return
        }

        // Same rationale as handleDonationComplete's guard — see there.
        guard case .awaitingDonation = consequencePhase else {
            donationService?.handleDonationExit()
            return
        }
        donationTimeoutTask?.cancel()
        let amount = donationService?.pendingAmount ?? 0
        let record = ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: .cause,
            amountOrGoal: amount,
            goalType: nil,
            outcome: .owed
        )
        consequenceStore.append(record)
        lastOutcome = .owed
        consequencePhase = .confirmed(.owed)
        clearAwaitingDonationPersistence()
        ConsequenceTelemetry.recordOutcome(settled: false, method: .cause)
        donationService?.handleDonationExit()
    }

    // MARK: - Session Reset

    /// Resets consequence state for a new session. Call after the confirmation card dismisses.
    func resetForNewSession() {
        donationTimeoutTask?.cancel()
        donationTimeoutTask = nil
        lastOutcome = nil
        consequencePhase = .idle
        hasTriggeredForSession = nil
        clearAwaitingDonationPersistence()
        // A settle attempt the member walked away from must not outlive the
        // session that follows it. `settlingRecordId` routes every donation
        // callback to a SPECIFIC old record, so a stale one silently closes the
        // wrong obligation and drops the new one (audit P0-2 companion). The key
        // is only meaningful while a settle is in flight; ending a session ends
        // that window.
        clearSettlingPersistence()
    }
}
