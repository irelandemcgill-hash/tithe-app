# Final whole-branch review: Part 2 plan 2, the Branches section (nine nodes)

Reviewer: Senior Code Reviewer (code lane). Read-only. Range e56c23b..d578232 on `redesign-2026-09`;
lane code reviewed as one pass over `review-final-lane-fcd8102..d578232.diff` (3,228 lines, written by
this review, excludes the merge). No subagents, no builds, no test runs. Docs are the Task 7
reviewer's; report accuracy is spot-checked here only where the brief asked.

## How the constraints were checked (commands run, results seen)

| # | Constraint | Evidence |
|---|---|---|
| 1 | Hard gate untouched | `git diff --stat fcd8102..d578232`: 45 files, none of `SessionService`, `ConsequenceService`, `ConsequenceRecord`, `FitnessExitDecisionView`, `ConsequenceConfirmationView`, `OnboardingStore`, `Screen11_FitnessConfig`, `Screen9B_LinkAccounts`, `PlaidLinkView`, `BankConnectionService`, `DonationService`, `WitnessConsentPrompt`, `OnboardingState`, `Charity`, `TitheDesignSystem`, `CopyBank`. Merge parity `git diff ui-ux-audit-polish db476ac -- <7 files>`: 0 lines. |
| 2 | No new `REDESIGN_ENABLED` site; Release unchanged | `git grep REDESIGN_ENABLED` at fcd8102 vs HEAD differs by one comment line only (`RedesignOnboardingContainerView.swift:108`). `OnboardingSeed.swift` is `#if DEBUG` line 1 to `#endif` last line; `ScreenFixtures.swift` fenced from line 17. Container `.linkAccounts` is `#if DEBUG ... #else Screen9B_LinkAccounts() #endif`. `ReleaseFixtureBoundaryPinTests` sweeps `OnboardingSeed.`/`ScreenFixtures.` over both redesign directories plus the new container call-site pin; the fitness override is pinned by `test_dialOverrideOnlyInDebug`, the charity seed by `test_specCatalogueOnlyInDebug`. |
| 3 | Copy FINAL | Every added non-comment string literal under `Tithe/`: `""`, `","`, the six `-titheSeed*` tokens, `"4289"`, `"Chase"`, `"Checking"`, `"checking"`, `"choose"`, `"complete"`, `"consent"`, `"exited"`, `"fitGoal"`, `"fitTarget"`, `"spec"`. No user-facing string, no banned word, no em dash, exclamation point or emoji. |
| 4 | One clamp | `RedesignAmountPolicy.clamped` calls `TitheAmountPolicy.clamp` when bounds equal `floor`/`cap` (`BranchContentBlocks.swift:184-189`); both screens read `titheBounds` (`AmountFutureScreen.swift:28,69`); container writes `state.titheAmount = value; state.advance()`. Guard `grep -nE '^[^/]*min\(max\(' ...` over the widened set: no match (exit 1). |
| 5 | Fitness | Mapping total both ways; `continueFromGoal` reads `FitnessGoalPolicy.range/step`, saved benchmark first, else `defaultTarget`; `continueFromTarget` calls the injected `saveSingleUnitFitnessGoal(type:target:)`; `DialOverride` declared only inside `#if DEBUG` with a separate Release `init`; no `$` in `FitGoalScreen.swift`/`FitTargetScreen.swift` code. |
| 6 | Charity | Live route `Charity.curated`; writes `state.selectedCharity`, `donationService.selectCharity`, `state.advance()` in the shipped order (`Screen6_Redirect.swift:213-215`); pill `enabled: selection != nil`; spec catalogue only through `usesSpecCatalogue()`'s DEBUG branch. `donationService` is injected under the flag (`TitheApp.swift:464`). |
| 7 | Link | Guards in `linkSource`/`linkDestination`; `skip()` guarded on requesting and verifying; `initialStep` equals `Screen9B_LinkAccounts.swift:88-93`; seeded conformer under `#if DEBUG`, `recordCommitment` no-op; defaults `true` on the four screens; source-scan for `createDwollaFundingSource` sweeps both redesign directories with comments stripped. See I1 for the one gap. |
| 8 | Tests | Mutants with bundles and shasums in Task 2, 2 fix1, 3, 5, 5 fix1 reports; Task 4 names two mutants without hashes (accepted at its review). Floor 2068 = `xcresulttool` summary of `task7/fullsuite-task7-1789087895.xcresult` (2064 passed, 4 skipped, 0 failed); +71 arithmetic re-counted per file: 9+2, 5+8+6, 8+3, 10+5+5+1, 9. No wall-clock-day or network dependency; two tests use a 20 ms sleep on a gated stream (plan 1b Q9 shape). |
| 9 | Visual gate | All nine pairs `cmp` byte-identical, not three: amountFuture/amountCause (`*-fixture-task2` vs `*-seeded-task2`), the four link nodes (`*-task5fix1`), `charityPicker.png` vs `charityPicker-seeded-spec.png`, `fitGoal.png` vs `fitGoal-seeded.png`, `fitTarget-fixture.png` vs `fitTarget-seeded.png`. Percentages agree across task reports, the section report and `registration-round-report.md` (7.82 at :189, 2.69 at :398). |
| 10 | Report accuracy | Verified: `ship-check.sh:74` is `MIN_IOS_TESTS=2068`; commit `92902bb` subject exact; `Screen9B_LinkAccounts.swift:483` is the `recordConsent(type: "commitment"` line; `Screen11_FitnessConfig.swift:268` is the single-unit save; `must-fix-before-c7.md:67` item 7; FD-24/FD-25 rows present; both live captures exist at the cited paths. One inaccuracy found, M6. |
| 11 | Prose | Added `.md` lines: no em dashes, no exclamation points (the `!` hits are `!isRequesting`-style code), no new emoji (the `STATUS.md` red circle predates the range, 2 before and 2 after). One banned word, M9. |

