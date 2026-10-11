import XCTest
@testable import Tithe

// MARK: - DebugScreenRouterPinTests
//
// Redesign Phase 0 Task 4 (`_claude_code/05-VISUAL-VERIFICATION.md` §2) — pins:
//
//   1. `DebugScreenRouter.resolve(_:)` — the pure, renderer-independent routing decision
//      (mirrors house convention: no SwiftUI instantiation needed to pin behavior). homeIdle
//      resolves to `.homeIdle` (Task 6: the real screen, not a placeholder); every other known
//      node id, AND any string that is not a recognized node id at all, resolves to the honest
//      "not yet rebuilt" placeholder — never nil, never a crash.
//   2. `ScreenNode` carries the full 104-id universe: `_claude_code/screen-index.json`'s
//      `"Flow - All Flows.dc.html"` array (99 entries) plus `appSelectionSet`, added
//      2026-09-08 (FD-19, Part 2 plan 1a) when `appSelection`'s prototype node split into
//      two states, plus `permissionsNotifications`/`permissionsHealth`/`permissionsDone`/
//      `permissionsDenied`, added 2026-09-09 (Part 2 plan 1b, Task 2) when `permissions`'
//      prototype node split into its four states.
//   3. `[String].value(after:)` — the `-titheScreen <node>` launch-arg parser.
//   4. `ScreenFixtures` — every fixture value `05-VISUAL-VERIFICATION.md` §2 specifies
//      verbatim.
//   5. The `#if DEBUG` fence itself, via source scan: `DebugScreenRouter.swift` and
//      `ScreenFixtures.swift` are entirely DEBUG-fenced, and `TitheApp.swift`'s router call
//      site sits inside a `#if DEBUG` block whose `#else` reaches the exact same
//      `gatedRootContent` unconditionally — so Release carries none of this.
//
// Named mutant (Phase 0 plan): `DebugScreenRouter.resolve(_:)`'s unmapped-id fallback changed
// from `.notYetRebuilt(nodeId:)` to `nil` (function retyped `-> Resolution?`) — verified to
// fail `testUnrecognizedStringResolvesToNotYetRebuiltPlaceholder` (and the other
// notYetRebuilt-asserting pins), then restored byte-identical. See the Task 4 report for the
// verification transcript.
final class DebugScreenRouterPinTests: XCTestCase {

    // MARK: - 1 · resolve(_:)

    func testHomeIdleResolvesToItsOwnCase() {
        XCTAssertEqual(DebugScreenRouter.resolve("homeIdle"), .homeIdle)
    }

    /// Phase 1 (Cold Start).
    func testSplashResolvesToItsOwnCase() {
        XCTAssertEqual(DebugScreenRouter.resolve("splash"), .splash)
    }

    /// Phase 1 (Cold Start).
    func testGateScreenTimeResolvesToItsOwnCase() {
        XCTAssertEqual(DebugScreenRouter.resolve("gateScreenTime"), .gateScreenTime)
    }

