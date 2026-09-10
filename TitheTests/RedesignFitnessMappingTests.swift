import XCTest
@testable import Tithe

/// Part 2 plan 2, Task 3 (G12). Pins the fitGoal↔fitness-model mapping in both directions for
/// all four units.
final class RedesignFitnessMappingTests: XCTestCase {
    func test_stepsMapsToSteps() {
        XCTAssertEqual(RedesignFitnessMapping.goalType(for: .steps), .steps)
        XCTAssertEqual(RedesignFitnessMapping.unit(for: .steps), .steps)
    }

    func test_caloriesMapsToActiveCalories() {
        XCTAssertEqual(RedesignFitnessMapping.goalType(for: .calories), .activeCalories)
        XCTAssertEqual(RedesignFitnessMapping.unit(for: .activeCalories), .calories)
    }

    func test_minutesMapsToExerciseMinutes() {
        XCTAssertEqual(RedesignFitnessMapping.goalType(for: .minutes), .exerciseMinutes)
        XCTAssertEqual(RedesignFitnessMapping.unit(for: .exerciseMinutes), .minutes)
    }

    func test_workoutsMapsToSpecificWorkout() {
        XCTAssertEqual(RedesignFitnessMapping.goalType(for: .workouts), .specificWorkout)
        XCTAssertEqual(RedesignFitnessMapping.unit(for: .specificWorkout), .workouts)
    }

    /// Round-trip in both directions for every case: the mutant this closes is a swap of any
    /// two mapping cases in either direction, which the four targeted tests above would also
    /// catch individually, but this proves no case was left unexercised.
    func test_allFourCasesRoundTripInBothDirections() {
        XCTAssertEqual(RedesignFitnessUnit.allCases.count, 4, "sweep guard")
        XCTAssertEqual(FitnessGoalType.allCases.count, 4, "sweep guard")
        for unit in RedesignFitnessUnit.allCases {
            XCTAssertEqual(RedesignFitnessMapping.unit(for: RedesignFitnessMapping.goalType(for: unit)), unit)
        }
        for type in FitnessGoalType.allCases {
            XCTAssertEqual(RedesignFitnessMapping.goalType(for: RedesignFitnessMapping.unit(for: type)), type)
        }
    }
}
