# R10 fix round report (proposal branch)

Worktree `/Users/irelandmcgill/Tithe/.claude/worktrees/proposal-debt`, branch `proposal/fitness-debt-lifecycle`.
Started at HEAD `50ca676`. Finished at HEAD `0372900ba5b17f35c451510a6d4c98b8a71b6289`, working tree clean.

## Commits

1. `4878134d3b9b10c7611ffc4aa6817821706ef33f` — fix(fitness-debt): re-read guard, single in-flight detector, and home
   revision signal for R10
   - `Tithe/Services/SessionService.swift`, `Tithe/Screens/Home/HomeView.swift`,
     `Tithe/Services/HealthKitService.swift`, `Tithe/Models/FitnessDebt.swift`
2. `0372900ba5b17f35c451510a6d4c98b8a71b6289` — test(fitness-debt): pin R10 fix round issues 1, 2, 4, 9, 10, and prose
   cleanup
   - `TitheTests/FitnessConsequenceTests.swift`, `TitheTests/HealthKitServiceTests.swift`,
     `TitheTests/Seams/HealthAuthorizationSeamTests.swift`, `TitheTests/SessionServiceTests.swift`

## Issues addressed

- **Issue 1 (stale-debt guard).** `settleDeliveredFitnessDebtIfNeeded()` (`SessionService.swift:1740-1764`) re-reads
  `FitnessDebtManager.loadStoredDebt()` after the awaits and guards `current == debt` (whole-value `Equatable`
  comparison) before calling `closeDebt`. `MockHealthKitService` gained an `onFetch: (() -> Void)?` hook
  (`FitnessConsequenceTests.swift`), fired inside `fetchTotal`. New test
  `testSettleDeliveredFitnessDebtIfNeeded_debtChangedWhileFetchInFlight_leftUntouched` replaces the stored debt with
  a merged, larger one from inside the hook and asserts it survives untouched with empty history.
- **Issues 5 and 10 (single in-flight detector, order pinned through `reconcile()`).** `SessionService` holds
  `private(set) var settleDeliveredTask: Task<Void, Never>?`; `reconcile()` only spawns a new detector Task when
  `settleDeliveredTask == nil`, and the task clears its own handle on completion, mirroring
  `fitnessProgressRefreshTask`. `testSweepThenDetector_deliveredDayFourteenDebt_lapsesNotSettles` now calls
  `service.reconcile()` and `await service.settleDeliveredTask?.value` instead of calling the sweep and detector by
  hand.
- **Issue 4 (Home learns about the close in the same foreground).** Added
  `@Published private(set) var fitnessDebtRevision: Int = 0` to `SessionService`, bumped (`&+= 1`, main actor) at
  the end of `expireStaleFitnessDebtIfNeeded()` (after `closeDebt(outcome: .lapsed)`) and at the end of
  `settleDeliveredFitnessDebtIfNeeded()` (after `closeDebt(outcome: .settled)`). `HomeView.swift` adds
  `.onChange(of: sessionService.fitnessDebtRevision) { _, _ in refresh() }` next to the existing `.onAppear` /
  `scenePhase` refresh block — the one permitted HomeView edit. Three new tests pin +1 on settle, +1 on lapse, and
  unchanged when nothing closes.
- **Issue 2 (fetch window and secondary comparison pinned).** New test
  `testSettleDeliveredFitnessDebtIfNeeded_fetchWindow_pinnedToLatestBreakDate` mints a two-break debt via the
  designated initializer (`startDate` 5 days ago, `latestBreakDate` 2 days ago) and asserts exactly one
  `fetchTotalCalls` entry with `start == debt.latestBreakDate`, `end` within a second of now, `type == debt.goalType`.
  New test `testSettleDeliveredFitnessDebtIfNeeded_compoundSecondaryExactly_settles` delivers the secondary metric
  at exactly `secondaryRemainingDeficit` and asserts settlement with two fetch calls, the second reading the
  secondary type.
