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
    /// The DIVISOR: the gap is split evenly across this many days (spec §4.1,
    /// 2026-08-07). Changing it changes what a member owes per day. It is also
    /// the cap Home's `daysLeft` display uses, and the day count named in copy.
    ///
    /// It does NOT set the window's length any more, that is
    /// `earnBackWindow`, an exact duration rather than a calendar-day count
    /// (2026-09-10 amendment, R11). The two happen to agree numerically (2
    /// days ⇔ 48 hours) because the founder has never separated them, but
    /// they are read from different places for different reasons: this one
    /// for "how many days do we divide by", `earnBackWindow` for "how long is
    /// the window, to the second".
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

    /// When the debt period starts: set once, at the first break, and never
    /// moved by a later break (2026-09-10 amendment, R1).
    let startDate: Date

    /// The break INSTANT of the most recent break, not a midnight, not a
    /// day boundary, the actual moment the member broke the session (founder
    /// ruling 2026-09-10, R11). The 48-hour earn-back window (`earnBackEndDate`)
    /// runs from exactly here.
    ///
    /// This is a correction, not the original shape: before R11, both mint
    /// sites (`SessionService.chooseFitnessDebt`,
    /// `FitnessConsequenceService.persistCarryForwardDebt`) passed
    /// `startOfDay(tomorrow)` here too, the midnight after the break day,
    /// the same value `startDate` holds. That made the "48 hours" actually
    /// run anywhere from 48 to roughly 72 hours after the real break instant
    /// depending on time of day, and made a first-break debt's `isActive`
    /// false for the rest of the break day (R10 review). R11 fixes both by
    /// separating the two: `startDate` stays the midnight after the first
    /// break day and keeps driving the carried-days clock, the day-7 alert,
    /// and the day-14 ceiling untouched; `latestBreakDate` moves to the
    /// instant and is what `earnBackEndDate` and `isActive` read.
    ///
    /// Equal to `startDate` for a debt with only one break, coincidentally,
    /// since the two are still passed the same production `Date()` call by
    /// each mint site, not because either derives from the other. Moves
    /// forward when a second break reopens the earn-back window while the
    /// debt is still open (2026-09-10 amendment, R6). `startDate` never
    /// moves; this does.
    ///
    /// Custom-decoded: a debt persisted before this field existed has no
    /// `latestBreakDate` key, and decodes it as `startDate`, the closest
    /// available value, not a claim that the two ever meant the same thing.
    let latestBreakDate: Date

    /// When the earn-back window closes: exactly `earnBackWindow` after the
    /// MOST RECENT break (R2, R6), not the original one, and not rounded to
    /// a calendar day (R11, see `earnBackWindow`'s own comment).
    var earnBackEndDate: Date {
        latestBreakDate.addingTimeInterval(Self.earnBackWindow)
    }

    /// The earn-back window's length: 48 hours, exactly, from
    /// `latestBreakDate` (founder ruling 2026-09-10, R11). Single source of
    /// truth for the window duration, `earnBackEndDate` is the only reader.
    ///
    /// Deliberately a `TimeInterval`, not a day count added via `Calendar`:
    /// the founder's number is 48 hours, not "the break day plus the next
    /// calendar day," and a calendar-day add is what R10 shipped with and
    /// R11 corrects, it let the window run past 48 hours depending on what
    /// time of day the break landed. `carryForwardDays` is a different
    /// number for a different job: the divisor the gap is split across, and
    /// the cap Home's `daysLeft` display uses. The two agree numerically (2
    /// days, 48 hours) only because the founder has not yet pulled them
    /// apart; nothing here assumes they always will.
    static let earnBackWindow: TimeInterval = 48 * 3600

    /// Kept for existing callers under its original name; now derives from
    /// `earnBackEndDate` so it follows the most recent break rather than the
    /// original one (2026-09-10 amendment).
    var endDate: Date { earnBackEndDate }

    /// Number of times the user has broken a fitness session this week.
    let weeklyBreakCount: Int

    /// Whether the debt period is currently active: within the earn-back
    /// window reopened by the most recent break.
    ///
    /// Active from the break INSTANT (R11), not `startDate` (the midnight
    /// after the break day): the R10 shape read `now >= startDate`, which
    /// made a first-break debt inactive for the rest of the break day itself
    ///, the exact window the member could still be earning it back in, an
    /// asymmetry the R10 review flagged and R11 resolves.
    var isActive: Bool {
        let now = Date()
        return now >= latestBreakDate && now < earnBackEndDate
    }

    // MARK: - Initializer
    //
    // Explicit so the optional secondary metric defaults to nil: existing
    // single-metric call sites compile unchanged. `latestBreakDate` is added
    // LAST with no default (a default parameter cannot reference another
    // parameter), so every call site that needs `latestBreakDate == startDate`
    // uses the convenience initializer below instead.

    init(
        goalType: FitnessGoalType,
        originalGoal: Double,
        completedProgress: Double,
        secondaryGoalType: FitnessGoalType? = nil,
        secondaryOriginalGoal: Double? = nil,
        secondaryCompletedProgress: Double? = nil,
        startDate: Date,
        weeklyBreakCount: Int,
        latestBreakDate: Date
    ) {
        self.goalType = goalType
        self.originalGoal = originalGoal
        self.completedProgress = completedProgress
        self.secondaryGoalType = secondaryGoalType
        self.secondaryOriginalGoal = secondaryOriginalGoal
        self.secondaryCompletedProgress = secondaryCompletedProgress
        self.startDate = startDate
        self.weeklyBreakCount = weeklyBreakCount
        self.latestBreakDate = latestBreakDate
    }

    /// Convenience initializer that defaults `latestBreakDate` to `startDate`.
    ///
    /// Production no longer calls this (R11, 2026-09-10 amendment): both mint
    /// sites now pass the real break instant through the designated
    /// initializer above, since `latestBreakDate == startDate` is exactly the
    /// bug this amendment fixes, it made the earn-back window run from a
    /// midnight rather than the break itself. This initializer stays for
    /// tests and legacy-shaped fixtures that legitimately want the two equal
    /// (a single-break debt with no distinguishable break instant to assert
    /// on) and for symmetry with what `init(from:)` decodes for a debt
    /// persisted before `latestBreakDate` existed.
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
        self.init(
            goalType: goalType,
            originalGoal: originalGoal,
            completedProgress: completedProgress,
            secondaryGoalType: secondaryGoalType,
            secondaryOriginalGoal: secondaryOriginalGoal,
            secondaryCompletedProgress: secondaryCompletedProgress,
            startDate: startDate,
            weeklyBreakCount: weeklyBreakCount,
            latestBreakDate: startDate
        )
    }

    // MARK: - Decoding
    //
    // Manual `init(from:)` so a debt persisted before `latestBreakDate`
    // existed keeps loading: the key is simply absent, and the fallback is
    // `startDate`, the value a single-break debt's `latestBreakDate` would
    // hold anyway. `encode(to:)` and `CodingKeys` stay compiler-synthesized;
    // writing this initializer alone does not disable that synthesis.

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        goalType = try container.decode(FitnessGoalType.self, forKey: .goalType)
        originalGoal = try container.decode(Double.self, forKey: .originalGoal)
        completedProgress = try container.decode(Double.self, forKey: .completedProgress)
        secondaryGoalType = try container.decodeIfPresent(FitnessGoalType.self, forKey: .secondaryGoalType)
        secondaryOriginalGoal = try container.decodeIfPresent(Double.self, forKey: .secondaryOriginalGoal)
        secondaryCompletedProgress = try container.decodeIfPresent(Double.self, forKey: .secondaryCompletedProgress)
        startDate = try container.decode(Date.self, forKey: .startDate)
        weeklyBreakCount = try container.decode(Int.self, forKey: .weeklyBreakCount)
        latestBreakDate = try container.decodeIfPresent(Date.self, forKey: .latestBreakDate) ?? startDate
    }
}

