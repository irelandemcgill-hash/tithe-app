# Final review fix wave: Part 2 plan 2, the Branches section

One fix wave (ruling S9) covering the final review's I1 to I3 and M1 to M7, M9. M8 is parked
(test hygiene, later plan). Lane worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`,
branch `redesign-2026-09`, starting HEAD `d578232`.

## What changed, per finding

**I1**: `RedesignLinkFlowModel.complete()` (`Tithe/Screens/Redesign/Integration/RedesignLinkFlowModel.swift:140-148`)
now mirrors `linkSource()`/`linkDestination()`: guards on `state.isRequesting`, sets it, captures
`stepAtRequest`, awaits `bridge.recordCommitment()`, clears the flag, guards the step is
unchanged, then calls `onComplete()`. New tests in `TitheTests/RedesignLinkFlowModelTests.swift`:
`test_completeIgnoredWhileRequesting`, `test_staleCompleteAfterBackDoesNotAdvance`, both on the
file's existing `GatedBridge`, extended with an optional `commitmentGate: AsyncStream<Void>?` so
`recordCommitment()` can suspend the same way `requestLink()` already does; the production
seeded conformer (`SeededLinkAccountsBridge.recordCommitment()`) stays a synchronous no-op.
Named mutant (t): remove the stale-step guard; killed `test_staleCompleteAfterBackDoesNotAdvance`
(`XCTAssertEqual failed: ("1") is not equal to ("0")`).

**I2**: extracted `static func charity(for rowID: String, in catalogue: [Charity]) -> Charity?`
on `RedesignCharityFlow` (`Integration/RedesignCharityFlow.swift:75-77`); both `resolve` branches
in `init` now call it (the live branch against the real catalogue, the spec-placeholder branch
against a placeholder catalogue built from `RedesignCause.allCases`). Rewrote
`test_pickResolvesTheTappedRowToItsCharity` (the tautology) into three pins on the extracted
function: a hit, a miss, and the spec-placeholder branch. Named mutant (u): `return
catalogue.first` killed all three new tests plus the pre-existing hit-adjacent assertions
(4 failures total).

**I3**: added `BranchesPinTests.testFitnessScreensAndFlowNeverRenderACurrencyGlyph`, a
source-scan (comments stripped via the file's existing `codeOnly`) over `FitGoalScreen.swift`,
`FitTargetScreen.swift`, `Integration/RedesignFitnessFlow.swift`, asserting no `"$` occurrence
(the substring check, not a bare `$`, because `$0`/`$value` (a closure shorthand argument, a
`Binding` projection) are ordinary Swift syntax already present in these files and are not
currency glyphs). Named mutant (v): prepend `$` to `FitTargetScreen`'s `TitheAmountBlock`
`value:` argument, killed the new pin.

**M1**: corrected the comment at `RedesignLinkFlow.swift:9-16`: the `linkConsent` account row
is not populated on either route today, and populating it is a Designer/Founder carried item,
not work Task 6 already assigned itself (its patch has no `RedesignLinkFlow` call site adding
it). No parameter added.

**M2**: injected `loadBenchmark: (FitnessGoalType) -> Int?` into `RedesignFitnessFlowModel`
beside `save`; `RedesignFitnessFlow` builds it from the container's own `OnboardingStore` (a new
private `loadBenchmark(from:)` static helper, same per-unit key mapping the removed
`savedBenchmark(for:)` used). Dropped the model's internal `OnboardingStore()` construction and
the now-unneeded `store`/`setUp`/`tearDown` in `RedesignFitnessFlowModelTests.swift`; the
benchmark-preference test now injects `loadBenchmark` directly, and a new
`test_continueFromGoalFallsBackToPolicyFloorWhenNoBenchmarkIsSaved` pins the nil-benchmark path.

**M3**: moved `let seed = Self.seed()` inside the `#if DEBUG` branch in
`RedesignFitnessFlow.swift:17-19` (the `#else` branch never read it); confirmed no new warning
for this file in the Release build run as part of `scripts/ship-check.sh`.

**M4**: deleted `testChromeStatesForIdleRequestingAndVerifying` from
`RedesignLinkFlowPinTests.swift` (the two count pins above it, plus the model-level tests in
`RedesignLinkFlowModelTests`, are the real proof).

