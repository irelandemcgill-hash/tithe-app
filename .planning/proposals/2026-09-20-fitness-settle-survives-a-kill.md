# A Fitness settle decision survives a process kill

**Status: NOT APPLIED.** The fix below is **PROPOSED**. The founder has not ruled on it.
Nothing here is deployed, nothing here is merged into any lane, and no money moved or was
simulated at any point. Staged on its own worktree/branch per the money-path-adjacent
instruction that sent this work there (`SessionService.phase.didSet` and `reconcile()` are
session-engine files).

| | |
|---|---|
| Date | 2026-09-20 |
| Finding | Controller-verified in code, this task's own brief: `SessionService.confirmEarlyExit()` (wellbeing arm) clears shields and leaves `scheduledEnd` persisted; `reconcile()` resumes `.active` from that leftover state on a relaunch |
| Branch | `proposal/fitness-exit-followups` @ `f305f17c` (from base `023fbc59`, the `redesign-2026-09` lane head at the time this worktree was cut) |
| Worktree | `/Users/irelandmcgill/Tithe/.claude/worktrees/agent-af22703960d7803e1` |
| Patch | `.planning/proposals/2026-09-20-fitness-settle-survives-a-kill.patch` (262 lines) |
| Files changed | `Tithe/AppGroup.swift`, `Tithe/Services/SessionService.swift`, `TitheTests/SessionServiceTests.swift`, `TitheTests/Seams/FitnessProgressFreshnessSeamTests.swift`, `TitheTests/Seams/HealthReadVerificationFreshnessSeamTests.swift` |
| `git apply --check` | **passes** against a clean export of `023fbc59`, alone (verified this session, plain directory, no other patch present) |
| Digest re-pin needed | **No.** `Tithe/Views/FitnessExitDecisionView.swift` (digest-pinned) is untouched by this commit. `SessionService.swift` and `AppGroup.swift` are not in the pin table. |
| Full suite | **2744 passed, 4 skipped, 0 failures** (base 2738 + this proposal's 4 + the sibling proposal's 2, run together — see §8) |
| The grant this proposal asks for | **"convert settle survives a kill"** |

---

## 1. The defect, in the code — verified

`Tithe/Services/SessionService.swift`, `confirmEarlyExit()`, wellbeing arm (base `023fbc59`,
lines as shipped — unmoved by this proposal, which adds no lines inside this function):

```swift
if method == .wellbeing {
    deferredFitnessSession = session
    shieldService.clearShields()                                    // :524
    AppGroup.defaults.set(false, forKey: AppGroup.Keys.sessionIsActive)  // :525
    AppGroup.defaults.removeObject(forKey: AppGroup.Keys.earlyExitRequested)

    FitnessDebtManager.incrementBreakCount()                        // :529

    // ... CommunityService notification ...

    phase = .fitnessExitDecision                                    // :544
    startFitnessProgressRefreshForDecision()
}
```

Nothing in this branch — and nothing in `phase.didSet` before this proposal — clears
`AppGroup.Keys.sessionScheduledEnd`. `reconcile()` (base, before this proposal):

```swift
guard phase == .idle || phase.isRunningFocusSession else { return }

guard let scheduledEnd = loadScheduledEnd() else { return }   // still non-nil: not cleared above

let now = Date()
if scheduledEnd > now {
    // ... resumes .active(scheduledEnd:), NO shield call, NO sessionIsActive write ...
    phase = .active(scheduledEnd: scheduledEnd)
    startTimer(scheduledEnd: scheduledEnd)
} else {
    autoComplete(scheduledEnd: scheduledEnd)
}
```

`SessionPhase.isRunningFocusSession` is `false` for `.fitnessExitDecision`
(`Tithe/SessionPhase.swift` — table pinned by `CoreLoopPhaseTests.testClassificationTable`,
row `("fitnessExitDecision", .fitnessExitDecision, false, false, false)`), so a process that
dies while `phase == .fitnessExitDecision` restarts with `@Published phase` back at its
`.idle` default (there is no persisted phase, only the App Group session keys). `reconcile()`
therefore takes the `phase == .idle` branch of its outer guard, and — because `scheduledEnd`
is still in the future (the member broke the session early; the original window has not
elapsed) — takes the `scheduledEnd > now` branch: **resumes `.active`, with no shield call and
no `sessionIsActive` write anywhere in that branch.** The member has a "running" session, a
ticking timer, and every app unblocked. **Confirmed.**

