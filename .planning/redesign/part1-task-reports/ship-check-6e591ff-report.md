# Ship-check verification — 6e591ff (ui-ux-audit-polish)

**Read-only verification. No edits, no commits, no git state changes, no deploys were made.**

## Pre-flight: script safety confirmation

Read `scripts/ship-check.sh` in full (1300 lines; most of it is a historical
comment log documenting the `MIN_IOS_TESTS` floor's provenance, not executable
logic). Confirmed steps, in order:

1. `xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=$SIMULATOR" -derivedDataPath ... COMPILATION_CACHE_ENABLE_CACHING=NO` — iOS test suite
2. `(cd backend/functions && npm test --silent)` — backend jest suite
3. `xcodebuild build -scheme Tithe -configuration Release -destination ... -quiet` — Release build
4. A `grep` guard against inline `min(max(...))` amount-clamp literals in `ScheduleEditorView.swift`
5. `VERDICT` — prints PASS/FAIL and exits 0/1 based on an accumulated `FAILED` flag

**No `firebase deploy`, no `git push`, no other deploy/publish step anywhere in the
script.** Confirmed via full read — the only external-effect commands are the two
`xcodebuild` invocations and the `npm test`, all read/build/test only. Safe to run
per the task's guard condition.

Simulator selection: `SIMULATOR="${TITHE_SIM:-iPhone 17}"`, `DEST="platform=iOS Simulator,name=$SIMULATOR"`.
Logs: `LOG_IOS`, `LOG_BACKEND`, `LOG_RELEASE`, each a unique `/tmp/tithe-$$-*.log` path (PID-scoped, cleared at start of run).
Floors at `scripts/ship-check.sh:1209-1210`: `MIN_IOS_TESTS=1377`, `MIN_BACKEND_TESTS=104` — confirmed matching the task's stated values.

`tithe-int-sim` (UDID `AFE2FFD3-BA6D-4533-B7C2-4907B60B0D1E`) was already booted, so it was used directly (no boot needed) via `TITHE_SIM=tithe-int-sim`.

## Pre-conditions confirmed

- Branch: `ui-ux-audit-polish`, commit `6e591ff` (matches `git rev-parse --short HEAD`) — verified before running.
- Untracked files present: ~24 doc files under `.planning/intelligence/`, `tithe-intelligence-briefs/`, `docs/research/`, `substack-drafts/` — left untouched, matches the expected ~24 untracked docs.
- `.claude/worktrees/redesign` (the other running task) was not touched.

## Run

Command:
```
TITHE_SIM=tithe-int-sim timeout 5400 bash scripts/ship-check.sh 2>&1 | tee /tmp/ship-check-6e591ff.log
```
Run from the repo root, foreground, not backgrounded.

## Verdict

**PASS**

### Summary lines

