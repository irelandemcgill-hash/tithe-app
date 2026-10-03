import Foundation

// MARK: - SettlementService
//
// Routes outstanding owed obligations through their fulfillment rail and
// updates the persisted ConsequenceRecord. Layer 2 of the Settlement feature.
//
// Locked product decisions reflected here:
//   - Ruling H — Tithe never moves money. The savings rail is the WITNESS:
//     the member moves their own money at their own bank; Tithe looks for it
//     and settles only on what it actually saw. The member's tap is a claim,
//     never a settlement. (Slice 4, Task 8. The Dwolla initiate path that
//     used to live here — `onInitiateSavingsTransfer`, `authorizationText`,
//     `savingsService`, `SavingsTransferOutcome` — is deleted.)
//   - Only-fulfill, no self-forgiveness: there is no "dismiss" path.
//   - No confirmation modal: the caller invokes `settle` directly on user
//     intent. The brand-risk ruling lives in the UI, not here.
//   - Integrity-bound settlement: a witnessed match settles the record. A
//     match seen while PENDING can still be contradicted by its posted form,
//     and `runWitnessMaintenance()` re-checks those so the withdrawal
//     re-surfaces the obligation.
//
// Charity settlement (deep-link round trip) is unchanged: `settleCharity`
// persists the record id in App Group, writes the awaitingDonation timestamps
// that the foreground/cold-launch recovery paths read, and opens Every.org.

@MainActor
final class SettlementService: ObservableObject {

    // MARK: - SettleResult

    /// Outcome of a `settle(record:userId:)` call. Drives the UI's post-tap
    /// surface. `notEligible` covers structural rejects (fitness records,
    /// already-settled records) and should never reach the user — it indicates
    /// the caller surfaced a settle affordance on a record that has none.
    ///
    /// `awaitingDonation` is the charity terminal outcome of `settle` — the
    /// donation flow has been opened in Safari and the caller cannot know the
    /// result synchronously.
    enum SettleResult: Equatable {
        case settled(ConsequenceRecord)
        case awaitingDonation
        case needsRelink
        case failed(String)
        case notEligible
        /// The member claimed; the witness saw nothing yet; the window is open
        /// and the gate is lifted. Never "settled".
        case pendingWitness
        /// The witness took a match back: the pending row it settled on never
        /// posted in that form. The record has already been reverted to owed
        /// and unclaimed, so this is neither a settlement nor a rail failure —
        /// it is the integrity-bound revert, named so the UI can say it.
        case withdrawn
        /// Ruling C: settled unverified where the witness could not operate.
        case attested(ConsequenceRecord)
        /// Attestation was requested where the witness CAN operate. Never shown
        /// as a choice; reaching it is a caller bug.
        case attestationRefused
    }

    // MARK: - Dependencies

    private let consequenceStore: ConsequenceStore
    private let donationService: DonationService?
    private let appGroupDefaults: UserDefaults
    private let now: () -> Date
    private let hasLinkedAccount: () -> Bool
    /// Slice 5: the destination-link fact, for surfaces that route to linking.
    var hasLinkedDestination: Bool { hasLinkedAccount() }
    /// Slice 5: the capability of the LAST witness check this service ran —
    /// view state for the render that follows a check, never persisted.
    private(set) var lastWitnessCapability: WitnessCapability?
    private let onWitnessCheck: (ConsequenceRecord, Bool) async throws -> WitnessCheckResponse
    private let onOpenDonationFlow: ((Double) async -> Bool)?

    // MARK: - Init

