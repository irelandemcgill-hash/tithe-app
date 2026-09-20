# U-14 / B-5 — a reversed fitness exit still costs a weekly break

**Status: NOT APPLIED.** The fix below is **PROPOSED**. The founder has not ruled on it.
Nothing here is deployed, nothing here is merged into the lane, and no money moved or was
simulated at any point. Fitness is a non-money path (native units only), but this is still a
session-engine change and is staged as a proposal per the money-path-adjacent instruction that
sent this work to a worktree.

| | |
|---|---|
| Date | 2026-09-20 |
| Finding rows | U-14, `.planning/audits/2026-09-20-ux-heuristic-audit/README.md:61`; B-5, `evaluators/findings-B.md:19` |
| Branch | `proposal/fitness-break-count` @ `e47b9449` (from lane head `145f1fb7`) |
| Worktree | `/Users/irelandmcgill/Tithe/.claude/worktrees/agent-ae4f8b20d299f0bb2` |
| Patch | `.planning/proposals/2026-09-20-fitness-break-count.patch` (263 lines) |
| Files changed | `Tithe/Services/SessionService.swift`, `TitheTests/SessionServiceTests.swift` only |
| `git apply --check` | **passes** against a clean checkout of `145f1fb7` (verified this session) |
| Digest re-pin needed | **No.** `FitnessExitDecisionView.swift` (digest-pinned) is untouched; `SessionService.swift` is not in the pin table. |
| Full suite | **2744 passed, 4 skipped, 0 failures** (baseline 2738 + 6 new tests) |
| The grant this proposal asks for | **"convert fitness break count"** |

---

## 1. The defect, in the code — verified

`Tithe/Services/SessionService.swift:517-549` (`confirmEarlyExit`, wellbeing arm, lines as of
base `145f1fb7`):

```swift
if method == .wellbeing {
    deferredFitnessSession = session
    shieldService.clearShields()
    AppGroup.defaults.set(false, forKey: AppGroup.Keys.sessionIsActive)
    AppGroup.defaults.removeObject(forKey: AppGroup.Keys.earlyExitRequested)

    // Increment weekly break count for repeat-break detection
    FitnessDebtManager.incrementBreakCount()          // :529
    ...
    phase = .fitnessExitDecision
    startFitnessProgressRefreshForDecision()
}
```

The increment fires the instant shields drop — before the member has chosen anything on the
settle screen (`.fitnessExitDecision`). `FitnessDebtManager` (`Tithe/Views/FitnessExitDecisionView.swift:601-634`,
a **digest-pinned** file) has exactly one writer, `incrementBreakCount()`
(`:630-634`), and no decrement anywhere:

```
$ grep -rn "incrementBreakCount\|decrementBreakCount" Tithe/
Tithe/Services/SessionService.swift:529:  FitnessDebtManager.incrementBreakCount()
Tithe/Views/FitnessExitDecisionView.swift:630:  static func incrementBreakCount() {
```

Reversing on the settle screen — "Keep reclaiming" (redesign) or "Go back" (pre-redesign) —
routes to `reapplyShields()` (`SessionService.swift:817-` as of base), which restores shields and
resumes the session, but never touched the break count. **Confirmed.**

## 2. Reconnaissance — every reader, every writer, every terminal, done before any edit

### 2a. The two "outcomes that actually END a Fitness session early"

Traced every branch off `.fitnessExitDecision`:

| Method | What it does | Ends the session now? | Break count today |
|---|---|---|---|
| `chooseFitnessDebt()` (`:1266-1298` post-fix line numbers) | Mints a `FitnessDebt`, clears shields, `phase = .earlyExit` | **Yes** | Counted (at the gate) |
| `chooseFitnessCharity()` (`:963-992` post-fix line numbers) | Triggers `.cause` consequence, clears shields, `phase = .earlyExit` | **Yes** | Counted (at the gate) |
| `chooseFitnessEarnBack()` (`:1374-` post-fix line numbers) | Re-blocks apps, `phase = .fitnessConsequenceActive` — a **continuation**, not a terminal exit | **No** — resolves later via `enterFitnessConsequenceCompleted`/`enterFitnessConsequenceExpired` | Counted (at the gate); unaffected by this fix either way, see §2e |
| `reapplyShields()` from `.fitnessExitDecision` | Resumes `.active` | **No — this is the reversal** | Today: wrongly counted. Fixed here. |

