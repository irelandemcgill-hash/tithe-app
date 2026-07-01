import XCTest
@testable import Tithe

final class GoalAttributionEngineTests: XCTestCase {

    // MARK: - Helpers

    private func makeSession(durationSeconds: Int, intent: String?) -> FocusSession {
        FocusSession(
            id: UUID(),
            startedAt: Date(),
            endedAt: Date(),
            durationSeconds: durationSeconds,
            targetDurationSeconds: durationSeconds,
            selectedAppNames: ["Instagram"],
            outcome: .completed,
            sessionIntent: intent
        )
    }

    // MARK: - Empty state

    func testHasCompletedFirstSessionIsFalseWithNoSessions() {
        let engine = GoalAttributionEngine(sessions: [], goals: [])
        XCTAssertFalse(engine.hasCompletedFirstSession)
    }

    func testHasCompletedFirstSessionIsTrueAfterOneSession() {
        let engine = GoalAttributionEngine(sessions: [makeSession(durationSeconds: 60, intent: nil)], goals: [])
        XCTAssertTrue(engine.hasCompletedFirstSession)
    }

    // MARK: - Attribution matching

    func testAttributesSessionWithExactMatch() {
        let goal = Goal(name: "Learn Spanish")
        let session = makeSession(durationSeconds: 3600, intent: "Learn Spanish")
        let engine = GoalAttributionEngine(sessions: [session], goals: [goal])

        XCTAssertEqual(engine.sessionCount(for: goal), 1)
    }

    func testAttributionIsCaseInsensitiveAndTrimmed() {
        let goal = Goal(name: "Learn Spanish")
        let session = makeSession(durationSeconds: 3600, intent: "  LEARN spanish  ")
        let engine = GoalAttributionEngine(sessions: [session], goals: [goal])

        XCTAssertEqual(engine.sessionCount(for: goal), 1)
    }

    func testDoesNotAttributeUnrelatedSession() {
        let goal = Goal(name: "Learn Spanish")
        let session = makeSession(durationSeconds: 3600, intent: "Deep work")
        let engine = GoalAttributionEngine(sessions: [session], goals: [goal])

        XCTAssertEqual(engine.sessionCount(for: goal), 0)
    }

    func testDoesNotAttributeSessionWithNoIntent() {
        let goal = Goal(name: "Learn Spanish")
        let session = makeSession(durationSeconds: 3600, intent: nil)
        let engine = GoalAttributionEngine(sessions: [session], goals: [goal])

        XCTAssertEqual(engine.sessionCount(for: goal), 0)
    }

    func testTotalHoursSumsOnlyAttributedSessions() {
        let goal = Goal(name: "Learn Spanish")
        let sessions = [
            makeSession(durationSeconds: 3600, intent: "Learn Spanish"),
            makeSession(durationSeconds: 1800, intent: "Learn Spanish"),
            makeSession(durationSeconds: 7200, intent: "Deep work"),
        ]
        let engine = GoalAttributionEngine(sessions: sessions, goals: [goal])

        XCTAssertEqual(engine.totalHours(for: goal), 1.5, accuracy: 0.001)
        XCTAssertEqual(engine.sessionCount(for: goal), 2)
    }

    func testGoalWithBlankNameNeverAttributesAnything() {
        // Guards against an edge case where an empty-named goal would
        // otherwise match sessions with no intent via a normalized "" == "".
        let goal = Goal(name: "   ")
        let session = makeSession(durationSeconds: 3600, intent: nil)
        let engine = GoalAttributionEngine(sessions: [session], goals: [goal])

        XCTAssertEqual(engine.sessionCount(for: goal), 0)
    }
}
