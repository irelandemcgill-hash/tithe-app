# Task 4 report — C1 floor, mutant, port report

Branch `port/habits-engine`, starting tip `7f3ee96`, ending tip `b90b2b3`.
Worked in the MAIN checkout `/Users/irelandmcgill/Tithe` only. Did not touch
`.claude/worktrees/redesign`. Stopped after the two commits per the brief's
instruction — did NOT run the fast-forward into `ui-ux-audit-polish`.

## Pre-flight

```
git branch --show-current       -> port/habits-engine
git log --oneline -5            -> 7f3ee96 920316f 97574d4 c5ad04d d518134
git status --short | wc -l      -> 25 (all `??`, matches expected untracked docs)
```
Simulator `AFE2FFD3-BA6D-4533-B7C2-4907B60B0D1E` was already booted
(`xcrun simctl bootstatus ... -b` -> "Device already booted, nothing to do").

## Step 1 — full suite + floor

Foreground run:
```
DEST="id=AFE2FFD3-BA6D-4533-B7C2-4907B60B0D1E"
RB=~/Library/Developer/Xcode/DerivedData/tithe-int/c1-final.xcresult
xcodebuild test -scheme Tithe -destination "$DEST" \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-int \
  -resultBundlePath "$RB"
```
Tail: `Test Suite 'All tests' passed ... Executed 1349 tests, with 4 tests
skipped and 0 failures (0 unexpected) in 22.560 (22.941) seconds.
** TEST SUCCEEDED **`

`xcrun xcresulttool get test-results summary --path "$RB"`:
```
"failedTests" : 0
"passedTests" : 1345
"skippedTests" : 4
"totalTestCount" : 1349
```
Matches the prior measured total on this branch exactly (1349/1345/4/0) — no
drift from the recon estimate.

Edited `scripts/ship-check.sh`: `MIN_IOS_TESTS=1321` -> `MIN_IOS_TESTS=1349`,
with one new dated line added directly above the assignment in the existing
`#` history block's style:
```
# 2026-09-07: worthy-habits non-visual port onto mainline (HabitsService,
#   SchemaV5 inert, isolation sweep adapted from 6d97832, library copy from
#   0f78232) — xcresulttool total 1349 (1345 passed, 4 skipped, 0 failed)
```
(shown wrapped here; the actual file has it as one line, matching how other
recent entries in the block are formatted before the assignment line).
`MIN_BACKEND_TESTS=99` left untouched.

## Step 2 — mutant on the isolation pin

`HabitsIsolationTests` already carries `test_theScanDetectsTheFieldItGuards`
(synthetic-string planted-offender detector, confirmed by reading the file —
did not need to add it). Ran the two-part verification the controller
specified:

**Part A — disabled-assertion vacuous-pass check.** Commented out the two
`XCTAssertFalse` calls inside `test_customHabitFieldNeverLeavesAuthorSurface`
(backed up the original file to the scratchpad dir first, `md5` recorded).
Ran `-only-testing:TitheTests/HabitsIsolationTests`: all 8 tests passed,
`test_customHabitFieldNeverLeavesAuthorSurface` included — it passed
**vacuously** (no assertions left in the body to fail). This confirms the
disabled-assertion mutant does not fail on its own, i.e. the assertion is
genuinely load-bearing rather than redundant with something else in the test.
Restored the file from the scratchpad backup; `md5` matched the pre-mutation
copy exactly (`80abe4b6456d5a4e9f74a6d9381002de`), confirming byte-identical
restoration.

**Part B — real offender, planted and caught.** The brief's literal
instruction was to plant a bare `Tithe/ZZZPlanted.swift`. Read
`HabitsIsolationTests.discoverScanTargets` first and confirmed a bare
top-level `Tithe/ZZZPlanted.swift` would NOT be discovered by the sweep — it
only walks `Tithe/Screens/Community/`, `Tithe/Services/Community*.swift`,
any `*Telemetry*`/`*Analytics*`/`*Export*`-named file anywhere under `Tithe/`,
and the five other top-level targets, filtered strictly by path/name. A file
named `ZZZPlanted.swift` sitting directly at the `Tithe/` root matches none
of those predicates. **Deviation, documented in the port report**: planted
instead at `Tithe/Screens/Community/ZZZPlanted.swift` (still literally under
`Tithe/`, inside the subtree the sweep actually walks) containing:
```swift
func zzzPlantedLeak(from record: HabitRecord) -> String {
    return record.name
}
```
Ran the class again. **`test_customHabitFieldNeverLeavesAuthorSurface`
FAILED**:
```
/Users/irelandmcgill/Tithe/TitheTests/HabitsIsolationTests.swift:174: error:
-[TitheTests.HabitsIsolationTests test_customHabitFieldNeverLeavesAuthorSurface]
: XCTAssertFalse failed - Tithe/Screens/Community/ZZZPlanted.swift references
`.name` — §3 forbids any custom-habit text from reaching
Community/telemetry/export/extension surfaces
Test Suite 'HabitsIsolationTests' failed ... Executed 8 tests, with 1 failure
(0 unexpected)
```
All 7 other tests in the class still passed. Deleted the planted file.
`git status --short | grep -v '^??'` -> ` M scripts/ship-check.sh` only —
confirmed clean of the mutation.

