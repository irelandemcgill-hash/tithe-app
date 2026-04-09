---
phase: 10-scheduled-sessions-calendar
verified: 2026-04-09T12:00:00Z
status: human_needed
score: 3/3 must-haves verified
re_verification: false
human_verification:
  - test: "Quick Focus scroll wheel on Dashboard"
    expected: "Wheel picker (5-120 min, 5-min steps) replaces Stepper; haptic detent on scroll; compact summary updates; preset pill snaps wheel; Start launches session directly"
    why_human: "Visual/haptic behavior cannot be verified programmatically"
  - test: "Schedule CRUD flow in Settings"
    expected: "Settings > My Schedules shows empty state; + creates new schedule with day/time/apps/redirect; edit pre-fills; toggle persists; context-menu delete removes"
    why_human: "UI flow, SwiftData persistence, and FamilyActivityPicker behavior need manual verification"
  - test: "Calendar integration flow in Settings"
    expected: "Calendar section shows sync toggle; enabling requests EventKit permission; Choose Calendars opens EKCalendarChooser; selection persists across reopens"
    why_human: "EventKit permission dialog and EKCalendarChooser are system UI requiring manual interaction"
---

# Phase 10: Scheduled Sessions + Calendar Verification Report

**Phase Goal:** Users can create recurring focus schedules that auto-activate at configured times, start ad-hoc Quick Focus sessions, and optionally let confirmed calendar events trigger sessions
**Verified:** 2026-04-09
**Status:** human_needed
**Re-verification:** No -- initial verification

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | User can create a focus schedule with day of week, start/end time, app list, redirect method, and amount; the schedule appears in Settings and activates automatically at the configured time via DeviceActivitySchedule | VERIFIED | ScheduleEditorView.swift has day picker (1-7), DatePicker for start/end time, FamilyActivityPicker, redirect method segmented control, amount field. Save calls modelContext.insert + scheduleService.register. ScheduleListView shows @Query list. SettingsView has NavigationLink to ScheduleListView. ScheduleService.register calls DeviceActivityCenter.startMonitoring with weekday+hour+minute DateComponents, repeats: true. |
| 2 | User can start a Quick Focus session from the Dashboard using a scroll-wheel duration picker without selecting a preset | VERIFIED | DashboardView.swift line 350: Picker with .pickerStyle(.wheel), 5-120 min range. UISelectionFeedbackGenerator on onChange. Start button at line 379 calls sessionService.startSession directly when blockedAppsData exists. Compact summary at line 363 shows duration/amount/apps. |
| 3 | User can opt in to calendar integration via a Settings toggle; on toggle, EventKit permission is requested; confirmed calendar events within 15 minutes auto-trigger a focus session | VERIFIED | SettingsView has calendarSyncEnabled toggle; onChange calls calendarService.requestCalendarAccess(). CalendarService.requestCalendarAccess only calls requestFullAccessToEvents when .notDetermined. rescanIfEnabled fetches events within 15 min, filters by .confirmed status, calls triggerIfAllowed with priority guard. BGAppRefreshTask registered in TitheApp.init() with "tithe.calendar.rescan". Foreground rescan on scenePhase .active. Background reschedule on scenePhase .background. |

