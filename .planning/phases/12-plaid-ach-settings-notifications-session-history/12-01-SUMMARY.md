---
phase: 12-plaid-ach-settings-notifications-session-history
plan: 01
subsystem: payments
tags: [plaid, ach, firebase, firestore, nacha, poa, swift, ios]

# Dependency graph
requires:
  - phase: 12-00
    provides: Test stub files for SavingsConsequenceServiceTests

provides:
  - End-to-end ACH transfer pipeline with NACHA-compliant Firestore audit trail
  - POA authorization acknowledgment sheet in Plaid account linking flow
  - ACH transfer status badges in LedgerView
  - Real Firebase UID injection replacing hardcoded temp-user-id

affects: [12-02, 12-03, 12-04]

# Tech tracking
tech-stack:
  added: [FirebaseAuth in SessionService, FirebaseFirestore in Screen5_MethodSetup]
  patterns: [POA storage to Firestore + UserDefaults dual-write, backward-compatible Codable with decodeIfPresent]

key-files:
  created: []
  modified:
    - backend/functions/index.js
    - Tithe/Services/SavingsConsequenceService.swift
    - Tithe/Services/ConsequenceService.swift
    - Tithe/Services/SessionService.swift
    - Tithe/Models/ConsequenceRecord.swift
    - Tithe/Screens/Screen5_MethodSetup.swift
    - Tithe/Screens/LedgerView.swift
    - TitheTests/ConsequenceServiceTests.swift

key-decisions:
  - "sessionId for ACH transfer sourced from AppGroup consequenceTriggeredSessionId key (dedup guard UUID) with UUID() fallback — no new AppGroup key needed"
  - "POA authorization text stored dual-write: UserDefaults.standard for fast access in transfer calls, Firestore users/{uid}/poaAuthorization for audit trail"
  - "ConsequenceServiceProtocol.trigger() adds userId param — SessionService imports FirebaseAuth and passes Auth.auth().currentUser?.uid ?? 'unknown'"
  - "ConsequenceRecord.transferStatus stores 'pending' on successful transfer initiation, 'failed' on failure — transferId left nil (not returned from liveTransfer yet)"
  - "Firestore transfer record write is non-fatal — transfer success returned even if audit write fails"

patterns-established:
  - "Non-fatal Firestore writes: log error, continue with primary operation success"
  - "Backward-compatible Codable: add CodingKeys enum + init(from:) using decodeIfPresent for new optional fields"
  - "Test dedup guard cleanup: ConsequenceServiceTests.setUp clears AppGroup.Keys.consequenceTriggeredSessionId"

requirements-completed: [SETT-03]

# Metrics
duration: 55min
completed: 2026-04-09
---

# Phase 12 Plan 01: Plaid ACH Transfer Pipeline Summary

**End-to-end ACH transfer pipeline wired with NACHA POA fields: Cloud Function writes Firestore audit records, real Firebase UID replaces temp-user-id, inline POA acknowledgment gating Plaid Link, and ACH status badges in ledger**

## Performance

- **Duration:** ~55 min
- **Started:** 2026-04-09T15:31:00Z
- **Completed:** 2026-04-09T16:26:36Z
- **Tasks:** 2
- **Files modified:** 8

## Accomplishments

- Cloud Function `initiateTransfer` extended to accept `sessionId` + `authorizationText`, writes Firestore transfer record to `users/{userId}/transfers/{transferId}` with full NACHA fields
- `SavingsConsequenceService.initiateTransfer` signature extended with `sessionId` + `authorizationText`; both included in POST body for live transfers
- `ConsequenceService` passes real Firebase UID (from `Auth.auth().currentUser?.uid`) replacing hardcoded `"temp-user-id"` string
- POA acknowledgment sheet shown before Plaid Link opens in Screen5_MethodSetup; Accept stores auth text to UserDefaults and Firestore
- `LedgerView` displays colored "ACH: Pending/Completed/Failed" pill for savings consequences
- `ConsequenceRecord` extended with optional `transferId`/`transferStatus` fields using backward-compatible `decodeIfPresent`

## Task Commits

1. **Task 1: Extend Cloud Function + SavingsConsequenceService with POA fields** - `ac75ed1` (feat)
2. **Task 2: Inject real userId, POA acknowledgment, ledger ACH transfer status** - `4e6a041` (feat)

## Files Created/Modified

