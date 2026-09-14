# Task 0 report — Prerequisites (must-fix 23, the push chrome, the tab surface in-shell)

Branch `redesign-2026-09`, starting HEAD `46204a7`, committed at `2259fc2dcca80d0af28d716febf079c6b6311047`.

## What was implemented

1. **Money-path digest tripwire (must-fix 23).**
   - `scratchpad/lane-tools/money-path-digest.sh` (new, gitignored like every other lane-tools
     script — `scratchpad/` is a blanket `.gitignore` entry, confirmed against
     `capture-obligation.sh` which is also untracked). Runs `shasum -a 256` over the nine
     money-path files from the repo root and prints the Swift dictionary literal.
   - `TitheTests/MoneyPathDigestPinTests.swift:1-38` (new). `test_everyMoneyPathFileMatchesItsPinnedDigest`
     reads each path via `RedesignSourceScan.sourceFile(_:)`, hashes `Data(source.utf8)` with
     `CryptoKit.SHA256`, and compares against the pinned table. Registered in the pbxproj with
     anchor `RedesignObligationMappingTests.swift` (24-hex ids, as used for every other pinned
     test file).

2. **Shared push chrome.**
   - `Tithe/Components/Redesign/RedesignPushChrome.swift:1-23` (new). One `View` extension,
     `titheRedesignPush()`, applying `.toolbar(.hidden, for: .tabBar).toolbar(.hidden, for: .navigationBar)`.
     Registered in the pbxproj (see "pbxproj handling" below).
   - `Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift:73` — the two hand-rolled
     `.toolbar(.hidden, …)` lines and their long comment replaced with `.titheRedesignPush()` plus
     a short pointer comment to the new file.
   - `Tithe/Screens/Redesign/Integration/RedesignDebtSettleFlow.swift:29` — same replacement.
   - `Tithe/Screens/Redesign/Integration/RedesignLedgerFlow.swift:64-65` — same replacement, kept
     on the inner `LedgerScreen` (not the enclosing `Group`), preserving the existing `:54` comment
     that explains why (the shipped `LedgerView` branch needs the system nav bar left alone) and
     extending the `:57-63` comment to say so explicitly.

