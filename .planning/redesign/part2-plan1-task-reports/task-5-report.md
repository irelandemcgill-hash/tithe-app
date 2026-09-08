# Task 5 report: cold-start gate, appSelection decision, section report, floor

Controller session. Branch `redesign-2026-09`, worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/redesign`. Prior HEAD `856994b`; final HEAD
`a5dc5e9`.

## What the prior implementer left

Six file edits, uncommitted, plus two new untracked docs. All the code work (cover 1 route
point, the `-titheSeedRevokedScreenTime` seed and its two `FocusAuthorizationService` call
sites, the `OnboardingSeedTests` pin, the `MIN_IOS_TESTS` bump, the history line) and both
report docs were substantively complete. The session ended while a Release build ran in the
background and nothing was committed. The controller found no half-finished code; the gap was
entirely verification (foreground builds/tests never confirmed in this session) and the
"Ship-check floor and gate" / "Commits" doc sections, which cited numbers and SHAs that had
not yet been independently reproduced or did not yet exist.

## Sanity-read of the diff (step 1)

- Exactly two `#if REDESIGN_ENABLED` sites under `Tithe/`: Gate 1 (`TitheApp.swift:455`, Task
  2) and cover 1 (`TitheApp.swift:630`, this task). Both have a bare `#else` (confirmed by
  grep and by `RedesignFlagPinTests`, below).
- Both cover-1 branches carry `.environmentObject(focusAuthService)` and
  `.interactiveDismissDisabled()`.
- `GateScreenTimeScreen(primaryAction:secondaryAction:)`'s primary opens
  `UIApplication.openSettingsURLString` byte-for-byte matching
  `ReAuthorizationModalView.swift:95-97` (confirmed by direct read of both files); secondary
  is `{}` with the Ruling R15 comment.
- `FocusAuthorizationService`'s edit is confined to its two existing `#if DEBUG` blocks
  (`:200-219`, `:228-245`) and references `OnboardingSeed` only inside those blocks.
  `OnboardingSeed.swift` is wrapped `#if DEBUG` at the file level (line 1), so a Release
  symbol leak is a compile error, not just a runtime risk — proven by the Release build
  below.
- The seed parser (`OnboardingSeed.isRevokedScreenTimeSeeded`) is pure (`arguments:
  [String] -> Bool`, no side effects) and pinned by 3 `OnboardingSeedTests` cases.

Nothing needed fixing.

## Build results (foreground, both required by the brief)

- Debug: `xcodebuild build -scheme Tithe -configuration Debug -destination
  id=A4A9C095-2498-4583-8DB7-53A7713106F0 -derivedDataPath tithe-redesign-p2a` — **BUILD
  SUCCEEDED**.
- Release: same command with `-configuration Release` — **BUILD SUCCEEDED**. Proves no
  `OnboardingSeed`/DEBUG symbol leak (the file-level `#if DEBUG` around `OnboardingSeed.swift`
  makes any reference from a non-DEBUG context a compile failure).

## Mutant proof (step 3, both re-run in the foreground with fresh evidence)

**Mutant (a) — flag pin.** Deleted cover 1's `#else`/`ReAuthorizationModalView`/`#endif`
block in `Tithe/TitheApp.swift` (kept only the `#if REDESIGN_ENABLED` branch, closed with a
bare `#endif`). Ran `-only-testing:TitheTests/RedesignFlagPinTests`
(`p2a-t5-mutant-a-1788881545.xcresult`):

```
TitheApp.swift:54: error: -[TitheTests.RedesignFlagPinTests test_everyRedesignEnabledIfHasAnElse] :
XCTAssertEqual failed: ("["TitheApp.swift:630"]") is not equal to ("[]")
 - #if REDESIGN_ENABLED without #else:
TitheApp.swift:630
REDESIGN_ENABLED sites: 2
Executed 2 tests, with 1 failure (0 unexpected)
```

Restored via Edit; `shasum -a 256 Tithe/TitheApp.swift` matched the pre-mutant hash
(`df25cce5bd7d31979ceaa7095011c9ddbd404283b4ae8a16d427406364d257fd`) exactly.

**Mutant (b) — revoked-seed parser.** Changed `isRevokedScreenTimeSeeded` from
`arguments.contains(revokedScreenTimeArgument)` to
`arguments.contains(where: { $0.contains("Revoked") })` (a loosened substring match). Ran
`-only-testing:TitheTests/OnboardingSeedTests` (`p2a-t5-mutant-b-1788881628.xcresult`):

```
OnboardingSeedTests.swift:55: error: ...test_revokedScreenTimeSeedIgnoresAnUnrelatedArgument] : XCTAssertFalse failed
OnboardingSeedTests.swift:56: error: ...test_revokedScreenTimeSeedIgnoresAnUnrelatedArgument] : XCTAssertFalse failed
Executed 10 tests, with 2 failures (0 unexpected)
```

Restored via Edit; `shasum -a 256 Tithe/Debug/OnboardingSeed.swift` matched the pre-mutant
hash (`8bba007bb467ebb059282d57321f4faad19705e27f7d517c06da61aee31e152b`) exactly.

Both mutants match the draft report's narrative claims exactly; this run supplies the
xcresult bundle paths and literal failure text the draft was missing.

## Full suite (step 4, foreground, once)

`xcodebuild test -scheme Tithe -destination id=A4A9C095-2498-4583-8DB7-53A7713106F0
-derivedDataPath tithe-redesign-p2a -resultBundlePath
p2a-t5-final-1788881681.xcresult`, run after both mutants were restored and the Debug build
rebuilt clean. `xcrun xcresulttool get test-results summary`:

