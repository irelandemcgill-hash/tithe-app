import XCTest
@testable import Tithe

/// Part 2 plan 4, Task 1 (G2, G3, G10; rulings H3, H4, H5, H8). Pins the state and standing
/// mirrors row by row, the eleven content strings against their sources through the shipped
/// formatters, and the Commit Flow variants' sentences.
final class RedesignHomeMappingTests: XCTestCase {

    // MARK: - state and standing tables

    /// *** NAMED MUTANT (a) — mapping `.outstandingAction` to `.idle` dies on its row. ***
    func test_stateMapsEveryShippedCaseToItsRedesignCase() {
        let table: [(HomeState, RedesignHomeState)] = [
            (.shieldFailure, .shieldFailure), (.outstandingAction, .actionOutstanding), (.active, .sessionActive),
            (.startingSoon, .startingSoon), (.reclaimed, .justReclaimed), (.transferPending, .transferPending),
            (.transferSettled, .transferSettled), (.upcoming, .upcomingRelevant), (.idle, .idle),
            (.empty, .empty), (.unreadable, .unreadable),
        ]
        XCTAssertEqual(table.count, 11)
        for (shipped, redesign) in table {
            XCTAssertEqual(RedesignHomeMapping.state(shipped), redesign, "\(shipped)")
        }
    }

    func test_standingMapsEveryShippedCase() {
        XCTAssertEqual(RedesignHomeMapping.standing(.none), .none)
        XCTAssertEqual(RedesignHomeMapping.standing(.carried), .carried)
        XCTAssertEqual(RedesignHomeMapping.standing(.alert), .alert)
        XCTAssertEqual(RedesignHomeMapping.standing(.settled), .settled)
    }

    // MARK: - header

    func test_dateLabelFollowsTheFramesGrammar() {
        // The frame's header is from 2025, when Aug 28 fell on a Thursday.
        var components = DateComponents(); components.year = 2025; components.month = 8; components.day = 28
        let calendar = Calendar(identifier: .gregorian)
        let date = calendar.date(from: components)!
        XCTAssertEqual(RedesignHomeMapping.dateLabel(now: date, locale: Locale(identifier: "en_US"), calendar: calendar), "Thursday, Aug 28")
    }

    func test_monogramIsTheFirstLetterOfTheGivenNameOrTheFallback() {
        XCTAssertEqual(RedesignHomeMapping.monogram(givenName: "Ireland"), "I")
        XCTAssertEqual(RedesignHomeMapping.monogram(givenName: "  margot "), "M")
        XCTAssertEqual(RedesignHomeMapping.monogram(givenName: nil), "T")
        XCTAssertEqual(RedesignHomeMapping.monogram(givenName: "   "), "T")
    }

    // MARK: - content

    private func fullSources() -> RedesignHomeMapping.Sources {
        RedesignHomeMapping.Sources(
            reclaimedThisMonth: "42h 18m", reclaimedComparison: "+8h 12m from July", activeEndTime: "11:00 AM",
            remainingSeconds: 2 * 3_600 + 52 * 60, appCount: 4, stake: "$25", outstandingAmount: 25,
            outstandingReclaimedSeconds: 73 * 60, settledAmount: 25, carriedRemaining: "1,500 steps", boundHabitsLeft: 3
        )
    }

    func test_contentRendersEveryValueThroughTheShippedFormatters() {
        let c = RedesignHomeMapping.content(fullSources())
        XCTAssertEqual(c.outstandingReclaimedLabel, "1h 13m")
        XCTAssertEqual(c.outstandingAmountLabel, "$25")
        XCTAssertEqual(c.activeHeadline, String(format: CopyBank.Home.activeHeadlineFormat, "11:00 AM"))
        XCTAssertEqual(c.activeRemainingLabel, "2h 52m")
        XCTAssertEqual(c.appsShieldedLabel, "4 apps")
        XCTAssertEqual(c.futureIfEndedLabel, "$25")
        XCTAssertEqual(c.boundHabitsCountLabel, "3")
        XCTAssertEqual(c.settledFigureLabel, "$25")
        XCTAssertEqual(c.carriedRemainingLabel, "1,500 steps")
        XCTAssertEqual(c.reclaimedThisMonthLabel, "42h 18m")
        XCTAssertEqual(c.reclaimedComparisonLabel, "+8h 12m from July")
    }

    /// *** NAMED MUTANT (b) — rendering a comparison when the delta line is nil dies here. ***
    func test_comparisonIsAbsentWithoutBothMonths() {
        var s = fullSources(); s.reclaimedComparison = nil
        XCTAssertEqual(RedesignHomeMapping.content(s).reclaimedComparisonLabel, "")
    }

