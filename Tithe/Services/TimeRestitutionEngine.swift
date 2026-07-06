import Foundation

// MARK: - TimeRestitutionEngine (C3 — STAGED, proof the consequence layer is a platform)

/// Time-restitution: the vision's first NON-money consequence currency
/// (§3, "the hour you'd have scrolled gets scheduled back as a walk or a
/// call"). A broken session leaves the unserved minutes OWED — not as
/// money, as time: the engine computes what is owed and proposes the
/// window where it gets scheduled back.
///
/// Platform proof, deliberately narrow: pure functions + tests, no
/// persistence, no scheduling integration, no ACH, no stakes. If the
/// founder adopts the currency, a store (SessionStore-pattern) and a
/// Designed-Days seam come later. The consequence rule of the vision
/// applies verbatim: user-set, transparent, dignified — restitution is the
/// hour returned, never a punishment lap.
enum TimeRestitutionEngine {

    /// The floor below which restitution isn't proposed — a two-minute
    /// shortfall is noise, not a debt.
    static let minimumOwedMinutes = 5

    struct RestitutionProposal: Equatable {
        /// Minutes of the commitment that went unserved.
        let owedMinutes: Int
        /// When the session broke (anchors the proposed window's hour).
        let brokenAt: Date
        /// What the hour was for, in the member's own words — carried so
        /// the restitution window can be offered under the same intention.
        let intent: String?
    }

    /// A proposal for a broken session, or nil when nothing is owed:
    /// completed sessions owe nothing, and shortfalls under the floor are
    /// forgiven by design.
    static func proposal(for session: FocusSession) -> RestitutionProposal? {
        guard session.outcome == .earlyExit else { return nil }
        let owedSeconds = max(0, session.targetDurationSeconds - session.durationSeconds)
        let owedMinutes = Int((Double(owedSeconds) / 60.0).rounded(.up))
        guard owedMinutes >= minimumOwedMinutes else { return nil }
        return RestitutionProposal(
            owedMinutes: owedMinutes,
            brokenAt: session.endedAt,
            intent: session.sessionIntent
        )
    }

    /// The proposed restitution window: the next day, at the same hour the
    /// commitment broke, for exactly the owed minutes. Same-hour is the
    /// deliberate default — the restitution meets the member in the same
    /// shape of day the break happened in. The eventual surface lets her
    /// move it; the engine only proposes.
    static func window(
        for proposal: RestitutionProposal,
        calendar: Calendar = .current
    ) -> DateInterval {
        let brokenHour = calendar.component(.hour, from: proposal.brokenAt)
        let nextDay = calendar.date(byAdding: .day, value: 1, to: proposal.brokenAt) ?? proposal.brokenAt
        let start = calendar.date(
            bySettingHour: brokenHour, minute: 0, second: 0, of: nextDay
        ) ?? nextDay
        return DateInterval(start: start, duration: TimeInterval(proposal.owedMinutes * 60))
    }
}
