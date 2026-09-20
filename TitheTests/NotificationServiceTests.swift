import XCTest
import UserNotifications
import Combine
@testable import Tithe

// MARK: - NotificationServiceTests
//
// Tests for NotificationService upsell notification scheduling, covering:
//   - Copy content (PAY-04)
//   - Identity/progress framing requirements
//   - Scheduling guard behavior
//   - Notification identifier patterns
//
// Run with:
//   xcodebuild test -scheme Tithe -only-testing TitheTests/NotificationServiceTests

final class NotificationServiceTests: XCTestCase {

    // MARK: - Copy Existence Tests

    /// All 4 day 11-14 upsell copy strings must be defined and non-empty.
    func testUpsellNotificationCopyDefined() {
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.upsellDay11.isEmpty,
            "Day 11 upsell copy must be non-empty"
        )
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.upsellDay12.isEmpty,
            "Day 12 upsell copy must be non-empty"
        )
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.upsellDay13.isEmpty,
            "Day 13 upsell copy must be non-empty"
        )
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.upsellDay14.isEmpty,
            "Day 14 upsell copy must be non-empty"
        )
    }

    /// All 4 post-trial weekly copy strings must be defined and non-empty.
    func testPostTrialNotificationCopyDefined() {
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.postTrialWeek1.isEmpty,
            "Post-trial week 1 copy must be non-empty"
        )
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.postTrialWeek2.isEmpty,
            "Post-trial week 2 copy must be non-empty"
        )
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.postTrialWeek3.isEmpty,
            "Post-trial week 3 copy must be non-empty"
        )
        XCTAssertFalse(
            CopyBank.SubscriptionCopy.postTrialFinal.isEmpty,
            "Post-trial final copy must be non-empty"
        )
    }

    // MARK: - Copy Framing Tests

    /// Day 11-14 upsell copy must be identity-framed — no price mentions, no purchase CTAs.
    func testUpsellCopyIsIdentityFramed() {
        let upsellCopies = [
            CopyBank.SubscriptionCopy.upsellDay11,
            CopyBank.SubscriptionCopy.upsellDay12,
            CopyBank.SubscriptionCopy.upsellDay13,
            CopyBank.SubscriptionCopy.upsellDay14,
        ]
        let forbiddenTerms = ["$", "subscribe", "Subscribe", "price", "pay", "Pay", "purchase", "Purchase"]
        for copy in upsellCopies {
            for term in forbiddenTerms {
                XCTAssertFalse(
                    copy.contains(term),
                    "Upsell copy must be identity-framed. Found '\(term)' in: \"\(copy)\""
                )
            }
        }
    }

    /// Post-trial copy must be progress-framed — no price mentions or purchase CTAs.
    func testPostTrialCopyIsProgressFramed() {
        let postTrialCopies = [
            CopyBank.SubscriptionCopy.postTrialWeek1,
            CopyBank.SubscriptionCopy.postTrialWeek2,
            CopyBank.SubscriptionCopy.postTrialWeek3,
            CopyBank.SubscriptionCopy.postTrialFinal,
        ]
        let forbiddenTerms = ["$", "subscribe", "Subscribe", "price", "pay", "Pay", "purchase", "Purchase"]
        for copy in postTrialCopies {
            for term in forbiddenTerms {
                XCTAssertFalse(
                    copy.contains(term),
                    "Post-trial copy must be progress-framed. Found '\(term)' in: \"\(copy)\""
                )
            }
        }
    }

    /// The final post-trial message must be exactly "Your data is still here."
    func testPostTrialFinalMessage() {
        XCTAssertEqual(
            CopyBank.SubscriptionCopy.postTrialFinal,
            "Your data is still here.",
            "postTrialFinal must be exactly 'Your data is still here.'"
        )
    }

    // MARK: - Notification Identifier Tests

    /// Upsell notification identifiers must follow the "tithe.upsell.day{N}" pattern.
    func testUpsellNotificationIdentifierPattern() {
        let expectedIDs = [
            "tithe.upsell.day11",
            "tithe.upsell.day12",
            "tithe.upsell.day13",
            "tithe.upsell.day14",
        ]
        for id in expectedIDs {
            XCTAssertTrue(
                id.hasPrefix("tithe.upsell.day"),
                "Upsell ID '\(id)' must have prefix 'tithe.upsell.day'"
            )
        }
    }

    /// Post-trial notification identifiers must follow the "tithe.posttrial.week{N}" pattern.
    func testPostTrialNotificationIdentifierPattern() {
        let expectedIDs = [
            "tithe.posttrial.week1",
            "tithe.posttrial.week2",
            "tithe.posttrial.week3",
            "tithe.posttrial.week4",
        ]
        for id in expectedIDs {
            XCTAssertTrue(
                id.hasPrefix("tithe.posttrial.week"),
                "Post-trial ID '\(id)' must have prefix 'tithe.posttrial.week'"
            )
        }
    }

    // MARK: - Scheduling Guard Test

    /// When the App Group scheduling guard is set, scheduleTrialUpsellNotifications must not
    /// add new notifications. We verify this by checking pending count before and after.
    ///
    /// Note: UNUserNotificationCenter is asynchronous. This test uses an expectation to wait
    /// for getPendingNotificationRequests.
    func testSchedulingGuardPreventsDoubleSchedule() {
        let expectation = XCTestExpectation(description: "Guard prevents double schedule")
        let center = UNUserNotificationCenter.current()

        // Set the guard flag to true — as if notifications were already scheduled
        let defaults = UserDefaults(suiteName: AppGroup.suiteName)
        let originalValue = defaults?.bool(forKey: AppGroup.Keys.upsellNotificationsScheduled) ?? false
        defaults?.set(true, forKey: AppGroup.Keys.upsellNotificationsScheduled)

        // Get baseline pending count
        center.getPendingNotificationRequests { baseline in
            let baselineCount = baseline.filter { $0.identifier.hasPrefix("tithe.upsell.day") }.count

            // Call scheduling — guard should prevent adding anything
            let trialExpiry = Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date()
            NotificationService.shared.scheduleTrialUpsellNotifications(trialExpirationDate: trialExpiry)

            // Check pending count after — should be unchanged
            center.getPendingNotificationRequests { after in
                let afterCount = after.filter { $0.identifier.hasPrefix("tithe.upsell.day") }.count

                XCTAssertEqual(
                    baselineCount, afterCount,
                    "scheduleTrialUpsellNotifications must not add notifications when guard is set"
                )

                // Restore original state
                defaults?.set(originalValue, forKey: AppGroup.Keys.upsellNotificationsScheduled)
                expectation.fulfill()
            }
        }

        wait(for: [expectation], timeout: 5.0)
    }

    // MARK: - Silent-Failure Hunt #11 / #22 (2026-09-20)

    private var repoRoot: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    /// Hunt #11 and #22 (2026-09-20). `UNUserNotificationCenter.addRequest` called `add(request)`
    /// with no completion handler (`NotificationService.swift:40-42`), so a member who revoked
    /// notifications kept creating reminders that never scheduled and nothing — not even the log —
    /// ever said so; and the trial-upsell latch was set unconditionally, so a member who was never
    /// authorized latched "scheduled" forever and the app never tried again once notifications were
    /// actually granted. `RecordingNotificationCenter` does not exist in this file (the lane moved);
    /// the suite's own `FakeNotificationCenter` below is the existing test double — a plain
    /// add/reject boundary needs no OS entitlement to fake.
    /// *** NAMED MUTANT (notification-add-is-fire-and-forget) — drop the completion handler from
    ///     `UNUserNotificationCenter.addRequest`: dies on the first source assertion. ***
    /// *** NAMED MUTANT (trial-latch-set-unauthorised) — delete the `guard isAuthorized else {
    ///     return }` guard in `scheduleTrialUpsellNotifications`: dies on the latch assertion. ***
    /// CORRECTED 2026-09-20 (whole-plan review F6): this pin read raw source and never asserted
    /// the bare form's absence, so reverting to `add(request)` while leaving any comment quoting
    /// the handler (e.g. this doc comment's own text) kept it green. Now scanned comment-stripped
    /// (`RedesignSourceScan.codeOnly`) with a negative assertion for the fire-and-forget form.
    /// *** NAMED MUTANT (notification-add-bare-form-present) — add a second, bare `add(request)`
    ///     call beside the real one: dies on the negative assertion below. ***
    func test_notificationAddIsNeverFireAndForget() throws {
        let raw = try String(
            contentsOf: repoRoot.appendingPathComponent("Tithe/Services/NotificationService.swift"),
            encoding: .utf8
        )
        let code = RedesignSourceScan.codeOnly(raw)
        XCTAssertTrue(code.contains("add(request) { error in"),
                      "the completion handler is the only way to know a schedule was rejected")
        let callSites = code.components(separatedBy: "add(request)").dropFirst()
        XCTAssertGreaterThan(callSites.count, 0, "the premise: NotificationService calls add(request)")
        for afterCall in callSites {
            let nextNonWhitespace = afterCall.trimmingCharacters(in: .whitespacesAndNewlines).prefix(1)
            XCTAssertEqual(nextNonWhitespace, "{",
                           "a bare add(request), with no completion handler, is a schedule "
                           + "rejection nothing ever reports")
        }
    }

    // MARK: - Fix round 1, C1 (2026-09-20)
    //
    // Round 0 gated `scheduleTrialUpsellNotifications` on the CACHED `isAuthorized` flag, which is
    // written only inside `requestAuthorization()`'s completion (onboarding-only). This function's
    // single caller (`SubscriptionService.swift`, on first trial purchase) can fire in a LATER
    // launch than onboarding's, where the cache reads `false` — so round 0's guard meant these
    // reminders were NEVER scheduled for most members. The fix asks the OS directly, at call time,
    // through `NotificationCentering.currentAuthorizationStatus()`.
    //
    // WHO clears/sets the stored state and WHEN: `AppGroup.Keys.upsellNotificationsScheduled` is
    // set exactly once, only after the OS confirms authorization; an unauthorized attempt leaves
    // it unset so a later call (after a real grant) can still schedule.

    /// *** NAMED MUTANT (c1-cached-flag-again) — replace `Self.isEffectivelyAuthorized(status)`
    ///     with the cached `self.isAuthorized` (round 0's defect, reintroduced): dies on the first
    ///     assertion (a fresh `NotificationService` always starts with `isAuthorized == false`, so
    ///     nothing would ever be enqueued even though the stub reports the OS as authorized). ***
    func test_cachedFlagFalseButOSAuthorisedStillSchedulesAndLatches() async throws {
        let center = FakeNotificationCenter()
        center.stubbedAuthorizationStatus = .authorized
        let service = NotificationService(center: center)
        service.isAuthorized = false   // the stale cache round 0 gated on

        let defaults = try XCTUnwrap(UserDefaults(suiteName: AppGroup.suiteName))
        let hadLatch = defaults.bool(forKey: AppGroup.Keys.upsellNotificationsScheduled)
        defaults.removeObject(forKey: AppGroup.Keys.upsellNotificationsScheduled)
        defer {
            if hadLatch { defaults.set(true, forKey: AppGroup.Keys.upsellNotificationsScheduled) }
            else { defaults.removeObject(forKey: AppGroup.Keys.upsellNotificationsScheduled) }
        }

        await service.scheduleTrialUpsellNotifications(trialExpirationDate: Date().addingTimeInterval(86_400 * 14)).value

        XCTAssertEqual(center.addedIdentifiers.count, 4, "the OS says authorized right now — the stale cache must not block this")
        XCTAssertTrue(defaults.bool(forKey: AppGroup.Keys.upsellNotificationsScheduled), "the latch sets once something could actually fire")
        XCTAssertTrue(service.isAuthorized, "the live check also resyncs the cache while it's asking")
    }

    /// The OS denies: nothing is enqueued, and the latch is NOT set — a later grant must still be able to try.
    func test_osDeniedSchedulesNothingAndDoesNotLatch() async throws {
        let center = FakeNotificationCenter()
        center.stubbedAuthorizationStatus = .denied
        let service = NotificationService(center: center)
        service.isAuthorized = true   // even a stale TRUE cache must not override a live denial

        let defaults = try XCTUnwrap(UserDefaults(suiteName: AppGroup.suiteName))
        let hadLatch = defaults.bool(forKey: AppGroup.Keys.upsellNotificationsScheduled)
        defaults.removeObject(forKey: AppGroup.Keys.upsellNotificationsScheduled)
        defer {
            if hadLatch { defaults.set(true, forKey: AppGroup.Keys.upsellNotificationsScheduled) }
            else { defaults.removeObject(forKey: AppGroup.Keys.upsellNotificationsScheduled) }
        }

        await service.scheduleTrialUpsellNotifications(trialExpirationDate: Date().addingTimeInterval(86_400 * 14)).value

        XCTAssertTrue(center.addedIdentifiers.isEmpty, "not authorized: nothing is enqueued that the OS can only reject")
        XCTAssertFalse(defaults.bool(forKey: AppGroup.Keys.upsellNotificationsScheduled),
                       "the latch waits for a real authorisation before it claims 'scheduled'")
    }

    /// A later call, after a real grant, succeeds — the denied call above must not have
    /// permanently blocked it (the whole point of leaving the latch unset).
    func test_aLaterCallAfterAGrantSchedules() async throws {
        let center = FakeNotificationCenter()
        center.stubbedAuthorizationStatus = .denied
        let service = NotificationService(center: center)

        let defaults = try XCTUnwrap(UserDefaults(suiteName: AppGroup.suiteName))
        let hadLatch = defaults.bool(forKey: AppGroup.Keys.upsellNotificationsScheduled)
        defaults.removeObject(forKey: AppGroup.Keys.upsellNotificationsScheduled)
        defer {
            if hadLatch { defaults.set(true, forKey: AppGroup.Keys.upsellNotificationsScheduled) }
            else { defaults.removeObject(forKey: AppGroup.Keys.upsellNotificationsScheduled) }
        }

        await service.scheduleTrialUpsellNotifications(trialExpirationDate: Date().addingTimeInterval(86_400 * 14)).value
        XCTAssertTrue(center.addedIdentifiers.isEmpty, "premise: the first, denied call scheduled nothing")

        center.stubbedAuthorizationStatus = .authorized
        await service.scheduleTrialUpsellNotifications(trialExpirationDate: Date().addingTimeInterval(86_400 * 14)).value

        XCTAssertEqual(center.addedIdentifiers.count, 4, "the later call, after a real grant, schedules")
        XCTAssertTrue(defaults.bool(forKey: AppGroup.Keys.upsellNotificationsScheduled))
    }

    /// `refreshScheduledNotifications` (called on every scene-active foreground) is the other
    /// writer of `isAuthorized` outside an explicit `requestAuthorization()` call — it resyncs the
    /// cache from the OS every time, so other readers of the flag are never stale for longer than
    /// one foreground.
    func test_refreshScheduledNotificationsResyncsTheCachedFlagFromTheOS() async {
        let center = FakeNotificationCenter()
        center.stubbedAuthorizationStatus = .authorized
        let service = NotificationService(center: center)
        service.isAuthorized = false

        await service.refreshScheduledNotifications().value

        XCTAssertTrue(service.isAuthorized, "a foreground resync must pick up a real OS grant even though the cache started false")
    }

    /// F10 (whole-plan review, 2026-09-20). `isAuthorized` is `@Published` and was assigned on
    /// EVERY `.active` transition even when the OS answer had not changed, so every observer
    /// re-rendered on each foreground for no reason — `@Published` publishes on assignment, not
    /// on a value change.
    /// *** NAMED MUTANT (f10-unconditional-assign) — assign `isAuthorized` unconditionally again
    ///     (drop the equality guard): dies on the change-count assertion. ***
    func test_refreshScheduledNotificationsDoesNotRepublishAnUnchangedStatus() async {
        let center = FakeNotificationCenter()
        center.stubbedAuthorizationStatus = .authorized
        let service = NotificationService(center: center)
        await service.refreshScheduledNotifications().value   // primes isAuthorized = true

        var changeCount = 0
        let cancellable = service.$isAuthorized.dropFirst().sink { _ in changeCount += 1 }
        await service.refreshScheduledNotifications().value   // same status again
        cancellable.cancel()

        XCTAssertEqual(changeCount, 0, "no observer should re-render for an unchanged authorization status")
    }
}