Each of `chooseFitnessDebt`/`chooseFitnessCharity` runs **exactly once** per early exit: both are
gated `guard phase == .fitnessExitDecision else { return }`, and each transitions the phase away
from `.fitnessExitDecision` on its one success path (early guards that clear out for "no goal" /
"already discharged" also leave `.fitnessExitDecision` via `phase = .earlyExit`, so no double-fire
is reachable).

### 2b. Every reader of the break count, and what it decides

| Reader | File:line | Decides |
|---|---|---|
| `RedesignExitChain.fitnessExit(sessionService:)` | `Tithe/Screens/Redesign/Integration/RedesignExitChain.swift:75` — `let isRepeatBreak = sessionService.activeFitnessDebt != nil \|\| FitnessDebtManager.currentWeeklyBreakCount() > 0` | Whether the redesign's two-card settle screen shows at all (`showsFitnessNode`, `:69-71`) |
| `FitnessExitDecisionView.isRepeatBreak` | `Tithe/Views/FitnessExitDecisionView.swift:42-44` — identical formula | Whether `breakRecordLine` ("Nth early exit this week.") renders (`:288-291`) |
| `FitnessExitDecisionView.breakRecordLine` | `:339-345`, `Self.breakLine(count: weeklyBreakCount + 1)` | The ordinal word shown |
| `chooseFitnessDebt` | `:1271` (post-fix), `weeklyBreakCount: FitnessDebtManager.currentWeeklyBreakCount()` | The count stamped onto the minted `FitnessDebt` record (informational only — not read by `isPastCeiling` or any threshold logic; verified by grep against `Tithe/Models/FitnessDebt.swift`) |

**Neither `RedesignExitChain.swift` nor `FitnessExitDecisionView.swift` is in this proposal's edit
surface** (the task scoped edits to `SessionService.swift`, and `FitnessExitDecisionView.swift`
"only if unavoidable" — it turned out to be avoidable). That constraint is what decided the whole
design; see §3.

### 2c. Which direction the classification reads — determined by a run, not a guess

The task asked whether `RedesignExitChain.fitnessExit`'s read happens before or after the current
exit is counted. I wrote a temporary diagnostic assertion into `SessionServiceTests.swift`,
ran it, and deleted it before finalizing this patch (its result is reproduced here rather than
re-run, since it verified base behaviour that this proposal does not change):

```swift
service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
service.requestEarlyExit()
XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 0)   // before confirmEarlyExit: PASSED
service.confirmEarlyExit()
XCTAssertEqual(service.phase, .fitnessExitDecision)               // PASSED
XCTAssertEqual(FitnessDebtManager.currentWeeklyBreakCount(), 1)   // after confirmEarlyExit: PASSED
```

**Confirmed by execution: the read is AFTER.** `confirmEarlyExit` runs synchronously; by the time
`phase = .fitnessExitDecision` triggers a re-render and `RedesignExitChain.fitnessExit` (or
`FitnessExitDecisionView`) builds the screen, the App Group already reflects THIS exit's
increment. This is the crux the task flagged: **literally moving the increment from the gate to
`chooseFitnessDebt`/`chooseFitnessCharity` would change what those two screens display for the
CURRENT exit, for every member, not only the ones who reverse** — because the classification read
would then happen BEFORE any increment, not after.

### 2d. A second, independent finding this reconnaissance surfaced — NOT fixed here

Because the read is always AFTER the gate's own increment, and the boolean is `count > 0`, the
formula is **always true the instant any break has happened this week — including the member's
literal first break ever**: `0 (prior) + 1 (this exit, already counted) = 1 > 0`. So, as shipped
today (unrelated to reversal, unrelated to this fix):

- `RedesignExitChain.showsFitnessNode` is **always false** — the redesign's two-card fitness
  settle screen never renders in production, for any break, first or repeat. It always falls back
  to the pre-redesign `FitnessExitDecisionView` (FD-36's stated fallback behaviour, but for every
  case rather than the "repeat or discharged" cases the code comment names).
