import DeviceActivity
import FamilyControls
import Foundation

// MARK: - SessionSource

/// Identifies how a focus session was initiated.
enum SessionSource: String {
    case adHoc      // Quick Focus — user-initiated, no preset
    case preset     // User tapped a preset pill
    case scheduled  // DeviceActivitySchedule intervalDidStart fired
    case calendar   // A synced calendar event reached its start time (D19)
}

// MARK: - DeviceActivityCenterProtocol

/// Abstraction over DeviceActivityCenter for testability.
/// DeviceActivityCenter cannot be instantiated in the test target (system extension).
protocol DeviceActivityCenterProtocol {
    /// The activities currently registered for monitoring. The calendar path
    /// (D19) reads this to reconcile its registered event-time starts against
    /// each rescan's upcoming set — the center itself is the source of truth,
    /// so no shadow registry can drift from it.
    var activities: [DeviceActivityName] { get }
    func startMonitoring(_ activity: DeviceActivityName, during schedule: DeviceActivitySchedule) throws
    func stopMonitoring(_ activities: [DeviceActivityName])
}

extension DeviceActivityCenter: DeviceActivityCenterProtocol {
    /// Bridge: DeviceActivityCenter's real startMonitoring has an `events:` parameter with default value.
    /// This wrapper satisfies the protocol requirement without the events parameter.
    func startMonitoring(_ activity: DeviceActivityName, during schedule: DeviceActivitySchedule) throws {
        try startMonitoring(activity, during: schedule, events: [:])
    }
}

// MARK: - ScheduleService

/// Manages DeviceActivitySchedule registration for recurring FocusSchedule records.
/// Writes per-schedule configuration to AppGroup so DeviceActivityMonitorExtension can read it.
final class ScheduleService: ObservableObject {

    // MARK: - Properties

    private let center: DeviceActivityCenterProtocol
    private let shieldStore: ShieldStore

    // MARK: - Init

    init(center: DeviceActivityCenterProtocol = DeviceActivityCenter(),
         shieldStore: ShieldStore = ManagedShieldStore()) {
        self.center = center
        self.shieldStore = shieldStore
    }

    // MARK: - Public API

    /// Re-registers all schedules idempotently. Call on app foreground from TitheApp.
    /// For each schedule: if enabled, calls register (which replaces any existing monitoring).
    /// If disabled, calls unregister to stop monitoring.
    func reRegisterAll(schedules: [SchemaV4.FocusSchedule]) {
        for schedule in schedules {
            if schedule.isEnabled {
                register(schedule)
            } else {
                unregister(schedule)
            }
        }
    }

    /// Registers a single FocusSchedule for DeviceActivity monitoring.
    /// Builds the DeviceActivitySchedule, starts monitoring, and writes per-schedule AppGroup keys.
    /// Also schedules a pre-session reminder notification for each weekday the
    /// schedule is active (lead: NotificationService.sessionReminderLeadMinutes, D16).
    func register(_ schedule: SchemaV4.FocusSchedule) {
        let activityName = DeviceActivityName(rawValue: "\(AppGroup.Keys.schedulePrefix)\(schedule.id.uuidString)")
        let deviceSchedule = makeWeeklySchedule(for: schedule)

        do {
            try center.startMonitoring(activityName, during: deviceSchedule)
        } catch {
            TitheLog.schedule.error("Failed to start monitoring for \(schedule.id): \(error)")
        }

        // Write per-schedule config to AppGroup for extension access
        let prefix = AppGroup.Keys.schedulePrefix
        let uuid = schedule.id.uuidString
        let defaults = AppGroup.defaults

        defaults.set(schedule.appSelectionData, forKey: "\(prefix)\(uuid).appsData")
        defaults.set(schedule.redirectMethod, forKey: "\(prefix)\(uuid).redirectMethod")
        defaults.set(schedule.redirectAmount, forKey: "\(prefix)\(uuid).redirectAmount")

        // The interval itself, so a process that finds this schedule owning a shield can ask
        // whether the block is still running: the shield extension (its end time) and the app's
        // launch sweep (in-interval or stranded). Absent means UNKNOWN, and unknown keeps the
        // shield forever — so these are written on every registration, not only the first.
        let cal = Calendar.current
        let startHour   = cal.component(.hour,   from: schedule.startTime)
        let startMinute = cal.component(.minute, from: schedule.startTime)

        defaults.set(schedule.dayOfWeek, forKey: "\(prefix)\(uuid).weekday")
        defaults.set(startHour * 60 + startMinute, forKey: "\(prefix)\(uuid).startMinutes")
        defaults.set(cal.component(.hour, from: schedule.endTime) * 60 + cal.component(.minute, from: schedule.endTime),
                     forKey: "\(prefix)\(uuid).endMinutes")

        // Schedule the pre-session reminder notification for this schedule's
        // weekday (10 minutes ahead — sessionReminderLeadMinutes, D16).
        NotificationService.shared.scheduleScheduleReminder(
            scheduleId:   schedule.id,
            scheduleName: "",
            startHour:    startHour,
            startMinute:  startMinute,
            weekday:      schedule.dayOfWeek
        )
    }

