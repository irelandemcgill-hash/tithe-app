import Foundation
import WatchConnectivity

// MARK: - WatchSessionBridge (phone side)

/// Mirrors session state to the TitheWatch app and receives its start
/// requests. The phone is the single session authority: shields, timers,
/// App Group writes, and every consequence stay here — the watch renders
/// and requests, nothing more. Delivery is best-effort by design
/// (`updateApplicationContext` is last-writer-wins and survives the watch
/// being asleep); the app never depends on the watch.
///
/// Context contract (read by TitheWatch/TitheWatchApp.swift):
///   isInSession · startedAt · scheduledEnd · consequenceLine ·
///   canStartRemotely · beginBlockedReason (absent when Begin can start)
@MainActor
final class WatchSessionBridge: NSObject {

    static let shared = WatchSessionBridge()

    /// Wired by TitheApp at init. Requires a persisted `FamilyActivitySelection`
    /// with something to shield; refuses (no-op) otherwise. The saved-app-NAMES
    /// fallback this comment used to describe was cut in build 27 (audit P0-1) —
    /// names cannot raise shields, so that path is gone, not merely deprioritized.
    var onStartRequest: ((Int) -> Void)?

    private override init() {
        super.init()
    }

    func activate() {
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    /// Driven from `SessionService.syncPlatformSurfaces` — the same single
    /// seam the Live Activity uses.
    static func sync(isActive: Bool, startedAt: Date?, scheduledEnd: Date?, consequenceLine: String) {
        guard WCSession.isSupported(),
              WCSession.default.activationState == .activated else { return }

        var context: [String: Any] = [
            "isInSession": isActive,
            "consequenceLine": consequenceLine,
            "canStartRemotely": canStartRemotely,
        ]
        // P-185 (addendum 65). Never an optional in the literal: the context takes property-list
        // values only, a boxed nil makes the push throw, and the `try?` below would drop it whole.
        if let reason = currentBeginBlockedReason { context["beginBlockedReason"] = reason }
        if let startedAt { context["startedAt"] = startedAt.timeIntervalSince1970 }
        if let scheduledEnd { context["scheduledEnd"] = scheduledEnd.timeIntervalSince1970 }

        // Best-effort: a failed push is invisible to the session itself and
        // the next transition re-pushes a full snapshot (last-writer-wins).
        try? WCSession.default.updateApplicationContext(context)
    }

    /// True when the watch's Begin can actually raise shields.
    ///
    /// Reads `BlockedApps.persistedSelection` — the same accessor `onStartRequest`
    /// reads — so this predicate and the handler can no longer derive independent
    /// answers to "is there something to shield?" Checking presence alone (or,
    /// later, decodability alone) reproduced audit P0-1 in miniature each time:
    /// something short of "can actually shield an app" lit up Begin while the
    /// handler refused, so the member tapped a live control and nothing happened.
    ///
    /// This models only the persisted-selection half of what the handler checks.
    /// `onStartRequest` also refuses when `loadOutcome == .ephemeral` (the store
    /// is unavailable) — a launch-scoped local, not App Group state, so this
    /// predicate has no way to see it and deliberately does not try to. Begin can
    /// still light up in that state; the handler alone is the backstop.
    ///
    /// Also false when the stored path is coming soon (register section T addendum 55): the
    /// handler refuses that start, so Begin is not lit for it.
    static var canStartRemotely: Bool {
        BlockedApps.persistedSelection != nil && LaunchAvailability.storedMethodMayStartAnHour()
    }

    /// P-185 (FINAL, addendum 65): why Begin is dimmed, for the watch's line. Apps not set up wins:
    /// setup comes first either way. nil when Begin can start.
    nonisolated static func beginBlockedReason(hasSelection: Bool, mayStart: Bool) -> String? {
        if !hasSelection { return "appsNotSetUp" }
        if !mayStart { return "pathComingSoon" }
        return nil
    }

    static var currentBeginBlockedReason: String? {
        beginBlockedReason(hasSelection: BlockedApps.persistedSelection != nil,
                           mayStart: LaunchAvailability.storedMethodMayStartAnHour())
    }
}

// MARK: - WCSessionDelegate

extension WatchSessionBridge: WCSessionDelegate {

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        if let error {
            TitheLog.session.error("Watch session activation failed: \(error.localizedDescription)")
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        // Watch switched — reactivate for the new pairing.
        session.activate()
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        handleStartRequest(in: message)
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        // transferUserInfo fallback path (watch unreachable at send time).
        handleStartRequest(in: userInfo)
    }

    private nonisolated func handleStartRequest(in payload: [String: Any]) {
        guard let minutes = payload["startSession"] as? Int, minutes > 0 else { return }
        Task { @MainActor in
            WatchSessionBridge.shared.onStartRequest?(minutes)
        }
    }
}
