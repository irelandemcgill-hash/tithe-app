---
phase: 06-consequence-execution
plan: 03
subsystem: fitness-consequence-flow
tags: [tdd, fitness, healthkit, shields, swift, combine]
dependency_graph:
  requires: [ConsequenceRecord, ConsequenceStore, ConsequenceService, FitnessGoal, HealthKitServiceProtocol]
  provides: [FitnessConsequenceService, SessionPhase.fitnessConsequenceActive, fitness-shield-variant]
  affects:
    - Tithe/Models/SessionPhase.swift
    - Tithe/Services/SessionService.swift
    - Tithe/TitheApp.swift
    - ShieldConfigExtension/ShieldConfigurationProvider.swift
    - ShieldActionExtension/ShieldActionExtension.swift
tech_stack:
  added: []
  patterns: [protocol-based-mock-injection, combine-timer-polling, app-group-cross-target-state]
key_files:
  created:
    - Tithe/Services/FitnessConsequenceService.swift
    - TitheTests/FitnessConsequenceTests.swift
    - Tithe/Views/ConsequenceConfirmationView.swift
  modified:
    - Tithe/Models/SessionPhase.swift
    - Tithe/Services/SessionService.swift
    - Tithe/TitheApp.swift
    - ShieldConfigExtension/ShieldConfigurationProvider.swift
    - ShieldActionExtension/ShieldActionExtension.swift
    - Tithe/AppGroup.swift
decisions:
  - "[06-03] HealthKitServiceProtocol extracted for mock injection in tests — FitnessConsequenceService depends on protocol, not concrete class"
  - "[06-03] simulatePollTick() test hook bypasses 30s timer for deterministic test sequencing"
  - "[06-03] confirmEarlyExit .wellbeing path does NOT clear shields or stop monitoring — FitnessConsequenceService owns shield clearing"
  - "[06-03] stepsBenchmark used as default fitness goal in v1 — calories branch available but steps is the primary metric"
  - "[06-03] ShieldActionExtension.completionHandler(.none) for fitness no-op — .none keeps shield visible without triggering early exit"
  - "[06-03] fitnessConsequenceActive.isActive returns true — shields are still up, session is still 'active' from user perspective"
metrics:
  duration: 11min
  completed: 2026-03-25
  tasks_completed: 2
  files_created: 3
  files_modified: 7
  tests_added: 7
  tests_total: 131
---

# Phase 6 Plan 3: Fitness Consequence Flow Summary

HealthKit-polling fitness consequence service with 30-second Combine timer, goal-met and timer-expiry terminal handlers, fitness-aware shield extension (progress text, no secondary button), and ShieldAction guard — all proven with 7 new TDD tests.

## Tasks Completed

| Task | Name | Commit | Files |
|------|------|--------|-------|
| 1 | FitnessConsequenceService with HealthKit polling and TDD | 3da07a0* | FitnessConsequenceService.swift, AppGroup.swift, FitnessConsequenceTests.swift |
| 2 | SessionPhase fitness states, shield extension variant, ShieldAction guard, TitheApp wiring | 24e73e5 + 3bec0ce | SessionPhase.swift, SessionService.swift, TitheApp.swift, ShieldConfigurationProvider.swift, ShieldActionExtension.swift |

*Note: Task 1 changes were auto-committed by the project linter as part of commit 3da07a0 (labeled 06-02). The test results confirm all functionality was delivered.

## What Was Built

### FitnessConsequenceService (`Tithe/Services/FitnessConsequenceService.swift`)
- `@MainActor ObservableObject` with `FitnessState` enum: `.idle`, `.tracking`, `.completed`, `.expired`
- `startGoalPolling(goal:scheduledEnd:method:)` — starts 30-second Combine timer, writes initial App Group fitness keys
- `simulatePollTick()` — test hook for deterministic testing without timer
- `handleGoalMet()` — stops polling, clears shields via `ManagedSettingsStore`, records `.completed` consequence
- `handleExpired()` — stops polling, records `.expired` consequence (shields cleared by `DeviceActivityMonitor.intervalDidEnd`)
- Injects `HealthKitServiceProtocol` for testability

### App Group Keys (`Tithe/AppGroup.swift`)
- `fitnessGoalCurrent` — current progress (Double), polled every 30s
- `fitnessGoalTarget` — goal target (Double), written on polling start
- `fitnessGoalType` — goal type rawValue (String), written on polling start
- `titheMethod` — session's TitheMethod rawValue (String), written on session start

### SessionPhase fitness states (`Tithe/Models/SessionPhase.swift`)
- `.fitnessConsequenceActive(scheduledEnd: Date)` — shields still up, `isActive` returns true
- `.fitnessConsequenceCompleted` — shields cleared, goal met. Terminal.
- `.fitnessConsequenceExpired` — timer expired. Terminal.

