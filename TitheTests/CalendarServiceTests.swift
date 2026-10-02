import XCTest
import EventKit
import DeviceActivity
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
    var mockCenter: MockDeviceActivityCenter!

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
        // Every construction below injects this: CalendarService's default
        // activity center is the REAL DeviceActivityCenter, resolved lazily
        // the first time the D19 registration path runs — which `ingest` and
        // `disableCalendarSync` both do, and the real center cannot be
        // instantiated in the test target (see DeviceActivityCenterProtocol).
        mockCenter = MockDeviceActivityCenter()
    }

    override func tearDown() {
        clearAppGroupSessionKeys()
        mockStore = nil
        mockScheduler = nil
        mockCenter = nil
        super.tearDown()
    }

    private func makeService(
        sessionService: SessionService? = nil,
        reminderScheduler: SessionReminderScheduling = MockReminderScheduler()
    ) -> CalendarService {
        CalendarService(
            eventStore: mockStore,
            sessionService: sessionService,
            taskScheduler: mockScheduler,
            reminderScheduler: reminderScheduler,
            activityCenter: self.mockCenter
        )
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
            AppGroup.Keys.selectedMethod,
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
        let service = makeService()

        let result = await service.requestCalendarAccess()

        XCTAssertTrue(result)
        XCTAssertFalse(mockStore.requestAccessCalled)
    }

    func testPermissionGating_notDetermined_callsRequest() async {
        mockStore.mockStatus = .notDetermined
        let service = makeService()

        let result = await service.requestCalendarAccess()

        XCTAssertTrue(result)
        XCTAssertTrue(mockStore.requestAccessCalled)
    }

    // MARK: - Test 1b: Denied-permission recovery — the sync flag never persists ON without access

    func testEnableCalendarSync_granted_persistsEnabled() async {
        mockStore.mockStatus = .fullAccess
        let service = makeService()

        let result = await service.enableCalendarSync()

        XCTAssertEqual(result, .enabled)
        XCTAssertTrue(AppGroup.defaults.bool(forKey: AppGroup.Keys.calendarSyncEnabled))
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.calendarSyncEnabled)
    }

    func testEnableCalendarSync_denied_persistsDisabled() async {
        mockStore.mockStatus = .denied
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.calendarSyncEnabled)
        let service = makeService()

        let result = await service.enableCalendarSync()

        XCTAssertEqual(result, .denied)
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.calendarSyncEnabled))
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.calendarSyncEnabled)
    }

    // MARK: - Test 2: Proxy Round-Trip

    func testProxyRoundTrip() throws {
        // calendarTitle/eventTitle deliberately DISTINCT (the container vs.
        // the scheduled item's own name) so a round-trip bug that collapses
        // or swaps the two fields would fail this pin rather than passing
        // silently on a fixture where they happened to match.
        let proxy = CalendarEventProxy(
            eventIdentifier: "EK-123",
            calendarTitle: "Work",
            eventTitle: "Deep Work",
            startDate: Date(timeIntervalSince1970: 1700000000),
            endDate: Date(timeIntervalSince1970: 1700003600)
        )

        let data = try JSONEncoder().encode(proxy)
        let decoded = try JSONDecoder().decode(CalendarEventProxy.self, from: data)

        XCTAssertEqual(proxy, decoded)
        XCTAssertEqual(decoded.eventIdentifier, "EK-123")
        XCTAssertEqual(decoded.calendarTitle, "Work")
        XCTAssertEqual(decoded.eventTitle, "Deep Work")
        XCTAssertEqual(decoded.startDate, Date(timeIntervalSince1970: 1700000000))
        XCTAssertEqual(decoded.endDate, Date(timeIntervalSince1970: 1700003600))
    }

    // MARK: - Test 2b: `eventTitle(from:)` — the EKEvent.title fallback (fix lane)
    //
    // `CalendarService.fetchUpcomingEvents` reads `EKEvent.title` (an
    // implicitly-unwrapped optional; genuinely untitled events exist) through
    // this pure helper so the fallback is pinned once, independent of a real
    // EKEventStore/EKEvent (which `MockEventStore` cannot fabricate — see its
    // `events(matching:)` always returning `[]`).

    func testEventTitleReturnsTheRealTitleWhenPresent() {
        XCTAssertEqual(CalendarService.eventTitle(from: "Deep Work"), "Deep Work")
    }

    func testEventTitleFallsBackForNilOrBlankTitles() {
        XCTAssertEqual(CalendarService.eventTitle(from: nil), "An event")
        XCTAssertEqual(CalendarService.eventTitle(from: ""), "An event")
        XCTAssertEqual(CalendarService.eventTitle(from: "   "), "An event")
    }

    // MARK: - Test 3: Priority Guard (CAL-03)

    func testPriorityGuard_activeSession_doesNotTrigger() async throws {
        // A REAL SessionService with a session in flight — the single §4B
        // priority lock in startSession must refuse the calendar trigger.
        // The event is IN ITS WINDOW (started a minute ago): under D19 a
        // future-start event never reaches the lock at all, so an in-window
        // proxy is what keeps this test about the lock and not the gate.
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        sessionService.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        XCTAssertTrue(sessionService.phase.isActive)
        let phaseBefore = sessionService.phase

        try stageBlockedApps()
        AppGroup.defaults.set(Data([0x7B, 0x7D]), forKey: AppGroup.Keys.calendarPendingEvent)

        let service = makeService(sessionService: sessionService)
        await service.triggerIfAllowed(proxy: makeProxy(startingIn: -60, endingIn: 3600))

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

        let service = makeService(sessionService: sessionService)
        await service.triggerIfAllowed(proxy: makeProxy(startingIn: -1, endingIn: 1800))

        XCTAssertTrue(sessionService.phase.isActive)
        // Source recorded — the persisted active-session source is .calendar (§4B).
        XCTAssertEqual(
            AppGroup.defaults.string(forKey: AppGroup.Keys.sessionActiveSource),
            SessionSource.calendar.rawValue
        )
        // A successful start clears the staged event so stale metadata never lingers.
        XCTAssertNil(AppGroup.defaults.data(forKey: AppGroup.Keys.calendarPendingEvent))
    }

    /// Register section T addendum 55. A calendar event that begins while the stored path is coming
    /// soon starts nothing, and the staged event stays for the next rescan.
    ///
    /// *** NAMED MUTANT `start-guard-calendar` (drop the guard in `triggerIfAllowed`): dies here. ***
    func testACalendarTriggerOnAComingSoonPathStartsNothing() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        XCTAssertEqual(sessionService.phase, .idle)
        try stageBlockedApps()
        AppGroup.defaults.set(Data([0x7B, 0x7D]), forKey: AppGroup.Keys.calendarPendingEvent)
        AppGroup.defaults.set(TitheMethod.cause.rawValue, forKey: AppGroup.Keys.selectedMethod)

        let service = makeService(sessionService: sessionService)
        let started = await service.triggerIfAllowed(proxy: makeProxy(startingIn: -1, endingIn: 1800))

        XCTAssertFalse(started)
        XCTAssertEqual(sessionService.phase, .idle, "no hour begins on a coming-soon path")
        XCTAssertNotNil(AppGroup.defaults.data(forKey: AppGroup.Keys.calendarPendingEvent), "the next rescan retries")
    }

    /// Register section T addendum 55, backstop (defense in depth). Routing is the primary gate; the
    /// shared commit body behind S3 refuses a stored coming-soon path on its own. Onboarding is
    /// complete (setUp), so only the guard separates this from a real start.
    ///
    /// *** NAMED MUTANT `backstop-removed` (the guard deleted from `SetupFlowView.commitAndStartSession`):
    /// dies here. ***
    func testTheCommitBodyRefusesAStoredComingSoonPathAndStartsNothing() throws {
        XCTAssertFalse(LaunchAvailability.philanthropy, "the launch constant is false: .cause is coming soon")
        try stageBlockedApps()
        AppGroup.defaults.set(TitheMethod.cause.rawValue, forKey: AppGroup.Keys.selectedMethod)
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        XCTAssertEqual(sessionService.phase, .idle)

        let started = SetupFlowView.commitAndStartSession(sessionService: sessionService)

        XCTAssertFalse(started)
        XCTAssertEqual(sessionService.phase, .idle, "nothing starts on a coming-soon path")
        XCTAssertEqual(sessionStore.recordedSessions.count, 0)
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.sessionActiveSource), "no source recorded")
        XCTAssertEqual(AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod), TitheMethod.cause.rawValue,
                       "the stored value is never rewritten")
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

        let service = makeService(sessionService: sessionService)
        await service.triggerIfAllowed(proxy: makeProxy(startingIn: -1, endingIn: 1800))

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

        let service = makeService(sessionService: sessionService)
        await service.triggerIfAllowed(proxy: makeProxy(startingIn: -1, endingIn: 1800))

        XCTAssertTrue(sessionService.phase.isActive,
                      "an onboarded member with calendar sync on is exactly who this feature is for — gating them out is a worse bug than the one it fixes")
        XCTAssertEqual(AppGroup.defaults.string(forKey: AppGroup.Keys.sessionActiveSource),
                       SessionSource.calendar.rawValue,
                       "the started session must still record that the calendar started it (§4B)")
        XCTAssertNil(AppGroup.defaults.data(forKey: AppGroup.Keys.calendarPendingEvent),
                     "a successful start still clears the staged event")
    }

    // MARK: - Test 3b: D19 — the trigger refuses an event that has not begun,
    // and a late start covers only the REMAINDER of the window

    /// D19's belt at the trigger itself: an event 10 minutes out starts
    /// NOTHING, however the trigger is reached. This is the assertion that
    /// dies if start-at-detection ever returns through this door.
    func testTriggerRefusesAnEventThatHasNotBegun() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())

        try stageBlockedApps()

        let service = makeService(sessionService: sessionService)
        let started = await service.triggerIfAllowed(proxy: makeProxy(startingIn: 10 * 60, endingIn: 40 * 60))

        XCTAssertFalse(started, "D19: calendar sessions start at the event time, never at detection")
        XCTAssertEqual(sessionService.phase, .idle,
                       "an event that has not begun must leave the state machine untouched")
        XCTAssertNil(AppGroup.defaults.string(forKey: AppGroup.Keys.sessionActiveSource))
    }

    /// The chokepoint can run minutes after the event began (the first rescan
    /// pass inside the window). The session covers now -> event end — the
    /// REMAINDER — not the event's own length, or it would outlive the meeting
    /// by exactly the lag.
    func testTriggerDuration_lateStart_coversTheRemainderOfTheWindow() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())

        try stageBlockedApps()

        // A 40-minute event, joined 10 minutes in: ~30 minutes remain.
        let service = makeService(sessionService: sessionService)
        await service.triggerIfAllowed(proxy: makeProxy(startingIn: -10 * 60, endingIn: 30 * 60))

        XCTAssertTrue(sessionService.phase.isActive)
        // Rounded down from now -> endDate; allow one minute of slack for test runtime.
        XCTAssertTrue(
            (29...30).contains(sessionService.durationMinutes),
            "Expected ~30 min session (the remainder), got \(sessionService.durationMinutes)"
        )
    }

    func testTriggerDuration_eventAlreadyEnded_doesNotStart() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())

        try stageBlockedApps()

        let service = makeService(sessionService: sessionService)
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
        let service = makeService()

        service.scheduleNextRescan()

        XCTAssertEqual(mockScheduler.submittedIdentifiers.count, 1)
        XCTAssertEqual(mockScheduler.submittedIdentifiers.first, "tithe.calendar.rescan")
    }

    func testScheduleNextRescan_earliestBeginDateIsFifteenMinutesOut() throws {
        let service = makeService()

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
        let service = makeService()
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
        let service = makeService(reminderScheduler: reminders)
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
        let service = makeService(reminderScheduler: reminders)
        service.disableCalendarSync()

        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.calendarSyncEnabled))
        XCTAssertEqual(reminders.syncedEventLists, [[]],
                       "turning sync off must take the staged heads-up alerts with it")
    }

    func testIngestSchedulesTheHeadsUpForUpcomingEvents() async {
        let reminders = MockReminderScheduler()
        let service = makeService(reminderScheduler: reminders)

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
    ///
    /// D19: the started event is IN ITS WINDOW (a minute in) — under
    /// event-time starts that is the only shape a successful start can have,
    /// and the sweep keys off the ACTUAL session window (now -> its end).
    func testSuccessfulStartSweepsAlertsForEveryCoveredEvent() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        try stageBlockedApps()

        // Session window: now -> +10 min (the first event's end).
        let first = makeProxy(startingIn: -60, endingIn: 10 * 60)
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
        let service = makeService(sessionService: sessionService, reminderScheduler: reminders)
        await service.ingest(upcoming: [first, covered, afterward])

        XCTAssertTrue(sessionService.phase.isActive)
        XCTAssertEqual(reminders.cancelledEventIds.sorted(), ["EK-COVERED", "EK-TEST"],
                       "every event the running session covers loses its alert — and ONLY those")
        XCTAssertFalse(reminders.cancelledEventIds.contains("EK-AFTERWARD"),
                       "an event past the session's end keeps its heads-up — it can still come true")
    }

    /// The control: a REFUSED start (priority lock) leaves the alert pending —
    /// that member's calendar session has not started, and the heads-up is the
    /// notice that it is waiting. The event is in its window, so the D19 gate
    /// is satisfied and the refusal is the LOCK's — the same semantics a
    /// refusal had before D19, documented as unchanged.
    func testRefusedCalendarStartLeavesTheAlertPending() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        sessionService.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        XCTAssertTrue(sessionService.phase.isActive)
        try stageBlockedApps()

        let reminders = MockReminderScheduler()
        let service = makeService(sessionService: sessionService, reminderScheduler: reminders)
        await service.ingest(upcoming: [makeProxy(startingIn: -60, endingIn: 42 * 60)])

        XCTAssertTrue(reminders.cancelledEventIds.isEmpty,
                      "a refusal must not cancel the heads-up for a session that has not started")
    }

    // MARK: - D19: calendar sessions start AT THE EVENT TIME (founder, 2026-08-13)
    //
    // The consequence-timing ruling: detection stages the D16 heads-up and
    // REGISTERS the event-time start with the same DeviceActivityCenter
    // machinery schedule-based sessions ride; no session starts at detection,
    // so a member no longer loses up to 15 pre-event minutes. The chokepoint
    // runs when the window is live; the extension engages the shield at the
    // event's start regardless.

    /// (a) Detection starts nothing. This test dies if start-at-detection
    /// returns through `ingest` — the exact behavior D19 retires.
    func testDetectionDoesNotStartASessionForAFutureEvent() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        try stageBlockedApps()

        let service = makeService(sessionService: sessionService)
        await service.ingest(upcoming: [makeProxy(startingIn: 5 * 60, endingIn: 35 * 60)])

        XCTAssertEqual(sessionService.phase, .idle,
                       "D19: a session that begins at detection charges the member up to 15 minutes early")
        XCTAssertEqual(sessionStore.recordedSessions.count, 0)
        // The start is REGISTERED instead — the wall-clock machinery owns it now.
        XCTAssertEqual(mockCenter.activities.count, 1,
                       "detection must hand the start to the DeviceActivityCenter machinery")
        XCTAssertTrue(mockCenter.activities[0].rawValue.hasPrefix(CalendarService.startActivityPrefix))
        // Review minor: the pending-event key is CURRENT context (Redirect-
        // RecommendationEngine consumes it) — a future event is not current,
        // so a detection-only pass stages nothing there.
        XCTAssertNil(AppGroup.defaults.data(forKey: AppGroup.Keys.calendarPendingEvent),
                     "post-D19 the staged pending event is the start CANDIDATE, never a merely-detected future event")
    }

    /// (b) At the event time the SAME ingest pass starts the session through
    /// the normal chokepoint — priority lock, onboarding gate, usable
    /// selection all apply because the start IS startSession. The clock is
    /// injected, so the boundary is walked deterministically.
    func testIngestStartsTheSessionThroughTheChokepointOnceTheEventBegins() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        try stageBlockedApps()

        let now = Date()
        let event = CalendarEventProxy(
            eventIdentifier: "EK-AT-TIME",
            calendarTitle: "Work",
            startDate: now.addingTimeInterval(-1),
            endDate: now.addingTimeInterval(30 * 60)
        )

        let service = makeService(sessionService: sessionService)
        await service.ingest(upcoming: [event], now: now)

        XCTAssertTrue(sessionService.phase.isActive,
                      "the registered start must fire the normal chokepoint once the window is live")
        XCTAssertEqual(
            AppGroup.defaults.string(forKey: AppGroup.Keys.sessionActiveSource),
            SessionSource.calendar.rawValue,
            "the session must carry the chokepoint's own source record — proof the start went through startSession, not around it"
        )
    }

    /// (c) A deleted event takes its registered start with it — the same
    /// lifecycle its D16 alert follows (cancel on rescan, stable identifier).
    func testADeletedEventCancelsItsRegisteredStart() async {
        let service = makeService()
        let event = makeProxy(startingIn: 5 * 60, endingIn: 35 * 60)

        await service.ingest(upcoming: [event])
        XCTAssertEqual(mockCenter.activities.count, 1)

        // Next rescan: the meeting is gone from the calendar.
        await service.ingest(upcoming: [])
        XCTAssertTrue(mockCenter.activities.isEmpty,
                      "a deleted meeting must take its registered start with it — or a phantom shield engages at the old start time")
    }

    /// A moved event re-registers under its NEW start time; the old
    /// registration is swept in the same pass. Also pins dedup: re-ingesting
    /// the SAME event registers nothing twice.
    func testAMovedEventReRegistersItsStartAndAnUnmovedOneDoesNotStack() async {
        let service = makeService()
        let original = makeProxy(startingIn: 5 * 60, endingIn: 35 * 60)

        await service.ingest(upcoming: [original])
        await service.ingest(upcoming: [original])
        XCTAssertEqual(mockCenter.activities.count, 1,
                       "an unmoved event on a second rescan must not stack a second registration")
        XCTAssertEqual(mockCenter.startMonitoringCallCount, 1,
                       "dedup happens at reconcile, not by replace-churn at the center")
        let originalName = mockCenter.activities[0]

        let moved = CalendarEventProxy(
            eventIdentifier: original.eventIdentifier,
            calendarTitle: original.calendarTitle,
            startDate: original.startDate.addingTimeInterval(4 * 60),
            endDate: original.endDate.addingTimeInterval(4 * 60)
        )
        await service.ingest(upcoming: [moved])

        XCTAssertEqual(mockCenter.activities.count, 1)
        XCTAssertNotEqual(mockCenter.activities[0], originalName,
                          "a moved event's start must track the NEW time — the old registration is the stale one")
        let reRegistered = CalendarService.registeredStart(fromActivityName: mockCenter.activities[0].rawValue)
        XCTAssertEqual(
            reRegistered.map { Int($0.startDate.timeIntervalSince1970) },
            Int(moved.startDate.timeIntervalSince1970)
        )
    }

    /// (d, inherited m1) The rescan-no-op-when-sync-off pin, restored. The
    /// guard is correct; its pin was deleted alongside the bug-blessing test
    /// in the I2 closeout and nothing has held the line since.
    func testRescanIsANoOpWhenCalendarSyncIsOff() async {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.calendarSyncEnabled)

        let reminders = MockReminderScheduler()
        let service = makeService(reminderScheduler: reminders)
        await service.rescanIfEnabled()

        XCTAssertTrue(reminders.syncedEventLists.isEmpty,
                      "sync off: the rescan must not reach the alert sync — disableCalendarSync owns the off-side sweep")
        XCTAssertTrue(mockCenter.activities.isEmpty)
        XCTAssertEqual(mockCenter.stopMonitoringCallCount, 0,
                       "sync off: the rescan must not touch the registered starts either")
    }

    /// (e, inherited m2) The started event's OWN alert is swept
    /// unconditionally — never left to the coverage predicate, whose
    /// `startDate < endDate` term is false for a zero-length event. Pinned at
    /// the pure sweep so the zero-length edge is constructible.
    func testAlertSweepAlwaysIncludesTheStartedEventsOwnAlert() {
        let now = Date()
        let zeroLength = CalendarEventProxy(
            eventIdentifier: "EK-ZERO",
            calendarTitle: "Work",
            startDate: now,
            endDate: now
        )
        let atTheEnd = CalendarEventProxy(
            eventIdentifier: "EK-AT-END",
            calendarTitle: "Work",
            startDate: now,
            endDate: now.addingTimeInterval(1800)
        )

        XCTAssertEqual(
            CalendarService.alertSweepIds(events: [zeroLength], started: zeroLength),
            ["EK-ZERO"],
            "m2: the coverage predicate can never claim the zero-length event's own alert — the unconditional sweep must"
        )
        // The boundary the I1 test also pins, restated at the pure function:
        // an event starting AT the session's end keeps its alert.
        XCTAssertEqual(
            CalendarService.alertSweepIds(events: [zeroLength, atTheEnd], started: zeroLength),
            ["EK-ZERO"],
            "an event starting at the session's end can still come true — its heads-up survives"
        )
    }

    /// (f) The D19 point, as one scene: for a future event the heads-up is
    /// staged AND the start is registered, and NOTHING cancels the ping — the
    /// old start-at-detection sweep ate it on the happy path; now it fires at
    /// T−10 and the event-time start is what consumes it.
    func testHeadsUpAndEventTimeStartCoexistUntilTheEventBegins() async throws {
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        try stageBlockedApps()

        let reminders = MockReminderScheduler()
        let service = makeService(sessionService: sessionService, reminderScheduler: reminders)
        let event = makeProxy(startingIn: 12 * 60, endingIn: 42 * 60)
        await service.ingest(upcoming: [event])

        XCTAssertEqual(reminders.syncedEventLists, [[event]],
                       "the T−10 heads-up stages at detection, unchanged (D16)")
        XCTAssertTrue(reminders.cancelledEventIds.isEmpty,
                      "nothing may eat the ping before the event begins — the whole point of D19 is that it fires")
        XCTAssertEqual(mockCenter.activities.count, 1,
                       "the start rides the wall-clock machinery beside the staged ping")
        XCTAssertEqual(sessionService.phase, .idle)
    }

    /// The registered-start name round-trips through the parser — the
    /// reconcile's identity is (event, start time), and an event identifier
    /// containing dots (EventKit IDs routinely do) must survive.
    func testStartActivityNameRoundTrips() {
        let event = CalendarEventProxy(
            eventIdentifier: "x-apple.id:with.dots/AB-12",
            calendarTitle: "Work",
            startDate: Date(timeIntervalSince1970: 1_700_000_000),
            endDate: Date(timeIntervalSince1970: 1_700_003_600)
        )
        let name = CalendarService.startActivityName(for: event)
        XCTAssertTrue(name.hasPrefix(CalendarService.startActivityPrefix))

        let parsed = CalendarService.registeredStart(fromActivityName: name)
        XCTAssertEqual(parsed?.eventIdentifier, "x-apple.id:with.dots/AB-12")
        XCTAssertEqual(parsed?.startDate, Date(timeIntervalSince1970: 1_700_000_000))

        // Non-calendar activities parse nil — that is what scopes every sweep
        // to the calendar family and away from schedules and the session's
        // own monitor.
        XCTAssertNil(CalendarService.registeredStart(fromActivityName: "tithe.schedule.ABC"))
        XCTAssertNil(CalendarService.registeredStart(fromActivityName: "tithe.focus.session"))
        XCTAssertNil(CalendarService.registeredStart(fromActivityName: "tithe.calendar.session.notanumber"))
    }

    /// The reconcile's whole table in one pass: a future event with no
    /// registration registers; an unchanged registration is left alone (no
    /// churn); a registration whose event vanished cancels; foreign activity
    /// names are never touched; a zero-length event registers nothing.
    func testReconcileStartsTable() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let unchanged = CalendarEventProxy(
            eventIdentifier: "EK-KEEP", calendarTitle: "Work",
            startDate: now.addingTimeInterval(300), endDate: now.addingTimeInterval(1800)
        )
        let fresh = CalendarEventProxy(
            eventIdentifier: "EK-NEW", calendarTitle: "Work",
            startDate: now.addingTimeInterval(600), endDate: now.addingTimeInterval(2400)
        )
        let zeroLength = CalendarEventProxy(
            eventIdentifier: "EK-ZERO", calendarTitle: "Work",
            startDate: now.addingTimeInterval(600), endDate: now.addingTimeInterval(600)
        )
        let vanishedName = "\(CalendarService.startActivityPrefix)\(Int(now.timeIntervalSince1970) + 500).EK-GONE"

        let result = CalendarService.reconcileStarts(
            upcoming: [unchanged, fresh, zeroLength],
            registeredActivityNames: [
                CalendarService.startActivityName(for: unchanged),
                vanishedName,
                "tithe.schedule.SOME-UUID",      // never CalendarService's to touch
                "tithe.focus.session"
            ],
            now: now
        )

        XCTAssertEqual(result.toRegister, [fresh],
                       "only the genuinely new future event registers — no churn, no zero-length window")
        XCTAssertEqual(result.toCancel, [vanishedName],
                       "only the vanished FUTURE start cancels — and never a schedule or the session's own monitor")
    }

    /// The never-strand rule: a registered start whose moment has PASSED is
    /// never cancelled, even when its event has vanished from the fetch —
    /// stopping an interval that already began delivers no `intervalDidEnd`,
    /// which would leave its shields applied with nothing left to clear them
    /// (the audit-P1 stale-owner class). Its own interval end tears it down.
    func testReconcileNeverCancelsAStartThatHasAlreadyFired() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let firedName = "\(CalendarService.startActivityPrefix)\(Int(now.timeIntervalSince1970) - 60).EK-FIRED"

        let result = CalendarService.reconcileStarts(
            upcoming: [],
            registeredActivityNames: [firedName],
            now: now
        )

        XCTAssertTrue(result.toCancel.isEmpty,
                      "stopping a live interval strands its shields — the interval's own end is the only safe teardown")
        XCTAssertTrue(result.toRegister.isEmpty)
    }

    // MARK: - D19 closeout (review on 5d9a260): I1, I2, minors

    /// Review I1: a synced meeting inside a schedule's hours must not steal
    /// the shield from the schedule window. `sessionIsActive` is FALSE while a
    /// backgrounded schedule window shields (no in-app session exists), so the
    /// isActive-only deference let the calendar interval take `ownerActivity`
    /// at the meeting's start — and its end then ran clearAllSettings,
    /// dropping the member's schedule shields hours early with no signal to
    /// reopen the app. The predicate is the one the extension executes
    /// (shared source file — the extension target itself is unreachable from
    /// this suite).
    func testCalendarStartDefersToARunningSessionAndAScheduleOwnedShield() {
        // A running session always wins, whoever owns the store name.
        XCTAssertTrue(ShieldIntervalArbitration.calendarStartDefers(
            sessionIsActive: true, ownerActivity: nil))
        // THE I1 scenario: schedule window shielding, app backgrounded —
        // isActive false, owner is the schedule's activity. Defer, or the
        // calendar end steals the teardown.
        XCTAssertTrue(
            ShieldIntervalArbitration.calendarStartDefers(
                sessionIsActive: false,
                ownerActivity: "tithe.schedule.5D3C0A9E-0000-0000-0000-000000000000"
            ),
            "stolen-ownership scenario: the calendar interval must defer to a schedule-owned shield, or its end clears the schedule's shields early"
        )
        // No session, no owner: the calendar interval engages — that is D19's
        // whole point.
        XCTAssertFalse(ShieldIntervalArbitration.calendarStartDefers(
            sessionIsActive: false, ownerActivity: nil))
        // A stale focus-session owner with no active session is audit-P1
        // debris, not a live claim — engage.
        XCTAssertFalse(ShieldIntervalArbitration.calendarStartDefers(
            sessionIsActive: false, ownerActivity: "tithe.focus.session"))
        // Another calendar owner: engage (recorded judgment in the policy —
        // the longer window's own end governs; real sessions are the
        // chokepoint's business).
        XCTAssertFalse(ShieldIntervalArbitration.calendarStartDefers(
            sessionIsActive: false,
            ownerActivity: "tithe.calendar.session.1700000000.EK-OTHER"))
    }

    /// Review I2's interaction trace, pinned: the PADDED calendar interval's
    /// end fires AFTER the real session ended (session sized now → event end;
    /// interval padded to the platform minimum). At that moment the store is
    /// governed by ownership: a live session's or schedule's name refuses the
    /// mismatched calendar name; the calendar's own name may clear its own
    /// shields; a missing owner (the session's teardown already emptied the
    /// store and removed the key) falls to the legacy clear of an
    /// already-cleared store — benign, and pinned as the documented reality.
    func testAPaddedIntervalEndClearsNothingASessionOrScheduleOwns() {
        let paddedCalendarName = "tithe.calendar.session.1700000000.EK-SHORT"
        // Live session owns the store: the padded end must not touch it.
        XCTAssertFalse(ShieldIntervalArbitration.intervalEndClears(
            ownerActivity: "tithe.focus.session", endingActivity: paddedCalendarName))
        // Schedule window owns the store (the I1 pairing): same refusal.
        XCTAssertFalse(ShieldIntervalArbitration.intervalEndClears(
            ownerActivity: "tithe.schedule.5D3C0A9E-0000-0000-0000-000000000000",
            endingActivity: paddedCalendarName))
        // Its own shields (no session ever started): the padded end is the
        // legitimate teardown.
        XCTAssertTrue(ShieldIntervalArbitration.intervalEndClears(
            ownerActivity: paddedCalendarName, endingActivity: paddedCalendarName))
        // Owner already removed by the session's own teardown: legacy clear of
        // an emptied store.
        XCTAssertTrue(ShieldIntervalArbitration.intervalEndClears(
            ownerActivity: nil, endingActivity: paddedCalendarName))
    }

    /// Review I2: a sub-15-minute event registers an interval padded to the
    /// platform minimum (DeviceActivity refuses shorter — pre-padding, short
    /// events got neither shield nor dependable session, a coverage REGRESSION
    /// from the pre-D19 early start), while the in-app session still sizes
    /// now → the event's own end.
    func testAShortEventRegistersThePlatformMinimumButTheSessionEndsWithTheEvent() async throws {
        // The pure clamp: a 10-minute event pads to start + 15 min; a 30-minute
        // event keeps its own end.
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let short = CalendarEventProxy(
            eventIdentifier: "EK-SHORT", calendarTitle: "Standup",
            startDate: now, endDate: now.addingTimeInterval(10 * 60)
        )
        let long = CalendarEventProxy(
            eventIdentifier: "EK-LONG", calendarTitle: "Work",
            startDate: now, endDate: now.addingTimeInterval(30 * 60)
        )
        XCTAssertEqual(CalendarService.registeredIntervalEnd(for: short),
                       now.addingTimeInterval(15 * 60),
                       "a 10-minute event must register the 15-minute platform minimum")
        XCTAssertEqual(CalendarService.registeredIntervalEnd(for: long),
                       long.endDate,
                       "padding is a floor, never a stretch")

        // The registered schedule carries the padded end (through the real
        // registration path).
        let service = makeService()
        let futureShort = makeProxy(startingIn: 5 * 60, endingIn: 5 * 60 + 10 * 60)
        await service.ingest(upcoming: [futureShort])
        let registered = try XCTUnwrap(mockCenter.startMonitoringSchedules.last)
        let calendar = Calendar.current
        let components: Set<Calendar.Component> = [.era, .year, .month, .day, .hour, .minute, .second]
        XCTAssertEqual(
            registered.intervalEnd,
            calendar.dateComponents(components, from: CalendarService.registeredIntervalEnd(for: futureShort)),
            "the interval handed to the center must carry the padded end"
        )

        // And the SESSION is sized to the event's end, not the padding: a
        // 10-minute event joined one minute in runs ~9 minutes.
        let sessionStore = MockSessionStore()
        let sessionService = SessionService(store: sessionStore, notificationService: MockNotificationService())
        try stageBlockedApps()
        let inWindowShort = makeProxy(startingIn: -60, endingIn: 9 * 60)
        let started = await makeService(sessionService: sessionService).triggerIfAllowed(proxy: inWindowShort)
        XCTAssertTrue(started)
        XCTAssertTrue(
            (8...9).contains(sessionService.durationMinutes),
            "the session ends with the EVENT (expected ~9 min, got \(sessionService.durationMinutes)) — the padding widens only the extension's monitoring window"
        )
    }

    /// Review minor: a calendar-prefixed activity name that fails to parse is
    /// swept — only this code mints the prefix, so an unparseable name is
    /// debris no future pass could ever match or expire, i.e. a permanent
    /// registration leak. Foreign prefixes stay untouchable.
    func testReconcileSweepsMalformedCalendarPrefixedNames() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let malformedNoTimestamp = "tithe.calendar.session.notanumber"
        let malformedEmptyId = "tithe.calendar.session.1700000500."

        let result = CalendarService.reconcileStarts(
            upcoming: [],
            registeredActivityNames: [
                malformedNoTimestamp,
                malformedEmptyId,
                "tithe.schedule.SOME-UUID",  // foreign: never ours to sweep
                "tithe.focus.session"
            ],
            now: now
        )

        XCTAssertEqual(result.toCancel.sorted(), [malformedNoTimestamp, malformedEmptyId].sorted(),
                       "malformed calendar-prefixed names are ours and unexpirable — sweeping them is the only exit; foreign names stay untouched")
    }

    /// Turning calendar sync off sweeps the registered future starts the same
    /// way it sweeps the pending alerts (I2's discipline extended to D19) —
    /// and leaves a start whose moment has passed alone, per the never-strand
    /// rule.
    func testDisablingCalendarSyncCancelsRegisteredFutureStarts() async {
        let reminders = MockReminderScheduler()
        let service = makeService(reminderScheduler: reminders)

        // One future start via the real registration path…
        await service.ingest(upcoming: [makeProxy(startingIn: 5 * 60, endingIn: 35 * 60)])
        // …and one already-fired start planted directly at the center.
        let firedName = DeviceActivityName(
            rawValue: "\(CalendarService.startActivityPrefix)\(Int(Date().timeIntervalSince1970) - 60).EK-FIRED"
        )
        mockCenter.activities.append(firedName)

        service.disableCalendarSync()

        XCTAssertEqual(mockCenter.activities, [firedName],
                       "sync off must take the future starts with it and leave the live interval to its own end")
        XCTAssertEqual(reminders.syncedEventLists.last, [],
                       "the alert sweep and the start sweep are one lifecycle")
    }
}
