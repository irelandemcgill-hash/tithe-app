# Task 1 report — C0 Release-compile cleanup

**Status: NEEDS_CONTEXT — stopped at Step 1 (enumeration). No files modified. Tree still clean at `467ebd3`.**

## What was run

```
cd /Users/irelandmcgill/Tithe/.claude/worktrees/redesign
grep -n "= ScreenFixtures\." Tithe/Screens/Redesign/*.swift Tithe/Components/Redesign/*.swift | wc -l
```

Result: **43**, not the brief's expected 45.

The 43 lines match the brief's `Files:` line-range list exactly (verified by summing each file's
listed ranges: ConsequenceScreens 6, CommitFlowSessionScreens 8, HomeCommitFlowScreens 11,
ObPendingScreen 3, HomeScreen 2, ObligationScreens 3, SessionSetupScreen 1, ShieldPhaseScreens 3,
SessionExitScreens 6 = 43). So the named-file/line-range list in the brief is internally
consistent and correct as far as it goes — the gap is entirely in the three "plus" files.

## What the three "confirm with grep" files actually contain

- **`AmountFutureScreen.swift`** — two sites, but written so the literal `= ScreenFixtures.`
  string never appears:
  - line 19 (`AmountFutureScreen`): `var initialValue: Double = RedesignAmountPolicy.clamped(Double(truncating: ScreenFixtures.futureAmount as NSNumber), min: 10, max: 200)`
  - line 55 (`AmountCauseScreen`): identical expression.
  Both are real property defaults that reference `ScreenFixtures` and will fail to compile in
  Release; the pin's `line.contains("= ScreenFixtures.")` check does **not** catch them because
  the fixture reference is nested inside `RedesignAmountPolicy.clamped(Double(truncating: ...))`.

