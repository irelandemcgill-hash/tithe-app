import XCTest
@testable import Tithe

// MARK: - LedgerViewTests
//
// Tests for LedgerView grouping logic and label extensions.
// Uses fixed date fixtures to ensure deterministic ordering assertions.

final class LedgerViewTests: XCTestCase {

    // MARK: - Date Fixtures

    /// March 20, 2026 at 10:00 AM
    private let day1Morning: Date = {
        var comps = DateComponents()
        comps.year = 2026; comps.month = 3; comps.day = 20; comps.hour = 10
        return Calendar.current.date(from: comps)!
    }()

    /// March 20, 2026 at 3:00 PM (same day as morning, later time)
    private let day1Afternoon: Date = {
        var comps = DateComponents()
        comps.year = 2026; comps.month = 3; comps.day = 20; comps.hour = 15
        return Calendar.current.date(from: comps)!
    }()

    /// March 21, 2026 at 9:00 AM (newer day)
    private let day2Morning: Date = {
        var comps = DateComponents()
        comps.year = 2026; comps.month = 3; comps.day = 21; comps.hour = 9
        return Calendar.current.date(from: comps)!
    }()

    // MARK: - Helpers

    private func makeRecord(
        triggeredAt: Date,
        method: TitheMethod = .future,
        outcome: ConsequenceOutcome = .completed
    ) -> ConsequenceRecord {
        ConsequenceRecord(
            id: UUID(),
            triggeredAt: triggeredAt,
            method: method,
            amountOrGoal: 5.0,
            goalType: nil,
            outcome: outcome
        )
    }

    // MARK: - Grouping Tests

    func testGroupByDateReturnsTwoGroupsForRecordsAcrossTwoDays() {
        let records = [
            makeRecord(triggeredAt: day1Morning),
            makeRecord(triggeredAt: day1Afternoon),
            makeRecord(triggeredAt: day2Morning)
        ]

        let groups = LedgerView.groupByDate(records)

        XCTAssertEqual(groups.count, 2, "Three records across 2 days should produce 2 groups")
    }

    func testGroupByDateReturnsEmptyForEmptyInput() {
        let groups = LedgerView.groupByDate([])
        XCTAssertTrue(groups.isEmpty, "Empty input should produce empty groups")
    }

    func testGroupByDateSortsGroupsNewestDayFirst() {
        let records = [
            makeRecord(triggeredAt: day1Morning),  // older day
            makeRecord(triggeredAt: day2Morning)   // newer day
        ]

        let groups = LedgerView.groupByDate(records)

        XCTAssertEqual(groups.count, 2)
        // First group should contain the newer day (day2)
        let firstGroupRecords = groups[0].1
        XCTAssertTrue(
            Calendar.current.isDate(firstGroupRecords[0].triggeredAt, inSameDayAs: day2Morning),
            "Newest day should appear first"
        )
    }

    func testGroupByDateSortsRecordsWithinGroupNewestFirst() {
        // Both records are on the same day, afternoon is later
        let records = [
            makeRecord(triggeredAt: day1Morning),    // earlier same day
            makeRecord(triggeredAt: day1Afternoon)   // later same day
        ]

        let groups = LedgerView.groupByDate(records)

        XCTAssertEqual(groups.count, 1, "Same-day records should be in one group")
        let groupRecords = groups[0].1
        XCTAssertEqual(groupRecords.count, 2)
        // First record in group should be the afternoon one (newer)
        XCTAssertEqual(
            groupRecords[0].triggeredAt,
            day1Afternoon,
            "Newer record (afternoon) should appear first within group"
        )
    }

    // MARK: - TitheMethod.ledgerLabel

    func testTitheMethodLedgerLabels() {
        XCTAssertEqual(TitheMethod.future.ledgerLabel, "Savings")
        XCTAssertEqual(TitheMethod.cause.ledgerLabel, "Charity")
        XCTAssertEqual(TitheMethod.wellbeing.ledgerLabel, "Fitness")
    }

    // MARK: - ConsequenceOutcome.ledgerLabel

    func testConsequenceOutcomeLedgerLabels() {
        XCTAssertEqual(ConsequenceOutcome.completed.ledgerLabel, "Completed")
        XCTAssertEqual(ConsequenceOutcome.owed.ledgerLabel, "Owed")
        XCTAssertEqual(ConsequenceOutcome.pending.ledgerLabel, "In progress")
        XCTAssertEqual(ConsequenceOutcome.expired.ledgerLabel, "Expired")
    }
}

// MARK: - LedgerNarrativeTests
//
// LedgerNarrative.compute is a pure function — every input including `now`
// is injected — so these tests run over plain value fixtures with fixed
// dates. No ModelContainer is needed; the SwiftData path is a thin fetch
// wrapper over the same pure core.

final class LedgerNarrativeTests: XCTestCase {

