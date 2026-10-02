import EventKit
import BackgroundTasks
import DeviceActivity
import FamilyControls
import Foundation

// MARK: - EventStoreProtocol

protocol EventStoreProtocol {
    func authorizationStatusForEvents() -> EKAuthorizationStatus
    func requestFullAccessToEvents() async throws -> Bool
    func calendars(for entityType: EKEntityType) -> [EKCalendar]
    func predicateForEvents(withStart startDate: Date, end endDate: Date, calendars: [EKCalendar]?) -> NSPredicate
    func events(matching predicate: NSPredicate) -> [EKEvent]
    func sourceDescriptors() -> [CalendarSourceDescriptor]
}

/// EKSource reduced to what source-detection logic needs. EKSource can't be
/// constructed in tests, so the protocol vends this instead.
struct CalendarSourceDescriptor: Equatable {
    let title: String
    let isCalDAV: Bool
}

extension EventStoreProtocol {
    // Default keeps existing mocks compiling; EKEventStore overrides with
    // the real source list.
    func sourceDescriptors() -> [CalendarSourceDescriptor] { [] }
}

extension EKEventStore: EventStoreProtocol {
    func authorizationStatusForEvents() -> EKAuthorizationStatus {
        EKEventStore.authorizationStatus(for: .event)
    }

    func sourceDescriptors() -> [CalendarSourceDescriptor] {
        sources.map {
            CalendarSourceDescriptor(title: $0.title, isCalDAV: $0.sourceType == .calDAV)
        }
    }
}

// MARK: - BGTaskSchedulerProtocol

protocol BGTaskSchedulerProtocol {
    func submit(_ taskRequest: BGTaskRequest) throws
}

extension BGTaskScheduler: BGTaskSchedulerProtocol {}

// MARK: - CalendarSyncEnableResult

/// Outcome of a user-initiated attempt to turn calendar sync on.
enum CalendarSyncEnableResult {
    case enabled
    case denied
}

// MARK: - CalendarService

// MARK: - SessionReminderScheduling

/// The slice of NotificationService the calendar path needs — the D16
/// 10-minute heads-up wiring. A protocol so CalendarServiceTests can record
/// the calls without touching the real notification center.
protocol SessionReminderScheduling: AnyObject {
    func syncCalendarSessionAlerts(events: [CalendarEventProxy])
    func cancelCalendarAlert(eventId: String)
}

extension NotificationService: SessionReminderScheduling {}

@MainActor
final class CalendarService: ObservableObject {

    private let eventStore: EventStoreProtocol
    private weak var sessionService: SessionService?
    private var taskScheduler: BGTaskSchedulerProtocol
    private let reminderScheduler: SessionReminderScheduling

    /// The wall-clock start machinery (D19). Calendar sessions ride the SAME
    /// DeviceActivityCenter that schedule-based sessions use: a registered
    /// one-off interval whose `intervalDidStart` fires in the monitor
    /// extension at the event's start time and engages the shield there.
    /// Resolved lazily so tests that never touch the registration path do not
    /// construct the real center (it cannot be instantiated in the test
    /// target — see `DeviceActivityCenterProtocol`).
    private let activityCenterFactory: () -> DeviceActivityCenterProtocol
    private lazy var activityCenter: DeviceActivityCenterProtocol = activityCenterFactory()

    static let rescanTaskIdentifier = "tithe.calendar.rescan"

    /// Prefix for the D19 registered event-time starts. Full activity name is
    /// "tithe.calendar.session.{startUnixSeconds}.{eventIdentifier}" — the
    /// start time is IN the name so the center's own activity list is enough
    /// to reconcile against (no shadow registry), and a moved event naturally
    /// produces a different name (old one swept, new one registered). The
    /// monitor extension matches on this prefix; keep the two literals in sync.
    static let startActivityPrefix = "tithe.calendar.session."

    /// Set when a BGTaskScheduler submit throws. One swallowed failure used to
    /// break the 15-minute rescan chain until relaunch; rescanIfEnabled (which
    /// runs on every foreground pass) retries the submit while this is set.
    private var needsRescanResubmit = false

