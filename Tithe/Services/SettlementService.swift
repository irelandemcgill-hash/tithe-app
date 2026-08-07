import Foundation

// MARK: - SettlementService
//
// Routes outstanding owed obligations through their fulfillment rail and
// updates the persisted ConsequenceRecord on success. Layer 2 of the
// Settlement feature.
//
// Locked product decisions reflected here:
//   - Only-fulfill, no self-forgiveness: there is no "dismiss" path. The
//     only way to clear an outstanding obligation is to actually move money.
//   - No confirmation modal: the caller invokes `settle` directly on user
//     intent. The service does not gate behind a second-confirmation step.
//     The brand-risk ruling lives in the UI, not here.
//   - Integrity-bound settlement: a record is marked `settledAt = <now>` on
//     transfer initiation success. If the underlying transfer later fails on
//     the rail, `ConsequenceService.checkPendingTransfers()` reverts
//     `settledAt` to nil so the obligation re-surfaces.
//
// Charity settlement (deep-link round trip): `settleCharity(record:)` persists
// the record id in App Group, writes the awaitingDonation timestamps that the
// foreground/cold-launch recovery paths read, and opens Every.org. The deep
// link comes back to `ConsequenceService.handleDonationComplete`, which now
// branches on the persisted `settlingRecordId` to mark the original record
// settled instead of writing a fresh `.completed` record. Exit / timeout /
// recovery branches all clear the settling persistence without marking the
// record settled — the obligation stays outstanding until money actually moves.

@MainActor
final class SettlementService: ObservableObject {

    // MARK: - SettleResult

    /// Outcome of a `settle(record:userId:)` call. Drives the UI's post-tap
    /// surface (success / relink prompt / insufficient-funds message / generic
    /// failure). `notEligible` covers structural rejects (fitness records,
    /// already-settled records) and should never reach the user — it indicates
    /// the caller surfaced a settle affordance on a record that has none.
    ///
    /// `awaitingDonation` is the charity terminal outcome of `settle` — the
    /// donation flow has been opened in Safari and the caller cannot know the
    /// result synchronously. The actual fulfillment happens when the deep
    /// link returns and `ConsequenceService.handleDonationComplete` flips the
    /// record's `settledAt`. UI surfaces observe the store for the change.
    enum SettleResult: Equatable {
        case settled(ConsequenceRecord)
        case awaitingDonation
        case needsRelink
        case insufficientFunds(available: Double)
        case failed(String)
        case notEligible
    }

    // MARK: - SavingsTransferOutcome

    /// Internal bridge type between `SavingsConsequenceService`'s state machine
    /// and `SettleResult`. Exposed for closure-injected tests so they can drive
    /// the savings outcome without instantiating the full service.
    enum SavingsTransferOutcome: Equatable {
        case success(transferId: String?)
        case needsRelink
        case insufficientFunds(available: Double)
        case failed(String)
    }

    // MARK: - Dependencies

    private let consequenceStore: ConsequenceStore
    private let savingsService: SavingsConsequenceService?
    private let donationService: DonationService?
    private let appGroupDefaults: UserDefaults
    private let now: () -> Date
    private let hasLinkedAccount: () -> Bool
    private let authorizationText: () -> String?
    private let onInitiateSavingsTransfer: ((Double, String, String, String) async -> SavingsTransferOutcome)?
    private let onOpenDonationFlow: ((Double) async -> Bool)?

    // MARK: - Init

