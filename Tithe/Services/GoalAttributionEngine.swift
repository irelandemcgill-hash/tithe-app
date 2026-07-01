import Foundation

// MARK: - GoalAttributionEngine

/// Computes per-goal session attribution for the Clarity tab (Bright Studios
/// brief, task #85): "When the user's session 'why' maps to an audit goal,
/// that session is attributed to it. Clarity shows how many sessions and
/// hours the user has dedicated to each goal."
///
/// Hook Model framing: this is the product's Investment payoff — seeing
/// accumulated sessions/hours attached to something the user named for
/// themselves is what makes naming a "why" worth doing again next session
/// (loads the next trigger). It only works if attribution is legible; a
/// mechanism the user can't predict would undermine that.
///
/// Design note — the brief doesn't specify HOW a session's "why" text
/// "maps to" a goal. This engine implements the simplest legible rule: an
/// exact match (trimmed, case-insensitive) between the session's sanitized
/// intent and the goal's name — e.g. a goal named "Learn Spanish" is matched
/// by a session whose "why" is "learn spanish " or "LEARN SPANISH". This
/// favors ux-heuristics' "recognition rather than recall": if the eventual
/// screen has the user pick their goal from a list at session setup (writing
/// that exact name into `sessionIntent`), attribution is deterministic and
/// the user always understands why a session counted. A fuzzy/NLP matcher
/// was deliberately rejected — silent mismatches would be worse than no
/// attribution at all. Revisit if Daniel's screen instead expects free-text
/// matching against multiple goals.
///
/// A pure function over provided data — no store coupling, fully testable.
struct GoalAttributionEngine {

    private let sessions: [FocusSession]
    private let goals: [Goal]

    init(sessions: [FocusSession], goals: [Goal]) {
        self.sessions = sessions
        self.goals = goals
    }

    /// Empty state gate — brief: "Goals surface after your first session."
    var hasCompletedFirstSession: Bool {
        !sessions.isEmpty
    }

    /// Sessions whose sanitized "why" exactly matches (trimmed, case-folded)
    /// the goal's name.
    func attributedSessions(for goal: Goal) -> [FocusSession] {
        let targetName = Self.normalize(goal.name)
        guard !targetName.isEmpty else { return [] }
        return sessions.filter { session in
            guard let intent = session.sessionIntent else { return false }
            return Self.normalize(SessionIntentInput.sanitize(intent)) == targetName
        }
    }

    func sessionCount(for goal: Goal) -> Int {
        attributedSessions(for: goal).count
    }

    /// Total focus hours across sessions attributed to this goal.
    func totalHours(for goal: Goal) -> Double {
        let totalMinutes = attributedSessions(for: goal).reduce(0) { $0 + $1.durationSeconds } / 60
        return Double(totalMinutes) / 60.0
    }

    private static func normalize(_ raw: String) -> String {
        raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}
