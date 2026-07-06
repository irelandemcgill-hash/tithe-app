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
}

extension EKEventStore: EventStoreProtocol {
    func authorizationStatusForEvents() -> EKAuthorizationStatus {
        EKEventStore.authorizationStatus(for: .event)
    }
}

// MARK: - BGTaskSchedulerProtocol

protocol BGTaskSchedulerProtocol {
    func submit(_ taskRequest: BGTaskRequest) throws
}

extension BGTaskScheduler: BGTaskSchedulerProtocol {}

// MARK: - CalendarService

@MainActor
final class CalendarService: ObservableObject {

    private let eventStore: EventStoreProtocol
    private weak var sessionService: SessionService?
    private var taskScheduler: BGTaskSchedulerProtocol

    static let rescanTaskIdentifier = "tithe.calendar.rescan"

    init(
        eventStore: EventStoreProtocol = EKEventStore(),
        sessionService: SessionService? = nil,
        taskScheduler: BGTaskSchedulerProtocol = BGTaskScheduler.shared
    ) {
        self.eventStore = eventStore
        self.sessionService = sessionService
        self.taskScheduler = taskScheduler
    }

    func configure(sessionService: SessionService) {
        self.sessionService = sessionService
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

    // MARK: - Rescan (CAL-02)

    func rescanIfEnabled() async {
        guard AppGroup.defaults.bool(forKey: AppGroup.Keys.calendarSyncEnabled) else { return }
        let events = fetchUpcomingEvents(within: 15)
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
        let durationMinutes = Int(proxy.endDate.timeIntervalSince(proxy.startDate) / 60)
        guard durationMinutes > 0 else { return }

        // Read blocked apps from AppGroup — calendar sessions use the user's default app list
        if let appsData = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData),
           let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: appsData) {
            sessionService?.startSession(
                durationMinutes: durationMinutes,
                activitySelection: selection,
                source: .calendar
            )
        }
    }

    // MARK: - Background Rescan (CAL-04)

    func scheduleNextRescan() {
        let request = BGAppRefreshTaskRequest(identifier: Self.rescanTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
        try? taskScheduler.submit(request)
    }

    // MARK: - Fetch Events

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
            .filter { $0.status == .confirmed }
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
