import XCTest
import EventKit
import FamilyControls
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

    var sourceDescriptorsToReturn: [CalendarSourceDescriptor] = []

    func sourceDescriptors() -> [CalendarSourceDescriptor] {
        sourceDescriptorsToReturn
    }
}

// MARK: - MockBGTaskScheduler

final class MockBGTaskScheduler: BGTaskSchedulerProtocol {
    var submittedIdentifiers: [String] = []
    var submittedRequests: [BGTaskRequest] = []

    func submit(_ taskRequest: BGTaskRequest) throws {
        submittedIdentifiers.append(taskRequest.identifier)
        submittedRequests.append(taskRequest)
    }
}

// MARK: - MockReminderScheduler

final class MockReminderScheduler: SessionReminderScheduling {
    private(set) var syncedEventLists: [[CalendarEventProxy]] = []
    private(set) var cancelledEventIds: [String] = []

    func syncCalendarSessionAlerts(events: [CalendarEventProxy]) {
        syncedEventLists.append(events)
    }

    func cancelCalendarAlert(eventId: String) {
        cancelledEventIds.append(eventId)
    }
}

// MARK: - CalendarServiceTests

@MainActor
final class CalendarServiceTests: XCTestCase {

    var mockStore: MockEventStore!
    var mockScheduler: MockBGTaskScheduler!

    override func setUp() {
        super.setUp()
        clearAppGroupSessionKeys()
        // `startSession` refuses outright when onboarding is incomplete (the
        // build-28 chokepoint invariant). Every trigger test below describes a
        // member past onboarding — without this, the two that assert a session
        // STARTS would fail, and worse, the two that assert a REFUSAL would pass
        // for the wrong reason and stop testing what they were written for.
        // `testCalendarTriggerIsRefusedBeforeOnboardingIsComplete` clears it again.
        OnboardingStore().saveIsOnboardingComplete(true)
        mockStore = MockEventStore()
        mockScheduler = MockBGTaskScheduler()
    }

    override func tearDown() {
        clearAppGroupSessionKeys()
        mockStore = nil
        mockScheduler = nil
        super.tearDown()
    }

    /// The trigger tests drive a REAL SessionService, which writes wall-clock
    /// session state into the shared App Group — clear it on both sides so no
    /// test leaks an "active session" into its neighbors.
    private func clearAppGroupSessionKeys() {
        let keys = [
            AppGroup.Keys.sessionScheduledEnd,
            AppGroup.Keys.sessionStartedAt,
            AppGroup.Keys.sessionActiveTargetSeconds,
            AppGroup.Keys.sessionActiveAppNames,
            AppGroup.Keys.sessionActiveSource,
            AppGroup.Keys.sessionIsActive,
            AppGroup.Keys.blockedAppsData,
            AppGroup.Keys.calendarPendingEvent,
            // The chokepoint gate reads this. Cleared on both sides so a
            // neighbour suite inherits the honest default (absent == false).
            AppGroup.Keys.isOnboardingComplete,
        ]
        for key in keys {
            AppGroup.defaults.removeObject(forKey: key)
        }
    }