    /// Production initializer. The default `hasLinkedAccount` reads from
    /// `LinkedAccountStore`, which touches Keychain — fine in production but
    /// not in unit tests, so tests inject closures via the secondary path.
    ///
    /// - Parameters:
    ///   - consequenceStore: store used to persist the `markingSettled` update.
    ///   - savingsService: live SavingsConsequenceService used in production.
    ///   - donationService: live DonationService used in production.
    ///   - appGroupDefaults: defaults suite for cross-process persistence
    ///     (settlingRecordId + awaitingDonation timestamps). Production uses
    ///     the real App Group; tests pass an isolated suite.
    ///   - now: clock injection for deterministic `settledAt` stamping.
    ///   - hasLinkedAccount: pre-flight check that short-circuits to
    ///     `.needsRelink` when no bank account is on file. Default reads from
    ///     `LinkedAccountStore`. Tests pass a closure to avoid Keychain access.
    ///   - authorizationText: pre-flight read of the ACH power-of-attorney text
    ///     the user accepted at link time. A missing/empty value short-circuits
    ///     to `.needsRelink` so we never debit on an absent authorization.
    ///     Default reads `UserDefaults.standard` (where `Screen9B_LinkAccounts`
    ///     writes it). Tests inject a closure to avoid global-state coupling.
    ///   - onInitiateSavingsTransfer: test-only closure that bypasses the live
    ///     SavingsConsequenceService and returns a SavingsTransferOutcome
    ///     directly. Production callers leave this nil.
    ///   - onOpenDonationFlow: test-only closure that bypasses the live
    ///     DonationService donation-flow open. Returns true if the flow
    ///     opened successfully. Production callers leave this nil.
    init(
        consequenceStore: ConsequenceStore = ConsequenceStore(),
        savingsService: SavingsConsequenceService? = nil,
        donationService: DonationService? = nil,
        appGroupDefaults: UserDefaults = AppGroup.defaults,
        now: @escaping () -> Date = Date.init,
        hasLinkedAccount: @escaping () -> Bool = { LinkedAccountStore().load() != nil },
        authorizationText: @escaping () -> String? = {
            UserDefaults.standard.string(forKey: "tithe.poa.authorizationText")
        },
        onInitiateSavingsTransfer: ((Double, String, String, String) async -> SavingsTransferOutcome)? = nil,
        onOpenDonationFlow: ((Double) async -> Bool)? = nil
    ) {
        self.consequenceStore = consequenceStore
        self.savingsService = savingsService
        self.donationService = donationService
        self.appGroupDefaults = appGroupDefaults
        self.now = now
        self.hasLinkedAccount = hasLinkedAccount
        self.authorizationText = authorizationText
        self.onInitiateSavingsTransfer = onInitiateSavingsTransfer
        self.onOpenDonationFlow = onOpenDonationFlow
    }

    // MARK: - Public API

    /// Attempts to settle an outstanding owed obligation by re-running its
    /// underlying rail (savings → Dwolla transfer, charity → donation flow).
    ///
    /// - Parameters:
    ///   - record: the obligation to settle. Must be `isOutstanding` and use
    ///     a money method (`.future` or `.cause`). Anything else returns
    ///     `.notEligible`.
    ///   - userId: required by the savings backend for Dwolla transfer
    ///     dispatch and NACHA audit trail.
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

    // MARK: - Savings Path

    private func settleSavings(record: ConsequenceRecord, userId: String) async -> SettleResult {
        // Pre-flight: a missing source account routes through the link/re-link
        // flow before any Dwolla call. Surfacing `.needsRelink` here keeps the
        // failure local; the caller routes the user into the Plaid Link update
        // mode without burning a network round-trip on a known-bad request.
        guard hasLinkedAccount() else { return .needsRelink }

        // sessionId selection (task #1, founder-approved 2026-07-06):
        //   - transferId == nil AND transferSessionId present → the original
        //     initiate attempt's outcome is UNKNOWN client-side (a lost response
        //     after a successful Dwolla POST looks identical to a failed
        //     request). Reuse the ORIGINAL sessionId so the Dwolla
        //     Idempotency-Key — and the server's duplicate-session
        //     short-circuit — replay the original transfer instead of
        //     double-debiting the member.
        //   - transferId != nil → a real transfer existed and terminally
        //     FAILED on the rail (poll reverted this record to owed).
        //     Reusing its key would replay the dead transfer forever; mint
        //     the fresh "settle-" key so a genuinely new transfer runs.
        //   - Legacy/no-attempt records (transferSessionId nil) → fresh
        //     "settle-" key, exactly the pre-task-#1 behavior.
        let sessionId = (record.transferId == nil ? record.transferSessionId : nil)
            ?? "settle-\(record.id.uuidString)"

        // Re-use the POA text the user accepted during account linking; do
        // NOT re-prompt. The user already authorized debits for focus session
        // consequences — this is the same authorization being honored late,
        // not a fresh consent.
        // Compliance: never debit on a generic/absent authorization. If the POA text
        // the user accepted is missing (e.g. account linked before POA capture, or
        // UserDefaults cleared), route to re-link so authorization is re-established —
        // do NOT fall back to boilerplate, which would be a non-compliant ACH
        // authorization (no specific account/amount, no revocation contact).
        guard let authText = authorizationText(),
              !authText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return .needsRelink
        }

