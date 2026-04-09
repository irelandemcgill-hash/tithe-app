---
phase: 13-community-tab
plan: 02
subsystem: database
tags: [firestore, firebase-functions, swiftui, observableobject, real-time-listeners]

requires:
  - phase: 13-00
    provides: test stubs for CommunityModelsTests and CommunityServiceTests

provides:
  - CommunityStats value type with Firestore dictionary init
  - FriendStatus value type with Identifiable+Equatable
  - CommunityService with startListening/stopListening listener lifecycle
  - CopyBank.Community section with 11 brand-voice copy strings
  - SessionService session event writes via optional communityService property

affects: [13-03-community-ui, 13-04-invite-flow, TitheApp-wiring]

tech-stack:
  added: [FirebaseFunctions (SPM product added to Tithe target)]
  patterns:
    - CommunityService @MainActor final class ObservableObject matching AuthService pattern
    - statsListener nil-guard prevents duplicate Firestore subscriptions
    - Task { @MainActor in } bridges non-isolated SessionService to MainActor CommunityService
    - sortFriends static method on service class for direct unit test access

key-files:
  created:
    - Tithe/Models/CommunityModels.swift
    - Tithe/Services/CommunityService.swift
  modified:
    - Tithe/Utilities/CopyBank.swift
    - Tithe/Services/SessionService.swift
    - TitheTests/CommunityModelsTests.swift
    - TitheTests/CommunityServiceTests.swift

key-decisions:
  - "CommunityService.sortFriends is a static method — enables unit testing without Firestore dependency"
  - "SessionService.communityService is a var (not let) with no init param — wiring deferred to TitheApp Plan 03 matching CalendarService pattern"
  - "writeSessionEvent calls wrapped in Task { @MainActor in } — SessionService is non-isolated, CommunityService is @MainActor"
  - "FirebaseFunctions SPM product added to Tithe target — not previously included in project"
  - "FriendStatus uses direct-value init (not QueryDocumentSnapshot) — keeps model layer testable without Firestore"

requirements-completed: [COMM-02, COMM-05]

duration: 10min
completed: 2026-04-09
---

# Phase 13 Plan 02: Community Data Layer Summary

**Firestore real-time listener service with nil-guard lifecycle, CommunityStats/FriendStatus value types, and session event writes bridging SessionService to CommunityService**

## Performance

- **Duration:** ~10 min
- **Started:** 2026-04-09T18:32:52Z
- **Completed:** 2026-04-09T18:43:00Z
- **Tasks:** 2
- **Files modified:** 6

## Accomplishments

- CommunityModels.swift defines CommunityStats (Firestore dict init, .empty static) and FriendStatus (Identifiable, Equatable, direct-value init)
- CommunityService implements full listener lifecycle: startListening/stopListening with nil-guard against double-subscription, per-friend isInSession listeners, active-first alphabetical sort
- CopyBank.Community section with 11 strings matching Higher Self brand voice
- SessionService writes session start/end events to Firestore via optional communityService reference, dispatched via Task { @MainActor in }
- 12 tests pass across CommunityModelsTests and CommunityServiceTests

## Task Commits

1. **Task 1: CommunityModels + CommunityService** - `ccf351f` (feat)
2. **Task 2: CopyBank community section + SessionService integration** - `8d79463` (feat)

**Plan metadata:** _(see final docs commit)_

_Note: Task 1 used TDD — tests written first (RED: compile failure), then production code (GREEN: 12 pass)_

## Files Created/Modified

