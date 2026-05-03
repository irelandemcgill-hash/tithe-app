import Foundation
import SwiftUI
import FirebaseAuth
import LinkKit

/// Manages the Plaid Link bank connection flow.
/// In DEBUG builds, uses a mock that simulates the flow without real credentials.
/// In RELEASE builds, calls the Firebase backend to create link tokens and exchange public tokens.
@MainActor
class BankConnectionService: ObservableObject {

    enum Mode {
        case live
        case mock
    }

    // MARK: - Published State

    @Published var linkState: PlaidLinkState = .idle
    @Published var linkedAccount: LinkedAccount?

    // MARK: - Internal

    let mode: Mode
    private let store = LinkedAccountStore()

    /// For testing: set to true to simulate a failure in mock mode
    var shouldFailMock = false

    /// Active Plaid Link handler — stored so we can call `resumeAfterTermination(from:)` on OAuth redirect.
    /// Set by PlaidLinkView when the handler is created, cleared on success/exit.
    var activeHandler: (any Handler)?

    /// The current link token (when state is .ready)
    var currentLinkToken: String? {
        if case .ready(let token) = linkState { return token }
        return nil
    }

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

        // Load any previously linked account
        self.linkedAccount = store.load()
    }

    // MARK: - Public API

    /// Begin the bank connection flow.
    /// In mock mode: simulates a delay then succeeds (or fails if shouldFailMock is set).
    /// In live mode: fetches a link token from the backend.
    func fetchLinkToken() async {
        linkState = .loading

        switch mode {
        case .mock:
            await mockFetchLinkToken()
        case .live:
            await liveFetchLinkToken()
        }
    }

    /// Called when the user successfully connects a bank account through Plaid Link.
    func handleSuccess(publicToken: String, institutionName: String, accountName: String, accountMask: String, accountType: String) {
        let account = LinkedAccount(
            institutionName: institutionName,
            accountName: accountName,
            accountMask: accountMask,
            accountType: accountType,
            publicToken: publicToken
        )

        store.save(account)
        linkedAccount = account
        linkState = .success(account)
        activeHandler = nil

        // In live mode, exchange the public token on the backend
        if mode == .live {
            Task {
                await exchangePublicToken(publicToken)
            }
        }
    }

    /// Called when the user exits Plaid Link without connecting.
    func handleExit() {
        linkState = .idle
        activeHandler = nil
    }

    /// Called when the app receives the `tithe://plaid-oauth` deep link after OAuth redirect.
    /// Passes the redirect URL back to the active Plaid Link handler to resume the flow.
    func continueFromOAuth(url: URL) {
        guard let handler = activeHandler else {
            print("[Tithe] Plaid OAuth redirect received but no active handler — ignoring")
            return
        }
        handler.resumeAfterTermination(from: url)
    }

    // MARK: - Re-link Flow

    /// Fetches a link token in "update mode" for re-authenticating a stale bank connection.
    /// Called when ITEM_LOGIN_REQUIRED is returned from a transfer or the user taps "Re-authenticate".
    /// On success, sets linkState to .ready with the update-mode link token.
    func fetchRelinkToken() async {
        linkState = .loading

        switch mode {
        case .mock:
            // In mock mode, simulate re-link by going straight to ready
            try? await Task.sleep(for: .seconds(1))
            linkState = .ready("mock-relink-token")
        case .live:
            await liveFetchRelinkToken()
        }
    }

    /// Whether the linked account needs re-authentication (bank connection went stale).
    @Published var needsRelink: Bool = false

    /// Called when a transfer fails with ITEM_LOGIN_REQUIRED — prompts user to re-authenticate.
    func markNeedsRelink() {
        needsRelink = true
    }

    /// Called after successful re-authentication to clear the re-link prompt.
    func clearRelinkNeeded() {
        needsRelink = false
    }

    /// Reset to initial state.
    func reset() {
        linkState = .idle
    }

    /// Disconnect the linked account.
    func disconnect() {
        store.clear()
        linkedAccount = nil
        linkState = .idle
    }

    // MARK: - Mock Implementation

    private func mockFetchLinkToken() async {
        // Simulate network delay
        try? await Task.sleep(for: .seconds(1.5))

        if shouldFailMock {
            linkState = .error(.tokenFetchFailed)
            return
        }

        // In mock mode, skip the link token step and go straight to success
        // (no actual Plaid UI to show)
        let mockAccount = LinkedAccount(
            institutionName: "Chase",
            accountName: "Checking",
            accountMask: "4289",
            accountType: "checking",
            publicToken: "mock-public-token-sandbox"
        )

        store.save(mockAccount)
        linkedAccount = mockAccount
        linkState = .success(mockAccount)
    }

    // MARK: - Live Implementation

    private func liveFetchLinkToken() async {
        do {
            var request = URLRequest(url: PlaidConfiguration.linkTokenURL)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            let userId = Auth.auth().currentUser?.uid ?? "unknown"
            let body: [String: Any] = ["userId": userId]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                linkState = .error(.tokenFetchFailed)
                return
            }

            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            guard let linkToken = json?["linkToken"] as? String else {
                linkState = .error(.tokenFetchFailed)
                return
            }

            linkState = .ready(linkToken)

        } catch {
            linkState = .error(.tokenFetchFailed)
        }
    }

    private func liveFetchRelinkToken() async {
        do {
            var request = URLRequest(url: PlaidConfiguration.relinkTokenURL)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            let userId = Auth.auth().currentUser?.uid ?? "unknown"
            let body: [String: Any] = ["userId": userId]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                linkState = .error(.tokenFetchFailed)
                return
            }

            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            guard let linkToken = json?["linkToken"] as? String else {
                linkState = .error(.tokenFetchFailed)
                return
            }

            linkState = .ready(linkToken)

        } catch {
            linkState = .error(.tokenFetchFailed)
        }
    }

    private func exchangePublicToken(_ publicToken: String) async {
        do {
            var request = URLRequest(url: PlaidConfiguration.tokenExchangeURL)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            let userId = Auth.auth().currentUser?.uid ?? "unknown"
            let body: [String: Any] = [
                "publicToken": publicToken,
                "userId": userId
            ]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let (_, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                // Exchange failed, but account is already saved locally.
                // Log error but don't disrupt the user experience.
                print("[Tithe] Warning: Public token exchange failed")
                return
            }

            print("[Tithe] Public token exchanged successfully")

        } catch {
            print("[Tithe] Warning: Public token exchange error: \(error.localizedDescription)")
        }
    }
}
