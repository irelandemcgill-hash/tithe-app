# Task 3 — the sweep, and the cold-launch gap

**Status: DONE_WITH_CONCERNS. Commit `5d5f18d`. Base `fe7d6f8`. Branch `redesign-2026-09`.**

Full iOS suite: **2446 executed / 4 skipped / 0 failed** (2433 + 13), on an erased lane
simulator — `task-3-logs/full2.log:7935`. Six named mutants killed by their named tests.

Every claim below is labelled. **Nothing in this task can be verified against real Family
Controls on a simulator**: `ManagedSettingsStore` accepts writes there and enforces nothing, so
`ManagedShieldStore.shieldsUp` and `clearAll()` are *verified-in-code only* and every behavioural
test above them runs against `MockShieldStore`. That limit is `ForeignShieldService.swift:19-21`'s
own doc, inherited from Task 2, and it is the single biggest thing standing between this code and
proof.

---

## 1 · What changed

| File | Symbol | Lines |
|---|---|---|
| `Tithe/AppGroup.swift` | `AppGroup.Keys.shieldLastForeignClear` (new constant, ruling R-SH9) | `:236-245` |
| `Tithe/Models/ShieldOrphanPolicy.swift` | `mayLift(sessionIsActiveFlag:phaseHoldsShields:)` (new, ruling R-SH8); `verdict` first branch rewritten to call it | `:56-71`, `:75` |
| `Tithe/Services/ForeignShieldService.swift` | `final class ForeignShieldService` (`@MainActor`) — `Standing`, `owner`, `ownerInterval()`, `ownerScheduleInInterval(now:)`, `standing(phase:now:)`, `lift(reason:)`, `sweep(phase:calendarEventInProgress:now:)` | `:44-159` |
| `Tithe/Services/ScheduleService.swift` | `unregister`'s first two conjuncts collapsed into one `mayLift` call; breadcrumb literal → constant; two doc corrections | `:70-73`, `:147-148`, `:168-183` |
| `Tithe/TitheApp.swift` | `private let foreignShield: ForeignShieldService`; built in `init()`; cold-launch re-registration + sweep in `.onAppear`; sweep in the scene-active block; one stale comment corrected | `:33-36`, `:204`, `:961-1003`, `:1134-1144` |
| `TitheTests/ShieldWayOutTests.swift` | 13 new tests, injected suite in `setUp`/`tearDown`, `slice`/`offset`/`fault` source helpers | `:36-40`, `:44-48`, `:56`, `:392-620`, `:640-657` |

`ShieldStore`, `ManagedShieldStore` and `MockShieldStore` were **not** redefined (pre-flight scan,
Task 2 / Task 3 row). No `project.pbxproj` edit: all three files were already registered in the
app target by Tasks 1 and 2 — *verified-in-code*, `project.pbxproj:2520-2523`.

### R-SH8 — one rule, not two spellings

```swift
static func mayLift(sessionIsActiveFlag: Bool, phaseHoldsShields: Bool) -> Bool {
    !sessionIsActiveFlag && !phaseHoldsShields
}
```

`verdict` is now `guard shieldsUp else { return .keep }` then `if !mayLift(...) { return .keep }`
— identical behaviour to the old `if phaseHoldsShields || sessionIsActiveFlag { return .keep }`
(De Morgan), and proven identical by every Task 1 and Task 2 test staying green with no edit
(`testTheOrphanVerdictIsBiasedToKeep` and the three `unregister` tests, unchanged in the diff apart
from the `AppGroup.Keys.shieldLastForeignClear` constant swap R-SH9 mandates). *Verified-by-run.*

`ScheduleService.unregister`'s guard is now two conjuncts where it was three, the first being that
one call. **`unregister` is NOT routed through `verdict`** (R-SH8's explicit instruction: it cannot
know `shieldsUp` / interval / calendar and forcing values is how a policy acquires a lie).

