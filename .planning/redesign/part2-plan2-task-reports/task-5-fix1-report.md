# Task 5 fix round 1 report: the requesting state shows, not only lives in the model (ruling S7)

Base: 93e0824. Lane: `redesign-2026-09`, worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`.

## Status

DONE. The review's one Important finding (requesting-state disable/hide was enforced only in
`RedesignLinkFlowModel`, never visually, because the four link screens carried no hook to
receive it) is closed per ruling S7. All four screens now thread `isPrimaryEnabled`; the three
with a Later action also thread `showsLater`. `RedesignLinkFlow` passes both from the model's
state and its new `isVerifyingDestination`. Defaults keep every fixture-route render pixel
identical, confirmed by `cmp`. Nine new tests pass; the named mutant (o) was shown to fail and
was reverted with a `shasum` match. Full suite: 2068 total, 2064 passed, 4 skipped (pre-existing),
0 failed.

## Edits

- `Tithe/Screens/Redesign/LinkChooseScreen.swift` - added `isPrimaryEnabled: Bool = true` and
  `showsLater: Bool = true` to the explicit `init` and the stored properties; the pill's
  `enabled:` becomes `selection != nil && isPrimaryEnabled`; the quiet Later button is wrapped
  in `if showsLater { ... }`.
- `Tithe/Screens/Redesign/LinkCheckingScreen.swift` - added the same two properties (implicit
  memberwise init); pill becomes `TithePillButton(Copy.cta, enabled: isPrimaryEnabled, action:
  primaryAction)`; Later wrapped in `if showsLater { ... }`.
- `Tithe/Screens/Redesign/LinkConsentScreen.swift` - same two properties; pill becomes
  `TithePillButton(Copy.cta, enabled: isPrimaryEnabled, action: primaryAction)`; Later wrapped
  in `if showsLater { ... }`.
- `Tithe/Screens/Redesign/LinkCompleteScreen.swift` - added `isPrimaryEnabled: Bool = true` only
  (this screen never had a Later action); pill becomes `TithePillButton(Copy.cta, enabled:
  isPrimaryEnabled, action: primaryAction)`.
- `Tithe/Screens/Redesign/Integration/RedesignLinkFlowModel.swift` - added a computed
  `var isVerifyingDestination: Bool { bridge.isVerifyingDestination }` so the flow can read the
  bridge's own verifying flag (previously only `skip()` read it internally).
- `Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift` - all four call sites (`.choose`,
  `.checking`, `.consent`, `.complete`) now pass `isPrimaryEnabled: !model.state.isRequesting`;
  the three with a Later action (`.choose`, `.checking`, `.consent`) also pass
  `showsLater: !(model.state.isRequesting || model.isVerifyingDestination)`.
- `TitheTests/RedesignLinkFlowPinTests.swift` (new) - source-scan pins plus a small functional
  test of `isVerifyingDestination` and the chrome states; see Tests below.
- `Tithe.xcodeproj/project.pbxproj` - 1 new file registered, 4 entries (PBXBuildFile,
  PBXFileReference, group listing, Sources build phase), pattern
  `FitnessDebtManagerTests.swift`'s own four-entry registration.

No other file touched. `Screen9B_LinkAccounts.swift` was read only (its `:470-474` cited as the
shipped rule this fix round mirrors), never edited.

**Style note:** the brief requires new Swift comments to avoid em dashes (a stricter bar than
ruling S3, which exempted Swift comments from that sweep generally). The first drafts of the two
new doc comments in `LinkCompleteScreen.swift` and `RedesignLinkFlowModel.swift`, and several
comments in the new `RedesignLinkFlowPinTests.swift`, used one; all were rewritten with a colon,
semicolon, or plain period before the final test run above. The pre-existing comments these
files already carried (all four screens' own header notes, `RedesignLinkFlowModel`'s existing
doc comments) were left as-is, matching each file's own house style.

## Interfaces

- `LinkChooseScreen.init(initialSelection:primaryAction:secondaryAction:backAction:
  isPrimaryEnabled:showsLater:)`, defaults `true`/`true`.
- `LinkCheckingScreen`, `LinkConsentScreen`: implicit memberwise init gains
  `isPrimaryEnabled: Bool = true, showsLater: Bool = true` as trailing stored properties.
- `LinkCompleteScreen`: implicit memberwise init gains `isPrimaryEnabled: Bool = true` only.
- `RedesignLinkFlowModel.isVerifyingDestination: Bool` (computed, reads `bridge
  .isVerifyingDestination`).
- `TithePillButton`'s own `enabled:` parameter (`Tithe/Components/Redesign/TithePillButton.swift
  :90`) was reused as-is, unmodified - confirmed its signature before wiring
  (`init(_:style:enabled:width:borderAlpha:action:)`).

## Tests

New file `TitheTests/RedesignLinkFlowPinTests.swift`, 9 tests:

1. `testRedesignLinkFlowPassesIsPrimaryEnabledAtAllFourCallSites` - source-scan pin: exactly 4
   occurrences of `isPrimaryEnabled: !model.state.isRequesting` in `RedesignLinkFlow.swift`.
   **NAMED MUTANT (o) target.**
2. `testRedesignLinkFlowPassesShowsLaterAtTheThreeCallSitesThatHaveALater` - exactly 3
   occurrences of `showsLater: !(model.state.isRequesting || model.isVerifyingDestination)`.
3. `testLinkChooseScreenThreadsIsPrimaryEnabledIntoThePillAndGuardsLater`
4. `testLinkCheckingScreenThreadsIsPrimaryEnabledIntoThePillAndGuardsLater`
5. `testLinkConsentScreenThreadsIsPrimaryEnabledIntoThePillAndGuardsLater`
6. `testLinkCompleteScreenThreadsIsPrimaryEnabledButCarriesNoShowsLater` - also asserts the word
   `showsLater` never appears in this screen's code (comments stripped first).
7. `testEveryNewParameterDefaultsToTrue` - every new parameter's declared default is `true`
   (accounting for `LinkChooseScreen`'s explicit `init`, where the default text appears twice:
   the stored property and the init parameter).
8. `testModelExposesIsVerifyingDestinationFromTheBridge` - an idle stub bridge and a verifying
   stub bridge each round-trip through `RedesignLinkFlowModel.isVerifyingDestination`.
9. `testChromeStatesForIdleRequestingAndVerifying` - the three chrome states (idle, requesting,
   verifying-only) exercised directly against `LinkFlowState`/`isVerifyingDestination`.

### On the "pure `chrome(for:verifying:)` function" option

The brief's Tests item offered, as a preferred-but-conditional option, extracting a pure
`static func chrome(for state:verifying:) -> (primaryEnabled: Bool, showsLater: Bool)` and
testing idle/requesting/verifying against it. I did not extract it: the same brief's mandatory
Edit #2 requires `RedesignLinkFlow`'s four call sites to read the literal expressions
`isPrimaryEnabled: !model.state.isRequesting` / `showsLater: !(model.state.isRequesting ||
model.isVerifyingDestination)` inline (also the source-scan pins above, and the mutant target),
and test 1's own source-scan requires the literal text at the call site. Routing the call sites
through an extracted helper would either replace that literal text (failing the mandatory
literal-text pin) or leave two independent implementations of the same rule to drift apart. Test
9 (`testChromeStatesForIdleRequestingAndVerifying`) is the equivalent oracle - idle, requesting,
and verifying-only, exercised directly against `LinkFlowState` and `isVerifyingDestination`
without the extraction.

### Focused run

Final bundle (after the em-dash cleanup pass on new comments, described below)
`/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task5fix1/final-1789078291.xcresult`,
covering `RedesignLinkFlowModelTests`, `RedesignLinkFlowPinTests`, `NodePairIdentityPinTests`,
`BranchesPinTests`, `RedesignOnboardingContainerPinTests`, `DebugScreenRouterPinTests`:
**71/71 passed, 0 failed** (`xcrun xcresulttool get test-results summary`: `passedTests: 71,
failedTests: 0, totalTestCount: 71`).

Two earlier attempts preceded this: bundle `.../focused-1789077604.xcresult` failed with 2
assertion failures in `testEveryNewParameterDefaultsToTrue` (a test-authoring mistake, not a
product defect: `LinkChooseScreen`'s explicit `init` repeats the default literal, the other two
screens' implicit memberwise init does not; corrected); bundle
`.../focused-1789077666.xcresult` then passed 71/71 before the later comment-only em-dash
cleanup pass, re-verified by the final bundle above with the same 71/71 result.

### Full suite

Final bundle
`/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task5fix1/fullsuite-final-1789078339.xcresult`:
**2068 total, 2064 passed, 4 skipped (pre-existing), 0 failed.** (Task 5's own full-suite figure
was 2059 total; 2059 + 9 new tests = 2068, exactly the new total, no other test count moved. An
earlier full-suite run at bundle `.../fullsuite-1789077926.xcresult`, taken before the em-dash
cleanup pass on new comments, recorded the identical 2068/2064/4/0 split.)

`MIN_IOS_TESTS` floor (`scripts/ship-check.sh:74`) is 1997; 2068 clears it. This fix round is not
a floor-bump point per the plan's constraints (that happens after Task 1 and at the plan's end),
so the floor was left untouched.

## Named mutant (o)

Original `RedesignLinkFlow.swift` shasum (confirmed identical before mutation and after
restore):

```
5eb75ddfabf60818665e9de5079dc671214f5fcca3aa14f090ad6288d407ffbe  Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift
```

**Mutation:** hardcoded `isPrimaryEnabled: true` at the `.choose` call site (line 37), replacing
`isPrimaryEnabled: !model.state.isRequesting`, leaving the other three call sites and all
`showsLater:` lines untouched. Mutated shasum:

```
ecc1ebc329033d77beaef44ad569feaac967189b25a6e362694e860059e557f3  Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift
```

**Run against the mutant**, bundle
`/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task5fix1/mutant-o-1789077719.xcresult`
(`RedesignLinkFlowPinTests` only): 8/9 passed, 1 failed;
`testRedesignLinkFlowPassesIsPrimaryEnabledAtAllFourCallSites` failed as expected:
`XCTAssertEqual failed: ("3") is not equal to ("4")`.

**Revert:** the mutation was undone by reversing the single-line edit (restoring
`isPrimaryEnabled: !model.state.isRequesting`); `shasum -a 256` on the restored file matches the
original above exactly, and `diff` against a pre-mutation copy of the file reports no
differences.

**Re-run after revert** - bundle
`/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task5fix1/postrevert-1789077779.xcresult`:
`RedesignLinkFlowPinTests` 9/9 passed, 0 failed.

## Captures (Step 4)

Simulator `tithe-p2a-sim` (`A4A9C095-2498-4583-8DB7-53A7713106F0`), status bar overridden per
`05-VISUAL-VERIFICATION.md` §2. `DROP=/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`.
Fixture route (`-titheScreen <node>`) vs seeded route (`-titheSeedOnboarding linkAccounts
-titheSeedMethod future -titheSeedLink <step>`), both captured fresh this round to
`$DROP/build/shots/<node>-{fixture,seeded}-task5fix1.png`:

| node | seeded step | seeded vs fixture (this round) | fixture (this round) vs recorded `shots/<node>.png` |
|---|---|---|---|
| linkChoose | choose | byte-identical | byte-identical |
| linkChecking | checking | byte-identical | byte-identical |
| linkConsent | consent | byte-identical | byte-identical |
| linkComplete | complete | byte-identical | byte-identical |

All four `cmp` clean both ways: the new screen parameters default to values that reproduce the
fixture route exactly, and the seeded route (which now renders through the resolved
`!isRequesting` / `!(isRequesting || isVerifyingDestination)` expressions, both `true` at
capture time since the seeded bridge resolves synchronously) is unchanged from before this fix
round. No re-tune of compare.mjs percentages was needed or performed (this round did not
recapture against `reference/`, only against the pre-existing recorded `shots/` baseline, per
the brief's own captures instruction).

## Commands (representative)

```
# Build
xcodebuild -project Tithe.xcodeproj -scheme Tithe \
  -destination 'platform=iOS Simulator,id=A4A9C095-2498-4583-8DB7-53A7713106F0' \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a build

