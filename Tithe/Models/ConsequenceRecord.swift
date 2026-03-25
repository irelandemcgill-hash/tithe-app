import Foundation

// MARK: - ConsequenceOutcome

/// Describes the outcome of a triggered consequence.
enum ConsequenceOutcome: String, Codable, CaseIterable {
    /// The consequence was successfully executed (payment processed, donation made, fitness goal met).
    case completed
    /// The consequence is owed but has not been processed yet (e.g., nil method or deferred execution).
    case owed
    /// The consequence window expired without the user fulfilling the fitness goal.
    case expired
    /// The consequence has been triggered but is awaiting execution (in progress).
    case pending
}

// MARK: - FitnessGoalType

/// Identifies which fitness metric is tracked for a wellbeing-method consequence.
enum FitnessGoalType: String, Codable, CaseIterable {
    case steps
    case activeCalories
    case exerciseMinutes
    case specificWorkout
}

// MARK: - FitnessGoal

/// A specific fitness target with a metric type and numeric goal.
struct FitnessGoal: Codable, Equatable {
    let type: FitnessGoalType
    let target: Double
}

// MARK: - ConsequenceRecord

/// Records a single triggered consequence event.
/// Append-only — consequences are never mutated after recording, only accumulated.
struct ConsequenceRecord: Codable, Identifiable {
    let id: UUID
    let triggeredAt: Date
    let method: TitheMethod
    let amountOrGoal: Double
    let goalType: FitnessGoalType?
    let outcome: ConsequenceOutcome
}
