# A Fitness settle decision survives a process kill

**Status: NOT APPLIED.** The fix below is **PROPOSED**. The founder has not ruled on it.
Nothing here is deployed, nothing here is merged into any lane, and no money moved or was
simulated at any point. Staged on its own worktree/branch per the money-path-adjacent
instruction that sent this work there (`SessionService.phase.didSet` and `reconcile()` are
session-engine files).

| | |
|---|---|
| Date | 2026-09-20 (fix round 1: same day, after independent payments review) |
| Finding | Controller-verified in code, this task's own brief: `SessionService.confirmEarlyExit()` (wellbeing arm) clears shields and leaves `scheduledEnd` persisted; `reconcile()` resumes `.active` from that leftover state on a relaunch |
| Branch | `proposal/fitness-exit-followups`, new commit(s) on top of `f305f17c` (from base `023fbc59`, the `redesign-2026-09` lane head at the time this worktree was cut) |
| Worktree | `/Users/irelandmcgill/Tithe/.claude/worktrees/agent-af22703960d7803e1` |
| Patch | `.planning/proposals/2026-09-20-fitness-settle-survives-a-kill.patch`, regenerated after fix round 1, restricted to this proposal's own files (`git diff <base>..HEAD -- Tithe TitheTests`, pathspec-scoped so proposal 2's files never enter it even though its commit sits between this proposal's two commits in the branch's actual history) |
| Files changed | `Tithe/AppGroup.swift`, `Tithe/Services/SessionService.swift`, `TitheTests/SessionServiceTests.swift`, `TitheTests/Seams/FitnessProgressFreshnessSeamTests.swift`, `TitheTests/Seams/HealthReadVerificationFreshnessSeamTests.swift` |
| `git apply --check` | **passes**, verified in a scratch export of `023fbc59` (never a working checkout): alone; together with the sibling `2026-09-20-fitness-first-break-words-only.patch`; and together with the separate, also-unconverted `2026-09-20-fitness-break-count.patch` in EITHER order — see §9 |
| Digest re-pin needed | **No.** `Tithe/Views/FitnessExitDecisionView.swift` (digest-pinned) is untouched by this commit. `SessionService.swift` and `AppGroup.swift` are not in the pin table. |
| Full suite | **2748 passed, 4 skipped, 0 failures** (base 2738 + this proposal's original 4 + this proposal's fix-round-1 4 + the sibling proposal's 2, run together — see §8) |
| The grant this proposal asks for | **"convert settle survives a kill"** |

**Fix round 1 (payments review), summary of what changed and why:** the reviewer found two real
gaps and asked for a decision on a third. (1) The flag's clear was conditioned on the in-memory
`oldValue`, so a flag stranded `true` by a kill could ride through an unrelated later session's
own start untouched — now an unconditional `else`. (2) A mutant that moved the flag check inside
the `scheduledEnd > now` arm survived every original test, because all of them left `scheduledEnd`
in the future — a new test with an EXPIRED `scheduledEnd` closes that gap. (3) One assertion
added to an existing `reapplyShields` test, confirming "Keep reclaiming" clears the flag. (4) Two
notes added with no code (a completion of the deferred-record and DEBUG-seed observations), and
one decision taken WITH code: the same five display values the `scheduledEnd > now` branch already
restores for `.active` are now also restored on this branch, because they are a pure copy of
already-persisted, already-read App Group state with no shield/monitoring/phase side effects —
see §3b for the reviewer's own reasoning, preserved in the code comments.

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
        } else {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.fitnessExitDecisionInFlight)
        }
        syncPlatformSurfaces(oldPhase: oldValue)
    }
}
```

**This `else` is unconditional as of fix round 1 — see §3b, condition 1, for why the original
`else if case .fitnessExitDecision = oldValue` was wrong.**

**The "who clears it when" line, stated plainly, per instruction:** the flag is cleared by
`SessionService.phase.didSet` itself, the instant `phase` becomes anything other than
`.fitnessExitDecision` — which covers `chooseFitnessCharity`, `chooseFitnessDebt`,
`chooseFitnessEarnBack` (both its clear-out and its lock outcome), and `reapplyShields` (both
its resume and its failure outcome), enumerated in §2f, without any of those four functions
being edited. A FUTURE fifth exit inherits the clear automatically, because the seam is the
phase assignment itself, not a list of call sites to keep in sync by hand.

`reconcile()`, the sole reader, placed before the pre-existing `scheduledEnd`
branch so it wins first:

```swift
guard phase == .idle || phase.isRunningFocusSession else { return }