- `FitnessExitDecisionView.breakRecordLine` renders on a member's actual **first** break of the
  week, reading `breakLine(count: 1 + 1) = "Second early exit this week."` — a false statement to
  a first-time member.

This is **verified-in-code and verified-by-execution** (the same diagnostic run above), but it is
a pre-existing, independent classification bug — not caused by, and not fixed by, this patch. It
is called out here because the task asked me to design around exactly this read, and because
fixing it would require editing `RedesignExitChain.swift` and/or `FitnessExitDecisionView.swift`
(the digest-pinned file), both outside this proposal's authorized edit surface. **Raised as a
separate finding for the founder, not touched.**

### 2e. `chooseFitnessEarnBack` — deliberately unchanged

Earn-back is a continuation (shields re-apply, `phase = .fitnessConsequenceActive`), not one of
the "outcomes that actually END a Fitness session early" the task named. Nothing about its
increment timing changes: the gate still counts the break the moment earn-back is chosen (same as
today), and nothing decrements it later regardless of whether the earn-back succeeds
(`enterFitnessConsequenceCompleted`) or expires (`enterFitnessConsequenceExpired`). This matches
today's behaviour exactly for that route and needed no code change.

### 2f. The pre-redesign (`#else`) arm — confirmed to share the exact same defect, and the exact same fix

`FitnessExitDecisionView.goBackButton` (`:571-586`) calls `sessionService.reapplyShields()` — the
identical call the redesign's "Keep reclaiming" card makes
(`RedesignExitChain.swift`'s `continueAction`, `case .keepReclaiming: sessionService.reapplyShields()`).
Both UI flavours share the one service method, so the fix (which lives inside `reapplyShields()`)
covers both without touching either view file.

### 2g. Persisted App Group state and the relaunch window

`AppGroup.Keys.weeklyFitnessBreakCount` / `weeklyBreakCountResetDate` are real, persisted
`UserDefaults(suiteName:)` keys — they survive a process relaunch. `reconcile()`
(`SessionService.swift:655-740`) is the only re-entry path after a relaunch, and its guard is
`phase == .idle || phase.isRunningFocusSession` (`SessionPhase.swift:98-107`) — `.fitnessExitDecision`
is `isRunningFocusSession == false`, so a relaunch mid-decision resurrects the session as
`.active` (via the `scheduledEnd > now` branch) rather than re-entering the decision. `reconcile()`
never calls `confirmEarlyExit`, and `confirmEarlyExit`'s own guard (`phase == .earlyExitPending`)
refuses a resurrected `.active`/`.idle` phase. **No double-count is reachable from a relaunch**,
confirmed by test (§4, Behaviour 5) rather than assumed.

## 3. The fix actually shipped — decrement on reversal, not move-the-increment

Given §2c and §2d, and given the edit surface was `SessionService.swift` (freely) and
`FitnessExitDecisionView.swift` ("only if unavoidable" — I found it avoidable), the design that
satisfies every constraint at once is:

- **Leave the gate's increment exactly where it is** (`confirmEarlyExit`, unchanged — zero lines
  touched there). Every classification read at decision-build time — in both UI flavours, in
  files this proposal does not edit — sees **bit-for-bit the same number it sees today**, for
  every member, reversed or not. This is not "preserved by a compensating formula"; it is
  preserved because nothing about the read's timing or inputs changed at all.
- **Add the one thing that was actually missing: the undo.** `reapplyShields()` now captures
  `phase == .fitnessExitDecision` before anything else runs, and — only when true — subtracts one
  from the persisted count, floored at zero and routed through
  `FitnessDebtManager.currentWeeklyBreakCount()` (not a raw key read) so a week-boundary rollover
  between the gate and the reversal can't resurrect a counter the boundary already zeroed.

```swift
// SessionService.swift, new — SessionService.swift:816-848 (post-fix)
static func fitnessBreakCountDelta(reversedFromFitnessExitDecision: Bool) -> Int {
    reversedFromFitnessExitDecision ? -1 : 0
}

private func applyFitnessBreakCountDelta(_ delta: Int) {
    guard delta != 0 else { return }
    let defaults = AppGroup.defaults
    let current = FitnessDebtManager.currentWeeklyBreakCount()
    defaults.set(max(0, current + delta), forKey: AppGroup.Keys.weeklyFitnessBreakCount)
}

func reapplyShields() {
    let wasFitnessExitDecision = (phase == .fitnessExitDecision)
    deferredFitnessSession = nil
    deferredEarlyExitSession = nil
    if wasFitnessExitDecision {
        applyFitnessBreakCountDelta(Self.fitnessBreakCountDelta(reversedFromFitnessExitDecision: true))
    }
    // ...unchanged from here down...
}
```

