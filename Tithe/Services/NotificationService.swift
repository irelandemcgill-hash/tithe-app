import Foundation
import UserNotifications

// MARK: - Notification Category Preference Keys

/// UserDefaults.standard keys for per-category notification preferences.
/// Default value for all keys is true (registered in NotificationService.init).
/// Extensions do not read these — standard UserDefaults only.
enum NotificationPreferenceKeys {
    static let notifRemindersEnabled    = "tithe.notif.remindersEnabled"
    /// Legacy name retained to preserve existing users' opt-out state.
    /// After the streak mechanic was removed, this key now gates the
    /// re-engagement reminder only ("It has been a few days. Your next
    /// session is ready when you are."), which fires on a 3-day timer.
    /// Surfaced in Settings as "Session Reminders".
    static let notifStreaksEnabled      = "tithe.notif.streaksEnabled"
    static let notifSummariesEnabled    = "tithe.notif.summariesEnabled"
    static let notifSubscriptionEnabled = "tithe.notif.subscriptionEnabled"
}

// MARK: - Notification Center Seam

/// The slice of UNUserNotificationCenter this service schedules against.
/// The shipped singleton talks to the real center; tests construct an
/// instance against a recording fake so the reminder gates, identifiers,
/// and trigger arithmetic are pinnable without OS notification permission
/// (unauthorized `add` errors in the test host, so pending-queue assertions
/// against the real center are not deterministic there).
/// Method names deliberately differ from UNUserNotificationCenter's so the
/// bridging extension below never shadows or collides with the system API.
protocol NotificationCentering: AnyObject {
    func addRequest(_ request: UNNotificationRequest)
    func removePendingRequests(withIdentifiers identifiers: [String])
    func getPendingRequests(completionHandler: @escaping ([UNNotificationRequest]) -> Void)
    func removeAllPendingRequests()
    func requestAuthorization(options: UNAuthorizationOptions) async throws -> Bool
    /// Fix round 1, C1 (2026-09-20). The OS's CURRENT authorization state, asked fresh at call
    /// time — never cached. `NotificationService.isAuthorized` only reflects what
    /// `requestAuthorization()` last saw (onboarding-only, for most members), so a scheduling
    /// call that needs the truth right now asks through this seam instead of trusting the flag.
    func currentAuthorizationStatus() async -> UNAuthorizationStatus
}

extension UNUserNotificationCenter: NotificationCentering {
    func addRequest(_ request: UNNotificationRequest) {
        // Hunt #11 (2026-09-20). `add(_:)` without a completion handler discards the error, so a
        // member who revoked notifications kept creating reminders that never scheduled and no
        // one — not even the log — knew. `error.localizedDescription` for a `UNError` carries no
        // personal data; the request's own content (title/body/identifier) is never logged.
        add(request) { error in
            if let error {
                TitheLog.general.error("NotificationService: a reminder could not be scheduled — \(error.localizedDescription, privacy: .public)")
            }
        }
    }
    func removePendingRequests(withIdentifiers identifiers: [String]) {
        removePendingNotificationRequests(withIdentifiers: identifiers)
    }
    func getPendingRequests(completionHandler: @escaping ([UNNotificationRequest]) -> Void) {
        getPendingNotificationRequests(completionHandler: completionHandler)
    }
    func removeAllPendingRequests() {
        removeAllPendingNotificationRequests()
    }
    // requestAuthorization(options:) async throws -> Bool is satisfied natively.
    func currentAuthorizationStatus() async -> UNAuthorizationStatus {
        await notificationSettings().authorizationStatus
    }
}

// MARK: - Notification Service
// Handles all local notification scheduling for Tithe.
// Categories: focus reminders, session summaries, re-engagement, redirect
// encouragement, audit check-in.

final class NotificationService: ObservableObject {

    // MARK: - Published State

    @Published var isAuthorized: Bool = false

    // MARK: - Session Reminder Lead Time