    /// A real, known-but-not-yet-rebuilt node id — distinct from homeIdle — resolves to the
    /// honest placeholder, carrying its own id through.
    ///
    /// 2026-09-03 DATED CORRECTION (Phase 6, session loop). This pin's second
    /// example was `"shield"`, which Phase 6 built — so the pin failed, which is
    /// exactly what it is for: a node moving from placeholder to real screen is
    /// a deliberate change and must be seen. Replaced with `"ledger"`
    /// (Phase 7, Obligation — still unbuilt). `"profile"` (Phase 10, Settings)
    /// is unchanged and still unbuilt. Both were verified against
    /// `DebugScreenRouter.resolve`'s own switch this session, not assumed from
    /// the phase plan.
    ///
    /// 2026-09-03 DATED CORRECTION #2 (Phase 7, Obligation). The pin fired
    /// again, on `"ledger"` this time, for the same good reason — Phase 7
    /// built it. Replaced with `"setHistory"` (Phase 10, Settings). Both
    /// examples re-verified against `DebugScreenRouter.resolve`'s own switch
    /// this session: neither has a `case`, so both fall to the `default`.
    /// Note the correction is made HERE and not by weakening the assertion:
    /// the pin's whole value is that it fails, loudly, every time a phase
    /// lands a screen.
    ///
    /// 2026-09-07 DATED CORRECTION #3 (Phase 10, Settings, first dispatch). The
    /// pin fired a third time, on `"profile"`, for the same good reason.
    /// Replaced with `"setData"`; `"setHistory"` was still unbuilt.
    ///
    /// 2026-09-07 DATED CORRECTION #4 — AND THE LAST. Phase 10's second
    /// dispatch built `setHistory`, `setData` and `setDelete`, the final three
    /// unbuilt ids in the 99. **The pin has run out of subject, and the honest
    /// replacement is the opposite assertion, not a weaker example.** It now
    /// says what is actually true and is a strictly stronger statement: NO node
    /// id in `ScreenNode` resolves to the placeholder any more. If a screen is
    /// ever reverted to `.notYetRebuilt`, this fails and names it.
    ///
    /// The placeholder branch itself is NOT dead and is still pinned — by
    /// `testUnrecognizedStringResolvesToNotYetRebuiltPlaceholder` below, which
    /// covers the case that actually remains: a string that is not a node id.
    ///
    /// 2026-09-08 DATED CORRECTION (FD-19, Part 2 plan 1a): the count moved 99 -> 100.
    /// `appSelection`'s prototype node split into two states (Task 1 of this plan) and the
    /// second state got its own debug-router node, `appSelectionSet` — a real addition to the
    /// universe, not a renumbering.
    ///
    /// 2026-09-09 DATED CORRECTION (Part 2 plan 1b, Task 2): the count moved 100 -> 104.
    /// `permissions`' prototype node split into its four states (screen time, notifications,
    /// health, done) plus a denied variant — `permissionsNotifications`, `permissionsHealth`,
    /// `permissionsDone`, `permissionsDenied` — same "real addition, not a renumbering"
    /// reasoning as the FD-19 correction above.
    ///
    /// 2026-09-29 DATED CORRECTION (step 2, Task 11): the count moved 104 -> 105. `homeUpcoming`
    /// is H8's capture route (her ruling: "This state needs a debug route before it can be
    /// captured."), an addition to the universe, not a renumbering.
    ///
    /// 2026-10-11 DATED CORRECTION (fidelity program Wave 2, Task 2.1): the count moved 105 ->
    /// 106. `startingScheduleIntake` is screen 37, which the router had no node for (gap D3): an
    /// addition to the universe, not a renumbering.
    func testEveryScreenNodeNowResolvesToARealScreenAndNoneToThePlaceholder() {
        var unbuilt: [String] = []
        for node in DebugScreenRouter.ScreenNode.allCases {
            if case .notYetRebuilt = DebugScreenRouter.resolve(node.rawValue) {
                unbuilt.append(node.rawValue)
            }
        }
        XCTAssertEqual(unbuilt, [], "these node ids fell back to the placeholder: \(unbuilt)")
        XCTAssertEqual(DebugScreenRouter.ScreenNode.allCases.count, 106,
                       "the screen universe is `screen-index.json`'s 99 ids plus `appSelectionSet` (FD-19) plus the four permissions states (plan 1b) plus H8's capture route `homeUpcoming` (step 2, Task 11) plus the live intake `startingScheduleIntake` (fidelity program Wave 2)")
    }

    /// Named-mutant target: a string that is not a recognized node id at all must still
    /// resolve to the placeholder (carrying the raw string through), never nil, never a crash.
    func testUnrecognizedStringResolvesToNotYetRebuiltPlaceholder() {
        XCTAssertEqual(
            DebugScreenRouter.resolve("totallyUnknownScreen"),
            .notYetRebuilt(nodeId: "totallyUnknownScreen")
        )
        XCTAssertEqual(DebugScreenRouter.resolve(""), .notYetRebuilt(nodeId: ""))
    }

    // MARK: - 2 · ScreenNode — the full 104-id universe
    //
    // 2026-09-08 DATED CORRECTION (final-review wave, minor): this header still read "99-id
    // universe" and the test below was still named for 99 handoff ids, both stale since Task 2
    // of this plan moved the universe to 100 (`appSelectionSet`, FD-19) — the header comment at
    // `:13-16` above was already updated; these two were not. Renamed, no assertion changed.
    //
    // 2026-09-09 DATED CORRECTION (Part 2 plan 1b, Task 2): 100 -> 104 — see the class-header
    // note and the `testEveryScreenNodeNowResolvesToARealScreenAndNoneToThePlaceholder`
    // correction above for the four added ids.

    /// `_claude_code/screen-index.json`'s `"Flow - All Flows.dc.html"` array has exactly 99
    /// entries, verified unique by node id (checked at handoff-read time, Task 4 report), plus
    /// `appSelectionSet` (FD-19, 2026-09-08) = 100, plus the four permissions states (plan 1b,
    /// 2026-09-09) = 104.
    func testScreenNodeCoversAllOneHundredHandoffIds() {
        // Step 2, Task 11: 104 + `homeUpcoming` (H8's capture route) = 105.
        // Fidelity program Wave 2, Task 2.1: 105 + `startingScheduleIntake` (screen 37) = 106.
        XCTAssertEqual(DebugScreenRouter.ScreenNode.allCases.count, 106)
    }

