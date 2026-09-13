# Task 2 report — The seams, the seeds, the captures

Branch `redesign-2026-09`, base commit `ded202c` (clean at start).

> **Copy refreshed 2026-09-13 (plan 6 final-review fix wave).** This file is a byte-for-byte copy
> of `.superpowers/sdd/2026-09-13-redesign-obligation/task-2-report.md` as of the final-review fix
> commit, which appended a "Final fix wave" section at the end covering the seven final-review
> items (live scroll viewport, bounce, fulfill working label, day count, stale comment, ledger
> flash, citations). Everything above this note is unchanged from the original Task 2 report.

## What was implemented

### New files

- `Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift` — `RedesignFulfillFlow: View`.
  `@EnvironmentObject settlementService, authService`, `@Environment(\.dismiss)`. `body` builds
  `linkState`/`amount` once, renders `FulfillScreen` with `rows` from
  `RedesignObligationMapping.fulfillRows(...)` using `LinkedAccountStore().load()` /
  `.loadDestination()` mapped through `RedesignObligationMapping.accountLabel(institution:type:)`
  (ruling R-b — not `.displayName`), `attestVisible` from `RedesignObligationMapping.attestVisible`.
  `claim()`/`attest()` guard `working`, haptic, `Task { @MainActor in ... }` calling
  `settlementService.settle(record:userId:)` / `.attestWithLiveCapability(record:userId:)` — the
  two shipped entry points, verbatim. `.disabled(working).opacity(working ? 0.5 : 1)`, plus
  `.toolbar(.hidden, for: .tabBar)` and `.toolbar(.hidden, for: .navigationBar)` (see "iOS 26 push
  chrome" below).
- `Tithe/Screens/Redesign/Integration/RedesignLedgerFlow.swift` — `RedesignLedgerFlow: View`.
  `@EnvironmentObject onboardingState`, `@State rows/unreadable`. `.onAppear` reads
  `ConsequenceStore().loadAllWithStatus()` and maps through `RedesignObligationMapping.ledgerRows`
  with `destinationName: OnboardingStore().loadDestinationName() ?? onboardingState.destinationType.label`,
  `charityName: onboardingState.selectedCharity?.name`. `static func showsShippedView(isUnreadable:
  rowCount:) -> Bool { isUnreadable }`. Body: shipped `LedgerView()` when unreadable (untouched —
  no tab-bar/nav-bar hiding on that branch, see below), else `LedgerScreen(rows:doneAction:
  backAction:)` with the two hiding modifiers.
- `Tithe/Screens/Redesign/Integration/RedesignDebtSettleFlow.swift` — `RedesignDebtSettleFlow:
  View`. `let debt: FitnessDebt`. Builds `values` from `RedesignObligationMapping.debtValues(debt:
  titheAmount: OnboardingStore().loadTitheAmount() ?? TitheAmountPolicy.floor)`, renders
  `ObDebtSettleScreen(carryValue:giveValue:eyebrow: RedesignObligationMapping.carriedEyebrow(days:
  HomeView.daysCarried(debt, now: Date())), continueAction: { _ in dismiss() }, backAction: {
  dismiss() })` plus the two hiding modifiers. Calls no `FitnessDebtManager` mutator, no
  `DonationService` — FD-6 stays unanswered (pinned).
- `Tithe/Debug/ObligationSeed.swift` (`#if DEBUG`) — `nodes`, `node(arguments:) -> String?`
  (`-titheSeedObligation`, `HomeSeed`'s own launch-argument convention), `apply(to: OnboardingState,
  node:)`: `fulfillLinked` appends one outstanding $25 record + saves Chase Checking/.source and
  Chase Savings/.destination via `LinkedAccountStore().save(_:role:)`; `fulfillNotLinked` appends
  the record only; `ledger` sets `state.selectedCharity` to "American Red Cross" and appends the
  five records reproducing `RedesignObligationMappingTests
  .test_ledgerRowsReproduceTheFiveFixtureRowsInTheShippedOrder`'s exact facts (fixed 2026-08-02/09/14/18
  dates + one live `now - 2h`); `obDebtSettle` is a no-op (the debt comes from the existing
  `-titheSeedHomeDebtDays` argument — see below); `obLapsed` appends one record ten days old,
  claimed, never settled.

### `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift`

- Added `static func accountLabel(institution: String, type: String) -> String { institution + " "
  + type.capitalized }` (ruling R-b).

### `Tithe/Screens/Redesign/ObligationScreens.swift`

- `ObLapsedScreen`: added `var respectsBottomInset: Bool = false` (ruling R-c). **It does nothing**
  — `ObLapsedScreen` composes through `TitheGroundScreen`, which calls its own unconditional
  `.ignoresSafeArea()` internally (`TitheGroundScreen.swift:85,88`) with no parameter to condition;
  `ObLapsedScreen` itself has no outer bare `.ignoresSafeArea()` of its own the way `ObPendingScreen`/
  `RedesignHomeScreen` do. The property exists only for call-site parity with the other five
  in-shell nodes' construction signature. Consequence: the "View details" quiet link, which sits
  near the bottom edge under `justify: .bottom`, is covered by the real tab bar in-shell — see
  "obLapsed in-shell" under Captures.

### `Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift`

- `RedesignHomeVariants`: added `var outstandingIsLapsed: Bool = false`, folded into `==`.
- Added `static func showsLapsedNode(state: RedesignHomeState, isLapsed: Bool) -> Bool { state ==
  .actionOutstanding && isLapsed }`.
- Split `.actionOutstanding` out of the grouped `standard` case; it now branches on
  `showsLapsedNode` to render `ObLapsedScreen(transferAction: actions.completeTransfer,
  detailsAction: actions.pendingDone, showsBack: false, respectsBottomInset: !showsTabBar)` or
  `standard`. `respectsBottomInset` is passed for signature/pin parity even though it is a no-op
  (see above).

### `Tithe/Screens/Home/HomeView.swift` — six new `#if REDESIGN_ENABLED` sites (11 → 17)

1. **The two ledger destinations** (one `#if`/`#else` covering both lines): `RedesignLedgerFlow()`
   under the flag at both `$showLedgerFromReceipt`/`$showLedgerFromLine`; Release keeps `LedgerView()`.
2. **The fulfill destination**: `.navigationDestination(item: $fulfillRecord) {
   RedesignFulfillFlow(record: $0, onResult: applyObligationResult) }`. New unconditional `@State
   private var fulfillRecord: ConsequenceRecord?` beside `isPresentingDebtSettle` (not itself a
   flag site — same rationale as that existing property).
3. **The debt-settle destination**: `.navigationDestination(isPresented: $isPresentingDebtSettle) {
   if let storedDebt { RedesignDebtSettleFlow(debt: storedDebt) } }`; Release: nothing, as today.
4. **`completeTransfer`** (site iv, inside `redesignActions`): now `fulfillRecord = record` instead
   of calling `obligationPrimaryAction(record:unlinked:)` directly — the card pushes to the fulfill
   flow, which claims itself.
5. **The lapsed-variant flag** (site v, inside `redesignLiveSurface`): `variants.outstandingIsLapsed
   = { if case .lapsed = surface { return true }; return false }()`.
6. **The carried-window-label site** (site vi, inside `redesignLiveSurface`): `carriedWindowLabel =
   storedDebt.map { CopyBank.Home.carriedDaysLabel(Self.daysCarried($0, now: now)) }`, threaded into
   `RedesignHomeMapping.Sources(carriedWindowLabel:)`.

Sites 4–6 sit inside functions (`redesignActions`, `redesignLiveSurface`) that only ever compile
under the file's own pre-existing outer `#if REDESIGN_ENABLED` (opened line 159) — their nested
`#else` branches are consequently dead code in both configurations. They are still written as full
`#if/#else/#endif` triples, per ruling R-d's "every site carries a bare #else," so the textual
`#if REDESIGN_ENABLED` count (what `RedesignHomeFlowPinTests
.test_homeViewFlagSitesEachCarryAReleaseBranch` and `RedesignFlagPinTests
.test_everyRedesignEnabledIfHasAnElse` both scan) documents each behavioral change as its own site,
matching the six sites the brief's Step 4 lettered (i)–(vi). Verified: `grep -c "#if REDESIGN_ENABLED"
HomeView.swift` = 17.

Also: `applyObligationResult` loses `private` (body unchanged) so
`RedesignFulfillFlow(onResult:)` can reference it; and a new `#if DEBUG` block in `refresh()` (not
a `REDESIGN_ENABLED` site) reads `ObligationSeed.node(arguments:)` and sets `fulfillRecord` /
`isPresentingDebtSettle` / `showLedgerFromLine` for the three nodes that need a push trigger
(`obLapsed` needs none — see below).

