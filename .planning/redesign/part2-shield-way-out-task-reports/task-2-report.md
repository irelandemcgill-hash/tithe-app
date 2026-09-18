# Task 2 report — removing a schedule lifts the shield it raised (F-26)

Base: `f77ae74`. Branch `redesign-2026-09`. Every claim below is labelled
**verified-in-code** (cited `file:line`), **verified-by-run** (cited log file and line) or
**not-yet-checked**.

---

## 1 · What changed

| File | Symbol | Lines | What |
|---|---|---|---|
| `Tithe/Services/ForeignShieldService.swift` (NEW, app target only) | `protocol ShieldStore` | `:10-15` | `shieldsUp` + `clearAll()`, the one seam onto `ManagedSettingsStore` |
| same | `struct ManagedShieldStore` | `:22-40` | the real store behind that seam |
| `Tithe/Services/ScheduleService.swift` | `shieldStore` property | `:46` | injected, defaulted |
| same | `init(center:shieldStore:)` | `:50-54` | `shieldStore: ShieldStore = ManagedShieldStore()` — defaulted, so no call site changed |
| same | `register(_:)` | `:97-105` | writes `…{uuid}.weekday` / `.startMinutes` / `.endMinutes` beside the existing three |
| same | `unregister(_:)` | `:128-146` | the lift: `unregisterClears` → `clearAll()`, remove owner key, `blockingConfirmed = false`, breadcrumb, log |
| same | `unregister(_:)` | `:153-155` | the three new keys removed with the old three |
| `Tithe/Models/ScheduleInterval.swift` | `endDate(onOrAfter:calendar:)` | `:31-40` | R-SH5 (c) clamp: `max(end, date)` |
| `Tithe/Models/ShieldOrphanPolicy.swift` | doc on `phaseHoldsShields` | `:10-21` | R-SH5 (a) correction, dated |
| `TitheTests/ShieldWayOutTests.swift` | `MockShieldStore`, setUp/tearDown, `makeSchedule`, 6 tests | `:21-27`, `:34-84`, and below | see §4 |
| `Tithe.xcodeproj/project.pbxproj` | 4 lines | — | `ForeignShieldService.swift` registered in the app target's Sources phase (anchor `ScheduleService.swift`, via `scratchpad/lane-tools/pbxadd.py`) — ruling R-SH2 |

**Order inside `unregister` (brief item 5) — verified-in-code, `ScheduleService.swift:128-157`:**
`activityName` / `prefix` / `uuid` / `defaults` are bound, then the ownership check and the lift run,
then `center.stopMonitoring`, then the six key removals, then the reminder cancel. If
`stopMonitoring` throws or logs, the shield is already down.

**Not done, deliberately (ponytail, YAGNI):** no `TitheTests/ShieldTestDoubles.swift`. `MockShieldStore`
is declared at FILE SCOPE in `ShieldWayOutTests.swift:21-27`, which makes it internal to the whole
`TitheTests` target — exactly how `MockDeviceActivityCenter` lives at file scope in
`ScheduleServiceTests.swift:8` and is already used from `ShieldWayOutTests.swift:109`. Task 3's tests
can reach it from any file in the target. A new test file costs four hand-edited `project.pbxproj`
sections and buys nothing here. **Verified-by-run:** the mutant and suite runs compile and use it.

## 2 · The `ActivityCategoryPolicy` pattern, and why

**Verified-in-code against the SDK**, `iPhoneOS.sdk/.../ManagedSettings.swiftmodule/arm64e-apple-ios.swiftinterface:253-258`:

```swift
public enum ActivityCategoryPolicy<Activity>: Swift.Equatable {
  case none
  case specific(Set<ActivityCategoryToken>, except: Set<Token<Activity>> = [])
  case all(except: Set<Token<Activity>> = [])
}
```

and `shield.applicationCategories` is `ActivityCategoryPolicy<Application>?` (`:344`). What shipped
(`ForeignShieldService.swift:24-38`):