    func testScreenNodeIncludesHomeIdleAndASampleAcrossTheUniverse() {
        let raw = Set(DebugScreenRouter.ScreenNode.allCases.map(\.rawValue))
        XCTAssertTrue(raw.contains("homeIdle"))
        XCTAssertTrue(raw.contains("splash"))
        XCTAssertTrue(raw.contains("setDelete"))
        XCTAssertTrue(raw.contains("habLifted"))
    }

    // MARK: - 3 · [String].value(after:)

    func testValueAfterReturnsTheArgumentFollowingTheFlag() {
        XCTAssertEqual(["-titheScreen", "homeIdle"].value(after: "-titheScreen"), "homeIdle")
        XCTAssertEqual(
            ["/path/to/Tithe", "-titheScreen", "profile", "-otherFlag"].value(after: "-titheScreen"),
            "profile"
        )
    }

    func testValueAfterReturnsNilWhenFlagAbsentOrTrailing() {
        XCTAssertNil(["-someOtherFlag", "value"].value(after: "-titheScreen"))
        XCTAssertNil(["-titheScreen"].value(after: "-titheScreen"))
        XCTAssertNil([String]().value(after: "-titheScreen"))
    }

    // MARK: - 4 · ScreenFixtures (05-VISUAL-VERIFICATION.md §2, verbatim)

    func testScreenFixturesPinTheVerbatimHandoffNumbers() {
        XCTAssertEqual(ScreenFixtures.dateLabel, "Thursday 28 August")
        XCTAssertEqual(ScreenFixtures.homeStandardDateLabel, "Tuesday 11 August")
        // The fixture header is the live header: the same dates through the live formatter.
        let cal = Calendar(identifier: .gregorian)
        let us = Locale(identifier: "en_US")
        XCTAssertEqual(ScreenFixtures.dateLabel, RedesignHomeMapping.dateLabel(
            now: cal.date(from: DateComponents(year: 2025, month: 8, day: 28, hour: 12))!, locale: us, calendar: cal))
        XCTAssertEqual(ScreenFixtures.homeStandardDateLabel, RedesignHomeMapping.dateLabel(
            now: cal.date(from: DateComponents(year: 2026, month: 8, day: 11, hour: 12))!, locale: us, calendar: cal))
        XCTAssertEqual(ScreenFixtures.timeLabel, "9:41")
        XCTAssertEqual(ScreenFixtures.reclaimedThisMonth, .init(hours: 42, minutes: 18))
        XCTAssertEqual(ScreenFixtures.reclaimedThisMonth.label, "42h 18m")
        XCTAssertEqual(ScreenFixtures.futureAmount, Decimal(25))
        XCTAssertEqual(ScreenFixtures.futureAmountLabel, "$25")
        XCTAssertEqual(ScreenFixtures.shieldedAppCount, 14)
        XCTAssertEqual(ScreenFixtures.sessionDuration, .init(hours: 2, minutes: 30))
        XCTAssertEqual(ScreenFixtures.sessionDuration.label, "2h 30m")
        XCTAssertEqual(ScreenFixtures.fitnessStepTarget, 1_500)
        XCTAssertEqual(ScreenFixtures.fitnessStepTargetLabel, "1,500 steps")
        XCTAssertEqual(ScreenFixtures.reclaimedComparisonLabel, "+8h 12m from July")
    }

    /// Step 2, Task 10 (DATED CORRECTION, 2026-09-29). This pinned the retired Commit Flow
    /// fixture "On its way to Vanguard\nbrokerage." and its embedded break. H6 is now the board's
    /// (`Home Workbench.dc.html`, H6: Medium 28, one line), and the fixture is P-104 over the
    /// fixture destination through the live template, which is what her v2 `H6 On its way.jpg`
    /// draws. Named mutant: a literal fixture string that drifts from the template dies here.
    func testObPendingHeadlineFixtureIsTheLiveTemplateOverTheFixtureDestination() {
        XCTAssertEqual(ScreenFixtures.obPendingHeadline, "On its way to Chase Savings.")
        XCTAssertEqual(ScreenFixtures.obPendingHeadline,
                       RedesignHomeMapping.pendingHeadline(destination: "Chase Savings"))
    }

    // MARK: - 6 · Router mapping (Task 6) — homeIdle renders the real screen

