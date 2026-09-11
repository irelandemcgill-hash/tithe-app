# Task 3 report: Fitness goal and target

Status: DONE_WITH_CONCERNS (one pre-existing, out-of-scope failing test discovered during the full-suite run; see Concerns)

## Summary

Wired the fitGoal/fitTarget node (G12, G13, G14, G19) behind `RedesignFitnessFlow`, mapped
`RedesignFitnessUnit` to the shipped `FitnessGoalType` via `RedesignFitnessMapping`, drove the
live dial's bounds/step/default target from `FitnessGoalPolicy` (ruling B3) instead of the
prototype's illustrative 500...5,000/250 numbers, wrote through the shipped single-unit save
path, and added a DEBUG-only dial override so a seeded `fitTarget` capture stays byte-identical
to the fixture route. Confirmed the real route end to end on the simulator: chose Minutes, saw
the policy band 30...180 step 5 at 30, raised it to 40, and read the App Group's persisted
`fitnessPrimaryType = exerciseMinutes`, `activeMinutesBenchmark = 40`,
`activeMinutesEnabled = false` directly off the on-disk plist.

## Files changed

- **New** `Tithe/Screens/Redesign/Integration/RedesignFitnessMapping.swift`:
  `enum RedesignFitnessMapping { static func goalType(for:) -> FitnessGoalType; static func
  unit(for:) -> RedesignFitnessUnit }`, steps↔steps, calories↔activeCalories,
  minutes↔exerciseMinutes, workouts↔specificWorkout.
- **New** `Tithe/Screens/Redesign/Integration/RedesignFitnessFlowModel.swift`:
  `enum RedesignFitnessStep { case fitGoal, fitTarget }`, `struct FitnessFlowState { step, unit,
  target, bounds, stepSize, isPolicyDriven }`, `@MainActor final class
  RedesignFitnessFlowModel: ObservableObject` with `chooseUnit(_:)`, `continueFromGoal()`
  (target starts at a saved per-unit benchmark, read through `OnboardingStore.load*Benchmark()`
  the way `Screen11_FitnessConfig.hydrateFromStore()` reads it, or
  `FitnessGoalPolicy.defaultTarget(for:)` otherwise), `setTarget(_:)`, `continueFromTarget()`
  (`save(mapped, Int(target)); onComplete()`), `back()` (fitTarget → fitGoal without saving,
  fitGoal → `onBack()`). `DialOverride` and the DEBUG-only initializer overload live inside
  `#if DEBUG` (dual-definition initializer, Release gets the plain 5-parameter one).
  `isPolicyDriven` added beyond the brief's literal interface (disclosed below) to make the
  fixture-matching DEBUG capture and the real policy-driven dial render the SAME track-fill
  formula each was built for.
- **New** `Tithe/Screens/Redesign/Integration/RedesignFitnessFlow.swift`: thin `View` over the
  model, same shape as `RedesignPermissionsFlow`. Renders `FitGoalScreen` or `FitTargetScreen` by
  `model.state.step`; `fitTarget`'s `fillMode` is `.policy` when `isPolicyDriven`, `.prototype`
  otherwise. DEBUG seed read via `OnboardingSeed.fitness(arguments:)`, dual-definition
  `seed()`/`initialTarget(seed:)` (both compile in Release, always return the nil branch there)
  plus a `#if DEBUG`-only `dialOverride(seed:)` helper, mirroring `RedesignPermissionsFlow`'s own
  `seed()`/`bridge()`/`facts()` pattern.
- **Modified** `Tithe/Screens/Redesign/FitTargetScreen.swift`: `init` gained `bounds:
  ClosedRange<Double> = Metrics.min...Metrics.max` (500...5000), `step: Double = Metrics.step`
  (250), `fillMode: FillMode = .prototype` (new nested enum, `{ prototype, policy }`). `.prototype`
  keeps `fillMin: 0`; `.policy` passes `fillMin: bounds.lowerBound`. `TitheAmountBlock`'s
  min/max/step/labels now read from `bounds`/`step` instead of the `Metrics` literals directly.
  All defaults equal today's values, so `DebugScreenRouter.swift:503-506`'s two call sites are
  untouched and still compile and render identically (confirmed by capture below).
- **Modified** `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift`:
  `.fitnessConfig` now renders `RedesignFitnessFlow(onComplete: { state.advance() }, onBack: {
  state.goBack() }, store: OnboardingStore())`, replacing `Screen11_FitnessConfig()`.