- **`FitTargetScreen.swift`** — two sites, same problem:
  - line 20 (property default): `var initialValue: Double = Double(ScreenFixtures.fitnessStepTarget)`
  - line 28 (init parameter default, same struct): `initialValue: Double = Double(ScreenFixtures.fitnessStepTarget),`
  Neither literally contains `= ScreenFixtures.` (there's a `Double(` in between), so the pin as
  specified would not flag either even after "fixing" everything the brief names.

- **`AppSelectionScreen.swift`** — zero `ScreenFixtures` references of any kind. Confirmed with
  `grep -n "ScreenFixtures" Tithe/Screens/Redesign/AppSelectionScreen.swift` (no output). This
  file needs no change.

That accounts for 43 + 4 = 47, still not 45, and — more importantly — the pin as specified in the
brief (literal substring match) would silently pass with these 4 sites left in place, which
contradicts the stated goal ("make the redesign screens compile in Release"). This alone would be
a fixable ambiguity (tighten the pin's exemption/detection logic, or hand-fix these 4 and just
don't rely on the pin to catch them) — but there is a second, larger problem in the same file:

## The larger finding: HomeScreen.swift has ~11 more ScreenFixtures usages the brief never lists

`grep -rn "ScreenFixtures" Tithe/Screens/Redesign Tithe/Components/Redesign` (all references, not
just literal defaults) surfaces this in `Tithe/Screens/Redesign/HomeScreen.swift`, inside
`RedesignHomeScreen`'s private computed body-piece properties — **not** as struct property
defaults at all, but as direct references inside view-building code:

```
HomeScreen.swift:360  TitheHeroFigure(ScreenFixtures.obOutstandingReclaimedLabel, variant: .clock, ink: TitheColors.statementInk)   // in actionOutstandingBlock
HomeScreen.swift:368  Text(ScreenFixtures.futureAmountLabel)                                                                        // in actionOutstandingBlock
HomeScreen.swift:400  Text(ScreenFixtures.homeActiveHeadline)                                                                       // in sessionActiveBlock
HomeScreen.swift:407  TitheHeroFigure(ScreenFixtures.homeActiveRemainingLabel, variant: .clock, ink: TitheColors.statementInk)       // in sessionActiveBlock
HomeScreen.swift:415  termsTile(value: "\(ScreenFixtures.homeActiveAppCount) apps", label: Copy.shieldedLabel)                       // in sessionActiveBlock
HomeScreen.swift:416  termsTile(value: ScreenFixtures.futureAmountLabel, label: Copy.futureIfEndedLabel)                             // in sessionActiveBlock
HomeScreen.swift:459  Text(ScreenFixtures.homeActiveBoundHabitsLeft)                                                                 // in boundHabitsCell
HomeScreen.swift:530  Text(ScreenFixtures.obVerifiedFigureLabel)                                                                     // in idleBlock (or transferSettledBlock — verify)
HomeScreen.swift:616  Text(ScreenFixtures.carriedRemainingLabel)                                                                     // in standingCard
HomeScreen.swift:660  Text(ScreenFixtures.reclaimedThisMonth.label)                                                                  // in reclaimedRecordCard
HomeScreen.swift:671  Text(ScreenFixtures.reclaimedComparisonLabel)                                                                  // in reclaimedRecordCard
```

`RedesignHomeScreen` (line 40) has only these stored properties today:
```
let state: RedesignHomeState
var fitnessStanding: RedesignFitnessStanding = .none
var dateLabel: String = ScreenFixtures.homeStandardDateLabel     // brief's line 43
var monogram: String = ScreenFixtures.homeMonogram               // brief's line 44
var habitsBound: Bool = false
```

None of the 11 values above are threaded through the struct's parameter surface at all — they are
hard fixture references baked directly into the state-specific rendering blocks. Removing "every
`= ScreenFixtures.` default" per the brief's Step 4 pattern does nothing for these, because they
are not defaults — they are inline body references. Left alone, Release will fail to compile
`HomeScreen.swift` at every one of these 11 lines (`ScreenFixtures` is `#if DEBUG` in its
entirety), which defeats Step 5 before it starts.

Fixing this properly means designing ~9-11 new parameters on `RedesignHomeScreen` (naming,
types — one is a `\(Int) apps` interpolation, one is `.reclaimedThisMonth.label` off a fixture
struct, not a scalar), deciding which state-blocks they thread into, and updating every
`DebugScreenRouter` construction site for every `RedesignHomeState` case accordingly. This is a
materially larger and differently-shaped change than "delete the default, keep the memberwise
init" — it's new API surface on `RedesignHomeScreen` that isn't named anywhere in the brief's
`Files:` or `Interfaces:` sections, and picking the parameter names/types is a design decision I
don't think I should make unilaterally under this brief's scope.

## Why I stopped instead of proceeding

The task instructions are explicit: "Where reality differs from an 'Expected' line (other than
the corrected numbers above), stop at that step and return NEEDS_CONTEXT/BLOCKED with what you
saw." The three corrections given (1807 floor, 18 not-passing, 4.0s settle) did not cover the
Step 1 site count. The gap here isn't a rounding error — it's `AppSelectionScreen.swift` needing
zero changes (recon named it for nothing I could find), two files needing fixes the pin's literal
string match cannot detect, and one file (`HomeScreen.swift`) needing a materially larger
surface-area change than described. Proceeding unilaterally would mean inventing ~10 new
parameter names for a screen the brief scoped as a 2-line fix, which is exactly the kind of
scope-widening judgment call this repo's process (plan-first, money-path-adjacent screen,
one-writer-per-branch) asks me not to make without sign-off.

## Nothing was changed

- No files edited.
- No test file created.
- No commits made.
- `git status --short` is empty; `HEAD` is still `467ebd3` on `redesign-2026-09`.

## Recommendation for the follow-up decision

1. Confirm whether `HomeScreen.swift`'s 11 body-level fixture usages are in scope for Task 1 (they
   must be, for Release to actually compile) and, if so, get a naming/typing decision for the new
   `RedesignHomeScreen` parameters before I touch it — likely worth a short addendum to the plan
   rather than ad hoc naming during execution.
