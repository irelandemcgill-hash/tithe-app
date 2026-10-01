import XCTest
@testable import Tithe

// MARK: - RedesignTabsFlowPinTests
//
// Other tabs plan (2026-09-13), Task 2 (G1-G5, G8, G9, G17, G21, G22; rulings T1, T2, T4, T5, T8,
// T9, and the controller's R-a to R-g). Source-scan pins, house convention (no ViewInspector):
// the three tab containers are the only seam between the shipped tab roots and the Phase 8 nodes,
// so what they are ALLOWED to reach is the thing worth pinning. Every scan strips `//` comments
// first — a pin that a doc comment can satisfy proves nothing.
final class RedesignTabsFlowPinTests: XCTestCase {

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw NSError(domain: "RedesignTabsFlowPinTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "repo root not found"])
    }

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    private static let scheduleTab = "Tithe/Screens/Redesign/Integration/RedesignScheduleTab.swift"
    private static let clarityTab = "Tithe/Screens/Redesign/Integration/RedesignClarityTab.swift"
    private static let communityTab = "Tithe/Screens/Redesign/Integration/RedesignCommunityTab.swift"

    // MARK: - 1 · The three TitheApp tab sites

    /// Ruling R-f. `TitheApp` carried FIVE flag sites before this plan over comment-stripped
    /// source (the onboarding container, the debug router branch, and plan 5's cover work); this
    /// plan's three tab roots take it to eight, each with a bare `#else` (proved for the whole
    /// target by `RedesignFlagPinTests`).
    ///
    /// *(Corrected 2026-09-14, plan 7 Task 3, from Task 2's re-review: this comment said "six …
    /// nine", the raw-match numbers, while fix round 1's minor 7 moved the assertion to
    /// comment-stripped source, where the ninth raw match — a prose mention inside a doc comment —
    /// does not count. The pin below has asserted 8 since that round; only the prose was stale.)*
    ///
    /// *** NAMED MUTANT — deleting one of the three tab sites, or adding a fourth, dies here. ***
    func test_titheAppFlagSiteCountNamesTheThreeTabRoots() throws {
        let source = try Self.sourceFile("Tithe/TitheApp.swift")
        let code = Self.codeOnly(source)
        // Fix round 1 (minor 7): counted over COMMENT-STRIPPED source, so a prose mention of the
        // flag inside a doc comment can neither inflate the number nor be silently traded for a
        // real site. Five real sites before plan 7 — plan 1's onboarding container and the debug
        // router's branch, plus plan 5's cover work; plan 7 adds the Schedule, Clarity and
        // Community tab roots. Eight, each with a bare #else (RedesignFlagPinTests).
        let sites = code.components(separatedBy: "#if REDESIGN_ENABLED").count - 1
        XCTAssertEqual(sites, 8, "TitheApp carries exactly eight flag sites: five from plans 1 and 5, plus plan 7's three tab roots")
        XCTAssertTrue(code.contains("RedesignScheduleTab("), "the Schedule tab root renders RedesignScheduleTab")
        XCTAssertTrue(code.contains("RedesignClarityTab("), "the Clarity tab root renders RedesignClarityTab")
        XCTAssertTrue(code.contains("RedesignCommunityTab("), "the Community tab root renders RedesignCommunityTab")
        // G1/ruling T1: the swap is CONTENT-only — the shipped roots stay compiled on the
        // Release side of each site (global constraint 4).
        XCTAssertTrue(code.contains("ScheduleMonthView(isStoreUnreadable:"), "the shipped Schedule root stays on the Release branch")
        XCTAssertTrue(code.contains("ClarityHomeView()"), "the shipped Clarity root stays on the Release branch")
        XCTAssertTrue(code.contains("CommunityFeedView()"), "the shipped Community root stays on the Release branch")
    }

    // MARK: - 2 · What each container is allowed to reach