    /// Writes a valid encoded FamilyActivitySelection where triggerIfAllowed reads it.
    private func stageBlockedApps() throws {
        let data = try JSONEncoder().encode(FamilyActivitySelection())
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.blockedAppsData)
    }

    private func makeProxy(startingIn startOffset: TimeInterval, endingIn endOffset: TimeInterval) -> CalendarEventProxy {
        CalendarEventProxy(
            eventIdentifier: "EK-TEST",
            calendarTitle: "Work",
            startDate: Date().addingTimeInterval(startOffset),
            endDate: Date().addingTimeInterval(endOffset)
        )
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

    // MARK: - Test 1b: Denied-permission recovery — the sync flag never persists ON without access

    func testEnableCalendarSync_granted_persistsEnabled() async {
        mockStore.mockStatus = .fullAccess
        let service = CalendarService(eventStore: mockStore, taskScheduler: mockScheduler)

        let result = await service.enableCalendarSync()

        XCTAssertEqual(result, .enabled)
        XCTAssertTrue(AppGroup.defaults.bool(forKey: AppGroup.Keys.calendarSyncEnabled))
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.calendarSyncEnabled)
    }

    func testEnableCalendarSync_denied_persistsDisabled() async {
        mockStore.mockStatus = .denied
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.calendarSyncEnabled)
        let service = CalendarService(eventStore: mockStore, taskScheduler: mockScheduler)

        let result = await service.enableCalendarSync()

        XCTAssertEqual(result, .denied)
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.calendarSyncEnabled))
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.calendarSyncEnabled)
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

    func testPriorityGuard_activeSession_doesNotTrigger() async throws {
        // A REAL SessionService with a session in flight — the single §4B
        // priority lock in startSession must refuse the calendar trigger.
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        sessionService.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        XCTAssertTrue(sessionService.phase.isActive)
        let phaseBefore = sessionService.phase

        try stageBlockedApps()
        AppGroup.defaults.set(Data([0x7B, 0x7D]), forKey: AppGroup.Keys.calendarPendingEvent)

        let service = CalendarService(eventStore: mockStore, sessionService: sessionService, taskScheduler: mockScheduler)
        await service.triggerIfAllowed(proxy: makeProxy(startingIn: 300, endingIn: 3900))

        // The in-flight session is untouched — no second start.
        XCTAssertEqual(sessionService.phase, phaseBefore)
        XCTAssertEqual(sessionService.durationMinutes, 25)
        // A refused start leaves the staged event in place so the next rescan retries.
        XCTAssertNotNil(AppGroup.defaults.data(forKey: AppGroup.Keys.calendarPendingEvent))
    }

    func testPriorityGuard_idleSession_triggersWithCalendarSource() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        XCTAssertEqual(sessionService.phase, .idle)

        try stageBlockedApps()
        AppGroup.defaults.set(Data([0x7B, 0x7D]), forKey: AppGroup.Keys.calendarPendingEvent)

        let service = CalendarService(eventStore: mockStore, sessionService: sessionService, taskScheduler: mockScheduler)
        await service.triggerIfAllowed(proxy: makeProxy(startingIn: 0, endingIn: 1800))

        XCTAssertTrue(sessionService.phase.isActive)
        // Source recorded — the persisted active-session source is .calendar (§4B).
        XCTAssertEqual(
            AppGroup.defaults.string(forKey: AppGroup.Keys.sessionActiveSource),
            SessionSource.calendar.rawValue
        )
        // A successful start clears the staged event so stale metadata never lingers.
        XCTAssertNil(AppGroup.defaults.data(forKey: AppGroup.Keys.calendarPendingEvent))
    }

    // MARK: - Test 3c: The third door — a calendar trigger before onboarding

    /// The entry point the build-28 invariant did not reach on its first pass.
    ///
    /// `reconcile()`'s gate and `BlockedApps.persistedSelection`'s onboarding term
    /// cover the launch path, `SessionSetupView`, and the watch. They do not cover
    /// this one: `triggerIfAllowed` decodes `blockedAppsData` itself and gates only
    /// on `calendarSyncEnabled` — a key `OnboardingState.reset()` does not clear.
    /// So enable Calendar sync, delete the account, re-onboard, and foreground with
    /// a synced meeting inside 15 minutes: a real session with a real stake starts
    /// behind the onboarding screens, for a member who has agreed to nothing.
    ///
    /// The refusal is asserted through `triggerIfAllowed` rather than through
    /// `startSession` directly, because the door is the whole path — the decode,
    /// the source, and the caller's contract on the way back out.
    func testCalendarTriggerIsRefusedBeforeOnboardingIsComplete() async throws {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.isOnboardingComplete)
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())

        try stageBlockedApps()
        AppGroup.defaults.set(Data([0x7B, 0x7D]), forKey: AppGroup.Keys.calendarPendingEvent)

        let service = CalendarService(eventStore: mockStore, sessionService: sessionService, taskScheduler: mockScheduler)
        await service.triggerIfAllowed(proxy: makeProxy(startingIn: 0, endingIn: 1800))

        XCTAssertEqual(sessionService.phase, .idle,
                       "a meeting cannot start a session for someone who has not finished onboarding — the stake was never agreed to")
        XCTAssertEqual(sessionStore.recordedSessions.count, 0,
                       "nothing may reach the member's history from behind the onboarding screens")
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.sessionScheduledEnd),
                     "a refusal that still wrote the wall-clock keys would hand reconcile the exact debris this whole change exists to purge")
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.sessionActiveSource),
                     "no session started, so no source belongs on record")
        // The caller's contract, unchanged: a refused start leaves the staged event
        // in place and the next rescan re-evaluates. That is the same handling the
        // priority lock already gets — one refusal per rescan pass, no retry loop
        // inside it, so a pre-onboarding member is not spun by this.
        XCTAssertNotNil(AppGroup.defaults.data(forKey: AppGroup.Keys.calendarPendingEvent),
                        "the refusal must look like every other refusal to CalendarService, or the staged event is silently lost")
    }

    /// The control. Without it, a `startSession` that refused unconditionally —
    /// the calendar feature dead outright — passes the test above.
    ///
    /// Deliberately identical to the refusal test except for the flag.
    func testTheSameCalendarTriggerStartsOnceOnboardingIsComplete() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())

        try stageBlockedApps()
        AppGroup.defaults.set(Data([0x7B, 0x7D]), forKey: AppGroup.Keys.calendarPendingEvent)

        let service = CalendarService(eventStore: mockStore, sessionService: sessionService, taskScheduler: mockScheduler)
        await service.triggerIfAllowed(proxy: makeProxy(startingIn: 0, endingIn: 1800))

        XCTAssertTrue(sessionService.phase.isActive,
                      "an onboarded member with calendar sync on is exactly who this feature is for — gating them out is a worse bug than the one it fixes")
        XCTAssertEqual(AppGroup.defaults.string(forKey: AppGroup.Keys.sessionActiveSource),
                       SessionSource.calendar.rawValue,
                       "the started session must still record that the calendar started it (§4B)")
        XCTAssertNil(AppGroup.defaults.data(forKey: AppGroup.Keys.calendarPendingEvent),
                     "a successful start still clears the staged event")
    }

    // MARK: - Test 3b: Session duration covers the event from NOW, not the event length

    func testTriggerDuration_futureStart_coversUntilEventEnd() async throws {
        // Event starts 10 min from now, ends 40 min from now. The session must
        // run ~40 minutes (now -> event end), not the 30-minute event length —
        // otherwise it ends before the meeting does.
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())

        try stageBlockedApps()

        let service = CalendarService(eventStore: mockStore, sessionService: sessionService, taskScheduler: mockScheduler)
        await service.triggerIfAllowed(proxy: makeProxy(startingIn: 10 * 60, endingIn: 40 * 60))

        XCTAssertTrue(sessionService.phase.isActive)
        // Rounded down from now -> endDate; allow one minute of slack for test runtime.
        XCTAssertTrue(
            (39...40).contains(sessionService.durationMinutes),
            "Expected ~40 min session, got \(sessionService.durationMinutes)"
        )
    }

    func testTriggerDuration_eventAlreadyEnded_doesNotStart() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())

        try stageBlockedApps()

        let service = CalendarService(eventStore: mockStore, sessionService: sessionService, taskScheduler: mockScheduler)
        await service.triggerIfAllowed(proxy: makeProxy(startingIn: -3600, endingIn: -60))

        XCTAssertEqual(sessionService.phase, .idle)
    }

    // MARK: - Test 3c: Event status filter — exclude cancelled/tentative, allow the rest

    func testShouldTrigger_confirmedAndNoneAllowed_canceledAndTentativeExcluded() {
        // .none is the status of most personal events with no invitees — filtering
        // FOR .confirmed silently dropped them and the feature never fired.
        XCTAssertTrue(CalendarService.shouldTrigger(status: .confirmed))
        XCTAssertTrue(CalendarService.shouldTrigger(status: .none))
        XCTAssertFalse(CalendarService.shouldTrigger(status: .canceled))
        XCTAssertFalse(CalendarService.shouldTrigger(status: .tentative))
    }

    // MARK: - Test 4: Reschedule (CAL-04)

    func testScheduleNextRescan() {
        let service = CalendarService(eventStore: mockStore, taskScheduler: mockScheduler)

        service.scheduleNextRescan()

        XCTAssertEqual(mockScheduler.submittedIdentifiers.count, 1)
        XCTAssertEqual(mockScheduler.submittedIdentifiers.first, "tithe.calendar.rescan")
    }

    func testScheduleNextRescan_earliestBeginDateIsFifteenMinutesOut() throws {
        let service = CalendarService(eventStore: mockStore, taskScheduler: mockScheduler)

        service.scheduleNextRescan()

        let request = try XCTUnwrap(mockScheduler.submittedRequests.first)
        let earliest = try XCTUnwrap(request.earliestBeginDate)
        XCTAssertEqual(
            earliest.timeIntervalSinceNow,
            15 * 60,
            accuracy: 5,
            "Rescan should be requested ~15 minutes out"
        )
    }

    // MARK: - Google source detection (build-14 QA finding #2)

    func testContainsGoogleSource_gmailTitledCalDAVSourceDetected() {
        let sources = [
            CalendarSourceDescriptor(title: "iCloud", isCalDAV: true),
            CalendarSourceDescriptor(title: "Gmail", isCalDAV: true)
        ]
        XCTAssertTrue(CalendarService.containsGoogleSource(sources))
    }

    func testContainsGoogleSource_googleTitleDetectedCaseInsensitively() {
        let sources = [CalendarSourceDescriptor(title: "google calendar", isCalDAV: true)]
        XCTAssertTrue(CalendarService.containsGoogleSource(sources))
    }

    func testContainsGoogleSource_iCloudAndYahooOnlyIsFalse() {
        let sources = [
            CalendarSourceDescriptor(title: "iCloud", isCalDAV: true),
            CalendarSourceDescriptor(title: "Yahoo!", isCalDAV: true),
            CalendarSourceDescriptor(title: "Other", isCalDAV: false)
        ]
        XCTAssertFalse(CalendarService.containsGoogleSource(sources))
    }

    func testContainsGoogleSource_nonCalDAVGoogleTitleIsFalse() {
        // A subscribed calendar someone titled "Google stuff" is not a
        // mounted Google account; the hint should still show.
        let sources = [CalendarSourceDescriptor(title: "Google stuff", isCalDAV: false)]
        XCTAssertFalse(CalendarService.containsGoogleSource(sources))
    }

    func testContainsGoogleSource_emptySourcesIsFalse() {
        XCTAssertFalse(CalendarService.containsGoogleSource([]))
    }

    func testHasGoogleSource_usesInjectedEventStoreDescriptors() {
        mockStore.sourceDescriptorsToReturn = [
            CalendarSourceDescriptor(title: "Gmail", isCalDAV: true)
        ]
        let service = CalendarService(eventStore: mockStore, taskScheduler: mockScheduler)
        XCTAssertTrue(service.hasGoogleSource())

        mockStore.sourceDescriptorsToReturn = []
        XCTAssertFalse(service.hasGoogleSource())
    }

    // MARK: - D16: the calendar path's 10-minute heads-up wiring
    //
    // `scheduleCalendarAlert` sat with zero callers since it was written; D16
    // wires it through `syncCalendarSessionAlerts` at event INGESTION. The
    // fetch itself cannot be faked (an unsaved EKEvent has a nil
    // eventIdentifier), so `ingest(upcoming:)` is the seam: rescan → ingest is
    // pinned through the empty-fetch rows below, ingest → alerts through the
    // proxy rows. The lead arithmetic, gate, dedup, and sweep live in
    // SessionReminderLeadTests against the notification center seam.

    func testRescanReachesTheAlertSyncWhenSyncIsEnabled() async {
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.calendarSyncEnabled)
        defer { AppGroup.defaults.removeObject(forKey: AppGroup.Keys.calendarSyncEnabled) }

        let reminders = MockReminderScheduler()
        let service = CalendarService(eventStore: mockStore, taskScheduler: mockScheduler, reminderScheduler: reminders)
        await service.rescanIfEnabled()

        // No calendar access in the mock, so the fetch is empty — the point is
        // that the rescan REACHED the sync (which also sweeps stale alerts on
        // an empty pass).
        XCTAssertEqual(reminders.syncedEventLists.count, 1,
                       "rescanIfEnabled must hand every pass to the alert sync — this is the D16 wiring")
        XCTAssertEqual(reminders.syncedEventLists.first, [])
    }

    /// Review finding I2: the Settings toggle wrote the flag directly and
    /// rescanIfEnabled returns before its sweep once the flag is off — so an
    /// alert staged up to 10 minutes earlier fired for a feature the member
    /// had just disabled, and nothing would ever clear it. The off-switch
    /// itself now sweeps (sync with the empty set; the empty pass's clearing
    /// EFFECT is pinned in SessionReminderLeadTests).
    func testDisablingCalendarSyncSweepsPendingAlerts() {
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.calendarSyncEnabled)
        defer { AppGroup.defaults.removeObject(forKey: AppGroup.Keys.calendarSyncEnabled) }

        let reminders = MockReminderScheduler()
        let service = CalendarService(eventStore: mockStore, taskScheduler: mockScheduler, reminderScheduler: reminders)
        service.disableCalendarSync()

        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.calendarSyncEnabled))
        XCTAssertEqual(reminders.syncedEventLists, [[]],
                       "turning sync off must take the staged heads-up alerts with it")
    }

    func testIngestSchedulesTheHeadsUpForUpcomingEvents() async {
        let reminders = MockReminderScheduler()
        let service = CalendarService(eventStore: mockStore, taskScheduler: mockScheduler, reminderScheduler: reminders)

        // No staged blocked-apps data, so no session starts and no covered-
        // window sweep runs — this test isolates the STAGING half of ingest.
        let a = makeProxy(startingIn: 12 * 60, endingIn: 42 * 60)
        let b = CalendarEventProxy(
            eventIdentifier: "EK-LATER",
            calendarTitle: "Work",
            startDate: Date().addingTimeInterval(14 * 60),
            endDate: Date().addingTimeInterval(44 * 60)
        )
        await service.ingest(upcoming: [a, b])

        XCTAssertEqual(reminders.syncedEventLists, [[a, b]],
                       "every upcoming event reaches the alert sync — not just the first one the trigger path consumes")
    }

    /// A successful calendar start sweeps the heads-up of EVERY event its
    /// session window covers — not just its own. Review finding I1: the first
    /// version cancelled only the trigger's event, so a second meeting
    /// starting mid-session had its alert fire while shielded, announcing a
    /// session that can never separately start (the running session already
    /// spans its window). An event starting at or after the session's end
    /// keeps its alert — that one can still come true.
    func testSuccessfulStartSweepsAlertsForEveryCoveredEvent() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        try stageBlockedApps()

        // Session window: now -> +10 min (the first event's end).
        let first = makeProxy(startingIn: 5 * 60, endingIn: 10 * 60)
        let covered = CalendarEventProxy(
            eventIdentifier: "EK-COVERED",
            calendarTitle: "Work",
            startDate: Date().addingTimeInterval(8 * 60),   // inside the window
            endDate: Date().addingTimeInterval(35 * 60)
        )
        let afterward = CalendarEventProxy(
            eventIdentifier: "EK-AFTERWARD",
            calendarTitle: "Work",
            startDate: Date().addingTimeInterval(12 * 60),  // after the session ends
            endDate: Date().addingTimeInterval(45 * 60)
        )

        let reminders = MockReminderScheduler()
        let service = CalendarService(
            eventStore: mockStore, sessionService: sessionService,
            taskScheduler: mockScheduler, reminderScheduler: reminders
        )
        await service.ingest(upcoming: [first, covered, afterward])

        XCTAssertTrue(sessionService.phase.isActive)
        XCTAssertEqual(reminders.cancelledEventIds.sorted(), ["EK-COVERED", "EK-TEST"],
                       "every event the running session covers loses its alert — and ONLY those")
        XCTAssertFalse(reminders.cancelledEventIds.contains("EK-AFTERWARD"),
                       "an event past the session's end keeps its heads-up — it can still come true")
    }

    /// The control: a REFUSED start (priority lock) leaves the alert pending —
    /// that member's calendar session has not started, and the heads-up is the
    /// notice that it is waiting.
    func testRefusedCalendarStartLeavesTheAlertPending() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        sessionService.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        XCTAssertTrue(sessionService.phase.isActive)
        try stageBlockedApps()

        let reminders = MockReminderScheduler()
        let service = CalendarService(
            eventStore: mockStore, sessionService: sessionService,
            taskScheduler: mockScheduler, reminderScheduler: reminders
        )
        await service.ingest(upcoming: [makeProxy(startingIn: 12 * 60, endingIn: 42 * 60)])

        XCTAssertTrue(reminders.cancelledEventIds.isEmpty,
                      "a refusal must not cancel the heads-up for a session that has not started")
    }
}
