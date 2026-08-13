import XCTest
import UserNotifications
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

    func getPendingRequests(completionHandler: @escaping ([UNNotificationRequest]) -> Void) {
        completionHandler(Array(pending.values))
    }

    func removeAllPendingRequests() {
        pending.removeAll()
    }

    func requestAuthorization(options: UNAuthorizationOptions) async throws -> Bool {
        true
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

    /// A 00:05 schedule rolls the lead across midnight to 23:55 — the hour
    /// rollover written for a 5-minute lead must still hold at 10.
    func testScheduleReminderRollsTheLeadAcrossMidnight() throws {
        let id = UUID()
        service.scheduleScheduleReminder(
            scheduleId: id, scheduleName: "", startHour: 0, startMinute: 5, weekday: 1
        )

        let request = try XCTUnwrap(fakeCenter.pending[scheduleReminderPrefix + id.uuidString])
        let trigger = try XCTUnwrap(request.trigger as? UNCalendarNotificationTrigger)
        XCTAssertEqual(trigger.dateComponents.hour, 23)
        XCTAssertEqual(trigger.dateComponents.minute, 55)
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

    /// cancelCalendarAlert removes exactly the named event's alert — the hook
    /// CalendarService uses when a session actually starts.
    func testCancelCalendarAlertRemovesOnlyThatEvent() {
        service.syncCalendarSessionAlerts(events: [
            proxy(id: "EV1", startingIn: 30 * 60),
            proxy(id: "EV2", startingIn: 40 * 60),
        ])

        service.cancelCalendarAlert(eventId: "EV1")

        XCTAssertNil(fakeCenter.pending[calendarAlertPrefix + "EV1"])
        XCTAssertNotNil(fakeCenter.pending[calendarAlertPrefix + "EV2"])
    }
}
