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
// Charity settlement (deep-link round trip) is the second sub-task of Layer 2
// and is intentionally stubbed here — see `settleCharity(record:)`. Calling
// `settle` on a charity owed record currently returns `.failed("…not yet
// implemented")` to make the gap explicit until the deep-link work lands.

@MainActor
final class SettlementService: ObservableObject {

    // MARK: - SettleResult

    /// Outcome of a `settle(record:userId:)` call. Drives the UI's post-tap
    /// surface (success / relink prompt / insufficient-funds message / generic
    /// failure). `notEligible` covers structural rejects (fitness records,
    /// already-settled records) and should never reach the user — it indicates
    /// the caller surfaced a settle affordance on a record that has none.
    enum SettleResult: Equatable {
        case settled(ConsequenceRecord)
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
    private let now: () -> Date
    private let hasLinkedAccount: () -> Bool
    private let onInitiateSavingsTransfer: ((Double, String, String, String) async -> SavingsTransferOutcome)?

    // MARK: - Init

    /// Production initializer. The default `hasLinkedAccount` reads from
    /// `LinkedAccountStore`, which touches Keychain — fine in production but
    /// not in unit tests, so tests inject closures via the secondary path.
    ///
    /// - Parameters:
    ///   - consequenceStore: store used to persist the `markingSettled` update.
    ///   - savingsService: live SavingsConsequenceService used in production.
    ///   - now: clock injection for deterministic `settledAt` stamping.
    ///   - hasLinkedAccount: pre-flight check that short-circuits to
    ///     `.needsRelink` when no bank account is on file. Default reads from
    ///     `LinkedAccountStore`. Tests pass a closure to avoid Keychain access.
    ///   - onInitiateSavingsTransfer: test-only closure that bypasses the live
    ///     SavingsConsequenceService and returns a SavingsTransferOutcome
    ///     directly. Production callers leave this nil.
    init(
        consequenceStore: ConsequenceStore = ConsequenceStore(),
        savingsService: SavingsConsequenceService? = nil,
        now: @escaping () -> Date = Date.init,
        hasLinkedAccount: @escaping () -> Bool = { LinkedAccountStore().load() != nil },
        onInitiateSavingsTransfer: ((Double, String, String, String) async -> SavingsTransferOutcome)? = nil
    ) {
        self.consequenceStore = consequenceStore
        self.savingsService = savingsService
        self.now = now
        self.hasLinkedAccount = hasLinkedAccount
        self.onInitiateSavingsTransfer = onInitiateSavingsTransfer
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
            // Layer 2 second sub-task — deep-link round trip with persisted
            // settling-record-id across app backgrounding. Stubbed until that
            // pass lands so UI exercising this code path fails loudly rather
            // than silently no-op'ing.
            return .failed("Charity settlement not yet implemented")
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

        // Dwolla requires a unique sessionId per transfer for audit/dedup. Use
        // the record id namespaced with "settle-" so the rail can distinguish
        // a settlement attempt from the original triggering session (which
        // may have left no Dwolla record at all, e.g. nil-method path).
        let sessionId = "settle-\(record.id.uuidString)"

        // Re-use the POA text the user accepted during account linking; do
        // NOT re-prompt. The user already authorized debits for focus session
        // consequences — this is the same authorization being honored late,
        // not a fresh consent.
        let authText = UserDefaults.standard.string(forKey: "tithe.poa.authorizationText")
            ?? "I authorize Tithe to transfer funds from my linked account for focus session consequences."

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
        case .success(let transferId):
            // ACH starts in "pending" at Dwolla — mirrors the fresh-tithe
            // pattern in ConsequenceService.triggerSavings. The record is
            // marked settled NOW (the user fulfilled the obligation on their
            // side), and the existing checkPendingTransfers polling will
            // either confirm "processed" (no visible change) or revert to
            // outstanding on a "failed"/"cancelled" terminal status (via the
            // un-settlement reconciliation in checkPendingTransfers).
            let updated = record.markingSettled(
                at: now(),
                transferId: transferId,
                transferStatus: "pending"
            )
            consequenceStore.update(id: record.id) { _ in updated }
            return .settled(updated)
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
}
