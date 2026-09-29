import XCTest
@testable import Tithe
import SwiftUI

// MARK: - OtherTabsPinTests
//
// Redesign Phase 8 (`_claude_code/screens/08-other-tabs.md`). One pin per line
// of that section's own acceptance list, plus the copy and the router wiring.
// Ground truth `Tithe Tabs.dc.html`; every assertion cites the line it holds.
//
// Named mutants (all run and seen to fail, then restored byte-identical — see
// `phase8-report.md` §Tests):
//   * `TitheDegradedBlock` returning `.takeoverHeadline` for the unreadable
//     states too -> fails `testUnreadableTakeoversAreThirtyPointNotThirtyTwo`.
//   * `RedesignScheduleScreen` rendering the rules row when empty ->
//     fails `testScheduleEmptyOmitsTheRulesRowRatherThanEmptyingIt`.
//   * `Fixture.nameFallback` -> "Anonymous" -> fails `testCommunityNameFallbackIsAMember`.
//   * `TitheTabBar.Metrics.standardInactiveOpacity(for: .tab)` -> the `.home`
//     value -> fails `testTabSurfaceUsesTheNonHomeBranchOfEveryTabBarTernary`.
final class OtherTabsPinTests: XCTestCase {

    // MARK: - 0 · Source scan (added 2026-09-16, copy test Task 2)
    //
    // Seven strings on these four surfaces were CUT by the copy test. A string that no longer
    // exists cannot be asserted through its symbol — for a deleted constant the test would not
    // compile, and for a cut array element the surviving equality alone does not prove the cut
    // word is gone from the file rather than moved to another constant. So every pin the Task 0
    // survey listed is RE-CITED as the same pin pointed the other way: the new value where a
    // constant survives, PLUS the absence of the cut word from this screen's comment-stripped
    // CODE. Comments are stripped for the reason the house scans strip them — every cut is
    // documented at its old site in prose that quotes the cut word verbatim, and a raw scan
    // would fail on the explanation of its own finding.
    //
    // The same helper shape as `HomeScreensPinTests`/`SettingsPinTests`, declared here so this
    // class does not reach into another class's privates.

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

    /// Strips `//` line comments and `/* */` block comments, leaving string literals intact.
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

    /// The three screen files the cuts touched, comment-stripped, each with its own tripwire so
    /// a stripper that ate the file cannot pass an absence pin for the wrong reason.
    private static func clarityCode() throws -> String {
        let code = codeOnly(try sourceFile("Tithe/Screens/Redesign/ClarityScreen.swift"))
        XCTAssertGreaterThan(code.count, 15_000, "ClarityScreen.swift stripped implausibly small")
        XCTAssertTrue(code.contains("private var subTabs: some View {"),
                      "the scan is reading the screen file it thinks it is")
        return code
    }

    private static func scheduleCode() throws -> String {
        let code = codeOnly(try sourceFile("Tithe/Screens/Redesign/ScheduleScreen.swift"))
        XCTAssertGreaterThan(code.count, 10_000, "ScheduleScreen.swift stripped implausibly small")
        // *(DATED CORRECTION 2026-09-16 — copy test, fix round 1, ruling R-C17a.)* The tripwire
        // was `private var viewSegments: some View {`, which is the symbol this round DELETES.
        // Moved to the block immediately below the cut one, so the tripwire still proves the
        // scan is reading the calendar column and cannot itself be satisfied by the thing the
        // absence pins want gone.
        XCTAssertTrue(code.contains("private var dayStrip: some View {"),
                      "the scan is reading the screen file it thinks it is")
        return code
    }

    private static func communityCode() throws -> String {
        let code = codeOnly(try sourceFile("Tithe/Screens/Redesign/CommunityScreen.swift"))
        XCTAssertGreaterThan(code.count, 6_000, "CommunityScreen.swift stripped implausibly small")
        XCTAssertTrue(code.contains("private var header: some View {"),
                      "the scan is reading the screen file it thinks it is")
        return code
    }

    /// The stripper itself, pinned by example — the tripwires above are the floor at the call
    /// site, this is the floor under the tool.
    func testTheCommentStripperKeepsCodeAndDropsProse() {
        let sample = """
        // static let ghost = "Days"
        static let real = "Week"
        /* static let blockGhost = "August" */
        let mid = "kept" // static let trailingGhost = "Sessions"
        """
        let stripped = Self.codeOnly(sample)
        XCTAssertTrue(stripped.contains("static let real = \"Week\""))
        XCTAssertTrue(stripped.contains("let mid = \"kept\""))
        XCTAssertFalse(stripped.contains("Days"))
        XCTAssertFalse(stripped.contains("August"))
        XCTAssertFalse(stripped.contains("Sessions"))
    }

    // MARK: - 1 · The four-state matrix reads differently per tab

