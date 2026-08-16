import Foundation

// MARK: - ScheduledOccurrence

/// What happened to one committed window on one date. A RECORD, never a
/// consequence: nothing here charges, carries, notifies or nudges.
///
/// MEMBER DATA — deletion inventory, task #42. Purged on account deletion by
/// `OnboardingState.reset()` (the live path, called from `SettingsView` right
/// after `authService.deleteAccount()`); `OnboardingStore.clear()` carries the
/// same purge for its own test suite, though it has no production caller.
struct ScheduledOccurrence: Codable, Equatable {
    var scheduleID: UUID
    /// Start-of-day for the date this occurrence belongs to.
    var date: Date
    var plannedStart: Date
    var plannedEnd: Date
    var outcome: Outcome
    var evaluatedAt: Date?

    /// A settled occurrence is never recomputed (Task 4 enforces it).
    var isSettled: Bool { outcome != .pending && evaluatedAt != nil }

    /// Deliberately not named for failure (§3 avoid-list). `notStarted`
    /// describes what happened; "missed" would name a shortfall, which §2.2
    /// forbids — its own worked example is "7,000 of 10,000 steps
    /// delivered", never "you only completed 7,000".
    ///
    /// Nested rather than a bare top-level `Outcome` — this app is large
    /// enough, and this lane will add enough more Clarity types, that a
    /// generic top-level name is a collision waiting to happen.
    enum Outcome: String, Codable {
        case pending
        case kept
        case endedEarly
        case notStarted
    }
}

// MARK: - OccurrenceEvaluator

enum OccurrenceEvaluator {

    /// The window's outcome, or `.pending` when it has not yet passed.
    ///
    /// Deliberately THRESHOLD-FREE — no "counts as kept if ≥70% overlap". Any
    /// threshold is a number we would invent, inside the one feature whose
    /// entire purpose is telling a member the truth about themselves (§2.3).
    ///
    /// `source` is deliberately NOT consulted: an ad-hoc session covering a
    /// committed window counts. The member committed to protecting that time,
    /// not to pressing a particular button.
    static func outcome(plannedStart: Date, plannedEnd: Date,
                        sessions: [FocusSession], now: Date) -> ScheduledOccurrence.Outcome {
        guard now >= plannedEnd else { return .pending }

        // Strict inequalities: a session ending exactly as the window opens
        // protected none of it.
        let overlapping = sessions.filter {
            $0.startedAt < plannedEnd && $0.endedAt > plannedStart
        }
        if overlapping.isEmpty { return .notStarted }

        // `.interrupted` is a SYSTEM interruption — a crash, a call, a restart.
        // Folding it into `.endedEarly` would record the member as having quit
        // because the app fell over. They showed up; the system failed.
        if overlapping.contains(where: { $0.outcome == .completed || $0.outcome == .interrupted }) {
            return .kept
        }
        return .endedEarly
    }
}