// MARK: - FakeNotificationCenter

/// A `NotificationCentering` with the real center's replace-by-identifier
/// pending semantics, so dedup assertions test what UNUserNotificationCenter
/// would actually hold — not just what the service asked for.
final class FakeNotificationCenter: NotificationCentering {
    private(set) var pending: [String: UNNotificationRequest] = [:]
    /// Every add in order — distinguishes "replaced by identifier" from "never added twice".
    private(set) var addedIdentifiers: [String] = []
    private(set) var removedIdentifiers: [String] = []

    func addRequest(_ request: UNNotificationRequest) {
        pending[request.identifier] = request
        addedIdentifiers.append(request.identifier)
    }

    func removePendingRequests(withIdentifiers identifiers: [String]) {
        removedIdentifiers.append(contentsOf: identifiers)
        for id in identifiers {
            pending.removeValue(forKey: id)
        }
    }

    /// When true, pending-queue queries are QUEUED instead of answered — the
    /// real center answers on a background queue later, and this is how a test
    /// reproduces "a pass's snapshot comes back after a newer pass has run".
    var defersPendingQueries = false
    private var queuedQueries: [([UNNotificationRequest]) -> Void] = []

    func getPendingRequests(completionHandler: @escaping ([UNNotificationRequest]) -> Void) {
        if defersPendingQueries {
            queuedQueries.append(completionHandler)
        } else {
            completionHandler(Array(pending.values))
        }
    }

