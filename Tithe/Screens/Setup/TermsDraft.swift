import Foundation

/// The single value the Set-the-terms screen edits. Pure: no stores, no
/// services, no SwiftUI. The view renders it and writes it back; the commit
/// intents in later tasks are the only things that touch persistence.
struct TermsDraft: Equatable {

    /// Why a draft cannot be committed. `nil` means every guard is satisfied.
    /// These mirror the chokepoint's own refusals so the screen can disable
    /// its action instead of offering a start that `startSession` will reject.
    enum CommitBlocker: Equatable {
        case windowInverted
        case noAppsSelected
        case methodMissingDestination
    }

    var method: TitheMethod
    /// Whole dollars for the money paths; ignored for `.wellbeing`.
    var amount: Double
    /// The fitness figure and unit; nil for the money paths.
    var fitnessGoal: FitnessDraftGoal?
    var windowStart: Date
    var windowEnd: Date
    var hasShieldableApps: Bool
    var shieldDuringCalendarEvents: Bool
    /// Weekday indices (0 = Sunday … 6 = Saturday), empty when not repeating.
    var repeatDays: Set<Int>

    /// R3/§2.1: one source for the order, the enum's own declaration.
    static var selectableMethods: [TitheMethod] { TitheMethod.allCases }

    /// Derived, never stored — a stored duration and a stored window can
    /// disagree, and the audit history of this codebase is disagreements.
    var durationMinutes: Int {
        max(0, Int(windowEnd.timeIntervalSince(windowStart) / 60))
    }

    var commitBlocker: CommitBlocker? {
        if windowEnd <= windowStart { return .windowInverted }
        if !hasShieldableApps { return .noAppsSelected }
        return nil
    }
}

/// The fitness half of a draft: a figure and the unit it is counted in.
struct FitnessDraftGoal: Equatable {
    var type: FitnessGoalType
    var value: Int
}
