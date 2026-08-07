# Gate & CI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make "shippable" a fact rather than a judgment call — one command that runs every automated check, seam tests covering the boundaries where all seven P0s lived, and a human checklist for the invariants a machine cannot judge.

**Architecture:** Three layers. (1) A `ship-check` shell script that runs the iOS suite, the backend suite, and a release build, printing one pass/fail line. (2) A new `SeamTests` group inside the existing `TitheTests` target holding integration tests that exercise *entry points* — the watch bridge, the deep-link router, the scene-phase reconcile — rather than units. (3) A GitHub Actions workflow running the same script on push, plus a markdown pre-ship checklist for the non-automatable invariants.

**Tech Stack:** Swift / XCTest, `xcodebuild`, Jest (backend, Node 22), GitHub Actions (macOS runner), bash.

**Spec:** `.planning/SPEC-2026-08-07-launch-readiness.md` §8 (the gate), §3 (the five invariant families).

**Why this lane is first:** §10 sequences it ahead of the savings engine, fitness correction, and audit loop so those three are verified by the gate rather than retrofitted into it.

---

## Context for the engineer

You are working in the Tithe iOS repo. Facts you need:

- **Scheme:** `Tithe` (shared, at `Tithe.xcodeproj/xcshareddata/xcschemes/Tithe.xcscheme`). Its `TestAction` already references `TitheTests.xctest` with `skipped = "NO"`, so `xcodebuild test` runs the suite today.
- **Test target:** `TitheTests` — a `PBXNativeTarget`. There is **no** UI test target and this plan does not add one (XCUITest is deferred to a later lane; see "Not in this plan").
- **Simulator:** use `iPhone 17`. Do **not** use `iPhone 17 Pro` — the founder runs the app there manually, and a running app instance holds the Firestore LevelDB lock, which crashes a concurrent test run with `FIRESTORE INTERNAL ASSERTION FAILED: Failed to open DB ... LOCK: Resource temporarily unavailable`.
- **Backend:** `backend/functions`, Jest, `npm test`. 18 tests currently.
- **Baseline:** 577 iOS tests / 18 backend tests, 0 failures. Any deviation is your change.
- **Adding a file to the test target requires editing `Tithe.xcodeproj/project.pbxproj` in four places** — the project uses explicit file references, not synchronized folders. Task 2 walks this precisely.

**Commit style:** Conventional Commits (`feat:`, `fix:`, `chore:`, `test:`). Do not add Co-Authored-By trailers; attribution is disabled globally.

---

## File Structure

| File | Responsibility |
|---|---|
| `scripts/ship-check.sh` | **Create.** The one command. Runs iOS tests, backend tests, release build; prints one verdict line. |
| `TitheTests/Seams/WatchStartSeamTests.swift` | **Create.** Entry-point tests for the watch-start boundary. |
| `TitheTests/Seams/DeepLinkRouterSeamTests.swift` | **Create.** Entry-point tests for `tithe://` donation routing. |
| `TitheTests/Seams/ScenePhaseReconcileSeamTests.swift` | **Create.** Entry-point tests for foreground reconcile, incl. earn-back survival. |
| `Tithe/TitheApp.swift` | **Modify.** Extract deep-link routing into a testable pure function (currently inline in `handleDeepLink`). |
| `Tithe.xcodeproj/project.pbxproj` | **Modify.** Register the three new test files. |
| `.github/workflows/ship-check.yml` | **Create.** CI running `scripts/ship-check.sh`. |
| `.planning/PRE-SHIP-CHECKLIST.md` | **Create.** The human half of the gate. |

**Why a `Seams/` subdirectory:** these tests are categorically different from the existing unit tests — they exercise entry points and are the thing that would have caught all seven P0s. Keeping them grouped makes that distinction legible and makes it obvious when a new seam has no test.

---

## Task 1: The `ship-check` script

**Files:**
- Create: `scripts/ship-check.sh`

- [ ] **Step 1: Create the script**

