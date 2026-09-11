# Task 2 report: Amount, both paths

Status: DONE

## Summary

Wired the amount node (G3, G4) behind `RedesignAmountFlow`, collapsed the second clamp in
`RedesignAmountPolicy.clamped` into a call-through to `TitheAmountPolicy.clamp` for the tithe
amount's own bounds (ruling B1), sourced `AmountFutureScreen`/`AmountCauseScreen`'s bounds from
the policy instead of `10`/`200` literals, widened the ship-check amount-clamp guard to the
redesign directories, and seeded `state.titheAmount` for the `.amount` DEBUG route so the seeded
capture is byte-identical to the fixture capture.

## Files changed

- **New** `Tithe/Screens/Redesign/Integration/RedesignAmountFlow.swift`, thin flow over
  `AmountFutureScreen`/`AmountCauseScreen`, same shape as `RedesignAppSelectionFlow`. `init(path:
  initialValue:onContinue:onBack:)` per ruling S1 (init-only, no `@EnvironmentObject`). Pure
  `static func screen(for:) -> AmountScreenKind` maps `.future → .future`, `.philanthropy →
  .cause`, `.fitness → .future` (defensive default; unreachable in practice, pinned below).
- **Modified** `Tithe/Components/Redesign/BranchContentBlocks.swift`, `RedesignAmountPolicy`:
  - added `static var titheBounds: (min: Double, max: Double)` = `(TitheAmountPolicy.floor,
    TitheAmountPolicy.cap)`.
  - `clamped(_:min:max:)` now calls through to `TitheAmountPolicy.clamp(value)` when `min ==
    TitheAmountPolicy.floor && max == TitheAmountPolicy.cap`; any other bounds (`fitTarget`'s
    500...5000) keep the original `Swift.min(max, Swift.max(min, value))` arithmetic unchanged ,
    verified `FitTargetScreen` still compiles and its own bounds are untouched.
- **Modified** `Tithe/Screens/Redesign/AmountFutureScreen.swift`, both `AmountPickerScreen` call
  sites (`AmountFutureScreen.body`, `AmountCauseScreen.body`) now pass `min:
  RedesignAmountPolicy.titheBounds.min, max: RedesignAmountPolicy.titheBounds.max` instead of the
  `10`/`200` literals. `step: 5` and the `"$10"`/`"$200"` display labels are untouched (spec
  copy, not policy-derived). Numerically identical (10.0/200.0 either way), rendering is
  byte-for-byte unchanged, confirmed by the capture step below.
- **Modified** `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift`, `.amount`
  now renders `RedesignAmountFlow(path: RedesignPathMapping.path(for: state.selectedMethod ??
  .future), initialValue: state.titheAmount, onContinue: { value in state.titheAmount = value;
  state.advance() }, onBack: { state.goBack() })`, replacing `Screen9_Amount()`.
- **Modified** `Tithe/Debug/OnboardingSeed.swift`, `apply(to:arguments:)` now sets
  `state.titheAmount = ScreenFixtures.redesignAmountInitialValue` when the seeded screen is
  `.amount`, mirroring how `appSelectionSet(arguments:)` seeds what a screen shows for capture.
  DEBUG-only (the whole file already is); does not breach the Release-compile boundary
  (`ReleaseFixtureBoundaryPinTests` passes, see below).
- **Modified** `scripts/ship-check.sh`, the amount-clamp literal guard now sweeps
  `Tithe/Screens/Schedules/ScheduleEditorView.swift`, `Tithe/Screens/Redesign/*.swift`, and
  `Tithe/Screens/Redesign/Integration/*.swift` (same `^[^/]*min\(max\(` regex).
  `Tithe/Components/Redesign/` is deliberately excluded (`TitheHoldButton.swift:63`'s progress
  clamp lives there and is not an amount).
- **New** `TitheTests/RedesignAmountFlowTests.swift`, 9 tests (below).
- **Modified** `TitheTests/OnboardingSeedTests.swift`, 2 new tests for the amount seed.
- **Modified** `TitheTests/RedesignOnboardingContainerPinTests.swift`, added `"amount"` to
  `wiredCases` (no longer eligible for shipped-fallback-parity comparison; `unwired.count` stays
  10, still above the `>= 9` sweep guard).