- `/Users/irelandmcgill/Tithe/backend/functions/index.js` - Added sessionId/authorizationText params, Firestore transfer record write
- `/Users/irelandmcgill/Tithe/Tithe/Services/SavingsConsequenceService.swift` - Extended initiateTransfer signature; added params to POST body
- `/Users/irelandmcgill/Tithe/Tithe/Services/ConsequenceService.swift` - Real userId injection via param; sessionId + authorizationText plumbed to savingsService
- `/Users/irelandmcgill/Tithe/Tithe/Services/SessionService.swift` - Imports FirebaseAuth; passes Auth.auth().currentUser?.uid to trigger()
- `/Users/irelandmcgill/Tithe/Tithe/Models/ConsequenceRecord.swift` - Added optional transferId/transferStatus; backward-compatible CodingKeys + init(from:)
- `/Users/irelandmcgill/Tithe/Tithe/Screens/Screen5_MethodSetup.swift` - POA acknowledgment sheet; storePOAAuthorization() writes to UserDefaults + Firestore
- `/Users/irelandmcgill/Tithe/Tithe/Screens/LedgerView.swift` - ACH status pill for .future records; achStatusColor extension on String
- `/Users/irelandmcgill/Tithe/TitheTests/ConsequenceServiceTests.swift` - Clear AppGroup dedup guard key in setUp() to fix cross-test contamination

## Decisions Made

- SessionId sourced from the existing `AppGroup.Keys.consequenceTriggeredSessionId` dedup guard UUID rather than creating a new key — avoids AppGroup namespace pollution and reuses the session-scoped UUID already in use
- `ConsequenceRecord.transferStatus` set to `"pending"` on successful transfer initiation (not `"completed"` — ACH transfers don't complete instantly; real completion requires webhook/polling in a later plan)
- `transferId` left nil on ConsequenceRecord (liveTransfer would need to return the ID; deferred to when the full transfer response chain is wired)
- POA sheet uses `TitheFont` and `.titheCream`/`.titheChartreuse` brand colors — consistent with existing onboarding screen patterns

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Fixed missing BBB00105 PBXFileReference for SchemaV2.swift**
- **Found during:** Task 1 (build verification)
- **Issue:** `TitheMigrationPlan.swift` referenced `SchemaV2` but the file had no PBXFileReference entry in project.pbxproj — build failed with `cannot find 'SchemaV2' in scope`. The PBXBuildFile entry existed but the PBXFileReference was absent.
- **Fix:** Added `BBB00105 PBXFileReference` entry and added `BBB00105` to the Models group in project.pbxproj
- **Files modified:** `Tithe.xcodeproj/project.pbxproj`
- **Verification:** Build succeeded after fix
- **Committed in:** ac75ed1 (Task 1 commit)

**2. [Rule 1 - Bug] Fixed ConsequenceServiceTests cross-test contamination via AppGroup dedup guard**
- **Found during:** Task 2 (test verification)
- **Issue:** `ConsequenceService.hasTriggeredForSession` reads from `AppGroup.defaults` (shared across processes). Tests that ran after the first `trigger()` call all failed because the guard was non-nil, blocking all subsequent `trigger()` calls in different test instances.
- **Fix:** Added `AppGroup.defaults.removeObject(forKey: AppGroup.Keys.consequenceTriggeredSessionId)` to `ConsequenceServiceTests.setUp()`
- **Files modified:** `TitheTests/ConsequenceServiceTests.swift`
- **Verification:** All 9 ConsequenceServiceTests pass after fix
- **Committed in:** 4e6a041 (Task 2 commit)

---

**Total deviations:** 2 auto-fixed (1 blocking, 1 bug)
**Impact on plan:** Both auto-fixes necessary for build and test correctness. No scope creep.

## Issues Encountered

- Xcode linter/formatter repeatedly reverted file changes mid-execution when git stash was invoked — required careful stash management to preserve edits
- `ShieldActionExtension.entitlements` was being modified during build and caused test failures — restored to original state

## User Setup Required

None - no external service configuration required. Firestore transfer records and POA storage work in sandbox without additional configuration.

## Next Phase Readiness

- ACH transfer pipeline is wired end-to-end in sandbox; Plaid production approval will unlock real transfers without code changes
- POA text is stored and available for transfer calls — NACHA compliance groundwork in place
- LedgerView ready to display `"completed"` badges once webhook/polling updates transferStatus (Phase 12 later plans)

---
*Phase: 12-plaid-ach-settings-notifications-session-history*
*Completed: 2026-04-09*