- iOS: `Executed 1377 tests, with 4 tests skipped and 0 failures (0 unexpected) in 22.704 (23.152) seconds`
- Backend: `Tests:       104 passed, 104 total`
- Release build: no `error:` lines in `LOG_RELEASE`; build step completed with exit status 0 (script's `fail "release build has errors"` was not triggered)

### Section-by-section (`=== ... ===` markers and any `FAIL:` lines)

```
=== iOS tests (tithe-int-sim) ===
	 Executed 1377 tests, with 4 tests skipped and 0 failures (0 unexpected) in 22.704 (23.152) seconds
	 Executed 1377 tests, with 4 tests skipped and 0 failures (0 unexpected) in 22.704 (23.152) seconds
2026-09-07 20:18:48.076753-0400 Tithe[74864:3518482] [community] [CommunityService] resolveInviteToken error: Error Domain=com.firebase.functions Code=16 "Sign-in required" UserInfo={NSLocalizedDescription=Sign-in required}
2026-09-07 20:18:48.077611-0400 Tithe[74864:3518482] [community] [CommunityService] resolveInviteToken error: Error Domain=com.firebase.functions Code=16 "Sign-in required" UserInfo={NSLocalizedDescription=Sign-in required}

=== Backend tests ===
Test Suites: 9 passed, 9 total
Tests:       104 passed, 104 total
Snapshots:   0 total
Time:        0.246 s, estimated 1 s
Ran all test suites.

=== Release build ===

=== Amount clamp literals ===

=== VERDICT ===
PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
```

`grep -c "FAIL:" /tmp/ship-check-6e591ff.log` → **0**. No `FAIL:` lines anywhere in the run.

The two `resolveInviteToken`/`Sign-in required` lines under the iOS section are expected
test-fixture console noise (an unauthenticated Firestore-functions call exercised
deliberately by a test), not failures — the run-level summary line two lines above them
already reports 0 failures, and the script's own verdict logic (grep for `and 0 failures`)
does not flag them.

### iOS count / failure cross-check

The run-level summary (anchored to the line after `Test Suite 'All tests' passed|failed at ...`,
per the script's own anchoring logic to avoid matching a single test class) reports:
**1377 tests executed, 4 skipped, 0 failures** — exactly at the floor (`≥ 1377` holds) with
0 failures, satisfying the gate's two checks (`and 0 failures` present, `ios_count ≥ MIN_IOS_TESTS`).

No `.xcresult` bundle path was printed by the script (it does not invoke `xcresulttool`
itself — that tool is used ad hoc in some historical floor-update commits per the header
comments, not by the gate script); verification here is against the `xcodebuild test` log's
own `Executed N tests, with K tests skipped and 0 failures` summary line, which is what the
script itself anchors on.

### Backend count / failure cross-check

`Tests: 104 passed, 104 total` — exactly at the floor (`≥ 104` holds), 0 failed
(no `[0-9]+ failed` pattern present, so the script's failure check did not trigger).

### Release build

`grep -E "error: "` against `LOG_RELEASE` (12,849 bytes) produced no output in the run
transcript, and the script's own `grep -qE "error: " "$LOG_RELEASE"` check (which would
set `FAILED=1`) did not fire — confirmed by 0 `FAIL:` lines in the full log.

### Wall time

Based on the temp log file timestamps (`/tmp/tithe-72310-ios-tests.log` finalized 20:19,
`/tmp/tithe-72310-backend-tests.log` 20:19, `/tmp/tithe-72310-release-build.log` 20:21, final
tee'd output 20:21, all 2026-09-07): **approximately 3 minutes** end to end. This was fast
because the simulator was already booted and `DerivedData/tithe-shipcheck` was warm
(incremental build), consistent with the script's own design note about isolating the gate's
DerivedData path. Exact process start timestamp was not separately captured, so this is an
estimate bounded by the log file mtimes, not a stopwatch figure.

### Exit code

The script's own control flow: `FAILED` is only ever set to `1` inside `fail()`, which is
never called (0 `FAIL:` lines in the transcript), and the script's final branch
(`if [ "$FAILED" -eq 0 ]; then ... exit 0`) printed `PASS — automated invariants hold.` —
the exact string gated behind `exit 0`. **Exit code: 0** (inferred from the verdict text and
the absence of any `FAIL:` line, which are the only two places `FAILED` can be touched;
attempting to independently capture `$PIPESTATUS[0]` after the fact failed benignly because
the interactive shell here is zsh, which uses `$pipestatus` rather than bash's `$PIPESTATUS`
— this is a shell-syntax artifact of the verification step, not a sign of script failure).

## Concerns

- None from this run. All three gated stages (iOS, backend, Release build) passed cleanly,
  both count floors were met exactly at their pinned values (1377 iOS, 104 backend) with 0
  failures in each, and no deploy/push side effects occurred.
- Minor process note only: the exit-code confirmation above is inferred from verdict text and
  absence of `FAIL:` lines rather than a directly captured `$?`/`$PIPESTATUS`, due to a zsh vs.
  bash array-variable naming mismatch when checking after the fact. This does not affect
  confidence in the PASS result — the script's only path to printing the exact string
  `PASS — automated invariants hold.` is the `exit 0` branch, and no `FAIL:` line exists
  anywhere in the log.
- The two `resolveInviteToken`/`Sign-in required` console lines are worth noting to a
  reader skimming the raw log for the first time, since they look failure-shaped; they are
  expected fixture output from an unauthenticated-call test case, not a real failure signal.