- **Modified** `Tithe.xcodeproj/project.pbxproj`, registered `RedesignAmountFlow.swift` (4
  entries: PBXBuildFile/PBXFileReference/Integration group/Sources phase, mirroring
  `RedesignAppSelectionFlow.swift`'s `name=`/`path=`/`SOURCE_ROOT` form) and
  `RedesignAmountFlowTests.swift` (4 entries mirroring `RedesignPathMappingTests.swift`'s
  `path=`/`"<group>"` form).

## Tests

`TitheTests/RedesignAmountFlowTests.swift` (9 tests, house convention: no ViewInspector, pure
logic tested directly, wiring pinned by source scan):

- `test_pathPicksScreen`, future → future, philanthropy → cause.
- `test_fitnessMapsToFutureAsAnUnreachableDefensiveDefault`, `.fitness → .future`, with the
  doc-comment explanation the brief asked for.
- `test_theContainerNeverReachesAmountOnTheFitnessPath`, source scan proving
  `OnboardingState.nextScreen`'s `.appSelection` branch routes `.wellbeing` to `.fitnessConfig`
  before `.amount` is ever reached.
- `test_clampedCallsThroughToTitheAmountPolicyForTheTitheBounds`, `RedesignAmountPolicy.clamped(5,
  min: TitheAmountPolicy.floor, max: TitheAmountPolicy.cap) == TitheAmountPolicy.clamp(5)` (== 10)
  and the same at 250 (== 200).
- `test_clampedKeepsLocalArithmeticForNonTitheBounds`, 500...5000 bounds (fitTarget's) still
  clamp with the plain arithmetic.
- `test_boundsEqualPolicy`, `titheBounds.min/.max == TitheAmountPolicy.floor/.cap` (== 10/200).
- `test_amountScreensReadBoundsFromThePolicyNotLiterals`, source scan: no `min: 10, max: 200`
  literal in `AmountFutureScreen.swift`; both screens read `titheBounds.min`/`.max`.
- `test_continueWritesThroughTheCallback`, constructs `RedesignAmountFlow` directly, calls the
  stored `onContinue` closure with a value already put through `RedesignAmountPolicy.clamped`
  (the only shape `AmountPickerScreen`'s stepper ever produces), asserts the recorder receives it.
- `test_bodyForwardsCallbacksStraightThroughForBothScreens`, source scan: `body` wires
  `primaryAction: onContinue, backAction: onBack` verbatim for both screens (no wrapping).

`TitheTests/OnboardingSeedTests.swift` (+2):
- `test_amountSeedSetsTitheAmountToTheFixtureValue`.
- `test_nonAmountSeedLeavesTitheAmountUntouched`.

### Focused run (all green)

Classes: `RedesignAmountFlowTests`, `RedesignPathMappingTests`, `RedesignOnboardingContainerPinTests`,
`OnboardingSeedTests`, `DebugScreenRouterPinTests`, `ReleaseFixtureBoundaryPinTests`.

```
xcrun xcresulttool get test-results summary --path .../scratchpad/task2-run2.xcresult
"result" : "Passed", "passedTests" : 50, "failedTests" : 0, "totalTestCount" : 50
```
(First run, `task2-run1.xcresult`, same 50/0/50 before the mutant round; re-run after reverting
both mutants, `task2-run2.xcresult`, 50/0/50 again.)

## Mutants

Both applied to the checked-in file, focused class re-run with its own `-resultBundlePath`, seen
to fail on the named test, reverted, `shasum -a 256` re-verified byte-identical to the
pre-mutant hash.

**(a) swap the path mapping (future → cause).**
`RedesignAmountFlow.swift`, `screen(for:)`: `case .future: return .cause` (was `.future`).
- Before: `5485d085abbcd29c84c8c93706615c4b441bc2bae566b068468908d1ece40f00`
- Bundle: `.../scratchpad/mutantA.xcresult`
- Result: `test_pathPicksScreen` failed, `XCTAssertEqual failed: ("cause") is not equal to
  ("future")`. All 8 other tests in the class still passed.
- Reverted; shasum re-verified: `5485d085abbcd29c84c8c93706615c4b441bc2bae566b068468908d1ece40f00`
  (matches).

**(b) restore the local arithmetic in `clamped` for the tithe bounds with a different cap.**
`BranchContentBlocks.swift`, `RedesignAmountPolicy.clamped`: inside the `min ==
TitheAmountPolicy.floor && max == TitheAmountPolicy.cap` branch, `return Swift.min(300,
Swift.max(min, value))` (was `TitheAmountPolicy.clamp(value)`).
- Before: `04de8c7b69dcf12fd91139fadfa195d1281d84cd763ed1a2c7254152a5266f2f`
- Bundle: `.../scratchpad/mutantB.xcresult`
- Result: `test_clampedCallsThroughToTitheAmountPolicyForTheTitheBounds` failed as named
  (`("250.0") is not equal to ("200.0")`, both assertions). `test_continueWritesThroughTheCallback`
  also failed incidentally (it feeds a clamped-250 value through), which is expected, that test
  depends on the same clamp. 7 of 9 tests still passed.
- Reverted; shasum re-verified: `04de8c7b69dcf12fd91139fadfa195d1281d84cd763ed1a2c7254152a5266f2f`
  (matches).

## Ship-check guard

Ran the widened grep directly (same command the script now runs):

```
grep -nE '^[^/]*min\(max\(' Tithe/Screens/Schedules/ScheduleEditorView.swift \
  Tithe/Screens/Redesign/*.swift Tithe/Screens/Redesign/Integration/*.swift
# exit 1 (no match), guard passes
```

`bash -n scripts/ship-check.sh`, syntax OK.

## Builds

- `xcodebuild build-for-testing` (Debug, `tithe-p2a-sim`), succeeded after registering
  `RedesignAmountFlow.swift` in the `Tithe` target (the first attempt failed with `cannot find
  'RedesignAmountFlow' in scope` because only the test file had been added to the pbxproj ,
  fixed by adding the four production-file entries too, mirroring
  `RedesignAppSelectionFlow.swift`'s registration).
- `xcodebuild build -configuration Release` (`tithe-p2a-sim`), `BUILD SUCCEEDED`, no errors.
  Confirms the Release-compile boundary holds (no `ScreenFixtures.`/`OnboardingSeed.` reference
  leaked outside `#if DEBUG` in the touched redesign files, also directly pinned by
  `ReleaseFixtureBoundaryPinTests`, both tests pass).

## Captures

Simulator `tithe-p2a-sim` (`A4A9C095-2498-4583-8DB7-53A7713106F0`), status bar overridden
(`9:41`, 4 bars, charged/100%) per the runbook.

Fixture route: `xcrun simctl launch ... com.takeyourtithe.tithe --args -titheScreen amountFuture`
/ `amountCause` (confirmed exact launch-arg name is `-titheScreen`, not `-titheDebugScreen`, by
reading `TitheApp.swift:781`).

Seeded route: `xcrun simctl spawn ... defaults write group.com.takeyourtithe.tithe
tithe.onboarding.isComplete -bool false` then `xcrun simctl launch ... --args
-titheSeedOnboarding amount -titheSeedMethod future` / `cause`.

| node | fixture vs seeded `cmp` | compare.mjs | previously recorded | regression? |
|---|---|---|---|---|
| amountFuture | byte-identical (`cmp` exit 0) | 3.93% | 3.93% | no, exactly unchanged |
| amountCause | byte-identical (`cmp` exit 0) | 3.96% | 3.96% | no, exactly unchanged |

Both percentages are the known residuals named in the brief (not re-tuned, per plan Global
Constraints, "the residuals in G20 are recorded, not re-tuned"). They are provably unchanged
rather than merely re-measured: `AmountFutureScreen`/`AmountCauseScreen`'s stepper bounds went
from the literals `10`/`200` to `RedesignAmountPolicy.titheBounds.min/.max`, which evaluate to
the same `Double` values (10.0/200.0), the view hierarchy receives numerically identical input,
so a byte-for-byte-identical render (and identical diff percentage) is the expected, not merely
observed, outcome.

Shots saved to `$DROP/build/shots/`: `amountFuture-fixture-task2.png`,
`amountFuture-seeded-task2.png`, `amountCause-fixture-task2.png`,
`amountCause-seeded-task2.png`, plus the canonical `amountFuture.png`/`amountCause.png` copies
`compare.mjs` reads from.

No landmark-measure pass beyond the above was run: since the two screens' rendering is provably
byte-identical to before this task's edits (same input values, same view tree), there is nothing
new to measure, the existing recorded 3.93%/3.96% residuals from the registration round already
cover it. Full landmark-measure documentation across all nine nodes belongs to Task 7's aggregate
report per the plan's own step breakdown.

## Commits

1. `6992324`, `feat(redesign): amount node wired for Future and Philanthropy; one clamp (plan 2
   Task 2)`, all production and test changes above (10 files changed, 298 insertions(+), 6
   deletions(-)).

## Concerns

- None blocking. One judgment call, disclosed: the brief's Step 2 text says both "expose
  `RedesignAmountPolicy.titheBounds` from the policy" and (in the Facts section) "replace those
  literals with `TitheAmountPolicy.floor` / `.cap`" at the two call sites. I implemented both
  call sites reading `RedesignAmountPolicy.titheBounds.min/.max` (which itself is defined as
  `(TitheAmountPolicy.floor, TitheAmountPolicy.cap)`) rather than having the two call sites name
  `TitheAmountPolicy.floor`/`.cap` directly, this satisfies "read the policy's bounds, not a
  literal" either way and keeps a single well-named seam (`titheBounds`) other future callers can
  reuse, consistent with "expose `titheBounds`... `AmountPickerScreen` reads those." Did not stop
  to ask since both readings converge on the same non-literal, policy-sourced value and the
  brief's own two sentences are consistent with this choice.
- `RedesignOnboardingContainerPinTests.wiredCases` had to gain `"amount"` (not explicitly named
  in the brief's file list, but required for `test_unwiredCasesFallBackToTheShippedViews` to keep
  passing once `.amount` stops matching the shipped `Screen9_Amount()` fallback body). Flagged
  here rather than silently included, this is exactly the class of test-suite maintenance the
  container pin test's own docstring anticipates ("Plan 2 edits exactly these wired cases next").
