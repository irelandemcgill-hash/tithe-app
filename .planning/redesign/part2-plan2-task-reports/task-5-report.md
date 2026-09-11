# Task 5 report: Link flow over a bridge (seeded; live bridge in Task 6)

Base: c57d40a. Lane: `redesign-2026-09`, worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`.

## Status

DONE_WITH_CONCERNS. All required tests pass, all three named mutants confirmed killed and
restored, all four link nodes capture byte-identical (seeded vs fixture route). Four disclosed
decisions below need a look, none of them blocking.

## Files

Created:
- `Tithe/Screens/Redesign/Integration/LinkAccountsBridge.swift` — `LinkPurpose`, `LinkOutcome`,
  the `LinkAccountsBridge` protocol, and the DEBUG-only `SeededLinkAccountsBridge`.
- `Tithe/Screens/Redesign/Integration/RedesignLinkFlowModel.swift` — `LinkStep`, `LinkFlowState`,
  `RedesignLinkMapping`, `RedesignLinkFlowModel`, and the DEBUG-only `seededState(step:destination:account:)`.
- `Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift` — thin renderer over the model.
- `TitheTests/RedesignLinkFlowModelTests.swift`, `TitheTests/LinkAccountsSeededBridgeTests.swift`.

Modified:
- `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift` — `.linkAccounts`
  case: DEBUG seed check renders `RedesignLinkFlow`, else (and always in Release)
  `Screen9B_LinkAccounts()`.
- `Tithe/Debug/OnboardingSeed.swift` — `link(arguments:)` pure parser.
- `Tithe/Debug/ScreenFixtures.swift` — `linkedSourceAccount` fixture (Chase Checking, mask 4289).
- `TitheTests/OnboardingSeedTests.swift` — 5 tests for `link(arguments:)`.
- `TitheTests/ReleaseFixtureBoundaryPinTests.swift` — 1 test confirming the new
  `OnboardingSeed.link(...)` call site in the container stays inside `#if DEBUG`.
- `TitheTests/RedesignOnboardingContainerPinTests.swift` — `caseBodies(in:)`'s normalization now
  reads past a `#if DEBUG ... #else ... #endif` region to the `#else` branch (see Concern 3
  below); a documentation-only comment added next to `wiredCases` explaining why
  `.linkAccounts` is deliberately absent from that set.
- `Tithe.xcodeproj/project.pbxproj` — 5 new files registered, 4 pbxproj entries each (20 lines).

`Screen9B_LinkAccounts.swift` was read only, never edited.

## Interfaces

Implemented exactly as specified in the brief: `LinkPurpose`, `LinkOutcome`, `LinkAccountsBridge`,
`LinkStep`, `LinkFlowState`, `RedesignLinkFlowModel.init(bridge:initial:saveDestination:setLinked:onComplete:onBack:)`,
`chooseDestination(_:)`, `linkSource()`/`linkDestination()` (requesting guard + stale-step guard
after the await, same shape as `RedesignPermissionsFlowModel.tapPrimary`), `skip()` (ignored
while requesting or `bridge.isVerifyingDestination`), `complete()`, `back()`, and the static
`initialStep(sourceLinked:destinationLinked:)`.

## Tests and mutants

Focused run (foreground, `-resultBundlePath` per run, counts from `xcresulttool get test-results
summary`):

- Bundle `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task5/focused2-1789076420.xcresult`
  — `RedesignLinkFlowModelTests`, `LinkAccountsSeededBridgeTests`, `OnboardingSeedTests`,
  `ReleaseFixtureBoundaryPinTests`, `RedesignOnboardingContainerPinTests`,
  `DebugScreenRouterPinTests`, `NodePairIdentityPinTests`, `BranchesPinTests`: **101/101 passed, 0
  failed**.
- Full suite sanity run, bundle
  `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task5/fullsuite-1789076757.xcresult`:
  **2059 total, 2055 passed, 4 skipped (pre-existing), 0 failed**.

Named mutants (each: unique bundle, shown to fail, restored, `shasum -a 256` verified equal to
the original before and after):

Original `RedesignLinkFlowModel.swift` shasum:
`6e1b6f7f9a6e511edc5af081e0ac2645b20695d431f9d14dc0ba68722d5007bc` (confirmed identical after
every restore below).

- **(a) stale-step guard removed** (dropped `guard state.step == stepAtRequest else { return }`
  in `linkSource()`). Bundle `mutant-a-1789076478.xcresult`. `test_staleOutcomeAfterBackIsDiscarded`
  failed as expected (3 assertion failures: step moved to `.consent`, `sourceAccount` set,
  `setLinked` called — exactly the stale write the guard exists to prevent). Mutated shasum
  `b1d2e17166249d0f70bb22a68c424df6349a3fb759549e4112410f6ce4a6bded`; restored and reverified.
- **(b) `skip()` runs while requesting** (dropped the `!state.isRequesting` half of the guard).
  Bundle `mutant-b-1789076534.xcresult`. `test_skipIgnoredWhileRequesting` failed as expected
  (`onComplete` fired mid-request). Mutated shasum
  `75ee95927c77a9f20ac5d69cd9ad314ce4a2a9c9041de014e5b91f21545b729f`; restored and reverified.
- **(c) `initialStep` rule swapped** (`if sourceLinked` → `if destinationLinked` on the second
  branch). Bundle `mutant-c-1789076588.xcresult`. `test_initialStepFromFacts` failed as expected
  (source-only case returned `.choose` instead of `.consent`; destination-only returned
  `.consent` instead of `.choose`). Mutated shasum
  `faf68a420edb3d622fa94c921c31b099224b6997b6e87fe25bcd32c31b9772e4`; restored and reverified.

## Captures (Step 4)