    /// Production initializer. The default `hasLinkedAccount` reads from
    /// `LinkedAccountStore`, which touches Keychain — fine in production but
    /// not in unit tests, so tests inject closures via the secondary path.
    ///
    /// - Parameters:
    ///   - consequenceStore: store used to persist every obligation transition.
    ///   - donationService: live DonationService used in production.
    ///   - appGroupDefaults: defaults suite for cross-process persistence
    ///     (settlingRecordId + awaitingDonation timestamps). Production uses
    ///     the real App Group; tests pass an isolated suite.
    ///   - now: clock injection for deterministic stamping.
    ///   - hasLinkedAccount: pre-flight check that short-circuits to
    ///     `.needsRelink` when no DESTINATION account is on file (the account
    ///     the witness matches credits into). Default reads
    ///     `LinkedAccountStore().loadDestination()` (M8, founder conversion,
    ///     register section T addendum 45; it read the source account).
    ///     Tests pass a closure to avoid Keychain access.
    ///   - onWitnessCheck: the witness seam. `(record, refresh)`. Default is
    ///     the live `WitnessCheckService` callable; tests inject a closure so
    ///     no network is touched. `refresh == true` is the BILLED manual
    ///     check; maintenance always passes false.
    ///   - onOpenDonationFlow: test-only closure that bypasses the live
    ///     DonationService donation-flow open. Returns true if the flow
    ///     opened successfully. Production callers leave this nil.
    init(
        consequenceStore: ConsequenceStore = ConsequenceStore(),
        donationService: DonationService? = nil,
        appGroupDefaults: UserDefaults = AppGroup.defaults,
        now: @escaping () -> Date = Date.init,
        hasLinkedAccount: @escaping () -> Bool = { LinkedAccountStore().loadDestination() != nil },
        onWitnessCheck: ((ConsequenceRecord, Bool) async throws -> WitnessCheckResponse)? = nil,
        onOpenDonationFlow: ((Double) async -> Bool)? = nil
    ) {
        self.consequenceStore = consequenceStore
        self.donationService = donationService
        self.appGroupDefaults = appGroupDefaults
        self.now = now
        self.hasLinkedAccount = hasLinkedAccount
        // FD-123(c), PROPOSED 2026-09-19 — NOT YET RULED BY THE FOUNDER. The
        // call carries EVERY unsettled money obligation, not just the one in
        // hand: candidates live only inside the callable and the sync cursor
        // advances on every outcome, so a check for one obligation used to
        // drain and discard the credit that settles another, permanently. The
        // store is the only place that list exists (obligations are on-device).
        self.onWitnessCheck = onWitnessCheck ?? { record, refresh in
            try await WitnessCheckService().check(
                obligation: record,
                refresh: refresh,
                others: WitnessCheckService.others(besides: record,
                                                  in: consequenceStore.loadAll(),
                                                  now: now()))
        }
        self.onOpenDonationFlow = onOpenDonationFlow
    }

    // MARK: - Public API

    /// Attempts to fulfill an outstanding owed obligation on its rail
    /// (savings → the witness, charity → the donation round trip).
    ///
    /// - Parameters:
    ///   - record: the obligation to settle. Must be `isOutstanding` and use
    ///     a money method (`.future` or `.cause`). Anything else returns
    ///     `.notEligible`.
    ///   - userId: retained for the charity/audit callers' symmetry; the
    ///     witness identifies the member from the authenticated callable.
    /// - Returns: the resolved `SettleResult`. On `.settled`, the store has
    ///   already been updated; the caller can fetch fresh data from
    ///   `ConsequenceStore.outstandingOwed()` for indicator math.
    func settle(record: ConsequenceRecord, userId: String) async -> SettleResult {
        guard record.isOutstanding else { return .notEligible }

        switch record.method {
        case .future:
            return await settleSavings(record: record, userId: userId)
        case .cause:
            return await settleCharity(record: record)
        case .wellbeing:
            // Fitness consequences never produce a money-owed state and are
            // architecturally outside settlement. Guard for defensiveness.
            return .notEligible
        }
    }

    // MARK: - Savings Path (the witness)

    /// Ruling H: the member moved their own money; Tithe looks. The member's
    /// tap is the claim (lifts the gate for the window) and the billed
    /// manual check (refresh: true) — ONCE. A tap on a record already
    /// `.pendingWitness` re-checks free and does not re-claim.
    private func settleSavings(record: ConsequenceRecord, userId: String) async -> SettleResult {
        guard hasLinkedAccount() else { return .needsRelink }
        let stamp = now()

        // The durable no-re-bill guard. The claim already spent the ONE billed
        // check for this window, and the UI latch that hides the CTA dies with
        // the sheet — so the fact that survives is the record's own state. A
        // second tap on a record already `.pendingWitness` re-checks FREE and
        // leaves the claim's first moment alone: the window runs from the
        // obligation, and a re-tap must not look like a fresh claim.
        //
        // Read the STORE, never the argument. LedgerView's `records` @State
        // reloads only on onAppear/scenePhase, so a swipe-dismissed sheet
        // leaves the row holding the pre-claim snapshot and the next tap hands
        // that stale record straight back here. Deriving the guard from the
        // argument would see `.outstanding` and bill again — the exact
        // re-bill this guard exists to stop.
        let current = consequenceStore.loadAll().first { $0.id == record.id } ?? record
        let alreadyPending = ObligationPolicy.state(of: current, now: stamp) == .pendingWitness

        let claimed: ConsequenceRecord
        if alreadyPending {
            claimed = current
        } else {
            // Fresh-transform: mutate the record as the store holds it NOW. The
            // caller's `record` is a snapshot that may already be stale, and a
            // wholesale `{ _ in claimed }` replacement would silently discard any
            // field a concurrent writer changed since they read it.
            var stamped = ObligationPolicy.claim(current, now: stamp)
            consequenceStore.update(id: current.id) { fresh in
                let updated = ObligationPolicy.claim(fresh, now: stamp)
                stamped = updated
                return updated
            }
            claimed = stamped
        }

        let response: WitnessCheckResponse
        do {
            response = try await checkWitness(claimed, refresh: !alreadyPending)
        } catch {
            return .failed(error.localizedDescription)
        }
        // The billed check happened (throwing paths never reach here);
        // stamp it so no re-render can spend a second one this foreground.
        if !alreadyPending { stampBilledCheck(claimed) }
        lastWitnessCapability = response.capability
        return apply(response, to: claimed, now: stamp)
    }