## 2. Reconnaissance — every reader/writer, before any edit

### 2a. Every writer and clearer of `sessionScheduledEnd` and `sessionIsActive`

```
$ grep -n "sessionScheduledEnd\|sessionIsActive" Tithe/Services/SessionService.swift
```

| Site | Writes `sessionScheduledEnd`? | Writes `sessionIsActive`? |
|---|---|---|
| `persistActiveSession` (session start) | sets (future) | — |
| `confirmEarlyExit`, wellbeing arm (`:525`) | **no** | sets `false` |
| `confirmEarlyExit`, money arm | **no** (shields stay up per that arm's own comment) | **no** |
| `clearActiveSession` (private, called by `chooseFitnessDebt`/`chooseFitnessCharity`/`chooseFitnessEarnBack`'s clear-out branches, and by `reapplyShields`'s double-failure branch) | **removes** | **removes** |
| `reapplyShields`, success branch (`:875`) | — (reads, does not write) | sets `true` |
| `autoComplete` / `completeNaturally` | removed via `clearActiveSession` | removed |

The one gap: **`confirmEarlyExit`'s wellbeing arm writes `sessionIsActive = false` but never
touches `sessionScheduledEnd` at all.** Every OTHER writer either sets a fresh future value
(session start) or removes it outright (the decision's terminal exits). `.fitnessExitDecision`
is the one phase that persists a stale-but-still-future `scheduledEnd` with no session actually
running against it in the App Group's own `sessionIsActive` sense.

### 2b. `reapplyShields()` — what it does that `reconcile()` doesn't

`Tithe/Services/SessionService.swift`, `reapplyShields()` (called by both "Keep reclaiming"
(`RedesignExitChain.swift:87`) and "Go back" (`FitnessExitDecisionView.swift:573`), and also by
the MONEY path's "Keep going"/"Go back" — see §2d):

```swift
func reapplyShields() {
    deferredFitnessSession = nil
    deferredEarlyExitSession = nil
    var restored = shieldService.reapplyShields()
    if !restored { restored = shieldService.reapplyShields() }   // one retry
    AppGroup.defaults.removeObject(forKey: AppGroup.Keys.earlyExitRequested)
    guard restored else {
        shieldService.clearShields(); clearActiveSession(); phase = .earlyExit; return
    }
    guard let scheduledEnd = loadScheduledEnd() else { return }
    if scheduledEnd > Date() {
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.sessionIsActive)
        let remainingMinutes = max(1, Int(ceil(scheduledEnd.timeIntervalSinceNow / 60)))
        shieldService.startMonitoring(durationMinutes: remainingMinutes)
        phase = .active(scheduledEnd: scheduledEnd)
        startTimer(scheduledEnd: scheduledEnd)
    } else {
        completeNaturally()
    }
}
```

This is the ONLY place in the whole file that both re-applies shields (`shieldService
.reapplyShields()`, with a retry and a failure terminal) AND restarts `DeviceActivityCenter`
monitoring AND sets `sessionIsActive` back to `true`, before resuming `.active`.
`reconcile()`'s `scheduledEnd > now` branch does **none** of the three — it only restores
in-memory display state (`remainingSeconds`, `activeStartedAt`, `durationMinutes`,
`selectedAppNames`, `activeSource`) and starts the in-app `Timer`. This gap is exactly what
lets a resumed session run with everything the member is paying to be protected by, absent.

### 2c. The DeviceActivityMonitor extension — checked directly, not assumed

`DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift`. `clearShields()`
(`Tithe/Services/ShieldEnforcementService.swift:54-66`), which `confirmEarlyExit`'s wellbeing
arm calls at `:524`, itself calls `stopMonitoring()` (`DeviceActivityCenter().stopMonitoring
([Self.activityName])`, `:87-89`) and removes `AppGroup.Keys.shieldOwnerActivity`. **By the
time the member is on the settle screen, the DeviceActivity monitoring schedule has already
been torn down** — there is no pending `intervalDidEnd` waiting to fire for this session, and
the extension has nothing to do with this bug: it is inert for the whole time the member sits
on `.fitnessExitDecision`, killed or not, because the in-app `clearShields()` already retired
it before the screen ever drew. Confirmed by reading `stopMonitoring`'s one implementation
(`ShieldEnforcementService.swift:87-89`) and `clearShields`'s call to it — no execution needed,
the call graph is unconditional.

### 2d. Can the money paths (Future, Philanthropy) reach the same state? Verified, not assumed

`confirmEarlyExit`'s non-wellbeing (`else`) arm:

```swift
} else {
    // STANDARD PATH (two-gate money flow): ... Shields STAY UP and nothing moves
    // until confirmTitheAndExit; "Go back" (reapplyShields) discards this and
    // resumes the session.
    deferredEarlyExitSession = session
    phase = .earlyExitConfirm
}
```

No `shieldService.clearShields()` call anywhere in this branch — shields never come down for a
money-path member until `confirmTitheAndExit()` actually fires the consequence. `reapplyShields()`
is also reachable from `.earlyExitPending`/`.earlyExitUnlock`/`.earlyExitConfirm` (the money
path's own "Keep going"/"Go back" buttons — `EarlyExitDecisionView.swift:98`,
`ExitConfirmView.swift:138`, `RedesignExitChain.swift:45,61`), but calling it from a phase where
shields were never dropped is a harmless no-op re-apply, not a repair for a hole. **A kill on
any of the three money-path gate phases resumes `.active` via the SAME pre-existing
`reconcile()` branch this proposal touches — but shields were never down in the first place on
that arm, so there is no "no shield" state to resume into.** This is the shape
`CoreLoopPhaseTests.testReconcile_afterKillDuringUnlock_resumesActive` already pins as CORRECT
behaviour for `.earlyExitUnlock` — that test is right, and this proposal does not touch it or
regress it (confirmed by the full-suite run, §8). **Controller's belief confirmed: only the
Fitness arm can reach the no-shield resumed state**, because only the Fitness arm clears
shields before the decision phase begins.

### 2e. Live Activity / widget — checked, not assumed

`SessionService.platformSurfaceSync(for:activeStartedAt:now:)` (`SessionService.swift:1866-1876`)
guards on `phase.carriesLiveActivity`; `.fitnessExitDecision` does not carry it (pinned by
`CoreLoopPhaseTests`, `SessionService.platformSurfaceSync(for: .fitnessExitDecision, ...)  ==
.end`). So entering `.fitnessExitDecision` already ends the Live Activity/Watch bridge — the
member's Lock Screen and Watch already went quiet the instant they broke the session, kill or
not. **What a real kill can do that this proposal cannot exercise on the simulator:** a process
kill does not cleanly call `Activity.end()`, so the OS MAY continue showing a stale, still-
ticking Live Activity for a beat until the app relaunches — at which point this proposal's fix
calls `phase = .fitnessExitDecision` again (a real transition, since the fresh instance starts
at `.idle`), which re-runs `syncPlatformSurfaces` and re-issues the `.end` sync, correcting any
stale surface. This self-correction is a byproduct of the fix, not a separate line of code, and
is one of the things only a real device kill can confirm (§7).

### 2f. Every exit from `.fitnessExitDecision` — enumerated by grep, not assumed

```
$ grep -n "guard phase == \.fitnessExitDecision" Tithe/Services/SessionService.swift
898:    func chooseFitnessCharity() { ... guard phase == .fitnessExitDecision else { return } ...
1201:   func chooseFitnessDebt() { ... guard phase == .fitnessExitDecision else { return } ...
1309:   func chooseFitnessEarnBack() { ... guard phase == .fitnessExitDecision else { return } ...
```

Plus `reapplyShields()` ("Keep reclaiming"/"Go back"), which carries no phase guard of its own
but is the ONLY caller reachable from `.fitnessExitDecision`'s two UI surfaces for that action
(`RedesignExitChain.swift:87`, `FitnessExitDecisionView.swift:573`). All four terminal
outcomes: `chooseFitnessCharity` and `chooseFitnessDebt` always end in `phase = .earlyExit`
(directly, or via a `target > 0`/discharged clear-out that also lands on `.earlyExit`);
`chooseFitnessEarnBack` ends in either `.earlyExit` (clear-out) or `.fitnessConsequenceActive`
(the lock); `reapplyShields()` ends in `.active` or `.earlyExit`. **Every one of these four is a
real, distinct assignment to `phase`, so the `phase.didSet` seam sees every single one** — this
is what makes hooking the flag there, rather than adding a clear call to each of the four
functions individually, correct as well as smaller.

## 3. The fix — one App Group flag, written/cleared from the ONE seam every transition already crosses

`Tithe/AppGroup.swift`, new key:

```swift
/// Bool — true exactly while `SessionService.phase` is `.fitnessExitDecision` ...
/// The ONLY writer/clearer is `SessionService.phase`'s `didSet` ...
static let fitnessExitDecisionInFlight = "tithe.fitness.exitDecisionInFlight"
```

`Tithe/Services/SessionService.swift`, `phase.didSet` (`:40-59`) — the ONE seam CLAUDE.md
already names as where every session transition funnels for Live Activity sync, now also used
for this:

```swift
@Published private(set) var phase: SessionPhase = .idle {
    didSet {
        if case .fitnessExitDecision = phase {
            AppGroup.defaults.set(true, forKey: AppGroup.Keys.fitnessExitDecisionInFlight)
        } else if case .fitnessExitDecision = oldValue {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessExitDecisionInFlight)
        }
        syncPlatformSurfaces(oldPhase: oldValue)
    }
}
```

**The "who clears it when" line, stated plainly, per instruction:** the flag is cleared by
`SessionService.phase.didSet` itself, the instant `phase` becomes anything other than
`.fitnessExitDecision` — which covers `chooseFitnessCharity`, `chooseFitnessDebt`,
`chooseFitnessEarnBack` (both its clear-out and its lock outcome), and `reapplyShields` (both
its resume and its failure outcome), enumerated in §2f, without any of those four functions
being edited. A FUTURE fifth exit inherits the clear automatically, because the seam is the
phase assignment itself, not a list of call sites to keep in sync by hand.

`reconcile()` (`:714-729`), the sole reader, placed before the pre-existing `scheduledEnd`
branch so it wins first:

```swift
guard phase == .idle || phase.isRunningFocusSession else { return }

if phase == .idle, AppGroup.defaults.bool(forKey: AppGroup.Keys.fitnessExitDecisionInFlight) {
    phase = .fitnessExitDecision
    return
}

guard let scheduledEnd = loadScheduledEnd() else { return }
// ... unchanged from here down ...
```

Nothing here calls `shieldService.reapplyShields()`, `startMonitoring`, or writes
`sessionIsActive`. The member is handed back exactly the screen they were looking at — shields
still down exactly as they were, the same choice still in front of them, nothing decided for
them by the relaunch. `scheduledEnd` is deliberately NOT consulted for this branch: the
decision does not depend on the original session's wall clock (the earn-back lock, if chosen
next, derives its own deadline from `loadScheduledEnd() ?? Date()` inside `chooseFitnessEarnBack`
itself, unchanged by this proposal), and by construction (§2a, §2f) the flag and the persisted
session keys are set/cleared by the same functions in lockstep — a flag-true, scheduledEnd-nil
combination is not reachable through any path this proposal's own edits create.

Also added to `purgeStaleSessionState` (base `:1613-1628`, the onboarding-incomplete sweep; this proposal adds one line inside its purge list) for the
same hygiene every other session key already gets there — a member who deletes their account
mid-decision must not have a stale flag survive into whatever comes next.

### 3a. The alternative NOT built, described per instruction

**"Keep reclaiming" on kill** — re-apply shields and give the break back, treating a kill on
the settle screen the same as if the member had tapped "Keep reclaiming" themselves. Rejected
as the recommendation because it DECIDES something on the member's behalf that they had not
decided: two real, different choices ("Carry it forward" / a charity redirect / "Move to unlock
now" / "Keep reclaiming") are collapsed to one, silently, by an OS-level event (the kill) that
carries no member intent at all. It would also interact with the sibling `fitness-break-count`
proposal's decrement (§2 of that doc) in a way this recommendation does not need to reason
about, since that decrement only fires on an explicit `reapplyShields()` call this alternative
would now be manufacturing from a kill rather than a tap.

## 4. Tests — TDD, mutants killed by hand, results

All four new tests live in the existing `TitheTests/SessionServiceTests.swift`
(`:1337-1453`), following the established `killedAndRelaunched` pattern
(`CoreLoopPhaseTests.testReconcile_afterKillDuringUnlock_resumesActive`): a fresh
`SessionService` instance starts at `.idle` in memory; the App Group keys the first instance
left behind survive the kill untouched.

| Behaviour | Test | Result |
|---|---|---|
| Kill mid-decision → relaunch restores `.fitnessExitDecision`, not `.active` | `testReconcile_afterKillDuringFitnessExitDecision_restoresDecisionNotActive` | pass |
| The restore does not re-apply shields or flip `sessionIsActive` on | `testReconcile_afterKillDuringFitnessExitDecision_doesNotReapplyShieldsOrSessionActive` | pass |
| The restore does not double-count the week's break | `testReconcile_afterKillDuringFitnessExitDecision_doesNotDoubleCountTheBreak` | pass |
| Settle chosen (`chooseFitnessDebt`), THEN a kill → later relaunch stays `.idle`, decision not resurrected | `testReconcile_afterChoosingDebt_thenKill_doesNotRestoreDecision` | pass |

Two other required behaviours are covered by EXISTING, unmodified tests, re-run in this
session's full suite (§8) and still green: normal relaunch mid-session → `.active` as today
(`testReconcile_withFutureScheduledEnd_resumesActive`), and the money-path kill-during-a-gate
shape (`CoreLoopPhaseTests.testReconcile_afterKillDuringUnlock_resumesActive`).

`SessionServiceTests` alone: **58 tests, 0 failures** (54 pre-existing on this base + 4 new).

### Mutants — named, run once each in the FOREGROUND, confirmed to die, then restored

| # | Mutant | Applied to | Result |
|---|---|---|---|
| 1 | Deleted the flag-SET line (`if case .fitnessExitDecision = phase { ... }`'s body) | `phase.didSet` | **3 failures**: the precondition assert in `restoresDecisionNotActive` (flag never true), and the phase assertion in both `restoresDecisionNotActive` and `doesNotReapplyShieldsOrSessionActive` (relaunch falls through to the old resume-`.active` branch). Restored, re-verified green. |
| 2 | Deleted the flag-CLEAR branch (`else if case .fitnessExitDecision = oldValue { ... }`) | `phase.didSet` | **2 failures**, both in `testReconcile_afterChoosingDebt_thenKill_doesNotRestoreDecision`: the flag stays `true` after `chooseFitnessDebt` clears the session, so the LATER relaunch wrongly resurrects `.fitnessExitDecision` from a stale flag with no session behind it. Restored, re-verified green. |
| 3 | Neutralized `reconcile()`'s new branch (`if false, phase == .idle, ...`) | `reconcile()` | **2 failures**: the phase assertions in `restoresDecisionNotActive` and `doesNotReapplyShieldsOrSessionActive` — reproduces the ORIGINAL bug exactly (relaunch resumes `.active`). Restored, re-verified green. |

All three hand-applied in this worktree, one at a time, each reverted to the committed patch
before the next; none committed.

### A hung runner, three separate times, handled per house instruction

Every `-only-testing` invocation in this session that hit "The test runner hung before
establishing connection" was handled identically: kill `xcodebuild`, `xcrun simctl shutdown` +
`bootstatus -b` on `E8ABAB3C-B453-4E75-99E2-B8084043B39E`, wait for `Finished`, retry. Every
retry built and ran clean on the first attempt after the reset. No code change was involved in
any hang or its resolution; the final, unfiltered full-suite run (§8) completed clean on its
first attempt after the same reset.

## 5. Test-file hygiene this proposal ALSO required — found, not assumed

Auditing every existing call site that drives a real `SessionService` to
`.fitnessExitDecision` (`grep -rn "confirmEarlyExit()" TitheTests`) found four tests, in two
files, that call `confirmEarlyExit()` on the wellbeing arm and END the test AT
`.fitnessExitDecision` by design — they are testing the decision-time refresh/re-probe itself
(`FitnessProgressFreshnessSeamTests.testEnteringTheExitDecisionRefreshesTheProgressPairFromTheHealthService`,
`...testASupersededRefreshMayReadButMayNotWrite`,
`HealthReadVerificationFreshnessSeamTests.testAnAbsentVerdictIsReProbedRatherThanAssumed`,
`...testAVerifiedMemberIsNotReProbed`) — never transitioning away afterward. `AppGroup.defaults`
is a REAL, process-shared `UserDefaults` suite (not injected per test), so without a fix these
four tests would each leave `fitnessExitDecisionInFlight` set to `true` after they finish,
leaking into whichever test runs next in the same process — including `reconcile()` tests in
OTHER files, which would misread the leftover flag as "still mid-decision." Both files' existing
`clearKeys()` helpers (already run in both `setUp()` and `tearDown()`, already managing this
exact category of key — `sessionScheduledEnd`, `sessionIsActive`, `earlyExitRequested`, etc.)
now also clear the new key. Every OTHER test file that reaches `.fitnessExitDecision`
(`SessionServiceTests`, `AlreadyMetGoalSeamTests`, `HealthAuthorizationSeamTests`,
`CoreLoopPhaseTests`) was checked and confirmed to always transition away before the test ends
(`chooseFitnessDebt`/`chooseFitnessCharity`/`chooseFitnessEarnBack` in every case) — no change
needed there. Verified by running every affected test class individually AND the full suite
(§8) with all edits in place: 0 failures anywhere.

## 6. What is NOT covered

- **The alternative design (§3a)** — described, not built.
- **`chooseFitnessEarnBack`'s OWN interrupted state** (a kill while `phase ==
  .fitnessConsequenceActive`, the earn-back lock, not the decision this proposal targets) —
  out of scope for this task, and already has its own existing, passing coverage
  (`testReconcile_duringFitnessEarnBack_leavesTheConsequencePhaseAlone`) for the
  non-kill foreground case. Whether that phase has its own version of this bug was not
  investigated — flagged as a possible follow-on, not verified either way.
- **A member with the flag stuck true across a version upgrade** that removes the key entirely —
  not reachable today (the key is new), noted for completeness only.

## 7. What only hardware can prove

Nothing here touches HealthKit, or the ShieldAction/ShieldConfig extensions — the App Group
read/write this patch adds is the same primitive (`UserDefaults(suiteName:)`) every other line
in `SessionService` already uses, identically on the simulator and on device. What only a real
device kill can confirm:

1. **A real force-quit** (not a fresh `SessionService()` instance standing in for one) behaves
   identically — the simulator cannot literally kill and relaunch a process mid-test, so this
   proposal's tests simulate the kill the same way `CoreLoopPhaseTests` already does for
   `.earlyExitUnlock`.
2. **The Live Activity's actual on-screen behaviour** during the gap between a real kill and
   relaunch (§2e) — whether iOS shows a stale ticking activity for that window, and that
   relaunching this fix genuinely clears it, rather than merely being correct on paper about
   the `sync(isActive: false, ...)` call firing.
3. **A real shield's physical state** (apps genuinely blocked or not) through the same window —
   the App Group flags this proposal reads/writes are the same ones `ShieldConfigExtension`
   reads on device, but the extension itself was not exercised by any test here.

## 8. Full suite, run once, together with the sibling proposal

```
Executed 2744 tests, with 4 tests skipped and 0 failures (0 unexpected) in 45.234 seconds
Test Suite 'All tests' passed.
```

Run unfiltered, in the foreground, with BOTH this proposal's commit and
`2026-09-20-fitness-first-break-words-only`'s commit present on the branch (they are
independent — see that doc's header for the mutual-exclusion note, which concerns a DIFFERENT,
unconverted sibling proposal, not this branch's own second commit). Baseline on the lane before
either: **2738 passed, 4 skipped.** This proposal adds 4; the sibling adds 2. `2738 + 4 + 2 =
2744`. Exact match.

## 9. `git apply --check`

Verified this session by exporting the base commit (`023fbc59`) into a plain directory (`git
archive` + `tar -x`, no working checkout of any branch touched) and running `git apply --check`
there, isolated from the sibling proposal's patch:

```
$ git apply --check 2026-09-20-fitness-settle-survives-a-kill.patch
(clean — no output, exit 0)
```

Also verified applying both this patch and the sibling's together, in the same plain directory,
in one `git apply --check` call: clean.

## 10. Conversion steps (the founder's, not the agent's)

1. **Read** this document and grant or withhold: *"convert settle survives a kill."*
2. **Apply**, on a branch cut from the lane head:
   ```
   git apply .planning/proposals/2026-09-20-fitness-settle-survives-a-kill.patch
   ```
3. **Build + test:**
   ```
   export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
   xcodebuild test -scheme Tithe \
     -destination 'platform=iOS Simulator,id=<lane sim>' \
     -derivedDataPath <lane DerivedData>
   ```
   Expect the lane's then-current baseline + 4.
4. **Digest re-pin:** none required.
5. **Commit** with a message that quotes the grant. This agent wrote no approval language and
   none appears on this branch.

---

*Every claim above is labelled. §1, §2a, §2b, §2c, §2d, §2e, §2f, §3, §5 are verified-in-code
with file:line citations read in this session. §4, §8, §9 are verified-by-execution (mutant
runs, the full-suite run, and the `git apply --check` runs respectively, all in this session).
§7 is stated explicitly as not-yet-checked / hardware-only. The fix is PROPOSED. Nothing is
applied.*
