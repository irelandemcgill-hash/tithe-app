# Task 3 report — RedesignPermissionsFlowModel and the outcome-returning bridge

Branch `redesign-2026-09`, worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`.
Commit: `ca8a31b` — "feat(redesign): permissions flow model — outcomes from the services' facts,
denied stays, Health by path, Done rows derived, DEBUG state seed (plan 1b)".

## What changed (file:line)

- `Tithe/Screens/Redesign/Integration/RedesignPermissionsBridge.swift` (rewritten). New
  `enum PermissionOutcome: Equatable { case granted; case denied(line: String) }` (:9-12).
  `RedesignPermissionsBridge`'s three closures now return `PermissionOutcome` (:15-17);
  `request(_:)` (:20-28) returns the outcome, `.done` returns `.granted` with no call.
  `static func live(...)` (:35-52) awaits each service's `requestAuthorization()`, then reads
  the service's own fact (`focus.isAuthorized` / `notifications.isAuthorized` /
  `health.isAuthorized`) rather than any return value, and builds the denied line from
  `PermissionsSequence.deniedLine(for:)`. Off the Fitness path `requestHealth` is `{ .granted }`
  — a genuine no-op, never touching `HealthKitService`.
- `Tithe/Screens/Redesign/Integration/RedesignPermissionsFlowModel.swift` (new, 76 lines).
  `@MainActor final class RedesignPermissionsFlowModel: ObservableObject` with
  `@Published private(set) var screen: PermissionsScreenState` (:10-11); `init` (:15-22) seeds
  the state and, when `initialStep == .done`, derives the checklist immediately (:21).
  `tapPrimary()` (:25-39): ignores a tap while `isRequesting` (:26), returns `true` on Done
  without a request (:27), otherwise requests the current step, clears or sets `deniedLine` on
  the outcome, and only a `.granted` advances via `move(to:)`. `skip()` (:43-47) is a no-op on
  `.screenTime` and `.done`. `back()` (:49-54) delegates to
  `PermissionsScreen.previous(before:includesHealth:)`. `move(to:)` (:56-60) derives the Done
  checklist the moment the flow arrives there. `static func rows(...)` (:65-74) maps
  `PermissionsSequence.connectedRows(...)` onto the redesign's own row type, using
  `PermissionsScreen.Copy.stateOn` / `.stateShieldOnly` for granted rows (ruling Q1 — no string
  literal duplicated) and the settled `CopyBank.Permissions.Done.stateOff` (via `row.state`) for
  a denied row.
- `Tithe/Screens/Redesign/Integration/RedesignPermissionsFlow.swift` (new, 87 lines). Thin
  `View` (:16-29) wiring `model.screen`/`tapPrimary`/`skip`/`back` to `PermissionsScreen`'s four
  parameters. `init` (:18-25) takes `focus`/`health` directly (ruling Q2 — no
  `@EnvironmentObject`, since neither service nor `OnboardingState` can be read inside `init`).
  Seed plumbing (:33-83) is split into small static helpers so exactly two of them
  (`seededBridge` and `initialDeniedLine`'s DEBUG branch) name `ScreenFixtures`/`OnboardingSeed`,
  both `#if DEBUG`-fenced (:74-81, :64-69); `seed()` (:44-50) and the `bridge(...)`/`facts(...)`
  call sites (:52-63) are structured so Release always takes the live-service branch without
  ever referencing a DEBUG-only symbol (this is a correctness fix beyond the brief's literal
  code sketch: the brief's own `seed.map { Self.seededBridge($0) }` shape would reference
  `seededBridge` unconditionally, which does not compile in Release once that function is
  `#if DEBUG`-fenced).
