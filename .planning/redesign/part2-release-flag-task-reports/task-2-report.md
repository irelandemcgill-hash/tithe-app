# Task 2 report — the flip

Founder grant, quoted verbatim per the controller's instruction: "P-48 yes, run Task 2 when the
gates pass" (gates: suite 2548/0, ship check PASS at `d4ed3f8`). D-R1 is ruled — §T addendum 2,
2026-09-19, verbatim: "D-R1 a, convert link v3, paywall v2, settings re-link" — and the three
conversions this depends on already landed (`8957178`, `63e8232`, `dd37e17`).

## Flag-site count check

`grep -cE '^\s*#if REDESIGN_ENABLED'`: `Tithe/TitheApp.swift` 8, `Tithe/Screens/Home/HomeView.swift`
21, `Tithe/Screens/SessionSetupView.swift` 3 — matches the brief's 8/21/3 = 32 exactly. Proceeded.

## Step 1–2: the pin, red first

Replaced `test_flagIsSetInDebugConfigurationsOnly` with
`test_theFlagIsDefinedInBothProjectConfigurations` and added
`test_theReleaseConfigurationNeverDefinesDEBUG`, verbatim from the brief.

Red, on the pre-flip tree:

```
/Users/irelandmcgill/Tithe/TitheTests/RedesignFlagPinTests.swift:44: error:
-[TitheTests.RedesignFlagPinTests test_theFlagIsDefinedInBothProjectConfigurations] :
XCTAssertGreaterThan failed: ("0") is not greater than ("0") - sweep guard: at least one
Release block sets compilation conditions
```
Executed 3 tests, with 1 failure (0 unexpected). Exactly the expected red (`releaseWithConditions
== 0`, the sweep guard tripping).

## Step 3: the flip — exact pbxproj diff

```diff
diff --git a/Tithe.xcodeproj/project.pbxproj b/Tithe.xcodeproj/project.pbxproj
index 44d0457..45ed634 100644
--- a/Tithe.xcodeproj/project.pbxproj
+++ b/Tithe.xcodeproj/project.pbxproj
@@ -3291,6 +3291,7 @@
 				MTL_FAST_MATH = YES;
 				SDKROOT = iphoneos;
 				STRING_CATALOG_GENERATE_SYMBOLS = YES;
+				SWIFT_ACTIVE_COMPILATION_CONDITIONS = "REDESIGN_ENABLED $(inherited)";
 				SWIFT_COMPILATION_MODE = wholemodule;
 				VALIDATE_PRODUCT = YES;
 			};
```

One line, tabs matching the file, `DEBUG` not present, same alphabetical slot the Debug block
(`GGG00004`) uses, inside `GGG00005 /* Release */`. No other block changed, no target-level
override, no xcconfig.

## Step 4: green, and the compile that has never happened

Focused classes green: `RedesignFlagPinTests` (3/0), `ReleaseFixtureBoundaryPinTests` (11/0).

**Release build, first attempt:**
```
xcodebuild build -scheme Tithe -configuration Release -destination 'id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3 COMPILATION_CACHE_ENABLE_CACHING=NO
```
**BUILD SUCCEEDED.** Zero `error:` lines. This is the first-ever compilation of
`REDESIGN_ENABLED && !DEBUG`. Log:
`.superpowers/sdd/2026-09-19-redesign-flag-release/task-2-logs/step4-release-build.log`.

### Per-target build settings (Release, `xcodebuild -showBuildSettings`)

All seven targets, exactly as the plan predicted (project-level setting, `$(inherited)`):

| Target | `SWIFT_ACTIVE_COMPILATION_CONDITIONS` (Release) |
|---|---|
| Tithe | `REDESIGN_ENABLED` |
| ShieldConfigExtension | `REDESIGN_ENABLED` |
| DeviceActivityMonitorExtension | `REDESIGN_ENABLED` |
| TitheTests | `REDESIGN_ENABLED` |
| ShieldActionExtension | `REDESIGN_ENABLED` |
| TitheWidgets | `REDESIGN_ENABLED` |
| TitheWatch | `REDESIGN_ENABLED` |

`grep -rn "REDESIGN_ENABLED" --include="*.swift" . | grep -v Tithe/ | grep -v TitheTests/` is
**empty** — no extension/widget/watch source references the token at all, so no extension now
compiles redesign code it did not before. The reach is inert for the five non-app targets, as
predicted.

### Warnings delta

43 `warning:` lines in the Release build (deduplicated). The baseline
(`conversion-logs/ship-check.log`) does not carry warning text (`ship-check.sh`'s Release stage
only greps for `error: `), so per the brief's fallback: filtering the 43 for `Redesign` or the
three flag-site files (`TitheApp.swift`, `HomeView.swift`, `SessionSetupView.swift`) by path —
**zero matches**. `TitheApp.swift:174`'s one warning (`no 'async' operations occur within 'await'
expression`) is pre-existing Swift-6-migration noise unrelated to the flag (verified: not inside
any `#if REDESIGN_ENABLED` arm). No new warning attributable to the flip.

