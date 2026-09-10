# R10 report: delivery detection for a carried fitness debt

Worktree: `/Users/irelandmcgill/Tithe/.claude/worktrees/proposal-debt`, branch
`proposal/fitness-debt-lifecycle`. HEAD before this work: `27979b0`.

## Files touched

- `Tithe/Models/FitnessDebt.swift` — added `ceilingDate`, `isPastCeiling` reads it.
- `Tithe/Services/HealthKitService.swift` — `HealthKitServiceProtocol.fetchTotal(for:from:to:)`
  (requirement + extension default), `HealthKitService.fetchTotal`, `workoutCount(from:to:)`,
  `quantityType(for:)`, `unit(for:)`, `debugDeliveredOverride(arguments:)`.
- `Tithe/Services/SessionService.swift` — `settleDeliveredFitnessDebtIfNeeded()`, wired into
  `reconcile()` right after `expireStaleFitnessDebtIfNeeded()`.
- `TitheTests/FitnessConsequenceTests.swift` — `MockHealthKitService.fetchTotal` +
  `deliveredTotals` + `fetchTotalCalls`.
- `TitheTests/Seams/HealthAuthorizationSeamTests.swift` — `UnverifiedHealthService.fetchTotal` +
  `deliveredTotal`.
- `TitheTests/SessionServiceTests.swift` — 7 new tests (a)-(f) plus the exact-gap mutant pin.
- `TitheTests/HealthKitServiceTests.swift` — 5 new tests for the range-fetch stub and
  `debugDeliveredOverride(arguments:)`.

## Deviations from the brief

None. Implemented the detector body verbatim as specified (§2), added `ceilingDate` as
specified, generalized the three today-queries as specified, added the DEBUG guard with
`-titheDebugDeliveredTotal` as specified, and confirmed HomeView needs no change (§3):
`HomeView.refresh()` re-reads `FitnessDebtManager.loadStoredDebt()` fresh on both `.onAppear`
and `scenePhase == .active` (`Tithe/Screens/Home/HomeView.swift:587,599,1097`), the same
triggers that call `SessionService.reconcile()`, so a debt the detector settles disappears
from Home on the next foreground read without any HomeView edit.

One judgment call not spelled out in the brief: commit granularity. Split into 5 commits
(model → HealthKit capability → test mocks → detector → tests) rather than 2, since each
commit compiles and reviews independently.

## Commands run

```
xcodebuild build-for-testing -project Tithe.xcodeproj -scheme Tithe \
  -destination "id=A4A9C095-2498-4583-8DB7-53A7713106F0" \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-proposal-debt

xcodebuild test-without-building -project Tithe.xcodeproj -scheme Tithe \
  -destination "id=A4A9C095-2498-4583-8DB7-53A7713106F0" \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-proposal-debt \
  -only-testing:TitheTests/SessionServiceTests -only-testing:TitheTests/HealthKitServiceTests \
  -resultBundlePath .../scratchpad/r10-focused-1789059396.xcresult

# mutant cycles: edit -> build-for-testing -> test-without-building -only-testing:<named test> -> revert -> shasum -c

xcodebuild test-without-building -project Tithe.xcodeproj -scheme Tithe \
  -destination "id=A4A9C095-2498-4583-8DB7-53A7713106F0" \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-proposal-debt \
  -resultBundlePath .../scratchpad/r10-full-suite-1789059694.xcresult
```

All builds foreground, no `CODE_SIGNING_ALLOWED=NO`, no destructive git ops.

## Focused run (SessionServiceTests + HealthKitServiceTests)

Bundle: `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/r10-focused-1789059396.xcresult`

61 executed, 61 passed, 0 failed, 0 skipped. (47 SessionServiceTests + 14 HealthKitServiceTests.)

## Named mutants

All three applied to the reverted-clean tree (post-commit-5), rebuilt (foreground
`build-for-testing`), the single named test run (`test-without-building
-only-testing:...`), observed to fail, then the edit was reversed and the file's shasum
checked against the pre-mutant baseline.

Pre-mutant baseline shasums (sha256):
```
31030523f70608636c5c646d1bf593a5943887fa9eca9136b9724fbfe7c79219  Tithe/Services/SessionService.swift
f99022ec4d0c7352588b6c9b09b407544e3f803c75cccab06e51c20d7c48fa71  Tithe/Models/FitnessDebt.swift
a37ddd6b5d62dd5cfd2e0e80de08e481c4e9c406480668dda6b149d8a70e4673  Tithe/Services/HealthKitService.swift
```

- **(g)** `>=` → `>` in the primary comparison
  (`guard primary >= debt.remainingDeficit, secondaryCovered else { return }`).
  Named test `testSettleDeliveredFitnessDebtIfNeeded_deliveredExactlyTheGap_settles`
  (delivers exactly 5,000 against a 5,000 gap) **failed** as expected under the mutant
  (`XCTAssertNil` failed — debt stayed open). Reverted; `SessionService.swift` shasum
  matches `31030523...` post-revert.

- **(h)** Removed the `hasVerifiedReadAccess` guard
  (`guard let health = healthKitService else { return }`, dropping the access check).
  Named test `testSettleDeliveredFitnessDebtIfNeeded_unverifiedReadAccess_untouched`
  **failed** as expected (debt settled on unverified reads with a total of 999,999).
  Reverted; shasum matches.

- **(i)** Removed the `!debt.isPastCeiling()` guard
  (`guard let debt = FitnessDebtManager.loadStoredDebt() else { return }`).
  Named test `testSettleDeliveredFitnessDebtIfNeeded_pastCeiling_untouched` **failed** as
  expected (a day-14+ debt settled instead of staying for the sweep). Reverted; shasum
  matches.

Post-revert verification (all three files at once, after all three mutant cycles):
```
$ shasum -a 256 -c pre-mutant-shasums.txt
Tithe/Services/SessionService.swift: OK
Tithe/Models/FitnessDebt.swift: OK
Tithe/Services/HealthKitService.swift: OK
```

## Full foreground suite (final, on the reverted-clean tree)

Bundle: `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/r10-full-suite-1789059694.xcresult`

`xcrun xcresulttool get test-results summary`:
- total: 1409
- passed: 1405
- skipped: 4
- failed: 0
- expectedFailures: 0
- result: Passed

The 4 skipped tests were already skipped before this work (not investigated further; not
related to R10 — none are in `SessionServiceTests`, `HealthKitServiceTests`,
`FitnessConsequenceTests`, or `HealthAuthorizationSeamTests`).

## Commits (chronological, all on `proposal/fitness-debt-lifecycle`)

1. `585454e` refactor(fitness-debt): hoist the day-14 ceiling date out of isPastCeiling
2. `c878dc2` feat(fitness-debt): add a HealthKit range-total read (R10)
3. `2000574` test(fitness-debt): give the Health mocks a controllable range total (R10)
4. `7bc681c` feat(fitness-debt): settle a carried debt on delivery since the last break (R10)
5. `50ca676` test(fitness-debt): pin R10 delivery detection and the range-fetch stub

Working tree clean after commit 5 (`git status --short` empty).