if phase == .idle, AppGroup.defaults.bool(forKey: AppGroup.Keys.fitnessExitDecisionInFlight) {
    if let scheduledEnd = loadScheduledEnd() {
        remainingSeconds = max(0, Int(scheduledEnd.timeIntervalSinceNow))
        let startedAtInterval = AppGroup.defaults.double(forKey: AppGroup.Keys.sessionStartedAt)
        activeStartedAt = startedAtInterval > 0 ? Date(timeIntervalSince1970: startedAtInterval) : Date()
        activeTargetSeconds = AppGroup.defaults.integer(forKey: AppGroup.Keys.sessionActiveTargetSeconds)
        if let target = activeTargetSeconds, target > 0 {
            durationMinutes = target / 60
        }
        if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.sessionActiveAppNames),
           let names = try? JSONDecoder().decode([String].self, from: data) {
            selectedAppNames = names
        }
    }
    phase = .fitnessExitDecision
    return
}

guard let scheduledEnd = loadScheduledEnd() else { return }
// ... unchanged from here down ...
```

**The display-state restore block is fix round 1, condition 4(a) — see §3b.** Nothing here
calls `shieldService.reapplyShields()`, `startMonitoring`, or writes `sessionIsActive`. The
member is handed back exactly the screen they were looking at — shields still down exactly as
they were, the same choice still in front of them, nothing decided for them by the relaunch.
`scheduledEnd` is deliberately NOT consulted for whether the flag wins (see §3b condition 2 for
why the check's PLACEMENT relative to the elapsed-window branch matters, independent of what it
does once it wins): the decision does not depend on the original session's wall clock (the
earn-back lock, if chosen next, derives its own deadline from `loadScheduledEnd() ?? Date()`
inside `chooseFitnessEarnBack` itself, unchanged by this proposal), and by construction (§2a,
§2f) the flag and the persisted session keys are set/cleared by the same functions in lockstep
— a flag-true, scheduledEnd-nil combination is not reachable through any path this proposal's
own edits create (the display restore above degrades gracefully to a no-op if it ever were).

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

### 3b. Fix round 1 (payments review) — three conditions, one decision, two notes

**Condition 1 — the flag could survive a process boundary, unrelated to the session it was set
for.** The original clear read `else if case .fitnessExitDecision = oldValue`, so it fired only
on an IN-PROCESS transition out of the settle phase. `didSet` never runs for `phase`'s own
declared default (`= .idle`), so a fresh `SessionService` after a kill has `oldValue` at `.idle`
forever, for every subsequent transition, until the process itself assigns `phase` again from
inside that SAME instance. A flag left `true` by a kill therefore rode through the NEXT
`.idle → X` transition untouched — including a member simply starting an entirely new session
after their app relaunched at `.idle` with no decision pending. If THAT new session was then
also killed mid-flight, `reconcile()` would read the leftover `true` first and bounce a
genuinely running member to a settle screen for a session that no longer exists, with shields
already down (the exact harm this whole proposal exists to prevent, now caused by the proposal's
own flag instead of by `confirmEarlyExit`). **Fix:** the clear is now an unconditional `else` —
the flag is true if and only if the phase JUST ASSIGNED is `.fitnessExitDecision`; every other
assignment clears it, full stop, regardless of what `oldValue` was. The flag still survives a
real kill (the process dies; no assignment runs at all until the fresh instance's `reconcile()`
call, by which point the flag was never touched by the dead process's own teardown), which is
the one case the fix must NOT break.

**Condition 2 — a surviving mutant named the check's placement, not its logic.** A mutant that
moved the flag check to be nested INSIDE the `if scheduledEnd > now` arm survived every original
test, because every one of them constructed a `scheduledEnd` in the future (a 25-minute session,
broken early). The flag check was ALREADY correctly placed before that arm in the committed
code — this was a coverage gap, not a code defect — but an uncovered correct line is one accidental
refactor away from becoming an incorrect one. **Fix:** a new test plants a `scheduledEnd` in the
PAST before the simulated kill, and asserts the relaunch restores `.fitnessExitDecision` (not
`.completed`) and records no session. See §4 for the mutant that now catches a placement
regression.

**Condition 3 — "Keep reclaiming" is one of the decision's exits too.** One assertion added to
the existing `testReapplyShields_fitnessContinue_restoresSessionIsActiveAndMonitoring`: after
`reapplyShields()` resumes the session, `fitnessExitDecisionInFlight` reads `false`. This is the
same clear condition 1's fix already provides (an assignment to `phase` that isn't
`.fitnessExitDecision` clears the flag unconditionally) — the assertion exists so a future change
to the clear logic cannot silently stop covering this specific, real exit path without a test
noticing.

**Condition 4(a) — decided WITH code, because it is a pure copy with no behaviour risk.** The
reviewer asked: if the fuller first-break classification fix (FD-139(b),
`2026-09-20-fitness-first-break-is-not-a-repeat.md`) is EVER converted on top of this proposal,
the redesign's two-card settle screen (`RedesignExitChain.fitnessExit`, currently unreachable —
see that doc's own §1b) would become reachable for a genuine first break, and it reads
`sessionService.remainingSeconds` for its own "remaining" label
(`RedesignExitChain.swift:83`). Because this proposal's restore branch returned before touching
`remainingSeconds`/`activeStartedAt`/`activeTargetSeconds`/`durationMinutes`/`selectedAppNames`,
that screen would show a bare zero after a kill-then-restore, specifically in that future
combination — a display defect, not a shield or money defect, and not reachable today.
**Decision: include the five restores now.** They are the exact same App Group reads the
`scheduledEnd > now` branch a few lines below already performs for `.active`, copied verbatim
into the new branch with no shield call, no monitoring call, and no additional phase change —
by §2a's own established invariant, these keys are still present and still valid while
`.fitnessExitDecision` is in flight, so the copy reads real, current data rather than stale
placeholders. Cheaper and safer to land once, now, than to reopen this exact function a second
time the day FD-139(b) converts. Test: `testReconcile_afterKillDuringFitnessExitDecision_restoresDisplayState`
(§4).

**Note (b) — no history row is written by this restore, which is STRICTLY BETTER than today's
behaviour on the sibling path.** `deferredFitnessSession` (the in-memory `FocusSession` record
`confirmEarlyExit` builds and holds until a terminal exit commits it via `store.record(...)`) is
NOT persisted — it lives only in the killed process's memory and is gone after a kill, same as
before this proposal existed. A member who is killed on the settle screen and relaunches
therefore has NO early-exit record written for that break, whether or not this proposal
converts. This is asymmetric with a kill during a MONEY-path gate (`.earlyExitPending` /
`.earlyExitConfirm`), where the pre-existing `scheduledEnd > now` resume branch, if the member
then does nothing further and the session's original window elapses, runs `autoComplete` and
mints a full `.completed` record for a session the member actually broke — a pre-existing
behaviour this proposal does not touch or introduce, on a different arm, from a different phase.
Stated for completeness, not fixed: it was true before this proposal and remains true after.

**Note (c) — the DEBUG phase seed leaves the flag `true` on that install, for QA.**
`applyDebugSessionPhaseIfNeeded()` (`SessionService.swift:223-260`, `#if DEBUG` only) can set
`phase = .fitnessExitDecision` directly via `TITHE_SESSION_PHASE=fitnessExitDecision` for
framebuffer capture, bypassing `confirmEarlyExit` entirely. Because the flag is written from
`phase.didSet` — the ONE seam every assignment crosses, by design — this debug path sets the
flag exactly as the real one does, and it is NOT cleared by anything if the debug session is
simply killed rather than driven through a real exit. A QA device or simulator that has run a
`TITHE_SESSION_PHASE=fitnessExitDecision` debug launch and is then killed will show the settle
screen again on the next relaunch (DEBUG builds only), which is CORRECT behaviour for the flag
mechanism but may read as surprising to a tester who expected the debug seed to be one-shot. No
code change: this is the same "state that outlives its cause" property the flag has everywhere
else, applied to a debug-only entry point, flagged here so it is not mistaken for a new bug when
observed.