```swift
if let apps = shield.applications, !apps.isEmpty { return true }
switch shield.applicationCategories {
case .all:                        return true
case .specific(let categories, _): return !categories.isEmpty
default:                          return false
}
```

Three decisions, each a reading of that interface:

1. `.all` counts as up — the brief's own instruction, and the case exists, so a policy of "everything
   except these" is a shield.
2. `default:` rather than `case .none, nil:`. The enum has its OWN `.none` case, which collides with
   `Optional.none` when switching over the optional: `case .none` would compile but read as "no policy
   set", conflating two different facts. `default:` covers both and says so in the comment.
3. `case .all` with no associated-value pattern — legal since SE-0155 and what the brief asked for.

**This code cannot be exercised on a simulator.** Family Controls does not enforce there; the store
accepts writes and shields nothing. So `ManagedShieldStore` is **verified-in-code only** — never
verified-by-run, on any of the runs below — which is exactly why the seam exists and why the
implementation is nine lines. Everything above it is pinned against `MockShieldStore`.

## 3 · Every `ScheduleService(` construction

**Verified-in-code**, `grep -rn "ScheduleService(" --include="*.swift" .` over the whole repo:

| Site | Form | Needed editing? |
|---|---|---|
| `Tithe/TitheApp.swift:22` | `@StateObject private var scheduleService = ScheduleService()` | no |
| `Tithe/Screens/SettingsView.swift:1343` | `.environmentObject(ScheduleService())` (a `#Preview`) | no |
| `TitheTests/ScheduleServiceTests.swift:49` | `ScheduleService(center: mockCenter)` | no |
| `TitheTests/ShieldWayOutTests.swift:109` | `ScheduleService(center: MockDeviceActivityCenter())` | no |

Four sites, all covered by the defaulted parameter. **Verified-by-run:** whole-scheme build succeeded
(`task-2-logs/build-scheme.log`, `** BUILD SUCCEEDED **`, exit 0, 6 warnings — all pre-existing
Firebase/AppIntents noise, none from the files this task touched).

## 4 · Each test and what it pins

All in `TitheTests/ShieldWayOutTests.swift`. The three `ScheduleService` tests stayed in this class
(not in `ScheduleServiceTests`) because `SchemaV4.FocusSchedule`'s memberwise init needs no
`ModelContainer` — `ScheduleServiceTests` builds one inline in every test and has no shared helper to
borrow, so a local `makeSchedule` (`:79-84`) is the whole cost. Verified by the suite run.

| Test | Pins |
|---|---|
| `testDisablingTheOwningScheduleLiftsItsShield` | the fix. Owner == this schedule → exactly one `clearAll()`, owner key gone, breadcrumb written, `blockingConfirmed` false |
| `testDisablingAScheduleNeverTouchesARunningSessionsShield` | the bias-to-keep half, in TWO passes: (a) owner `tithe.focus.session` — nothing clears; (b) **owner == nil with `tithe.session.isActive` true** — nothing clears and nothing is recorded as cleared. (b) is the case that actually ships: `ShieldEnforcementService.applyShields` never writes `tithe.shield.ownerActivity` (Task 1 review; re-confirmed by grep — the key is written only by the monitor extension), so an app-started session has NO owner, and `unregisterClears` refusing a missing owner is the whole of what protects it |
| `testRegisterWritesTheIntervalTheShieldAndHomeRead` | `register` writes weekday / startMinutes / endMinutes under the extension's own `tithe.schedule.{uuid}.` spelling, AND `unregister` removes all three (a stale interval under a deleted UUID would tell a later sweep to keep a shield for a row that no longer exists) |
| `testAScheduleIntervalsEndIsNeverBeforeTheMomentItIsAskedAbout` | R-SH5 (c). America/New_York, 2026-11-01, block 01:00–01:45 queried at the second 01:30 (EST): the end is `>=` the query. Pre-fix red quoted below |
| `testTheArbitrationsPrefixesAreTheAppsOwnConstants` | R-SH5 (b). `ShieldIntervalArbitration.schedulePrefix == AppGroup.Keys.schedulePrefix`, `.calendarPrefix == CalendarService.startActivityPrefix` |
| `testThePolicyAndTheEnginesOwnPropertyStillAgreeOnEveryPhase` | R-SH5 (a). `phaseHoldsShields(p) == p.shieldsUp` for all twelve cases, plus `count == 12` |