### `Tithe/OnboardingState.swift`

- `-titheSeedObligation <node>` (beside the `TITHE_SESSION_PHASE` line, `:361`) sets
  `isOnboardingComplete = true` and calls `ObligationSeed.apply(to: self, node: node)`.

### Files touched beyond the brief's list (flagged for review — not money-path, not in the Files
list, needed for the captures to actually reach the seeded state)

- **`Tithe/Models/ConsequenceRecord.swift`**: added `Hashable` conformance. SwiftUI's
  `navigationDestination(item:)` requires `Hashable`, not only `Identifiable`
  (`ConsequenceRecord: Codable, Identifiable, Equatable` did not compile against it — build error
  caught immediately). Synthesized (every field is itself `Hashable`); no custom `hash(into:)`,
  same discipline `==` already used.
- **`Tithe/TitheApp.swift`** (`debugSessionPhaseActive`): added `ObligationSeed.node(arguments:)
  != nil` to the existing `TITHE_SESSION_PHASE`/`TITHE_OBLIGATION_STATE` sign-in-gate bypass.
  Without it, a `-titheSeedObligation` launch showed `SignInView()` instead of Home — measured
  this session.
- **`Tithe/Services/FocusAuthorizationService.swift`** (`init` and `checkAuthorization`): same
  addition to the existing two-env-var force-authorize check. Without it, a fresh sim's missing
  Family Controls grant put `shieldFailure` (HomeStateResolver rank 1) ahead of the seeded
  obligation state — measured this session (a "Screen Time access was turned off" card instead of
  the fulfill push). Both are extensions of an already-established, already-reviewed pattern
  (the `TITHE_OBLIGATION_STATE` precedent, whose own comment already documents the reasoning); no
  new mechanism introduced.

None of these three are on the money-path hard-gate list (`SettlementService`,
`ConsequenceService`, `ConsequenceStore`, `ObligationPolicy`, `ObligationSurface`,
`DonationService`, `LinkedAccountStore`, `FitnessDebtManager`) and `git diff --stat` against that
exact list is empty (see Self-review).

## TDD evidence

Ran the six-file suite (`RedesignObligationFlowPinTests`, `RedesignObligationMappingTests`,
`RedesignHomeFlowPinTests`, `RedesignFlagPinTests`, `ObligationScreensPinTests`,
`RedesignHomeStateTests`) before writing any production code for this task: build failed (missing
types), confirming the pins were live. Implemented the three flow files, `ObligationSeed`, and the
`HomeView`/`RedesignHomeFlow`/`OnboardingState` edits; the suite went green in one pass except for
a compiler error (`ConsequenceRecord` needed `Hashable`) — fixed, then 58/58 passed.

Final run:
```
Executed 13 tests (ObligationScreensPinTests), 0 failures
Executed 2 tests (RedesignFlagPinTests), 0 failures
Executed 3 tests (RedesignHomeFlowPinTests), 0 failures
Executed 23 tests (RedesignHomeStateTests), 0 failures
Executed 7 tests (RedesignObligationFlowPinTests), 0 failures
Executed 10 tests (RedesignObligationMappingTests), 0 failures
Executed 58 tests total, 0 failures
** TEST SUCCEEDED **
```

## Pins and mutants