    /// 08-other-tabs' first acceptance line: "All four states exist per tab and
    /// read differently; permission != empty != unreadable." Asserted on the
    /// strings themselves, so a copy edit that collapses two states fails here.
    func testEveryDegradedStateCarriesItsOwnHeadlineSubAndAction() {
        let headlines = [
            RedesignScheduleScreen.Copy.permissionHeadline,
            RedesignScheduleScreen.Copy.unreadableHeadline,
            RedesignClarityScreen.Copy.emptyHeadline,
            RedesignClarityScreen.Copy.unreadableHeadline,
        ]
        XCTAssertEqual(Set(headlines).count, headlines.count, "no two degraded states share a headline")

        let subs = [
            RedesignScheduleScreen.Copy.permissionSub,
            RedesignScheduleScreen.Copy.unreadableSub,
            RedesignClarityScreen.Copy.emptySub,
            RedesignClarityScreen.Copy.unreadableSub,
        ]
        XCTAssertEqual(Set(subs).count, subs.count, "no two degraded states share a sub")

        // Permission and empty ask for an action; unreadable offers a retry.
        XCTAssertEqual(RedesignScheduleScreen.Copy.permissionCta, "Allow access")
        XCTAssertEqual(RedesignClarityScreen.Copy.emptyCta, "Start reclaiming")
        XCTAssertEqual(RedesignScheduleScreen.Copy.unreadableCta, "Try again")
        XCTAssertEqual(RedesignClarityScreen.Copy.unreadableCta, "Try again")
    }

    /// `Tithe Tabs.dc.html:340`/`:437` draw the permission and empty takeovers
    /// at Bold **32**; `:349`/`:446` draw the unreadable pair at Bold **30**.
    /// `08-other-tabs.md` says all three degraded states share one 32pt block —
    /// a REPORTED divergence, resolved on the markup (07-DECISIONS §1).
    func testUnreadableTakeoversAreThirtyPointNotThirtyTwo() {
        XCTAssertEqual(TitheTypography.LineBox.takeoverHeadline.size, 32)
        XCTAssertEqual(TitheTypography.LineBox.takeoverHeadline.lineHeight, 1.10, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.LineBox.homeTitleHeadline.size, 30)
        XCTAssertNotEqual(TitheTypography.LineBox.takeoverHeadline.size,
                          TitheTypography.LineBox.homeTitleHeadline.size,
                          "the two takeover sizes must stay distinct")
    }

    /// `:353`/`:450` give the unreadable pill `border:1px solid {{ hairline }};
    /// background:transparent`, where `:344`/`:441` give the other two
    /// `background:{{ ctaBg }}` and no border. "Never merge them."
    ///
    /// RE-POINTED 2026-09-20 (U-1, UX heuristic audit, evaluators D finding 1 / C finding 2):
    /// `lowTopInset` was cut with `.lowTop` (see `testUnreadableStatesClearTheTabBar` below) — the
    /// row that pinned its value (583) is removed, not silently dropped.
    func testUnreadableGetsTheOutlinePillAndTheOthersTheFilledOne() {
        XCTAssertEqual(TitheDegradedBlock.Metrics.gutter, 30)
        XCTAssertEqual(TitheDegradedBlock.Metrics.bottomInset, 48)
        XCTAssertEqual(TitheDegradedBlock.Metrics.headGap, 12)
        XCTAssertEqual(TitheDegradedBlock.Metrics.ctaGap, 28)
        XCTAssertEqual(TitheDegradedBlock.Metrics.headlineMeasure, 300)
        XCTAssertEqual(TitheDegradedBlock.Metrics.subMeasure, 290)
    }

    /// U-1 (2026-09-20 UX heuristic audit, evaluators D finding 1 / C finding 2, severity 3):
    /// the two unreadable states used to anchor `.lowTop` (`.offset(y: 583)`), which put "Try
    /// again" — the member's only recovery control — past the content region's own clip, under
    /// the tab bar and unreachable by scroll. Both call sites, and the type itself, now carry
    /// only the `.bottom` anchor permission/empty already used.
    /// *** NAMED MUTANT (u1-lowtop-restored) — reintroducing a second `Anchor` case and passing
    ///     it at either call site fails the source-scan below. ***
    func testUnreadableStatesClearTheTabBar() throws {
        let schedule = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ScheduleScreen.swift"))
        let clarity = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ClarityScreen.swift"))
        let block = Self.codeOnly(try Self.sourceFile("Tithe/Components/Redesign/TabSurfaceBlocks.swift"))
        for source in [schedule, clarity, block] {
            XCTAssertFalse(source.contains("lowTop"), "the anchor that clipped the unreadable pill is gone")
        }
        XCTAssertTrue(block.contains("enum Anchor {"), "the anchor type itself stays for a future case")
    }