## Strengths

- The hard gate held for the whole plan, provably: none of the fourteen gated files appear in the lane diff, the merge left the seven checked files byte-equal to mainline, and the only `REDESIGN_ENABLED` change is a comment.
- The Release-parity proof for `.linkAccounts` is sound. The `#else` branch is the bare shipped call, the container pin's normaliser reads exactly that branch, and the shipped `OnboardingContainerView.swift` contains no `#if` at all, so the normaliser cannot mask a divergence on the shipped side. A mutant that puts `RedesignLinkFlow` in the `#else` would still fail the pin.
- One clamp, done the disciplined way: `RedesignAmountPolicy.titheBounds` derives from `TitheAmountPolicy.floor/cap`, the call-through is gated on exact bounds so `fitTarget` keeps its own arithmetic (pinned by `test_clampedKeepsLocalArithmeticForNonTitheBounds`), and the two pre-existing pins were narrowed under S4 rather than deleted, with a count assertion that a second bridge still trips.
- The fitness wiring is the strongest piece. Mapping is total and round-tripped over `allCases` with sweep guards; the dial band is policy on every real state and the DEBUG override cannot be named in Release because the model's Release `init` has no `dialOverride` parameter at all; `isPolicyDriven` cleanly separates the two fill formulas; the live walk proved `exerciseMinutes` 40 and `activeMinutesEnabled == false` from the plist.
- The link model's two guards are tested with a gated `AsyncStream` bridge and named mutants (a, b, c) whose bundles and shasums are in the Task 5 report; `initialStep` reproduces `:88-93` including the unreachable destination-only case; the `createDwollaFundingSource` sweep proves no live conformer exists on the lane.
- The charity node renders the money-moving catalogue and performs the shipped writes in the shipped order, with the spec names confined to the fixture router and a DEBUG seed.
- Nine of nine seeded captures are byte-identical to their fixture captures, and the S7 fix round added visible requesting states without moving a pixel on the fixture route.

## Issues

### Critical

None.

### Important

