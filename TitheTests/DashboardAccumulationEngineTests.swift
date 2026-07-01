import XCTest
@testable import Tithe

final class DashboardAccumulationEngineTests: XCTestCase {

    // MARK: - Helpers

    private func makeSession(
        durationSeconds: Int,
        outcome: SessionOutcome = .completed
    ) -> FocusSession {
        FocusSession(
            id: UUID(),
            startedAt: Date(),
            endedAt: Date(),
            durationSeconds: durationSeconds,
            targetDurationSeconds: durationSeconds,
            selectedAppNames: ["Instagram"],
            outcome: outcome
        )
    }

    private func makeConsequence(
        method: TitheMethod,
        amountOrGoal: Double,
        outcome: ConsequenceOutcome = .completed
    ) -> ConsequenceRecord {
        ConsequenceRecord(
            id: UUID(),
            triggeredAt: Date(),
            method: method,
            amountOrGoal: amountOrGoal,
            goalType: method == .wellbeing ? .steps : nil,
            outcome: outcome
        )
    }

    // MARK: - Cumulative hours

    func testCumulativeHoursSumsAllSessionsRegardlessOfOutcome() {
        let sessions = [
            makeSession(durationSeconds: 3600, outcome: .completed),
            makeSession(durationSeconds: 1800, outcome: .earlyExit),
        ]
        let engine = DashboardAccumulationEngine(sessions: sessions, consequences: [])
        XCTAssertEqual(engine.cumulativeHours, 1.5, accuracy: 0.001)
    }

    func testCumulativeHoursIsZeroWithNoSessions() {
        let engine = DashboardAccumulationEngine(sessions: [], consequences: [])
        XCTAssertEqual(engine.cumulativeHours, 0)
    }

    // MARK: - Secondary stat

    func testSecondaryStatValueSumsOnlyCompletedConsequencesForMatchingMethod() {
        let consequences = [
            makeConsequence(method: .future, amountOrGoal: 25, outcome: .completed),
            makeConsequence(method: .future, amountOrGoal: 100, outcome: .owed),
            makeConsequence(method: .cause, amountOrGoal: 50, outcome: .completed),
        ]
        let engine = DashboardAccumulationEngine(sessions: [], consequences: consequences)

        XCTAssertEqual(engine.secondaryStatValue(for: .future), 25)
        XCTAssertEqual(engine.secondaryStatValue(for: .cause), 50)
        XCTAssertEqual(engine.secondaryStatValue(for: .wellbeing), 0)
    }

    func testSecondaryStatLineFormatsMoneyPathsAsCurrency() {
        let consequences = [makeConsequence(method: .future, amountOrGoal: 38, outcome: .completed)]
        let engine = DashboardAccumulationEngine(sessions: [], consequences: consequences)
        XCTAssertEqual(engine.secondaryStatLine(for: .future), "Plus $38 moved to savings.")
    }

    func testSecondaryStatLineFormatsFitnessAsPlainInteger() {
        let consequences = [makeConsequence(method: .wellbeing, amountOrGoal: 5000, outcome: .completed)]
        let engine = DashboardAccumulationEngine(sessions: [], consequences: consequences)
        XCTAssertEqual(engine.secondaryStatLine(for: .wellbeing), "Plus 5000 earned.")
    }

    // MARK: - Projection copy thresholds

    func testProjectionCopyPicksHighestThresholdReached() {
        let cases: [(seconds: Int, expected: String)] = [
            (0, CopyBank.Redesign.Dashboard.Projection.under5h),
            (5 * 3600, CopyBank.Redesign.Dashboard.Projection.at5h),
            (10 * 3600, CopyBank.Redesign.Dashboard.Projection.at10h),
            (25 * 3600, CopyBank.Redesign.Dashboard.Projection.at25h),
            (500 * 3600, CopyBank.Redesign.Dashboard.Projection.at500h),
        ]
        for testCase in cases {
            let engine = DashboardAccumulationEngine(
                sessions: [makeSession(durationSeconds: testCase.seconds)],
                consequences: []
            )
            XCTAssertEqual(engine.projectionCopy, testCase.expected, "Mismatch at \(testCase.seconds)s")
        }
    }

    func testProjectionCopyJustBelowThresholdStaysAtLowerTier() {
        // 4h59m59s should still read as under5h, not at5h.
        let engine = DashboardAccumulationEngine(
            sessions: [makeSession(durationSeconds: 5 * 3600 - 60)],
            consequences: []
        )
        XCTAssertEqual(engine.projectionCopy, CopyBank.Redesign.Dashboard.Projection.under5h)
    }

    // MARK: - Worthy-attention line (see engine's doc comment — not a consecutive streak)

    func testWorthyAttentionLineUsesSuppliedRollingWindowCount() {
        let engine = DashboardAccumulationEngine(sessions: [], consequences: [])
        XCTAssertEqual(engine.worthyAttentionLine(rollingWindowDays: 12), "12 days of worthy attention.")
    }
}