3. **`TitheTabSurface` in-shell shape** (`Tithe/Components/Redesign/TabSurfaceBlocks.swift:40-79`).
   - Added `var showsTabBar: Bool = true` (`:42-45`) and `var respectsBottomInset: Bool = false`
     (`:46-49`), both defaulted so every existing call site (`ClarityScreen.swift:125`,
     `ScheduleScreen.swift:53`, `CommunityScreen.swift:59`, `ProfileScreen.swift:52`, all of which
     call `TitheTabSurface(activeTab:) { … }` with no other arguments) is unaffected.
   - `body` (`:52-79`): factored the content chain into a local `column` whose `.frame(height:)`
     is `respectsBottomInset ? nil : Metrics.contentRegionHeight` (`:54`); `.clipped()` applied
     only on the `!respectsBottomInset` branch (`:60-65`, an `if`/`else` inside a `Group`, per the
     brief's suggested `@ViewBuilder`-style conditional). The tab bar is now wrapped in
     `if showsTabBar { … }` (`:69-75`). The outer `.ignoresSafeArea(edges: respectsBottomInset ? [.top, .horizontal] : .all)`
     (`:77`) replaces the unconditional `.ignoresSafeArea()`.
   - `TitheTests/RedesignObligationFlowPinTests.swift:197-217` — two new tests appended:
     `test_theThreePushesShareOneChromeModifier` and
     `test_theTabSurfaceConditionsItsBarAndItsSafeAreaForTheShell`, verbatim from the brief.

## Digest table (from `money-path-digest.sh`, run at HEAD `46204a7`)

| File | SHA-256 |
|---|---|
| `Tithe/Services/SettlementService.swift` | `0944ffbfb9d36e448dd4ef9d3d34e0db9160a3e331087ef1d2fe9e5d13041403` |
| `Tithe/Services/ConsequenceService.swift` | `311c2befd1f9530441b4d6a5807bee1980106ebba9a606c246e84c112a4f72b3` |
| `Tithe/Services/ConsequenceStore.swift` | `d5c8898d48f9671e5d20f827543ccbc9779734dd242c5fba12a1cae052d8e8ec` |
| `Tithe/Services/ObligationPolicy.swift` | `ff9851131895bd1b65f85d4b8a08e99a10770def0c64aa29013956ef3d246be0` |
| `Tithe/Services/ObligationSurface.swift` | `fb35f76b37f63d2617d19cba408f419eb5d82e145504c09750b22738e8bc2ff9` |
| `Tithe/Services/DonationService.swift` | `f67ef71e6d377a28d4d00352d7b4d724d22a1cb942eef9f6696c8a66d7912e14` |
| `Tithe/Services/LinkedAccountStore.swift` | `59c1e3eae09d169d38e6ce80e3df8874fd37ad0251783bddcb1163ab62cfb6e1` |
| `Tithe/Views/FitnessExitDecisionView.swift` | `9b164b1a6782df49cbbb23ab973a75ea7a9784be5314a6b60b3f5e0d2846f004` |
| `Tithe/Models/ConsequenceRecord.swift` | `6c6f50e7cb34e42d6607f61929aeb3b74a5da24a7736e4cc42c4cb7742fbaa6a` |

(Each 64 hex chars, verified with `printf '%s' <digest> | wc -c`. Files confirmed plain UTF-8, no
BOM, so `shasum` and `Data(String.utf8)` hash identical bytes.)

## TDD evidence

**RED** — wrote `MoneyPathDigestPinTests.swift` and appended the two new tests to
`RedesignObligationFlowPinTests.swift` before touching `RedesignPushChrome.swift` or
`TabSurfaceBlocks.swift`. Ran the five-class focused command; `MoneyPathDigestPinTests` passed
immediately (the digests already matched the untouched files — expected, since must-fix 23 pins
the CURRENT state, not a future one), and the two new obligation-flow tests failed as expected:

```
Test Case '-[TitheTests.RedesignObligationFlowPinTests test_theTabSurfaceConditionsItsBarAndItsSafeAreaForTheShell]' started.
.../RedesignObligationFlowPinTests.swift:214: error: ... XCTAssertTrue failed
.../RedesignObligationFlowPinTests.swift:215: error: ... XCTAssertTrue failed
.../RedesignObligationFlowPinTests.swift:216: error: ... XCTAssertTrue failed
.../RedesignObligationFlowPinTests.swift:217: error: ... XCTAssertTrue failed
Test Case '...test_theTabSurfaceConditionsItsBarAndItsSafeAreaForTheShell]' failed (0.268 seconds).
Test Case '-[TitheTests.RedesignObligationFlowPinTests test_theThreePushesShareOneChromeModifier]' started.
.../RedesignObligationFlowPinTests.swift:205: error: ... - RedesignFulfillFlow uses the shared push chrome
.../RedesignObligationFlowPinTests.swift:206: error: ... - RedesignFulfillFlow no longer hand-rolls the chrome
... (LedgerFlow, DebtSettleFlow same pattern)
Executed 48 tests, with 10 failures (0 unexpected)
```

(10 failures = 4 assertions in the surface test + 2 assertions × 3 files in the chrome test.)

**GREEN** — after writing `RedesignPushChrome.swift`, switching the three flows to
`.titheRedesignPush()`, and reshaping `TitheTabSurface`:

```
Executed 48 tests, with 0 failures (0 unexpected) in 0.068 (0.078) seconds
** TEST SUCCEEDED **
```

Command used both times:
```
xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination 'id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3" COMPILATION_CACHE_ENABLE_CACHING=NO \
  -only-testing:TitheTests/MoneyPathDigestPinTests -only-testing:TitheTests/RedesignObligationFlowPinTests \
  -only-testing:TitheTests/OtherTabsPinTests -only-testing:TitheTests/HomeCopyPinTests -only-testing:TitheTests/ObligationScreensPinTests
```

## The three mutants

- **(a)** Changed `// MARK: - ObligationState` to `// MARK: - ObligationStateX` in
  `Tithe/Services/ObligationPolicy.swift:3`. `MoneyPathDigestPinTests.test_everyMoneyPathFileMatchesItsPinnedDigest`
  died: `XCTAssertEqual failed: ("0f12f0d2...") is not equal to ("ff985113...")`. Restored the byte
  with an inverse edit; `git diff Tithe/Services/ObligationPolicy.swift` shows no diff.
- **(b)** Added a stray `.toolbar(.hidden, for: .tabBar)` back after `.titheRedesignPush()` in
  `RedesignFulfillFlow.swift`. `test_theThreePushesShareOneChromeModifier` died: `XCTAssertFalse
  failed - RedesignFulfillFlow no longer hand-rolls the chrome`. Reverted the line.
- **(c)** Dropped the `if showsTabBar { … }` wrapper in `TabSurfaceBlocks.swift` (tab bar rendered
  unconditionally again). `test_theTabSurfaceConditionsItsBarAndItsSafeAreaForTheShell` died on the
  `if showsTabBar {` assertion at `:216`. Reverted.

After all three reversions the full 48-test focused run was green again (`Executed 48 tests, with
0 failures`), and `git diff --stat` on the three mutated files showed only the intended feature
diff (zero residual diff on `ObligationPolicy.swift`).

## Fixture identity (six captures, before vs after)

Built the app at `46204a7` in a disposable worktree (`/private/tmp/tithe-p7-before`, removed after
with `git worktree remove --force`; its DerivedData also removed). Captured
`schedNormal, clarNormal, commNormal, fulfill, ledger, obDebtSettle` via `-titheScreen <node>`
(fresh install per launch, status bar 9:41 override, `sleep 6`, PNG screenshot) from that build
into `scratchpad/plan7/before/`, then built the current tree and captured the same six into
`scratchpad/plan7/after/`. `cmp` results:

| Node | Result |
|---|---|
| schedNormal | byte-identical |
| clarNormal | byte-identical |
| commNormal | byte-identical |
| fulfill | byte-identical |
| ledger | byte-identical |
| obDebtSettle | byte-identical |

All six `cmp -s` calls returned success (no output, exit 0).

## pbxproj handling

- `TitheTests/MoneyPathDigestPinTests.swift`: registered via `pbxadd.py` with anchor
  `RedesignObligationMappingTests.swift` (already 24-hex-id, the same anchor plan 6 used for its
  own new test files). Succeeded on the first try.
- `Tithe/Components/Redesign/RedesignPushChrome.swift`: the brief suggested anchoring on a
  24-hex-id file "in the same group" as `Components/Redesign`, and warned that
  `TitheAccessibilitySizeFallback.swift` (mnemonic id `RDSNAFFR`/`RDSNAFBF`) would be rejected.
  Checked: I confirmed the entire `Components/Redesign` PBXGroup (`RDSNGRP`, pbxproj:1956-1982)
  is hand-authored with mnemonic ids top to bottom — none of its ~24 members has a 24-hex id, so
  no literal anchor exists inside that physical group. `pbxadd.py`'s regex
  (`[0-9A-F]{24}`) only matches ids it (or a prior pbxadd.py run) generated itself, which live in
  `Screens/Redesign/Integration` (e.g. `RedesignObligationMapping.swift`, `RedesignFulfillFlow.swift`).
  I used anchor `RedesignObligationMapping.swift` (24-hex, thematically the closest shared
  Integration-seam helper) — this places `RedesignPushChrome.swift`'s **group-child** (Xcode
  navigator) entry inside the Integration group rather than visually beside its filesystem
  siblings in Components/Redesign, but its `PBXFileReference.path` is set correctly to
  `Tithe/Components/Redesign/RedesignPushChrome.swift` (verified with `grep -n RedesignPushChrome`
  on all four registered lines), so the file compiles from its real location and is a Sources
  build phase member — build and tests both confirm this (`SwiftCompile` ran, tests referencing
  `.titheRedesignPush()` passed). Flagging this as a minor navigator-cosmetics divergence from the
  brief's "same group" phrasing, not a build or path defect.

