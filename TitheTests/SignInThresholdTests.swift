import XCTest
import AuthenticationServices
@testable import Tithe

// The sign-in threshold's pure register (`SignInThreshold`, extracted from
// Screen3_SignIn per the house pattern) and its copy. Two rulings are pinned
// here by name:
//
//   A8 — email/password auth is PROPOSED, NOT SHIPPED. The comp draws the
//        email+password form; D9 holds it behind A8. The panel renders
//        exactly `shippedAuthRoutes`, so the route list IS the gate.
//   D10 — the trial-terms line is founder-confirmed money copy and must ship
//        verbatim (and must match the live StoreKit config before shipping).
//
// The SwiftUI composition around the register (the slot ground, the panel
// material, transitions) is REVIEW-ONLY per the house convention; everything
// the surface DECIDES — routes, kickers, labels, the about copy — lives in
// the register and CopyBank, and is pinned below.
final class SignInThresholdTests: XCTestCase {

    // MARK: - The A8 gate

    func testTheShippedAuthRoutesAreAppleThenEmail_A8Reversed() {
        XCTAssertEqual(
            SignInThreshold.shippedAuthRoutes, [.apple, .email],
            "A8 (email/password PROPOSED, NOT SHIPPED) was REVERSED by the founder on 2026-09-28: "
            + "ruling 7 of register §T addendum 29 keeps email sign-in at launch, addendum 33 rules "
            + "password, addendum 34 approves the plan. Apple first (guideline 4.8), email second. "
            + "The email form ships deliberately: EmailAuthSheet, EmailAuthRegister, AuthService."
        )
    }

    // MARK: - Panel copy is route-dependent (comp DCLogic)

    func testThePanelKickerNamesTheRouteThatOpenedIt() {
        XCTAssertEqual(SignInThreshold.panelKicker(for: .create), "Create an account")
        XCTAssertEqual(SignInThreshold.panelKicker(for: .signIn), "Sign in")
        XCTAssertNil(SignInThreshold.panelKicker(for: .threshold),
                     "the threshold has no panel, so it has no kicker")
        XCTAssertNil(SignInThreshold.panelKicker(for: .about),
                     "the about panel leads with its headline, not a kicker")
    }

    func testTheAppleLabelFollowsTheRouteIn() {
        // comp: appleLabel = view === 'create' ? 'Create with Apple'
        //                                      : 'Continue with Apple'
        XCTAssertEqual(SignInThreshold.appleLabel(for: .create, isSignedIn: false),
                       "Create with Apple")
        XCTAssertEqual(SignInThreshold.appleLabel(for: .signIn, isSignedIn: false),
                       "Continue with Apple",
                       "Apple-approved wording, founder ruling F5 — carried over from the previous surface")
    }

    func testAnAlreadySignedInMemberSeesContinueOnEitherRoute() {
        // The pre-restyle Continue path, preserved: a signed-in member's
        // button advances rather than re-authing, whichever door they used.
        for pane in [SignInThreshold.Pane.create, .signIn] {
            XCTAssertEqual(
                SignInThreshold.appleLabel(for: pane, isSignedIn: true), "Continue",
                "\(pane): a signed-in member must be offered the preserved Continue path"
            )
        }
    }

    // MARK: - Back treatments (deliberately DIFFERENT per panel — comp 70 / 78)

    func testTheTwoPanelsWearTheirOwnBackTreatments() {
        // comp line 70: the auth panel's Back is centred and quiet (cream
        // 0.7, no rule). comp line 78: the about panel's Back is leading,
        // FULL cream, with a 1px bottom rule at cream 0.4. Collapsing them
        // onto one treatment is the drift this pin exists to catch.
        XCTAssertEqual(SignInThreshold.backTreatment(for: .create), .centeredQuiet)
        XCTAssertEqual(SignInThreshold.backTreatment(for: .signIn), .centeredQuiet)
        XCTAssertEqual(SignInThreshold.backTreatment(for: .about), .leadingUnderlined,
                       "the about panel's Back is the comp's leading underlined form — not the auth panel's centred one")
        XCTAssertNil(SignInThreshold.backTreatment(for: .threshold),
                     "the threshold has no panel Back — the chevron goes back instead")
    }