The decrement is applied **before** the shield-restore success/failure branching, deliberately:
a member who reverses gets no consequence on any of `reapplyShields()`'s outcomes (resumed
session, or — on a double shield-restore failure — a clean `.earlyExit` with **no** consequence
dispatched), so none of those outcomes should carry a break either.

**Why this is smaller than "move the increment," not just different.** It is a net +2 small
functions and +1 guarded line, zero changes to the gate, zero changes to either classification
file, zero risk of silently re-deriving a number two other files already trust.

**No schema change, no change to any consequence amount.** The only thing this patch changes is
an internal weekly counter's arithmetic on one branch (reversal). Fitness carries native units
only (steps/calories/minutes/workouts) per the design law; nothing here touches an amount, a
goal, or a threshold.

## 4. Tests — TDD, mutants killed by hand, results

All six new tests live in the existing file `TitheTests/SessionServiceTests.swift` (no new test
file, no project-file edit, no `xcodeproj` gem). Each stateful test clears and restores its own
App Group keys (`resetFitnessBreakCountKeys()`, called at start and via `defer` at the end —
required because `AppGroup.defaults` is a real, shared `UserDefaults` suite across the whole test
process; an earlier version of this patch leaked `selectedMethod = wellbeing` into an unrelated
test and was caught by running the full file, not assumed clean).

| Behaviour | Test | Result |
|---|---|---|
| Pure function, both branches | `testFitnessBreakCountDelta_pureFunction` | pass |
| Reverse → count unchanged | `testFitnessBreakCount_reversing_leavesCountUnchanged` | pass |
| Take debt → +1 once | `testFitnessBreakCount_takingDebt_countsExactlyOnce` | pass |
| Take charity → +1 once | `testFitnessBreakCount_takingCharity_countsExactlyOnce` | pass |
| Two early exits in a week → second still classified a repeat, exactly as today | `testFitnessBreakCount_secondEarlyExitSameWeek_classifiesARepeatExactlyAsToday` | pass |
| Relaunch between gate and choice → no double count | `testFitnessBreakCount_relaunchBetweenGateAndChoice_doesNotDoubleCount` | pass |

`SessionServiceTests` alone: **60 tests, 0 failures** (54 pre-existing + 6 new).

### Mutants — named, run once each, confirmed to die, then restored

| # | Mutant | Applied to | Result |
|---|---|---|---|
| 1 | `reversedFromFitnessExitDecision ? -1 : 0` → `? 0 : -1` (swap the ternary) | `fitnessBreakCountDelta` | **3 assertions failed**: both `testFitnessBreakCountDelta_pureFunction` lines, plus `testFitnessBreakCount_reversing_leavesCountUnchanged` (count stayed 1 instead of returning to 0). Restored, re-verified green. |
| 2 | Deleted the `if wasFitnessExitDecision { applyFitnessBreakCountDelta(...) }` block | `reapplyShields()` | **1 failure**: `testFitnessBreakCount_reversing_leavesCountUnchanged` (count stayed 1 — this is the pre-fix bug, reproduced). Restored, re-verified green. |
| 3 | Added `FitnessDebtManager.incrementBreakCount()` at the top of `chooseFitnessDebt()` — the literal "move the increment here" reading of the original task framing | `chooseFitnessDebt()` | **1 failure**: `testFitnessBreakCount_takingDebt_countsExactlyOnce` (count became 2, proving this reading double-counts). Restored, re-verified green. |

All three hand-run against a local edit in this worktree, one at a time, each restored to the
committed patch before the next. Not committed at any point.

### Full suite, once, at the end

```
Executed 2744 tests, with 4 tests skipped and 0 failures (0 unexpected) in 44.931 seconds
```

Baseline on the lane: **2738 passed, 4 skipped**. 2738 + 6 new = 2744. Exact match.

