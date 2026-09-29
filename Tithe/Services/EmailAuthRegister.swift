import Foundation
import FirebaseAuth

/// The email sign-in path's pure register (house pattern: `SignInThreshold`,
/// `FocusAuthorizationPrompt`): what the sheet may submit, and what the member reads
/// when Firebase refuses. No SwiftUI, no network, no logging. Pinned by
/// `EmailAuthRegisterTests`.
///
/// Plan `.planning/plans/2026-09-28-email-sign-in.md` (approved, register §T addendum 34);
/// ruling 7 of addendum 29 as amended by addendum 33: password, not magic link.
enum EmailAuthRegister {

    enum Mode: Equatable { case create, signIn }

    enum Validation: Equatable { case ok, incomplete, invalidEmail, weakPassword }

    /// Creation enforces this before the call so the member never meets a server rule.
    /// Firebase's own floor is 6; the house floor is 8.
    static let minimumPasswordLength = 8

    /// Trims the address; requires one `@` with a dot after it. Deliberately loose: the
    /// authority on whether an address exists is the mail that arrives, not a pattern.
    static func validate(email: String, password: String, mode: Mode) -> Validation {
        let address = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if address.isEmpty || password.isEmpty { return .incomplete }
        guard let at = address.firstIndex(of: "@"), at != address.startIndex else { return .invalidEmail }
        let domain = address[address.index(after: at)...]
        guard domain.contains("."), !domain.hasPrefix("."), !domain.hasSuffix("."),
              !domain.contains("@") else { return .invalidEmail }
        if mode == .create && password.count < minimumPasswordLength { return .weakPassword }
        return .ok
    }

    /// Members never see plumbing (register rule; `AuthService.memberMessage(for:)` is the
    /// Apple-path twin). Domain and code decide; the message never carries the address.
    static func memberMessage(forFirebaseError error: Error) -> String {
        let ns = error as NSError
        guard ns.domain == AuthErrorDomain, let code = AuthErrorCode(rawValue: ns.code) else {
            return CopyBank.SignIn.errorGeneric
        }
        switch code {
        case .wrongPassword, .userNotFound, .invalidCredential: return CopyBank.SignIn.errorEmailMismatch
        case .emailAlreadyInUse:                                 return CopyBank.SignIn.errorEmailInUse
        case .invalidEmail:                                      return CopyBank.SignIn.errorInvalidEmail
        case .weakPassword:                                      return CopyBank.SignIn.errorWeakPassword
        case .tooManyRequests:                                   return CopyBank.SignIn.errorTooManyAttempts
        default:                                                 return CopyBank.SignIn.errorGeneric
        }
    }
}
