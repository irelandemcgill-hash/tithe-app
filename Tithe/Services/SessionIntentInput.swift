import Foundation

// MARK: - SessionIntentInput

/// Validation + display resolution for the "why" input (Bright Studios brief,
/// task #84): the optional "What is this time for?" field captured at session
/// setup. A pure, stateless helper — no screen wired to it yet (staged ahead
/// of the dashboard rebuild, task #89).
///
/// UX-heuristics error prevention: the 30-char cap is enforced proactively
/// here (clamp on the way in) rather than validated reactively on submit —
/// there is no "too long" error state to design for because it can't happen.
enum SessionIntentInput {

    /// The brief's stated max ("~30 characters"). A named constant so the
    /// limit lives in exactly one place — the eventual text field's
    /// character counter and this sanitizer both read from here.
    static let maxLength = 30

    /// Trims whitespace and clamps to `maxLength`. Applied on the way into
    /// storage so a `FocusSession.sessionIntent` is never longer than the
    /// brief allows, regardless of what the (future) text field permits.
    static func sanitize(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count > maxLength else { return trimmed }
        return String(trimmed.prefix(maxLength))
    }

    /// Resolves the dashboard subline for a session: the user's sanitized
    /// intent when they provided one, otherwise the path default. Never
    /// returns an empty string — whitespace-only input (e.g. " ") sanitizes
    /// to empty and correctly falls through to the default, so the dashboard
    /// can never render a blank subline. Brief: "If skipped: Path default
    /// subline appears. No empty state shown."
    static func dashboardSubline(intent: String?, method: TitheMethod) -> String {
        guard let intent, !sanitize(intent).isEmpty else {
            return CopyBank.Redesign.Dashboard.activeDefault(for: method)
        }
        return sanitize(intent)
    }
}
