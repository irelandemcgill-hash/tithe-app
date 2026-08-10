import XCTest
@testable import Tithe

// MARK: - SessionCompleteCopyTests
//
// Spec §4.6: *"Acknowledge the act, never judge the person; let an accumulating record
// carry the weight instead of words. Partial progress is stated as delivered value,
// not as failure."*
//
// Most of this screen's copy is literal — "Complete.", "Cleared.", "Carried.", "The
// movement landed. Nothing carries forward.", "Your movement goes into the body you're
// building." — and there is nothing to assert about a constant that would not simply be
// the constant written twice. Those are verified by reading them. What is pinned here
// is the one line COMPUTED from a member's real figures, which is also the line the
// §4.6 violation lived in.
final class SessionCompleteCopyTests: XCTestCase {

    private func debt(
        target: Double,
        progress: Double,
        secondaryType: FitnessGoalType? = nil,
        secondaryTarget: Double? = nil,
        secondaryProgress: Double? = nil,
        goalType: FitnessGoalType = .steps
    ) -> FitnessDebt {
        FitnessDebt(
            goalType: goalType,
            originalGoal: target,
            completedProgress: progress,
            secondaryGoalType: secondaryType,
            secondaryOriginalGoal: secondaryTarget,
            secondaryCompletedProgress: secondaryProgress,
            startDate: Date(),
            weeklyBreakCount: 1
        )
    }

    // MARK: - The completed line

    /// Found on the same build-28 device walk as the phantom completion, on the
    /// same screen: "1 minutes of focus earned back." A one-minute session is
    /// ordinary — the shortest the picker offers — so this is not an edge case,
    /// it is the terminal sentence of a real session, and it is the last thing
    /// the member reads before the screen goes.
    ///
    /// Both branches are asserted: a singular-only fix ("1 minute") that broke
    /// the plural would otherwise ship behind a passing test.
    func testCompletedDetailAgreesWithItsCount() {
        XCTAssertEqual(SessionCompleteView.completedDetail(seconds: 60),
                       "1 minute of focus earned back.",
                       "the unit has to agree with the count — '1 minutes' is the build-28 walk finding")
        XCTAssertEqual(SessionCompleteView.completedDetail(seconds: 25 * 60),
                       "25 minutes of focus earned back.",
                       "the ordinary case must survive the singular fix")
    }

    // MARK: - The line that replaced "the window closed. the debt extends."

    /// The §4.6 correction, on the spec's own worked figures. The old line named only
    /// the closing and the extension — two facts about the obligation, none about the
    /// 7,000 the member actually walked.
    ///
    /// Order is load-bearing and is why the assertion is on the whole string rather
    /// than on `contains`: delivered value comes FIRST. A line that stated the carry
    /// and then conceded the progress would satisfy a containment check while keeping
    /// the register the ruling removed.
    func testExpiredDetailStatesDeliveredValueBeforeWhatCarries() {
        let line = SessionCompleteView.expiredDetail(debt: debt(target: 10_000, progress: 7_000))

        XCTAssertEqual(line, "7,000 of 10,000 steps delivered. 1,500 steps a day carries for the next 2 days.",
                       "§4.6: partial progress is delivered value, stated first — not 'the window closed. the debt extends.'")
    }

    /// The figures are the member's, not a template's. Without this, a hardcoded
    /// sentence passes the test above.
    func testExpiredDetailUsesTheMembersOwnFiguresAndUnits() {
        let line = SessionCompleteView.expiredDetail(
            debt: debt(target: 45, progress: 20, goalType: .exerciseMinutes)
        )

        XCTAssertEqual(line, "20 of 45 minutes delivered. 12 minutes a day carries for the next 2 days.",
                       "a 25-minute gap over a 2-day window is 12.5/day, truncated to 12 by the same Int() the decision screen uses")
    }

    /// A compound goal names both metrics on both sides of the sentence.
    func testExpiredDetailNamesBothMetricsForACompoundGoal() {
        let line = SessionCompleteView.expiredDetail(
            debt: debt(target: 10_000, progress: 7_000,
                       secondaryType: .exerciseMinutes, secondaryTarget: 30, secondaryProgress: 10)
        )

        XCTAssertEqual(line, "7,000 of 10,000 steps and 10 of 30 minutes delivered. 1,500 steps and 10 minutes a day carries for the next 2 days.")
    }

    /// The zero-skipping rule reaches here too, because the carried clause is built by
    /// `FitnessExitDecisionView.carriedGapPhrase` rather than by a second copy of the
    /// rule. A member who met their steps is not told to carry "0 steps" on the
    /// terminal screen either.
    func testExpiredDetailSkipsAMetricThatCarriesNothing() {
        let line = SessionCompleteView.expiredDetail(
            debt: debt(target: 10_000, progress: 12_000,
                       secondaryType: .exerciseMinutes, secondaryTarget: 30, secondaryProgress: 10)
        )

        // Asserted whole rather than by `contains`: the delivered half legitimately
        // holds "10,000 steps", so a substring search for "0 steps" matches it and
        // proves nothing about the carried clause.
        XCTAssertEqual(line, "12,000 of 10,000 steps and 10 of 30 minutes delivered. 10 minutes a day carries for the next 2 days.",
                       "the delivered half names both metrics — the member walked those steps — while the carried half names only the one that is actually outstanding")
    }

    /// Should not occur (`handleExpired` persists the debt before the phase changes),
    /// but a decode failure would reach it. The fallback states the mechanic rather
    /// than inventing a figure, and in particular does not print "0 of 0".
    func testExpiredDetailWithoutADebtStatesTheMechanicRatherThanInventingFigures() {
        let line = SessionCompleteView.expiredDetail(debt: nil)

        XCTAssertEqual(line, "The window closed. The gap carries forward.")
        XCTAssertFalse(line.contains("0"),
                       "no debt on record means no figures — printing zeros would tell the member they delivered nothing")
    }

    // MARK: - Ceremony parity (§4.6)

    /// **BEHAVIOUR CHANGE the founder has personally walked** — flagged in the
    /// surface-lane report for a deliberate look.
    ///
    /// The success haptic and completion chime fired for `.completed` and
    /// `.fitnessConsequenceCompleted` only; "Carried." and "Your tithe is due."
    /// arrived in silence, because "these are debts being marked, not achievements
    /// being acknowledged." §4.6 says the app notices and never congratulates — and a
    /// cue that fires only on the good endings is congratulation, while its absence
    /// on the others is a judgement passed by omission. One subtle acknowledgment for
    /// every terminal; fanfare for none.
    ///
    /// WHAT THIS TEST IS AND IS NOT. `arrivalCue(for:)` returns a constant, so this
    /// cannot fail against today's code. It exists for one specific future: it goes
    /// red the moment someone re-introduces a per-phase exception, which is exactly
    /// how the asymmetry accumulated the first time. It says nothing about what the
    /// cue SOUNDS like — that `playArrivalCue` reaches `playConsequenceAcknowledged`
    /// rather than `playSessionComplete` is verified by reading it, and by walking it.
    func testEveryTerminalGetsTheSameArrivalCue() {
        let terminals: [SessionPhase] = [
            .completed,
            .fitnessConsequenceCompleted,
            .fitnessConsequenceExpired,
            .earlyExit,
        ]

        for phase in terminals {
            XCTAssertEqual(SessionCompleteView.arrivalCue(for: phase), .acknowledgment,
                           "\(phase) is a terminal this screen renders — it is noticed the same way as every other, neither celebrated nor passed over in silence")
        }
    }
}
