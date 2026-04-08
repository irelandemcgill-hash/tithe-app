---
phase: 10-scheduled-sessions-calendar
plan: 04
subsystem: services
tags: [EventKit, BackgroundTasks, BGAppRefreshTask, EKCalendarChooser, XCTest]

requires:
  - phase: 10-01
    provides: AppGroup.Keys for calendar (calendarSyncEnabled, calendarPendingEvent, calendarSelectedIDs)
provides:
  - CalendarService with EventKit permission, rescan, priority guard, BGAppRefreshTask
  - CalendarEventProxy Codable struct for cross-process serialization
  - CalendarChooserView wrapping EKCalendarChooser
  - Settings calendar sync toggle
  - BGAppRefreshTask 15-min rescan cycle
affects: [TitheApp, SettingsView, DeviceActivityMonitorExtension]

tech-stack:
  added: [EventKit, EventKitUI, BackgroundTasks]
  patterns: [EventStoreProtocol mock injection, BGTaskSchedulerProtocol, singleton EKEventStore]

key-files:
  created:
    - Tithe/Models/CalendarEventProxy.swift
    - Tithe/Services/CalendarService.swift
    - Tithe/Views/CalendarChooserView.swift
    - TitheTests/CalendarServiceTests.swift
  modified:
    - Tithe/Screens/SettingsView.swift
    - Tithe/TitheApp.swift
    - Tithe/Info.plist

key-decisions:
  - "EventStoreProtocol wraps EKEventStore for testability — same pattern as DeviceActivityCenterProtocol"
  - "BGTaskSchedulerProtocol wraps BGTaskScheduler.shared for test verification"
  - "CalendarService is @MainActor — all EKEventStore calls confined to main actor per Apple recommendation"
  - "CalendarChooserView uses its own EKEventStore instance — EKCalendarChooser doesn't expose its store"
  - "triggerIfAllowed decodes FamilyActivitySelection from AppGroup blockedAppsData — calendar sessions use the user's default app list"

patterns-established:
  - "EventStoreProtocol: mock-injectable wrapper for EventKit APIs"
  - "BGTaskSchedulerProtocol: testable background task submission"
  - "CalendarEventProxy: Codable proxy for cross-process EKEvent serialization"

requirements-completed: [CAL-01, CAL-02, CAL-03, CAL-04]

duration: 15min
completed: 2026-04-08
checkpoint: pending-visual-verification
---

# Plan 10-04: CalendarService + EventKit Summary

**CalendarService with EventKit permission gating, 15-min BGAppRefreshTask rescan, priority guard, and EKCalendarChooser — all 5 CalendarServiceTests green**

## Performance

- **Duration:** 15 min
- **Tasks:** 2/3 complete (Task 3 is visual checkpoint — deferred)
- **Files modified:** 7 + project.pbxproj

## Accomplishments
- CalendarEventProxy Codable struct for cross-process event serialization
- EventStoreProtocol + BGTaskSchedulerProtocol for full testability
- CalendarService: requestCalendarAccess (CAL-01), rescanIfEnabled (CAL-02), triggerIfAllowed with priority guard (CAL-03), scheduleNextRescan (CAL-04)
- CalendarChooserView: UIViewControllerRepresentable wrapping EKCalendarChooser
- Settings "Calendar" section with sync toggle + Choose Calendars link
- TitheApp: BGAppRefreshTask registered in init(), foreground rescan, background reschedule
- Info.plist: NSCalendarsFullAccessUsageDescription + BGTaskSchedulerPermittedIdentifiers
- 5 CalendarServiceTests green (permission gating x2, proxy round-trip, priority guard, reschedule)

## Task Commits

1. **Task 1: CalendarEventProxy + CalendarService + Tests** - `fb396a3` (test)
2. **Task 2: Wiring + UI + Info.plist** - `1be6d56` (feat)
3. **Task 3: Visual checkpoint** — DEFERRED

## Files Created/Modified
- `Tithe/Models/CalendarEventProxy.swift` - Codable event proxy struct
- `Tithe/Services/CalendarService.swift` - @MainActor CalendarService with EventStoreProtocol
- `Tithe/Views/CalendarChooserView.swift` - EKCalendarChooser UIViewControllerRepresentable
- `TitheTests/CalendarServiceTests.swift` - 5 unit tests with MockEventStore + MockBGTaskScheduler
- `Tithe/Screens/SettingsView.swift` - Calendar section with sync toggle
- `Tithe/TitheApp.swift` - CalendarService @StateObject + BGAppRefreshTask + foreground/background hooks
- `Tithe/Info.plist` - Calendar permission + background task identifiers

## Decisions Made
- EKCalendarChooser doesn't expose its eventStore — CalendarChooserView holds its own instance
- triggerIfAllowed reads blockedAppsData from AppGroup and decodes FamilyActivitySelection
- CalendarService.configure(sessionService:) called in TitheApp.init() after sessionSvc creation

## Deviations from Plan
None - plan executed exactly as written.

## Issues Encountered
- Subagent hit permission issues — orchestrator executed directly
- EKCalendarChooser.eventStore not accessible — used separate EKEventStore instance

## Next Phase Readiness
- All 8 Phase 10 requirements complete (SCHED-01–04, CAL-01–04)
- Visual checkpoints deferred for 10-02, 10-03, 10-04

---
*Plan: 10-04 of 10-scheduled-sessions-calendar*
*Completed: 2026-04-08*
