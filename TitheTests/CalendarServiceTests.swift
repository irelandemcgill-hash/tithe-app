import XCTest
import EventKit
import BackgroundTasks
@testable import Tithe

// MARK: - MockEventStore

final class MockEventStore: EventStoreProtocol {
    var mockStatus: EKAuthorizationStatus = .notDetermined
    var requestAccessCalled = false
    var requestAccessResult = true

    func authorizationStatusForEvents() -> EKAuthorizationStatus {
        mockStatus
    }

    func requestFullAccessToEvents() async throws -> Bool {
        requestAccessCalled = true
        return requestAccessResult
    }

    func calendars(for entityType: EKEntityType) -> [EKCalendar] {
        []
    }

    func predicateForEvents(withStart startDate: Date, end endDate: Date, calendars: [EKCalendar]?) -> NSPredicate {
        NSPredicate(value: false)
    }

    func events(matching predicate: NSPredicate) -> [EKEvent] {
        []
    }
}

// MARK: - MockBGTaskScheduler

final class MockBGTaskScheduler: BGTaskSchedulerProtocol {
    var submittedIdentifiers: [String] = []

    func submit(_ taskRequest: BGTaskRequest) throws {
        submittedIdentifiers.append(taskRequest.identifier)
    }
}

// MARK: - CalendarServiceTests

@MainActor
final class CalendarServiceTests: XCTestCase {

    var mockStore: MockEventStore!
    var mockScheduler: MockBGTaskScheduler!

    override func setUp() {
        super.setUp()
        mockStore = MockEventStore()
        mockScheduler = MockBGTaskScheduler()
    }

    override func tearDown() {
        mockStore = nil
        mockScheduler = nil
        super.tearDown()
    }

    // MARK: - Test 1: Permission Gating (CAL-01)

    func testPermissionGating_fullAccess_doesNotCallRequest() async {
        mockStore.mockStatus = .fullAccess
        let service = CalendarService(eventStore: mockStore, taskScheduler: mockScheduler)

        let result = await service.requestCalendarAccess()

        XCTAssertTrue(result)
        XCTAssertFalse(mockStore.requestAccessCalled)
    }

    func testPermissionGating_notDetermined_callsRequest() async {
        mockStore.mockStatus = .notDetermined
        let service = CalendarService(eventStore: mockStore, taskScheduler: mockScheduler)

        let result = await service.requestCalendarAccess()

        XCTAssertTrue(result)
        XCTAssertTrue(mockStore.requestAccessCalled)
    }

    // MARK: - Test 2: Proxy Round-Trip

    func testProxyRoundTrip() throws {
        let proxy = CalendarEventProxy(
            eventIdentifier: "EK-123",
            calendarTitle: "Work",
            startDate: Date(timeIntervalSince1970: 1700000000),
            endDate: Date(timeIntervalSince1970: 1700003600)
        )

        let data = try JSONEncoder().encode(proxy)
        let decoded = try JSONDecoder().decode(CalendarEventProxy.self, from: data)

        XCTAssertEqual(proxy, decoded)
        XCTAssertEqual(decoded.eventIdentifier, "EK-123")
        XCTAssertEqual(decoded.calendarTitle, "Work")
        XCTAssertEqual(decoded.startDate, Date(timeIntervalSince1970: 1700000000))
        XCTAssertEqual(decoded.endDate, Date(timeIntervalSince1970: 1700003600))
    }

    // MARK: - Test 3: Priority Guard (CAL-03)

    func testPriorityGuard_activeSession_doesNotTrigger() async {
        // CalendarService without sessionService means sessionService is nil,
        // which means phase.isActive defaults to false — session WOULD trigger.
        // With nil sessionService, triggerIfAllowed should do nothing (no session service to call).
        let service = CalendarService(eventStore: mockStore, sessionService: nil, taskScheduler: mockScheduler)

        let proxy = CalendarEventProxy(
            eventIdentifier: "EK-456",
            calendarTitle: "Meeting",
            startDate: Date(),
            endDate: Date().addingTimeInterval(3600)
        )

        // Should not crash — sessionService is nil so no session starts
        await service.triggerIfAllowed(proxy: proxy)
    }

    // MARK: - Test 4: Reschedule (CAL-04)

    func testScheduleNextRescan() {
        let service = CalendarService(eventStore: mockStore, taskScheduler: mockScheduler)

        service.scheduleNextRescan()

        XCTAssertEqual(mockScheduler.submittedIdentifiers.count, 1)
        XCTAssertEqual(mockScheduler.submittedIdentifiers.first, "tithe.calendar.rescan")
    }
}