    // MARK: - 2 · Schedule

    /// `:1427`'s `showRules: ss !== 'empty'` and `:1211`'s
    /// `weekEvents = ss === 'empty' ? [] : EVENTS`. Nothing is zero-filled:
    /// there is no "0 sessions" string anywhere in this screen's copy.
    ///
    /// *(Re-pointed 2026-09-14, final review Important 4: these called `showsRules(_:)` /
    /// `weekEvents(_:)` / `agendaRows(_:)`, which answered off `Fixture` while the body
    /// reimplemented the same conditions inline over `content` — a pin on a rule nothing
    /// rendered. They now call the `(state:content:)` functions the body itself routes through.)*
    ///
    /// *** NAMED MUTANTS — `state == .empty ? [] : content.events` → `content.events` (and the
    /// same for the agenda), or `rulesLine` dropping either of its two conditions, die here. ***
    func testScheduleEmptyOmitsTheRulesRowRatherThanEmptyingIt() {
        let fixture = RedesignScheduleContent.fixture
        XCTAssertNil(RedesignScheduleScreen.rulesLine(state: .empty, content: fixture),
                     "the rules row is absent when the schedule is empty, not emptied")
        XCTAssertEqual(RedesignScheduleScreen.rulesLine(state: .normal, content: fixture),
                       RedesignScheduleScreen.Copy.ruleLine, "and present when it is not")
        // The rule's SECOND condition (`:421-426`): no rule sentence, no row — a live board with
        // no enabled schedule has nothing to say and says nothing.
        let noSchedules = RedesignScheduleMapping.content(
            schedules: [], now: Date(), selectedDay: nil, calendarSyncEnabled: false
        )
        XCTAssertNil(noSchedules.ruleLine, "no enabled schedule yields no rule sentence")
        XCTAssertNil(RedesignScheduleScreen.rulesLine(state: .normal, content: noSchedules),
                     "and the row is absent even in the normal state")
        XCTAssertTrue(RedesignScheduleScreen.weekEvents(state: .empty, content: fixture).isEmpty,
                      "an empty schedule draws no event blocks")
        XCTAssertTrue(RedesignScheduleScreen.agendaRows(state: .empty, content: fixture).isEmpty,
                      "and no agenda rows — one 16pt line says so instead")
        XCTAssertEqual(RedesignScheduleScreen.weekEvents(state: .normal, content: fixture).count, 16)
        XCTAssertEqual(RedesignScheduleScreen.agendaRows(state: .normal, content: fixture).count, 4)
        // The rules read `content`, not `Fixture`: a live content yields the live event set.
        XCTAssertTrue(RedesignScheduleScreen.weekEvents(state: .normal, content: noSchedules).isEmpty,
                      "the rule answers off the content the body renders, never off Fixture")
        // No zero-filling anywhere in the copy surface.
        for text in [RedesignScheduleScreen.Copy.nothingScheduled,
                     RedesignScheduleScreen.Copy.ruleLine] {
            XCTAssertFalse(text.contains("0 "), "\(text) must not zero-fill")
        }
    }

    /// `:1421-1422` — the agenda label is a literal, and the count is derived
    /// from the selected day's own events: three of Wednesday's four are
    /// shielded (`:1055-1058`, `c1`/`c2`/`c4` shielded, `c3` not).
    func testScheduleAgendaCountIsDerivedFromTheSourcesOwnEventSet() {
        XCTAssertEqual(RedesignScheduleScreen.Fixture.agendaLabel, "Wednesday 12")
        XCTAssertEqual(RedesignScheduleScreen.Fixture.agendaCount, "3 of 4 shielded")
        XCTAssertEqual(RedesignScheduleScreen.Fixture.agendaRows.count, 4)
        XCTAssertEqual(RedesignScheduleScreen.Fixture.events.count, 16)
    }

    /// `:1071-1076`'s `fmt` — bare time ranges, an en dash with spaces, minutes
    /// only when non-zero. "Bare time ranges only, never 'window'."
    func testScheduleTimesAreBareRangesWithTheSourcesOwnFormatter() {
        XCTAssertEqual(RedesignScheduleScreen.Fixture.fmt(6.5), "6:30 AM")
        XCTAssertEqual(RedesignScheduleScreen.Fixture.fmt(9.5), "9:30 AM")
        XCTAssertEqual(RedesignScheduleScreen.Fixture.fmt(11.5), "11:30 AM")
        XCTAssertEqual(RedesignScheduleScreen.Fixture.fmt(14), "2 PM")
        XCTAssertEqual(RedesignScheduleScreen.Fixture.fmt(12), "12 PM")
        XCTAssertEqual(RedesignScheduleScreen.Fixture.agendaRows[0].time, "6:30 AM – 7:30 AM")
        XCTAssertEqual(RedesignScheduleScreen.Fixture.agendaRows[1].time, "9:30 AM – 11:30 AM")
    }