    // MARK: - Date Fixtures (June 2026 — Q2, mid-month, no boundary edges)

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) -> Date {
        var comps = DateComponents()
        comps.year = year; comps.month = month; comps.day = day; comps.hour = hour
        return Calendar.current.date(from: comps)!
    }

    /// June 15, 2026 — the injected "now" for month-period tests.
    private var now: Date { date(2026, 6, 15) }

    // MARK: - Fixture Helpers

    private func makeSession(
        endedAt: Date,
        durationSeconds: Int,
        outcome: SessionOutcome = .completed,
        fitnessStart: Double? = nil,
        fitnessUnlock: Double? = nil
    ) -> FocusSession {
        FocusSession(
            id: UUID(),
            startedAt: endedAt.addingTimeInterval(-Double(durationSeconds)),
            endedAt: endedAt,
            durationSeconds: durationSeconds,
            targetDurationSeconds: durationSeconds,
            selectedAppNames: ["Instagram"],
            outcome: outcome,
            fitnessAtRedirectStart: fitnessStart,
            fitnessAtUnlock: fitnessUnlock
        )
    }

    private func makeRecord(
        triggeredAt: Date,
        method: TitheMethod,
        amount: Double,
        outcome: ConsequenceOutcome = .completed
    ) -> ConsequenceRecord {
        ConsequenceRecord(
            id: UUID(),
            triggeredAt: triggeredAt,
            method: method,
            amountOrGoal: amount,
            goalType: method == .wellbeing ? .steps : nil,
            outcome: outcome
        )
    }

    private let knownCharity = Charity(
        name: "Doctors Without Borders",
        category: "Healthcare",
        everyOrgSlug: "doctors-without-borders"
    )

    // MARK: - Period Windowing

    func testComputeExcludesSessionsAndRecordsOutsidePeriodWindow() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 3600),
            makeSession(endedAt: date(2026, 5, 20), durationSeconds: 7200),  // prior month
        ]
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 5), method: .future, amount: 5),
            makeRecord(triggeredAt: date(2026, 5, 5), method: .future, amount: 9),  // prior month
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: records,
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.periodLabel, "This month")
        XCTAssertEqual(narrative.focusHours, 1.0, accuracy: 0.001)
        XCTAssertEqual(narrative.redirectCount, 1)
        XCTAssertEqual(narrative.totalAmountRedirected, 5)
    }

    // MARK: - Focus Hours

    func testFocusHoursCountsCompletedAndEarlyExitOnly() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 3600, outcome: .completed),
            makeSession(endedAt: date(2026, 6, 11), durationSeconds: 1800, outcome: .earlyExit),
            makeSession(endedAt: date(2026, 6, 12), durationSeconds: 3600, outcome: .interrupted),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.focusHours, 1.5, accuracy: 0.001)
    }

    // MARK: - Redirected Money Counting Rule

    func testRedirectedMoneyCountsOnlyCompletedOutcomes() {
        // Rule: only .completed executes. .owed / .pending / .expired are
        // not money that moved. Fitness completions count as redirects but
        // never as dollars (amountOrGoal is a goal value, not money).
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 1), method: .future, amount: 5, outcome: .completed),
            makeRecord(triggeredAt: date(2026, 6, 2), method: .future, amount: 10, outcome: .owed),
            makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 5, outcome: .pending),
            makeRecord(triggeredAt: date(2026, 6, 4), method: .cause, amount: 5, outcome: .expired),
            makeRecord(triggeredAt: date(2026, 6, 5), method: .wellbeing, amount: 5000, outcome: .completed),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.redirectCount, 2)
        XCTAssertEqual(narrative.totalAmountRedirected, 5)
    }

    // MARK: - Charity Impact Line

    func testCharityLineWithKnownSlugNamesCategory() {
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 5),
            makeRecord(triggeredAt: date(2026, 6, 9), method: .cause, amount: 5),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: knownCharity, now: now
        )

        XCTAssertEqual(
            narrative.charityImpactLine,
            "You redirected 2 sessions to Doctors Without Borders this month. That is $10 toward healthcare."
        )
    }

    func testCharityLineWithUnknownSlugUsesGenericEnding() {
        let localCharity = Charity(name: "River Fund", category: "Local", everyOrgSlug: "river-fund")
        let records = [makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 5)]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: localCharity, now: now
        )

        XCTAssertEqual(
            narrative.charityImpactLine,
            "You redirected 1 session to River Fund this month. That is $5 toward work that matters."
        )
    }

    func testCharityLineNilWithoutCharityRedirectsOrSelectedCharity() {
        let savingsOnly = [makeRecord(triggeredAt: date(2026, 6, 3), method: .future, amount: 5)]
        let charityRecords = [makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 5)]

        let noCharityRedirects = LedgerNarrative.compute(
            period: .month, sessions: [], records: savingsOnly,
            selectedCharity: knownCharity, now: now
        )
        let noSelectedCharity = LedgerNarrative.compute(
            period: .month, sessions: [], records: charityRecords,
            selectedCharity: nil, now: now
        )

        XCTAssertNil(noCharityRedirects.charityImpactLine)
        XCTAssertNil(noSelectedCharity.charityImpactLine)
    }

    // MARK: - Fitness Impact Line

    func testFitnessLineWithPreviousPeriodBaselineComputesPercent() {
        let sessions = [
            // Current month: delta 750
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 1000, fitnessUnlock: 1750),
            // Previous month baseline: delta 500
            makeSession(endedAt: date(2026, 5, 10), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 2000, fitnessUnlock: 2500),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(
            narrative.fitnessImpactLine,
            "Your redirects added 750 steps this month. That is 50% more than last month."
        )
    }

    func testFitnessLineWithoutBaselineOmitsComparisonSentence() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 1000, fitnessUnlock: 1750),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.fitnessImpactLine, "Your redirects added 750 steps this month.")
        XCTAssertFalse(narrative.fitnessImpactLine?.contains("more than") ?? true)
    }

    func testFitnessLineNilWithoutPositiveDeltas() {
        let sessions = [
            // Missing unlock stamp — window expired unmet, no delta.
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 1000, fitnessUnlock: nil),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertNil(narrative.fitnessImpactLine)
    }

    // MARK: - Savings Projection Line

    func testSavingsProjectionMultipliesQuarterTotalByFour() {
        // now = June 15 → Q2 (April–June). The April record sits outside
        // the displayed month but inside the quarter that sets the pace.
        let records = [
            makeRecord(triggeredAt: date(2026, 4, 10), method: .future, amount: 5),
            makeRecord(triggeredAt: date(2026, 6, 1), method: .future, amount: 5),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(
            narrative.savingsProjectionLine,
            "At this pace, your attention redirects $40 to savings this year."
        )
    }

    func testSavingsProjectionContainsNoAdviceLanguage() {
        let records = [makeRecord(triggeredAt: date(2026, 6, 1), method: .future, amount: 5)]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: nil, now: now
        )

        let line = narrative.savingsProjectionLine?.lowercased() ?? ""
        XCTAssertFalse(line.isEmpty)
        for banned in ["return", "invest", "grow", "earn"] {
            XCTAssertFalse(line.contains(banned), "Savings copy must not contain \"\(banned)\"")
        }
    }

    func testSavingsProjectionNilWithoutSavingsRedirectsInPeriod() {
        let records = [makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 5)]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: knownCharity, now: now
        )

        XCTAssertNil(narrative.savingsProjectionLine)
    }

    // MARK: - Empty State

    func testEmptyInputsProduceZerosAndNilLines() {
        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.periodLabel, "This month")
        XCTAssertEqual(narrative.focusHours, 0)
        XCTAssertEqual(narrative.redirectCount, 0)
        XCTAssertEqual(narrative.totalAmountRedirected, 0)
        XCTAssertNil(narrative.charityImpactLine)
        XCTAssertNil(narrative.fitnessImpactLine)
        XCTAssertNil(narrative.savingsProjectionLine)
    }

    // MARK: - Brand Rules

    func testNoProducedLineContainsAnEmDash() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 3600),
            makeSession(endedAt: date(2026, 6, 11), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 1000, fitnessUnlock: 1750),
            makeSession(endedAt: date(2026, 5, 10), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 2000, fitnessUnlock: 2500),
        ]
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 1), method: .future, amount: 5),
            makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 5),
            makeRecord(triggeredAt: date(2026, 6, 5), method: .wellbeing, amount: 5000),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: records,
            selectedCharity: knownCharity, now: now
        )
        let recap = LedgerNarrative.weeklyRecap(
            sessions: sessions, records: records, now: date(2026, 6, 10)
        )

        let allLines = [
            narrative.periodLabel,
            narrative.charityImpactLine,
            narrative.fitnessImpactLine,
            narrative.savingsProjectionLine,
            recap,
        ].compactMap { $0 }

        XCTAssertFalse(allLines.isEmpty)
        for line in allLines {
            XCTAssertFalse(line.contains("\u{2014}"), "Em dash found in: \(line)")
            XCTAssertFalse(line.contains("!"), "Exclamation found in: \(line)")
        }
    }

    // MARK: - Weekly Recap

    func testWeeklyRecapReadsAsWitnessParagraph() {
        // Sessions and records on the same day as `now` are always inside
        // the surrounding week regardless of the locale's first weekday.
        let recapNow = date(2026, 6, 10)
        let sessions = [
            makeSession(endedAt: recapNow, durationSeconds: 3600, outcome: .completed),
            makeSession(endedAt: recapNow, durationSeconds: 1800, outcome: .earlyExit),
        ]
        // "Happened" counts triggered records regardless of outcome — a
        // pending redirect still happened; only the money numbers hold the
        // stricter executed rule.
        let records = [
            makeRecord(triggeredAt: recapNow, method: .future, amount: 5, outcome: .completed),
            makeRecord(triggeredAt: recapNow, method: .cause, amount: 5, outcome: .pending),
        ]

        let recap = LedgerNarrative.weeklyRecap(sessions: sessions, records: records, now: recapNow)

        XCTAssertEqual(
            recap,
            "You focused for 1h 30m across 2 sessions this week. 2 redirects happened. They went to savings and charity. Next week is unwritten."
        )
    }

    func testWeeklyRecapNilWhenNothingHappened() {
        XCTAssertNil(LedgerNarrative.weeklyRecap(sessions: [], records: [], now: now))
    }
}
