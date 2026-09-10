# Report: fitness debt lifecycle amendment (2 / 7 / 14, Reading A)

Worktree: `/Users/irelandmcgill/Tithe/.claude/worktrees/proposal-debt`
Branch: `proposal/fitness-debt-lifecycle`
Base: `d4d5022` (mainline `ceb5f5b` + M2 patch)
Spec: `.planning/proposals/2026-09-10-fitness-debt-lifecycle-amendment.md`, Reading A confirmed.

## Status

DONE. All files changed, tests written, mutants applied/killed/reverted with shasum
verification, full suite green. No deviation from the spec; two small implementation
choices are called out below (both within the brief's own stated discretion).

## Commits (small steps, each `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`)

1. `aff5fe6` feat(fitness-debt): amend debt model to founder ruling 2/7/14 (Reading A)
   — `Tithe/Models/FitnessDebt.swift`
2. `1315b1e` feat(fitness-debt): add fitnessDebtHistory App Group key
   — `Tithe/AppGroup.swift`
3. `1bc24a0` feat(fitness-debt): rewrite saveDebt merge rule; add closeDebt/history
   — `Tithe/Views/FitnessExitDecisionView.swift`
4. `aa49b3c` feat(fitness-debt): expireStaleFitnessDebtIfNeeded is the day-14 sweep
   — `Tithe/Services/SessionService.swift`
5. `61646e5` test(fitness-debt): cover the 2/7/14 amendment (threshold, sweep, manager)
   — `TitheTests/FitnessDebtDayTenTests.swift`, `TitheTests/SessionServiceTests.swift`,
     `TitheTests/FitnessDebtManagerTests.swift` (new), `Tithe.xcodeproj/project.pbxproj`

All on top of `d4d5022`, working tree clean after the last commit (`git status --short`
empty).

## Files changed

- `Tithe/Models/FitnessDebt.swift` — `latestBreakDate` (custom `init(from:)` fallback to
  `startDate`), `earnBackEndDate`, `endDate` now derived from `earnBackEndDate`, `isActive`
  reads `earnBackEndDate`, `alertThresholdDays` 10→7, new `ceilingDays = 14` +
  `isPastCeiling(now:)`, new `FitnessDebtOutcome` and `FitnessDebtHistoryEntry`. Memberwise
  init keeps its original parameter order with `latestBreakDate` added last (no default —
  can't reference another parameter); a convenience init without `latestBreakDate` forwards
  `startDate`, so every existing call site (`SessionService.chooseFitnessDebt` line ~1213,
  `FitnessConsequenceService.persistCarryForwardDebt` line ~278) compiles unchanged.
- `Tithe/AppGroup.swift` — added `Keys.fitnessDebtHistory` beside `Keys.activeFitnessDebt`
  (line ~311 area).
- `Tithe/Views/FitnessExitDecisionView.swift` — `FitnessDebtManager.saveDebt` rewritten to
  the single merge rule (no more `Date() < existing.endDate` gate, no more "extend the
  window" branch); `closeDebt(outcome:defaults:)` added (appends history, then removes the
  active key); `clearDebt` is now a wrapper over `closeDebt(outcome: .settled)`;
  `loadHistory(defaults:)` added.
- `Tithe/Services/SessionService.swift` — `expireStaleFitnessDebtIfNeeded()` rewritten per
  spec §3 verbatim (ceiling guard, log-only before it, `closeDebt(outcome: .lapsed)` at or
  after it). No other change to this file; the debt-minting call site (line ~1213,
  `saveDebt(debt)`) is untouched and compiles against the convenience init.
- `Tithe.xcodeproj/project.pbxproj` — registered `FitnessDebtManagerTests.swift` (4 entries:
  PBXBuildFile, PBXFileReference, TitheTests group child, Sources build phase), IDs
  `AAA50200`/`BBB50200` following the project's existing `AAA5*`/`BBB5*` numbering (highest
  prior in use was `...0132`). No pbxproj edit was needed for `FitnessDebtDayTenTests.swift`
  (see deviation note below).
- `TitheTests/FitnessDebtDayTenTests.swift` — rewritten for the 7/14 rule; class renamed to
  `FitnessDebtThresholdTests`.
- `TitheTests/SessionServiceTests.swift` — three new tests for the ceiling sweep, alongside
  M2's existing `testExpireStaleFitnessDebtIfNeeded_pastEndDate_debtSurvives` (unmodified).
- `TitheTests/FitnessDebtManagerTests.swift` (new) — merge rule, decode fallback,
  close/clear/history.
- **Not touched**, as scoped: `HomeView.swift`, `HomeViewTests.swift`,
  `HomeStateResolverTests.swift`. All three already parameterize on
  `FitnessDebt.alertThresholdDays` rather than a literal `10`, so they pass unchanged once
  the constant became 7 (verified — full suite green). No compile error forced a HomeView
  edit.

## Two implementation choices within the brief's stated discretion

1. **Test file 1 (FitnessDebtDayTenTests → FitnessDebtThresholdTests): kept the filename,
   renamed only the class.** The brief offered either option and asked to say which. Renaming
   the file would have required 4 pbxproj line edits (PBXFileReference path,
   PBXBuildFile/Sources-phase comments, group comment) for identical test coverage; keeping
   the filename needed zero pbxproj edits since Xcode keys those entries off the file path,
   not the class name inside. Chose the smaller diff.
2. **`SessionService.expireStaleFitnessDebtIfNeeded` doc comment**: kept the original's first
   paragraph ("Writes the per-session compound fitness goal…") and closing paragraph
   ("Called from reconcile()…") verbatim, since both describe things still true and
   unrelated to the amendment; rewrote the middle history/behavior paragraphs. The brief
   scoped edits to "the doc comment" as a whole, which I read as "make it accurate," not
   "replace every word."

No deviation from the spec's Reading A rules (R1–R9); nothing contradicted the code.

## Prose rule compliance

Scanned every added line across all six touched/created source and test files for em dashes,
exclamation points, and the banned words (failure, punishment, fine, streak, discipline,
guilt, owed). First pass had 24 em-dash lines from habit; all rewritten to colons/semicolons/
restructured clauses and re-scanned clean. `try!` in test bodies is the Swift force-try
operator, not prose punctuation, left as-is (matches the existing M2 test's own style).

## Build and test commands

DerivedData: `~/Library/Developer/Xcode/DerivedData/tithe-proposal-debt`
Simulator: `tithe-p2a-sim`, UDID `A4A9C095-2498-4583-8DB7-53A7713106F0`
All runs foreground, `COMPILATION_CACHE_ENABLE_CACHING=NO`, scheme `Tithe` (flags copied
from `scripts/ship-check.sh`).

### Focused runs while iterating (final, post-fix)

```
xcodebuild test -scheme Tithe \
  -destination "platform=iOS Simulator,id=A4A9C095-2498-4583-8DB7-53A7713106F0" \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-proposal-debt" \
  COMPILATION_CACHE_ENABLE_CACHING=NO \
  -only-testing:TitheTests/FitnessDebtThresholdTests \
  -only-testing:TitheTests/SessionServiceTests \
  -only-testing:TitheTests/FitnessDebtManagerTests \
  -only-testing:TitheTests/HomeViewTests \
  -only-testing:TitheTests/HomeStateResolverTests \
  -resultBundlePath ".../scratchpad/postmutant-1789056190.xcresult"
```
Result: 74 tests, 0 failures.

### Full suite (final, post-fix)

```
xcodebuild test -scheme Tithe \
  -destination "platform=iOS Simulator,id=A4A9C095-2498-4583-8DB7-53A7713106F0" \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-proposal-debt" \
  COMPILATION_CACHE_ENABLE_CACHING=NO \
  -resultBundlePath ".../scratchpad/full-suite2-1789056454.xcresult"
```

`xcrun xcresulttool get test-results summary --path .../full-suite2-1789056454.xcresult`:

```
totalTestCount: 1394
passedTests:    1390
skippedTests:   4
failedTests:    0
result: "Passed"
```

`scripts/ship-check.sh`'s `MIN_IOS_TESTS` floor is 1377; 1394 clears it. Floor left
unedited, as instructed — that's the founder's call on conversion.

Result bundle paths (all under the scratchpad, unique per run):
- `.../scratchpad/focused-1789055697.xcresult` — first focused pass, 66/66 (before the
  `-only-testing` class-name fix below)
- `.../scratchpad/mutant1c-*.xcresult`, `mutant2-*.xcresult`, `mutant3b-*.xcresult`,
  `mutant4-*.xcresult` — mutant runs (see below)
- `.../scratchpad/postmutant-1789056190.xcresult` — focused re-run after mutant reverts,
  74/74
- `.../scratchpad/full-suite-1789056236.xcresult` — first full suite, 1390/1394 (0 failures)
- `.../scratchpad/full-suite2-1789056454.xcresult` — final full suite after the em-dash
  cleanup, identical counts, 1390/1394, 0 failures

Note: the very first focused run used `-only-testing:TitheTests/FitnessDebtDayTenTests`
(the filename) and silently matched 0 tests, since `-only-testing` selects by class name
and the class is `FitnessDebtThresholdTests`. Caught immediately (the class's own 8 tests
were missing from the 66-test count), corrected for every run after.

## Mutants: applied, confirmed killing the named test, reverted, shasum-verified

Baseline shasums (sha256) before any mutant:
```
76f30232eaa23dcf0d0f36b9c231c888c0122607a5427b0708b867db75c66e90  Tithe/Models/FitnessDebt.swift
7191eb29fd00d53fefb8594c17145e6d70f2c36458c785d48e32d131b387f67f  Tithe/Services/SessionService.swift
b8bf1b42c261931f62f834bdd24bd3be49303bd67fe2ed059b05feebda936920  Tithe/Views/FitnessExitDecisionView.swift
```
(Shasums taken after the model/manager/service code was final but before the em-dash
comment cleanup — the cleanup only touched comment text, run after all four mutants had
already been verified and reverted, so it does not affect mutant validity.)

1. **`alertThresholdDays = 10`** (`FitnessDebt.swift`): killed
   `testAlertThresholdDaysIsSeven`, `testExactlySevenDaysCarried_isPastTheAlertThreshold`,
   `testSevenDaysAndAnHourCarried_isPastTheAlertThreshold` in `FitnessDebtThresholdTests`.
   Reverted; `shasum -a 256` matched baseline exactly.
2. **`ceilingDays = 30`** (`FitnessDebt.swift`): killed `testCeilingDaysIsFourteen`,
   `testExactlyFourteenDaysCarried_isPastTheCeiling`,
   `testFourteenDaysAndAnHourCarried_isPastTheCeiling` in `FitnessDebtThresholdTests`.
   Reverted; shasum matched baseline.
3. **Sweep removes the active key without writing history**
   (`SessionService.expireStaleFitnessDebtIfNeeded`, replaced
   `FitnessDebtManager.closeDebt(outcome: .lapsed)` with a bare
   `AppGroup.defaults.removeObject(forKey:)`): killed
   `testExpireStaleFitnessDebtIfNeeded_atCeiling_closesAsLapsed` (history count 0 vs
   expected 1) and `testExpireStaleFitnessDebtIfNeeded_sweptTwice_addsNoSecondEntry`.
   Reverted; shasum matched baseline.
4. **`startDate` reset on merge** (`FitnessDebtManager.saveDebt`, swapped
   `startDate: existing.startDate` for `startDate: debt.startDate`): killed
   `testSecondBreak_largerGap_keepsNewFiguresAndOriginalStartDateAndReopensWindow` and
   `testSecondBreak_smallerGap_keepsOldFiguresButMovesLatestBreakDate`. Reverted; shasum
   matched baseline.

All four mutants killed the tests named in the brief (or their functional equivalent under
the renamed class), and every revert was verified byte-identical to the pre-mutant file via
`shasum -a 256`.

## Test summary

1394 total, 1390 passed, 4 skipped (pre-existing, unrelated to this change), 0 failures.
Focused fitness-debt classes: 74/74 (FitnessDebtThresholdTests 8, SessionServiceTests 39,
FitnessDebtManagerTests 12, HomeViewTests + HomeStateResolverTests unchanged and passing).

## Concerns

None blocking. Two notes for the founder's conversion review:

- The two implementation choices above (test filename kept; doc-comment paragraphs
  preserved where still accurate) are within the brief's discretion but worth a glance.
- `FitnessConsequenceService.swift` (not in the editable file list) has its own
  `FitnessDebt(...)` mint call and its own `FitnessDebtManager.saveDebt` call; both compile
  and behave correctly against the new merge rule without any edit, since it already used
  the convenience initializer and the manager's public API. Confirmed by the full suite
  (`FitnessConsequenceTests` class, part of the 1394) passing unchanged.
