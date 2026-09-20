import XCTest
@testable import Tithe

// MARK: - OnboardingFinalScreensPinTests
//
// Redesign Phase 2 batch 3 (`_claude_code/screens/02-onboarding.md`) — the 3 final onboarding
// screens: `signIn` (The Threshold), `permissions` (Permissions sequence), `appSelection`.
// Router resolution pins, byte-verbatim copy pins (one per screen minimum, per the assignment),
// the permissions STEP-ORDER pin (the assignment's "permissions sequence-order pin" — the frame
// draws four ordered steps and the order itself is a locked requirement, not just each step's
// copy), the D8-overclaim pin (documents the finding is captured, not silently dropped — see
// `PermissionsScreen.swift`'s own COUNSEL-HISTORY note), and the router-only-boundary source
// scan.
//
// 2026-09-08 DATED CORRECTION (FD-19, Part 2 plan 1a): the appSelection option-order and
// default-selection pins this header used to describe are REMOVED — `AppSelectionScreen` no
// longer carries a fixed eight-app list (`RedesignShieldedApp`, deleted). See
// `testAppSelectionCopyIsByteVerbatim`'s own dated note below and `AppSelectionScreenPinTests`
// (new this task) for the two-state screen's own pins.

final class OnboardingFinalScreensPinTests: XCTestCase {