Simulator `tithe-p2a-sim` (`A4A9C095-2498-4583-8DB7-53A7713106F0`), capture recipe per Global
Constraints. Fixture route (`-titheScreen <node>`) vs seeded route
(`-titheSeedOnboarding linkAccounts -titheSeedMethod future -titheSeedLink <step>`):

| node | seeded args | `cmp` vs fixture | compare.mjs | recorded expectation |
|---|---|---|---|---|
| linkChoose | `-titheSeedLink choose` | byte-identical | 2.84% | 2.84% (unchanged) |
| linkChecking | `-titheSeedLink checking` | byte-identical | 1.71% | 1.71% (unchanged) |
| linkConsent | `-titheSeedLink consent` | byte-identical | 2.69% | 4.27% (see Concern 1) |
| linkComplete | `-titheSeedLink complete` | byte-identical | 1.57% | 1.57% (unchanged) |

All four fixture-route shots also `cmp` byte-identical to the pre-existing recorded shots at
`$DROP/build/shots/<node>.png` — confirming the fixture route itself is untouched by this task.

## Concerns (disclosed, none blocking)

1. **linkConsent compare.mjs is 2.69%, not the plan's recorded 4.27%.** The captured shot is
   byte-identical to the pre-existing recorded shot (`cmp` confirmed against
   `$DROP/build/shots/linkConsent.png`, which this task never touched), so this is not a
   regression from this task's work — it is a stale number in the plan, the same shape as
   ruling S5 (charityPicker's recorded 0.00% corrected to 7.82% for the same reason: a different
   report's figure carried forward incorrectly). No re-tune performed; flagging for the
   controller to correct the plan's own recorded value the way S5 corrected G20's.

2. **`LinkConsentScreen`'s `account:` parameter is never populated (stays at its default `nil`)
   in this task**, even at the seeded `consent`/`complete` steps where `state.sourceAccount` is
   set. The brief's interface line reads `LinkConsentScreen(account: state.sourceAccount)`, but
   the screen's own header comment records that its one reference capture shows no account row
   (`accountStatus` was `'none'` on the calibration capture), and the hard visual gate for this
   task is that the seeded `linkConsent` shot is byte-identical to that fixture. Populating the
   row would diverge from the reference and break that gate. I read the screen's own words —
   "the type still exists so a later screen/state (a real linked account) can pass one
   through" — as pointing at Task 6's live route, not this task's seeded one, and left the
   parameter unused rather than wire it and diverge from the pinned capture. `RedesignLinkMapping`
   does not gain an `Account`-mapping helper as a result (nothing would call it); I judged
   building unused code worse than omitting it.

3. **`RedesignOnboardingContainerPinTests.caseBodies`'s normalization was extended** to read
   past a `#if DEBUG ... #else ... #endif` region to only the `#else` branch, rather than the
   raw source text. Without this, `.linkAccounts`'s case body (which now contains a real DEBUG
   seed check) could never textually match the shipped fallback's single line
   `Screen9B_LinkAccounts()`, and the brief explicitly forbids adding `"linkAccounts"` to
   `wiredCases` to route around that. This is not in the Task 5 Files list; I judged it required
   by the brief's own instruction ("if the fallback-parity pin needs a note, add a comment, not
   a case") and the pin's own stated purpose (asserting what Release actually renders). No other
   case in the container carries a `#if DEBUG` region, so the change is inert for every other
   case in this suite.

4. **The state matrix's "pill enabled: !isRequesting" and "Later hidden while requesting or
   verifying" are enforced functionally (the model guards every mutating call), not visually.**
   `LinkChooseScreen`/`LinkCheckingScreen`/`LinkConsentScreen`/`LinkCompleteScreen` are
   unmodified — none exposes an `enabled:`/visibility hook for this beyond `LinkChooseScreen`'s
   own selection-based one — matching the Files line, which lists no changes to those four
   screens (and only a conditional, ultimately unneeded, change to `LinkConsentScreen`). Gap G8
   marks this "degrades," not "blocks." Disclosed rather than silently reinterpreting the brief's
   Step 2 prose.

5. **`LinkPurpose` gained `Equatable`** (not named in the brief's interface) so the container's
   `setLinked` closure could use `purpose == .source` instead of a nested `switch purpose { case
   .source: ... case .destination: ... }` — the nested form's `case .source:`/`case
   .destination:` lines are misread as new top-level switch-case markers by
   `RedesignOnboardingContainerPinTests`'s line-based `caseBodies` parser (confirmed: it broke
   `test_unwiredCasesFallBackToTheShippedViews` until this change). Cost: one derived-conformance
   line on a two-case enum with no associated values.

## Gap coverage

G5 (link flow, four nodes): wired, seeded, captured. G6 ("I'll do this later"): `skip()` matches
shipped `state.advance()` semantics, ignored while requesting/verifying. G7 (Plaid exit): `.exited`
stays on step, pill guard clears. G8 (link token loading): functional guard only (Concern 4). G9
(linkComplete commitment): `complete()` calls `bridge.recordCommitment()` then `onComplete()`,
matching ruling B4's shape; the live conformer's actual writes are Task 6. G11 (return to link
flow after an earlier link): `initialStep(sourceLinked:destinationLinked:)` implements the shipped
`:88-93` rule, pinned by `test_initialStepFromFacts` and three mutants. G17 (back from first
branch screen): `back()` calls `onBack()` from `.choose`. G19 (seeds): `-titheSeedLink
<step>`/`-titheSeedLinkOutcome linked|exited` implemented and pinned in `OnboardingSeedTests`.

## Commit

`93e0824` — `feat(redesign): link flow model and seeded bridge; four link nodes capture through the container (plan 2 Task 5)`

(`.superpowers/` is gitignored on this lane; this report is not part of the commit.)