    // MARK: - 3 · Clarity

    /// 08-other-tabs: "Clarity's month bars leave a blank track for a monthless
    /// month." `:1456`'s `Math.max(h, 4)` and `fill: h ? '#A8C8E6' : t.trackBg`
    /// — a zero day is a 4pt TRACK, never a zero-height bar and never a filled
    /// stub. Two of the seven days are zero.
    func testClarityZeroDayIsABlankTrackNotAZeroBar() {
        let bars = RedesignClarityScreen.Fixture.bars
        XCTAssertEqual(bars.count, 7)
        XCTAssertEqual(bars.map(\.day).joined(), "SMTWTFS")
        XCTAssertEqual(bars.filter { $0.height == 0 }.count, 2, "Monday and Thursday carry no time")
        XCTAssertEqual(RedesignClarityScreen.Metrics.barMinHeight, 4,
                       "a zero day still draws a 4pt track")
    }

    /// 08-other-tabs: "Standard track appears only under Time + Month."
    /// `:1462`'s `showStandard: lens === 'time' && scope === 'month'`, and
    /// `:1103`'s initial `scope` is `'all'` — so `clarNormal` shows no track,
    /// which is the acceptance line satisfied rather than skipped.
    ///
    /// *(RE-CITED 2026-09-16 — copy test, Task 2, finding 33.)* The month scope chip is cut
    /// (`Copy.scopes`), and the predicate carried the same literal a second time. This test
    /// asserted `showsStandardTrack(lens: "Time", scope: "August") == true`: the rule it held is
    /// gone with the chip, so the pin is re-cited the other way — the predicate is false for
    /// EVERY input, including the month arguments it used to answer true for, and the literal is
    /// absent from the screen's comment-stripped code. The acceptance line ("the standard track
    /// is absent at the all-time scope") is unchanged and still held; what changed is that it is
    /// now absent at every scope the surface can carry.
    func testClarityStandardTrackIsAbsentAtTheAllTimeScope() throws {
        XCTAssertEqual(RedesignClarityScreen.Copy.activeLens, "Time")
        XCTAssertEqual(RedesignClarityScreen.Copy.activeScope, "All time")
        // *(Re-pointed 2026-09-14, final review Important 4: this read a no-argument
        // `showsStandardTrack` that answered off `Copy` while the body called the two-argument
        // form over `content`. The overload is deleted; the pin supplies the literals itself.)*
        XCTAssertFalse(RedesignClarityScreen.showsStandardTrack(lens: RedesignClarityScreen.Copy.activeLens,
                                                               scope: RedesignClarityScreen.Copy.activeScope),
                       "the standard track belongs to the Month scope only")
        // And through the content the body actually hands it — the same answer.
        XCTAssertFalse(RedesignClarityScreen.showsStandardTrack(lens: RedesignClarityContent.fixture.lens,
                                                               scope: RedesignClarityContent.fixture.scope),
                       "the body's own inputs give the same answer as the node's literals")
        // The derivation itself, over the arguments that used to reach the month arm, so the pin
        // proves the rule and not merely this capture's state.
        XCTAssertFalse(RedesignClarityScreen.showsStandardTrack(lens: "Time", scope: "August"),
                       "the month arm is cut with the chip that named it — no input reaches it")
        XCTAssertFalse(RedesignClarityScreen.showsStandardTrack(lens: "Sessions", scope: "August"))
        XCTAssertFalse(RedesignClarityScreen.showsStandardTrack(lens: "Time", scope: "All time"))
        // And the literal itself is gone from the file, not merely unreachable: a predicate that
        // still compared against it would pass the three assertions above only by accident.
        let clarity = try Self.clarityCode()
        XCTAssertFalse(clarity.contains("\"August\""),
                       "the month scope's literal is cut from ClarityScreen.swift")
        XCTAssertTrue(clarity.contains("static func showsStandardTrack(lens: String, scope: String) -> Bool {"),
                      "the predicate itself is kept, so this absence pin has something to be absent from")
    }

    /// The brand law's fixed order, and `:1489-1493`'s own. Never reordered.
    func testClaritySplitsAreFutureThenFitnessThenPhilanthropy() {
        XCTAssertEqual(RedesignClarityScreen.Fixture.splits.map(\.label),
                       ["Future", "Fitness", "Philanthropy"])
        XCTAssertEqual(RedesignClarityScreen.Fixture.splits.map(\.value), ["54h", "41h", "31h"])
    }

    // MARK: - 4 · Community