| Pin | Mutant | Result |
|---|---|---|
| `test_theClaimAndTheAttestMakeExactlyTheShippedCalls` | (a) second `settlementService.settle(...)` call added in `RedesignFulfillFlow.claim()` | FAILED as expected (`"2" is not equal to "1"`) — reverted |
| — (dropped per ruling R-a) | (b) comment-only hunk in `ObligationPolicy.swift` | Not a test in this suite (R-a: the diff-scope pin is `git diff` at review, a sim test bundle can't spawn `git`). Verified instead: `git diff --stat` against the eight money-path files is empty at report time |
| `test_theLapsedVariantSelectsTheLapsedNodeAndNothingElseChanges` | (c) `showsLapsedNode` ignores `isLapsed` (`state == .actionOutstanding` only) | FAILED as expected (`XCTAssertFalse failed`) — reverted |
| `test_theLedgerFlowKeepsTheShippedViewOnlyWhenUnreadable` | (d) `showsShippedView` returns `rowCount == 0` | FAILED as expected (`XCTAssertFalse failed`) — reverted |
| `test_everySeedNodeResolves` | (e) dropped `"obLapsed"` from `ObligationSeed.nodes` | FAILED as expected (`nil` != `Optional("obLapsed")`) — reverted |

Every mutant reverted by inverse edit; `git diff --stat` after the round-trips shows the same file
set/line counts as before the mutant pass (no residue).

`RedesignObligationFlowPinTests.swift` also carries `test_everyInShellNodeConditionsItsSafeAreaOnTheShippedBar`
(Task 0's pin) updated for the sixth `respectsBottomInset: !showsTabBar` site (5 → 6, the lapsed
variant), and `test_theDebtSettleFlowWritesNothingOnEitherChoice` (unchanged from the brief, passes
against the new file).

`RedesignHomeFlowPinTests.test_homeViewFlagSitesEachCarryAReleaseBranch` updated 11 → 17 with a
comment naming all four plans (4, 5, fix-17/19, 6); brief's separate `test_homeViewFlagSitesCount`
not added, per ruling R-d.

## Captures

`tithe-p3-sim` (21BBED78-8619-4DEC-863D-BC0822AC0764), status bar 9:41, fresh install + Keychain
reset per launch (`scratchpad/lane-tools/capture-obligation.sh`, gitignored per repo convention —
`scratchpad/` is entirely untracked).

Two real bugs found and fixed via the captures, before any number below was trustworthy:
1. **iOS 26 floating tab bar does not auto-hide on a `NavigationStack` push.** The three push
   destinations were captured with the real tab bar drawn over the CTA. Fixed with
   `.toolbar(.hidden, for: .tabBar)` on all three flow views (only on the redesign branch of
   `RedesignLedgerFlow`, never on its shipped `LedgerView()` branch — see below).
2. **Double back button.** A real `NavigationStack` push also draws iOS 26's own circular glass
   back button behind this screen's own `TitheSessionChrome` chevron. Fixed with
   `.toolbar(.hidden, for: .navigationBar)`, same three-flow scope. **Not** applied to
   `RedesignLedgerFlow`'s shipped `LedgerView()` branch — that view has no back chevron of its own
   and relies entirely on the system nav bar's; hiding it there would strand the member with no way
   back on the §8.19 unreadable path.

| Node | Fixture vs seeded | compare.mjs vs `_claude_code/reference/` | What the capture shows |
|---|---|---|---|
| `fulfillNotLinked` | **DIFFER** (9.93%, bbox y 623–836pt) — the ONE remaining difference, isolated to the CTA block: the fixture's `FulfillScreen` default (`attestVisible: Bool = true`) always draws "Confirm on my word"; the real mapping (`RedesignObligationMapping.attestVisible(capability: nil)` — no witness check has run in an offline capture) correctly computes `false` and omits it. This is Task 1's own tested rule, not a defect. | fulfill: 1.70% ✓ (FD-11 band-attribution flagged, named below) | $25 outstanding, "Move it into your savings.", From/Into rows read "Not linked" — matches the fixture pixel-for-pixel outside the CTA block |
| `fulfillLinked` | No fixture counterpart — the router's one `.fulfill` node is fixed to `ScreenFixtures.fulfillLinkState == .notLinked`; there is no static route for the linked variant to `cmp` against | Not run (would compare a linked render against a not-linked reference — not a meaningful number) | $25 outstanding, "Move it into your savings.", From "Chase Checking" / Into "Chase Savings" (via `accountLabel`, no mask) — visually clean, correct content |
| `ledger` | **byte-identical** | ledger: 1.02% ✓ (flagged) | Five rows in the fixture's exact order/text: "$25 to savings / Pending / Opened 2 hours ago", "$25 to savings / Verified / Aug 18", "1,500 steps / Settled / Aug 14", "$10 to American Red Cross / On your word / Aug 9", "$25 to savings / Lapsed / Aug 2" |
| `obDebtSettle` | **byte-identical** | obDebtSettle: 0.91% ✓ (under the FD-11 floor, no attribution required) | Carried-10-days eyebrow, "Choose how to settle it.", carry/give deck |
| `obLapsed` (in-shell) | **NOT byte-identical / not glyph-edge-only** — 7.955% (`plan4-pairdiff.mjs`), bbox y 82–865pt. FD-33's gate is **not met**. Two causes, both intentional per this task's rulings, not bugs: (a) `showsBack: false` correctly omits the back chevron the fixture always shows; (b) the real tab bar (in-shell, ruling R-c) sits over the bottom band where the "View details" quiet link would be — `TitheGroundScreen`'s unconditional internal `.ignoresSafeArea()` means `respectsBottomInset` has nothing to condition (documented above), so the link is visually lost under the tab bar in-shell | obLapsed: 2.49% ✓ (barely under the 2.5% ceiling; the fixture-only comparison is 1.30% — the extra ~1.2% is the in-shell tab-bar/no-back-chevron divergence) | Headline "The 7 days passed. / The transfer / hasn't moved.", sub, CTA, real dark tab bar with Home selected at the bottom (no back chevron, no visible "View details") |

**FD-11 band attribution** (required for `fulfill` 1.70%, `ledger` 1.02%, `obLapsed` 1.30%
fixture-only — all under the 2.5% text/utility ceiling but over the 1.0% floor): the residual is a
uniform, low-magnitude diffusion across the text region on every one of these Phase-7 screens
(fixture-vs-reference, not seeded-vs-fixture), consistent with the sub-pixel font-hinting /
anti-aliasing gap between the Figma-exported reference PNG and the simulator's actual type
rendering already documented elsewhere in this codebase (`ObligationScreens.swift`'s own line-break
notes) — not a layout, color, or content defect. `obDebtSettle` (0.91%) is under the floor and
needs no attribution.

`TITHE_WITNESS_LAUNCH_EPOCH=1785000000` was set for the `ledger` capture per the brief's explicit
instruction; verified functionally inert for this specific route (`RedesignObligationMapping
.ledgerRows` calls `ObligationPolicy.state(of:now:)` directly, which never reads
`witnessLaunchDate` — only `ObligationPolicy.gatesNextSession`/`ObligationSurface.resolve` do, and
`RedesignLedgerFlow` calls neither). Kept in the script as instructed; noted here so it isn't
mistaken for load-bearing.

## pbxproj handling

`python3 scratchpad/lane-tools/pbxadd.py Tithe.xcodeproj/project.pbxproj` — four registrations in
one invocation:
- `RedesignObligationMapping.swift` (anchor, 24-hex id `2CCB9C30375299C2C36366B7`) →
  `RedesignFulfillFlow.swift`, `RedesignLedgerFlow.swift`, `RedesignDebtSettleFlow.swift`.
- `SessionSeed.swift` (anchor, 24-hex id `72FAB01681B6D0653491E5FE`) → `ObligationSeed.swift`.

All four registered cleanly (one `PBXBuildFile` + one `PBXFileReference` + one group-child + one
Sources line each); `RedesignFlagPinTests.test_flagIsSetInDebugConfigurationsOnly` (which reads the
whole pbxproj) still passes.

## Files changed

New (untracked):
- `Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift`
- `Tithe/Screens/Redesign/Integration/RedesignLedgerFlow.swift`
- `Tithe/Screens/Redesign/Integration/RedesignDebtSettleFlow.swift`
- `Tithe/Debug/ObligationSeed.swift`

Modified:
- `Tithe.xcodeproj/project.pbxproj`
- `Tithe/Models/ConsequenceRecord.swift`
- `Tithe/OnboardingState.swift`
- `Tithe/Screens/Home/HomeView.swift`
- `Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift`
- `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift`
- `Tithe/Screens/Redesign/ObligationScreens.swift`
- `Tithe/Services/FocusAuthorizationService.swift`
- `Tithe/TitheApp.swift`
- `TitheTests/RedesignHomeFlowPinTests.swift`
- `TitheTests/RedesignObligationFlowPinTests.swift`
- `TitheTests/RedesignObligationMappingTests.swift`

Not tracked (gitignored `scratchpad/`), written for this task:
- `scratchpad/lane-tools/capture-obligation.sh`
- `scratchpad/lane-tools/rowdiff.mjs`, `scratchpad/lane-tools/crop.mjs` (throwaway diagnostics used
  to localize the tab-bar/back-button bugs above; kept in case a future session needs the same
  localization, not load-bearing)
- `scratchpad/lane-tools/node_modules` (symlink to the drop's own `_claude_code/tools/node_modules`
  — `plan4-pairdiff.mjs` otherwise can't resolve `pixelmatch`/`pngjs` under Node's ESM loader,
  which does not honor `NODE_PATH` for bare specifiers)

## Self-review

- `git diff --stat` against the eight money-path files (`SettlementService.swift`,
  `ConsequenceService.swift`, `ConsequenceStore.swift`, `ObligationPolicy.swift`,
  `ObligationSurface.swift`, `DonationService.swift`, `LinkedAccountStore.swift`,
  `FitnessExitDecisionView.swift`) is **empty** — confirmed at the time of writing this report.
- `RedesignFulfillFlow`/`RedesignLedgerFlow`/`RedesignDebtSettleFlow` reach the rail only through
  `settlementService.settle`/`settlementService.attestWithLiveCapability` (pinned); no
  `ObligationPolicy.claim`/`.attest`, no `consequenceStore`, no `Dwolla`/`Plaid`/`StoreKit`/
  `DonationService` token anywhere in the three files (pinned, extended per ruling R-a).
  `RedesignDebtSettleFlow` calls no `FitnessDebtManager` mutator (pinned).
  `RedesignHomeFlow`/`RedesignLedgerFlow`/`RedesignFulfillFlow`/`RedesignDebtSettleFlow` never
  reference `HomeStateResolver`/`ScreenFixtures.`/`OnboardingSeed.` outside comments.
- The `#if REDESIGN_ENABLED` count in `HomeView.swift` is 17 (grep-verified), every occurrence has
  a bare `#else` (`RedesignFlagPinTests` passes), and none of the six new sites is in a Release
  build configuration (`SWIFT_ACTIVE_COMPILATION_CONDITIONS` scan, same pin, unaffected by this
  task).
- Manually re-verified, after the captures, that the shipped (non-redesign) `completeTransfer`
  closure at `HomeView.swift` (the standard hero's own call site,
  `completeTransfer: { obligationPrimaryAction(record: record, unlinked: unlinked) }`) is untouched
  — the redesign-only `redesignActions().completeTransfer` closure is a different one, inside the
  file's pre-existing `#if REDESIGN_ENABLED` block.
- Read every seeded capture PNG (table above); `ledger` and `obDebtSettle` are pixel-for-pixel
  identical to their fixtures; `fulfillNotLinked`'s one divergence and `obLapsed`'s in-shell
  divergence are both traced to specific, correct, already-tested behavior (not bugs) and named
  above rather than asserted away.

## Concerns (for the controller)

1. **`obLapsed` does not meet FD-33's gate** (byte-identical or glyph-edge-only). The two causes
   are both intentional (no back chevron by design; the quiet link lost under the real tab bar
   because `TitheGroundScreen` owns safe-area handling unconditionally, exactly what ruling R-c
   anticipated). This is reported, not silently patched — a future task may want to either (a) give
   `obLapsed` its own conditional bottom-inset handling the way `RedesignHomeScreen`/`ObPendingScreen`
   have, so "View details" clears the real tab bar in-shell, or (b) accept the loss and route the
   Day-7 "view details" some other way in-shell. I did not choose for the controller.
2. **Three files outside the brief's list were touched** (`ConsequenceRecord.swift`,
   `TitheApp.swift`, `FocusAuthorizationService.swift`) — all non-money-path, all small, precedent-
   matching additions, all necessary for the seeded captures to reach the intended screen at all
   (without them: a compile error, a sign-in screen, and a Screen-Time-revoked shield respectively).
   Flagged here per the task's own instruction to report anything beyond scope.
