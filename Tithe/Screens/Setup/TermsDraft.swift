import Foundation

/// The single value the Set-the-terms screen edits. Pure: no stores, no
/// services, no SwiftUI. The view renders it and writes it back; the commit
/// intents in later tasks are the only things that touch persistence.
struct TermsDraft: Equatable {

    /// Why a draft cannot be committed. `nil` means every guard is satisfied.
    ///
    /// These are the SCREEN'S OWN pre-flight guards. They are deliberately not
    /// a mirror of `SessionService.startSession`, and must not be documented as
    /// one: that chokepoint refuses on onboarding-incomplete, the priority lock,
    /// an empty selection, and a `FamilyActivitySelection` encode failure — it
    /// never sees a window or a method at all. Of those four, only the empty
    /// selection is draft state; the other three are not knowable from a value
    /// the member is editing, so they are absent here by construction and
    /// `startSession` remains the only thing that enforces them.
    ///
    /// `.noAppsSelected` therefore duplicates the P0-1 refusal on purpose — so
    /// Begin is already dead on screen rather than failing after the tap — while
    /// `.windowInverted`, `.windowTooShort`, and `.methodMissingDestination`
    /// exist ONLY here. Nothing downstream re-checks them: `startSession`
    /// multiplies `durationMinutes` by 60 and starts a shielded, consequenced
    /// session with whatever it is handed. That makes these three load-bearing,
    /// not advisory.
    enum CommitBlocker: Equatable {
        case windowInverted
        case windowTooShort
        case noAppsSelected
        case methodMissingDestination
    }

    var method: TitheMethod
    /// The money figure for the money paths; ignored for `.wellbeing`.
    ///
    /// Set by `TermsAmountCurve` (Task 2), which is the only thing that clamps
    /// to `TitheAmountPolicy`. This field enforces neither wholeness nor the
    /// band: it is a `Double`, so fractional and out-of-band values are
    /// representable here and are the curve's job to prevent, not this type's.
    /// The policy binds the client only — no server surface enforces an amount
    /// ceiling today.
    var amount: Double
    /// The fitness figure and unit; nil for the money paths. Required when
    /// `method == .wellbeing` — see `commitBlocker`.
    var fitnessGoal: FitnessDraftGoal?
    /// Whether the chosen method has somewhere to send the consequence.
    ///
    /// A resolved world-fact the caller supplies, the same idiom as
    /// `meetsShieldRequirement`: the destination lives behind a linked account
    /// (`.future`), a chosen charity (`.cause`), or health verification
    /// (`.wellbeing`), none of which are fields on a draft. Passing the answer
    /// in keeps this type judging purely — it never reaches out to a store or a
    /// service to find out.
    var hasDestination: Bool
    var windowStart: Date
    var windowEnd: Date
    /// Whether the app-selection policy is satisfied — POLICY-APPLIED BY THE
    /// CALLER, which must pass
    /// `!BlockedApps.requiresSomethingToShield || BlockedApps.hasSomethingToShield(selection)`
    /// and not a raw token count.
    ///
    /// The carve-out is load-bearing and must survive the retirement of
    /// `SessionSetupView`. Apple's Screen Time daemon never grants on a
    /// simulator, so `FamilyActivityPicker` always yields an empty selection
    /// there; a caller that wired this straight from a token count would leave
    /// Begin permanently dead in every simulator build — including the
    /// screenshot pass this plan requires. Both places this decision lives today
    /// carve the simulator out deliberately (`SessionSetupView.canStart`,
    /// `BlockedApps.requiresSomethingToShield`), and this field inherits that
    /// contract rather than replacing it.
    var meetsShieldRequirement: Bool
    var shieldDuringCalendarEvents: Bool
    /// Weekday integers, empty when not repeating.
    ///
    /// The BASE is load-bearing, not just the range: these values become
    /// `FocusSchedule.dayOfWeek` verbatim (Task 5 passes them straight through,
    /// no conversion), and `HomeView` matches that column against
    /// `Calendar.component(.weekday:)`, which returns 1…7 and never 0. So this
    /// is the Calendar/`DateComponents.weekday` convention the rest of the app
    /// uses — 1 = Sunday … 7 = Saturday (weekdays = 2…6) — and NOT a 0-based
    /// app-local index. A 0-based Sunday would store `dayOfWeek == 0`, match no
    /// day Calendar can ever produce, and the schedule would silently never fire
    /// with no error surfaced, shifting every other chip one day early.
    var repeatDays: Set<Int>

    /// R3/§2.1: one source for the order, the enum's own declaration.
    static var selectableMethods: [TitheMethod] { TitheMethod.allCases }

    /// Derived, never stored — a stored duration and a stored window can
    /// disagree, and the audit history of this codebase is disagreements.
    ///
    /// ROUNDING: truncates toward zero (floor for non-negative windows), so a
    /// 119-second window reports 1 minute and anything under 60 seconds reports
    /// 0. Chosen, not incidental: a session must never be sold as longer than
    /// the window the member actually drew. The sub-minute case that truncation
    /// creates is refused by `.windowTooShort` rather than rounded up into a
    /// minute that does not exist.
    var durationMinutes: Int {
        max(0, Int(windowEnd.timeIntervalSince(windowStart) / 60))
    }

    var commitBlocker: CommitBlocker? {
        if windowEnd <= windowStart { return .windowInverted }
        // Truncation makes a 1–59 second window read as 0 minutes, and
        // `startSession` has no duration guard of its own — it computes
        // `targetSeconds = durationMinutes * 60` and would begin a shielded,
        // consequenced session with no time on it. Reachable from the calendar
        // suggestion card, whose EventKit events carry arbitrary seconds.
        // `SessionSetupView.canStart` and `CalendarService` both already require
        // `durationMinutes > 0`; this is that guard surviving their replacement.
        if durationMinutes < 1 { return .windowTooShort }
        if !meetsShieldRequirement { return .noAppsSelected }
        if !hasDestination { return .methodMissingDestination }
        // For `.wellbeing` the goal IS the destination — there is no account or
        // charity to land in, only a figure HealthKit can verify against. A
        // wellbeing draft with no goal has nowhere for the consequence to go.
        if method == .wellbeing && fitnessGoal == nil { return .methodMissingDestination }
        return nil
    }
}

/// The fitness half of a draft: a figure and the unit it is counted in.
struct FitnessDraftGoal: Equatable {
    var type: FitnessGoalType
    /// Named to match `FitnessGoal.target`, which Task 7 converts this into.
    /// Stays an `Int` here: the draft edits whole steps/minutes.
    var target: Int
}