- `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift`. Removed the dead
  `permissionsBridge` computed property and the two `@EnvironmentObject` service declarations'
  doc comment scope note stayed put (services are still declared there, still injected into
  `RedesignPermissionsFlow`'s `init`). The `.familyControls` case (:56-63) now reads
  `RedesignPermissionsFlow(onComplete: { state.advance() }, focus: focusAuthService, health:
  healthKitService, includesHealth: state.selectedMethod == .wellbeing)`, replacing the Task 2
  placeholder.
- `Tithe/Debug/OnboardingSeed.swift`. Added `permissions(arguments:)` (new section, ~30 lines)
  and a private `parseGrants(_:)` helper, in the file's existing `#if DEBUG` scope and parser
  style (`value(after:)`, name-lookup-returns-nil-on-miss).
- `Tithe.xcodeproj/project.pbxproj`. Four entries each for `RedesignPermissionsFlowModel.swift`
  and `RedesignPermissionsFlow.swift` (app target: PBXBuildFile, PBXFileReference, Integration
  group child, Sources phase) and four for `RedesignPermissionsFlowModelTests.swift` (TitheTests
  target). Fresh 24-hex ids, verified unique before insertion. `plutil -lint` passed.
- Tests: `TitheTests/RedesignPermissionsBridgeTests.swift` (replaced the recording test with
  `test_eachStepReturnsItsServicesOutcomeAndDoneRequestsNothing`; kept both `includesHealth`
  tests verbatim, adjusting only the discarded return value at the `.request(.health)` call
  sites). `TitheTests/RedesignPermissionsFlowModelTests.swift` (new, 8 tests, ruling Q3 — a
  `private final class Calls { var list: [String] = [] }` reference type replaces
  `withUnsafeMutablePointer` as the closures' recorder, since the pointer would dangle across
  the `await` suspension points those closures cross; added
  `test_skipIsANoOpOnScreenTimeAndOnDone` per Step 5's own instruction to add an explicit
  assertion mutant (d) needs). `TitheTests/OnboardingSeedTests.swift` (added
  `test_permissionsSeedParses`, brief verbatim).

## TDD evidence

RED, `RedesignPermissionsFlowModel.tapPrimary()` stubbed to `return false` unconditionally (all
other code final): re-ran `-only-testing:TitheTests/RedesignPermissionsFlowModelTests` — 6 of 8
tests failed with concrete `XCTAssertEqual`/`XCTAssertTrue` mismatches (e.g.
`test_offTheFitnessPathHealthIsNeverAskedAndHasNoRow`: `("screenTime") is not equal to
("done")`, `("[]") is not equal to ("["st", "no"]")`). Restored the real implementation by hand
(no `git checkout`/`stash` — those are hard-blocked; edited the file back to the exact text) and
re-ran: 8/8 passed.

GREEN, full focused run (`RedesignPermissionsBridgeTests`, `RedesignPermissionsFlowModelTests`,
`OnboardingSeedTests`, `ReleaseFixtureBoundaryPinTests`) via
`xcrun xcresulttool get test-results summary`: **27/27 passed, 0 failed** (result bundle
`build/resultbundles/task3-final-1788982794.xcresult`).

## Builds

- Debug, simulator `A4A9C095-2498-4583-8DB7-53A7713106F0` (`tithe-p2a-sim`, iPhone 16 Pro, iOS
  26.2), `xcodebuild build -scheme Tithe -configuration Debug`: **BUILD SUCCEEDED**.
- Release, same destination, `-configuration Release`: **BUILD SUCCEEDED** (includes
  `-validate-for-store`).
- Both configurations rebuilt a second time after all five mutants were introduced and restored,
  to confirm the restored source still builds clean: both **BUILD SUCCEEDED** again.

## Binary shasum

Debug `Tithe.app/Tithe` at the point the five seeded screenshots were captured (installed via
`simctl install`, before any mutant edit):

```
b53613c252672c534ee51dbcd24e80d05d4b2d08c40907c15b7124a802543639
```

(A later, source-identical rebuild after mutant restoration produced a different binary hash —
`f54873c1cc101d31a39fbeac1fd0b5f448ed3a95f11b9c50821d9914ad7f4dcf` — as expected for a Mach-O
image with embedded build-time/UUID metadata; the *source* files were verified byte-identical to
their pre-mutation state by `shasum` on each `.swift` file, see Mutants below. The screenshots
below were captured against the first hash, which is the install that matters for the
byte-identity claim.)

## Five-row byte-identity table

`cmp` against `build/shots-fixture/<node>.png` (copied from `build/shots/` before any seeded
capture overwrote them) — all five seeded, real-route captures are **byte-for-byte identical**
to the fixture-router shots:

| node | byte-identical to fixture | diff % vs `reference/<node>.png` | gate |
|---|---|---|---|
| `permissions` | yes | 1.93% | pass (< 2.5%) |
| `permissionsNotifications` | yes | 3.23% | over 2.5% — parked residual (ruling Q7), pre-existing, unchanged by this task since the shot is byte-identical to the fixture |
| `permissionsHealth` | yes | 2.79% | over 2.5% — parked residual (ruling Q7), pre-existing, unchanged by this task |
| `permissionsDone` | yes | 2.16% | pass (< 2.5%) |
| `permissionsDenied` | yes | 2.18% | pass (< 2.5%) |

**5/5 byte-identical.** Per the task's own ruling, the gate on `permissionsNotifications` and
`permissionsHealth` for this task is byte-identity with the fixture shot, not the percentage —
both are satisfied. Percentages are reported for completeness; neither number changed from what
the fixture route already produced (confirmed by the byte-identity itself: an unchanged pixel
buffer cannot have a changed diff percentage).

Seed args used (status bar overridden to 9:41/full signal/charged first; `defaults write
group.com.takeyourtithe.tithe tithe.onboarding.isComplete -bool false` before every launch):
- `permissions` ← `-titheSeedOnboarding familyControls`
- `permissionsNotifications` ← `-titheSeedOnboarding familyControls -titheSeedPermissions notifications`
- `permissionsHealth` ← `-titheSeedOnboarding familyControls -titheSeedPermissions health -titheSeedMethod wellbeing`
- `permissionsDone` ← `-titheSeedOnboarding familyControls -titheSeedPermissions done -titheSeedPermissionsGrants 1,1,1 -titheSeedMethod wellbeing`
- `permissionsDenied` ← `-titheSeedOnboarding familyControls -titheSeedPermissions screenTime -titheSeedPermissionsDenied`

## Two extra captures (no reference; report only)

- `build/shots/permissionsDone-future.png` — `-titheSeedPermissions done -titheSeedPermissionsGrants 1,1,1 -titheSeedMethod future`.
  Visually confirmed: two rows only (Screen Time, Notifications), no Health row — `includesHealth`
  correctly false off the Fitness path.
- `build/shots/permissionsDone-grants000.png` — `-titheSeedPermissions done -titheSeedPermissionsGrants 0,0,0 -titheSeedMethod wellbeing`.
  Visually confirmed: three rows, all reading "OFF" with the empty circle glyph (not the check),
  matching `ConnectedRow`'s "an Off row can never wear a check" contract.

Both saved under
`/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/build/shots/`.

## Mutants

All five run against the restored implementation, each shown to fail, then restored and
`shasum`-verified identical to the pre-mutation file.

| # | Mutation | Test run | Result |
|---|---|---|---|
| (a) | `move(to:)` skips `rows(...)` on Done | `RedesignPermissionsFlowModelTests` | 3 failures: `test_grantedWalksScreenTimeNotificationsHealthDone`, `test_notNowSkipsADeniedStepAndDoneRowReadsOff`, `test_offTheFitnessPathHealthIsNeverAskedAndHasNoRow` (empty checklist vs expected rows) |
| (b) | `tapPrimary` drops the `isRequesting` guard | `test_secondTapWhileRequestingIsIgnored` | test hangs (the second tap re-enters the gated `requestScreenTime` closure, deadlocking on the single-consumer `AsyncStream`); confirmed via a 90s external `timeout` — `** BUILD INTERRUPTED **`, no completion, i.e. the guard's absence breaks the concurrency contract this test exists to catch |
| (c) | bridge `.done` returns `.denied(...)` | `RedesignPermissionsBridgeTests` | 1 failure: `test_eachStepReturnsItsServicesOutcomeAndDoneRequestsNothing` — `denied(line: "MUTANT (c)")` is not equal to `granted` |
| (d) | `skip()` allowed on `.screenTime` | `RedesignPermissionsFlowModelTests` | 1 failure: `test_skipIsANoOpOnScreenTimeAndOnDone` — step moved to `notifications` instead of staying at `screenTime` |
| (e) | seed parser falls back to `.screenTime` on an unrecognized step name (e.g. `"sleep"`) instead of returning nil | `OnboardingSeedTests/test_permissionsSeedParses` | 1 failure: `XCTAssertNil` failed — parser returned a seed tuple for `"sleep"` |

Each file's `shasum -a 256` after restoration matched the pre-mutation hash exactly:
- `RedesignPermissionsFlowModel.swift`: `e393fae8...` (mutants a, b, d)
- `RedesignPermissionsBridge.swift`: `9654e1a8...` (mutant c)
- `OnboardingSeed.swift`: `6c2ab12f...` (mutant e)

## Files changed

- `Tithe.xcodeproj/project.pbxproj`
- `Tithe/Debug/OnboardingSeed.swift`
- `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift`
- `Tithe/Screens/Redesign/Integration/RedesignPermissionsBridge.swift`
- `Tithe/Screens/Redesign/Integration/RedesignPermissionsFlow.swift` (new)
- `Tithe/Screens/Redesign/Integration/RedesignPermissionsFlowModel.swift` (new)
- `TitheTests/OnboardingSeedTests.swift`
- `TitheTests/RedesignPermissionsBridgeTests.swift`
- `TitheTests/RedesignPermissionsFlowModelTests.swift` (new)

Not touched (per hard rules): `PermissionsScreen.swift`, `FocusAuthorizationService.swift`,
`NotificationService.swift`, `HealthKitService.swift`, `PermissionsSequenceView.swift`,
`CopyBank.swift`, `scripts/ship-check.sh`, any money-path file.

## Self-review

- **Outcomes come from the services' facts, never from the request's return value.**
  `RedesignPermissionsBridge.live` (:35-52) awaits the `Void`-returning `requestAuthorization()`
  and then reads `focus.isAuthorized` / `notifications.isAuthorized` / `health.isAuthorized` —
  there is no return value from those services to have used instead; the outcome is a fresh read
  of the service's own published state, exactly the pattern `PermissionsSequenceView.primaryTapped`
  (`:797-820`) already uses.
- **A denial keeps the step.** `tapPrimary()`'s `.denied(let line)` branch (:35-36) only sets
  `screen.deniedLine`; `move(to:)` is called exclusively from the `.granted` branch. Confirmed by
  `test_screenTimeDenialStaysOnTheStepWithTheLineThenRetries` and mutant (c)'s failure mode.
- **`skip()` is a no-op on step 1 and Done.** Guarded explicitly (:44) and pinned by the added
  `test_skipIsANoOpOnScreenTimeAndOnDone`, which mutant (d) breaks.
- **Done rows derived at entry.** Both entry points — `init` when `initialStep == .done` (:21)
  and `move(to:)` when `next == .done` (:59) — call `Self.rows(...)` with a fresh `facts()` read,
  never from a value cached earlier in the walk. Mutant (a) confirms `move(to:)`'s half of this.
- **The seed affects rendering and outcomes only under `#if DEBUG`.** `seed()` (:44-50) returns
  `nil` unconditionally under `#else`; `bridge(...)` (:52-58) and `initialDeniedLine(...)`
  (:64-69) each fall through to the live-service branch outside `#if DEBUG`, and the only two
  functions that name `ScreenFixtures`/`OnboardingSeed` (`seededBridge` at :74-81, and `seed()`
  itself) are fenced. `ReleaseFixtureBoundaryPinTests` (both sweeps) passed against the new file.
- **Release builds.** Confirmed twice (before and after the mutant round).
- **Trailer present.** Commit `ca8a31b` ends with `Co-Authored-By: Claude Fable 5.1
  <noreply@anthropic.com>`.

## Concerns

1. **Brief's own `RedesignPermissionsFlow` init sketch does not compile in Release as written.**
   The brief's literal code (`let bridge = seed.map { Self.seededBridge($0) } ?? ...`) would
   reference `Self.seededBridge` unconditionally even though that function is `#if DEBUG`-fenced,
   which fails to compile under `-configuration Release`. I restructured the seed plumbing into
   `seed()`/`bridge(...)`/`facts(...)`/`initialDeniedLine(...)` static helpers (mirroring
   `RedesignAuditFlow.seededModel()`'s existing dual-`#if DEBUG`-definition pattern) so the call
   site itself never names a DEBUG-only symbol outside a DEBUG block. Behavior is identical to
   the brief's intent; only the fencing mechanics differ. Flagging this since it is a deviation
   from the brief's verbatim code, made to satisfy the Release-build requirement the brief itself
   states.
2. **Mutant (b) is caught by a hang, not a clean assertion failure.** Removing the
   `isRequesting` guard causes `test_secondTapWhileRequestingIsIgnored`'s second `tapPrimary()`
   call to re-enter the gated `requestScreenTime` closure and deadlock on the single-consumer
   `AsyncStream` the test uses as its gate. This is unambiguous evidence the guard is load-bearing
   (a real double-tap in the app would similarly double-fire the OS permission sheet without it),
   but it means CI would see this mutant as a *timeout* rather than a red assertion — worth noting
   for anyone re-running this suite under a strict per-test time budget.
3. **`permissionsNotifications` and `permissionsHealth` remain over the 2.5% visual gate** (3.23%,
   2.79%). This task's own gate for these two nodes is byte-identity with the fixture shot, which
   both satisfy — the residual is unchanged, pre-existing (ruling Q7), and out of scope here.
4. Debug binary shasum differs between the pre-mutation install (`b53613c2...`) and the
   post-restoration rebuild (`f54873c1...`) despite identical source — expected Mach-O
   build-metadata churn, not a source regression; source-level `shasum` on each touched `.swift`
   file is the actual restoration proof and all three matched.

## Report path

`/Users/irelandmcgill/Tithe/.claude/worktrees/redesign/.superpowers/sdd/2026-09-09-redesign-permissions-node-completion/task-3-report.md`

## Fix round 1

Addresses the review's Important 1 and Minor 1/2 findings against `ca8a31b`, per controller
ruling Q9. Touched only `TitheTests/RedesignPermissionsFlowModelTests.swift`,
`Tithe/Screens/Redesign/Integration/RedesignPermissionsFlow.swift` (comment),
`Tithe/Debug/OnboardingSeed.swift` (comment), `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift`
(comment).

### Important 1 — bounded double-tap test

The old body's only defense against a regressed `isRequesting` guard was an indefinite hang: a
second consumer on the single-value `AsyncStream` gate deadlocks with no assertion firing. New
body (`TitheTests/RedesignPermissionsFlowModelTests.swift:85-117`):

```swift
func test_secondTapWhileRequestingIsIgnored() async {
    let calls = Calls()
    let gate = AsyncStream<Void>.makeStream()
    let bridge = RedesignPermissionsBridge(requestScreenTime: { calls.list.append("st"); for await _ in gate.stream { break }; return .granted },
                                           requestNotifications: { .granted }, requestHealth: { .granted })
    let m = RedesignPermissionsFlowModel(bridge: bridge, includesHealth: true, facts: { (true, true, true) })

    let raceResolved = expectation(description: "double-tap race resolves before the deadline")
    Task {
        let first = Task { await m.tapPrimary() }
        try? await Task.sleep(nanoseconds: 20_000_000)
        XCTAssertTrue(m.screen.isRequesting)
        let secondCompleted = await m.tapPrimary()     // must return false promptly, not block
        XCTAssertFalse(secondCompleted, "a second tap while requesting must be ignored, not queued")
        gate.continuation.yield(()); gate.continuation.finish()
        _ = await first.value
        raceResolved.fulfill()
    }
    await fulfillment(of: [raceResolved], timeout: 2.0)

    XCTAssertEqual(calls.list, ["st"])
    XCTAssertEqual(m.screen.step, .notifications)
}
```

The whole race — first tap started, `isRequesting` observed, second tap fired and asserted to
return `false` promptly, gate released, first tap awaited — runs inside one unstructured `Task`
that only fulfills `raceResolved` at the end. `await fulfillment(of:timeout:)` bounds the wait
to 2 seconds regardless of what happens inside that inner `Task`. The `calls == ["st"]` and
`step == .notifications` assertions are unchanged from the brief.

**Run command:**
```
xcodebuild test -project Tithe.xcodeproj -scheme Tithe -configuration Debug \
  -destination 'platform=iOS Simulator,id=3B1D3859-0777-4F3F-AFF6-BEE14DA67F54' \
  -only-testing:TitheTests/RedesignPermissionsFlowModelTests \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a" \
  -resultBundlePath "<unique>.xcresult"
```

**Counts (restored implementation, before mutant), via `xcrun xcresulttool get test-results
summary`:** `totalTestCount: 8`, `passedTests: 8`, `failedTests: 0`, `result: "Passed"`.
Bundle: `.../tithe-redesign-p2a/task3-fixround1-1788983750.xcresult`.

**Mutant (b) re-run** — `isRequesting` guard removed from `tapPrimary()`:
```swift
func tapPrimary() async -> Bool {
    // MUTANT (b): isRequesting guard removed.
    if screen.step == .done { return true }
    ...
```
Result: 3 failures, test case `test_secondTapWhileRequestingIsIgnored` failed in **2.075
seconds** (elapsed wall time for the whole `xcodebuild test` invocation: 61s, dominated by
incremental compile/codesign; the test case itself is reported at 2.075s). Failure messages:
```
error: -[TitheTests.RedesignPermissionsFlowModelTests test_secondTapWhileRequestingIsIgnored] :
Asynchronous wait failed: Exceeded timeout of 2 seconds, with unfulfilled expectations:
"double-tap race resolves before the deadline".
TitheTests/RedesignPermissionsFlowModelTests.swift:115: error: ... XCTAssertEqual failed:
("["st", "st"]") is not equal to ("["st"]")
TitheTests/RedesignPermissionsFlowModelTests.swift:116: error: ... XCTAssertEqual failed:
("screenTime") is not equal to ("notifications")
```
Legible, bounded failure with the expectation's own name in the message — the goal of this fix
round. Bundle: `.../tithe-redesign-p2a/task3-fixround1-mutantb-1788983843.xcresult`.

**Restoration, shasum-verified:** reverted the mutant edit by hand (no `git checkout`/`stash`).
`shasum -a 256 Tithe/Screens/Redesign/Integration/RedesignPermissionsFlowModel.swift` →
`e393fae82eaf25d4d4f15b07e7db88e9324bd95770ec5b2299348785bb7cb470`, matching the pre-mutation
hash recorded in the original report and confirmed by `git diff --stat` on that file reporting
no changes. Re-ran the focused suite after restoration:
`totalTestCount: 8`, `passedTests: 8`, `failedTests: 0`, `result: "Passed"`.
Bundle: `.../tithe-redesign-p2a/task3-fixround1-final-1788983923.xcresult`.

### Minor 1 — stale "Task 4" doc comment

`Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:10-13` (now):
```swift
    // Plan 1b, Task 3: the three permission services `PermissionsSequenceView` reaches
    // (`Tithe/Screens/PermissionsSequenceView.swift:390-392`), injected by Gate 1's modifier
    // chain (`TitheApp.swift` ~:461-471) under the same names. Consumed by
    // `RedesignPermissionsFlow`'s `init` below (`.familyControls`), not by this view directly.
```
Was: "Task 4: the three permission services...", left over from an earlier task-numbering pass.
Now names the actual consumer, `RedesignPermissionsFlow` (plan 1b Task 3).

### Minor 2 — simulator-grant comments corrected

Two comments asserted "the simulator never grants Screen Time," which is backwards:
`FocusAuthorizationService.requestAuthorization()` (`Tithe/Services/FocusAuthorizationService.swift:302-307`)
catches the request's thrown error under `#if targetEnvironment(simulator)` and sets
`isAuthorized = true` — i.e. the simulator always fakes a GRANT, never a denial. The DEBUG seed
exists precisely so a denial can still be captured on a simulator.

`Tithe/Screens/Redesign/Integration/RedesignPermissionsFlow.swift:36-40` (now):
```swift
    // `-titheSeedPermissions <step> [-titheSeedPermissionsDenied] [-titheSeedPermissionsGrants
    // 1,1,0]` (`OnboardingSeed.permissions(arguments:)`). Grants seed BOTH the outcomes the
    // bridge returns and the facts the Done rows read, so a denied capture can be walked on a
    // simulator, where `FocusAuthorizationService.requestAuthorization()` treats the request's
    // thrown error as a GRANT (`FocusAuthorizationService.swift:302-307`) rather than ever
    // reporting a denial on its own. Nothing on device.
```

`Tithe/Debug/OnboardingSeed.swift:84-91` (now):
```swift
    /// capture any of `RedesignPermissionsFlow`'s states through the real route: the step to
    /// land on, whether the current step shows the denied line, and the three grant facts the
    /// bridge returns AND the Done rows read (`RedesignPermissionsFlow`'s own doc comment). This
    /// seed exists precisely because a simulator cannot produce a real Screen Time denial on its
    /// own — `FocusAuthorizationService.requestAuthorization()` treats the request's thrown
    /// error there as a GRANT (`FocusAuthorizationService.swift:302-307`) — so the seed fakes the
    /// denial to still walk and capture every state. An unrecognized step name (e.g. a typo) is
    /// simply not applied, the same "no crash on a bad seed" discipline `screen(named:)`
    /// establishes above.
```

(The brief's finding cited `RedesignPermissionsFlow.swift:37-39` and `OnboardingSeed.swift:182-186`;
the actual lines carrying this text at HEAD were `RedesignPermissionsFlow.swift:38` and
`OnboardingSeed.swift:89` — `OnboardingSeed.swift` is 109 lines total, so `182-186` does not
exist in this file at this revision. Fixed the text at its real location; content matches the
finding.)

### Builds

Debug, simulator `3B1D3859-0777-4F3F-AFF6-BEE14DA67F54` (iPhone 17, iOS 26.2),
`xcodebuild build -scheme Tithe -configuration Debug`: **BUILD SUCCEEDED**. All four edits are
either test-only or comment-only in app code (no executable-code change in
`RedesignPermissionsFlow.swift`, `OnboardingSeed.swift`, or `RedesignOnboardingContainerView.swift`);
Release is unaffected and was not rebuilt for this round.

### Commit

`df4ac76` — "test(redesign): double-tap guard test fails fast under a deadline; simulator-grant
comments corrected (Task 3 review)", trailer `Co-Authored-By: Claude Fable 5.1
<noreply@anthropic.com>`. `git status --short` clean after commit; only the four rule-permitted
files changed (`git diff --stat` against `ca8a31b`: 4 files changed, 38 insertions, 14
deletions).