2. Decide whether the pin (`ReleaseFixtureBoundaryPinTests`) should also flag wrapped references
   (e.g. a broader check than exact `"= ScreenFixtures."` substring — something like "contains
   `ScreenFixtures.` and is on a `var`/`let`/parameter-default line", or a stricter parser) so it
   actually pins the two `AmountFutureScreen.swift` and two `FitTargetScreen.swift` sites, or
   accept they stay as documented, deliberate exemptions outside the pin's coverage.
3. Re-baseline the expected site count once the above is settled (43 named-list + 4
   wrapped + ~11 HomeScreen body sites ≈ 58, not 45) so Steps 3/5/6/7 aren't chasing a stale number.

Once these two decisions come back, Task 1 is otherwise straightforward mechanical work per the
brief's Step 4 pattern and I can execute the remaining six steps in one pass.

---

# Fix round 1 — DONE

**Status: DONE.** Two commits on `redesign-2026-09`: `67ab8d2` (boundary) and `2eb3caf`
(floor). Tree clean. Controller rulings (a)-(d) applied as written, with two amendments
forced by what the build proved — both flagged in **Concerns** below.

## Step 1 (re-run) — the pin's own RED count

The strengthened sweep (ruling b) reported **58 sites**, exactly the arithmetic the first
round predicted: 43 literal `= ScreenFixtures.` + 4 wrapped (`AmountFutureScreen.swift:19,55`,
`FitTargetScreen.swift:20,28`) + 11 body-level in `HomeScreen.swift`. RED run:
`Executed 2 tests, with 1 failure` — `test_noScreenFixturesReferencesOutsideDebug` failed
listing all 58 (`Release-compile boundary breached (58 site(s))`),
`test_sweepDetectsAPlantedOffender` passed.

**`AppSelectionScreen.swift` needed no change** — zero `ScreenFixtures` references of any
kind, confirmed again this round. Recon §2.4 named it for nothing.

The sweep also exempts **comment lines** (trimmed line starts with `//`) on top of `#Preview`
and `#if DEBUG`. Six doc comments in these two directories legitimately name
`ScreenFixtures.<constant>` in prose while explaining this very boundary
(`TheDealScreen.swift:12`, `FitGoalScreen.swift:12`, `SessionExitScreens.swift:175`,
`HomeIdleScreen.swift:39`, `PathConcreteScreen.swift:12`,
`AuditContentBlocks.swift:18`). A comment cannot breach a compile boundary; without this
exemption the pin could only ever be made green by deleting documentation.

## `RedesignHomeContent` — the field list (ruling a)

New file `Tithe/Screens/Redesign/RedesignHomeContent.swift`. `struct RedesignHomeContent:
Equatable`, eleven `let String` properties, one per body-level fixture read the screen used
to perform:

| field | replaced body read | site |
|---|---|---|
| `outstandingReclaimedLabel` | `ScreenFixtures.obOutstandingReclaimedLabel` | HomeScreen.swift:360 |
| `outstandingAmountLabel` | `ScreenFixtures.futureAmountLabel` | HomeScreen.swift:368 |
| `activeHeadline` | `ScreenFixtures.homeActiveHeadline` | HomeScreen.swift:400 |
| `activeRemainingLabel` | `ScreenFixtures.homeActiveRemainingLabel` | HomeScreen.swift:407 |
| `appsShieldedLabel` | `"\(ScreenFixtures.homeActiveAppCount) apps"` — **finished display string**; the body no longer formats | HomeScreen.swift:415 |
| `futureIfEndedLabel` | `ScreenFixtures.futureAmountLabel` | HomeScreen.swift:416 |
| `boundHabitsCountLabel` | `ScreenFixtures.homeActiveBoundHabitsLeft` | HomeScreen.swift:459 |
| `settledFigureLabel` | `ScreenFixtures.obVerifiedFigureLabel` | HomeScreen.swift:530 |
| `carriedRemainingLabel` | `ScreenFixtures.carriedRemainingLabel` | HomeScreen.swift:616 |
| `reclaimedThisMonthLabel` | `ScreenFixtures.reclaimedThisMonth.label` | HomeScreen.swift:660 |
| `reclaimedComparisonLabel` | `ScreenFixtures.reclaimedComparisonLabel` | HomeScreen.swift:671 |

Two reads named the SAME constant (`futureAmountLabel`, at :368 and :416) in two different
roles, so they are two fields with role names rather than one colliding
`futureAmountLabel` — the outstanding-transfer card's amount and the active card's
"Future if ended early" tile are independent values once real data arrives.

`RedesignHomeScreen` now declares `let content: RedesignHomeContent` immediately after
`let state`, and `dateLabel` / `monogram` lost their defaults and became `let`.
`ScreenFixtures.homeContent(for: RedesignHomeState) -> RedesignHomeContent` returns the exact
constants the body used before; `DebugScreenRouter` passes
`content: ScreenFixtures.homeContent(for: <state>)` at all eight Home construction sites
(seven standard states plus `homeActiveBound`), each written out explicitly rather than
through a helper, so the existing "provably fixture-driven" source-scan discipline still reads
straight off the router.

## Everything else that moved

- **Fixture TYPE out of `ScreenFixtures`** (brief Step 4): new
  `Tithe/Components/Redesign/TermsCell.swift` holds `struct TermsCell: Identifiable,
  Equatable { let key: String; let value: String; var id: String { key } }` — the fixture's
  own fields verbatim (the brief's guessed `{id,label,value,note}` shape was not what
  `ScreenFixtures.TermsCell` actually had). `CommitReviewScreen.cells` is `[TermsCell]`;
  `ScreenFixtures.commitReviewCells` returns `[TermsCell]`.
- **New fixture** `ScreenFixtures.redesignAmountInitialValue` carries
  `RedesignAmountPolicy.clamped(Double(truncating: futureAmount as NSNumber), min: 10,
  max: 200)` byte for byte — the expression that used to be `AmountFutureScreen`'s and
  `AmountCauseScreen`'s property default. `FitTargetScreen`'s `init` lost its
  `Double(ScreenFixtures.fitnessStepTarget)` default in both the stored property and the
  explicit `init` signature.
- **`TitheTests/SessionLoopPinTests.swift`** — `testSessionSetupDarkIsAStateOfSessionSetupNotAFork`
  asserted the router source contains the literal `"SessionSetupScreen(variant: .hostedInCommitFlow)"`.
  `amountLabel` became required, so the closing paren moved. The two assertions now match
  `"SessionSetupScreen(variant: .hostedInCommitFlow,"` / `"…standalone,"` and a new
  `XCTAssertEqual(…components(separatedBy: "SessionSetupScreen(").count - 1, 2)` holds the
  same claim (one view type, two nodes, differing only in `variant:`) in a form the extra
  argument cannot weaken. The pin's intent is unchanged.
- **Three new files registered** in `Tithe.xcodeproj/project.pbxproj` with four consistent
  entries each (PBXBuildFile / PBXFileReference / group / Sources phase), modelled on
  `OutlinePillBorderAlphaPinTests.swift`, `HomeScreen.swift` and `TitheTermsSheet.swift`
  respectively. `plutil -lint Tithe.xcodeproj/project.pbxproj: OK`.

## Builds and suite

| gate | result |
|---|---|
| `xcodebuild build -configuration Release` | `** BUILD SUCCEEDED **` |
| `xcodebuild build -configuration Debug` | succeeded, no new warnings (three pre-existing unused-value warnings in `AuditService.swift` / `AuditDetailView.swift`, untouched) |
| full Debug suite (`c0-final.xcresult`) | `totalTestCount 1809 · passedTests 1805 · failedTests 0 · skippedTests 4 · result "Passed"` |

1807 + 2 new pins = **1809**. Floor bumped `MIN_IOS_TESTS=1807` → `1809` in
`scripts/ship-check.sh:1185`.

## Visual regression — 0 px on all 99

Lane: DerivedData `tithe-redesign-polish`, simulator `tithe-redesign-p10-sim`
(`23488B64-3DF9-4381-A8D9-678B29E32A29`), status-bar override per
`_claude_code/05-VISUAL-VERIFICATION.md` §2, terminate → launch `--args -titheScreen <node>`
→ 4.0s settle → `simctl io screenshot`. All 99 nodes recaptured against the committed
source's Debug binary (`108dca7023451495136b2dc71d4d00a05c6f4658`), and every new shot
pixel-diffed (pixelmatch, `threshold: 0`) against the pre-task shot:

```
nodes=99 atZeroPx=99 moved=0
```

```
$ node compare.mjs --all | tail -3

18 screen(s) not passing.
80 screen(s) require band attribution (FD-11, >1.0%).
```

Identical to the pre-task table (81/99). **99 of 99 nodes at 0 differing px.**

One capture-hygiene note, recorded because it briefly read as a regression: on the FIRST
sweep, `splash` — the first node captured, immediately after `simctl install` — came back
1637 px different. Two further captures of the same binary were byte-identical to each other
AND to the pre-task shot (0 px), i.e. the app's cold-start animation, the documented `splash`
noise (progress.md 2026-09-05). The final sweep warms the app with one throwaway launch
before the loop, and `splash` lands at 0 px like everything else.

## Mutant (Step 7)

Re-added `= ScreenFixtures.homeMonogram` to the `monogram` property (now
`HomeScreen.swift:51`, not `:44` — the `content` property and its doc comment sit above it).
`-only-testing:TitheTests/ReleaseFixtureBoundaryPinTests`:

```
Executed 2 tests, with 1 failure (0 unexpected)
ReleaseFixtureBoundaryPinTests.swift:68: error: … XCTAssertEqual failed:
("["HomeScreen.swift:51"]") is not equal to ("[]") -
Release-compile boundary breached (1 site(s)):
HomeScreen.swift:51
```

Restored byte-identical: `shasum Tithe/Screens/Redesign/HomeScreen.swift` reads
`00c9b012fa60a8b0d3a64d6b31c52801c200e596` before and after,
`git diff --stat` shows only the intended diff (35 insertions, 16 deletions).

## Commits

- `67ab8d2` — `refactor(redesign): explicit screen inputs — no ScreenFixtures defaults outside Tithe/Debug (Release-compile boundary pinned)`
- `2eb3caf` — `chore(gate): bump iOS test floor 1807 -> 1809 (Release fixture-boundary pins, +2)`

## Self-review

- **Pixel identity is measured, not asserted.** Every value the screens lost as a default is
  passed back in from `ScreenFixtures` at the router, and the 99/99-at-0-px diff is against
  the shots that existed before I touched anything.
- **The pin is falsifiable.** RED at 58, GREEN at 0, planted-offender test covers both the
  plain and the wrapped shape, and a live mutant on a real file failed it by name and line.
- **No money-path, pledge, CopyBank, or shipped-engine file was touched.** The whole diff is
  `Tithe/Screens/Redesign/`, `Tithe/Components/Redesign/`, `Tithe/Debug/`, two test files,
  `project.pbxproj` and the one floor line.
- **No member-facing copy moved.** Locked strings stayed in each screen's `Copy` enum;
  only fixture VALUES moved, and `HomeCopyPinTests`' file-attribution table still passes
  unchanged.
- **No restricted git op was used** — no reset, checkout, stash drop, clean, or push.

## Concerns

1. **The brief's claim that `#Preview` is DEBUG-only is false, and the Release build proved
   it.** "`#Preview` blocks inside the screen files may keep using `ScreenFixtures` (they
   compile only in DEBUG)" — they do not; the macro expands in Release, and the first Release
   build failed with ~20 `cannot find 'ScreenFixtures' in scope` errors inside previews. Rather
   than de-fixture the previews (which would have made them stop proving the captured values),
   I wrapped the trailing preview block of each of the eleven affected files in
   `#if DEBUG … #endif`, with a comment at each fence saying why. This is new to these
   directories — there were no preprocessor directives under `Screens/Redesign/` or
   `Components/Redesign/` before. **If the house style prefers previews without fences, this
   is the decision to revisit.** It also means the pin's `#Preview` exemption is now belt-and-
   braces with its `#if DEBUG` one.
