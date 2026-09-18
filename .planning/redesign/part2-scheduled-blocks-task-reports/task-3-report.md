# Task 3 — wiring: launch, foreground, background refresh, in the right order

**Commit `25a8f1f`** on `redesign-2026-09`, base `d7d6e78`.
Files changed: `Tithe/TitheApp.swift` (the only app file), `TitheTests/ScheduleAdoptionTests.swift`,
`TitheTests/ShieldWayOutTests.swift`.

Every claim below is labelled **verified-in-code** (a file:line I read), **verified-by-run** (a log
this task produced) or **not-yet-checked**.

> **Two standing limits on this whole report.** Nothing here runs against real Family Controls — the
> simulator grants no authorization, so `startMonitoring` and shield application are refused there,
> and adoption's real end-to-end effect is provable only on hardware (*not-yet-checked*). And a TRUE
> background launch — a process iOS starts with no scene, which is the entire reason for ruling B-8
> — cannot be produced on demand in this environment: `BGTaskScheduler` cannot be made to fire a
> real background launch from a script. The background path is therefore pinned by SOURCE ORDER and
> by where the wiring lives, not by observing a background launch (*not-yet-checked*, and stated as
> such rather than implied).

---

## 1 · The three blocks, statement order before and after

### `.onAppear` (cold launch) — `TitheApp.swift` (was `:961-1028`, now `:1040-1111`)

| # | BEFORE | AFTER |
|---|---|---|
| 1 | `let live = sessionService` | *(moved to `init()`)* |
| 2 | `scheduleService.liveSessionHoldsShields = { … }` | *(moved to `init()`)* |
| 3 | `sessionService.reconcile()` | `sessionService.reconcile()` |
| 4 | fetch `launchSchedules` (do/catch, degrades to `[]`) | unchanged |
| 5 | `scheduleService.reRegisterAll(schedules: launchSchedules)` | unchanged |
| — | — | **NEW: `do { scheduleService.ingest(schedules: launchSchedules, lastEarlyExit: try EarlyExitLookup.mostRecent(in: container.mainContext)) } catch { TitheLog.schedule.error(…) }`** |
| 6 | `Task { await calendarService.rescanIfEnabled(); foreignShield.sweep(…) }` | unchanged |
| 7 | `SessionLiveActivityController.refreshLedgerSnapshot()` | unchanged |
| 8 | `if storeOutcome != .ephemeral { migrateIfNeeded; migrateFocusSessionsIfNeeded; hasPendingRecoveredNotice → showStoreRecoveredNotice }` | unchanged |

Nothing was reordered or removed. Two statements MOVED (the only moves the rulings order), one
statement group was ADDED. **verified-in-code** (the diff in `25a8f1f`).

### Scene active — `TitheApp.swift` (was `:1104-1157`, now `:1194-1256`)

| # | BEFORE | AFTER |
|---|---|---|
| 1 | `sessionService.reconcile()` | unchanged |
| 2 | `sessionService.checkEarlyExitFlag()` | unchanged |
| 3 | `focusAuthService.checkAuthorization()` | unchanged |
| 4 | `consequenceService.recoverFromStaleAwaitingDonation()` | unchanged |
| 5 | `Task { await consequenceService.checkPendingTransfers() }` | unchanged |
| 6 | `Task { await settlementService.runWitnessMaintenance() }` | unchanged |
| 7 | `Task { await ImageryService.shared.refresh() }` | unchanged |
| 8 | fetch `schedules` (do/catch, degrades to `[]`) | unchanged |
| 9 | `scheduleService.reRegisterAll(schedules: schedules)` | unchanged |
| — | — | **NEW: `do { scheduleService.ingest(schedules: schedules, lastEarlyExit: try EarlyExitLookup.mostRecent(in: container.mainContext)) } catch { TitheLog.schedule.error(…) }`** |
| 10 | `NotificationService.shared.refreshScheduledNotifications()` | unchanged |
| 11 | `Task { await calendarService.rescanIfEnabled(); foreignShield.sweep(…) }` | unchanged |
| 12 | `Task { await bankService.checkWebhookRelinkStatus() }` | unchanged |
| 13 | `if sessionService.phase == .idle, auditService.shouldPromptBehaviourAudit() { … }` | unchanged |

Statement 13 reads `.phase`, but it sits AFTER `ingest`, outside the window the no-second-gate pin
inspects; it is the pre-existing audit prompt, untouched. **verified-in-code**.

### `BGAppRefreshTask` handler — `TitheApp.swift` (was `:289-315`, now `:344-393`, registered in `init()`)

| # | BEFORE | AFTER |
|---|---|---|
| 1 | `completionLock` / `completeOnce` | unchanged |
| 2 | `task.expirationHandler = { completeOnce(false) }` | unchanged |
| 3 | `Task { @MainActor in` | unchanged |
| — | — | **NEW: `sessionSvc.reconcile()`** (ruling B-7) |
| — | — | **NEW: `do { let refreshSchedules = try loadedContainer.mainContext.fetch(FetchDescriptor<SchemaV4.FocusSchedule>()); scheduleSvc.ingest(schedules: refreshSchedules, lastEarlyExit: try EarlyExitLookup.mostRecent(in: loadedContainer.mainContext)) } catch { TitheLog.schedule.error(…) }`** |
| 4 | `calSvc.scheduleNextRescan()` | unchanged, in place |
| 5 | `await calSvc.rescanIfEnabled()` | unchanged, in place |
| 6 | `completeOnce(true)` | unchanged, last |