### A hung runner, handled per house instruction

The first full-suite attempt hit "The test runner hung before establishing connection." Per this
task's own instruction: killed `xcodebuild`, `xcrun simctl shutdown` + `bootstatus -b` on
`E8ABAB3C-B453-4E75-99E2-B8084043B39E`, retried. The retry built and ran clean to the result above
— no code change was involved in the hang or its resolution.

## 5. Digests

`TitheTests/MoneyPathDigestPinTests.swift:22-33` pins eleven files. `FitnessExitDecisionView.swift`
is one of them (`:29`); it is **untouched by this patch** — `git diff --name-only 145f1fb7..HEAD --
Tithe TitheTests` returns exactly `Tithe/Services/SessionService.swift` and
`TitheTests/SessionServiceTests.swift`. `SessionService.swift` is **not** in the pin table. The
full suite run in §4 includes `test_everyMoneyPathFileMatchesItsPinnedDigest` and it passed, which
is the tripwire confirming no pinned file moved. **No digest re-pin required, none included.**

## 6. What is NOT covered

- **§2d's classification bug** (the redesign fitness settle screen never renders; the pre-redesign
  screen misnames a member's first break as their second) — verified, not fixed, needs a founder
  decision on whether/how to touch `RedesignExitChain.swift` and/or the digest-pinned
  `FitnessExitDecisionView.swift`.
- **`chooseFitnessEarnBack`** is untested by this patch's new tests (§2e) because nothing about it
  changed; its existing test coverage (`testEarnBack_refusesToLock_whenHealthReadsAreUnverified`,
  `testReconcile_duringFitnessEarnBack_leavesTheConsequencePhaseAlone`) is unaffected and still
  passes in the full-suite run.
- **The week-rollover floor** in `applyFitnessBreakCountDelta` (`max(0, current + delta)`) is
  defensive and not independently tested — it can only matter if a week boundary rolls over in
  the few-second gap between the gate and a reversal, which the existing app has no mechanism to
  make happen faster than real time.
- **The `FitnessDebt.weeklyBreakCount` field** stamped by `chooseFitnessDebt` — confirmed by grep
  (`Tithe/Models/FitnessDebt.swift`) to be informational only, not read by `isPastCeiling` or any
  threshold logic — is unaffected either way and was not a target of this fix.

## 7. What only hardware can prove

Nothing here touches HealthKit, DeviceActivity, or the shield extension's own state — the App
Group read/write this patch adds is the same primitive (`UserDefaults(suiteName:)`) every other
line in `FitnessDebtManager` already uses, on the simulator and on device identically. The one
thing simulator testing cannot show is the **member's actual felt experience** of the fix: does
"Keep reclaiming" read, in the moment, like it genuinely cost nothing — the walk would be to take
a real break, reverse it, take a second real break the same week, and confirm the settle screen
does not call it a repeat.

## 8. Conversion steps (the founder's, not the agent's)

1. **Read** this document and grant or withhold: *"convert fitness break count."*
2. **Apply** on a branch cut from the lane head:
   ```
   git checkout -b <branch> redesign-2026-09
   git apply .planning/proposals/2026-09-20-fitness-break-count.patch
   ```
   `git apply --check` has been run against a clean checkout of `145f1fb7` (the lane head at the
   time this proposal was cut) and passes.
3. **Build + test:**
   ```
   export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
   xcodebuild test -scheme Tithe \
     -destination 'platform=iOS Simulator,id=<lane sim>' \
     -derivedDataPath <lane DerivedData>
   ```
   Expect 2744 passed, 4 skipped (or the lane's then-current baseline + 6).
4. **Digest re-pin: none required.**
5. **Commit** with a message that quotes the grant. This agent wrote no approval language and
   none appears on this branch.
6. §2d (the classification bug) is a **separate** decision — not part of this grant.

---

*Every claim above is labelled. §1, §2a, §2b, §2e, §2f, §2g, §5 are verified-in-code with file:line
citations read in this session. §2c and §2d are verified-by-execution (a diagnostic assertion run
and deleted, and the full-suite run respectively). §4's mutant results were run by hand in this
worktree, one at a time, each restored before the next, and the final committed state was
re-verified green. The fix is PROPOSED. Nothing is applied.*
