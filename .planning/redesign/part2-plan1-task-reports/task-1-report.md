# Task 1: The flag and its pin — Report

**Branch:** `redesign-2026-09`, worked from HEAD `a16f8f7`, resulting commit `977f2e0`.
**Worktree:** `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`

## What was implemented

1. Created `TitheTests/RedesignFlagPinTests.swift`, verbatim per the brief — two pins:
   - `test_flagIsSetInDebugConfigurationsOnly`: scans `Tithe.xcodeproj/project.pbxproj` for every
     `XCBuildConfiguration` block, and asserts every `name = Debug;` block that sets
     `SWIFT_ACTIVE_COMPILATION_CONDITIONS` also carries `REDESIGN_ENABLED`, and no `name = Release;`
     block carries it at all.
   - `test_everyRedesignEnabledIfHasAnElse`: scans every `.swift` file under `Tithe/` for
     `#if REDESIGN_ENABLED ... #endif` blocks and asserts each has an `#else` before its `#endif`
     (Task 1 lands zero such sites; the assertion holds vacuously and the site count is printed).
2. Registered the new test file in `Tithe.xcodeproj/project.pbxproj` with four entries mirroring
   `ReleaseFixtureBoundaryPinTests.swift`'s four entries (PBXBuildFile, PBXFileReference, TitheTests
   group child, TitheTests Sources build phase), using fresh 24-hex ids:
   - PBXBuildFile: `C7C2A107C755BC418A0EA744`
   - PBXFileReference: `DC432BC8810716C8382EB244`
   `plutil -lint` passed after this edit.
3. Added the flag to the sole Debug build-settings block in the project that sets
   `SWIFT_ACTIVE_COMPILATION_CONDITIONS` (project-level Debug config, `name = Debug;` at line 2798
   in the original file / line 2802 post-registration-edit — the block containing what was line
   2795, `MTL_FAST_MATH = YES;` neighbor `SWIFT_ACTIVE_COMPILATION_CONDITIONS`):
   ```
   SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG REDESIGN_ENABLED $(inherited)";
   ```
   Confirmed via `grep -c "SWIFT_ACTIVE_COMPILATION_CONDITIONS"` that this is the ONLY such line in
   the entire pbxproj, so no other Debug block needed the flag and no Release block was touched.

## TDD evidence

### RED (before Step 3 — flag not yet added)

Command:
```bash
RB="$DD/p2a-t1-red.xcresult"
xcodebuild test -scheme Tithe -destination "id=$UDID" -derivedDataPath "$DD" -resultBundlePath "$RB" -only-testing:TitheTests/RedesignFlagPinTests
```

Output (relevant lines):
```
REDESIGN_ENABLED sites: 0
Test Case '-[TitheTests.RedesignFlagPinTests test_everyRedesignEnabledIfHasAnElse]' passed (0.078 seconds).
Test Case '-[TitheTests.RedesignFlagPinTests test_flagIsSetInDebugConfigurationsOnly]' started.
.../RedesignFlagPinTests.swift:27: error: -[TitheTests.RedesignFlagPinTests test_flagIsSetInDebugConfigurationsOnly] : XCTAssertEqual failed: ("0") is not equal to ("1") - every Debug block that sets conditions must carry REDESIGN_ENABLED
Test Case '-[TitheTests.RedesignFlagPinTests test_flagIsSetInDebugConfigurationsOnly]' failed (0.025 seconds).
	 Executed 2 tests, with 1 failure (0 unexpected) in 0.103 (0.103) seconds
** TEST FAILED **
```

xcresulttool summary:
```
xcrun xcresulttool get test-results summary --path "$RB"
"failedTests" : 1,
"passedTests" : 1,
"totalTestCount" : 2
```
Matches the brief's expectation exactly: 2 executed, 1 failed
(`test_flagIsSetInDebugConfigurationsOnly`: debugWithFlag 0 ≠ debugWithConditions 1).

### GREEN (after Step 3 — flag added)

Same command, new bundle `p2a-t1-green.xcresult`:
```
Test Case '-[TitheTests.RedesignFlagPinTests test_everyRedesignEnabledIfHasAnElse]' passed (0.076 seconds).
Test Case '-[TitheTests.RedesignFlagPinTests test_flagIsSetInDebugConfigurationsOnly]' passed (0.006 seconds).
	 Executed 2 tests, with 0 failures (0 unexpected) in 0.083 (0.084) seconds
** TEST SUCCEEDED **
```

