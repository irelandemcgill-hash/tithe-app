import XCTest
@testable import Tithe

final class ScheduledOccurrenceTests: XCTestCase {

    /// 1970-01-01, 09:00–11:00 UTC.
    static let windowStart = Date(timeIntervalSince1970: 32_400)
    static let windowEnd   = Date(timeIntervalSince1970: 39_600)

    private func session(from start: TimeInterval, to end: TimeInterval,
                         outcome: SessionOutcome) -> FocusSession {
        FocusSession(id: UUID(),
                     startedAt: Date(timeIntervalSince1970: start),
                     endedAt: Date(timeIntervalSince1970: end),
                     durationSeconds: Int(end - start),
                     targetDurationSeconds: Int(end - start),
                     selectedAppNames: [], outcome: outcome,
                     sessionIntent: nil, source: nil,
                     fitnessAtRedirectStart: nil, fitnessAtUnlock: nil)
    }

    func testAWindowThatHasNotPassedIsPending() {
        XCTAssertEqual(OccurrenceEvaluator.outcome(
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            sessions: [], now: Date(timeIntervalSince1970: 36_000)), .pending,
            "a window is not judgeable until it has passed")
    }

    func testAPassedWindowWithNoSessionIsNotStarted() {
        XCTAssertEqual(OccurrenceEvaluator.outcome(
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            sessions: [], now: Date(timeIntervalSince1970: 50_000)), .notStarted)
    }

    func testACompletedSessionOverlappingTheWindowIsKept() {
        XCTAssertEqual(OccurrenceEvaluator.outcome(
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            sessions: [session(from: 33_000, to: 38_000, outcome: .completed)],
            now: Date(timeIntervalSince1970: 50_000)), .kept)
    }

    func testAnInterruptedSessionIsKeptNotEndedEarly() {
        XCTAssertEqual(OccurrenceEvaluator.outcome(
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            sessions: [session(from: 33_000, to: 34_000, outcome: .interrupted)],
            now: Date(timeIntervalSince1970: 50_000)), .kept,
            "a crash or an incoming call is not the member ending early — recording it as such blames them for something they did not do (§2.2)")
    }

    func testOnlyAMemberEndingEarlyRecordsEndedEarly() {
        XCTAssertEqual(OccurrenceEvaluator.outcome(
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            sessions: [session(from: 33_000, to: 34_000, outcome: .earlyExit)],
            now: Date(timeIntervalSince1970: 50_000)), .endedEarly)
    }

    func testASessionEndingExactlyAtTheWindowStartDoesNotOverlap() {
        XCTAssertEqual(OccurrenceEvaluator.outcome(
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            sessions: [session(from: 20_000, to: 32_400, outcome: .completed)],
            now: Date(timeIntervalSince1970: 50_000)), .notStarted,
            "touching is not overlapping — a session that ended as the window opened protected none of it")
    }

    func testASettledOccurrenceKnowsItIsSettled() {
        var occurrence = ScheduledOccurrence(
            scheduleID: UUID(), date: Self.windowStart,
            plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
            outcome: .pending, evaluatedAt: nil)
        XCTAssertFalse(occurrence.isSettled)
        occurrence.outcome = .kept
        occurrence.evaluatedAt = Date(timeIntervalSince1970: 50_000)
        XCTAssertTrue(occurrence.isSettled)
    }

    // MARK: Merge — a settled occurrence is never rewritten

    func testAnIncomingOccurrenceNeverOverwritesASettledOne() {
        let id = UUID()
        let day = Date(timeIntervalSince1970: 0)
        let settled = ScheduledOccurrence(scheduleID: id, date: day,
                                          plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                          outcome: .kept, evaluatedAt: Date(timeIntervalSince1970: 50_000))
        let contradicting = ScheduledOccurrence(scheduleID: id, date: day,
                                                plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                                outcome: .notStarted, evaluatedAt: Date(timeIntervalSince1970: 90_000))

        let merged = OccurrenceMerge.merged(existing: [settled], incoming: [contradicting])

        XCTAssertEqual(merged.count, 1)
        XCTAssertEqual(merged.first?.outcome, .kept,
                       "a record of what a member did must never acquire the ability to rewrite their history")
    }

    func testAnOccurrenceForANewDayIsAppended() {
        let id = UUID()
        let first = ScheduledOccurrence(scheduleID: id, date: Date(timeIntervalSince1970: 0),
                                        plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                        outcome: .kept, evaluatedAt: Date(timeIntervalSince1970: 50_000))
        let second = ScheduledOccurrence(scheduleID: id, date: Date(timeIntervalSince1970: 86_400),
                                         plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                         outcome: .notStarted, evaluatedAt: Date(timeIntervalSince1970: 140_000))

        XCTAssertEqual(OccurrenceMerge.merged(existing: [first], incoming: [second]).count, 2)
    }

