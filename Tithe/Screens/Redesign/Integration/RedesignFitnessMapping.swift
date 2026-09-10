import Foundation

// MARK: - RedesignFitnessMapping
//
// Part 2 plan 2, Task 3 (G12). `RedesignFitnessUnit` (the redesign screens' own fitGoal
// options, `Tithe/Components/Redesign/BranchContentBlocks.swift`) and `FitnessGoalType` (the
// shipped model, `Tithe/Models/ConsequenceRecord.swift`) are two separate enums with different
// raw values (`.calories` vs `.activeCalories`, `.minutes` vs `.exerciseMinutes`, `.workouts`
// vs `.specificWorkout`); this is the one place that translates between them, in both
// directions, so no call site has to hand-roll the switch.
enum RedesignFitnessMapping {
    static func goalType(for unit: RedesignFitnessUnit) -> FitnessGoalType {
        switch unit {
        case .steps: return .steps
        case .calories: return .activeCalories
        case .minutes: return .exerciseMinutes
        case .workouts: return .specificWorkout
        }
    }

    static func unit(for type: FitnessGoalType) -> RedesignFitnessUnit {
        switch type {
        case .steps: return .steps
        case .activeCalories: return .calories
        case .exerciseMinutes: return .minutes
        case .specificWorkout: return .workouts
        }
    }
}
