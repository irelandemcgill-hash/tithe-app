import Foundation

// MARK: - DashboardAccumulationEngine

/// Computes the accumulation + projection stats for the redesigned dashboard's
/// idle state (Bright Studios brief, task #83). A pure function over session
/// and consequence data — takes no store dependency, so it never touches
/// `AppGroup.defaults` and is fully testable with synthetic data. The caller
/// supplies `SessionStore.sessions` / `ConsequenceStore.loadAll()` once those
/// are read.
///
/// Not yet wired into any screen — staged ahead of the 5-tab dashboard rebuild
/// (task #89). See .planning/COMPREHENSIVE-ROADMAP-CHECKLIST.md § 4.
struct DashboardAccumulationEngine {

    private let sessions: [FocusSession]
    private let consequences: [ConsequenceRecord]

    init(sessions: [FocusSession], consequences: [ConsequenceRecord]) {
        self.sessions = sessions
        self.consequences = consequences
    }

    // MARK: - Cumulative hours — the dashboard hero stat

    /// Total focus hours across every recorded session (completed or not —
    /// the brief's hero stat is "hours reclaimed" from time actually spent
    /// focused, not a completion-rate metric).
    var cumulativeHours: Double {
        let totalMinutes = sessions.reduce(0) { $0 + $1.durationSeconds } / 60
        return Double(totalMinutes) / 60.0
    }

    // MARK: - Path-aware secondary stat

    /// Cumulative value behind the secondary stat line (brief: "Plus [amount]
    /// moved to savings" / "given" / "earned"). Only `.completed` consequences
    /// count — money that actually moved, or a fitness goal actually met.
    /// `.owed`, `.pending`, and `.expired` are excluded; those aren't earned yet.
    func secondaryStatValue(for method: TitheMethod) -> Double {
        consequences
            .filter { $0.method == method && $0.outcome == .completed }
            .reduce(0) { $0 + $1.amountOrGoal }
    }

    /// The brief's copy template applied to the computed value. Money paths
    /// (`.future`/`.cause`) get currency formatting; `.wellbeing` returns a
    /// plain integer — the steps/minutes unit label is a display-layer concern.
    func secondaryStatLine(for method: TitheMethod) -> String {
        let value = secondaryStatValue(for: method)
        let formatted: String
        switch method {
        case .future, .cause:
            formatted = Self.currencyFormatter.string(from: NSNumber(value: value)) ?? "$0"
        case .wellbeing:
            formatted = "\(Int(value))"
        }
        return CopyBank.Redesign.Dashboard.idleSecondary(for: method, value: formatted)
    }

    // MARK: - Projection copy

    /// Threshold-matched projection copy for the current cumulative hours —
    /// the brief's "primary retention mechanic." String selection lives in
    /// CopyBank so the copy and its threshold table stay in one place.
    var projectionCopy: String {
        CopyBank.Redesign.Dashboard.Projection.copy(forHours: cumulativeHours)
    }

    // MARK: - Worthy-attention line — INTENTIONALLY NOT a consecutive-day streak
    //
    // The brief specifies "Streak: [N] days of worthy attention" — a
    // consecutive-day mechanic. The current codebase deliberately retired
    // consecutive-day streak counting (see SessionStore.streak's doc comment
    // and DashboardView's "Density row removed" note): Tithe's own Algorithm
    // Audit critiques exactly this pattern on other platforms, so running it
    // here was judged philosophically incoherent. This is a genuine conflict
    // between the brief and a considered, documented brand decision — flagged
    // for the founder (task #78 territory), not silently resolved here.
    //
    // This method takes the day-count as a parameter rather than computing it,
    // so callers pass `SessionStore.sessionsLast30Days` (the existing
    // non-gameable rolling-window metric) — never a raw consecutive-day count
    // — until the founder decides otherwise.
    func worthyAttentionLine(rollingWindowDays: Int) -> String {
        CopyBank.Redesign.Dashboard.streak(rollingWindowDays)
    }

    // MARK: - Formatting

    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        return formatter
    }()
}
