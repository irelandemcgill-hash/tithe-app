import Foundation

// MARK: - PatternsEngine

/// Computes the Clarity tab's behavioral pattern cards (Bright Studios brief,
/// task #86): time-of-day and day-of-week insights over the user's own
/// session history. Copy register per the brief: "observational, factual,
/// no coaching. The app notices. It does not advise."
///
/// Checked this against a closely-related, strongly-worded existing rule
/// before building it: `StartingSchedule.swift`'s header carries a locked
/// CMO ruling that schedule generation must use DECLARED signal (the user's
/// own stated answers), never MEASURED signal — "measurement-based
/// generation would be the algorithm calling the algorithm manipulative."
/// Patterns *is* measurement-based. The distinction that makes it different:
/// Starting Schedule's ruling is about the app using measured behavior to
/// GENERATE or ESCALATE a future commitment on the user's behalf. Patterns
/// generates nothing — it reflects past behavior back to the user with zero
/// downstream action, which is exactly the "notices, does not advise" line
/// the brief itself draws. That reasoning is inferred by this engineering
/// pass, not stated in either document — worth a founder confirm, not a
/// hard blocker, so it did not stop this from being built.
///
/// A pure function over provided session data — no store coupling, fully
/// testable.
///
/// Scope note: the brief specifies THREE pattern cards. Only two are built
/// here. Card 2 ("trigger apps" — which blocked app generates the most
/// shield attempts) needs new instrumentation: no shield-attempt-per-app
/// tracking exists anywhere in this codebase today (verified by search
/// before starting this task). It is not approximated here with a weaker
/// proxy (e.g. "apps most often blocked" measures something different from
/// "apps that triggered a shield tap" and would misrepresent what the
/// insight claims). See the new tracked task for the instrumentation work.
struct PatternsEngine {

    private let sessions: [FocusSession]

    init(sessions: [FocusSession]) {
        self.sessions = sessions
    }

    /// Empty state gate — brief: "Patterns surface after a week of sessions."
    /// Read as a calendar week of history (earliest session ≥7 days old),
    /// not merely "7 total sessions logged."
    func hasAWeekOfHistory(now: Date = Date()) -> Bool {
        guard let earliest = sessions.map(\.startedAt).min() else { return false }
        let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: now) ?? now
        return earliest <= sevenDaysAgo
    }

    // MARK: - Card 1: time of day

    /// The time-of-day bucket containing the most early-exit (redirect)
    /// sessions. nil when there are no early exits yet.
    var mostFrequentRedirectTiming: AttentionTiming? {
        mostCommonTiming(in: sessions.filter { $0.outcome == .earlyExit })
    }

    /// The time-of-day bucket containing the most completed sessions — the
    /// brief's "strongest hours" half of card 1. Interpreted as highest
    /// absolute completion count per bucket (not a lower redirect rate,
    /// which the brief doesn't specify precisely enough to compute
    /// unambiguously); documented here so a reviewer can correct the
    /// interpretation if a rate-based read was intended instead.
    var strongestTiming: AttentionTiming? {
        mostCommonTiming(in: sessions.filter { $0.outcome == .completed })
    }

    private func mostCommonTiming(in subset: [FocusSession]) -> AttentionTiming? {
        guard !subset.isEmpty else { return nil }
        let counts = Dictionary(grouping: subset) { session in
            Self.timing(forHour: Calendar.current.component(.hour, from: session.startedAt))
        }.mapValues(\.count)
        return counts.max { $0.value < $1.value }?.key
    }

    /// Hour-range boundaries authored for Patterns classification —
    /// distinct from `StartingScheduleBuilder`'s anchors (which place NEW
    /// schedule blocks; this classifies EXISTING timestamps). Reuses the
    /// same 4-case `AttentionTiming` vocabulary already used elsewhere in
    /// the app so "morning" means the same thing everywhere.
    private static func timing(forHour hour: Int) -> AttentionTiming {
        switch hour {
        case 5..<11:  return .morning
        case 11..<17: return .workday
        case 17..<21: return .evening
        default:      return .lateNight
        }
    }

    /// Full card 1 copy, or nil if there isn't yet a redirect + a completion
    /// to compare (the sentence needs both halves to make sense).
    var timingPatternCopy: String? {
        guard let moves = mostFrequentRedirectTiming, let strongest = strongestTiming else { return nil }
        return CopyBank.Redesign.Clarity.timingPattern(moves: moves, strongest: strongest)
    }

    // MARK: - Card 3: day of week

    /// The weekday with the most completed sessions, as a `Calendar`
    /// weekday component (1 = Sunday ... 7 = Saturday). nil when there are
    /// no completed sessions yet. Raw value returned rather than a display
    /// name — locale-aware formatting is the eventual screen's concern.
    var mostReliableWeekday: Int? {
        let completed = sessions.filter { $0.outcome == .completed }
        guard !completed.isEmpty else { return nil }
        let counts = Dictionary(grouping: completed) { session in
            Calendar.current.component(.weekday, from: session.startedAt)
        }.mapValues(\.count)
        return counts.max { $0.value < $1.value }?.key
    }

    /// Full card 3 copy using the locale's weekday name, or nil with no data yet.
    func weekdayPatternCopy(calendar: Calendar = .current) -> String? {
        guard let weekday = mostReliableWeekday else { return nil }
        let symbols = calendar.standaloneWeekdaySymbols
        let index = weekday - 1  // Calendar.weekday is 1-based; symbols are 0-based
        guard symbols.indices.contains(index) else { return nil }
        return CopyBank.Redesign.Clarity.weekdayPattern(weekdayName: symbols[index])
    }
}
