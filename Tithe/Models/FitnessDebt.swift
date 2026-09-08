import Foundation

// MARK: - FitnessDebt

/// Tracks the movement a member still owes after breaking a wellbeing session early.
///
/// The gap between the goal and what they had done IS the consequence, split evenly
/// over the next `carryForwardDays` — the same redirection a money member makes when
/// they send the $10 they owe. Nothing is added on top of their normal goal.
///
/// Example at the current rules: 10K step goal, member breaks at 7K → gap 3,000 →
/// **1,500/day for 2 days.**
///
/// Two rulings produced this shape, and reading either one alone gets it wrong:
///   • 2026-08-03 (build 24) removed the deficit SURCHARGE (`originalGoal + deficit/days`) —
///     breaking a session does not raise the bar.
///   • 2026-08-07 (spec §4.1) clarified — not reversed — that ruling: what carries is the
///     GAP over the window, not the whole original goal. The Aug 3 edit had deleted the
///     surcharge term and left `originalGoal` where the deficit belonged, which asked a
///     member with a 3,000-step gap for 10,000/day. Shipped that way through build 27.
///
/// Compound goals carry each metric independently: a steps gap AND an active-minutes
/// gap, each with its own carried daily figure. The secondary fields are optional and
/// decode to nil for single-metric (pre-compound) debts, so persisted debts from before
/// that change keep working.
///
/// NOTE on persisted debts: `carriedDailyGap` is computed, never stored, so every debt
/// already in an App Group re-derives at the corrected rate as soon as this ships. The
/// `ConsequenceRecord`s minted from the old value are a separate matter — see
/// `SessionService.chooseFitnessDebt`.
struct FitnessDebt: Codable, Equatable {

    /// Number of days a broken wellbeing session's deficit is carried over.
    ///
    /// **Founder ruling 2026-07-31: two days** (was three).
    ///
    /// Sets the length of the debt window AND the divisor: the gap is split evenly
    /// across these days (spec §4.1, 2026-08-07). Changing it changes what a member
    /// owes per day, not just for how long.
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

    // MARK: - The rule, defined once
    //
    // Stated as statics over (target, current) rather than only as properties,
    // because the two callers do not both have a `FitnessDebt`.
    // `FitnessExitDecisionView` previews these figures at the moment the member is
    // deciding whether to accept a debt at all — before one exists — so it has only
    // the raw App Group target/current. It used to carry its own copy of the
    // arithmetic, joined to this file by a comment claiming the two "mirror" each
    // other. Nothing enforced that, and they were both wrong together until §4.1.

    /// The gap: what the member did not do. This is the whole consequence.
    static func remainingGap(target: Double, current: Double) -> Double {
        max(0, target - current)
    }

    /// The gap split evenly across the window — what the member owes per day.
    /// Goal 10,000 broken at 7,000 → 3,000 ÷ 2 → 1,500/day.
    static func carriedDailyGap(target: Double, current: Double) -> Double {
        remainingGap(target: target, current: current) / Double(carryForwardDays)
    }

    // MARK: - Derived figures

    /// This debt's gap. Load-bearing, not bookkeeping: `carriedDailyGap` is what
    /// gets split. (It was demoted to "history/analytics only" between 2026-08-03
    /// and the §4.1 correction, which is how the daily figure came to be computed
    /// from `originalGoal` instead.)
    var remainingDeficit: Double {
        Self.remainingGap(target: originalGoal, current: completedProgress)
    }

    /// What this debt costs the member per day for the length of its window.
    var carriedDailyGap: Double {
        Self.carriedDailyGap(target: originalGoal, current: completedProgress)
    }

    /// Whether this debt carries a second metric.
    var hasSecondary: Bool {
        secondaryGoalType != nil
    }

    /// The remaining secondary gap, or nil for a single-metric debt.
    var secondaryRemainingDeficit: Double? {
        guard let target = secondaryOriginalGoal, let current = secondaryCompletedProgress else { return nil }
        return Self.remainingGap(target: target, current: current)
    }

    /// The secondary gap split across the window, or nil for a single-metric debt.
    /// Same rule as the primary, applied independently to the second metric.
    var secondaryCarriedDailyGap: Double? {
        guard let target = secondaryOriginalGoal, let current = secondaryCompletedProgress else { return nil }
        return Self.carriedDailyGap(target: target, current: current)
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

// MARK: - Day-10 alert threshold (Tabs & Surfaces, Task 1)

extension FitnessDebt {
    /// Founder ruling (Tabs & Surfaces spec §3, L-tier obDayTen): a carried debt
    /// escalates to the Home alert card once it has been carried this many days —
    /// independent of `carryForwardDays` (the 2-day earn-back window), which only
    /// gates the polling loop. Single source of truth; the resolver, HomeView, and
    /// the Ledger's freshness note all derive from here, never a local literal "10".
    static let alertThresholdDays = 10

    /// True once `startDate` is at least `alertThresholdDays` in the past.
    func isPastAlertThreshold(now: Date = Date()) -> Bool {
        guard let alertDate = Calendar.current.date(
            byAdding: .day, value: Self.alertThresholdDays, to: startDate
        ) else { return false }
        return now >= alertDate
    }
}