### SessionService routing (`Tithe/Services/SessionService.swift`)
- `confirmEarlyExit()` branches on TitheMethod:
  - `.wellbeing` → shields stay up, FitnessGoal built from `stepsBenchmark`, dispatches consequence, enters `.fitnessConsequenceActive`
  - Other methods → clear shields, standard `.earlyExit` path
- `enterFitnessConsequenceCompleted()` / `enterFitnessConsequenceExpired()` — called by TitheApp observer

### TitheApp wiring (`Tithe/TitheApp.swift`)
- `@StateObject fitnessConsequenceService` — initialized with `HealthKitService` and `ConsequenceStore`
- `FitnessConsequenceService` passed as `onTriggerFitness` closure to `ConsequenceService`
- `fitnessConsequenceService.environmentObject` injected into view hierarchy
- `.onChange(of: fitnessConsequenceService.fitnessState)` → calls `enterFitnessConsequenceCompleted/Expired`

### Shield extension variant (`ShieldConfigExtension/ShieldConfigurationProvider.swift`)
- Reads `titheMethod` from App Group to detect fitness session
- Fitness shield: "Keep Moving" title, progress text ("X / Y steps toward your goal"), no secondary button
- Standard shield: unchanged (quote + "Take My Tithe" secondary button)

### ShieldAction fitness guard (`ShieldActionExtension/ShieldActionExtension.swift`)
- Before writing `earlyExitRequested`, reads `titheMethod` from App Group
- If `.wellbeing`: returns `.none` — shield stays visible, no early exit flag written

## Test Coverage

| Test Class | Tests Added | Result |
|------------|-------------|--------|
| FitnessConsequenceTests | 7 | PASS |
| **Full suite** | **131** | **PASS** |

Tests cover:
- `testGoalMetStopsPolling` — mock returns goal-met on 2nd tick, state = .completed
- `testScheduledEndExpiry` — scheduledEnd in past, state = .expired immediately
- `testProgressWrittenToAppGroup` — App Group keys reflect current progress after tick
- `testStopPollingCancelsTimer` — stopPolling() immediately sets state = .idle
- `testInitialAppGroupKeysWritten` — keys written before first tick
- `testGoalMetRecordsConsequence` — ConsequenceRecord with .completed outcome
- `testExpiryRecordsConsequence` — ConsequenceRecord with .expired outcome

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] ConsequenceConfirmationView.swift registered but missing from disk**
- **Found during:** Build attempt for Task 1
- **Issue:** Xcode project registered `Tithe/Views/ConsequenceConfirmationView.swift` as a build input but the file didn't exist on disk
- **Fix:** Created stub ConsequenceConfirmationView.swift to unblock build. Linter subsequently expanded it to a full branded implementation.
- **Files modified:** `Tithe/Views/ConsequenceConfirmationView.swift`
- **Commit:** 3da07a0

**2. [Rule 3 - Blocking] Duplicate HealthKitServiceProtocol definition**
- **Found during:** Build after adding FitnessConsequenceService
- **Issue:** `HealthKitServiceProtocol` was already defined in `HealthKitService.swift` by the linter; my addition in `FitnessConsequenceService.swift` caused a redeclaration error
- **Fix:** Removed duplicate protocol declaration from `FitnessConsequenceService.swift` — used the one already in `HealthKitService.swift`
- **Commit:** 3da07a0

**3. [Rule 1 - Auto-commit] Linter pre-committed Task 1 and partial Task 2**
- The project's auto-commit system committed the newly written files as part of commit `3da07a0` (labeled "06-02") and `24e73e5` (labeled "06-02") before the plan executor could create per-task commits
- Task 1 and 2 deliverables are all verified on disk and confirmed passing via test suite
- Remaining Task 2 items (ShieldConfigurationProvider, ShieldActionExtension) were committed as `3bec0ce`

## Self-Check: PASSED

Files verified:
- `/Users/irelandmcgill/Tithe/Tithe/Services/FitnessConsequenceService.swift` — FOUND
- `/Users/irelandmcgill/Tithe/TitheTests/FitnessConsequenceTests.swift` — FOUND
- `/Users/irelandmcgill/Tithe/Tithe/Models/SessionPhase.swift` — FOUND (contains fitnessConsequenceActive)
- `/Users/irelandmcgill/Tithe/Tithe/Services/SessionService.swift` — FOUND (contains enterFitnessConsequenceCompleted)
- `/Users/irelandmcgill/Tithe/Tithe/TitheApp.swift` — FOUND (contains fitnessConsequenceService)
- `/Users/irelandmcgill/Tithe/ShieldConfigExtension/ShieldConfigurationProvider.swift` — FOUND (contains isFitness)
- `/Users/irelandmcgill/Tithe/ShieldActionExtension/ShieldActionExtension.swift` — FOUND (contains wellbeing guard)

Commits verified: 3da07a0, 24e73e5, 3bec0ce — all present in git log.

Test count: 131 tests, 0 failures — CONFIRMED.
