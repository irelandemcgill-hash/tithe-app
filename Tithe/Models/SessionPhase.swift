import Foundation

// MARK: - SessionPhase

/// Represents the current phase of a focus session.
/// The state machine transitions: idle -> setup -> active -> completed (or earlyExit).
enum SessionPhase: Equatable {
    /// No active session. Default state.
    case idle

    /// User is configuring session parameters (duration, apps). Not yet started.
    case setup

    /// Session is running. scheduledEnd is the wall-clock time when the timer expires.
    case active(scheduledEnd: Date)

    /// Timer reached zero — session completed successfully. Counts toward streak.
    case completing

    /// User tapped End Session before timer reached zero.
    case earlyExit

    /// Session ended naturally (timer reached zero). Terminal state — user must dismiss to return to idle.
    case completed

    // MARK: - Computed Properties

    /// Returns true only when the session is actively running.
    var isActive: Bool {
        if case .active = self { return true }
        return false
    }

    /// Returns true for terminal states where the session has definitively ended.
    var isTerminal: Bool {
        switch self {
        case .earlyExit, .completed:
            return true
        default:
            return false
        }
    }
}
