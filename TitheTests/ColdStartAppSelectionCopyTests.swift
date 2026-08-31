import XCTest
@testable import Tithe

// MARK: - ColdStartAppSelectionCopyTests (Onboarding Redesign Task 8 —
// cold start + app selection to node)
//
// Pin home for Task 8: `ReAuthorizationModalView.swift` (the 'gateScreenTime'
// node) and `Screen8_AppSelection.swift` (the 'appSelection' node, spec §3).
// `SplashView.swift` carries no changes this task — it was already built to
// the "Tithe Splash" comp (`f89e4c8`/`5a09eea`, an earlier slice) and this
// task's brief only asks that its cold-start ordering be traced, which is a
// source-scan below (`testColdStartOrderingSplashThenGateIsUnchanged`), not
// a new implementation.
//
// Reuses `OnboardingRedesignCopySupport` (declared in
// `OnboardingRedesignCopyTests.swift`) for the banned-vocab sweep and the
// repo-root-relative source reader — the established Task 6/7 pattern.
final class ReAuthorizationGateCopyTests: XCTestCase {

    // MARK: Verbatim copy — the 'gateScreenTime' node
    // (`Tithe Prototype.dc.html`: `headline: 'Screen Time access was turned
    // off.', sub: 'Tithe needs Screen Time access to shield your time.
    // Nothing is shielded until it is back on.'`)

    func testReauthorizeHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(
            CopyBank.ScreenTimeGate.reauthorizeHeadline,
            "Screen Time access was turned off."
        )
    }

    func testReauthorizeSubIsPinnedVerbatim() {
        XCTAssertEqual(
            CopyBank.ScreenTimeGate.reauthorizeSub,
            "Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on."
        )
    }

    func testReauthorizeCopyNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [
                CopyBank.ScreenTimeGate.reauthorizeHeadline,
                CopyBank.ScreenTimeGate.reauthorizeSub,
            ],
            surface: "CopyBank.ScreenTimeGate (reauthorize)"
        )
    }

    // MARK: Non-collateral-damage guard
    //
    // `ScreenTimeGate.headline`/`.body` are SHARED with SessionSetupView's
    // own permission alert (`ScreenTimeFailure.alertMessage(for: .explain)`
    // returns `.body` — pinned independently by
    // `FocusAuthorizationFailureSeamTests.
    // testAlertMessageStatesTheNeedBeforeAnyAttempt`). This task adds a
    // SEPARATE `reauthorize*` pair for the gate rather than repointing the
    // shared pair (CopyBank.ScreenTimeGate's own doc comment on
    // `reauthorizeHeadline` carries the full reasoning) — this test is the
    // tripwire that a future edit does not collapse the two back together
    // and silently reword SessionSetupView's alert as a side effect.

    func testSharedScreenTimeGateHeadlineAndBodyAreUntouchedByThisTask() {
        XCTAssertEqual(CopyBank.ScreenTimeGate.headline, "Focus requires Screen Time access.")
        XCTAssertEqual(
            CopyBank.ScreenTimeGate.body,
            "Tithe needs Screen Time permission to block apps during your focus sessions."
        )
    }

    // MARK: Source-scan (grammar + wiring)

    func testReAuthorizationModalViewUsesTheNodesGroundAndGrain() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Views/ReAuthorizationModalView.swift")
        XCTAssertTrue(source.contains("TitheDark.gateGround"))
        XCTAssertTrue(source.contains("ExitGateGrain()"))
    }

    func testReAuthorizationModalViewRendersTheDedicatedReauthorizeCopy() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Views/ReAuthorizationModalView.swift")
        XCTAssertTrue(source.contains("StatementHeadline(CopyBank.ScreenTimeGate.reauthorizeHeadline)"))
        XCTAssertTrue(source.contains("StatementSub(CopyBank.ScreenTimeGate.reauthorizeSub)"))
    }

    /// Service wiring — UNCHANGED, traced end to end (task-8-report.md
    /// carries the full trace). The restyle must not touch how the grant is
    /// requested, how a revoked membership is surfaced, or how the failure
    /// fallback opens Settings.
    func testReAuthorizationModalViewServiceWiringIsUnchanged() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Views/ReAuthorizationModalView.swift")
        XCTAssertTrue(
            source.contains("await focusAuthService.requestAuthorization()"),
            "the primary action must still call the service's own requestAuthorization()"
        )
        XCTAssertTrue(
            source.contains("focusAuthService.isMembershipRevoked"),
            "the revoked-membership notice must still read the service's isMembershipRevoked"
        )
        XCTAssertTrue(
            source.contains("CopyBank.ScreenTimeFailure.line(for: focusAuthService.lastFailure ?? .generic)"),
            "the failure line must still be built from the service's own lastFailure"
        )
        XCTAssertTrue(
            source.contains("UIApplication.openSettingsURLString"),
            "the failure-path Settings button must still open the real Settings URL"
        )
    }

    /// WIRING-FLAG proof (task-8-report.md carries the full note): the
    /// node's own CTA label ("Open Settings") and its `secondaryLabel`
    /// ("Not now") are both deliberately NOT adopted — see
    /// `CopyBank.ScreenTimeGate.reauthorizeHeadline`'s own doc comment.
    /// This gate must stay undismissable and its primary button must keep
    /// the label that matches what it actually does.
    func testReAuthorizationModalViewDoesNotAddADismissEscapeOrMislabelTheCTA() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Views/ReAuthorizationModalView.swift")
        // Blunter than searching the whole file for "Not now" — this file's
        // own header comments quote the node's secondaryLabel verbatim
        // while documenting why it is NOT implemented (WIRING-FLAG), so a
        // whole-file substring check would false-positive on the
        // documentation itself. Checking for a functional Text/Button
        // literal proves no control was actually wired.
        XCTAssertFalse(
            source.contains("Text(\"Not now\")") || source.contains("Button(\"Not now\""),
            "this gate is a documented undismissable block (3-strike membership revocation) — a 'Not now' escape is new behavior, out of this task's scope"
        )
        XCTAssertTrue(
            source.contains("StatementContinueCTA(title: CopyBank.ScreenTimeGate.enableCTA)"),
            "the primary button must keep the enableCTA label (\"Enable Access\") bound to requestAuthorization(), not the node's \"Open Settings\" (reserved for the genuine Settings-opening fallback button)"
        )
    }

    /// The adaptive `TitheColors.background` (skye in light mode, espresso
    /// in dark) is retired from this gate in favor of the node's own FIXED
    /// espresso ground — same posture `SplashPalette`'s own doc comment
    /// holds ("the splash is ALWAYS espresso... regardless of appearance
    /// mode").
    func testReAuthorizationModalViewNoLongerUsesTheAdaptiveBackgroundToken() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Views/ReAuthorizationModalView.swift")
        XCTAssertFalse(source.contains("TitheColors.background"))
    }

    // MARK: Cold-start ordering (Screen Interrogation, source-scan only —
    // SplashView.swift itself carries no Task 8 changes)

    /// `ReAuthorizationModalView` mounts ONLY at Gate 4 (the authenticated
    /// tab shell) — never during the cold-start splash sequence itself, and
    /// never for a fresh install still in onboarding. Verified against
    /// `TitheApp.swift`'s actual root `Group`, not asserted from a task
    /// title (repo's own sourcing rule).
    func testColdStartOrderingSplashThenGateIsUnchanged() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/TitheApp.swift")
        XCTAssertTrue(
            source.contains("SplashView()"),
            "the splash must still cover the root Group from first frame"
        )
        XCTAssertTrue(
            source.contains("get: { focusAuthService.isMembershipRevoked || !focusAuthService.isAuthorized }"),
            "the re-authorization gate's presentation predicate must be unchanged"
        )
        XCTAssertTrue(
            source.contains(".interactiveDismissDisabled()"),
            "the re-authorization gate must remain undismissable"
        )
    }
}

