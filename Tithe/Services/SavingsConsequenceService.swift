import Foundation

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
        guard let url = URL(string: PlaidConfiguration.backendBaseURL + "/initiateTransfer") else {
            transferState = .failed(error: "Invalid transfer URL")
            return false
        }

        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            let body: [String: Any] = [
                "userId": userId,
                "amount": amount,
                "sessionId": sessionId,
                "authorizationText": authorizationText
            ]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                transferState = .failed(error: "Transfer server error")
                return false
            }

            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            let success = json?["success"] as? Bool ?? false

            if success {
                transferState = .completed(amount: amount)
            } else {
                let errorMessage = json?["error"] as? String ?? "Transfer failed"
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
