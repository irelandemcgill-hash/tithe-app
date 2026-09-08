# Task 2 report — Path mapping, onboarding container, Gate 1, seed (8 statement nodes)

Branch `redesign-2026-09`, worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`.
Commit: `34b4615712e75f2fca4adf6077c2cbe69654fc62`.

## What was implemented

1. **`Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift`** — `RedesignPathMapping.path(for: TitheMethod) -> RedesignOnboardingPath` and `.method(for: RedesignOnboardingPath) -> TitheMethod`, exactly as the brief specifies (Step 2, verbatim).

2. **`Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift`** — `RedesignOnboardingContainerView: View` with `@EnvironmentObject var state: OnboardingState` copied verbatim from the shipped container's line 4. Exhaustive `switch state.currentScreen` over all 23 `OnboardingScreen` cases, no `default:`. Wired to redesign screens: `manifesto, thesis, problem, tagline, howItWorks, redirect (fork), pathConcrete, theDeal`. Every other case falls back to the exact shipped expression from `OnboardingContainerView.swift:12-102` (byte-for-byte verified by `diff` against the shipped file — see Self-review below): `.intent → Screen5_Intent()`, `.algorithmAudit → AuditFlowView(onComplete:onSkip:)`, `.familyControls → PermissionsSequenceView()`, `.appSelection → Screen8_AppSelection()`, `.signIn → Screen3_SignIn()`, `.amount → Screen9_Amount()`, `.kycCollection → Color.clear.onAppear { state.advance() }`, `.linkAccounts → Screen9B_LinkAccounts()`, `.healthKitPriming → Color.clear.onAppear { state.advance() }`, `.fitnessConfig → Screen11_FitnessConfig()`, `.notifications → Color.clear.onAppear { state.advance() }`, `.paywall → Screen13_Paywall()`, `.startingSchedule → StartingScheduleFlowView(onSuede: true, onFinish: { state.advance() })`, `.celebration → Screen14_Celebration()`, `.charityPicker → Screen9C_CharityPicker()`.

   **Ruling 1 applied**: `ForkScreen` has no `backAction` parameter (`ForkScreen.swift:57-59`), so `.redirect` calls `ForkScreen(initialSelection:primaryAction:)` only — no back navigation on that screen in the redesign container. Noted inline in the file and in Concerns below.

   **Ruling 2 applied**: `.linkAccounts` uses `Screen9B_LinkAccounts()` and `.fitnessConfig` uses `Screen11_FitnessConfig()` — the two corrected names from the ruling (the brief's own sketch had these wrong).

3. **`Tithe/TitheApp.swift`** — Gate 1 route point only (**ruling 5**: no other part of `TitheApp.swift` touched). `#if REDESIGN_ENABLED / #else / #endif` wrapped in a `Group { … }`; the full `.environmentObject(...)` modifier chain applies to the `Group`, so both branches get identical modifiers (**ruling 7**):
   ```swift
   Group {
       #if REDESIGN_ENABLED
       RedesignOnboardingContainerView()
       #else
       OnboardingContainerView()
       #endif
   }
       .environmentObject(onboardingState)
       ... (unchanged chain)
   ```

4. **`Tithe/Debug/OnboardingSeed.swift`** — `#if DEBUG` enum `OnboardingSeed` with `screen(named:)`, `method(named:)`, and `apply(to:arguments:) -> Bool`, verbatim from the brief. Reuses `arguments.value(after:)` from `Tithe/Debug/DebugScreenRouter.swift:781` (not redefined). Header comment names the prior `TITHE_START_SCREEN`/`TITHE_START_METHOD` env-var seed as the earlier seam and notes this seed runs after it and wins when both are set.

5. **`Tithe/OnboardingState.swift`** — **ruling 5 applied**: the seed is called exactly once, from `init()`'s existing `#if DEBUG` block, immediately after `applyDebugStartOverridesIfNeeded()`:
   ```swift
   #if DEBUG
   applyDebugStartOverridesIfNeeded()
   OnboardingSeed.apply(to: self, arguments: ProcessInfo.processInfo.arguments)
   #endif
   ```
   Not placed in `TitheApp.body` (which would re-seed on every `@Published` re-render and trap the flow). `TitheApp.swift`'s `#if DEBUG` router region (`-titheScreen`, lines ~718-753) was **not** touched, per the ruling.

