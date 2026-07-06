import XCTest
@testable import Tithe

final class TimeRestitutionEngineTests: XCTestCase {

    // MARK: - Fixtures

    private func date(_ month: Int, _ day: Int, hour: Int, minute: Int = 0) -> Date {
        var components = DateComponents()
        components.year = 2026
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        return Calendar.current.date(from: components)!
    }

    private func session(
        targetMinutes: Int,
        servedMinutes: Int,
        outcome: SessionOutcome,
        brokenAt: Date,
        intent: String? = nil
    ) -> FocusSession {
        FocusSession(
            id: UUID(),
            startedAt: brokenAt.addingTimeInterval(-TimeInterval(servedMinutes * 60)),
            endedAt: brokenAt,
            durationSeconds: servedMinutes * 60,
            targetDurationSeconds: targetMinutes * 60,
            selectedAppNames: ["Instagram"],
            outcome: outcome,
            sessionIntent: intent
        )
    }

    // MARK: - Proposal

    func testCompletedSessionOwesNothing() {
        let kept = session(targetMinutes: 25, servedMinutes: 25, outcome: .completed,
                           brokenAt: date(6, 1, hour: 10))
        XCTAssertNil(TimeRestitutionEngine.proposal(for: kept))
    }

    func testEarlyExitOwesTheUnservedMinutes() {
        let broken = session(targetMinutes: 45, servedMinutes: 20, outcome: .earlyExit,
                             brokenAt: date(6, 1, hour: 10), intent: "the book")
        let proposal = TimeRestitutionEngine.proposal(for: broken)
        XCTAssertEqual(proposal?.owedMinutes, 25)
        XCTAssertEqual(proposal?.intent, "the book")
    }

    func testShortfallUnderTheFloorIsForgiven() {
        let nearlyKept = session(targetMinutes: 25, servedMinutes: 22, outcome: .earlyExit,
                                 brokenAt: date(6, 1, hour: 10))
        XCTAssertNil(TimeRestitutionEngine.proposal(for: nearlyKept))
    }

    func testPartialMinutesRoundUpInTheMembersFavor() {
        // 10.5 unserved minutes → 11 owed (the commitment was the commitment).
        let broken = FocusSession(
            id: UUID(),
            startedAt: date(6, 1, hour: 9),
            endedAt: date(6, 1, hour: 9, minute: 30),
            durationSeconds: 870,             // 14.5 minutes served
            targetDurationSeconds: 1500,      // 25 committed
            selectedAppNames: ["Instagram"],
            outcome: .earlyExit,
            sessionIntent: nil
        )
        XCTAssertEqual(TimeRestitutionEngine.proposal(for: broken)?.owedMinutes, 11)
    }

    // MARK: - Window

    func testWindowIsNextDaySameHourForOwedDuration() {
        let broken = session(targetMinutes: 60, servedMinutes: 20, outcome: .earlyExit,
                             brokenAt: date(6, 15, hour: 21, minute: 40))
        let proposal = TimeRestitutionEngine.proposal(for: broken)!
        let window = TimeRestitutionEngine.window(for: proposal)

        let calendar = Calendar.current
        XCTAssertEqual(calendar.component(.day, from: window.start), 16)
        XCTAssertEqual(calendar.component(.hour, from: window.start), 21)
        XCTAssertEqual(calendar.component(.minute, from: window.start), 0)
        XCTAssertEqual(window.duration, TimeInterval(40 * 60))
    }

    func testWindowCrossesMonthBoundary() {
        let broken = session(targetMinutes: 30, servedMinutes: 10, outcome: .earlyExit,
                             brokenAt: date(6, 30, hour: 8))
        let proposal = TimeRestitutionEngine.proposal(for: broken)!
        let window = TimeRestitutionEngine.window(for: proposal)

        let calendar = Calendar.current
        XCTAssertEqual(calendar.component(.month, from: window.start), 7)
        XCTAssertEqual(calendar.component(.day, from: window.start), 1)
    }
}
