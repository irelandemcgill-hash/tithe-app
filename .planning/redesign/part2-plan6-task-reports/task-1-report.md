# Task 1 report — Mapping, parameters, mapping tests

Branch `redesign-2026-09`, base commit `ccdecc930af314c845fff19c6f5df90b3b83b026` (clean at start).

## What was implemented

### New files

- `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift` — pure static mapping,
  `enum RedesignObligationMapping`:
  - `LedgerInputs` struct and `ledgerRows(_:)` — flattens `LedgerView.groupByDate(records).flatMap(\.1)`.
  - `ledgerLabel(record:destinationName:charityName:)` — money via `LedgerNarrative.formatDollars` +
    " to " + destination/charity fallback; fitness via `LedgerNarrative.movementPhrase`.
  - `ledgerStatus(record:now:)` — fitness (`method == .wellbeing`) branches on `settledAt`/`outcome`
    directly ("Settled"/"Completed"/"Carried"); money switches on `ObligationPolicy.state(of:now:)`
    into the six shipped words, `isPending` true only for `.pendingWitness`.
  - `ledgerNote(record:now:locale:)` — "Opened " + `RelativeDateTimeFormatter` under 24h, else
    `Date.FormatStyle().month(.abbreviated).day()`.
  - `fulfillLinkState(hasDestination:)`, `fulfillRows(linkState:amount:source:destination:)`.
  - `attestVisible(capability:)` — `capability != nil && capability != .available`, the shipped rule
    at `Tithe/Screens/Home/HomeView.swift:924` (`capability.flatMap { $0 == .available ? nil : $0 }`
    gating `secondaryTitle`).
  - `carriedEyebrow(days:)`, `carriedWindowLabel(days:)` (delegates to `CopyBank.Home.carriedDaysLabel`).
  - `debtValues(debt:titheAmount:)` — `LedgerNarrative.movementPhrase(goalType: debt.goalType, amount: debt.remainingDeficit)`
    and `LedgerNarrative.formatDollars(titheAmount)`.
- `TitheTests/RedesignObligationMappingTests.swift` — the brief's nine tests verbatim, with the
  `record(...)` helper adapted to `ConsequenceRecord`'s real memberwise-init labels (they matched
  the brief's helper exactly; only the call to `ConsequenceRecord(...)` needed writing out).

### `Tithe/Screens/Redesign/ObligationScreens.swift`

- `ObLapsedScreen`: added `var showsBack: Bool = true` (`:48`); `body` now calls
  `TitheSessionChrome(showBack: showsBack, backAction: backAction)` (`:96`).
- `ObDebtSettleScreen`: added `enum Choice: Int, CaseIterable { case carryForward = 0, giveInstead = 1; init(cardIndex:) }`
  (`:162-169`, same shape as `FitnessExitScreen.Choice`); `var eyebrow: String = Copy.eyebrow`
  replaces the hardcoded `Copy.eyebrow` read in the `TitheMicroLabel`; `continueAction` retyped
  `() -> Void` → `(Choice) -> Void = { _ in }` (`:172`); added `@State private var selected = 0`
  (`:175`); the deck now reports `onSettle: { selected = $0 }` (`:204`, exact `FitnessExitScreen`
  precedent at `SessionExitScreens.swift:297-298`); the CTA now calls
  `{ continueAction(Choice(cardIndex: selected)) }` (`:209`).
- `FulfillScreen`: added `var rows: [TitheMoveRows.Row]? = nil` (`:311`) — `TitheMoveRows(rows ?? Copy.rows(for: linkState, amount: amount))`
  (`:369`); added `var attestVisible: Bool = true` (`:320`) — the quiet "Confirm on my word" link
  is now wrapped `if attestVisible { TitheQuietLink(...) }` (`:384-386`).
- No changes to `LedgerScreen` or `RedesignLedgerRow` — the brief's interfaces only touched the
  first three screens' parameters.

### `Tithe/Screens/Redesign/RedesignHomeContent.swift`

- Added `let carriedWindowLabel: String` (memberwise struct — required at every construction site)
  immediately after `carriedRemainingLabel`.