    func testTwoSchedulesOnTheSameDayAreBothKept() {
        let day = Date(timeIntervalSince1970: 0)
        let morning = ScheduledOccurrence(scheduleID: UUID(), date: day,
                                          plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                          outcome: .kept, evaluatedAt: Date(timeIntervalSince1970: 50_000))
        let evening = ScheduledOccurrence(scheduleID: UUID(), date: day,
                                          plannedStart: Date(timeIntervalSince1970: 64_800),
                                          plannedEnd: Date(timeIntervalSince1970: 72_000),
                                          outcome: .notStarted, evaluatedAt: Date(timeIntervalSince1970: 80_000))

        XCTAssertEqual(OccurrenceMerge.merged(existing: [morning], incoming: [evening]).count, 2,
                       "identity is schedule AND day — two windows on one date are two records")
    }

    // MARK: Store

    func testAnEmptyOccurrenceStoreReturnsNoRecords() {
        XCTAssertTrue(ScheduledOccurrenceStore(defaults: Self.freshOccurrenceDefaults()).all().isEmpty,
                      "no history is an empty list — an empty history is a valid state, unlike an unreadable one")
    }

    func testRecordedOccurrencesLoadBackIdentically() {
        let defaults = Self.freshOccurrenceDefaults()
        let store = ScheduledOccurrenceStore(defaults: defaults)
        let occurrence = ScheduledOccurrence(scheduleID: UUID(), date: Date(timeIntervalSince1970: 0),
                                             plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                             outcome: .kept, evaluatedAt: Date(timeIntervalSince1970: 50_000))
        store.record([occurrence])
        XCTAssertEqual(store.all(), [occurrence])
    }

    func testAnUnreadableRecordIsNeverOverwritten() {
        let defaults = Self.freshOccurrenceDefaults()
        defaults.set(Data("not json".utf8), forKey: AppGroup.Keys.clarityOccurrences)
        let store = ScheduledOccurrenceStore(defaults: defaults)

        XCTAssertTrue(store.all().isEmpty, "an unreadable history reads as empty")

        store.record([ScheduledOccurrence(scheduleID: UUID(), date: Date(timeIntervalSince1970: 0),
                                          plannedStart: Self.windowStart, plannedEnd: Self.windowEnd,
                                          outcome: .kept, evaluatedAt: Date(timeIntervalSince1970: 50_000))])

        XCTAssertEqual(defaults.data(forKey: AppGroup.Keys.clarityOccurrences),
                       Data("not json".utf8),
                       "refusing to write over an unreadable record follows SessionStore.swift:121 and IntentionStore — a decode failure must never become data loss")
    }

    private static func freshOccurrenceDefaults() -> UserDefaults {
        let name = "tithe.tests.occurrences.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    // MARK: Enumeration

    /// Every calendar test pins its zone. A test that passes only in the zone
    /// it was written in is not a pin — this lane shipped one earlier today.
    private static func utc() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    func testEnumerationYieldsOnlyDatesMatchingTheSchedulesWeekday() {
        let calendar = Self.utc()
        // 1970-01-01 was a Thursday (weekday 5).
        let from = Date(timeIntervalSince1970: 0)
        let through = Date(timeIntervalSince1970: 14 * 86_400)

        let thursdays = OccurrenceReconciler.datesNeedingOccurrences(
            scheduleDayOfWeek: 5, after: from, through: through, calendar: calendar)

        XCTAssertEqual(thursdays.count, 2,
                       "two Thursdays fall strictly after day 0 and on or before day 14")
        for day in thursdays {
            XCTAssertEqual(calendar.component(.weekday, from: day), 5)
        }
    }

    func testEnumerationExcludesTheWatermarkDayItself() {
        let calendar = Self.utc()
        let thursday = Date(timeIntervalSince1970: 0)
        XCTAssertTrue(OccurrenceReconciler.datesNeedingOccurrences(
            scheduleDayOfWeek: 5, after: thursday, through: thursday, calendar: calendar).isEmpty,
            "the watermark day is already evaluated — re-enumerating it would re-judge settled history")
    }

    // MARK: Daylight saving

    func testAWindowThatDoesNotExistOnASpringForwardDayProducesNoOccurrence() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        // 2026-03-08: clocks jump 02:00 -> 03:00 in America/New_York.
        var components = DateComponents()
        components.year = 2026; components.month = 3; components.day = 8
        let day = calendar.date(from: components)!

        // A window nominally at 02:30, which does not exist on this date.
        let nominalStart = calendar.date(from: DateComponents(hour: 2, minute: 30))!
        let nominalEnd = calendar.date(from: DateComponents(hour: 2, minute: 45))!

        XCTAssertNil(OccurrenceReconciler.plannedWindow(
            on: day, startTime: nominalStart, endTime: nominalEnd, calendar: calendar),
            "§2.3 absence over invention — a window that could not have happened is not one a member failed to keep")
    }

    func testANormalDayProducesAWindowAtTheScheduledTime() {
        let calendar = Self.utc()
        var components = DateComponents()
        components.year = 2026; components.month = 6; components.day = 10
        let day = calendar.date(from: components)!
        let nominalStart = calendar.date(from: DateComponents(hour: 9, minute: 0))!
        let nominalEnd = calendar.date(from: DateComponents(hour: 11, minute: 0))!

        let window = OccurrenceReconciler.plannedWindow(
            on: day, startTime: nominalStart, endTime: nominalEnd, calendar: calendar)

        XCTAssertNotNil(window)
        XCTAssertEqual(calendar.component(.hour, from: window!.start), 9)
        XCTAssertEqual(calendar.component(.hour, from: window!.end), 11)
    }
}