- **Modified** `Tithe/Debug/OnboardingSeed.swift`: added `static func fitness(arguments:) ->
  (step: RedesignFitnessStep, unit: RedesignFitnessUnit, dial: (min: Double, max: Double, step:
  Double, value: Double)?)?`, parsing `-titheSeedFitness <fitGoal|fitTarget>
  [-titheSeedFitnessUnit steps|calories|minutes|workouts] [-titheSeedFitnessDial
  min,max,step,value]`. Unit defaults to `.steps` when absent (matches `FitGoalScreen`'s own
  default and `ScreenFixtures.redesignFitnessUnit`). Malformed dial values fall back to nil
  (override unapplied), same "no crash on a bad seed" approach as `parseGrants`. Read by
  `RedesignFitnessFlow` directly, not by `apply(to:arguments:)`, same seam as
  `permissions(arguments:)`.
- **Modified** `TitheTests/OnboardingSeedTests.swift`: 6 new tests for `fitness(arguments:)`.
- **Modified** `TitheTests/RedesignOnboardingContainerPinTests.swift`: added `"fitnessConfig"` to
  `wiredCases` (no longer eligible for shipped-fallback-parity comparison, same precedent as
  Task 2's `"amount"` addition; `unwired.count` stays comfortably above the `>= 9` sweep guard).
- **New** `TitheTests/RedesignFitnessMappingTests.swift`: 5 tests.
- **New** `TitheTests/RedesignFitnessFlowModelTests.swift`: 8 tests.
- **Modified** `Tithe.xcodeproj/project.pbxproj`: registered the three new production files and
  two new test files, 4 entries each (PBXBuildFile / PBXFileReference / Integration or TitheTests
  group / Sources phase), mirroring `RedesignAmountFlow.swift`'s and
  `RedesignAmountFlowTests.swift`'s own registration shape. `plutil -lint` clean; each filename
  appears exactly 4 times.
- **Not changed**: `Tithe/Debug/ScreenFixtures.swift` (`fitnessStepTarget = 1_500`,
  `redesignFitnessUnit = .steps` already present, per the brief); `Tithe/Debug/
  DebugScreenRouter.swift` (fixture call sites at `:503-506` keep the defaults, unchanged
  rendering confirmed by capture); `Tithe/Screens/Screen11_FitnessConfig.swift`,
  `Tithe/Services/OnboardingStore.swift`, `Tithe/OnboardingState.swift`, `Tithe/Utilities/
  CopyBank.swift`, `Tithe/Design/TitheDesignSystem.swift`, `Tithe/Models/ConsequenceRecord.swift`.

## Tests

`TitheTests/RedesignFitnessMappingTests.swift` (5):
- `test_stepsMapsToSteps`, `test_caloriesMapsToActiveCalories`,
  `test_minutesMapsToExerciseMinutes`, `test_workoutsMapsToSpecificWorkout`: each direction, each
  unit.
- `test_allFourCasesRoundTripInBothDirections`: full round-trip both ways, plus a `CaseIterable`
  sweep guard (`.count == 4` for both enums).

`TitheTests/RedesignFitnessFlowModelTests.swift` (8):
- `test_targetDefaultsToPolicyFloor`: steps → 8,000, workouts → 1 (named mutant target b).
- `test_continueFromGoalPrefersASavedBenchmarkOverThePolicyFloor`: a saved
  `stepsBenchmark` wins over the floor.
- `test_dialBoundsArePolicy`: steps 8,000...30,000 step 500; calories 100...1,500 step 50.
- `test_continueSavesSingleUnit`: recorder gets `(.exerciseMinutes, 45)` (named mutant target c).
- `test_backFromTargetReturnsToGoalWithoutSaving`.
- `test_backFromGoalLeavesTheSection`.
- `test_dialOverrideLandsOnFitTargetWithItsOwnValues`: a `DialOverride` produces
  `step == .fitTarget`, the override's own target/bounds/step, `isPolicyDriven == false`.
- `test_dialOverrideOnlyInDebug`: source-scan pin, `struct DialOverride` appears only inside a
  `#if DEBUG` region, nowhere outside one.

`TitheTests/OnboardingSeedTests.swift` (+6): `test_fitnessSeedParsesStepAndUnit`,
`test_fitnessSeedDefaultsUnitToSteps`, `test_fitnessSeedParsesTheDialOverride`,
`test_fitnessSeedIsNilWhenTheFlagIsAbsent`, `test_fitnessSeedIsNilOnAnUnrecognizedStep`,
`test_fitnessSeedDialIsNilOnAMalformedValue`.

### Focused run (all green)

Classes: `RedesignFitnessMappingTests`, `RedesignFitnessFlowModelTests`, `OnboardingSeedTests`,
`ReleaseFixtureBoundaryPinTests`, `DebugScreenRouterPinTests`, `RedesignOnboardingContainerPinTests`.

```
xcrun xcresulttool get test-results summary --path .../scratchpad/task3/focused-verify.xcresult
"result" : "Passed", "passedTests" : 58, "failedTests" : 0, "totalTestCount" : 58
```

Run three times across the session (once before the em-dash comment cleanup, once after, once
after the final mutant-revert round); 58/0/58 every time.

## Mutants

All three applied to the checked-in file, focused class re-run with its own
`-resultBundlePath`, seen to fail on exactly the named test, reverted, `shasum -a 256`
re-verified byte-identical to the pre-mutant hash.

**(a) swap two mapping cases.**
`RedesignFitnessMapping.swift`, `goalType(for:)`: `.calories → .exerciseMinutes`, `.minutes →
.activeCalories` (swapped).
- Before: `a949a185dc5ac42e8aed86193c65e8092a1c9e7c137b9ace703dd710fb878917`
- Bundle: `.../scratchpad/task3/mutant_a2.xcresult`
- Result: 6 of 5 assertions across `test_allFourCasesRoundTripInBothDirections`,
  `test_caloriesMapsToActiveCalories`, `test_minutesMapsToExerciseMinutes` failed as expected;
  `test_stepsMapsToSteps`/`test_workoutsMapsToSpecificWorkout` (untouched cases) still passed.
- Reverted; shasum re-verified: `a949a185dc5ac42e8aed86193c65e8092a1c9e7c137b9ace703dd710fb878917`
  (matches).

**(b) hardcode `defaultTarget` to 1,500.**
`RedesignFitnessFlowModel.swift`, `continueFromGoal()`: `state.target = saved.map(Double.init) ??
1500` (was `FitnessGoalPolicy.defaultTarget(for: mapped)`).
- Before: `4aa95b88d5760c34f11688febefa0ac7756a1fb5491e7115c49c3852aa5fb199`
- Bundle: `.../scratchpad/task3/mutant_b2.xcresult`
- Result: `test_targetDefaultsToPolicyFloor` failed as named (`("1500.0") is not equal to
  ("8000.0")` and `("1500.0") is not equal to ("1.0")`). 7 of 8 tests in the class still passed.
- Reverted; shasum re-verified: `4aa95b88d5760c34f11688febefa0ac7756a1fb5491e7115c49c3852aa5fb199`
  (matches).

**(c) save through the wrong unit regardless of the member's choice.**
`RedesignFitnessFlowModel.swift`, `continueFromTarget()`: `save(.steps, Int(state.target))`
(hardcoded `.steps`, was `save(mapped, Int(state.target))`).
- Before: `4aa95b88d5760c34f11688febefa0ac7756a1fb5491e7115c49c3852aa5fb199`
- Bundle: `.../scratchpad/task3/mutant_c2.xcresult`
- Result: `test_continueSavesSingleUnit` failed as named (`Optional(Tithe.FitnessGoalType.steps)`
  is not equal to `Optional(Tithe.FitnessGoalType.exerciseMinutes)`). 7 of 8 tests still passed.
- Reverted; shasum re-verified: `4aa95b88d5760c34f11688febefa0ac7756a1fb5491e7115c49c3852aa5fb199`
  (matches).

## Builds

- `xcodebuild build` (Debug, `tithe-p2a-sim`), `BUILD SUCCEEDED`.
- `xcodebuild build -configuration Release` (`tithe-p2a-sim`), `BUILD SUCCEEDED`. Confirms the
  Release-compile boundary: no `ScreenFixtures.`/`OnboardingSeed.` reference leaked outside `#if
  DEBUG`, no reference to `RedesignFitnessFlowModel.DialOverride` outside `#if DEBUG` (the two
  boundary pin tests both pass; the DialOverride source-scan pin above is an additional,
  narrower check the brief specifically asked for).
- Currency glyph pin: `grep -n '"\$' ` across `FitGoalScreen.swift`, `FitTargetScreen.swift`,
  `RedesignFitnessFlow.swift`, `RedesignFitnessFlowModel.swift`, `RedesignFitnessMapping.swift`,
  no match.

## Captures

Simulator `tithe-p2a-sim` (`A4A9C095-2498-4583-8DB7-53A7713106F0`).

Fixture route: `xcrun simctl launch ... com.takeyourtithe.tithe --args -titheScreen fitGoal` /
`fitTarget`.

Seeded route: `xcrun simctl spawn ... defaults write group.com.takeyourtithe.tithe
tithe.onboarding.isComplete -bool false` then `xcrun simctl launch ... --args
-titheSeedOnboarding fitnessConfig -titheSeedMethod wellbeing -titheSeedFitness fitGoal` /
`-titheSeedFitness fitTarget -titheSeedFitnessUnit steps -titheSeedFitnessDial 500,5000,250,1500`.

| node | fixture vs seeded `cmp` | compare.mjs | recorded (brief) | regression? |
|---|---|---|---|---|
| fitGoal | byte-identical (`cmp` exit 0) | 2.02% | 2.02% | no, exactly unchanged |
| fitTarget | byte-identical (`cmp` exit 0) | 3.56% | 3.56% | no, exactly unchanged |

Both percentages are the known residuals named in the brief (not re-tuned, per plan Global
Constraints). Byte-identity was re-verified twice: once right after the `isPolicyDriven` fix
(see below) and once more after the final em-dash comment cleanup and mutant-revert round, both
times `cmp` exit 0 on both nodes.

`fitTarget-live.png` (seeded `fitTarget`, steps, NO dial override:
`-titheSeedOnboarding fitnessConfig -titheSeedMethod wellbeing -titheSeedFitness fitTarget
-titheSeedFitnessUnit steps`): shows the policy band at the default, `8,000` steps, min label
`8,000`, max label `30,000`, empty track fill (`(8000-8000)/(30000-8000) = 0%`), exactly the
live-dial behavior ruling B3 describes. This is the expected divergence from the fixture's
500...5,000/1,500 and is not a bug.

**Finding caught by this comparison, fixed in this task.** The first `fitTarget-seeded` capture
(with the dial override) did NOT `cmp`-match the fixture: differed at byte 102721. Root cause:
`RedesignFitnessFlow` originally hardcoded `fillMode: .policy` for every `fitTarget` render,
including the DEBUG-override capture. With the override's bounds (500...5,000, non-zero floor),
`.policy` computes `fillMin: 500`, giving a fill fraction of `(1500-500)/(5000-500) = 22.2%`,
while the fixture route's `.prototype` mode computes `1500/5000 = 30%` (`FitTargetScreen`'s own
"track-fill asymmetry" doc comment already flags this exact disagreement). Fixed by adding
`FitnessFlowState.isPolicyDriven: Bool` (true for every policy-computed state, false only for
the one state a `DialOverride` produces) and reading it in `RedesignFitnessFlow.body` to choose
`fillMode`. After the fix, both `fitGoal` and `fitTarget` are byte-identical to their fixtures.