```bash
mkdir -p scripts
cat > scripts/ship-check.sh <<'SCRIPT'
#!/usr/bin/env bash
# One command that answers: is this build shippable on the automated invariants?
# The human half lives in .planning/PRE-SHIP-CHECKLIST.md — this script does not
# and cannot judge those.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# iPhone 17, deliberately. The founder runs the app on iPhone 17 Pro; a running
# app instance holds the Firestore LevelDB lock and crashes a concurrent test run.
SIMULATOR="${TITHE_SIM:-iPhone 17}"
DEST="platform=iOS Simulator,name=$SIMULATOR"

FAILED=0
note() { printf '\n=== %s ===\n' "$1"; }
fail() { printf '  FAIL: %s\n' "$1"; FAILED=1; }

note "iOS tests ($SIMULATOR)"
if xcodebuild test -scheme Tithe -destination "$DEST" 2>&1 | tee /tmp/tithe-ios-tests.log | grep -E "Executed [0-9]+ tests, with" | tail -2; then
  grep -qE "Executed [0-9]+ tests, with [0-9]+ tests skipped and 0 failures|Executed [0-9]+ tests, with 0 failures" /tmp/tithe-ios-tests.log || fail "iOS tests reported failures"
else
  fail "iOS test run produced no result line (build error?)"
fi
grep -E "^.*error: " /tmp/tithe-ios-tests.log | head -5

note "Backend tests"
if (cd backend/functions && npm test --silent 2>&1 | tee /tmp/tithe-backend-tests.log | tail -5); then
  grep -q "failed" /tmp/tithe-backend-tests.log && fail "backend tests reported failures"
else
  fail "backend test run failed to execute"
fi

note "Release build"
if ! xcodebuild build -scheme Tithe -configuration Release -destination "$DEST" -quiet 2>&1 | tee /tmp/tithe-release-build.log | grep -E "^.*error: " | head -5; then
  : # no error lines is success
fi
grep -qE "^.*error: " /tmp/tithe-release-build.log && fail "release build has errors"

note "VERDICT"
if [ "$FAILED" -eq 0 ]; then
  echo "PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md."
  exit 0
else
  echo "FAIL — do not ship. See failures above."
  exit 1
fi
SCRIPT
chmod +x scripts/ship-check.sh
```

- [ ] **Step 2: Run it to verify it passes on the current baseline**

Run: `./scripts/ship-check.sh`
Expected: ends with `PASS — automated invariants hold.` and exit code 0. Takes several minutes.

If it reports FAIL, the baseline is not clean — stop and report, do not proceed.

- [ ] **Step 3: Commit**

```bash
git add scripts/ship-check.sh
git commit -m "feat(gate): one command that answers whether the automated invariants hold

Runs the iOS suite, the backend suite, and a Release build, and prints a single
verdict. Pins the simulator to iPhone 17 because a running app instance on the
device the founder uses holds the Firestore LevelDB lock and crashes concurrent
test runs."
```

---

## Task 2: Register a `Seams` test group in the Xcode project

The project uses explicit file references. Adding a test file requires four `project.pbxproj` edits. This task creates the first seam file and wires it; Tasks 3–4 reuse the same helper.

**Files:**
- Create: `TitheTests/Seams/WatchStartSeamTests.swift`
- Modify: `Tithe.xcodeproj/project.pbxproj`

- [ ] **Step 1: Write the failing seam test**

The watch-start seam: the predicate that lights up the watch's Begin button must never disagree with what the start handler requires. If Begin is offered, the start must succeed.

```swift
// TitheTests/Seams/WatchStartSeamTests.swift
import XCTest
@testable import Tithe

/// SEAM: watch bridge → SessionService.
///
/// This boundary shipped audit P0-1: `canStartRemotely` accepted saved app NAMES,
/// so Begin lit up in a state where the start handler had no FamilyActivitySelection
/// tokens to shield with. It fell through to an overload that applied no shields,
/// started no monitoring, and wrote no `sessionIsActive` — while starting the clock
/// and arming the full consequence. Because `clearActiveSession()` deletes
/// `blockedAppsData` at the end of every session, that was the state EVERY wrist
/// start after the first landed in.
///
/// Unit tests passed throughout. The bug was in the agreement between two components.
@MainActor
final class WatchStartSeamTests: XCTestCase {

    override func setUp() {
        super.setUp()
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockedAppsData)
    }

    override func tearDown() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.blockedAppsData)
        super.tearDown()
    }

    /// The invariant: Begin is offered only when the start handler can honour it.
    func testBeginAvailabilityNeverExceedsWhatTheStartHandlerCanHonour() {
        SessionPreferencesStore().saveSelectedApps(["Instagram", "TikTok"])

        let beginIsOffered = WatchSessionBridge.canStartRemotely
        let handlerCanStart = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData) != nil

        XCTAssertFalse(beginIsOffered,
                       "saved app names cannot raise shields — Begin must stay disabled")
        XCTAssertEqual(beginIsOffered, handlerCanStart,
                       "the two sides of this seam must agree in every state")
    }

    /// The same invariant in the qualifying state.
    func testBeginAndHandlerAgreeWhenASelectionIsPersisted() {
        AppGroup.defaults.set(Data([0x00]), forKey: AppGroup.Keys.blockedAppsData)

        let beginIsOffered = WatchSessionBridge.canStartRemotely
        let handlerCanStart = AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData) != nil

        XCTAssertTrue(beginIsOffered)
        XCTAssertEqual(beginIsOffered, handlerCanStart)
    }
}
```