    // MARK: - Threshold actions

    func testTheThresholdActionLabelsArePinned() {
        // The two routes onto the panel, as the comp's threshold draws them.
        XCTAssertEqual(CopyBank.SignIn.createAccount, "Create an account")
        XCTAssertEqual(CopyBank.SignIn.signInAction, "Sign in")
        XCTAssertEqual(CopyBank.SignIn.back, "Back")
    }

    // MARK: - The about panel (the info dot's cargo)

    func testTheAboutHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(
            CopyBank.SignIn.aboutHeadline,
            "The world profits from your attention. It is time you did too.",
            "founder-authored comp default — not a copywriting surface"
        )
    }

    func testTheAboutBodyPinsTheD10ConfirmedTrialTermsVerbatim() {
        XCTAssertEqual(
            CopyBank.SignIn.aboutBody,
            "Fourteen days, then $9.99 a month or $79.99 a year. All are invited. Not all will stay.",
            "D10 RULED: pricing CONFIRMED as written — founder money copy, verbatim or not at all. "
            + "It must also match the live StoreKit config before shipping (D10's own condition)."
        )
    }

    // MARK: - Hunt #6 (2026-09-20) — the redesigned sign-in draws the auth error and the wait

    /// Hunt #6 (2026-09-20). The redesigned sign-in is the first interactive screen in Release and
    /// read neither `errorMessage` nor `isLoading`, so every auth failure was a tap into silence.
    /// The shipped `SignInView.swift:51-71` has drawn all three since launch.
    /// *** NAMED MUTANT (signin-notice-gone) — delete `noticeLine` from `panelBlock`: dies on the
    ///     first assertion. ***
    func test_theRedesignedSignInDrawsTheAuthErrorAndTheWait() throws {
        let screen = try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/SignInScreen.swift")
        XCTAssertTrue(screen.contains("noticeLine"), "the panel must draw the auth error line")
        XCTAssertTrue(screen.contains("TitheAccessibility.announce"),
                      "a line nobody can see is the silent failure again")
        XCTAssertTrue(screen.contains("var errorLine: String?"), "the message is injected, never invented here")
        XCTAssertTrue(screen.contains("var isWorking: Bool"), "the wait is injected")
        let container = try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift")
        // 2026-09-28 (plan 2026-09-28-email-sign-in): still the real service fact, and hidden
        // only while the email sheet is up, where G2e draws the same line as its own notice;
        // one refusal is never drawn or spoken twice.
        XCTAssertTrue(container.contains("errorLine: showEmailSheet ? nil : authService.errorMessage"),
                      "wired to the real service fact, and silent behind the email sheet")
        XCTAssertTrue(container.contains("isWorking: authService.isLoading"), "wired to the real service fact")
    }

    /// F12 (whole-plan review, 2026-09-20). `.onAppear` alone announces only the FIRST error a
    /// retry meets — a second, different failure never re-announces because the notice `Text`
    /// never disappears between the two. `.onChange(of: self.errorLine)` re-announces on every
    /// change, not just the first appearance.
    /// *** NAMED MUTANT (signin-error-onchange-gone) — delete the `.onChange(of: self.errorLine)`
    ///     block from `noticeLine`: dies here. ***
    func test_theAuthErrorReannouncesWhenItChanges() throws {
        let screen = try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/SignInScreen.swift")
        guard let appear = screen.range(of: ".onAppear { TitheAccessibility.announce(errorLine) }") else {
            return XCTFail("the notice's onAppear announcement is missing")
        }
        let after = String(screen[appear.upperBound...].prefix(600))
        XCTAssertTrue(after.contains(".onChange(of: self.errorLine)"),
                      "a second, different failure must re-announce, not rely on onAppear alone")
        XCTAssertTrue(after.contains("TitheAccessibility.announce(newValue)"),
                      "the re-announcement must speak the NEW error, not the one already announced")
    }

    /// Parked sign-in item (whole-plan review, 2026-09-20 fix wave): a retry after a failed
    /// Apple sign-in used to start with the PREVIOUS attempt's `errorMessage` still set, so the
    /// new spinner sat over a stale error line until the retry resolved. `startSignInWithApple`
    /// must clear it before doing anything else.
    /// *** NAMED MUTANT (auth-retry-stale-error) — delete `errorMessage = nil` from the top of
    ///     `startSignInWithApple`: dies here. ***
    func test_startSignInWithAppleClearsThePriorErrorBeforeRetrying() throws {
        let source = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/AuthService.swift"))
        guard let signature = source.range(of: "func startSignInWithApple() {") else {
            return XCTFail("could not locate startSignInWithApple")
        }
        guard let bodyEnd = source.range(of: "\n    }", range: signature.upperBound..<source.endIndex) else {
            return XCTFail("could not locate the end of startSignInWithApple")
        }
        let body = source[signature.upperBound..<bodyEnd.lowerBound]
        let firstStatement = body
            .split(separator: "\n", omittingEmptySubsequences: true)
            .first { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        XCTAssertEqual(firstStatement?.trimmingCharacters(in: .whitespaces), "errorMessage = nil",
                       "a retry must not show the previous attempt's error under the new spinner")
    }

    /// A cancelled sign-in is not an error and shows nothing: `AuthService.memberMessage(for:)`
    /// returns nil for `.canceled` (`AuthService.swift:148-150`), and the screen draws nothing for
    /// a nil line. Pinned so the new notice can never start shouting at a member who changed
    /// their mind.
    /// *** NAMED MUTANT (signin-cancel-speaks) — return `errorGeneric` for `.canceled`: dies here. ***
    @MainActor func test_aCancelledSignInIsSilent() {
        XCTAssertNil(AuthService.memberMessage(for: ASAuthorizationError(.canceled)))
        XCTAssertEqual(AuthService.memberMessage(for: ASAuthorizationError(.unknown)),
                       CopyBank.SignIn.errorNoAppleAccount)
        XCTAssertEqual(AuthService.memberMessage(for: ASAuthorizationError(.failed)),
                       CopyBank.SignIn.errorGeneric)
    }

    // MARK: - FD-124(g): the one way in leaves a trace, and never a personal one

    /// Every outcome of the only sign-in route the app has (`AuthService.swift:86`) is recorded:
    /// requested, incomplete credential, authorization error, signed in, Firebase failure. Base
    /// count measured on the pre-FD-124(g) commit: 4 pre-existing `TitheLog.auth.error` sites
    /// (`AuthService.swift:270,309,343,367` on that commit) — none renumbered by this change, so
    /// the threshold is 5 new + 4 existing = 9.
    /// *** NAMED MUTANT (auth-silent-cancel) — delete the `didCompleteWithError` line: dies on the
    ///     count. ***
    /// *** NAMED MUTANT (auth-logs-the-member) — log `error.localizedDescription` or `result.user.uid`:
    ///     dies on the forbidden-token check. ***
    func test_everySignInOutcomeIsRecordedAndNoPersonalValueEverIs() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/AuthService.swift"))
        let siteCount = code.components(separatedBy: "TitheLog.auth.notice").count - 1
            + code.components(separatedBy: "TitheLog.auth.error").count - 1
        XCTAssertGreaterThanOrEqual(siteCount, 5 + 4,
                                    "the five FD-124(g) sign-in lines plus the four pre-existing "
                                    + "AuthService error lines, measured on the base commit")
        for forbidden in ["localizedDescription", "user.uid", "appleEmail", "displayName", "capturedEmail"] {
            XCTAssertFalse(code.contains("privacy: .public)\(forbidden)") ||
                           code.contains("\(forbidden), privacy: .public"),
                           "\(forbidden) must never be logged in the clear")
        }
    }
}
