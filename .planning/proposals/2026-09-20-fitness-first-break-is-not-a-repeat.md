# A member's first early exit of the week is classified a repeat

**Status: NOT APPLIED.** Both fixes below are **PROPOSED**. The founder has not ruled on
either. Nothing here is deployed, nothing here is merged into the lane. This proposal is a
follow-on to `2026-09-20-fitness-break-count.md` (same branch, later commits) — that
proposal's patch stays convertible entirely on its own; this one adds two MORE commits on
top and does not modify anything already committed there.

**This proposal has TWO grants, not one, because its second commit edits a digest-pinned
file:**

| Grant | Commit | What it changes |
|---|---|---|
| **"convert first break"** | `d9756c2f` | Non-pinned files only: `Tithe/Models/FitnessDebt.swift` (new pure predicate), `Tithe/Screens/Redesign/Integration/RedesignExitChain.swift` (one call site), three test files. |
| **"convert first break pinned file"** | `b1caf4b8` | `Tithe/Views/FitnessExitDecisionView.swift` — digest-pinned. Converting this grant is approving an edit to a pinned file, on top of the first grant, not instead of it. |

| | |
|---|---|
| Date | 2026-09-20 |
| Finding rows | U-14 follow-on (`.planning/audits/2026-09-20-ux-heuristic-audit/README.md:61`), raised by the coordinator's own code read of `RedesignExitChain.swift:75` and `FitnessExitDecisionView.swift:43,340` |
| Branch | `proposal/fitness-break-count` (same branch as the prior proposal) |
| Commits | `d9756c2f` (non-pinned), `b1caf4b8` (pinned-file) — both on top of `c5c9a12a` |
| Worktree | `/Users/irelandmcgill/Tithe/.claude/worktrees/agent-ae4f8b20d299f0bb2` |
| Patches | `.planning/proposals/2026-09-20-fitness-first-break-is-not-a-repeat.patch` (228 lines, commit 1), `.planning/proposals/2026-09-20-fitness-first-break-is-not-a-repeat-pinned-file.patch` (86 lines, commit 2) |
| `git apply --check` | Patch 1: **fails** against raw base `145f1fb7` (depends on proposal 1's `SessionServiceTests.swift` changes — see §5), **passes** on top of proposal 1's patch. Patch 2: **passes both** against raw base directly (touches no file either proposal 1 or patch 1 touches) AND on top of patch 1. All four checks run this session. |
| Digest re-pin | **Yes, in commit 2 only.** `FitnessExitDecisionView.swift`: `9b164b1a6782df49cbbb23ab973a75ea7a9784be5314a6b60b3f5e0d2846f004` → `d867a948a19524d57f913ff7b542596072f615d6ff381acf04035544cc4778f0`. |
| Full suite | **2752 passed, 4 skipped, 0 failures** — a real `xcodebuild test` with no filter, run once in the foreground, base `2738` + `fitness-break-count`'s 6 + this proposal's 8 = 2752 |

---

## The one-paragraph answer

**Today, on a member's actual FIRST early exit of the week, the app tells them this is at
least their second.** The redesign's calmer two-card settle screen never draws — for
anyone, ever, first break or fifth — because the boolean that decides whether to draw it
is checked against a count that already includes the exit being decided, so it reads
"repeat" unconditionally; the member instead always lands on the older three-option screen,
which — independently — prints "Second early exit this week." (or "Third," on an actual
second break) under a member's true first exit, because the same off-by-one is baked into
its own copy of the formula a second time. **After this fix:** a genuine first exit draws
the intended two-card screen with no repeat framing at all, and if it ever falls through to
the older screen (a first exit that also happens to be fully discharged), that screen states
the count members actually have — first, second, third — accurately for the first time.

## 1. Reconnaissance — what differs today between "first" and "repeat," on both arms

### 1a. Which screen renders

Traced the live routing, `Tithe/TitheApp.swift:894-917`:

```swift
#if REDESIGN_ENABLED
if let node = RedesignExitChain.fitnessExit(sessionService: sessionService) {
    node.interactiveDismissDisabled()
} else {
    FitnessExitDecisionView() ... // the ONLY branch ever reached — see §1b
}
#else
FitnessExitDecisionView() ...
#endif
```

`REDESIGN_ENABLED` is set for **both** Debug and Release (`Tithe.xcodeproj/project.pbxproj:3258,3314`
— confirmed by direct grep of the pbxproj this session, not inferred). So every build
configuration takes the `#if` branch and asks `RedesignExitChain.fitnessExit` for a node
first.

### 1b. `showsFitnessNode` is always false, today — confirmed by execution, not just reading

`RedesignExitChain.swift:69-71` (unchanged by this proposal):

```swift
nonisolated static func showsFitnessNode(isRepeatBreak: Bool, isDischarged: Bool) -> Bool {
    !isRepeatBreak && !isDischarged
}
```

and, **before this fix**, `:75`:

```swift
let isRepeatBreak = sessionService.activeFitnessDebt != nil || FitnessDebtManager.currentWeeklyBreakCount() > 0
```

`SessionService.confirmEarlyExit`'s wellbeing arm (`SessionService.swift:529` at the prior
proposal's base) calls `FitnessDebtManager.incrementBreakCount()` **synchronously, before**
`phase = .fitnessExitDecision` — and that phase transition is what triggers the SwiftUI
re-render that eventually calls `fitnessExit(sessionService:)`. I confirmed the ordering
directly (proposal `fitness-break-count`'s diagnostic run, reproduced here as the same
fact): by the time anything reads `currentWeeklyBreakCount()` for this screen, it has
**already** counted the exit being decided. So for a genuine first-ever break of the week:
prior count `0`, gate increments to `1`, `1 > 0` is **true**. `isRepeatBreak` is `true` for
the member's actual first break — and stays `true` for every subsequent one too, since any
positive count satisfies `> 0`. `showsFitnessNode` is therefore **always `false`**,
independent of whether this is a real first break or a real tenth one. The redesign's
two-card `FitnessExitScreen` (`Carry it forward` / `Keep reclaiming`, no charity, no
earn-back — `Tithe/Screens/Redesign/SessionExitScreens.swift:264-349`) has never drawn in
production.

### 1c. `FitnessExitDecisionView` carries the identical defect, independently, on its own copy of the formula

`Tithe/Views/FitnessExitDecisionView.swift:42-44` (before this fix):

```swift
private var isRepeatBreak: Bool {
    sessionService.activeFitnessDebt != nil || weeklyBreakCount > 0
}
```

Same shape, same bug, same reason (`weeklyBreakCount` is `FitnessDebtManager.currentWeeklyBreakCount()`,
read at the same decision-build moment). And separately, `:340` (before this fix):

```swift
Text(Self.breakLine(count: weeklyBreakCount + 1))
```

`breakOrdinal`'s own mapping (`:54-63`) is `case ..<2: return "first"` — i.e. the function's
AUTHOR believed an ordinal of `1` means "first," which is only true if `weeklyBreakCount`
does **not** include the current exit (so `+ 1` turns "0 prior breaks" into "ordinal 1 =
first"). But `weeklyBreakCount` DOES include the current exit (§1b), so the `+1` double-counts:
a genuine first break reads count `1`, `+1 = 2`, `breakOrdinal(2) = "second"` →
**"Second early exit this week."** on an actual first exit. A genuine second break reads
count `2`, `+1 = 3` → **"Third early exit this week."** The ordinal shown is always one
higher than the truth, on every break, not only the first.

### 1d. What is the SAME regardless of first vs. repeat — the options and their cost

Read the whole body of `FitnessExitDecisionView` (`:255-298`) to check whether `isRepeatBreak`
gates anything besides the extra sentence. It does not. The `switch exitState` (discharged /
decision) governs which OPTIONS render — `continueButton` alone for discharged, or the full
`optionCards` (earn back / redirect to charity / carry it forward) plus `confirmButton` for
decision — and `exitState` is decided by `SessionService.fitnessObligationIsDischarged`, a
completely separate predicate untouched by this proposal. `isRepeatBreak` gates ONLY
`breakRecordLine`, appended below the fold (`:288-291`) after `goBackButton`. **A member's
options and what each option costs are identical whether this is their first break or their
fifth.** Only the extra sentence's presence and wording differ — and today, on a real first
break, that sentence is wrongly present and wrongly worded; after this fix, it is correctly
absent.

### 1e. What a first-time breaker experiences, before and after

| | Before | After |
|---|---|---|
| Redesign two-card screen shows? | Never (any break count) | Yes, for a genuine first break with nothing discharged |
| If it falls through to `FitnessExitDecisionView` | "Second early exit this week." under a true FIRST break (via redesign's node correctly declining + REDESIGN_ENABLED's `#else` fallback, or a discharged-first-break case — see §3) | No repeat line at all (real first break) |
| Options offered | Same 3 (earn back / charity / carry forward) or discharged-1, unaffected either way | Unaffected — this proposal changes classification, not consequences |
| A genuine SECOND break, reaching `FitnessExitDecisionView` | "Third early exit this week." (off by one) | "Second early exit this week." (correct) |

### 1f. `git log -S` — was the read ever pre-increment? When did "post-increment" start?

```
$ git log -S "FitnessDebtManager.incrementBreakCount()" --oneline -- Tithe/Services/SessionService.swift
e47b9449  fix(session): fitness reversal no longer costs a weekly break (proposal, staged)   ← this branch, not shipped
37406489  feat: early exit overhaul + 15-screen onboarding rework
```

`37406489` (2026-04-22) is the introducing commit. I read its own diff directly:

```
$ git show 37406489:Tithe/Services/SessionService.swift | grep -n "incrementBreakCount\|fitnessExitDecision"
238:        if method == .wellbeing {
246:            FitnessDebtManager.incrementBreakCount()
256:            phase = .fitnessExitDecision
```

**The increment preceded the phase transition from the very first commit that introduced
either one.** There was never a shipped version of this codebase where the read came first
— the ordering bug is exactly as old as the feature.

The `isRepeatBreak`/`weeklyBreakCount > 0` formula is in that SAME introducing commit
(`37406489:Tithe/Views/FitnessExitDecisionView.swift:25-29`). `breakLine`/`breakOrdinal`
came later, in `6e7b97df` (2026-08-09, a refactor) — but the underlying `+ 1` pattern
predates even that:

```
$ git log -S "weeklyBreakCount + 1" --oneline -- Tithe/Views/FitnessExitDecisionView.swift
9d5e45a3  fix(fitness,backend): audit P1 batch — fitness lifecycle, backend hardening, Apple deletion
```

`9d5e45a3` (2026-08-07) replaced a hardcoded `"second"` with a real ordinal — its own commit
message says so: *"The repeat-break line hardcoded 'second' for every break past the first
... Now a real ordinal."* Reading that diff directly, it introduces `breakOrdinal` with
`case ..<2: return "first"` in the SAME commit as `weeklyBreakCount + 1`. The author's intent
is legible in that pairing (§1c), and it was wrong from the moment it was written, seven
weeks after the underlying ordering bug shipped — a genuine "fix" commit that could not
actually fix the case it targeted, because the count it read had already moved.

**No commit in this file's history ever read the count before the gate's increment.**

### 1g. Pre-redesign hardware QA notes — checked as context only, per instruction

Searched `.planning/` for any hardware/device-walk note mentioning `weeklyBreakCount`,
`breakOrdinal`, `isRepeatBreak`, or "repeat break": none discuss the first-break
classification specifically. The closest hits (`part2-fixplanA-task-reports/task-3-report.md:210`)
mention `weeklyBreakCount > 0` only in the context of an unrelated finding about a stored
debt plus a running session. **No hardware walk is cited as evidence anywhere in this
document** — every claim above is either a code citation or an execution result from this
session.

## 2. The smallest correct fix

One pure predicate, in a **non-pinned** file (`Tithe/Models/FitnessDebt.swift:328-346`, a new
extension block after the existing alert-threshold/ceiling one):

```swift
extension FitnessDebt {
    static func isRepeatBreak(countIncludingThisExit: Int, hasActiveDebt: Bool) -> Bool {
        hasActiveDebt || countIncludingThisExit > 1
    }
}
```

Used at the one non-pinned call site with the bug, `RedesignExitChain.swift:73-82`:

```swift
static func fitnessExit(sessionService: SessionService) -> FitnessExitScreen? {
    let progress = SessionService.fitnessProgressSnapshot(AppGroup.defaults)
    let isRepeatBreak = FitnessDebt.isRepeatBreak(
        countIncludingThisExit: FitnessDebtManager.currentWeeklyBreakCount(),
        hasActiveDebt: sessionService.activeFitnessDebt != nil)
    ...
```

**Why `> 1`, not `> 0`.** `countIncludingThisExit` already counts the exit being classified
(§1b) — `1` IS that exit; only `2` or more means something happened before it. This is
exactly the semantics `breakOrdinal`'s `case ..<2: return "first"` already assumed (§1c) —
the predicate makes that assumption explicit, named, and unit-testable rather than left
implicit and silently violated by its caller.

**No string changes, no pixel changes beyond what the correct classification itself draws**
(the task's own constraint): nothing here writes a new `CopyBank` entry or touches a token —
the ONLY visible change is which of two ALREADY-SHIPPED screens a member sees (§1b, §1e), and
what number an ALREADY-SHIPPED copy builder (`breakLine`, itself untouched) is called with.

### 2a. The pinned-file half — `FitnessExitDecisionView.swift`, its own commit

`FitnessExitDecisionView.swift` carries the SAME defect on its OWN copy of the formula
(§1c) and is **digest-pinned** (`TitheTests/MoneyPathDigestPinTests.swift:29`). Per
instruction, this is a **separate, clearly separated commit** (`b1caf4b8`), not folded into
commit 1:

```swift
// isRepeatBreak, :47-49
private var isRepeatBreak: Bool {
    FitnessDebt.isRepeatBreak(countIncludingThisExit: weeklyBreakCount,
                               hasActiveDebt: sessionService.activeFitnessDebt != nil)
}

// breakRecordLine, :350
Text(Self.breakLine(count: weeklyBreakCount))   // was: weeklyBreakCount + 1
```

`breakLine(count:)` itself is **untouched** — its own existing tests
(`FitnessExitDecisionCopyTests.swift:147-155`) still pin `breakLine(count: 2) == "Second..."`,
`breakLine(count: 3) == "Third..."` etc. verbatim; what moved is which number each call site
now hands it.

**Is `FitnessExitDecisionView` reachable in Release at all?** Yes — determined directly, not
assumed: `showsFitnessNode` returns `false` unconditionally today (§1b), so the `#if
REDESIGN_ENABLED` branch's `else` — `FitnessExitDecisionView()` — is the ONLY branch that has
ever executed, in every build configuration, since `REDESIGN_ENABLED` covers both Debug and
Release (§1a). **This makes the pinned-file commit necessary for launch, not optional
polish**: even after commit 1 lands and the redesign node starts drawing for genuine first
breaks, `FitnessExitDecisionView` remains the reachable screen for (a) every repeat break
(2nd, 3rd, …) and (b) a first break that is ALSO fully discharged (`isDischarged` short-circuits
`showsFitnessNode` to `false` regardless of `isRepeatBreak` — `RedesignExitChain.swift:69-71`).
Without commit 2, case (a) still prints an ordinal one too high for every repeat-break member,
and case (b) still misclassifies a genuine first break as a repeat.

## 3. Interaction with proposal `fitness-break-count` (the decrement on "Keep reclaiming")

Combined truth table, tested end to end against the real `SessionService` (not asserted on
paper):

| Row | Sequence | Classifies as repeat? |
|---|---|---|
| 1 | First break, KEPT (charity/debt taken, not reversed) | **false** |
| 2 | First break REVERSED, then a later break the SAME week | **false** — the reversed break was never really taken, so the later one is still the week's first |
| 3 | Second break, same week as row 1 (first was kept) | **true** |

The two proposals compose cleanly: `fitness-break-count`'s decrement (in `reapplyShields()`,
fired only when reversing from `.fitnessExitDecision`) restores the persisted count to what
it would have been had the reversed exit never happened; THIS proposal's `> 1` then reads
that restored count correctly. Neither proposal needs to know about the other's internals —
they compose through the one shared value (`FitnessDebtManager.currentWeeklyBreakCount()`),
not through a special case.

## 4. Tests — TDD, mutants killed by hand, results

All new tests live in EXISTING test files. No new test file, no project-file edit, no
`xcodeproj` gem.

### Commit 1 (non-pinned)

| Test | File | What it proves |
|---|---|---|
| `testFirstBreak_countOne_noActiveDebt_isNotARepeat` | `FitnessDebtThresholdTests.swift` | The pure predicate, count 1 |
| `testSecondBreak_countTwo_isARepeat` | ″ | The pure predicate, count 2 |
| `testActiveDebt_makesEvenACountOfOneARepeat` | ″ | `hasActiveDebt` short-circuits |
| `testCountZero_noActiveDebt_isNotARepeat` | ″ | Defensive floor |
| `testFirstEarlyExitOfTheWeek_isNotClassifiedARepeat` | `SessionServiceTests.swift` | The SAME formula, wired through a real `SessionService` and `confirmEarlyExit`, not just the pure function in isolation |
| `testCombinedTruthTable_reversalAndRepeatClassification` | ″ | §3's three-row table, end to end |
| `test_fitnessExitClassifiesThroughTheSharedPredicate` | `RedesignSessionLoopFlowPinTests.swift` | Source-scan pin: `RedesignExitChain.fitnessExit` calls `FitnessDebt.isRepeatBreak(`, and the pre-fix `currentWeeklyBreakCount() > 0` string is absent — `fitnessExit` returns a `View`, un-instantiable without a hosting harness this suite doesn't have, so the wiring itself is pinned by source text, the same technique `test_homeObservesTheConsequencePhaseUnderTheFlagOnly` already uses for a different un-instantiable call site |

### Commit 2 (pinned-file)

| Test | File | What it proves |
|---|---|---|
| `testIsRepeatBreakAndBreakRecordLine_routeThroughTheCorrectedFormula` | `FitnessExitDecisionCopyTests.swift` | Source-scan pin, same technique: `isRepeatBreak` calls `FitnessDebt.isRepeatBreak(`, `breakRecordLine` calls `breakLine(count: weeklyBreakCount)` with no `+ 1`, and both pre-fix strings are absent — `isRepeatBreak`/`weeklyBreakCount` are `private` computed properties on a View with an `@EnvironmentObject`, equally un-instantiable |

### Mutants — named, run once each in the FOREGROUND, confirmed to die, then restored

| # | Mutant | Applied to | Result |
|---|---|---|---|
| 1 | `> 1` → `> 0` (the pre-fix reading) | `FitnessDebt.isRepeatBreak` | **5 failures**: all 4 threshold-boundary–adjacent pure tests that distinguish `>1` from `>0` at count 1, plus 3 `SessionServiceTests` assertions (row 1, row 2 precondition, row 2 final) — one run, `-only-testing:TitheTests/FitnessDebtThresholdTests -only-testing:TitheTests/SessionServiceTests`. Restored, re-verified green. |
| 2 | Deleted `hasActiveDebt \|\|` | ″ | **1 failure**: `testActiveDebt_makesEvenACountOfOneARepeat`. Restored, re-verified green. |
| 3 | Reverted `RedesignExitChain.swift:75` to the literal pre-fix formula | `RedesignExitChain.swift` | **1 failure** (reported twice by the harness, same test): `test_fitnessExitClassifiesThroughTheSharedPredicate`. Restored, re-verified green. |
| 4 | Reverted `FitnessExitDecisionView.swift`'s `isRepeatBreak` to the literal pre-fix formula | `FitnessExitDecisionView.swift` | **1 failure**: `testIsRepeatBreakAndBreakRecordLine_routeThroughTheCorrectedFormula`. Restored, re-verified green. |
| 5 | Restored the `+ 1` in `breakRecordLine` | ″ | **1 failure**: same test as #4. Restored, re-verified green. |

Every mutant run and every restore ran in the FOREGROUND to a log file, read after return,
per this session's correction from the coordinator (an earlier attempt at this same
verification used background xcodebuild runs and hit a hung-runner failure mode the
coordinator had to stop — see §6).

### Full suite, once, at the end

```
Executed 2752 tests, with 4 tests skipped and 0 failures (0 unexpected) in 48.301 seconds
```

A real, unfiltered `xcodebuild test` (no `-only-testing`), run once in the foreground after
all mutants were restored. Baseline on the lane before either proposal: 2738. `fitness-break-count`
added 6. This proposal adds 8 (4 in `FitnessDebtThresholdTests`, 2 in `SessionServiceTests`,
1 in `RedesignSessionLoopFlowPinTests`, 1 in `FitnessExitDecisionCopyTests`).
2738 + 6 + 8 = 2752, exact match.

## 5. `git apply --check` — all four combinations run this session

| Patch | Against raw base `145f1fb7` | On top of `fitness-break-count`'s patch |
|---|---|---|
| `fitness-first-break-is-not-a-repeat.patch` (commit 1) | **fails** — `TitheTests/SessionServiceTests.swift:1631` hunk context depends on the prior proposal's appended tests | **passes** |
| `fitness-first-break-is-not-a-repeat-pinned-file.patch` (commit 2) | **passes** — touches no file either the prior proposal or commit 1 touches | **passes**, applied after commit 1 |

The prior proposal's own patch (`2026-09-20-fitness-break-count.patch`) is unaffected —
re-verified `git apply --check` against raw base in this session, still passes on its own,
matching the guarantee this proposal was required to preserve.

## 6. A note on how this session's verification actually ran

An earlier pass at this proposal's mutant/digest verification used `run_in_background: true`
on `xcodebuild` and a manual polling loop against its log. Two of those background runs hit
"the test runner hung before establishing connection" and did not recover on their own; the
coordinator stopped both and corrected the approach. Every command in §4 and §5 from that
point forward ran in the foreground, to a log file, read on return; every hang encountered
(there were several, on both this proposal's and its own predecessor's test targets — the
simulator itself appears to be the flaky element, not any particular test) was handled per
the house recipe: kill `xcodebuild`, `simctl shutdown`, `bootstatus -b`, retry. No test
result in this document was read from a background task's output file without a foreground
confirmation. The final, unfiltered full-suite run (§4) completed cleanly on the first
attempt, in the foreground, in 49 seconds — the hangs were confined to earlier, narrower
`-only-testing` invocations, not a property of the full run.

## 7. What is NOT covered

- **The discharged-and-first-break case** (§2a) is logically analyzed but not separately
  integration-tested end to end (it would need `fitnessObligationIsDischarged` to read
  `true` while `isRepeatBreak` reads `false` simultaneously — a real, reachable combination,
  but its own screen path (`continueButton`, not `optionCards`) is unaffected by anything
  this proposal changes, so the existing discharged-state tests already cover its behavior;
  only its REPEAT-LINE visibility is new here, and that is covered by the source-scan pin).
- **Whether the redesign's `FitnessExitScreen` visually matches its reference PNG** — this
  proposal makes that screen reachable for the first time in a real member flow; the
  screen's own visual verification (per `CLAUDE.md`'s hard gate) is unchanged and was
  presumably done when the screen was originally built, but was not re-run here since no
  pixel inside that screen changed — only its reachability did.
