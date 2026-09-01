import XCTest
import SwiftData
@testable import Tithe

final class QuizViewModelTests: XCTestCase {

    private var container: ModelContainer!
    private var context: ModelContext!

    override func setUp() {
        super.setUp()
        let schema = Schema(versionedSchema: SchemaV3.self)
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try! ModelContainer(for: schema, configurations: [config])
        context = ModelContext(container)
    }

    override func tearDown() {
        container = nil
        context = nil
        super.tearDown()
    }

    // MARK: - Validation

    // Retargeted 2026-08-31 (worthy-habits Task 3): the shipped 2-4 selection
    // band is gone — WORTHY_HABITS.md §5.02/§5.10 is explicit that Q1 gates
    // only on "at least one," no upper cap. Coverage kept, not deleted;
    // `HabitsQuizCopyTests.test_canProceedFromWhatMattersRequiresOnlyOne`
    // carries the RED-first pin for this same change.
    func testCanProceedFromWhatMatters_requiresAtLeast1() {
        let vm = QuizViewModel()
        vm.selectedCategories = []
        XCTAssertFalse(vm.canProceedFromWhatMatters)

        vm.selectedCategories = [.healthAndMovement]
        XCTAssertTrue(vm.canProceedFromWhatMatters)
    }

    func testCanProceedFromWhatMatters_noUpperCap() {
        let vm = QuizViewModel()
        vm.selectedCategories = [.healthAndMovement, .socialAndConnection, .learningAndGrowth, .lifeAdmin]
        XCTAssertTrue(vm.canProceedFromWhatMatters)

        // 5+ no longer exceeds any limit — the shipped cap is gone.
        vm.selectedCategories = Set(HabitCategory.allCases.prefix(5))
        XCTAssertTrue(vm.canProceedFromWhatMatters)

        vm.selectedCategories = Set(HabitCategory.allCases)   // all 7
        XCTAssertTrue(vm.canProceedFromWhatMatters)
    }

    // Retargeted 2026-09-01 (worthy-habits Task 3 fix round): the shipped
    // nonzero requirement is gone — controller ruling overturns the plan's
    // own "stays unchanged" instruction in favor of the design authority
    // (`Tithe Habits.dc.html`'s `quizBlocked` logic, WORTHY_HABITS.md §5.10).
    // Coverage kept, not deleted;
    // `HabitsQuizCopyTests.test_canProceedFromStressSourcesNeverGates`
    // carries the RED-first pin for this same change.
    func testCanProceedFromStressSources_neverGates() {
        let vm = QuizViewModel()
        vm.selectedStressSources = []
        XCTAssertTrue(vm.canProceedFromStressSources)

        vm.selectedStressSources = [.work]
        XCTAssertTrue(vm.canProceedFromStressSources)
    }

    // MARK: - Confirmed Habits

    func testConfirmedHabitsExcludesDeselected() {
        let vm = QuizViewModel()
        vm.selectedCategories = [.healthAndMovement, .socialAndConnection, .learningAndGrowth]
        vm.selectedStressSources = [.work]
        vm.pacePreference = .gentle
        vm.generateRecommendations()

        XCTAssertEqual(vm.confirmedHabits.count, 4)

        // Deselect one
        if let firstHabit = vm.recommendedHabits.first {
            vm.deselectedHabitIDs.insert(firstHabit.id)
            XCTAssertEqual(vm.confirmedHabits.count, 3)
        }
    }

    func testConfirmedHabitsReturnsAllWhenNoneDeselected() {
        let vm = QuizViewModel()
        vm.selectedCategories = [.healthAndMovement, .socialAndConnection]
        vm.selectedStressSources = [.work]
        vm.pacePreference = .moderate
        vm.generateRecommendations()

        XCTAssertEqual(vm.confirmedHabits.count, vm.recommendedHabits.count)
    }

    // MARK: - Generate Recommendations

    func testGenerateRecommendationsClearsDeselections() {
        let vm = QuizViewModel()
        vm.selectedCategories = [.healthAndMovement, .socialAndConnection]
        vm.selectedStressSources = [.work]
        vm.pacePreference = .gentle
        vm.generateRecommendations()

        // Deselect one
        if let firstHabit = vm.recommendedHabits.first {
            vm.deselectedHabitIDs.insert(firstHabit.id)
        }
        XCTAssertFalse(vm.deselectedHabitIDs.isEmpty)

        // Regenerate — deselections should clear
        vm.generateRecommendations()
        XCTAssertTrue(vm.deselectedHabitIDs.isEmpty)
    }

    // MARK: - Save Results

    func testSaveResultsCreatesHabits() {
        let vm = QuizViewModel()
        vm.selectedCategories = [.healthAndMovement, .socialAndConnection]
        vm.selectedStressSources = [.work, .health]
        vm.pacePreference = .gentle
        vm.generateRecommendations()

        vm.saveResults(context: context)

        let descriptor = FetchDescriptor<SchemaV3.WorthyHabit>()
        let habits = try! context.fetch(descriptor)
        XCTAssertEqual(habits.count, vm.confirmedHabits.count)
        XCTAssertTrue(habits.allSatisfy(\.isActive))
    }