3. **`fulfillLinked` has no fixture counterpart** to `cmp` against — the router's `.fulfill` node
   is fixed not-linked. I did not add a linked fixture route (out of `DebugScreenRouter.swift`'s
   scope for this task); the seeded capture was visually verified by reading the PNG instead.
4. Did not run the full test suite or a ship check — out of scope per the task (Task 3).

---

# Fix round 1 (review response)

Base commit `15768ea` (Task 2's own commit). Addresses F1 (Important, reviewer) and F2–F4
(controller-confirmed).

## F1 — `Hashable` reverted; fulfill push presented like the debt-settle site

- **`Tithe/Models/ConsequenceRecord.swift`**: reverted to `ded202c`'s content byte for byte
  (`diff` against a saved `git show ded202c:...` copy confirms — no `Hashable`, no added doc
  comment). Money models are not touched, even for a conformance.
- **`Tithe/Screens/Home/HomeView.swift`**:
  - New `@State private var isPresentingFulfill = false` beside `fulfillRecord` (which stays, now
    holding only the record — no longer the presentation trigger itself).
  - Site (ii)'s destination is now `.navigationDestination(isPresented: $isPresentingFulfill) { if
    let fulfillRecord { RedesignFulfillFlow(record: fulfillRecord, onResult: applyObligationResult)
    } }` — the exact shape `isPresentingDebtSettle`/`storedDebt` already use, no
    `navigationDestination(item:)`.
  - `completeTransfer` (site iv) now sets `fulfillRecord = record; isPresentingFulfill = true`.
  - The DEBUG seed-push block (`refresh()`) sets both `fulfillRecord` and `isPresentingFulfill =
    true` for `fulfillLinked`/`fulfillNotLinked`.
  - Flag-site count unchanged: `grep -c "#if REDESIGN_ENABLED" HomeView.swift` = **17** (site ii's
    destination is still one `#if`/`#else` pair, only its body changed).

Verification: `diff` against a `ded202c`-sourced copy of `ConsequenceRecord.swift` shows zero
differences. Full focused suite green (below).

## F2 — `TitheGroundScreen` owns the conditional, `ObLapsedScreen` passes it through

- **`Tithe/Components/Redesign/TitheGroundScreen.swift`**: added `var respectsBottomInset: Bool =
  false` (declared beside `justify`, before the `@ViewBuilder content` parameter — still the last
  positional/trailing-closure parameter, so every existing call site's trailing-closure call form
  is unaffected). Changed the primitive's own bug-fix `.ignoresSafeArea()` (the line whose own
  comment explains the Phase-2 status-bar-inset fix) to `.ignoresSafeArea(edges: respectsBottomInset
  ? [.top, .horizontal] : .all)`.
- **`Tithe/Screens/Redesign/ObligationScreens.swift`**: `ObLapsedScreen`'s `TitheGroundScreen(...)`
  call now passes `respectsBottomInset: respectsBottomInset` (was previously constructed with no
  such argument, since the parameter did not exist).
- **`TitheTests/RedesignObligationFlowPinTests.swift`**: `test_everyInShellNodeConditionsItsSafeAreaOnTheShippedBar`
  extended — the file loop now also scans `Tithe/Components/Redesign/TitheGroundScreen.swift` for
  the flag declaration and the conditioned `.ignoresSafeArea` line; a second block separately
  scans `ObligationScreens.swift` for the flag declaration and the pass-through text
  `respectsBottomInset: respectsBottomInset` (it can't join the file loop — it has no
  `.ignoresSafeArea` line of its own to condition).

**cmp proof — fixture route unchanged, before vs after** (six nodes; four Obligation, two chosen
from elsewhere in the redesign lane that also build on `TitheGroundScreen`: **`amountFuture`** and
**`charityPicker`**). "Before" = the file's pre-fix-round content (temporarily restored to a
throwaway `tithe-redesign-p3-before` derived-data build for this proof, then discarded); "after" =
the committed fix.

| Node | cmp (before vs after) |
|---|---|
| `obLapsed` (fixture) | byte-identical |
| `fulfill` (fixture) | byte-identical |
| `ledger` (fixture) | byte-identical |
| `obDebtSettle` (fixture) | byte-identical |
| `amountFuture` (fixture) | byte-identical |
| `charityPicker` (fixture) | byte-identical |

All six because `respectsBottomInset` defaults `false` everywhere except `ObLapsedScreen`'s
pass-through, and `false` resolves the new ternary to `.all` — the exact edge set the old bare
`.ignoresSafeArea()` already meant.

