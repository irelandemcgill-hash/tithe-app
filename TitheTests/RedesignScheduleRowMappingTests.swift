import XCTest
@testable import Tithe

/// Part 2 plan 3, Task 3 (G9; ruling C3). Pins the blocks-to-rows mapping: one row per distinct
/// slot in first-appearance order, the day set behind each row's trailing value, and the compact
/// time-range note the frame draws.
final class RedesignScheduleRowMappingTests: XCTestCase {

    private func block(day: Int, hour: Int, minute: Int = 0, duration: Int) -> StartingScheduleBlock {
        StartingScheduleBlock(dayOfWeek: day, startHour: hour, startMinute: minute, durationMinutes: duration,
                              redirectMethod: "future", redirectAmount: 25, appSelectionData: nil)
    }

    private func weekdayDraft(timing: AttentionTiming, amount: FocusAmount) -> (IntakeAnswers, [StartingScheduleBlock]) {
        let answers = IntakeAnswers(timing: timing, amount: amount, days: .weekdays)
        let signal = AuditSignal(selectedPlatformCount: 2, titheMethod: "future", titheAmount: 25, appSelectionData: nil)
        return (answers, StartingScheduleBuilder.build(answers: answers, signal: signal))
    }

    // MARK: - grouping

    func test_weekdayDraftGroupsFiveBlocksIntoOneRow() {
        let (answers, blocks) = weekdayDraft(timing: .morning, amount: .oneShortBlock)
        XCTAssertEqual(blocks.count, 5, "the builder emits one block per weekday")
        let rows = RedesignScheduleRowMapping.rows(answers: answers, blocks: blocks)
        XCTAssertEqual(rows.count, 1)
        XCTAssertEqual(rows[0].label, "Mornings")
        XCTAssertEqual(rows[0].value, "Mon–Fri")
        XCTAssertEqual(rows[0].note, "8:00–8:30 AM")
    }

    func test_twoBlockAmountYieldsTwoRowsInSlotOrder() {
        let (answers, blocks) = weekdayDraft(timing: .workday, amount: .coupleBlocks)
        XCTAssertEqual(blocks.count, 10)
        let rows = RedesignScheduleRowMapping.rows(answers: answers, blocks: blocks)
        XCTAssertEqual(rows.count, 2)
        XCTAssertEqual(rows.map(\.label), ["During the workday", "During the workday"], "the label is the member's declared timing, on every row (FD-28)")
        XCTAssertEqual(rows.map(\.note), ["10:00–10:45 AM", "3:00–3:45 PM"])
        XCTAssertEqual(rows.map(\.value), ["Mon–Fri", "Mon–Fri"])
    }

    /// *** NAMED MUTANT (b) — grouping by day instead of by slot would yield one row per weekday. ***
    func test_groupsKeyOnSlotNotDay() {
        let blocks = [block(day: 2, hour: 8, duration: 30), block(day: 3, hour: 8, duration: 30), block(day: 2, hour: 13, duration: 30)]
        let groups = RedesignScheduleRowMapping.groups(in: blocks)
        XCTAssertEqual(groups.count, 2)
        XCTAssertEqual(groups[0].days, [2, 3])
        XCTAssertEqual(groups[1].days, [2])
    }

    func test_emptyDraftYieldsNoRows() {
        let answers = IntakeAnswers(timing: .evening, amount: .oneShortBlock, days: .custom([]))
        XCTAssertTrue(RedesignScheduleRowMapping.rows(answers: answers, blocks: []).isEmpty)
    }

    // MARK: - trailing value

    func test_coverageLabelsDailyMonFriSatSunAndFallback() {
        XCTAssertEqual(RedesignScheduleRowMapping.coverageLabel(days: Set(1...7)), "Daily")
        XCTAssertEqual(RedesignScheduleRowMapping.coverageLabel(days: [2, 3, 4, 5, 6]), "Mon–Fri")
        XCTAssertEqual(RedesignScheduleRowMapping.coverageLabel(days: [1, 7]), "Sat–Sun")
        let fallback = RedesignScheduleRowMapping.coverageLabel(days: [2, 4])
        let symbols = Calendar.current.shortWeekdaySymbols
        XCTAssertEqual(fallback, "\(symbols[1]), \(symbols[3])")
    }

    func test_everyDayDraftReadsDaily() {
        let answers = IntakeAnswers(timing: .evening, amount: .oneShortBlock, days: .everyDay)
        let signal = AuditSignal(selectedPlatformCount: 0, titheMethod: nil, titheAmount: 0, appSelectionData: nil)
        let rows = RedesignScheduleRowMapping.rows(answers: answers, blocks: StartingScheduleBuilder.build(answers: answers, signal: signal))
        XCTAssertEqual(rows.map(\.value), ["Daily"])
        XCTAssertEqual(rows.map(\.note), ["6:00–6:30 PM"])
    }

    // MARK: - note

    /// *** NAMED MUTANT (c) — always printing both meridiems would render "8:00 AM–8:30 AM". ***
    func test_timeRangeSharesMeridiemAndSplitsAcrossNoon() {
        XCTAssertEqual(RedesignScheduleRowMapping.timeRange(startHour: 8, startMinute: 0, durationMinutes: 30), "8:00–8:30 AM")
        XCTAssertEqual(RedesignScheduleRowMapping.timeRange(startHour: 11, startMinute: 30, durationMinutes: 90), "11:30 AM–1:00 PM")
        XCTAssertEqual(RedesignScheduleRowMapping.timeRange(startHour: 20, startMinute: 0, durationMinutes: 45), "8:00–8:45 PM")
        XCTAssertEqual(RedesignScheduleRowMapping.timeRange(startHour: 0, startMinute: 5, durationMinutes: 10), "12:05–12:15 AM")
        XCTAssertEqual(RedesignScheduleRowMapping.timeRange(startHour: 23, startMinute: 30, durationMinutes: 60), "11:30 PM–12:30 AM")
    }

    func test_frameRowsAreReproducibleFromTheMapping() {
        // The frame's own three notes (`Tithe Prototype.dc.html:1270-1274`) come out of the same
        // formatter, so the fixture and the live route share one grammar.
        XCTAssertEqual(RedesignScheduleRowMapping.timeRange(startHour: 7, startMinute: 0, durationMinutes: 90), "7:00–8:30 AM")
        XCTAssertEqual(RedesignScheduleRowMapping.timeRange(startHour: 9, startMinute: 0, durationMinutes: 150), "9:00–11:30 AM")
        XCTAssertEqual(RedesignScheduleRowMapping.timeRange(startHour: 21, startMinute: 30, durationMinutes: 90), "9:30–11:00 PM")
    }
}
