# Task 4 report: Suite, floor, report

Base `62eaf42`. Lane `tithe-redesign-p2a`, UDID `A4A9C095-2498-4583-8DB7-53A7713106F0`
(simulator `tithe-p2a-sim`, already booted), DerivedData
`$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`.

## Full suite (foreground)

```
xcodebuild test -scheme Tithe -destination "id=$UDID" -derivedDataPath "$DD" \
  -resultBundlePath "$DD/p1a-t4-final-1788900965.xcresult"
```
Tail: `** TEST SUCCEEDED **`. Log line:
`Executed 1913 tests, with 4 tests skipped and 0 failures (0 unexpected) in 26.436 (26.881) seconds`.

`xcrun xcresulttool get test-results summary --path <bundle>`:
```json
{
  "expectedFailures" : 0,
  "failedTests" : 0,
  "passedTests" : 1909,
  "result" : "Passed",
  "skippedTests" : 4,
  "totalTestCount" : 1913
}
```
Total = **1913** (1909 passed, 4 skipped, 0 failed).

## Floor

`scripts/ship-check.sh:74`: `MIN_IOS_TESTS=1907` -> `MIN_IOS_TESTS=1913`. Delta +6, reconciled
against the source additions across Tasks 2-3: `AppSelectionScreenPinTests` +2, minus
`OnboardingFinalScreensPinTests`' three deleted `RedesignShieldedApp`/`appSelectionSelection`
pins (-3), `RedesignAppSelectionFlowTests` +6 (5 initial + 1 in the Task 3 review fix round,
`test_setStateUsesTheShippedShieldPredicate`), and one new `OnboardingSeedTests` case
(`test_appSelectionSetSeedParsesCounts`). Net (+2-3+6+1) = +6, matching the measured floor
delta exactly. History entry appended to `scripts/ship-check-history.md` under lane
`tithe-redesign-p2a`, dated 2026-09-08, with the same total/passed/skipped/failed breakdown and
the "Floor 1907 -> 1913" line.

## Ship check

```
TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh
```
Exit code: **0**. Tail:
```
=== iOS tests (tithe-p2a-sim) ===
	 Executed 1913 tests, with 4 tests skipped and 0 failures (0 unexpected) in 26.441 (27.085) seconds
	 Executed 1913 tests, with 4 tests skipped and 0 failures (0 unexpected) in 26.441 (27.086) seconds
2026-09-08 16:58:52.902759-0400 Tithe[67727:6442872] [community] [CommunityService] resolveInviteToken error: Error Domain=com.firebase.functions Code=16 "Sign-in required" UserInfo={NSLocalizedDescription=Sign-in required}
2026-09-08 16:58:52.902959-0400 Tithe[67727:6442872] [community] [CommunityService] resolveInviteToken error: Error Domain=com.firebase.functions Code=16 "Sign-in required" UserInfo={NSLocalizedDescription=Sign-in required}

=== Backend tests ===
Test Suites: 9 passed, 9 total
Tests:       104 passed, 104 total
Snapshots:   0 total
Time:        0.287 s, estimated 1 s
Ran all test suites.

=== Release build ===

=== Amount clamp literals ===

=== VERDICT ===
PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
```
(The two `resolveInviteToken` "Sign-in required" lines are pre-existing expected log noise from
an unauthenticated test session, not a failure signal; the iOS/backend/Release sections all
show clean pass counts and the VERDICT is PASS.)

## Commits

1. `a0aee90` — `chore(gate): bump iOS test floor 1907 -> 1913 (Part 2 plan 1a pins, +6)`.
   Files: `scripts/ship-check.sh`, `scripts/ship-check-history.md` only (confirmed via
   `git status --short` before commit).
2. `3a0a84f` — `docs(redesign): Part 2 plan 1a report (appSelection two-state)`. Files:
   `.planning/redesign/part2-plan1a-report.md` (new), `.planning/redesign/must-fix-before-c7.md`,
   `.planning/redesign/part2-plan1-founder-questions.md` only (confirmed via `git status
   --short` before commit; untracked `.planning/intelligence/*` files were present but not
   staged or touched).

Both commits carry the `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>` trailer.

## Report checklist (`.planning/redesign/part2-plan1a-report.md`)

- [x] 1. Outcome (three sentences)
- [x] 2. Two-node table (node, route point, seeded args, cmp, compare.mjs %, tier, pass/fail)
- [x] 3. Functional checks (picker sheet evidence, FD-21 test names, on-device pick PENDING)
- [x] 4. Designer-file edits (backups, regenerated references + shasums, FLOW/Flow-file edits,
      spine alias, click-through chain)
- [x] 5. Reference regeneration (98 changed, gate recheck, rulings P2/P3 verbatim, residual risk)
- [x] 6. Behavioural rule from P4 (BlockedApps.swift:45-56 citation)
- [x] 7. Universe change 99 -> 100
- [x] 8. Four shipped picker sites + SessionService.swift money-path note
- [x] 9. Designer notes (02-onboarding.md gap, splash.png nondeterminism, sample count footnote)
- [x] 10. Rulings block (P1-P5 verbatim, fenced ```text```)
- [x] 11. Commits

Verified programmatically: no em dash outside the fenced rulings block, no exclamation points,
no emoji, no banned words (failure, punishment, fine, streak, discipline, guilt, owed, window)
in any new prose.

## Doc updates

- `.planning/redesign/must-fix-before-c7.md`: appended item 6, the on-device appSelection pick
  pending device QA, owner `RedesignAppSelectionFlow.swift`, cross-referencing the report.
  Nothing removed.
- `.planning/redesign/part2-plan1-founder-questions.md`: item 1's existing DECIDED line now
  ends with `Report: .planning/redesign/part2-plan1a-report.md.` appended; no other change.

## Concerns

- The floor's +6 breakdown is reconstructed from the Task 2 and Task 3 reports' prose (new
  test method names, minus the three removed `OnboardingFinalScreensPinTests` pins), not from a
  file-by-file `git diff` count of `func test` occurrences across the whole Task 2-3 commit
  range; the reconstructed arithmetic matches the measured delta exactly (+6), which is strong
  corroboration, but a reviewer wanting a second independent count could re-derive it from
  `git diff 62eaf42..b872d96 -- TitheTests/` (or the equivalent earlier range) directly.
- No other concerns. The suite ran clean, the ship check passed on the first attempt, and the
  three commits stayed scoped to exactly the files the brief named.
