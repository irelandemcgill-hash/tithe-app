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
/// Scope note: the brief specifies THREE pattern cards. Cards 1 and 3 are
/// session-derived and built below. Card 2 ("trigger apps") is now backed by
/// real instrumentation (#96, 2026-07): ShieldConfigurationProvider records
/// one increment per shield render per application token, and
/// `ShieldAttemptLedger` below joins counts to display names for the
/// ranking. Staged like the rest of Clarity — no live screen consumes it
/// until Daniel's Clarity lands.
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

    // MARK: - Predictive friction v1 (STAGED — intelligence layer)

    /// Break-risk bands for a given moment, from the member's OWN history,
    /// entirely on-device (vision §6: the coach works for you or it doesn't
    /// exist). Pre-session framing consumes this via `preSessionLine(for:)`
    /// (copy gate founder-granted 2026-07-06); Clarity's "gentle, earned
    /// intervention" remains designer-gated. The engine only ever DESCRIBES
    /// risk; it never blocks, never escalates a stake, never acts on the
    /// member's behalf (the StartingSchedule CMO ruling's line: measured
    /// signal may inform reflection, never generate commitment).
    enum BreakRisk: String {
        case low, moderate, elevated
    }

    /// The engine stays silent below this much total history…
    static let riskMinimumSessions = 10
    /// …and below this much history in the specific context being scored.
    static let riskMinimumContextSessions = 3

    /// The one line pre-session framing is allowed to speak, and only at the
    /// strongest signal: .elevated. Moderate and low stay silent — v1 of the
    /// intelligence layer speaks rarely or not at all. Pure and testable.
    static func preSessionLine(for risk: BreakRisk?) -> String? {
        risk == .elevated ? CopyBank.PredictiveFriction.elevatedRiskLine : nil
    }

    /// P(early exit | same weekday + same time-of-day bucket), Laplace-
    /// smoothed so small samples can't scream. nil = not enough history to
    /// say anything, which is itself the honest answer.
    func breakRisk(for date: Date, calendar: Calendar = .current) -> BreakRisk? {
        guard sessions.count >= Self.riskMinimumSessions else { return nil }
        let weekday = calendar.component(.weekday, from: date)
        let bucket = Self.timing(forHour: calendar.component(.hour, from: date))
        let context = sessions.filter {
            calendar.component(.weekday, from: $0.startedAt) == weekday &&
            Self.timing(forHour: calendar.component(.hour, from: $0.startedAt)) == bucket
        }
        guard context.count >= Self.riskMinimumContextSessions else { return nil }
        return Self.band(exits: context.filter { $0.outcome == .earlyExit }.count,
                         total: context.count)
    }

    /// The single (weekday, time-of-day) context with the highest smoothed
    /// break probability — the "you break most on Sunday nights" datum,
    /// returned as raw components (display formatting is the screen's job).
    func riskiestContext(calendar: Calendar = .current) -> (weekday: Int, timing: AttentionTiming, risk: BreakRisk)? {
        guard sessions.count >= Self.riskMinimumSessions else { return nil }
        struct Context: Hashable { let weekday: Int; let timing: AttentionTiming }
        let grouped = Dictionary(grouping: sessions) { session in
            Context(
                weekday: calendar.component(.weekday, from: session.startedAt),
                timing: Self.timing(forHour: calendar.component(.hour, from: session.startedAt))
            )
        }
        let scored = grouped
            .filter { $0.value.count >= Self.riskMinimumContextSessions }
            .map { context, subset -> (Context, Double) in
                let exits = subset.filter { $0.outcome == .earlyExit }.count
                return (context, Self.smoothedProbability(exits: exits, total: subset.count))
            }
        guard let top = scored.max(by: { lhs, rhs in
            lhs.1 != rhs.1 ? lhs.1 < rhs.1 : lhs.0.weekday > rhs.0.weekday
        }) else { return nil }
        let risk = Self.band(probability: top.1)
        return (top.0.weekday, top.0.timing, risk)
    }

    private static func smoothedProbability(exits: Int, total: Int) -> Double {
        (Double(exits) + 1) / (Double(total) + 2)
    }

    private static func band(exits: Int, total: Int) -> BreakRisk {
        band(probability: smoothedProbability(exits: exits, total: total))
    }

    private static func band(probability: Double) -> BreakRisk {
        switch probability {
        case ..<0.25: return .low
        case ..<0.5:  return .moderate
        default:      return .elevated
        }
    }

    // MARK: - Card 2: trigger apps (#96)

    /// The attempt count below which the card stays silent. One or two
    /// shield encounters is an anecdote; the card speaks only when the
    /// pattern has actually repeated.
    static let triggerAppMinimumAttempts = 3

    /// Full card 2 copy, or nil until one app has a meaningful lead.
    /// Same observational register as cards 1 and 3 — the app notices,
    /// it does not advise, and it never shows the raw count.
    func triggerAppsCopy(ledger: ShieldAttemptLedger) -> String? {
        guard let top = ledger.rankedTriggers.first,
              top.count >= Self.triggerAppMinimumAttempts else { return nil }
        return CopyBank.Redesign.Clarity.triggerAppsPattern(appName: top.name)
    }
}

// MARK: - ShieldAttemptLedger (#96)

/// Joins the shield extension's per-app attempt instrumentation
/// (`ShieldConfigurationProvider.recordAttempt`) into the display-ready
/// ranking Clarity's card 2 consumes. Counts are an upper bound (iOS may
/// re-request a shield configuration per presentation) whose noise is
/// roughly uniform across apps — the ranking is honest even where the
/// absolute count is not, which is why the copy never states a number.
///
/// Pure over its inputs, like the other engines — fully testable.
struct ShieldAttemptLedger {

    /// Apps by attempt count, descending; ties broken alphabetically so the
    /// ordering is deterministic. Tokens with no display name are excluded
    /// (nothing dignified can be rendered from a base64 blob), and entries
    /// that resolve to the same display name are merged (re-selecting an app
    /// in the picker can mint a fresh token for the same app).
    let rankedTriggers: [(name: String, count: Int)]

    init(counts: [String: Int], names: [String: String]) {
        var byName: [String: Int] = [:]
        for (key, count) in counts {
            guard let name = names[key], !name.isEmpty else { continue }
            byName[name, default: 0] += count
        }
        rankedTriggers = byName
            .map { (name: $0.key, count: $0.value) }
            .sorted { lhs, rhs in
                lhs.count != rhs.count ? lhs.count > rhs.count : lhs.name < rhs.name
            }
    }

    init(defaults: UserDefaults = AppGroup.defaults) {
        self.init(
            counts: defaults.dictionary(forKey: AppGroup.Keys.shieldAttemptCounts) as? [String: Int] ?? [:],
            names: defaults.dictionary(forKey: AppGroup.Keys.shieldAttemptNames) as? [String: String] ?? [:]
        )
    }
}
