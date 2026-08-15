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
}
