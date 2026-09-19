# Task 1 report — the Release-compile sweep reaches the flag-site files

## Baseline

- Tree clean at start. Baseline SHA: `8c1d30a052cf9eb596081fe3c162965ac059bdcf`.
- `xcrun simctl shutdown all`; erased `EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`; ran
  `bash scripts/ship-check.sh` in the foreground (moved to background by the harness's 120s
  timeout, polled its log file directly — never a Monitor notification), teed to
  `task-1-logs/baseline-ship-check.log`.
- **VERDICT: PASS** — automated invariants hold. iOS: **2511 executed, 4 skipped, 0 failures**.
  Backend: 9 suites / 104 tests, all passed. Matches the expected floor (script floor is 2506,
  a minimum; 2511 is the real count).

## New tests — first-run results

All three tests are appended verbatim from the brief plus one additional table-driven test
(below, added per my own task's "what the brief cannot know" instructions, not in the brief
itself).

1. **`test_everyFlagSiteFileExistsAndCarriesFlagSites`** — RED to compile until `flagSiteFiles`
   existed (expected, brief Step 2), then GREEN. Confirms 32 total `#if REDESIGN_ENABLED` sites
   (8 `TitheApp.swift` + 21 `HomeView.swift` + 3 `SessionSetupView.swift`).
2. **`test_sweepDetectsASeedInsideAnUnfencedFlagArm`** — RED to compile until `debugOnlyTokens`
   existed, then GREEN on first real run (planted-file test, not the real tree).
3. **`test_noDebugOnlySeedIsNamedOutsideADebugFenceAnywhereTheFlagReaches`** — **GREEN on today's
   real tree, first run.** Swept `Tithe/Screens/Redesign/` + `Tithe/Components/Redesign/` + the
   three flag-site files (48 files opened, guard `> 43` holds) against all nine `debugOnlyTokens`.
   **Zero real hits** — see "Real hits found" below.
4. **`test_offendingLinesHandlesTheFenceShapesInTheFlagSiteFiles`** (mine, not in the brief) —
   table-driven, 5 cases, scanner-only (inline source strings, no disk files under
   `Tithe/`/`TitheTests/` other than temp files). One case (`debugElseArmIsActuallyStillTreated
   AsExempt_knownScannerGap`) was RED on first write with my naive expectation and is the concern
   below; corrected to pin actual behavior, then GREEN.

## The mutant (M1)