6. **Tests**: `TitheTests/RedesignPathMappingTests.swift`, `TitheTests/RedesignOnboardingContainerPinTests.swift` (with **ruling 3**: `guard !name.isEmpty else { return nil }` added to `screenCases`'s parser, fixing the `case .thesis, .problem, …` multi-case line inside `usesAppChrome`'s nested switch — without it, that line would parse to an empty name and fail `s.contains("case .:")`; with **ruling 4**: the brief's dead `cases`/`_ = cases` block omitted entirely), `TitheTests/OnboardingSeedTests.swift` — all otherwise verbatim from the brief.

7. **`Tithe.xcodeproj/project.pbxproj`** — registered all 6 new source files (PBXBuildFile + PBXFileReference + Sources build phase, app target for `Tithe/...`, TitheTests target for `TitheTests/...`), plus a new `Integration` PBXGroup nested under the `Redesign` screens group (`HMIDGRP1`) holding the two new screen-layer files, matching the sibling `ForkScreen.swift` file-reference convention (`name=`, `path=Tithe/Screens/Redesign/Integration/<file>.swift`, `sourceTree=SOURCE_ROOT`). Test files use the `TitheTests` group's own convention (`path=<file>.swift`, `sourceTree="<group>"`). `plutil -lint` passed after every edit.

## TDD evidence per pin

### Pin 1 — `RedesignPathMappingTests`
- RED: `xcodebuild test ... -only-testing:TitheTests/RedesignPathMappingTests` (test file registered, `RedesignPathMapping.swift` not yet created) →
  `error: cannot find 'RedesignPathMapping' in scope` (repeated across both test methods) — compile error, build failed, **TEST FAILED**.
- GREEN: same command after adding `RedesignPathMapping.swift` and registering it →
  `Executed 2 tests, with 0 failures (0 unexpected)` — **TEST SUCCEEDED**.

### Pin 2 — `RedesignOnboardingContainerPinTests`
- RED: `xcodebuild test ... -only-testing:TitheTests/RedesignOnboardingContainerPinTests` (test file registered; container file not yet created/registered) →
  `caught error: "Error Domain=NSCocoaErrorDomain Code=260 "The file "RedesignOnboardingContainerView.swift" couldn't be opened because there is no such file."` on both test methods — **TEST FAILED**.
- GREEN: same command after adding `RedesignOnboardingContainerView.swift` and registering it →
  `Executed 2 tests, with 0 failures (0 unexpected)` — **TEST SUCCEEDED**.

### Pin 3 — `OnboardingSeedTests` (plus `RedesignFlagPinTests` re-check, Step 6 combined run)
Ran together per the brief's Step 6 instruction:
```
xcodebuild test ... -only-testing:TitheTests/OnboardingSeedTests \
  -only-testing:TitheTests/RedesignOnboardingContainerPinTests \
  -only-testing:TitheTests/RedesignFlagPinTests
```
GREEN (first time these three ran together, after `OnboardingSeed.swift` + `OnboardingState.swift` edit + Gate 1 edit + registrations were all in place): `Executed 7 tests, with 0 failures (0 unexpected)`. Console shows `REDESIGN_ENABLED sites: 1` — the flag pin now counts exactly the one Gate 1 site and confirms it carries a bare `#else`.
(No separate RED was captured for `OnboardingSeedTests` in isolation — the brief's Step 6 doesn't call one out explicitly the way Steps 1 and 3 do — but the compile-time dependency on the not-yet-existing `OnboardingSeed` type means the same class of RED (`cannot find 'OnboardingSeed' in scope`) would occur; this was implicitly exercised because `OnboardingSeed.swift` was written before the test was ever run.)

## Both configuration builds

- Debug: `xcodebuild build -scheme Tithe -configuration Debug -destination "id=$UDID" -derivedDataPath "$DD"` → `** BUILD SUCCEEDED **`.
- Release: `xcodebuild build -scheme Tithe -configuration Release -destination "id=$UDID" -derivedDataPath "$DD"` → `** BUILD SUCCEEDED **` (includes `-validate-for-store` validation, passed).

## Full suite (Step 7)

`xcodebuild test -scheme Tithe -destination "id=$UDID" -derivedDataPath "$DD" -resultBundlePath "$RB"` (one run, no `-only-testing`).

`xcrun xcresulttool get test-results summary` on the resulting `.xcresult`:
```
"passedTests" : 1871,
"skippedTests" : 4,
"failedTests" : 0,
"result" : "Passed"
```
**Total executed: 1875** (1871 passed + 4 skipped, 0 failed) — matches the brief's expectation of "around 1875 total, 0 failed."

## Binary shasum (before captures)

```
ee306a6e4ae2502d3e06c4b88c73e36aec6bad9860adaf401967e2c6d57e0641  Tithe.app/Tithe
```
Taken immediately before `xcrun simctl install`, from the same Debug build used for both the fixture-route and seeded-route captures below — both routes provably came from the same installed binary.

## Visual proof through the real route (Step 8)

Lane: `UDID=A4A9C095-2498-4583-8DB7-53A7713106F0` (`tithe-p2a-sim`, already booted), `DD=$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`, `DROP=/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`, bundle `com.takeyourtithe.tithe`. Status bar overridden per `05-VISUAL-VERIFICATION.md` §2 (`9:41`, 4 bars, charged, 100%) before any capture.

| node | OnboardingScreen name | seeded args | `cmp` result | `compare.mjs` % (vs design reference) |
|---|---|---|---|---|
| manifesto | manifesto | `-titheSeedOnboarding manifesto` | silent (byte-identical) | 1.13% ✓ (band-attribution flagged, FD-11 >1.0%) |
| thesis | thesis | `-titheSeedOnboarding thesis` | silent (byte-identical) | 0.86% ✓ |
| problem | problem | `-titheSeedOnboarding problem` | silent (byte-identical) | 1.59% ✓ (band-attribution flagged) |
| tagline | tagline | `-titheSeedOnboarding tagline` | silent (byte-identical) | 1.27% ✓ (band-attribution flagged) |
| howItWorks | howItWorks | `-titheSeedOnboarding howItWorks` | silent (byte-identical) | 3.03% ✓ (band-attribution flagged) |
| fork | redirect | `-titheSeedOnboarding redirect -titheSeedMethod future` | silent (byte-identical) | 2.23% ✓ (band-attribution flagged) |
| pathConcrete | pathConcrete | `-titheSeedOnboarding pathConcrete -titheSeedMethod future` | silent (byte-identical) | 1.24% ✓ (band-attribution flagged) |
| theDeal | theDeal | `-titheSeedOnboarding theDeal -titheSeedMethod future` | silent (byte-identical) | 2.38% ✓ (band-attribution flagged) |

All 8 pairs are **byte-identical** (`cmp` printed nothing, confirmed with explicit `cmp -s` exit-code check as well) — the gate for this task. `fork` seeded with `-titheSeedMethod future` shows Future pre-selected, matching `ScreenFixtures.redesignPath = .future` used by the fixture router's `ForkScreen(initialSelection: ScreenFixtures.redesignPath)`.

**Observation, not a gate failure**: the `compare.mjs` percentages (design-reference diff, unrelated to this task's routing work) don't all match the brief's illustrative "manifesto 1.13, thesis, problem 3.79 …" table — `manifesto` and `thesis` match, but `problem` measured 1.59% here, not 3.79%. Since `cmp` is byte-identical between the fixture route and the seeded route for every node, this reflects the current state of the screen implementations against the design reference (governed by earlier/other tasks), not a regression introduced by this task's routing/mapping/seed work — I did not touch any screen file. Recorded for visibility per the instruction to record every percentage regardless.

## Mutants (Step 9)

All three applied one at a time, run to confirm failure, then restored and shasum-verified before moving to the next.

**(a) `RedesignPathMapping.method(for:)`: swap `.fitness → .wellbeing` to `.fitness → .cause`**
- Failing assertion: `RedesignPathMappingTests.test_roundTripsEveryCase` — `XCTAssertEqual failed: ("cause") is not equal to ("wellbeing")` and `("philanthropy") is not equal to ("fitness")`.
- Restored via `cp` from a pre-mutation copy; `shasum -a 256` before/after: `73c913b9abfbdabae8a9293f024be6e252f2f02aa876c4fcb2c65feada388c0b` (matched).

**(b) Gate 1: delete the `#else`**
- Changed to `#if REDESIGN_ENABLED \n RedesignOnboardingContainerView() \n #endif \n OnboardingContainerView()` (compiles — `Group` accepts the resulting `TupleView`).
- Failing assertion: `RedesignFlagPinTests.test_everyRedesignEnabledIfHasAnElse` — `XCTAssertEqual failed: ("["TitheApp.swift:455"]") is not equal to ("[]")`.
- Restored via `cp`; `shasum -a 256` before/after: `be731ed03d2ea25b54eaf8a1c32311469d74d80d7a3635e80b14618de3931738` (matched).

**(c) Container: `case .celebration: Screen14_Celebration()` → `case .celebration: EmptyView()`**
- Failing assertion: `RedesignOnboardingContainerPinTests.test_unwiredCasesFallBackToTheShippedViews` — `XCTAssertTrue failed - fallback missing: Screen14_Celebration()`.
- Restored via `cp`; `shasum -a 256` before/after: `ef32815d6126a93bdfc908e151e4469695c1bf00594d021393a9ff1b9fb1115d` (matched).

Post-restore re-run of all four pins together (`RedesignPathMappingTests`, `RedesignOnboardingContainerPinTests`, `RedesignFlagPinTests`, `OnboardingSeedTests`): `Executed 9 tests, with 0 failures (0 unexpected)` — **TEST SUCCEEDED**.

## Files changed

- `Tithe.xcodeproj/project.pbxproj` (modified — registrations)
- `Tithe/Debug/OnboardingSeed.swift` (new)
- `Tithe/OnboardingState.swift` (modified — 1 line, seed call in `init()`'s `#if DEBUG` block)
- `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` (new)
- `Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift` (new)
- `Tithe/TitheApp.swift` (modified — Gate 1 route point only)
- `TitheTests/OnboardingSeedTests.swift` (new)
- `TitheTests/RedesignOnboardingContainerPinTests.swift` (new)
- `TitheTests/RedesignPathMappingTests.swift` (new)

`git status --porcelain` after commit is clean (only stray `.xcresult` bundles under DerivedData remain untracked, outside the repo tree and not staged).

## Self-review

- **Every `OnboardingScreen` case is in the switch with no `default:`**: confirmed by `test_switchIsExhaustiveWithNoDefault` passing (23 cases > 20 sweep guard, each present as `case .<c>:`, no `default:` string in the file).
- **Every fallback is verbatim shipped**: diffed the fallback case bodies against `OnboardingContainerView.swift:12-102` directly (see command output above) — every non-wired case's rendered expression (`Screen5_Intent()`, `AuditFlowView(onComplete:onSkip:)`, `PermissionsSequenceView()`, `Screen8_AppSelection()`, `Screen3_SignIn()`, `Screen9_Amount()`, `Color.clear.onAppear { state.advance() }` ×3, `Screen9B_LinkAccounts()`, `Screen11_FitnessConfig()`, `Screen13_Paywall()`, `StartingScheduleFlowView(onSuede: true, onFinish: { state.advance() })`, `Screen14_Celebration()`, `Screen9C_CharityPicker()`) matches character-for-character.
- **Gate 1 `#if` has a bare `#else` and identical modifiers on both branches**: confirmed by `git diff Tithe/TitheApp.swift` — the `Group { #if / #else / #endif }` wraps both branches, and the full unchanged `.environmentObject(...)` chain (10 modifiers) applies to the `Group`, identical for both configurations.
- **The seed runs exactly once from init**: confirmed by `git diff Tithe/OnboardingState.swift` — one call site, inside `init()`'s `#if DEBUG` block, immediately after `applyDebugStartOverridesIfNeeded()`. `TitheApp.swift`'s `body` `#if DEBUG` router region was not touched (verified via diff — the only `TitheApp.swift` change is at Gate 1).
- **The three pins genuinely assert behaviour**: confirmed by the three mutants above, each producing the specific expected assertion failure, then restored and re-verified GREEN.
- **All 8 `cmp` results are silent**: confirmed, both by absence of `cmp` diff output and an explicit `cmp -s` exit-code check that printed "byte-identical" for all 8.
- **The commit trailer is present**: `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>` — confirmed via `git log -1`.
- **The Release build succeeds**: confirmed (`** BUILD SUCCEEDED **`, including store validation).

## Concerns

1. **ForkScreen has no `backAction` parameter** (`ForkScreen.swift:57-59`: `init(initialSelection:primaryAction:)` only, per controller ruling 1). The redesign container's `.redirect` case therefore has no back navigation on the fork screen — a member who reaches `fork` through the redesign flow cannot go back to `howItWorks` from there today. This matches the ruling exactly (`ForkScreen` was explicitly not to be edited), so it is not a defect in this task's scope, but it is a real behavior gap inherited from the screen's own interface. Flagging for whichever later task owns `ForkScreen`'s back-navigation story (if any is planned) — I did not spawn a background task for this since it's a known, ruled-on constraint rather than a newly discovered issue.
2. The `compare.mjs` percentages don't all match the brief's illustrative table (see Step 8 observation above) — recorded, not treated as a gate failure since the task's explicit gate is `cmp` byte-identity, which holds for all 8 nodes, and no screen file was touched by this task.
3. Left the simulator's status-bar override active (`9:41`, 4 bars, charged, 100%) after the capture loop, per the visual-verification doc's own recipe — did not reset it, since the doc doesn't call for a reset and later capture work in this lane will want the same override.