2. **`ScreenFixtures.homeContent(for:)` ignores its parameter.** The eight standard Home
   states read disjoint subsets of the fixture table and no fixture varies by state, so every
   state legitimately gets the same content today. I kept the ruling's signature because the
   parameter is the seam Part 2's real per-state mapping needs — but as written it is a
   function whose argument does nothing, and a reviewer is entitled to call that out. The
   alternative (a `static let homeContent`) would have to be widened again in Part 2.
3. **`HomeScreen.swift` is 837 lines**, over the 800-line ceiling in the coding-style rules.
   It was 823 before this task and this change added 14 net lines (the `content` property,
   its doc comment, and the preview fence). Extracting `RedesignHomeContent` into its own file
   kept the growth small but did not fix the pre-existing overage. Worth a separate splitting
   task, not this one.
4. **The pin sweeps two directories only.** `Tithe/Screens/Redesign/` and
   `Tithe/Components/Redesign/`. Nothing stops a future non-redesign file from reading
   `ScreenFixtures` and breaking Release the same way; `DebugScreenRouterPinTests` covers the
   fence on the fixture file itself, not its consumers. Widening the sweep to all of `Tithe/`
   minus `Tithe/Debug/` would close that, and is a one-line change if wanted.
5. **The brief's site count (45) was never real** and the corrected number is 58. Recorded
   here so Part 2's steps are not written against 45 either.
