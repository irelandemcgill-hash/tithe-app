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

    /// Returns true only when the session is actively running OR fitness consequence is active (shields still up).
    var isActive: Bool {
        switch self {
        case .active: return true
        case .fitnessConsequenceActive: return true
        default: return false
        }
    }

    /// Returns true for terminal states where the session has definitively ended.
    var isTerminal: Bool {
        switch self {
        case .earlyExit, .completed, .fitnessConsequenceCompleted, .fitnessConsequenceExpired:
            return true
        default:
            return false
        }
    }
}
