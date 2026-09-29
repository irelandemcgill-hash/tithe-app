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
        // Step 2, Task 9: the widget is gone (her H5 ruling); the seed hands the sub line instead.
        XCTAssertEqual(reclaimed.variants.reclaimedSubLine, ScreenFixtures.homeReclaimedSubLine)
    }

    func test_pendingAndBoundNodes() {
        let pending = HomeSeed.fixture(for: "obPending")
        XCTAssertEqual(pending.variants.pendingFigure, ScreenFixtures.obPendingFigureLabel)
        XCTAssertEqual(pending.variants.pendingHeadline, ScreenFixtures.obPendingHeadline)
        XCTAssertEqual(pending.variants.pendingAttestedValue, ScreenFixtures.obPendingAttestedValue)
        XCTAssertTrue(HomeSeed.fixture(for: "homeActiveBound").habitsBound)
    }

    /// CORRECTED 2026-09-15 (fix plan A Task 2, fix round 1). This asserted
    /// `upcomingMinutes(… "90") == nil` — "beyond the imminence window is not a starting-soon
    /// seed". Task 2 (row A5) deliberately widened the ceiling from 60 to a week, because 60 was
    /// exactly `HomeView.imminentThresholdMinutes` and the seed therefore could not reach
    /// `.upcomingRelevant` at all — the state that task exists to make visible. The code change
    /// was ruled and is right; the assertion was stale and is the thing corrected.
    ///
    /// FOUND BY THE FULL SUITE, not by the focused set: round 0 ran its own classes and this one
    /// was not among them, so the widening shipped with a red test nobody saw. Recorded rather
    /// than quietly edited.
    func test_captureSeedsParseAndRangeCheck() {
        XCTAssertEqual(HomeSeed.upcomingMinutes(arguments: ["x", "-titheSeedHomeUpcoming", "20"]), 20)
        XCTAssertEqual(HomeSeed.upcomingMinutes(arguments: ["x", "-titheSeedHomeUpcoming", "90"]), 90,
                       "past the imminence threshold IS the point: 60 was the old ceiling and it made `.upcomingRelevant` uncapturable")
        XCTAssertEqual(HomeSeed.upcomingMinutes(arguments: ["x", "-titheSeedHomeUpcoming", "10080"]), 10_080, "a week is the ceiling")
        XCTAssertNil(HomeSeed.upcomingMinutes(arguments: ["x", "-titheSeedHomeUpcoming", "10081"]), "and past it is still refused")
        XCTAssertNil(HomeSeed.upcomingMinutes(arguments: ["x"]))
        XCTAssertEqual(HomeSeed.debtDays(arguments: ["x", "-titheSeedHomeDebtDays", "8"]), 8)
        XCTAssertNil(HomeSeed.debtDays(arguments: ["x", "-titheSeedHomeDebtDays", "eight"]))
    }

    /// Fix round 1 (ruling R-AB). The two capture seams, both presentational and DEBUG-only. The
    /// notice seed writes the STRING and nothing else — it drives no settlement, so the lane's
    /// "never execute or simulate money movement" rule is kept while the caption still gets a
    /// photograph.
    func test_theFixRoundOneCaptureSeamsParse() {
        XCTAssertEqual(HomeSeed.notice(arguments: ["x", "-titheSeedHomeNotice"]), CopyBank.Obligation.withdrawnNotice)
        XCTAssertNil(HomeSeed.notice(arguments: ["x"]))
        XCTAssertTrue(HomeSeed.emptyLedger(arguments: ["x", "-titheSeedLedgerEmpty"]))
        XCTAssertFalse(HomeSeed.emptyLedger(arguments: ["x"]))
    }

    func test_coverHiddenSeedIsAPlainSwitch() {
        XCTAssertTrue(HomeSeed.coverHidden(arguments: ["x", "-titheSeedHomeCoverHidden"]))
        XCTAssertFalse(HomeSeed.coverHidden(arguments: ["x"]))
    }
}