# Focused tests
xcodebuild test -project Tithe.xcodeproj -scheme Tithe \
  -destination 'platform=iOS Simulator,id=A4A9C095-2498-4583-8DB7-53A7713106F0' \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a \
  -only-testing:TitheTests/RedesignLinkFlowModelTests \
  -only-testing:TitheTests/RedesignLinkFlowPinTests \
  -only-testing:TitheTests/NodePairIdentityPinTests \
  -only-testing:TitheTests/BranchesPinTests \
  -only-testing:TitheTests/RedesignOnboardingContainerPinTests \
  -only-testing:TitheTests/DebugScreenRouterPinTests \
  -resultBundlePath <unique path>

# Full suite
xcodebuild test -project Tithe.xcodeproj -scheme Tithe \
  -destination 'platform=iOS Simulator,id=A4A9C095-2498-4583-8DB7-53A7713106F0' \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a \
  -resultBundlePath <unique path>

# Captures (per node, fixture then seeded)
xcrun simctl status_bar A4A9C095-2498-4583-8DB7-53A7713106F0 override --time 9:41 \
  --cellularBars 4 --batteryState charged --batteryLevel 100
xcrun simctl spawn A4A9C095-2498-4583-8DB7-53A7713106F0 defaults write \
  group.com.takeyourtithe.tithe tithe.onboarding.isComplete -bool false