Mutant (ad hoc, not committed): reverted the `TitheGroundScreen` line back to bare
`.ignoresSafeArea()` — `test_everyInShellNodeConditionsItsSafeAreaOnTheShippedBar` failed
(`XCTAssertTrue failed - Tithe/Components/Redesign/TitheGroundScreen.swift conditions its outer
ignoresSafeArea`), confirming the pin actually exercises the new file. Reverted back; `diff`
against `HEAD`'s version after restoring shows only the intended lines.

## F3 — `obLapsed` seed takes the seed-mode branch; live route captured separately

- **`Tithe/Screens/Home/HomeView.swift`**: `redesignLiveSurface` gained `showsTabBar: Bool = false`
  (defaulted so its one other call site — the plain `else` branch — is unchanged) and now passes
  it through to `RedesignHomeFlow(..., showsTabBar: showsTabBar)` instead of the hardcoded `false`.
  `redesignSurface` gained a new `else if ObligationSeed.node(arguments:) == "obLapsed"` branch
  (between the `HomeSeed.node` branch and the plain `else`) that calls `redesignLiveSurface(...,
  showsTabBar: true).toolbar(.hidden, for: .tabBar)` — the real content/variants (from the real
  seeded record) drawn in plan 4's seed-mode shape (own hidden bar, `respectsBottomInset` false via
  `RedesignHomeFlow`'s existing `!showsTabBar`), rather than the true in-shell live shape. No
  `HomeSeed.fixture(for: "obLapsed")` entry exists or is needed — `ObLapsedScreen` draws fixed
  `Copy` strings regardless of `content`/`variants`.

**Seeded vs fixture** (`plan4-pairdiff.mjs build/shots/obLapsed-fixture.png build/shots/obLapsed.png`,
recaptured post-fix):
```
266 px differ (0.008%) bbox x 100-138 y 247-280 (pt y 82-93)
```
That bounding box (top-left, ~33–46pt from the left, ~82–93pt from the top) is exactly the back
chevron's position — `showsBack: false` on the seeded route (design intent), `showsBack: true` (the
chrome's own default) on the fixture route. Nothing outside that box differs — read both PNGs side
by side; body copy, CTA, "View details," and the ground are pixel-identical. FD-33's
byte-identical-or-glyph-edge-only gate is now met (this is closer than glyph-edge — it is one whole
control present-or-absent, and it is the ONE difference the ruling itself (O3) names as expected).

**Live route**, captured separately as `build/shots/obLapsed-live.png`
(`SIMCTL_CHILD_TITHE_OBLIGATION_STATE=lapsed`, no seed flag — the true in-shell path, real tab
bar): confirmed by reading the PNG — "View details" now sits above a dark shipped tab bar (Home
tab highlighted), no longer covered by it. This is F2's fix, visible on the route F3 no longer uses
for the primary `obLapsed` capture.

`scratchpad/lane-tools/capture-obligation.sh` updated to match: `obLapsed`'s case now captures
`obLapsed`/`obLapsed-fixture` (compared via `plan4-pairdiff.mjs`, printed instructions rather than
a `cmp`) and additionally captures `obLapsed-live` via the env-var route.

## F4 — `ObligationSeed.forcesAttestVisible`; `fulfillNotLinked` now byte-identical

- **`Tithe/Debug/ObligationSeed.swift`**: added `static func forcesAttestVisible(arguments:
  [String]) -> Bool` — `true` for `node(arguments:) == "fulfillLinked"` or `"fulfillNotLinked"`,
  `false` otherwise (including no seed at all).
- **`Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift`**: `attestVisible` extracted
  into a computed property: under `#if DEBUG`, returns `true` immediately when
  `ObligationSeed.forcesAttestVisible(arguments: ProcessInfo.processInfo.arguments)`; otherwise
  (and always in Release) falls through to the unchanged live rule,
  `RedesignObligationMapping.attestVisible(capability: settlementService.lastWitnessCapability)`.
- **`TitheTests/RedesignObligationFlowPinTests.swift`**: new
  `test_forcesAttestVisibleIsTrueOnlyForTheTwoFulfillNodes` — true for the two fulfill nodes, false
  for `ledger`/`obDebtSettle`/`obLapsed` and for no seed at all.

**Mutant**: inverted the predicate (`fulfillLinked`/`fulfillNotLinked` → `false`, `default` →
`true`) — `test_forcesAttestVisibleIsTrueOnlyForTheTwoFulfillNodes` failed (4 assertion failures,
one per case the inversion flipped). Reverted by inverse edit.

**Recapture and cmp**: `fulfillNotLinked` (`-titheSeedObligation fulfillNotLinked`, fresh
install/keychain reset) vs `fulfill-fixture.png` (`-titheScreen fulfill`):
```
CMP: byte-identical
```
`fulfillLinked` was not re-`cmp`'d (still no fixture counterpart, unchanged from the original
report) but was visually re-inspected; it renders "I've made the transfer" with no attest link
either way (attestVisible was already irrelevant to it visually since `LinkedAccountStore().load()`
resolving non-nil doesn't change whether the quiet link shows — only `hasLinkedDestination`
affects `linkState`; the fix's scope is exactly the two fulfill nodes' attest-link visibility, and
both now force it true per the new predicate).

## Full regression capture (after all four fixes, one script run)

```
== fulfillLinked ==     captured (no fixture counterpart, as before)
== fulfillNotLinked ==  CMP: byte-identical
== ledger ==            CMP: byte-identical
== obDebtSettle ==      CMP: byte-identical
== obLapsed ==          captured (compare via plan4-pairdiff.mjs — see F3 above)
```

## Tests (fix round 1)

Focused suite (`RedesignObligationFlowPinTests`, `RedesignObligationMappingTests`,
`RedesignHomeFlowPinTests`, `RedesignFlagPinTests`, `ObligationScreensPinTests`,
`RedesignHomeStateTests`), final run after all four fixes:
```
Executed 13 tests (ObligationScreensPinTests), 0 failures
Executed 2 tests (RedesignFlagPinTests), 0 failures
Executed 3 tests (RedesignHomeFlowPinTests), 0 failures
Executed 23 tests (RedesignHomeStateTests), 0 failures
Executed 8 tests (RedesignObligationFlowPinTests), 0 failures   [+1: F4's new test]
Executed 10 tests (RedesignObligationMappingTests), 0 failures
Executed 59 tests total, 0 failures
** TEST SUCCEEDED **
```

## Self-review (fix round 1)

- `git diff --stat` against the eight money-path files: **empty**.
- `Tithe/Models/ConsequenceRecord.swift` byte-for-byte identical to `ded202c` (`diff` clean).
- `#if REDESIGN_ENABLED` count in `HomeView.swift`: **17** (unchanged from Task 2's own report).
- Every `TitheGroundScreen` call site other than `ObLapsedScreen` still constructs it with no
  `respectsBottomInset` argument (grepped) — none needed a source change, and the cmp table above
  proves it.
- `obLapsed`'s seeded capture now satisfies FD-33 (residual is exactly the one named-expected
  control, nothing else); the true in-shell route is preserved and separately verified
  (`obLapsed-live.png`) so F2's fix is demonstrated on the route where it actually matters in
  production (a member never reaches Home through `-titheSeedObligation`).

## Concerns (fix round 1)

- None new. Concern 3 from the original report (`fulfillLinked` has no fixture counterpart) still
  stands, unrelated to this round's fixes.

---

# Fix round 2 (controller-confirmed gap from the simulator walk)

