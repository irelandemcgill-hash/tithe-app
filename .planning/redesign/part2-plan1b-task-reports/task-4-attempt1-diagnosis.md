# Task 4 report: suite, floor, report, carried items, blocked

Base: `df4ac76` (Task 3 fix round 1, review clean). Lane: sim `tithe-p2a-sim`
(`A4A9C095-2498-4583-8DB7-53A7713106F0`), DerivedData `tithe-redesign-p2a`.

## Status: BLOCKED before Step 1 completes

The brief's Step 1 (foreground full suite, then floor bump, then `ship-check.sh` exit 0) cannot
be closed as written: the foreground full-suite run found **2 tests that do not pass**,
introduced by Task 2's own reviewed diff, that the full suite is the first thing in this plan
to have run against. `ship-check.sh` requires `and 0 failures` on the run-level summary line
(`scripts/ship-check.sh:97-98`) to pass; it cannot exit 0 with these two present regardless of
where `MIN_IOS_TESTS` is set, so bumping the floor over a suite that does not pass would
misrepresent the gate. No commits were made. No files were touched, and `git status --short`
is empty against `df4ac76`.

## What was run

```bash
xcodebuild test -scheme Tithe -destination "id=A4A9C095-2498-4583-8DB7-53A7713106F0" \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a" \
  COMPILATION_CACHE_ENABLE_CACHING=NO \
  -resultBundlePath "/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task4-fullsuite-1788984758.xcresult"
```

Foreground, no `&`, no background flag. Full log:
`/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task4-fullsuite.log`.
Result bundle:
`/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task4-fullsuite-1788984758.xcresult`.

Count taken from `xcrun xcresulttool get test-results summary --path <bundle>` (not from the
console tail):

```json
"totalTestCount" : 1926,
"passedTests" : 1920,
"skippedTests" : 4,
"failedTests" : 2,
"result" : "Failed"
```

Arithmetic check against the 1915 baseline: `git diff fc49cf8..df4ac76 -- TitheTests/` shows
`PermissionsScreenPinTests` +3 (`test_sequenceSkipsHealthOffTheFitnessPath`,
`test_screenIsPureAndHasNoLiteralChecklist`, `test_headlineKeepsFixedSizeAfterItsLineBox`),
`OnboardingSeedTests` +1 (`test_permissionsSeedParses`), `RedesignPermissionsBridgeTests` net 0
(one old case renamed/split, still 1 net after the rename settles to the same count, see
below), `RedesignPermissionsFlowModelTests` +8 (new file, 8 test funcs). Net arithmetic:
+3+1+8 = +12, and the bridge file went from 2 funcs to 1 (`test_eachStepCallsExactlyItsService`
+ `test_doneRequestsNothing` collapsed into
`test_eachStepReturnsItsServicesOutcomeAndDoneRequestsNothing`), i.e. -1, giving a net of +11.
1915 + 11 = 1926, which matches the measured total exactly. The floor arithmetic is clean; the
blocker is the two tests that do not pass, not the count.

## The two tests that do not pass

