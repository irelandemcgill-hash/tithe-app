import Foundation

// MARK: - ShieldCopy
//
// Copy for the native OS shield overlay (`ShieldConfigExtension`, backed by
// `ManagedSettingsUI.ShieldConfiguration`) — the system-level block screen
// iOS renders when a member opens a shielded app or website OUTSIDE Tithe.
// Spec §4.9, Task 12 of the core-loop rebuild.
//
// This is a DIFFERENT surface from `CopyBank.Shield` (spec §4.4, Task 8),
// which is the in-app SwiftUI dial screen (`ActiveSessionView`) shown while
// Tithe itself is foregrounded during a session — that one has the comp's
// full fidelity (dial, path label, wordmark) because it's ordinary SwiftUI.
// This surface is constrained to whatever `ShieldConfiguration`'s fixed
// knobs expose (icon/title/subtitle/button labels/background) — see
// `ShieldConfigurationProvider`'s file-header APPROXIMATION note for the
// concrete deltas from the comp.
//
// Compiled into BOTH the Tithe app target AND the ShieldConfigExtension
// target (mirrors the 3-target shared-file pattern `AppGroup.swift` already
// establishes — see that file's own doc comment) because ManagedSettingsUI
// extensions cannot reasonably import `CopyBank.swift`: it's app-target-only
// today, 2200+ lines covering every surface in the app, and this extension
// carries a 5MB Jetsam-light budget (see `ShieldActionExtension`'s doc
// comment for that constraint on a sibling extension in the same family).
// TitheTests pins these strings via `@testable import Tithe` — the app
// target, where this file also compiles — so no extension-side test host is
// needed (`CoreLoopCopyTests`, spec §4.9 section).
enum ShieldCopy {

    // MARK: - Title (both variants)

    /// State label, not a command — "In session" mirrors
    /// `CopyBank.Shield.defaultSessionName`'s exact register so the two
    /// shield surfaces (native + in-app) read as one voice.
    static let title = "In session"

    // MARK: - Subtitle — standard (non-fitness) variant

    static let standardSubtitle = "Shielded until it is back on."

    // MARK: - Subtitle — fitness variant (progress is live data, never a
    // fixed string; this pins the wording AROUND it, same pattern as
    // `CopyBank.SetTerms.fitnessConsequenceLine(unit:)`)

    /// - Parameters:
    ///   - primaryProgress: e.g. "120 / 200 calories".
    ///   - secondaryProgress: the optional compound-goal metric, e.g.
    ///     "15 / 30 minutes" — nil when the session has only one goal.
    static func fitnessSubtitle(primaryProgress: String, secondaryProgress: String?) -> String {
        if let secondaryProgress {
            return "\(primaryProgress) and \(secondaryProgress). \(standardSubtitle)"
        }
        return "\(primaryProgress). \(standardSubtitle)"
    }

    /// Goal-type key (as written by `SessionService` into the App Group) →
    /// display unit. Fallback "steps" covers the default/unset case.
    static func unitLabel(for goalType: String?) -> String {
        switch goalType {
        case "activeCalories": return "calories"
        case "exerciseMinutes": return "minutes"
        case "specificWorkout": return "workouts"
        default: return "steps"
        }
    }

    // MARK: - Buttons

    /// Primary button — dismisses the overlay, shields remain active
    /// (`ShieldActionExtension.handle(action:.primaryButtonPressed:)`,
    /// unchanged by this task). Matches `CopyBank.Shield.stayFocused`'s exact
    /// casing so the two shield surfaces share one button voice.
    static let primaryButtonLabel = "Stay focused"

    // No secondaryButtonLabel constant: this restyle keeps
    // `secondaryButtonLabel: nil` (see ShieldConfigurationProvider's
    // APPROXIMATION note for why).
}