    init(
        eventStore: EventStoreProtocol = EKEventStore(),
        sessionService: SessionService? = nil,
        taskScheduler: BGTaskSchedulerProtocol = BGTaskScheduler.shared,
        reminderScheduler: SessionReminderScheduling = NotificationService.shared,
        activityCenter: @autoclosure @escaping () -> DeviceActivityCenterProtocol = DeviceActivityCenter()
    ) {
        self.eventStore = eventStore
        self.sessionService = sessionService
        self.taskScheduler = taskScheduler
        self.reminderScheduler = reminderScheduler
        self.activityCenterFactory = activityCenter
    }

    func configure(sessionService: SessionService) {
        self.sessionService = sessionService
    }

    // MARK: - Google source detection (build-14 QA finding #2)

    /// Whether the phone's own calendar accounts include a Google source.
    /// The Google Calendar *connection* is server-side (write rail); the
    /// Choose Calendars picker lists EventKit sources (read rail) — Settings
    /// shows a hint when the two don't overlap so "connected" doesn't read
    /// as broken.
    func hasGoogleSource() -> Bool {
        Self.containsGoogleSource(eventStore.sourceDescriptors())
    }

    /// Google accounts mount on iOS as CalDAV sources titled "Gmail" or
    /// "Google" (a member-renamed account can miss — the hint then shows to
    /// someone who technically has Google mounted, which is harmless).
    static func containsGoogleSource(_ descriptors: [CalendarSourceDescriptor]) -> Bool {
        descriptors.contains { descriptor in
            descriptor.isCalDAV && (
                descriptor.title.localizedCaseInsensitiveContains("gmail")
                    || descriptor.title.localizedCaseInsensitiveContains("google")
            )
        }
    }

    // MARK: - Permission (CAL-01)

    func requestCalendarAccess() async -> Bool {
        let status = eventStore.authorizationStatusForEvents()
        switch status {
        case .fullAccess:
            return true
        case .notDetermined:
            do {
                return try await eventStore.requestFullAccessToEvents()
            } catch {
                return false
            }
        default:
            return false
        }
    }

    /// Turns calendar sync on, but only if calendar access is actually held.
    /// The `calendarSyncEnabled` flag is written here — never optimistically by
    /// the UI — so the toggle can never persist ON without access (no silent
    /// failure: a denial reaches the caller, which surfaces recovery).
    func enableCalendarSync() async -> CalendarSyncEnableResult {
        if await requestCalendarAccess() {
            AppGroup.defaults.set(true, forKey: AppGroup.Keys.calendarSyncEnabled)
            return .enabled
        }
        disableCalendarSync()
        return .denied
    }

