import Foundation

// MARK: - FitnessDebt

/// Tracks an elevated fitness goal after a user breaks a wellbeing session early.
///
/// When a user exits a fitness session via "Take My Tithe" and chooses to carry the deficit forward,
/// their remaining goal is spread equally over the next `carryForwardDays`. Each day, their blocked
/// apps remain locked until they hit the elevated daily target.
///
/// Example at the current rules: 10K step goal, user exits at 4K done → the goal simply
/// carries: 10K/day for 2 days. (The deficit surcharge — goal + deficit/days — was
/// REMOVED by founder ruling 2026-08-03, build 24: breaking a session does not raise
/// the bar, it extends it.)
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
    /// Sets the length of the debt window. (It no longer affects the daily bar:
    /// the deficit surcharge was removed by founder ruling 2026-08-03 — the carried
    /// daily goal is simply the original goal.)
    ///
    /// Single source of truth for the day count; every mention derives from here.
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

    /// The carried daily goal — simply the ORIGINAL goal, repeated for each day
    /// of the window. Founder ruling 2026-08-03 (build 24) removed the deficit
    /// surcharge (`originalGoal + deficit/days`): breaking a session extends the
    /// commitment, it does not raise the bar. Name kept for call-site stability;
    /// `remainingDeficit` is retained on the record for history/analytics only.
    var elevatedDailyGoal: Double {
        originalGoal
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
        // Same ruling as the primary: the secondary goal carries unmodified.
        _ = deficit
        return original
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