- [ ] **Step 2: Register the file in `project.pbxproj`**

The project lists every file explicitly in four sections. Run this script — it mirrors the pattern used by every existing test file:

```bash
cd /Users/irelandmcgill/Tithe && python3 - <<'PY'
p = 'Tithe.xcodeproj/project.pbxproj'
s = open(p).read()
if 'WatchStartSeamTests' in s:
    print('already registered'); raise SystemExit

BUILD_ID, FILE_ID = 'AAA50110', 'BBB50110'
NAME = 'WatchStartSeamTests.swift'

# Anchor on an existing test file present in all four sections.
anchors = [
 (f"\t\tAAA50101 /* StartingScheduleBuilderTests.swift in Sources */ = {{isa = PBXBuildFile; fileRef = BBB50101 /* StartingScheduleBuilderTests.swift */; }};\n",
  f"\t\t{BUILD_ID} /* {NAME} in Sources */ = {{isa = PBXBuildFile; fileRef = {FILE_ID} /* {NAME} */; }};\n"),
 (f"\t\tBBB50101 /* StartingScheduleBuilderTests.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = StartingScheduleBuilderTests.swift; sourceTree = \"<group>\"; }};\n",
  f"\t\t{FILE_ID} /* {NAME} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = Seams/{NAME}; sourceTree = \"<group>\"; }};\n"),
 (f"\t\t\t\tBBB50101 /* StartingScheduleBuilderTests.swift */,\n",
  f"\t\t\t\t{FILE_ID} /* {NAME} */,\n"),
 (f"\t\t\t\tAAA50101 /* StartingScheduleBuilderTests.swift in Sources */,\n",
  f"\t\t\t\t{BUILD_ID} /* {NAME} in Sources */,\n"),
]
for anchor, addition in anchors:
    assert anchor in s, f'anchor missing: {anchor[:60]}'
    s = s.replace(anchor, anchor + addition, 1)
open(p, 'w').write(s)
print('registered', NAME)
PY
```

- [ ] **Step 3: Run the seam test**

Run: `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:TitheTests/WatchStartSeamTests 2>&1 | grep -E "Executed|error:"`
Expected: `Executed 2 tests, with 0 failures`. These pass because the P0 was fixed on 2026-08-06 — they exist to keep it fixed.

- [ ] **Step 4: Commit**

```bash
git add TitheTests/Seams/WatchStartSeamTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "test(seams): pin the watch-start seam invariant

Begin is offered only when the start handler can honour it. This boundary shipped
audit P0-1 — a fully-consequenced session with zero apps shielded — while every
unit test passed, because the defect was in the agreement between two components."
```

---

## Task 3: Make deep-link routing testable, then pin it

The charity-settlement P0 (pay and still owe) lived in `TitheApp.handleDeepLink`, which is unreachable from tests because it is a private method on a SwiftUI `App`. Extract the routing decision into a pure function so the seam can be tested.

**Files:**
- Modify: `Tithe/TitheApp.swift`
- Create: `TitheTests/Seams/DeepLinkRouterSeamTests.swift`
- Modify: `Tithe.xcodeproj/project.pbxproj`

- [ ] **Step 1: Write the failing test**

