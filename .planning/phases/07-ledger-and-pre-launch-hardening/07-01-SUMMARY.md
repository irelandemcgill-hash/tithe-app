---
phase: 07-ledger-and-pre-launch-hardening
plan: 01
subsystem: infra
tags: [keychain, security, encryption, tdd, migration, ios]

# Dependency graph
requires:
  - phase: 01-app-group-infrastructure
    provides: AppGroup.Keys.linkedAccount, AppGroup.defaults — needed for migration fallback read/delete
  - phase: 02-session-data-persistence
    provides: LinkedAccountStore shape — updated to delegate to KeychainService

provides:
  - KeychainService with save/load/clear using kSecAttrAccessibleWhenUnlockedThisDeviceOnly
  - LinkedAccountStore delegating to Keychain with 3-tier migration fallback
  - 10 TDD tests covering Keychain CRUD and migration path

affects: [08-app-store-submission, onboarding, bank-connection]

# Tech tracking
tech-stack:
  added: [Security.framework (Keychain APIs)]
  patterns: [delete-before-add upsert pattern for Keychain, 3-tier migration cascade, static service struct]

key-files:
  created:
    - Tithe/Services/KeychainService.swift
    - TitheTests/KeychainServiceTests.swift
    - TitheTests/LinkedAccountStoreTests.swift
  modified:
    - Tithe/Services/LinkedAccountStore.swift
    - TitheTests/MigrationTests.swift
    - TitheTests/ProtectedDataGuardTests.swift
    - Tithe.xcodeproj/project.pbxproj

key-decisions:
  - "[07-01]: KeychainService uses delete-before-add (upsert) pattern — avoids errSecDuplicateItem without requiring update operation"
  - "[07-01]: KeychainService is a static struct — no state, no allocation overhead, consistent with existing store pattern"
  - "[07-01]: LinkedAccountStore migration is 3-tier: Keychain first, then App Group prefixed key, then legacy bare key — belt-and-suspenders"
  - "[07-01]: LinkedAccountStore.clear() also removes from App Group — belt-and-suspenders cleanup for users mid-migration"
  - "[07-01]: MigrationTests and ProtectedDataGuardTests updated to add KeychainService.clear() in setUp/tearDown — prevents Keychain state leakage between tests"

patterns-established:
  - "Keychain upsert: SecItemDelete then SecItemAdd (not SecItemUpdate) — simpler, avoids errSecItemNotFound on first add"
  - "Test isolation for Keychain: always call KeychainService.clear() in setUp and tearDown"
  - "Migration cascade: read new storage → migrate from old storage → return nil"

requirements-completed: [INFRA-03]

# Metrics
duration: 40min
completed: 2026-03-25
---

# Phase 7 Plan 01: Keychain Migration Summary

**LinkedAccount persisted in Keychain with kSecAttrAccessibleWhenUnlockedThisDeviceOnly, migrating from App Group UserDefaults on first load, with 10 TDD tests green**

## Performance

- **Duration:** 40 min
- **Started:** 2026-03-25T14:23:16Z
- **Completed:** 2026-03-25T15:03:00Z
- **Tasks:** 2
- **Files modified:** 7

## Accomplishments

- KeychainService.swift — static struct with save/load/clear using Security.framework, kSecAttrAccessibleWhenUnlockedThisDeviceOnly, delete-before-add upsert
- LinkedAccountStore.swift updated — delegates all persistence to KeychainService with 3-tier migration fallback (Keychain → App Group prefixed → legacy bare key)
- 10 TDD tests: 5 KeychainService (save-load, nil, overwrite, clear, full cycle) + 5 LinkedAccountStore (save, load, migration, nil, clear)
- Fixed test isolation in MigrationTests and ProtectedDataGuardTests — added Keychain cleanup to prevent state leakage

## Task Commits

Each task was committed atomically:

1. **Task 1: KeychainService with TDD** - `5145f5e` (feat)
2. **Task 2: LinkedAccountStore Keychain migration** - `bc6bd58` (feat)

_Note: TDD tasks combined RED+GREEN+REFACTOR into single task commits_

## Files Created/Modified

- `Tithe/Services/KeychainService.swift` - Static struct with Keychain save/load/clear for LinkedAccount
- `Tithe/Services/LinkedAccountStore.swift` - Updated to delegate to KeychainService with migration cascade
- `TitheTests/KeychainServiceTests.swift` - 5 tests: save-load, nil load, overwrite, clear, full cycle
- `TitheTests/LinkedAccountStoreTests.swift` - 5 tests: save, load-from-keychain, migration, nil, clear
- `TitheTests/MigrationTests.swift` - Fixed: add Keychain cleanup, update migration assertion to check Keychain
- `TitheTests/ProtectedDataGuardTests.swift` - Fixed: add KeychainService.clear() to prevent test leakage
- `Tithe.xcodeproj/project.pbxproj` - Registered KeychainService.swift and test files in Xcode project

## Decisions Made

- KeychainService uses delete-before-add (upsert) not SecItemUpdate — simpler, avoids errSecItemNotFound
- Static struct pattern — consistent with existing LinkedAccountStore, KeychainService, AppGroup shapes
- Migration is 3-tier cascade — belt-and-suspenders for every possible legacy state
- clear() also removes App Group entry — protects users who clear account mid-migration window

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] iPhone 16 simulator not available — used iPhone 17**
- **Found during:** Task 1 (RED phase test run)
- **Issue:** Plan specified `name=iPhone 16` but only iPhone 17 was available in the installed Xcode
- **Fix:** Substituted `name=iPhone 17` for all test commands
- **Files modified:** None (command-line only)
- **Verification:** Tests ran and passed on iPhone 17
- **Committed in:** Inline — no file change

**2. [Rule 1 - Bug] MigrationTests and ProtectedDataGuardTests failing after LinkedAccountStore migration**
- **Found during:** Task 2 (full suite regression check)
- **Issue:** Both test suites called setUp/tearDown that cleared App Group but NOT the Keychain. When LinkedAccountStore.load() started reading from Keychain first, stale Keychain state from previous tests leaked into subsequent tests.
- **Fix:** Added `KeychainService.clear()` to setUp and tearDown in both test files. Also updated `test_linkedAccountStore_migratesFromLegacyKey` assertion from `XCTAssertNotNil(AppGroup.defaults.data(forKey: ...))` to `XCTAssertNotNil(KeychainService.load())` — reflects new migration destination.
- **Files modified:** TitheTests/MigrationTests.swift, TitheTests/ProtectedDataGuardTests.swift
- **Verification:** Both test suites pass; full suite at 126 tests, 3 failures all pre-existing ConsequenceServiceTests
- **Committed in:** bc6bd58 (Task 2 commit)

---

**Total deviations:** 2 auto-fixed (1 blocking, 1 bug)
**Impact on plan:** Both auto-fixes necessary for correctness. No scope creep.

## Issues Encountered

- Xcode project file registration: the `Edit` tool changes to `project.pbxproj` were reverted during a `git stash pop` that I had to use to recover from a simulator naming conflict. Required re-applying all project file edits after the stash operation.
- Pre-existing failures: `ConsequenceServiceTests` had 3 pre-existing failures on `main` branch before this plan. These are documented in deferred-items.md.

## Next Phase Readiness

- KeychainService available for any future use (ConsequenceRecord, etc.)
- LinkedAccount stored securely — INFRA-03 satisfied
- Test isolation pattern (Keychain.clear() in setUp) established for all future tests touching LinkedAccountStore

---
*Phase: 07-ledger-and-pre-launch-hardening*
*Completed: 2026-03-25*