    /// G5: `ScheduleEditorView` stays reachable only through the shipped board, and this container
    /// performs no EventKit write of its own — it reads a status and, at most, asks
    /// `CalendarService` for access.
    ///
    /// *** NAMED MUTANT — wiring the editor, or an `EKEventStore().save`, dies here. ***
    func test_scheduleTabNamesNoEditorAndNoEventKitWrite() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.scheduleTab))
        for forbidden in ["ScheduleEditorView", "EKEvent(", "EKEventStore()", ".saveEvent(", ".remove(", ".commit("] {
            XCTAssertFalse(code.contains(forbidden), "RedesignScheduleTab must not name \(forbidden)")
        }
        XCTAssertTrue(code.contains("RedesignScheduleResolver.resolve("), "the state comes from the pure resolver")
        XCTAssertTrue(code.contains("RedesignScheduleMapping.content("), "the content comes from the pure mapping")
        XCTAssertTrue(code.contains("ScheduleMonthView.isCalendarPermissionMissing("), "the permission fact is the shipped board's own rule")
    }

    /// G4: the shipped banner's own fork — request while `.notDetermined`, open Settings
    /// otherwise. A container that always opens Settings can never ask a first-run member.
    ///
    /// *** NAMED MUTANT — dropping the `.notDetermined` arm dies here. ***
    func test_schedulePermissionActionCarriesBothArms() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.scheduleTab))
        XCTAssertTrue(code.contains(".notDetermined"), "the request arm must test for .notDetermined")
        XCTAssertTrue(code.contains("calendarService.requestCalendarAccess()"), "the request arm calls the shipped service")
        XCTAssertTrue(code.contains("UIApplication.openSettingsURLString"), "the denied arm opens Settings, the shipped banner's own action")
    }

    /// Final review (Important 1). The permission fact must be `@State` refreshed on appear AND
    /// on every return to foreground — the shipped board's own shape
    /// (`ScheduleMonthView.swift:58-60`, `:106-108`) — because neither `EKEventStore
    /// .authorizationStatus` nor `AppGroup.defaults` publishes. As a computed property read
    /// during body evaluation, nothing invalidated it: the member's path back runs through
    /// Settings.app, so the takeover stayed up over a grant already restored. And the awaited
    /// `requestCalendarAccess()` result must be ASSIGNED, not discarded, for the same reason.
    ///
    /// *** NAMED MUTANT — dropping the `onChange(of: scenePhase)` line dies here. So does
    /// restoring `_ = await calendarService.requestCalendarAccess()`. ***
    func test_schedulePermissionIsStateRefreshedOnAppearAndOnForeground() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.scheduleTab))
        XCTAssertTrue(code.contains("@State private var permissionMissing"),
                      "the permission fact is state, not a computed property re-read by the body")
        XCTAssertTrue(code.contains("@Environment(\\.scenePhase) private var scenePhase"),
                      "the container observes scenePhase, the shipped board's own environment read")
        XCTAssertTrue(code.contains(".onAppear(perform: refreshPermission)"),
                      "the fact is refreshed on appear")
        XCTAssertTrue(code.contains(".onChange(of: scenePhase)"),
                      "and on every scene-phase change — the Settings.app round trip")
        XCTAssertTrue(code.contains("if phase == .active { refreshPermission() }"),
                      "the scene-change site names refreshPermission for the .active phase")
        XCTAssertTrue(code.contains("isCalendarPermissionMissing: permissionMissing"),
                      "the resolver reads the refreshed state, not a fresh EventKit read in the body")
        // The request's RESULT is the answer.
        XCTAssertFalse(code.contains("_ = await calendarService.requestCalendarAccess()"),
                       "a discarded grant leaves the takeover standing — CalendarService publishes nothing")
        XCTAssertTrue(code.contains("let granted = await calendarService.requestCalendarAccess()"),
                      "the awaited result is bound")
        XCTAssertTrue(code.contains("applyPermission(missing: calendarSyncEnabled && !granted)"),
                      "and written back to the state, on the main actor")
        XCTAssertTrue(code.contains("Task { @MainActor in"), "the write happens on the main actor")
    }

    /// Final review (Minor 5). The seed hook's `#if DEBUG` was INSIDE the `.onAppear` closure, so
    /// a Release build still compiled an empty `.onAppear { }` on the shell — the one
    /// non-byte-identical Release site this plan introduced (global constraint 2). The directive
    /// must wrap the MODIFIER.
    ///
    /// *** NAMED MUTANT — moving the `#if DEBUG` back inside the closure dies here. ***
    func test_theSeedHookIsCompiledOnlyInDebug() throws {
        let source = try Self.sourceFile("Tithe/TitheApp.swift")
        let code = Self.codeOnly(source)
        guard let body = code.range(of: "selectedTab = TabSeed.tabIndex(for: node)") else {
            return XCTFail("the seed hook's body was not found in TitheApp")
        }
        let before = code[..<body.lowerBound]
        guard let hook = before.range(of: ".onAppear {", options: .backwards) else {
            return XCTFail("the seed hook is not an onAppear modifier")
        }
        // The nearest directive ABOVE the modifier must be an unclosed `#if DEBUG` — i.e. the
        // directive wraps the modifier itself, and the modifier is absent from a Release build.
        guard let openRange = before[..<hook.lowerBound].range(of: "#if DEBUG", options: .backwards) else {
            return XCTFail("the seed hook's onAppear is not under a #if DEBUG")
        }
        XCTAssertFalse(before[openRange.upperBound..<hook.lowerBound].contains("#endif"),
                       "the #if DEBUG above the seed hook is already closed — the modifier compiles in Release")
        // And the closure itself carries no directive of its own any more.
        XCTAssertFalse(code[hook.upperBound..<body.lowerBound].contains("#if DEBUG"),
                       "the directive wraps the modifier, not its body")
        // Minor 6: the clarUnread teardown is launch-scoped, skipped on the launch that seeds it.
        XCTAssertTrue(code.contains("TabSeed.restoreSeededLedgerIfPresent()"),
                      "the seed hook restores clarUnread's ledger at launch, not only on the Clarity tab")
        XCTAssertTrue(code.contains("!= \"clarUnread\""),
                      "and never on the one launch that is seeding that node")
    }

    /// Ruling R-b and global constraint 1: the Clarity container reads the record, never the
    /// money rail. The allowed reads are listed; every money-path service is refused.
    ///
    /// *** NAMED MUTANT — reaching for SettlementService (or any money-path type) dies here. ***
    func test_clarityTabConsumesOnlyTheListedReads() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.clarityTab))
        for allowed in ["ConsequenceStore()", "AuditResultStore()", "PatternsEngine(", "habitsService.",
                        "FetchDescriptor<SchemaV4.FocusSession>", "RedesignClarityResolver.resolve(", "RedesignClarityMapping."] {
            XCTAssertTrue(code.contains(allowed), "RedesignClarityTab must read \(allowed)")
        }
        for forbidden in ["SettlementService", "DonationService", "LinkedAccountStore", "ObligationPolicy",
                          "ConsequenceService", "ObligationSurface", "FitnessDebtManager"] {
            XCTAssertFalse(code.contains(forbidden), "RedesignClarityTab must not name \(forbidden) — the money path is not a Clarity read")
        }
    }

    /// Ruling T5 / R-a: the cross-tab start is a persisted intent, written by the Clarity
    /// container and consumed by `HomeView` on its next appear, the `pendingLedgerRouteKey` shape.
    ///
    /// *** NAMED MUTANT — misspelling the key in HomeView, or dropping the phase guard, dies here. ***
    func test_crossTabStartIntentIsWrittenInClarityAndConsumedInHome() throws {
        let clarity = Self.codeOnly(try Self.sourceFile(Self.clarityTab))
        XCTAssertTrue(clarity.contains("HomeView.pendingSetupIntentKey"), "the Clarity container writes through HomeView's own key, the ReceiptView precedent")
        XCTAssertTrue(clarity.contains("selectedTab = 0"), "the intent is paired with the tab move to Home")

        let home = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Home/HomeView.swift"))
        XCTAssertTrue(home.contains("\"dashboard.pendingSetupIntent\""), "HomeView declares the intent key verbatim")
        XCTAssertTrue(home.contains("removeObject(forKey: Self.pendingSetupIntentKey)"), "the consumer removes the key so it fires once")
        XCTAssertTrue(home.contains("beginSetupFlow()"), "the consumer opens the shipped setup flow")
        XCTAssertTrue(home.contains("if case .idle = sessionService.phase"), "ruling R-a: the consumer only fires from idle")
    }

    /// G17/G21: the community container awaits the shipped load and pushes the shipped reader.
    ///
    /// *** NAMED MUTANT — dropping the `.task` load, or the reader push, dies here. ***
    func test_communityTabLoadsInTaskAndPushesTheShippedReader() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.communityTab))
        XCTAssertTrue(code.contains("await feedService.load()"), "the feed loads through the shipped service")
        XCTAssertTrue(code.contains("navigationDestination(item:"), "the reader is a push, not a sheet")
        XCTAssertTrue(code.contains("CommunityPieceReaderView(piece:"), "the shipped reader is what opens")
        XCTAssertTrue(code.contains("titheRedesignPush()"), "the push carries Task 0's shared chrome")
        XCTAssertTrue(code.contains("RedesignCommunityResolver.resolve("), "the state comes from the pure resolver")
        // The cell draws one line, not a piece — the shipped card's own excerpt derivation.
        // *** NAMED MUTANT — handing the raw `body` through dies here. ***
        XCTAssertTrue(code.contains("CommunityEditorial.excerpt(from:"), "the feed line is the shipped excerpt, not the whole body")
        XCTAssertTrue(code.contains("UIImage(named:"), "the imagery contract is checked against the real catalog")
    }

    // MARK: - 3 · The in-shell surface shape

    /// The text of one function's body, from its `{` to the first line that closes it at the
    /// type's own indent. Fix round 1 (Important 4): a pin that only checks whether a FILE
    /// contains both `showsTabBar: false` and `showsTabBar: true` cannot tell the two arms apart,
    /// so it survives swapping them. This reads each arm on its own.
    private static func functionBody(_ code: String, _ signature: String) throws -> String {
        guard let start = code.range(of: signature) else {
            throw NSError(domain: "RedesignTabsFlowPinTests", code: 2,
                          userInfo: [NSLocalizedDescriptionKey: "no \(signature)"])
        }
        let rest = code[start.upperBound...]
        guard let end = rest.range(of: "\n    }") else { return String(rest) }
        return String(rest[..<end.lowerBound])
    }

    /// G1: in-shell, the node must NOT draw its own bar and MUST respect the bottom inset —
    /// plan 6 Task 0's defect class, which showed up as a node's own control under the shell bar.
    /// The seed arm is the opposite pair (plan 4's H6 shape), and each arm is read by name.
    ///
    /// *** NAMED MUTANT — swapping the two call sites, or flipping either value on any
    /// container, dies here. ***
    func test_everyContainerRendersItsNodeInShellWithTheShippedBar() throws {
        for path in [Self.scheduleTab, Self.clarityTab, Self.communityTab] {
            let code = Self.codeOnly(try Self.sourceFile(path))

            let inShell = try Self.functionBody(code, "private func inShellScreen() -> some View {")
            XCTAssertTrue(inShell.contains("showsTabBar: false"), "\(path): inShellScreen must let the shipped bar draw")
            XCTAssertTrue(inShell.contains("respectsBottomInset: true"), "\(path): inShellScreen must respect the shell's bottom inset")
            XCTAssertFalse(inShell.contains("showsTabBar: true"), "\(path): inShellScreen must not draw the node's own bar")
            XCTAssertFalse(inShell.contains("titheHidesShellTabBar()"), "\(path): inShellScreen must not hide the shell's bar")
            XCTAssertFalse(inShell.contains("toolbar(.hidden, for: .tabBar)"), "\(path): inShellScreen must not hide the shipped bar")

            let seeded = try Self.functionBody(code, "private func seededScreen() -> some View {")
            XCTAssertTrue(seeded.contains("showsTabBar: true"), "\(path): seededScreen draws the node's own bar")
            XCTAssertTrue(seeded.contains("respectsBottomInset: false"), "\(path): seededScreen keeps the fixture's full frame")
            XCTAssertTrue(seeded.contains("titheHidesShellTabBar()"), "\(path): seededScreen hides the shell's bar")

            // The branch itself: seeded is the seed arm, in-shell is the LIVE arm.
            XCTAssertTrue(code.contains("if isSeedMode { seededScreen() } else { inShellScreen() }"),
                          "\(path): the live branch must render inShellScreen, the seed branch seededScreen")
        }
    }

    /// Fix round 1 (Important 1), Do-NOT #9: the empty state and the unreadable state are
    /// different screens with different copy, and a THROWN fetch is the unreadable one. `try?`
    /// collapsed them — a store that cannot be read resolved as "you have never run a session".
    ///
    /// *** NAMED MUTANT — replacing the catch arm with `[]` (or restoring `try?`) dies here. ***
    func test_clarityTabResolvesAThrownFetchAsUnreadableNeverEmpty() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.clarityTab))
        XCTAssertFalse(code.contains("try? modelContext.fetch"), "a swallowed fetch cannot tell unreadable from empty")
        XCTAssertTrue(code.contains("} catch {"), "the fetch is caught")
        XCTAssertTrue(code.contains("sessionsAreReadable = false"), "the catch arm records that the store could not be read")
        // ⚠️ CORRECTED 2026-09-15 (Worthy Habits plan, Task 1, ruling R-11). This was one
        // whole-line literal, `isLedgerUnreadable: !sessionsAreReadable ||
        // ConsequenceStore().isUnreadable`. R-11 adds two more unreadable facts to the SAME
        // argument — the habits register's own fetch and `HabitsService.isReadable` — because
        // the habits card's unreadable is this tab's unreadable and gets no new screen. The
        // literal could not survive that, so the two facts it existed to hold are asserted
        // individually instead; the mutant it was written for (dropping the sessions arm, or
        // restoring `try?`) still dies on the first of them.
        XCTAssertTrue(code.contains("isLedgerUnreadable: !sessionsAreReadable"),
                      "a thrown session fetch must reach the resolver as unreadable, never as empty")
        XCTAssertTrue(code.contains("ConsequenceStore().isUnreadable"),
                      "Home's own ledger-unreadable fact is still one of the tab's")
        // And the resolver's own precedence backs it: unreadable outranks empty even with no
        // sessions at all, which is exactly the thrown-fetch shape.
        XCTAssertEqual(RedesignClarityResolver.resolve(isLedgerUnreadable: true, hasAnySession: false), .unreadable)
    }

    /// U-5 (UX audit 2026-09-20): `toggleMark`'s `catch` logged the failed write and called the
    /// general `reload()` — whose own fresh reads could well succeed, silently drawing the
    /// NORMAL card back as if the tap had landed. `RedesignHabitsFlow.setUnreadable()`
    /// (`:459-462`) reaches the exact same conclusion for a failed write on the same surface's
    /// OWN habit-marking screen: a write that failed is a store that cannot be read. Clarity now
    /// raises its own existing unreadable state instead of reloading past the failure.
    ///
    /// *** NAMED MUTANT — restore the unconditional `reload()` after the catch (or drop the
    ///     `state = RedesignClarityResolver.resolve(isLedgerUnreadable: true` line): dies here.
    ///     ***
    func test_aFailedMarkWriteRaisesTheUnreadableStateRatherThanReloading() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.clarityTab))
        guard let start = code.range(of: "private func toggleMark(_ id: String) {"),
              let end = code.range(of: "\n    }", range: start.upperBound..<code.endIndex) else {
            return XCTFail("toggleMark not found")
        }
        let body = code[start.upperBound..<end.lowerBound]
        guard let catchStart = body.range(of: "} catch {") else {
            return XCTFail("toggleMark's catch arm not found")
        }
        let catchBody = body[catchStart.upperBound...]
        XCTAssertTrue(catchBody.contains("state = RedesignClarityResolver.resolve(isLedgerUnreadable: true"),
                      "a failed write must raise the tab's own unreadable state directly")
        XCTAssertFalse(catchBody.contains("reload()"),
                       "the catch arm must not call the general reload(), which could mask the failure")
    }

    /// Fix round 1 (Important 2). The bar row's letters are "SMTWTFS", so the week must be
    /// Sunday-first on EVERY locale. The calendar handed in below is Monday-first — the inherited
    /// `Calendar.current` on a European device — and the session ended on the Sunday before a
    /// Wednesday `now`. Sunday-first, that Sunday is day 0 of this week; Monday-first, it belongs
    /// to LAST week and vanishes from both the figure and the bars.
    ///
    /// *** NAMED MUTANT — dropping `sundayFirst.firstWeekday = 1` dies here. ***
    func test_weekTotalsAreSundayFirstOnAMondayFirstCalendar() {
        var mondayFirst = Calendar(identifier: .gregorian)
        mondayFirst.firstWeekday = 2
        mondayFirst.timeZone = TimeZone(identifier: "UTC")!

        func date(_ day: Int, hour: Int = 12) -> Date {
            var c = DateComponents(); c.year = 2026; c.month = 9; c.day = day; c.hour = hour
            return mondayFirst.date(from: c)!
        }
        let sunday = date(6)      // 2026-09-06 is a Sunday
        let wednesday = date(9)   // 2026-09-09 is a Wednesday

        let totals = RedesignClarityTab.weekTotals(
            sessions: [(endedAt: sunday, durationSeconds: 1_800)],
            now: wednesday,
            calendar: mondayFirst
        )
        XCTAssertEqual(totals.weekSeconds, 1_800, "Sunday belongs to the week the bars draw")
        XCTAssertEqual(totals.byWeekday, [1_800, 0, 0, 0, 0, 0, 0], "Sunday is bucket 0, matching the S of SMTWTFS")
    }

    /// The same helper's other half: a session outside this week contributes nothing, so the
    /// figure is this week's and not all time's.
    func test_weekTotalsExcludeASessionOutsideTheWeek() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        func date(_ day: Int) -> Date {
            var c = DateComponents(); c.year = 2026; c.month = 9; c.day = day; c.hour = 12
            return calendar.date(from: c)!
        }
        let totals = RedesignClarityTab.weekTotals(
            sessions: [(endedAt: date(1), durationSeconds: 900), (endedAt: date(9), durationSeconds: 600)],
            now: date(9),
            calendar: calendar
        )
        XCTAssertEqual(totals.weekSeconds, 600)
        XCTAssertEqual(totals.byWeekday[3], 600, "Wednesday is bucket 3")
    }

    /// U2F, I1 (2026-10-01, U2 review): Clarity's all-time figure, week stat and weekday bars
    /// count only time spent focused, the rule `LedgerNarrative` states (`.completed` and
    /// `.earlyExit`; `.interrupted` is not attention directed). U2's "End now" records
    /// `.interrupted`, and before this its hour raised "reclaimed all time".
    ///
    /// *** NAMED MUTANT `i1-unfiltered` (the `countsAsFocusTime` filter dropped from
    /// `reclaimedTotals`): the End now hour is counted; dies. ***
    func test_clarityTotalsDoNotCountAnEndNowInterruption() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        var c = DateComponents(); c.year = 2026; c.month = 9; c.day = 30; c.hour = 12
        let wednesday = calendar.date(from: c)!
        let kept = RedesignClarityTab.reclaimedTotals(
            sessions: [(endedAt: wednesday, durationSeconds: 1_800, outcome: .completed),
                       (endedAt: wednesday, durationSeconds: 600, outcome: .earlyExit)],
            now: wednesday, calendar: calendar)
        let withEndNow = RedesignClarityTab.reclaimedTotals(
            sessions: [(endedAt: wednesday, durationSeconds: 1_800, outcome: .completed),
                       (endedAt: wednesday, durationSeconds: 600, outcome: .earlyExit),
                       (endedAt: wednesday, durationSeconds: 2_400, outcome: .interrupted)],
            now: wednesday, calendar: calendar)
        XCTAssertEqual(kept.allTimeSeconds, 2_400)
        XCTAssertEqual(withEndNow.allTimeSeconds, 2_400, "an End now hour does not raise reclaimed all time")
        XCTAssertEqual(withEndNow.weekSeconds, 2_400)
        XCTAssertEqual(withEndNow.byWeekday, [0, 0, 0, 2_400, 0, 0, 0], "nor Wednesday's bar")
        // The rule is the shared one, so Clarity and the ledger cannot drift.
        XCTAssertTrue(SessionOutcome.completed.countsAsFocusTime)
        XCTAssertTrue(SessionOutcome.earlyExit.countsAsFocusTime)
        XCTAssertFalse(SessionOutcome.interrupted.countsAsFocusTime)
    }

    // MARK: - 4 · The seeds

    /// G22, ruling T9. `-titheSeedTab <node>` resolves exactly the nine node names and nothing
    /// else, and each maps to its own tab position.
    ///
    /// *** NAMED MUTANT — dropping a seed name (or misrouting one) dies here. ***
    func test_tabSeedResolvesTheNineNodesAndRoutesEachToItsTab() {
        let expected: [String: Int] = [
            "schedNormal": 1, "schedEmpty": 1, "schedPerm": 1, "schedUnread": 1,
            "clarNormal": 2, "clarEmpty": 2, "clarUnread": 2,
            "commNormal": 3, "commQuiet": 3,
        ]
        XCTAssertEqual(Set(TabSeed.nodes), Set(expected.keys), "TabSeed names exactly the nine plan 7 nodes")
        for (name, tab) in expected {
            XCTAssertEqual(TabSeed.node(arguments: ["-titheSeedTab", name]), name, "\(name) must resolve")
            XCTAssertEqual(TabSeed.tabIndex(for: name), tab, "\(name) belongs to tab \(tab)")
        }
        XCTAssertNil(TabSeed.node(arguments: ["-titheSeedTab", "homeIdle"]), "a foreign node name resolves to nil, never a crash")
        XCTAssertNil(TabSeed.node(arguments: ["-titheSeedTab"]), "a missing value resolves to nil")
        XCTAssertNil(TabSeed.node(arguments: []), "no argument resolves to nil")
    }

    /// Ruling R-c: `schedPerm` is the one node whose fact is forced through the resolver's own
    /// input, because `CalendarService` has no DEBUG status seam. Ruling R-d: `commQuiet` is the
    /// one node that forces an empty feed past the bundled seeds.
    func test_theTwoNarrowSeedSeamsApplyToTheirOwnNodeOnly() {
        for node in TabSeed.nodes {
            let args = ["-titheSeedTab", node]
            XCTAssertEqual(TabSeed.forcesPermissionMissing(arguments: args), node == "schedPerm",
                           "only schedPerm forces the permission fact (\(node))")
            XCTAssertEqual(TabSeed.forcesQuietFeed(arguments: args), node == "commQuiet",
                           "only commQuiet forces the empty feed (\(node))")
        }
        XCTAssertFalse(TabSeed.forcesPermissionMissing(arguments: []), "no seed forces nothing")
        XCTAssertFalse(TabSeed.forcesQuietFeed(arguments: []), "no seed forces nothing")
    }

    /// The `-live` capture route must show the member's OWN state: `-titheTab <node>` selects the
    /// tab and nothing else. A live capture that quietly seeded would be a picture of a lie.
    ///
    /// *** NAMED MUTANT — making `-titheTab` satisfy `node(arguments:)` dies here. ***
    func test_theLiveTabArgumentSelectsATabAndSeedsNothing() {
        for name in TabSeed.nodes {
            let args = ["-titheTab", name]
            XCTAssertEqual(TabSeed.liveTabNode(arguments: args), name, "\(name) must resolve as a live tab jump")
            XCTAssertNil(TabSeed.node(arguments: args), "-titheTab must NOT read as a seed (\(name))")
            XCTAssertFalse(TabSeed.forcesPermissionMissing(arguments: args), "-titheTab forces no fact (\(name))")
            XCTAssertFalse(TabSeed.forcesQuietFeed(arguments: args), "-titheTab forces no fact (\(name))")
        }
        XCTAssertNil(TabSeed.liveTabNode(arguments: ["-titheTab", "homeIdle"]), "a foreign node name resolves to nil")
        XCTAssertNil(TabSeed.liveTabNode(arguments: []), "no argument resolves to nil")
    }

    // MARK: - 4 · Launch placeholder on the Community tab (register T addendum 25)

    private static let communityScreen = "Tithe/Screens/Redesign/CommunityScreen.swift"

    /// P-69..P-72, FINAL 2026-09-23. Byte-verbatim.
    /// *** NAMED MUTANT — any character of the four strings dies here. ***
    func test_communityPlaceholderStringsAreByteVerbatim() {
        XCTAssertEqual(RedesignCommunityPlaceholder.Copy.headline, "An hour is easier to keep with company.")
        XCTAssertEqual(RedesignCommunityPlaceholder.Copy.sub, "This space opens in a later update.")
        XCTAssertEqual(RedesignCommunityPlaceholder.Copy.cta, "Bring someone.")
        XCTAssertEqual(
            RedesignCommunityPlaceholder.Copy.shareText,
            "Decide where your attention goes, and what it's worth. I'm on Tithe. takeyourtithe.com"
        )
        XCTAssertTrue(RedesignCommunityPlaceholder.Copy.shareText.hasSuffix("takeyourtithe.com"), "the share line ends with the site")
    }

    /// In the shell the tab draws the placeholder and never loads the feed; the seeded fixture
    /// routes keep the feed node as the design record.
    /// *** NAMED MUTANT — routing the feed in-shell, or loading it unguarded, dies here. ***
    func test_communityTabDrawsThePlaceholderInShellAndLoadsTheFeedOnlyWhenSeeded() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.communityTab))
        let inShell = try Self.functionBody(code, "private func inShellScreen() -> some View {")
        XCTAssertTrue(inShell.contains("RedesignCommunityPlaceholder("), "in-shell the tab is the placeholder")
        XCTAssertFalse(inShell.contains("screen(showsTabBar:"), "in-shell the feed screen is not drawn")
        let task = try Self.functionBody(code, ".task {")
        let guardRange = task.range(of: "guard isSeedMode else { return }")
        let loadRange = task.range(of: "await feedService.load()")
        XCTAssertNotNil(guardRange, "the task guards on the seeded route")
        XCTAssertNotNil(loadRange, "the task still loads through the shipped service")
        if let g = guardRange, let l = loadRange {
            XCTAssertTrue(g.upperBound <= l.lowerBound, "the guard comes before the load")
        }
        let screen = Self.codeOnly(try Self.sourceFile(Self.communityScreen))
        XCTAssertTrue(screen.contains("UIActivityViewController("), "the CTA opens the system share sheet")
        XCTAssertFalse(screen.contains("CommunityService"), "no invite token, cap or callable is touched")
    }
}
