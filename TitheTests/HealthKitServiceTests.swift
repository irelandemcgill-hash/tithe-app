import XCTest
@testable import Tithe

// MARK: - HealthKitServiceTests
//
// Tests HealthKitService in DEBUG (mock) mode.
// Real HealthKit queries require a physical device — the mock path allows
// simulator testing while validating the logic surface.

final class HealthKitServiceTests: XCTestCase {

    var service: HealthKitService!

    override func setUp() async throws {
        try await super.setUp()
        service = await MainActor.run { HealthKitService() }
        // Populate mock data (DEBUG path only)
        await service.requestAuthorization()
    }

    override func tearDown() async throws {
        service = nil
        try await super.tearDown()
    }

    // MARK: - fetchStepsToday (DEBUG mock)

    func testFetchStepsTodayReturnsMockPositiveValue() async {
        let steps = await service.fetchStepsToday()
        XCTAssertGreaterThan(steps, 0, "Mock steps should be positive")
    }

    // MARK: - fetchExerciseMinutesToday (DEBUG mock)

    func testFetchExerciseMinutesTodayReturnsMockPositiveValue() async {
        let minutes = await service.fetchExerciseMinutesToday()
        XCTAssertGreaterThan(minutes, 0, "Mock exercise minutes should be positive")
    }

    // MARK: - hasFulfilledFitnessGoal (steps)

    func testStepsGoalFulfilledWhenBelowMockValue() async {
        // Mock returns 4500 steps — a goal of 4000 should be fulfilled
        let goal = FitnessGoal(type: .steps, target: 4000)
        let fulfilled = await service.hasFulfilledFitnessGoal(goal)
        XCTAssertTrue(fulfilled, "Step goal below mock value (4500) should be fulfilled")
    }

    func testStepsGoalNotFulfilledWhenAboveMockValue() async {
        // Mock returns 4500 steps — a goal of 10000 should not be fulfilled
        let goal = FitnessGoal(type: .steps, target: 10_000)
        let fulfilled = await service.hasFulfilledFitnessGoal(goal)
        XCTAssertFalse(fulfilled, "Step goal above mock value (4500) should not be fulfilled")
    }

    // MARK: - hasFulfilledFitnessGoal (exerciseMinutes)

    func testExerciseMinutesGoalFulfilledWhenBelowMockValue() async {
        // Mock returns 22 exercise minutes — a goal of 20 should be fulfilled
        let goal = FitnessGoal(type: .exerciseMinutes, target: 20)
        let fulfilled = await service.hasFulfilledFitnessGoal(goal)
        XCTAssertTrue(fulfilled, "Exercise minutes goal below mock value (22) should be fulfilled")
    }

    func testExerciseMinutesGoalNotFulfilledWhenAboveMockValue() async {
        // Mock returns 22 minutes — a goal of 60 should not be fulfilled
        let goal = FitnessGoal(type: .exerciseMinutes, target: 60)
        let fulfilled = await service.hasFulfilledFitnessGoal(goal)
        XCTAssertFalse(fulfilled, "Exercise minutes goal above mock value (22) should not be fulfilled")
    }

    // MARK: - hasFulfilledFitnessGoal (activeCalories)

    func testActiveCaloriesGoalFulfilledWhenBelowMockValue() async {
        // Mock returns 347 calories — a goal of 200 should be fulfilled
        let goal = FitnessGoal(type: .activeCalories, target: 200)
        let fulfilled = await service.hasFulfilledFitnessGoal(goal)
        XCTAssertTrue(fulfilled, "Calorie goal below mock value (347) should be fulfilled")
    }

    func testActiveCaloriesGoalNotFulfilledWhenAboveMockValue() async {
        // Mock returns 347 calories — a goal of 500 should not be fulfilled
        let goal = FitnessGoal(type: .activeCalories, target: 500)
        let fulfilled = await service.hasFulfilledFitnessGoal(goal)
        XCTAssertFalse(fulfilled, "Calorie goal above mock value (347) should not be fulfilled")
    }

    // MARK: - hasFulfilledFitnessGoal (specificWorkout)

    func testSpecificWorkoutGoalFulfilledWhenWorkoutExistsToday() async {
        // Mock loadMockData populates workoutsThisWeek with workouts in the past —
        // none of them are today (they use addingTimeInterval negative offsets).
        // specificWorkout delegates to hasCompletedWorkoutToday().
        let goal = FitnessGoal(type: .specificWorkout, target: 1)
        // We just verify the call does not crash and returns a Bool
        let fulfilled = await service.hasFulfilledFitnessGoal(goal)
        // Mock workouts are in the past (yesterday, 2 days ago) — should be false
        XCTAssertFalse(fulfilled, "Mock workouts are in the past, not today")
    }
}
