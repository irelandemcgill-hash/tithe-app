# Fix round report: fitness debt lifecycle amendment (proposal branch)

Worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/proposal-debt`, branch `proposal/fitness-debt-lifecycle`.
Base HEAD at start: 61646e5 (reviewed). Final HEAD: 27979b0. Working tree clean throughout;
no push, merge, checkout --, reset --hard, stash, or clean used. Important 2 untouched.

## Commits (in order)

1. `66c4db3` — fix(fitness-debt): DST-safe boundary date construction in tests
   `TitheTests/FitnessDebtDayTenTests.swift`'s `debt(startedDaysAgo:from:)` helper now uses
   `Calendar.current.date(byAdding: .day, value: -days, to: now)!` (parameter changed `Double`
   to `Int`). `TitheTests/SessionServiceTests.swift`'s two 14-day ceiling cases (lines 522, 552)
   now use `Calendar.current.date(byAdding: .day, value: -14, to: Date())!`, no `startOfDay`.
   One-hour-past cases and the 5-day cases left unchanged per the brief.

2. `94e790b` + `29a6141` — chore(fitness-debt): rename FitnessDebtDayTenTests.swift to match its class
   `git mv TitheTests/FitnessDebtDayTenTests.swift TitheTests/FitnessDebtThresholdTests.swift`.
   Updated all four `project.pbxproj` references (PBXBuildFile comment, PBXFileReference
   path+comment, group entry, Sources build phase comment). Note: the first commit only
   captured the file rename (`git add -A` with a stale nonexistent path in the same invocation
   silently dropped the pbxproj and doc-comment edits); the second commit lands those two files.
   Net result across both commits is correct and verified — confirmed with a focused build/test
   run: `-only-testing:TitheTests/FitnessDebtThresholdTests` ran all 8 tests in the class.

3. `0a5a1ae` — fix(fitness-debt): guard closeDebt against a failed history write, fix docs
   - Minor 6: `FitnessDebtManager.closeDebt` now guards on the history JSON encode succeeding
     (`guard let data = try? JSONEncoder().encode(history) else { TitheLog.session.error(...); return }`)
     before calling `removeObject`, with a comment stating a failed write leaves the debt active
     for the next sweep (R4).
   - Minor 2: `FitnessDebt.latestBreakDate` doc now states it holds the start of the carry
     window opened by the most recent break (the midnight after the break day, since both mint
     sites pass `startOfDay(tomorrow)`), so the "48 hours" are the two calendar days after the
     break day.
   - Minor 3: `saveDebt`'s doc comment regains the open flag: the comparison looks only at the
     primary daily figure, so a compound debt can lose to a larger single-metric one and drop
     its secondary gap; stated as unresolved, carried in the register.

4. `3d76212` — docs(fitness-debt): move misattached doc paragraph to its own function
   Minor 1: moved `SessionService.swift`'s orphaned paragraph (old lines 1669-1674, describing
   the per-session compound fitness goal write) from above `expireStaleFitnessDebtIfNeeded()` to
   above `persistFitnessGoalForSessionStart()`. Comment-only; confirmed with a build.

5. `27979b0` — test(fitness-debt): pin the three spec §7 lines the review found only implied
   Minor 4:
   - (a) `SessionServiceTests.testExpireStaleFitnessDebtIfNeeded_afterClearDebt_historyStaysSettledOnly`:
     `clearDebt` then the sweep leaves history with exactly one `.settled` entry, no `.lapsed`.
   - (b) `FitnessDebtManagerTests.testSecondBreak_dayCount_isPastAlertThresholdOnOriginalSchedule`:
     after a day-6 second break, `isPastAlertThreshold(now: originalStart + 7 days)` is true.
   - (c) `HomeViewTests.testFitnessStandingIsCarriedAtDaySixAndAlertAtDaySeven`: `.carried` at
     day 6, `.alert` at day 7, dates built with `Calendar.current.date(byAdding:)`.
   All three confirmed passing via a focused run of the three classes
   (`SessionServiceTests`, `FitnessDebtManagerTests`, `HomeViewTests`): 63 executed, 0 failures.
   Bundle: `minor4-check-1789057551.xcresult`.

No production code paths changed except `closeDebt`'s new guard (Minor 6) — everything else in
this round is comment-only or test-only, matching the brief's scope.

## Minor 5: mutants re-run against HEAD (27979b0)

Working tree was clean at HEAD before this section; confirmed with `git status --short`.

Baseline shasums at 27979b0:
- `Tithe/Models/FitnessDebt.swift`: `1fab5238f00db423571e5878bdc43c1ec48d42205097758c36c36e3d92bfa27a`
- `Tithe/Services/SessionService.swift`: `48e73d0fe482631ba52f7c6e2f2d69b8a9c53518dff8589e0c5651a93d3af968`
- `Tithe/Views/FitnessExitDecisionView.swift`: `9b164b1a6782df49cbbb23ab973a75ea7a9784be5314a6b60b3f5e0d2846f004`

**Mutant 1** — `alertThresholdDays = 10` (in `FitnessDebt.swift`). Applied, ran
`-only-testing:TitheTests/FitnessDebtThresholdTests` (bundle `mutant1-1789057402.xcresult`,
name approximate — see scratchpad for exact timestamped path): 8 run, 3 failed —
`testAlertThresholdDaysIsSeven`, `testExactlySevenDaysCarried_isPastTheAlertThreshold`,
`testSevenDaysAndAnHourCarried_isPastTheAlertThreshold`. Reverted; shasum matched baseline.

**Mutant 2** — `ceilingDays = 30` (in `FitnessDebt.swift`). Applied, ran the same focused class
(bundle `mutant2-*.xcresult`): 8 run, 3 failed — `testCeilingDaysIsFourteen`,
`testExactlyFourteenDaysCarried_isPastTheCeiling`, `testFourteenDaysAndAnHourCarried_isPastTheCeiling`.
Reverted; shasum matched baseline.

**Mutant 3** — sweep removes the active key without writing history (in `SessionService.swift`,
`expireStaleFitnessDebtIfNeeded`, replacing the `closeDebt(outcome: .lapsed)` call with a bare
`AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)`). Applied, ran
`-only-testing:TitheTests/SessionServiceTests` (bundle `mutant3b-*.xcresult`): 40 run, 2 failed —
`testExpireStaleFitnessDebtIfNeeded_atCeiling_closesAsLapsed`,
`testExpireStaleFitnessDebtIfNeeded_sweptTwice_addsNoSecondEntry` (history 0 vs 1). The new
`testExpireStaleFitnessDebtIfNeeded_afterClearDebt_historyStaysSettledOnly` test was unaffected,
as expected: `clearDebt` already empties the active key before the sweep runs, so the mutated
line is never reached in that test. Reverted; shasum matched baseline.

**Mutant 4** — reset `startDate` on merge (in `FitnessExitDecisionView.swift`, `saveDebt`,
changing `startDate: existing.startDate` to `startDate: debt.startDate`). Applied, ran
`-only-testing:TitheTests/FitnessDebtManagerTests` (bundle `mutant4-*.xcresult`): 10 run, 3
failed — `testSecondBreak_largerGap_keepsNewFiguresAndOriginalStartDateAndReopensWindow`,
`testSecondBreak_smallerGap_keepsOldFiguresButMovesLatestBreakDate`, and the new
`testSecondBreak_dayCount_isPastAlertThresholdOnOriginalSchedule` (the new Minor-4b test also
depends on `startDate` not moving, so it correctly dies on this mutant too — one more kill than
the original two, not a regression). Reverted; shasum matched baseline.

All four mutants were applied and reverted directly against the committed tree (HEAD 27979b0),
not an uncommitted working state; every revert was verified by exact shasum match against the
values recorded before mutation, closing Minor 5(b)'s provenance gap.

## Full suite (foreground)

Command: `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,id=A4A9C095-2498-4583-8DB7-53A7713106F0" -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-proposal-debt" COMPILATION_CACHE_ENABLE_CACHING=NO -resultBundlePath .../full-suite-fixround-1789057919.xcresult`

Counts from `xcrun xcresulttool get test-results summary`:
- totalTestCount: **1397**
- passedTests: **1393**
- skippedTests: **4**
- failedTests: **0**
- result: **Passed**

Bundle: `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/full-suite-fixround-1789057919.xcresult`

### Report miscount fix (Minor 5a)

The prior report stated "FitnessDebtManagerTests 12", which review Minor 5a identified as wrong
(the file had 9 `func test` methods at review time). This round added one more test to that class
(Minor 4b). Real per-class counts, counted directly from this full-suite bundle's test list:

| Class | Test count |
|---|---|
| FitnessDebtThresholdTests | 8 |
| SessionServiceTests | 40 |
| FitnessDebtManagerTests | 10 |
| HomeViewTests | 13 |

These are whole-class totals in the full suite (not a focused-mutant subset), so they are not
directly comparable to the review's "74 focused total" arithmetic; stated here as the honest
current per-class counts instead of repeating a number that was already shown to be wrong.

## Deviations from the brief

None. All nine steps completed in order; Important 2 untouched (no code path added to detect
delivery/settle-on-earn-back; `closeDebt`'s new guard only changes failure-mode behavior, not
the settlement logic itself).
