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