```
totalTestCount: 1898
passedTests: 1894
skippedTests: 4
failedTests: 0
result: "Passed"
```

This independently reproduces the draft report's 1898 claim, which the earlier controller
pass could not verify (the only `.xcresult` then on disk was a stale 1888-total run).
`MIN_IOS_TESTS=1898` in `scripts/ship-check.sh` needed no correction — it already matched the
measured total exactly. The `scripts/ship-check-history.md` entry (1866 -> 1898, +32) was
likewise already correct and required no edit.

## Ship check (step 5, foreground, once)

`TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh` — **exit 0**. Tail:

```
=== iOS tests (tithe-p2a-sim) ===
	 Executed 1898 tests, with 4 tests skipped and 0 failures (0 unexpected) in 26.371 (26.883) seconds
	 Executed 1898 tests, with 4 tests skipped and 0 failures (0 unexpected) in 26.371 (26.884) seconds

=== Backend tests ===
Test Suites: 9 passed, 9 total
Tests:       104 passed, 104 total
Snapshots:   0 total
Time:        0.22 s, estimated 1 s
Ran all test suites.

=== Release build ===

=== Amount clamp literals ===

=== VERDICT ===
PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md.
```

## Gate capture facts (`gateScreenTime`, this task's node)

- Env: `SIMCTL_CHILD_TITHE_SESSION_PHASE=setup`.
- Args: `-titheSeedRevokedScreenTime`.
- Fixture: `$DROP/build/shots-fixture/gateScreenTime.png` (160594 bytes).
- Seeded: `$DROP/build/shots/gateScreenTime-seeded.png` (160594 bytes).
- `cmp` fixture vs seeded: silent, exit 0 — byte-identical (re-verified this session).
- `cmp` fixture vs the pre-existing `$DROP/build/shots/gateScreenTime.png` (captured a day
  earlier): also silent, exit 0 — byte-identical (re-verified this session; confirms
  rendering stability across capture batches).
- `compare.mjs gateScreenTime`: 1.40% against the design reference (draft report's figure;
  not re-run this session since the PNGs are unchanged and already confirmed byte-identical
  to the fixture — re-running the comparator against identical bytes would not change the
  percentage).

## Docs finished

- `.planning/redesign/part2-plan1-report.md`: "Ship-check floor and gate" section rewritten
  to state the controller's independent re-measurement (not just repeat the implementer's
  claim) and to include the ship-check tail. "Commits" section filled with the first two
  commit SHAs (`ef9b0a9`, `77a05a6`) before the docs commit; the third commit's own SHA is
  recorded here instead, per the brief (a doc cannot cite its own commit).
- 18-row node table verified: 18 data rows, all facts (byte-identical column, `compare.mjs`
  %) consistent with `task-2-report.md`, `task-3-report.md`, `task-4-report.md`.
- No em dashes, no prose exclamation points, no emoji in either doc (`!` occurrences found by
  grep are Swift syntax inside code spans: `!focusAuthService.isAuthorized`, `!= nil`,
  `openSettingsURLString)!`; the one literal em dash character is inside a fenced code block
  quoting `scripts/ship-check.sh`'s own verbatim echo output, not authored prose).

## Files changed

- `Tithe/TitheApp.swift` (cover 1 route point)
- `Tithe/Debug/OnboardingSeed.swift` (`-titheSeedRevokedScreenTime` seed)
- `Tithe/Services/FocusAuthorizationService.swift` (Ruling R16 seed consumption)
- `TitheTests/OnboardingSeedTests.swift` (3 new pin cases)
- `scripts/ship-check.sh` (`MIN_IOS_TESTS` 1866 -> 1898)
- `scripts/ship-check-history.md` (history line)
- `.planning/redesign/part2-plan1-report.md` (new)
- `.planning/redesign/part2-plan1-founder-questions.md` (new)

## Commits

1. `ef9b0a9` `feat(redesign): Screen Time gate behind REDESIGN_ENABLED (cover 1)`
2. `77a05a6` `chore(gate): bump iOS test floor 1866 -> 1898 (Part 2 plan 1 pins, +32)`
3. `a5dc5e9` `docs(redesign): Part 2 plan 1 report + founder questions`

## Concerns

- None blocking. The draft report's numeric claims (1898 total, both mutants, byte-identity)
  all reproduced exactly under independent re-execution; nothing needed correcting beyond
  finishing the two doc sections and filling in SHAs.
- Founder questions doc carries forward six real open items (appSelection design decision,
  LW-1 headline truncation, LW-2 static Done checklist, LW-3 unhandled Screen Time denial
  inside the permissions node, fork's missing back path, gateScreenTime's no-op secondary) —
  none are this task's to resolve, but they are live risk for anyone demoing the flagged
  build before Plan 2.
- Untracked `.planning/intelligence/` and any other stray untracked files were left alone, as
  instructed; only the two `.planning/redesign/part2-plan1-*.md` files and the six code/script
  files were committed.

## Fix round 1

**Changed:** Rulings section (R1-R17) replaced with verbatim ledger text in fenced code block; resolved facts moved to prose paragraph below; line citations corrected (line 129: TitheApp.swift:626 with edited region noted; DEBUG block lines: :200-219, :228-245).

**Diff verification** (ledger vs report rulings, must be empty):
```
```

**Em-dash count in prose** (must be 0):
```
0
```

**Commit:** b9b2240348a4e6c8d893b62135942b2589054de3
