import Foundation
import AuthenticationServices
import FirebaseAuth
import UIKit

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

    /// True only when the account Firebase re-authenticated is the signed-in account. FirebaseAuth
    /// 11.0.0 cannot be trusted to throw on a mismatch: `User.swift:369-376` calls back with BOTH
    /// the result and `userMismatchError()`, and the async wrapper (`:436-438`) resumes with the
    /// result first, so the error is dropped. An empty uid never matches.
    static func reauthMatchesCurrentUser(resultUID: String, currentUID: String) -> Bool {
        !currentUID.isEmpty && resultUID == currentUID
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

/// One Apple re-authorization, awaited. Used only at account deletion, so the sign-in
/// delegate on `AuthService` (`:108-150`) and its pins stay untouched. Single use: make one
/// per attempt. The caller's local reference keeps the instance alive across the await (the
/// controller holds its delegate weakly); the instance holds its controller until Apple answers.
@MainActor
final class AppleReauthorizer: NSObject, ASAuthorizationControllerDelegate,
                               ASAuthorizationControllerPresentationContextProviding {

    /// A second `authorize` while the first is waiting for Apple. Security review LOW 10.
    struct AlreadyAuthorizing: Error {}

    private var continuation: CheckedContinuation<ASAuthorizationAppleIDCredential, Error>?
    private var controller: ASAuthorizationController?

    /// Presents Apple's sheet. No scopes: a re-authorization needs no name or email.
    /// A second call while one is waiting throws, and never replaces the first call's
    /// continuation (which would then never be resumed).
    func authorize(nonceHash: String) async throws -> ASAuthorizationAppleIDCredential {
        guard continuation == nil else { throw AlreadyAuthorizing() }
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = []
        request.nonce = nonceHash
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        self.controller = controller
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            controller.performRequests()
        }
    }

    func authorizationController(controller: ASAuthorizationController,
                                 didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            finish(.failure(ASAuthorizationError(.invalidResponse)))
            return
        }
        finish(.success(credential))
    }

    func authorizationController(controller: ASAuthorizationController,
                                 didCompleteWithError error: Error) {
        finish(.failure(error))
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first ?? UIWindow()
    }

    private func finish(_ result: Result<ASAuthorizationAppleIDCredential, Error>) {
        continuation?.resume(with: result)
        continuation = nil
        controller = nil
    }
}