// MARK: - Alert threshold and ceiling (2026-09-10 amendment, founder ruling 2 / 7 / 14)

extension FitnessDebt {
    /// Founder ruling (2026-09-10, superseding the earlier day-10 reading): a
    /// carried debt escalates to the Home alert card once it has been carried
    /// this many days from `startDate`, independent of `earnBackWindow` (the
    /// 48-hour earn-back window), which only gates the polling loop.
    /// Single source of truth; the resolver, HomeView, and the Ledger's
    /// freshness note all derive from here, never a local literal.
    static let alertThresholdDays = 7

    /// Founder ruling (2026-09-10): the day, counted from `startDate`, at or
    /// after which an unsettled debt is closed as lapsed on the next
    /// foreground sweep: kept in history, removed from the active key,
    /// never silently deleted. Single source of truth for the ceiling sweep.
    static let ceilingDays = 14

    /// True once `startDate` is at least `alertThresholdDays` in the past.
    func isPastAlertThreshold(now: Date = Date()) -> Bool {
        guard let alertDate = Calendar.current.date(
            byAdding: .day, value: Self.alertThresholdDays, to: startDate
        ) else { return false }
        return now >= alertDate
    }

    /// The day-14 ceiling, computed once from `startDate`. Single definition;
    /// `isPastCeiling` and `SessionService.settleDeliveredFitnessDebtIfNeeded`
    /// (R10, 2026-09-10 amendment) both read this rather than repeating the
    /// calendar arithmetic. Falls back to `.distantFuture`, not `startDate`,
    /// so a nil calendar result reads as never past the ceiling, the same
    /// safe default `isPastCeiling` had before this was hoisted out.
    var ceilingDate: Date {
        Calendar.current.date(byAdding: .day, value: Self.ceilingDays, to: startDate) ?? .distantFuture
    }

