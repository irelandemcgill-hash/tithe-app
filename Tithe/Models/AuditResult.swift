import Foundation

/// What the member told the algorithm audit. Persisted so the flow's closing
/// sentence — "Your audit is saved" — is true (founder ruling G2). Navigation
/// position is deliberately absent: where they were is not a result.
///
/// MEMBER DATA — deletion inventory, task #42 (Delete Account blast radius).
/// Nothing purges this key today — that wiring is a later task in the
/// audit-persistence plan. See `AppGroup.Keys.auditResult` for the full
/// status.
struct AuditResult: Codable, Equatable {
    var selectedPlatforms: Set<String>
    /// platform name -> per-statement rating; -1 means unset, the same
    /// sentinel `AuditFlowView` uses in memory.
    var ratings: [String: [Int]]
    var commitments: Set<String>
    var completedAt: Date

    static let empty = AuditResult(selectedPlatforms: [], ratings: [:],
                                   commitments: [], completedAt: .distantPast)

    /// True when there is something worth putting back on screen. An empty
    /// result is not a saved audit — restoring one would show a member their
    /// "saved" audit as a blank checklist.
    var isRestorable: Bool { !selectedPlatforms.isEmpty }
}
