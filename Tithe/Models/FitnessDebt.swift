import Foundation

// MARK: - FitnessDebt

/// Tracks a 3-day elevated fitness goal after a user breaks a wellbeing session early.
///
/// When a user exits a fitness session via "Take My Tithe" and chooses to carry the deficit forward,
/// their remaining goal is spread equally over the next 3 days. Each day, their blocked apps remain
/// locked until they hit the elevated daily target.
///
/// Example: 10K step goal, user exits at 4K done → 6K remaining → 12K/day for 3 days
/// (original 10K + 2K debt per day).
///
/// Compound goals carry each metric independently: a steps debt AND an
/// active-minutes debt, each with its own deficit and elevated daily goal. The
/// secondary fields are optional and decode to nil for single-metric (pre-compound)
/// debts, so persisted debts from before this change keep working.
struct FitnessDebt: Codable, Equatable {

    /// The fitness metric being tracked (steps, activeCalories, exerciseMinutes).
    let goalType: FitnessGoalType

    /// The original session goal the user failed to complete.
    let originalGoal: Double

    /// How much progress the user had when they broke the session.
    let completedProgress: Double

    // MARK: - Optional secondary metric (compound carry-forward)

    /// The secondary metric type (e.g. exerciseMinutes), or nil for a single-metric debt.
    let secondaryGoalType: FitnessGoalType?

    /// The original secondary goal. Nil whenever `secondaryGoalType` is nil.
    let secondaryOriginalGoal: Double?

    /// Secondary progress at the time of the break. Nil whenever `secondaryGoalType` is nil.
    let secondaryCompletedProgress: Double?

    /// The remaining deficit that must be spread over the debt period.
    var remainingDeficit: Double {
        max(0, originalGoal - completedProgress)
    }

    /// The elevated daily goal: original goal + (deficit / 3).
    var elevatedDailyGoal: Double {
        originalGoal + (remainingDeficit / 3.0)
    }

    /// Whether this debt carries a second metric.
    var hasSecondary: Bool {
        secondaryGoalType != nil
    }

    /// The remaining secondary deficit, or nil for a single-metric debt.
    var secondaryRemainingDeficit: Double? {
        guard let original = secondaryOriginalGoal, let done = secondaryCompletedProgress else { return nil }
        return max(0, original - done)
    }

    /// The elevated secondary daily goal, or nil for a single-metric debt.
    var secondaryElevatedDailyGoal: Double? {
        guard let original = secondaryOriginalGoal, let deficit = secondaryRemainingDeficit else { return nil }
        return original + (deficit / 3.0)
    }

    /// When the debt period starts (the day after the break).
    let startDate: Date

    /// When the debt period ends (3 days after start).
    var endDate: Date {
        Calendar.current.date(byAdding: .day, value: 3, to: startDate) ?? startDate
    }

    /// Number of times the user has broken a fitness session this week.
    let weeklyBreakCount: Int

    /// Whether the debt period is currently active.
    var isActive: Bool {
        let now = Date()
        return now >= startDate && now < endDate
    }

    // MARK: - Initializer
    //
    // Explicit so the optional secondary metric defaults to nil — existing
    // single-metric call sites compile unchanged, and Codable stays synthesized
    // (optional fields decode with decodeIfPresent, so pre-compound debts load).

    init(
        goalType: FitnessGoalType,
        originalGoal: Double,
        completedProgress: Double,
        secondaryGoalType: FitnessGoalType? = nil,
        secondaryOriginalGoal: Double? = nil,
        secondaryCompletedProgress: Double? = nil,
        startDate: Date,
        weeklyBreakCount: Int
    ) {
        self.goalType = goalType
        self.originalGoal = originalGoal
        self.completedProgress = completedProgress
        self.secondaryGoalType = secondaryGoalType
        self.secondaryOriginalGoal = secondaryOriginalGoal
        self.secondaryCompletedProgress = secondaryCompletedProgress
        self.startDate = startDate
        self.weeklyBreakCount = weeklyBreakCount
    }
}
