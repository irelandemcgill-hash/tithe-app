import XCTest
@testable import Tithe

/// SEAM: the carried-gap rule as the exit screen PREVIEWS it → the same rule as the
/// persisted `FitnessDebt` LIVES it.
///
/// Two surfaces answer the same question — "how much movement do I owe per day if I
/// carry this forward?" — from different starting material. `FitnessExitDecisionView`
/// runs before any debt exists, so it has only the App Group's target and current.
/// `FitnessDebt` has a decoded record. Through build 27 each computed the answer with
/// its own arithmetic, joined by a comment on the view claiming it "Mirrors
/// FitnessDebt.elevatedDailyGoal."
///
/// Both were wrong in the same way, so the comment's claim happened to hold and
/// nothing failed. It was never enforced: a fix applied to one file would have left
/// the exit screen promising one figure and the dashboard charging another, and no
/// test in the suite would have noticed. A comment asserting agreement is the exact
/// shape of the last four audit findings on this project.
///
/// The duplication is gone — both sides now call
/// `FitnessDebt.carriedDailyGap(target:current:)`. This file pins that they agree, so
/// that re-introducing a second implementation fails here rather than in a member's
/// hands.
///
/// WHAT THIS DOES NOT COVER, stated plainly:
///   • It does not prove the rendered STRINGS match. `carryForwardSubtitle` and
///     `DashboardView.carriedDebtLine` each apply their own `Int()` truncation and
///     formatting to these Doubles; that layer is unpinned, and a half-step figure
///     (an odd gap over an even window) could still be truncated differently by the
///     two. Only the numeric agreement is asserted here.
///   • It does not touch `DashboardView.carriedDebtLine`, which reads
///     `debt.carriedDailyGap` directly — the model side of this seam covers it, but
///     no test constructs that view.
///   • It does not prove the App Group keys the view reads are the ones
///     `SessionService.chooseFitnessDebt` writes. That pairing is covered by the
///     fitness flow tests, not here.
@MainActor
final class CarriedGapDefinitionSeamTests: XCTestCase {

    /// The view reads the REAL App Group. Purge every key it touches around each
    /// test, or a neighbouring suite's leftovers decide the outcome.
    private func clearFitnessGoalKeys() {
        for key in [
            AppGroup.Keys.fitnessGoalTarget,
            AppGroup.Keys.fitnessGoalCurrent,
            AppGroup.Keys.fitnessGoalSecondaryTarget,
            AppGroup.Keys.fitnessGoalSecondaryCurrent,
            AppGroup.Keys.fitnessGoalType,
            AppGroup.Keys.fitnessGoalSecondaryType,
        ] {
            AppGroup.defaults.removeObject(forKey: key)
        }
    }

    override func setUp() {
        super.setUp()
        clearFitnessGoalKeys()
    }

    override func tearDown() {
        clearFitnessGoalKeys()
        super.tearDown()
    }

