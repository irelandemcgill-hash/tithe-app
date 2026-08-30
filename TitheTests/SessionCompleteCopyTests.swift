import XCTest
@testable import Tithe

// MARK: - SessionCompleteCopyTests
//
// Spec §4.6: *"Acknowledge the act, never judge the person; let an accumulating record
// carry the weight instead of words. Partial progress is stated as delivered value,
// not as failure."*
//
// Much of this screen's copy is literal — "Cleared.", "Carried.", "The movement
// landed. Nothing carries forward.", "Your movement goes into the body you're
// building." — and there is nothing to assert about a constant that would not simply be
// the constant written twice. Those are verified by reading them. What is pinned here
// are the lines COMPUTED from a member's real figures, which is also where the §4.6
// violation lived. The `.completed` headline joined them when UI spec §12 turned it
// from the constant "Complete." into the session's own duration.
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

    // MARK: - The completed headline (UI spec §12)

    /// PIN UPDATE. This assertion used to hold "1 minute of focus earned back." /
    /// "25 minutes of focus earned back." — the build-28 singular/plural fix.
    /// UI spec §12 retires that line outright: the terminal leads with the
    /// duration ("**2h reclaimed**"), and the sentence that restated it is gone,
    /// so the agreement problem it was pinned against no longer has a sentence to
    /// live in. What replaces it is the house duration format, which is why the
    /// two-hour case is asserted as "2h" and not "2h 0m".
    /// PIN UPDATE (core-loop rebuild Task 11, spec §4.8): the headline gains
    /// a trailing period — "{duration} reclaimed." is the spec's own
    /// verbatim template, and `completedHeadline` now composes it through
    /// `CopyBank.SessionComplete.headline(duration:)` rather than a bare
    /// string literal.
    func testCompletedHeadlineLeadsWithTheDurationReclaimed() {
        XCTAssertEqual(SessionCompleteView.completedHeadline(seconds: 2 * 3_600),
                       "2h reclaimed.",
                       "§12's own worked example, plus spec §4.8's trailing period")
        XCTAssertEqual(SessionCompleteView.completedHeadline(seconds: 9_000),
                       "2h 30m reclaimed.")
        XCTAssertEqual(SessionCompleteView.completedHeadline(seconds: 60),
                       "1m reclaimed.",
                       "the one-minute session is ordinary — it is the shortest the picker offers")
    }

    /// The headline is formatted by the SAME house duration arithmetic as the
    /// Home hero, not by a second minute-count convention — `TitheType
    /// .fmtDur` (Task 11's own interface, spec §4.8) rather than
    /// `LedgerNarrative.formatDuration` directly, but the two are pinned
    /// identical (`CoreLoopPhaseTests`), so this assertion against
    /// `LedgerNarrative.formatDuration` still holds.
    func testCompletedHeadlineUsesTheHouseDurationFormat() {
        for seconds in [0, 60, 3_599, 3_600, 3_660, 9_000, 45_296] {
            XCTAssertEqual(
                SessionCompleteView.completedHeadline(seconds: seconds),
                "\(LedgerNarrative.formatDuration(seconds: seconds)) reclaimed."
            )
        }
    }

    // MARK: - The partial line (UI spec §12 register)

    /// PIN-EQUIVALENT UPDATE plus NEW COVERAGE. The default branch was
    /// "\(seconds / 60) of \(durationMinutes) minutes" and nothing asserted it.
    /// It now carries §12's reclaimed register and the house duration format, and
    /// it is pinned so the raw-minutes form cannot come back unnoticed.
    ///
    /// The 95-of-120 case is the one that shows why: the old line said "95 of 120
    /// minutes" while every other surface called the same stretch "1h 35m".
    func testPartialDetailStatesTheReclaimedFractionInTheHouseFormat() {
        XCTAssertEqual(SessionCompleteView.partialDetail(seconds: 95 * 60, targetMinutes: 120),
                       "1h 35m of 2h reclaimed.")
        XCTAssertEqual(SessionCompleteView.partialDetail(seconds: 13 * 60, targetMinutes: 25),
                       "13m of 25m reclaimed.")
    }

    /// Both figures are read, not one of them printed twice. A line that rendered
    /// the elapsed value on both sides would satisfy a single-fixture assertion.
    func testPartialDetailNamesTheElapsedAndTheTargetSeparately() {
        let line = SessionCompleteView.partialDetail(seconds: 60, targetMinutes: 90)

        XCTAssertEqual(line, "1m of 1h 30m reclaimed.")
        XCTAssertFalse(line.contains("minutes"),
                       "the raw-minutes register is what §12 replaced")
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
    ///
    /// PIN UPDATE (core-loop rebuild Task 11, spec §5 vocabulary completion):
    /// "The window closed..." → "The time closed..." — one of the last two
    /// member-facing uses of "window" in the app. Sourced from
    /// `CopyBank.SessionComplete.expiredFallback` now, not a literal.
    func testExpiredDetailWithoutADebtStatesTheMechanicRatherThanInventingFigures() {
        let line = SessionCompleteView.expiredDetail(debt: nil)

        XCTAssertEqual(line, "The time closed. The gap carries forward.")
        XCTAssertEqual(line, CopyBank.SessionComplete.expiredFallback)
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