xcresulttool summary:
```
"failedTests" : 0,
"passedTests" : 2,
"totalTestCount" : 2
```

## Both configuration builds (Step 4)

```bash
xcodebuild build -scheme Tithe -configuration Debug -destination "id=$UDID" -derivedDataPath "$DD" -quiet
→ exit code 0, no "error:" lines. (Warnings only: Crashlytics dSYM timing note, unrelated.)

xcodebuild build -scheme Tithe -configuration Release -destination "id=$UDID" -derivedDataPath "$DD" -quiet
→ exit code 0, no "error:" lines. Pre-existing Swift 6 mode warnings only (main-actor isolation,
  deprecated APIs, unused-value warnings across several unrelated files) — none new, no compile
  errors, no site in the app yet references REDESIGN_ENABLED so behavior is unaffected in both
  configurations.
```
Both `BUILD SUCCEEDED` (verified by exit code; `-quiet` suppresses the literal "BUILD SUCCEEDED"
banner text on success, so the check used `$?` directly after each xcodebuild invocation ran with
`set -o pipefail` and no intervening pipe).

## Mutant (Step 5)

Mutated the project-level Release build-settings block (`name = Release;`, the block below the
Debug block edited in Step 3) by adding:
```
SWIFT_ACTIVE_COMPILATION_CONDITIONS = "REDESIGN_ENABLED";
```

Re-ran the pin (`p2a-t1-mutant.xcresult`):
```
.../RedesignFlagPinTests.swift:28: error: -[TitheTests.RedesignFlagPinTests test_flagIsSetInDebugConfigurationsOnly] : XCTAssertEqual failed: ("1") is not equal to ("0") - REDESIGN_ENABLED must never appear in a Release block
	 Executed 2 tests, with 1 failure (0 unexpected) in 0.104 (0.105) seconds
** TEST FAILED **
```
xcresulttool: `"failedTests" : 1, "passedTests" : 1, "totalTestCount" : 2`. The pin caught the
mutant as designed.

Restore:
```
shasum -a 256 Tithe.xcodeproj/project.pbxproj (before mutant)  = e5d6cc7a81de2becc6757e6f4a012ac235769d90368361517b92f0a599e5b3bb
shasum -a 256 Tithe.xcodeproj/project.pbxproj (after restore)  = e5d6cc7a81de2becc6757e6f4a012ac235769d90368361517b92f0a599e5b3bb
```
Byte-identical. `plutil -lint` OK after restore. `git diff --stat` at that point showed only the
5-insertion/1-deletion diff against the pre-task committed baseline (the four registration lines
plus the one intended `SWIFT_ACTIVE_COMPILATION_CONDITIONS` line change) — no trace of the mutant
line remained. Re-ran the pin once more post-restore to confirm GREEN before committing:
`"failedTests" : 0, "passedTests" : 2, "totalTestCount" : 2`.

## Commit

```
977f2e0 feat(redesign): REDESIGN_ENABLED compile flag, Debug configuration only, with structural pins

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>
```
Files: `Tithe.xcodeproj/project.pbxproj` (6 lines changed: +5/-1), `TitheTests/RedesignFlagPinTests.swift`
(new, 54 lines). `git status` clean after commit.

## Files changed

- `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign/Tithe.xcodeproj/project.pbxproj`
  (4 registration lines added for the new test file; 1 line changed to add
  `REDESIGN_ENABLED` to the project-level Debug compilation conditions)
- `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign/TitheTests/RedesignFlagPinTests.swift`
  (new file, verbatim from the brief)

## Self-review

- Brief completeness: all 5 steps executed in order (write failing pin → RED → add flag → GREEN +
  both builds → mutant + commit). Confirmed.