**Score:** 3/3 truths verified

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `Tithe/Services/ScheduleService.swift` | SessionSource enum, DeviceActivityCenterProtocol, ScheduleService class | VERIFIED | 137 lines. SessionSource with 4 cases. register/unregister/reRegisterAll/makeWeeklySchedule all substantive. |
| `Tithe/AppGroup.swift` | Phase 10 schedule + calendar keys | VERIFIED | schedulePrefix, scheduleDeferredID, calendarSyncEnabled, calendarPendingEvent, calendarSelectedIDs all present |
| `TitheTests/ScheduleServiceTests.swift` | 6 unit tests | VERIFIED | 195 lines. 6 tests with MockDeviceActivityCenter covering creation, per-schedule config, weekly components, SessionSource enum, idempotent re-registration, disabled schedule stops monitoring |
| `Tithe/Screens/DashboardView.swift` | Scroll wheel Quick Focus card | VERIFIED | pickerStyle(.wheel), UISelectionFeedbackGenerator, compact summary, direct startSession call, "Change apps" link |
| `Tithe/Screens/Schedules/ScheduleListView.swift` | Schedule list with CRUD | VERIFIED | 139 lines. @Query, enable toggle, context menu delete, tap-to-edit, empty state |
| `Tithe/Screens/Schedules/ScheduleEditorView.swift` | Create/edit schedule sheet | VERIFIED | 245 lines. @State staged edits, day/time/app/redirect sections, save validates endTime > startTime, calls register |
| `Tithe/Models/CalendarEventProxy.swift` | Codable event proxy struct | VERIFIED | 8 lines. Codable + Equatable with eventIdentifier, calendarTitle, startDate, endDate |
| `Tithe/Services/CalendarService.swift` | EventKit + BGAppRefreshTask + priority guard | VERIFIED | 137 lines. @MainActor, EventStoreProtocol, requestCalendarAccess, rescanIfEnabled, triggerIfAllowed with priority guard, scheduleNextRescan, fetchUpcomingEvents |
| `Tithe/Views/CalendarChooserView.swift` | EKCalendarChooser UIViewControllerRepresentable | VERIFIED | 51 lines. Wraps EKCalendarChooser with pre-selection restore and calendarChooserDidFinish saving |
| `TitheTests/CalendarServiceTests.swift` | 5 unit tests for CAL-01 through CAL-04 | VERIFIED | 136 lines. MockEventStore + MockBGTaskScheduler. Tests permission gating (x2), proxy round-trip, priority guard, reschedule |
| `Tithe/Info.plist` | NSCalendarsFullAccessUsageDescription + BGTaskSchedulerPermittedIdentifiers | VERIFIED | Both keys present with correct values |
| `Tithe/TitheApp.swift` | ScheduleService + CalendarService @StateObject, foreground/background hooks | VERIFIED | scheduleService and calendarService as @StateObject, BGTaskScheduler.register in init, reRegisterAll on .active, rescanIfEnabled on .active, scheduleNextRescan on .background |
| `Tithe/Screens/SettingsView.swift` | Schedules section + Calendar section | VERIFIED | NavigationLink to ScheduleListView, calendarSyncEnabled toggle, Choose Calendars NavigationLink |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| ScheduleService.swift | DeviceActivityCenter | startMonitoring(_:during:) | WIRED | Line 70: center.startMonitoring(activityName, during: deviceSchedule) |
| AppGroup.swift | DeviceActivityMonitorExtension | tithe.schedule.{uuid} keys | WIRED | schedulePrefix + uuid pattern used in register/unregister |
| ScheduleEditorView.swift | ScheduleService.register | Save tap | WIRED | Lines 201, 212: scheduleService.register called on save for both edit and create paths |
| TitheApp.swift | ScheduleService.reRegisterAll | scenePhase .active | WIRED | Line 237: scheduleService.reRegisterAll(schedules: schedules) in .active handler |
| TitheApp.swift | CalendarService.rescanIfEnabled | scenePhase .active + BGTask | WIRED | Line 238: Task { await calendarService.rescanIfEnabled() } + line 95 in BGTask handler |
| CalendarService.swift | SessionService.startSession | triggerIfAllowed priority guard | WIRED | Lines 90-102: guard !(sessionService?.phase.isActive), then startSession call |
| CalendarService.swift | AppGroup.Keys.calendarPendingEvent | rescanIfEnabled JSON encode | WIRED | Line 81: AppGroup.defaults.set(data, forKey: AppGroup.Keys.calendarPendingEvent) |
| DashboardView.swift | SessionService.startSession | Start button | WIRED | Line 379: sessionService.startSession(durationMinutes:activitySelection:) |
| DashboardView.swift | SessionPreferencesStore | focusDurationMinutes restore | WIRED | Line 185: SessionPreferencesStore().loadDuration() on appear |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|------------|-------------|--------|----------|
| SCHED-01 | 10-01, 10-03 | User can create a focus schedule with day of week, start time, end time, and app list | SATISFIED | ScheduleEditorView with all fields; ScheduleListView for viewing; ScheduleService.register for DeviceActivity |
| SCHED-02 | 10-01, 10-03 | Each schedule can have its own redirect method and amount | SATISFIED | ScheduleEditorView has redirect method segmented control + amount field; per-schedule AppGroup keys written |
| SCHED-03 | 10-01, 10-03 | Scheduled sessions auto-activate via DeviceActivitySchedule at the configured time | SATISFIED | makeWeeklySchedule builds recurring DateComponents; startMonitoring called on register; reRegisterAll on foreground |
| SCHED-04 | 10-01, 10-02 | User can start a Quick Focus (ad-hoc session with scroll wheel duration picker) | SATISFIED | DashboardView Picker(.wheel) 5-120 min; direct startSession call; SessionSource.adHoc enum case |
| CAL-01 | 10-04 | User can opt in to calendar integration via Settings toggle (EventKit permission requested on toggle) | SATISFIED | SettingsView calendarSyncEnabled toggle; onChange calls requestCalendarAccess; only requests when .notDetermined |
| CAL-02 | 10-04 | Confirmed calendar events auto-trigger focus sessions using CalendarEventProxy via App Group | SATISFIED | CalendarService.rescanIfEnabled fetches events, filters .confirmed, encodes CalendarEventProxy to AppGroup, calls triggerIfAllowed |
| CAL-03 | 10-04 | Calendar-triggered sessions defer to active sessions (never override a running session) | SATISFIED | triggerIfAllowed line 90: guard !(sessionService?.phase.isActive ?? false) |
| CAL-04 | 10-04 | BGAppRefreshTask rescans calendar every 15 minutes with foreground rescan fallback | SATISFIED | BGAppRefreshTask registered in TitheApp.init with "tithe.calendar.rescan"; scheduleNextRescan sets 15-min interval; foreground rescan on .active; background reschedule on .background |

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| None | - | - | - | No anti-patterns detected in Phase 10 files |