    /// One place applies a witness answer to a record — used by the manual
    /// check and by maintenance.
    private func apply(_ response: WitnessCheckResponse, to record: ConsequenceRecord, now stamp: Date) -> SettleResult {
        switch response.outcome {
        case .match(let match), .updated(let match):
            // Fresh-transform: `record` was read before the awaited check, so
            // apply the settlement to the record as it exists now.
            var settled: ConsequenceRecord?
            consequenceStore.update(id: record.id) { fresh in
                let updated = ObligationPolicy.apply(match, to: fresh, now: stamp)
                settled = updated
                return updated
            }
            // update() no-ops if the id vanished (defensive) — return a
            // coherent record either way so the caller's UI can proceed.
            return .settled(settled ?? ObligationPolicy.apply(match, to: record, now: stamp))
        case .withdrawn:
            consequenceStore.update(id: record.id) { ObligationPolicy.withdraw($0) }
            return .withdrawn        // the obligation re-surfaces; the caller re-reads state
        case .noMatch:
            return .pendingWitness
        case .notConsented:
            return .needsRelink      // the D1 consent prompt; attestation only via attest(record:capability:)
        case .unknown:
            return .pendingWitness   // never a match; the window keeps running
        }
    }

    // MARK: - C-5: one witness seam (ENG-3 C-2's client half, register §T addendum 60)

    /// The ONE way this service calls the witness. A check drains the bank's changes once for
    /// EVERY obligation it carries, and Plaid reports each change once, so the answer for an
    /// obligation this check was not about is the only time the app hears it. Applied here,
    /// before the caller handles the primary's own answer.
    private func checkWitness(_ record: ConsequenceRecord, refresh: Bool) async throws -> WitnessCheckResponse {
        let response = try await onWitnessCheck(record, refresh)
        applyOtherResults(response, besides: record.id)
        return response
    }

    /// Fresh-transform per record, through `ObligationPolicy.applyOther`; the primary's own
    /// entry is skipped (its head answer is the caller's to apply).
    private func applyOtherResults(_ response: WitnessCheckResponse, besides primaryID: UUID) {
        let stamp = now()
        for (key, outcome) in response.results {
            guard let id = UUID(uuidString: key), id != primaryID,
                  let current = consequenceStore.loadAll().first(where: { $0.id == id }),
                  ObligationPolicy.applyOther(outcome, to: current, now: stamp) != nil else { continue }
            consequenceStore.update(id: id) { fresh in
                ObligationPolicy.applyOther(outcome, to: fresh, now: stamp) ?? fresh
            }
        }
    }

    /// Ruling C. Refused where the witness can operate.
    // MARK: Slice 5 — the billed-check stamp and the live-capability attest

    /// One billed check per record per foreground, as a persisted fact the UI
    /// can read after any re-render. Cleared at the foreground boundary
    /// (`runWitnessMaintenance` runs first on every `.active`).
    static func billedCheckKey(_ id: String) -> String { "tithe.witness.lastBilledCheck.\(id)" }

    func hasRecentBilledCheck(_ record: ConsequenceRecord) -> Bool {
        appGroupDefaults.object(forKey: Self.billedCheckKey(record.id.uuidString)) != nil
    }

    private func stampBilledCheck(_ record: ConsequenceRecord) {
        appGroupDefaults.set(now(), forKey: Self.billedCheckKey(record.id.uuidString))
    }

    private func clearBilledCheckStamps() {
        appGroupDefaults.dictionaryRepresentation().keys
            .filter { $0.hasPrefix("tithe.witness.lastBilledCheck.") }
            .forEach(appGroupDefaults.removeObject(forKey:))
    }

    /// Ruling C, made structural: attestation is decided by the capability of
    /// a check run RIGHT NOW — never one remembered from an earlier render or
    /// foreground. A cached `.notConsented` surviving a relink must be
    /// impossible by construction. The pre-check is free (refresh: false),
    /// and if it finds the transfer, the witness wins over the word.
    func attestWithLiveCapability(record: ConsequenceRecord, userId: String) async -> SettleResult {
        do {
            let response = try await checkWitness(record, refresh: false)
            lastWitnessCapability = response.capability
            if case .match = response.outcome {
                return await settle(record: record, userId: userId)
            }
            return attest(record: record, capability: response.capability)
        } catch {
            return .failed("attest check failed")
        }
    }

