import XCTest
@testable import Tithe

final class SessionStoreTests: XCTestCase {

    var store: SessionStore!

    override func setUp() {
        super.setUp()
        store = SessionStore()
        store.clear()
    }

    override func tearDown() {
        store.clear()
        store = nil
        super.tearDown()
    }

    // MARK: - Helpers

    private func makeSession(
        durationSeconds: Int = 1800,
        targetDurationSeconds: Int = 1800,
        outcome: SessionOutcome = .completed,
        endedAt: Date = Date()
    ) -> FocusSession {
        FocusSession(
            id: UUID(),
            startedAt: endedAt.addingTimeInterval(-Double(durationSeconds)),
            endedAt: endedAt,
            durationSeconds: durationSeconds,
            targetDurationSeconds: targetDurationSeconds,
            selectedAppNames: ["Instagram"],
            outcome: outcome
        )
    }

    private func dayOffset(_ n: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: n, to: Calendar.current.startOfDay(for: Date()))!
            .addingTimeInterval(3600)  // noon-ish to avoid edge cases
    }

    // MARK: - Persistence Tests

    func testRecordAndReload() throws {
        let session = makeSession()
        store.record(session)

        // Create a fresh store instance — it should load from AppGroup
        let freshStore = SessionStore()
        XCTAssertEqual(freshStore.sessions.count, 1)
        XCTAssertEqual(freshStore.sessions[0].id, session.id)
    }

    func testSessionCodable() throws {
        let now = Date()
        let session = FocusSession(
            id: UUID(),
            startedAt: now.addingTimeInterval(-1800),
            endedAt: now,
            durationSeconds: 1800,
            targetDurationSeconds: 1800,
            selectedAppNames: ["Instagram", "TikTok"],
            outcome: .completed
        )

        let data = try JSONEncoder().encode(session)
        let decoded = try JSONDecoder().decode(FocusSession.self, from: data)

        XCTAssertEqual(decoded.id, session.id)
        XCTAssertEqual(decoded.durationSeconds, session.durationSeconds)
        XCTAssertEqual(decoded.targetDurationSeconds, session.targetDurationSeconds)
        XCTAssertEqual(decoded.selectedAppNames, session.selectedAppNames)
        XCTAssertEqual(decoded.outcome, session.outcome)
        // Dates round-trip through JSON with sub-second precision loss — compare to within 1s
        XCTAssertEqual(decoded.startedAt.timeIntervalSince1970, session.startedAt.timeIntervalSince1970, accuracy: 1.0)
        XCTAssertEqual(decoded.endedAt.timeIntervalSince1970, session.endedAt.timeIntervalSince1970, accuracy: 1.0)
    }

    // MARK: - Streak Tests

    func testStreakZeroWithNoCompleted() {
        XCTAssertEqual(store.streak, 0)
    }

    func testStreakZeroWithOnlyEarlyExit() {
        store.record(makeSession(outcome: .earlyExit, endedAt: dayOffset(0)))
        XCTAssertEqual(store.streak, 0)
    }

    func testStreakOneToday() {
        store.record(makeSession(outcome: .completed, endedAt: dayOffset(0)))
        XCTAssertEqual(store.streak, 1)
    }

    func testStreakConsecutiveDays() {
        store.record(makeSession(outcome: .completed, endedAt: dayOffset(0)))
        store.record(makeSession(outcome: .completed, endedAt: dayOffset(-1)))
        store.record(makeSession(outcome: .completed, endedAt: dayOffset(-2)))
        XCTAssertEqual(store.streak, 3)
    }

    func testStreakBreaksOnGap() {
        // Today and 2 days ago — no session yesterday
        store.record(makeSession(outcome: .completed, endedAt: dayOffset(0)))
        store.record(makeSession(outcome: .completed, endedAt: dayOffset(-2)))
        XCTAssertEqual(store.streak, 1)
    }

    func testEarlyExitExcludedFromStreak() {
        // Early exit today, completed yesterday — today has no completed → streak 0
        store.record(makeSession(outcome: .earlyExit, endedAt: dayOffset(0)))
        store.record(makeSession(outcome: .completed, endedAt: dayOffset(-1)))
        XCTAssertEqual(store.streak, 0)
    }

    // MARK: - Stat Tests

    func testTotalSessionsCountsAll() {
        store.record(makeSession(outcome: .completed))
        store.record(makeSession(outcome: .earlyExit))
        store.record(makeSession(outcome: .interrupted))
        XCTAssertEqual(store.totalSessions, 3)
    }

    func testTotalFocusMinutes() {
        // 1800s = 30 min, 2700s = 45 min → 75 min total
        store.record(makeSession(durationSeconds: 1800, outcome: .completed))
        store.record(makeSession(durationSeconds: 2700, outcome: .earlyExit))
        XCTAssertEqual(store.totalFocusMinutes, 75)
    }

    func testFocusHoursFormatted_zero() {
        // No sessions → "0m"
        XCTAssertEqual(store.focusHoursFormatted, "0m")
    }

    func testFocusHoursFormatted_minutesOnly() {
        // 45 min → "45m"
        store.record(makeSession(durationSeconds: 2700, outcome: .completed))
        XCTAssertEqual(store.focusHoursFormatted, "45m")
    }

    func testFocusHoursFormatted_exactHour() {
        // 60 min → "1h"
        store.record(makeSession(durationSeconds: 3600, outcome: .completed))
        XCTAssertEqual(store.focusHoursFormatted, "1h")
    }

    func testFocusHoursFormatted_hoursAndMinutes() {
        // 90 min → "1h 30m"
        store.record(makeSession(durationSeconds: 5400, outcome: .completed))
        XCTAssertEqual(store.focusHoursFormatted, "1h 30m")
    }
}
