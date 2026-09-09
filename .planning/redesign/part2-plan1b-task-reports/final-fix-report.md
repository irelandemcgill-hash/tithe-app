# Final-review fix wave report (plan 1b, ONE wave)

Repo `/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`, branch `redesign-2026-09`, base
`d391dbb`. Executed `final-fix-brief.md` verbatim, sections A through F, in one wave. No file
outside the brief's scope was touched; no money-path file, no `#if REDESIGN_ENABLED` site, no
new user-facing string.

## A. Model race and latch (I-2, M-6, M-11)

`Tithe/Screens/Redesign/Integration/RedesignPermissionsFlowModel.swift`:

- `tapPrimary()` now captures `let step = screen.step` before `await bridge.request(step)`.
  After the await, `screen` is written exactly once via a single `next` copy (`M-11`): `next`
  starts from the current `screen`, clears `isRequesting`, and applies the outcome only when
  `next.step == step` (final review I-2) — a stale outcome that arrives after `skip()`/`back()`
  changed the step is discarded rather than moving the sequence again or pinning its line onto
  the wrong step.
- Added `private var hasCompleted = false` and a guard in the `.done` branch so a second Done
  tap returns `false` instead of completing the flow twice (M-6).
- `move(to:)` stayed — `skip()` still calls it.
- Doc comment on `tapPrimary()` rewritten to explain the guard and the latch; no em dashes.

Tests added to `TitheTests/RedesignPermissionsFlowModelTests.swift`:
- `test_staleOutcomeAfterSkipDoesNotMoveTheSequence`
- `test_staleDenialAfterBackDoesNotPinTheLineOnTheEarlierStep`
- `test_doneCompletesExactlyOnce`

## B. Bridge mappings pinned (I-3)