    /// The canonical off-switch: turns calendar sync off AND sweeps the pending
    /// D16 heads-up alerts (review finding I2: the Settings toggle wrote the
    /// flag directly, so an alert staged up to 10 minutes earlier fired for a
    /// feature the member had just disabled — and rescanIfEnabled returns
    /// before its sweep once the flag is off, so nothing else would ever clear
    /// it). The denied branch of `enableCalendarSync` routes through here for
    /// the same reason: sync revoked mid-flight leaves the same strays.
    ///
    /// D19 extends the same discipline to the registered event-time starts:
    /// turning sync off cancels every start that has not yet fired, the exact
    /// lifecycle the alerts follow. A start whose moment has already passed is
    /// deliberately left alone — stopping an interval that already began
    /// delivers no `intervalDidEnd`, which would strand its shields (audit-P1
    /// class); its own interval end tears it down.
    func disableCalendarSync() {
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.calendarSyncEnabled)
        reminderScheduler.syncCalendarSessionAlerts(events: [])
        cancelRegisteredStarts(
            Self.reconcileStarts(
                upcoming: [],
                registeredActivityNames: activityCenter.activities.map(\.rawValue),
                now: Date()
            ).toCancel
        )
    }

    // MARK: - Rescan (CAL-02)

    func rescanIfEnabled() async {
        // Foreground-resubmit fallback: this method runs on every scene-phase
        // .active pass (TitheApp), so a background-submit failure heals on the
        // next foreground instead of killing the rescan chain until relaunch.
        if needsRescanResubmit {
            scheduleNextRescan()
        }
        guard AppGroup.defaults.bool(forKey: AppGroup.Keys.calendarSyncEnabled) else { return }
        await ingest(upcoming: fetchUpcomingEvents(within: 15))
    }

    // MARK: - D19: registered event-time starts

    /// The registrations `ingest` must make and the stale ones it must cancel,
    /// as one pure decision (testable without a real DeviceActivityCenter).
    struct StartReconciliation: Equatable {
        var toRegister: [CalendarEventProxy]
        var toCancel: [String]
    }

    /// Activity name for an event's registered start. The start time is baked
    /// into the name — see `startActivityPrefix`.
    static func startActivityName(for event: CalendarEventProxy) -> String {
        "\(startActivityPrefix)\(Int(event.startDate.timeIntervalSince1970)).\(event.eventIdentifier)"
    }

    /// Parses a registered-start activity name back into its event identity.
    /// Returns nil for any non-calendar activity (schedule activities, the
    /// session's own monitor), which is what scopes every sweep below to the
    /// calendar family only.
    static func registeredStart(fromActivityName name: String) -> (eventIdentifier: String, startDate: Date)? {
        guard name.hasPrefix(startActivityPrefix) else { return nil }
        let payload = name.dropFirst(startActivityPrefix.count)
        guard let dot = payload.firstIndex(of: "."),
              let seconds = TimeInterval(payload[..<dot]) else { return nil }
        let eventIdentifier = String(payload[payload.index(after: dot)...])
        guard !eventIdentifier.isEmpty else { return nil }
        return (eventIdentifier, Date(timeIntervalSince1970: seconds))
    }

    /// Reconciles the center's registered calendar starts against the events a
    /// rescan just surfaced — the D16 alert lifecycle discipline, extended to
    /// starts (D19): stable identifier per (event, start time), so a rescan
    /// REPLACES rather than stacks; a deleted or moved-away event takes its
    /// registered start with it; a moved event's new time registers under a
    /// new name while the old one is swept.
    ///
    /// Two deliberate exclusions:
    ///   - A start whose moment has PASSED is never cancelled: stopping an
    ///     interval that already began delivers no `intervalDidEnd`, which
    ///     would strand the shields it applied. Its own interval end clears it.
    ///   - A zero-length event registers nothing — a window that never
    ///     contains a running moment has no session to start (its D16
    ///     heads-up still stages; the start-side sweep in `alertSweepIds`
    ///     handles the alert end of that edge).
    /// And one deliberate inclusion: a calendar-prefixed name that fails to
    /// parse is swept — see the malformed-name branch below.
    static func reconcileStarts(
        upcoming events: [CalendarEventProxy],
        registeredActivityNames: [String],
        now: Date
    ) -> StartReconciliation {
        let future = events.filter { $0.startDate > now && $0.startDate < $0.endDate }
        let wantedNames = Set(future.map { startActivityName(for: $0) })
        let registered = Set(registeredActivityNames)

        let toCancel = registered
            .filter { name in
                // Foreign prefixes (schedules, the session's own monitor) are
                // never CalendarService's to touch.
                guard name.hasPrefix(startActivityPrefix) else { return false }
                guard let parsed = registeredStart(fromActivityName: name) else {
                    // A calendar-prefixed name that does not parse can only be
                    // ours — nothing else mints this prefix — and no future
                    // pass could ever match or expire it, so leaving it is a
                    // permanent registration leak (review minor). Swept, with
                    // eyes open about the tension with the never-strand rule:
                    // its start time is unknowable, so a mid-interval stop is
                    // conceivable once, versus a leak that lasts forever.
                    return true
                }
                return parsed.startDate > now && !wantedNames.contains(name)
            }
            .sorted()
        let toRegister = future.filter { !registered.contains(startActivityName(for: $0)) }
        return StartReconciliation(toRegister: toRegister, toCancel: toCancel)
    }

    /// The alert IDs a successful event-time start must sweep: the started
    /// event's OWN alert unconditionally — never left to the coverage
    /// predicate, whose `startDate < endDate` term is false for a zero-length
    /// event (reminders re-review m2) — plus every OTHER event whose start
    /// falls inside the started session's window (review finding I1: an alert
    /// for a meeting the running session already spans announces a session
    /// that can never separately start). An event starting AT or after the
    /// session's end keeps its alert: that heads-up can still come true.
    static func alertSweepIds(events: [CalendarEventProxy], started: CalendarEventProxy) -> [String] {
        var ids = [started.eventIdentifier]
        for event in events
        where event.eventIdentifier != started.eventIdentifier
            && event.startDate < started.endDate {
            ids.append(event.eventIdentifier)
        }
        return ids
    }

    /// The event whose session should start NOW: the first whose window
    /// contains this moment. D19 — an event that has not begun starts nothing
    /// at detection; its start is registered with the wall-clock machinery
    /// instead and the chokepoint runs when the window is live (this pass, a
    /// later foreground, or the ~15-minute background rescan).
    static func startCandidate(in events: [CalendarEventProxy], now: Date) -> CalendarEventProxy? {
        events.first { $0.startDate <= now && now < $0.endDate }
    }

    /// DeviceActivity's documented minimum interval length. An interval
    /// shorter than this is refused by the platform outright — which under
    /// D19's first cut meant a sub-15-minute meeting got NEITHER shield NOR
    /// session unless a rescan happened to land inside its short window
    /// (review I2; pre-D19 such events WERE covered, by the early start).
    static let minimumIntervalSeconds: TimeInterval = 15 * 60

    /// The interval end actually registered for an event: the event's own end,
    /// padded up to the platform minimum when the event is shorter (I2). The
    /// in-app session still sizes now → event.endDate — the padding widens
    /// only the extension-side monitoring window, and the padded interval's
    /// LATE end is inert by ownership arbitration: if a real session took the
    /// store, `intervalEndClears` refuses the mismatched name; if the session
    /// already ended, its own teardown emptied the store and removed the owner
    /// key, so the legacy clear hits an already-cleared store. The one real
    /// cost, accepted and bounded: with the app never opened, a short event's
    /// extension-applied shield holds until start + 15 minutes rather than the
    /// event's end.
    static func registeredIntervalEnd(for event: CalendarEventProxy) -> Date {
        max(event.endDate, event.startDate.addingTimeInterval(minimumIntervalSeconds))
    }

    /// Registers one event's wall-clock start with the DeviceActivityCenter —
    /// the identical Pattern-3 one-off shape `ShieldEnforcementService.
    /// makeSchedule` uses (full date components on both edges, repeats: false),
    /// with the end padded to the platform minimum for short events — see
    /// `registeredIntervalEnd`.
    ///
    /// A throw here (activity-count ceiling, malformed schedule) is logged and
    /// NOT fatal — the chokepoint start on the first rescan pass inside the
    /// event's window still covers the event, exactly as it covers a device
    /// that was off at the event's start.
    private func registerStart(for event: CalendarEventProxy) {
        let calendar = Calendar.current
        let components: Set<Calendar.Component> = [.era, .year, .month, .day, .hour, .minute, .second]
        let schedule = DeviceActivitySchedule(
            intervalStart: calendar.dateComponents(components, from: event.startDate),
            intervalEnd: calendar.dateComponents(components, from: Self.registeredIntervalEnd(for: event)),
            repeats: false
        )
        do {
            try activityCenter.startMonitoring(
                DeviceActivityName(rawValue: Self.startActivityName(for: event)),
                during: schedule
            )
        } catch {
            TitheLog.calendar.error("Calendar start registration failed for event start \(event.startDate, privacy: .public) — the shield will not engage until the first rescan inside the window: \(error.localizedDescription)")
        }
    }

    private func cancelRegisteredStarts(_ activityNames: [String]) {
        guard !activityNames.isEmpty else { return }
        activityCenter.stopMonitoring(activityNames.map { DeviceActivityName(rawValue: $0) })
    }

    /// Everything that happens once upcoming calendar events are KNOWN — the
    /// ingestion seam, split from `rescanIfEnabled` so tests can drive it with
    /// proxies (an unsaved EKEvent has a nil `eventIdentifier`, so the fetch
    /// itself cannot be faked through `EventStoreProtocol`). The fetch → ingest
    /// line in `rescanIfEnabled` stays review-only, same as the staging and
    /// trigger wiring before this split. `now` is injectable so tests can walk
    /// the event-time boundary with a fixed clock.
    ///
    /// D19 (founder, 2026-08-13): calendar sessions start AT THE EVENT TIME,
    /// not at detection. Detection now does three things and starts nothing:
    ///   1. stages the D16 10-minute heads-up (unchanged);
    ///   2. REGISTERS the event-time start with the same DeviceActivityCenter
    ///      machinery schedule-based sessions use — the monitor extension
    ///      engages the shield the moment the event begins;
    ///   3. runs the SessionService chokepoint only for an event whose window
    ///      CONTAINS this moment (this pass, a later foreground, or the
    ///      ~15-minute background rescan — the in-app session catches up to
    ///      the shield the way it always has for schedule windows).
    /// The early-start window is gone: a member no longer loses up to 15
    /// pre-event minutes to a session that began at detection, and the
    /// heads-up staged here is REAL on the happy path — it fires at T−10 and
    /// the event-time start is what consumes it (this resolves the reminders
    /// review's I4 structurally). A refusal at the event moment (priority
    /// lock) keeps today's semantics: dropped silently, retried next rescan,
    /// alert left pending as the notice that the session is waiting.
    func ingest(upcoming events: [CalendarEventProxy], now: Date = Date()) async {
        // D16: every upcoming event gets its 10-minute heads-up staged; alerts
        // for events that left the window are swept in the same call. Alerts
        // sync BEFORE the trigger so a successful start sweeps from the
        // freshly-reconciled set.
        reminderScheduler.syncCalendarSessionAlerts(events: events)

        // D19: reconcile the registered event-time starts against this pass's
        // upcoming set — register the new, sweep the deleted/moved.
        let reconciliation = Self.reconcileStarts(
            upcoming: events,
            registeredActivityNames: activityCenter.activities.map(\.rawValue),
            now: now
        )
        cancelRegisteredStarts(reconciliation.toCancel)
        for event in reconciliation.toRegister {
            registerStart(for: event)
        }

        // D19: only an event whose window contains this moment may start — and
        // only that event is staged as the pending one. Pre-D19 the FIRST
        // fetched event was staged (it was also the one triggered); post-D19
        // they diverge, and RedirectRecommendationEngine reads this key as
        // "current context", which a future event is not (review minor).
        guard let candidate = Self.startCandidate(in: events, now: now) else { return }

        if let data = try? JSONEncoder().encode(candidate) {
            AppGroup.defaults.set(data, forKey: AppGroup.Keys.calendarPendingEvent)
        }

        let started = await triggerIfAllowed(proxy: candidate, now: now)
        if started {
            // The session runs NOW through the candidate's end — shields are
            // up, so the covered heads-up alerts come down. The sweep keys off
            // the ACTUAL session window (now → candidate.endDate), the
            // candidate's own alert included unconditionally — see
            // `alertSweepIds`. A REFUSED start deliberately sweeps nothing:
            // that member's session has not started, and the heads-up is the
            // notice that it is waiting.
            for eventId in Self.alertSweepIds(events: events, started: candidate) {
                reminderScheduler.cancelCalendarAlert(eventId: eventId)
            }
        }
    }

    // MARK: - Priority Guard (CAL-03)

    /// Starts a session for the given event proxy. The priority lock lives in
    /// SessionService.startSession — the single arbiter for every entry point
    /// (§4B: one shared guard, never duplicated). A calendar trigger that
    /// arrives while any session is in flight is refused there and simply
    /// dropped here; the next rescan re-evaluates.
    ///
    /// Returns whether a session actually started, so `ingest` — which knows
    /// the FULL upcoming-event set — can sweep the D16 heads-up of every event
    /// the new session's window covers. The alert lifecycle lives in `ingest`,
    /// not here: this method sees one proxy and cannot judge coverage.
    @discardableResult
    func triggerIfAllowed(proxy: CalendarEventProxy, now: Date = Date()) async -> Bool {
        // D19: an event that has not begun starts nothing. Detection registers
        // its wall-clock start instead; this guard is the belt to ingest's
        // candidate-selection suspenders, so no future caller can resurrect
        // the start-at-detection behavior the founder retired.
        guard proxy.startDate <= now else { return false }

        // Duration runs from NOW to the event's end, not the event's own
        // length: the chokepoint can run minutes AFTER the event began (the
        // first rescan pass inside the window — foreground or the ~15-minute
        // background cadence), and a session sized to the event length would
        // outlive the meeting by exactly the lag. now → end covers the
        // remainder and no more.
        let durationMinutes = Int(proxy.endDate.timeIntervalSince(now) / 60)
        guard durationMinutes > 0 else { return false }

        // Read blocked apps from AppGroup — calendar sessions use the user's default app list
        guard let appsData = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
              let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: appsData) else {
            return false
        }

        // Register section T addendum 55: no hour begins on a stored path that is coming soon. The
        // staged event is left in place, as for any refused start, so the next rescan retries.
        guard LaunchAvailability.storedMethodMayStartAnHour() else {
            TitheLog.calendar.notice("Calendar start refused: the stored path is coming soon")
            return false
        }

        let started = sessionService?.startSession(
            durationMinutes: durationMinutes,
            activitySelection: selection,
            source: .calendar
        ) ?? false
        // Clear the staged event only on a successful start. A refused start
        // (priority lock) leaves it in place so the next rescan can retry;
        // clearing on success keeps stale event metadata out of the shared
        // container (it was previously written on every rescan and never removed).
        if started {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.calendarPendingEvent)
        }
        return started
    }

    // MARK: - Background Rescan (CAL-04)

    func scheduleNextRescan() {
        let request = BGAppRefreshTaskRequest(identifier: Self.rescanTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
        do {
            try taskScheduler.submit(request)
            needsRescanResubmit = false
        } catch {
            needsRescanResubmit = true
            TitheLog.calendar.error("BGTaskScheduler submit failed — calendar rescan chain broken until resubmit: \(error.localizedDescription)")
        }
    }

    // MARK: - Fetch Events

    /// Whether an event with this status may trigger a session. The Decision Log
    /// (§4B) requires cancelled and tentative events to be explicitly ignored —
    /// everything else triggers. Filtering FOR `.confirmed` (the old behavior)
    /// silently dropped `.none`, the status of most personal events with no
    /// invitees, so the feature never fired for typical users.
    static func shouldTrigger(status: EKEventStatus) -> Bool {
        status != .canceled && status != .tentative
    }

    /// EKEvent.title arrives as an implicitly-unwrapped optional, and a
    /// genuinely untitled event is real (not just a theoretical nil case) —
    /// this is the ONE place that raw value is read, so every display
    /// surface downstream (the sessionSetup calendar-suggestion card) gets a
    /// safe, non-blank subject rather than each guarding it separately.
    static func eventTitle(from rawTitle: String?) -> String {
        let trimmed = (rawTitle ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "An event" : trimmed
    }

    /// Events overlapping [now, now + `minutes`]. The 15-minute horizon is the
    /// DETECTION window (D19): an event found here gets its heads-up staged
    /// and its event-time start registered — the session itself starts when
    /// the event does, never at detection. EventKit's predicate matches by
    /// overlap, so an event already in progress is returned too; that is what
    /// lets the chokepoint start a late session for the remainder of a window
    /// the app slept through.
    private func fetchUpcomingEvents(within minutes: Int = 15) -> [CalendarEventProxy] {
        guard eventStore.authorizationStatusForEvents() == .fullAccess else { return [] }
        let selectedIDs = Set(AppGroup.defaults.stringArray(forKey: AppGroup.Keys.calendarSelectedIDs) ?? [])
        guard !selectedIDs.isEmpty else { return [] }

        let now = Date()
        let end = now.addingTimeInterval(Double(minutes * 60))
        let calendars = eventStore.calendars(for: .event).filter { selectedIDs.contains($0.calendarIdentifier) }
        guard !calendars.isEmpty else { return [] }

        let predicate = eventStore.predicateForEvents(withStart: now, end: end, calendars: calendars)
        return eventStore.events(matching: predicate)
            .filter { Self.shouldTrigger(status: $0.status) }
            .map {
                CalendarEventProxy(
                    eventIdentifier: $0.eventIdentifier,
                    calendarTitle: $0.calendar.title,
                    eventTitle: Self.eventTitle(from: $0.title),
                    startDate: $0.startDate,
                    endDate: $0.endDate
                )
            }
    }
}
