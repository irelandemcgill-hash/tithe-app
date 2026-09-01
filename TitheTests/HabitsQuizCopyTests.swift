import XCTest
@testable import Tithe

// MARK: - HabitsQuizCopyTests
//
// Pins for Task 3 (habQuizValues + habQuizUnanswered + habQuizWeighs, worthy-habits
// plan 2026-08-31). Locked here:
//
// 1. `QuizViewModel.canProceedFromWhatMatters` loosens from the shipped 2-4
//    selection band to ANY nonzero selection, per WORTHY_HABITS.md §5.02/§5.10
//    ("Choose any. Your habits are drawn from these.") — design authority over
//    the shipped cap. The old band pins live on in `QuizViewModelTests.swift`,
//    retargeted (not deleted) to the new behavior.
// 2. The `habQuizValues`/`habQuizWeighs`/`habQuizUnanswered` node copy, verbatim
//    against WORTHY_HABITS.md §5.02/§5.03/§5.10.
// 3. `QuizViewModel.canProceedFromStressSources` never gates the CTA — controller
//    ruling, 2026-09-01, overruling the plan's own Task 3 text (which had said
//    "stays unchanged"). Design authority wins: `Tithe Habits.dc.html`'s prototype
//    logic (`const quizBlocked = isValues && !anySelected;`, line 459) is `false`
//    for `habQuizWeighs`/Q2 regardless of selection count, matching
//    WORTHY_HABITS.md §5.10's prose ("Questions 2 and 3 are not gated — a member
//    may legitimately have nothing weighing on them") read plainly. Also matches
//    the register's attestation ethos: the quiz asks and records, never coerces.
//    The prior shipped-band pin lives on in `QuizViewModelTests.swift`, retargeted.
final class HabitsQuizCopyTests: XCTestCase {

    func test_canProceedFromWhatMattersRequiresOnlyOne() {
        let vm = QuizViewModel()
        XCTAssertFalse(vm.canProceedFromWhatMatters)
        vm.selectedCategories = [.healthAndMovement]
        XCTAssertTrue(vm.canProceedFromWhatMatters)   // was: false, needed 2
        vm.selectedCategories = Set(HabitCategory.allCases)   // all 7
        XCTAssertTrue(vm.canProceedFromWhatMatters)   // was: false, capped at 4
    }

    func test_quizValuesHeadlineAndSub() {
        XCTAssertEqual(CopyBank.HabitsQuiz.valuesHeadline, "What matters to you.")
        XCTAssertEqual(CopyBank.HabitsQuiz.valuesSub, "Choose any. Your habits are drawn from these.")
        XCTAssertEqual(CopyBank.HabitsQuiz.unansweredFootnote, "Choose at least one to continue.")
        XCTAssertEqual(CopyBank.HabitsQuiz.weighsHeadline, "What weighs on you.")
        XCTAssertEqual(CopyBank.HabitsQuiz.weighsSub, "Name it plainly. It shapes what's proposed.")
    }

    // Controller ruling, 2026-09-01 (fix round, node authority over plan):
    // habQuizWeighs never gates, zero selections included.
    func test_canProceedFromStressSourcesNeverGates() {
        let vm = QuizViewModel()
        XCTAssertTrue(vm.canProceedFromStressSources)   // was: false at zero
        vm.selectedStressSources = [.work]
        XCTAssertTrue(vm.canProceedFromStressSources)
    }

    // MARK: - Task 4 (habQuizPace + habProposal, worthy-habits plan 2026-08-31/09-01)
    //
    // 1. `PacePreference.habitCount` regression pin — already true pre-Task-4
    //    (4/5/6), locked here so a later refactor can't silently drift it.
    // 2. `CopyBank.HabitsQuiz.proposalHeadline(count:)` — the habProposal
    //    headline follows the chosen pace, verbatim against
    //    WORTHY_HABITS.md §5.05 ("Headline count follows the chosen pace
    //    (four / five / six)").
    // 3. `QuizScreen4_Results.swap(current:)` stays within the swapped
    //    habit's own category and wraps to the first alternate after the
    //    last — `Tithe Habits.dc.html` line 526-530's own `propRows`/`swap`
    //    logic cycles per-row through `r.alts` (that row's category slice)
    //    with no cross-category or cross-row awareness; production mirrors
    //    it via `CuratedHabit.libraryByCategory[category]`. Verified mutant:
    //    replacing the category-scoped lookup with `CuratedHabit.library`
    //    (the whole 22-habit list) does NOT fail `test_swapStaysWithinCategory`
    //    — `CuratedHabit.library` happens to be grouped by category, so a
    //    category's FIRST entry still lands on a same-category neighbor by
    //    coincidence. It DOES fail `test_swapWrapsToFirstAfterLast`, which
    //    swaps a category's LAST entry and crosses the grouping boundary
    //    into the next category — confirmed by deliberately introducing
    //    the mutant and re-running both tests before landing this commit.

    func test_paceRowsCarryHabitCount() {
        XCTAssertEqual(PacePreference.gentle.habitCount, 4)
        XCTAssertEqual(PacePreference.moderate.habitCount, 5)
        XCTAssertEqual(PacePreference.ambitious.habitCount, 6)   // already true — regression pin
    }

    func test_proposalHeadlineFollowsPace() {
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalHeadline(count: 4), "Four habits, proposed.")
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalHeadline(count: 5), "Five habits, proposed.")
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalHeadline(count: 6), "Six habits, proposed.")
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalEyebrow, "From your answers")
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalSub, "Keep what fits. Swap what doesn't.")
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalFootnote, "Yours to change any time.")
    }

    func test_proposalCTAAndSwapLabelLocked() {
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalCTA, "Keep these")
        XCTAssertEqual(CopyBank.HabitsQuiz.swapLabel, "Swap")
    }

    func test_swapStaysWithinCategory() {
        guard let first = CuratedHabit.libraryByCategory[.healthAndMovement]?.first else {
            return XCTFail("expected health & movement library entries")
        }
        let swapped = QuizScreen4_Results.swap(current: first)
        XCTAssertEqual(swapped.category, .healthAndMovement)
        XCTAssertNotEqual(swapped.id, first.id)   // health & movement has 4 entries — cycles to a different one
    }

    func test_swapWrapsToFirstAfterLast() {
        guard let alternates = CuratedHabit.libraryByCategory[.socialAndConnection],
              let last = alternates.last else {
            return XCTFail("expected social & connection library entries")
        }
        let swapped = QuizScreen4_Results.swap(current: last)
        XCTAssertEqual(swapped.id, alternates.first?.id)
    }
}
