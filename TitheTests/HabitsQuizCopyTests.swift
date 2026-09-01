import XCTest
@testable import Tithe

// MARK: - HabitsQuizCopyTests
//
// Pins for Task 3 (habQuizValues + habQuizUnanswered + habQuizWeighs, worthy-habits
// plan 2026-08-31). Two things locked here:
//
// 1. `QuizViewModel.canProceedFromWhatMatters` loosens from the shipped 2-4
//    selection band to ANY nonzero selection, per WORTHY_HABITS.md §5.02/§5.10
//    ("Choose any. Your habits are drawn from these.") — design authority over
//    the shipped cap. The old band pins live on in `QuizViewModelTests.swift`,
//    retargeted (not deleted) to the new behavior.
// 2. The `habQuizValues`/`habQuizWeighs`/`habQuizUnanswered` node copy, verbatim
//    against WORTHY_HABITS.md §5.02/§5.03/§5.10.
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
}
