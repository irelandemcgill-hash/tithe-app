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

    // MARK: - Init

    init(center: DeviceActivityCenterProtocol = DeviceActivityCenter()) {
        self.center = center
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

        // Schedule the pre-session reminder notification for this schedule's
        // weekday (10 minutes ahead — sessionReminderLeadMinutes, D16).
        let cal = Calendar.current
        let startHour   = cal.component(.hour,   from: schedule.startTime)
        let startMinute = cal.component(.minute, from: schedule.startTime)
        NotificationService.shared.scheduleScheduleReminder(
            scheduleId:   schedule.id,
            scheduleName: "",
            startHour:    startHour,
            startMinute:  startMinute,
            weekday:      schedule.dayOfWeek
        )
    }

    /// Unregisters a schedule: stops monitoring, removes per-schedule AppGroup keys,
    /// and cancels the associated reminder notification.
    func unregister(_ schedule: SchemaV4.FocusSchedule) {
        let activityName = DeviceActivityName(rawValue: "\(AppGroup.Keys.schedulePrefix)\(schedule.id.uuidString)")
        center.stopMonitoring([activityName])

        // Remove per-schedule AppGroup keys
        let prefix = AppGroup.Keys.schedulePrefix
        let uuid = schedule.id.uuidString
        let defaults = AppGroup.defaults

        defaults.removeObject(forKey: "\(prefix)\(uuid).appsData")
        defaults.removeObject(forKey: "\(prefix)\(uuid).redirectMethod")
        defaults.removeObject(forKey: "\(prefix)\(uuid).redirectAmount")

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