## 4. Tests — TDD, mutants killed by hand, results

### Original round (4 tests)

Live in `TitheTests/SessionServiceTests.swift`, following the established `killedAndRelaunched`
pattern (`CoreLoopPhaseTests.testReconcile_afterKillDuringUnlock_resumesActive`): a fresh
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

### Fix round 1 (payments review) — 4 new tests + 1 assertion on an existing test

| Condition | Behaviour | Test | Result |
|---|---|---|---|
| 1 | A flag planted `true` with no prior in-memory decision must still clear on the very next transition | `testFitnessExitDecisionFlag_clearsOnAnyTransitionAway_evenWithoutAPriorInMemoryDecision` | pass |
| 1 | A stale flag from an unrelated earlier kill must not survive a NEW session's own start, so a LATER kill mid that session resumes `.active`, not the settle screen | `testReconcile_staleFlagPlantedBeforeANormalSessionStart_laterKillResumesActiveNotDecision` | pass |
| 2 | Flag true + scheduledEnd already in the PAST → restores `.fitnessExitDecision`, records nothing (not `autoComplete`) | `testReconcile_afterKillDuringFitnessExitDecision_withExpiredScheduledEnd_restoresDecisionNotCompleted` | pass |
| 3 | "Keep reclaiming" (`reapplyShields`) clears the flag — one assertion added to `testReapplyShields_fitnessContinue_restoresSessionIsActiveAndMonitoring` | (same test, extended) | pass |
| 4(a) | The restore also repopulates display state (`remainingSeconds`, `activeSessionStartedAt`, `durationMinutes`, `selectedAppNames`) | `testReconcile_afterKillDuringFitnessExitDecision_restoresDisplayState` | pass |

