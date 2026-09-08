import XCTest
@testable import Tithe

// MARK: - StartingScheduleBuilderTests
//
// Verifies the pure Starting Schedule generator (Phase 1):
//   - day resolution (everyDay / weekdays / custom normalization)
//   - block count + duration per FocusAmount
//   - timing anchors map to the right start hours
//   - method / amount / app selection are copied onto every block
//   - the "considered starting point" invariant: never more than 2 blocks/day,
//     never all-day, ≤2h total/day
//   - the anti-escalation invariant: audit platform count does NOT change the
//     generated schedule
//
// All pure — no SwiftData, no Apple frameworks, no persistence.

final class StartingScheduleBuilderTests: XCTestCase {

    // MARK: - Helpers

    private func signal(
        platforms: Int = 3,
        method: String? = TitheMethod.future.rawValue,
        amount: Double = 10,
        appData: Data? = Data([0x01, 0x02])
    ) -> AuditSignal {
        AuditSignal(
            selectedPlatformCount: platforms,
            titheMethod: method,
            titheAmount: amount,
            appSelectionData: appData
        )
    }

    // MARK: - Day Resolution

    func testResolveEveryDayReturnsAllSevenDays() {
        XCTAssertEqual(StartingScheduleBuilder.resolveDays(.everyDay), [1, 2, 3, 4, 5, 6, 7])
    }

    func testResolveWeekdaysReturnsMondayThroughFriday() {
        // Calendar convention: 1=Sun … 7=Sat, so weekdays = 2…6.
        XCTAssertEqual(StartingScheduleBuilder.resolveDays(.weekdays), [2, 3, 4, 5, 6])
    }

    func testResolveCustomNormalizesDedupesSortsAndDropsOutOfRange() {
        let resolved = StartingScheduleBuilder.resolveDays(.custom([5, 2, 2, 9, 0, 7]))
        XCTAssertEqual(resolved, [2, 5, 7], "Dedupe, sort, and drop out-of-range (9, 0)")
    }

    func testResolveCustomEmptyReturnsEmpty() {
        XCTAssertTrue(StartingScheduleBuilder.resolveDays(.custom([])).isEmpty)
    }

    // MARK: - Empty Day Set Produces No Blocks

