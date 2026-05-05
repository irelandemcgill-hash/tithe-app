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
    /// - Returns: `true` if the transfer succeeded, `false` otherwise.
    func initiateTransfer(userId: String, amount: Double, sessionId: String, authorizationText: String) async -> Bool {
        transferState = .initiating

        switch mode {
        case .mock:
            return await mockTransfer(amount: amount, sessionId: sessionId, authorizationText: authorizationText)
        case .live:
            return await liveTransfer(userId: userId, amount: amount, sessionId: sessionId, authorizationText: authorizationText)
        }
    }

    // MARK: - Mock Implementation

    private func mockTransfer(amount: Double, sessionId: String, authorizationText: String) async -> Bool {
        // Simulate 1-second transfer delay
        try? await Task.sleep(for: .seconds(1))
        print("[Tithe] Mock savings transfer: $\(amount) sessionId=\(sessionId)")
        transferState = .completed(amount: amount)
        return true
    }

    // MARK: - Live Implementation

    private func liveTransfer(userId: String, amount: Double, sessionId: String, authorizationText: String) async -> Bool {
        do {
            let callable = Functions.functions().httpsCallable("initiateTransfer")
            let result = try await callable.call([
                "amount": amount,
                "sessionId": sessionId,
                "authorizationText": authorizationText
            ])

            guard let data = result.data as? [String: Any] else {
                transferState = .failed(error: "Invalid response")
                return false
            }

            let success = data["success"] as? Bool ?? false

            if success {
                transferState = .completed(amount: amount)
            } else {
                let errorMessage = data["error"] as? String ?? "Transfer failed"
                // Detect stale bank connection — user needs to re-authenticate
                if errorMessage == "accessTokenNotFound" || errorMessage.contains("ITEM_LOGIN_REQUIRED") {
                    transferState = .needsRelink
                } else {
                    transferState = .failed(error: errorMessage)
                }
            }

            return success

        } catch {
            transferState = .failed(error: error.localizedDescription)
            return false
        }
    }
}