    func attest(record: ConsequenceRecord, capability: WitnessCapability) -> SettleResult {
        let stamp = now()
        // The policy owns the refusal — a nil here IS the refusal, never
        // inferred locally.
        guard let snapshotAttested = ObligationPolicy.attest(record, capability: capability, now: stamp) else {
            return .attestationRefused
        }
        // Fresh-transform: same policy call, applied to the stored record. The
        // `??` is unreachable — the policy's refusal depends on `capability`
        // alone, which no concurrent writer can change — but it keeps this
        // total without a force-unwrap.
        var attested: ConsequenceRecord?
        consequenceStore.update(id: record.id) { fresh in
            let updated = ObligationPolicy.attest(fresh, capability: capability, now: stamp) ?? snapshotAttested
            attested = updated
            return updated
        }
        return .attested(attested ?? snapshotAttested)
    }

    /// Foreground maintenance: lapse closed windows, then the FREE auto-check
    /// (refresh: false) for every live claim and every pending-witnessed
    /// settlement (so a posted form can still withdraw).
    func runWitnessMaintenance() async {
        let stamp = now()
        clearBilledCheckStamps()   // the foreground boundary for the one-billed-check rule
        for snapshot in consequenceStore.loadAll() where snapshot.method == .future {
            // C-5: an earlier check in this loop may have changed this record through its
            // answers for the others, so decide from the store as it is now.
            guard let record = consequenceStore.loadAll().first(where: { $0.id == snapshot.id }) else { continue }
            switch ObligationPolicy.state(of: record, now: stamp) {
            case .lapsed:
                consequenceStore.update(id: record.id) { ObligationPolicy.lapse($0, now: stamp) }
            case .pendingWitness:
                if let response = try? await checkWitness(record, refresh: false) {
                    _ = apply(response, to: record, now: stamp)
                }
            case .verified where record.witnessWasPending == true:
                if let response = try? await checkWitness(record, refresh: false) {
                    _ = apply(response, to: record, now: stamp)
                }
            case .notAnObligation, .outstanding, .verified, .attested:
                continue
            }
        }
    }

    // MARK: - Charity Path

    /// Opens the Every.org donation flow to fulfill an outstanding charity
    /// owed obligation. Persists the settling record id in the App Group so
    /// the deep-link return path knows to mark the original record settled
    /// rather than write a fresh `.completed` record.
    ///
    /// Persistence written here is the same shape used by the fresh-consequence
    /// path (`awaitingDonationSince` / `awaitingDonationAmount`) so the existing
    /// foreground-recovery and cold-launch-recovery machinery in
    /// `ConsequenceService` handles abandonment correctly. The added
    /// `settlingRecordId` key is the discriminator the deep-link handlers
    /// branch on.
    ///
    /// Returns `.awaitingDonation` on success — the caller cannot synchronously
    /// know the outcome. UI surfaces observe `ConsequenceStore` for the
    /// resulting `settledAt` flip when the deep link returns.
    private func settleCharity(record: ConsequenceRecord) async -> SettleResult {
        // Persist the settling state first so a process-kill between persistence
        // and donation flow open still leaves a recoverable state on relaunch.
        appGroupDefaults.set(record.id.uuidString, forKey: AppGroup.Keys.settlingRecordId)
        appGroupDefaults.set(now().timeIntervalSince1970, forKey: AppGroup.Keys.awaitingDonationSince)
        appGroupDefaults.set(record.amountOrGoal, forKey: AppGroup.Keys.awaitingDonationAmount)

        // Open the donation flow — closure path for tests, service path for
        // production. In production, startDonation flips donationState to
        // .donating, which drives the SafariView cover in TitheApp (the
        // actual presentation — this call does not itself open a browser).
        // A failed open clears the settling persistence so the user doesn't
        // see a phantom "fulfilling…" state.
        let opened: Bool
        if let onOpenDonationFlow {
            opened = await onOpenDonationFlow(record.amountOrGoal)
        } else if let donationService, let charity = donationService.selectedCharity {
            await donationService.startDonation(charity: charity, amount: record.amountOrGoal)
            opened = true
        } else {
            opened = false
        }

        guard opened else {
            clearSettlingPersistence()
            return .failed("Could not open donation flow")
        }

        return .awaitingDonation
    }

    // MARK: - Persistence Helpers

    /// Removes all settling-state keys. Called on settle completion (success
    /// or exit), on flow-open failure, and by the recovery paths in
    /// `ConsequenceService` when abandonment is detected.
    private func clearSettlingPersistence() {
        appGroupDefaults.removeObject(forKey: AppGroup.Keys.settlingRecordId)
        appGroupDefaults.removeObject(forKey: AppGroup.Keys.awaitingDonationSince)
        appGroupDefaults.removeObject(forKey: AppGroup.Keys.awaitingDonationAmount)
    }
}
