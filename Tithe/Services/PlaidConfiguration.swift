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

    static var linkTokenURL: URL {
        URL(string: "https://createlinktoken-yxm26wpi7a-uc.a.run.app")!
    }

    static var tokenExchangeURL: URL {
        URL(string: "https://exchangepublictoken-yxm26wpi7a-uc.a.run.app")!
    }

    static var relinkTokenURL: URL {
        URL(string: "https://createrelinktoken-yxm26wpi7a-uc.a.run.app")!
    }

    // MARK: - Backend Base URL

    /// Base URL for Firebase Cloud Functions backend.
    static let backendBaseURL = "https://us-central1-tithe-app.cloudfunctions.net"

    // MARK: - OAuth Redirect

    /// Must match the redirect URI registered in the Plaid Dashboard
    static let redirectURI = "tithe://plaid-oauth"
}
