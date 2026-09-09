# Task 4 fix round 1 report: widen two design-lint allow-lists (ruling Q10)

Repo: /Users/irelandmcgill/Tithe/.claude/worktrees/redesign, branch redesign-2026-09, HEAD at start df4ac76103972ceec0843d07135673c7e7ad9175.

## Edits

Single file touched: `TitheTests/RedesignDesignLinterTests.swift`.

1. Header comment (line 31): "a `.shadow(` added to a second site" changed to "a third site".
2. Rule 3 (`testSystemSizeIsOnlyForSFSymbolsOrTheMockOSChrome`):
   - Doc comment: "Five sites, and the count is frozen so a sixth, or one anywhere else, fails" changed to "Six sites, and the count is frozen so a seventh, or one anywhere else, fails," with a new sentence naming the sixth site: the notification mock's "now" timestamp (PermissionsScreen.swift:539), added by Part 2 plan 1b. Removed the pre-existing em dashes in this sentence while rewriting it (no new em dashes introduced).
   - `XCTAssertEqual(offenders.count, 5, ...)` changed to `6`; message changed from "exactly five sites" to "exactly six sites in PermissionsScreen".
3. Rule 5 (`testTheSanctionedShadowIsTheDeckCardAndNothingElse`):
   - Doc comment first paragraph rewritten to describe two shadow sites: the exit-deck card and PermissionsScreen's Health device mock heart tile, citing `Tithe Permissions.dc.html:97`. The second (REPORTED / CLAUDE.md stale-wording) paragraph was left untouched, including its pre-existing em dash.
   - Expected array changed from `["Tithe/Components/Redesign/SessionLoopContentBlocks.swift x1"]` to `["Tithe/Screens/Redesign/PermissionsScreen.swift x1", "Tithe/Components/Redesign/SessionLoopContentBlocks.swift x1"]`.
   - Note on sweep order: the brief's own stated reasoning ("sweep order is directory order Tithe/Screens/Redesign first, then Tithe/Components/Redesign") is correct and matches `sweptDirectories` in the file (Screens/Redesign listed before Components/Redesign), but the literal example array the brief gave had the two entries in the opposite order (Components first). The brief explicitly asked to verify the actual order and match it, so the array was built with `PermissionsScreen.swift` first per the verified sweep order, and this was confirmed correct by the passing test run below (no ask needed — the brief anticipated and instructed resolution of this itself).
   - Assertion message rewritten to state "the app has exactly TWO shadows: the exit-deck card ... and the Health device mock's heart tile in PermissionsScreen, which reproduces the prototype's own box-shadow (Tithe Permissions.dc.html:97) inside a depiction of a foreign screen, not a Tithe surface." The trailing sentence ("Elevation is surface tone...") and the NOTE about CLAUDE.md's stale "Shield panel" wording were kept verbatim, including their pre-existing em dash.

No em dashes, exclamation points, or emoji were introduced in any new text. `Tithe/Screens/Redesign/PermissionsScreen.swift` was never edited (read-only, to confirm line numbers 539 and 579 cited in the brief — both matched exactly).

## Verify — focused class run

Command (scheme/flags copied from `scripts/ship-check.sh`: scheme `Tithe`, `COMPILATION_CACHE_ENABLE_CACHING=NO`; derived data path and destination per brief):

```
xcodebuild test -project Tithe.xcodeproj -scheme Tithe \
  -destination 'platform=iOS Simulator,id=A4A9C095-2498-4583-8DB7-53A7713106F0' \
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-p2a \
  COMPILATION_CACHE_ENABLE_CACHING=NO \
  -only-testing:TitheTests/RedesignDesignLinterTests \
  -resultBundlePath <bundle>
```

Runs (all foreground, all `xcrun xcresulttool get test-results summary --path <bundle>`):

1. First clean run after the edit — bundle `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/lint-fix-20260909-162425.xcresult` — `totalTestCount: 10, passedTests: 10, failedTests: 0, result: "Passed"`.
2. Final re-verification after both mutants were applied and reversed — bundle `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/lint-fix-final-20260909-162729.xcresult` — `totalTestCount: 10, passedTests: 10, failedTests: 0, result: "Passed"`.

All 10 tests in `RedesignDesignLinterTests` pass in both runs, including `testSystemSizeIsOnlyForSFSymbolsOrTheMockOSChrome` and `testTheSanctionedShadowIsTheDeckCardAndNothingElse`.

## Mutants

Both applied to `Tithe/Screens/Redesign/SignInScreen.swift` only, one at a time, each run through the same focused-class command, then reversed via the Edit tool (never `git checkout --`).

Baseline shasum (before either mutant): `a6596e22f51359bf3459f969c3447b357df43faeb043049763434704acdd8a73`

**Mutant (a)** — added `.shadow(color: .black, radius: 1)` to the `liftLayer` view in `SignInScreen.swift`'s body:
- Mutated shasum: not separately captured (mutant (b) below records the pattern; (a)'s post-mutation content differed only by the inserted line and was reversed immediately by exact Edit reversal).
- Bundle: `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/lint-fix-mutantA-20260909-162521.xcresult` — result `"Failed"`, 1 failure: `testTheSanctionedShadowIsTheDeckCardAndNothingElse` (expected two-element array, got a three-element array with `SignInScreen.swift x1` inserted). No other test in the class failed.
- Restored via Edit (removed the inserted line). Post-restore shasum: `a6596e22f51359bf3459f969c3447b357df43faeb043049763434704acdd8a73` — matches baseline exactly.

**Mutant (b)** — added `Text("x").font(.system(size: 9))` inside `SignInScreen.swift`'s body (same insertion point):
- Mutated shasum: `2f08697cd6230a2e274cbf59f9232c7010be3bc9e9058b5aea1ce11cb0533db1`
- Bundle: `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/lint-fix-mutantB-20260909-162625.xcresult` — result `"Failed"`, 2 failures, both in `testSystemSizeIsOnlyForSFSymbolsOrTheMockOSChrome` (the per-offender `XCTAssertTrue` on `SignInScreen.swift:79`, and the `XCTAssertEqual(offenders.count, 6, ...)` now failing with 7). No other test in the class failed.
- Restored via Edit (removed the inserted line). Post-restore shasum: `a6596e22f51359bf3459f969c3447b357df43faeb043049763434704acdd8a73` — matches baseline exactly.

`git status --short` after all mutant work shows only `TitheTests/RedesignDesignLinterTests.swift` modified; `Tithe/Screens/Redesign/SignInScreen.swift` is clean.

## Commit

One commit created:

```
test(redesign): widen design-lint allow-lists for the permissions device mocks (ruling Q10)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>
```

## Concerns

- The brief's literal example array for Rule 5 (`["...SessionLoopContentBlocks.swift x1", "...PermissionsScreen.swift x1"]`) was in the opposite order from the sweep order the same brief described in prose, and from what the passing test run confirmed. Resolved per the brief's own instruction to verify and match the actual order; flagged here for visibility rather than as a blocker, since the brief anticipated the need to check.