```swift
// TitheTests/Seams/DeepLinkRouterSeamTests.swift
import XCTest
@testable import Tithe

/// SEAM: Every.org deep link → ConsequenceService.
///
/// This boundary shipped audit P0-2. The router only forwarded to ConsequenceService
/// when `consequencePhase == .awaitingDonation`, which ONLY `triggerCharity` sets.
/// Ledger settlements are driven by SettlementService, which cannot set that phase —
/// it is `private(set)`. So every settle took the else branch, `markingSettled` never
/// ran, and the member paid Every.org while the record stayed `.owed`.
///
/// The old unit test passed because it called the handler directly, bypassing the
/// router. That is the failure this seam test exists to prevent.
final class DeepLinkRouterSeamTests: XCTestCase {

    func testDonationLinksAlwaysRouteToConsequenceService() {
        XCTAssertEqual(DeepLinkRoute(url: URL(string: "tithe://donation-complete")!),
                       .donationComplete)
        XCTAssertEqual(DeepLinkRoute(url: URL(string: "tithe://donation-exit")!),
                       .donationExit)
    }

    func testRoutingIsIndependentOfConsequencePhase() {
        // The bug was a phase-conditional route. The route must be a pure function of
        // the URL — ConsequenceService decides what to do, the router never gates it.
        let route = DeepLinkRoute(url: URL(string: "tithe://donation-complete")!)
        XCTAssertEqual(route, .donationComplete,
                       "routing must not depend on any service state")
    }

    func testUnknownAndForeignURLsRouteNowhere() {
        XCTAssertNil(DeepLinkRoute(url: URL(string: "tithe://unknown")!))
        XCTAssertNil(DeepLinkRoute(url: URL(string: "https://example.com")!))
    }

    func testPlaidOAuthStillRoutes() {
        XCTAssertEqual(DeepLinkRoute(url: URL(string: "tithe://plaid-oauth")!), .plaidOAuth)
    }
}
```

- [ ] **Step 2: Run it to verify it fails**

Run: `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:TitheTests/DeepLinkRouterSeamTests 2>&1 | grep -E "error:" | head -3`
Expected: compile error — `cannot find 'DeepLinkRoute' in scope`.

- [ ] **Step 3: Add the pure routing type**

Add to `Tithe/TitheApp.swift`, immediately above `struct TitheApp`:

```swift
/// The routing decision for a `tithe://` URL, as a pure function of the URL.
///
/// Extracted from `handleDeepLink` so the seam is testable. Routing must never
/// depend on service state: audit P0-2 was caused by gating the donation route on
/// `consequencePhase`, which made every ledger settlement unreachable.
enum DeepLinkRoute: Equatable {
    case donationComplete
    case donationExit
    case plaidOAuth

    init?(url: URL) {
        guard url.scheme == "tithe" else { return nil }
        switch url.host {
        case "donation-complete": self = .donationComplete
        case "donation-exit":     self = .donationExit
        case "plaid-oauth":       self = .plaidOAuth
        default:                  return nil
        }
    }
}
```

- [ ] **Step 4: Use it in `handleDeepLink`**

Replace the body of `handleDeepLink(_:)` in `Tithe/TitheApp.swift` with:

```swift
    private func handleDeepLink(_ url: URL) {
        // Unconditional by design (build 27, audit P0-2). ConsequenceService routes
        // internally: settlement branch first (keyed on `settlingRecordId`), then the
        // fresh-consequence branch, forwarding to DonationService in every case. The
        // phase enum has no business gating the money-critical path.
        switch DeepLinkRoute(url: url) {
        case .donationComplete: consequenceService.handleDonationComplete()
        case .donationExit:     consequenceService.handleDonationExit()
        case .plaidOAuth:       bankService.continueFromOAuth(url: url)
        case nil:               break
        }
    }
```

- [ ] **Step 5: Register the test file**

```bash
cd /Users/irelandmcgill/Tithe && python3 - <<'PY'
p = 'Tithe.xcodeproj/project.pbxproj'
s = open(p).read()
if 'DeepLinkRouterSeamTests' in s:
    print('already registered'); raise SystemExit
