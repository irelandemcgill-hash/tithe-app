import Foundation
import FirebaseFunctions

/// Server-driven launch flags — the Jul 25 kill-switch seam
/// (`.planning/gtm/DWOLLA-BRANCH-OPTIONS-MEMO.md`).
///
/// The AUTHORITATIVE gate lives in the backend: `createDwollaCustomer` and
/// `initiateDwollaTransfer` refuse when Firestore `config/launch` carries
/// `savingsEnabled: false`, so money stops even on stale clients. This
/// service only mirrors the flag so the UI stops OFFERING the savings path
/// while it's dark.
///
/// Semantics: an absent flag, an unreachable network, or a malformed payload
/// all mean ENABLED — today's shipped behavior. The switch is thrown only by
/// deliberately writing `false`; this mirror never fails the member closed.
@MainActor
final class LaunchConfigService: ObservableObject {

    static let shared = LaunchConfigService()

    @Published private(set) var savingsEnabled: Bool

    private static let cacheKey = "launchConfig.savingsEnabled"

    private init() {
        // Seed from the last fetched value so a cold offline start renders
        // the same posture as the previous run.
        //
        // DEBUG builds default to ENABLED unless a cached value is explicitly
        // present, so local development and demo recordings can exercise the
        // savings path without a live Firebase config. Release builds are
        // unchanged — production still fails closed on cold offline start.
        #if DEBUG
        if UserDefaults.standard.object(forKey: Self.cacheKey) != nil {
            savingsEnabled = UserDefaults.standard.bool(forKey: Self.cacheKey)
        } else {
            savingsEnabled = true
        }
        #else
        savingsEnabled = Self.cachedSavingsEnabled()
        #endif
    }

    /// Pure mapping seam: only an explicit `savingsEnabled: true` enables.
    /// FAIL CLOSED (inverted 2026-07-24, founder-authorized) — mirrors the
    /// server gate in backend/functions/index.js. A missing config must never
    /// be the reason the savings path (and Screen9A's SSN/DOB collection)
    /// becomes reachable; the published Privacy Policy states it is off.
    nonisolated static func savingsEnabled(from data: Any?) -> Bool {
        guard let dict = data as? [String: Any],
              let flag = dict["savingsEnabled"] as? Bool else { return false }
        return flag
    }

    /// Cold offline start also fails closed: no cached value means the member
    /// is not offered a money path we cannot currently confirm is enabled.
    nonisolated static func cachedSavingsEnabled(defaults: UserDefaults = .standard) -> Bool {
        guard defaults.object(forKey: cacheKey) != nil else { return false }
        return defaults.bool(forKey: cacheKey)
    }

    nonisolated static func cache(_ enabled: Bool, defaults: UserDefaults = .standard) {
        defaults.set(enabled, forKey: cacheKey)
    }

    /// Called once at app start (TitheApp). Best-effort by design.
    func refresh() async {
        // DEBUG builds skip the Firebase refresh entirely so a local demo
        // build cannot have its in-memory flag clobbered by whatever the
        // production kill-switch happens to be. Release builds are unchanged.
        #if DEBUG
        return
        #else
        do {
            let result = try await Functions.functions()
                .httpsCallable("getLaunchConfig").call()
            let enabled = Self.savingsEnabled(from: result.data)
            savingsEnabled = enabled
            Self.cache(enabled)
        } catch {
            // Keep the cached/default posture. Includes the window before the
            // callable is deployed — the app behaves exactly as shipped today.
            TitheLog.general.error("LaunchConfig refresh failed: \(error.localizedDescription)")
        }
        #endif
    }
}