**I1. `RedesignLinkFlowModel.complete()` has no in-flight guard, never enters the requesting state, and has no stale-step guard.**
`Tithe/Screens/Redesign/Integration/RedesignLinkFlowModel.swift:135-138`.
What: `complete()` awaits `bridge.recordCommitment()` and then calls `onComplete()` unconditionally, unlike `linkSource()`/`linkDestination()` (`:94-122`), which guard on `state.isRequesting`, set it, capture the step, and discard a stale outcome. Two consequences. (a) The `isPrimaryEnabled: !model.state.isRequesting` that S7 threads into `LinkCompleteScreen` (`RedesignLinkFlow.swift:60`) is dead: `isRequesting` is never true on `complete`, so the pill cannot disable and the state matrix row "requesting: disabled" (plan §3) is unmet on this step. (b) Two Continue taps, or Back followed by the await resolving, each call `onComplete()`, and the container's `onComplete` is `state.advance()`, so a double advance skips the paywall.
Why it matters: on this lane the seeded conformer returns synchronously and Release never renders the flow, so no member can hit it today; but the model is the contract the live conformer on `proposal/link-accounts-live-bridge` calls, and its `recordCommitment()` is `async` by protocol, so any future conformer that suspends (awaiting `recordConsent`, say) opens a real window. The shipped screen has no such window because it advances synchronously and fires the record in a detached `Task` (`Screen9B_LinkAccounts.swift:481-484`).
How to fix: mirror `linkSource()`: `guard !state.isRequesting`, set `isRequesting = true`, capture `stepAtRequest`, `await bridge.recordCommitment()`, clear, `guard state.step == stepAtRequest`, then `onComplete()`. Add `test_completeIgnoredWhileRequesting` and `test_staleCompleteAfterBackDoesNotAdvance` on a gated bridge whose `recordCommitment` suspends, and a named mutant (remove the guard). Land before the founder converts Task 6.

**I2. The charity pick's row-to-`Charity` resolution is untested; the test that claims to cover it is a tautology.**
`Tithe/Screens/Redesign/Integration/RedesignCharityFlow.swift:24,36-39,44` and `TitheTests/RedesignCharityFlowTests.swift:65-80`.
What: `resolve` is a `private let` closure. `test_pickResolvesTheTappedRowToItsCharity` performs the catalogue lookup itself and then calls `flow.onContinue(charity)` directly, so it passes against a `resolve` that always returns `nil` (Continue silently does nothing) or returns `catalogue.first` (the wrong charity reaches `donationService.selectCharity`). Its doc comment says it "exercises the flow's own resolve closure"; it does not. Task 4's two named mutants (drop the service write; preselect the first row) do not touch this path.
Why it matters: this is the one step that turns the tapped row into the `Charity` the two shipped writes receive, on the live route.
How to fix: extract `static func charity(for rowID: String, in catalogue: [Charity]) -> Charity?` (pure, same shape as `rows(for:)`), have both `resolve` branches call it, pin a hit, a miss, and the spec-placeholder branch, and record a mutant (`return catalogue.first`). Rewrite the existing test's comment or delete it.

**I3. The plan's currency-glyph pin for the fitness screens was not written.**
Plan Task 3 Step 2: "Never render a currency glyph (pin: source-scan of the two fitness screens for "$")". `TitheTests/` contains no test that scans `FitGoalScreen.swift` or `FitTargetScreen.swift` for a `$` literal; `task-3-report.md:165` records a one-off `grep` instead, and no ledger ruling waives the pin.
Why it matters: the screens are clean today (verified), but "no dollars for a Fitness obligation" is a standing house rule (`CLAUDE.md` Do NOT 12, plan §3 matrix) with no tripwire on the two screens that now render the live policy band.
How to fix: one source-scan test in `BranchesPinTests` over `FitGoalScreen.swift`, `FitTargetScreen.swift` and `RedesignFitnessFlow.swift`, comments stripped with the file's existing `codeOnly`, asserting no `"$` occurrence; a mutant that changes `valueFormat`-style output on `fitTarget` to prepend `$`. Ten minutes.

### Minor

**M1. `LinkConsentScreen(account:)` is deferred to "Task 6's live route", but Task 6 does not pass it.**
`Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift:9-15` says populating the consent row from the linked source account is the live route's job; `grep 'account:' .planning/proposals/2026-09-10-link-accounts-live-bridge.patch` shows no `RedesignLinkFlow` call site adding it. The practical gap is narrow (the shipped step shows the destination badge only while staying on the step, `Screen9B_LinkAccounts.swift:273-274`, and the redesign advances to `complete` on link), but the comment assigns work nobody picked up. Correct the comment, or add the parameter and carry it.

