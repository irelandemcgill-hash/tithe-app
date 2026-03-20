import Foundation

/// Configuration for Plaid API endpoints and environment.
/// Update these URLs once Firebase Cloud Functions are deployed.
enum PlaidConfiguration {

    // MARK: - Environment

    static var isSandbox: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    // MARK: - Backend Endpoints
    // These point to Firebase Cloud Functions. Update once deployed.

    private static let baseURL = "https://us-central1-tithe-app.cloudfunctions.net"

    static var linkTokenURL: URL {
        URL(string: "\(baseURL)/createLinkToken")!
    }

    static var tokenExchangeURL: URL {
        URL(string: "\(baseURL)/exchangePublicToken")!
    }

    // MARK: - OAuth Redirect

    /// Must match the redirect URI registered in the Plaid Dashboard
    static let redirectURI = "tithe://plaid-oauth"
}