**A found defect this ordering closes (F-27, for Task 5's register).** *verified-in-code.* Before
this commit the background handler never reconciled: `sessionService.reconcile()` had exactly two
call sites, `.onAppear` and the scene-active block (controller recon, confirmed by my own grep — the
string `reconcile()` appeared nowhere else in `TitheApp.swift`). A process iOS launches in the
BACKGROUND therefore has `phase == .idle` with no reconcile, while a session may be persisted as
running, and `canStartSession` gates on the phase and the obligation only
(`SessionService.swift:249-268`). So the pre-existing calendar rescan on that path could call
`startSession` over a live persisted session. Task 3 would have added scheduled blocks to the same
hole; the single `sessionSvc.reconcile()` closes it for both, and it is pinned and mutated
(`b3-bg-no-reconcile`).

**One cost of that ordering, stated plainly.** `calSvc.scheduleNextRescan()` used to be the first
statement, deliberately ("the 15-minute cadence must survive even if this pass is cut short by
expiration"). It is now third. Both statements now ahead of it are synchronous main-actor work — a
phase reconcile and two SwiftData fetches — with no `await` between them, so the re-chain still
happens in the same run-loop turn on any non-pathological pass. I shortened the comment's first word
("Re-chain the next rescan first" → "Re-chain the next rescan") rather than leave it saying something
the code no longer does. The risk is real but small and the ruling is explicit; flagged here rather
than silently absorbed.

---

## 2 · Where each closure is assigned, and why it is safe in a background launch

Both are assigned in `init()` (ruling B-8), at `TitheApp.swift:211-261`, immediately after `calSvc`
and before `foreignShield`. `scheduleService` became an `init()`-created local wrapped with
`StateObject(wrappedValue:)` exactly like `sessionSvc`, `calSvc` and `bankSvc`
(`TitheApp.swift:229` `let scheduleSvc = ScheduleService()`, `:259` `_scheduleService =
StateObject(wrappedValue: scheduleSvc)`); the property declaration at `:22` is now
`@StateObject private var scheduleService: ScheduleService`. `_scheduleService.wrappedValue` is never
read inside `init` — the local is what the closures and the BG handler capture. **verified-in-code.**

**Why `init()` and not `.onAppear`.** `.onAppear` fires when a scene appears. A process iOS launches
to run the `BGAppRefreshTask` registered at `:344` may never appear one, so an assignment in
`.onAppear` leaves the background path holding both DEFAULTS. Those defaults are the refusing ones by
design — `liveSessionHoldsShields = { true }` (keep the shield) and `startScheduledSession = { _, _
in false }` (start nothing) (`ScheduleService.swift:58`, `:70`) — so the failure mode would have been
silent, not loud: background refreshes that quietly adopt nothing, forever. `init()` runs on every
launch of either kind. **verified-in-code**; that a background launch skips `.onAppear` is
*not-yet-checked by observation* here, for the reason given at the top.

**Capture and lifetime.** Both closures capture `sessionSvc` WEAKLY and answer conservatively when it
is gone: `liveSessionHoldsShields` returns `true` (a session holds the shields — do not lift),
`startScheduledSession` returns `false` (start nothing). Unknown is never the permissive answer on
either side. **verified-in-code** (`:236-242`, `:253-259`).

**`liveSessionHoldsShields` is byte-for-byte the body that was in `.onAppear`** — only its receiver
(`live` → the weakly captured `sessionSvc`) and its location changed. **verified-in-code.**

**The chokepoint (ruling B-10 (1)).** The `startScheduledSession` body is one expression:

```swift
sessionSvc?.startSession(durationMinutes: minutes,
                         activitySelection: selection,
                         source: .scheduled) ?? false
```

No `startSessionWithoutShields` (which is `#if DEBUG`-only and takes `selectedAppNames: [String]`,
`SessionService.swift:431-436` — it would run a real consequence with no app blocked). No method, no
amount: `startSession` writes the member's standing method itself
(`SessionService.swift:379-381`) and early exit reads the standing amount (`:610`), which IS the
founder's standing-terms ruling, by construction. No gate of `TitheApp`'s own (ruling B-10 (3)):
`canStartSession` (`SessionService.swift:249-268`) is the one gate, and it already refuses on every
in-progress lifecycle phase and on an outstanding obligation. **verified-in-code.**

---

## 3 · The main-actor argument for every new call

| New call | Isolation argument |
|---|---|
| `scheduleSvc.startScheduledSession` body | `SessionService` is `@MainActor`. The closure's stored type is a plain `(Int, FamilyActivitySelection) -> Bool`, which cannot carry isolation, so the body uses `MainActor.assumeIsolated` — exactly as the `liveSessionHoldsShields` wiring beside it already did. The assumption is sound because the closure has exactly ONE caller: `ScheduleService.ingest`, which is itself `@MainActor` (`ScheduleService.swift:257`), so an off-main call is a compile error at the call site, not a trap here. **verified-in-code**; the absence of a launch-time trap is **verified-by-run** (§7). |
| `scheduleSvc.liveSessionHoldsShields` body | unchanged from the shipped version; every `unregister` call site is main-thread (enumerated in that function's own comment, `ScheduleService.swift:196-202`). |
| `sessionSvc.reconcile()` in the BG handler | inside the handler's existing `Task { @MainActor in … }`. **verified-in-code.** |
| `scheduleSvc.ingest(…)` in the BG handler | same `Task { @MainActor in … }`; `ingest` is `@MainActor`, so this compiles only because the context is. |
| `EarlyExitLookup.mostRecent(in:)` (all three sites) | declared `@MainActor`, and every caller is: the two SwiftUI modifier closures (`.onAppear`, `.onChange(of: scenePhase)`) are main-actor-isolated, the BG one is the `@MainActor` Task. All SwiftData access is through `container.mainContext` / `loadedContainer.mainContext`. **verified-in-code.** |
| `container.mainContext.fetch` in the BG handler | same. The container is reached as `loadedContainer`, the `init()` local the `container` property is assigned from — the same technique the `WatchSessionBridge.onStartRequest` closure already uses for `loadOutcome` (`TitheApp.swift:253`), because `self` does not exist inside `init`. **verified-in-code.** |

No new Swift-concurrency warning and no new StateObject warning was produced (§7).

---

## 4 · Early-exit row evidence on BOTH paths (ruling B-9's precondition)

The question: does an early exit actually write a `FocusSession` with `outcome == .earlyExit` on the
money path AND on the Fitness path? If either did not, B-6 would be blind there and this task would
have had to stop. Both do. **verified-in-code** (read-only; `SessionService.swift` was not edited).

The row is built once, for both branches, at **`SessionService.swift:506-515`**
(`outcome: .earlyExit`, `SessionOutcome` raw values at `FocusSession.swift:78-82`). It is then
committed on each path:

| Path | Where the row is recorded | Where it reaches SwiftData |
|---|---|---|
| **Money** — `confirmTitheAndExit` | `SessionService.swift:591-594` `store.record(session)` (the `deferredEarlyExitSession` built at `:506-515`) | `phase = .earlyExit` at `:635`; `.earlyExit` is terminal (`SessionPhase.swift:192`), and `TitheApp`'s dual-write mirrors `store.sessions.last` into `SchemaV4.FocusSession` on any terminal phase (`TitheApp.swift:1273-1305` post-change) |
| **Fitness — charity** — `chooseFitnessCharity` | `SessionService.swift:902-905` `store.record(deferred)` | `phase = .earlyExit` at `:926` — terminal, mirrored |
| **Fitness — carry forward** — `chooseFitnessDebt` | `SessionService.swift:1204-1207` `store.record(deferred)` | ends `.earlyExit` (`:1227`, `:1254`, and the normal debt terminal) — mirrored |
| **Fitness — earn-back** — `chooseFitnessEarnBack` | `SessionService.swift:1311-1314` `store.record(deferred)` | holds in `.fitnessConsequenceActive` (NOT terminal, `SessionPhase.swift:195`), then mirrors at `.fitnessConsequenceCompleted` / `.fitnessConsequenceExpired` (both terminal, `:192`) |

`confirmEarlyExit`'s wellbeing branch defers rather than records (`:517-522`), which is why the
Fitness evidence is the three `chooseFitness*` commits above rather than `confirmEarlyExit` itself.
All four commit the SAME `outcome: .earlyExit` row.

**One narrow gap, reported not fixed (*verified-in-code*, conservative in the safe direction).**
On the earn-back path the SwiftData row lands only when the earn-back window terminates, because the
dual-write fires on `isTerminal`. So DURING an earn-back lock, `EarlyExitLookup` returns the previous
exit, not this one. It cannot cause a wrong adoption: `canStartSession` refuses outright while
`phase == .fitnessConsequenceActive` (`SessionService.swift:254-258`), so no block can be adopted in
that window at all. It is worth the register entry beside Task 2's minor (m1) because both concern
the same attribution seam. I did not change `SessionService` (Global Constraints).

**`EarlyExitLookup` itself** (`TitheApp.swift:1362-1395`): binds `let early =
SessionOutcome.earlyExit.rawValue` before the `#Predicate` (a `#Predicate` cannot evaluate an enum's
`rawValue` expression inside its body), sorts `endedAt` descending, `fetchLimit = 1`, and THROWS
rather than folding a read failure into `nil`. Every call site distinguishes the two: no row ⇒ `nil`
and `ingest` proceeds; a throw ⇒ `TitheLog.schedule.error` and `ingest` is not called at all, because
a consequenced session must never be started on an unknown.

---

## 5 · Tests — what each one pins

New class `ScheduleWiringTests` in `TitheTests/ScheduleAdoptionTests.swift` (11 tests). Helpers for
comment stripping and block slicing are LOCAL copies of the ones `ScheduleIngestTests` and
`ShieldWayOutTests` already carry — neither existing file's `private` was widened.

| Test | What it pins |
|---|---|
| `testColdLaunchAdoptsAfterReconcileAndReRegistrationAndBeforeTheSweep` | `.onAppear`: `reconcile()` < `reRegisterAll(` < `ingest(` < `sweep(` |
| `testEveryForegroundAdoptsAfterReconcileAndReRegistrationAndBeforeTheSweep` | scene active: the same four, same order, sliced as its own block |
| `testTheBackgroundRefreshReconcilesBeforeItAdoptsOrRescansAnything` | BG handler: `reconcile()` < `ingest(` < `scheduleNextRescan()` < `rescanIfEnabled()` (ruling B-7) |
| `testTheAppWiresTheSessionEngineIntoAdoptionInsideInit` | `.startScheduledSession = {` exists, lives BEFORE `var body: some Scene` (i.e. in `init()`, ruling B-8), and its body contains `startSession(` and `source: .scheduled` |
| `testAdoptionNeverStartsASessionWithoutShields` | that body does NOT contain `startSessionWithoutShields` (ruling B-10 (1)) |
| `testEveryAdoptionCallSitePassesTheMembersLastPaidExit` | EXACTLY three `ingest(` calls in the comment-stripped file, and each one's argument list — sliced by BALANCED parentheses, so one site cannot carry the string for another — contains `lastEarlyExit:` (ruling B-10 (2)) |
| `testTitheAppAddsNoGateOfItsOwnBetweenReRegistrationAndAdoption` | in BOTH blocks, the text between `reRegisterAll(` and `ingest(` contains neither `sessionIsActive` nor `.phase` (ruling B-10 (3)) |
| `testAMemberWithNoHistoryHasNoLastPaidExit` | in-memory `SchemaV4` container, no rows ⇒ `nil` |
| `testACompletedSessionIsNotAPaidExit` | two `completed` rows ⇒ `nil` |
| `testAnInterruptedSessionIsNotAPaidExit` | an `interrupted` row is ignored |
| `testTheLastPaidExitIsTheMostRecentOne` | two early exits ⇒ the later `endedAt`; a later `completed` row does not mask it |

### The two updated pins, before → after

**`ShieldWayOutTests.testTheAppWiresTheLiveSessionQuestionIntoScheduleService`**

```diff
-        let assignment = "scheduleService.liveSessionHoldsShields = {"
+        let assignment = ".liveSessionHoldsShields = {"
+        XCTAssertLessThan(source.distance(from: source.startIndex, to: range.lowerBound),
+                          try Self.offset(of: "var body: some Scene", in: source),
+                          "the assignment lives in init(): a background launch may never appear a scene")
```

The receiver prefix was dropped because the service is now an `init()` local (`scheduleSvc`). The
pin still proves the assignment EXISTS and still proves it mentions
`ShieldOrphanPolicy.phaseHoldsShields(` — both original assertions are untouched — and it GAINED the
location assertion, which the old pin could not make. Strengthened, not weakened.

**`ShieldWayOutTests.testTheAppSweepsAfterReconcileAndReRegistersSchedulesOnAColdLaunch`**

```diff
-        let onAppear = try Self.slice(source, from: "scheduleService.liveSessionHoldsShields = {", to: ".alert(")
+        let onAppear = try Self.slice(source, from: "await subscriptionService.setup()", to: ".alert(")
```

The old `from:` anchor MOVED into `init()`. Leaving it would have silently widened this slice from
`.onAppear` to most of the file — the pin would still pass, on the wrong text. The new anchor is the
last statement of the `.task` modifier directly above `.onAppear`, which occurs exactly once in the
file (grepped). `to:` is unchanged and all four of that test's assertions are unchanged. The block
sliced is the same block. A dated correction is written into both tests' doc comments.

---

## 6 · Mutants — all seven killed, zero build failures

Harness: `scratchpad/lane-tools/mutant-harness.sh` via `scratchpad/lane-tools/scheduledblocks-task3-mutants.sh`
(the sim is cycled once before the first mutation; both directions dry-run in memory before a byte is
written; the revert is the inverse substitution; the tree is checked between mutants). Logs:
`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/task-3-logs/mutants/`.
**verified-by-run** (`mutants/run.log`).

| Mutant | Log | Killing assertion |
|---|---|---|
| `b3-ingest-after-sweep` | `mutants/b3-ingest-after-sweep.log` | `testColdLaunchAdoptsAfterReconcileAndReRegistrationAndBeforeTheSweep` — 1 assertion failure |
| `b3-unwired` | `mutants/b3-unwired.log` | `testTheAppWiresTheSessionEngineIntoAdoptionInsideInit` — 1 |
| `b3-wrong-source` (`.adHoc`) | `mutants/b3-wrong-source.log` | `testTheAppWiresTheSessionEngineIntoAdoptionInsideInit` — 1 |
| `b3-bg-no-reconcile` | `mutants/b3-bg-no-reconcile.log` | `testTheBackgroundRefreshReconcilesBeforeItAdoptsOrRescansAnything` — 1 |
| `b3-drops-early-exit` | `mutants/b3-drops-early-exit.log` | `testEveryAdoptionCallSitePassesTheMembersLastPaidExit` — 1 |
| `b3-shieldless-start` | `mutants/b3-shieldless-start.log` | `testAdoptionNeverStartsASessionWithoutShields` — 1 |
| `b3-early-exit-includes-completed` | `mutants/b3-early-exit-includes-completed.log` | `testACompletedSessionIsNotAPaidExit` — 1 |

Every line reads `KILLED by <named test>`, `restored (byte-identical to the pre-mutation copy)`,
`tree clean (modified set == the run's own change set)`. No BUILD FAILURE, no RUNNER FAILURE, no
SURVIVED, no UNNAMED kill. `diff -q` of `TitheApp.swift` against the pre-run copy after the run:
identical.

**One disclosure about `b3-ingest-after-sweep`, so the log is not read as more than it is.** The pin
compares the FIRST `ingest(` against the FIRST `sweep(` in the `.onAppear` slice, so the property it
guards is a source ORDER. The mutant produces the wrong order by inserting a sweep above the
adoption rather than by relocating the adoption below the existing sweep — the same resulting order,
in one contiguous substitution, without dragging four lines of prose into the anchor. The defect it
represents is the real one: a sweep that runs before a block has become a session asks "who owns this
shield" one statement too early. This is written into the script's header too.

**TDD order.** First red was a COMPILE red (`cannot find 'EarlyExitLookup' in scope`,
`task-3-logs/red-1.log`). I then added `EarlyExitLookup` ALONE, with no wiring, so the six source
pins would give an honest ASSERTION red rather than hiding behind a compile error
(`task-3-logs/red-2.log`): all six failed by assertion — `not in this block: ingest(`, `("0") is not
equal to ("3")`, `TitheApp never assigns startScheduledSession` — while the four `EarlyExitLookup`
behaviour tests passed. Then the wiring. **verified-by-run.**

---

## 7 · Gates

**Focused gates** (`task-3-logs/green-1.log`), **verified-by-run**: `ScheduleWiringTests`,
`ScheduleAdoptionTests`, `ScheduleIngestTests`, `ShieldWayOutTests`, `ScheduleServiceTests`,
`CalendarServiceTests`, `SessionServiceTests` — `Executed 171 tests, with 0 failures`.

**Full iOS suite**, whole scheme built, erased lane simulator
(`21BBED78-8619-4DEC-863D-BC0822AC0764`), DerivedData `tithe-redesign-p3`
(`scratchpad/lane-tools/scheduledblocks-task3-full.sh`), **verified-by-run**:

> `task-3-logs/full-suite.log:8148` — `Executed 2489 tests, with 4 tests skipped and 0 failures (0 unexpected) in 29.457 (30.146) seconds`

**2489 executed / 2485 passed / 0 failed / 4 skipped.** Expected 2478 + 11 new = 2489. ✓
Count of `error: -[` lines in the log: 0.

**Warnings.** The whole-scheme build emits exactly two unique warnings, and BOTH are pre-existing and
untouched by this change (**verified-in-code** by diffing against `git show HEAD~1:Tithe/TitheApp.swift`):

- `TitheApp.swift:174:17: warning: no 'async' operations occur within 'await' expression` — the
  `await fitnessConsequenceSvc?.startGoalPolling(…)` inside `ConsequenceService`'s `onTriggerFitness`
  closure, byte-identical to the pre-change file (its line number moved from 171 to 174 only because
  of the three comment lines added at `:20`).
- `EditorialImageView.swift:57:36` — main-actor/Swift-6 warning, untouched file.

**Zero new warnings from this change**, Swift-concurrency or otherwise.

**Launch check**, **verified-by-run**. Built Debug app installed on the lane simulator and launched:

```
env SIMCTL_CHILD_TITHE_SESSION_PHASE=idle xcrun simctl launch --terminate-running-process \
  21BBED78-8619-4DEC-863D-BC0822AC0764 com.takeyourtithe.tithe --args -titheScreen homeIdle
```

The app launched (pid 33799), stayed alive, and rendered Home: "Decide where your attention goes.",
"Start reclaiming", "42h 18m RECLAIMED THIS MONTH", the five-tab bar. Screenshot:
`launch-homeIdle2.png` (scratchpad). Since `.onAppear` is attached to the root `Group`, Home
rendering is proof that the entire `.onAppear` body ran to completion — including the new
`EarlyExitLookup` fetch and the new `ingest` call. **An `assumeIsolated` trap at launch would have
crashed the process here; none occurred.**

**The `TitheLog.schedule` line: there was none, and that is the correct output.** `log show` for the
launch window with `subsystem BEGINSWITH "com.takeyourtithe"` returned no rows. The simulator was
freshly erased, so the member has no `FocusSchedule` at all: `ingest` finds no block in progress and
returns `nil` WITHOUT logging (it logs only on adoption, on an engine refusal, or on spending a
block — `ScheduleService.swift:270`, `:281`, `:288`). I am not going to dress a silent, correct pass
up as positive evidence. Observing an adoption log line needs a seeded block in the store, which is
Task 4's DEBUG seed. **not-yet-checked** until then.

---

## 8 · Self-review against the brief, the rulings, and THE STAKES

**THE STAKES: "only after the engine knows its own true state."** Every one of the three call sites
has `reconcile()` above it, pinned by a source-order test in each block and mutated in the one place
it did not previously exist (`b3-bg-no-reconcile`). ✓

**"only through the engine's one chokepoint."** The closure body is a single `startSession(…, source:
.scheduled)`. `startSessionWithoutShields` is pinned absent and mutated. `TitheApp` adds no gate of
its own — pinned by `testTitheAppAddsNoGateOfItsOwnBetweenReRegistrationAndAdoption`, which reads the
text BETWEEN `reRegisterAll(` and `ingest(` in both blocks for `sessionIsActive` and `.phase`. ✓

**"never for a member who just paid to leave."** `lastEarlyExit:` is passed at all three sites, pinned
by balanced-parenthesis argument-list parsing (not a whole-file substring, which one site could have
satisfied for all three) and mutated at one site. The lookup filters on `outcome ==
SessionOutcome.earlyExit.rawValue` — pinned behaviourally against completed and interrupted rows, and
mutated. A read failure adopts nothing. ✓

**Rulings.** B-7 ✓ (BG reconciles first, then ingest, then the two calendar statements in order, then
`completeOnce(true)`). B-8 ✓ (both closures in `init()`; `scheduleService` is an `init()` local
wrapped with `StateObject(wrappedValue:)`; `_scheduleService.wrappedValue` never read inside `init`;
weak capture, unknown ⇒ safe; the `liveSessionHoldsShields` pin updated and strengthened). B-9 ✓
(helper is main-actor, throws, `fetchLimit = 1`, sorted descending, rawValue bound before the
`#Predicate`; both early-exit paths confirmed by file:line). B-10 (1)(2)(3)(4) ✓. B-3 ✓ (no
member-facing string, no UI, no `#if REDESIGN_ENABLED` site, `scripts/ship-check.sh` untouched).

**Constraints.** `SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift`,
`CalendarService.swift`, `ScheduleService.swift`, `ScheduleAdoption.swift`, the three extensions, the
`Schema*` files, `TitheMigrationPlan.swift`, `HomeStateResolver.swift` and the nine money-path files
were READ where needed and NOT edited — the diff touches three files and no more. Git: `add` by path,
one commit, no push/reset/stash/clean/`checkout --`. No subagents dispatched. All poll timers armed
during this task were stopped.

**Where I went beyond the brief, and why.** (a) The brief placed the wiring "beside the existing
`liveSessionHoldsShields` assignment in `.onAppear`"; ruling B-8 moved both to `init()` and the
ruling won, as instructed. (b) The brief's Step 2 had `ingest(schedules:)` with no `lastEarlyExit:`;
ruling B-10 (2) added it at every site. (c) Two mutants beyond the brief's three were named by the
task message (seven total) and all seven ran. (d) I shortened one word of a pre-existing comment in
the BG handler ("Re-chain the next rescan first" → "…next rescan") because the reordering made the
word false; that is a correction, not a silent edit, and it is disclosed in §1.

**What I am NOT claiming.** That adoption works end to end. Nothing here ran against real Family
Controls, no real background launch was produced, and no block was ever actually adopted in this
task — the first observation of an adopted block is Task 4's seed plus hardware. Everything in §1–§3
is order and structure, proven by pins and mutants; §4 is reading; §6–§7 are runs.

---

# Fix round 1 — 2026-09-18 (rulings B-12, B-13, review Minor 2)

**Commit `10dd7dc`**, on top of `ff63cb2` (Task 4's DEBUG seed; it did not touch `TitheApp.swift`,
so there was nothing to reconcile). Files changed: `Tithe/TitheApp.swift`,
`TitheTests/ScheduleAdoptionTests.swift`. Labels as before: **verified-in-code**,
**verified-by-run**, **not-yet-checked**.

## Important 1 — the paid-to-leave check now reads the canonical record too (ruling B-12)

**The defect, restated in one line:** `EarlyExitLookup` read `SchemaV4.FocusSession`, which is the
SwiftData MIRROR, and the mirror can be permanently missing the one row that matters.

**Why it is reachable** (*verified-in-code*): the mirror is written by `TitheApp`'s dual-write, only
when `newPhase.isTerminal`, and only from `store.sessions.last` (`TitheApp.swift:1285-1312`, whose
own comment calls the App Group "canonical"). On the Fitness earn-back path the early-exit row goes
into the canonical store at choose-time (`SessionService.swift:1311-1314`) while the phase HOLDS at
`.fitnessConsequenceActive`, which `SessionPhase.swift:195` lists as NOT terminal. iOS terminating
the app inside that window is routine; the next launch reconciles, auto-completes, and mirrors a new
`.completed` row, and the early exit is never mirrored at all.

**The fix** (`TitheApp.swift:1387-1445`): `EarlyExitLookup.mostRecent` now returns the LATER of
(a) the mirror's most recent `earlyExit` `endedAt` and (b) the canonical App Group store's. Taking
the later of the two rather than preferring either is the conservative merge — each source can be
missing a record the other holds, and a later paid exit must never be masked by an earlier one.
**The mirror fetch stays FIRST and stays `try`** so ruling B-9 is untouched: an unreadable mirror is
still an error, and a readable canonical store does not turn it into an answer.

**Injectable, per the fix brief:** `canonicalSessions: () -> [FocusSession] = { SessionStore().sessions }`.
The default builds the real store; every test passes its own closure, so no test touches the shared
App Group (ruling B-2). `SessionStore` was READ only (`Tithe/Services/SessionStore.swift:8-32`) and
not edited; nor was `SessionService`.

**The money path also lands in the canonical store, as required** (*verified-in-code*):
`confirmTitheAndExit` calls `store.record(session)` at **`SessionService.swift:591-594`**, where
`store` is `private let store: SessionStoreProtocol` (`:151`), injected as a real `SessionStore()`
from `TitheApp.swift:182`. The row it records is the `outcome: .earlyExit` one built at
`SessionService.swift:506-515`. The three Fitness commits are `:902-905` (charity), `:1204-1207`
(carry forward) and `:1311-1314` (earn-back) — all the same row, all into the same canonical store.
So the canonical source sees every paid exit on every path; the mirror is the one that can miss.

**Cost, stated:** `SessionStore()` loads and JSON-decodes the session history on init, and the
default closure builds one per call. That is at most once per launch, per foreground and per
background refresh — the same cost the dual-write at `:1286` already pays on every terminal phase.
Not measured (*not-yet-checked*); it is a small decode on the main actor and it sits beside two
SwiftData fetches that were already there.

**One test had to change shape, and here is the measurement that forced it.** I first wrote the
behavioural throw test the brief asked for — a `ModelContext` whose container's schema omits
`FocusSession` — and it FAILED: SwiftData returns an EMPTY result for an unknown entity rather than
throwing (`task-3-logs/fix1-red.log`: `XCTAssertThrowsError failed: did not throw an error`,
**verified-by-run**). Nothing else reachable from this target makes an in-memory fetch fail on
demand. So `testAnUnreadableMirrorIsNotSwallowedByTheCanonicalMerge` pins the STRUCTURE that carries
the error instead: the signature still says `throws`, the mirror is read with a propagating
`try context.fetch(` above the canonical read, and the body between them contains no `try?`. That is
exactly the property a `try?` would destroy, and it is killed by a new named mutant
(`b3f-swallows-mirror-error`) rather than left as a claim. I am flagging the substitution rather
than quietly shipping a weaker test than the brief named.

## Important 2 — the rescan chain is first again (ruling B-13)

**Order now** (`TitheApp.swift:356-400`): `calSvc.scheduleNextRescan()` → `sessionSvc.reconcile()` →
the two fetches + `scheduleSvc.ingest(…)` (in a `do`/`catch`) → `await calSvc.rescanIfEnabled()` →
`completeOnce(true)`.

**Why that is the right order, in the code's own comment** (*verified-in-code*, and the original
first word "first" is restored): `scheduleNextRescan` only builds a `BGAppRefreshTaskRequest` and
submits it. It starts nothing, reads no session state, and nothing below it can change what it
submits — so putting the pass's riskier work above it buys nothing and risks the whole 15-minute
chain when iOS cuts the pass short. B-7 only ever required `reconcile()` above `ingest` and above
`rescanIfEnabled`, and it still is. My round-1 report flagged the demotion of the re-chain as an
accepted cost; B-13 removed the cost entirely, which is the better answer.

**The pin flipped with the code**, renamed to say what it now asserts:
`testTheBackgroundRefreshChainsItsNextWakeThenReconcilesBeforeAdoptingOrRescanning` —
`scheduleNextRescan()` < `reconcile()` < `ingest(` < `rescanIfEnabled()`. The before/after of the
assertions is written into the test's own doc comment, dated. `b3-bg-no-reconcile` still kills
against it (2 assertion failures now instead of 1), and the new `b3f-chain-after-reconcile` kills
against the first assertion.

## Minor — the no-second-gate pin, widened (review Minor 2)

`testTitheAppAddsNoGateOfItsOwnBetweenReRegistrationAndAdoption` →
`testTitheAppAddsNoGateOfItsOwnAnywhereAboveAdoption`. It no longer reads only the text between
`reRegisterAll(` and `ingest(`; it reads from the START of each block through the CLOSING
PARENTHESIS of the `ingest(` call — the whole path a launch or a foreground walks before a session
can begin, `ingest`'s own argument list included. **Nothing had to be scoped around to make it
pass:** neither block reads `.phase` or `sessionIsActive` above adoption today (**verified-by-run**,
`fix1-red.log` — the widened pin passed before either fix landed). The scene-active block's one
legitimate `.phase` read, the behaviour-audit prompt, sits BELOW `ingest` and is outside the window
by position, not by exemption.

## Tests added or changed

| Test | Status | What it pins |
|---|---|---|
| `testAPaidExitTheMirrorNeverReceivedIsStillFound` | NEW | mirror empty + canonical holds an early exit ⇒ that date is returned (`b3f-mirror-only`) |
| `testTheLaterOfTheMirrorAndTheCanonicalRecordWins` | NEW | both readable ⇒ the later date, from whichever side |
| `testACanonicalRecordWithNoPaidExitFallsBackToTheMirror` | NEW | a later `completed`/`interrupted` in the canonical store is not a paid exit and does not mask the mirror |
| `testAnUnreadableMirrorIsNotSwallowedByTheCanonicalMerge` | NEW | `throws` signature, propagating `try` on the mirror above the canonical read, no `try?` (`b3f-swallows-mirror-error`) |
| `testTheBackgroundRefreshChainsItsNextWakeThenReconcilesBeforeAdoptingOrRescanning` | FLIPPED + renamed | was `ingest(` < `scheduleNextRescan()`; now `scheduleNextRescan()` < `reconcile()` < `ingest(` < `rescanIfEnabled()` |
| `testTitheAppAddsNoGateOfItsOwnAnywhereAboveAdoption` | WIDENED + renamed | was the text between two anchors; now block start → `ingest(`'s closing paren |
| `testAMemberWithNoHistoryHasNoLastPaidExit`, `testACompletedSessionIsNotAPaidExit`, `testAnInterruptedSessionIsNotAPaidExit`, `testTheLastPaidExitIsTheMostRecentOne` | updated | each now injects an EMPTY canonical source, so a mirror-only assertion is not silently answered by the shared App Group (ruling B-2) |

**First red, by assertion** (`task-3-logs/fix1-red.log`, **verified-by-run**): with Important 1
implemented and Important 2 not yet, the B-13 pin failed `XCTAssertLessThan failed: ("942") is not
less than ("214")` and the throw test failed as described above, while all four canonical-record
tests passed. The B-13 red is therefore a real assertion red, not only a mutant's.

## Mutants — ten, all killed by their named test

`SUFFIX=-fix1 scratchpad/lane-tools/scheduledblocks-task3-mutants.sh`; logs in
`task-3-logs/mutants-fix1/`. **verified-by-run** (`mutants-fix1/run.log`,
`mutants-fix1/rerun-a.log`).

| Mutant | Log | Killing assertion |
|---|---|---|
| `b3-ingest-after-sweep` | `mutants-fix1/b3-ingest-after-sweep.log` | `testColdLaunchAdoptsAfterReconcileAndReRegistrationAndBeforeTheSweep` — 1 |
| `b3-unwired` | `mutants-fix1/b3-unwired.log` | `testTheAppWiresTheSessionEngineIntoAdoptionInsideInit` — 1 |
| `b3-wrong-source` | `mutants-fix1/b3-wrong-source.log` | `testTheAppWiresTheSessionEngineIntoAdoptionInsideInit` — 1 |
| `b3-bg-no-reconcile` | `mutants-fix1/b3-bg-no-reconcile.log` | `testTheBackgroundRefreshChainsItsNextWakeThenReconcilesBeforeAdoptingOrRescanning` — 2 |
| `b3-drops-early-exit` | `mutants-fix1/b3-drops-early-exit.log` | `testEveryAdoptionCallSitePassesTheMembersLastPaidExit` — 1 |
| `b3-shieldless-start` | `mutants-fix1/b3-shieldless-start.log` | `testAdoptionNeverStartsASessionWithoutShields` — 1 |
| `b3-early-exit-includes-completed` | `mutants-fix1/b3-early-exit-includes-completed.log` | `testACompletedSessionIsNotAPaidExit` — 1 |
| `b3f-mirror-only` | `mutants-fix1/b3f-mirror-only.log` | `testAPaidExitTheMirrorNeverReceivedIsStillFound` — 1 |
| `b3f-swallows-mirror-error` | `mutants-fix1/b3f-swallows-mirror-error.log` | `testAnUnreadableMirrorIsNotSwallowedByTheCanonicalMerge` — 2 |
| `b3f-chain-after-reconcile` | `mutants-fix1/b3f-chain-after-reconcile.log` | `testTheBackgroundRefreshChainsItsNextWakeThenReconcilesBeforeAdoptingOrRescanning` — 1 |

Ten dry-runs clean in both directions before a byte was written; every revert byte-identical; the
tree's modified set equal to the run's own change set between every mutant; `diff -q` of
`TitheApp.swift` against the pre-run copy after the run: identical.

**One tooling result, disclosed:** the first pass of `b3-ingest-after-sweep` returned
`*** RUNNER FAILURE — tooling result, not a kill; re-run this letter ***` (the harness's own
classifier; the simulator runner never connected). It was re-run alone, per the harness's
instruction, and KILLED by its named test — `mutants-fix1/rerun-a.log`. Nothing was banked from the
failed pass. A quiet console was not treated as a hang and no run was abandoned.

**`b3f-chain-after-reconcile`, same disclosure as `b3-ingest-after-sweep` carries:** the pin compares
source ORDER, so the mutant produces the wrong order by inserting a reconcile above the re-chain
rather than relocating the re-chain below it — one contiguous substitution, the same resulting
order, and the same defect it represents (work above the chain that a cut-short pass can lose).

## Gates

**Focused** (`task-3-logs/fix1-green.log`, **verified-by-run**): `ScheduleWiringTests`,
`ScheduleAdoptionTests`, `ScheduleIngestTests`, `ShieldWayOutTests`, `ScheduleServiceTests`,
`CalendarServiceTests`, `SessionServiceTests`, `ScheduleSeedTests` — `Executed 181 tests, with 0
failures`.

**Full iOS suite**, whole scheme, erased lane simulator (**verified-by-run**):

> `task-3-logs/fix1-full-suite.log:8325` — `Executed 2499 tests, with 4 tests skipped and 0 failures (0 unexpected) in 28.753 (29.309) seconds`

**2499 executed / 2495 passed / 0 failed / 4 skipped.** Expected 2495 + 4 new = 2499. ✓ Count of
`error: -[` lines: 0.

**Warnings**: the same two, both pre-existing and in files this round did not change —
`TitheApp.swift:174:17` (the `await fitnessConsequenceSvc?.startGoalPolling` inside
`onTriggerFitness`, untouched) and `EditorialImageView.swift:57:36`. **Zero new warnings.**

**Launch check** (**verified-by-run**): app installed and launched with
`SIMCTL_CHILD_TITHE_SESSION_PHASE=idle … --args -titheScreen homeIdle`. Home rendered — "Decide
where your attention goes.", "Start reclaiming", "42h 18m RECLAIMED THIS MONTH", the five-tab bar —
process alive (pid 44302), no crash, no `assumeIsolated` trap. Screenshot
`scratchpad/fix1-launch2.png`. Since `.onAppear` is attached to the root `Group`, Home rendering is
proof the whole body ran, now including the canonical `SessionStore()` read. *Noted rather than
hidden:* the FIRST launch after the fresh install showed onboarding instead of the routed screen
(`fix1-launch.png`) — a first-install timing artifact of the debug router, not a crash; that process
was alive too, and the immediately following launch routed correctly.

**No `TitheLog.schedule` line again, and for the same correct reason**: the simulator was erased, so
there is no `FocusSchedule`, so `ingest` finds no block and returns `nil` without logging
(`ScheduleService.swift:270`, `:281`, `:288`). Still **not-yet-checked** until a seeded block is
observed being adopted — which is what Task 4's seed exists for.

## Constraints re-checked for this round

`SessionService.swift`, `SessionPhase.swift`, `ShieldEnforcementService.swift`,
`CalendarService.swift`, `ScheduleService.swift`, `ScheduleAdoption.swift`, `SessionStore.swift`,
the three extensions, `Schema*.swift`, `TitheMigrationPlan.swift`, `HomeStateResolver.swift` and the
nine money-path files: READ where needed, NOT edited — the round's diff is two files. No
member-facing string, no UI, no `#if REDESIGN_ENABLED` site, `scripts/ship-check.sh` untouched. The
three `ingest(` call sites each still pass `lastEarlyExit:` (pinned, mutated). The chokepoint closure
body is byte-unchanged. `git add` by path, one commit, no push/reset/stash/clean/`checkout --`. No
subagents. Every poll timer armed in this round was stopped.
