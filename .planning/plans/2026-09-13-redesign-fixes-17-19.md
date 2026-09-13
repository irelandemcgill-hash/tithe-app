# Redesign Part 2, fix plan: must-fix 17 (the L9 refresh race) and 19 (the empty record sliver)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** On the flagged build, Home re-resolves its obligation state once the money gate's record
lands (must-fix 17), and no Home surface draws the reclaimed record's label over an empty figure
(must-fix 19).

**Architecture:** Two wiring fixes inside the existing seams. (17) `HomeView` observes the
consequence service's phase under the flag and refreshes when it becomes `.confirmed`, the
assignment that follows the record's append (`Tithe/Services/ConsequenceService.swift:204-206`,
`:147`); the decision is a pure predicate on `RedesignTerminalFlow` beside `autoReturnsToIdle`.
(19) One predicate on `RedesignHomeContent` says whether a reclaimed record exists, and the four
sites that draw it gate on it; fixtures carry values, so the fixture route is byte-identical.

**Tech Stack:** SwiftUI, XCTest, the house source-scan pins (`TitheTests/RedesignSourceScan.swift`).

**Spec:** `.planning/redesign/2026-09-07-integration-design.md` (approach C); the findings
`.planning/redesign/part2-live-walks-2026-09-13.md` W1 and W3; must-fix 17 and 19 in
`.planning/redesign/must-fix-before-c7.md`; plan 5's ruling L9 (`plans/2026-09-12-redesign-
session-loop.md`) and plan 4's ruling H4 (an empty string is an absent module).

## Gap Audit (abbreviated: a fix plan over two audited gaps)

| # | flow step | what exists (cite) | gap | severity | owner |
|---|---|---|---|---|---|
| G1 | money gate → Home | `confirmTitheAndExit` fires `trigger` in an unawaited `Task` (`SessionService.swift:610-618`), sets `.earlyExit` (`:643`); L9 auto-return + refresh in `handlePhaseChange` (`HomeView.swift:1494-1505`); `acknowledge` (`ConsequenceConfirmationView.swift:176-184`) finds idle, no refresh | Home refreshes before the record exists and never again until foreground (W1) | blocks | T1 |
| G2 | the record sliver | `RedesignHomeScreen.showsRecord` state-only (`HomeScreen.swift:230-232`); `reclaimedRecordCard` draws the label unguarded (`:702-710`); `HomeIdleScreen.recordSheet` (`:160-190`) and `HomeCommitFlowScreens` `recordSheet` (`:204-230`, shared by `HomeSoonScreen` and `HomeReclaimedScreen`) draw `reclaimedValueLabel` unguarded | a label over a blank figure (W3; Do NOT #8; H4) | degrades | T2 |

No new async work, no new screen; the sequence is the plan 5 §2.1 diagram with one added arrow
(`ConsequenceService → HomeView: consequencePhase = .confirmed → refresh()`).

## Global Constraints

1. **Money-path hard gate.** `SessionService`, `ConsequenceService`, `SettlementService`,
   `ConsequenceConfirmationView` are read, not changed. The fix observes a published phase; it
   calls nothing on the rail.
2. **No Release behaviour change.** Every new line in `HomeView` sits under `#if REDESIGN_ENABLED`
   with a bare `#else`; the screens' new guards are on a predicate whose fixture inputs are
   non-empty, so `-titheScreen <node>` captures stay byte-identical (`cmp`) for `homeIdle`,
   `homeSoon`, `homeReclaimed`, `obOutstanding`, `obVerified`, `obPending`.
3. **Copy is FINAL.** No string changes.
4. **Tests.** Named mutants per pin; the two focused test classes run per task; the full suite,
   the floor bump from 2181 (xcresulttool) and the ship check (defaults, after `xcrun simctl
   shutdown all` and `xcrun simctl erase` of the default `iPhone 17`) run once in Task 3.
5. **Build environment.** `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`;
   focused tests: `xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination
   'id=21BBED78-8619-4DEC-863D-BC0822AC0764' -derivedDataPath
   "$HOME/Library/Developer/Xcode/DerivedData/tithe-redesign-p3" COMPILATION_CACHE_ENABLE_CACHING=NO
   -only-testing:TitheTests/<Class> 2>&1 | grep -E "Test Case|Executed|error:|\*\*" | tail -30`.
   If the runner hangs after the build (no test output for five minutes), `xcrun simctl shutdown
   all`, `xcrun simctl erase 21BBED78-8619-4DEC-863D-BC0822AC0764`, rerun (plan 5 ledger S9).
6. **Restricted git.** No push, reset, checkout of paths, stash or clean. Reverts by inverse edit
   only. Commits end with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.

## Rulings