    /// 08-other-tabs: "Community shows no counts, ranks, or leaderboards of any
    /// kind." The presence figure is the ONLY numeral on the surface, and it
    /// counts people present, not anyone's score. No feed item carries a
    /// number, a rank, or a reaction count.
    func testCommunityCarriesNoScoreRankOrReactionCount() {
        XCTAssertEqual(RedesignCommunityScreen.Fixture.presenceCount, "3")
        for item in RedesignCommunityScreen.Fixture.items {
            XCTAssertFalse(item.line.contains(where: \.isNumber),
                           "a feed line must not carry a figure: \(item.line)")
            XCTAssertFalse(item.member?.contains(where: \.isNumber) ?? false)
        }
        for banned in ["rank", "score", "leaderboard", "streak", "#1", "points"] {
            let surface = (RedesignCommunityScreen.Fixture.items.map(\.line)
                           + [RedesignCommunityScreen.Copy.headline,
                              RedesignCommunityScreen.Copy.quietHeadline,
                              RedesignCommunityScreen.Copy.quietSub,
                              RedesignCommunityScreen.Copy.presenceCaption,
                              RedesignCommunityScreen.Copy.shareLine]).joined(separator: " ").lowercased()
            XCTAssertFalse(surface.contains(banned), "\(banned) has no place on this surface")
        }
    }

    /// FD-8, 07-DECISIONS §6: "A member" is the confirmed fallback, sentence
    /// cased. No handle, no initial, no "Anonymous", no avatar glyph.
    func testCommunityNameFallbackIsAMember() {
        XCTAssertEqual(RedesignCommunityScreen.Fixture.nameFallback, "A member")
        XCTAssertEqual(RedesignCommunityScreen.Fixture.displayName(nil), "A member")
        XCTAssertEqual(RedesignCommunityScreen.Fixture.displayName(""), "A member")
        XCTAssertEqual(RedesignCommunityScreen.Fixture.displayName("Nadia"), "Nadia")
    }

    /// `:1552`'s `feed: quiet ? [] : [...]` — the quiet state's feed is EMPTY
    /// and nothing stands in for it.
    func testCommunityQuietShowsNoFeedAndNoStandIn() {
        // *(Re-pointed 2026-09-14, final review Important 4: `feedItems(_:)` answered off
        // `Fixture` while the body reimplemented the rule inline over `content`. One function
        // now, `(state:content:)`, called by both.)*
        //
        // *** NAMED MUTANT — `state == .quiet ? [] : content.items` → `content.items` dies here. ***
        let fixture = RedesignCommunityContent.fixture
        XCTAssertTrue(RedesignCommunityScreen.feedItems(state: .quiet, content: fixture).isEmpty,
                      "the quiet state shows no feed item")
        XCTAssertEqual(RedesignCommunityScreen.feedItems(state: .normal, content: fixture).count, 3)
        // The rule answers off `content`, not `Fixture`: an empty live feed draws nothing.
        let emptyContent = RedesignCommunityContent(presenceCount: nil, items: [])
        XCTAssertTrue(RedesignCommunityScreen.feedItems(state: .normal, content: emptyContent).isEmpty)
        XCTAssertEqual(RedesignCommunityScreen.headline(.quiet), "Quiet, so far.")
        XCTAssertEqual(RedesignCommunityScreen.headline(.normal), "Members, this week.")
        XCTAssertEqual(RedesignCommunityScreen.sub(.quiet), "What members share lands here.")
        XCTAssertNil(RedesignCommunityScreen.sub(.normal),
                     "only the quiet state carries a sub line")
    }

    // MARK: - 5 · Shell

    /// 08-other-tabs' last acceptance line, plus the four `tab === 'home'`
    /// ternaries these nine nodes take the OTHER branch of
    /// (`Tithe Tabs.dc.html:1207`, `:1275-1277`, resolving through
    /// `THEME.espresso` at `:1021-1026`).
    func testTabSurfaceUsesTheNonHomeBranchOfEveryTabBarTernary() {
        XCTAssertEqual(TitheTabBar.Metrics.standardInactiveOpacity(for: .tab), 0.66, accuracy: 0.0001)
        // handoff: no hairlines (Playbook), the founder's D1 ruling, 2026-09-29; was 0.15
        XCTAssertEqual(TitheTabBar.Metrics.hairlineOpacity(for: .tab), 0, accuracy: 0.0001)
        XCTAssertEqual(TitheTabBar.Metrics.standardBackgroundOpacity(for: .tab), 0.94, accuracy: 0.0001)
        XCTAssertEqual(TitheTabBar.Metrics.indicatorOpacity(for: .standard, surface: .tab), 0.36, accuracy: 0.0001)
        // …and leaves the Home branch exactly as Phase 5 shipped it.
        XCTAssertEqual(TitheTabBar.Metrics.standardInactiveOpacity(for: .home), 0.70, accuracy: 0.0001)
        XCTAssertEqual(TitheTabBar.Metrics.standardBackgroundOpacity(for: .home), 0.86, accuracy: 0.0001)
        // The bar's label rung stays Futura-free: 12pt Neue Haas Medium.
        XCTAssertEqual(TitheTypography.LineBox.tabLabel.face, TitheTypography.Face.medium)
    }

