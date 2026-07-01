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

    // Founder decision (task #95): no streak counter in any form. The brief's
    // "[N] days of worthy attention" consecutive-day mechanic does not ship —
    // this engine has no method for it. See CopyBank.Redesign.Dashboard for
    // the removal note; the codebase already retired this exact mechanic once
    // before (SessionStore.streak's doc comment), for a documented reason.

    // MARK: - Formatting

    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        return formatter
    }()
}