    /// Minutes of heads-up a member gets before a session starts — founder
    /// ruling D16 (2026-08-13): 10 minutes, for BOTH reminder paths. This is
    /// the ONE source: the recurring-schedule reminder (trigger arithmetic and
    /// body) and the calendar-session alert (alert date and body) both read
    /// it. There is no second literal to drift.
    static let sessionReminderLeadMinutes = 10

    // MARK: - Singleton

    static let shared = NotificationService()
    private let center: NotificationCentering

    /// Test seam. The app uses `shared`; tests construct an instance against
    /// a fake center. Registers the same preference defaults as the singleton
    /// so gate behavior is identical in both.
    init(center: NotificationCentering) {
        self.center = center
        Self.registerPreferenceDefaults()
    }

    private convenience init() {
        self.init(center: UNUserNotificationCenter.current())
    }

    /// Register default values so bool(forKey:) returns true before user has set preferences.
    private static func registerPreferenceDefaults() {
        UserDefaults.standard.register(defaults: [
            NotificationPreferenceKeys.notifRemindersEnabled:    true,
            NotificationPreferenceKeys.notifStreaksEnabled:       true,
            NotificationPreferenceKeys.notifSummariesEnabled:     true,
            NotificationPreferenceKeys.notifSubscriptionEnabled:  true
        ])
    }

    // MARK: - Authorization

    /// The statuses under which the OS will actually deliver a local notification. Shared by the
    /// resync below and by `scheduleTrialUpsellNotifications`' own live check — one definition of
    /// "authorized enough to schedule," never re-derived at each call site.
    static func isEffectivelyAuthorized(_ status: UNAuthorizationStatus) -> Bool {
        switch status {
        case .authorized, .provisional, .ephemeral: return true
        case .notDetermined, .denied: return false
        @unknown default: return false
        }
    }

