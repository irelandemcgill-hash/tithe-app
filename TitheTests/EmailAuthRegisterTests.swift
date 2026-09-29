import XCTest
import FirebaseAuth
@testable import Tithe

// The email path's pure register: what the sheet may submit, and what the member reads
// when Firebase refuses. No SwiftUI, no network. Copy pinned byte for byte.
// Plan 2026-09-28-email-sign-in (approved, register §T addendum 34). P-88 and P-91 are the
// founder's words (addendum 33); P-84 to P-87, P-89, P-90 are the G2e board's; P-83, P-92,
// P-93, P-94 are PROPOSED until she has seen them in the pictures.
final class EmailAuthRegisterTests: XCTestCase {

    func test_emptyFieldsAreIncomplete() {
        XCTAssertEqual(EmailAuthRegister.validate(email: "", password: "", mode: .signIn), .incomplete)
        XCTAssertEqual(EmailAuthRegister.validate(email: "a@b.co", password: "", mode: .create), .incomplete)
    }

    func test_anAddressWithoutAnAtOrADotIsInvalid() {
        XCTAssertEqual(EmailAuthRegister.validate(email: "ireland", password: "12345678", mode: .signIn), .invalidEmail)
        XCTAssertEqual(EmailAuthRegister.validate(email: "ireland@mail", password: "12345678", mode: .signIn), .invalidEmail)
        XCTAssertEqual(EmailAuthRegister.validate(email: "@mail.com", password: "12345678", mode: .signIn), .invalidEmail)
        XCTAssertEqual(EmailAuthRegister.validate(email: "a@mail.", password: "12345678", mode: .signIn), .invalidEmail)
        XCTAssertEqual(EmailAuthRegister.validate(email: " a@b.co ", password: "12345678", mode: .signIn), .ok,
                       "surrounding whitespace is trimmed, not rejected")
    }

    func test_createNeedsEightCharactersSignInDoesNot() {
        XCTAssertEqual(EmailAuthRegister.validate(email: "a@b.co", password: "1234567", mode: .create), .weakPassword)
        XCTAssertEqual(EmailAuthRegister.validate(email: "a@b.co", password: "12345678", mode: .create), .ok)
        XCTAssertEqual(EmailAuthRegister.validate(email: "a@b.co", password: "1", mode: .signIn), .ok,
                       "an existing password is whatever it is; only creation enforces the length")
        XCTAssertEqual(EmailAuthRegister.minimumPasswordLength, 8)
    }

    func test_firebaseRefusalsReadInTheRegistersVoice() {
        func err(_ code: AuthErrorCode) -> NSError {
            NSError(domain: AuthErrorDomain, code: code.rawValue, userInfo: nil)
        }
        for code in [AuthErrorCode.wrongPassword, .userNotFound, .invalidCredential] {
            XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: err(code)),
                           "That email and password don\u{2019}t match. Try again, or reset your password.",
                           "\(code): one line for all three, so accounts cannot be enumerated (board G2e, refused)")
        }
        XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: err(.emailAlreadyInUse)),
                       "An account already exists for that email. Sign in instead.")
        XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: err(.invalidEmail)),
                       "That isn\u{2019}t an email address.")
        XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: err(.weakPassword)),
                       "Choose a password with at least 8 characters.")
        XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: err(.tooManyRequests)),
                       "Too many attempts. Wait a little, then try again.")
        XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: err(.networkError)),
                       CopyBank.SignIn.errorGeneric)
        XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: NSError(domain: "x", code: 1)),
                       CopyBank.SignIn.errorGeneric, "anything unknown is the generic line, never plumbing")
    }

    func test_theEmailCopyIsPinned() {
        XCTAssertEqual(CopyBank.SignIn.continueWithEmail, "Continue with email")
        XCTAssertEqual(CopyBank.SignIn.createWithEmail, "Create with email")
        XCTAssertEqual(CopyBank.SignIn.signInWithEmail, "Sign in with email")
        XCTAssertEqual(CopyBank.SignIn.emailPlaceholder, "Email")
        XCTAssertEqual(CopyBank.SignIn.passwordPlaceholder, "Password")
        XCTAssertEqual(CopyBank.SignIn.resetPassword, "Reset your password.")
        XCTAssertEqual(CopyBank.SignIn.resetSent, "A reset link is on its way to your email.")
    }

    /// The three email entry points exist on AuthService, and none logs a member value.
    /// *** NAMED MUTANT (email-logs-the-address) — interpolate `trimmed` or `email` into any
    ///     email-path log line: dies on the forbidden-token check. ***
    func test_authServiceCarriesTheThreeEmailEntryPointsAndLogsNoMemberValue() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/AuthService.swift"))
        for signature in ["func signInWithEmail(_ email: String, password: String) async",
                          "func createAccountWithEmail(_ email: String, password: String) async",
                          "func sendPasswordReset(to email: String) async -> Bool"] {
            XCTAssertTrue(code.contains(signature), "missing: \(signature)")
        }
        XCTAssertEqual(code.components(separatedBy: "\"email path:").count - 1, 8,
                       "eight email-path log lines: requested, done and failed for sign-in and for create, requested and failed for reset")
        let lines = code.components(separatedBy: "\n").filter { $0.contains("\"email path:") }
        for line in lines {
            for forbidden in ["\\(email", "\\(password", "\\(trimmed", "localizedDescription", "user.uid"] {
                XCTAssertFalse(line.contains(forbidden), "\(forbidden) must never reach a log line: \(line)")
            }
        }
    }
}