BUILD_ID, FILE_ID, NAME = 'AAA50111', 'BBB50111', 'DeepLinkRouterSeamTests.swift'
anchors = [
 (f"\t\tAAA50110 /* WatchStartSeamTests.swift in Sources */ = {{isa = PBXBuildFile; fileRef = BBB50110 /* WatchStartSeamTests.swift */; }};\n",
  f"\t\t{BUILD_ID} /* {NAME} in Sources */ = {{isa = PBXBuildFile; fileRef = {FILE_ID} /* {NAME} */; }};\n"),
 (f"\t\tBBB50110 /* WatchStartSeamTests.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = Seams/WatchStartSeamTests.swift; sourceTree = \"<group>\"; }};\n",
  f"\t\t{FILE_ID} /* {NAME} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = Seams/{NAME}; sourceTree = \"<group>\"; }};\n"),
 (f"\t\t\t\tBBB50110 /* WatchStartSeamTests.swift */,\n",
  f"\t\t\t\t{FILE_ID} /* {NAME} */,\n"),
 (f"\t\t\t\tAAA50110 /* WatchStartSeamTests.swift in Sources */,\n",
  f"\t\t\t\t{BUILD_ID} /* {NAME} in Sources */,\n"),
]
for anchor, addition in anchors:
    assert anchor in s, f'anchor missing: {anchor[:60]}'
    s = s.replace(anchor, anchor + addition, 1)
open(p, 'w').write(s)
print('registered', NAME)
PY
```

- [ ] **Step 6: Run the test to verify it passes**

Run: `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:TitheTests/DeepLinkRouterSeamTests 2>&1 | grep -E "Executed|error:"`
Expected: `Executed 4 tests, with 0 failures`

- [ ] **Step 7: Commit**

```bash
git add Tithe/TitheApp.swift TitheTests/Seams/DeepLinkRouterSeamTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "refactor(deeplink): extract DeepLinkRoute as a pure function; pin the seam

The donation route was previously decided inline in a private method on the App,
unreachable from tests — which is why audit P0-2 (pay Every.org, stay owed) shipped
with a passing unit test that bypassed the router. Routing is now a pure function
of the URL and cannot depend on service state."
```

---

## Task 4: Pin the scene-phase reconcile seam

The earn-back destruction (P0-3) lived in the agreement between `SessionPhase.isActive` and `reconcile()`. This is the highest-value seam: it fires on the path every wellbeing member takes.

**Files:**
- Create: `TitheTests/Seams/ScenePhaseReconcileSeamTests.swift`
- Modify: `Tithe.xcodeproj/project.pbxproj`

- [ ] **Step 1: Write the test**

```swift
// TitheTests/Seams/ScenePhaseReconcileSeamTests.swift
import XCTest
@testable import Tithe

/// SEAM: scene phase `.active` → SessionService.reconcile().
///
/// This boundary shipped audit P0-3. `reconcile()` guarded on `phase.isActive`, which
/// is true for `.fitnessConsequenceActive` too, while `chooseFitnessEarnBack`
/// deliberately leaves the session keys in the App Group. So the first foreground
/// after a member left to go walk — guaranteed, since walking means backgrounding —
/// collapsed the earn-back into `.active`, orphaned the goal-met handoff, and let the
/// revived timer record a broken session as `.completed`.
@MainActor
final class ScenePhaseReconcileSeamTests: XCTestCase {

    private func clearSessionKeys() {
        for key in [AppGroup.Keys.sessionScheduledEnd,
                    AppGroup.Keys.sessionStartedAt,
                    AppGroup.Keys.sessionActiveTargetSeconds] {
            AppGroup.defaults.removeObject(forKey: key)
        }
    }

    override func setUp() { super.setUp(); clearSessionKeys() }
    override func tearDown() { clearSessionKeys(); super.tearDown() }

    private func makeService() -> SessionService {
        SessionService(store: MockSessionStore(),
                       notificationService: MockNotificationService(),
                       shieldService: MockShieldEnforcement())
    }

    /// THE invariant. Foregrounding during an earn-back must change nothing.
    func testForegroundDuringEarnBackLeavesTheConsequenceIntact() {
        let svc = makeService()
        let scheduledEnd = Date().addingTimeInterval(20 * 60)
        AppGroup.defaults.set(scheduledEnd.timeIntervalSince1970,
                              forKey: AppGroup.Keys.sessionScheduledEnd)
        svc.enterFitnessConsequenceActiveForTesting(scheduledEnd: scheduledEnd)

        svc.reconcile()   // the scene-phase handler calls exactly this

        guard case .fitnessConsequenceActive = svc.phase else {
            return XCTFail("earn-back must survive a foreground; got \(svc.phase)")
        }
    }

