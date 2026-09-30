import XCTest
@testable import Tithe

// MARK: - HomeScreensPinTests
//
// Redesign Phase 5 (`_claude_code/screens/05-home.md`). Router-only-boundary
// and copy-discipline pins for the 10 new Home node ids this phase built
// (`RedesignHomeScreen`'s 7 standard-variant states, `HomeSoonScreen`/
// `HomeReclaimedScreen`, `ObPendingScreen`) — the same comment-stripped
// source-scan technique `ConvergencePinTests`/`BranchesPinTests` already
// established (ViewInspector is not a dependency of this project).

final class HomeScreensPinTests: XCTestCase {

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
        while !FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
            let parent = directory.deletingLastPathComponent()
            guard parent.path != directory.path else { throw SourceScanError.rootNotFound(filePath) }
            directory = parent
        }
        return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
    }

    /// Strips `//` line comments and `/* */` block comments so a scan for a
    /// banned identifier never false-positives on a doc comment quoting it
    /// (the exact bug `ConvergencePinTests` caught and fixed in its own
    /// footnote-string test — same helper, reused here).
    private static func codeOnly(_ source: String) -> String {
        var result = ""
        var inBlockComment = false
        for line in source.split(separator: "\n", omittingEmptySubsequences: false) {
            if inBlockComment {
                if let range = line.range(of: "*/") {
                    result += line[range.upperBound...] + "\n"
                    inBlockComment = false
                }
                continue
            }
            var working = String(line)
            if let blockStart = working.range(of: "/*") {
                if let blockEnd = working.range(of: "*/", range: blockStart.upperBound..<working.endIndex) {
                    working.removeSubrange(blockStart.lowerBound..<blockEnd.upperBound)
                } else {
                    working = String(working[working.startIndex..<blockStart.lowerBound])
                    inBlockComment = true
                }
            }
            if let commentRange = working.range(of: "//") {
                working = String(working[working.startIndex..<commentRange.lowerBound])
            }
            result += working + "\n"
        }
        return result
    }

    // MARK: - obDayTen builds on cream, never red (dispatch's own named mutant)

    /// "obDayTen builds on cream never red" — the ten-day alert card is
    /// `TitheColors.cream` (`#FFF6D0`) fill with `TitheColors.espresso` ink,
    /// never `TitheColors.rouge`/`rougeWarm`/`rougeDark`. Source-scan, not
    /// runtime rendering (no ViewInspector in this project) — pins the
    /// `.alert` branch of `RedesignHomeScreen.standingCard` never
    /// references a red token.
    func testObDayTenAlertCardNeverUsesARedToken() throws {
        let raw = try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift")
        let source = Self.codeOnly(raw)
        // DATED CORRECTION 2026-09-15 (fix plan A Task 2, gap-audit row A4): the end anchor was
        // `case .none, .carried, .settled:`. `.carried` left that group when it stopped being
        // `EmptyView()` and became the progress card `05-home.md:44-46` specifies, so the
        // `.alert` branch now ends at `case .carried:` and the group is `case .none, .settled:`.
        // The assertion below is unchanged and still reads the same branch.
        guard let alertStart = source.range(of: "case .alert:"),
              let alertEnd = source.range(of: "case .carried:") else {
            XCTFail("could not locate the standingCard .alert branch")
            return
        }
        let alertBranch = source[alertStart.upperBound..<alertEnd.lowerBound]
        // Step 2, Task 12 (DATED CORRECTION, 2026-09-29): H12's card is the board's solid surface
        // (`HomeCarriedAlertCard`, `TitheDark.tile`), not the retired butter card; the red rule is
        // unchanged, and now also reads the card's own drawing.
        XCTAssertTrue(alertBranch.contains("HomeCarriedAlertCard("), "obDayTen's alert card is the board's")
        XCTAssertFalse(alertBranch.contains("rouge"), "obDayTen's alert card must never reference a rouge/red token")
        guard let card = source.range(of: "struct HomeCarriedAlertCard: View {"),
              let cardEnd = source.range(of: "\n}\n", range: card.upperBound..<source.endIndex) else {
            return XCTFail("could not locate HomeCarriedAlertCard")
        }
        let cardBody = source[card.upperBound..<cardEnd.lowerBound]
        XCTAssertTrue(cardBody.contains("fill(TitheDark.tile)"))
        XCTAssertFalse(cardBody.contains("rouge") || cardBody.contains("TitheDark.red"),
                       "the alert card never reads as a warning: no red")
    }

    // MARK: - Empty modules disappear, never zero-fill

    /// `TitheFactCell.isRendered` already pins "no dash, no $0, no N/A" for
    /// that primitive; this pins the SAME rule for this phase's own
    /// record-sheet modules — `RedesignHomeState.empty`/`.unreadable` never
    /// show the reclaimed record card (`05-home.md`: "No record sheet, no
    /// zeros anywhere").
    func testEmptyAndUnreadableStatesResolveWithNoRecordShown() {
        var i = RedesignHomeInputs()
        i.noHistory = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .empty)

        var j = RedesignHomeInputs()
        j.ledgerUnreadable = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(j), .unreadable)

        // Source pin: `RedesignHomeScreen.showsRecord` excludes exactly
        // these three states, matching `Tithe Tabs.dc.html`'s own
        // `showRecord: hs !== 'shield failure' && hs !== 'empty' && hs !== 'unreadable'`.
        XCTAssertNoThrow(try {
            let raw = try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift")
            let source = Self.codeOnly(raw)
            guard let range = source.range(of: "private var showsRecord: Bool {") else {
                XCTFail("could not locate showsRecord")
                return
            }
            let tail = source[range.upperBound...].prefix(200)
            XCTAssertTrue(tail.contains(".shieldFailure"))
            XCTAssertTrue(tail.contains(".empty"))
            XCTAssertTrue(tail.contains(".unreadable"))
        }())
    }

    // MARK: - Empty's own subtext never zero-fills / never renders for other states

    /// Iteration-1 bug (fixed): the "Your first session starts the count." subtext was nested
    /// INSIDE the bottom-aligned state block, corrupting the CTA's own position.
    ///
    /// Step 2, Task 11 (DATED CORRECTION, 2026-09-29). The board's H10 is one top-anchored column
    /// (`Home Workbench.dc.html`, H10: the headline, the pill, then P-76 at `margin-top:48px` on
    /// the column's `gap:18px`), so the sibling `emptyBelowBlockSub` is gone and P-76 lives in
    /// `emptyBlock`, which only the `.empty` state draws (`stateBlock`'s `case .empty`). It sits
    /// AFTER the pill and the block carries no record card ("no other modules").
    ///
    /// *** NAMED MUTANT `11-empty-sub-sibling`: restore an `emptyBelowBlockSub` sibling; dies. ***
    func testEmptySubtextIsInTheEmptyBlockAfterThePillAndNothingElseFollows() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertFalse(source.contains("emptyBelowBlockSub"), "P-76 is inside the column now")
        let block = try Self.block("private var emptyBlock: some View {", in: source)
        guard let pill = block.range(of: "TithePillButton(Copy.startReclaimingCTA"),
              let sub = block.range(of: "Text(Copy.emptySub)") else {
            return XCTFail("emptyBlock must draw the pill and P-76")
        }
        XCTAssertLessThan(pill.lowerBound, sub.lowerBound, "P-76 sits under the pill")
        XCTAssertTrue(block.contains("style: .glass"), "the board's pill is the glass tone")
        XCTAssertTrue(block.contains(".foregroundStyle(TitheDark.ink60)"), "P-76 is Roman 17 at 60%")
        XCTAssertFalse(block.contains("HomeRecordCard"), "a member with no record has no record card")
        XCTAssertTrue(source.contains("case .empty: emptyBlock"))
        XCTAssertEqual(RedesignHomeScreen.topAnchoredBlockGap(for: .empty) ?? 0, 404 - 58 - 14.4, accuracy: 0.01)
        XCTAssertEqual(RedesignHomeScreen.boardPhotoSlotHeight(for: .empty), 460)
    }

    /// Isolates one `private var x: some View {` body (to its closing brace at the same indent).
    ///
    /// Step 2, Task 12 (Task 11 review): a scan miss FAILS. It threw `XCTSkip`, which reported a
    /// renamed or deleted block as a skipped test, so every pin reading it went quiet exactly when
    /// the code it guards moved.
    private static func block(_ opener: String, in source: String) throws -> String {
        guard let start = source.range(of: opener),
              let end = source.range(of: "\n    }\n", range: start.upperBound..<source.endIndex) else {
            XCTFail("could not isolate \(opener): the block was renamed, moved or deleted, or the scan broke")
            throw ScanMiss(opener: opener)
        }
        return String(source[start.upperBound..<end.lowerBound])
    }

    private struct ScanMiss: Error { let opener: String }

    // MARK: - Step 2, Task 11: H8, H9, H10

    /// H8 (her v2 `H8 Upcoming.jpg`, the board's H8): the Upcoming card carries the 3pt red edge
    /// and a chevron, and tapping it opens the Schedule tab through `viewTerms` (which
    /// `HomeView.redesignActions` answers with `selectTab(.schedule)` when no session runs; that
    /// half is pinned in `RedesignHomeMappingTests`). The record card is inside the column and
    /// carries P-108; the pill is the glass tone; the column is top-anchored at 344pt.
    ///
    /// *** NAMED MUTANTS `11-upcoming-taps-nothing` (`viewTerms()` replaced by `startReclaiming()`
    /// in the card), `11-upcoming-no-edge` (drop `HomeShieldEdge()`), `11-upcoming-plain-pill`
    /// (drop `style: .glass`): each dies on its own assertion. ***
    func testUpcomingCardIsTheBoardsWithTheShieldEdgeAndOpensSchedule() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        // Step 2, Task 12: the card is one shared drawing, `HomeScheduledCard` (H8 and H11); H8's
        // `upcomingCell` hands it `viewTerms`.
        let cell = try Self.block("private var upcomingCell: some View {", in: source)
        XCTAssertTrue(cell.contains("HomeScheduledCard(title: content.upcomingTitle, action: { viewTerms() })"),
                      "the card opens the Schedule tab through viewTerms")
        XCTAssertFalse(cell.contains("startReclaiming()"))
        let card = try Self.block("struct HomeScheduledCard: View {", in: source)
        XCTAssertTrue(card.contains("action()"), "the card calls the action it is given")
        XCTAssertTrue(card.contains(".overlay(alignment: .leading) { HomeShieldEdge() }"), "the 3pt red edge marks scheduled time")
        XCTAssertTrue(card.contains("Image(systemName: \"chevron.right\")"))
        XCTAssertTrue(card.contains("Text(Copy.upcomingLabel)"))
        XCTAssertTrue(source.contains("static let upcomingLabel = \"Upcoming\""), "the label as her v2 draws it (P-116, FINAL, T addendum 39)")
        XCTAssertTrue(card.contains("fill(TitheDark.tile)"), "the board's #2E1F13")
        let block = try Self.block("private var upcomingBlock: some View {", in: source)
        XCTAssertTrue(block.contains("style: .glass"), "the board's pill is the glass tone")
        XCTAssertTrue(block.contains("HomeRecordCard(figure: content.reclaimedThisMonthLabel, comparison: content.recordComparisonLabel)"),
                      "P-108 rides the record card")
        XCTAssertTrue(source.contains("&& state != .upcomingRelevant"), "the shared record card stays out of H8's column")
        XCTAssertEqual(RedesignHomeScreen.topAnchoredBlockGap(for: .upcomingRelevant) ?? 0, 344 - 58 - 14.4, accuracy: 0.01)
        XCTAssertEqual(RedesignHomeScreen.boardPhotoSlotHeight(for: .upcomingRelevant), 400)
    }

    // MARK: - Step 2, Task 12: H11, H11 carried, H12

    /// H11 (her v2 `H11 Idle.jpg`, the board's H11): the date at the shared 58pt; the glass pill;
    /// the carried card under the pill; the record card as the display number with P-108; then
    /// "Where it redirects", the insight line and the Upcoming card, each absent when empty. The
    /// two frames: 420pt slot for idle, 340pt for carried with h11c at its measured -86pt.
    ///
    /// *** NAMED MUTANTS `12-module-always` (drop the `!redirectCells.isEmpty` gate),
    /// `12-record-small` (drop `isDisplay: true`), `12-h11c-centred` (carried offset 0),
    /// `12-plain-pill` (drop `.glass`): each dies on its own assertion. ***
    func test_h11IsTheBoardsColumnWithEveryModuleAbsentWhenEmpty() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeIdleScreen.swift"))
        XCTAssertTrue(source.contains(".padding(.top, RedesignHomeDateHeader.top)"), "the shared 58pt, not 64")
        // Fix round 1: the scroll capture aid lives on the DEBUG router, not on the Release screen.
        XCTAssertFalse(source.contains("opensAtEnd") || source.contains("defaultScrollAnchor"),
                       "no capture parameter on the Release screen")
        let router = Self.codeOnly(try Self.sourceFile("Tithe/Debug/DebugScreenRouter.swift"))
        XCTAssertTrue(router.contains(".defaultScrollAnchor(HomeSeed.scrolledToEnd(arguments: args) ? .bottom : nil)"))
        XCTAssertTrue(source.contains("TithePillButton(Copy.startCTA, style: .glass, haptic: .none, action: startReclaiming)"))
        let hero = try Self.block("private var heroColumn: some View {", in: source)
        XCTAssertTrue(hero.contains("if hasCarriedStanding {\n                HomeCarriedStandingCard("),
                      "the carried card sits under the pill, above the record")
        let record = try Self.block("private var recordSection: some View {", in: source)
        XCTAssertTrue(record.contains("HomeRecordCard(figure: reclaimedValueLabel, comparison: comparisonLabel, isDisplay: true)"))
        XCTAssertTrue(record.contains("if !redirectCells.isEmpty {\n                HomeRedirectsModule(cells: redirectCells)"),
                      "no records, no module")
        XCTAssertTrue(record.contains("if !insightLine.isEmpty {"))
        XCTAssertTrue(record.contains("if !upcomingTitle.isEmpty {\n                HomeScheduledCard(title: upcomingTitle, action: viewUpcoming)"))
        // Fix round 1: the gaps around the sub, measured against the board pictures.
        let idleFrame = HomeIdleScreen.Frame.for(carried: false)
        XCTAssertEqual(idleFrame.photoSlotHeight, 420)
        XCTAssertEqual(idleFrame.photoOffsetY, 0)
        XCTAssertFalse(idleFrame.isCarried)
        XCTAssertEqual(idleFrame.statementToSub, 14.8, accuracy: 0.001)
        XCTAssertEqual(idleFrame.subToPill, 25.9, accuracy: 0.001)
        let carried = HomeIdleScreen.Frame.for(carried: true)
        XCTAssertEqual(carried.photoSlotHeight, 340)
        XCTAssertEqual(carried.photoOffsetY, -86)
        XCTAssertEqual(carried.statementToSub, 13.3, accuracy: 0.001)
        XCTAssertEqual(carried.subToPill, 15.7, accuracy: 0.001)
        XCTAssertEqual(HomeIdleScreen.Metrics.heroOverlap, 57)
        let module = Self.codeOnly(try Self.sourceFile("Tithe/Components/Redesign/HomeRedirectsModule.swift"))
        XCTAssertTrue(module.contains("if !cells.isEmpty {"), "the module draws nothing without cells")
        XCTAssertTrue(module.contains("fill(TitheDark.tile)"), "the solid surface, Tithe reports")
        XCTAssertFalse(module.contains("HomeShieldEdge"), "the red edge marks the shield only, never money")
        XCTAssertFalse(module.contains("chevron"), "derived values, no navigation")
        XCTAssertTrue(module.contains("static var heading: String { CopyBank.Home.redirectsHeading }"),
                      "the existing string, named not re-typed")
    }

    /// The flow hands H11 its live content: P-108, the cells, the insight and the slot.
    func test_h11IsFedItsModulesByTheFlow() throws {
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift"))
        for wire in ["comparisonLabel: content.recordComparisonLabel", "redirectCells: content.redirectCells",
                     "insightLine: content.insightLine", "upcomingTitle: content.upcomingTitle",
                     "viewUpcoming: actions.viewTerms"] {
            XCTAssertTrue(flow.contains(wire), "RedesignHomeFlow does not pass \(wire)")
        }
    }

    /// H12 (the board's `H12 Carried alert.png`): the 340pt slot, the column at 284pt, the
    /// statement and the glass pill; the alert card on the solid surface opens B8 through
    /// `carriedAlertTap` (FD-6 unchanged); the figure splits "3,000" / " steps".
    ///
    /// *** NAMED MUTANT `12-alert-taps-nothing` (the card's action no longer calls
    /// `carriedAlertTap()`): dies. ***
    func test_h12IsTheBoardsAlertCardUnderTheStatement() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        let idle = try Self.block("private var idleBlock: some View {", in: source)
        XCTAssertTrue(idle.contains("statementHeadline(Copy.idleHeadline)"))
        XCTAssertTrue(idle.contains("style: .glass"))
        XCTAssertEqual(RedesignHomeScreen.topAnchoredBlockGap(for: .idle) ?? 0, 284 - 58 - 14.4, accuracy: 0.01)
        XCTAssertEqual(RedesignHomeScreen.boardPhotoSlotHeight(for: .idle), 340)
        guard let alert = source.range(of: "case .alert:") else { return XCTFail("the alert arm is gone") }
        let arm = String(source[alert.upperBound...].prefix(900))
        XCTAssertTrue(arm.contains("HomeCarriedAlertCard("))
        XCTAssertTrue(arm.contains("carriedAlertTap()"), "the card opens B8 as ruled")
        let card = try Self.block("struct HomeCarriedAlertCard: View {", in: source)
        XCTAssertTrue(card.contains("fill(TitheDark.tile)"))
        XCTAssertFalse(card.contains("HomeShieldEdge"))
        // Fix round 1 (controller ruling): H12 draws no record card; the board has none.
        //
        // *** NAMED MUTANT `12f-h12-record` (drop `&& state != .idle` from `showsRecord`): dies. ***
        XCTAssertFalse(idle.contains("HomeRecordCard"))
        guard let shows = source.range(of: "private var showsRecord: Bool {") else { return XCTFail("showsRecord is gone") }
        XCTAssertTrue(source[shows.upperBound...].prefix(400).contains("&& state != .idle"),
                      "H12 draws no record card under the alert card")
        // Fix round 1: the chevron matches the board's 11pt glyph (13pt SF, 0.85pt ink per point).
        XCTAssertEqual(HomeCarriedAlertCard.Metrics.chevronSize, 13)
        XCTAssertEqual(HomeScheduledCard.Metrics.chevronSize, 13)
        XCTAssertTrue(HomeStandingFigure.parts("3,000 steps") == ("3,000", " steps"))
        XCTAssertTrue(HomeStandingFigure.parts("7,000 of 10,000") == ("7,000", " of 10,000"))
        XCTAssertTrue(HomeStandingFigure.parts("12") == ("12", ""))
    }

    /// H9 (the board's `H9 Unreadable.png`, her ruling): framed photograph, the headline, Clarity's
    /// L3 sub reused (one source), and "Try again" as the quiet-tone pill, top-anchored 22pt under
    /// the photograph. History that cannot be read is never drawn as empty: no record card.
    ///
    /// *** NAMED MUTANTS `11-unreadable-own-sub` (a second literal instead of Clarity's line),
    /// `11-unreadable-outline` (`.outlineDark` back on "Try again"): each dies. ***
    func testUnreadableIsTheBoardsWithClaritysSubAndAQuietTryAgain() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        let block = try Self.block("private var unreadableBlock: some View {", in: source)
        XCTAssertTrue(block.contains("Text(Copy.unreadableSub)"))
        XCTAssertTrue(block.contains("TithePillButton(Copy.tryAgainCTA, style: .quietTone, action: tryAgain)"))
        XCTAssertFalse(block.contains("borderAlpha"), "no 0.40 outline: the board draws cream at 8%")
        XCTAssertFalse(block.contains("HomeRecordCard"))
        XCTAssertTrue(source.contains("static var unreadableSub: String { RedesignClarityScreen.Copy.unreadableSub }"),
                      "reused from Clarity's L3, not re-typed")
        XCTAssertEqual(RedesignClarityScreen.Copy.unreadableSub, "Nothing is lost. It just can't be shown yet.")
        XCTAssertEqual(RedesignHomeScreen.topAnchoredBlockGap(for: .unreadable), 22)
        XCTAssertEqual(RedesignHomeScreen.photoTreatment(for: .unreadable), .framed)
    }

    /// H8's capture route (her ruling: "This state needs a debug route before it can be
    /// captured."). `homeUpcoming` resolves, the router draws `.upcomingRelevant` over a fixture
    /// slot, and only that state's fixture carries a scheduled session.
    ///
    /// *** NAMED MUTANT `11-upcoming-fixture-everywhere` (give every state's fixture the slot): the
    /// `.idle` assertion here and `RedesignHomeMappingTests`' default check die. ***
    func testHomeUpcomingIsARoutedCaptureNodeOverAFixtureSlot() throws {
        XCTAssertEqual(DebugScreenRouter.resolve("homeUpcoming"), .homeUpcoming)
        let router = Self.codeOnly(try Self.sourceFile("Tithe/Debug/DebugScreenRouter.swift"))
        guard let arm = router.range(of: "case .homeUpcoming:\n            RedesignHomeScreen(") else {
            return XCTFail("the router must draw homeUpcoming with RedesignHomeScreen")
        }
        XCTAssertTrue(String(router[arm.upperBound...].prefix(200)).contains("state: .upcomingRelevant"))
        let upcoming = ScreenFixtures.homeContent(for: .upcomingRelevant)
        XCTAssertTrue(upcoming.hasUpcoming)
        XCTAssertEqual(upcoming.upcomingTitle, "Tuesday 9:00 AM to 11:00 AM")
        XCTAssertFalse(ScreenFixtures.homeContent(for: .idle).hasUpcoming)
        XCTAssertFalse(upcoming.recordComparisonLabel.isEmpty, "P-108 rides H8's record card")
    }

    // MARK: - TitheTabBar variant table (2026-09-03 primitive-fix round)

    /// `phase5-report.md` §7.1 + code inspection this session (`grep -rn "TitheTabBar(" Tithe/
    /// Screens/Redesign/` before this fix): `RedesignHomeScreen` called no `TitheTabBar` at
    /// all — the 7 standard-variant states' own reference PNGs all show a tab bar, so this was
    /// a real, measurable gap in every one of their diffs. Pins that the fix actually landed:
    /// `RedesignHomeScreen`'s body calls `TitheTabBar(active: .home, style: .standard)`. Named
    /// mutant target: swapping `.standard` for `.commitFlow` (or deleting the call) fails this
    /// — the exact "swap a state's variant -> pin dies" mutant the dispatch named.
    func testHomeScreenNowRendersTheStandardTabBar() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(code.contains("TitheTabBar(active: .home, style: .standard)"))
    }

    /// The Commit-Flow screens (`homeIdle`/`homeSoon`/`homeReclaimed`) keep the ORIGINAL
    /// style — they pass or sit within 0.5% of threshold already (`phase5-report.md` §3);
    /// this fix must not touch their own call sites. `HomeIdleScreen.swift` predates this
    /// fix (Phase 0); `HomeCommitFlowScreens.swift` is Phase 5's own file for `homeSoon`/
    /// `homeReclaimed`. Neither should gain an explicit `.commitFlow` OR a `.standard` — the
    /// default parameter value (`.commitFlow`) is what they already rely on, and adding an
    /// explicit style argument to either would be an unreviewed, out-of-scope behavior change
    /// for screens this fix was not asked to touch.
    ///
    /// Step 2, Task 9 (DATED CORRECTION, 2026-09-29): H4 and H5 are rebuilt to the handoff board,
    /// which draws its one bar (D1, `.standard`) on them as on every Home state, so
    /// `HomeCommitFlowScreens.swift` draws `.standard` on its fixture route now. Step 2, Task 12:
    /// H11 (`HomeIdleScreen`) too; no Home surface draws the Commit Flow bar any more.
    func testCommitFlowHomeScreensDoNotAdoptTheStandardStyle() throws {
        let idle = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeIdleScreen.swift"))
        XCTAssertTrue(idle.contains("TitheTabBar(active: .home, style: .standard)"), "H11 draws the handoff's bar")
        let commit = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeCommitFlowScreens.swift"))
        XCTAssertTrue(commit.contains("TitheTabBar(active: .home, style: .standard)"), "H4 and H5 draw the handoff's bar")
    }

    // MARK: - Router-only boundary: this phase's screens never touch the shipped Home state machine

    /// `05-home.md`: "HomeStateResolver and the shipped HomeView are
    /// untouched." Source-scan across every file this phase added.
    func testPhase5ScreensNeverReferenceTheShippedHomeStateMachine() throws {
        let files = [
            "Tithe/Screens/Redesign/HomeScreen.swift",
            "Tithe/Screens/Redesign/HomeCommitFlowScreens.swift",
            "Tithe/Screens/Redesign/ObPendingScreen.swift",
            "Tithe/Screens/Redesign/RedesignHomeState.swift",
        ]
        for path in files {
            let raw = try Self.sourceFile(path)
            let source = Self.codeOnly(raw)
            XCTAssertFalse(source.contains("HomeStateResolver.resolve"), "\(path) must not call the shipped resolver")
            XCTAssertFalse(source.contains(": HomeView"), "\(path) must not subclass/reference the shipped HomeView type")
        }
    }

    // MARK: - obDayTen content-region clip (2026-09-03 scoped fix round)

    /// `scoreboard-after-primitives.md` item 7 / concern 2: the reclaimed record card was
    /// peeking into frame from behind the tab bar on `obDayTen` (the only standard-variant
    /// state that stacks BOTH the `.alert` standing card and the record card — the two
    /// combined push the record card's top past the tab bar's own top edge). Diagnosed this
    /// session via a direct pixel measurement of `phase5-obDayTen-side-by-side.png`'s
    /// reference panel: no visible content behind the tab bar at all, which rules out "the
    /// prototype draws a real backdrop blur and lets content show through soft" (the shipped
    /// `TitheTabBar.standard` style is already confirmed a flat, non-blurred translucent
    /// color — see that file's own header comment — so any content behind it would show
    /// through sharp, exactly as the un-clipped build did before this fix, not invisible).
    /// Pins that the content column is now clipped to `Metrics.contentRegionHeight` rather
    /// than left unconstrained. Named mutant target: deleting either the `.frame(height:
    /// Metrics.contentRegionHeight...)` line or the `.clipped()` call fails this pin.
    func testHomeScreenContentColumnIsClippedToTheStandardTabBarInset() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(code.contains(".frame(height: Metrics.contentRegionHeight, alignment: .top)"))
        XCTAssertTrue(code.contains(".clipped()"))
    }

    /// Pins the arithmetic itself, not just its presence: `contentRegionHeight` must be
    /// derived as `frameHeight - TitheTabBar.Metrics.height(for: .standard)` — computed from
    /// the tab bar's own existing height constant, not a second hardcoded number that could
    /// silently drift out of sync with it if that style's height ever changes. Named mutant
    /// target: hardcoding `contentRegionHeight` to a literal (e.g. `788`) instead of the
    /// derived expression fails this pin even though the numeric value is unchanged.
    func testContentRegionHeightIsDerivedFromTheStandardTabBarHeightNotALiteral() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(code.contains(
            "static let contentRegionHeight: CGFloat = frameHeight - TitheTabBar.Metrics.height(for: .standard)"
        ))
    }

    /// Break point embedded at `reference/homeFailure.png`'s own measured line break
    /// (`Tithe Tabs.dc.html:198`'s `text-wrap:balance;max-width:300px` — same embedded-`\n`
    /// mechanism as `AuditIntroScreen.Copy.headline`). Named mutant target: dropping the
    /// `\n` back to a single space (the pre-fix string, which SwiftUI's greedy wrap breaks
    /// one word later than the reference) fails this pin.
    func testShieldFailureHeadlineBreaksAtTheReferencesMeasuredPoint() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(code.contains(#"static let failureHeadline = "Screen Time\naccess is off.""#))
    }

    // MARK: - fix6 geometry round (2026-09-03)

    /// `Tithe Tabs.dc.html:783` anchors the standard tab bar `position:absolute;left:0;
    /// bottom:0;height:86px` — its top edge belongs at 874 - 86 = 788pt. Measured on
    /// `build/shots/homeEmpty.png` (1206x2622px @3x) before this fix, the bar's own 1pt top
    /// hairline landed at 778.00pt (96pt above the frame bottom): the
    /// `.frame(maxHeight: .infinity, alignment: .bottom)` overlay this replaces did not
    /// reach the frame's bottom edge, so the whole bar — hairline, glyphs, labels, home
    /// indicator — sat 10pt high on all seven standard-variant screens at once.
    /// `reference/homeEmpty.png` measures 790.00pt in its own 875pt raster, matching the
    /// markup.
    ///
    /// A runtime `GeometryReader` probe on that child, read off
    /// `simctl launch --console-pty` on the pinned simulator, named the cause:
    /// `zstackChildHeight=864.0 safeTop=0.0 safeBottom=10.0 globalY=0.0` — the ZStack's own
    /// `.ignoresSafeArea()` absorbs the top inset but leaves a 10pt BOTTOM inset, so no
    /// amount of bottom ALIGNMENT inside that region can reach 874. Both alignment-only
    /// forms were tried and measured this round and both left the hairline at 778.00pt.
    /// The load-bearing line is therefore `.ignoresSafeArea(edges: .bottom)` on the bar's
    /// own container. After it, the same measurement reads 788.00pt.
    /// Named mutant target: deleting `.ignoresSafeArea(edges: .bottom)` fails this.
    func testStandardTabBarContainerIgnoresTheBottomSafeAreaSoItReachesTheFrameEdge() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        guard let barCall = code.range(of: "TitheTabBar(active: .home, style: .standard)") else {
            XCTFail("could not locate the standard tab bar call site")
            return
        }
        let before = code[code.startIndex..<barCall.lowerBound].suffix(200)
        let after = code[barCall.upperBound...].prefix(200)
        XCTAssertTrue(
            before.contains("Spacer(minLength: 0)"),
            "the standard tab bar must be pushed to the bottom of its container by a Spacer"
        )
        XCTAssertTrue(
            after.contains(".ignoresSafeArea(edges: .bottom)"),
            "without this the container's region ends 10pt short of the frame — see this test's doc comment"
        )
        XCTAssertFalse(
            after.contains(".frame(maxHeight: .infinity, alignment: .bottom)"),
            "the maxHeight-infinity form was measured this round and did not reach the frame bottom"
        )
    }

    /// `Tithe Tabs.dc.html:107-108` draws both `sessionActiveBlock` quiet links
    /// ("View terms" / "End early") as `<button ... style="...padding:10px 0...">`. The
    /// build had no vertical padding on that row, making it 20pt shorter than the
    /// reference's; because the row sits at the bottom of the bottom-aligned
    /// `min-height:472px` column, that 20pt pushed every element above it down by the same
    /// amount. Measured on `reference/homeActive.png` vs `build/shots/homeActive.png`: the
    /// terms-tile value ink to links ink distance was 81.50pt in the reference and 61.00pt
    /// in the build — a 20.50pt shortfall. Named mutant target: setting
    /// `quietLinkVerticalPadding` to 0 (the pre-fix behaviour) fails this.
    ///
    /// Step 2, Task 9 (DATED CORRECTION, 2026-09-29). The retired board's `padding:10px 0` is gone
    /// with it: the handoff board draws H3's links as a plain row under the cells at the column's
    /// `gap:22px`, 28pt apart (`Home Workbench.dc.html`, H3), and her v2 picture puts the links'
    /// ink at 621pt, 25pt under the cells. The row is pinned to the board's numbers instead.
    func testSessionActiveQuietLinksSitAtTheBoardsGap() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertFalse(code.contains("quietLinkVerticalPadding"), "the retired board's row padding is back")
        XCTAssertTrue(code.contains("static let activeModuleGap: CGFloat = 22"))
        XCTAssertTrue(code.contains("static let activeLinkGap: CGFloat = 28"))
        XCTAssertTrue(code.contains("HStack(spacing: Metrics.activeLinkGap) {"))
    }

    /// Step 2, Task 10 (DATED CORRECTION, 2026-09-29). Three pins stood here for the retired
    /// Commit Flow "isMoved" layout: its container offsets (56 + 76, a 26pt inset), its flat gold
    /// eyebrow, and its note's 34ch measure. H6 is now the handoff board's (`Home Workbench.dc.html`,
    /// `data-screen-label="H6 On its way"`) and the founder's v2 `H6 On its way.jpg`, which draw
    /// none of the three: the eyebrow is cream at 60%, the note has no max-width, and the column is
    /// `padding:96px 28px 0;gap:22px` with the pill 20pt above the bar. Pinned to those numbers.
    ///
    /// *** NAMED MUTANTS: `10-h6-gold` (the eyebrow back to `TitheDark.gold`) and `10-h6-skye`
    /// (the pill back to the default `.primary` skye) each die here. ***
    func testObPendingLaysOutTheBoardsColumn() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ObPendingScreen.swift"))
        XCTAssertEqual(ObPendingScreen.Metrics.gutter, 28)
        XCTAssertEqual(ObPendingScreen.Metrics.moduleGap, 22)
        XCTAssertEqual(ObPendingScreen.Metrics.figureGap, 10)
        XCTAssertEqual(ObPendingScreen.Metrics.cellGap, 12)
        XCTAssertEqual(ObPendingScreen.Metrics.cellRadius, 18)
        XCTAssertEqual(ObPendingScreen.Metrics.cellPadding, 18)
        XCTAssertEqual(ObPendingScreen.Metrics.cellLineGap, 6)
        XCTAssertEqual(ObPendingScreen.Metrics.pillBottomMargin, 20)
        XCTAssertEqual(ObPendingScreen.Metrics.framedPhotoTopGap, 24)
        XCTAssertTrue(code.contains("TitheMicroLabel(Copy.eyebrow, variant: .value, tone: .flat, ink: TitheDark.ink60)"),
                      "the board's eyebrow is Futura 12 caps at 60% cream, not the retired gold")
        XCTAssertFalse(code.contains("TitheDark.gold"))
        XCTAssertTrue(code.contains("TithePillButton(Copy.doneCTA, style: .glass, action: done)"),
                      "Done is the board's glass pill")
        XCTAssertTrue(code.contains("HStack(alignment: .top, spacing: Metrics.cellGap) {"),
                      "the two cells sit side by side (`grid-template-columns:1fr 1fr`)")
        XCTAssertFalse(code.contains("noteMaxWidth"), "the board's note has no max-width")
        // The column scrolls, so a large text size never pushes the cells under the pill.
        XCTAssertTrue(code.contains("ScrollView(.vertical, showsIndicators: false)"))
    }

    /// Step 2, Task 10: H7 is the board's (`Home Workbench.dc.html`, H7) — the receded figure at
    /// 85%, the quiet-tone Done (cream 8%, no stroke) in place of the retired 0.40 outline, the
    /// record card inside its own column, top-anchored under the framed photograph.
    ///
    /// *** NAMED MUTANT `10-h7-outline`: the Done back to `.outlineDark`; dies. ***
    func testTransferSettledDrawsTheBoardsH7() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(code.contains("TithePillButton(Copy.doneCTA, style: .quietTone, action: done)"))
        XCTAssertTrue(code.contains(".foregroundStyle(TitheDark.ink85)"))
        XCTAssertEqual(RedesignHomeScreen.topAnchoredBlockGap(for: .transferSettled), 22)
        XCTAssertTrue(code.contains("let lines = Self.settledLines(attested: settledIsAttested, destination: content.destination)"))
        XCTAssertTrue(code.contains("HomeRecordCard(figure: content.reclaimedThisMonthLabel, comparison: content.recordComparisonLabel)"))
    }

    /// U-3 (UX audit 2026-09-20): the active-session Home's "View terms" / "End early" row
    /// draws `.padding(.vertical, Metrics.quietLinkVerticalPadding)` on the ENCLOSING `HStack`
    /// (`HomeScreen.swift`, Row A9) — outside both `Button`s — so it sets the row's own visual
    /// spacing (a measured fix, its own doc comment says so) but does nothing for either
    /// button's individual hit area, which stayed the drawn text's own box: Roman 16 / 1.45 =
    /// 23.2pt (`TitheTypography.LineBox.bodySmall`), the ~23pt the audit measured.
    ///
    /// Fixed with the house's own enlargement idiom (`AuditContentBlocks.ratingPill`):
    /// `.padding(.vertical, 11).contentShape(Rectangle()).contentShape(.accessibility,
    /// Rectangle()).padding(.vertical, -11)` on EACH button's own label, inside the outer
    /// HStack — the padding cancels to net zero before layout, so the enclosing HStack (and
    /// therefore the whole screen at rest) is unchanged; only the tap/VoiceOver region grows,
    /// to 23.2 + 2*11 = 45.2pt.
    ///
    /// *** NAMED MUTANT (U-3-quiet-link-tap-target) — delete the `.padding(.vertical,
    ///     -11)` (or its whole triple) from "View terms"'s label: dies here. ***
    ///
    /// Step 2, Task 9 (DATED CORRECTION, 2026-09-29). H3's links (and H4's "View terms") are the
    /// shared `HomeQuietLink` now: the board's Medium 16 at 70% in its `normal` 19.2pt box
    /// (`LineBox.homeLink`), so the idiom grows by 12.5 either side: 19.2 + 2 x 12.5 = 44.2pt.
    func testActiveSessionQuietLinksReachFortyFourPointTapTargetsWithoutMovingTheirText() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(code.contains("HomeQuietLink(title: Copy.viewTerms, action: viewTerms)"))
        XCTAssertTrue(code.contains("HomeQuietLink(title: Copy.endEarly, action: endEarly)"))
        let commit = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeCommitFlowScreens.swift"))
        XCTAssertTrue(commit.contains("HomeQuietLink(title: RedesignHomeScreen.viewTermsTitle, action: viewTerms)"))

        guard let start = code.range(of: "struct HomeQuietLink: View {") else {
            return XCTFail("HomeQuietLink not found — the scan broke, not the code")
        }
        let link = String(code[start.upperBound...])
        let needles = [".titheLineBox(.homeLink)", ".padding(.vertical, Metrics.hitInset)", ".contentShape(Rectangle())",
                       ".contentShape(.accessibility, Rectangle())", ".padding(.vertical, -Metrics.hitInset)"]
        var searchFrom = link.startIndex
        for needle in needles {
            guard let found = link.range(of: needle, range: searchFrom..<link.endIndex) else {
                return XCTFail("HomeQuietLink lost \(needle), or its order — the 44pt idiom is broken")
            }
            searchFrom = found.upperBound
        }
        let box = TitheTypography.LineBox.homeLink.height
        XCTAssertEqual(box, 19.2, accuracy: 0.001)
        XCTAssertGreaterThanOrEqual(box + 2 * HomeQuietLink.Metrics.hitInset, 44)
    }

    // MARK: - U-12 (UX audit group 3, PROPOSAL 2026-09-20, drawn/staged, not converted)

    /// DATED CORRECTION 2026-09-29 (evening, T addendum 40, the founder's words: "'6 days left to
    /// move it.' appears on the transfer sheet, AND on the H2 card"): fix round 1's ruling B took
    /// the U-12 line off the H2 card; it is back, under the destination line, at the card's own
    /// fine-print rung (16pt bodySmall, 75%), and H2b (the window has passed) does not draw it.
    /// *** NAMED MUTANT `h2days-card`: delete the line from `transferCard`; both pins die. ***
    func testActionOutstandingWindowLineIsGatedAndUsesTheCardsOwnFinePrintRung() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(source.contains("Text(content.outstandingWindowLabel)"), "H2's card draws the days-left line")
        guard let card = source.range(of: "private func transferCard(_ words: TransferCardCopy) -> some View {"),
              let cardEnd = source.range(of: "private var outstandingNoticeModule: some View {"),
              let line = source.range(of: "Text(content.outstandingWindowLabel)", range: card.upperBound..<cardEnd.lowerBound) else {
            return XCTFail("the days-left line is not inside transferCard")
        }
        let cardBody = String(source[card.upperBound..<cardEnd.lowerBound])
        let afterLine = String(source[line.upperBound..<cardEnd.lowerBound].prefix(200))
        XCTAssertTrue(afterLine.contains(".font(TitheTypography.bodySmall)")
                      && afterLine.contains(".foregroundStyle(TitheDark.ink75)"), "16pt at 75%, nothing below 55%")
        XCTAssertLessThan(try XCTUnwrap(cardBody.range(of: "words.destinationLine")).lowerBound,
                          try XCTUnwrap(cardBody.range(of: "Text(content.outstandingWindowLabel)")).lowerBound,
                          "the line sits under the destination line")
    }

    /// H2b: the seven days have passed, so the card does not draw the line (the label would be nil
    /// there anyway; the guard makes the card say so on its own). Also nothing when empty.
    func testLapsedCardDoesNotDrawTheDaysLeftLine() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(source.contains("if !outstandingIsLapsed, !content.outstandingWindowLabel.isEmpty {"),
                      "the line is gated on H2 (not lapsed) and on a non-empty label")
    }

    /// `RedesignHomeMapping.content(_:)` carries the new field through from `Sources`, empty by
    /// default so every existing call site (every fixture, every reference capture) is untouched.
    func test_contentCarriesTheOutstandingWindowLabelThroughAndDefaultsToAbsent() {
        var s = RedesignHomeMapping.Sources(outstandingAmount: 25)
        XCTAssertEqual(RedesignHomeMapping.content(s).outstandingWindowLabel, "", "absent by default")
        s.outstandingWindowLabel = "2 days left to move it."
        XCTAssertEqual(RedesignHomeMapping.content(s).outstandingWindowLabel, "2 days left to move it.")
    }

    // MARK: - The header is the date alone (Playbook chrome, Step 2)

    /// "The header shows only the date. The monogram is removed" (rulings, 2026-09-29). Every Home
    /// surface that draws its own header takes the one `RedesignHomeDateHeader`: Futura 12,
    /// 0.16em, uppercase, no icon, no monogram.
    func test_theHomeHeaderIsTheDateAlone() throws {
        let screen = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertFalse(screen.lowercased().contains("monogram"), "the monogram is removed from HomeScreen")
        XCTAssertFalse(screen.contains("Image(\"TitheIcon\")"), "the header carries no icon")
        guard let start = screen.range(of: "struct RedesignHomeDateHeader: View {") else {
            return XCTFail("could not locate RedesignHomeDateHeader")
        }
        let header = String(screen[start.upperBound...])
        XCTAssertTrue(header.contains(".font(TitheTypography.microValue)"), "Futura 12")
        XCTAssertTrue(header.contains(".tracking(TitheTypography.RedesignTracking.microValue)"), "0.16em")
        XCTAssertTrue(header.contains(".textCase(.uppercase)"))
        for file in ["Tithe/Screens/Redesign/HomeScreen.swift", "Tithe/Screens/Redesign/HomeIdleScreen.swift",
                     "Tithe/Screens/Redesign/HomeCommitFlowScreens.swift"] {
            let src = Self.codeOnly(try Self.sourceFile(file))
            XCTAssertTrue(src.contains("RedesignHomeDateHeader(label: dateLabel)"), "\(file) draws the shared header")
            XCTAssertFalse(src.contains("homeDateLabel"), "\(file) no longer draws its own date text")
        }
    }

    // MARK: - Step 2, Task 6: per-state photography and the framed photo

    /// Every case, by an exhaustive switch: adding a state to `RedesignHomeState` stops compiling
    /// here until the new state has been given a row in the tables below.
    private static let allStates: [RedesignHomeState] = {
        let seed: [RedesignHomeState] = [.shieldFailure, .actionOutstanding, .sessionActive, .startingSoon,
                                         .justReclaimed, .transferPending, .transferSettled,
                                         .upcomingRelevant, .idle, .empty, .unreadable]
        for state in seed {
            switch state {
            case .shieldFailure, .actionOutstanding, .sessionActive, .startingSoon, .justReclaimed,
                 .transferPending, .transferSettled, .upcomingRelevant, .idle, .empty, .unreadable: break
            }
        }
        return seed
    }()

    /// The treatment each state's picture draws (`screenshots/home/*.png`, opened one by one), with
    /// the controller's ruling for H2 and H2b: the v2 screens draw them full-bleed.
    func test_thePhotoTreatmentOfEveryStateFollowsItsPicture() {
        let expected: [(RedesignHomeState, RedesignHomeScreen.PhotoTreatment)] = [
            (.shieldFailure, .none),                                  // H1
            (.actionOutstanding, .fullBleed),                         // H2, H2b (v2 rulings)
            (.sessionActive, .fullBleed),                             // H3
            (.startingSoon, .fullBleed),                              // H4
            (.justReclaimed, .fullBleed),                             // H5
            (.transferPending, .framed),                              // H6
            (.transferSettled, .framed),                              // H7
            (.upcomingRelevant, .fullBleed),                          // H8
            (.unreadable, .framed),                                   // H9
            (.empty, .fullBleed),                                     // H10
            (.idle, .fullBleed),                                      // H11, H12
        ]
        XCTAssertEqual(expected.count, Self.allStates.count, "every state has a treatment row")
        for (state, treatment) in expected {
            XCTAssertEqual(RedesignHomeScreen.photoTreatment(for: state), treatment, "\(state)")
        }
    }

    /// Every state maps to a slot that exists in the catalog; H1 maps to none.
    func test_everyStateNamesAPhotographThatExistsInTheCatalog() {
        for state in Self.allStates {
            let name = RedesignHomeScreen.photoAsset(for: state)
            if state == .shieldFailure {
                XCTAssertNil(name, "H1 carries no photograph")
                XCTAssertEqual(RedesignHomeScreen.photoTreatment(for: state), .none)
                continue
            }
            guard let name else { return XCTFail("\(state) has no photograph") }
            XCTAssertNotNil(UIImage(named: name), "\(state) names \(name), which is not in the catalog")
        }
    }

    /// The slot each state and variant resolves to, and that all thirteen imported slots load.
    func test_theSlotMapNamesTheHandoffSlots() {
        let expected: [(RedesignHomeState, RedesignFitnessStanding, Bool, String)] = [
            (.actionOutstanding, .none, false, "homePhoto-h2"),
            (.actionOutstanding, .none, true, "homePhoto-h2b"),
            (.sessionActive, .none, false, "homePhoto-h3"),
            (.startingSoon, .none, false, "homePhoto-h4"),
            (.justReclaimed, .none, false, "homePhoto-h5"),
            (.transferPending, .none, false, "homePhoto-h6"),
            (.transferSettled, .none, false, "homePhoto-h7"),
            (.upcomingRelevant, .none, false, "homePhoto-h8"),
            (.unreadable, .none, false, "homePhoto-h9"),
            (.empty, .none, false, "homePhoto-h10"),
            (.idle, .none, false, "homePhoto-h11f"),
            (.idle, .carried, false, "homePhoto-h11c"),
            (.idle, .alert, false, "homePhoto-h12"),
        ]
        for (state, standing, lapsed, name) in expected {
            XCTAssertEqual(RedesignHomeScreen.photoAsset(for: state, standing: standing, isLapsed: lapsed), name,
                           "\(state) \(standing) lapsed=\(lapsed)")
        }
        XCTAssertEqual(Set(expected.map { $0.3 }).count, 13, "thirteen distinct slots")
        for (_, _, _, name) in expected {
            XCTAssertNotNil(UIImage(named: name), "\(name) is not in the catalog")
        }
    }

    /// The four Home surfaces that draw a photograph read the slot map, not a fixed asset name,
    /// and the framed component carries the README's numbers.
    func test_theHomeSurfacesReadTheSlotMapAndTheFramedPhotoHoldsItsNumbers() throws {
        for file in ["Tithe/Screens/Redesign/HomeScreen.swift", "Tithe/Screens/Redesign/HomeIdleScreen.swift",
                     "Tithe/Screens/Redesign/HomeCommitFlowScreens.swift", "Tithe/Screens/Redesign/ObPendingScreen.swift"] {
            let src = Self.codeOnly(try Self.sourceFile(file))
            XCTAssertFalse(src.contains("homeStandardGround-default"), "\(file) still reads the single standard photograph")
            XCTAssertFalse(src.contains("homeIdleGround-default"), "\(file) still reads the single idle photograph")
            XCTAssertTrue(src.contains("photoAsset(for:"), "\(file) reads the slot map")
        }
        let screen = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(screen.contains("photoTreatment(for: state) == .fullBleed"),
                      "the full-bleed layer draws only on a full-bleed state")
        XCTAssertTrue(screen.contains("TitheFramedPhoto(assetName: framed, verticalOffset:"), "framed states draw the framed photo")
        let pending = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ObPendingScreen.swift"))
        XCTAssertTrue(pending.contains("TitheFramedPhoto(assetName: Metrics.photoAssetName)"))
        XCTAssertTrue(pending.contains("TitheTabBar(active: .home, style: .standard)"), "H6 draws the standard bar")
        XCTAssertEqual(RedesignHomeScreen.framedPhotoOffset(for: .unreadable), -41, "H9's lamb, measured against its board picture")
        XCTAssertEqual(RedesignHomeScreen.framedPhotoOffset(for: .transferSettled), 0)
        XCTAssertEqual(TitheFramedPhoto.Metrics.height, 150, "README: 150px tall")
        XCTAssertEqual(TitheFramedPhoto.Metrics.radius, 22, "README: radius 22px")
    }

    // MARK: - Step 2, Task 7: H1 and the date header

    /// H1 (`homeFailure`) draws the board's four elements and nothing else: eyebrow, the
    /// statement with its break, P-96, and "Restore access" as the glass pill; no photograph;
    /// top-anchored at the text-led content top; the router routes the node to this state.
    /// *** NAMED MUTANTS: `h1-body` (the P-96 `Text` removed), `h1-pill` (the pill back to the
    /// default blue `.primary`), `h1-anchor` (H1 back in the bottom-aligned 472 region). ***
    func test_h1DrawsTheBoardsFourElements() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        let start = try XCTUnwrap(code.range(of: "private var shieldFailureBlock: some View {"))
        let end = try XCTUnwrap(code.range(of: "private var actionOutstandingBlock", range: start.upperBound..<code.endIndex))
        let block = String(code[start.upperBound..<end.lowerBound])
        let order = ["TitheMicroLabel(Copy.failureEyebrow", "Text(Copy.failureHeadline)",
                     "Text(Copy.failureBody)", "TithePillButton(Copy.failureCTA, style: .glass"]
        var cursor = block.startIndex
        for element in order {
            let hit = try XCTUnwrap(block.range(of: element, range: cursor..<block.endIndex),
                                    "H1 lost (or reordered) \(element)")
            cursor = hit.upperBound
        }
        XCTAssertTrue(block.contains(".foregroundStyle(TitheDark.ink75)"), "P-96 at 75%")
        XCTAssertTrue(block.contains("ink: TitheDark.ink60"), "the eyebrow at 60%, as the board draws it")
        XCTAssertFalse(block.contains("Image("), "H1 has no photograph")
        XCTAssertEqual(RedesignHomeScreen.photoTreatment(for: .shieldFailure), .none)
        XCTAssertNil(RedesignHomeScreen.photoAsset(for: .shieldFailure))
        XCTAssertTrue(code.contains("if state == .shieldFailure {"), "H1 is top-anchored, not in the 472 region")
        XCTAssertTrue(code.contains("static let textLedContentTop: CGFloat = 140"), "Home Workbench.dc.html:56, padding-top 140")
        XCTAssertTrue(code.contains(#"static let failureHeadline = "Screen Time\naccess is off.""#))

        let router = Self.codeOnly(try Self.sourceFile("Tithe/Debug/DebugScreenRouter.swift"))
        let routerBody = try XCTUnwrap(router.range(of: "var body: some View {"))
        let node = try XCTUnwrap(router.range(of: "case .homeFailure:\n", range: routerBody.upperBound..<router.endIndex))
        XCTAssertTrue(router[node.upperBound...].prefix(160).contains("RedesignHomeScreen(\n                state: .shieldFailure"))
    }

    /// The date header sits where the board draws it: `top:58px`, one shared figure for the
    /// standard column and H6 (the old standard `62 + 18` put every state 22pt low).
    /// *** NAMED MUTANTS: `hdr-58` (`RedesignHomeDateHeader.top` back to 80), `hdr-shared` (the
    /// standard column's `headerTop` back to its own literal). ***
    func test_theDateHeaderSitsWhereTheBoardDrawsIt() throws {
        XCTAssertEqual(RedesignHomeDateHeader.top, 58)
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(code.contains("static let headerTop: CGFloat = RedesignHomeDateHeader.top"))
        XCTAssertFalse(code.contains("62 + 18"))
        let pending = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ObPendingScreen.swift"))
        XCTAssertTrue(pending.contains("static let headerTop: CGFloat = RedesignHomeDateHeader.top"))
        // The framed photograph then starts 96pt down, the board's figure (H7, H9): the header's
        // top, its Futura 12 / 1.20 box, and the 24pt gap.
        XCTAssertEqual(RedesignHomeDateHeader.top + TitheTypography.LineBox.microValue.height + 24, 96.4, accuracy: 0.01)
    }

    /// Every Home photo layer is decorative to VoiceOver: without it VoiceOver lands on the
    /// photograph and reads its catalog name ("homePhoto-h11f"). The framed photo carries its own
    /// (`TitheFramedPhoto`). Task 6 review, fixed in Task 7.
    /// *** NAMED MUTANT: `a11y-photo` (`.accessibilityHidden(true)` removed from one site). ***
    func test_everyHomePhotoLayerIsHiddenFromVoiceOver() throws {
        // Step 2, Task 9: H4 and H5 draw their photograph through `HomeBoardPhoto`, which lives in
        // `HomeScreen.swift` and is scanned there; `HomeCommitFlowScreens.swift` draws none itself.
        let commit = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeCommitFlowScreens.swift"))
        XCTAssertTrue(commit.contains("HomeBoardPhoto(assetName: photoAssetName, height: Metrics.photoHeight)"))
        XCTAssertFalse(commit.contains("Image("), "a photograph drawn outside HomeBoardPhoto")
        // Step 2, Task 12: H11 draws its photograph through `HomeBoardPhoto` too.
        let idle = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeIdleScreen.swift"))
        XCTAssertTrue(idle.contains("HomeBoardPhoto(assetName: photoAssetName, height: frame.photoSlotHeight,"))
        XCTAssertFalse(idle.contains("Image("), "a photograph drawn outside HomeBoardPhoto")
        for file in ["Tithe/Screens/Redesign/HomeScreen.swift",
                     "Tithe/Components/Redesign/TitheFramedPhoto.swift"] {
            let code = Self.codeOnly(try Self.sourceFile(file))
            var cursor = code.startIndex
            var sites = 0
            while let image = code.range(of: "Image(name", range: cursor..<code.endIndex)
                    ?? code.range(of: "Image(assetName", range: cursor..<code.endIndex) {
                let window = code[image.upperBound...].prefix(400)
                XCTAssertTrue(window.contains(".accessibilityHidden(true)"),
                              "\(file): a photograph is not hidden from VoiceOver")
                sites += 1
                cursor = image.upperBound
            }
            XCTAssertGreaterThan(sites, 0, "\(file) draws no photograph any more; update this pin")
        }
    }

    /// Each imageset names its handoff source and measured size.
    func test_everyImportedSlotRecordsItsSourceAndSize() throws {
        for slot in ["h2", "h2b", "h3", "h4", "h5", "h6", "h7", "h8", "h9", "h10", "h11c", "h11f", "h12"] {
            let note = try Self.sourceFile("Tithe/Assets.xcassets/homePhoto-\(slot).imageset/SOURCE.md")
            XCTAssertTrue(note.contains("boards/assets/photos/user-\(slot).webp"), "\(slot) names its source")
            XCTAssertNotNil(note.range(of: #"\d+x\d+"#, options: .regularExpression), "\(slot) records its size")
        }
    }

    // MARK: - Step 2, Task 8: H2 and H2b as her v2 (rulings 2026-09-29)

    /// Her H2 and H2b heroes. H2: the reclaimed figure within 120 s (the mapping leaves the label
    /// empty past it), otherwise the record; H2b: the record always. No record: no hero. The
    /// record card sits under the transfer only while the reclaimed figure is the hero.
    ///
    /// *** NAMED MUTANTS: `8-lapsed-reclaimed` (drop `!isLapsed` from the first rule) dies on the
    /// H2b assertion; `8-record-twice` (`showsRecordCardUnderTransfer` true for `.record`) dies on
    /// the record-hero assertion. ***
    func test_h2HeroIsTheReclaimedFigureOnlyForARecentSessionElseTheRecord() {
        typealias S = RedesignHomeScreen
        XCTAssertEqual(S.outstandingHero(reclaimedLabel: "1h 30m", recordLabel: "42h 18m", isLapsed: false), .reclaimed)
        XCTAssertEqual(S.outstandingHero(reclaimedLabel: "", recordLabel: "42h 18m", isLapsed: false), .record,
                       "past 120 s the month's record moves up to become the hero")
        XCTAssertEqual(S.outstandingHero(reclaimedLabel: "1h 30m", recordLabel: "42h 18m", isLapsed: true), .record,
                       "H2b: the hero is the month's record")
        XCTAssertEqual(S.outstandingHero(reclaimedLabel: "", recordLabel: "", isLapsed: false), .none, "no record: the card rises")
        // The v2 photograph: the screen's width from the top, on H2 and H2b only (measured fit).
        XCTAssertTrue(S.photoFitsWidth(for: .actionOutstanding))
        XCTAssertFalse(S.photoFitsWidth(for: .sessionActive), "other states keep their fill until measured")
        XCTAssertEqual(S.photoAsset(for: .actionOutstanding, isLapsed: true), "homePhoto-h2b")
        XCTAssertTrue(S.showsRecordCardUnderTransfer(hero: .reclaimed, recordLabel: "42h 18m"))
        XCTAssertFalse(S.showsRecordCardUnderTransfer(hero: .reclaimed, recordLabel: ""), "no record, no card")
        XCTAssertFalse(S.showsRecordCardUnderTransfer(hero: .record, recordLabel: "42h 18m"), "the record is not stated twice")
        XCTAssertFalse(S.showsRecordCardUnderTransfer(hero: .none, recordLabel: ""))
    }

    /// The card's content per picture. H2: "amount, "to %@" (P-97), "Reclaiming starts again once
    /// you move it." and a "Complete transfer" pill". H2b: "the amount, "to %@", "The 7 days
    /// passed." (Medium), the P-99 body and a "Complete transfer" pill".
    ///
    /// *** NAMED MUTANTS: `8-lapsed-lines` (`firstLine` nil for a lapsed card) dies on the H2b
    /// assertion; `8-h2-body` (the H2 body swapped for P-99) dies on the H2 assertion. ***
    func test_theTransferCardCarriesEachPicturesLines() {
        XCTAssertEqual(
            RedesignHomeScreen.transferCardCopy(isLapsed: false, isGift: false, destination: "Chase Savings"),
            .init(destinationLine: "to Chase Savings", firstLine: nil,
                  body: "Reclaiming starts again once you move it.", cta: "Complete transfer"))
        XCTAssertEqual(
            RedesignHomeScreen.transferCardCopy(isLapsed: true, isGift: false, destination: "Chase Savings"),
            .init(destinationLine: "to Chase Savings", firstLine: "The 7 days passed.",
                  body: "It stays open until you move it or confirm on your word. Reclaiming starts again once it does.",
                  cta: "Complete transfer"))
        XCTAssertEqual(
            RedesignHomeScreen.transferCardCopy(isLapsed: false, isGift: false, destination: DestinationNaming.noAccountFallback)
                .destinationLine,
            "to your financial future")
        // A gift keeps today's gift words; the destination is the cause name from the resolver.
        let gift = RedesignHomeScreen.transferCardCopy(isLapsed: false, isGift: true, destination: "American Red Cross")
        XCTAssertEqual(gift.destinationLine, "to American Red Cross")
        XCTAssertEqual(gift.cta, CopyBank.Obligation.giveCTA)
        // Fix round 1 (finding 3): a gift past its window reads H2b's two lines with the gift CTA.
        let lapsedGift = RedesignHomeScreen.transferCardCopy(isLapsed: true, isGift: true, destination: "American Red Cross")
        XCTAssertEqual(lapsedGift.firstLine, "The 7 days passed.")
        XCTAssertEqual(lapsedGift.body,
                       "It stays open until you move it or confirm on your word. Reclaiming starts again once it does.")
        XCTAssertEqual(lapsedGift.cta, CopyBank.Obligation.giveCTA)
    }

    /// Her H2 rule: ""Start reclaiming" does not show while a transfer is open." H2b: "The old
    /// full-screen headline and the "View details" button are removed." Scanned on the whole
    /// `.actionOutstanding` column (block, hero, card, notice, record card), and on every file
    /// that drew H2b.
    ///
    /// *** NAMED MUTANT `8-start-while-open`: add a `TithePillButton(Copy.startReclaimingCTA, ...)`
    /// to `transferCard`; dies here. ***
    func test_startReclaimingAndViewDetailsAreAbsentWhileATransferIsOpen() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        guard let start = code.range(of: "private var actionOutstandingBlock: some View {"),
              let end = code.range(of: "private var sessionActiveBlock: some View {") else {
            return XCTFail("could not isolate the .actionOutstanding column")
        }
        let column = String(code[start.upperBound..<end.lowerBound])
        XCTAssertTrue(column.contains("transferCard(words)"), "the scan reads the column that draws the card")
        XCTAssertFalse(column.contains("startReclaiming"), "Start reclaiming is drawn while a transfer is open")
        XCTAssertFalse(column.contains("Copy.startReclaimingCTA"))
        for file in ["Tithe/Screens/Redesign/HomeScreen.swift", "Tithe/Screens/Redesign/ObligationScreens.swift",
                     "Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift", "Tithe/Debug/DebugScreenRouter.swift"] {
            let source = Self.codeOnly(try Self.sourceFile(file))
            XCTAssertFalse(source.contains("\"View details\""), "\(file): H2b's View details is back")
            XCTAssertFalse(source.contains("ObLapsedScreen("), "\(file): the full-screen H2b is constructed again")
            XCTAssertFalse(source.contains("hasn\\u{2019}t moved"), "\(file): the old H2b headline is back")
        }
        // The column is top-anchored at the hero's line (her pictures: the figure's ink at 306pt).
        XCTAssertTrue(code.contains("static let outstandingContentTop: CGFloat = 298"))
        XCTAssertTrue(code.contains("static let gutter: CGFloat = 28"), "the handoff's 28pt column")
    }
}