- `/Users/irelandmcgill/Tithe/Tithe/Models/CommunityModels.swift` - CommunityStats and FriendStatus value types
- `/Users/irelandmcgill/Tithe/Tithe/Services/CommunityService.swift` - Firestore listener lifecycle, invite flow, writeSessionEvent, searchUsers
- `/Users/irelandmcgill/Tithe/Tithe/Utilities/CopyBank.swift` - Added CopyBank.Community enum with 11 copy strings
- `/Users/irelandmcgill/Tithe/Tithe/Services/SessionService.swift` - Added communityService property and session event call sites
- `/Users/irelandmcgill/Tithe/TitheTests/CommunityModelsTests.swift` - Real assertions replacing stubs
- `/Users/irelandmcgill/Tithe/TitheTests/CommunityServiceTests.swift` - Real assertions replacing stubs, @MainActor annotation

## Decisions Made

- **sortFriends is static on CommunityService** — makes sorting logic testable directly without a Firestore connection
- **communityService var with no init param** — deferred wiring matches CalendarService pattern; Plan 03 wires it in TitheApp.init()
- **Task @MainActor bridge** — SessionService is nonisolated (must remain so for DeviceActivity/FamilyControls compatibility); CommunityService is @MainActor; Task { @MainActor in } is the correct bridge
- **FirebaseFunctions SPM product** — not in project; added via xcodeproj gem during execution
- **FriendStatus direct-value init** — avoids importing FirebaseFirestore into Models, keeps value types testable in isolation

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] CommunityServiceTests required @MainActor annotation**
- **Found during:** Task 1 (GREEN phase)
- **Issue:** CommunityService is @MainActor; calling init(), startListening(), stopListening(), stats, hasActiveFriends from a nonisolated test class caused compiler errors
- **Fix:** Added `@MainActor` annotation to CommunityServiceTests class
- **Files modified:** TitheTests/CommunityServiceTests.swift
- **Verification:** All 7 CommunityServiceTests pass
- **Committed in:** ccf351f (Task 1 commit)

**2. [Rule 3 - Blocking] FirebaseFunctions SPM product missing from Xcode project**
- **Found during:** Task 1 (GREEN phase build)
- **Issue:** `import FirebaseFunctions` in CommunityService.swift failed — FirebaseFunctions product not linked to Tithe target
- **Fix:** Added FirebaseFunctions product dependency via xcodeproj Ruby gem; set source_tree to SOURCE_ROOT to match existing file references
- **Files modified:** Tithe.xcodeproj/project.pbxproj
- **Verification:** Build succeeds, FirebaseFunctions imports resolved
- **Committed in:** ccf351f (Task 1 commit)

**3. [Rule 1 - Bug] writeSessionEvent calls needed Task @MainActor dispatch**
- **Found during:** Task 2 (build)
- **Issue:** SessionService is nonisolated; calling CommunityService.writeSessionEvent (a @MainActor method) directly caused isolation errors
- **Fix:** Wrapped all 4 call sites in `Task { @MainActor in communityService.writeSessionEvent(...) }`
- **Files modified:** Tithe/Services/SessionService.swift
- **Verification:** Build succeeds, all tests pass
- **Committed in:** 8d79463 (Task 2 commit)

---

**Total deviations:** 3 auto-fixed (1 Rule 1 test isolation, 1 Rule 3 missing dependency, 1 Rule 1 actor isolation)
**Impact on plan:** All auto-fixes required for correctness and compilation. No scope creep.

## Issues Encountered

- File references added by xcodeproj initially used `<group>` source_tree which doubled path segments (`Tithe/Services/Tithe/Services/CommunityService.swift`). Fixed by setting source_tree to `SOURCE_ROOT` to match all other project file references.

## User Setup Required

None - no external service configuration required for the data layer. FirebaseFunctions callable endpoints are implemented in Plan 01 Cloud Functions.

## Next Phase Readiness

- CommunityService is ready for Plan 03 (CommunityView UI) to consume via `.environmentObject()`
- SessionService.communityService wiring deferred to Plan 03 TitheApp.init()
- hasActiveFriends published property ready for tab dot indicator
- All 12 community tests pass and cover model parsing, sorting, lifecycle

---
*Phase: 13-community-tab*
*Completed: 2026-04-09*