Base commit `a07c8d6` (fix round 1). Addresses F5 (a and b).

## F5a — `RedesignObligationMapping.fulfillRowValues`; the fulfill push never renders an empty row

**Bug** (controller's own repro): live route, `SIMCTL_CHILD_TITHE_OBLIGATION_STATE=outstanding`,
tap "Complete transfer" — the push rendered `.linked` (`settlementService.hasLinkedDestination`
true) with FROM "Ally Bank Savings" and an EMPTY INTO row, because `LinkedAccountStore()
.loadDestination()` returned nil while a SOURCE account was still present. (`hasLinkedDestination`
reads `hasLinkedAccount()`, whose production default — `SettlementService.swift`'s own init —
checks `LinkedAccountStore().load() != nil`, i.e. the SOURCE role; this is the shipped file's own
naming, not something changed here.)

- **`Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift`**: added `static func
  fulfillRowValues(source: String?, destination: String?, destinationFallback: String) -> (from:
  String, into: String) { (source ?? "Checking", destination ?? destinationFallback) }`, placed
  directly after `fulfillRows` (new MARK-adjacent doc comment explains the two-different-facts
  root cause).
- **`Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift`**: added `@EnvironmentObject var
  onboardingState: OnboardingState`. `body` now computes `destinationFallback =
  OnboardingStore().loadDestinationName() ?? onboardingState.destinationType.label.capitalized`,
  resolves `values = RedesignObligationMapping.fulfillRowValues(source:destination:
  destinationFallback:)` once, and passes `source: values.from, destination: values.into` into
  the existing (unchanged) `fulfillRows` call — `fulfillRows` itself, and its own pin
  (`test_fulfillRowsFollowTheLinkStateAndTheAccountNames`), are untouched.
- **`TitheTests/RedesignObligationMappingTests.swift`**: new
  `test_fulfillRowValuesFallBackWhenAnAccountIsMissing`, the three cases verbatim from the brief:
  `(nil, nil, "Savings")` → `("Checking", "Savings")`; `("Chase Checking", "Chase Savings",
  "Savings")` → the two names unchanged; `("Chase Checking", nil, "Savings")` → `("Chase Checking",
  "Savings")`.

**Mutant**: swapped the fallback order (`(source ?? destinationFallback, destination ??
"Checking")`) — `test_fulfillRowValuesFallBackWhenAnAccountIsMissing` failed on all three
assertions that touch a fallback (`("Savings") is not equal to ("Checking")`, etc.). Reverted by
inverse edit.

**End-to-end repro-and-fix proof** (not part of the committed diff — a temporary line in
`ObligationSeed.swift`'s `fulfillNotLinked` case, added, captured, then reverted before rebuilding
for the committed capture below): saved ONLY a `.source` "Ally Bank Savings" account (no
`.destination`), which — because `hasLinkedDestination` reads the source role — renders `.linked`
with a real "From" and, before this fix, an empty "Into". Captured as `f5a-repro.png`: **FROM "Ally
Bank Savings", INTO "Savings"** (the destination-type fallback, no member destination name set) —
the exact reported bug, fixed. `git diff Tithe/Debug/ObligationSeed.swift` confirms the temporary
line is not in the committed file.

## F5b — `ObligationSeed` clears both Keychain roles before any node-specific write

- **`Tithe/Debug/ObligationSeed.swift`**:
  - `apply(to:node:)` now calls `LinkedAccountStore().clear(role: .source)` and `.clear(role:
    .destination)` UNCONDITIONALLY, before the `switch` — so every node (not only `fulfillLinked`/
    `fulfillNotLinked`) starts from a clean Keychain, including `ledger`/`obDebtSettle`/`obLapsed`,
    which previously left whatever the Keychain already held untouched.
  - Added a `"clearAccounts"` pseudo-node to `nodes` — seeds no record, only reaches the
    unconditional clear above (its own `switch` arm is `break`, since the clear already ran).
    Chose this over a raw `simctl keychain reset` equivalent because it exercises the SAME app
    code path (`LinkedAccountStore.clear(role:)`) a real member's flows use, rather than a
    simulator-only bypass.
- **`scratchpad/lane-tools/capture-obligation.sh`**: added an end-of-run
  `-titheSeedObligation clearAccounts` launch before the final `reset_group` (defense in depth —
  `reset_group`'s own `simctl keychain reset` already wipes it, but this exercises the app's own
  code path too, useful for a subsequent MANUAL run outside this script).
- **`TitheTests/RedesignObligationFlowPinTests.swift`**: new
  `test_theSeedClearsBothKeychainRolesBeforeSavingAnyAccount` — a source scan (no pure entry point
  exists to call `apply` without an `OnboardingState` and a live store): finds `clear(role:
  .source)`, `clear(role: .destination)`, and the first `save(` in `ObligationSeed.swift`, asserts
  both clears precede the first save textually.

**Mutant**: moved both `clear(role:)` calls from before the `switch` to immediately after
`fulfillLinked`'s two `save(` calls (still valid Swift, still inside `apply`) —
`test_theSeedClearsBothKeychainRolesBeforeSavingAnyAccount` failed (`"1447[utf8]" is not less than
"1022[utf8]"` for both roles). Reverted by inverse edit; `git diff` after reverting shows only the
intended two-line addition before the `switch` plus the `"clearAccounts"` case.

## Tests (fix round 2)

```
Executed 13 tests (ObligationScreensPinTests), 0 failures
Executed 2 tests (RedesignFlagPinTests), 0 failures
Executed 3 tests (RedesignHomeFlowPinTests), 0 failures
Executed 23 tests (RedesignHomeStateTests), 0 failures
Executed 9 tests (RedesignObligationFlowPinTests), 0 failures   [+1: F5b's new pin]
Executed 11 tests (RedesignObligationMappingTests), 0 failures  [+1: F5a's new test]
Executed 61 tests total, 0 failures
** TEST SUCCEEDED **
```

## Captures (fix round 2)

| Node | cmp | What it shows |
|---|---|---|
| `fulfillNotLinked` | **byte-identical** to `fulfill-fixture.png` (unchanged from fix round 1 — F5 does not touch the not-linked path, since both accounts are absent there and no fallback fires) | $25 outstanding, "Link the account...", Amount/Into "Not linked" |
| `fulfillLinked` | no fixture counterpart (unchanged concern, round 1) | Chase Checking / Chase Savings — **unchanged from the round-1 capture**, confirmed by re-reading the PNG |
| `f5a-repro` (not a committed asset — scratch verification only) | n/a | Ally Bank Savings / **Savings** (fallback) — the reported bug's exact shape, now fixed |

## Self-review (fix round 2)

- `git diff --stat` against the eight money-path files (plus `ConsequenceRecord.swift`, still
  reverted from fix round 1): **empty**.
- `#if REDESIGN_ENABLED` count in `HomeView.swift`: **17** (F5 never touches `HomeView.swift`).
- `fulfillRows` and its existing pin (`RedesignObligationMappingTests
  .test_fulfillRowsFollowTheLinkStateAndTheAccountNames`) are byte-for-byte unchanged — the
  fallback lives entirely in the new `fulfillRowValues` function and its one call site in
  `RedesignFulfillFlow`.
- Noticed, and deliberately left alone: `.planning/redesign/must-fix-before-c7.md` carries an
  uncommitted addition (item 22, a lapsed-record/`runWitnessMaintenance` finding dated this same
  walk) that this session did not write. Not staged, not part of this commit — it belongs to
  whoever is tracking that finding; flagging it here so it is not mistaken for something this fix
  round silently dropped.

## Concerns (fix round 2)

- None new from F5 itself. The `must-fix-before-c7.md` item noted above (item 22) is a MONEY-PATH
  policy question (`ObligationPolicy.lapse`/`state(of:now:)` disagreeing on whether `lapsedAt`
  persists) — already correctly filed there as a proposal, not a lane edit, and out of scope for
  this task regardless.

## Final fix wave (2026-09-13, whole-branch final review, single fix commit)

Base `5a675ea` (clean). Seven items from the final review of the Obligation plan, landed as one
commit. No subagents; no money-path file touched (verified below).

### 1. Live scroll viewport (Important)

`Tithe/Screens/Redesign/HomeScreen.swift`. The standard Home column's trailing modifiers
(previously an unconditional `.frame(height: Metrics.contentRegionHeight, alignment: .top)` +
`.clipped()`, ~`:181-182`) are now conditioned on `respectsBottomInset`: the ScrollView's content
was extracted into a new `private var scrollColumn: some View` (so the branch below does not
duplicate ~40 lines of content), and the body now reads:

```swift
if respectsBottomInset {
    scrollColumn
        .frame(maxHeight: .infinity, alignment: .top)
} else {
    scrollColumn
        .frame(height: Metrics.contentRegionHeight, alignment: .top)
        .clipped()
}
```

Live (`respectsBottomInset: true`) gets an unbounded top-aligned frame with no hard clip, since
the enclosing ZStack's own `.ignoresSafeArea(edges: respectsBottomInset ? [.top, .horizontal] :
.all)` already bounds it — the fixed 788pt figure (`874 - TitheTabBar.Metrics.height(for:
.standard)`) was only ever correct for the one canvas it was measured against. The fixture
(`respectsBottomInset: false`, the default) is byte-for-byte unchanged.

### 2. Bounce (Important)

Same file. `scrollColumn` gained `.scrollBounceBehavior(.basedOnSize)` — the house idiom from
`Tithe/Components/Redesign/TitheAccessibilitySizeFallback.swift:81` for a column that should not
bounce when its content already fits the viewport.

**Test** (`TitheTests/RedesignObligationFlowPinTests.swift`,
`test_theStandardHomeColumnScrollsOnTheLiveRoute`): the prior version of this pin had a dead
branch — `if let conditionRange = beforeScroll.range(of: "if respectsBottomInset", ...)` — that
was skipped entirely whenever no such string preceded the `ScrollView` literal, which was exactly
the case before this fix (the frame/clip modifiers were unconditional). Replaced with a real
assertion: locates the `if respectsBottomInset {` / `} else {` / closing `}` block by range,
splits it into the live arm and the fixture arm, and asserts the live arm contains
`.frame(maxHeight: .infinity, alignment: .top)` and does NOT contain `.clipped()`, while the
fixture arm contains `.frame(height: Metrics.contentRegionHeight, alignment: .top)` AND
`.clipped()`. Also asserts `scrollColumn`'s extraction and the `.scrollBounceBehavior(.basedOnSize)`
call are present.

**Mutants** (each restored by inverse edit after confirming failure):
- Reverted the branch to the old unconditional `scrollColumn.frame(height:
  Metrics.contentRegionHeight, alignment: .top).clipped()` — `test_theStandardHomeColumnScrollsOnTheLiveRoute`
  failed: `"body branches the content column's frame on respectsBottomInset"`. Restored.
- Removed `.scrollBounceBehavior(.basedOnSize)` from `scrollColumn` — the same test failed on the
  bounce-modifier assertion. Restored.

### 3. Fulfill working label (Important)

`Tithe/Screens/Redesign/ObligationScreens.swift`: `FulfillScreen` gains `var workingLabel: String?
= nil`; the primary `TithePillButton` now carries `.accessibilityLabel(workingLabel ?? Copy.cta)`.
`Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift`: the `FulfillScreen(...)`
construction passes `workingLabel: working ? "Checking for your transfer" : nil` — the shipped
`FulfillSheet`'s own string for the identical wait (`Tithe/Screens/LedgerView.swift:740`,
`.accessibilityLabel(isWorking ? "Checking for your transfer" : ctaLabel)`), not new copy.
`.disabled(working)`/`.opacity(working ? 0.5 : 1)` are unchanged — this only changes what
VoiceOver announces, not the sighted layout. Fixture route byte-identical (`workingLabel` defaults
`nil`, so `Copy.cta` renders as before).

**Test**: new `test_theFulfillWorkingStateCarriesTheShippedVoiceOverLabel` — source-scans
`ObligationScreens.swift` for the `workingLabel` declaration and the `.accessibilityLabel(...)`
call, and `RedesignFulfillFlow.swift` for the exact `workingLabel: working ? "Checking for your
transfer" : nil` pass-through.

