import DeviceActivity
import ManagedSettings

class TitheDeviceActivityMonitor: DeviceActivityMonitor {

    let store = ManagedSettingsStore()

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        // TODO: Apply app restrictions when a focus session begins
        // This is where ManagedSettingsStore shields get activated
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        // TODO: Remove restrictions when the session ends normally
        // Clear shields and trigger redirect (savings/charity/health)
        store.clearAllSettings()
    }

    override func eventDidReachThreshold(
        _ event: DeviceActivityEvent.Name,
        activity: DeviceActivityName
    ) {
        super.eventDidReachThreshold(event, activity: activity)
        // TODO: Handle threshold events (e.g., usage warnings)
    }
}
