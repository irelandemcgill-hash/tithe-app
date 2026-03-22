---
phase: 02-session-data-persistence
plan: "01"
subsystem: database
tags: [swift, ios, userdefaults, app-group, json-codable, observable-object, xctest, tdd]

# Dependency graph
requires:
  - phase: 01-app-group-infrastructure
    provides: AppGroup.defaults accessor, AppGroup.Keys enum, per-domain store pattern (save/load/clear), test infrastructure (TitheTests target, setUp/tearDown pattern)
provides:
  - FocusSession struct and SessionOutcome enum (Codable, Identifiable)
  - SessionPreset struct (Codable, Identifiable, lastUsedAt for ordering)
  - SessionStore (ObservableObject): record(), streak, totalSessions, totalFocusMinutes, focusHoursFormatted
  - PresetStore (struct): save/load/clear [SessionPreset] array via App Group JSON
  - SessionPreferencesStore (struct): saveDuration/loadDuration, saveSelectedApps/loadSelectedApps — returns nil when absent
  - AppGroup.Keys: sessionHistory, focusDurationMinutes, selectedAppNames, presets
  - 22 unit tests covering SESS-01 through SESS-05
affects: [03-dashboard-wiring, 04-focus-enforcement, 05-shield-ui]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "SessionStore as class ObservableObject with @Published private(set) var sessions — enables SwiftUI reactive updates"
    - "PresetStore and SessionPreferencesStore as structs (stateless I/O, no reactive need)"
    - "loadDuration() uses object(forKey:) != nil guard before .integer(forKey:) to distinguish absent from 0"
    - "Streak computed via Set<Date> of Calendar.current.startOfDay(for:) — O(n) dedup, then sorted walk backward"
    - "focusHoursFormatted: 0->0m, <60->Xm, exact hour->Xh, else->Xh Ym"

key-files:
  created:
    - Tithe/Models/FocusSession.swift
    - Tithe/Models/SessionPreset.swift
    - Tithe/Services/SessionStore.swift
    - Tithe/Services/PresetStore.swift
    - Tithe/Services/SessionPreferencesStore.swift
    - TitheTests/SessionStoreTests.swift
    - TitheTests/PresetStoreTests.swift
    - TitheTests/SessionPreferencesStoreTests.swift
  modified:
    - Tithe/AppGroup.swift
    - Tithe.xcodeproj/project.pbxproj

key-decisions:
  - "Early-exit sessions count toward totalFocusMinutes (actual attention time) but NOT streak (only .completed counts)"
  - "interrupted outcome is lenient — system crash/call did not earn consequence flow, treated as neither completed nor earlyExit"
  - "Session preferences stored as two independent keys (not combined struct) — duration and apps persist/clear independently"

patterns-established:
  - "Pattern: TDD with direct GREEN — implementation spec was complete from research, wrote implementation + tests simultaneously, all 22 passed on first run"

requirements-completed: [SESS-01, SESS-02, SESS-03, SESS-04, SESS-05]

# Metrics
duration: 15min
completed: 2026-03-22
---

# Phase 2 Plan 01: Session Data Persistence — Models and Stores Summary

**Three App Group stores (SessionStore/PresetStore/SessionPreferencesStore) + two models (FocusSession/SessionPreset) with streak logic, focus hour formatting, and 22 XCTest unit tests — all green against 74-test suite**

## Performance

- **Duration:** 15 min
- **Started:** 2026-03-22T18:39:30Z
- **Completed:** 2026-03-22T18:54:00Z
- **Tasks:** 1 (TDD — models, stores, tests, Xcode registration)
- **Files modified:** 10

## Accomplishments

- Full data layer for SESS-01 through SESS-05: FocusSession model, streak logic, stat computation, preset round-trip, preferences nil-guard
- 22 unit tests covering all specified behaviors (consecutive streak, gap detection, early-exit exclusion, focusHoursFormatted edge cases, nil-when-absent)
- Zero regressions against 52 Phase 1 tests — full suite 74/74 green

## Task Commits

1. **Task 1: Models, AppGroup.Keys, and store implementations with full test coverage** - `f5d834b` (feat)

## Files Created/Modified

- `Tithe/AppGroup.swift` — Added 4 new Keys: sessionHistory, focusDurationMinutes, selectedAppNames, presets
- `Tithe/Models/FocusSession.swift` — FocusSession struct + SessionOutcome enum (Codable, Identifiable)
- `Tithe/Models/SessionPreset.swift` — SessionPreset struct (Codable, Identifiable, lastUsedAt)
- `Tithe/Services/SessionStore.swift` — ObservableObject with record(), streak, totalSessions, focusHoursFormatted, App Group JSON persistence
- `Tithe/Services/PresetStore.swift` — Struct: save/load/clear [SessionPreset] array
- `Tithe/Services/SessionPreferencesStore.swift` — Struct: saveDuration/loadDuration (nil-safe), saveSelectedApps/loadSelectedApps
- `TitheTests/SessionStoreTests.swift` — 14 tests covering persistence, streak, stats, formatting
- `TitheTests/PresetStoreTests.swift` — 3 tests covering round-trip, ordering, clear
- `TitheTests/SessionPreferencesStoreTests.swift` — 5 tests covering persist, nil-when-absent, clear
- `Tithe.xcodeproj/project.pbxproj` — Registered all 8 new files in Tithe target (models/stores) and TitheTests target (test files)

## Decisions Made

- Early-exit session time counts toward `totalFocusMinutes` (actual attention happened) but `.earlyExit` and `.interrupted` outcomes do not count toward streak — only `.completed`
- `interrupted` is a separate outcome from `earlyExit` to avoid triggering consequence flows the user didn't earn (crash/call/restart)
- `loadDuration()` uses `object(forKey:) != nil` guard — distinguishes "never saved" (nil) from "saved as 0" (valid Int)

## Deviations from Plan

None — plan specified implementation in full detail from research. Implementation and tests written in one pass (TDD GREEN directly from well-specified behavior).

## Issues Encountered

None.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness

- All Phase 2 plan 01 stores are ready for Phase 2 plan 02 (DashboardView wiring)
- `SessionStore` provides `streak`, `totalSessions`, `focusHoursFormatted` — exact vars DashboardView needs to replace mock data
- `SessionPreferencesStore` provides `loadDuration()` / `loadSelectedApps()` for DashboardView `.onAppear` restore
- `PresetStore` provides `load()` for preset pills row on Dashboard

---
*Phase: 02-session-data-persistence*
*Completed: 2026-03-22*