Screenshots: `/private/tmp/.../scratchpad/task3/shots/{fitGoal,fitTarget}-{fixture,seeded}.png`,
plus copies alongside the live walk at `/Users/irelandmcgill/Tithe/scratchpad/
redesign-phase0-evidence/part2-plan2/{fitGoal-seeded,fitTarget-seeded,fitTarget-fixture,
fitTarget-live}.png`.

## Live walk (Step 5)

Driven on-device via the iOS Simulator MCP tool (`mcp__Claude_Code_iOS_Simulator__control`,
`tap` action; `screenshot` action failed with `captureFailed` so screenshots were taken with
`xcrun simctl io ... screenshot` instead, same visual result). Real route, no fitness seed:
`-titheSeedOnboarding fitnessConfig -titheSeedMethod wellbeing`.

1. Landed on `fitGoal` with Steps pre-selected (matches `FitGoalScreen`'s own default). Tapped
   Minutes; selection moved to Minutes.
   `redesign-phase0-evidence/part2-plan2/fitness-live-01.png`.
2. Tapped Continue. Landed on `fitTarget` showing `30`, caption "minutes", min label `30`, max
   label `180` (the policy band for exerciseMinutes, per `FitnessGoalPolicy.minutesFloor/Cap`).
   `fitness-live-02.png`.
3. Tapped `+` twice: `30 → 35 → 40`.
   `fitness-live-03.png` (shows `40`).
4. Tapped Continue. The flow advanced past `.fitnessConfig` straight to `.paywall`
   (`OnboardingState.nextScreen`'s `.fitnessConfig` case routes directly there, `.notifications`/
   `.healthKitPriming` are both orphaned per that file's own comments); `Screen13_Paywall`'s
   first internal step is an "A FEW QUESTIONS" intake quiz, confirming `state.advance()` fired.
   `fitness-live-04.png`.

Read the App Group directly off the on-disk plist (`plutil -p
.../Containers/Shared/AppGroup/.../Library/Preferences/group.com.takeyourtithe.tithe.plist`,
after `xcrun simctl spawn ... defaults read group.com.takeyourtithe.tithe` returned a stale
cached snapshot missing the fresh keys, a known `simctl`/`cfprefsd` caching quirk, not a save
bug; the on-disk plist is the ground truth):

```
"tithe.onboarding.fitnessPrimaryType" => "exerciseMinutes"
"tithe.onboarding.activeMinutesBenchmark" => 40
"tithe.onboarding.activeMinutesEnabled" => false
```

All three match the brief's exact acceptance values.

## Commits

1. `01ddfa8`, `feat(redesign): fitness goal and target wired on the founder-ruled bands (plan 2
   Task 3)`, all production and test changes above (11 files changed, 645 insertions(+), 7
   deletions(-)). Base `6992324`.

## Concerns

- **Pre-existing test-suite regression discovered, not caused by this task.** A full-suite run
  (`xcodebuild test`, no `-only-testing`, `.../scratchpad/task3/full-final.xcresult`) shows 2
  failures out of 2027 tests, both in files this task never touched
  (`NodePairIdentityPinTests.testBothAmountScreensAreCallSitesOfTheOneSharedPicker`,
  `BranchesPinTests.testNoScreenFileTouchesShippedMoneyPathOrAmountPolicyFiles`). `git diff
  --stat HEAD` confirms this task's changes are confined to the six files listed above (plus the
  five new files); `AmountFutureScreen.swift` and `BranchContentBlocks.swift`, the files both
  failing tests assert against, are untouched by this task. Both pins assert against exactly the
  literals and boundary Task 2 (commit `6992324`) deliberately changed: `NodePairIdentityPinTests`
  expects the literal `"min: 10, max: 200, step: 5"` twice in `AmountFutureScreen.swift`, but
  Task 2's own `test_amountScreensReadBoundsFromThePolicyNotLiterals` asserts that exact literal
  is now ABSENT (bounds read from `RedesignAmountPolicy.titheBounds` instead);
  `BranchesPinTests` asserts none of the nine Branches screen files (including
  `BranchContentBlocks.swift`) reference `TitheAmountPolicy`, but Task 2's own
  `test_clampedCallsThroughToTitheAmountPolicyForTheTitheBounds` documents that
  `RedesignAmountPolicy.clamped` now calls through to `TitheAmountPolicy.clamp` for the tithe
  bounds. This looks like a genuine regression from Task 2 that a full-suite run would have
  caught but a focused run did not. Not fixed here: both failing tests and both files belong to
  Task 2's file scope, not Task 3's brief, and Task 3's own required gate (the focused classes
  plus the three named pin classes) is unaffected and green. Flagging for the controller/Task 7
  rather than silently patching another task's deliverables.