### Construction sites updated for the new required field

Found via `grep -rn "RedesignHomeContent("` (three sites, confirmed exhaustive):

1. `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift` — `Sources` gained
   `var carriedWindowLabel: String?` (default `nil`) and the matching `init` parameter;
   `content(_:)` passes `carriedWindowLabel: s.carriedWindowLabel ?? ""`.
2. `Tithe/Debug/ScreenFixtures.swift` — new `static let carriedWindowLabel = "carried 10 days"`;
   `homeContent(for:)` passes `carriedWindowLabel: carriedWindowLabel`.
3. `Tithe/Debug/HomeSeed.swift` — `withReclaimedMonth(_:_:)` passes `carriedWindowLabel: c.carriedWindowLabel`
   (copies through unchanged, same pattern as its other pass-through fields).

`RedesignHomeMappingTests.fullSources()` was NOT modified — it constructs `Sources` with keyword
arguments that skip the new (defaulted) `carriedWindowLabel`, which Swift permits since it sits
between two provided arguments (`carriedRemaining:` then `boundHabitsLeft:`) and carries a default;
order among *provided* arguments is unchanged. Verified green without editing that test.

### `Tithe/Screens/Redesign/HomeScreen.swift`

- `:677` (was) `Text(Copy.carriedTenDays)` → `Text(content.carriedWindowLabel)`.
- Deleted the now-unreferenced `static let carriedTenDays = "carried 10 days"` constant (was `:799`)
  after confirming with `grep -rn carriedTenDays Tithe TitheTests` that nothing else cited it.

### `TitheTests/ObligationScreensPinTests.swift`, `TitheTests/NodePairIdentityPinTests.swift`

Not modified. Neither file constructs `ObLapsedScreen`/`ObDebtSettleScreen`/`FulfillScreen`/
`RedesignHomeContent` directly, and none of their assertions (copy pins, the `gutter: .standard`
count-of-1 / `gutter: .dense` count-of-3 source-scan, `TitheMoveRows` geometry, the banned-symbol
scan) are sensitive to the new optional/defaulted parameters or the new `Choice` enum. Both suites
run green unmodified (13 + 3 tests, see below) — the brief listed them as "Modify ... (defaults)"
but no default actually needed to change to keep them passing.

### `Tithe.xcodeproj/project.pbxproj`

Registered with `scratchpad/lane-tools/pbxadd.py`, cloning anchors (each first confirmed to have
exactly 4 lines):