    /// Answers every queued query, in order, against the CURRENT pending queue
    /// — exactly the stale-snapshot shape the generation guard exists for.
    func flushQueuedQueries() {
        let queries = queuedQueries
        queuedQueries.removeAll()
        for query in queries {
            query(Array(pending.values))
        }
    }

    func removeAllPendingRequests() {
        pending.removeAll()
    }

    func requestAuthorization(options: UNAuthorizationOptions) async throws -> Bool {
        true
    }

    /// Fix round 1, C1 (2026-09-20). Stubbed OS authorization status — defaults to
    /// `.notDetermined` (the safe, unauthorized default a fresh install would report), so a test
    /// that forgets to set it fails toward "nothing scheduled," never toward a false "scheduled."
    var stubbedAuthorizationStatus: UNAuthorizationStatus = .notDetermined
    func currentAuthorizationStatus() async -> UNAuthorizationStatus {
        stubbedAuthorizationStatus
    }
}

// MARK: - SessionReminderLeadTests (founder ruling D16)
//
// The 10-minute heads-up, for BOTH reminder paths. One constant
// (`NotificationService.sessionReminderLeadMinutes`) feeds the recurring
// schedule reminder's trigger arithmetic, the calendar alert's fire date, and
// both notification bodies — these tests pin the constant, the arithmetic it
// reaches, the shared copy, the Reminders preference gate on each path, and
// the stable-identifier dedup that makes a rescan replace rather than stack.

