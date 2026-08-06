import Foundation
import FirebaseFunctions

/// Manages the savings transfer flow when a user exits a session early with the .future method.
/// In DEBUG builds, uses a mock that simulates the transfer without real Plaid credentials.
/// In RELEASE builds, calls the Firebase backend to initiate an ACH transfer via Plaid.
@MainActor
class SavingsConsequenceService: ObservableObject {

    enum Mode {
        case mock
        case live
    }

    // MARK: - Transfer State

    enum TransferState: Equatable {
        case idle
        case initiating
        case completed(amount: Double)
        case failed(error: String)
        /// Bank connection stale — user needs to re-authenticate via Plaid Link update mode.
        case needsRelink
        /// Source account has insufficient funds for the tithe amount.
        case insufficientFunds(available: Double)
    }

    // MARK: - Transfer Result

    /// Result of an `initiateTransfer` call.
    /// `transferId` is the Dwolla transfer reference used by `checkTransferStatus`
    /// to reconcile pending records on app foreground. Nil for failed transfers
    /// or for mock-mode transfers (which complete synchronously and need no polling).
    struct TransferResult {
        let success: Bool
        let transferId: String?
    }

    // MARK: - Published State

    @Published private(set) var transferState: TransferState = .idle

    // MARK: - Internal

    let mode: Mode

    // MARK: - Init

    init(mode: Mode? = nil) {
        if let mode {
            self.mode = mode
        } else {
            #if DEBUG
            self.mode = .mock
            #else
            self.mode = .live
            #endif
        }
    }

    // MARK: - Public API

    /// Initiates a savings transfer for the given user and amount.
    /// - Parameters:
    ///   - userId: The user's identifier for the backend transfer request.
    ///   - amount: The tithe amount in dollars to transfer.
    ///   - sessionId: The session UUID string for NACHA audit trail.
    ///   - authorizationText: The POA authorization text accepted by the user.
    /// - Returns: `TransferResult` with success flag and Dwolla `transferId` (when available).
    func initiateTransfer(userId: String, amount: Double, sessionId: String, authorizationText: String) async -> TransferResult {
        transferState = .initiating

        switch mode {
        case .mock:
            return await mockTransfer(amount: amount, sessionId: sessionId, authorizationText: authorizationText)
        case .live:
            return await liveTransfer(userId: userId, amount: amount, sessionId: sessionId, authorizationText: authorizationText)
        }
    }

    // MARK: - Mock Implementation

    private func mockTransfer(amount: Double, sessionId: String, authorizationText: String) async -> TransferResult {
        // Simulate 1-second transfer delay
        try? await Task.sleep(for: .seconds(1))
        TitheLog.savings.debug("Mock savings transfer: $\(amount) sessionId=\(sessionId)")
        transferState = .completed(amount: amount)
        // Mock transfers complete synchronously — no transferId needed since there's
        // nothing to poll on the backend.
        return TransferResult(success: true, transferId: nil)
    }

    // MARK: - Live Implementation

    private func liveTransfer(userId: String, amount: Double, sessionId: String, authorizationText: String) async -> TransferResult {
        // NO TRANSFER RAIL EXISTS. Dwolla was retired 2026-08-06 (priced out at a
        // ~$5k/mo enterprise floor on Jul 21; direction ratified as verified
        // self-transfer, Decisions #23-#27) and `initiateDwollaTransfer` is deleted.
        //
        // This must fail rather than call a callable that no longer exists: the
        // consequence pipeline reads a failed transfer as `.owed`, which is the
        // honest outcome — the obligation stands and stays visible in the ledger
        // until a rail can settle it. Silently succeeding, or erroring as
        // "unknown", would both be worse.
        //
        // Unreachable today: savings is gated dark by config/launch.savingsEnabled
        // and Screen6_Redirect hides the Future method while that flag is false.
        TitheLog.savings.error("liveTransfer called with no rail configured — Dwolla retired 2026-08-06, self-transfer not yet built. Recording as owed.")
        transferState = .failed(error: "No transfer rail is configured.")
        return TransferResult(success: false, transferId: nil)
    }

    // MARK: - Transfer Status

    /// Checks the status of a Dwolla transfer.
    /// Returns the current status string: "pending", "processed", "failed", "cancelled"
    func checkTransferStatus(transferId: String) async -> String? {
        // `getDwollaTransferStatus` is deleted with the rest of the Dwolla
        // integration (2026-08-06). Returning nil means "no new information",
        // which ConsequenceService.checkPendingTransfers already treats as
        // leave-as-is and retry later — the correct behaviour when there is no
        // rail to reconcile against.
        TitheLog.savings.error("checkTransferStatus called with no rail configured — Dwolla retired 2026-08-06")
        return nil
    }
}
