import XCTest
@testable import Tithe

/// Part 2 plan 4, Task 2 (ruling H6). The capture seed's parse and its per-node fixture table
/// against the router's own constructor calls.
final class HomeSeedTests: XCTestCase {

    func test_nodeParsesEveryHomeNodeAndRejectsOthers() {
        for node in HomeSeed.nodes {
            XCTAssertEqual(HomeSeed.node(arguments: ["x", "-titheSeedHome", node]), node)
        }
        XCTAssertEqual(HomeSeed.nodes.count, 12)
        XCTAssertNil(HomeSeed.node(arguments: ["x", "-titheSeedHome", "homeDefault"]))
        XCTAssertNil(HomeSeed.node(arguments: ["x"]))
    }

    func test_standardNodesUseTheStandardDateAndTheSharedContentTable() {
        for node in ["homeFailure", "obOutstanding", "obDayTen", "homeActive", "obVerified", "homeEmpty", "homeUnreadable"] {
            let f = HomeSeed.fixture(for: node)
            XCTAssertEqual(f.dateLabel, ScreenFixtures.homeStandardDateLabel, node)
            XCTAssertEqual(f.monogram, ScreenFixtures.homeMonogram)
            XCTAssertEqual(f.content, ScreenFixtures.homeContent(for: .idle), node)
            XCTAssertFalse(f.habitsBound, node)
        }
    }

    func test_commitFlowNodesUseTheCommitDateAndTheirOwnLines() {
        let idle = HomeSeed.fixture(for: "homeIdle")
        XCTAssertEqual(idle.dateLabel, ScreenFixtures.dateLabel)
        let soon = HomeSeed.fixture(for: "homeSoon")
        XCTAssertEqual(soon.dateLabel, ScreenFixtures.dateLabel)
        XCTAssertEqual(soon.variants.soonHeroLine, ScreenFixtures.homeSoonHeroLine)
        XCTAssertEqual(soon.variants.soonSubLine, ScreenFixtures.homeSoonSubLine)
        let reclaimed = HomeSeed.fixture(for: "homeReclaimed")
        XCTAssertEqual(reclaimed.content.reclaimedThisMonthLabel, ScreenFixtures.homeReclaimedMonthLabel, "the router hands the moved figure")
        XCTAssertEqual(reclaimed.variants.reclaimedHeroLine, ScreenFixtures.homeReclaimedHeroLine)
        XCTAssertEqual(reclaimed.variants.reclaimedWidget?.value, ScreenFixtures.homeReclaimedWidgetValue)
    }

    func test_pendingAndBoundNodes() {
        let pending = HomeSeed.fixture(for: "obPending")
        XCTAssertEqual(pending.variants.pendingFigure, ScreenFixtures.obPendingFigureLabel)
        XCTAssertEqual(pending.variants.pendingHeadline, ScreenFixtures.obPendingHeadline)
        XCTAssertEqual(pending.variants.pendingAttestedValue, ScreenFixtures.obPendingAttestedValue)
        XCTAssertTrue(HomeSeed.fixture(for: "homeActiveBound").habitsBound)
    }

    func test_captureSeedsParseAndRangeCheck() {
        XCTAssertEqual(HomeSeed.upcomingMinutes(arguments: ["x", "-titheSeedHomeUpcoming", "20"]), 20)
        XCTAssertNil(HomeSeed.upcomingMinutes(arguments: ["x", "-titheSeedHomeUpcoming", "90"]), "beyond the imminence window is not a starting-soon seed")
        XCTAssertNil(HomeSeed.upcomingMinutes(arguments: ["x"]))
        XCTAssertEqual(HomeSeed.debtDays(arguments: ["x", "-titheSeedHomeDebtDays", "8"]), 8)
        XCTAssertNil(HomeSeed.debtDays(arguments: ["x", "-titheSeedHomeDebtDays", "eight"]))
    }

    func test_coverHiddenSeedIsAPlainSwitch() {
        XCTAssertTrue(HomeSeed.coverHidden(arguments: ["x", "-titheSeedHomeCoverHidden"]))
        XCTAssertFalse(HomeSeed.coverHidden(arguments: ["x"]))
    }
}
