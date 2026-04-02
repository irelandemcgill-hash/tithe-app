---
phase: 08-auth-swiftdata-foundation
plan: 02
subsystem: database
tags: [swiftdata, userdefaults, migration, app-group, sentinel-guard]

# Dependency graph
requires:
  - phase: 08-01
    provides: SchemaV1.UserProfile @Model class with all auth + onboarding fields
provides:
  - SwiftDataMigrationService: one-time migration from App Group UserDefaults to SwiftData UserProfile
  - TitheApp wired to run migration on first .onAppear
affects: [08-03, 08-04, 12-session-data-migration]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Sentinel guard in UserDefaults.standard for one-shot migration idempotency"
    - "Dual-read: UserDefaults data preserved after migration (both sources remain valid)"
    - "Pending-auth placeholder UID for pre-auth UserProfile creation"

key-files:
  created:
    - Tithe/Services/SwiftDataMigrationService.swift
  modified:
    - Tithe/TitheApp.swift
    - Tithe.xcodeproj/project.pbxproj

key-decisions:
  - "Sentinel key tithe.migration.v2_swiftdata stored in UserDefaults.standard — matches existing v1 didMigrateToAppGroup pattern, not App Group"
  - "firebaseUID set to 'pending-auth' placeholder — AuthService (plan 08-03) updates it on first sign-in"
  - "Migration uses container.mainContext directly — single insert + few UserDefaults reads, no benefit from background actor"
  - "UserDefaults data never deleted — dual-read fallback keeps both sources valid throughout transition"
  - "Sentinel set only after successful context.save() — ensures migration retries on failure rather than losing data"

patterns-established:
  - "SwiftData one-shot migration: sentinel guard + idempotency fetch + explicit save + conditional sentinel set"

requirements-completed: [DATA-02]

# Metrics
duration: 14min
completed: 2026-04-02
---

# Phase 8 Plan 2: SwiftData Migration Service Summary

**One-time migration service that reads onboarding data from App Group UserDefaults and creates a SwiftData UserProfile with sentinel guard, idempotency check, and error-safe sentinel setting**

## Performance

- **Duration:** 14 min
- **Started:** 2026-04-02T09:57:50Z
- **Completed:** 2026-04-02T10:11:59Z
- **Tasks:** 2
- **Files modified:** 3

## Accomplishments

- Created `SwiftDataMigrationService` with sentinel guard pattern matching the existing v1 App Group migration
- Migration reads 5 onboarding fields from `OnboardingStore` + session history aggregate from `AppGroup.defaults`
- UserProfile is created with `firebaseUID: "pending-auth"` — a placeholder updated by `AuthService` in plan 08-03
- TitheApp wired to call migration in `.onAppear` after `sessionService.reconcile()`
- File registered in Xcode project (`project.pbxproj`) as Tithe-target-only

## Task Commits

1. **Task 1: Create SwiftDataMigrationService** - `da5e1dd` (feat)
2. **Task 2: Wire migration into TitheApp launch** - `ed0a9d4` (feat)

## Files Created/Modified

- `Tithe/Services/SwiftDataMigrationService.swift` - Migration service with sentinel guard, OnboardingStore reads, UserProfile insertion
- `Tithe/TitheApp.swift` - Added `SwiftDataMigrationService.migrateIfNeeded(context: container.mainContext)` call in `.onAppear`
- `Tithe.xcodeproj/project.pbxproj` - Registered `SwiftDataMigrationService.swift` with IDs `BBB00104`/`AAA00104` in Services group and Tithe Sources build phase

## Decisions Made

- **Sentinel in UserDefaults.standard** — matches existing `didMigrateToAppGroup` pattern. Sentinel key: `tithe.migration.v2_swiftdata`
- **No background actor** — migration is trivial (5 reads + 1 insert). Complexity of `@ModelActor` provides no measurable gain for this operation
- **Dual-read preserved** — UserDefaults data is never deleted after migration. Both sources remain valid
- **Pending-auth UID** — `firebaseUID: "pending-auth"` is a deliberate placeholder. plan 08-03 (AuthService) will update it via a `FetchDescriptor` query on first sign-in

## Deviations from Plan

None - plan executed exactly as written.

---

**Notes on build environment:** First build attempt failed due to a Swift package repository cache corruption (`swift-protobuf` pack file missing) — unrelated to this plan. Subsequent builds with `-disablePackageRepositoryCache` succeeded. A pre-existing `AuthService.swift` actor-isolation warning appeared in full rebuild output but did not block the build; documented in `deferred-items.md`.

## Issues Encountered

- **Package cache corruption** (pre-existing): `swift-protobuf` git pack file missing in DerivedData caused first `xcodebuild` invocation to fail package resolution. Resolved by using `-disablePackageRepositoryCache` flag. Not caused by this plan's changes.
- **Pre-existing AuthService.swift actor error**: `main actor-isolated property 'currentNonce' can not be referenced from a nonisolated context` — logged to `deferred-items.md`, expected to be resolved in plan 08-03.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- `SwiftDataMigrationService` is live and will run on next app launch for existing TestFlight users
- `UserProfile` is created with `firebaseUID: "pending-auth"` — plan 08-03 must update this field after Firebase Auth sign-in
- Sessions, presets, and consequences remain in UserDefaults — Phase 12 (DATA-04) handles those migrations

---
*Phase: 08-auth-swiftdata-foundation*
*Completed: 2026-04-02*

## Self-Check: PASSED

- `Tithe/Services/SwiftDataMigrationService.swift` — FOUND
- `08-02-SUMMARY.md` — FOUND
- Commit `da5e1dd` (Task 1) — FOUND
- Commit `ed0a9d4` (Task 2) — FOUND