    /// `DebugScreenRouter.body`'s `.homeIdle` case constructs `HomeIdleScreen()`, not the
    /// retired calibration placeholder — source scan (not view-tree inspection, per house
    /// convention: pin the routing decision, not SwiftUI internals).
    func testHomeIdleCaseRoutesToTheRealScreen() throws {
        let source = try Self.sourceFile("Tithe/Debug/DebugScreenRouter.swift")
        // Scope to `var body`, not `resolve(_:)` — both contain a `case
        // .homeIdle:` line, and `.range(of:)` finds the first (resolve's).
        guard let bodyStart = source.range(of: "var body: some View {") else {
            XCTFail("expected `var body: some View {` in DebugScreenRouter.swift")
            return
        }
        let bodySource = source[bodyStart.upperBound...]
        guard let caseRange = bodySource.range(of: "case .homeIdle:"),
              let nextCaseRange = bodySource.range(of: "case .notYetRebuilt", range: caseRange.upperBound..<bodySource.endIndex)
        else {
            XCTFail("expected `case .homeIdle:` followed by `case .notYetRebuilt` in DebugScreenRouter.body")
            return
        }
        // Strip trailing `//` comments per line before checking, so a mutant
        // that leaves the old code in a comment (e.g. `EmptyView() //
        // HomeIdleScreen()`) still fails this pin instead of matching the
        // comment text — caught live in this task, see the report.
        let caseBody = bodySource[caseRange.upperBound..<nextCaseRange.lowerBound]
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let commentRange = line.range(of: "//") { return line[line.startIndex..<commentRange.lowerBound] }
                return line
            }
            .joined(separator: "\n")
        XCTAssertTrue(caseBody.contains("HomeIdleScreen("))
        XCTAssertFalse(caseBody.contains("HomeIdleCalibrationPlaceholder"),
                        "the Task 4 calibration placeholder must not still be wired for homeIdle")
        // The router explicitly passes ScreenFixtures.* rather than relying on
        // HomeIdleScreen's own literal defaults, so the capture is provably
        // fixture-driven (HomeIdleScreen itself cannot reference ScreenFixtures —
        // it's real, non-DEBUG code; see HomeIdleScreenPinTests).
        XCTAssertTrue(caseBody.contains("ScreenFixtures.dateLabel"))
        XCTAssertTrue(caseBody.contains("ScreenFixtures.reclaimedThisMonth.label"))
        // Step 2, Task 12: the record card carries P-108 (`recordComparisonLabel`), and the module
        // is read from fixture records through the live mapping.
        XCTAssertTrue(caseBody.contains("ScreenFixtures.recordComparisonLabel"))
        XCTAssertTrue(caseBody.contains("ScreenFixtures.homeRedirectCells()"))
        XCTAssertTrue(caseBody.contains("ScreenFixtures.homeIdleCarried(arguments: args)"),
                      "-titheSeedHomeDebtDays draws H11 carried on this route")
    }

    // MARK: - 7 · Router mapping (Phase 1) — splash and gateScreenTime route to their real screens

    /// `splash` constructs the app's SHIPPED `SplashView` (not a placeholder, not a duplicate
    /// screen) — the boundary trace for why this is a safe, zero-behavior-change addition lives
    /// in `GateScreenTimeScreen.swift`'s and the Phase 1 report's own notes.
    func testSplashCaseRoutesToTheShippedSplashView() throws {
        let source = try Self.sourceFile("Tithe/Debug/DebugScreenRouter.swift")
        guard let bodyStart = source.range(of: "var body: some View {") else {
            XCTFail("expected `var body: some View {` in DebugScreenRouter.swift")
            return
        }
        let bodySource = source[bodyStart.upperBound...]
        guard let caseRange = bodySource.range(of: "case .splash:"),
              let nextCaseRange = bodySource.range(of: "case .gateScreenTime:", range: caseRange.upperBound..<bodySource.endIndex)
        else {
            XCTFail("expected `case .splash:` followed by `case .gateScreenTime:` in DebugScreenRouter.body")
            return
        }
        let caseBody = stripComments(bodySource[caseRange.upperBound..<nextCaseRange.lowerBound])
        XCTAssertTrue(caseBody.contains("SplashView()"))
    }

    /// `gateScreenTime` constructs `GateScreenTimeScreen` — router-only per that file's own
    /// BOUNDARY note, never `HomeView`/`HomeRepairHero`.
    func testGateScreenTimeCaseRoutesToTheRealScreen() throws {
        let source = try Self.sourceFile("Tithe/Debug/DebugScreenRouter.swift")
        guard let bodyStart = source.range(of: "var body: some View {") else {
            XCTFail("expected `var body: some View {` in DebugScreenRouter.swift")
            return
        }
        let bodySource = source[bodyStart.upperBound...]
        guard let caseRange = bodySource.range(of: "case .gateScreenTime:"),
              let nextCaseRange = bodySource.range(of: "case .notYetRebuilt", range: caseRange.upperBound..<bodySource.endIndex)
        else {
            XCTFail("expected `case .gateScreenTime:` followed by `case .notYetRebuilt` in DebugScreenRouter.body")
            return
        }
        let caseBody = stripComments(bodySource[caseRange.upperBound..<nextCaseRange.lowerBound])
        XCTAssertTrue(caseBody.contains("GateScreenTimeScreen()"))
    }

    /// Shared helper: strip trailing `//` comments per line before a `.contains` check, so a
    /// mutant that leaves old code in a comment still fails the pin (same gap
    /// `testHomeIdleCaseRoutesToTheRealScreen`'s own doc comment documents catching live).
    private func stripComments(_ text: Substring) -> String {
        text.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let commentRange = line.range(of: "//") { return line[line.startIndex..<commentRange.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    // MARK: - 5 · #if DEBUG fence — source scan
    //
    // Reads the checkout's own source (not the built binary), same approach as
    // MiddleDotBanTests.repositoryRoot / LinkFailureCopyTests.sourceFile — duplicated locally
    // rather than shared, since there is no test-utilities target in this project.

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

    /// `DebugScreenRouter.swift` has zero release-path footprint because the type does not
    /// exist outside DEBUG at all: the file's first non-blank/non-comment/non-import line is
    /// `#if DEBUG`, and its last non-blank line is `#endif`.
    func testDebugScreenRouterFileIsEntirelyDebugFenced() throws {
        let source = try Self.sourceFile("Tithe/Debug/DebugScreenRouter.swift")
        let codeLines = source
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && !$0.hasPrefix("//") && !$0.hasPrefix("import ") }
        XCTAssertEqual(codeLines.first, "#if DEBUG")
        XCTAssertEqual(codeLines.last, "#endif")
    }

    /// `ScreenFixtures.swift` — same fence, same reasoning: fixture numbers are launch-arg
    /// calibration data, never real member data, and must never reach Release.
    func testScreenFixturesFileIsEntirelyDebugFenced() throws {
        let source = try Self.sourceFile("Tithe/Debug/ScreenFixtures.swift")
        let codeLines = source
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && !$0.hasPrefix("//") && !$0.hasPrefix("import ") }
        XCTAssertEqual(codeLines.first, "#if DEBUG")
        XCTAssertEqual(codeLines.last, "#endif")
    }

    /// `TitheApp.swift`'s router call site is fenced: the `DebugScreenRouter(node:)`
    /// construction appears inside a `#if DEBUG ... #else ... #endif` block whose `#else`
    /// branch reaches `gatedRootContent` — the same content the DEBUG branch falls back to
    /// when no `-titheScreen` argument is present — unconditionally. A Release build's `Group`
    /// body is therefore exactly `gatedRootContent`, nothing else.
    func testTitheAppRouterCallSiteIsFencedWithAMatchingReleaseFallback() throws {
        let source = try Self.sourceFile("Tithe/TitheApp.swift")
        guard let routerRange = source.range(of: "DebugScreenRouter(node: node)"),
              // The file has several `#if DEBUG` blocks (Crashlytics setup, the funnel
              // telemetry gate, `debugSessionPhaseActive`); find the one immediately
              // enclosing the router construction, not just any earlier one.
              let debugRange = source.range(
                of: "#if DEBUG", options: .backwards, range: source.startIndex..<routerRange.lowerBound
              ),
              let elseRange = source.range(of: "#else", range: routerRange.upperBound..<source.endIndex),
              let endifRange = source.range(of: "#endif", range: elseRange.upperBound..<source.endIndex)
        else {
            XCTFail("expected #if DEBUG ... DebugScreenRouter(node:) ... #else ... #endif in TitheApp.swift")
            return
        }
        // No #endif between the nearest preceding #if DEBUG and the router construction —
        // i.e. that #if DEBUG is genuinely still open when the router is built, not closed
        // and reopened by an unrelated block in between.
        let betweenDebugAndRouter = source[debugRange.upperBound..<routerRange.lowerBound]
        XCTAssertFalse(betweenDebugAndRouter.contains("#endif"),
                        "the #if DEBUG immediately preceding DebugScreenRouter(node:) must still be open there")
        // The #else branch (Release path) must reach `gatedRootContent` with no further
        // `#if DEBUG` between it and the matching #endif — i.e. it is unconditional there.
        let elseBody = source[elseRange.upperBound..<endifRange.lowerBound]
        XCTAssertTrue(elseBody.contains("gatedRootContent"))
        XCTAssertFalse(elseBody.contains("#if"), "the #else (Release) branch must be unconditional")
    }

    /// The router branch CARRIES `habitsService` (Part 1 whole-branch review MEDIUM-2,
    /// controller ruling 2026-09-07). The redesign is reachable only through this
    /// `#if DEBUG` branch, and `RedesignHomeContent.boundHabitsCountLabel` is a habits
    /// value, so Part 2's Home wiring needs the register to be in the router's
    /// environment. Before the ruling this file's sibling comment said the opposite —
    /// that the router "deliberately does NOT receive it" — which would have forced the
    /// first Part 2 wiring task to improvise. Source-scan, deliberately: no router
    /// screen consumes the object today, so nothing at runtime would fail if the
    /// modifier were dropped. This pin is the only thing that would notice.
    func testTitheAppRouterBranchCarriesTheHabitsServiceSeam() throws {
        let source = try Self.sourceFile("Tithe/TitheApp.swift")
        guard let routerRange = source.range(of: "DebugScreenRouter(node: node)"),
              let elseRange = source.range(of: "#else", range: routerRange.upperBound..<source.endIndex)
        else {
            XCTFail("DebugScreenRouter(node:) call site not found in TitheApp.swift")
            return
        }
        // The modifier chain attached to the router construction: everything between the
        // construction and the `#else` that closes the DEBUG branch.
        let routerModifiers = source[routerRange.upperBound..<elseRange.lowerBound]
        XCTAssertTrue(
            routerModifiers.contains(".environmentObject(habitsService)"),
            "the #if DEBUG DebugScreenRouter branch must attach .environmentObject(habitsService) — it is the declared Part 2 Home seam (review MEDIUM-2); the shipped tab shell's own injection is a separate call site and does not reach the router"
        )
    }

    // MARK: - 6 · Screen 37, the live intake (fidelity program Wave 2, Task 2.1; gap D3)
    //
    // Build 33's intake was the pre-redesign screen, and nothing outside the live flow drew it:
    // the router's `startingSchedule` renders only the reveal. `startingScheduleIntake` is its
    // node. It renders the flow type the live container's `.startingSchedule` arm renders, so it
    // follows that arm when 37 is rebuilt. A router picture is still never a comparison picture
    // (DEC-045); the node exists so a router sweep cannot leave 37 out without anyone seeing.

    func testTheLiveIntakeHasItsOwnRouterNode() {
        XCTAssertNotNil(DebugScreenRouter.ScreenNode(rawValue: "startingScheduleIntake"))
        XCTAssertNotEqual(DebugScreenRouter.resolve("startingScheduleIntake"),
                          .notYetRebuilt(nodeId: "startingScheduleIntake"))
        XCTAssertNotEqual(DebugScreenRouter.resolve("startingScheduleIntake"),
                          DebugScreenRouter.resolve("startingSchedule"),
                          "37, the intake, and 38, the reveal, are different screens")
    }

    /// The node draws what the live arm draws. The flow type is read out of the container's own
    /// `.startingSchedule` arm, so this fails the day that arm changes type and the router has
    /// not followed.
    func testTheIntakeNodeRendersTheFlowTheLiveArmRenders() throws {
        let container = Self.withoutLineComments(
            try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift"))
        let armStart = try XCTUnwrap(container.range(of: "case .startingSchedule:"))
        let armEnd = try XCTUnwrap(container.range(of: "case .celebration:", range: armStart.upperBound..<container.endIndex))
        let liveFlow = try XCTUnwrap(Self.firstConstructedType(in: String(container[armStart.upperBound..<armEnd.lowerBound])),
                                     "the live `.startingSchedule` arm constructs no view")

        let router = Self.withoutLineComments(try Self.sourceFile("Tithe/Debug/DebugScreenRouter.swift"))
        let node = try XCTUnwrap(router.range(of: "struct DebugLiveIntakeNode"),
                                 "the intake node's view is gone from the router")
        XCTAssertTrue(router[node.upperBound...].contains("\(liveFlow)("),
                      "the router's intake node must render \(liveFlow), the type the live container renders for screen 37")
    }

    // MARK: - 7 · Every debug seam says what a picture taken with it is
    //
    // DEC-045: a comparison picture comes from the live container. A seam that only chooses WHERE
    // a launch lands leaves the picture a live one. A seam that supplies WHAT is drawn does not,
    // and a picture taken with it must say so. Founder, 2026-10-11: "Some seeds change WHAT a
    // screen draws, not only where the flow starts (the link screens are one case). List every
    // such seed, so no picture taken with one is mistaken for the live flow."
    //
    // These three sets are that list, and the test below fails when a seam is added to the app
    // without being put in one. The readable copy, with what each seam does, is in the fidelity
    // plan (`.planning/plans/2026-10-09-launch-fidelity-program.md`, "Debug seams and what a
    // picture taken with each one is"); `capture-live.sh` labels its pictures from the same
    // three classes, and `testTheCaptureScriptLabelsFromTheSameClasses` holds it to them. A seam is
    // a `-tithe…` launch argument or a `TITHE_…` environment variable, in any of the app's targets.

    /// Chooses where the launch lands, or what is open. Everything drawn still comes from the
    /// sources a member's build reads. Two cautions: a step reached without the answers before
    /// it draws as it does with nothing answered, which a member may never see; and
    /// `-titheSeedOnboarding amount` also sets the figure to the fixture's
    /// (`OnboardingSeed.swift:38`), so that one screen's picture is a seeded one.
    static let positionSeams: Set<String> = [
        "-titheSeedOnboarding", "-titheSeedAuditStep", "-titheSeedSchedule", "-titheSeedFitness",
        "-titheSeedEmailSheet", "-titheTab", "-titheSeedMethodSwitcher", "-titheSeedHomeCoverHidden",
        "TITHE_START_SCREEN",
    ]

    /// Supplies a choice the member would have made on an earlier screen. Live code draws from
    /// it, so the picture is the live flow with a named answer.
    static let answerSeams: Set<String> = [
        "-titheSeedMethod", "-titheSeedAuditPlatforms", "-titheSeedScheduleAnswers", "-titheSeedFitnessUnit",
        "TITHE_START_METHOD",
    ]

    /// Supplies or replaces something a screen draws: a fixture value, a forced state, a faked
    /// outcome, a swapped bridge, an overlay, the pre-redesign container, or the router itself.
    /// A picture taken with one of these is never the live flow.
    static let drawingSeams: Set<String> = [
        // The router, and the seams only the router reads.
        "-titheScreen", "-titheCauseVariant", "-titheSeedConsequence", "-titheSeedEarnBack", "-titheSeedExitPath",
        "-titheSeedFitnessExit", "-titheSeedHomeExitGift", "-titheSeedHomeScrolledToEnd", "-titheSeedLedgerUnreadable",
        "-titheSeedLinkChecking", "-titheSeedNoRecentSession", "-titheSeedOpeningBeat", "-titheSeedPaywallPurchasing",
        "-titheSeedPaywallStore", "-titheSeedPaywallTrial", "-titheSeedSignInError", "-titheSeedSignInWorking",
        "-titheWindowLabel",
        // Onboarding, on the live container: a swapped bridge, a faked outcome or a fixture value.
        "-titheSeedLink", "-titheSeedLinkOutcome", "-titheSeedPaywall", "-titheSeedPaywallOutcome",
        "-titheSeedPermissions", "-titheSeedPermissionsDenied", "-titheSeedPermissionsGrants",
        "-titheSeedAppSelectionSet", "-titheSeedCharityCatalogue", "-titheSeedFitnessDial",
        "-titheSeedScheduleRows", "-titheSeedCelebrationHour",
        // Past onboarding, on the live shell: seeded stores, forced states, fixture values.
        "-titheSeedHome", "-titheSeedHomeAttested", "-titheSeedHomeDebtDays", "-titheSeedHomeNoRedirects",
        "-titheSeedHomeNotice", "-titheSeedHomeUpcoming", "-titheSeedLedgerEmpty", "-titheSeedObligation",
        "-titheSeedSheetChecking", "-titheSeedSheetRefused", "-titheSeedSession", "-titheSeedSessionShieldedCount",
        "-titheSeedStartRefusal", "-titheSeedHealthGate", "-titheSeedTerminal", "-titheSeedShieldPaused",
        "-titheSeedInlineAppName", "-titheSeedTab", "-titheSeedHabits", "-titheSeedSettingsDelete",
        "-titheSeedScheduleBlockNow", "-titheSeedRevokedScreenTime", "-titheSeedReachability",
        "-titheDebugDeliveredTotal",
        // The watch app: a forced Begin state (`TitheWatch/TitheWatchApp.swift`).
        "-titheSeedBeginBlocked",
        // The picture itself, or what the app talks to.
        "-titheShowThirds", "-titheEmulators",
        // Environment: forced phases and states, demo data, and seams only the pre-redesign views read.
        "TITHE_SESSION_PHASE", "TITHE_OBLIGATION_STATE", "TITHE_DEMO_DATA", "TITHE_DONATION_MODE",
        "TITHE_DONATION_PHASE", "TITHE_WITNESS_LAUNCH_EPOCH", "TITHE_AUDIT_STEP", "TITHE_MANIFESTO_START_BEAT",
        "TITHE_SIGNIN_PANE",
    ]

    func testEveryDebugSeamIsClassified() throws {
        let found = try Self.debugSeamsTheAppReads()
        let classes = [Self.positionSeams, Self.answerSeams, Self.drawingSeams]
        let classified = classes.reduce(into: Set<String>()) { $0.formUnion($1) }
        XCTAssertEqual(found.subtracting(classified).sorted(), [],
                       "a debug seam was added without saying what a picture taken with it is: put it in one of the three sets above, in the fidelity plan's list, and in capture-live.sh")
        XCTAssertEqual(classified.subtracting(found).sorted(), [],
                       "these seams are classified here and read by none of the app's targets: remove them from the sets, the plan's list and capture-live.sh")
        XCTAssertEqual(classes.map(\.count).reduce(0, +), classified.count, "a seam is in more than one class")
    }

    /// `capture-live.sh` cannot import these sets, so it carries the launch arguments of the first
    /// two as `case` patterns and labels everything else as seeded. This holds the two copies
    /// together: a seam moved out of `positionSeams` here and left in the script's position list
    /// would be a seeded picture labelled live.
    func testTheCaptureScriptLabelsFromTheSameClasses() throws {
        let script = try Self.sourceFile(".planning/proposals/2026-10-09-onboarding-11-21/capture-live.sh")
        let start = try XCTUnwrap(script.range(of: "classify() {"), "capture-live.sh no longer has a classify function")
        let end = try XCTUnwrap(script.range(of: "\n}\n", range: start.upperBound..<script.endIndex))
        // Each `case` arm that names seams: a line of `-tithe…` patterns ending in `)`.
        let arms: [Set<String>] = script[start.upperBound..<end.lowerBound].split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { $0.hasPrefix("-tithe") && $0.hasSuffix(")") }
            .map { Set($0.dropLast().split(separator: "|").map(String.init)) }
        let launchArguments: (Set<String>) -> Set<String> = { $0.filter { $0.hasPrefix("-") } }
        XCTAssertEqual(arms.count, 4, "expected four arms: the router, position, answers, everything else")
        guard arms.count == 4 else { return }
        XCTAssertEqual(arms[0], ["-titheScreen"], "the script must refuse the router")
        XCTAssertEqual(arms[1], launchArguments(Self.positionSeams), "the script's position list has drifted from `positionSeams`")
        XCTAssertEqual(arms[2], launchArguments(Self.answerSeams), "the script's answers list has drifted from `answerSeams`")
        XCTAssertEqual(arms[3], ["-tithe*"], "every seam the script does not name must be labelled seeded")
    }

    // MARK: Source-scan helpers for sections 6 and 7

    private static func withoutLineComments(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let comment = line.range(of: "//") { return line[line.startIndex..<comment.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    /// `RedesignStartingScheduleFlow` out of `RedesignStartingScheduleFlow(`: the first capitalised
    /// name followed by an opening parenthesis.
    private static func firstConstructedType(in code: String) -> String? {
        guard let construction = code.range(of: #"[A-Z][A-Za-z0-9_]*\("#, options: .regularExpression) else { return nil }
        return String(code[construction].dropLast())
    }

    /// The source folders of every target that ships: the app, the watch app, the widgets and the
    /// three Screen Time extensions.
    private static let appTargetFolders = ["Tithe", "TitheWatch", "TitheWidgets", "DeviceActivityMonitorExtension",
                                           "ShieldActionExtension", "ShieldConfigExtension"]

    /// Every quoted `-tithe…` launch argument and `TITHE_…` environment name in the code of the
    /// app's targets, `Tithe/Debug/` included, comments excluded.
    private static func debugSeamsTheAppReads(from filePath: String = #filePath) throws -> Set<String> {
        var root = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while root.path != "/", !FileManager.default.fileExists(atPath: root.appendingPathComponent("Tithe.xcodeproj").path) {
            root = root.deletingLastPathComponent()
        }
        guard root.path != "/" else { throw SourceScanError.rootNotFound(filePath) }
        let seam = try NSRegularExpression(pattern: #""(-tithe[A-Za-z0-9]+|TITHE_[A-Z0-9_]+)""#)
        var found: Set<String> = []
        for folder in appTargetFolders {
            guard let files = FileManager.default.enumerator(at: root.appendingPathComponent(folder), includingPropertiesForKeys: nil) else {
                throw SourceScanError.rootNotFound(root.appendingPathComponent(folder).path)
            }
            for case let file as URL in files where file.pathExtension == "swift" {
                let code = withoutLineComments(try String(contentsOf: file, encoding: .utf8))
                for match in seam.matches(in: code, range: NSRange(code.startIndex..., in: code)) {
                    if let name = Range(match.range(at: 1), in: code) { found.insert(String(code[name])) }
                }
            }
        }
        return found
    }
}