    /// `Tithe Tabs.dc.html:55` — the content region is `top:62px` to
    /// `bottom:86px`, and the 86 is the standard tab bar's own height, so the
    /// two cannot drift apart.
    func testTabSurfaceContentRegionIsTheFrameLessTheTabBar() {
        XCTAssertEqual(TitheTabSurfaceMetrics.contentRegionTop, 62)
        XCTAssertEqual(TitheTabSurfaceMetrics.frameHeight, 874)
        XCTAssertEqual(TitheTabSurfaceMetrics.contentRegionHeight, 874 - 62 - 86)
        XCTAssertEqual(TitheTabBar.Metrics.height(for: .standard), 86)
    }

    /// The active tab per node — one of `08-other-tabs`' own structural facts,
    /// derived in the source at `Tithe Prototype.dc.html:820`
    /// (`node.startsWith('sched') ? 'calendar' : startsWith('clar') ?
    /// 'clarity' : startsWith('comm') ? 'community' : …`).
    func testEachNodeLightsItsOwnTab() {
        let expected: [String: TitheTabBar.Tab] = [
            "schedNormal": .schedule, "schedEmpty": .schedule,
            "schedPerm": .schedule, "schedUnread": .schedule,
            "clarNormal": .clarity, "clarEmpty": .clarity, "clarUnread": .clarity,
            "commNormal": .community, "commQuiet": .community,
        ]
        for (node, tab) in expected {
            let actual: TitheTabBar.Tab
            switch node.prefix(4) {
            case "sche": actual = RedesignScheduleScreen.activeTab
            case "clar": actual = RedesignClarityScreen.activeTab
            default: actual = RedesignCommunityScreen.activeTab
            }
            XCTAssertEqual(actual, tab, "\(node) must light the \(tab.rawValue) tab")
        }
        // All five tabs exist and the three Phase 8 ones are distinct.
        XCTAssertEqual(TitheTabBar.Tab.allCases.count, 5)
        XCTAssertEqual(Set([RedesignScheduleScreen.activeTab,
                            RedesignClarityScreen.activeTab,
                            RedesignCommunityScreen.activeTab]).count, 3)
    }

    private func scheduleState(_ node: String) -> RedesignScheduleScreen.State {
        switch node {
        case "schedEmpty": return .empty
        case "schedPerm": return .permission
        case "schedUnread": return .unreadable
        default: return .normal
        }
    }

    private func clarityState(_ node: String) -> RedesignClarityScreen.State {
        switch node {
        case "clarEmpty": return .empty
        case "clarUnread": return .unreadable
        default: return .normal
        }
    }

    // MARK: - 6 · Copy and voice

    /// Every member-facing string on the nine screens, checked against the
    /// house copy law: no banned word, no "window", no em dash, no exclamation
    /// point, no emoji, no middle dot.
    ///
    /// Embedded `\n` is stripped first: two headlines carry a break at the
    /// reference's own measured wrap point (`ProblemScreen`'s precedent), which
    /// is a layout decision and leaves the words byte-identical.
    func testEveryPhaseEightStringObeysTheCopyLaw() {
        let banned = ["failure", "punishment", "fine", "streak", "discipline", "guilt", "owed", "window"]
        for raw in Self.allStrings {
            let text = raw.replacingOccurrences(of: "\n", with: " ")
            for word in banned {
                XCTAssertFalse(text.lowercased().contains(word), "\"\(text)\" carries a banned word: \(word)")
            }
            XCTAssertFalse(text.contains("—"), "no em dash: \(text)")
            XCTAssertFalse(text.contains("!"), "no exclamation point: \(text)")
            XCTAssertFalse(text.contains("·"), "no middle-dot separator: \(text)")
            XCTAssertFalse(text.unicodeScalars.contains { $0.properties.isEmoji && $0.value > 0x238C },
                           "no emoji: \(text)")
        }
    }