        let outcome: SavingsTransferOutcome
        if let onInitiateSavingsTransfer {
            outcome = await onInitiateSavingsTransfer(record.amountOrGoal, userId, sessionId, authText)
        } else if let savingsService {
            let result = await savingsService.initiateTransfer(
                userId: userId,
                amount: record.amountOrGoal,
                sessionId: sessionId,
                authorizationText: authText
            )
            outcome = mapSavingsServiceOutcome(result: result, state: savingsService.transferState)
        } else {
            // Misconfiguration — no transfer path available. Surface as a
            // hard failure rather than silently succeeding.
            return .failed("Settlement transfer path not configured")
        }

        switch outcome {
        case .success(let transferId) where transferId == nil:
            // Success with no transferId would settle the obligation into a state
            // nothing can ever reconcile: checkPendingTransfers polls only records
            // with a non-nil transferId, so this would be permanently "settled ·
            // pending" with no way to revert if the transfer later failed on the
            // rail. Settling an obligation we cannot verify is strictly worse than
            // leaving it outstanding — the member can retry a settle; they cannot
            // undo a false one. (audit P1)
            TitheLog.session.error("settleSavings: transfer reported success with no transferId — refusing to settle an unverifiable obligation")
            return .failed("We couldn't confirm that transfer. Your tithe is still outstanding.")

        case .success(let transferId):
            // ACH starts in "pending" at Dwolla — mirrors the fresh-tithe
            // pattern in ConsequenceService.triggerSavings. The record is
            // marked settled NOW (the user fulfilled the obligation on their
            // side), and the existing checkPendingTransfers polling will
            // either confirm "processed" (no visible change) or revert to
            // outstanding on a "failed"/"cancelled" terminal status (via the
            // un-settlement reconciliation in checkPendingTransfers).
            // Fresh-transform (2026-07 audit hardening): apply the settle to
            // the record as it exists NOW, not to the pre-await snapshot — a
            // wholesale `{ _ in updated }` replacement would silently overwrite
            // any change a concurrent writer made to this record while the
            // transfer call was in flight. Same business values either way.
            let settledAt = now()
            var persisted: ConsequenceRecord?
            consequenceStore.update(id: record.id) { fresh in
                let updated = fresh.markingSettled(
                    at: settledAt,
                    transferId: transferId,
                    transferStatus: "pending"
                )
                persisted = updated
                return updated
            }
            // update() no-ops if the id vanished (defensive) — return a
            // coherent record either way so the caller's UI can proceed.
            return .settled(persisted ?? record.markingSettled(
                at: settledAt,
                transferId: transferId,
                transferStatus: "pending"
            ))
        case .needsRelink:
            return .needsRelink
        case .insufficientFunds(let available):
            return .insufficientFunds(available: available)
        case .failed(let error):
            return .failed(error)
        }
    }

    // MARK: - Service State Mapping

    /// Translates the `SavingsConsequenceService` (TransferResult, TransferState)
    /// pair into the local `SavingsTransferOutcome`. Mirrors the discrimination
    /// already encoded in the production service: needsRelink and
    /// insufficientFunds are surfaced as distinct UI affordances while generic
    /// failures collapse into `.failed`.
    private func mapSavingsServiceOutcome(
        result: SavingsConsequenceService.TransferResult,
        state: SavingsConsequenceService.TransferState
    ) -> SavingsTransferOutcome {
        if result.success {
            return .success(transferId: result.transferId)
        }
        switch state {
        case .needsRelink:
            return .needsRelink
        case .insufficientFunds(let available):
            return .insufficientFunds(available: available)
        case .failed(let error):
            return .failed(error)
        case .completed, .initiating, .idle:
            // Unreachable in the failure branch in practice — guard so a
            // future state-machine refactor that drops `failed` doesn't
            // silently succeed here.
            return .failed("Transfer failed")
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
