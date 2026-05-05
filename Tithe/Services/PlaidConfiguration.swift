import Foundation

/// Configuration for Plaid environment and OAuth redirect.
///
/// All Plaid Cloud Functions are called via `Functions.functions().httpsCallable()`
/// which resolves endpoints automatically — no hardcoded URLs needed.
enum PlaidConfiguration {

    // MARK: - Environment

    static var isSandbox: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    // MARK: - OAuth Redirect

    /// Must match the redirect URI registered in the Plaid Dashboard.
    /// Uses a Universal Link (HTTPS) — Plaid requires this for OAuth flows.
    static let redirectURI = "https://app.takeyourtithe.com/oauth"
}
