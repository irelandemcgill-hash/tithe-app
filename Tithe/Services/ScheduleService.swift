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

    /// Whether a live session is legitimately holding shields right now (ruling R-SH6).
    ///
    /// A closure, not a flag read, because `tithe.session.isActive` is NOT the whole truth: the
    /// Fitness earn-back lock holds shields with the flag FALSE — the wellbeing early exit sets it
    /// false (`SessionService.swift:525`) and the earn-back choice reapplies shields
    /// (`:1431`). Only the session PHASE knows, and `ScheduleService` cannot see one.
    ///
    /// DEFAULTS TO TRUE, which means "keep". Unwired must never be the permissive answer: a
    /// default of `{ false }` would turn every preview, test and future construction into one
    /// that can tear down a live session's shield. `TitheApp` assigns the real question once.
    var liveSessionHoldsShields: () -> Bool = { true }

    // MARK: - Init

    init(center: DeviceActivityCenterProtocol = DeviceActivityCenter(),
         shieldStore: ShieldStore = ManagedShieldStore()) {
        self.center = center
        self.shieldStore = shieldStore
    }

    // MARK: - Public API

    /// Re-registers all schedules idempotently. Called from `TitheApp` on cold launch (`.onAppear`)
    /// and on every foreground (scene active) — the cold-launch call is new in Task 3 of the
    /// shield-way-out plan (Gap Audit S6); before it, a launch that was never backgrounded and
    /// brought forward again monitored no schedule at all.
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
        //
        // Written even when `startMonitoring` above THREW, and that is a decision, not an
        // oversight (ruling R-SH7): the keys describe the member's block, not the OS registration,
        // and an interval nothing is monitoring reads as in-interval, which keeps. The opposite —
        // skipping the write on a throw — would leave a shield raised by an earlier successful
        // registration with no interval to justify it, and the sweep would clear it.
        //
        // AND A SECOND DECISION, beside it (ruling R-SH11 b, from the Task 3 review). After a
        // time-zone change or a DST transition, `reRegisterAll` rewrites these keys from the new
        // wall clock WHILE a block is in progress, and `startMonitoring` replaces the running
        // activity — so that interval's `intervalDidEnd` will never arrive and nothing will ever
        // lift the shield it raised. The launch sweep then reads the block as outside its (newly
        // written) interval and clears it. That clear is INTENDED: the alternative is a shield with
        // no end and no owner left to end it, which is F-26 again. The member loses the tail of one
        // block on the day the clocks move; they do not lose their phone.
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
    /// `reRegisterAll` calls this for every DISABLED schedule on cold launch and on each
    /// foreground, so a schedule that was disabled on some other path heals on the next launch.
    func unregister(_ schedule: SchemaV4.FocusSchedule) {
        let activityName = DeviceActivityName(rawValue: "\(AppGroup.Keys.schedulePrefix)\(schedule.id.uuidString)")
        let prefix = AppGroup.Keys.schedulePrefix
        let uuid = schedule.id.uuidString
        let defaults = AppGroup.defaults

        // FIRST — before `stopMonitoring`, so the shield comes down even if `stopMonitoring`
        // throws, logs or otherwise misbehaves. (It reads `tithe.shield.ownerActivity`, which is
        // not among the per-schedule keys removed below, so the ordering is about the OS call,
        // not about key lifetime.)
        //
        // All THREE must hold (ruling R-SH6), in this order, and any one of them uncertain keeps:
        //   1. the engine's own flag says no session is running,
        //   2. no live phase is holding shields — the flag misses the Fitness earn-back lock,
        //   3. and this schedule is the activity that raised the shield.
        // Dropping (1) or (2) is the Critical this fix closes: a member can start a real session
        // on top of a schedule's shield (the owner key is never rewritten by
        // `ShieldEnforcementService.applyShields`), and turning that schedule off from Settings
        // would then unshield a live session with its clock and consequence still running.
        //
        // (1) and (2) are ONE call (ruling R-SH8): `ShieldOrphanPolicy.mayLift` is the same
        // question the launch sweep asks, and it is asked here in the same words so the two can
        // never drift apart. Unlike the old `&&` chain both arguments are evaluated — which is why
        // `liveSessionHoldsShields` must stay a cheap, side-effect-free read (it is: a phase
        // lookup). Its `MainActor.assumeIsolated` body now runs on every unregister rather than
        // only when the flag is false; every caller is already on the main thread (re-review of
        // Task 2 fix round 1 enumerated them), so that is a wider trap, not a new one.
        if ShieldOrphanPolicy.mayLift(sessionIsActiveFlag: defaults.bool(forKey: AppGroup.Keys.sessionIsActive),
                                      phaseHoldsShields: liveSessionHoldsShields()),
           ShieldIntervalArbitration.unregisterClears(
            ownerActivity: defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity),
            unregisteringActivity: activityName.rawValue) {
            shieldStore.clearAll()
            defaults.removeObject(forKey: AppGroup.Keys.shieldOwnerActivity)
            defaults.set(false, forKey: AppGroup.Keys.blockingConfirmed)
            defaults.set("\(ISO8601DateFormatter().string(from: Date())) schedule unregistered while it owned the shield",
                         forKey: AppGroup.Keys.shieldLastForeignClear)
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
