import Foundation
import DeviceActivity
import FamilyControls
import ManagedSettings

// MARK: - TitheDeviceActivityMonitor

/// Monitors session boundaries and applies/removes app shields via a named ManagedSettingsStore.
///
/// - `intervalDidStart`: Reads the persisted FamilyActivitySelection from the App Group and applies
///   shields to the named store. This is the extension's belt-and-suspenders complement to the
///   immediate shield application in SessionService.startSession().
/// - `intervalDidEnd`: Clears all shields from the named store and writes sessionIsActive = false.
/// - `eventDidReachThreshold`: No-op stub — not used in current Tithe session model.
///
/// CRITICAL: Uses raw `UserDefaults(suiteName:)` for all reads/writes.
/// Never use `@AppStorage` in an extension — crashes on iOS 17.
class TitheDeviceActivityMonitor: DeviceActivityMonitor {

    // MARK: - Constants

    private let suiteName = "group.com.takeyourtithe.tithe"

    // MARK: - Interval Callbacks

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)

        guard let defaults = UserDefaults(suiteName: suiteName),
              let data = defaults.data(forKey: "tithe.session.blockedAppsData"),
              let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
        else { return }

        let store = ManagedSettingsStore(named: .titheSession)
        store.shield.applications = selection.applicationTokens
        store.shield.applicationCategories = ShieldSettings.ActivityCategoryPolicy.specific(selection.categoryTokens)

        defaults.set(true, forKey: "tithe.session.blockingConfirmed")
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)

        // Lift shields — session completed naturally
        ManagedSettingsStore(named: .titheSession).clearAllSettings()

        // Write minimal flag for main app to read on foreground
        UserDefaults(suiteName: suiteName)?.set(false, forKey: "tithe.session.isActive")
    }

    override func eventDidReachThreshold(
        _ event: DeviceActivityEvent.Name,
        activity: DeviceActivityName
    ) {
        super.eventDidReachThreshold(event, activity: activity)
        // No-op — not used in current Tithe session model
    }
}
