import EventKit
import BackgroundTasks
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

    static let rescanTaskIdentifier = "tithe.calendar.rescan"

    /// Set when a BGTaskScheduler submit throws. One swallowed failure used to
    /// break the 15-minute rescan chain until relaunch; rescanIfEnabled (which
    /// runs on every foreground pass) retries the submit while this is set.
    private var needsRescanResubmit = false

    init(
        eventStore: EventStoreProtocol = EKEventStore(),
        sessionService: SessionService? = nil,
        taskScheduler: BGTaskSchedulerProtocol = BGTaskScheduler.shared,
        reminderScheduler: SessionReminderScheduling = NotificationService.shared
    ) {
        self.eventStore = eventStore
        self.sessionService = sessionService
        self.taskScheduler = taskScheduler
        self.reminderScheduler = reminderScheduler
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
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.calendarSyncEnabled)
        return .denied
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

    /// Everything that happens once upcoming calendar events are KNOWN — the
    /// ingestion seam, split from `rescanIfEnabled` so tests can drive it with
    /// proxies (an unsaved EKEvent has a nil `eventIdentifier`, so the fetch
    /// itself cannot be faked through `EventStoreProtocol`). The fetch → ingest
    /// line in `rescanIfEnabled` stays review-only, same as the staging and
    /// trigger wiring before this split.
    ///
    /// Order matters: alerts sync BEFORE the trigger, and a successful start
    /// cancels its own event's alert inside `triggerIfAllowed` — see the
    /// timing caveat on `NotificationService.scheduleCalendarAlert`.
    func ingest(upcoming events: [CalendarEventProxy]) async {
        // D16: every upcoming event gets its 10-minute heads-up staged; alerts
        // for events that left the window are swept in the same call.
        reminderScheduler.syncCalendarSessionAlerts(events: events)

        guard let first = events.first else { return }

        if let data = try? JSONEncoder().encode(first) {
            AppGroup.defaults.set(data, forKey: AppGroup.Keys.calendarPendingEvent)
        }

        await triggerIfAllowed(proxy: first)
    }

    // MARK: - Priority Guard (CAL-03)

    /// Starts a session for the given event proxy. The priority lock lives in
    /// SessionService.startSession — the single arbiter for every entry point
    /// (§4B: one shared guard, never duplicated). A calendar trigger that
    /// arrives while any session is in flight is refused there and simply
    /// dropped here; the next rescan re-evaluates.
    func triggerIfAllowed(proxy: CalendarEventProxy) async {
        // Duration runs from NOW to the event's end, not the event's own length:
        // the rescan can fire up to 15 minutes before the event starts, and a
        // session sized to the event length would end before the meeting does.
        let durationMinutes = Int(proxy.endDate.timeIntervalSinceNow / 60)
        guard durationMinutes > 0 else { return }

        // Read blocked apps from AppGroup — calendar sessions use the user's default app list
        if let appsData = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
           let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: appsData) {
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
                // The session is running NOW — shields are up. A pending D16
                // heads-up claiming the session "starts in 10 minutes" would be
                // false the moment it fired, so a successful start takes the
                // event's alert with it. A REFUSED start deliberately leaves the
                // alert pending: that member's session has not started, and the
                // heads-up is the notice that the calendar session is waiting.
                reminderScheduler.cancelCalendarAlert(eventId: proxy.eventIdentifier)
            }
        }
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
                    startDate: $0.startDate,
                    endDate: $0.endDate
                )
            }
    }
}
