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
    func testEveryScreenNodeNowResolvesToARealScreenAndNoneToThePlaceholder() {
        var unbuilt: [String] = []
        for node in DebugScreenRouter.ScreenNode.allCases {
            if case .notYetRebuilt = DebugScreenRouter.resolve(node.rawValue) {
                unbuilt.append(node.rawValue)
            }
        }
        XCTAssertEqual(unbuilt, [], "these node ids fell back to the placeholder: \(unbuilt)")
        XCTAssertEqual(DebugScreenRouter.ScreenNode.allCases.count, 105,
                       "the screen universe is `screen-index.json`'s 99 ids plus `appSelectionSet` (FD-19) plus the four permissions states (plan 1b) plus H8's capture route `homeUpcoming` (step 2, Task 11)")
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
        XCTAssertEqual(DebugScreenRouter.ScreenNode.allCases.count, 105)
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
}