    func testSaveResultsCreatesQuizResponse() {
        let vm = QuizViewModel()
        vm.selectedCategories = [.healthAndMovement, .socialAndConnection]
        vm.selectedStressSources = [.work]
        vm.pacePreference = .moderate
        vm.generateRecommendations()

        vm.saveResults(context: context)

        let descriptor = FetchDescriptor<SchemaV3.HabitQuizResponse>()
        let responses = try! context.fetch(descriptor)
        XCTAssertEqual(responses.count, 1)

        let response = responses.first!
        XCTAssertEqual(response.pacePreference, "moderate")
        XCTAssertTrue(response.whatMattersValues.contains(HabitCategory.healthAndMovement.rawValue))
        XCTAssertTrue(response.stressSources.contains(StressSource.work.rawValue))
    }

    func testSaveResultsIncludesPersonaSignal() {
        let vm = QuizViewModel()
        vm.selectedCategories = [.healthAndMovement, .socialAndConnection]
        vm.selectedStressSources = [.purpose, .health]
        vm.pacePreference = .gentle
        vm.generateRecommendations()

        vm.saveResults(context: context)

        let descriptor = FetchDescriptor<SchemaV3.HabitQuizResponse>()
        let responses = try! context.fetch(descriptor)
        let response = responses.first!
        XCTAssertNotNil(response.personaSignal)
        XCTAssertNotNil(response.personaConfidence)
    }

    // MARK: - Retake Logic

    func testRetakeDeactivatesOldHabitsNotInNewRecommendations() {
        // First take
        let vm1 = QuizViewModel()
        vm1.selectedCategories = [.healthAndMovement, .socialAndConnection]
        vm1.selectedStressSources = [.work]
        vm1.pacePreference = .gentle
        vm1.generateRecommendations()
        vm1.saveResults(context: context)

        let descriptor = FetchDescriptor<SchemaV3.WorthyHabit>()
        let firstHabits = try! context.fetch(descriptor)
        let firstCount = firstHabits.count
        XCTAssertTrue(firstCount > 0)

        // Second take with different categories
        let vm2 = QuizViewModel()
        vm2.selectedCategories = [.financialWellness, .creativeExpression]
        vm2.selectedStressSources = [.money]
        vm2.pacePreference = .gentle
        vm2.generateRecommendations()
        vm2.saveResults(context: context)

        // Check: old habits deactivated, new ones active
        let allHabits = try! context.fetch(descriptor)
        let activeHabits = allHabits.filter(\.isActive)
        let inactiveHabits = allHabits.filter { !$0.isActive }

        XCTAssertTrue(activeHabits.count > 0, "Should have active habits from retake")
        XCTAssertTrue(inactiveHabits.count > 0, "Should have deactivated habits from first take")

        // All active habits should be from the new categories
        for habit in activeHabits {
            XCTAssertTrue(
                habit.categoryRawValue == HabitCategory.financialWellness.rawValue ||
                habit.categoryRawValue == HabitCategory.creativeExpression.rawValue,
                "Active habit '\(habit.name)' should be from new categories"
            )
        }
    }

    func testRetakeDoesNotDuplicateExistingHabits() {
        // First take
        let vm1 = QuizViewModel()
        vm1.selectedCategories = [.healthAndMovement, .socialAndConnection]
        vm1.selectedStressSources = [.work]
        vm1.pacePreference = .gentle
        vm1.generateRecommendations()
        let firstRecommendations = vm1.recommendedHabits
        vm1.saveResults(context: context)

        let descriptor = FetchDescriptor<SchemaV3.WorthyHabit>()
        let countAfterFirst = try! context.fetch(descriptor).count

        // Second take — use EXACT same recommendations to guarantee no new IDs
        let vm2 = QuizViewModel()
        vm2.selectedCategories = vm1.selectedCategories
        vm2.selectedStressSources = vm1.selectedStressSources
        vm2.pacePreference = vm1.pacePreference
        // Directly set recommendations to match first run (avoids Set ordering variance)
        vm2.recommendedHabits = firstRecommendations
        vm2.deselectedHabitIDs = []
        vm2.saveResults(context: context)

        let countAfterSecond = try! context.fetch(descriptor).count
        XCTAssertEqual(countAfterFirst, countAfterSecond,
                       "Retake with same habits should not create duplicates")
    }

    func testRetakeAppendsQuizResponse() {
        let vm1 = QuizViewModel()
        vm1.selectedCategories = [.healthAndMovement, .socialAndConnection]
        vm1.selectedStressSources = [.work]
        vm1.pacePreference = .gentle
        vm1.generateRecommendations()
        vm1.saveResults(context: context)

        let vm2 = QuizViewModel()
        vm2.selectedCategories = [.financialWellness, .creativeExpression]
        vm2.selectedStressSources = [.money]
        vm2.pacePreference = .ambitious
        vm2.generateRecommendations()
        vm2.saveResults(context: context)

        let descriptor = FetchDescriptor<SchemaV3.HabitQuizResponse>()
        let responses = try! context.fetch(descriptor)
        XCTAssertEqual(responses.count, 2, "Each quiz take should append a response")
    }
}