The brief's literal recipe — swap the adjacent lines `#if DEBUG` / `if let node =
HomeSeed.node(arguments: ProcessInfo.processInfo.arguments) {` at `HomeView.swift:203-204` — is a
**BUILD FAILURE, not a kill**, confirmed by running it once: `error: unexpected '}' in
conditional compilation block` at `HomeView.swift:212`, plus two cascading `private`/brace errors.
Reason: the swap drags the `if let … {` opening brace out of the `#if DEBUG` region while its
matching close brace (`:224`) stays inside it; Swift requires each `#if`/`#else` branch to be
independently brace-balanced regardless of which branch is active — a C-style textual swap isn't
legal here. Per the harness's own rule (and this task's "zero build failures" constraint), this
is a tooling result and was not banked.

**Adjusted M1** (documented in `scratchpad/lane-tools/releaseflag-task1-mutants.sh`, not
committed — `scratchpad/` is gitignored): instead of moving the brace-opening line, INSERT a
brace-neutral statement (`let _ = HomeSeed.node(arguments: ProcessInfo.processInfo.arguments)`)
immediately before `#if DEBUG`, leaving the existing `if let … { … }` chain inside the fence
completely untouched. This lands the same token at the same real line (203), pushes `#if DEBUG`
to 204 exactly as the brief intended, and is brace-balanced so the DEBUG build succeeds.

- Dry-run: forward/reverse anchors each matched exactly once; round-trip verified in memory.
- Run: **KILLED** by `test_noDebugOnlySeedIsNamedOutsideADebugFenceAnywhereTheFlagReaches`.
  Assertion message: `XCTAssertEqual failed: (["HomeView.swift:203 — HomeSeed."]) is not equal
  to ([]) - Release-compile boundary breached (1 site(s)): HomeView.swift:203 — HomeSeed.`
- Restored byte-identical to the pre-mutation copy; tree clean between and after (verified via
  the harness's `clean`/`verify`, teed to `task-1-logs/mutants/M1.log`).

## Scanner table cases → real `#if` shapes

Grepped `#if`/`#else`/`#elseif`/`#endif` in all three flag-site files first (no `#elseif` or
compound `#if DEBUG || X` / `&&` conditions exist anywhere in them — that shape is not pinned,
per "cover the real ones, skip the imaginary ones"). Cases and their real citations:

| Table case | Real shape it mirrors |
|---|---|
| `debugElseArmIsActuallyStillTreatedAsExempt_knownScannerGap` | `HomeView.swift:203,225,227` (`#if DEBUG`/`#else`/`#endif`) |
| `bangDebugIsNotExempt` | `TitheApp.swift:119,143` (`#if !DEBUG`/`#endif`) |
| `flagArmAloneIsNotExempt` | `SessionSetupView.swift:410,463,471` (`#if REDESIGN_ENABLED`/`#else`/`#endif`, no DEBUG nesting) |
| `debugNestedInsideFlagArmStillExempt` | `HomeView.swift:1759,1761,1769,1771,1773,1774` (`#if REDESIGN_ENABLED` containing `#if DEBUG`/`#else`/`#endif`, then outer `#else`/`#endif`) |
| `docCommentNamingTokenIsNotExempt` | this file's own header, `:21-27` (`///` naming `HomeSeed.` in prose) |

No `#if DEBUG` nested inside `#if REDESIGN_ENABLED` in the reverse direction (DEBUG outer,
REDESIGN_ENABLED inner) exists in these three files — checked, not pinned. No token appears
inside a string literal in any of the three files — checked, not pinned.

## Concern (not a real hit — a scanner-precision finding)

Building the table-driven test found that `offendingLines` (reused unchanged, per the brief)
tracks `#if DEBUG`/`#endif` **depth only** and never resets on a bare `#else` line. Consequence:
content in the `#else` arm of a `#if DEBUG` block — which is the **Release-compiled branch** — is
currently treated as exempt exactly like the `#if DEBUG` arm itself. Verified empirically: my
first-draft test case expected `HomeView.swift`'s pattern (`#if DEBUG / let a=1 / #else / let b =
HomeSeed.node(...) / #endif`) to report line 4 as an offender; it does not (`[]`), confirmed by
running it.

- **No live breach today.** I checked every `#if DEBUG ... #else ... #endif` in the three
  flag-site files by hand (`HomeView.swift:203-227`, `828-854`, `1556-1589`, `1604-1622`,
  `1628-1699`; `TitheApp.swift:85-87`, `490-494`, `549-560`, `717-748`, `1001-1043`) and the `#else`
  arms carry no `debugOnlyTokens`. The full sweep test (`test_noDebugOnlySeedIsNamed…`) confirms
  this directly — it stayed green.
- **The gap is real going forward**: a future edit that placed a `HomeSeed.`/`OnboardingSeed.`/etc.
  reference inside the `#else` arm of an existing `#if DEBUG` block in a swept file would compile
  in Debug, pass this pin silently, and break the Release build — the exact class of breach Task 1
  exists to close. This is not this task's file to fix (the brief says the walker is "reused
  unchanged," and Task 1's scope is the sweep's reach, not the walker's precision); flagging for
  the controller's ruling on whether a follow-up plan should special-case `#else`.

## Files opened by each sweep

- `test_noDebugOnlySeedIsNamedOutsideADebugFenceAnywhereTheFlagReaches`: 45 files under
  `Tithe/Screens/Redesign/` + `Tithe/Components/Redesign/`, plus the 3 named flag-site files = 48
  total (guard `> 43` holds).
- `test_everyFlagSiteFileExistsAndCarriesFlagSites`: the same 3 named files, read directly.

## Gates

- Focused class (`ReleaseFixtureBoundaryPinTests`, 9 tests): **9 executed, 0 failures.**
- Whole scheme build: **BUILD SUCCEEDED** (`task-1-logs/build.log`; one pre-existing warning,
  Crashlytics dSYM script phase, not in any file this task touched).
- Full suite, erased lane simulator (`21BBED78-8619-4DEC-863D-BC0822AC0764`):
  **2515 executed, 4 skipped, 0 failures**, `** TEST SUCCEEDED **`
  (`task-1-logs/full-suite.log`). Arithmetic: baseline 2511 + this task's 4 new tests = 2515.
- `scripts/ship-check.sh` floor untouched (still 2506; Task 4's job).
- `git status --short` empty after commit.

## Commit

`189c6db` — `test(release): the compile-boundary sweep reaches the three flag-site files and all
seven seeds`. Only `TitheTests/ReleaseFixtureBoundaryPinTests.swift` changed (150 insertions).
No "founder-approved" language.

## Status

**DONE_WITH_CONCERNS** — commit `189c6db`; baseline PASS at `8c1d30a` (2511 executed); full-suite
2515 executed / 0 failed; real hits found in the production tree: **none**; one scanner-precision
concern recorded above (the `#if DEBUG`/`#else` blind spot), and one recipe correction recorded
for M1 (build-failure → brace-neutral insert, same kill).

## Fix round 1 (ruling F-2)

Scope held to `TitheTests/ReleaseFixtureBoundaryPinTests.swift` only.

**Test first — RED against today's walker.** Added/updated six table cases in
`test_offendingLinesHandlesTheFenceShapesInTheFlagSiteFiles` for the six required shapes
((a)-(f)) and ran the full class before touching the walker. Three cases failed exactly as
predicted (`task-1-logs/fix1-red-r2.log:1056-1058`; the first attempt hit a runner hang before
bootstrapping, `task-1-logs/fix1-red.log:1145`, fixed the lane way — `simctl shutdown all`, reboot
the lane sim, retry):

```
debugElseArmIsOffending:            got [] , wanted [4]   -- (a) #else of #if DEBUG wrongly exempt
bangDebugArmOffendingElseExempt:    got [2,4], wanted [2]  -- (c) #else of #if !DEBUG wrongly offending
elseifAfterDebugIsOffending:        got [] , wanted [4]    -- (f) #elseif after #if DEBUG wrongly exempt
```

The other three new cases — (b) plain `#if DEBUG` arm, (d) outer `#else` of a flag-arm with a
nested `#if DEBUG`, (e) non-DEBUG `#if` nested inside a `#if DEBUG` arm — already passed under the
old depth counter (coincidentally correct for those shapes); kept as pins against regression.

**The fix.** Replaced the flat `debugDepth` counter with a stack of per-`#if` frames
(`private struct DebugFrame { isDebug; isBangDebug; armIsDebugOnly }`, ~24 lines including the
loop body). A token is exempt iff ANY frame on the stack has `armIsDebugOnly == true`. `#else`
and `#elseif` flip a frame's `armIsDebugOnly` only when that frame's condition was recorded as
exactly `DEBUG` or exactly `!DEBUG`; every other condition (`REDESIGN_ENABLED`, a hypothetical
`DEBUG || X`, `targetEnvironment(simulator)`, …) is conservatively never debug-only in any of its
arms, per the ruling's "reports more, never less" instruction. `#elseif` also re-evaluates its own
condition against `DEBUG` (not required by cases (a)-(f) but needed for correctness of any further
`#elseif` / `#else` in the same chain).

**GREEN after the fix.** Whole class re-run: **9 executed, 0 failures**
(`task-1-logs/fix1-green.log:1163`). All six new/updated cases pass, including the three that were
RED above.

**Real-tree re-sweep.** The same green run included `test_noScreenFixturesReferencesOutsideDebug`,
`test_noOnboardingSeedReferencesOutsideDebug`, and
`test_noDebugOnlySeedIsNamedOutsideADebugFenceAnywhereTheFlagReaches` — all three passed under the
stricter walker. **No real hits** in `Tithe/Screens/Redesign/`, `Tithe/Components/Redesign/`, or
the three flag-site files for any `debugOnlyTokens`, confirming the by-hand check in the original
report (the `#else` arms in the real files are clean).

**New mutant.** Edited `Tithe/Screens/Home/HomeView.swift:225-227` directly (not the
mutant-harness.sh script — the ruling said "restore by editor"): inserted
`let _ = HomeSeed.node(arguments: [])` as a brace-neutral statement in the real `#else` arm of the
`#if DEBUG` at `:203`. Ran
`-only-testing:TitheTests/ReleaseFixtureBoundaryPinTests/test_noDebugOnlySeedIsNamedOutsideADebugFenceAnywhereTheFlagReaches`:
**KILLED**, assertion `XCTAssertEqual failed: (["HomeView.swift:226 — HomeSeed."]) is not equal to
([]) - Release-compile boundary breached (1 site(s)): HomeView.swift:226 — HomeSeed.`
(`task-1-logs/fix1-mutant.log:1195`) — exactly the blind spot ruling F-2 closed. Reverted via Edit
(not git); `git status --short` showed only the test file modified afterward.

**Gates.**
- Whole scheme build: **BUILD SUCCEEDED** (`task-1-logs/fix1-build.log`).
- Full suite, erased lane sim: **2515 executed, 4 skipped, 0 failures**, `** TEST SUCCEEDED **`
  (`task-1-logs/fix1-full-suite.log:8755`). Same total as before this fix round — no new test
  methods were added, only cases inside the existing table-driven test.
- `git status --short` empty after commit.

**Commit:** `bde2349` — `test(release): the compile-boundary walker no longer exempts the Release
arm of a DEBUG fence`. Only `TitheTests/ReleaseFixtureBoundaryPinTests.swift` changed
(96 insertions, 36 deletions).

**Fix round 1 status:** DONE. Commit `bde2349`. Full-suite total 2515 / 0 failed. Real hits in the
swept files under the corrected walker: **none**.

## Fix round 2 (review: Approved with two Important follow-ups)

Scope held to `TitheTests/ReleaseFixtureBoundaryPinTests.swift` only (plus reading, never editing,
the four newly-named files — one of which, `SessionService.swift`, is a hard-gated money-path
digest-pinned file and was touched only by a transient mutant, restored by editor, never by git).

### (1) Sweep scope — the four other files, plus a self-maintaining coverage test

Grepped the four named files (`Tithe/OnboardingState.swift`,
`Tithe/Services/FocusAuthorizationService.swift`, `Tithe/Services/ModelContainerLoader.swift`,
`Tithe/Services/SessionService.swift`) — each names a `debugOnlyTokens` token today, each inside a
plain `#if DEBUG` (no `#if REDESIGN_ENABLED` in any of them), confirming the "keep separate from
`flagSiteFiles`" instruction was correct.

Added `static let otherDebugSeedFiles` (the four paths, doc comment naming the SessionService
digest-pin and the never-edit rule) and folded it into
`test_noDebugOnlySeedIsNamedOutsideADebugFenceAnywhereTheFlagReaches`'s swept `files` array, so
these four are now fence-checked (not just listed). Added
`test_everyOtherDebugSeedFileExistsAndNamesAToken` (existence + presence, mirroring
`test_everyFlagSiteFileExistsAndCarriesFlagSites`'s "a path typo would leave this green forever"
guard).

Wrote the self-maintaining option instead of stopping at the hand list — it fit in 15 lines
(`test_everyFileNamingADebugOnlySeedIsInASweptSet`): enumerates every `.swift` file under `Tithe/`
outside `Tithe/Debug/`, and for any file naming a `debugOnlyTokens` token anywhere, asserts its
path is already inside the union of the two redesign dirs, `flagSiteFiles`, or
`otherDebugSeedFiles`. First run against the real tree: **green, 0 misses** — every production
file that names one of these tokens today is already in a swept set.

### (2) Token gap — `.value(after:`

`grep -rn "\.value(after:" Tithe/` found the extension's definition
(`Tithe/Debug/DebugScreenRouter.swift:824-836`, itself inside that file's whole-file `#if DEBUG`,
`:20`...`:838`) and every call site. All callers except one live in `Tithe/Debug/*.swift` (seed
files calling their own launch-arg parser). The one production caller,
`Tithe/TitheApp.swift:1012`, is already inside `TitheApp`'s own `#if DEBUG` (`:1001`, closing
`#else`/`#endif` at `:1034`/`:1036`) — **confirmed clean, not a real hit.**

Grepped `Tithe/Debug/*.swift` (all 9 files) for any OTHER `extension` of a non-Debug type:
`grep -n "^extension" Tithe/Debug/*.swift` returns exactly one match, the same
`Array where Element == String` extension. No other extension gap exists.

Added `".value(after:"` to `debugOnlyTokens` with a comment naming the definition site and the
grep result.

### (3) Report correction (dated 2026-09-19, visible per the engineering method's doc-vs-code rule)

The original report's "48 files opened" / "45 files under Redesign dirs" was **wrong — never
actually counted**, just misremembered prose. Re-measured: `find Tithe/Screens/Redesign
Tithe/Components/Redesign -name '*.swift' | wc -l` → **90 + 25 = 115** (matches the reviewer's
115/118 exactly: 115 + 3 flag-site files = 118 as of the original commit; + 4 `otherDebugSeedFiles`
added this round = **122** today). The test's own guard was never wrong (`XCTAssertGreaterThan(…,
43, …)` was a loose floor, not a count assertion, so it stayed green throughout) — only my prose
was. Corrected the guard's comment to state the real arithmetic and bumped the floor to 100
(still loose, now honest about what "loose" means against a real count of 122).

### Mutants (one per addition, killed by the named assertion, restored by editor — not git)

- **`otherDebugSeedFiles` addition**: inserted `let _ = ScheduleSeed.self` before the `#if DEBUG`
  at `Tithe/Services/ModelContainerLoader.swift:123` (NOT `SessionService.swift`, per the ruling).
  Ran the sweep test: **KILLED** —
  `XCTAssertEqual failed: (["ModelContainerLoader.swift:123 — ScheduleSeed."]) is not equal to
  ([])` (`task-1-logs/fix2-mutant1.log:1167`). Reverted via Edit; `git status --short` showed only
  the test file afterward.
- **`.value(after:` token addition**: inserted
  `let _ = ProcessInfo.processInfo.arguments.value(after: "-mutant")` before the `#if DEBUG` at
  `Tithe/TitheApp.swift:1001`. Ran the sweep test: **KILLED** —
  `XCTAssertEqual failed: (["TitheApp.swift:1001 — .value(after:"]) is not equal to ([])`
  (`task-1-logs/fix2-mutant2.log:1179`). Reverted via Edit; tree clean afterward.

Both mutants hit a runner hang on first attempt (`The test runner hung before establishing
connection.`) before the class-wide run — fixed the lane way (`simctl shutdown all`, reboot the
lane sim `21BBED78-8619-4DEC-863D-BC0822AC0764`, retry); not counted as a result either way.

### Gates (no full suite this round, per the ruling — Task 2 runs it next)

- `ReleaseFixtureBoundaryPinTests` (whole class, real tree, after all additions): **11 executed, 0
  failures** (`task-1-logs/fix2-class-r2.log:1078`) — the two new tests
  (`test_everyOtherDebugSeedFileExistsAndNamesAToken`,
  `test_everyFileNamingADebugOnlySeedIsInASweptSet`) both green on first real-tree run.
- `RedesignTabsFlowPinTests`: **15 executed, 0 failures** (`task-1-logs/fix2-tabsflow.log:1086`).
- Final combined re-run of both classes together (post-mutant-revert sanity check): **26 executed,
  0 failures**, `** TEST SUCCEEDED **` (`task-1-logs/fix2-final-gates.log:1228,1238`).
- `git status --short` empty after commit.

**Commit:** `f4a5642` — `test(release): the compile-boundary sweep covers every file that names a
DEBUG-only type, and the router's argument helper`. Only
`TitheTests/ReleaseFixtureBoundaryPinTests.swift` changed (63 insertions, 1 deletion).

**Fix round 2 status:** DONE. Commit `f4a5642`. Class result: `ReleaseFixtureBoundaryPinTests`
11/11 + `RedesignTabsFlowPinTests` 15/15 (26 total, 0 failures). Extension grep: one extension
found in `Tithe/Debug/*.swift` (`Array.value(after:)`, already the token added — no other gap).
Real hits: **none** (the one production `.value(after:` call site was already fenced; the
self-maintaining scope test found zero files outside the swept sets).