// MARK: - AppSelectionCopyTests

final class AppSelectionCopyTests: XCTestCase {

    // MARK: Verbatim copy — the 'appSelection' node (spec §3:
    // "appSelection: 'What gets shielded.' + 'These apps close while you
    // reclaim.'"; `Tithe Prototype.dc.html`, case 'appSelection')

    func testAskHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.AppSelection.askHeadline, "What gets shielded.")
    }

    func testAskSubIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.AppSelection.askSub, "These apps close while you reclaim.")
    }

    func testAppSelectionCopyNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [CopyBank.AppSelection.askHeadline, CopyBank.AppSelection.askSub],
            surface: "CopyBank.AppSelection"
        )
    }

    // MARK: Source-scan (grammar + wiring)

    func testScreen8UsesTheDarkGroundAndNodeCopy() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen8_AppSelection.swift")
        XCTAssertTrue(source.contains("TitheDark.gateGround"))
        XCTAssertTrue(source.contains("ExitGateGrain()"))
        XCTAssertTrue(source.contains("StatementHeadline(CopyBank.AppSelection.askHeadline)"))
        XCTAssertTrue(source.contains("StatementSub(CopyBank.AppSelection.askSub)"))
    }

    /// The FamilyActivityPicker interaction stands as shipped (prior
    /// ruling, spec §2 "(carried)") — this task restyles copy/chrome only.
    /// Every functional line the picker's own state machine depends on
    /// must survive the restyle byte-for-byte.
    func testScreen8PickerWiringIsUnchanged() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen8_AppSelection.swift")
        XCTAssertTrue(source.contains(".familyActivityPicker(isPresented: $showPicker, selection: $activitySelection)"))
        XCTAssertTrue(source.contains("AppGroup.defaults.set(data, forKey: AppGroup.Keys.blockedAppsData)"))
        XCTAssertTrue(source.contains("AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData)"))
        XCTAssertTrue(
            source.contains("#if targetEnvironment(simulator)"),
            "the simulator dead-end escape (picker never grants in-sim) must survive the restyle"
        )
    }

    /// Task-4 migration precedent (CLAUDE.md Design System Rules): the
    /// restyled ask/confirm states must be off the retired AppColor/
    /// AppFont/AppText light chrome. `AuditMistGround` is a PRESERVED
    /// struct (other setup screens still use it — its own header note in
    /// `AuditFlowView.swift`) — the guard is that THIS screen no longer
    /// mounts it, not that the struct stops existing.
    func testScreen8CarriesNoLegacyLightTokens() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen8_AppSelection.swift")
        XCTAssertFalse(source.contains("AuditMistGround()"))
        XCTAssertFalse(source.contains("AppText.displayTitle"))
        XCTAssertFalse(source.contains("AppColor.ink62"))
        XCTAssertFalse(source.contains("SolidPill("))
        XCTAssertFalse(source.contains("QuietAction("))
    }
}
