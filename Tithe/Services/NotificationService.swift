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

// MARK: - Notification Service
// Handles all local notification scheduling for Tithe.
// Categories: focus reminders, session summaries, re-engagement, redirect
// encouragement, audit check-in.

final class NotificationService: ObservableObject {

    // MARK: - Published State

    @Published var isAuthorized: Bool = false

    // MARK: - Singleton

    static let shared = NotificationService()
    private let center = UNUserNotificationCenter.current()

    private init() {
        // Register default values so bool(forKey:) returns true before user has set preferences.
        UserDefaults.standard.register(defaults: [
            NotificationPreferenceKeys.notifRemindersEnabled:    true,
            NotificationPreferenceKeys.notifStreaksEnabled:       true,
            NotificationPreferenceKeys.notifSummariesEnabled:     true,
            NotificationPreferenceKeys.notifSubscriptionEnabled:  true
        ])
    }

    // MARK: - Authorization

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
    func refreshScheduledNotifications() {
        scheduleWeeklySummary()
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

        center.add(request)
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
    func scheduleTrialUpsellNotifications(trialExpirationDate: Date) {
        guard UserDefaults.standard.bool(forKey: NotificationPreferenceKeys.notifSubscriptionEnabled) else { return }

        // Guard — only schedule once.
        guard let defaults = UserDefaults(suiteName: AppGroup.suiteName),
              !defaults.bool(forKey: AppGroup.Keys.upsellNotificationsScheduled) else { return }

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
            center.add(request)
        }

        // Set guard so we never double-schedule on subsequent launches.
        defaults.set(true, forKey: AppGroup.Keys.upsellNotificationsScheduled)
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
            center.add(request)
        }
    }

    // MARK: - Cancel Subscription Notifications

    /// Cancels all pending day 11-14 upsell notifications.
    /// Call this when the user subscribes to stop further upsell messaging.
    func cancelUpsellNotifications() {
        center.removePendingNotificationRequests(withIdentifiers: SubscriptionIdentifier.allUpsell)
    }

    /// Cancels all pending post-trial weekly notifications.
    /// Call this when the user subscribes after trial expiry.
    func cancelPostTrialNotifications() {
        center.removePendingNotificationRequests(withIdentifiers: SubscriptionIdentifier.allPostTrial)
    }

    /// Convenience: cancels both upsell and post-trial notifications.
    /// Call this on any successful subscription (trial start → paid, or post-trial → paid).
    func cancelAllSubscriptionNotifications() {
        cancelUpsellNotifications()
        cancelPostTrialNotifications()
    }

    // MARK: - Schedule Reminder (fires 5 min before a recurring focus schedule)

    /// Schedules a weekly repeating reminder 5 minutes before a scheduled focus session.
    /// One notification per schedule per weekday. Gated by the Reminders category preference.
    func scheduleScheduleReminder(scheduleId: UUID, scheduleName: String, startHour: Int, startMinute: Int, weekday: Int) {
        guard UserDefaults.standard.bool(forKey: NotificationPreferenceKeys.notifRemindersEnabled) else { return }

        let identifier = "\(Identifier.scheduleReminder).\(scheduleId.uuidString)"
        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        let content = UNMutableNotificationContent()
        content.title = "Tithe"

        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        var timeComponents = DateComponents()
        timeComponents.hour = startHour
        timeComponents.minute = startMinute
        let timeString = formatter.string(from: Calendar.current.date(from: timeComponents) ?? Date())
        content.body = "Your \(timeString) focus session starts in 5 minutes. Time to show up."
        content.sound = .default

        // Compute 5-minute-before time
        var reminderMinute = startMinute - 5
        var reminderHour = startHour
        if reminderMinute < 0 {
            reminderMinute += 60
            reminderHour -= 1
            if reminderHour < 0 { reminderHour = 23 }
        }

        var triggerComponents = DateComponents()
        triggerComponents.weekday = weekday
        triggerComponents.hour = reminderHour
        triggerComponents.minute = reminderMinute
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: true)

        center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
    }

    /// Cancels the scheduled reminder for a specific schedule.
    func cancelScheduleReminder(scheduleId: UUID) {
        let identifier = "\(Identifier.scheduleReminder).\(scheduleId.uuidString)"
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
    }

    // MARK: - Calendar Session Alert (fires 5 min before a calendar-triggered session)

    /// Schedules a one-shot alert 5 minutes before a calendar-triggered focus session.
    /// Only fires if the alert date is in the future. Gated by the Reminders category preference.
    func scheduleCalendarAlert(eventId: String, eventTitle: String, sessionStartDate: Date) {
        guard UserDefaults.standard.bool(forKey: NotificationPreferenceKeys.notifRemindersEnabled) else { return }

        let identifier = "\(Identifier.calendarAlert).\(eventId)"
        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        let content = UNMutableNotificationContent()
        content.title = "Tithe"
        content.body = "Focus session starting for '\(eventTitle)' in 5 minutes. You chose this."
        content.sound = .default

        guard let alertDate = Calendar.current.date(byAdding: .minute, value: -5, to: sessionStartDate) else { return }
        guard alertDate > Date() else { return }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: alertDate.timeIntervalSinceNow, repeats: false)
        center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
    }

    // MARK: - Weekly Summary (fires every Sunday at 7pm)

    /// Schedules the recurring weekly summary notification for Sunday at 7:00 PM.
    /// Gated by the Summaries category preference. Safe to call multiple times — cancels before re-scheduling.
    func scheduleWeeklySummary() {
        guard UserDefaults.standard.bool(forKey: NotificationPreferenceKeys.notifSummariesEnabled) else {
            center.removePendingNotificationRequests(withIdentifiers: [Identifier.weeklySummary])
            return
        }

        center.removePendingNotificationRequests(withIdentifiers: [Identifier.weeklySummary])

        let content = UNMutableNotificationContent()
        content.title = "Your Week in Focus"
        content.body = "Another week of showing up. Check your session history to see how far you've come."
        content.sound = .default

        var components = DateComponents()
        components.weekday = 1  // Sunday
        components.hour = 19    // 7:00 PM
        components.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        center.add(UNNotificationRequest(identifier: Identifier.weeklySummary, content: content, trigger: trigger))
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

        center.add(request)
    }

    /// Cancels any pending audit check-in notification.
    func cancelAuditCheckIn() {
        center.removePendingNotificationRequests(withIdentifiers: [Identifier.auditCheckIn])
    }

    // MARK: - Cancel All

    /// Removes every pending Tithe notification. Called on sign-out so a
    /// signed-out user stops receiving session/summary/audit pings; also
    /// clears any stale requests scheduled by older builds.
    func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }
}
