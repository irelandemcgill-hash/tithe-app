import Foundation
import DeviceActivity
import FamilyControls
import ManagedSettings

// MARK: - TitheDeviceActivityMonitor

/// Monitors session boundaries and applies/removes app shields via a named ManagedSettingsStore.
///
/// - `intervalDidStart`: Resolves the right app list for the activity — the per-schedule
///   key for `tithe.schedule.{uuid}` activities, the last session's list otherwise — and
///   applies shields to the named store. Schedule-prefixed activities defer to any session
///   already in flight (a session owns the store), and calendar-prefixed activities
///   (`tithe.calendar.session.{start}.{eventId}`, the D19 registered event-time starts)
///   defer the same way. This is the extension's belt-and-suspenders
///   complement to the immediate shield application in SessionService.startSession().
/// - `intervalDidEnd`: Clears shields and writes sessionIsActive = false, but only when this
///   activity is the one that applied them (shield ownership — see ownerActivity key).
/// - `eventDidReachThreshold`: No-op stub — not used in current Tithe session model.
///
/// CRITICAL: Uses raw `UserDefaults(suiteName:)` for all reads/writes.
/// Never use `@AppStorage` in an extension — crashes on iOS 17.
class TitheDeviceActivityMonitor: DeviceActivityMonitor {

    // MARK: - Constants

    private let suiteName = "group.com.takeyourtithe.tithe"
    private let schedulePrefix = "tithe.schedule."
    // D19 registered event-time starts — mirror of CalendarService.startActivityPrefix.
    private let calendarPrefix = "tithe.calendar.session."

    // MARK: - Interval Callbacks

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)

        guard let defaults = UserDefaults(suiteName: suiteName) else { return }

        let isSchedule = activity.rawValue.hasPrefix(schedulePrefix)
        var scheduleAppsData: Data?

        if isSchedule {
            let uuid = String(activity.rawValue.dropFirst(schedulePrefix.count))

            // Always record which schedule fired — the app uses it to identify the
            // schedule that triggered (or was deferred behind) the current window.
            defaults.set(uuid, forKey: "tithe.schedule.deferredScheduleID")

            // A running session owns the ManagedSettingsStore — never overwrite its shields.
            if defaults.bool(forKey: "tithe.session.isActive") { return }

            scheduleAppsData = defaults.data(forKey: "tithe.schedule.\(uuid).appsData")
        }

        // D19: a calendar session's registered wall-clock start — the shield
        // engages the moment the event begins, even if the main app never runs
        // before then. It defers to a running session AND (review I1) to a
        // shield a SCHEDULE window already owns — `sessionIsActive` is false
        // while a backgrounded schedule window shields, and stealing ownership
        // there meant this interval's end cleared the schedule's shields hours
        // early. The predicate is shared with the app target so the test suite
        // pins exactly what runs here (ShieldIntervalArbitration). The in-app
        // session for the event starts through the SessionService chokepoint
        // on the next rescan pass, which applies the same priority rule from
        // the app side. Calendar sessions use the member's default blocked
        // list, which is exactly the `tithe.session.blockedAppsData` fallback
        // below — no per-activity key needed.
        if activity.rawValue.hasPrefix(calendarPrefix),
           ShieldIntervalArbitration.calendarStartDefers(
               sessionIsActive: defaults.bool(forKey: "tithe.session.isActive"),
               ownerActivity: defaults.string(forKey: "tithe.shield.ownerActivity")
           ) {
            return
        }

        // Per-schedule list first; the last session's list is only a fallback.
        guard let data = scheduleAppsData ?? defaults.data(forKey: "tithe.session.blockedAppsData"),
              let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
        else { return }

        let store = ManagedSettingsStore(named: .titheSession)
        store.shield.applications = selection.applicationTokens
        store.shield.applicationCategories = ShieldSettings.ActivityCategoryPolicy.specific(selection.categoryTokens)

        // Record ownership — only the activity that applied shields may clear them.
        defaults.set(activity.rawValue, forKey: "tithe.shield.ownerActivity")
        defaults.set(true, forKey: "tithe.session.blockingConfirmed")
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)

        guard let defaults = UserDefaults(suiteName: suiteName) else { return }

        // Only the owning activity may tear down shields — an unrelated scheduled
        // window ending must not clear a manual session's shields, and a padded
        // calendar interval's late end (D19/I2) must not clear a session's or a
        // schedule's. A missing owner key preserves legacy behavior (clear
        // unconditionally). Shared predicate, pinned from the app's test suite.
        guard ShieldIntervalArbitration.intervalEndClears(
            ownerActivity: defaults.string(forKey: "tithe.shield.ownerActivity"),
            endingActivity: activity.rawValue
        ) else { return }

        // Lift shields — the owning interval ended
        ManagedSettingsStore(named: .titheSession).clearAllSettings()

        // Write minimal flag for main app to read on foreground
        defaults.set(false, forKey: "tithe.session.isActive")
        defaults.removeObject(forKey: "tithe.shield.ownerActivity")
    }

    override func eventDidReachThreshold(
        _ event: DeviceActivityEvent.Name,
        activity: DeviceActivityName
    ) {
        super.eventDidReachThreshold(event, activity: activity)
        // No-op — not used in current Tithe session model
    }
}
