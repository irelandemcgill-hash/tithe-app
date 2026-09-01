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
}