`SessionServiceTests` alone, after both rounds: **62 tests, 0 failures** (54 pre-existing on this
base + 4 original + 4 fix-round-1).

### Mutants — original round (3), named, run once each in the FOREGROUND, confirmed to die, then restored

| # | Mutant | Applied to | Result |
|---|---|---|---|
| 1 | Deleted the flag-SET line (`if case .fitnessExitDecision = phase { ... }`'s body) | `phase.didSet` | **3 failures**: the precondition assert in `restoresDecisionNotActive` (flag never true), and the phase assertion in both `restoresDecisionNotActive` and `doesNotReapplyShieldsOrSessionActive` (relaunch falls through to the old resume-`.active` branch). Restored, re-verified green. |
| 2 | Deleted the flag-CLEAR branch (`else if case .fitnessExitDecision = oldValue { ... }`) | `phase.didSet` | **2 failures**, both in `testReconcile_afterChoosingDebt_thenKill_doesNotRestoreDecision`: the flag stays `true` after `chooseFitnessDebt` clears the session, so the LATER relaunch wrongly resurrects `.fitnessExitDecision` from a stale flag with no session behind it. Restored, re-verified green. |
| 3 | Neutralized `reconcile()`'s new branch (`if false, phase == .idle, ...`) | `reconcile()` | **2 failures**: the phase assertions in `restoresDecisionNotActive` and `doesNotReapplyShieldsOrSessionActive` — reproduces the ORIGINAL bug exactly (relaunch resumes `.active`). Restored, re-verified green. |

### Mutants — fix round 1 (3 more), named, run once each in the FOREGROUND, confirmed to die, then restored

| # | Mutant | Applied to | Result |
|---|---|---|---|
| 4 | Reverted the unconditional `else` back to `else if case .fitnessExitDecision = oldValue { ... }` (condition 1's exact pre-fix code) | `phase.didSet` | **3 failures**: `testFitnessExitDecisionFlag_clearsOnAnyTransitionAway_evenWithoutAPriorInMemoryDecision` (flag never clears on `beginSetup()`) and both assertions in `testReconcile_staleFlagPlantedBeforeANormalSessionStart_laterKillResumesActiveNotDecision` (starting a new session no longer clears the stale flag; the later kill wrongly restores `.fitnessExitDecision`). Restored, re-verified green. |
| 5 | Moved the flag check inside the `scheduledEnd > now` arm (condition 2's named surviving mutant, now caught) | `reconcile()` | **2 failures**, both in `testReconcile_afterKillDuringFitnessExitDecision_withExpiredScheduledEnd_restoresDecisionNotCompleted`: phase reads `.completed` instead of `.fitnessExitDecision`, and a session IS recorded (`1` instead of `0`) — reproduces exactly the "no completed session may be minted" harm the test names. Restored, re-verified green. |
| 6 | Deleted the entire display-restore block (condition 4(a)) | `reconcile()` | **3 failures**, all in `testReconcile_afterKillDuringFitnessExitDecision_restoresDisplayState`: `remainingSeconds` stays `0`, `activeSessionStartedAt` stays `nil`, `selectedAppNames` stays `[]`. Restored, re-verified green. |

All six mutants (three original, three fix-round-1) hand-applied in this worktree, one at a
time, each reverted to the committed code before the next; none committed.

### Hung runners, five separate times across both rounds, handled per house instruction

Every `-only-testing` or unfiltered invocation in this session that hit "The test runner hung
before establishing connection" was handled identically: kill `xcodebuild`, `xcrun simctl
shutdown` + boot + `bootstatus -b` on `E8ABAB3C-B453-4E75-99E2-B8084043B39E`, retry (the
coordinator's later instruction specified a 20s wait between shutdown and boot; the runs made
under that instruction used it). Every retry built and ran clean on the first attempt after the
reset. No code change was involved in any hang or its resolution; the final, unfiltered
full-suite run (§8) completed clean after one such reset.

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
- **Note (b)'s pre-existing money-path asymmetry** (a kill during `.earlyExitPending`/
  `.earlyExitConfirm`, left to elapse, mints a full `.completed` record for a session the member
  broke) — stated in §3b for completeness, not fixed here: it predates this proposal, lives on a
  different phase, and touching it would mean editing the money-path `autoComplete`/`reconcile`
  interaction this proposal was scoped to leave alone.
- **The DEBUG phase seed's flag persistence (note (c))** — correct behaviour of the mechanism,
  not a defect, so nothing to fix; flagged for QA awareness only.

**Resolved this round, no longer a gap:** condition 2's mutant (the flag check's placement
relative to the elapsed-window branch) was previously uncovered; §4's fix-round-1 test and
mutant 5 now cover it.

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

## 8. Full suite, run once (per round), together with the sibling proposal

Original round:

```
Executed 2744 tests, with 4 tests skipped and 0 failures (0 unexpected) in 45.234 seconds
Test Suite 'All tests' passed.
```

Fix round 1, re-run unfiltered after conditions 1–4 landed:

```
Executed 2748 tests, with 4 tests skipped and 0 failures (0 unexpected) in 45.437 seconds
Test Suite 'All tests' passed.
```

Both runs in the foreground, with this proposal's commit(s) and
`2026-09-20-fitness-first-break-words-only`'s commit present on the branch (they are
independent — see that doc's header for the mutual-exclusion note, which concerns a DIFFERENT,
unconverted sibling proposal, not this branch's own second commit). Baseline on the lane before
either proposal: **2738 passed, 4 skipped.** This proposal's original round added 4; the sibling
adds 2 (`2738 + 4 + 2 = 2744`, the first run). Fix round 1 added 4 more (`2744 + 4 = 2748`, the
second run). Exact match both times.

## 9. `git apply --check`

The patch was regenerated after fix round 1 as `git diff 023fbc59..HEAD -- <this proposal's five
files>` — a pathspec-restricted diff across BOTH of this proposal's commits (`f305f17c` and
`1f684304`), which is why it is correct even though the sibling proposal's own commit
(`9f7b25f0`) sits between them in the branch's actual history: the pathspec means that commit's
files (`FitnessExitDecisionView.swift` and its two test files) never enter this diff at all
(confirmed: `git diff --name-only 023fbc59..HEAD -- <the five files>` returns exactly those five,
nothing else).

Four separate combinations verified this session, each in its own plain directory (`git archive`
+ `tar -x` from `023fbc59`, `git init -q`, then `git apply --check` — never a working checkout of
any branch):

```
$ git apply --check 2026-09-20-fitness-settle-survives-a-kill.patch
(v1-alone: clean — no output, exit 0)

$ git apply --check 2026-09-20-fitness-settle-survives-a-kill.patch \
             2026-09-20-fitness-first-break-words-only.patch
(v1 + v2 together: clean)

$ git apply --check 2026-09-20-fitness-settle-survives-a-kill.patch \
             2026-09-20-fitness-break-count.patch
(v1 then break-count: clean)

$ git apply --check 2026-09-20-fitness-break-count.patch \
             2026-09-20-fitness-settle-survives-a-kill.patch
(break-count then v1: clean)
```

`2026-09-20-fitness-break-count.patch` (a separate, also-unconverted proposal;
`.planning/proposals/2026-09-20-fitness-break-count.md`) shares two files with this one
(`SessionService.swift`, `SessionServiceTests.swift`) but touches disjoint regions:
`reapplyShields()`'s body (base lines ~814-897) for the break-count decrement, versus this
proposal's `phase.didSet` (base lines ~39-71), `reconcile()` (base lines ~701-746), and
`purgeStaleSessionState` (base line ~1622) — confirmed by reading both patches' own hunk headers,
not assumed from the file list alone.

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
   Expect the lane's then-current baseline + 8 (4 original round + 4 fix round 1).
4. **Digest re-pin:** none required.
5. **Commit** with a message that quotes the grant. This agent wrote no approval language and
   none appears on this branch.

---

*Every claim above is labelled. §1, §2a, §2b, §2c, §2d, §2e, §2f, §3, §3b, §5 are verified-in-code
with file:line citations read in this session (fix round 1's included). §4, §8, §9 are
verified-by-execution (mutant runs — six total across both rounds, the two full-suite runs, and
the four `git apply --check` combinations respectively, all in this session). §7 is stated
explicitly as not-yet-checked / hardware-only. The fix is PROPOSED, across both rounds. Nothing
is applied.*