**One behavioural difference I introduced deliberately, and the reason it is safe.** The old
`&&`-chain short-circuited: when `tithe.session.isActive` was true, `liveSessionHoldsShields()` was
never called. A function call evaluates both arguments, so that closure — whose body is
`MainActor.assumeIsolated { … }` and therefore *traps* off the main actor — now runs on **every**
`unregister`, not only when the flag is false. This widens a pre-existing trap (parked concern
(p3) / (C4)); it does not create one. Task 2's re-review enumerated every `unregister` and
`reRegisterAll` call site and found no off-main caller, and the two I added in `.onAppear` are on
the main actor by the argument in §3. The direction of the risk is a crash, never a wrong clear.
*Verified-in-code* (call-site enumeration below); the widening itself is *not-yet-checked* against
a hypothetical future background caller, and is documented at `ScheduleService.swift:168-174`.

### R-SH4 — missing interval keys mean UNKNOWN ⇒ keep

The brief's `ownerInterval()?.contains(now) ?? false` is wrong for the verdict input and was not
used. The shipped input is a separate function:

```swift
private func ownerScheduleInInterval(now: Date) -> Bool {
    guard let owner, owner.hasPrefix(AppGroup.Keys.schedulePrefix) else { return false }
    guard let interval = ownerInterval() else { return true }   // unknown ⇒ in interval ⇒ keep
    return interval.contains(now, calendar: calendar)
}
```

`ownerInterval()` returns nil if the owner is not a schedule **or** if any one of `.weekday`,
`.startMinutes`, `.endMinutes` is absent, so a partial write is as unknown as no write. `standing`
still uses `ownerInterval()` directly, so its `endsAt` is nil in that case and the line is shown
without a time — exactly as the brief says. Both pinned (§4 tests 9, 10).

---

## 2 · `TitheApp` — before and after, statement by statement

### `.onAppear` (`:961-1003`)

| # | Before | After |
|---|---|---|
| 1 | `let live = sessionService` | unchanged |
| 2 | `scheduleService.liveSessionHoldsShields = { … }` | unchanged (its doc comment corrected — it named only the scene-active `reRegisterAll` call site, and there are now two) |
| 3 | `sessionService.reconcile()` | unchanged |
| 3a | — | **NEW** `let launchSchedules: […]` + `do/catch` fetch, mirroring the scene-active block's fetch and its log-before-degrading catch |
| 3b | — | **NEW** `scheduleService.reRegisterAll(schedules: launchSchedules)` |
| 3c | — | **NEW** `Task { await calendarService.rescanIfEnabled(); foreignShield.sweep(…) }` |
| 4 | `SessionLiveActivityController.refreshLedgerSnapshot()` | unchanged |
| 5 | `if storeOutcome != .ephemeral { … migrations … }` | unchanged |

Nothing was reordered or removed. The three additions sit between statements 3 and 4.

### `.onChange(of: scenePhase)`, `newPhase == .active` (`:1134-1144`)

The only change is inside the existing calendar `Task`:

| Before | After |
|---|---|
| `Task { await calendarService.rescanIfEnabled() }` | `Task { await calendarService.rescanIfEnabled(); foreignShield.sweep(…) }` |

Every other statement in that block — `reconcile()`, `checkEarlyExitFlag()`,
`checkAuthorization()`, `recoverFromStaleAwaitingDonation()`, the three `Task`s, the schedule
fetch, `reRegisterAll`, `refreshScheduledNotifications()`, the bank webhook `Task`, the audit
check-in — is byte-identical and in its original position. *Verified-in-code*, `git diff` shows
one hunk there.

### How I know each new call is on the main actor

`ForeignShieldService` is `@MainActor` (R-SH9), so `sweep` is a main-actor-isolated method. **Both
call sites invoke it synchronously, with no `await`, and the whole scheme compiles with zero
errors and zero new warnings.** A non-isolated context calling a main-actor method without `await`
is a compile *error*, not a warning, even in the Swift 5 language mode this target uses — so the
build succeeding is a compile-time *proof*, not an argument, that both `Task` closures inherit
main-actor isolation. That is why I did not spell `Task { @MainActor in … }`: the proof is
stronger without it, because a future edit that breaks the isolation breaks the build.
*Verified-by-run* — `full.log`, 0 errors, and the only two warnings in the whole scheme are
pre-existing (`EditorialImageView.swift:57` and `TitheApp.swift:171`, both present verbatim at
HEAD — checked with `git show HEAD:…`).

