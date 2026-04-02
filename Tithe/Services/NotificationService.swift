import Foundation
import UserNotifications

// MARK: - Notification Service
// Handles all local notification scheduling for Tithe.
// Categories: focus reminders, streak nudges, session summaries, redirect encouragement.

final class NotificationService: ObservableObject {

    // MARK: - Published State

    @Published var isAuthorized: Bool = false

    // MARK: - Singleton

    static let shared = NotificationService()
    private let center = UNUserNotificationCenter.current()

    private init() {}

    // MARK: - Authorization

    func requestAuthorization() async {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            await MainActor.run {
                self.isAuthorized = granted
            }
        } catch {
            await MainActor.run {
                self.isAuthorized = false
            }
        }
    }

    // MARK: - Copy Bank (Notification Lines)

    /// All notification copy lives here, centralized and locked.
    /// Voice: Higher Self. Composed, unhurried, direct. No exclamation marks, no emojis.
    enum Copy {

        // Focus Reminders (scheduled before typical focus times)
        static let focusReminders: [String] = [
            "Your focus window is approaching. Set your intention.",
            "The next hour belongs to you. Begin when you are ready.",
            "A clear block of time is waiting. Step into it.",
        ]

        // Streak Nudges (when a streak is active but today's session hasn't started)
        static let streakNudges: [String] = [
            "You have held your attention for consecutive days. Today continues that.",
            "Your streak reflects a pattern worth protecting.",
        ]

        // Session Summaries (after a completed session)
        static let sessionComplete: [String] = [
            "Session complete. Your attention stayed where you placed it.",
            "That time is yours now. Well held.",
        ]

        // Redirect Encouragement (after a tithe was fulfilled)
        static let redirectComplete: [String] = [
            "Your tithe has been fulfilled. Even a lapse became something worthwhile.",
            "Attention redirected. Nothing was wasted.",
        ]

        // Re-engagement (user hasn't opened the app in 3+ days)
        static let reengagement: String =
            "It has been a few days. Your next session is ready when you are."
    }

    // MARK: - Notification Identifiers

    private enum Identifier {
        static let focusReminder = "tithe.focus.reminder"
        static let streakNudge = "tithe.streak.nudge"
        static let sessionSummary = "tithe.session.summary"
        static let redirectComplete = "tithe.redirect.complete"
        static let reengagement = "tithe.reengagement"
    }

    // MARK: - Schedule Focus Reminder

    /// Schedules a daily focus reminder at the user's preferred hour.
    /// Defaults to 9:00 AM if no preference is set.
    func scheduleDailyFocusReminder(hour: Int = 9, minute: Int = 0) {
        let content = UNMutableNotificationContent()
        content.title = "Tithe"
        content.body = Copy.focusReminders.randomElement() ?? Copy.focusReminders[0]
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: Identifier.focusReminder,
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

    // MARK: - Schedule Streak Nudge

    /// Schedules a streak nudge for the afternoon if the user has an active streak
    /// but hasn't completed today's session.
    func scheduleStreakNudge(currentStreak: Int) {
        guard currentStreak > 0 else { return }

        let content = UNMutableNotificationContent()
        content.title = "Tithe"
        content.body = Copy.streakNudges.randomElement() ?? Copy.streakNudges[0]
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = 14
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let request = UNNotificationRequest(
            identifier: Identifier.streakNudge,
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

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

    // MARK: - Fire Redirect Complete

    /// Fires after a tithe redirect (savings, donation, or workout) is fulfilled.
    func fireRedirectComplete() {
        let content = UNMutableNotificationContent()
        content.title = "Tithe"
        content.body = Copy.redirectComplete.randomElement() ?? Copy.redirectComplete[0]
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "\(Identifier.redirectComplete).\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

    // MARK: - Schedule Re-engagement

    /// Schedules a notification for 3 days from now. Should be reset every time the app opens.
    func scheduleReengagement() {
        // Cancel any existing re-engagement notification first
        center.removePendingNotificationRequests(withIdentifiers: [Identifier.reengagement])

        let content = UNMutableNotificationContent()
        content.title = "Tithe"
        content.body = Copy.reengagement
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: 3 * 24 * 60 * 60, // 3 days
            repeats: false
        )
        let request = UNNotificationRequest(
            identifier: Identifier.reengagement,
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

    // MARK: - Cancel All

    func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }

    // MARK: - Cancel by Category

    func cancelFocusReminders() {
        center.removePendingNotificationRequests(withIdentifiers: [Identifier.focusReminder])
    }

    func cancelStreakNudge() {
        center.removePendingNotificationRequests(withIdentifiers: [Identifier.streakNudge])
    }

    func cancelReengagement() {
        center.removePendingNotificationRequests(withIdentifiers: [Identifier.reengagement])
    }
}