### Human Verification Required

### 1. Quick Focus Scroll Wheel (Plan 10-02)

**Test:** Build and run on iPhone 16 simulator. Navigate to Dashboard. Verify beginFocusCard shows a scroll wheel picker (not a Stepper). Scroll the wheel and verify haptic ticks. Verify compact summary updates. Tap a preset pill -- verify wheel snaps to preset duration. Tap Start Focus -- verify session starts immediately. Tap "Change apps" -- verify setup modal opens. Confirm picker does not clip or show white background.
**Expected:** Wheel picker with 5-120 min range in 5-min steps, haptic feedback on each tick, compact summary showing "{N} min . ${amount} to {method} . {count} apps blocked", direct session start
**Why human:** Visual appearance, haptic feedback, and picker clipping behavior cannot be verified programmatically

### 2. Schedule CRUD Flow (Plan 10-03)

**Test:** Navigate to Settings > My Schedules. Verify empty state. Tap + to create schedule. Set day/time/apps/redirect. Save and verify it appears in list. Tap to edit and verify pre-fill. Toggle enabled/disabled. Context-menu delete. Background and foreground the app to confirm no crash.
**Expected:** Full CRUD working with SwiftData persistence, FamilyActivityPicker integration, enable toggle immediate response
**Why human:** SwiftData persistence, FamilyActivityPicker system UI, and navigation flow need manual testing

### 3. Calendar Integration Flow (Plan 10-04)

**Test:** Navigate to Settings > Calendar Integration. Enable toggle -- verify EventKit permission dialog. After granting, verify "Choose Calendars" link appears. Tap it and verify EKCalendarChooser opens. Select calendars, tap Done, reopen to verify persistence.
**Expected:** System permission dialog with correct description text, EKCalendarChooser with pre-selection restore
**Why human:** EventKit permission dialog and EKCalendarChooser are system UI requiring manual interaction

### Gaps Summary

No gaps found. All 8 requirements (SCHED-01 through SCHED-04, CAL-01 through CAL-04) are implemented with substantive code and proper wiring. All artifacts exist at the expected paths, contain real implementations (no stubs), and are connected through the app's dependency graph.

Three visual checkpoints were deferred during execution and need human verification: the Quick Focus scroll wheel (10-02), Schedule CRUD flow (10-03), and Calendar integration flow (10-04).

---

_Verified: 2026-04-09_
_Verifier: Claude (gsd-verifier)_