- **Issue 3 (prose).** Removed every em dash added by R10 in `FitnessDebt.swift`, `HealthKitService.swift`,
  `HealthKitServiceTests.swift`, `SessionServiceTests.swift`; rewrote `FitnessDebt.swift:268` to drop "failure"
  ("so a nil calendar result reads as never past the ceiling..."); renamed the detector's local `owed` to
  `secondaryGap`. Verified via `git diff 27979b0 -- <7 touched files>` grepped for `—` and the banned-word list:
  zero matches in added prose (two apparent hits, `followed`/`define`, are substring false positives, not the
  banned words).
- **Issue 6 (dead `min`).** Detector now uses `Date()` directly as the window end, with a comment noting the
  ceiling guard above already bounds it.
- **Issue 7.** `debugDeliveredOverride(arguments:)` and its declaration are wrapped in `#if DEBUG` /
  `#endif` in `HealthKitService.swift`; `HealthKitServiceTests.swift` (DEBUG test target) compiles and passes
  unchanged.
- **Issue 9.** Added `testSettleDeliveredFitnessDebtIfNeeded_unverifiedThroughExistential_leavesDebtUntouched` to
  `HealthAuthorizationSeamTests.swift`: sets `UnverifiedHealthService.deliveredTotal = 999_999`, holds it through
  the `HealthKitServiceProtocol?` existential on a real `SessionService`, and asserts the unverified-access guard
  blocks settlement.
- **Issue 11.** Detector now guards `primary >= debt.remainingDeficit` before touching the secondary metric at
  all; the secondary `fetchTotal` call only runs once the primary is covered.

## Build and test commands

- App build: `xcodebuild build -project Tithe.xcodeproj -scheme Tithe -destination "id=A4A9C095-2498-4583-8DB7-53A7713106F0" -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-proposal-debt` → **BUILD SUCCEEDED**
- Focused run (SessionServiceTests, HealthKitServiceTests, HealthAuthorizationSeamTests, FitnessConsequenceTests):
  `.../r10fix-focused-1789060633.xcresult` → 97 total / 97 passed / 0 skipped / 0 failed
- Mutant (g) primary `>=` → `>`: `.../r10fix-mutant-g-1789060738.xcresult` → killed by
  `testSettleDeliveredFitnessDebtIfNeeded_deliveredExactlyTheGap_settles` (both assertions failed)
- Mutant (h) removed `hasVerifiedReadAccess` guard: `.../r10fix-mutant-h-1789060793.xcresult` → killed by
  `testSettleDeliveredFitnessDebtIfNeeded_unverifiedReadAccess_untouched`
- Mutant (i) removed `!debt.isPastCeiling()` guard: `.../r10fix-mutant-i-1789060850.xcresult` → killed by
  `testSettleDeliveredFitnessDebtIfNeeded_pastCeiling_untouched`
- Mutant (j) `debt.latestBreakDate` → `debt.startDate` (both call sites): `.../r10fix-mutant-j-1789060918.xcresult`
  → killed by `testSettleDeliveredFitnessDebtIfNeeded_fetchWindow_pinnedToLatestBreakDate`
- Mutant (k) secondary `>=` → `>`: `.../r10fix-mutant-k-1789060976.xcresult` → killed by
  `testSettleDeliveredFitnessDebtIfNeeded_compoundSecondaryExactly_settles`
- Full suite (FOREGROUND): `.../r10fix-full-suite-1789061035.xcresult` → **total 1416 / passed 1412 / skipped 4 /
  failed 0**, result Passed

All bundle paths above are under
`/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/`.

## Mutant shasum verification

`shasum -a 256 Tithe/Services/SessionService.swift` before any mutant and after every revert:
`0cac12f7ebebd5b5ca8003b4faf8e1717e5029549717e1e678ec3aec84016879` — identical before mutant (g), after reverting
(g), after reverting (h), after reverting (i), after reverting (j), and after reverting (k). `git diff --stat`
showed no changes against HEAD after the last revert.

## Deviations

None from the fix brief.

## Status

Complete. All 11 steps done, five mutants applied/killed/reverted with individual result bundles, working tree
clean at `0372900ba5b17f35c451510a6d4c98b8a71b6289`, foreground full suite passed (1416/1412/4/0).
