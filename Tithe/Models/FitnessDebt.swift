import Foundation

// MARK: - FitnessDebt

/// Tracks an elevated fitness goal after a user breaks a wellbeing session early.
///
/// When a user exits a fitness session via "Take My Tithe" and chooses to carry the deficit forward,
/// their remaining goal is spread equally over the next `carryForwardDays`. Each day, their blocked
/// apps remain locked until they hit the elevated daily target.
///
/// Example at the current two-day setting: 10K step goal, user exits at 4K done → 6K remaining →
/// 13K/day for 2 days (original 10K + 3K debt per day).
///
/// Compound goals carry each metric independently: a steps debt AND an
/// active-minutes debt, each with its own deficit and elevated daily goal. The
/// secondary fields are optional and decode to nil for single-metric (pre-compound)
/// debts, so persisted debts from before this change keep working.
struct FitnessDebt: Codable, Equatable {

    /// Number of days a broken wellbeing session's deficit is carried over.
    ///
    /// **Founder ruling 2026-07-31: two days** (was three).
    ///
    /// This value sets BOTH the length of the debt window and the height of the daily
    /// bar — the elevated goal is `originalGoal + deficit / carryForwardDays`. Fewer
    /// days means a *harder day*, not merely a shorter run: at a 6K deficit on a 10K
    /// goal, three days asked 12K/day (36K total) and two days asks 13K/day (26K total).
    ///
    /// Single source of truth. `FitnessExitDecisionView` used to duplicate both the
    /// `/ 3.0` divisor and the literal "next 3 days" in its copy, so the figure a member
    /// was shown and the debt actually persisted could drift apart with no test failing.
    /// Every day-count and every divisor now derives from here.
    static let carryForwardDays = 2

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

    /// The elevated daily goal: original goal + (deficit / `carryForwardDays`).
    var elevatedDailyGoal: Double {
        originalGoal + (remainingDeficit / Double(Self.carryForwardDays))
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
        return original + (deficit / Double(Self.carryForwardDays))
    }

    /// When the debt period starts (the day after the break).
    let startDate: Date

    /// When the debt period ends (`carryForwardDays` after start).
    var endDate: Date {
        Calendar.current.date(byAdding: .day, value: Self.carryForwardDays, to: startDate) ?? startDate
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