    func requestAuthorization() async {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            await MainActor.run {
                self.isAuthorized = granted
            }
            if granted {
                scheduleWeeklySummary()
            }
        } catch {
            await MainActor.run {
                self.isAuthorized = false
            }
        }
    }

    /// Re-schedules persistent notifications (weekly summary, etc.) on app foreground.
    /// Call from TitheApp's onChange(of: scenePhase) when phase becomes .active.
    ///
    /// Fix round 1, C1 (2026-09-20). `isAuthorized` is written only inside
    /// `requestAuthorization()`'s completion — onboarding-only — so it is stale on every later
    /// cold launch. WHO refreshes the stored value and WHEN: this is the one other writer, and it
    /// runs on every `.active` scenePhase transition (`TitheApp.swift`'s existing, unedited call
    /// site), asking the OS directly through the same seam `addRequest` uses. Kept synchronous at
    /// the call site (fires a `Task`, returned `@discardableResult` so `TitheApp.swift`'s existing
    /// non-`await` call needs no edit, while a test can still `await` the same value).
    @discardableResult
    func refreshScheduledNotifications() -> Task<Void, Never> {
        Task { @MainActor in
            let status = await self.center.currentAuthorizationStatus()
            // F10 (whole-plan review, 2026-09-20): `isAuthorized` is `@Published`, which publishes
            // on every assignment regardless of whether the value changed — this runs on every
            // `.active` transition, so an unconditional assign re-rendered every observer on each
            // foreground even when the OS answer was unchanged.
            let resolved = Self.isEffectivelyAuthorized(status)
            if self.isAuthorized != resolved {
                self.isAuthorized = resolved
            }
            self.scheduleWeeklySummary()
        }
    }

    // MARK: - Copy Bank (Notification Lines)

    /// All notification copy lives here, centralized and locked.
    /// Voice: Higher Self. Composed, unhurried, direct. No exclamation marks, no emojis.
    enum Copy {

        // Session Summaries (after a completed session)
        static let sessionComplete: [String] = [
            "Session complete. Your attention stayed where you placed it.",
            "Logged.",
        ]

        // Focus-reminder, redirect-complete, and re-engagement copy removed
        // with their unwired notification methods (2026-07 audit) — recover
        // from git alongside the methods if the product wants them.
    }

    // MARK: - Notification Identifiers

    private enum Identifier {
        static let sessionSummary   = "tithe.session.summary"
        /// Prefix — full ID is "tithe.schedule.reminder.{uuid}"
        static let scheduleReminder = "tithe.schedule.reminder"
        /// Prefix — full ID is "tithe.calendar.alert.{eventId}"
        static let calendarAlert    = "tithe.calendar.alert"
        static let weeklySummary    = "tithe.summary.weekly"
        static let auditCheckIn     = "tithe.audit.checkin"
    }

    // Streak nudges were removed alongside the dashboard streak mechanic.
    // The Algorithm Audit critiques streak engagement on competing platforms;
    // running our own afternoon "don't break it" nudge contradicted that
    // critique. The daily focus reminder and the 3-day re-engagement ping
    // were removed by the 2026-07 audit — both were fully built but never
    // wired to a caller (recoverable from git if the product wants them).

    // MARK: - Fire Session Complete

    /// Fires immediately after a focus session is completed.
    func fireSessionComplete() {
        let content = UNMutableNotificationContent()
        content.title = "Tithe"
        content.body = Copy.sessionComplete.randomElement() ?? Copy.sessionComplete[0]
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "\(Identifier.sessionSummary).\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )

        center.addRequest(request)
    }

    // MARK: - Subscription Notification Identifiers

    private enum SubscriptionIdentifier {
        static let upsellDay11  = "tithe.upsell.day11"
        static let upsellDay12  = "tithe.upsell.day12"
        static let upsellDay13  = "tithe.upsell.day13"
        static let upsellDay14  = "tithe.upsell.day14"

        static let postTrialWeek1 = "tithe.posttrial.week1"
        static let postTrialWeek2 = "tithe.posttrial.week2"
        static let postTrialWeek3 = "tithe.posttrial.week3"
        static let postTrialWeek4 = "tithe.posttrial.week4"

        static var allUpsell: [String] {
            [upsellDay11, upsellDay12, upsellDay13, upsellDay14]
        }

        static var allPostTrial: [String] {
            [postTrialWeek1, postTrialWeek2, postTrialWeek3, postTrialWeek4]
        }
    }

    // MARK: - Trial Upsell Notifications (Days 11-14)

    /// Schedules four identity-framed upsell notifications on days 11, 12, 13, and 14 of the trial.
    ///
    /// Day N corresponds to trialExpirationDate minus (14 - N) days. For a 14-day trial:
    ///   - Day 11 = expiry - 3 days
    ///   - Day 12 = expiry - 2 days
    ///   - Day 13 = expiry - 1 day
    ///   - Day 14 = expiry itself
    ///
    /// Guard: if `AppGroup.Keys.upsellNotificationsScheduled` is already `true`, returns immediately
    /// to prevent duplicate scheduling on subsequent app launches.
    ///
    /// All copy is sourced from `CopyBank.SubscriptionCopy` — identity-framed, never price-based.
    ///
    /// Fix round 1, C1 (2026-09-20). Round 0 gated this on the CACHED `isAuthorized` flag, which
    /// is written only inside `requestAuthorization()`'s completion — an onboarding-only moment.
    /// This function's single caller (`SubscriptionService.swift`, on first trial purchase) fires
    /// in whatever launch the purchase happens to complete in, which for most members is a LATER
    /// launch than onboarding's — so the cached flag reads `false` and round 0's guard meant these
    /// reminders were **never** scheduled. That reproduced the defect it existed to close, one
    /// level up.
    ///
    /// This now asks the OS directly, AT CALL TIME, through the same `NotificationCentering` seam
    /// `addRequest` already uses — never the cached flag — because a purchase can land before any
    /// scene-active resync (`refreshScheduledNotifications` above) runs in this launch.
    ///
    /// WHO clears/sets the stored state and WHEN: `AppGroup.Keys.upsellNotificationsScheduled` is
    /// written exactly once, inside the `Task` below, ONLY after the OS confirms authorization.
    /// When the OS reports unauthorized, the latch is left UNSET, so a later call — after a real
    /// grant — is not permanently blocked by an attempt that could never have fired.
    ///
    /// The function itself stays synchronous: `SubscriptionService.swift` is money-adjacent and
    /// READ-ONLY, so its existing non-`await` call site is untouched. The OS check and the writes
    /// run inside the returned `Task`, which tests can `await task.value` on.
    @discardableResult
    func scheduleTrialUpsellNotifications(trialExpirationDate: Date) -> Task<Void, Never> {
        guard UserDefaults.standard.bool(forKey: NotificationPreferenceKeys.notifSubscriptionEnabled) else {
            return Task {}
        }
        // Guard — only schedule once.
        guard let defaults = UserDefaults(suiteName: AppGroup.suiteName),
              !defaults.bool(forKey: AppGroup.Keys.upsellNotificationsScheduled) else {
            return Task {}
        }

        return Task { @MainActor in
            let status = await self.center.currentAuthorizationStatus()
            guard Self.isEffectivelyAuthorized(status) else { return }
            self.isAuthorized = true

            let calendar = Calendar.current
            let dayOffsets: [(identifier: String, daysBeforeExpiry: Int, copy: String)] = [
                (SubscriptionIdentifier.upsellDay11, 3, CopyBank.SubscriptionCopy.upsellDay11),
                (SubscriptionIdentifier.upsellDay12, 2, CopyBank.SubscriptionCopy.upsellDay12),
                (SubscriptionIdentifier.upsellDay13, 1, CopyBank.SubscriptionCopy.upsellDay13),
                (SubscriptionIdentifier.upsellDay14, 0, CopyBank.SubscriptionCopy.upsellDay14),
            ]

            for entry in dayOffsets {
                guard let fireDate = calendar.date(
                    byAdding: .day, value: -entry.daysBeforeExpiry, to: trialExpirationDate
                ) else { continue }

                let content = UNMutableNotificationContent()
                content.title = "Tithe"
                content.body = entry.copy
                content.sound = .default

                var components = calendar.dateComponents([.year, .month, .day], from: fireDate)
                components.hour = 10
                components.minute = 0

                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                let request = UNNotificationRequest(
                    identifier: entry.identifier,
                    content: content,
                    trigger: trigger
                )
                self.center.addRequest(request)
            }

            // Set guard so we never double-schedule on subsequent launches — only reached once
            // the OS confirmed authorization above.
            defaults.set(true, forKey: AppGroup.Keys.upsellNotificationsScheduled)
        }
    }

    // MARK: - Post-Trial Notifications (Weekly, 30 Days)

    /// Schedules four weekly progress-framed notifications starting 7 days after trial expiry.
    ///
    /// Schedule:
    ///   - Week 1: expiry + 7 days
    ///   - Week 2: expiry + 14 days
    ///   - Week 3: expiry + 21 days
    ///   - Week 4: expiry + 28 days (final "Your data is still here." message)
    ///
    /// All copy is sourced from `CopyBank.SubscriptionCopy` — progress-based, never price-based.
    func schedulePostTrialNotifications(trialExpirationDate: Date) {
        guard UserDefaults.standard.bool(forKey: NotificationPreferenceKeys.notifSubscriptionEnabled) else { return }

        let calendar = Calendar.current
        let schedule: [(identifier: String, daysAfterExpiry: Int, copy: String)] = [
            (SubscriptionIdentifier.postTrialWeek1, 7,  CopyBank.SubscriptionCopy.postTrialWeek1),
            (SubscriptionIdentifier.postTrialWeek2, 14, CopyBank.SubscriptionCopy.postTrialWeek2),
            (SubscriptionIdentifier.postTrialWeek3, 21, CopyBank.SubscriptionCopy.postTrialWeek3),
            (SubscriptionIdentifier.postTrialWeek4, 28, CopyBank.SubscriptionCopy.postTrialFinal),
        ]

        for entry in schedule {
            guard let fireDate = calendar.date(
                byAdding: .day, value: entry.daysAfterExpiry, to: trialExpirationDate
            ) else { continue }

            let content = UNMutableNotificationContent()
            content.title = "Tithe"
            content.body = entry.copy
            content.sound = .default

            var components = calendar.dateComponents([.year, .month, .day], from: fireDate)
            components.hour = 10
            components.minute = 0

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(
                identifier: entry.identifier,
                content: content,
                trigger: trigger
            )
            center.addRequest(request)
        }
    }

    // MARK: - Cancel Subscription Notifications

    /// Cancels all pending day 11-14 upsell notifications.
    /// Call this when the user subscribes to stop further upsell messaging.
    func cancelUpsellNotifications() {
        center.removePendingRequests(withIdentifiers: SubscriptionIdentifier.allUpsell)
    }

    /// Cancels all pending post-trial weekly notifications.
    /// Call this when the user subscribes after trial expiry.
    func cancelPostTrialNotifications() {
        center.removePendingRequests(withIdentifiers: SubscriptionIdentifier.allPostTrial)
    }

    /// Convenience: cancels both upsell and post-trial notifications.
    /// Call this on any successful subscription (trial start → paid, or post-trial → paid).
    func cancelAllSubscriptionNotifications() {
        cancelUpsellNotifications()
        cancelPostTrialNotifications()
    }

    // MARK: - Schedule Reminder (fires `sessionReminderLeadMinutes` before a recurring focus schedule)

    /// Schedules a weekly repeating reminder `sessionReminderLeadMinutes` (10 — D16)
    /// before a scheduled focus session.
    /// One notification per schedule per weekday. Gated by the Reminders category preference.
    /// Idempotent per schedule: the identifier is stable per scheduleId, so a
    /// re-registration replaces the pending request rather than stacking a second.
    func scheduleScheduleReminder(scheduleId: UUID, scheduleName: String, startHour: Int, startMinute: Int, weekday: Int) {
        guard UserDefaults.standard.bool(forKey: NotificationPreferenceKeys.notifRemindersEnabled) else { return }

        let identifier = "\(Identifier.scheduleReminder).\(scheduleId.uuidString)"
        center.removePendingRequests(withIdentifiers: [identifier])

        let content = UNMutableNotificationContent()
        content.title = "Tithe"

        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        var timeComponents = DateComponents()
        timeComponents.hour = startHour
        timeComponents.minute = startMinute
        let timeString = formatter.string(from: Calendar.current.date(from: timeComponents) ?? Date())
        content.body = CopyBank.Notifications.sessionReminderBody(
            timeString: timeString,
            leadMinutes: Self.sessionReminderLeadMinutes
        )
        content.sound = .default

        // Compute the lead-minutes-before time. When the lead crosses midnight
        // the WEEKDAY moves with the hour — review finding I3: the hour rolled
        // 0 -> 23 but the weekday stayed put, so a 00:05 Monday schedule
        // reminded at 23:55 MONDAY, 23h50m late. Pre-existing at lead 5; D16's
        // 10 doubled the exposed band. Gregorian weekdays are 1 (Sunday) to
        // 7 (Saturday), so Sunday wraps back to Saturday.
        var reminderMinute = startMinute - Self.sessionReminderLeadMinutes
        var reminderHour = startHour
        var reminderWeekday = weekday
        if reminderMinute < 0 {
            reminderMinute += 60
            reminderHour -= 1
            if reminderHour < 0 {
                reminderHour = 23
                reminderWeekday = weekday == 1 ? 7 : weekday - 1
            }
        }

        var triggerComponents = DateComponents()
        triggerComponents.weekday = reminderWeekday
        triggerComponents.hour = reminderHour
        triggerComponents.minute = reminderMinute
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: true)

        center.addRequest(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
    }

    /// Cancels the scheduled reminder for a specific schedule.
    func cancelScheduleReminder(scheduleId: UUID) {
        let identifier = "\(Identifier.scheduleReminder).\(scheduleId.uuidString)"
        center.removePendingRequests(withIdentifiers: [identifier])
    }

    // MARK: - Calendar Session Alert (fires `sessionReminderLeadMinutes` before a calendar-triggered session)

    /// Reconciles pending calendar-session alerts against the events the
    /// calendar rescan just surfaced — the D16 wiring's single entry point,
    /// called from `CalendarService` each rescan pass.
    ///
    /// Lifecycle discipline, matching the schedule path's register/unregister:
    ///   - one stable identifier per event, so a rescan REPLACES rather than
    ///     stacks (no duplicates on double rescan);
    ///   - alerts for events no longer in the upcoming set are REMOVED (a
    ///     deleted or moved-away meeting takes its heads-up with it);
    ///   - the Reminders preference gates the whole path — and when it is off,
    ///     alerts scheduled before the member turned it off are cleared too,
    ///     the same posture `scheduleWeeklySummary` takes for Summaries.
    /// Monotonic pass counter for `syncCalendarSessionAlerts`. The pending
    /// snapshot answers on a background queue, so an overlapping pass (a
    /// foreground rescan racing the BG-task rescan) could act on a STALE
    /// snapshot and sweep the newer pass's just-added alerts — the newer
    /// events were not in the older pass's current set. Each pass takes a
    /// generation at entry; a snapshot that comes back after a newer pass has
    /// started aborts, leaving the newest pass's sweep as the one that acts.
    /// Best-effort — the counter itself is unsynchronized (all writers are the
    /// main actor today; only the read races) — but the stale-side failure it
    /// guards is the destructive one, and it is pinned by test.
    private var calendarAlertSyncGeneration = 0

    func syncCalendarSessionAlerts(events: [CalendarEventProxy]) {
        let prefix = "\(Identifier.calendarAlert)."
        calendarAlertSyncGeneration += 1
        let generation = calendarAlertSyncGeneration

        guard UserDefaults.standard.bool(forKey: NotificationPreferenceKeys.notifRemindersEnabled) else {
            center.getPendingRequests { [weak self] requests in
                guard let self, self.calendarAlertSyncGeneration == generation else { return }
                let calendarAlerts = requests.map(\.identifier).filter { $0.hasPrefix(prefix) }
                if !calendarAlerts.isEmpty {
                    self.center.removePendingRequests(withIdentifiers: calendarAlerts)
                }
            }
            return
        }

        // Sweep stale alerts: pending calendar alerts whose event is no longer
        // upcoming. Current identifiers are never in the stale set, so this
        // pass's snapshot cannot race this pass's own synchronous re-adds; the
        // generation guard above handles the cross-PASS race.
        let currentIdentifiers = Set(events.map { prefix + $0.eventIdentifier })
        center.getPendingRequests { [weak self] requests in
            guard let self, self.calendarAlertSyncGeneration == generation else { return }
            let stale = requests.map(\.identifier)
                .filter { $0.hasPrefix(prefix) && !currentIdentifiers.contains($0) }
            if !stale.isEmpty {
                self.center.removePendingRequests(withIdentifiers: stale)
            }
        }

        for event in events {
            scheduleCalendarAlert(eventId: event.eventIdentifier, sessionStartDate: event.startDate)
        }
    }

    /// Schedules a one-shot alert `sessionReminderLeadMinutes` (10 — D16) before
    /// a calendar-triggered focus session. Skipped when the lead moment has
    /// already passed (an event detected inside the lead window gets no alert —
    /// a heads-up that fires after the fact is noise, not notice).
    /// Gated by the Reminders category preference — the same gate the schedule
    /// path respects. Identifier is stable per eventId (dedup on rescan).
    ///
    /// Timing, stated plainly (D19): the calendar session starts AT THE EVENT
    /// TIME — detection stages this alert and registers the wall-clock start,
    /// and starts nothing. On the happy path the alert therefore FIRES at
    /// T−10 as a true statement about a session that has not yet begun; the
    /// event-time start is what consumes it (the sweep in
    /// `CalendarService.ingest` runs when a session actually starts, keyed to
    /// that session's real window — not at detection). An alert still pending
    /// at start time — a covered second meeting, or the started event's own
    /// on the zero-length edge — comes down in that sweep. "Starts in 10
    /// minutes" is measured against the event start in both bodies.
    func scheduleCalendarAlert(eventId: String, sessionStartDate: Date) {
        guard UserDefaults.standard.bool(forKey: NotificationPreferenceKeys.notifRemindersEnabled) else { return }

        let identifier = "\(Identifier.calendarAlert).\(eventId)"
        center.removePendingRequests(withIdentifiers: [identifier])

        let content = UNMutableNotificationContent()
        content.title = "Tithe"

        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        content.body = CopyBank.Notifications.sessionReminderBody(
            timeString: formatter.string(from: sessionStartDate),
            leadMinutes: Self.sessionReminderLeadMinutes
        )
        content.sound = .default

        guard let alertDate = Calendar.current.date(
            byAdding: .minute, value: -Self.sessionReminderLeadMinutes, to: sessionStartDate
        ) else { return }
        guard alertDate > Date() else { return }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: alertDate.timeIntervalSinceNow, repeats: false)
        center.addRequest(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
    }

    /// Cancels the pending alert for a specific calendar event. Called by
    /// `CalendarService.ingest`, once per event the just-started session's
    /// window covers — a member whose apps are already shielded must not then
    /// be told a session "starts in 10 minutes" (review finding I1: the covered
    /// SECOND event's alert can never come true, since the running session
    /// spans its whole window).
    func cancelCalendarAlert(eventId: String) {
        center.removePendingRequests(withIdentifiers: ["\(Identifier.calendarAlert).\(eventId)"])
    }

    // MARK: - Weekly Summary (fires every Sunday at 7pm)

    /// Schedules the recurring weekly summary notification for Sunday at 7:00 PM.
    /// Gated by the Summaries category preference. Safe to call multiple times — cancels before re-scheduling.
    func scheduleWeeklySummary() {
        guard UserDefaults.standard.bool(forKey: NotificationPreferenceKeys.notifSummariesEnabled) else {
            center.removePendingRequests(withIdentifiers: [Identifier.weeklySummary])
            return
        }

        center.removePendingRequests(withIdentifiers: [Identifier.weeklySummary])

        let content = UNMutableNotificationContent()
        content.title = "Your Week in Focus"
        content.body = CopyBank.Notifications.weeklySummaryBody
        content.sound = .default

        var components = DateComponents()
        components.weekday = 1  // Sunday
        components.hour = 19    // 7:00 PM
        components.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        center.addRequest(UNNotificationRequest(identifier: Identifier.weeklySummary, content: content, trigger: trigger))
    }

    // MARK: - Audit Check-In (30-day periodic)

    /// Schedules a single local notification at the given date to prompt an audit check-in.
    /// Cancels any existing audit notification first. One notification per audit cycle.
    func scheduleAuditCheckIn(at date: Date) {
        cancelAuditCheckIn()

        let content = UNMutableNotificationContent()
        content.title = CopyBank.AlgorithmAudit.sectionTitle
        content.body = CopyBank.AlgorithmAudit.checkInPrompt
        content.sound = .default

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour],
            from: date
        )
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: Identifier.auditCheckIn,
            content: content,
            trigger: trigger
        )

        center.addRequest(request)
    }

    /// Cancels any pending audit check-in notification.
    func cancelAuditCheckIn() {
        center.removePendingRequests(withIdentifiers: [Identifier.auditCheckIn])
    }

    // MARK: - Cancel All

    /// Removes every pending Tithe notification. Called on sign-out so a
    /// signed-out user stops receiving session/summary/audit pings; also
    /// clears any stale requests scheduled by older builds.
    func cancelAll() {
        center.removeAllPendingRequests()
    }
}