The mechanism underneath: `App.body` is `@MainActor`-isolated (SwiftUI marks the `App` protocol
`@MainActor`, which is also why `init()` already constructs `CalendarService`, itself `@MainActor`,
at `TitheApp.swift:199`), and `Task { }` created from a main-actor context inherits it.

`foreignShield` is a plain `let` built in `init()`, not a `@StateObject`: it publishes nothing and
holds no state of its own — every fact it reads lives in the App Group or the shared
`ManagedSettingsStore`.

### The reminder-notification side effect, stated plainly

`reRegisterAll` calls `register` for every enabled schedule, and `register` re-schedules that
schedule's pre-session reminder (`ScheduleService.swift:130-136`). Cold launch therefore now
re-schedules reminders where it previously did not. This is **the existing foreground behaviour
arriving one launch earlier**, not new behaviour: `NotificationService.scheduleScheduleReminder`
replaces by identifier, so the set of pending reminders is the same set the next foreground would
have produced anyway. *Verified-in-code*; no notification test changed.

---

## 3 · `calendarEventInProgress` — the decision, and why

**Both call sites pass `true`.** *Verified-in-code.*

`CalendarService.startCandidate(in:now:)` is `static` and pure, but it takes the event array as a
**parameter**. I read every occurrence of `events` in `CalendarService.swift`: it appears only as a
function parameter or a local — `ingest(upcoming:now:)` receives the array and hands it straight to
`startCandidate` at `:425`. **There is no stored last-scanned event set.** Reaching one would mean
adding a property and a getter to `CalendarService`, which the constraints forbid (READ only), or
re-querying EventKit inside the sweep, which the brief forbids outright.

So the ruling's fallback applies: pass `true` whenever the owner has the calendar prefix. `verdict`
consults `calendarEventInProgress` **only** in the calendar-owner branch
(`ShieldOrphanPolicy.swift:80-82`), so an unconditional `true` at the call site is exactly "a
calendar-owned shield is always kept" and nothing else.

**The limitation, recorded:** a calendar-owned shield left up by a `triggerIfAllowed` that declined
(Gap Audit S7) is **not** swept. It ends at its own padded `intervalDidEnd` — at worst event start
+ 15 minutes for a short event (`CalendarService.swift:328-341`). The plan's Gap Audit assigned S7
to "Task 3 (sweep covers it)"; **it does not, and this is the one line of the brief I could not
deliver.** It is a bias-to-keep miss, not a wrong clear, and Task 5's Home act reaches it anyway
(`standing` is non-nil for a calendar owner). Carried as a concern below.

---

## 4 · The tests, and what each one pins

All thirteen were written **before** the implementation and run red first: `task-3-logs/red.log`
— **0 compile errors**, 8 tests failing by assertion, against stubs (`mayLift` returning `false`,
a `ForeignShieldService` whose `standing` returned nil and `sweep` returned `.keep`). The five
keep-side tests passed against a stub that always keeps, which is exactly what their mutants exist
to catch.