```
python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj \
  LinkFailureCopyTests.swift TitheTests/RedesignObligationMappingTests.swift \
  RedesignSessionLoopMapping.swift Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift
```
Output: `registered RedesignObligationMappingTests.swift (anchor LinkFailureCopyTests.swift)` /
`registered RedesignObligationMapping.swift (anchor RedesignSessionLoopMapping.swift)`. Verified
by `grep -n RedesignObligationMapping Tithe.xcodeproj/project.pbxproj` — 8 lines total (build,
ref, group-child, Sources ×2 files), fresh 24-hex ids, mapping file's `path` correctly rewritten
to `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift` under the `Integration/`
group (mirroring `RedesignSessionLoopMapping.swift`'s own SOURCE_ROOT-relative form).

## TDD evidence

**RED** (mapping file temporarily replaced with a stub, tests left untouched):
```
xcodebuild test ... -only-testing:TitheTests/RedesignObligationMappingTests
```
```
.../RedesignObligationMappingTests.swift:37:20: error: cannot find 'RedesignObligationMapping' in scope
... (29 more cannot-find/contextual-type errors across every test method)
** TEST FAILED **
```
Restored the real mapping file (`diff` against the pre-mutation copy showed no difference — clean
restore).

**GREEN** (full focused command from the brief):
```
xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination 'id=21BBED78-8619-4DEC-863D-BC0822AC0764' \
  -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3" COMPILATION_CACHE_ENABLE_CACHING=NO \
  -only-testing:TitheTests/RedesignObligationMappingTests -only-testing:TitheTests/ObligationScreensPinTests \
  -only-testing:TitheTests/NodePairIdentityPinTests -only-testing:TitheTests/RedesignHomeMappingTests \
  -only-testing:TitheTests/HomeScreensPinTests
```
```
Test Suite 'HomeScreensPinTests' passed — Executed 14 tests, with 0 failures
Test Suite 'NodePairIdentityPinTests' passed — Executed 3 tests, with 0 failures
Test Suite 'ObligationScreensPinTests' passed — Executed 13 tests, with 0 failures
Test Suite 'RedesignHomeMappingTests' passed — Executed 20 tests, with 0 failures
Test Suite 'RedesignObligationMappingTests' passed — Executed 9 tests, with 0 failures
Executed 59 tests, with 0 failures (0 unexpected)
** TEST SUCCEEDED **
```
Also built the app standalone (`xcodebuild build`, same destination/derivedDataPath) —
`** BUILD SUCCEEDED **`.

## The five named mutants

Each applied to the working tree, the focused `RedesignObligationMappingTests` run, the failure(s)
recorded, then restored by inverse edit and re-verified with `diff` against the pre-mutation copy
before moving to the next mutant. Final restore re-verified against the intended file content and
the full 59-test suite re-run green (see above).

| # | Mutant | Failing test(s) |
|---|--------|------------------|
| (a) | `ledgerStatus` returns `("Verified", false)` for `.attested` instead of `("On your word", false)` | `test_ledgerRowsReproduceTheFiveFixtureRowsInTheShippedOrder` (only) |
| (b) | `ledgerNote` drops the `"Opened "` prefix | `test_ledgerRowsReproduceTheFiveFixtureRowsInTheShippedOrder` **and** `test_theNoteIsRelativeUnderADayAndADateOtherwise` — both assert the literal "Opened ..." string, so both catch it; noted as broader-than-brief-implied but still a clean red/green catch, not a false pass |
| (c) | `attestVisible` forced to `capability != .available \|\| true` (always `true`) | `test_attestIsVisibleOnlyWhereTheWitnessCannotOperate` (only) |
| (d) | `ObDebtSettleScreen.Choice.init(cardIndex:)` forced to `self = .carryForward` unconditionally | `test_theChoiceMirrorsTheDeckOrder` (only) |
| (e) | `carriedWindowLabel` reimplemented as `"carried \(days) days"` (always plural, bypassing `CopyBank.Home.carriedDaysLabel`) | `test_carriedLabelsGeneraliseTheFixtureTen` (only) |

Mutant (b) is the one deviation from "exactly its test" — the ledger fixture's row 1 note
("Opened 2 hours ago") is itself inside the under-24h relative branch, so dropping the prefix
necessarily also breaks the ledger-rows integration test. Both are the correct catches for the
mutation; no test passed that should have failed.

## Fixture identity — five nodes, before/after

Built "before" from a disposable worktree at the pre-edit commit (`git worktree add
/private/tmp/tithe-before-ccdecc9 ccdecc9`, kept separate `-derivedDataPath
tithe-redesign-p3-before` so the main working tree's build was untouched), then built "after" from
the working tree with all edits applied (`-derivedDataPath tithe-redesign-p3`). Both builds
`** BUILD SUCCEEDED **`. For each of the five nodes: fresh install (`simctl uninstall` +
`simctl install`), status bar pinned (`9:41`, 4 bars, charged 100%), `simctl launch
--terminate-running-process com.takeyourtithe.tithe --args -titheScreen <node>`, `sleep 6`,
`simctl io screenshot`. Captures under `scratchpad/plan6/` (gitignored):

| Node | `cmp` result |
|------|----|
| `obLapsed` | **IDENTICAL** |
| `obDebtSettle` | **IDENTICAL** |
| `fulfill` | **IDENTICAL** |
| `ledger` | **IDENTICAL** |
| `obDayTen` | **IDENTICAL** |

All five before/after PNG pairs are byte-identical (`cmp` exits 0, no output) — the new optional
parameters (`showsBack`, `eyebrow`, `rows`, `attestVisible`) all default to the values the fixture
route already exercised, and `ScreenFixtures.carriedWindowLabel` reproduces the literal
`"carried 10 days"` `obDayTen`'s alert card showed before the `Copy.carriedTenDays` constant was
removed.

Worktree cleaned up afterward: `git worktree remove /private/tmp/tithe-before-ccdecc9 --force`;
`git worktree list` confirms only the pre-existing worktrees remain, and the main repo's `git
status`/`git log -1` show it never left `redesign-2026-09` / `ccdecc9` as a base.

## Files changed

```
 Tithe.xcodeproj/project.pbxproj                                  |  8 ++++
 Tithe/Debug/HomeSeed.swift                                       |  1 +
 Tithe/Debug/ScreenFixtures.swift                                 |  5 +++
 Tithe/Screens/Redesign/HomeScreen.swift                          |  3 +-
 Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift     |  7 +++-
 Tithe/Screens/Redesign/ObligationScreens.swift                   | 43 ++++++++++++++++----
 Tithe/Screens/Redesign/RedesignHomeContent.swift                 |  4 ++
 Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift | new file
 TitheTests/RedesignObligationMappingTests.swift                  | new file
```

## Self-review

- Re-read the diff on `ObligationScreens.swift` in full after editing (`git diff`) — confirmed the
  `Choice` enum, `selected` state, and CTA closure match `FitnessExitScreen`'s exact precedent
  (`SessionExitScreens.swift:271-303`), not a fresh invention.
- Confirmed the phase-7 boundary pin still passes with the new code present:
  `ObligationScreensPinTests.testPhase7NeverTouchesTheMoneyPathOrTheObligationEngine` scans
  `ObligationScreens.swift` and `ObligationContentBlocks.swift` for `Dwolla, Plaid, StoreKit,
  SettlementService, ConsequenceService, ObligationService, ObligationStore, LinkedAccountStore,
  TransferService, SessionService, SessionPhase, HomeStateResolver, CopyBank` — none of those
  appear in my edits to that file. `RedesignObligationMapping.swift` (which DOES reference
  `ObligationPolicy`, `ConsequenceRecord`, `WitnessCapability`, `CopyBank`, `FitnessDebt`,
  `LedgerNarrative`, `LedgerView`) lives outside the two scanned files by design — same seam
  `RedesignHomeMapping`/`RedesignSessionLoopMapping` already established.
- Verified `RedesignHomeContent(` has exactly three construction sites (`grep -rln`) and all three
  were updated; re-ran `RedesignHomeMappingTests` and `HomeScreensPinTests` green without touching
  either test file.
- Verified `carriedTenDays` had zero remaining references before deleting the constant.
- Confirmed `TitheSwipeDeck(cards:onSettle:)` compiles as a keyword call skipping the defaulted
  `index` parameter — matched against the only existing precedent
  (`SessionExitScreens.swift:297-298`) rather than assumed.
- Every mutant restore was diffed byte-for-byte against a pre-mutation copy before moving on, and
  the final state was diffed against the originally-written file to confirm no residue.
- `git worktree` was used instead of `git stash` for the before/after build (stash was blocked by
  the session's own auto-mode classifier); the main working tree's `git status`/`HEAD` were
  re-checked after removing the worktree to confirm no side effects.

## Concerns

- Mutant (b) catches two tests instead of one, for the structural reason given above (the fixture
  row under test is itself in the under-24h relative-note branch). Flagging per the report format's
  request to record all five mutants' actual failing-test sets, not silently narrowing the claim.
- `ObligationScreensPinTests.swift` / `NodePairIdentityPinTests.swift` were left unmodified per my
  reading that "(defaults)" in the brief's file list meant "verify defaults keep these passing,"
  not "edit them" — both pass unmodified. If the brief intended an actual edit to those files
  (e.g., a new pin exercising `Choice`, `showsBack`, `rows`, or `attestVisible` directly), that
  was not added; the new mapping's own test file (`RedesignObligationMappingTests`) is the only
  place `ObDebtSettleScreen.Choice` is exercised.
- FD-6 (whether "Give instead" may route a Future Tithe to a cause) remains unanswered by this
  task, as instructed — `continueAction(Choice)` is wired to fire a callback with the chosen case
  and nothing routes.
