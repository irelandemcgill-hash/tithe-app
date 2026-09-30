import Foundation
import AuthenticationServices
import FirebaseAuth

/// An Apple-side step of account deletion failed. Carries which step and the raw error,
/// so `AppleRevocationRegister.response(to:)` can decide what the member sees. Never
/// logged whole; log lines carry the step, domain and code only.
struct AppleRevocationFailure: Error {
    enum Step: String { case reauthorization, incompleteCredential, sameAccountCheck, revoke }
    let step: Step
    let underlying: Error
}

/// Guideline 5.1.1(v): who carries Apple, and what each Apple-step failure means to the
/// member (house pattern: `EmailAuthRegister`, `SignInThreshold`). Pure: no UI, no network,
/// no logging. Pinned by `AppleTokenRevocationTests` in `SettingsPinTests.swift`.
///
/// Plan `.planning/plans/2026-09-30-apple-token-revocation.md`.
enum AppleRevocationRegister {

    /// What the Settings screen does after a failed deletion.
    enum Response: Equatable {
        /// Cancelled at Apple's sheet: the member changed their mind. Nothing is shown.
        case silent
        /// P-57 "Your account was not deleted." with Try again. Network failures and every
        /// non-Apple failure (the callable), exactly as before this plan (FD-132).
        case notDeleted
        /// P-167: Apple could not confirm; the member may delete without revoking and is told
        /// where to remove Tithe from Sign in with Apple by hand (Apple TN3194).
        case offerDeleteWithoutApple
    }

    /// Firebase's provider id for Sign in with Apple (`AuthProviderID.apple.rawValue` on
    /// FirebaseAuth 11.0.0, `AuthProviderStrings.swift:19`).
    static let appleProviderID = "apple.com"

    /// True when the account has an Apple grant to revoke. An email-only account
    /// (`password`) has none.
    static func carriesApple(providerIDs: [String]) -> Bool {
        providerIDs.contains(appleProviderID)
    }

    /// Apple hands the authorization code as UTF-8 data; empty is no code.
    static func authorizationCodeString(_ data: Data?) -> String? {
        guard let data, let code = String(data: data, encoding: .utf8), !code.isEmpty else { return nil }
        return code
    }

    static func response(to error: Error) -> Response {
        guard let failure = error as? AppleRevocationFailure else { return .notDeleted }
        if let asError = failure.underlying as? ASAuthorizationError, asError.code == .canceled {
            return .silent
        }
        let underlying = failure.underlying as NSError
        if underlying.domain == NSURLErrorDomain { return .notDeleted }
        if underlying.domain == AuthErrorDomain,
           AuthErrorCode(rawValue: underlying.code) == .networkError { return .notDeleted }
        return .offerDeleteWithoutApple
    }
}