xcrun simctl launch --terminate-running-process A4A9C095-2498-4583-8DB7-53A7713106F0 \
  com.takeyourtithe.tithe --args -titheScreen linkChoose
sleep 4
xcrun simctl io A4A9C095-2498-4583-8DB7-53A7713106F0 screenshot --type=png \
  "$DROP/build/shots/linkChoose-fixture-task5fix1.png"
# (repeated for linkChecking/linkConsent/linkComplete, and again with
#  -titheSeedOnboarding linkAccounts -titheSeedMethod future -titheSeedLink <step>)

# cmp
cmp "$DROP/build/shots/linkChoose-seeded-task5fix1.png" "$DROP/build/shots/linkChoose-fixture-task5fix1.png"
cmp "$DROP/build/shots/linkChoose-fixture-task5fix1.png" "$DROP/build/shots/linkChoose.png"
```

## Gap coverage

Closes the review's one Important finding: the requesting state (pill disabled, Later hidden)
now shows visually, on all four link screens, driven by the model's `state.isRequesting` and the
bridge's `isVerifyingDestination`, not only enforced inside the model's own guarded methods.

## Commit

`c726435` - `fix(redesign): link screens show the requesting state, pill disabled and Later hidden (plan 2 Task 5 fix round, S7)`

(`.superpowers/` is gitignored on this lane; this report is not part of the commit.)
