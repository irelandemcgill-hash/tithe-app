import Foundation

// MARK: - Goal

/// A user's stated goal, shown in the Clarity tab (Bright Studios brief,
/// task #85). Sourced either from the Algorithm Audit's commitment output
/// ("User's stated goals from the audit") or added directly in Clarity
/// ("Add something you are building towards" — new goals can be added).
///
/// A plain Codable model (App Group-backed via `GoalStore`), not a SwiftData
/// `@Model`, so it stays independently testable without a `ModelContainer` —
/// matches the SessionStore/ConsequenceStore/PresetStore pattern already
/// established in this codebase.
struct Goal: Codable, Identifiable, Equatable {
    let id: UUID
    let name: String
    let createdAt: Date
    /// True when this goal originated from an Algorithm Audit commitment;
    /// false for goals the user typed directly into Clarity.
    let sourcedFromAudit: Bool

    init(id: UUID = UUID(), name: String, createdAt: Date = Date(), sourcedFromAudit: Bool = false) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
        self.sourcedFromAudit = sourcedFromAudit
    }

    /// Bridges a SwiftData `AuditCommitment` into a Clarity `Goal` when an
    /// audit completes. `actionDescription` is the commitment's user-facing
    /// text — the closest existing field to a "goal name."
    static func from(_ commitment: SchemaV4.AuditCommitment) -> Goal {
        Goal(name: commitment.actionDescription, createdAt: commitment.createdAt, sourcedFromAudit: true)
    }
}
