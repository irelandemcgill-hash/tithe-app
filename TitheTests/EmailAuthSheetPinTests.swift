import XCTest
@testable import Tithe

// G2e, the email sheet, and its two entry points. Source scans (the house convention for
// auth-adjacent screens: `SignInThresholdTests`), plus the two pill styles the sheet adds.
// Plan 2026-09-28-email-sign-in (approved, register §T addendum 34).
final class EmailAuthSheetPinTests: XCTestCase {
    private func code(_ path: String) throws -> String {
        RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
    }

    func test_theSheetDrawsOnTheSurfaceAtTheLargeDetentOnly() throws {
        let s = try code("Tithe/Screens/Auth/EmailAuthSheet.swift")
        XCTAssertTrue(s.contains("presentationBackground(TitheDark.tile)"))
        XCTAssertTrue(s.contains("presentationCornerRadius(28)"))
        XCTAssertTrue(s.contains("presentationDetents([.large])"), "large detent only (founder, addendum 33; board G2e)")
        XCTAssertFalse(s.contains(".medium"), "a medium sheet fights the keyboard (board G2e)")
    }

    func test_theErrorIsANoticeInCreamNeverRouge() throws {
        let s = try code("Tithe/Screens/Auth/EmailAuthSheet.swift")
        XCTAssertFalse(s.contains("rouge") || s.contains("destructive"),
                       "the error line is a notice in cream 100% Medium, never rouge (founder, addendum 33)")
        XCTAssertTrue(s.contains("TitheTypography.noticeMedium15"))
    }

    func test_everyStringComesFromCopyBank() throws {
        let s = try code("Tithe/Screens/Auth/EmailAuthSheet.swift")
        for literal in ["\"Email\"", "\"Password\"", "\"Continue\"", "\"Reset your", "\"Sign in\"", "\"Create an account\"", "\"A reset link"] {
            XCTAssertFalse(s.contains(literal), "\(literal) must be a CopyBank constant, not a literal")
        }
        for constant in ["emailPlaceholder", "passwordPlaceholder", "continueSignedIn", "resetPassword", "resetSent",
                         "createAccount", "signInAction"] {
            XCTAssertTrue(s.contains("CopyBank.SignIn.\(constant)"), "missing CopyBank.SignIn.\(constant)")
        }
    }

    func test_theSheetDismissesItselfWhenTheMemberIsSignedInAndNeverCallsFirebase() throws {
        let s = try code("Tithe/Screens/Auth/EmailAuthSheet.swift")
        XCTAssertTrue(s.contains(".onChange(of: authService.currentUser)"))
        XCTAssertFalse(s.contains("Auth.auth()"), "the sheet talks to AuthService only")
    }

    /// Found on the 2026-09-28 walk: the reset-sent line survived closing and reopening the
    /// sheet. The sheet starts every visit, and every new address, clean.
    /// *** NAMED MUTANT (stale-reset-line) — delete `beginEmailAttempt()` from `.onAppear`:
    ///     dies here. ***
    func test_everyVisitAndEveryNewAddressStartsClean() throws {
        let s = try code("Tithe/Screens/Auth/EmailAuthSheet.swift")
        let appear = try XCTUnwrap(s.range(of: ".onAppear {"))
        XCTAssertTrue(s[appear.upperBound...].prefix(80).contains("authService.beginEmailAttempt()"))
        XCTAssertTrue(s.contains(".onChange(of: email) { _, _ in authService.beginEmailAttempt() }"))
        let service = try code("Tithe/Services/AuthService.swift")
        let begin = try XCTUnwrap(service.range(of: "func beginEmailAttempt()"))
        let body = service[begin.upperBound...].prefix(120)
        XCTAssertTrue(body.contains("errorMessage = nil") && body.contains("resetSent = false"))
    }

    func test_continueIsTheGlassPillAndFollowsTheRegister() throws {
        let s = try code("Tithe/Screens/Auth/EmailAuthSheet.swift")
        XCTAssertTrue(s.contains("style: .glass"))
        XCTAssertTrue(s.contains("enabled: validation == .ok"))
        XCTAssertTrue(s.contains("isWorking: authService.isLoading"), "P-61: the pill says it is working (U-10)")
    }

    func test_theGlassAndQuietTonePillsAreTheHandoffs() {
        typealias M = TithePillButton.Metrics
        XCTAssertEqual(M.height(for: .glass), 56)
        XCTAssertEqual(M.height(for: .quietTone), 56)
        XCTAssertEqual(M.height(for: .primary), 58, "styles that predate the handoff keep 58 until their tree re-skins them")
        XCTAssertEqual(M.borderWidth(for: .glass), 1.5)
        XCTAssertEqual(M.borderOpacity(for: .glass), 0.70, accuracy: 0.0001)
        XCTAssertEqual(M.borderWidth(for: .quietTone), 0, "only glass blue carries a stroke (Playbook)")
        XCTAssertEqual(UIColor(M.fill(for: .glass, enabled: true)).cgColor.alpha, 0.20, accuracy: 0.001)
        XCTAssertEqual(UIColor(M.fill(for: .quietTone, enabled: true)).cgColor.alpha, 0.08, accuracy: 0.001)
        XCTAssertEqual(UIColor(M.ink(for: .glass, enabled: false)).cgColor.alpha, 0.55, accuracy: 0.001,
                       "disabled at 55% (board G2e); nothing below 55% on the ground")
        XCTAssertEqual(UIColor(M.ink(for: .glass, enabled: true)).cgColor.alpha, 1, accuracy: 0.001)
    }

    func test_g2OffersEmailBeneathApple() throws {
        let s = try code("Tithe/Screens/Auth/SignInView.swift")
        XCTAssertTrue(s.contains("CopyBank.SignIn.signInWithEmail"))
        XCTAssertTrue(s.contains("EmailAuthSheet(mode: .signIn)"))
        XCTAssertFalse(s.contains("\"Sign in with email\""))
        let apple = try XCTUnwrap(s.range(of: "startSignInWithApple"))
        let email = try XCTUnwrap(s.range(of: "CopyBank.SignIn.signInWithEmail"))
        XCTAssertLessThan(apple.lowerBound, email.lowerBound, "Apple first, email beneath (Playbook chrome; guideline 4.8)")
    }

    func test_theThresholdOffersEmailOnBothRoutes() throws {
        let screen = try code("Tithe/Screens/Redesign/SignInScreen.swift")
        XCTAssertTrue(screen.contains("var toContinueWithEmail: (EmailAuthRegister.Mode) -> Void"))
        XCTAssertTrue(screen.contains("CopyBank.SignIn.createWithEmail"))
        XCTAssertTrue(screen.contains("CopyBank.SignIn.continueWithEmail"))
        let container = try code("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift")
        XCTAssertTrue(container.contains("toContinueWithEmail:"))
        XCTAssertTrue(container.contains("EmailAuthSheet(mode: emailSheetMode)"))
    }

    func test_theEmulatorSwitchIsDebugOnly() throws {
        let raw = try RedesignSourceScan.sourceFile("Tithe/TitheApp.swift")
        let use = try XCTUnwrap(raw.range(of: "useEmulator(withHost: \"127.0.0.1\", port: 9099)"))
        let before = raw[raw.startIndex..<use.lowerBound]
        let lastIf = try XCTUnwrap(before.range(of: "#if DEBUG", options: .backwards))
        XCTAssertNil(before[lastIf.upperBound...].range(of: "#endif"),
                     "the emulator call sits inside #if DEBUG; Release never routes auth to a local host")
        XCTAssertTrue(raw.contains("\"-titheEmulators\""))
    }
}