    /// True once `startDate` is at least `ceilingDays` in the past.
    func isPastCeiling(now: Date = Date()) -> Bool {
        now >= ceilingDate
    }
}

// MARK: - Weekly break classification (proposal `fitness-first-break-is-not-a-repeat`, 2026-09-20)

extension FitnessDebt {
    /// Pure. Is THIS early exit a repeat one for the week?
    ///
    /// `countIncludingThisExit` is `FitnessDebtManager.currentWeeklyBreakCount()`
    /// read at decision-screen-build time — i.e. AFTER `SessionService.confirmEarlyExit`'s
    /// wellbeing arm has already incremented it for the exit being classified right
    /// now (see that method's doc comment). So a genuine first break of the week
    /// reads `1`, not `0`, by the time anything asks — and the threshold this
    /// predicate uses is `> 1`, not `> 0`, for exactly that reason: `1` is the
    /// count OF this exit, not evidence of one before it.
    ///
    /// `FitnessExitDecisionView.breakOrdinal`'s own `case ..<2: return "first"`
    /// already encoded this intent (an ordinal of 1 IS "first," never a repeat) —
    /// this predicate is that same intent, hoisted out, named, and testable on its
    /// own rather than left implicit in a view's private computed property.
    static func isRepeatBreak(countIncludingThisExit: Int, hasActiveDebt: Bool) -> Bool {
        hasActiveDebt || countIncludingThisExit > 1
    }
}

// MARK: - History

/// How a closed fitness debt was resolved: earned back (or "Give instead" /
/// community settlement) reads `.settled`; reaching the day-14 ceiling
/// unsettled reads `.lapsed`. "Lapsed" names an incomplete commitment, not an
/// ongoing consequence: the record is closed either way.
enum FitnessDebtOutcome: String, Codable, Equatable {
    case settled
    case lapsed
}

/// One closed fitness debt, kept for the Ledger and any history surface.
/// Appended by `FitnessDebtManager.closeDebt(outcome:defaults:)` whenever the
/// active debt is resolved, whichever way.
struct FitnessDebtHistoryEntry: Codable, Equatable {
    let debt: FitnessDebt
    let outcome: FitnessDebtOutcome
    let closedAt: Date
}