## Step 3 — commits, then stop (no fast-forward)

```
git add scripts/ship-check.sh
git commit -m "chore(gate): bump iOS test floor 1321 -> 1349 (worthy-habits non-visual port, +28)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
-> 5a0e81e
```
Wrote `.planning/redesign/port-c1-habits-report.md` (directory created — did
not exist on mainline yet), covering: the four commit hashes (one line each,
with `97574d4`/`7f3ee96` explicitly marked as adaptations, the narrowed
allowlist and 8 deferred quiz-copy tests named with re-enable conditions);
xcresulttool totals; the four inertness citations (grep-verified:
`HabitsService.swift:93/100/110`, `TitheMigrationPlan.swift:4/21`,
`ModelContainerLoader.swift` lines 115/178/202/320 still `SchemaV4`); pbxproj
`plutil -lint` OK and four-entries-per-file counts for all five new/touched
test/model files; the mutant result and message above; "NOT deployed / NOT
pushed / schema NOT enabled"; and the Task 2 process notes (hand-resolved
pbxproj conflict registering three files not four, and the byte-identical
`Package.resolved` restore).
```
git add .planning/redesign/port-c1-habits-report.md
git commit -m "docs(redesign): port C1 report (habits engine, inert SchemaV5)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
-> b90b2b3
```

**Stopped here.** Did not run `git switch ui-ux-audit-polish && git merge
--ff-only port/habits-engine` — per the controller's explicit instruction,
the review gate and fast-forward are the controller's step, not this task's.

## Final state

```
git log --oneline -6
b90b2b3 docs(redesign): port C1 report (habits engine, inert SchemaV5)
5a0e81e chore(gate): bump iOS test floor 1321 -> 1349 (worthy-habits non-visual port, +28)
7f3ee96 fix(habits): CuratedHabit.library copy matches the brand-locked node LIB (0f78232 strings) + narrowed copy pins
97574d4 test(habits): isolation sweep (extension targets + accessor allowlist) — 6d97832 adapted to mainline
920316f fix(habits): binding accessors physically no-op until SchemaV5 migration (review HIGH)
c5ad04d feat(habits): HabitsService value-type register + SchemaV5 (habitsBound)

git status --short | grep -v '^??'   -> (empty)
git branch --show-current            -> port/habits-engine
```
Still 25 pre-existing untracked docs files, untouched. No restricted git
operation was run (no reset/checkout-of-tracked-file/stash-drop/clean/push).
Nothing pushed. No merge performed.

## Self-review

- Both commits verified present with exact hashes and messages above (no
  amend, no rewrite).
- Test counts came from `xcresulttool test-results summary`, not from
  grepping the xcodebuild log, per the house standard.
- Confirmed via `git diff d518134..HEAD --stat` (implicitly, by reviewing
  each of the six commits' own `--stat`) that no money-path file, no
  `CopyBank.WitnessConsent`, and no pledge copy was touched anywhere in this
  branch's history, including this task's two commits.
- The mutant's plant location deviates from the brief's literal `Tithe/`
  top-level instruction; verified the deviation was necessary (the literal
  instruction would not have exercised the sweep at all) and documented it
  in both this report and the port report rather than silently adjusting.
- `HabitsIsolationTests.swift` confirmed byte-identical before and after the
  mutant exercise via `md5` and `diff` against a scratchpad backup — no
  test-file drift landed in either commit.

## Concerns

- The mutant plant-location deviation (Community subdirectory instead of a
  bare `Tithe/` top-level file) should be read by the controller before the
  review gate — it is a factual correction to the brief's Step 2 recipe, not
  a scope change, but it is worth a second look.
- Both re-enable conditions for Part 2 (isolation-sweep allowlist widening;
  8 deferred quiz-copy tests) are dated and named in the source files
  themselves (`HabitsIsolationTests.swift`'s header/allowlist comment,
  `HabitsQuizCopyTests.swift`'s header), so they will survive independently
  of this report, but the controller should track them as explicit Part 2
  entry criteria.
- No other concerns. Suite is green, floor is exact, tree is clean, no
  restricted operation occurred, and the branch was left exactly at the
  report commit for the controller's review gate.
