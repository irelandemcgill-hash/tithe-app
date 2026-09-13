# Task 3 report — Suite, floor, ship check, registers

Branch `redesign-2026-09`, commit `d4cf56f` (on top of `d6118cb`).

## Step 1 — Full suite

`xcrun simctl erase 21BBED78-8619-4DEC-863D-BC0822AC0764` (tithe-p3-sim) before the run.

```
xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination 'id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3" \
  COMPILATION_CACHE_ENABLE_CACHING=NO \
  -resultBundlePath /Users/irelandmcgill/Tithe/scratchpad/fix1719/fullsuite.xcresult
```

Log ends `** TEST SUCCEEDED **`. No hang — ran cleanly on the first attempt (single erase, no
retry needed).

`xcrun xcresulttool get test-results summary --path .../fullsuite.xcresult` (verbatim):

```json
{
  "expectedFailures" : 0,
  "failedTests" : 0,
  "passedTests" : 2181,
  "result" : "Passed",
  "skippedTests" : 4,
  "totalTestCount" : 2185
}
```

**Total 2185, passed 2181, skipped 4, failed 0.** Matches the brief's expected total (2181 + 4)
exactly.

## Step 2 — Floor

`scripts/ship-check.sh:74`: `MIN_IOS_TESTS=2181` → `MIN_IOS_TESTS=2185`. One line changed.

Arithmetic (matches the measured total exactly): net-new tests from Tasks 1 and 2 —
`RedesignSessionLoopFlowPinTests` +2 (must-fix 17, commit `3824374`), `RedesignHomeMappingTests`
+2 (must-fix 19, commit `d6118cb`). 2181 + 2 + 2 = 2185.

`scripts/ship-check-history.md` — appended entry "## 2026-09-13 — Fix plan 17/19 (must-fix 17 and
19), pins: 2181 -> 2185" with the same arithmetic, the plan name, the result bundle path
(`scratchpad/fix1719/fullsuite.xcresult`), and the summary counts (2185 total, 2181 passed, 4
skipped, 0 failed).

## Step 3 — Ship check

`xcrun simctl shutdown all; xcrun simctl erase EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC` (default
`iPhone 17`), then `bash scripts/ship-check.sh` with no environment overrides.

**Verdict: PASS** — "PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md."

- iOS: `Executed 2185 tests, with 4 tests skipped and 0 failures (0 unexpected)`
- Backend: `Tests: 104 passed, 104 total` (9 suites)
- Release build: clean (no `error:` lines)
- Amount clamp literals: clean

Log paths:
- Wrapper log: `/Users/irelandmcgill/Tithe/scratchpad/fix1719/shipcheck.log`
- iOS: `/tmp/tithe-3544-ios-tests.log`
- Backend: `/tmp/tithe-3544-backend-tests.log`
- Release: `/tmp/tithe-3544-release-build.log`

No hang — ran cleanly on the first attempt.

## Step 4 — Registers

- `.planning/redesign/must-fix-before-c7.md` items 17 and 19: prefixed `**DONE (commit
  <sha>).**` (17 → `3824374`, 19 → `d6118cb`) in the shape of items 1–3, with one appended line
  each naming the fix plan, the task, and the pin tests.
- `.planning/STATUS.md`: the Tests row's redesign-lane floor changed **2151 → 2185** (it had not
  been bumped to 2181 after plan 5 landed — a pre-existing staleness, corrected here to the
  current true value in the same edit; see Concerns). The "What changed since the 2026-09-13
  morning stamp" paragraph gets one appended sentence: "Fix plan 17/19 landed (`3824374`,
  `d6118cb`): Home now refreshes when the consequence is confirmed (must-fix 17) and the
  reclaimed record module disappears with no record (must-fix 19); suite 2185, floor 2185, ship
  check PASS."
- `.planning/.continue-here.md`: one sentence appended to the end of the first (2026-09-13
  midday) block: "**Update:** the two fixes landed (`3824374` must-fix 17, `d6118cb` must-fix
  19; suite 2185, floor 2185, ship check PASS); next eng step is plan 6 Task 0." No other line in
  that file touched.

## Step 5 — Commit

`d4cf56f` — `chore(gate): iOS floor 2181 -> 2185 (fix plan 17/19); registers`, ending with
`Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`. 5 files changed, 23 insertions(+), 5
deletions(-): `.planning/.continue-here.md`, `.planning/STATUS.md`,
`.planning/redesign/must-fix-before-c7.md`, `scripts/ship-check-history.md`,
`scripts/ship-check.sh`.

## Self-review

- `git diff -- scripts/ship-check.sh` shows exactly one changed line (`MIN_IOS_TESTS`). No other
  script line touched.
- All other changes are documentation/register edits (`.md` files) — no app code touched, no
  money-path file touched.
- Register edit shapes match the precedent (items 1–3, 10, 11) as instructed.
- Types named in the self-review section of the brief (`RedesignTerminalFlow.refreshesHome
  (consequencePhase:)`, `RedesignHomeContent.showsReclaimedBlock(value:)` /
  `hasReclaimedRecord`) were not touched by this task — Task 3 changes no app code, consistent
  with the brief's scope.
- Nothing pushed, reset, stashed, cleaned, or `checkout --`'d. No money-path or deploy commands
  run.

## Concerns

- **STATUS.md's Tests row was stale before this task**: it still read "iOS floor 2151" (the
  plan-4 value) even though the "what changed" narrative elsewhere in the same file already said
  suite/floor 2181 after plan 5. This task's edit brings the row to 2185 directly (skipping the
  never-written 2181 state in that one row); flagging it as a finding rather than silently
  passing over it, per the engineering method's doc-vs-doc correction rule. No other STATUS.md
  content was touched to fix this — only the floor number and the one sentence the brief asked
  for.
- Measured total (2185) equals the brief's predicted total exactly; no unexplained test count
  drift to report.