**App Group hygiene (ruling R-SH3)** — `:38-71`. `setUp` snapshots and clears the four volatile keys
(`tithe.shield.ownerActivity`, `tithe.session.isActive`, `tithe.session.blockingConfirmed`,
`tithe.shield.lastForeignClear`); `tearDown` removes them, restores whatever they held, then sweeps
every `tithe.schedule.`-prefixed key — the same prefix sweep `ScheduleServiceTests.tearDown:52-57`
already does.

**R-SH5 (b) note:** both constants are plain internal `static let`s
(`ManagedSettingsStore+Tithe.swift:19,21`), so the pins are real equality asserts. No source scan was
needed and no access level was widened.

## 5 · Mutants

Harness `scratchpad/lane-tools/mutant-harness.sh`; driver
`scratchpad/lane-tools/shieldway-task2-mutants.sh`. All four dry-run clean in BOTH directions before
any byte was written (`/tmp/task2-dryonly.sh`, a `sub`/`run`-stubbed copy of the driver — four
mutants, zero `DRY-RUN FAIL`). Logs under `.superpowers/sdd/2026-09-18-shield-way-out/task-2-logs/mutants/`;
`restored (byte-identical…)` and `tree clean (modified set == the run's own change set)` are teed into
each. **All verified-by-run.**

| Mutant | Mutation | Killed by | Log |
|---|---|---|---|
| `s2-no-lift` | `shieldStore.clearAll()` → `_ = shieldStore.shieldsUp` | `testDisablingTheOwningScheduleLiftsItsShield`, 1 assertion — `XCTAssertEqual(store.clears, 1)` | `mutants/s2-no-lift.log` |
| `s2-lift-always` | the whole `if ShieldIntervalArbitration.unregisterClears(…) {` call site → `if true {` | `testDisablingAScheduleNeverTouchesARunningSessionsShield`, 4 assertions — both `XCTAssertEqual(store.clears, 0)`, the owner-preserved assert, and the no-breadcrumb assert | `mutants/s2-lift-always.log` |
| `s2-no-end-key` | the `.endMinutes` write → `_ = cal` | `testRegisterWritesTheIntervalTheShieldAndHomeRead`, 1 assertion — `object(forKey: "\(p).endMinutes") as? Int` nil vs 645 | `mutants/s2-no-end-key.log` |
| `s2-endDate-unclamped` | `return max(end, date)` → `return end` | `testAScheduleIntervalsEndIsNeverBeforeTheMomentItIsAskedAbout`, 1 assertion — `XCTAssertGreaterThanOrEqual` | `mutants/s2-endDate-unclamped.log` |

Zero build failures. **One tooling result, reported not banked:** the first `s2-no-lift` run produced
`Testing failed: Tithe (81788) encountered an error (Early unexpected exit, operation never finished
bootstrapping - no restart will be attempted. (Underlying Error: Test crashed with signal term before
establishing connection.))` (`mutants/s2-no-lift.log:1746-1747`). The harness's runner-failure regex
does not carry that phrasing, so it classified it `FAILED, BUT NOT BY …` — correct in the safe
direction (no kill banked), wrong in its reason. The simulator was shut down and rebooted and the
mutant re-run; it then killed by name, and that is the log now on disk. **Concern C1 below.**

## 6 · Gates and counts — all verified-by-run