| # | Test | What it pins |
|---|---|---|
| 1 | `testMayLiftIsTheOneRuleForWhetherAShieldMayBeLiftedAtAll` | The full four-row truth table (R-SH8). Three of the four rows must answer NO. |
| 2 | `…AScheduleShieldInsideItsOwnBlockIsStandingTheSweepNeverTouches` | (a) In-block: `standing.endsAt` == the interval's end; `.keep`; zero clears. |
| 3 | `…AScheduleShieldPastItsBlocksEndIsSweptExactlyOnce` | (b) The F-26 orphan: one clear, owner key removed, breadcrumb written, standing then nil. |
| 4 | `testALiveSessionPhaseHidesTheStandingAndIsNeverSwept` | (c) `.active`: standing nil, `.keep`, zero clears — with the block *outside* its interval, so only the PHASE keeps. |
| 5 | `testNoShieldMeansNoStandingAndNothingToSweep` | (d) `shieldsUp == false`: nil, `.keep`, and `clearAll()` is not called on an already-empty store. |
| 6 | `testAShieldNobodyOwnsIsStandingAndIsSwept` | (e) Owner absent (what `applyShields` leaves, and what the founder's phone was in): standing with `endsAt == nil`, cleared. |
| 7 | `testLiftClearsTheStoreRemovesTheOwnerAndLeavesADatedBreadcrumb` | (f) + brief item 7: one clear, owner removed, `blockingConfirmed` asserted as `object(forKey:) as? Bool == false` after seeding **true** (an absent key would pass a `bool(forKey:)` check on a no-op), breadcrumb present and carrying the reason. |
| 8 | `…TheFitnessEarnBackLockIsNeverSweptThoughItsBlockHasEndedAndTheFlagIsFalse` | **The earn-back lock.** Phase `.fitnessConsequenceActive`, flag false, shields up, schedule owner outside its interval ⇒ `.keep`, zero clears, standing nil. Every input except the phase says "orphan". |
| 9 | `testAFlagLeftTrueByThePreviousProcessKeepsUntilReconcileHasRun` | **The relaunch shape.** Phase `.idle`, flag TRUE (persisted from the previous process), owner nil ⇒ `.keep`, zero clears. This is why the flag is a second guard and why the sweep runs after `reconcile()`. |
| 10 | `testAScheduleRegisteredByAnOlderBuildHasNoIntervalAndIsNeverSwept` | **R-SH4.** No interval keys ⇒ `.keep`; standing non-nil with `endsAt == nil`. |
| 11 | `testAPartiallyWrittenIntervalIsAsUnknownAsAMissingOne` | Each of the three keys removed in turn ⇒ `.keep`. |
| 12 | `testEveryPhaseThatHoldsShieldsKeepsThemInASweep` | All twelve phases with every other input saying "orphan": clears **iff** `!phaseHoldsShields(phase)`, and the verdict agrees with the teardown. |
| 13 | `testTheAppSweepsAfterReconcileAndReRegistersSchedulesOnAColdLaunch` | Source order on `TitheApp.swift`, comments stripped: in `.onAppear`, `reconcile()` before `reRegisterAll(` and before `sweep(`; `.onAppear` contains `rescanIfEnabled(`; in the scene-active block, `reconcile()` before `sweep(`. |

Test 13 needed a new helper: `TitheApp` calls `reconcile()` in **two** places, so a whole-file pin
would pass on either. `slice(_:from:to:)` bounds each block (`.onAppear` from the
`liveSessionHoldsShields` assignment to the following `.alert(`; scene-active from
`if newPhase == .active {` to `if newPhase == .background {`) and `offset(of:in:)` compares
positions inside it.

**Injected defaults (R-SH3):** `setUp` creates `UserDefaults(suiteName: "tithe.tests.foreignshield.<uuid>")`
and `tearDown` calls `removePersistentDomain(forName:)`. No Task 3 test touches `AppGroup.defaults`.

---

## 5 · Mutants

Six, one file each, dry-run in both directions in memory before a byte was written, reverted by the
inverse substitution, tree checked clean between. **Zero build failures, zero runner failures, all
six killed by their named test's assertion.** Logs under
`.superpowers/sdd/2026-09-18-shield-way-out/task-3-logs/mutants/`.

| Mutant | The change | Killed by | Assertions | Log |
|---|---|---|---|---|
| `s3-maylift-or` | `&&` → `\|\|` in `mayLift` | `testMayLiftIsTheOneRuleForWhetherAShieldMayBeLiftedAtAll` | 2 | `s3-maylift-or.log` |
| `s3-sweep-ignores-phase` | `phaseHoldsShields:` argument in `sweep` → `false` | `testEveryPhaseThatHoldsShieldsKeepsThemInASweep` | 10 | `s3-sweep-ignores-phase.log` |
| `s3-standing-during-session` | the `mayLift` conjunct dropped from `standing`'s guard | `testALiveSessionPhaseHidesTheStandingAndIsNeverSwept` | 1 | `s3-standing-during-session.log` |
| `s3-no-breadcrumb` | the breadcrumb write in `lift` replaced by `_ = reason` | `testLiftClearsTheStoreRemovesTheOwnerAndLeavesADatedBreadcrumb` | 2 | `s3-no-breadcrumb.log` |
| `s3-missing-keys-orphan` | unknown interval `return true` → `return false` | `testAScheduleRegisteredByAnOlderBuildHasNoIntervalAndIsNeverSwept` | 3 | `s3-missing-keys-orphan.log` |
| `s3-sweep-before-reconcile` | a `sweep(` call inserted immediately **above** `sessionService.reconcile()` in `.onAppear` | `testTheAppSweepsAfterReconcileAndReRegistersSchedulesOnAColdLaunch` | 1 | `s3-sweep-before-reconcile.log` |

On `s3-sweep-before-reconcile`: the brief says "move `sweep(` above `reconcile()`". I implemented
it as an **insertion** of a sweep call above `reconcile()` rather than a relocation of the existing
one, because (i) it is one uniquely-anchored substitution rather than two, and (ii) it is the
realistic mistake — someone adding the sweep at the top of the block. The pin reads the *first*
`sweep(` in the slice, so it fails identically. Harness: `scratchpad/lane-tools/shieldway-task3-mutants.sh`.

---

## 6 · Runs

| Run | Result | Log |
|---|---|---|
| Red (stubs) | 120 executed, 29 failures, **0 compile errors** — 8 named tests red by assertion | `task-3-logs/red.log:…` (`Executed 120 tests, with 29 failures`) |
| Focused gate | **120 executed / 0 failures** — `ShieldWayOutTests`, `ScheduleServiceTests`, `CalendarServiceTests`, `ShieldCopyTests`, `CoreLoopPhaseTests` | `task-3-logs/green4.log` |
| Full suite (whole scheme build, erased lane sim) | **2446 executed / 4 skipped / 0 failed (0 unexpected)** | `task-3-logs/full2.log:7935` |
| Whole-scheme warnings | 2, both pre-existing at HEAD; **0 new** | `task-3-logs/full.log` |

**Two runner hangs**, both tooling, both re-run after `simctl shutdown` + `boot` and both green on
the retry. Quoted verbatim:

- `Tithe (93585) encountered an error (The test runner hung before establishing connection.)`
- `Tithe (96043) encountered an error (The test runner hung before establishing connection.)`

The harness classifies that string as a RUNNER FAILURE, not a kill — the widened pattern Task 2's
controller note added covers it. No mutant hit one.

**No new warnings.** The two the scheme emits are `EditorialImageView.swift:57` and
`TitheApp.swift:171` (`await fitnessConsequenceSvc?.startGoalPolling`), both verbatim at HEAD via
`git show HEAD:…`. The two `startActivityPrefix` Swift-6 warnings that appear in some logs are on
lines verbatim at HEAD as well (`ShieldOrphanPolicy.swift` HEAD `:62`, `ShieldWayOutTests.swift`
HEAD `:109` and `:382`). I introduced no Swift concurrency warning.

---

## 7 · Every place I chose "keep" under uncertainty

1. **A schedule owner with any interval key missing** — kept, forever if need be (R-SH4, test 10,
   test 11). The alternative would sweep the live blocks of every member upgrading from a build
   older than this lane.
2. **A calendar-owned shield, always** — kept, because the last-scanned event set is unreachable
   (§3). Gap Audit S7 is therefore still open.
3. **The `tithe.session.isActive` flag left true by the previous process** — kept until
   `reconcile()` has run, and the sweep is placed after `reconcile()` at both call sites so the
   window is never entered (test 9, test 13).
4. **Every phase that holds shields**, including `.earlyExitUnlock`, `.earlyExitPending`,
   `.earlyExitConfirm` and the Fitness earn-back lock — kept (test 12, test 8).
5. **`standing` returns nil whenever the sweep would keep for a session reason** — Home is never
   offered an act that would end a session's own shield (mutant `s3-standing-during-session`).
6. **`ScheduleService.liveSessionHoldsShields` still defaults to `{ true }`** — unwired keeps.
   Unchanged by this task; the `mayLift` refactor preserves it (test
   `testAScheduleServiceNobodyWiredNeverLifts`, unchanged and green).
7. **The sweep runs behind the calendar rescan**, so a shield about to be adopted into a real
   session is not torn down first.

---

## 8 · Self-review

**Against the cardinal rule.** The only path that reaches `store.clearAll()` from this task is
`sweep` → `verdict` returning `.clear`, and `verdict` cannot return `.clear` unless `shieldsUp` is
true **and** `mayLift` is true (flag false **and** phase does not hold) **and** the owner is
absent, or a schedule with a *known* interval that has ended, or a calendar owner with
`calendarEventInProgress` false — which no app call site passes. Four of the thirteen tests exist
only to hold the "keeps" side, and three of the six mutants attack it directly. The one thing I
cannot prove is that `ManagedShieldStore.shieldsUp` reads a real shielded store correctly on
hardware; that seam is `ManagedSettingsStore`, it is inert on a simulator, and it was inherited
from Task 2 unchanged.

**Against the brief.** (a)–(f) implemented and pinned. The `ownerInterval()?.contains(now) ?? false`
line was replaced per R-SH4. The interface is as specified (`Standing`, `standing`, `lift`,
`@discardableResult sweep`). `ShieldStore` / `ManagedShieldStore` / `MockShieldStore` untouched.
The one deviation is `calendarEventInProgress`, which the brief itself authorised as a fallback
(§3).

**Against the rulings.** R-SH3 injected suite, removed per test. R-SH4 unknown ⇒ keep, both
branches tested. R-SH8 one `mayLift`, truth table pinned, `verdict` and `unregister` both routed,
`unregister` **not** routed through `verdict`, every prior test green unchanged, mutant added.
R-SH9 `@MainActor`, sweep after `reconcile()` in both places, inside the rescan `Task` after its
`await`, main-actor isolation proven by compilation, `shieldLastForeignClear` added to
`AppGroup.Keys` and used in all three places.

**Against the constraints.** No edit to `SessionService.swift`, `SessionPhase.swift`,
`ShieldEnforcementService.swift`, `CalendarService.swift`, either extension, any `Schema*.swift`,
`TitheMigrationPlan.swift`, or any of the nine money-path files — the commit touches six files, all
listed in §1. No member-facing string, no `#if REDESIGN_ENABLED`, no UI, `scripts/ship-check.sh`
untouched. No push, reset, stash, clean or `checkout --`; `git add` by path.

**Doc corrections made visibly** (code-is-truth): the `liveSessionHoldsShields` comment in
`TitheApp` named only the scene-active `reRegisterAll` call site and now names both, dated;
`ScheduleService.reRegisterAll`'s and `unregister`'s docs said "on each foreground" and now say
cold launch **and** foreground.

---

## 9 · Concerns

1. **Gap Audit S7 is not closed.** A calendar-owned shield is never swept, because the
   last-scanned event set is unreachable without widening `CalendarService`. The plan assigned S7
   to this task. Bias-to-keep miss, bounded by the padded `intervalDidEnd`; Task 5's Home act
   reaches it. **Founder / controller call: accept, or authorise a `CalendarService` property.**
2. **`liveSessionHoldsShields()` is now evaluated on every `unregister`**, where the old `&&`-chain
   short-circuited past it when the flag was true. Its `MainActor.assumeIsolated` body traps
   off-main. Every known caller is on the main actor; this widens an existing trap (parked (p3),
   (C4)), it does not add one. Risk direction is a crash, never a wrong clear.
3. **`ManagedShieldStore` remains verified-in-code only** — Family Controls does not enforce on a
   simulator. The sweep has never run against a real shielded store. This is the finding to carry
   into device QA before F-26 is called closed.
4. **The breadcrumb has no reader.** `shieldLastForeignClear` is diagnostic only; nothing surfaces
   it. If the founder hits this on hardware again, the value is readable only via the App Group.
   Possible Task 6 item.
5. **Parked and untouched:** (p1) a session starting and ending inside a schedule window silently
   unshields the rest of that block; (p2) `reconcile()` resurrects the earn-back lock as `.active`.
   Both pre-existing, both out of this task's scope.
