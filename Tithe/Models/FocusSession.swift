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
    /// Optional user-provided intent ("What is this time for?"), captured at
    /// session setup (Bright Studios brief, task #84). Fresh per session —
    /// deliberately never defaults to a prior value, so typing one stays an
    /// intentional beat rather than a rote autofill (Hook Model: this is the
    /// Action-phase step, kept optional so it adds zero friction to users who
    /// skip it). Feeds the dashboard subline (SessionIntentInput.dashboardSubline)
    /// and Clarity/Goals session attribution (task #85).
    ///
    /// Backward-compatible: the default `= nil` means existing call sites and
    /// existing persisted session history (pre-dating this field) both decode
    /// fine — Optional stored properties always use `decodeIfPresent`.
    let sessionIntent: String? = nil
}

// MARK: - SessionOutcome

/// Describes how a focus session ended.
enum SessionOutcome: String, Codable {
    case completed    // timer reached zero — counts toward streak
    case earlyExit    // user tapped End Session before zero
    case interrupted  // system interruption (crash, call, restart)
}
