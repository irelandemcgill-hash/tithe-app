---
phase: 06-consequence-execution
plan: 01
subsystem: consequence-data-layer
tags: [tdd, models, persistence, healthkit, swift]
dependency_graph:
  requires: []
  provides: [ConsequenceRecord, ConsequenceStore, ConsequenceService, FitnessGoal, ConsequenceServiceProtocol]
  affects: [Tithe/OnboardingState.swift, Tithe/Services/HealthKitService.swift]
tech_stack:
  added: []
  patterns: [append-only-userdefaults-persistence, closure-injected-dependencies, tdd-red-green-refactor]
key_files:
  created:
    - Tithe/Models/ConsequenceRecord.swift
    - Tithe/Services/ConsequenceStore.swift
    - Tithe/Services/ConsequenceService.swift
    - TitheTests/ConsequenceStoreTests.swift
    - TitheTests/ConsequenceServiceTests.swift
    - TitheTests/HealthKitServiceTests.swift
  modified:
    - Tithe/Services/HealthKitService.swift
    - Tithe/OnboardingState.swift
    - Tithe.xcodeproj/project.pbxproj
decisions:
  - "[06-01] ConsequenceService dispatches via injected closures (not protocol references) — simpler to construct in tests without requiring mock class hierarchies"
  - "[06-01] TitheMethod gained Codable conformance — required for ConsequenceRecord JSON encoding, String raw value makes synthesis automatic"
  - "[06-01] fetchStepsToday/fetchExerciseMinutesToday return mock values in DEBUG inside the method body — mirrors existing fetchActiveCaloriesToday pattern exactly"
  - "[06-01] nil method writes .future as the fallback method field in ConsequenceRecord — avoids Optional on a required field while preserving .owed outcome signal"
metrics:
  duration: 8min
  completed: 2026-03-25
  tasks_completed: 2
  files_created: 6
  files_modified: 3
  tests_added: 25
  tests_total: 124
---

# Phase 6 Plan 1: Consequence Data Layer Summary

Codable ConsequenceRecord model, append-only ConsequenceStore, closure-injected ConsequenceService orchestrator with method dispatch routing, and HealthKit step/exercise-minutes queries — all proven via TDD with 25 new passing tests.

## Tasks Completed

| Task | Name | Commit | Files |
|------|------|--------|-------|
| 1 | ConsequenceRecord model, ConsequenceStore, and ConsequenceService with TDD | d723beb | ConsequenceRecord.swift, ConsequenceStore.swift, ConsequenceService.swift, ConsequenceStoreTests.swift, ConsequenceServiceTests.swift |
| 2 | HealthKitService step count and exercise minutes extensions | a7754ab | HealthKitService.swift, HealthKitServiceTests.swift |

## What Was Built

### ConsequenceRecord model (`Tithe/Models/ConsequenceRecord.swift`)
- `ConsequenceRecord`: Codable struct with id, triggeredAt, method (TitheMethod), amountOrGoal, goalType (FitnessGoalType?), outcome (ConsequenceOutcome)
- `ConsequenceOutcome`: String-backed Codable enum — `.completed`, `.owed`, `.expired`, `.pending`
- `FitnessGoalType`: String-backed Codable enum — `.steps`, `.activeCalories`, `.exerciseMinutes`, `.specificWorkout`
- `FitnessGoal`: Codable struct with `type: FitnessGoalType` and `target: Double`

### ConsequenceStore (`Tithe/Services/ConsequenceStore.swift`)
- Struct with injectable `UserDefaults` (defaults to `AppGroup.defaults`)
- `append(_:)` — loads existing array, appends, re-encodes, writes back
- `loadAll()` — returns empty array on fresh store, decoded records otherwise
- `clear()` — removes the key from defaults
- Key: `"tithe.consequence.records"`

### ConsequenceService (`Tithe/Services/ConsequenceService.swift`)
- `@MainActor` ObservableObject conforming to `ConsequenceServiceProtocol`
- `trigger(method:titheAmount:fitnessGoal:sessionScheduledEnd:)` switches on TitheMethod:
  - `.future` → calls `onTriggerSavings(amount)`, records `.pending`
  - `.cause` → calls `onTriggerCharity(amount)`, records `.pending`
  - `.wellbeing` → calls `onTriggerFitness(goal, scheduledEnd)`, records `.pending`
  - `nil` → records `.owed` without calling any dispatch handler
- All dispatch handlers are `async` closures injected via `init` (default no-ops for production)
- `ConsequenceServiceProtocol` published for SessionService dependency inversion

### HealthKitService extensions (`Tithe/Services/HealthKitService.swift`)
- `@Published var stepsToday: Double` and `@Published var exerciseMinutesToday: Double` added
- `fetchStepsToday() async -> Double` — uses `.stepCount` + `HKUnit.count()`, mock returns 4500
- `fetchExerciseMinutesToday() async -> Double` — uses `.appleExerciseTime` + `HKUnit.minute()`, mock returns 22
- `hasFulfilledFitnessGoal(_ goal: FitnessGoal) -> Bool` — switches on `FitnessGoalType`
- `readTypes` updated with stepCount and appleExerciseTime HK identifiers
- `refreshAll()` concurrently fetches steps and exercise minutes alongside calories
- `loadMockData()` populates `stepsToday = 4500` and `exerciseMinutesToday = 22`

## Test Coverage

| Test Class | Tests | Result |
|------------|-------|--------|
| ConsequenceStoreTests | 7 | PASS |
| ConsequenceServiceTests | 9 | PASS |
| HealthKitServiceTests | 9 | PASS |
| **Full suite** | **124** | **PASS** |

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] TitheMethod missing Codable conformance**
- **Found during:** Task 1 GREEN phase — ConsequenceRecord compilation failed
- **Issue:** `TitheMethod` is `String, CaseIterable, Identifiable` but not `Codable`. ConsequenceRecord embeds TitheMethod and requires Codable for JSON persistence.
- **Fix:** Added `Codable` to TitheMethod's protocol list in `OnboardingState.swift`. String raw value means compiler synthesizes encode/decode automatically.
- **Files modified:** `Tithe/OnboardingState.swift`
- **Commit:** d723beb

**2. [Rule 1 - Bug] ConsequenceServiceTests MainActor isolation and Optional Double**
- **Found during:** Task 1 test compilation
- **Issue:** ConsequenceService is @MainActor so its init requires `MainActor.run` in async test setUp. Also `dispatcher.lastSavingsAmount` etc. are `Double?` but XCTAssertEqual accuracy overload requires non-Optional.
- **Fix:** Converted setUp/tearDown to `async throws`, wrapped service init in `MainActor.run`, used `?? 0` unwrap for accuracy assertions, added `await` for `service.lastOutcome` property access.
- **Files modified:** `TitheTests/ConsequenceServiceTests.swift`
- **Commit:** d723beb

## Self-Check: PASSED

Files verified:
- `/Users/irelandmcgill/Tithe/Tithe/Models/ConsequenceRecord.swift` — FOUND
- `/Users/irelandmcgill/Tithe/Tithe/Services/ConsequenceStore.swift` — FOUND
- `/Users/irelandmcgill/Tithe/Tithe/Services/ConsequenceService.swift` — FOUND
- `/Users/irelandmcgill/Tithe/TitheTests/ConsequenceStoreTests.swift` — FOUND
- `/Users/irelandmcgill/Tithe/TitheTests/ConsequenceServiceTests.swift` — FOUND
- `/Users/irelandmcgill/Tithe/TitheTests/HealthKitServiceTests.swift` — FOUND

Commits verified: d723beb, a7754ab — both present in git log.
