import XCTest
@testable import Tithe

// MARK: - FitnessExitDecisionCopyTests
//
// The pure copy builders on `FitnessExitDecisionView`. Every function here is static
// precisely so the strings a member reads on the fitness exit screen can be asserted
// without a view-hosting harness — the same reason `LedgerView.goalDescription` was
// hoisted.
//
// WHAT THIS FILE IS FOR, AND WHAT IT IS NOT. It pins the SHAPE of these strings: which
// components appear, which are skipped, how digits are grouped, which figures are the
// member's real ones. It does not, and cannot, pin whether the wording is right — the
// register of "You've already hit … Nothing owed." against spec §4.4/§4.6 is a founder
// judgement, verified by reading it. Where a test below would pass against wording
// nobody wants, the comment says so rather than implying otherwise.
final class FitnessExitDecisionCopyTests: XCTestCase {

    // MARK: - goBackButton escape label

    /// 2026-08-31 founder ruling: the Aug 30 audit's "Keep reclaiming" relabel was a
    /// mis-transplant — that register is reserved for the future two-card deck
    /// redesign of this screen, and on the current single-card screen it collided
    /// with the "Carry it forward" option's vocabulary. Reverted to "Continue
    /// session". The `CopyBank.FitnessExit` routing itself stays (good hygiene,
    /// still follows the screen-scoped-enum convention every other core-loop
    /// surface uses — `CommitUnlock`, `ExitConfirm`, `ExitPending`, ...); only the
    /// string reverts.
    func testGoBackButtonReadsContinueSession() {
        XCTAssertEqual(CopyBank.FitnessExit.goBackLabel, "Continue session")
    }

    // MARK: - progressPhrase

    /// Spec §4.4's worked example is "You've hit **6,400 of 10,000 steps.**" — the
    /// member's real current value against the bar. Both states of the screen lead
    /// with this phrase, so a defect here is visible on every fitness early exit.
    func testProgressPhraseNamesCurrentAgainstTargetWithGroupedDigits() {
        let phrase = FitnessExitDecisionView.progressPhrase(
            current: 6_400, target: 10_000, unit: "steps",
            secondaryCurrent: nil, secondaryTarget: nil, secondaryUnit: nil
        )

        XCTAssertEqual(phrase, "6,400 of 10,000 steps",
                       "the spec's own example figure — ungrouped digits ('6400 of 10000') is the defect goalDescription was hoisted static to prevent on the ledger")
    }

    /// The compound session names BOTH metrics. A phrase that dropped the secondary
    /// would tell a member their steps are the whole bar while the screen behind it
    /// holds them to minutes as well.
    func testProgressPhraseNamesBothMetricsForACompoundSession() {
        let phrase = FitnessExitDecisionView.progressPhrase(
            current: 6_400, target: 10_000, unit: "steps",
            secondaryCurrent: 12, secondaryTarget: 30, secondaryUnit: "minutes"
        )

        XCTAssertEqual(phrase, "6,400 of 10,000 steps and 12 of 30 minutes",
                       "a compound goal is an AND — naming only the primary understates what the member is being held to")
    }

    /// A member past their target sees their REAL figure, not one clamped to the bar.
    /// "12,000 of 10,000" looks odd and is true; "10,000 of 10,000" looks tidy and is
    /// invented, on the one screen whose job is being factual about their own numbers.
    func testProgressPhraseDoesNotClampAnExceededTarget() {
        let phrase = FitnessExitDecisionView.progressPhrase(
            current: 12_000, target: 10_000, unit: "steps",
            secondaryCurrent: nil, secondaryTarget: nil, secondaryUnit: nil
        )

        XCTAssertEqual(phrase, "12,000 of 10,000 steps",
                       "clamping would print a number the member did not walk")
    }

    // MARK: - carriedGapSubtitle

    /// The §4.1 worked example: a 3,000 gap over a 2-day window is 1,500/day.
    func testCarriedGapSubtitleStatesTheDailyFigureAndTheWindow() {
        let subtitle = FitnessExitDecisionView.carriedGapSubtitle(
            primaryGap: 1_500, primaryUnit: "steps",
            secondaryGap: nil, secondaryUnit: nil, days: 2
        )

        XCTAssertEqual(subtitle, "1,500 steps per day for the next 2 days.")
    }

    /// The finding this closes. A compound member who met their steps but not their
    /// minutes had a zero primary gap, and the subtitle read "0 steps + 10 minutes
    /// per day" — a component that is not an obligation, stated as one, beside the
    /// component that is.
    func testCarriedGapSubtitleSkipsAMetricThatCarriesNothing() {
        let subtitle = FitnessExitDecisionView.carriedGapSubtitle(
            primaryGap: 0, primaryUnit: "steps",
            secondaryGap: 10, secondaryUnit: "minutes", days: 2
        )

        XCTAssertEqual(subtitle, "10 minutes per day for the next 2 days.",
                       "the steps goal was met — printing '0 steps' asks the member to carry nothing, in the same sentence that asks them to carry something")
        XCTAssertFalse(subtitle.contains("0 steps"),
                       "the zero component must be absent, not merely reordered")
    }

