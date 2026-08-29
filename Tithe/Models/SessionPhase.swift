import Foundation

// MARK: - SessionPhase

/// Represents the current phase of a focus session.
/// The state machine transitions: idle -> setup -> active -> completed (or earlyExit).
/// Note: a `completing` transient state was removed — the app transitions directly
/// from active to completed when the timer reaches zero.
enum SessionPhase: Equatable {
    /// No active session. Default state.
    case idle

    /// User is configuring session parameters (duration, apps). Not yet started.
    case setup

    /// Session is running. scheduledEnd is the wall-clock time when the timer expires.
    case active(scheduledEnd: Date)

    /// Member tapped "Unlock options" on the shield screen — reviewing commitUnlock
    /// (the exit chain's new leading gate) before deciding whether to keep going or
    /// end now. NOT terminal; shields stay up the whole time (core-loop-rebuild §3:
    /// `isActive == true`) — nothing about the session's protection changes just
    /// because the member is looking at the door. Resolves to `.active` ("Keep
    /// reclaiming") or `.earlyExitPending` ("End now"). A kill here resumes
    /// `.active` on relaunch, same as the other pre-money gates (§3).
    case earlyExitUnlock

    /// ShieldActionExtension wrote earlyExitRequested flag — waiting for Gate 2 confirmation.
    /// Not terminal: user can choose "Stay Focused" (re-applies shields) or "Pay My Tithe" (confirms exit).
    case earlyExitPending

    /// User slid to confirm in Gate 2 (13 Exit warning) — now reviewing the exact
    /// money consequence on the 14 Exit confirm screen. NOT terminal and NOT active:
    /// shields stay up and nothing moves until the explicit "Confirm and step away"
    /// (-> .earlyExit) or "Go back" (-> reapplyShields, resume). Non-fitness only.
    case earlyExitConfirm

    /// User confirmed the tithe on 14 — the consequence has fired. Terminal; the
    /// 16 Receipt is shown.
    case earlyExit

    /// Fitness user confirmed early exit — now choosing between charity donation or two-day carry-forward.
    case fitnessExitDecision

    /// Session ended naturally (timer reached zero). Terminal state — user must dismiss to return to idle.
    case completed

    /// Fitness consequence active — shields still blocking while user works toward their fitness goal.
    /// The session clock is in the past but shields remain until goal met or DeviceActivity intervalDidEnd.
    case fitnessConsequenceActive(scheduledEnd: Date)

    /// Fitness goal met — shields cleared, consequence recorded as .completed.
    case fitnessConsequenceCompleted

    /// Session timer expired during fitness consequence — shields cleared by intervalDidEnd.
    case fitnessConsequenceExpired

    // MARK: - Computed Properties

    /// True whenever shields are up: a running focus session OR an active fitness
    /// consequence. This is the right question for shield-facing and presentation
    /// callers ("are the member's apps blocked right now?").
    ///
    /// It is the WRONG question for anything that reasons about the session clock —
    /// use `isRunningFocusSession` there. See that property for what conflating the
    /// two cost.
    ///
    /// Exhaustive (core-loop-rebuild §5): no `default:`, so a future case fails to
    /// compile here instead of silently falling through to `false`. `.earlyExitUnlock`
    /// is explicitly `true` — the controller ruling that shields stay up while the
    /// member reviews commitUnlock (§3). `.earlyExitPending`/`.earlyExitConfirm` keep
    /// their existing `false` classification; this insertion does not relitigate them.
    var isActive: Bool {
        switch self {
        case .active, .fitnessConsequenceActive, .earlyExitUnlock:
            return true
        case .idle, .setup, .earlyExitPending, .earlyExitConfirm, .earlyExit,
             .fitnessExitDecision, .completed, .fitnessConsequenceCompleted,
             .fitnessConsequenceExpired:
            return false
        }
    }

    /// True only for a focus session that is genuinely still running against its
    /// own clock — deliberately excluding `.fitnessConsequenceActive`, whose
    /// scheduled end is in the past and whose lifecycle belongs to
    /// FitnessConsequenceService, not to the session timer.
    ///
    /// Added build 27 (audit P0-3). `reconcile()` used `isActive`, so every app
    /// foreground during an earn-back window overwrote the consequence phase with
    /// `.active`, orphaned the goal-met handoff, and recorded a broken session as
    /// completed. Any new caller that asks "should I resume/complete the timer?"
    /// wants this property, not `isActive`.
    ///
    /// Exhaustive (core-loop-rebuild §5): `.earlyExitUnlock` is `false` here —
    /// shields are up (see `isActive`) but the session clock has not resumed
    /// counting against `.active`'s own scheduledEnd until `keepReclaiming()` runs.
    var isRunningFocusSession: Bool {
        switch self {
        case .active:
            return true
        case .idle, .setup, .earlyExitUnlock, .earlyExitPending, .earlyExitConfirm,
             .earlyExit, .fitnessExitDecision, .completed, .fitnessConsequenceActive,
             .fitnessConsequenceCompleted, .fitnessConsequenceExpired:
            return false
        }
    }

    /// Returns true for terminal states where the session has definitively ended.
    ///
    /// Exhaustive (core-loop-rebuild §5): no `default:`. `.earlyExitUnlock` is
    /// `false` — nothing about the session has ended just because the member is
    /// reviewing the unlock screen.
    var isTerminal: Bool {
        switch self {
        case .earlyExit, .completed, .fitnessConsequenceCompleted, .fitnessConsequenceExpired:
            return true
        case .idle, .setup, .active, .earlyExitUnlock, .earlyExitPending,
             .earlyExitConfirm, .fitnessExitDecision, .fitnessConsequenceActive:
            return false
        }
    }
}