    private enum SourceScanError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from): return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SourceScanError.rootNotFound(filePath)
    }

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    // MARK: - 1 · Router resolution (batch 3's 3 new nodes)

    func testAllThreeNodesResolveToTheirOwnCase() {
        XCTAssertEqual(DebugScreenRouter.resolve("signIn"), .signIn)
        XCTAssertEqual(DebugScreenRouter.resolve("permissions"), .permissions)
        XCTAssertEqual(DebugScreenRouter.resolve("appSelection"), .appSelection)
    }

    // MARK: - 2 · signIn — byte-verbatim copy pin (threshold + panel + about)

    func testSignInThresholdCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/SignInScreen.swift")
        XCTAssertTrue(source.contains(#"static let createAccount = "Create an account""#))
        XCTAssertTrue(source.contains(#"static let signIn = "Sign in""#))
    }

    /// FD-124(a), founder 2026-09-19 ("FD-124 a yes"): `orEmail`/`createAccountCTA`/`signInCTA`
    /// were withdrawn with the dead email form (see `test_theSignInPanelDrawsNoControlThatDoesNothing`
    /// below) — this pin no longer asserts their presence.
    func testSignInPanelCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/SignInScreen.swift")
        XCTAssertTrue(source.contains(#"static let createWithApple = "Create with Apple""#))
        XCTAssertTrue(source.contains(#"static let continueWithApple = "Continue with Apple""#))
        XCTAssertTrue(source.contains(#"static let back = "Back""#))
    }

    func testSignInAboutCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/SignInScreen.swift")
        XCTAssertTrue(source.contains(#"static let aboutHeadline = "The world profits from your attention. It is time you did too.""#))
        XCTAssertTrue(source.contains(#"static let aboutBody = "Fourteen days, then $9.99 a month or $79.99 a year. All are invited. Not all will stay.""#))
    }

    /// REMOVED 2026-09-19 (FD-124(a), founder "FD-124 a yes"): this pin held `primaryPanelCTA`
    /// as a no-op stub under A8/D9. FD-124(a) supersedes that boundary for this exact control —
    /// a button that does nothing is now the defect, not the guarded behaviour — so
    /// `primaryPanelCTA` (and the rest of the dead email form) is deleted rather than kept as a
    /// stub. `test_theSignInPanelDrawsNoControlThatDoesNothing` below is the replacement pin.

    /// FD-124(a), founder 2026-09-19 ("FD-124 a yes"): the panel draws only controls that work.
    /// There is no email authentication in the app, so no email field, no password field and no
    /// CTA with an empty action may come back.
    /// *** NAMED MUTANT (signin-dead-cta) — restore `Button(action: {})`: dies on the first assertion. ***
    /// *** NAMED MUTANT (signin-email-field) — restore a `TextField`: dies on the second. ***
    func test_theSignInPanelDrawsNoControlThatDoesNothing() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/SignInScreen.swift"))
        XCTAssertFalse(code.contains("Button(action: {})"), "a button with an empty action is a control that does nothing")
        for dead in ["TextField(", "SecureField(", "Copy.orEmail", "Copy.emailPlaceholder",
                     "Copy.passwordPlaceholder", "Copy.createAccountCTA", "Copy.signInCTA"] {
            XCTAssertFalse(code.contains(dead), "\(dead) belongs to the removed email form")
        }
        XCTAssertTrue(code.contains("Button(action: toSignInWithApple)"), "the one working way in stays")
    }

    /// F1 (whole-plan review, 2026-09-20): `backTextButton` used to carry `.disabled(isWorking)`
    /// alongside `appleButton`. `isWorking` is `AuthService.isLoading`, held across a Firestore
    /// `getDocument`/`setData` pair with no client timeout — on a degraded network that stalls
    /// after Apple auth succeeds, the member was left with no Apple button (mid-flight) and no
    /// Back (also locked), no way off the screen but a force-quit. Back must stay tappable while
    /// the Apple button keeps its own disable.
    /// *** NAMED MUTANT (signin-back-relocked) — restore `.disabled(isWorking)` under
    ///     `backTextButton`: dies on the second assertion. ***
    func test_signInBackStaysTappableWhileAppleButtonWaits() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/SignInScreen.swift")
        guard let appleRange = source.range(of: "private var appleButton: some View {"),
              let backRange = source.range(of: "private var backTextButton: some View {"),
              let aboutRange = source.range(of: "private var aboutBlock: some View {") else {
            return XCTFail("could not locate appleButton / backTextButton / aboutBlock in SignInScreen.swift")
        }
        let appleBlock = source[appleRange.lowerBound..<backRange.lowerBound]
        let backBlock = source[backRange.lowerBound..<aboutRange.lowerBound]
        XCTAssertTrue(appleBlock.contains(".disabled(isWorking)"),
                      "the Apple button stays disabled while its own request is mid-flight")
        XCTAssertFalse(backBlock.contains(".disabled(isWorking)"),
                       "F1: Back must stay tappable so a stalled Firestore write is never a dead end")
    }

    /// U-4 (2026-09-20 UX heuristic audit, evaluator A finding 5, severity 3): the threshold
    /// state was the only screen in the onboarding spine with no way back. Pins the fix at three
    /// seams: the screen declares and wires the back control only on `.threshold`, and the
    /// container passes `backAction: { state.goBack() }`.
    /// *** NAMED MUTANT (u4-threshold-back-gone) — delete `thresholdBackButton` or its call site
    ///     in `body`: dies on the first two assertions. ***
    /// *** NAMED MUTANT (u4-container-not-wired) — drop `backAction:` from the container's
    ///     `SignInScreen(...)` call: dies on the third. ***
    func test_theThresholdStateHasAWayBack() throws {
        let screen = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/SignInScreen.swift"))
        XCTAssertTrue(screen.contains("var backAction: () -> Void = {}"),
                      "the threshold's back control needs an injected action")
        XCTAssertTrue(screen.contains("thresholdBackButton"),
                      "the back button must be declared and rendered, not just declared")
        let container = Self.codeOnly(
            try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift")
        )
        guard let signInRange = container.range(of: "case .signIn:") else {
            return XCTFail("could not locate the .signIn case in the container")
        }
        let signInBlock = String(container[signInRange.lowerBound...].prefix(1200))
        XCTAssertTrue(signInBlock.contains("backAction: { state.goBack() }"),
                      "the container must wire the threshold's back control to real navigation")
    }

    /// 2026-09-02 fix — the photo crop is now derived from the prototype's own pan-tool
    /// formula (`signin-crop-diagnosis.md` §2), not eyeballed. Named mutant target: reverting
    /// `photoDisplayWidth` to the old empirical `1206 * 1.55` (the ~41% over-zoomed value this
    /// fix replaced) must fail this pin.
    func testSignInPhotoCropMatchesTheDerivedPanFormula() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/SignInScreen.swift")
        XCTAssertTrue(source.contains("static let photoDisplayWidth: CGFloat = 1206 * 874.0 / 798.0"))
        XCTAssertTrue(source.contains("static let photoDisplayHeight: CGFloat = 874"))
        XCTAssertTrue(source.contains("static let photoOffsetX: CGFloat = 260.791583797"))
        XCTAssertTrue(source.contains("static let photoOffsetY: CGFloat = 0"))
    }

    // MARK: - 3 · permissions — byte-verbatim copy pins, per step

    func testPermissionsScreenTimeCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/PermissionsScreen.swift")
        XCTAssertTrue(source.contains(#"static let step1Headline = "Tithe shields through Screen Time.""#))
        XCTAssertTrue(source.contains(#"static let step1Sub = "It closes only the apps you choose, for the time you set.""#))
        XCTAssertTrue(source.contains(#"static let step1CTA = "Connect Screen Time""#))
        XCTAssertTrue(source.contains(#"static let step1Footnote = "Your information is confidential and protected by Apple. All of your information will stay on your iPhone.""#))
    }

    func testPermissionsNotificationsCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/PermissionsScreen.swift")
        XCTAssertTrue(source.contains(#"static let step2Headline = "The shield arrives when you reach for the feed.""#))
        XCTAssertTrue(source.contains(#"static let step2Sub = "That is all Tithe will ever send you.""#))
        XCTAssertTrue(source.contains(#"static let step2CTA = "Turn on notifications""#))
        XCTAssertTrue(source.contains(#"static let step2Secondary = "Not now""#))
        XCTAssertTrue(source.contains(#"static let step2Footnote = "No reminders. No encouragement. No streaks.""#))
    }

    /// *** D8 APPLIED, 2026-09-16 *** (`.planning/plans/2026-09-16-health-disclosure-correction.md`).
    /// This pin used to REPRODUCE the overclaim ("Tithe reads step count and active minutes.
    /// Nothing else.") because the lane routed copy corrections through the prototype. The
    /// founder's 2026-09-16 instruction — "correct the copy on the health screens directly" —
    /// settles that: the D8 replacement lands in Swift, and this pin now holds the corrected
    /// sentence (P-37: D8's own words, its em dash resolved to a full stop per CLAUDE.md:104).
    /// Byte-verbatim half; the code-derived half is the test below it, which is the one that
    /// stops this sentence drifting away from the service again.
    func testPermissionsHealthFootnoteStatesWhatTheAppActuallyReads() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/PermissionsScreen.swift")
        XCTAssertTrue(source.contains(#"static let step3Footnote = "Tithe reads steps, active minutes, calories, and workouts. Only what verifies your goal. Nothing else.""#))
    }

    /// The member-facing word for each HealthKit type `HealthKitService` requests. Only the
    /// WORDING lives here — the SET is read out of the service's own source by the test below,
    /// so a type added to `readTypes` that this table does not know fails by name rather than
    /// passing silently.
    private static let metricWordForHealthKitType: [String: String] = [
        ".stepCount": "steps",
        ".appleExerciseTime": "active minutes",
        ".activeEnergyBurned": "calories",
        "HKObjectType.workoutType()": "workouts",
    ]

    /// *** THE DERIVED PIN (D8's actual lesson) *** — the footnote is a disclosure ("Nothing
    /// else"), so it is false the moment the service reads one type the sentence does not name.
    /// That is exactly how the original defect survived: the string was right when written and
    /// nothing tied it to `HealthKitService.readTypes` (`Tithe/Services/HealthKitService.swift:169`,
    /// the single set handed to `requestAuthorization(toShare:read:)` at `:245`). So this test
    /// derives the type list from that declaration's own source text and asserts the shipped
    /// footnote names each one. Add a fifth type to the service and this goes red.
    ///
    /// KNOWN GAP, stated rather than hidden: `readTypes` is `private let` on a concrete class,
    /// unreachable from the test target even under `@testable`, and `HealthKitService.swift` is
    /// read-only for this plan — so the pin parses the declaration's source text, which is the
    /// closest honest thing. It therefore holds the authorization set, not every conceivable
    /// read: a future query that reads a type WITHOUT adding it to `readTypes` would evade this.
    func testHealthFootnoteNamesEveryTypeTheServiceRequests() throws {
        let service = try Self.sourceFile("Tithe/Services/HealthKitService.swift")
        let declaration = "private let readTypes: Set<HKObjectType> = ["
        guard let start = service.range(of: declaration),
              let end = service.range(of: "]", range: start.upperBound..<service.endIndex) else {
            return XCTFail("`\(declaration)` not found in HealthKitService.swift — the derived pin cannot read the service's request set, so it cannot hold the footnote honest. Re-point it at the declaration's new spelling.")
        }
        let entries = service[start.upperBound..<end.lowerBound]
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        XCTAssertFalse(entries.isEmpty, "parsed no types out of `readTypes` — the pin is reading the wrong region")

        let footnote = PermissionsScreen.Copy.step3Footnote
        for entry in entries {
            guard let word = Self.metricWordForHealthKitType.first(where: { entry.contains($0.key) })?.value else {
                XCTFail("HealthKitService.readTypes requests `\(entry)`, which this pin has no member-facing word for. D8: the Health footnote is a disclosure — name the new type in `PermissionsScreen.Copy.step3Footnote` and add its wording to `metricWordForHealthKitType`.")
                continue
            }
            XCTAssertTrue(
                footnote.contains(word),
                "HealthKitService.readTypes requests `\(entry)` but the Health footnote does not say \"\(word)\" — the disclosure is false by one type (D8). Footnote: \"\(footnote)\""
            )
        }
        XCTAssertEqual(entries.count, 4, "readTypes changed size (\(entries.count) types: \(entries)) — re-read D8 and the footnote together, not one of them")
    }

    func testPermissionsHealthCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/PermissionsScreen.swift")
        XCTAssertTrue(source.contains(#"static let step3Headline = "Earn the unlock through movement.""#))
        XCTAssertTrue(source.contains(#"static let step3Sub = "Only needed if you send your time to Fitness.""#))
        XCTAssertTrue(source.contains(#"static let step3CTA = "Connect Apple Health""#))
        XCTAssertTrue(source.contains(#"static let step3Secondary = "Not now""#))
    }

    func testPermissionsDoneCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/PermissionsScreen.swift")
        XCTAssertTrue(source.contains(#"static let doneHeadline = "That's all""#))
        XCTAssertTrue(source.contains(#"static let doneSub = "Set the terms. Start reclaiming.""#))
        XCTAssertTrue(source.contains(#"static let doneCTA = "Set The Terms""#))
        XCTAssertTrue(source.contains(#"static let doneFootnote = "You can change any of this later in your profile.""#))
    }

    /// *** SEQUENCE-ORDER PIN *** — the assignment's "permissions sequence-order pin if the
    /// frame draws ordered steps" requirement. `PermissionsScreen.Step`'s raw-value order IS
    /// the sequence order (`advance()`/`goBack()` walk it by `rawValue`) — pinned here so a
    /// reorder of the enum cases (which would silently reorder the live flow: Screen Time must
    /// stay first/non-skippable, Done must stay last) breaks this test.
    func testPermissionsStepOrderIsPinned() {
        XCTAssertEqual(
            PermissionsScreen.Step.allCases.map(\.rawValue),
            [
                PermissionsScreen.Step.screenTime.rawValue,
                PermissionsScreen.Step.notifications.rawValue,
                PermissionsScreen.Step.health.rawValue,
                PermissionsScreen.Step.done.rawValue,
            ]
        )
        XCTAssertEqual(PermissionsScreen.Step.screenTime.rawValue, 0, "Screen Time must stay first — the only non-skippable step")
        XCTAssertEqual(PermissionsScreen.Step.done.rawValue, 3, "Done must stay last")
    }

    /// Named mutant target: swapping `Step.notifications`/`Step.health`'s raw values (a live,
    /// killable mutation — `advance()`/`goBack()` walk by `rawValue`) would visibly reorder the
    /// sequence and is caught by `testPermissionsStepOrderIsPinned` above, not a separate test.

    // MARK: - 4 · appSelection — byte-verbatim copy, option order, default selection, footnote

    /// 2026-09-08 DATED CORRECTION (FD-19, Part 2 plan 1a): `AppSelectionScreen` became a pure
    /// two-state view. `RedesignShieldedApp` (the fixed eight-app stand-in list) and
    /// `ScreenFixtures.appSelectionSelection` are deleted — there is no fixed list any more,
    /// the real `FamilyActivityPicker` selection is presented by `RedesignAppSelectionFlow`
    /// (Task 3 of this plan). `testShieldedAppOrderIsPinned`,
    /// `testShieldedAppDefaultSelectionIsFirstFour` and
    /// `testAppSelectionFixtureMatchesDefaultSelection` — all three pinned that deleted
    /// list/fixture — are removed here rather than left to fail on a deleted symbol. The
    /// two-state screen's own copy, footnote-formula and no-shielded-list pins live in
    /// `AppSelectionScreenPinTests` (new this task). `Copy.cta` was also renamed to
    /// `Copy.continueCTA` (the second state's pill copy, vs the first state's `Copy.chooseCTA`)
    /// — this pin is updated to the new property name, same string.
    func testAppSelectionCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/AppSelectionScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "What gets shielded.""#))
        XCTAssertTrue(source.contains(#"static let sub = "These apps close while you reclaim.""#))
        XCTAssertTrue(source.contains(#"static let continueCTA = "Continue""#))
    }

    // MARK: - 5 · Router-only boundary — none of these 3 files may touch OnboardingState,
    // AuthService, FamilyActivitySelection, or FamilyControls. Same comment-stripping
    // technique `AuditScreensPinTests` already established.

    func testNoScreenFileReferencesShippedStateOrRealAuthOrFamilyControls() throws {
        let files = [
            "Tithe/Screens/Redesign/SignInScreen.swift",
            "Tithe/Screens/Redesign/PermissionsScreen.swift",
            "Tithe/Screens/Redesign/AppSelectionScreen.swift",
        ]
        for file in files {
            let code = Self.codeOnly(try Self.sourceFile(file))
            XCTAssertFalse(code.contains("OnboardingState"), "\(file) must not reference OnboardingState in code")
            XCTAssertFalse(code.contains("FamilyActivitySelection"), "\(file) must not reference FamilyActivitySelection in code")
            XCTAssertFalse(code.contains("import FamilyControls"), "\(file) must not import FamilyControls")
            XCTAssertFalse(code.contains("AuthorizationCenter"), "\(file) must not call AuthorizationCenter directly")
            XCTAssertFalse(code.contains("HKHealthStore"), "\(file) must not call HKHealthStore directly")
            XCTAssertFalse(code.contains("UNUserNotificationCenter"), "\(file) must not call UNUserNotificationCenter directly")
        }
    }
}
