import FamilyControls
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
///   canStartRemotely
@MainActor
final class WatchSessionBridge: NSObject {

    static let shared = WatchSessionBridge()

    /// Wired by TitheApp at init — mirrors the Dashboard Begin path
    /// (saved FamilyActivitySelection, else saved app names, else no-op).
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
        if let startedAt { context["startedAt"] = startedAt.timeIntervalSince1970 }
        if let scheduledEnd { context["scheduledEnd"] = scheduledEnd.timeIntervalSince1970 }

        // Best-effort: a failed push is invisible to the session itself and
        // the next transition re-pushes a full snapshot (last-writer-wins).
        try? WCSession.default.updateApplicationContext(context)
    }

    /// True when the watch's Begin can actually raise shields.
    ///
    /// Asks exactly what the start handler asks — that the persisted selection
    /// DECODES, not merely that bytes are present. Checking presence alone
    /// reproduced audit P0-1 in miniature: corrupt or stale `blockedAppsData` lit
    /// up Begin while `onStartRequest` refused, so the member tapped a live
    /// control and nothing happened. This predicate and that handler must ask one
    /// question, or the seam reopens.
    static var canStartRemotely: Bool {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData) else {
            return false
        }
        return (try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)) != nil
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
