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

    /// Ruling R-f. `TitheApp` carried six flag sites before this plan (the onboarding container,
    /// the debug router branch, and plan 1's covers); this plan's three tab roots take it to nine,
    /// each with a bare `#else` (proved for the whole target by `RedesignFlagPinTests`).
    ///
    /// *** NAMED MUTANT — deleting one of the three tab sites, or adding a fourth, dies here. ***
    func test_titheAppFlagSiteCountNamesTheThreeTabRoots() throws {
        let source = try Self.sourceFile("Tithe/TitheApp.swift")
        let sites = source.components(separatedBy: "#if REDESIGN_ENABLED").count - 1
        // Six before plan 7 (plan 1's onboarding container + the four-cover work + the debug
        // router's own branch, one of which is a prose mention inside a doc comment that this
        // count deliberately includes so the number matches a plain grep); plan 7 adds the
        // Schedule, Clarity and Community tab roots. Plan 5 added none here.
        XCTAssertEqual(sites, 9, "TitheApp carries exactly nine flag mentions: six from plans 1 and 5, plus plan 7's three tab roots")
        let code = Self.codeOnly(source)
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

    /// G1: in-shell, the node must NOT draw its own bar and MUST respect the bottom inset —
    /// plan 6 Task 0's defect class, which showed up as a node's own control under the shell bar.
    ///
    /// *** NAMED MUTANT — flipping either value on any container dies here. ***
    func test_everyContainerRendersItsNodeInShellWithTheShippedBar() throws {
        for path in [Self.scheduleTab, Self.clarityTab, Self.communityTab] {
            let code = Self.codeOnly(try Self.sourceFile(path))
            XCTAssertTrue(code.contains("showsTabBar: false"), "\(path) must let the shipped bar draw")
            XCTAssertTrue(code.contains("respectsBottomInset: true"), "\(path) must respect the shell's bottom inset")
        }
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
}
