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
    /// Backward-compatible: existing persisted session history (pre-dating
    /// this field) decodes fine — Optional stored properties always use
    /// `decodeIfPresent`.
    let sessionIntent: String?

    /// SessionSource.rawValue — how this session was initiated (adHoc /
    /// preset / scheduled / calendar). Decision Log §4B requires the source
    /// on every session record so calendar-triggered sessions are queryable.
    /// Optional String (not the enum) for the same backward-compatibility
    /// reason as `sessionIntent`: pre-existing persisted history decodes
    /// with nil, which readers treat as .adHoc.
    let source: String?

    /// Fitness metric value at the start of a redirect-earned unlock window,
    /// and at the moment the unlock was earned. Together they give the
    /// per-redirect fitness delta the Attention Ledger reports. Nil for
    /// non-fitness sessions and for records that pre-date this field.
    let fitnessAtRedirectStart: Double?
    let fitnessAtUnlock: Double?

    /// Explicit memberwise init. A property with an inline default value is
    /// excluded from Swift's *synthesized* memberwise init entirely (it's
    /// treated as fixed, not configurable) — an implicit init here would
    /// silently make `sessionIntent` uneditable by every caller. Writing it
    /// out keeps existing call sites source-compatible (the default still
    /// applies) while actually letting new call sites set a real value.
    init(
        id: UUID,
        startedAt: Date,
        endedAt: Date,
        durationSeconds: Int,
        targetDurationSeconds: Int,
        selectedAppNames: [String],
        outcome: SessionOutcome,
        sessionIntent: String? = nil,
        source: String? = nil,
        fitnessAtRedirectStart: Double? = nil,
        fitnessAtUnlock: Double? = nil
    ) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.durationSeconds = durationSeconds
        self.targetDurationSeconds = targetDurationSeconds
        self.selectedAppNames = selectedAppNames
        self.outcome = outcome
        self.sessionIntent = sessionIntent
        self.source = source
        self.fitnessAtRedirectStart = fitnessAtRedirectStart
        self.fitnessAtUnlock = fitnessAtUnlock
    }
}

// MARK: - SessionOutcome

/// Describes how a focus session ended.
enum SessionOutcome: String, Codable {
    case completed    // timer reached zero — counts toward streak
    case earlyExit    // user tapped End Session before zero
    case interrupted  // system interruption (crash, call, restart)
}

extension SessionOutcome {
    /// Time spent focused: `.completed` and `.earlyExit` (time spent is real either way);
    /// `.interrupted` is a system artifact, and U2's "End now" (M6), not attention directed.
    /// The one rule `LedgerNarrative`, Clarity and the ledger widget count by (U2F, I1,
    /// 2026-10-01; before this each site spelled it out, and two did not filter at all).
    var countsAsFocusTime: Bool {
        switch self {
        case .completed, .earlyExit: return true
        case .interrupted: return false
        }
    }
}