**Mutant**: removed `.accessibilityLabel(workingLabel ?? Copy.cta)` from the pill button —
`test_theFulfillWorkingStateCarriesTheShippedVoiceOverLabel` failed. Restored.

### 4. Day count (deferred minor, now fixed)

`Tithe/Screens/Home/HomeView.swift:238` (inside `redesignSurface`'s `#if REDESIGN_ENABLED` block)
changed `Self.daysCarried($0, now: now)` (the `TimelineView`-driven per-second tick) to `Self.
daysCarried($0, now: Date())`, agreeing with the shipped Day-7 card (`:624`, already `Date()`) and
the debt-settle eyebrow. No test regressed; this closes the "Deferred minors" item in
`.planning/redesign/part2-plan6-report.md` §8 (struck and dated there). Verified live:
`obDayTen-live-final.png` (below) shows "carried 8 days" for an 8-day seeded debt.

### 5. Stale comment

`Tithe/Screens/Home/HomeView.swift` (comment above `applyObligationResult`, ~`:1268-1269`):
corrected "the `.navigationDestination(item:)` site above" to "the `.navigationDestination
(isPresented:)` site above (site (ii), `:818`)", matching the file's own `:151` note that the
fulfill push is never `item:` (it would need `ConsequenceRecord: Identifiable`).

### 6. Ledger flash (minor, now fixed)

`Tithe/Screens/Redesign/Integration/RedesignLedgerFlow.swift`: `RedesignLedgerFlow` previously read
`ConsequenceStore().loadAllWithStatus()` in `.onAppear`, so its first frame always rendered an
empty `LedgerScreen` (`unreadable`'s `@State` default `false`, `rows` default `[]`) even when the
underlying blob was in fact unreadable — indistinguishable from a genuinely empty ledger for one
frame, which is the exact merge Do-Not #9 forbids. Fixed by reading once in `init`:
`onboardingState` (the source of `destinationName`/`charityName`) is an environment object and is
not reachable from `init`, so those two values became explicit `init` parameters, resolved at the
call site instead — `HomeView.swift`'s two `.navigationDestination(isPresented: $showLedgerFromReceipt
/ $showLedgerFromLine)` sites (`:808-809`, now `:814-825` after the added comment) now construct
`RedesignLedgerFlow(destinationName: OnboardingStore().loadDestinationName() ??
onboardingState.destinationType.label, charityName: onboardingState.selectedCharity?.name)`, since
`HomeView` already holds `onboardingState` directly (`:101`). `rows`/`unreadable` are now `let`,
computed in `init` from `ConsequenceStore().loadAllWithStatus()` — the very first render already
knows which of the three states (rows, empty, unreadable) it is in. `showsShippedView` and its
existing pin (`test_theLedgerFlowKeepsTheShippedViewOnlyWhenUnreadable`) are untouched.

**Test**: new `test_theLedgerFlowReadsItsStoreOnceInInitNotOnAppear` — asserts
`RedesignLedgerFlow.swift` declares `init(destinationName: String, charityName: String?)` and no
longer contains `.onAppear`; asserts `HomeView.swift` constructs `RedesignLedgerFlow(` exactly
twice, each passing the same `destinationName`/`charityName` expressions.

**Mutant**: reverted `RedesignLedgerFlow` to its pre-fix `.onAppear`-reading shape (still valid
Swift on its own) while leaving `HomeView.swift`'s two call sites on the new
`destinationName:`/`charityName:` shape — this does not merely fail the new pin, it fails to
BUILD (`HomeView.swift:773: error: cannot convert value of type 'ScenePhase' to expected argument
type '(_, _)'` was the actual first diagnostic reported, downstream of the real mismatch: the
reverted `init()` no longer accepts the two parameters `HomeView.swift` now always passes) —
confirming the two files are now load-bearing on each other in the way the fix intends: reverting
one without the other cannot compile, let alone pass. Restored by inverse edit (`cp` from a
pre-mutant backup), confirmed `diff` empty against the pre-mutant file.

### 7. Citations

`Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift` (`attestVisible`'s doc
comment, ~`:118`) and `Tithe/Screens/Redesign/ObligationScreens.swift` (`FulfillScreen
.attestVisible`'s doc comment, ~`:321`) both cited `HomeView.swift:924` for the shipped attest
visibility rule. Checked: `HomeView.swift:924` lands inside the unrelated `.repair` hero case
(`headline: CopyBank.ScreenTimeFailure.headline(for: failure), ...`) — not the attest rule at all.
The actual rule is `HomeView.swift:992`: `let capability = lastCheckCapability.flatMap { $0 ==
.available ? nil : $0 }`, inside the `.pending` hero case, reading Home's own `@State
lastCheckCapability` (declared `:164`), which mirrors `settlementService.lastWitnessCapability`
in-process (refreshed at `:1272` after each check). Both comments corrected, each with a dated
correction noting the old citation was wrong and naming what it actually was.

### Tests run (this fix wave)

Focused classes, `tithe-p3-sim` (`21BBED78-8619-4DEC-863D-BC0822AC0764`), DerivedData
`tithe-redesign-p3`:

```
Test Suite 'HomeCopyPinTests' passed — Executed 4 tests, with 0 failures
Test Suite 'HomeScreensPinTests' passed — Executed 14 tests, with 0 failures
Test Suite 'NodePairIdentityPinTests' passed — Executed 3 tests, with 0 failures
Test Suite 'ObligationScreensPinTests' passed — Executed 13 tests, with 0 failures
Test Suite 'RedesignHomeFlowPinTests' passed — Executed 3 tests, with 0 failures
Test Suite 'RedesignObligationFlowPinTests' passed — Executed 11 tests, with 0 failures
Test Suite 'RedesignObligationMappingTests' passed — Executed 11 tests, with 0 failures
Test Suite 'TitheTests.xctest' passed — Executed 59 tests, with 0 failures (0 unexpected) in 0.115s
** TEST SUCCEEDED **
```

(`RedesignObligationFlowPinTests` grew 9 → 11 tests: the two new pins for items 3 and 6.
`ObligationScreensPinTests`/`HomeScreensPinTests`/`HomeCopyPinTests`/`RedesignHomeFlowPinTests`/
`NodePairIdentityPinTests` all still pass unchanged — no defaults moved.)

Debug build: the same `xcodebuild test` invocation builds the `Tithe` scheme for
`Debug-iphonesimulator` before running; **BUILD SUCCEEDED** (implicit in `** TEST SUCCEEDED **`
above — a failed build would have reported `Testing cancelled because the build failed`, as
actually happened and was caught during item 6's mutant, below).

Re-ran the same seven suites after every mutant was restored: identical 59/0 result, confirming no
mutant leaked into the final tree.

### Fixture `cmp`, before (`5a675ea`) vs after (this commit)

Built `5a675ea` in a disposable worktree (`git worktree add /private/tmp/tithe-5a675ea 5a675ea`,
its own DerivedData `/private/tmp/tithe-5a675ea-dd`, removed after capture:
`git worktree remove /private/tmp/tithe-5a675ea --force`), captured all six nodes via
`-titheScreen <node>` (fresh install per launch, status bar pinned 9:41), then captured the same
six from this fix wave's build (`tithe-redesign-p3`) the same way:

| node | cmp | 
|---|---|
| `obDayTen` | byte-identical |
| `homeEmpty` | byte-identical |
| `obOutstanding` | byte-identical |
| `obVerified` | byte-identical |
| `fulfill` | byte-identical |
| `ledger` | byte-identical |

All six fixture-route captures are byte-identical before and after — confirms every behavior
change in this fix wave is gated on the live route (`respectsBottomInset: true`, the seeded/live
`FulfillScreen.workingLabel`/`RedesignLedgerFlow.init` paths) and touches nothing the fixture
route renders.

### Live captures (after the change)

Both at `scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/build/shots/`:

- **`obDayTen-live-final.png`** — `SIMCTL_CHILD_TITHE_SESSION_PHASE=idle`, `-titheSeedHomeDebtDays
  8`. Shows the Day-7 card's window line reading **"carried 8 days"** (item 4's fix) for an 8-day
  seeded debt, and the card's third row visible scrolled up toward the translucent tab bar (item
  1/2's scroll fix — the column now scrolls on the live route, so this row is reachable instead of
  clipped off).
- **`obPending-live-final.png`** — `SIMCTL_CHILD_TITHE_OBLIGATION_STATE=pending`. Shows
  `ObPendingScreen` ($10, "On its way to savings.", Attested/Verified rows, Done pill) clearing the
  real shipped tab bar exactly as before this fix wave (a regression check for the T0 fix, not a
  new claim) — unaffected by this session's changes, still correct.

### Self-review

- `git diff --stat` against the nine money-path files named in must-fix 23 (`SettlementService.
  swift`, `ConsequenceService.swift`, `ConsequenceStore.swift`, `ObligationPolicy.swift`,
  `ObligationSurface.swift`, `DonationService.swift`, `LinkedAccountStore.swift`,
  `FitnessExitDecisionView.swift`, `ConsequenceRecord.swift`): **empty**.
- No push, reset, checkout of paths, stash, or clean used. The one destructive-looking operation
  (`git worktree remove --force`) removed only the disposable review worktree created this session
  at `5a675ea`, never touched by any edit; its own DerivedData directory was `rm -rf`'d separately.
- Every mutant in this wave was restored by inverse edit (a `cp` from a pre-mutant backup, or a
  literal string swap back) and confirmed via `diff` against the pre-mutant file, not by `git
  checkout --`.

### Concerns

- None new. Item 6's mutant surfaced that `RedesignLedgerFlow` and `HomeView.swift`'s two call
  sites are now mutually load-bearing (a reverted `init` signature fails the BUILD, not just a
  test) — noted above as a feature of the fix, not a risk, since a partial revert cannot silently
  compile.