    /// The strings, byte for byte against `Tithe Tabs.dc.html`. Two carry an
    /// embedded break; both are asserted with the break removed AND with it in
    /// place, so neither the words nor the break can drift unnoticed.
    ///
    /// *(RE-CITED 2026-09-16 — copy test, Task 2, findings 31, 32, 34, 35, 36, 42.)* Six labels
    /// that named views with nothing behind them, and one eyebrow that repeated its own screen's
    /// headline, are cut. Each pin that asserted one is re-cited in place: the surviving
    /// constant's NEW value, plus the cut word's absence from that screen's comment-stripped
    /// code, in this same function so the two can never drift apart.
    func testEveryPhaseEightStringIsByteIdenticalToTheMarkup() throws {
        XCTAssertEqual(RedesignScheduleScreen.Copy.title, "Schedule")
        XCTAssertEqual(RedesignScheduleScreen.Copy.month, "August")
        XCTAssertEqual(RedesignScheduleScreen.Copy.source, "Google Calendar")
        let schedule = try Self.scheduleCode()
        // *(RE-CITED 2026-09-16 — copy test, fix round 1, ruling R-C17a.)* Task 2 left
        // `Copy.views == ["Week"]` and `Copy.views == [Copy.selectedView]` here, pinning the one
        // surviving segment as the selected one. Both constants are now GONE with the control:
        // one segment's fill is the screen ground, so a one-option track read as an empty text
        // field. What replaces the two equalities is the absence of the whole control, asserted
        // four ways on the comment-stripped file — the labels, the view that drew them, its
        // track and its geometry — so the control cannot come back in pieces.
        XCTAssertFalse(schedule.contains("\"Day\""), "the Day segment is cut")
        XCTAssertFalse(schedule.contains("\"Month\""), "the Month segment is cut")
        XCTAssertFalse(schedule.contains("\"Week\""),
                       "the last segment label is cut with the control (R-C17a) — the week grid "
                       + "states its own span")
        XCTAssertFalse(schedule.contains("viewSegments"),
                       "the one-option segmented control is back (R-C17a)")
        XCTAssertFalse(schedule.contains("selectedView"),
                       "the selection constant is back, which means a control reads it (R-C17a)")
        XCTAssertFalse(schedule.contains("segmentTrackRadius"),
                       "the segmented track's geometry is back (R-C17a) — the chrome went with "
                       + "the labels, not after them")
        // And the two blocks the cut left to speak for themselves are still there: an absence
        // pin that passes because the screen was emptied is not a pass.
        XCTAssertTrue(schedule.contains("private var dayStrip: some View {"),
                      "the day strip is gone too — the segment cut ate the header")
        XCTAssertTrue(schedule.contains("private var weekGrid: some View {"),
                      "the week grid is gone — it is what the cut control was relying on to "
                      + "state the span")
        XCTAssertEqual(RedesignScheduleScreen.Copy.nothingScheduled, "Nothing scheduled.")
        XCTAssertEqual(RedesignScheduleScreen.Copy.ruleLine,
                       "Morning routine, Deep work and Gym are shielded automatically, every week.")
        XCTAssertEqual(RedesignScheduleScreen.Copy.permissionHeadline.replacingOccurrences(of: "\n", with: " "),
                       "Calendar access is off.")
        XCTAssertEqual(RedesignScheduleScreen.Copy.permissionHeadline, "Calendar access\nis off.")
        XCTAssertEqual(RedesignScheduleScreen.Copy.permissionSub,
                       "Tithe needs calendar access to shield your events.")
        XCTAssertEqual(RedesignScheduleScreen.Copy.unreadableHeadline,
                       "We can't read your calendar right now.")
        XCTAssertEqual(RedesignScheduleScreen.Copy.unreadableSub,
                       "Your events aren't shown. Nothing is changed.")

        XCTAssertEqual(RedesignClarityScreen.Copy.subTabs, ["The record"])
        XCTAssertEqual(RedesignClarityScreen.Copy.scopes, ["All time"])
        XCTAssertEqual(RedesignClarityScreen.Copy.lenses, ["Time"])
        // Each surviving row is the ACTIVE label of its control and nothing else.
        XCTAssertEqual(RedesignClarityScreen.Copy.subTabs, [RedesignClarityScreen.Copy.activeSubTab])
        XCTAssertEqual(RedesignClarityScreen.Copy.scopes, [RedesignClarityScreen.Copy.activeScope])
        XCTAssertEqual(RedesignClarityScreen.Copy.lenses, [RedesignClarityScreen.Copy.activeLens])
        let clarity = try Self.clarityCode()
        XCTAssertFalse(clarity.contains("\"Days\""), "the inactive sub-tab is cut")
        XCTAssertFalse(clarity.contains("\"August\""), "the inactive scope is cut")
        XCTAssertFalse(clarity.contains("\"Sessions\""), "the inactive lens is cut")
        XCTAssertEqual(RedesignClarityScreen.Copy.figure, "186h 40m")
        XCTAssertEqual(RedesignClarityScreen.Copy.figureCaption, "reclaimed all time")
        XCTAssertEqual(RedesignClarityScreen.Copy.whereItWent, "Where it went")
        XCTAssertEqual(RedesignClarityScreen.Copy.emptyHeadline, "Your first session starts the record.")
        XCTAssertEqual(RedesignClarityScreen.Copy.emptySub,
                       "What you reclaim, and where it goes, will show here.")
        XCTAssertEqual(RedesignClarityScreen.Copy.unreadableHeadline,
                       "We can't read your Tithe history right now.")
        XCTAssertEqual(RedesignClarityScreen.Copy.unreadableSub,
                       "Nothing is lost. It just can't be shown yet.")

        // `Copy.eyebrow` is DELETED (finding 42), so it cannot be asserted through its symbol —
        // the test would not compile. The pin is re-cited as the pair the house pattern uses:
        // the identifier absent from the screen's comment-stripped code, and the sentence with
        // it. The headline it repeated is asserted on the next line, in this same function, so a
        // future edit cannot cut the survivor and leave this reading green.
        let community = try Self.communityCode()
        XCTAssertFalse(community.contains("eyebrow"),
                       "no constant, no call site: the eyebrow is gone from the code, not emptied")
        XCTAssertFalse(community.contains("\"This week\""), "and so is its sentence")
        XCTAssertEqual(RedesignCommunityScreen.Copy.headline, "Members, this week.")
        XCTAssertEqual(RedesignCommunityScreen.Copy.quietHeadline, "Quiet, so far.")
        XCTAssertEqual(RedesignCommunityScreen.Copy.quietSub, "What members share lands here.")
        XCTAssertEqual(RedesignCommunityScreen.Copy.presenceCaption, "reclaiming right now")
        XCTAssertEqual(RedesignCommunityScreen.Copy.shareLine, "Show where yours went.")
        XCTAssertEqual(RedesignCommunityScreen.Copy.shareTag, "Share")
        XCTAssertEqual(RedesignCommunityScreen.Fixture.items.map(\.line), [
            "Six mornings off the feed, and the court by seven.",
            "The hour before anyone else is awake goes to the page now.",
            "Kept every session this week. Not one of them was easy.",
        ])
        XCTAssertEqual(RedesignCommunityScreen.Fixture.items.compactMap(\.member),
                       ["Nadia", "Theo", "Ines"])
    }