**M2. `savedBenchmark(for:)` constructs its own `OnboardingStore()`.**
`Tithe/Screens/Redesign/Integration/RedesignFitnessFlowModel.swift:163-171`. The flow injects `store` for the save closure only; the read is an unmocked dependency on the App Group defaults, which is why `RedesignFitnessFlowModelTests` needs `store.clear()` in both `setUp` and `tearDown`. Inject `loadBenchmark: (FitnessGoalType) -> Int?` beside `save`.

**M3. Unused value in Release.**
`Tithe/Screens/Redesign/Integration/RedesignFitnessFlow.swift:16`: `let seed = Self.seed()` sits above the `#if DEBUG`, and the `#else` branch never reads it, so the Release build warns. Move the `let` inside the DEBUG branch.

**M4. A vacuous test counts toward the floor.**
`TitheTests/RedesignLinkFlowPinTests.swift:181-194` (`testChromeStatesForIdleRequestingAndVerifying`) asserts boolean expressions over literal `LinkFlowState` values and reaches no production code; the two count pins above it are the real proof. Delete it and lower the floor by one in the same `chore(gate):` commit, or make it read the flow's call sites. `RedesignAmountFlowTests.test_continueWritesThroughTheCallback` (`:~95-107`) is the same shape and is carried by its companion source pin.

**M5. `test_dialOverrideOnlyInDebug` does not handle `#else`.**
`TitheTests/RedesignFitnessFlowModelTests.swift:132-152`: a `struct DialOverride` placed in the `#else` branch of a `#if DEBUG` would count as inside DEBUG. Treat `#else` as leaving the region, as the container pin's normaliser does.

**M6. Report §6 misstates the plan's ruling text.**
`.planning/redesign/part2-plan2-report.md` §6, closing paragraph: it says B1 to B6 "use em dashes throughout" and that "no word of either ruling set is added, removed, or reworded". The plan's B1 to B6 (`2026-09-10-redesign-branches.md:46-53`) contain zero em dashes, and the report's B3 changes "illustrative numbers; the fill fraction" to "illustrative numbers, and the fill fraction" and strips backticks and the U+2212 signs. Docs reviewer's fix; recorded here because it was a spot-check item.

**M7. The plan's own state matrix and interface spec disagree on Back while requesting.**
Plan §3 matrix: Back "disabled" while requesting. Plan Task 5 interface and `test_staleOutcomeAfterBackIsDiscarded`: Back allowed, stale outcome discarded. The implementation follows the latter and says so (`RedesignLinkFlowModel.swift:141-144`). Amend the matrix row so the plan agrees with its pinned behaviour.

**M8. Five copies of the same `sourceFile` walker landed in this plan.**
`RedesignAmountFlowTests`, `RedesignCharityFlowTests`, `RedesignFitnessFlowModelTests`, `RedesignLinkFlowModelTests`, `RedesignLinkFlowPinTests` each carry the "no shared test-utilities target" copy. A single `SourceScan.swift` in `TitheTests/` needs no new target.

**M9. Banned word in new prose.**
`.planning/proposals/2026-09-10-link-accounts-live-bridge-reports/task-6-report.md:166`: "No redesign surface for a link failure today." Technical use, but the constraint says anything new; "a failed link" reads the same.

## Recommendations

1. Fix I1 on the lane before the founder converts Task 6; the conversion inherits the model unchanged, and the fix is four lines plus two tests.
2. Fix I2 and I3 in the same test-only commit; neither moves a pixel or a Release byte.
3. When the founder rules FD-24, the `resolve` extraction from I2 is also where a catalogue with a slug collision would surface; keep `everyOrgSlug` as the row id.
4. No ledgered ruling (B1 to B6, S1 to S8) looks wrong to me. B4's Continue-under-a-static-row is the right recommendation to the founder, and I1 is the model-side guard that makes that single affirmative act single.

## Assessment

**Ready to merge? With fixes.** No Critical finding, no hard-gate breach, Release behaviour byte-identical; the three Important items are one missing guard on a path Release cannot reach on this lane and two test gaps, all fixable in a single test-and-model commit without touching a capture.