    private func writeGoalKeys(target: Double, current: Double) {
        AppGroup.defaults.set(target, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(current, forKey: AppGroup.Keys.fitnessGoalCurrent)
    }

    private func writeSecondaryGoalKeys(target: Double, current: Double) {
        AppGroup.defaults.set(target, forKey: AppGroup.Keys.fitnessGoalSecondaryTarget)
        AppGroup.defaults.set(current, forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)
    }

    private func debt(target: Double, current: Double,
                      secondaryTarget: Double? = nil, secondaryCurrent: Double? = nil) -> FitnessDebt {
        FitnessDebt(
            goalType: .steps,
            originalGoal: target,
            completedProgress: current,
            secondaryGoalType: secondaryTarget == nil ? nil : .exerciseMinutes,
            secondaryOriginalGoal: secondaryTarget,
            secondaryCompletedProgress: secondaryCurrent,
            startDate: Date(),
            weeklyBreakCount: 0
        )
    }

    // MARK: - 1. The seam itself

    /// The spec's worked example, driven through both sides at once. The member sees
    /// this figure on the exit screen while deciding, then lives with it on the
    /// dashboard for two days; the two must be the same number or the app quoted a
    /// price it did not charge.
    func testTheExitPreviewAndThePersistedDebtQuoteTheSameDailyFigure() {
        writeGoalKeys(target: 10_000, current: 7_000)

        let previewed = FitnessExitDecisionView().carriedDailyGap
        let lived = debt(target: 10_000, current: 7_000).carriedDailyGap

        XCTAssertEqual(previewed, lived, accuracy: 0.001,
                       "the exit screen previews what the debt will cost; a disagreement here is the app quoting one price and charging another")
        XCTAssertEqual(previewed, 1_500, accuracy: 0.001,
                       "spec §4.1: a 3,000 gap over a 2-day window is 1,500/day — asserted absolutely so that two implementations drifting to the SAME wrong answer still fails")
    }

    /// Compound sessions carry two obligations, and the secondary took the same
    /// second-implementation path on the view. Same agreement, same absolute check.
    func testTheSecondaryMetricAgreesAcrossTheSeamToo() {
        writeGoalKeys(target: 10_000, current: 7_000)
        writeSecondaryGoalKeys(target: 30, current: 10)

        let view = FitnessExitDecisionView()
        let model = debt(target: 10_000, current: 7_000, secondaryTarget: 30, secondaryCurrent: 10)

        XCTAssertEqual(view.secondaryCarriedDailyGap, model.secondaryCarriedDailyGap ?? -1, accuracy: 0.001,
                       "a compound debt's second metric must be previewed at the figure it will actually be carried at")
        XCTAssertEqual(view.secondaryCarriedDailyGap, 10, accuracy: 0.001,
                       "a 20-minute gap over a 2-day window is 10/day")
    }

    /// A member who already met their goal is quoted zero, on both sides.
    ///
    /// ARITHMETIC ONLY, and that scope has not changed now that §4.3 has landed.
    /// `SessionService` no longer mints a debt in this state — it clears out as a
    /// plain early exit — but that is enforced in `AlreadyMetGoalSeamTests`, not
    /// here. This file asserts only that the two implementations of the carried-gap
    /// RULE floor at the same place; it drives neither `SessionService` nor the
    /// decision to skip the debt, and would still pass if §4.3 were reverted.
    func testAnAlreadyMetGoalQuotesZeroOnBothSides() {
        writeGoalKeys(target: 10_000, current: 12_000)

        let previewed = FitnessExitDecisionView().carriedDailyGap
        let lived = debt(target: 10_000, current: 12_000).carriedDailyGap

        XCTAssertEqual(previewed, lived, accuracy: 0.001,
                       "both sides must floor at the same place; one flooring at zero while the other went negative would show a member a NEGATIVE daily goal")
        XCTAssertEqual(previewed, 0, accuracy: 0.001,
                       "a member past their goal has no gap, so there is nothing to split across the window")
    }

    // MARK: - 2. Control: the seam is not agreeing by accident

    /// Tests 1–3 would all pass if both sides returned a constant. This drives a
    /// spread of inputs and requires the figure to track the GAP — so a degenerate
    /// implementation on either side (return the target, return the progress, return
    /// zero) fails here even though it would agree with itself.
    func testTheAgreedFigureTracksTheGapRatherThanEitherInputAlone() {
        let cases: [(target: Double, current: Double, expected: Double)] = [
            (10_000, 0,      5_000),   // untouched: the whole goal is the gap
            (10_000, 7_000,  1_500),   // the spec's example
            (8_000,  6_000,  1_000),
            (4_000,  0,      2_000),   // smaller goal, larger gap than the row above
        ]

        for row in cases {
            writeGoalKeys(target: row.target, current: row.current)

            let previewed = FitnessExitDecisionView().carriedDailyGap
            let lived = debt(target: row.target, current: row.current).carriedDailyGap

            XCTAssertEqual(previewed, lived, accuracy: 0.001,
                           "target \(row.target)/current \(row.current): preview and debt disagreed")
            XCTAssertEqual(previewed, row.expected, accuracy: 0.001,
                           "target \(row.target)/current \(row.current): expected \(row.expected)/day — returning the target, the progress, or a constant all fail on at least one row of this table")
        }
    }
}