| Run | Result | Log |
|---|---|---|
| Focused RED (before implementation) | 76 executed, **7 failures**, 0 unexpected — the 3 new `ScheduleService` pins and the DST pin | `task-2-logs/red.log:` the `Executed 76 tests` line |
| Focused GREEN — `ShieldWayOutTests` (14), `ScheduleServiceTests`, `CalendarServiceTests`, `ShieldCopyTests` | **76 executed / 76 passed / 0 failed / 0 skipped**, exit 0 | `task-2-logs/green.log` |
| Whole-scheme build (app + all extensions) | `** BUILD SUCCEEDED **`, exit 0 | `task-2-logs/build-scheme.log` |
| **Full iOS suite, erased lane simulator** | **2430 executed / 2426 passed / 0 failed / 4 skipped**, exit 0 | `task-2-logs/full.log:8003` — `Executed 2430 tests, with 4 tests skipped and 0 failures (0 unexpected) in 30.039 (30.810) seconds` |

Expected 2424 + 6 new tests = **2430. Exact.** `scripts/ship-check.sh` untouched.

Lane: `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`, simulator
`21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData `tithe-redesign-p3`.

## 7 · R-SH5 items

- **(a)** Agreement test added (§4) — 12/12 agree, **verified-by-run**. The false sentence at
  `ShieldOrphanPolicy.swift:10-13` is corrected in place with a dated correction
  (`:14-15`, "*Corrected 2026-09-18 under ruling R-SH5*"), never silently. The new text states the
  honest reason: `SessionPhase.shieldsUp` has ZERO production callers — **verified-in-code**, by
  `grep -rn "shieldsUp\|carriesLiveActivity"` across `Tithe/` and all three extension targets, which
  returns only its own definition (`SessionPhase.swift:140`) and doc mentions; the Live Activity seam
  gates on `carriesLiveActivity` (`SessionService.swift:1869`, `guard phase.carriesLiveActivity else
  { return .end }`). The duplicate stands because a property nothing depends on is a property nobody
  would notice changing, and the sweep's teardown decision must not hang on one.
- **(b)** Both prefix pins added as equality asserts (§4). Neither constant is `private`; no access
  level was widened; no source scan needed.
- **(c)** Clamp shipped (`ScheduleInterval.swift:38-39`) with its own test and its own mutant. The
  pre-fix red is quoted evidence the bug was real, not theoretical: `task-2-logs/red.log`,
  `XCTAssertGreaterThanOrEqual failed: ("2026-11-01 05:45:00 +0000") is less than ("2026-11-01
  06:30:00 +0000")` — the unclamped call returned 01:45 **EDT**, 45 minutes before the 01:30 **EST**
  it was asked about.

## 8 · Self-review

**What I would attack in this diff.**

1. `unregister` now does two things, and the lift is the one that matters. It runs first
   (`:136-146`) precisely so nothing downstream can swallow it — but it also means a schedule the
   member deletes while it owns a shield is the ONLY path that clears; a schedule deleted from the
   store without `unregister` being called still strands. `reRegisterAll` calling `unregister` for
   every disabled schedule on each foreground (`:61-66`) heals the disable path but NOT a hard
   delete whose row is gone before the sweep. That is Task 3's case (no owner row → orphan), and
   ruling R-SH4 already says a missing interval key means keep. **Stated, not fixed here.**
2. The breadcrumb key `tithe.shield.lastForeignClear` is a bare literal in two places (the service
   and the test), not an `AppGroup.Keys` constant. The plan's Global Constraints name it as a
   literal and Task 3 will read it; a constant is the right home, but adding one to `AppGroup.swift`
   before its reader exists is speculative. **Flagged for Task 3 to fold in.**
3. `ManagedShieldStore.shieldsUp` reads `webDomains` / `webDomainCategories` not at all. Tithe never
   shields a web domain (`ShieldEnforcementService` sets `shield.applications` only), so a
   web-domain-only shield cannot be one of ours. **Verified-in-code** by what the app writes; if that
   ever changes, `shieldsUp` under-reports and the sweep keeps — the safe direction.
4. `testDisablingAScheduleNeverTouchesARunningSessionsShield` calls `makeSchedule()` twice and gets
   two different UUIDs. Deliberate: neither is the owner, which is the point, and using one schedule
   would weaken pass (b) to a same-UUID coincidence.
5. The `s2-lift-always` mutant replaces the whole call site rather than the predicate body — Task 1's
   `s1-unregister-any` already mutates the predicate itself, in a Task 1 file. One mutant per file is
   the harness rule, and this is Task 2's file, so the two together pin both ends of the same wire.

**Concerns.**

- **C1 (tooling, carries to every later task in this lane).** The harness's runner-failure regex
  misses `Early unexpected exit, operation never finished bootstrapping` / `Test crashed with signal
  term before establishing connection`. It fails safe (a real runner crash is never banked as a kill)
  but reports the wrong reason, and a wrong reason is how a tooling result gets re-run as a real one —
  the exact failure mode the harness's own 2026-09-16 comment records. I did **not** edit
  `mutant-harness.sh`: it is shared by every lane script in the repo and is not in this task's scope.
  Recommend a one-line regex widening as its own change.
- **C2.** `ManagedShieldStore` is verified-in-code only and always will be on this hardware path. The
  first real evidence either branch works arrives on device. The seam keeps that untestable surface
  to nine lines; it does not make it tested.

---

# Fix round 1 — 2026-09-18 (ruling R-SH6, one Critical)

Base for this round: `5fcb5e2` (the controller's plan-correction commit sitting on my `56e50d1`).
The defect was in the plan's code block, implemented faithfully; the plan's own Global Constraints
already required the guard the block omitted.

## F1 · The Critical, and what closed it

**The path — verified-in-code, every link:** a schedule window shields (owner
`tithe.schedule.{uuid}`, `tithe.session.isActive` false) → the member starts a real session on top
→ `ShieldEnforcementService.applyShields` (`:45-49`) writes ONLY `shield.applications` and
`shield.applicationCategories`, never `tithe.shield.ownerActivity`; the extension's
`intervalDidStart` would rewrite the owner, but `ShieldEnforcementService.swift:57-64` documents
that "short sessions register no schedule at all" → the member turns that schedule off from
Settings mid-session → `unregisterClears` was TRUE → `clearAll()` emptied the shared
`.titheSession` store → the live session ran unshielded with its clock and consequence still going.

**The fix** — `ScheduleService.swift:165-167`, all three conjuncts, in R-SH6's order:

```swift
if !defaults.bool(forKey: AppGroup.Keys.sessionIsActive),
   !liveSessionHoldsShields(),
   ShieldIntervalArbitration.unregisterClears(
    ownerActivity: defaults.string(forKey: AppGroup.Keys.shieldOwnerActivity),
    unregisteringActivity: activityName.rawValue) {
```

**Why conjunct 2 is not redundant — verified-in-code:** `SessionService.swift:525` sets
`sessionIsActive` FALSE on the wellbeing early exit, and `:1431` (`shieldService.reapplyShields()`)
puts shields back up for the earn-back lock. Shields up, flag false. `ScheduleService` cannot see a
phase, so it asks one injected question. `SessionService.swift` was read, never edited.

## F2 · The closure and its wiring

`ScheduleService.swift:58` — `var liveSessionHoldsShields: () -> Bool = { true }`. **Defaults to
keep.** A default of `{ false }` would make every unwired construction (preview, test, a call site
someone adds later) a shield-clearing one; mutant `s2f-default-lifts` is that exact flip.

`TitheApp.swift:954-970`, first statement of `.onAppear`, before anything calls `reRegisterAll`
(scene-active, `:1100`). One assignment, nothing else in that file touched:

```swift
let live = sessionService
scheduleService.liveSessionHoldsShields = { [weak live] in
    MainActor.assumeIsolated {
        live.map { ShieldOrphanPolicy.phaseHoldsShields($0.phase) } ?? true
    }
}
```

**Concurrency — what I did and why.** `SessionService` IS `@MainActor`
(`SessionService.swift:34`); `ScheduleService` is not, and `liveSessionHoldsShields` is a plain
non-isolated `() -> Bool` as R-SH6 specified. The smallest thing that compiles with no new warning
is `MainActor.assumeIsolated` **inside the closure body**, so the hop stays in the wiring and
neither `ScheduleService` nor the test doubles gain an isolation annotation. `unregister`'s call
sites are all main-thread — **verified-in-code**: `ScheduleListView.swift:98` (toggle binding
setter), `:135` (`deleteSchedule`), and `TitheApp.swift:1100` (`reRegisterAll`), plus XCTest, which
runs non-async test methods on the main thread. `?? true` keeps the R-SH6 semantics: a released
service is unknown, and unknown holds. **Verified-by-run:** whole-scheme build
`fix1-build-scheme.log`, `** BUILD SUCCEEDED **`, exit 0, and the only warnings in the build are
two pre-existing ones (`EditorialImageView.swift:57`, `TitheApp.swift:166`) — none from the lines
this round wrote.

## F3 · Tests (all in `ShieldWayOutTests`)

| # | Test | Pins |
|---|---|---|
| a | `testDisablingAScheduleNeverTouchesARunningSessionsShield`, pass (a) | **FOLDED IN**, and it is what now earns the test's name: owner == THIS schedule, flag true, closure `{ false }` ⇒ `clears == 0`, owner key unchanged, no breadcrumb |
| f | same test, passes (b) and (c) | kept verbatim — the extension-owned session, and the owner-nil app-applied session the review flagged as passing for the wrong reason. Pass (a) is the one that reads the flag |
| b | `testTheFitnessEarnBackLockKeepsItsShieldThoughTheFlagIsFalse` | owner == this schedule, flag false, closure `{ true }` ⇒ `clears == 0` |
| c | `testDisablingTheOwningScheduleLiftsItsShield` | closure set to `{ false }` explicitly, since the default now keeps |
| d | `testAScheduleServiceNobodyWiredNeverLifts` | a fresh service, closure untouched, owning the shield ⇒ `clears == 0` |
| e | `testTheAppWiresTheLiveSessionQuestionIntoScheduleService` | source pin on `TitheApp.swift` (comments stripped by the existing `Self.code` helper): the assignment exists, and the 400 characters after it mention `ShieldOrphanPolicy.phaseHoldsShields(` |
| g | in test (c) | `blockingConfirmed` is seeded TRUE, then asserted `object(forKey:) as? Bool == false` — a write, not an absence |

**Verified-by-run, RED before the change** (`fix1-red.log`, the `Executed 79 tests, with 11
failures` line): a, b, d and e each failed by assertion, e.g. `ShieldWayOutTests.swift:249 … ("1")
is not equal to ("0") - ownership is not enough: a live session's shield is never lifted by editing
a schedule`.

## F4 · Comment corrections

- `ScheduleService.swift:152-164` — the ordering comment now says the truth: the lift reads
  `tithe.shield.ownerActivity`, which is NOT among the per-schedule keys removed below, so running
  first is about `stopMonitoring` (the shield comes down even if that OS call throws or
  misbehaves), not about key lifetime.
- `ScheduleService.swift:101-105` — R-SH7 recorded as a decision: the interval keys are written
  even when `startMonitoring` threw, because they describe the member's block rather than the OS
  registration, and an interval nothing monitors reads as in-interval ⇒ keep. The opposite would
  leave a shield from an earlier successful registration with no interval to justify it, and the
  sweep would clear it.

## F5 · Mutants — all verified-by-run

Driver `scratchpad/lane-tools/shieldway-task2-fix1-mutants.sh`, house harness. All four dry-run
clean both directions before any byte was written (`/tmp/task2-fix1-dryonly.sh`, four mutants, zero
`DRY-RUN FAIL`). **Zero build failures; every log carries `restored (byte-identical…)` and `tree
clean`.**

| Mutant | Mutation | Killed by | Log |
|---|---|---|---|
| `s2f-no-flag-guard` | conjunct 1 deleted | `testDisablingAScheduleNeverTouchesARunningSessionsShield`, 6 assertions | `mutants/s2f-no-flag-guard.log` |
| `s2f-no-phase-guard` | `!liveSessionHoldsShields(),` → `true,` | `testTheFitnessEarnBackLockKeepsItsShieldThoughTheFlagIsFalse`, 2 assertions | `mutants/s2f-no-phase-guard.log` |
| `s2f-default-lifts` | default closure `{ true }` → `{ false }` | `testAScheduleServiceNobodyWiredNeverLifts`, 2 assertions | `mutants/s2f-default-lifts.log` |
| `s2f-unwired` | `scheduleService.` → `ScheduleService().` (assigns onto a throwaway; the real service stays unwired) | `testTheAppWiresTheLiveSessionQuestionIntoScheduleService`, 1 assertion | `mutants/s2f-unwired.log` |

The controller's widened runner-failure regex (`mutant-harness.sh:110`) held: no mutant in this
round was misclassified. **C1 from the first round is closed.**

## F6 · Gates — all verified-by-run

| Run | Result | Log |
|---|---|---|
| Focused RED | 79 executed, **11 failures** | `fix1-red.log`, the `Executed 79 tests` line |
| Focused GREEN — `ShieldWayOutTests` (17), `ScheduleServiceTests`, `CalendarServiceTests`, `ShieldCopyTests` | **79 executed / 79 passed / 0 failed / 0 skipped**, exit 0 | `fix1-green.log` |
| Whole-scheme build | `** BUILD SUCCEEDED **`, exit 0 | `fix1-build-scheme.log` |
| **Full iOS suite, erased lane sim** | **2433 executed / 2429 passed / 0 failed / 4 skipped**, exit 0 | `fix1-full.log:8015` — `Executed 2433 tests, with 4 tests skipped and 0 failures (0 unexpected) in 28.763 (29.531) seconds` |

2430 + 3 new test methods = **2433. Exact** (case (a) was folded into an existing test, so it adds
no count). `scripts/ship-check.sh` untouched.

## F7 · Concerns from this round

- **C3 (new, for Task 3).** The guard is now three conjuncts, and only conjunct 3 is a pure pinned
  function. Conjuncts 1 and 2 are a `UserDefaults` read and an injected closure, pinned only
  through `ScheduleService`. Task 3's sweep asks a very similar question through
  `ShieldOrphanPolicy.verdict(shieldsUp:phaseHoldsShields:sessionIsActiveFlag:…)` — which takes
  exactly these same three inputs. Once that exists, `unregister`'s guard is arguably the same
  predicate with `ownerScheduleInInterval` forced true, and keeping two spellings of one rule is
  how they drift. **Recommend Task 3 look at whether `unregister` should route through `verdict`;
  I did not unify them here** (the pure function does not exist in the shape `unregister` needs,
  and inventing it mid-fix-round is exactly the speculative move the plan forbids).
- **C4.** `MainActor.assumeIsolated` TRAPS rather than degrades if `unregister` is ever called off
  the main thread. All three call sites are main-thread today and the closure documents it, but the
  failure mode of a future background caller is a crash, not a wrong answer. That is the right
  direction for a shield decision (a wrong answer unshields a paying member), but it is a crash,
  and a reviewer should know it is deliberate.
- **C2 stands:** `ManagedShieldStore` remains verified-in-code only — Family Controls does not
  enforce on a simulator.
- **Runner flakiness, noted not fixed:** three runner hangs in this task (`fix1-red.log:1848`, `The
  test runner hung before establishing connection.`, and two others), each cleared by a simulator
  shutdown/boot and a re-run. Now correctly classified by the widened harness regex, but the
  underlying flake is real and costs a full re-run each time.
