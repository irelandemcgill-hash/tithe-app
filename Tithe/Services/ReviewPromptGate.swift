import Foundation
import StoreKit
import UIKit

/// Native App Store review prompt, gated hard enough to stay inside brand
/// law (2026-07-06 growth review G3): ask only a member who is winning, only
/// after real use, never near a money moment, never twice per version.
///
/// The gate — every condition must hold:
/// - at least `minCompletedSessions` naturally-completed sessions
/// - no consequence fired in the last `consequenceQuietHours`
/// - never prompted on this app version
/// The OS applies its own rate limiting on top; this gate only decides
/// whether we ASK the OS, so the worst case is silence — never pressure.
enum ReviewPromptGate {

    static let minCompletedSessions = 3
    static let consequenceQuietHours: TimeInterval = 72 * 60 * 60
    private static let promptedVersionKey = "reviewPrompt.lastPromptedVersion"

    /// Pure decision seam (tested): should we request a review?
    static func shouldPrompt(
        completedSessions: Int,
        lastConsequenceAt: Date?,
        currentVersion: String,
        now: Date = Date(),
        defaults: UserDefaults = .standard
    ) -> Bool {
        guard completedSessions >= minCompletedSessions else { return false }
        if let fired = lastConsequenceAt,
           now.timeIntervalSince(fired) < consequenceQuietHours {
            return false
        }
        return defaults.string(forKey: promptedVersionKey) != currentVersion
    }

    /// Call from the session-completion surface. Reads its own inputs,
    /// requests the system prompt at most once per version.
    @MainActor
    static func maybeRequest() {
        let sessions = SessionStore().sessions
        let completed = sessions.filter { $0.outcome == .completed }.count
        let lastConsequence = ConsequenceStore().loadAll()
            .map(\.triggeredAt)
            .max()
        let version = Bundle.main.object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String ?? "0"

        guard shouldPrompt(
            completedSessions: completed,
            lastConsequenceAt: lastConsequence,
            currentVersion: version
        ) else { return }

        UserDefaults.standard.set(version, forKey: promptedVersionKey)
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }) else { return }
        AppStore.requestReview(in: scene)
    }
}