**M5**: `test_dialOverrideOnlyInDebug` now treats `#else` as leaving the DEBUG region (a
boolean `insideDebugBranch` reset on both `#else` and `#endif`), mirroring
`RedesignOnboardingContainerPinTests`'s own `inDebugOnlyBranch` normaliser, rather than a depth
counter that only decremented on `#endif`.

**M6**: `part2-plan2-report.md` section 6: restored the B3 ruling quote verbatim from the plan
(backticks and the U+2212 minus signs in `(value − floor) / (cap − floor)` kept exactly), and
rewrote the closing paragraph to say the B rulings (B1 to B6) are quoted verbatim (they contain
no em dashes, so nothing needed normalising), and only the S rulings (S1 to S8, which do use em
dashes in `progress.md`) have their em dashes rendered as semicolons, per ruling S3.

**M7**: the plan's own state matrix (`2026-09-10-redesign-branches.md`, section 3) now reads
"allowed; a stale outcome is discarded (Task 5 pin)" for Back on both the requesting and
verifying-destination rows, matching Task 5's interface and
`test_staleOutcomeAfterBackIsDiscarded`, which the shipped code already followed.

**M9**: `task-6-report.md:166`: "No redesign surface for a link failure today." became "No
redesign surface for a failed link today." No other instance of "failure" in that file's prose
(the one other hit, "three follow-on assertion failures" at line 143, is XCTest's own technical
vocabulary describing a mutation test's run output, not member-facing or product prose).

**M8**: parked per ruling S9: added to `part2-plan2-report.md` section 8's carried items as
test hygiene for a later plan (consolidate the five copies of the `sourceFile`/`codeOnly`
source-scan walker into one `TitheTests/SourceScan.swift`). No walkers were consolidated in this
wave.

Also added a note of this fix wave to the report's section 1 (outcome) and section 7 (commits).

## Mutants: bundles and shasums

| mutant | file | before sha256 | after (mutant) sha256 | bundle | result |
|---|---|---|---|---|---|
| (t) remove the stale-step guard in `complete()` | `RedesignLinkFlowModel.swift` | `1dbf3d9b07ede2ee36819311d9afbb0625c087d6558c95ac236175b91509c55b` | `77d5503cc2a5822d958d0c9229408499dc60853bec1719405be302be35e784a9` | `.../scratchpad/mutant-t-1789091842.xcresult` | 1 failure (`test_staleCompleteAfterBackDoesNotAdvance`), reverted, shasum restored exactly |
| (u) `return catalogue.first` | `RedesignCharityFlow.swift` | `fefc3ef9b9cbd8ee1ca5a845fab4f53e7aee78f44abd5682a605f9cee533c059` | `1fc3c6f8d557567af666025ab45250ed6b77e5dea084d38512479503d913864e` | `.../scratchpad/mutant-u-1789092430.xcresult` | 4 failures (hit, miss, spec-placeholder, plus a knock-on), reverted, shasum restored exactly |
| (v) prepend `$` to `FitTargetScreen`'s value formatting | `FitTargetScreen.swift` | `ce9ce34c3284652e77d0509dffa384b5bb523f72f857856500fb3dfb378dc9e1` | `3b1839b913905d19f515e14e13d3b7cd0924135191b7c160fc8cab14c65ee30f` | `.../scratchpad/mutant-v-1789092524.xcresult` | 1 failure (`testFitnessScreensAndFlowNeverRenderACurrencyGlyph`), reverted, shasum restored exactly |

All three restored files were re-hashed immediately before the final commit and matched these
"before" shasums exactly (no drift from later comment edits in the same files).

## Tests

Focused run (76 tests, `BranchesPinTests`, `RedesignCharityFlowTests`,
`RedesignFitnessFlowModelTests`, `RedesignLinkFlowModelTests`, `RedesignLinkFlowPinTests`,
`RedesignOnboardingContainerPinTests`, `ReleaseFixtureBoundaryPinTests`): 76/76 passed, bundle
`.../scratchpad/focused-final-fix-1789091782.xcresult`.

Full suite (foreground, `xcodebuild test -scheme Tithe -destination
id=A4A9C095-2498-4583-8DB7-53A7713106F0`, DerivedData `tithe-redesign-p2a`), final run after the
em-dash comment cleanup, bundle
`/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/fullsuite-final-fix-postcomments-1789093321.xcresult`:
`xcresulttool get test-results summary`: **2073 total, 2069 passed, 4 skipped, 0 failed.**

Arithmetic: 2068 (prior floor) + 2 (I1: `test_completeIgnoredWhileRequesting`,
`test_staleCompleteAfterBackDoesNotAdvance`) + 2 (I2 net: one tautological test removed, three
pins on `charity(for:in:)` added) + 1 (I3: the currency-glyph pin) + 1 (M2:
`test_continueFromGoalFallsBackToPolicyFloorWhenNoBenchmarkIsSaved`) - 1 (M4: the vacuous chrome
test deleted) = 2073, matching the measured total exactly.

`MIN_IOS_TESTS` moved `2068 -> 2073` (`scripts/ship-check.sh:74`), history line appended to
`scripts/ship-check-history.md`. `TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh` exited 0
(iOS 2073/4/0, backend 104/104, Release build clean, amount-clamp guard clean).

## Visual verification (item 13)

Re-captured, `DROP=/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`,
simulator `tithe-p2a-sim` (`A4A9C095-2498-4583-8DB7-53A7713106F0`), status bar overridden per
`05-VISUAL-VERIFICATION.md` §2, files tagged `-finalfix`:

| node | seeded vs fixture (this round) | fixture (this round) vs recorded `shots/<node>.png` |
|---|---|---|
| linkChoose | byte-identical | byte-identical |
| linkChecking | byte-identical | byte-identical |
| linkConsent | byte-identical | byte-identical |
| linkComplete | byte-identical | byte-identical |
| fitGoal | byte-identical | byte-identical |
| fitTarget | byte-identical | byte-identical |

All four link nodes were re-captured (the task asked for at least `linkComplete`, since the I1
fix touched `RedesignLinkFlowModel`'s shared model file) plus `fitGoal`/`fitTarget` (the M2/M3
fix). All six `cmp` clean both ways: the I1 guard only changes `complete()`'s behavior on a
Continue tap the static capture never performs (the seed lands directly on the `.complete` step
without calling `complete()`), and the M2/M3 changes are a dependency-injection refactor with no
render-path change.

## Money-path and untouchable files

None edited. `git status --short` after the three commits landed shows a clean tree; the only
files touched across this wave: `Tithe/Screens/Redesign/Integration/{RedesignLinkFlowModel,
RedesignLinkFlow,RedesignCharityFlow,RedesignFitnessFlow,RedesignFitnessFlowModel}.swift`,
`Tithe/Screens/Redesign/FitTargetScreen.swift` (mutant only, reverted, not part of any commit),
`TitheTests/{BranchesPinTests,RedesignCharityFlowTests,RedesignFitnessFlowModelTests,
RedesignLinkFlowModelTests,RedesignLinkFlowPinTests}.swift`, `scripts/ship-check.sh`,
`scripts/ship-check-history.md`, `.planning/plans/2026-09-10-redesign-branches.md`,
`.planning/redesign/part2-plan2-report.md`,
`.planning/proposals/2026-09-10-link-accounts-live-bridge-reports/task-6-report.md`. No new
user-facing strings, no new `#if REDESIGN_ENABLED` site. New Swift comments checked for em
dashes and corrected where found (`RedesignLinkFlow.swift`, `BranchesPinTests.swift`,
`RedesignCharityFlowTests.swift`, `RedesignFitnessFlowModelTests.swift`,
`RedesignLinkFlowModelTests.swift`, `RedesignLinkFlowPinTests.swift`); prose files checked for
em dashes, exclamation points, emoji, and the banned-word list (one false-positive match on
"allowed" containing "owed" as a substring, not the banned word).

## Commits

1. `26ccb15` `fix(redesign): link complete guarded, charity resolve pinned, fitness currency pin and injected benchmark read (plan 2 final review)`
2. `0d1a9e8` `chore(gate): bump iOS test floor 2068 -> 2073 (plan 2 final-review pins)`
3. `149a110` `docs(redesign): plan 2 report and plan text corrected (final review M6, M7, M9)`

## Concerns

None blocking. M8 remains parked (five duplicated `sourceFile`/`codeOnly` walkers) per ruling
S9, recorded as a carried item in `part2-plan2-report.md` section 8 for a later test-hygiene
plan.