    /// And the handoff still resolves afterwards — the property the clobber destroyed.
    func testGoalMetStillResolvesAfterAForeground() {
        let svc = makeService()
        let scheduledEnd = Date().addingTimeInterval(20 * 60)
        AppGroup.defaults.set(scheduledEnd.timeIntervalSince1970,
                              forKey: AppGroup.Keys.sessionScheduledEnd)
        svc.enterFitnessConsequenceActiveForTesting(scheduledEnd: scheduledEnd)

        svc.reconcile()
        svc.enterFitnessConsequenceCompleted()

        XCTAssertEqual(svc.phase, .fitnessConsequenceCompleted)
    }

    /// A real running session still resumes — the other side of the branch.
    func testForegroundDuringARunningSessionStillResumesIt() {
        let svc = makeService()
        let end = Date().addingTimeInterval(300)
        AppGroup.defaults.set(end.timeIntervalSince1970, forKey: AppGroup.Keys.sessionScheduledEnd)
        AppGroup.defaults.set(Date().addingTimeInterval(-60).timeIntervalSince1970,
                              forKey: AppGroup.Keys.sessionStartedAt)
        AppGroup.defaults.set(360, forKey: AppGroup.Keys.sessionActiveTargetSeconds)

        svc.reconcile()

        guard case .active = svc.phase else {
            return XCTFail("a live session must still resume; got \(svc.phase)")
        }
    }

    /// Onboarding must not inherit a previous run's session keys — audit walk finding,
    /// build 27: a stale scheduledEnd was read as a completed session, firing the
    /// completion sound and "Complete." for a member who had never started one.
    func testStaleSessionStateIsNotReadAsACompletedSession() {
        let store = MockSessionStore()
        let svc = SessionService(store: store,
                                 notificationService: MockNotificationService(),
                                 shieldService: MockShieldEnforcement())
        // A scheduledEnd in the past with NO target — the shape stale keys take.
        AppGroup.defaults.set(Date().addingTimeInterval(-3600).timeIntervalSince1970,
                              forKey: AppGroup.Keys.sessionScheduledEnd)

        svc.reconcile()

        XCTAssertEqual(store.recordedSessions.count, 0,
                       "a session with no recorded target never ran; completing it mints a phantom record")
        XCTAssertNotEqual(svc.phase, .completed)
    }
}
```

- [ ] **Step 2: Register the file**

```bash
cd /Users/irelandmcgill/Tithe && python3 - <<'PY'
p = 'Tithe.xcodeproj/project.pbxproj'
s = open(p).read()
if 'ScenePhaseReconcileSeamTests' in s:
    print('already registered'); raise SystemExit
BUILD_ID, FILE_ID, NAME = 'AAA50112', 'BBB50112', 'ScenePhaseReconcileSeamTests.swift'
anchors = [
 (f"\t\tAAA50111 /* DeepLinkRouterSeamTests.swift in Sources */ = {{isa = PBXBuildFile; fileRef = BBB50111 /* DeepLinkRouterSeamTests.swift */; }};\n",
  f"\t\t{BUILD_ID} /* {NAME} in Sources */ = {{isa = PBXBuildFile; fileRef = {FILE_ID} /* {NAME} */; }};\n"),
 (f"\t\tBBB50111 /* DeepLinkRouterSeamTests.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = Seams/DeepLinkRouterSeamTests.swift; sourceTree = \"<group>\"; }};\n",
  f"\t\t{FILE_ID} /* {NAME} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = Seams/{NAME}; sourceTree = \"<group>\"; }};\n"),
 (f"\t\t\t\tBBB50111 /* DeepLinkRouterSeamTests.swift */,\n",
  f"\t\t\t\t{FILE_ID} /* {NAME} */,\n"),
 (f"\t\t\t\tAAA50111 /* DeepLinkRouterSeamTests.swift in Sources */,\n",
  f"\t\t\t\t{BUILD_ID} /* {NAME} in Sources */,\n"),
]
for anchor, addition in anchors:
    assert anchor in s, f'anchor missing: {anchor[:60]}'
    s = s.replace(anchor, anchor + addition, 1)
open(p, 'w').write(s)
print('registered', NAME)
PY
```

- [ ] **Step 3: Run it**

Run: `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:TitheTests/ScenePhaseReconcileSeamTests 2>&1 | grep -E "Executed|error:"`
Expected: `Executed 4 tests, with 0 failures`

- [ ] **Step 4: Commit**

```bash
git add TitheTests/Seams/ScenePhaseReconcileSeamTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "test(seams): pin the scene-phase reconcile seam