    /// Unregisters a schedule: lifts the shield IT raised, stops monitoring, removes
    /// per-schedule AppGroup keys, and cancels the associated reminder notification.
    ///
    /// The lift is F-26. `stopMonitoring` delivers no `intervalDidEnd`, so before this nothing
    /// ever took down a shield the member had just turned off — the schedule vanished and the
    /// apps stayed closed. Only a shield THIS schedule owns is touched (`unregisterClears`): a
    /// session's shield is never lifted by editing a schedule.
    ///
    /// `reRegisterAll` calls this for every DISABLED schedule on each foreground, so a schedule
    /// that was disabled on some other path heals on the next foreground too.
    func unregister(_ schedule: SchemaV4.FocusSchedule) {
        let activityName = DeviceActivityName(rawValue: "\(AppGroup.Keys.schedulePrefix)\(schedule.id.uuidString)")
        let prefix = AppGroup.Keys.schedulePrefix
        let uuid = schedule.id.uuidString
        let defaults = AppGroup.defaults

        // FIRST, before the keys this reads are removed and before `stopMonitoring` gets a
        // chance to throw or log: if the shield is already down, nothing downstream matters.
        if ShieldIntervalArbitration.unregisterClears(
            ownerActivity: defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity),
            unregisteringActivity: activityName.rawValue) {
            shieldStore.clearAll()
            defaults.removeObject(forKey: AppGroup.Keys.shieldOwnerActivity)
            defaults.set(false, forKey: AppGroup.Keys.blockingConfirmed)
            defaults.set("\(ISO8601DateFormatter().string(from: Date())) schedule unregistered while it owned the shield",
                         forKey: "tithe.shield.lastForeignClear")
            TitheLog.schedule.notice("Lifted the shield owned by \(activityName.rawValue): its schedule was unregistered")
        }

        center.stopMonitoring([activityName])

        // Remove per-schedule AppGroup keys
        defaults.removeObject(forKey: "\(prefix)\(uuid).appsData")
        defaults.removeObject(forKey: "\(prefix)\(uuid).redirectMethod")
        defaults.removeObject(forKey: "\(prefix)\(uuid).redirectAmount")
        defaults.removeObject(forKey: "\(prefix)\(uuid).weekday")
        defaults.removeObject(forKey: "\(prefix)\(uuid).startMinutes")
        defaults.removeObject(forKey: "\(prefix)\(uuid).endMinutes")

        // Cancel the associated reminder notification.
        NotificationService.shared.cancelScheduleReminder(scheduleId: schedule.id)
    }

    /// Builds a recurring DeviceActivitySchedule using only weekday + hour + minute DateComponents.
    /// No year/month/day — ensures the schedule repeats weekly.
    func makeWeeklySchedule(for schedule: SchemaV4.FocusSchedule) -> DeviceActivitySchedule {
        let cal = Calendar.current

        let startHour = cal.component(.hour, from: schedule.startTime)
        let startMinute = cal.component(.minute, from: schedule.startTime)
        let endHour = cal.component(.hour, from: schedule.endTime)
        let endMinute = cal.component(.minute, from: schedule.endTime)

        let intervalStart = DateComponents(
            hour: startHour,
            minute: startMinute,
            weekday: schedule.dayOfWeek
        )

        let intervalEnd = DateComponents(
            hour: endHour,
            minute: endMinute,
            weekday: schedule.dayOfWeek
        )

        return DeviceActivitySchedule(
            intervalStart: intervalStart,
            intervalEnd: intervalEnd,
            repeats: true
        )
    }

}
