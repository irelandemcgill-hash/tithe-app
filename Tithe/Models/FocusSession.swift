import Foundation

// MARK: - FocusSession

/// Records a single completed or interrupted focus session.
struct FocusSession: Codable, Identifiable {
    let id: UUID
    let startedAt: Date
    let endedAt: Date
    let durationSeconds: Int        // actual elapsed — not the target
    let targetDurationSeconds: Int  // what the user originally set
    let selectedAppNames: [String]
    let outcome: SessionOutcome
}

// MARK: - SessionOutcome

/// Describes how a focus session ended.
enum SessionOutcome: String, Codable {
    case completed    // timer reached zero — counts toward streak
    case earlyExit    // user tapped End Session before zero
    case interrupted  // system interruption (crash, call, restart)
}