Both are in `RedesignDesignLinterTests.swift` (unchanged by this plan, confirmed by
`git diff fc49cf8..df4ac76 -- TitheTests/RedesignDesignLinterTests.swift` being empty). Both fire
against `Tithe/Screens/Redesign/PermissionsScreen.swift`, which Task 2 (commits `c22c647`,
`50493db`, `5c45442`) rewrote, including the notification and Health mock-device content
(ruling Q5, "the mock content for steps 2 and 3 must match `permissionsNotifications.png` and
`permissionsHealth.png`... the prototype's mock markup is the source").

**1. `testSystemSizeIsOnlyForSFSymbolsOrTheMockOSChrome`, does not pass.** The test freezes the
mock-OS-chrome `.system(size:)` allow-list in `PermissionsScreen.swift` at exactly 5 sites
(`RedesignDesignLinterTests.swift:118-138`). It now finds 6:
`PermissionsScreen.swift:502, 513, 534, 539, 543, 631`. Diffing against `fc49cf8` (pre-plan),
5 of those 6 are the original 5 sites shifted downward by inserted code (`502←270`, `513←273`,
`534←284`, `543←287`, `631←331`); the 6th, **line 539**, is new:

```swift
Text("now")
    .font(.system(size: 11))
    .foregroundStyle(TitheColors.espressoDeep.opacity(0.45))
```

This is the "now" timestamp beside the notification title in the rebuilt notification mock,
added in Task 2's continuation (`50493db`, per `review-fc49cf8..50493db.diff:822-848`, ruling
Q5's mock rebuild).

**2. `testTheSanctionedShadowIsTheDeckCardAndNothingElse`, does not pass.** The test freezes the app's
one sanctioned `.shadow(` site at the exit-deck card (`SessionLoopContentBlocks.swift`,
`RedesignDesignLinterTests.swift:186-197`). It now finds a second, at
`PermissionsScreen.swift:579`:

```swift
RoundedRectangle(cornerRadius: 18)
    .fill(TitheColors.flowCream)
    .frame(width: 70, height: 70)
    .shadow(color: .black.opacity(0.34), radius: 17, x: 0, y: 14)
```

This is the Health-mock heart icon's circle, in `healthMockContent`, also added in `50493db`
(same diff, `:822` doc comment cites the prototype's own `box-shadow` on that element:
`Tithe Permissions.dc.html`'s `isHealth` block, `left:66px;top:134px;width:70px;height:70px`).
This is new code, not a pre-existing site: `git show fc49cf8:.../PermissionsScreen.swift` has
no `.shadow(` at all.

## Why this is a real regression, not a stale test

`RedesignDesignLinterTests.swift` was not touched by this plan and encodes house rules from
`CLAUDE.md`'s redesign section ("No `.system(size:)` outside `Image(systemName:)`... No drop
shadows anywhere. Elevation is surface tone, hairlines, spacing."). Both new sites were added to
match the prototype's own mock-chrome markup pixel-for-pixel (ruling Q5), which is exactly the
same justification the test's own doc comment already grants the screen's other 5
`.system(size:)` sites ("`PermissionsScreen`'s mock iOS notification and Health dialogs
deliberately depict the OS's OWN chrome"). The mechanism causing this to escape review: every
verification command run by Task 2 and its fix round used `-only-testing:` scoped to
`PermissionsScreenPinTests` (+`BackGlyphPinTests`/`DebugScreenRouterPinTests` in the fix round);
`RedesignDesignLinterTests` was never in scope for a run until this task's foreground full
suite, confirmed by grepping every `xcodebuild test` invocation in `task-2-report.md` (lines
47, 98, 101, 104, 234-237, 250). Task 3's own runs were likewise scoped
(`RedesignPermissionsFlowModelTests`, `RedesignPermissionsBridgeTests`,
`OnboardingSeedTests`, the mutants). This is precisely the gap the full-suite run exists to
catch (per the plan's own Global Constraints: "Builds and tests FOREGROUND... counts only from
`xcresulttool`").

## Why I stopped instead of fixing it

Both fixes are product-code edits to `PermissionsScreen.swift` and/or
`RedesignDesignLinterTests.swift`. Neither file is on this task's authorized touch list (`scripts/
ship-check.sh:74`, `scripts/ship-check-history.md`, `.planning/redesign/must-fix-before-c7.md`,
`.planning/redesign/part2-plan1-founder-questions.md`, create
`.planning/redesign/part2-plan1b-report.md`), and the top-level instruction is explicit: "You
write no product code" and "Ask first if... the suite fails. Do not guess." There is also a real
design call inside the shadow finding, not just a mechanical one: whether the health-mock
icon's shadow is a second sanctioned OS-chrome exception (parallel to the existing
`.system(size:)` allow-list rationale) or whether it should be removed and replaced with a
non-shadow technique that still hits the `compare.mjs` visual gate. That tradeoff between two
of the plan's own gates, visual fidelity against design-lint, is not mine to resolve
unilaterally.

## What is not affected

- No commits were made; `HEAD` is still `df4ac76`.
- No files in the repo were edited.
- The two tests that do not pass are isolated to these two assertions; every other suite in the
  1926-test run, including `PermissionsScreenPinTests`, `RedesignPermissionsFlowModelTests`,
  `RedesignPermissionsBridgeTests`, `OnboardingSeedTests`, and `DebugScreenRouterPinTests`,
  passed (confirmed in the full log).
- Backend tests were not run (not needed to diagnose an iOS-only regression, and Step 1
  cannot be closed regardless of the backend result).

## Recommended next step (for the controller, not decided here)

A small fix-round dispatch against `TitheTests/RedesignDesignLinterTests.swift` (and only that
file, or that file plus a comment in `PermissionsScreen.swift` if the two new sites are
accepted) to either (a) extend the `.system(size:)` allow-list to 6 and the shadow list to 2,
each with the same OS-chrome-mimicry rationale already on record for the existing 5 sites and
the exit-deck card, or (b) replace the "now" text's `.system(size: 11)` with a
`TitheTypography` token and the heart icon's `.shadow(` with a non-shadow technique (a stroke,
or a darker fill ring) if pixel fidelity permits. Either resolution needs a fresh
`compare.mjs` check against `permissionsNotifications.png`/`permissionsHealth.png` before
landing, since option (b) changes rendered pixels. Once that lands and the full suite is green,
Task 4's remaining steps (floor bump to the then-measured total, `ship-check.sh` exit 0, the
`part2-plan1b-report.md`, the `must-fix-before-c7.md` and founder-questions edits) are otherwise
unblocked. The five-node table, live-walk evidence, designer-file shasums, and rulings PR-1
through PR-4 and Q1-Q9 gathered while researching this task are recorded below so the next pass
does not have to re-derive them.

## Material gathered for the eventual report (not yet written, since Step 1 is not closed)

**Five-node table (from `task-3-report.md`'s byte-identity table, all 5/5 seeded == fixture by
`cmp`):**

| node | route (fixture node · seeded args) | cmp | compare.mjs % | tier | pass/fail |
|---|---|---|---|---|---|
| `permissions` | `permissions` · `-titheSeedOnboarding familyControls` | identical | 1.93% | text (2.5%) | pass |
| `permissionsNotifications` | `permissionsNotifications` · `-titheSeedOnboarding familyControls -titheSeedPermissions notifications` | identical | 3.23% | text (2.5%) | over gate, parked residual, ruling Q7 |
| `permissionsHealth` | `permissionsHealth` · `-titheSeedOnboarding familyControls -titheSeedPermissions health -titheSeedMethod wellbeing` | identical | 2.79% | text (2.5%) | over gate, parked residual, ruling Q7 |
| `permissionsDone` | `permissionsDone` · `-titheSeedOnboarding familyControls -titheSeedPermissions done -titheSeedPermissionsGrants 1,1,1 -titheSeedMethod wellbeing` | identical | 2.16% | text (2.5%) | pass |
| `permissionsDenied` | `permissionsDenied` · `-titheSeedOnboarding familyControls -titheSeedPermissions screenTime -titheSeedPermissionsDenied` | identical | 2.18% | text (2.5%) | pass |

Two extra plan-1a recheck rows (from `progress.md`'s Task 1 controller check): `appSelection`
1.47% (pass, text), `appSelectionSet` 1.62% (pass, text), both gate-neutral render noise (0
and 4 px by pixelmatch) from Task 1's regeneration, not a content change.

**Rulings Q1-Q9** (verbatim from `progress.md`) and **PR-1 to PR-4** (verbatim from the plan's
Gap Audit, lines 41-44) are already transcribed in the "Pre-flight scan" and "Task log"
sections of `progress.md` and the plan file cited above; both are read-only sources for the
next pass and are not re-typed here to avoid a second, driftable copy while this task is
blocked.

**Designer-file edits, backups, shasums** (from `task-1-report.md` §5, §8): four references
regenerated at 804x1750, `permissionsNotifications.png` (`56c86d35dfd9771992efe1a8c3974334451965c3`),
`permissionsHealth.png` (`72f0ec29756503aaa80aa6b9ccd8e7424921e838`),
`permissionsDone.png` (`11eb3c3b54f48fb6d3c6f8748006dc35aa867e84`),
`permissionsDenied.png` (`27ebba43e324692584102079cad159c221997bf3`);
`permissions.png` unchanged (`491f8a1396e504bdb812a4f102766581d71457b2` before and after).
Backups: `Tithe Permissions.dc.html.pre-plan1b.bak`, `Flow - Onboarding.dc.html.pre-plan1b.bak`,
`Flow - All Flows.dc.html.pre-plan1b.bak`, `_claude_code/screen-index.json.pre-plan1b.bak`,
`_claude_code/06-SCREEN-INDEX.md.pre-plan1b.bak`, `_claude_code/reference.pre-plan1b/`.

**Live walk evidence** (from `progress.md`'s Task 4 entries):
`scratchpad/redesign-phase0-evidence/part2-plan1b/live-01-step1-before-tap.png` through
`live-07-denied-alert.png` (`live-04-done-rows.png` is a stray duplicate, per the dispatch
context).

## Files touched by this task

None. `git status --short` against `df4ac76` is empty.