## Step 5: mutants

Both dry-run in memory first (forward + reverse anchor uniqueness), then applied for real,
tested, reverted, and verified byte-identical against a pre-mutation copy. Tree clean between
(only the flip's own two files ever showed in `git status --porcelain`).

- **M2** (delete the Release line): `xcodebuild test -only-testing:TitheTests/RedesignFlagPinTests`
  → 1 failure. Killed by `test_theFlagIsDefinedInBothProjectConfigurations`
  (`XCTAssertGreaterThan failed: ("0") is not greater than ("0")`). Reverted; `cmp` byte-identical.
- **M3** (change the line to `"DEBUG REDESIGN_ENABLED $(inherited)"`): 1 failure. Killed by
  `test_theReleaseConfigurationNeverDefinesDEBUG` (`XCTAssertFalse failed - a Release
  configuration must never define DEBUG`). Reverted; `git diff` against the pre-mutation state
  empty.

Both named mutants, both killed by their own assertion, zero build failures, tree clean between.

## Old-invariant tests found, and what became of them

`grep -rn "REDESIGN_ENABLED\|Release.*identical\|Debug-only\|DebugOnly" TitheTests scripts | grep -v "^TitheTests/ReleaseFixtureBoundaryPinTests"`
found, beyond `RedesignFlagPinTests.swift` itself:

- `RedesignStartingScheduleFlowModelTests.swift:81` (`test_shippedContainerNeverSetsOnDraft`) and
  `RedesignHomeFlowPinTests.swift:85-104` (`test_homeViewFlagSitesEachCarryAReleaseBranch`) —
  these assert **source-structure** invariants (the shipped `#else` call site is untouched; the
  flag-site count in `HomeView.swift` is unchanged and each site still carries a Release/`#else`
  branch), not the build-configuration invariant this task inverts. They stay true regardless of
  which build configuration compiles the `#if` arm, and both passed in the full suite (2549/0).
  No replacement needed — different invariant, still correct.
- `RedesignHabitsFlowPinTests.swift:484-507` (`test_theSeedArmsAreDebugOnlyAndForceThe...`) —
  asserts specific files carry **no** flag site at all (habits flow/tab). Unaffected by the flip
  (still 3 files carry all 32 sites). Passed.
- `scripts/ship-check-history.md:1621` — a historical log entry, not a live check.

No tripwire was deleted without a replacement. The only method that asserted the retired
invariant (`releaseWithFlag == 0`) was `test_flagIsSetInDebugConfigurationsOnly`, replaced per
Step 1.

## Rollback proof

On a throwaway worktree (`git worktree add --detach <scratch> e5e2b66`), never touching the lane
checkout:
```
git revert --no-edit e5e2b66   # → fa2c908
git diff d4ed3f8 -- Tithe.xcodeproj/project.pbxproj TitheTests/RedesignFlagPinTests.swift
# empty — exact restoration
```
Worktree removed (`git worktree remove --force`). The lane checkout (`/Users/irelandmcgill/Tithe`,
branch `redesign-2026-09`) was never reset, checked out, or stashed.

## Suite total, arithmetic

`RedesignFlagPinTests.swift` went from 2 test methods to 3 (one replaced by two): **net +1 test**.
No other test file changed. Full suite on the erased lane simulator (`21BBED78`, after
`simctl shutdown all` + `simctl erase`):

```
Test Suite 'All tests' passed at 2026-09-19 10:34:49.137.
	 Executed 2549 tests, with 4 tests skipped and 0 failures (0 unexpected) in 45.769 (47.347) seconds
```
2548 (floor at `d4ed3f8`) + 1 = **2549**. Matches. Floor is **not** moved here — Task 4 does that.

## Commit

`e5e2b66` — `feat(release): REDESIGN_ENABLED is defined in the Release configuration — the App
Store build is the redesign (register §T)`. Two files: `Tithe.xcodeproj/project.pbxproj`,
`TitheTests/RedesignFlagPinTests.swift`. Revertible in one `git revert e5e2b66`.

**Note for the controller:** three unrelated commits (`732f916`, `74fd478`, `fcba0c2` — docs/plan
commits for D-B2 and the Plaid-Identity proposal) landed on `redesign-2026-09` from outside this
session while Task 2 was running (timestamps 10:24–10:34, inside this session's working window).
This session made no attempt to touch, rebase past, or account for them beyond noting my own
commit sits cleanly on top and the rollback proof (which diffs only the flip's two files against
`d4ed3f8`) is unaffected. Worth a look under the one-writer-per-branch rule.

## Ship-check.sh, on the erased iPhone 17 lane simulator (`EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`)

```
=== iOS tests (iPhone 17) ===
	 Executed 2549 tests, with 4 tests skipped and 0 failures (0 unexpected) in 41.455 (42.365) seconds
=== Backend tests ===
Tests:       104 passed, 104 total
=== Release build ===
(no error: lines)
=== Amount clamp literals ===
(none found)
=== VERDICT ===
PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
```

This Release build stage (in `ship-check.sh`'s own dedicated DerivedData, `tithe-shipcheck`,
`COMPILATION_CACHE_ENABLE_CACHING=NO`) is the gate that matters — it is the redesign compiling
under the exact settings a shipping build would use, and it PASSed.

## Money-path

Not touched: no edit to any of the ten `MoneyPathDigestPinTests` files, `SessionService.swift`,
`SessionPhase.swift`, `ShieldEnforcementService.swift`, `LaunchConfigService.swift`, `Schema*.swift`,
`TitheMigrationPlan.swift`. No Plaid call, no StoreKit purchase, no transfer. `git status
--porcelain` throughout this task showed only `Tithe.xcodeproj/project.pbxproj` and
`TitheTests/RedesignFlagPinTests.swift` (plus, transiently, the untracked/unrelated
`.planning/plans/2026-09-19-schedule-terms-d-b2.md` from the concurrent session, never staged or
touched by this one).

## Status

**DONE.** Commit `e5e2b66`. Release build: SUCCEEDED (zero errors, first attempt). Suite: 2549/0
(2548 + 1, arithmetic above). Ship-check verdict: **PASS**. One concern for the controller: three
unrelated commits landed on the shared branch mid-task from outside this session (see above) —
not a defect in this task's work, but worth surfacing under the one-writer-per-branch rule.

## Fix round 1

Review: "Flip: SOUND", Approved; two Minor findings, `TitheTests/RedesignFlagPinTests.swift` only.
Lane had moved: `48d2a89` + `3543e1b` (P-48 shield copy) landed on top of `e5e2b66` from outside
this session; `git status --short` was confirmed empty before starting.

1. **Header rewrite** (`:3-8` → `:3-17`). Stated the invariant `e5e2b66` retired ("exists ONLY in
   the project's Debug configuration ... in NO Release block"). Rewritten, dated 2026-09-19, one
   sentence of history kept: Release now carries the flag (register §T, landed `e5e2b66`), the 32
   `#else` arms remain as the rollback surface, one-commit revert.
2. **Test tightened, test-first.** `test_theFlagIsDefinedInBothProjectConfigurations` matched ANY
   `name = Debug;`/`name = Release;` `XCBuildConfiguration` block by name alone — it would have
   stayed green if the flag moved from the project's Release block into the `Tithe` TARGET's
   Release block instead (every other target silently kept the pre-redesign path). Added
   `parseXCBuildConfigurationBlocks(_:)` (brace-depth tracked, so a block's own close is never
   confused with `buildSettings`'s) and `projectLevelConfigurationIDs(in:)`, which parses the
   project's own `XCConfigurationList` (`GGG00001`, "Build configuration list for PBXProject
   \"Tithe\"") — six lines, parsed rather than hard-coded. The test now asserts both project-level
   blocks carry the flag AND that no target-level block sets
   `SWIFT_ACTIVE_COMPILATION_CONDITIONS` at all.

   **Mutant proof:** moved the Release line from the project block (`GGG00005`) into the `Tithe`
   target's Release block (`GGG00007`) via a block-scoped substitution (dry-run round-tripped in
   memory first). Died on all three assertions:
   ```
   XCTAssertTrue failed - the project-level name = Release; block (GGG00005) should set compilation conditions
   XCTAssertTrue failed - B-reduced (register §T): the project-level name = Release; block (GGG00005) must carry REDESIGN_ENABLED — the App Store build IS the redesign
   XCTAssertEqual failed: ("1") is not equal to ("0") - a target-level XCBuildConfiguration must not set SWIFT_ACTIVE_COMPILATION_CONDITIONS at all — it would silently shadow the project-level value: ["GGG00007 name = Release;"]
   ```
   Reverted by editor (inverse block-scoped substitution); `git diff -- Tithe.xcodeproj/project.pbxproj`
   empty afterward, `git status --short` showed only the test file.

**Gates:** `RedesignFlagPinTests` (3/0), `RedesignTabsFlowPinTests` (15/0),
`RedesignHomeFlowPinTests` (4/0), `ReleaseFixtureBoundaryPinTests` (11/0), `ShieldCopyTests`
(19/0) — 52/0 combined. Full suite on an erased lane simulator:

```
Test Suite 'All tests' passed at 2026-09-19 10:55:14.918.
	 Executed 2550 tests, with 4 tests skipped and 0 failures (0 unexpected) in 46.243 (47.237) seconds
```
**2550/0** — matches the expected arithmetic exactly (2549 from `e5e2b66` + 1 from P-48's
`ShieldCopyTests` work, `48d2a89`/`3543e1b`). Floor not moved.

One runner hang (bootstrapping never completed, 0% CPU on the launched test host for the whole
wait) hit during this round too — same class the brief names; recovered with
`xcrun simctl shutdown all` + reboot, retried clean.

**Commit:** `c781e39` — `test(release): the flag pin names the project-level configurations and
refuses a target-level override; header states the new invariant`. One file,
`TitheTests/RedesignFlagPinTests.swift`.

**Fix round 1 status: DONE.** Commit `c781e39`. Measured total: **2550/0**.