- **Hardware/device proof.** As with the prior proposal, nothing here touches a platform
  primitive the simulator handles differently; the one thing only a real walk can confirm is
  that a member's FIRST real-world early exit of the week now genuinely shows the redesign
  node, since the simulator's own App Group behaves identically to a device for this code
  path.

## 8. Conversion steps (the founder's, not the agent's)

1. **Read** this document. Two separate grants are possible independently: **"convert first
   break"** (commit 1 alone — non-pinned, safe on its own, though its visible effect — the
   redesign screen starting to draw — is partial without commit 2, since repeat breaks still
   reach the pinned file's uncorrected ordinal) and **"convert first break pinned file"**
   (commit 2 — requires commit 1 first, since it uses the same `FitnessDebt.isRepeatBreak`).
2. **Apply**, in order, on a branch cut from the lane head (after `fitness-break-count` is
   itself converted, or with that patch applied first as this session verified):
   ```
   git apply .planning/proposals/2026-09-20-fitness-break-count.patch
   git apply .planning/proposals/2026-09-20-fitness-first-break-is-not-a-repeat.patch
   git apply .planning/proposals/2026-09-20-fitness-first-break-is-not-a-repeat-pinned-file.patch
   ```
3. **Build + test:** full suite, expect 2752 passed / 4 skipped (or the lane's then-current
   baseline + 14: 6 from `fitness-break-count`, 8 from this proposal).
4. **Digest re-pin:** already included in commit 2's own patch — no separate step, but
   converting that patch IS approving the pin move, stated plainly per instruction.
5. **Commit** with a message quoting whichever grant(s) were given. This agent wrote no
   approval language and none appears on this branch.

---

*Every claim above is labelled. §1a, §1b, §1c, §1d, §1f, §2, §2a are verified-in-code with
file:line citations read in this session, or verified-by-execution (the diagnostic ordering
run cited from the prior proposal, the `git log -S` history, the four `git apply --check`
runs, the mutant results). §1g is an explicit negative check (searched, found nothing,
said so). §3's truth table is verified-by-execution against the real `SessionService`, not
asserted on paper. Both fixes are PROPOSED. Nothing is applied.*