- **`isPolicyDriven` added beyond the brief's literal `FitnessFlowState`/model interface.** The
  brief specifies `FitnessFlowState { step, unit, target, bounds, stepSize }` with no fill-mode
  field. Without it, the DEBUG dial-override capture could not be made byte-identical to the
  fixture route (see the Captures section's "Finding caught by this comparison" above): the
  override's bounds have a non-zero floor, so `.policy` fill and the fixture's `.prototype` fill
  disagree numerically. Adding `isPolicyDriven: Bool` (true for every real state, false only for
  the one state a `DialOverride` produces) was the minimal fix; it is exercised by two existing
  tests (`test_dialBoundsArePolicy` now also asserts `isPolicyDriven == true`,
  `test_dialOverrideLandsOnFitTargetWithItsOwnValues` asserts `false`) and is documented in both
  the type's own doc comment and `RedesignFitnessFlow.body`'s comment at the call site. Disclosed
  rather than silently added since it is outside the brief's literal interface text.
- Simulator `defaults read group.com.takeyourtithe.tithe` (via `simctl spawn`) returned a stale
  snapshot during the live walk, missing keys the on-disk plist already had. Read the plist
  directly instead (see Live walk above). Noting this since a future capture/verification pass
  hitting the same quirk should not conclude a save silently failed without checking the plist
  file directly first.
