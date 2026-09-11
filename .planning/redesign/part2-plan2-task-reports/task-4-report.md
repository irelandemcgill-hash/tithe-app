# Task 4 report: Charity picker

Plan: `.planning/plans/2026-09-10-redesign-branches.md`, Task 4 (G15, ruling B5).
Brief: `.superpowers/sdd/2026-09-10-redesign-branches/task-4-brief.md`.
Base: d4b7ee7 (`redesign-2026-09`).

## Outcome

DONE. The `.charityPicker` node is wired behind `REDESIGN_ENABLED` through a new thin flow,
`RedesignCharityFlow`, over a row-model `CharityPickerScreen`. Live route renders
`Charity.curated`; fixture route renders the spec's five names
(`RedesignCause.allCases.map(\.row)`) so the reference gate is unchanged; the DEBUG seed
`-titheSeedCharityCatalogue spec` renders the same spec rows on the seeded route for
byte-identity. On Continue the flow hands the container the picked `Charity`, and the
container performs the shipped screen's two writes in the shipped order
(`state.selectedCharity = charity; donationService.selectCharity(charity); state.advance()`,
mirroring `Screen6_Redirect.swift:213-215`). Back calls `state.goBack()` (ruling B6/G17).

## Files changed

- `Tithe/Screens/Redesign/Integration/RedesignCharityFlow.swift` (new), thin flow: catalogue
  rows, DEBUG spec-catalogue override, row-to-Charity resolution, forwards Continue/Back.
- `Tithe/Screens/Redesign/CharityPickerScreen.swift`, `rows: [CharityPickerRow]`,
  `initialSelection: String?`, `primaryAction: (String) -> Void` replace the `RedesignCause`-
  typed API; layout, copy, and the `enabled: selection != nil` rule unchanged.
- `Tithe/Components/Redesign/BranchContentBlocks.swift`, `RedesignCause.row: CharityPickerRow`
  computed property (rawValue as id, label as name).
- `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift`, `.charityPicker`
  renders `RedesignCharityFlow` (was `Screen9C_CharityPicker()`); added
  `@EnvironmentObject var donationService: DonationService` (already carried by Gate 1's
  modifier chain, `TitheApp.swift`).
- `Tithe/Debug/OnboardingSeed.swift`, `charityCatalogue(arguments:)` parses
  `-titheSeedCharityCatalogue spec`.
- `Tithe/Debug/DebugScreenRouter.swift`, fixture `.charityPicker` case passes
  `RedesignCause.allCases.map(\.row)` and `ScreenFixtures.redesignCauseSelection?.rawValue`.
- `TitheTests/RedesignCharityFlowTests.swift` (new), 8 tests: row mapping, no-preselection,
  the container's two-write-then-advance source pin (named mutant), the back-to-`goBack()`
  source pin, and the DEBUG-only spec-catalogue fence (named mutant).
- `TitheTests/OnboardingSeedTests.swift`, 3 tests for `charityCatalogue(arguments:)`.
- `TitheTests/RedesignOnboardingContainerPinTests.swift`, `"charityPicker"` added to
  `wiredCases`; the sweep-guard floor in `test_unwiredCasesFallBackToTheShippedViews` moved
  9 -> 8 (dated correction below).
- `Tithe.xcodeproj/project.pbxproj`, four entries each for `RedesignCharityFlow.swift`
  (production) and `RedesignCharityFlowTests.swift` (test), pattern matched against
  `RedesignFitnessFlow.swift` / `FitnessDebtManagerTests.swift`.

Money-path hard-gate files, `OnboardingState.swift`, `Screen6_Redirect.swift`, `Charity.swift`,
`CopyBank.swift`, `TitheDesignSystem.swift`: untouched (confirmed by `git status`). No new
`#if REDESIGN_ENABLED` site.

## Dated correction: RedesignOnboardingContainerPinTests sweep guard

`test_unwiredCasesFallBackToTheShippedViews`'s sweep guard asserted `unwired.count >= 9`.
Adding `"charityPicker"` to `wiredCases` (as instructed) drops the real unwired count to 8, the
same mechanical effect Tasks 2 and 3's own additions to `wiredCases` had, just not yet enough to
cross this floor. Lowered to 8 with a dated comment, matching the tasks' own precedent, this
guard tracks the count down as each node is wired, not the other way around.

## Dated correction: the brief's "compare.mjs: expect 0.00%" line for charityPicker