- The pin's two tests genuinely assert what the brief describes: `test_flagIsSetInDebugConfigurationsOnly`
  counts Debug blocks with `SWIFT_ACTIVE_COMPILATION_CONDITIONS` and requires the flag in all of
  them and none of the Release blocks; `test_everyRedesignEnabledIfHasAnElse` walks every `.swift`
  file under `Tithe/` and requires an `#else` before every `#if REDESIGN_ENABLED ... #endif`.
  Verified both pins actually exercise their intended failure mode via the RED run and the mutant
  run respectively (each failed for the exact reason named in the assertion message).
  `test_everyRedesignEnabledIfHasAnElse` was never independently driven to fail in this task
  (Task 1 introduces zero `#if REDESIGN_ENABLED` sites, so there is nothing to mutate for it yet —
  that pin's teeth get exercised starting with the task that adds the first route point); this is
  expected per the brief ("Task 1 lands zero sites; later tasks add them").
- The pbxproj diff against the pre-task committed baseline is exactly: the four registration
  entries (PBXBuildFile, PBXFileReference, group child, Sources build phase) plus the one
  `SWIFT_ACTIVE_COMPILATION_CONDITIONS` line inside the project-level Debug block. Verified with
  `git show --stat HEAD` and `git show HEAD -- Tithe.xcodeproj/project.pbxproj`. No Release block
  carries the flag in the committed state (`grep -c "REDESIGN_ENABLED"` = 1 across the whole file).
- Commit trailer present verbatim: `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.
- Confirmed `scripts/ship-check.sh` was not touched (`git diff a16f8f7 HEAD -- scripts/ship-check.sh`
  is empty) — the floor bump is explicitly out of scope for Task 1 per the brief.
- No file outside the brief's two named files was modified; `git status` is clean post-commit.

## Concerns

None. Both Debug and Release configurations build clean (pre-existing warnings only, no new
errors introduced). The flag exists in exactly one place, is Debug-only, and the pin proves it
structurally; the mutant proved the pin has teeth and the restore was verified byte-identical by
SHA-256 before committing.

## Fix round 1

Addresses the two Important findings from the Task 1 review, resolved by controller rulings R6
and R7. Worked from HEAD `977f2e0`, resulting commit `5f4c0d8`.

### What changed

`TitheTests/RedesignFlagPinTests.swift`, inside `test_everyRedesignEnabledIfHasAnElse`'s line
walker: the old condition treated any line starting with `#else` — including `#elseif ...` — as
satisfying the "has a guaranteed fallback" requirement. Per Ruling R6, only a bare `#else`
counts now:

```swift
// Only a BARE `#else` counts as the guaranteed fallback branch. `#elseif ...` also
// starts with "#else" but does not guarantee compilation when its own condition is
// false, so it must not satisfy this pin (see Task 1 review, Important 1 / Ruling R6).
let isBareElse = l.hasPrefix("#else") && !l.hasPrefix("#elseif")
if l.hasPrefix("#if ") { depthStack.append((i + 1, l.contains("REDESIGN_ENABLED"), false)) }
else if isBareElse, !depthStack.isEmpty { depthStack[depthStack.count - 1].sawElse = true }
else if l.hasPrefix("#endif"), let top = depthStack.popLast() {
    if top.isFlag { sites += 1; if !top.sawElse { offenders.append("\(f.lastPathComponent):\(top.line)") } }
}
```

Nothing else in the walker changed. This is the exact form the ruling names
(`l.hasPrefix("#else") && !l.hasPrefix("#elseif")`), which is equivalent to the more verbose
enumerated form R6 also offers.

### Covering test run (clean tree, GREEN)

```bash
UDID=A4A9C095-2498-4583-8DB7-53A7713106F0
DD="$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a"
RB="$DD/p2a-t1-fixround1-final-1788873357.xcresult"
xcodebuild test -scheme Tithe -destination "id=$UDID" -derivedDataPath "$DD" \
  -resultBundlePath "$RB" -only-testing:TitheTests/RedesignFlagPinTests
xcrun xcresulttool get test-results summary --path "$RB"
```

Output:
```
REDESIGN_ENABLED sites: 0
Executed 2 tests, with 0 failures (0 unexpected) in 0.085 (0.086) seconds
** TEST SUCCEEDED **
```
xcresulttool summary: `"failedTests" : 0, "passedTests" : 2, "totalTestCount" : 2`. Matches the
required executed count of 2.

### Pin-2 mutant (Ruling R7)

**File:** `Tithe/Components/Redesign/TermsCell.swift` (chosen as a small leaf file under
`Tithe/Components/Redesign/`, 793 bytes / 19 lines pre-mutant).

**Block appended at file scope** (after the closing brace of `TermsCell`):
```swift
#if REDESIGN_ENABLED
// mutant
#elseif DEBUG
// mutant
#endif
```

**Pre-mutant hash:**
```
848c1d7cc935662c2e7ad7d26cbcf4f112187e2057ddfc163b1917a53cd31270  Tithe/Components/Redesign/TermsCell.swift
```

**Run 1 — fixed walker + mutant present** (`p2a-t1-fixround1-mutant-1788873238.xcresult`):
```
/Users/irelandmcgill/Tithe/.claude/worktrees/redesign/TitheTests/RedesignFlagPinTests.swift:54:
error: -[TitheTests.RedesignFlagPinTests test_everyRedesignEnabledIfHasAnElse] :
XCTAssertEqual failed: ("["TermsCell.swift:21"]") is not equal to ("[]")
- #if REDESIGN_ENABLED without #else:
Executed 2 tests, with 1 failure (0 unexpected) in 0.100 (0.101) seconds
** TEST FAILED **
```
xcresulttool: `"failedTests" : 1, "passedTests" : 1, "totalTestCount" : 2`. The fixed pin caught
the mutant, naming `TermsCell.swift:21` (the `#if REDESIGN_ENABLED` line) as required.

**Old-walker observation (empirical, per R7):** with the mutant still in place, the pin test file
was temporarily replaced with the pre-fix (HEAD `977f2e0`) version of
`RedesignFlagPinTests.swift` — i.e. the OLD walker (`l.hasPrefix("#else")` with no `#elseif`
exclusion) — and the same focused run was repeated
(`p2a-t1-fixround1-oldwalker-1788873313.xcresult`):
```
Executed 2 tests, with 0 failures (0 unexpected) in 0.084 (0.086) seconds
** TEST SUCCEEDED **
```
xcresulttool: `"failedTests" : 0, "passedTests" : 2, "totalTestCount" : 2`. Confirmed: with the
OLD walker this same mutant passes — the `#elseif DEBUG` line set `sawElse = true` on the
`#elseif` line just as the review predicted, so the offending site was never flagged. This is
exactly the defeat named in Important 1. The fixed walker (restored immediately after this
comparison run) is the one that ships.

**Restore:**
```bash
git show HEAD:TitheTests/RedesignFlagPinTests.swift > TitheTests/RedesignFlagPinTests.swift   # temp swap for the comparison run above
cp /tmp/RedesignFlagPinTests.fixed.swift TitheTests/RedesignFlagPinTests.swift                 # restored fixed walker
# removed the appended mutant block from TermsCell.swift (exact 6-line suffix, byte-for-byte)
```

**Post-restore hash:**
```
848c1d7cc935662c2e7ad7d26cbcf4f112187e2057ddfc163b1917a53cd31270  Tithe/Components/Redesign/TermsCell.swift
```
Matches the pre-mutant hash exactly — byte-identical restore.

**`git status --short` after restore:**
```
 M TitheTests/RedesignFlagPinTests.swift
```
Only the intended, committed pin fix remains; `TermsCell.swift` shows no diff (clean). Confirmed
`grep -rl "#if REDESIGN_ENABLED" Tithe/` returns zero matches — the committed tree contains zero
`#if REDESIGN_ENABLED` sites, as required.

Final GREEN re-run on the clean tree (recorded under "Covering test run" above) confirmed before
committing.

### Commit

```
5f4c0d8 fix(redesign): flag pin accepts only a bare #else, not #elseif (Task 1 review)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>
```
On top of `977f2e0` (new commit, not amended). `git diff --stat` for this commit: 1 file changed,
5 insertions(+), 1 deletion(-) — `TitheTests/RedesignFlagPinTests.swift` only.

### Fix-round-1 concerns

None. Both open findings resolved per the controller's rulings: Important 1 fixed with the exact
condition R6 specifies; Important 2 closed with a named, run, failing-then-restored mutant per
R7, plus the empirical old-walker comparison proving the mutant would have slipped through the
pre-fix pin. `git status` is clean; only `TitheTests/RedesignFlagPinTests.swift` differs from
`977f2e0`.
