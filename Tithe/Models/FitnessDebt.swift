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
struct FitnessDebt: Codable, Equatable {

    /// The fitness metric being tracked (steps, activeCalories, exerciseMinutes).
    let goalType: FitnessGoalType

    /// The original session goal the user failed to complete.
    let originalGoal: Double

    /// How much progress the user had when they broke the session.
    let completedProgress: Double

    /// The remaining deficit that must be spread over the debt period.
    var remainingDeficit: Double {
        max(0, originalGoal - completedProgress)
    }

    /// The elevated daily goal: original goal + (deficit / 3).
    var elevatedDailyGoal: Double {
        originalGoal + (remainingDeficit / 3.0)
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
}