    /// *** NAMED MUTANT (c) — "0 apps" on a nil count dies here. ***
    func test_appsTileIsAbsentOnANilCountNeverZero() {
        var s = fullSources(); s.appCount = nil
        XCTAssertEqual(RedesignHomeMapping.content(s).appsShieldedLabel, "")
        s.appCount = 0
        XCTAssertEqual(RedesignHomeMapping.content(s).appsShieldedLabel, "0 apps", "a zero the caller passes is rendered as given; the flow passes nil for no tokens, as the shipped accessor does")
    }

    func test_stakeTileIsAbsentForNonFutureMembers() {
        var s = fullSources(); s.stake = nil
        XCTAssertEqual(RedesignHomeMapping.content(s).futureIfEndedLabel, "")
    }

    func test_activeHeadlineFallsBackToRemainingWhenNoEndTime() {
        var s = fullSources(); s.activeEndTime = nil
        XCTAssertEqual(RedesignHomeMapping.content(s).activeHeadline, String(format: CopyBank.Home.activeHeadlineFormat, "2h 52m"))
    }

    func test_outstandingFigureIsAbsentWhenNoSessionMatchesTheRecord() {
        var s = fullSources(); s.outstandingReclaimedSeconds = nil
        XCTAssertEqual(RedesignHomeMapping.content(s).outstandingReclaimedLabel, "", "ruling H8: no fabricated reclaimed time")
    }

    func test_dollarsKeepCentsOnlyWhenPresent() {
        var s = fullSources(); s.outstandingAmount = 12.5; s.settledAmount = 40
        let c = RedesignHomeMapping.content(s)
        XCTAssertEqual(c.outstandingAmountLabel, "$12.50")
        XCTAssertEqual(c.settledFigureLabel, "$40")
    }

    // MARK: - the Commit Flow variants (ruling H5)

    func test_soonHeroLineAndSubLine() {
        XCTAssertEqual(RedesignHomeMapping.soonHeroLine(minutes: 20), "You start reclaiming in 20 minutes.")
        XCTAssertEqual(RedesignHomeMapping.soonHeroLine(minutes: 1), "You start reclaiming in 1 minute.")
        XCTAssertEqual(RedesignHomeMapping.soonSubLine(appCount: 14, endTime: "22:00"), "14 apps will be shielded until 22:00.")
        XCTAssertEqual(RedesignHomeMapping.soonSubLine(appCount: 1, endTime: "9:30 PM"), "1 app will be shielded until 9:30 PM.")
        XCTAssertNil(RedesignHomeMapping.soonSubLine(appCount: nil, endTime: "22:00"))
        XCTAssertNil(RedesignHomeMapping.soonSubLine(appCount: 0, endTime: "22:00"))
    }

    func test_reclaimedHeroLineUsesProseUnits() {
        XCTAssertEqual(RedesignHomeMapping.reclaimedHeroLine(durationSeconds: 38 * 60), "38 minutes came back to you.")
        XCTAssertEqual(RedesignHomeMapping.proseDuration(seconds: 60), "1 minute")
        XCTAssertEqual(RedesignHomeMapping.proseDuration(seconds: 3_600), "1 hour")
        XCTAssertEqual(RedesignHomeMapping.proseDuration(seconds: 2 * 3_600 + 30 * 60), "2 hours 30 minutes")
        XCTAssertEqual(RedesignHomeMapping.proseDuration(seconds: 20), "1 minute", "seconds still came back; never zero")
        XCTAssertEqual(RedesignHomeMapping.proseDuration(seconds: 7_200), "2 hours")
    }

    /// *** NAMED MUTANT (d) — showing the widget after a completed session (nil pending amount) dies here. ***
    func test_reclaimedWidgetOnlyForAPendingEarlyExit() {
        XCTAssertNil(RedesignHomeMapping.reclaimedWidget(pendingAmount: nil))
        let widget = RedesignHomeMapping.reclaimedWidget(pendingAmount: 25)
        XCTAssertEqual(widget?.value, "$25")
        XCTAssertEqual(widget?.label, "moved to Future \u{2014} pending")
    }