    private static let allStrings: [String] = {
        var out: [String] = [
            RedesignScheduleScreen.Copy.title, RedesignScheduleScreen.Copy.month,
            RedesignScheduleScreen.Copy.source, RedesignScheduleScreen.Copy.nothingScheduled,
            RedesignScheduleScreen.Copy.rulesTag, RedesignScheduleScreen.Copy.ruleLine,
            RedesignScheduleScreen.Copy.permissionHeadline, RedesignScheduleScreen.Copy.permissionSub,
            RedesignScheduleScreen.Copy.permissionCta, RedesignScheduleScreen.Copy.unreadableHeadline,
            RedesignScheduleScreen.Copy.unreadableSub, RedesignScheduleScreen.Copy.unreadableCta,
            RedesignClarityScreen.Copy.figure, RedesignClarityScreen.Copy.figureCaption,
            RedesignClarityScreen.Copy.whereItWent, RedesignClarityScreen.Copy.emptyHeadline,
            RedesignClarityScreen.Copy.emptySub, RedesignClarityScreen.Copy.emptyCta,
            RedesignClarityScreen.Copy.unreadableHeadline, RedesignClarityScreen.Copy.unreadableSub,
            RedesignClarityScreen.Copy.unreadableCta,
            // `Copy.eyebrow` was here; deleted 2026-09-16 (copy test, Task 2, finding 42). This
            // is a banned-word / punctuation sweep, so dropping a string that no longer exists
            // neither weakens nor strengthens it.
            RedesignCommunityScreen.Copy.headline,
            RedesignCommunityScreen.Copy.quietHeadline, RedesignCommunityScreen.Copy.quietSub,
            RedesignCommunityScreen.Copy.presenceCaption, RedesignCommunityScreen.Copy.shareLine,
            RedesignCommunityScreen.Copy.shareTag, RedesignCommunityScreen.Fixture.nameFallback,
        ]
        // `Copy.views` was here; deleted 2026-09-16 (copy test, fix round 1, ruling R-C17a) with
        // the segmented control that drew it. Same reasoning as `Copy.eyebrow` above: this is a
        // banned-word / punctuation sweep, and dropping a string that no longer exists neither
        // weakens nor strengthens it.
        out += RedesignClarityScreen.Copy.subTabs
        out += RedesignClarityScreen.Copy.scopes
        out += RedesignClarityScreen.Copy.lenses
        out += RedesignScheduleScreen.Fixture.agendaRows.map(\.title)
        out += RedesignScheduleScreen.Fixture.agendaRows.map(\.state)
        out += RedesignClarityScreen.Fixture.splits.map(\.label)
        out += RedesignClarityScreen.Fixture.stats.map(\.label)
        out += RedesignCommunityScreen.Fixture.items.map(\.line)
        return out
    }()
}
