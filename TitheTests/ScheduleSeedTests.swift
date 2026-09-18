import XCTest
@testable import Tithe

/// Plan "scheduled blocks are sessions", Task 4. The seed's DATE ARITHMETIC only — the part that
/// decides which weekday the seeded block belongs to and where its two ends land. Everything else
/// the seed does (a SwiftData insert, the standing terms) is exercised by the simulator captures
/// the task exists to produce; this is the piece that can be wrong silently and only shows up as
/// "the block was not in progress after all".
///
/// Fixed calendar, fixed dates: 2026-09-18 is a Friday, Calendar weekday 6.
final class ScheduleSeedTests: XCTestCase {

    private let cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "America/New_York")!
        return c
    }()

    private func date(_ s: String) -> Date {
        let f = ISO8601DateFormatter()
        f.timeZone = cal.timeZone
        f.formatOptions = [.withInternetDateTime]
        return f.date(from: s)!
    }

    func testTheWindowOpensTenMinutesAgoAndClosesAtTheMinutesAsked() throws {
        let now = date("2026-09-18T13:20:00-04:00")
        let w = try XCTUnwrap(ScheduleSeed.window(minutesLeft: 40, now: now, calendar: cal))
        XCTAssertEqual(w.dayOfWeek, 6, "today's Calendar weekday, so the block's interval contains now")
        XCTAssertEqual(w.start, date("2026-09-18T13:10:00-04:00"), "started ten minutes ago: in progress, not starting")
        XCTAssertEqual(w.end, date("2026-09-18T14:00:00-04:00"), "now + the minutes asked for")
        XCTAssertLessThan(w.start, now)
        XCTAssertGreaterThan(w.end, now)
    }

    func testBothEndsLandOnTodayAndOnlyToday() throws {
        let now = date("2026-09-18T13:20:00-04:00")
        let w = try XCTUnwrap(ScheduleSeed.window(minutesLeft: 40, now: now, calendar: cal))
        let day = cal.dateComponents([.year, .month, .day], from: now)
        XCTAssertEqual(cal.dateComponents([.year, .month, .day], from: w.start), day)
        XCTAssertEqual(cal.dateComponents([.year, .month, .day], from: w.end), day)
    }

    func testAWindowThatWouldStartYesterdayIsRefused() {
        // 00:05 — ten minutes back is yesterday, and a block whose weekday is today's would then
        // not contain `now` at all. Refused rather than clamped: a clamped start still produces a
        // block, and a block that silently is not the one asked for is worse than no capture.
        XCTAssertNil(ScheduleSeed.window(minutesLeft: 40, now: date("2026-09-19T00:05:00-04:00"), calendar: cal))
        XCTAssertNil(ScheduleSeed.window(minutesLeft: 40, now: date("2026-09-19T00:09:59-04:00"), calendar: cal))
        XCTAssertNotNil(ScheduleSeed.window(minutesLeft: 40, now: date("2026-09-19T00:10:00-04:00"), calendar: cal))
    }

    func testAWindowThatWouldEndTomorrowIsRefused() {
        // 23:40 + 40 minutes = 00:20 tomorrow. `ScheduleInterval` is a same-day minute range
        // (`startMinutes ..< endMinutes`), so a wrapped end is not representable.
        XCTAssertNil(ScheduleSeed.window(minutesLeft: 40, now: date("2026-09-18T23:40:00-04:00"), calendar: cal))
        XCTAssertNil(ScheduleSeed.window(minutesLeft: 40, now: date("2026-09-18T23:59:00-04:00"), calendar: cal))
        XCTAssertNotNil(ScheduleSeed.window(minutesLeft: 19, now: date("2026-09-18T23:40:00-04:00"), calendar: cal))
    }

    func testANonPositiveOrAbsurdMinutesLeftIsRefused() {
        let now = date("2026-09-18T13:20:00-04:00")
        XCTAssertNil(ScheduleSeed.window(minutesLeft: 0, now: now, calendar: cal))
        XCTAssertNil(ScheduleSeed.window(minutesLeft: -5, now: now, calendar: cal))
        XCTAssertNil(ScheduleSeed.window(minutesLeft: 1_441, now: now, calendar: cal))
    }

    /// The seeded window must be a block the shipping policy calls a candidate and sizes the way
    /// the argument asked — the seed and `ScheduleAdoption` agreeing is the whole point of it.
    func testTheSeededWindowIsAdoptableForTheMinutesAsked() throws {
        let now = date("2026-09-18T13:20:00-04:00")
        let w = try XCTUnwrap(ScheduleSeed.window(minutesLeft: 40, now: now, calendar: cal))
        let block = ScheduleBlock(
            id: ScheduleSeed.blockID,
            isEnabled: true,
            interval: ScheduleInterval(
                weekday: w.dayOfWeek,
                startMinutes: cal.component(.hour, from: w.start) * 60 + cal.component(.minute, from: w.start),
                endMinutes: cal.component(.hour, from: w.end) * 60 + cal.component(.minute, from: w.end)),
            appSelectionData: Data([1]))
        XCTAssertEqual(ScheduleAdoption.candidate(in: [block], now: now, consumedOn: { _ in nil }, calendar: cal), block)
        XCTAssertEqual(ScheduleAdoption.minutesToEnd(of: block, now: now, calendar: cal), 40)
    }
}
