import XCTest
@testable import Tithe

final class AnnualAccountEngineTests: XCTestCase {

    // MARK: - Fixtures (fixed dates — deterministic across run dates)

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 9) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        return Calendar.current.date(from: components)!
    }

    private func session(
        on start: Date,
        minutes: Int = 30,
        outcome: SessionOutcome = .completed,
        intent: String? = nil
    ) -> FocusSession {
        FocusSession(
            id: UUID(),
            startedAt: start,
            endedAt: start.addingTimeInterval(TimeInterval(minutes * 60)),
            durationSeconds: minutes * 60,
            targetDurationSeconds: minutes * 60,
            selectedAppNames: ["Instagram"],
            outcome: outcome,
            sessionIntent: intent
        )
    }

    private func consequence(
        on triggered: Date,
        method: TitheMethod = .future,
        amount: Double = 5,
        outcome: ConsequenceOutcome = .completed
    ) -> ConsequenceRecord {
        ConsequenceRecord(
            id: UUID(),
            triggeredAt: triggered,
            method: method,
            amountOrGoal: amount,
            goalType: nil,
            outcome: outcome
        )
    }

    // MARK: - Year scoping

    func testFiltersToTheRequestedYear() {
        let engine = AnnualAccountEngine(
            sessions: [
                session(on: date(2026, 3, 1)),
                session(on: date(2025, 12, 31)),
            ],
            consequences: [
                consequence(on: date(2026, 4, 1)),
                consequence(on: date(2025, 4, 1)),
            ],
            year: 2026
        )
        XCTAssertEqual(engine.sessionsTotal, 1)
        XCTAssertEqual(engine.consequencesFired, 1)
    }

    // MARK: - The numbers

    func testHoursReclaimedCountsCompletedOnly() {
        let engine = AnnualAccountEngine(
            sessions: [
                session(on: date(2026, 2, 1), minutes: 60, outcome: .completed),
                session(on: date(2026, 2, 2), minutes: 60, outcome: .completed),
                session(on: date(2026, 2, 3), minutes: 60, outcome: .earlyExit),
            ],
            consequences: [],
            year: 2026
        )
        XCTAssertEqual(engine.hoursReclaimed, 2.0, accuracy: 0.001)
        XCTAssertEqual(engine.sessionsKept, 2)
        XCTAssertEqual(engine.sessionsTotal, 3)
    }

    func testTotalRedirectedSumsCompletedMoneyOnly() {
        let engine = AnnualAccountEngine(
            sessions: [],
            consequences: [
                consequence(on: date(2026, 1, 5), method: .future, amount: 5, outcome: .completed),
                consequence(on: date(2026, 2, 5), method: .cause, amount: 10, outcome: .completed),
                consequence(on: date(2026, 3, 5), method: .future, amount: 25, outcome: .owed),
                consequence(on: date(2026, 4, 5), method: .wellbeing, amount: 5000, outcome: .completed),
            ],
            year: 2026
        )
        XCTAssertEqual(engine.totalRedirected, 15.0, accuracy: 0.001)
        XCTAssertEqual(engine.consequencesFired, 4)
    }

    func testStrongestMonthPicksMostCompletedHours() {
        let engine = AnnualAccountEngine(
            sessions: [
                session(on: date(2026, 3, 1), minutes: 30),
                session(on: date(2026, 7, 1), minutes: 90),
                session(on: date(2026, 7, 2), minutes: 90),
                session(on: date(2026, 3, 2), minutes: 30, outcome: .earlyExit),
            ],
            consequences: [],
            year: 2026
        )
        XCTAssertEqual(engine.strongestMonth, 7)
    }

    func testLongestSessionUsesCompletedMinutes() {
        let engine = AnnualAccountEngine(
            sessions: [
                session(on: date(2026, 5, 1), minutes: 25),
                session(on: date(2026, 5, 2), minutes: 90),
                session(on: date(2026, 5, 3), minutes: 240, outcome: .earlyExit),
            ],
            consequences: [],
            year: 2026
        )
        XCTAssertEqual(engine.longestSessionMinutes, 90)
    }

    // MARK: - Intention memory

    func testNamedIntentionsDedupeCaseInsensitivelyAndRank() {
        let engine = AnnualAccountEngine(
            sessions: [
                session(on: date(2026, 1, 1), intent: "Writing"),
                session(on: date(2026, 1, 2), intent: "writing"),
                session(on: date(2026, 1, 3), intent: "  writing "),
                session(on: date(2026, 1, 4), intent: "the book"),
                session(on: date(2026, 1, 5), intent: nil),
                session(on: date(2026, 1, 6), intent: "   "),
            ],
            consequences: [],
            year: 2026
        )
        XCTAssertEqual(engine.namedIntentions.count, 2)
        XCTAssertEqual(engine.namedIntentions.first?.text, "Writing")
        XCTAssertEqual(engine.namedIntentions.first?.count, 3)
        XCTAssertEqual(engine.pageIntentions, ["Writing", "the book"])
    }

    func testHasAccountRequiresAtLeastOneSession() {
        let empty = AnnualAccountEngine(sessions: [], consequences: [], year: 2026)
        XCTAssertFalse(empty.hasAccount)

        let some = AnnualAccountEngine(
            sessions: [session(on: date(2026, 6, 1))],
            consequences: [],
            year: 2026
        )
        XCTAssertTrue(some.hasAccount)
    }
}
