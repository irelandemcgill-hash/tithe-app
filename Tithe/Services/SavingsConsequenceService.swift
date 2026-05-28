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
        do {
            // Use Dwolla me-to-me transfer (checking → savings)
            let callable = Functions.functions().httpsCallable("initiateDwollaTransfer")
            let result = try await callable.call([
                "amount": amount,
                "sessionId": sessionId,
                "authorizationText": authorizationText
            ])

            guard let data = result.data as? [String: Any] else {
                transferState = .failed(error: "Invalid response")
                return TransferResult(success: false, transferId: nil)
            }

            let success = data["success"] as? Bool ?? false
            let transferId = data["transferId"] as? String

            if success {
                transferState = .completed(amount: amount)
                TitheLog.savings.info("Dwolla transfer initiated: \(transferId ?? "unknown")")
            } else {
                let errorMessage = data["error"] as? String ?? "Transfer failed"
                // Detect missing funding sources — user needs to link accounts
                if errorMessage == "fundingSourcesNotLinked" || errorMessage == "userNotFound" {
                    transferState = .needsRelink
                } else if errorMessage.contains("ITEM_LOGIN_REQUIRED") || errorMessage == "accessTokenNotFound" {
                    transferState = .needsRelink
                } else if errorMessage == "insufficientFunds" {
                    let available = data["available"] as? Double ?? 0
                    transferState = .insufficientFunds(available: available)
                } else {
                    transferState = .failed(error: errorMessage)
                }
            }

            return TransferResult(success: success, transferId: transferId)

        } catch {
            transferState = .failed(error: error.localizedDescription)
            return TransferResult(success: false, transferId: nil)
        }
    }

    // MARK: - Transfer Status

    /// Checks the status of a Dwolla transfer.
    /// Returns the current status string: "pending", "processed", "failed", "cancelled"
    func checkTransferStatus(transferId: String) async -> String? {
        do {
            let callable = Functions.functions().httpsCallable("getDwollaTransferStatus")
            let result = try await callable.call(["transferId": transferId])

            guard let data = result.data as? [String: Any],
                  let success = data["success"] as? Bool, success,
                  let status = data["status"] as? String else {
                return nil
            }

            return status
        } catch {
            TitheLog.savings.error("getDwollaTransferStatus error: \(error.localizedDescription)")
            return nil
        }
    }
}