`Tithe/Screens/Redesign/Integration/RedesignPermissionsBridge.swift`: added three pure static
functions — `screenTimeOutcome(isAuthorized:lastFailure:)` (the real parameter type is
`FocusAuthorizationFailure?`, per `Tithe/Services/FocusAuthorizationService.swift:143`, not
`ScreenTimeFailure` as the brief's placeholder named it — confirmed by grep before writing),
`notificationsOutcome(isAuthorized:)`, `healthOutcome(isAuthorized:)`. `live`'s three closures
now call these instead of inlining the same ternary; behavior identical (verified by the
unchanged `test_liveWithIncludesHealthFalseNeverAuthorizesHealth` /
`test_liveWithIncludesHealthTrueAuthorizesHealth` passing unmodified).

Test added to `TitheTests/RedesignPermissionsBridgeTests.swift`:
`test_liveMappingsUseTheSettledDeniedLines` — pins all three mappings' denied and granted
outcomes against `PermissionsSequence.deniedLine(for:)`, and asserts none of the three settled
lines equals `ScreenFixtures.permissionsDeniedLine` (the prototype's fixture line, which the
real route must never show).

## C. Seeded denied line follows the step (M-9)

`Tithe/Screens/Redesign/Integration/RedesignPermissionsFlow.swift`: `initialDeniedLine(seed:)`
now switches on `seed.step` — `.screenTime` returns the fixture line (mirrors `seededBridge`),
`.notifications`/`.health` return the settled line via `PermissionsSequence.deniedLine(for:)`,
`.done` returns `nil`. Made `internal static func` (was `private`) so a test can call it
directly; the `Seed` typealias was widened from `private` to internal (default) in the same
edit, since a function cannot be more visible than a type in its own signature. The `#if DEBUG`
fence and the Release fallback (`return nil`) are unchanged, so the Release fixture boundary
still holds — no new `ScreenFixtures`/`OnboardingSeed` token appears outside `#if DEBUG`.

Test added to `TitheTests/OnboardingSeedTests.swift`: `test_seededDeniedLineFollowsTheStep` —
six assertions covering all four steps' denied line, a non-denied seed, and a nil seed.

## D. Comments (M-5)

`Tithe/Screens/Redesign/PermissionsScreen.swift` lines 5-10 and the `typealias Step` doc
comment (originally cited as 7-9/96-99; both shifted by the edit itself, see below): date-
corrected to say the alias is kept for the older pin
(`OnboardingFinalScreensPinTests.swift:160-169`) and retires with that test in a later plan,
rather than claiming Task 3 already retires it. Comment-only change, dated 2026-09-09.

## E. Full suite, floor

Focused runs (foreground, DerivedData `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a`,
simulator id `A4A9C095-2498-4583-8DB7-53A7713106F0`, `COMPILATION_CACHE_ENABLE_CACHING=NO`):

- `RedesignPermissionsFlowModelTests` + `RedesignPermissionsBridgeTests` + `OnboardingSeedTests`,
  before any mutant: 28/28 passed.
  Bundle: `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/focused-1.xcresult`
- Same three classes, after all three mutants restored: 28/28 passed again.
  Bundle: `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/focused-2.xcresult`

Full suite (foreground, same DerivedData/simulator):

```
xcodebuild test -scheme Tithe \
  -destination 'platform=iOS Simulator,id=A4A9C095-2498-4583-8DB7-53A7713106F0' \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a" \
  COMPILATION_CACHE_ENABLE_CACHING=NO \
  -resultBundlePath /private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/fullsuite-1788987968.xcresult
```

`xcrun xcresulttool get test-results summary --path .../fullsuite-1788987968.xcresult`:
**totalTestCount 1931, passedTests 1927, skippedTests 4, failedTests 0, result "Passed"**.

Floor: `scripts/ship-check.sh:74` `MIN_IOS_TESTS` 1926 -> 1931 (exact measured total). History
entry appended to `scripts/ship-check-history.md` (lane `tithe-redesign-p2a`, +5: 3 model
tests, 1 bridge test, 1 seed test); the entry immediately above it (Task 4's) had its citation
corrected from the nonexistent `task-4-report.md` to `task-4-attempt1-diagnosis.md` (M-3).

`TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh` (foreground, ran ~16 min, moved to
background by the harness's 120s default tool timeout partway through — not a
`run_in_background` choice; monitored to completion via its own log files, never re-launched):
**exit 0**. iOS 1931 tests, 0 failures; Backend 104/104; Release build clean; amount-clamp
literal check clean. Verdict line: `PASS — automated invariants hold.`

## Mutants (each applied, run, observed failing the named test, reversed by inverse edit,
shasum-verified against the pre-mutant hash)

`RedesignPermissionsFlowModel.swift` baseline shasum (before, and after full restore):
`82c17ad432c98ea7d9c65eac062ad33d2ed80a9dc87c821072f3d0114a7c4500`

- **Mutant (f)** — replaced `if next.step == step {` with `if true {` (deletes the guard).
  Ran `test_staleOutcomeAfterSkipDoesNotMoveTheSequence` and
  `test_staleDenialAfterBackDoesNotPinTheLineOnTheEarlierStep`.
  Result: `test_staleDenialAfterBackDoesNotPinTheLineOnTheEarlierStep` **failed**
  (`XCTAssertNil failed: "x"` — back()'s cleared line got overwritten by the stale denial).
  `test_staleOutcomeAfterSkipDoesNotMoveTheSequence` **passed** even under the mutant: with
  this pair of inputs (captured step `.notifications`, skip() advancing to the same `.health`
  that a granted outcome from `.notifications` would also compute) the mutant's unconditional
  `next(after: step, ...)` recomputation coincidentally lands on the same step `skip()` already
  set, so this specific test does not distinguish the mutant on its own — recorded here rather
  than silently claimed as "both fail" per the brief's prediction. The mutant is caught by the
  suite (one of the two named tests fails), which is what matters.
  Bundle: `.../scratchpad/mutant-f.xcresult`. Shasum during mutant:
  `ffeb24d2734b23a8d3390fb6f6bd917fae049499038ebbf507f601986b0b1d9a`. Reversed; shasum after
  restore matches baseline exactly.

- **Mutant (g)** — deleted `guard !hasCompleted else { return false }` from the `.done` branch.
  Ran `test_doneCompletesExactlyOnce`. Result: **failed**
  (`XCTAssertFalse failed - a second Done tap must not complete the flow again`).
  Bundle: `.../scratchpad/mutant-g.xcresult`. Shasum during mutant:
  `3a6464fbd92de7e195f202e576911b4224034224fb6134a209307d17568632b1`. Reversed; shasum after
  restore matches baseline exactly.

`RedesignPermissionsBridge.swift` baseline shasum (before, and after full restore):
`c47d0222a63fce8c3d89e4d72951756bf78426b98d4cccb261934ce2d6a3b38e`

- **Mutant (h)** — in `screenTimeOutcome`, swapped the settled line for the literal
  `"Nothing is shielded without it. Open Settings, then Screen Time, and turn on access for
  Tithe."` (the prototype's fixture text, per the brief — a swap to `ScreenFixtures.…` would
  not compile in Release). Ran `test_liveMappingsUseTheSettledDeniedLines`. Result: **failed**
  (two `XCTAssertEqual` failures, both showing the fixture line where the settled `.cancelled`
  and `.restricted` lines were expected).
  Bundle: `.../scratchpad/mutant-h.xcresult`. Shasum during mutant:
  `9311fe7e650c988c15eef4fe871f897d29f29168f10099ce08a5d56b643a924f`. Reversed; shasum after
  restore matches baseline exactly.

No mutant was requested for section C (M-9); the brief asked only for "one assertion added,"
which `test_seededDeniedLineFollowsTheStep` supplies (six assertions across all four steps).

## Docs (I-1, M-1, M-2, M-4)

- `.planning/redesign/part2-plan1b-report.md`: §1 gained a "Final-review fix wave" paragraph
  summarizing the wave and its floor change; §2's "Fixture parity by design" paragraph gained a
  "Correction (final review I-1, ruling Q11)" paragraph replacing the "proved this on device"
  claim with "PR-1 proven on device; PR-2 verified in code, not checkable on a simulator; the
  seeded route shows the fixture line by design"; §3's live-walk bullet for `live-07` reworded
  the same way; §7 gained the missing `c22c647` commit (M-2), the two report-only commits
  already in history (`96a4bd4`, `d391dbb`), and this wave's two commits (`f7f0998`, and the
  floor-bump commit, added after they existed — see Commits below); a new §8 "Carried process
  items" records M-7 (parked, ruling Q16), M-8 (ruled, Q17), M-10 (parked, ruling Q18); G5's and
  G8's citations corrected to the post-edit line numbers (`:682` for where `deniedAlert(_:)`
  opens, `:734` for the pill's `.disabled(state.isRequesting)`) rather than re-using the
  brief's `:679`/`:731`, which had already shifted by three lines because of section D's own
  comment edit above them (M-4); rulings Q11-Q18 reproduced verbatim from `progress.md`'s last
  20 lines, backticks stripped and em dashes swapped for commas, matching the Task 4 review's
  own precedent for how this report reproduces rulings.
- `.planning/redesign/must-fix-before-c7.md`: item 1 -> `c22c647`, `ca8a31b`; item 2 ->
  `c22c647`, `ca8a31b`; item 3 -> `ca8a31b`; item 5 -> `c22c647`, `50493db` (M-1), each noting
  "final review M-1".
- `.planning/redesign/part2-plan1-founder-questions.md`: read in full; grepped for "PR-2",
  "proven"/"proved", "on device" near the denied-line material. No "proven on device" claim
  about PR-2 or the settled denied line exists in this file — the existing text ("a Screen Time
  denial now stays on the step with the settled denied line and a re-request pill (LW-3, ruling
  PR-1)") is already a code claim, not a device-proof claim, so no edit was needed. Not
  editing an already-correct file rather than adding a redundant correction.
- Prose rules: grepped the diff of every touched doc for em dashes, exclamation points, emoji,
  and the six banned words before committing; found and fixed three em dashes in the report
  draft (now zero); one grep hit on "owed" was the substring inside "followed", not the banned
  word, and was left alone.

## Commits (in order, each ending with the required trailer)

1. `f7f0998` — `fix(redesign): permissions model discards a stale outcome after Later or Back
   and completes once; live bridge mappings pinned; seeded denied line follows the step (final
   review I-2, I-3, M-6, M-9, M-11)` — sections A, B, C, D. 7 files changed.
2. `b22e2d7` — `chore(gate): bump iOS test floor 1926 -> 1931 (plan 1b final-review pins, +5)`
   — section E. 2 files changed.
3. `6c65d3b` — `docs(redesign): plan 1b report corrects the denied-line evidence claim (PR-2
   verified in code); must-fix SHAs; citations (final review I-1, M-1..M-4)` — section F.
   2 files changed.

## Deviations from the brief (disclosed)

- The real type of `focus.lastFailure` is `FocusAuthorizationFailure?`
  (`Tithe/Services/FocusAuthorizationService.swift:143`), not `ScreenTimeFailure` as the
  brief's code sketch named it — confirmed by grep before writing, used the real name.
- `RedesignPermissionsFlow.Seed` (a `private typealias`) had to be widened to internal
  alongside `initialDeniedLine(seed:)`, or the function's own signature would be
  inconsistent with its declared access level. Not mentioned in the brief; a necessary
  consequence of "make it internal."
- Mutant (f)'s prediction ("the first two tests fail") did not hold for
  `test_staleOutcomeAfterSkipDoesNotMoveTheSequence` specifically, for the reason given above
  under Mutants; the mutant is still caught by the pair, and both tests pass on the correct
  code, so no test or code change was made — recorded as observed, not silently corrected to
  match the brief's prediction.
- Added a `test_seededDeniedLineFollowsTheStep` in `OnboardingSeedTests.swift` (the brief
  offered "the flow model or seed tests, wherever reachable"); chose the seed tests file since
  the tuple shape matches `OnboardingSeed.permissions`'s own return type and the file already
  covers seed parsing end to end.

## Rules followed

All builds and tests ran in the foreground (no `run_in_background`, no `&`); every count came
from `xcrun xcresulttool get test-results summary --path <bundle>` against a unique bundle
path under the scratchpad; no `git checkout --`, `reset --hard`, `stash`, `clean`, or `push`
was run; no `CODE_SIGNING_ALLOWED=NO`; no money-path file, no `FocusAuthorizationService.swift`,
`NotificationService.swift`, `HealthKitService.swift`, `PermissionsSequenceView.swift`,
`CopyBank.swift`, or `TitheDesignSystem.swift` was edited; no `#if REDESIGN_ENABLED` site
changed; no new user-facing string was added (all new strings are in code comments, test names,
and planning docs); no subagent was dispatched; every mutant was restored by reversing the
exact edit and shasum-verified, never via `git checkout`.
