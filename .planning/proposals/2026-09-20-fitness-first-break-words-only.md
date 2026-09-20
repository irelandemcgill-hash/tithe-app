# A first break reads as the first — words only, no reclassification

**Status: NOT APPLIED.** The fix below is **PROPOSED**. The founder has not ruled on it.
Nothing here is deployed, nothing here is merged into any lane, and no money moved or was
simulated at any point.

**MUTUALLY EXCLUSIVE, read this first.** `Tithe/Views/FitnessExitDecisionView.swift` is
digest-pinned, and exactly one fix to its ordinal defect can be converted:

- **This proposal** — words only. `isRepeatBreak`'s `> 0` is left exactly as it is. Every
  break, first or repeat, still classifies as a repeat; the redesign's two-card settle screen
  still never draws (today's behaviour, preserved on purpose); only the NUMBER the existing
  repeat-line states changes.
- **The existing, also-unconverted**
  `.planning/proposals/2026-09-20-fitness-first-break-is-not-a-repeat.md` +
  `...-pinned-file.patch` — fixes the classification too (a new `FitnessDebt.isRepeatBreak`
  predicate, `> 1` not `> 0`), which additionally makes the redesign's two-card screen draw for
  a genuine first break for the first time ever in production, and REMOVES "Move to unlock now"
  from that member's options (FD-139's dated correction covers exactly this).

If the founder wants the classification fix, convert that proposal, not this one. **This
proposal exists for the case where "Move to unlock now" stays on a first break** — i.e. the
classification is not touched, and only the misleading ordinal is corrected.