## Files changed

- `Tithe.xcodeproj/project.pbxproj` — two new file registrations (test + source)
- `Tithe/Components/Redesign/RedesignPushChrome.swift` — new
- `Tithe/Components/Redesign/TabSurfaceBlocks.swift` — `showsTabBar`/`respectsBottomInset`
- `Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift` — chrome call site
- `Tithe/Screens/Redesign/Integration/RedesignLedgerFlow.swift` — chrome call site
- `Tithe/Screens/Redesign/Integration/RedesignDebtSettleFlow.swift` — chrome call site
- `TitheTests/MoneyPathDigestPinTests.swift` — new
- `TitheTests/RedesignObligationFlowPinTests.swift` — two new tests appended
- `scratchpad/lane-tools/money-path-digest.sh` — new (gitignored, not committed, consistent with
  every other lane-tools script)
- `scratchpad/plan7/before/*.png`, `scratchpad/plan7/after/*.png` — fixture captures (gitignored,
  not committed)

## Self-review

- Confirmed no money-path file (the nine pinned paths, or any Dwolla/Plaid/StoreKit/settlement
  logic) was touched — `git diff --stat` on the commit shows only the eight files above.
- Confirmed the digest pin's SOURCE (`RedesignSourceScan.sourceFile`, plain `String(contentsOf:
  encoding: .utf8)`) and the shell script (`shasum -a 256`) hash identical bytes: files are UTF-8,
  no BOM, and `RedesignSourceScan` performs no transformation before `Data(source.utf8)`.
- Confirmed every existing `TitheTabSurface(activeTab:) { … }` call site (four screens) compiles
  unchanged with the two new defaulted parameters inserted between `activeTab` and `content` —
  all four use the `activeTab:` label plus a trailing closure, so argument order doesn't matter.
- Confirmed the `LedgerFlow` chrome modifier stayed on the inner `LedgerScreen`, not the outer
  `Group`, per the brief's placement note, and that the existing `:54` comment explaining why is
  intact.
- Ran the five-class focused suite three times (RED, GREEN, and after all three mutants were
  reverted) — 48/48 green on the last two runs.
- Did not run the full suite or a ship check, per the brief's explicit instruction.
- Did not touch `.planning/STATUS.md`'s test floor (currently 2207 for the redesign lane); this
  task added 3 net-new tests (`MoneyPathDigestPinTests` ×1, `RedesignObligationFlowPinTests` ×2),
  but the brief's Step 6 only asked for the one commit and explicitly said "no full suite, no ship
  check" — floor bumps in this repo's history are their own separate `chore(gate)` commits tied to
  a real `xcresulttool` count, which is out of scope here.
- pbxadd.py anchor choice for `RedesignPushChrome.swift` is a judgment call (see "pbxproj
  handling" above) — flagging for the founder/controller in case the Integration-group placement
  in Xcode's navigator is undesirable; a follow-up could re-anchor it to a mnemonic-id sibling by
  hand-editing the four lines if that matters.

## Concerns

- None blocking. The one open item is the pbxproj group-placement judgment call above — purely
  cosmetic (Xcode navigator grouping), verified not to affect compilation, Sources membership, or
  test results.