Foregrounding during an earn-back must change nothing, goal-met must still resolve
afterwards, a live session must still resume, and stale keys must never be read as a
completed session. Audit P0-3 plus the build-27 walk finding, both at this boundary."
```

---

## Task 5: The pre-ship checklist (the human half)

**Files:**
- Create: `.planning/PRE-SHIP-CHECKLIST.md`

- [ ] **Step 1: Write the checklist**

```bash
cd /Users/irelandmcgill/Tithe && cat > .planning/PRE-SHIP-CHECKLIST.md <<'DOC'
# Pre-ship checklist

Run `./scripts/ship-check.sh` first. It must print PASS. This file covers only the
invariants a machine cannot judge. Every line is a yes/no fact — not a bug hunt.

Spec: `SPEC-2026-08-07-launch-readiness.md` §3.

## Family 2 — App Review gates
- [ ] Every data type collected is declared in the App Store privacy nutrition label,
      and nothing undeclared is collected. **Plaid Transactions-level access must be
      reflected before submission.**
- [ ] Calendar (EventKit) usage string is accurate and the denial path is graceful.
- [ ] HealthKit usage string is accurate and the denial path is graceful.
- [ ] Account deletion removes all member data — run it on a real account and verify.
- [ ] Hosted ToS is live and the App Store metadata link resolves.
- [ ] Privacy policy is live and matches what the build actually collects.

## Family 5 — Feature honesty
- [ ] No screen describes or offers a feature this build cannot deliver.
- [ ] Marketing site claims match the build. **Check both copies** — `takeyourtithe.com`
      AND the Firebase-hosted page at `tithe-app-192e5.web.app`, which is a separate
      file (`backend/public/index.html`) that a site fix will not reach.
- [ ] Every method offered in onboarding is actually reachable and functional.

## Family 3 — Three peers
- [ ] Wherever all three methods appear, order is **Future → Fitness → Philanthropy**.
- [ ] No method's copy frames its consequence as punishment.
- [ ] All three have a delivered-value surface.

## Taste (not correctness — no test can do this)
- [ ] Walk the app in **both** light and dark mode.
- [ ] The exit-decision moment feels deliberate, not punitive.
DOC
```

- [ ] **Step 2: Commit**

```bash
git add .planning/PRE-SHIP-CHECKLIST.md
git commit -m "docs(gate): pre-ship checklist for the invariants a machine cannot judge"
```

---

## Task 6: CI

**Files:**
- Create: `.github/workflows/ship-check.yml`

- [ ] **Step 1: Write the workflow**

```bash
cd /Users/irelandmcgill/Tithe && mkdir -p .github/workflows && cat > .github/workflows/ship-check.yml <<'DOC'
name: ship-check

on:
  push:
    branches: [main, ui-ux-audit-polish]
  pull_request:
  workflow_dispatch:

jobs:
  ship-check:
    runs-on: macos-15
    timeout-minutes: 45
    steps:
      - uses: actions/checkout@v4

      - name: Select Xcode
        run: sudo xcode-select -s /Applications/Xcode.app

      - uses: actions/setup-node@v4
        with:
          node-version: '22'

      - name: Install backend dependencies
        working-directory: backend/functions
        run: npm ci

      - name: Run ship-check
        run: ./scripts/ship-check.sh

      - name: Upload logs on failure
        if: failure()
        uses: actions/upload-artifact@v4
        with:
          name: ship-check-logs
          path: /tmp/tithe-*.log
DOC
```

- [ ] **Step 2: Commit and push, then verify the run**

```bash
git add .github/workflows/ship-check.yml
git commit -m "ci(gate): run ship-check on push and PR

