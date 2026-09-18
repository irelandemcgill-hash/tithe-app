import XCTest
@testable import Tithe

// MARK: - ScheduleAdoptionTests
//
// Scheduled blocks are sessions (FD-119), Task 1: the pure policy that decides which enabled,
// in-progress, not-yet-consumed-today block should be adopted as a real session, for how many
// minutes, and the once-a-day mark that stops a member who ended early from being re-shielded by
// the same block today. No services, no UserDefaults, no Family Controls — every input is passed
// in (ruling B-2).

final class ScheduleAdoptionTests: XCTestCase {
    private var cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "America/New_York")!; return c }()
    private func date(_ s: String) -> Date { let f = ISO8601DateFormatter(); f.timeZone = cal.timeZone; return f.date(from: s)! }
    // 2026-09-18 is a Friday: Calendar weekday 6.
    private func block(_ id: UUID = UUID(), enabled: Bool = true, start: Int = 13 * 60, end: Int = 14 * 60, apps: Data? = Data([1])) -> ScheduleBlock {
        ScheduleBlock(id: id, isEnabled: enabled, interval: ScheduleInterval(weekday: 6, startMinutes: start, endMinutes: end), appSelectionData: apps)
    }

    func testABlockInProgressIsTheCandidate() {
        let b = block()
        XCTAssertEqual(ScheduleAdoption.candidate(in: [b], now: date("2026-09-18T13:20:00-04:00"), consumedOn: { _ in nil }, calendar: cal), b)
    }
    func testNothingIsACandidateOutsideItsInterval() {
        XCTAssertNil(ScheduleAdoption.candidate(in: [block()], now: date("2026-09-18T12:59:00-04:00"), consumedOn: { _ in nil }, calendar: cal))
        XCTAssertNil(ScheduleAdoption.candidate(in: [block()], now: date("2026-09-18T14:00:00-04:00"), consumedOn: { _ in nil }, calendar: cal))
    }
    func testADisabledBlockIsNeverACandidate() {
        XCTAssertNil(ScheduleAdoption.candidate(in: [block(enabled: false)], now: date("2026-09-18T13:20:00-04:00"), consumedOn: { _ in nil }, calendar: cal))
    }
    func testABlockWithNoAppsIsNeverACandidate() {
        XCTAssertNil(ScheduleAdoption.candidate(in: [block(apps: nil)], now: date("2026-09-18T13:20:00-04:00"), consumedOn: { _ in nil }, calendar: cal),
                     "the engine refuses an empty selection; a block with none is not offered to it")
    }
    func testABlockConsumedTodayIsNotAdoptedAgainToday() {
        let b = block(); let now = date("2026-09-18T13:40:00-04:00")
        XCTAssertNil(ScheduleAdoption.candidate(in: [b], now: now, consumedOn: { _ in "2026-09-18" }, calendar: cal),
                     "a member who ended early is never re-shielded by the same block")
        XCTAssertEqual(ScheduleAdoption.candidate(in: [b], now: now, consumedOn: { _ in "2026-09-11" }, calendar: cal), b,
                       "last Friday's mark does not consume this Friday's block")
    }
    func testTheEarliestStartedOverlappingBlockWins() {
        let a = block(start: 13 * 60, end: 14 * 60), c = block(start: 13 * 60 + 10, end: 15 * 60)
        XCTAssertEqual(ScheduleAdoption.candidate(in: [c, a], now: date("2026-09-18T13:20:00-04:00"), consumedOn: { _ in nil }, calendar: cal), a)
    }
    /// The brief settles the happy case (distinct start minutes); it does not settle a TIE. Two
    /// blocks that both started at the same minute and both contain `now` need a deterministic
    /// answer — `min(startMinutes:)` alone keeps whichever the caller happened to list first, which
    /// is not a decision, it is array order leaking into policy. Broken by `id.uuidString` ascending.
    func testTiesInStartTimeAreBrokenByIdAscending() {
        let lower = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
        let higher = UUID(uuidString: "FFFFFFFF-FFFF-FFFF-FFFF-FFFFFFFFFFFF")!
        let a = block(higher, start: 13 * 60, end: 14 * 60)
        let b = block(lower, start: 13 * 60, end: 14 * 60)
        let now = date("2026-09-18T13:20:00-04:00")
        XCTAssertEqual(ScheduleAdoption.candidate(in: [a, b], now: now, consumedOn: { _ in nil }, calendar: cal), b,
                       "equal start minutes: the smaller id.uuidString wins, regardless of array order")
        XCTAssertEqual(ScheduleAdoption.candidate(in: [b, a], now: now, consumedOn: { _ in nil }, calendar: cal), b,
                       "the same answer whichever order the blocks are listed in")
    }
    func testMinutesToEndRoundsDownAndNeverReturnsZeroOrLess() {
        let b = block()
        XCTAssertEqual(ScheduleAdoption.minutesToEnd(of: b, now: date("2026-09-18T13:20:30-04:00"), calendar: cal), 39)
        XCTAssertNil(ScheduleAdoption.minutesToEnd(of: b, now: date("2026-09-18T13:59:30-04:00"), calendar: cal), "under a minute left starts nothing")
    }
    func testTheDayStampIsTheLocalCalendarDay() {
        XCTAssertEqual(ScheduleAdoption.dayStamp(date("2026-09-18T23:59:00-04:00"), calendar: cal), "2026-09-18")
    }
    /// `dayStamp` must use the PASSED calendar, never `Calendar.current` — the process running the
    /// policy (main app vs. a background-refresh or extension context) must not change which day a
    /// block is marked consumed on. One instant, two calendars, two different local days.
    func testTheDayStampUsesThePassedCalendarNeverCalendarCurrent() {
        var utc = Calendar(identifier: .gregorian); utc.timeZone = TimeZone(identifier: "UTC")!
        let instant = date("2026-09-19T03:30:00Z")
        XCTAssertEqual(ScheduleAdoption.dayStamp(instant, calendar: cal), "2026-09-18",
                       "03:30 UTC is still 23:30 the evening before in America/New_York")
        XCTAssertEqual(ScheduleAdoption.dayStamp(instant, calendar: utc), "2026-09-19",
                       "the same instant, read in UTC, is already the next day")
    }
}