    func test_fixtureSentencesMatchTheMappingsGrammar() {
        // The fixture route's literals (`ScreenFixtures.swift:180-191`) come out of the same
        // formatters, so the seeded and fixture routes share one grammar.
        XCTAssertEqual(RedesignHomeMapping.soonHeroLine(minutes: 20), ScreenFixtures.homeSoonHeroLine)
        XCTAssertEqual(RedesignHomeMapping.soonSubLine(appCount: 14, endTime: "22:00"), ScreenFixtures.homeSoonSubLine)
        XCTAssertEqual(RedesignHomeMapping.reclaimedHeroLine(durationSeconds: 38 * 60), ScreenFixtures.homeReclaimedHeroLine)
        XCTAssertEqual(RedesignHomeMapping.reclaimedWidget(pendingAmount: 25)?.label, ScreenFixtures.homeReclaimedWidgetLabel)
    }

    // MARK: - obPending values and the outstanding-figure join (rulings H7, H8)

    func test_pendingHeadlineNamesTheDestination() {
        XCTAssertEqual(RedesignHomeMapping.pendingHeadline(destination: "Savings account"), "On its way to Savings account.")
    }

    func test_attestedValueReadsTodayOrTheWeekday() {
        let calendar = Calendar(identifier: .gregorian)
        let locale = Locale(identifier: "en_US")
        var c = DateComponents(); c.year = 2025; c.month = 8; c.day = 28; c.hour = 21; c.minute = 22
        let stamp = calendar.date(from: c)!
        let laterSameDay = stamp.addingTimeInterval(3_600)
        XCTAssertEqual(RedesignHomeMapping.attestedValue(claimedAt: stamp, now: laterSameDay, locale: locale, calendar: calendar), "Today 9:22 PM")
        let nextDay = stamp.addingTimeInterval(36 * 3_600)
        XCTAssertEqual(RedesignHomeMapping.attestedValue(claimedAt: stamp, now: nextDay, locale: locale, calendar: calendar), "Thursday 9:22 PM")
        XCTAssertNil(RedesignHomeMapping.attestedValue(claimedAt: nil, now: nextDay, locale: locale, calendar: calendar))
    }

    /// *** NAMED MUTANT (e) — taking the latest session instead of the one that ended at the
    /// record's trigger dies here. ***
    func test_outstandingReclaimedSecondsJoinsTheSessionThatEndedAtTheTrigger() {
        let t = Date(timeIntervalSince1970: 1_800_000_000)
        let sessions: [RedesignHomeMapping.SessionStamp] = [
            .init(endedAt: t.addingTimeInterval(-86_400), durationSeconds: 3_000),
            .init(endedAt: t.addingTimeInterval(20), durationSeconds: 73 * 60),
            .init(endedAt: t.addingTimeInterval(7_200), durationSeconds: 900),
        ]
        XCTAssertEqual(RedesignHomeMapping.outstandingReclaimedSeconds(triggeredAt: t, sessions: sessions), 73 * 60)
        XCTAssertNil(RedesignHomeMapping.outstandingReclaimedSeconds(triggeredAt: t.addingTimeInterval(600), sessions: sessions), "no session within the join window: no figure")
        XCTAssertNil(RedesignHomeMapping.outstandingReclaimedSeconds(triggeredAt: t, sessions: []))
    }

    func test_theReclaimedRecordIsAbsentWhenTheLabelIsEmpty() {
        XCTAssertFalse(RedesignHomeMapping.content(.init()).hasReclaimedRecord, "no history → no record module")
        XCTAssertTrue(RedesignHomeMapping.content(.init(reclaimedThisMonth: "2h 30m")).hasReclaimedRecord)
        XCTAssertFalse(RedesignHomeContent.showsReclaimedBlock(value: ""))
        XCTAssertTrue(RedesignHomeContent.showsReclaimedBlock(value: "42h 18m"))
        // Final review: the comparison line has its own guard, independent of the figure block —
        // a first-month member has a non-empty reclaimed figure but no comparison to draw.
        XCTAssertFalse(RedesignHomeContent.showsComparison(value: ""))
        XCTAssertTrue(RedesignHomeContent.showsComparison(value: "+1h from August"))
    }

    func test_everyRecordSiteGatesOnTheRecordPredicate() throws {
        let home = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
        XCTAssertTrue(home.contains("&& content.hasReclaimedRecord"), "the standard screen's showsRecord requires a record")
        for path in ["Tithe/Screens/Redesign/HomeIdleScreen.swift", "Tithe/Screens/Redesign/HomeCommitFlowScreens.swift"] {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
            XCTAssertTrue(code.contains("if RedesignHomeContent.showsReclaimedBlock(value: reclaimedValueLabel)"), "\(path) gates its figure block")
            // Final review: the comparison line inside that figure block gates on its own value,
            // not on the figure's — a first-month member has a figure with no comparison to show.
            XCTAssertTrue(code.contains("if RedesignHomeContent.showsComparison(value: comparisonLabel)"), "\(path) gates its comparison line")
        }
    }
}