- **X1 — Observe, do not reorder.** The rail keeps its unawaited `Task` and its phase order; Home
  reacts to `consequencePhase == .confirmed`, the first published moment after the append. The L9
  auto-return stays (it still covers the kill-and-relaunch edge, plan 5 G17).
- **X2 — The sliver's module is the figure block, the sheet stays.** On the Commit Flow variants
  the record sheet is Act II's ground; with no record its figure and comparison are omitted and
  the sheet keeps its handle and height. On the standard screen the whole card is omitted (it IS
  the module).

## File structure

| file | change |
|---|---|
| `Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift` | `static func refreshesHome(consequencePhase:) -> Bool` |
| `Tithe/Screens/Home/HomeView.swift` | under the flag: `@EnvironmentObject var consequenceService: ConsequenceService` (TitheApp injects it at the root, `TitheApp.swift:624`); `.onChange(of: consequenceService.consequencePhase)` → `refresh()` when the predicate says so; both with a bare `#else` |
| `Tithe/Screens/Redesign/RedesignHomeContent.swift` | `var hasReclaimedRecord: Bool`; `static func showsReclaimedBlock(value:) -> Bool` |
| `Tithe/Screens/Redesign/HomeScreen.swift:230-232` | `showsRecord` also requires `content.hasReclaimedRecord` |
| `Tithe/Screens/Redesign/HomeIdleScreen.swift:160-190`, `HomeCommitFlowScreens.swift:204-230` | the figure block inside `if RedesignHomeContent.showsReclaimedBlock(value: reclaimedValueLabel)` |
| `TitheTests/RedesignSessionLoopFlowPinTests.swift` | predicate test; source pin for the two Home sites |
| `TitheTests/RedesignHomeFlowPinTests.swift:49-60` | flag-site count 9 → 11 |
| `TitheTests/RedesignHomeMappingTests.swift` | `hasReclaimedRecord` / `showsReclaimedBlock` tests; source pin for the four sites |
| `scripts/ship-check.sh`, `scripts/ship-check-history.md` | floor bump (Task 3) |
| `.planning/redesign/must-fix-before-c7.md`, `STATUS.md`, `.continue-here.md` | 17 and 19 closed with commits; stamps (Task 3) |

### Task 1: Home refreshes when the consequence is confirmed (must-fix 17)

**Files:** Modify `Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift` (beside
`autoReturnsToIdle`, `:56-59`), `Tithe/Screens/Home/HomeView.swift` (the environment objects
block `:101-108` and the `.onChange` chain `:716-732`), `TitheTests/RedesignSessionLoopFlowPinTests.swift`,
`TitheTests/RedesignHomeFlowPinTests.swift:49-60`.

**Interfaces.** Produces `RedesignTerminalFlow.refreshesHome(consequencePhase: ConsequencePhase) -> Bool`.

- [ ] **Step 1: Write the failing tests** in `RedesignSessionLoopFlowPinTests`:

```swift
func test_homeRefreshesExactlyWhenTheConsequenceIsConfirmed() {
    XCTAssertTrue(RedesignTerminalFlow.refreshesHome(consequencePhase: .confirmed(.owed)))
    XCTAssertTrue(RedesignTerminalFlow.refreshesHome(consequencePhase: .confirmed(.completed)))
    XCTAssertFalse(RedesignTerminalFlow.refreshesHome(consequencePhase: .idle))
    XCTAssertFalse(RedesignTerminalFlow.refreshesHome(consequencePhase: .executing))
    XCTAssertFalse(RedesignTerminalFlow.refreshesHome(consequencePhase: .awaitingDonation))
    XCTAssertFalse(RedesignTerminalFlow.refreshesHome(consequencePhase: .confirmingSavings))
}

func test_homeObservesTheConsequencePhaseUnderTheFlagOnly() throws {
    let source = try RedesignSourceScan.sourceFile("Tithe/Screens/Home/HomeView.swift")
    let code = RedesignSourceScan.codeOnly(source)
    XCTAssertTrue(code.contains(".onChange(of: consequenceService.consequencePhase)"), "Home observes the published phase")
    XCTAssertTrue(code.contains("RedesignTerminalFlow.refreshesHome(consequencePhase:"), "the decision is the predicate, not an inline case")
    // Both sites live inside a flag block: the declaration and the observer each sit between an
    // `#if REDESIGN_ENABLED` and its `#else`.
    for needle in ["@EnvironmentObject var consequenceService: ConsequenceService", ".onChange(of: consequenceService.consequencePhase)"] {
        let idx = code.range(of: needle)!.lowerBound
        let before = code[..<idx]
        let lastIf = before.range(of: "#if REDESIGN_ENABLED", options: .backwards)!.lowerBound
        let lastEnd = before.range(of: "#endif", options: .backwards)?.lowerBound ?? before.startIndex
        XCTAssertTrue(lastIf > lastEnd, "\(needle) sits inside a REDESIGN_ENABLED block")
    }
}
```

  and change the count in `RedesignHomeFlowPinTests.test_homeViewFlagSitesEachCarryAReleaseBranch`
  from 9 to 11 with the comment "Fix plan 17/19: the consequence-service environment object and
  its observer."

- [ ] **Step 2: Run them, expect FAIL** (`-only-testing:TitheTests/RedesignSessionLoopFlowPinTests
  -only-testing:TitheTests/RedesignHomeFlowPinTests`): "no member 'refreshesHome'" and the count 9.
- [ ] **Step 3: Implement.** In `RedesignTerminalFlow`:

```swift
/// Must-fix 17 (the L9 refresh race): the money gate's record is appended inside the trigger's
/// unawaited task (`SessionService.swift:610-618`, `ConsequenceService.swift:191-206`), after
/// Home's auto-return and its terminal refresh have run. `.confirmed` is the first published
/// moment after the append, so Home refreshes on it and shows the obligation behind cover 5.
static func refreshesHome(consequencePhase: ConsequencePhase) -> Bool {
    if case .confirmed = consequencePhase { return true }
    return false
}
```

  In `HomeView`, after `@EnvironmentObject var settlementService: SettlementService` (`:106`):

```swift
#if REDESIGN_ENABLED
/// Must-fix 17: the consequence phase is the one signal that follows the record's append.
@EnvironmentObject var consequenceService: ConsequenceService
#else
// Release: the shipped receipt's Done refreshes after the append; nothing to observe.
#endif
```

  and in the `.onChange` chain after the `sessionService.phase` observer (`:728-730`):

```swift
#if REDESIGN_ENABLED
.onChange(of: consequenceService.consequencePhase) { _, newPhase in
    if RedesignTerminalFlow.refreshesHome(consequencePhase: newPhase) { refresh() }
}
#else
#endif
```

  Check every place a `HomeView` is constructed for the environment object: `TitheApp.swift:550`
  sits under the root's `.environmentObject(consequenceService)` (`:624`); grep `HomeView(` in
  `Tithe/` and `TitheTests/` and report any other site in your report (there were none on
  2026-09-13).
- [ ] **Step 4: Run the two classes, expect PASS.** Then a Debug build of the app (the `build`
  action, same destination and DerivedData) succeeds.
- [ ] **Step 5: Mutants**, each must fail exactly its test, restored by inverse edit: (a)
  `refreshesHome` returns `false` for `.confirmed` (the predicate test); (b) move the observer
  outside the `#if` block (the source pin, and `RedesignFlagPinTests` if run).
- [ ] **Step 6: Commit** `fix(redesign): Home refreshes when the consequence is confirmed (must-fix 17, the L9 refresh race)`.

The end-to-end walk (money gate → cover 5 → Done → `obOutstanding` on the flagged Home) is the
controller's, on the simulator, after this task.

### Task 2: The record sliver disappears with no record (must-fix 19)

**Files:** Modify `Tithe/Screens/Redesign/RedesignHomeContent.swift`, `Tithe/Screens/Redesign/HomeScreen.swift:230-232`,
`Tithe/Screens/Redesign/HomeIdleScreen.swift:160-190`, `Tithe/Screens/Redesign/HomeCommitFlowScreens.swift:204-230`,
`TitheTests/RedesignHomeMappingTests.swift`.

**Interfaces.** Produces `RedesignHomeContent.hasReclaimedRecord: Bool` and
`RedesignHomeContent.showsReclaimedBlock(value: String) -> Bool`.

- [ ] **Step 1: Write the failing tests** in `RedesignHomeMappingTests`:

```swift
func test_theReclaimedRecordIsAbsentWhenTheLabelIsEmpty() {
    XCTAssertFalse(RedesignHomeMapping.content(.init()).hasReclaimedRecord, "no history → no record module")
    XCTAssertTrue(RedesignHomeMapping.content(.init(reclaimedThisMonth: "2h 30m")).hasReclaimedRecord)
    XCTAssertFalse(RedesignHomeContent.showsReclaimedBlock(value: ""))
    XCTAssertTrue(RedesignHomeContent.showsReclaimedBlock(value: "42h 18m"))
}

func test_everyRecordSiteGatesOnTheRecordPredicate() throws {
    let home = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift"))
    XCTAssertTrue(home.contains("&& content.hasReclaimedRecord"), "the standard screen's showsRecord requires a record")
    for path in ["Tithe/Screens/Redesign/HomeIdleScreen.swift", "Tithe/Screens/Redesign/HomeCommitFlowScreens.swift"] {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
        XCTAssertTrue(code.contains("if RedesignHomeContent.showsReclaimedBlock(value: reclaimedValueLabel)"), "\(path) gates its figure block")
    }
}
```

- [ ] **Step 2: Run, expect FAIL** (`-only-testing:TitheTests/RedesignHomeMappingTests`): no member
  `hasReclaimedRecord`.
- [ ] **Step 3: Implement.** `RedesignHomeContent`:

```swift
/// Must-fix 19 (plan 4's H4 made real): an empty reclaimed label is an absent module. The
/// standard screen omits its record card; the Commit Flow sheets omit the figure block.
var hasReclaimedRecord: Bool { Self.showsReclaimedBlock(value: reclaimedThisMonthLabel) }
static func showsReclaimedBlock(value: String) -> Bool { !value.isEmpty }
```

  `HomeScreen.swift:230-232`: `state != .shieldFailure && state != .empty && state != .unreadable
  && content.hasReclaimedRecord` (keep the three states on the first line so
  `HomeScreensPinTests`' 200-character window still sees them). `HomeIdleScreen.recordSheet` and
  the `HomeCommitFlowScreens` `recordSheet`: wrap the inner `VStack` that holds `TitheHeroFigure`
  and the comparison `Text` in `if RedesignHomeContent.showsReclaimedBlock(value:
  reclaimedValueLabel) { … }`; the capsule handle, the paddings, the sheet frame and background
  stay as they are (ruling X2).
- [ ] **Step 4: Run, expect PASS**; then `HomeScreensPinTests`, `RedesignHomeFlowPinTests`,
  `NodePairIdentityPinTests`, `RedesignHomeStateTests` still pass. Fixture identity: build the app,
  fresh install on `tithe-p3-sim`, `-titheScreen homeIdle`, `homeSoon`, `obVerified` before (HEAD
  of Task 1) and after, `xcrun simctl io <udid> screenshot`, `cmp` byte-identical each; record the
  three results in your report. Live check: `SIMCTL_CHILD_TITHE_OBLIGATION_STATE=verified` on a
  fresh install shows no "reclaimed this month" card; screenshot filed as
  `scratchpad/walks-2026-09-13/obVerified-live-fixed.png`.
- [ ] **Step 5: Mutants**: (a) `showsReclaimedBlock` returns `true` for "" (the predicate test);
  (b) drop `&& content.hasReclaimedRecord` (the source pin). Restore by inverse edit.
- [ ] **Step 6: Commit** `fix(redesign): the reclaimed record module disappears with no record (must-fix 19)`.

### Task 3: Suite, floor, ship check, registers

**Files:** `scripts/ship-check.sh` (`MIN_IOS_TESTS`), `scripts/ship-check-history.md`,
`.planning/redesign/must-fix-before-c7.md` (17 and 19), `.planning/STATUS.md`, `.planning/.continue-here.md`.

- [ ] **Step 1: Full suite** on `tithe-p3-sim` after `xcrun simctl erase` of it (plan 5 S9):
  `xcodebuild test … -resultBundlePath <scratch>/fix1719.xcresult`; `xcrun xcresulttool get
  test-results summary --path <scratch>/fix1719.xcresult`; record total, passed, skipped, failed
  (failed must be 0).
- [ ] **Step 2: Floor.** `MIN_IOS_TESTS` 2181 → the measured total; append the history line with
  the arithmetic (2181 + the tests Tasks 1 and 2 added = total).
- [ ] **Step 3: Ship check.** `xcrun simctl shutdown all`; `xcrun simctl erase EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`
  (the default `iPhone 17`); `bash scripts/ship-check.sh` with defaults; PASS recorded with the
  log path.
- [ ] **Step 4: Registers.** Must-fix 17 and 19: prefix `**DONE (commit <sha>).**` and one line on
  the fix; STATUS: the Tests row's redesign floor, a one-line "what changed" note under the
  2026-09-13 stamp; `.continue-here.md` first block: the two fixes landed, next is plan 6 Task 0.
- [ ] **Step 5: Commit** `chore(gate): iOS floor 2181 -> <total> (fix plan 17/19); registers`.

## Self-review

- G1 → Task 1, G2 → Task 2; every step carries its code and its command.
- No money-path file changes; the observer reads a `@Published` value.
- Release unchanged: two flag sites with bare `#else`; the predicate's fixture inputs are non-empty.
- Types: `RedesignTerminalFlow.refreshesHome(consequencePhase:)` (Task 1) and
  `RedesignHomeContent.showsReclaimedBlock(value:)` / `hasReclaimedRecord` (Task 2) are named
  identically in code, tests and pins.