The repo has had no CI, so every verification serialised through one human on one
device. This is the layer that makes a regression visible before a walk does."
git push
```

Then check the run: `gh run list --workflow=ship-check.yml --limit 1`
Expected: a run appears. If the macOS runner's simulator name differs, set `TITHE_SIM` in the workflow env to an available device rather than editing the script.

- [ ] **Step 3: Confirm the full local gate is green**

Run: `./scripts/ship-check.sh`
Expected: `PASS`, with the iOS count now **587** (577 baseline + 10 seam tests).

---

## P0 coverage after this lane

This plan opens by saying the gate covers the boundaries where the seven P0s lived. Three
of them it genuinely pins. Read this before treating a PASS as "the audit is closed."

| P0 | What it was | What catches a regression |
|---|---|---|
| P0-1 | watch-started sessions charge with no shields applied | **Gate** — `WatchStartSeamTests` |
| P0-2 | charity settlement unreachable through the deep-link router | **Gate** — `DeepLinkRouterSeamTests` |
| P0-3 | scene-phase reconcile destroys the fitness earn-back | **Gate** — `ScenePhaseReconcileSeamTests` |
| P0-4 | HealthKit denial read as a grant | **Nothing.** See below. |
| P0-5 | backend deploy drift — **still open** | **Checklist only**, and only since 2026-08-07 |
| P0-6 | `createDwollaCustomer` trusted a client-supplied email | **Nothing — and nothing left to cover.** See below. |
| P0-7 | key surfaces rendered at 1.0:1 contrast | **Checklist only** |

**P0-4 is unreachable from any test process, by construction.**
`Tithe/Services/HealthKitService.swift:74` opens `requestAuthorization()` with
`#if DEBUG → isAuthorized = true; healthReadsVerified = true; loadMockData(); return`.
Tests build Debug, so the denial branch the fix added — the probe query that reads
`errorAuthorizationDenied` / `NotDetermined` — is compiled out of every test binary. No test
can be written against it without first restructuring the service so the authorization
probe is injectable rather than `#if DEBUG`-shortcut. That is the fitness lane's work, and
it should be stated as a requirement there, not discovered.

**P0-5 is the only P0 still open** (`.planning/AUDIT-2026-08-06.md:18`). `ship-check.sh` runs
`npm test` against the working tree and never compares it to what is deployed;
`backend/functions/DEPLOYED.md` is a stamp ledger that nothing reads. As of 2026-08-07
`.planning/PRE-SHIP-CHECKLIST.md` carries a human item for it (read the newest stamp, diff
its commit against HEAD over `backend/functions` and `backend/firestore.rules`, verify the
deploy scope included rules, compare `firebase functions:list` to index.js's exports). A
real close is an automated deployed-vs-committed check; that belongs to the savings lane,
which is the next thing to touch this backend.

**P0-6's code no longer exists in either place.** `createDwollaCustomer` was deleted from
source in `7c93a00` (the whole Dwolla integration, 855 lines) and deleted from production
on 2026-08-06 (`functions:delete --force`, verified `firebase functions:list` → 18
functions, zero matching `dwolla`). The three tests `b1bb389` added for it went with it —
backend today is 18 tests across `disconnectGoogleCalendar` and `rollupStats`. So there is
nothing to regress *and* nothing asserting the invariant. What survives is the class:
nothing in the gate says a callable must derive identity from `request.auth.token` rather
than `request.data`. The savings self-transfer engine reintroduces exactly this shape of
callable, and it should carry that test.

**P0-7 has no automated coverage at all** — no contrast, snapshot, or color-scheme
assertion exists anywhere in `TitheTests/` (verified by grep). A test process cannot see
the screen. It is a checklist item naming the specific surfaces `b1bb389` touched.

## Not in this plan (deliberate)

- **XCUITest path-walking.** Spec §8 calls for it; it needs a new UI test target and is
  its own lane. The seam tests cover the boundaries that actually shipped defects.
- **Persona review.** A process, not code — belongs with the design-coherence lane.
- **The remaining invariant families as executable checks.** Family 1 is largely covered by
  the existing suite plus these seams. **Family 4 is not** — see the matrix above: the
  deploy-drift half of it is human-only, and P0-5 remains open. The rest become tests as
  the other three lanes implement their subjects.
- **A deployed-vs-committed backend check.** The gate needs one; writing it means deciding
  how CI authenticates to Firebase, which is a lane of its own. Human item until then.

## Follow-on plans (write after this lane is green)

1. **Fitness model correction** — spec §4. Includes the shipped `elevatedDailyGoal` bug
   (carries the whole goal instead of the gap), the delivered-value surface, the unified
   reclaimed ledger, calories floor 350, and the `LedgerNarrative:416` live metric-noun bug.
2. **Savings self-transfer engine** — spec §6; design of record already exists in
   `PLAN-SELF-TRANSFER-ENGINE.md` with its 18 defects closed.
3. **Audit loop + design coherence** — spec §5 and §7, including the
   `Screen6_Redirect` method-order violation.