    func testEmptyCustomCoverageProducesNoBlocks() {
        let answers = IntakeAnswers(timing: .morning, amount: .oneShortBlock, days: .custom([]))
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: signal())
        XCTAssertTrue(blocks.isEmpty)
    }

    // MARK: - Block Count

    func testOneShortBlockProducesOneBlockPerDay() {
        let answers = IntakeAnswers(timing: .morning, amount: .oneShortBlock, days: .everyDay)
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: signal())
        XCTAssertEqual(blocks.count, 7, "1 block/day × 7 days")
    }

    func testCoupleBlocksProducesTwoBlocksPerDay() {
        let answers = IntakeAnswers(timing: .morning, amount: .coupleBlocks, days: .weekdays)
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: signal())
        XCTAssertEqual(blocks.count, 10, "2 blocks/day × 5 weekdays")
    }

    func testStructuredDayProducesTwoBlocksPerDay() {
        let answers = IntakeAnswers(timing: .workday, amount: .structuredDay, days: .everyDay)
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: signal())
        XCTAssertEqual(blocks.count, 14, "2 blocks/day × 7 days")
    }

    // MARK: - Duration

    func testDurationByAmount() {
        let day: DayCoverage = .custom([2])

        let short = StartingScheduleBuilder.build(
            answers: IntakeAnswers(timing: .morning, amount: .oneShortBlock, days: day),
            signal: signal()
        )
        XCTAssertEqual(short.first?.durationMinutes, 30)

        let couple = StartingScheduleBuilder.build(
            answers: IntakeAnswers(timing: .morning, amount: .coupleBlocks, days: day),
            signal: signal()
        )
        XCTAssertEqual(couple.first?.durationMinutes, 45)

        let structured = StartingScheduleBuilder.build(
            answers: IntakeAnswers(timing: .morning, amount: .structuredDay, days: day),
            signal: signal()
        )
        XCTAssertEqual(structured.first?.durationMinutes, 60)
    }

    // MARK: - Timing Anchors

    func testMorningTimingStartsAtEight() {
        let answers = IntakeAnswers(timing: .morning, amount: .oneShortBlock, days: .custom([2]))
        let block = StartingScheduleBuilder.build(answers: answers, signal: signal()).first
        XCTAssertEqual(block?.startHour, 8)
        XCTAssertEqual(block?.startMinute, 0)
    }

    func testEveningTwoBlocksUseDistinctAscendingStartHours() {
        let answers = IntakeAnswers(timing: .evening, amount: .coupleBlocks, days: .custom([2]))
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: signal())
        XCTAssertEqual(blocks.count, 2)
        XCTAssertEqual(blocks[0].startHour, 18)
        XCTAssertEqual(blocks[1].startHour, 20)
        XCTAssertLessThan(blocks[0].startHour, blocks[1].startHour, "Blocks within a day ascend by start time")
    }

    func testLateNightSecondBlockStillLandsBeforeMidnight() {
        let answers = IntakeAnswers(timing: .lateNight, amount: .structuredDay, days: .custom([2]))
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: signal())
        for block in blocks {
            let endMinutes = block.startHour * 60 + block.startMinute + block.durationMinutes
            XCTAssertLessThanOrEqual(endMinutes, 24 * 60, "A block must not spill past midnight")
        }
    }

    // MARK: - Signal Propagation

    func testMethodAmountAndAppDataCopiedToEveryBlock() {
        let appData = Data([0xAA, 0xBB, 0xCC])
        let s = signal(method: TitheMethod.cause.rawValue, amount: 25, appData: appData)
        let answers = IntakeAnswers(timing: .workday, amount: .coupleBlocks, days: .everyDay)
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: s)

        XCTAssertFalse(blocks.isEmpty)
        for block in blocks {
            XCTAssertEqual(block.redirectMethod, TitheMethod.cause.rawValue)
            XCTAssertEqual(block.redirectAmount, 25, accuracy: 0.001)
            XCTAssertEqual(block.appSelectionData, appData)
        }
    }

    func testNilMethodAndNilAppDataPropagate() {
        let s = signal(method: nil, amount: 0, appData: nil)
        let answers = IntakeAnswers(timing: .morning, amount: .oneShortBlock, days: .custom([3]))
        let block = StartingScheduleBuilder.build(answers: answers, signal: s).first
        XCTAssertNil(block?.redirectMethod)
        XCTAssertNil(block?.appSelectionData)
        XCTAssertEqual(block?.redirectAmount, 0)
    }

    // MARK: - Day Assignment

    func testBlocksCoverExactlyTheResolvedDays() {
        let answers = IntakeAnswers(timing: .morning, amount: .coupleBlocks, days: .weekdays)
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: signal())
        let coveredDays = Set(blocks.map(\.dayOfWeek))
        XCTAssertEqual(coveredDays, [2, 3, 4, 5, 6])
    }

    func testBlocksEmittedInAscendingDayOrder() {
        let answers = IntakeAnswers(timing: .morning, amount: .oneShortBlock, days: .everyDay)
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: signal())
        let days = blocks.map(\.dayOfWeek)
        XCTAssertEqual(days, days.sorted(), "Blocks are emitted grouped by ascending day")
    }

    // MARK: - "Considered Starting Point" Invariant

    func testNeverMoreThanTwoBlocksPerDayAndNeverAllDay() {
        // Exhaustively check every (timing, amount, everyDay) combination.
        for timing in AttentionTiming.allCases {
            for amount in FocusAmount.allCases {
                let answers = IntakeAnswers(timing: timing, amount: amount, days: .everyDay)
                let blocks = StartingScheduleBuilder.build(answers: answers, signal: signal())
                let byDay = Dictionary(grouping: blocks, by: \.dayOfWeek)
                for (day, dayBlocks) in byDay {
                    XCTAssertLessThanOrEqual(dayBlocks.count, 2, "Day \(day): never more than 2 blocks (timing=\(timing), amount=\(amount))")
                    let totalMinutes = dayBlocks.reduce(0) { $0 + $1.durationMinutes }
                    XCTAssertLessThanOrEqual(totalMinutes, 120, "Day \(day): never an all-day lockdown — ≤2h/day (timing=\(timing), amount=\(amount))")
                }
            }
        }
    }

    // MARK: - Anti-Escalation Invariant

    func testAuditPlatformCountDoesNotChangeTheSchedule() {
        let answers = IntakeAnswers(timing: .workday, amount: .structuredDay, days: .everyDay)
        let light = StartingScheduleBuilder.build(answers: answers, signal: signal(platforms: 1))
        let heavy = StartingScheduleBuilder.build(answers: answers, signal: signal(platforms: 7))

        // Same count and same block shapes regardless of audit intensity.
        XCTAssertEqual(light.count, heavy.count, "Audit platform count must not change block count")
        XCTAssertEqual(light, heavy, "A heavier audit must NOT produce a heavier schedule (anti-escalation)")
    }

    // MARK: - Celebration Hour Derivation (Onboarding Redesign Task 11, OB-1)
    //
    // `earliestStartHour(in:)` — the pure derivation behind celebration's
    // dynamic "You start reclaiming tomorrow at {hour}." line
    // (`CopyBank.Celebration.reclaimLine(startHour24:)` formats the output).
    // NAMED MUTANT: hardcoding this function's body to `return 7` must kill
    // `testEarliestStartHourMatchesTheWorkdayAnchorNotSeven` (workday's
    // anchor is 10, not 7) — see task-11-report.md for the kill/restore log.

    func testEarliestStartHourIsNilForAnEmptyDraft() {
        XCTAssertNil(StartingScheduleBuilder.earliestStartHour(in: []),
                     "no blocks — the 'Start from nothing' / empty-day-set case — must report no hour, never a fabricated default")
    }

    func testEarliestStartHourMatchesTheSingleBlocksOwnHour() {
        let answers = IntakeAnswers(timing: .morning, amount: .oneShortBlock, days: .custom([2]))
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: signal())
        XCTAssertEqual(StartingScheduleBuilder.earliestStartHour(in: blocks), 8, "morning's anchor is 8:00")
    }

    /// The named mutant's kill target: a hardcoded `return 7` passes every
    /// OTHER test in this file (none of them happens to assert exactly 7
    /// except this one's sibling), but workday's first anchor is 10 — this
    /// draft's true earliest hour — so a hardcoded 7 fails here and only
    /// here in a way that names the mutant precisely.
    func testEarliestStartHourMatchesTheWorkdayAnchorNotSeven() {
        let answers = IntakeAnswers(timing: .workday, amount: .coupleBlocks, days: .everyDay)
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: signal())
        XCTAssertEqual(StartingScheduleBuilder.earliestStartHour(in: blocks), 10,
                       "workday's first anchor is 10:00 — a hardcoded 'always 7' derivation must fail this assertion")
    }

    func testEarliestStartHourPicksTheEarlierOfTwoBlocksInTheSameDay() {
        let answers = IntakeAnswers(timing: .evening, amount: .coupleBlocks, days: .custom([2]))
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: signal())
        XCTAssertEqual(blocks.map(\.startHour).sorted(), [18, 20])
        XCTAssertEqual(StartingScheduleBuilder.earliestStartHour(in: blocks), 18,
                       "evening's earlier anchor (18:00) wins over the later one (20:00)")
    }

    func testEarliestStartHourIsMinuteAware() {
        // A 7:45 block must outrank an 8:00 block even though both would
        // format to a member-facing hour of "8" — the derivation itself
        // stays minute-precise; only the CELEBRATION SENTENCE drops minutes.
        let earlier = StartingScheduleBlock(dayOfWeek: 2, startHour: 7, startMinute: 45,
                                             durationMinutes: 30, redirectMethod: nil,
                                             redirectAmount: 0, appSelectionData: nil)
        let later = StartingScheduleBlock(dayOfWeek: 3, startHour: 8, startMinute: 0,
                                           durationMinutes: 30, redirectMethod: nil,
                                           redirectAmount: 0, appSelectionData: nil)
        XCTAssertEqual(StartingScheduleBuilder.earliestStartHour(in: [later, earlier]), 7,
                       "7:45 starts before 8:00 regardless of array order")
    }

    func testEarliestStartHourIgnoresWhichDayTheEarliestBlockFallsOn() {
        // Two blocks starting at the same time of day, on different days,
        // both resolve to that same hour — only time-of-day matters.
        let answers = IntakeAnswers(timing: .morning, amount: .oneShortBlock, days: .weekdays)
        let blocks = StartingScheduleBuilder.build(answers: answers, signal: signal())
        XCTAssertEqual(Set(blocks.map(\.dayOfWeek)).count, 5, "five weekday blocks, same anchor")
        XCTAssertEqual(StartingScheduleBuilder.earliestStartHour(in: blocks), 8)
    }
}