final class SessionReminderLeadTests: XCTestCase {

    private var fakeCenter: FakeNotificationCenter!
    private var service: NotificationService!

    private let calendarAlertPrefix = "tithe.calendar.alert."
    private let scheduleReminderPrefix = "tithe.schedule.reminder."

    override func setUp() {
        super.setUp()
        fakeCenter = FakeNotificationCenter()
        service = NotificationService(center: fakeCenter)
        // Registered default is true; removing restores it after any test that flips it.
        UserDefaults.standard.removeObject(forKey: NotificationPreferenceKeys.notifRemindersEnabled)
    }

    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: NotificationPreferenceKeys.notifRemindersEnabled)
        service = nil
        fakeCenter = nil
        super.tearDown()
    }

    private func proxy(id: String, startingIn seconds: TimeInterval) -> CalendarEventProxy {
        CalendarEventProxy(
            eventIdentifier: id,
            calendarTitle: "Work",
            startDate: Date().addingTimeInterval(seconds),
            endDate: Date().addingTimeInterval(seconds + 1800)
        )
    }

    // MARK: The constant itself

    /// Founder ruling D16 (2026-08-13): the heads-up is 10 minutes — changed
    /// from the shipped 5, and the dormant calendar alert wired at the same 10.
    /// This is the one source both paths read; a 5 or a 15 here is a reversal
    /// of the ruling, not a tuning knob.
    func testSessionReminderLeadIsTenMinutes_D16() {
        XCTAssertEqual(
            NotificationService.sessionReminderLeadMinutes, 10,
            "D16 rules a 10-minute heads-up for both scheduled and calendar sessions"
        )
    }

    /// The shared body, pinned verbatim with the D16 lead. Both paths render
    /// through this one function.
    func testSessionReminderBodyPinned() {
        XCTAssertEqual(
            CopyBank.Notifications.sessionReminderBody(timeString: "2:00 PM", leadMinutes: 10),
            "Your 2:00 PM focus session starts in 10 minutes."
        )
    }

    // MARK: Schedule path

    /// A 10:00 schedule's reminder triggers at 9:50 on the same weekday —
    /// the lead constant reaching the trigger arithmetic.
    func testScheduleReminderTriggersTenMinutesBeforeStart() throws {
        let id = UUID()
        service.scheduleScheduleReminder(
            scheduleId: id, scheduleName: "", startHour: 10, startMinute: 0, weekday: 2
        )

        let request = try XCTUnwrap(fakeCenter.pending[scheduleReminderPrefix + id.uuidString])
        let trigger = try XCTUnwrap(request.trigger as? UNCalendarNotificationTrigger)
        XCTAssertEqual(trigger.dateComponents.hour, 9)
        XCTAssertEqual(trigger.dateComponents.minute, 50)
        XCTAssertEqual(trigger.dateComponents.weekday, 2)
        XCTAssertTrue(trigger.repeats)
        // Body renders the lead through the shared copy (time formatting is
        // locale-dependent in the host, so the pin is on the interval clause).
        XCTAssertTrue(
            request.content.body.hasSuffix("focus session starts in 10 minutes."),
            "unexpected body: \(request.content.body)"
        )
    }

    /// A 00:05 Monday schedule rolls the lead across midnight to 23:55 SUNDAY
    /// — the hour, the minute, AND the weekday. Review finding I3: the hour
    /// rolled 0 -> 23 but the weekday stayed put, so this schedule reminded
    /// 23h50m LATE (23:55 Monday), every week. The first version of this test
    /// green-lit that bug by never asking about the weekday.
    func testScheduleReminderRollsTheLeadAcrossMidnight() throws {
        let id = UUID()
        service.scheduleScheduleReminder(
            scheduleId: id, scheduleName: "", startHour: 0, startMinute: 5, weekday: 2
        )

        let request = try XCTUnwrap(fakeCenter.pending[scheduleReminderPrefix + id.uuidString])
        let trigger = try XCTUnwrap(request.trigger as? UNCalendarNotificationTrigger)
        XCTAssertEqual(trigger.dateComponents.hour, 23)
        XCTAssertEqual(trigger.dateComponents.minute, 55)
        XCTAssertEqual(trigger.dateComponents.weekday, 1,
                       "a Monday 00:05 schedule's reminder belongs to Sunday night — same weekday means 23h50m late")
    }

    /// The wraparound end of the same rule: Gregorian weekdays run 1 (Sunday)
    /// to 7 (Saturday), so a 00:05 SUNDAY schedule reminds Saturday 23:55.
    func testScheduleReminderWrapsSundayMidnightToSaturday() throws {
        let id = UUID()
        service.scheduleScheduleReminder(
            scheduleId: id, scheduleName: "", startHour: 0, startMinute: 5, weekday: 1
        )

        let request = try XCTUnwrap(fakeCenter.pending[scheduleReminderPrefix + id.uuidString])
        let trigger = try XCTUnwrap(request.trigger as? UNCalendarNotificationTrigger)
        XCTAssertEqual(trigger.dateComponents.hour, 23)
        XCTAssertEqual(trigger.dateComponents.minute, 55)
        XCTAssertEqual(trigger.dateComponents.weekday, 7,
                       "weekday 1 - 1 is not 0 — Sunday wraps to Saturday (7)")
    }

    /// The Reminders preference gates the schedule path.
    func testScheduleReminderRespectsRemindersPreference() {
        UserDefaults.standard.set(false, forKey: NotificationPreferenceKeys.notifRemindersEnabled)

        service.scheduleScheduleReminder(
            scheduleId: UUID(), scheduleName: "", startHour: 10, startMinute: 0, weekday: 2
        )

        XCTAssertTrue(fakeCenter.addedIdentifiers.isEmpty,
                      "Reminders off must schedule nothing on the schedule path")
    }

    /// Re-registering the same schedule (every app foreground does this via
    /// ScheduleService.reRegisterAll) replaces the pending reminder rather
    /// than stacking a second — the identifier is stable per scheduleId.
    func testScheduleReminderReplacesRatherThanStacksOnReRegistration() {
        let id = UUID()
        service.scheduleScheduleReminder(scheduleId: id, scheduleName: "", startHour: 10, startMinute: 0, weekday: 2)
        service.scheduleScheduleReminder(scheduleId: id, scheduleName: "", startHour: 10, startMinute: 0, weekday: 2)

        XCTAssertEqual(fakeCenter.pending.count, 1,
                       "a double registration must leave exactly one pending reminder")
        XCTAssertEqual(Set(fakeCenter.addedIdentifiers).count, 1,
                       "both adds must use the same stable identifier — a per-call unique id would stack in the real center")
    }

    // MARK: Calendar path

    /// An event 30 minutes out gets a one-shot alert ~20 minutes from now —
    /// the same lead constant reaching the calendar fire date — under the
    /// stable per-event identifier.
    func testCalendarAlertFiresTenMinutesBeforeEventStart() throws {
        service.syncCalendarSessionAlerts(events: [proxy(id: "EV1", startingIn: 30 * 60)])

        let request = try XCTUnwrap(fakeCenter.pending[calendarAlertPrefix + "EV1"])
        let trigger = try XCTUnwrap(request.trigger as? UNTimeIntervalNotificationTrigger)
        XCTAssertEqual(trigger.timeInterval, 20 * 60, accuracy: 10)
        XCTAssertFalse(trigger.repeats)
        XCTAssertTrue(
            request.content.body.hasSuffix("focus session starts in 10 minutes."),
            "the calendar alert must render through the same shared body: \(request.content.body)"
        )
    }

    /// An event detected INSIDE the lead window gets no alert — a heads-up
    /// that fires after the moment it warns about is noise, not notice.
    func testCalendarAlertSkippedWhenTheLeadMomentHasPassed() {
        service.syncCalendarSessionAlerts(events: [proxy(id: "EV-SOON", startingIn: 5 * 60)])

        XCTAssertNil(fakeCenter.pending[calendarAlertPrefix + "EV-SOON"])
    }

    /// The Reminders preference gates the calendar path — the SAME gate the
    /// schedule path respects (D16's parity requirement).
    func testCalendarAlertRespectsRemindersPreference() {
        UserDefaults.standard.set(false, forKey: NotificationPreferenceKeys.notifRemindersEnabled)

        service.syncCalendarSessionAlerts(events: [proxy(id: "EV1", startingIn: 30 * 60)])

        XCTAssertTrue(fakeCenter.addedIdentifiers.isEmpty,
                      "Reminders off must schedule nothing on the calendar path")
    }

    /// Turning Reminders off also clears alerts staged while it was on — the
    /// posture scheduleWeeklySummary already takes for Summaries.
    func testSyncWithRemindersOffClearsAlertsStagedBefore() {
        service.syncCalendarSessionAlerts(events: [proxy(id: "EV1", startingIn: 30 * 60)])
        XCTAssertNotNil(fakeCenter.pending[calendarAlertPrefix + "EV1"])

        UserDefaults.standard.set(false, forKey: NotificationPreferenceKeys.notifRemindersEnabled)
        service.syncCalendarSessionAlerts(events: [proxy(id: "EV1", startingIn: 30 * 60)])

        XCTAssertTrue(fakeCenter.pending.isEmpty,
                      "alerts scheduled before the member turned Reminders off must not fire after")
    }

    /// One alert per event across a double rescan — the rescan chain re-runs
    /// every ~15 minutes and every foreground, so per-call unique identifiers
    /// would pile an alert per pass onto the same meeting.
    func testCalendarAlertsDedupAcrossADoubleRescan() {
        let events = [proxy(id: "EV1", startingIn: 30 * 60)]
        service.syncCalendarSessionAlerts(events: events)
        service.syncCalendarSessionAlerts(events: events)

        XCTAssertEqual(fakeCenter.pending.count, 1,
                       "a double rescan must leave exactly one pending alert for one event")
        XCTAssertEqual(Set(fakeCenter.addedIdentifiers).count, 1,
                       "both adds must use the same stable identifier")
    }

    /// Each upcoming event carries its own alert; a rescan syncs the SET, not
    /// just the first event the trigger path consumes.
    func testSyncSchedulesAnAlertPerUpcomingEvent() {
        service.syncCalendarSessionAlerts(events: [
            proxy(id: "EV1", startingIn: 30 * 60),
            proxy(id: "EV2", startingIn: 40 * 60),
        ])

        XCTAssertNotNil(fakeCenter.pending[calendarAlertPrefix + "EV1"])
        XCTAssertNotNil(fakeCenter.pending[calendarAlertPrefix + "EV2"])
    }

    /// An event that leaves the upcoming set (deleted, declined, moved away)
    /// takes its heads-up with it on the next rescan.
    func testSyncSweepsAlertsForEventsNoLongerUpcoming() {
        service.syncCalendarSessionAlerts(events: [proxy(id: "EV-GONE", startingIn: 30 * 60)])
        XCTAssertNotNil(fakeCenter.pending[calendarAlertPrefix + "EV-GONE"])

        service.syncCalendarSessionAlerts(events: [proxy(id: "EV-CURRENT", startingIn: 30 * 60)])

        XCTAssertNil(fakeCenter.pending[calendarAlertPrefix + "EV-GONE"],
                     "the deleted meeting's alert must not fire")
        XCTAssertNotNil(fakeCenter.pending[calendarAlertPrefix + "EV-CURRENT"])
    }

    /// A moved event keeps its identifier but must get a FRESH trigger: same
    /// eventId, new start time, and the pending alert tracks the new time —
    /// one alert, not two, and not the stale one.
    func testAMovedEventGetsAFreshTrigger() throws {
        service.syncCalendarSessionAlerts(events: [proxy(id: "EV1", startingIn: 30 * 60)])
        service.syncCalendarSessionAlerts(events: [proxy(id: "EV1", startingIn: 50 * 60)])

        XCTAssertEqual(fakeCenter.pending.count, 1)
        let request = try XCTUnwrap(fakeCenter.pending[calendarAlertPrefix + "EV1"])
        let trigger = try XCTUnwrap(request.trigger as? UNTimeIntervalNotificationTrigger)
        XCTAssertEqual(trigger.timeInterval, 40 * 60, accuracy: 10,
                       "the alert must track the meeting's NEW time, not fire at the old one")
    }

    /// An empty pass is a SWEEP, not a no-op: when nothing is upcoming any
    /// more, every pending calendar alert goes. This is also the disable
    /// path's whole mechanism (`CalendarService.disableCalendarSync` calls
    /// sync with `[]`), so its effect is pinned here at the center.
    func testAnEmptyPassSweepsEveryPendingAlert() {
        service.syncCalendarSessionAlerts(events: [
            proxy(id: "EV1", startingIn: 30 * 60),
            proxy(id: "EV2", startingIn: 40 * 60),
        ])
        XCTAssertEqual(fakeCenter.pending.count, 2)

        service.syncCalendarSessionAlerts(events: [])

        XCTAssertTrue(fakeCenter.pending.isEmpty,
                      "no upcoming events means no pending alerts — an empty pass must clear everything")
    }

    /// The cross-pass race: the real center answers pending-queue queries on a
    /// background queue, so an older pass's snapshot can come back AFTER a
    /// newer pass has staged its alerts — and without the generation guard the
    /// older pass sweeps the newer alerts as "stale" (its event set never
    /// contained them). Both passes' snapshots are deferred and then answered
    /// late; only the newest pass may act.
    func testAStaleSnapshotCannotSweepANewerPassesAlerts() {
        fakeCenter.defersPendingQueries = true
        service.syncCalendarSessionAlerts(events: [proxy(id: "EV-OLD", startingIn: 30 * 60)])
        service.syncCalendarSessionAlerts(events: [proxy(id: "EV-NEW", startingIn: 40 * 60)])

        fakeCenter.flushQueuedQueries()

        XCTAssertNotNil(fakeCenter.pending[calendarAlertPrefix + "EV-NEW"],
                        "the older pass's late snapshot must not sweep the newer pass's alert")
        XCTAssertNil(fakeCenter.pending[calendarAlertPrefix + "EV-OLD"],
                     "the newest pass's sweep still acts — EV-OLD left the upcoming set")
    }
}