| | |
|---|---|
| Date | 2026-09-20 |
| Finding | `Tithe/Views/FitnessExitDecisionView.swift:340` (pre-fix) drew `Self.breakLine(count: weeklyBreakCount + 1)`, double-counting the exit `confirmEarlyExit`'s gate had already counted; same defect independently identified in FD-139 and in `2026-09-20-fitness-first-break-is-not-a-repeat.md` §1c |
| Branch | `proposal/fitness-exit-followups` @ `9f7b25f0` (on top of `f305f17c`, from base `023fbc59`) |
| Worktree | `/Users/irelandmcgill/Tithe/.claude/worktrees/agent-af22703960d7803e1` |
| Patch | `.planning/proposals/2026-09-20-fitness-first-break-words-only.patch` (84 lines) |
| Files changed | `Tithe/Views/FitnessExitDecisionView.swift` (digest-pinned), `TitheTests/FitnessExitDecisionCopyTests.swift`, `TitheTests/MoneyPathDigestPinTests.swift` |
| `git apply --check` | **passes** against a clean export of `023fbc59`, alone, with no other patch present (verified this session, plain directory) |
| Digest re-pin | **Yes, in this same commit.** `Tithe/Views/FitnessExitDecisionView.swift`: `9b164b1a6782df49cbbb23ab973a75ea7a9784be5314a6b60b3f5e0d2846f004` → `33e8b28edd90de76e3bb52c56dfeedf6b66e671df80f956fe713df0043d4b5c3`. Recomputed with `shasum -a 256` — see §5. |
| Full suite | **2744 passed, 4 skipped, 0 failures** (run together with the sibling `settle-survives-a-kill` commit present — base 2738 + that proposal's 4 + this proposal's 2 = 2744; see that doc's §8) |
| The grant this proposal asks for | **"convert first break words only"** |

---

## 1. The defect, in the code — verified

`Tithe/Views/FitnessExitDecisionView.swift` (base `023fbc59`):

```swift
private var isRepeatBreak: Bool {                                          // :42-44
    sessionService.activeFitnessDebt != nil || weeklyBreakCount > 0
}
private var weeklyBreakCount: Int {                                        // :46-48
    FitnessDebtManager.currentWeeklyBreakCount()
}
static func breakOrdinal(_ n: Int) -> String {                             // :54-63
    switch n {
    case ..<2: return "first"
    case 2:    return "second"
    ...
    }
}
static func breakLine(count: Int) -> String {                              // :87-90
    let ordinal = breakOrdinal(count)
    return "\(ordinal.prefix(1).uppercased())\(ordinal.dropFirst()) early exit this week."
}
...
if isRepeatBreak {                                                          // :288
    Spacer().frame(height: 32)
    breakRecordLine
}
...
private var breakRecordLine: some View {                                   // :339-341 (pre-fix)
    Text(Self.breakLine(count: weeklyBreakCount + 1))
    ...
```

`SessionService.confirmEarlyExit`'s wellbeing arm calls `FitnessDebtManager
.incrementBreakCount()` (`:541`, unchanged by this proposal) BEFORE setting `phase =
.fitnessExitDecision` (`:556`), and that phase transition is what triggers the SwiftUI
re-render that builds this screen. So by the time `weeklyBreakCount` is read here, it has
**already** counted the exit being decided. For a genuine first break of the week: prior count
`0`, gate increments to `1`. `breakRecordLine` then computed `weeklyBreakCount + 1 = 2`, and
`breakOrdinal(2) = "second"` — **"Second early exit this week." on an actual first exit.** A
genuine second break read count `2`, `+ 1 = 3` → **"Third."** The stated ordinal was always one
higher than the truth, on every break, not only the first. **Confirmed** (same defect FD-139
and the sibling proposal both independently verified at this same call site).

## 2. What `breakOrdinal`/`breakLine` already say for count 1 — checked before writing anything

`breakOrdinal`'s own mapping: `case ..<2: return "first"`. This is an EXISTING branch, reachable
by any caller that passes `1` (or `0`) — it was simply never called with `1` before this fix,
because the one production call site always added 1 to an already-inclusive count. `breakLine
(count: 1)` therefore already produces `"First early exit this week."` — a complete, correctly-
punctuated, existing string. **No new member-facing string was needed**, and none was written;
this fix changes which number `breakRecordLine` hands an unmodified builder, nothing else.
Pinned by a new test, `testBreakLineHasAlwaysHadAFirstOrdinal` (§4).

## 3. The fix — one call site, no reclassification

```diff
-        Text(Self.breakLine(count: weeklyBreakCount + 1))
+        Text(Self.breakLine(count: weeklyBreakCount))
```

`isRepeatBreak` (`:42-44`) is **untouched** — still `activeFitnessDebt != nil || weeklyBreakCount
> 0`. Since `weeklyBreakCount` is always `>= 1` by the time this screen can render (the gate
always increments before the phase transition that builds it — §1), `isRepeatBreak` is
**always `true`**, exactly as it is today. Two things follow, both stated plainly because the
task requires it:

- **`breakRecordLine` still always renders**, for every break, first or repeat — this fix does
  not add or remove the line, only the number inside it.
- **The redesign's two-card `FitnessExitScreen` still never draws**, for the same reason it
  never does today: `RedesignExitChain.showsFitnessNode` reads `!isRepeatBreak && !isDischarged`
  (`RedesignExitChain.swift:69-70`), and this proposal does not touch `RedesignExitChain.swift`
  or its own copy of the same `> 0` formula (`:75`) at all. **This is deliberate and is the
  entire point of this alternative**: the founder keeps "Move to unlock now" available on a
  first break by NOT converting the classification fix, and this proposal is what corrects the
  words on the screen that member actually reaches without also reaching for that lever.

## 4. Tests — TDD, one mutant, results

Both new tests live in the existing `TitheTests/FitnessExitDecisionCopyTests.swift`. No new
test file, no project-file edit, no `xcodeproj` gem.

| Test | What it proves |
|---|---|
| `testBreakLineHasAlwaysHadAFirstOrdinal` | `breakLine(count: 1) == "First early exit this week."` — the string this fix now reaches already existed (§2) |
| `testBreakRecordLine_routesTheRawCount_withNoDoubleCount` | Source-scan pin (`RedesignSourceScan`, the same shared utility `MoneyPathDigestPinTests` uses): the code contains `Self.breakLine(count: weeklyBreakCount)` and does NOT contain `weeklyBreakCount + 1`. `breakRecordLine` is a `private` computed property on a View with an `@EnvironmentObject` — un-instantiable without a hosting harness this suite doesn't have, so the call site is pinned by source text rather than executed, the same technique already established in this codebase for equivalent un-instantiable call sites |

`FitnessExitDecisionCopyTests` alone: **15 tests, 0 failures** (13 pre-existing on this base +
2 new). Every pre-existing test in this file — including `testBreakLineStatesTheCountAndStopsThere`
(`breakLine(count: 3) == "Third..."`, `breakLine(count: 2) == "Second..."`) and
`testBreakLineDoesNotMangleTheNumericFallback` (`breakLine(count: 9) == "9th..."`) — still
passes verbatim, because `breakLine`/`breakOrdinal` themselves are untouched; only the argument
one caller hands them moved.

### Mutant — named, run once in the FOREGROUND, confirmed to die on BOTH tripwires, then restored

| # | Mutant | Applied to | Result |
|---|---|---|---|
| 1 | Reverted `Self.breakLine(count: weeklyBreakCount)` to the literal pre-fix `Self.breakLine(count: weeklyBreakCount + 1)` | `breakRecordLine` | **3 failures**: `testBreakRecordLine_routesTheRawCount_withNoDoubleCount` (both its assertions — the `+ 1` string reappears, the raw-count string disappears), AND `MoneyPathDigestPinTests.test_everyMoneyPathFileMatchesItsPinnedDigest` (the file's hash no longer matches the pin — the tripwire the Engineering Method's money-path gate exists for fired correctly on an unpinned edit). Restored, re-verified green on both. |

This single mutant is enough to demonstrate the full defense in depth this change sits behind:
even a hand-reverted line is caught twice — once by the behavioural pin on this fix, once by
the digest pin that exists specifically so a money-path-adjacent file cannot drift silently.

### A hung runner, twice, handled per house instruction

Two `-only-testing` invocations against `FitnessExitDecisionCopyTests`/`MoneyPathDigestPinTests`
in this session hit "The test runner hung before establishing connection." Both handled per the
house recipe: kill `xcodebuild`, `xcrun simctl shutdown` + `bootstatus -b` on
`E8ABAB3C-B453-4E75-99E2-B8084043B39E`, wait for `Finished`, retry. Both retries built and ran
clean on the first attempt. No code change was involved in either hang or its resolution.

## 5. The digest — recomputed, command and result shown

```
$ shasum -a 256 Tithe/Views/FitnessExitDecisionView.swift
33e8b28edd90de76e3bb52c56dfeedf6b66e671df80f956fe713df0043d4b5c3  Tithe/Views/FitnessExitDecisionView.swift
```

Cross-checked with the exact method `MoneyPathDigestPinTests` itself uses (`RedesignSourceScan
.sourceFile` reads via `String(contentsOf:, encoding: .utf8)`, then `SHA256.hash(data:
Data(string.utf8))`), reproduced in Python for an independent second computation:

```
$ python3 -c "
import hashlib
with open('Tithe/Views/FitnessExitDecisionView.swift', encoding='utf-8') as f:
    print(hashlib.sha256(f.read().encode('utf-8')).hexdigest())
"
33e8b28edd90de76e3bb52c56dfeedf6b66e671df80f956fe713df0043d4b5c3
```

Both match, and both match the value written into `TitheTests/MoneyPathDigestPinTests.swift` in
this same commit. `test_everyMoneyPathFileMatchesItsPinnedDigest` passing (§4, and the full
suite in the sibling doc's §8) is the tripwire confirming the pin and the file agree.

## 6. What is NOT covered

- **The classification defect itself** (a genuine first break still reaches the OLDER screen
  reading a repeat, and the redesign's calmer two-card screen still never draws for anyone) —
  deliberately NOT fixed here; that is the sibling, mutually-exclusive proposal's whole job.
- **Whether the founder wants "Move to unlock now" available on a first break at all** — a
  product decision (FD-139), not something this words-only fix takes a position on either way;
  it is compatible with either answer landing later, since it touches nothing the classification
  fix also touches except the same two lines, and those two proposals are mutually exclusive by
  construction (converting one makes the other's patch inapplicable to the file it left behind).
- **Interaction with the `fitness-break-count` reversal proposal** (`.planning/proposals/2026-09-20-fitness-break-count.md`,
  also unconverted, also unrelated to this branch) — not analyzed here; that proposal only
  touches `SessionService.swift`'s `reapplyShields()`, never this file, so there is no shared
  edit surface to reason about the way the sibling classification proposal's own §3 does.

## 7. What only hardware can prove

Nothing here touches a platform primitive at all — this is a pure string-argument change to an
already-shipped, already-tested copy builder. The one thing only a real device walk can show is
the member's actual felt experience: a genuine first early exit of the week, taken for real,
reads "First early exit this week." underneath the same options as before, and a genuine second
the same week reads "Second."

## 8. `git apply --check`

Verified this session by exporting the base commit (`023fbc59`) into a plain directory (`git
archive` + `tar -x`, no working checkout of any branch touched) and running `git apply --check`
there, isolated from the sibling `settle-survives-a-kill` proposal's patch:

```
$ git apply --check 2026-09-20-fitness-first-break-words-only.patch
(clean — no output, exit 0)
```

Also verified applying both this patch and the sibling's together, in the same plain directory,
in one `git apply --check` call: clean. (This patch is NOT checked against the mutually-
exclusive `2026-09-20-fitness-first-break-is-not-a-repeat*.patch` pair — both touch the same
pinned file at the same lines by design, and are never meant to apply together.)

## 9. Conversion steps (the founder's, not the agent's)

1. **Read** this document, including the mutual-exclusion note at the top, and grant or
   withhold: *"convert first break words only."* Withholding this and granting the sibling
   classification proposal instead is a live, equally valid alternative — not a fallback.
2. **Apply**, on a branch cut from the lane head:
   ```
   git apply .planning/proposals/2026-09-20-fitness-first-break-words-only.patch
   ```
3. **Build + test:**
   ```
   export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
   xcodebuild test -scheme Tithe \
     -destination 'platform=iOS Simulator,id=<lane sim>' \
     -derivedDataPath <lane DerivedData>
   ```
   Expect the lane's then-current baseline + 2.
4. **Digest re-pin:** already included in this same patch — no separate step, but converting
   this patch IS approving the pin move, stated plainly per instruction.
5. **Commit** with a message quoting the grant. This agent wrote no approval language and none
   appears on this branch.

---

*Every claim above is labelled. §1, §2, §3 are verified-in-code with file:line citations read
in this session. §4, §5, §8 are verified-by-execution (the mutant run, two independent digest
computations, and the `git apply --check` runs, all in this session). The fix is PROPOSED.
Nothing is applied.*