    /// The mirror case, so a fix that special-cased only a zero PRIMARY still fails.
    func testCarriedGapSubtitleSkipsAZeroSecondary() {
        let subtitle = FitnessExitDecisionView.carriedGapSubtitle(
            primaryGap: 1_500, primaryUnit: "steps",
            secondaryGap: 0, secondaryUnit: "minutes", days: 2
        )

        XCTAssertEqual(subtitle, "1,500 steps per day for the next 2 days.")
    }

    /// Both components real — the subtitle names both, joined as prose rather than
    /// with the arithmetic "+" it used to carry.
    func testCarriedGapSubtitleNamesBothMetricsWhenBothCarry() {
        let subtitle = FitnessExitDecisionView.carriedGapSubtitle(
            primaryGap: 1_500, primaryUnit: "steps",
            secondaryGap: 10, secondaryUnit: "minutes", days: 2
        )

        XCTAssertEqual(subtitle, "1,500 steps and 10 minutes per day for the next 2 days.")
    }

    /// Reachable, and not by the discharged route: a member whose target key is
    /// absent has a zero target, is NOT discharged (the predicate refuses a zero
    /// target), and gets the decision screen — then `chooseFitnessDebt` clears them
    /// out through its own `target > 0` guard. This is the string they read in
    /// between, and the thing it must not do is invite them to carry "0 steps".
    func testCarriedGapSubtitleSaysNothingCarriesWhenNoMetricDoes() {
        let subtitle = FitnessExitDecisionView.carriedGapSubtitle(
            primaryGap: 0, primaryUnit: "steps",
            secondaryGap: 0, secondaryUnit: "minutes", days: 2
        )

        XCTAssertEqual(subtitle, "Nothing carries forward.")
    }

    // MARK: - breakLine

    /// The ordinal comes from the real count (an earlier P1 — every repeat exit
    /// read "second"), and the sentence stops after the fact. "The pattern is on the
    /// record." was the half that narrated the surveillance; §4.6 says the record
    /// carries the weight instead of words.
    ///
    /// PIN UPDATE: the noun is "early exit" as of UI spec §11.1 (2026-08-11), whose
    /// worked example is "Third early exit this week." verbatim.
    func testBreakLineStatesTheCountAndStopsThere() {
        XCTAssertEqual(FitnessExitDecisionView.breakLine(count: 3), "Third early exit this week.")
        XCTAssertEqual(FitnessExitDecisionView.breakLine(count: 2), "Second early exit this week.")
    }

    /// `String.capitalized` renders the numeric fallback "9th" as "9Th". The builder
    /// uppercases only the first character for exactly this case.
    func testBreakLineDoesNotMangleTheNumericFallback() {
        XCTAssertEqual(FitnessExitDecisionView.breakLine(count: 9), "9th early exit this week.",
                       "past 'fifth' the ordinal is numeric; naive capitalization produces '9Th'")
    }

    // MARK: - The two subhead registers
    //
    // These two assertions are the weakest in the file and are kept for one reason:
    // they fail if someone re-introduces judgement vocabulary into the strings, and
    // the lines they guard are the two the founder ruled on directly. They cannot
    // tell good copy from bad — only that the figures survive into it.

    /// Founder ruling R1's register: acknowledgment plus "nothing owed".
    func testDischargedAcknowledgmentCarriesTheFiguresAndTheDischarge() {
        let line = FitnessExitDecisionView.dischargedAcknowledgment(
            progressPhrase: "12,000 of 10,000 steps"
        )

        XCTAssertEqual(line, "You've already hit 12,000 of 10,000 steps today. Nothing owed.")
    }

    func testDecisionProgressLineLeadsWithTheMembersProgress() {
        let line = FitnessExitDecisionView.decisionProgressLine(
            progressPhrase: "6,400 of 10,000 steps"
        )

        XCTAssertEqual(line, "You've hit 6,400 of 10,000 steps.",
                       "spec §4.4's worked example, verbatim — the line above the fold is the member's progress, not the screen's own structure")
    }

    // MARK: - isRepeatBreak / breakRecordLine wiring
    //
    // Proposal `fitness-first-break-is-not-a-repeat` (2026-09-20), pinned-file
    // commit. `isRepeatBreak` and `weeklyBreakCount` are `private` computed
    // properties on a View with an `@EnvironmentObject` dependency — not
    // reachable without a hosting harness this suite doesn't have — so the
    // wiring is pinned by source scan, the same technique already used for
    // `RedesignExitChain.fitnessExit` in `RedesignSessionLoopFlowPinTests`.
    // `breakLine(count:)` itself is unchanged and still pinned above; what
    // moved is which count each call site hands it.
    func testIsRepeatBreakAndBreakRecordLine_routeThroughTheCorrectedFormula() throws {
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Views/FitnessExitDecisionView.swift"))

        XCTAssertTrue(code.contains("FitnessDebt.isRepeatBreak("),
                     "isRepeatBreak must classify through the shared, unit-tested predicate")
        XCTAssertFalse(code.contains("weeklyBreakCount > 0"),
                       "the pre-fix reading (count already includes this exit, so > 0 is always true) must not reappear")
        XCTAssertTrue(code.contains("breakLine(count: weeklyBreakCount)"),
                     "weeklyBreakCount already counts the exit being classified — no + 1")
        XCTAssertFalse(code.contains("weeklyBreakCount + 1"),
                       "the pre-fix off-by-one (told a genuine second break 'Third…') must not reappear")
    }
}