Measured `compare.mjs charityPicker` against the design reference: **7.82%**, FAIL (over the
2.5% text gate), matching `registration-round-report.md:189` exactly (`8.09% -> 7.82%`, the
value recorded after that round's own fix pass). `attribution-register.md`, `fix-round-report.md`
and `whole-branch-review.md` all independently attribute this residual to the same cause, and
`CharityPickerScreen.swift`'s own header comment documents it as a known, reported, not-self-
resolved divergence: the reference PNG shows an enabled-looking CTA with no cause selected,
while the written acceptance rule (`03-branches.md`) requires the CTA to stay inert until a
cause is picked; this build follows the written rule. This is 61.9% of the screen's diff
(`attribution-register.md` row 1), open as FD-13/M-11, carried to the founder, not a Swift
defect and not something this task changes.

The plan's own Gap Audit row G15/G20 line ("charityPicker 0.00% pass") does not match its own
cited source (`attribution-register.md`, 8.09%) and appears to conflate this reference-diff
percentage with a *different*, code-stability measurement found in `fix-round-re-review.md`
("charityPicker 0 differing px (0.0000%)"), which is a before/after check of the SAME build's
own shot across an unrelated code change, not a diff against the design reference. The task
brief's "compare.mjs: expect 0.00%" appears to inherit this same conflation.

The Global Constraint that actually governs this ("compare.mjs percentages recorded per node
and compared with the registration-round values (no node may get worse; the residuals in G20
are recorded, not re-tuned)") is what this task satisfies: **7.82%, unchanged from the
registration-round value, no regression.** Recorded here per the code-is-truth rule rather than
chasing a stale expectation number; not raised as a blocking question because the correct
number was independently verifiable against three prior, cross-consistent documents plus the
screen's own code comment, and no code behavior was in question.

## Captures

- `charityPicker.png` (fixture route, `-titheScreen charityPicker`): unchanged behavior,
  compare.mjs 7.82% (matches registration-round value, see correction above).
- `charityPicker-seeded-spec.png` (seeded route, `-titheSeedOnboarding charityPicker
  -titheSeedMethod cause -titheSeedCharityCatalogue spec`): `cmp` byte-identical to
  `charityPicker.png`. Confirmed.
- `charityPicker-live.png` (seeded route, same seed WITHOUT `-titheSeedCharityCatalogue`):
  renders the shipped catalogue, Doctors Without Borders, Khan Academy, The Nature
  Conservancy, Feeding America, St. Jude Children's (`Charity.curated` order), this is the
  live list pending FD-24 (which five causes ship, and slugs for any new ones, remains the
  founder's carried decision).

All captures taken on `tithe-p2a-sim` (`A4A9C095-2498-4583-8DB7-53A7713106F0`) with the status
bar overridden per `05-VISUAL-VERIFICATION.md` section 2, `simctl terminate` before each launch.

## Tests

Build: `xcodebuild build` on the same simulator/DerivedData, succeeded.

Focused run (`RedesignCharityFlowTests`, `OnboardingSeedTests`, `ReleaseFixtureBoundaryPinTests`,
`DebugScreenRouterPinTests`, `RedesignOnboardingContainerPinTests`, `NodePairIdentityPinTests`,
`BranchesPinTests`): **88/88 passed, 0 failures** (`xcrun xcresulttool get test-results summary`).

Named mutants, both applied, run in isolated focused bundles, seen to fail, reverted,
`shasum -a 256 -c` verified restored:

1. Dropped `donationService.selectCharity(charity)` from the container's `.charityPicker`
   case -> `test_pickPerformsBothWritesThenAdvancesInTheirShippedOrder` failed with "must call
   `donationService.selectCharity(charity)` after the state write". Reverted, shasum OK.
2. Changed `RedesignCharityFlow`'s catalogue-path `initialSelectionID` to default to the first
   row when nothing is selected -> `test_noPreselectionAndPillInert` failed
   (`XCTAssertNil failed: "doctors-without-borders"`). Reverted, shasum OK.

## Commit

`c57d40a` `feat(redesign): charity picker wired with the shipped catalogue and the two shipped
writes (plan 2 Task 4)`

## Concerns

- The two dated corrections above (sweep-guard floor, and the plan/brief's stale 0.00%
  expectation for charityPicker's compare.mjs number). Neither required a design or code
  decision, both are documentation-accuracy fixes against already-recorded, cross-consistent
  measurements, but are flagged per the engineering method's "correct visibly, never silently"
  rule.
- FD-13/M-11 (charityPicker's CTA-color reference divergence) remains open and carried to the
  founder, unchanged by this task.
- FD-24 (which five causes ship, and every.org slugs for any new ones) remains open and
  carried, unchanged by this task; `charityPicker-live.png` is the live list pending that
  decision.
