---
phase: 12-plaid-ach-settings-notifications-session-history
plan: 03
subsystem: ui, notifications
tags: [swift, swiftui, usernotifications, appstorage, userdefaults]

# Dependency graph
requires:
  - phase: 12-00
    provides: SchemaV2 + FocusSchedule model on disk
  - phase: 12-02
    provides: SessionHistoryView navigation link in SettingsView

provides:
  - NotificationPreferenceKeys enum with 4 UserDefaults.standard keys
  - scheduleScheduleReminder / cancelScheduleReminder — weekly repeating 5-min-before reminders
  - scheduleCalendarAlert — one-shot 5-min-before calendar session alert
  - scheduleWeeklySummary / cancelWeeklySummary — recurring Sunday 7pm summary
  - refreshScheduledNotifications() — foreground refresh call in TitheApp
  - Per-category notification toggles in SettingsView (Reminders, Streaks, Summaries, Subscription)
  - Category preference guards on all scheduled notification methods

affects:
  - Phase 13 (any plan touching NotificationService or SettingsView)
  - CalendarService (should call scheduleCalendarAlert when a calendar session is detected)

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Per-category UserDefaults.standard preference guard at top of each schedule method
    - UserDefaults.register(defaults:) in service init for bool defaults without explicit set
    - @AppStorage on SettingsView bound to same keys as UserDefaults guards — consistent key names
    - refreshScheduledNotifications() pattern: foreground hook in TitheApp for idempotent reschedule

key-files:
  created: []
  modified:
    - Tithe/Services/NotificationService.swift
    - Tithe/Screens/SettingsView.swift
    - Tithe/Services/ScheduleService.swift
    - Tithe/TitheApp.swift

key-decisions:
  - "NotificationPreferenceKeys uses UserDefaults.standard (not App Group) — extensions don't need category prefs"
  - "scheduleScheduleReminder uses per-schedule identifier prefix tithe.schedule.reminder.{uuid} — one notification per schedule per weekday"
  - "scheduleWeeklySummary is idempotent: cancels then reschedules; also cancels when summaries are disabled"
  - "fireSessionComplete and fireRedirectComplete NOT gated — immediate feedback during active use"
  - "FocusSchedule has no name property — scheduleName passed as empty string from ScheduleService"

patterns-established:
  - "Category guard pattern: guard UserDefaults.standard.bool(forKey: NotificationPreferenceKeys.notif*Enabled) else { return }"
  - "notifToggleRow: private helper func in SettingsView for DRY toggle row layout"
  - "Disabled toggles when OS permission not granted (.disabled(!notifications.isAuthorized))"

requirements-completed: [SETT-02, SETT-01]

# Metrics
duration: 5min
completed: 2026-04-09
---

# Phase 12 Plan 03: Notifications + Settings Category Toggles Summary

**Per-category notification system with schedule reminders (5 min before), calendar alerts, weekly Sunday summary, and 4-toggle Settings UI replacing the master notification toggle**

## Performance

- **Duration:** 5 min
- **Started:** 2026-04-09T16:29:56Z
- **Completed:** 2026-04-09T16:35:00Z
- **Tasks:** 2
- **Files modified:** 4

## Accomplishments
- Added 3 new notification types: scheduleScheduleReminder (weekly repeating, 5 min before), scheduleCalendarAlert (one-shot, 5 min before), scheduleWeeklySummary (every Sunday 7 PM)
- Added NotificationPreferenceKeys enum + UserDefaults defaults registration; gated all 5 existing scheduled methods (dailyFocusReminder, streakNudge, reengagement, trialUpsell, postTrial) with category guards
- Replaced master Settings notification toggle with 4 per-category toggles (Reminders, Streaks, Summaries, Subscription); toggles disabled when OS permission not granted
- Wired ScheduleService.register/unregister to schedule/cancel reminder notifications; TitheApp calls refreshScheduledNotifications on foreground

## Task Commits

Each task was committed atomically:

1. **Task 1: Add notification types + category preference guards** - `cad9683` (feat)
2. **Task 2: Replace Settings master toggle with category toggles + wire schedule reminders** - `4c4f153` (feat)

**Plan metadata:** (docs commit follows)

## Files Created/Modified
- `Tithe/Services/NotificationService.swift` - NotificationPreferenceKeys enum, defaults registration, 3 new methods + cancel methods, category guards on existing methods, refreshScheduledNotifications()
- `Tithe/Screens/SettingsView.swift` - 4 @AppStorage properties, replaced master toggle with 4 per-category toggle rows + notifToggleRow helper, OS permission note
- `Tithe/Services/ScheduleService.swift` - register() calls scheduleScheduleReminder; unregister() calls cancelScheduleReminder
- `Tithe/TitheApp.swift` - calls refreshScheduledNotifications() in .active scenePhase block

## Decisions Made
- NotificationPreferenceKeys uses UserDefaults.standard (not App Group) — extensions have no need for notification category preferences
- scheduleScheduleReminder uses per-UUID identifier so each schedule gets its own notification slot; single weekday per schedule (FocusSchedule model is per-day)
- scheduleWeeklySummary is idempotent and self-cancelling when category is disabled — safe to call on every foreground
- fireSessionComplete and fireRedirectComplete are not gated because they fire during active user interaction, not as background reminders
- FocusSchedule model has no `name` property — scheduleName passed as empty string from ScheduleService (notification body uses time format only)

## Deviations from Plan

None - plan executed exactly as written. One minor adaptation: FocusSchedule has no `name` property (plan showed `schedule.name` in pseudocode), so empty string was passed for scheduleName — this is consistent with the notification body copy using time-based formatting rather than schedule name.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Notification system is complete for SETT-01 and SETT-02 requirements
- CalendarService can call `NotificationService.shared.scheduleCalendarAlert(eventId:eventTitle:sessionStartDate:)` when a calendar-triggered session is detected — method is ready but not yet wired to CalendarService
- Phase 13 can rely on per-category notification preferences being set and guarded across all notification paths

---
*Phase: 12-plaid-ach-settings-notifications-session-history*
*Completed: 2026-04-09*
