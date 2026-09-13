# Part 2 plan 6 report: Obligation (four nodes)

Plan: `.planning/plans/2026-09-13-redesign-obligation.md`. Branch `redesign-2026-09`, checkout
`~/Tithe`. Start HEAD `2885c95` (fix plan 17/19 closed, floor 2185). Ledger and task reports:
`part2-plan6-task-reports/`. Obligation is not a founder hard stop (C5 names only Home and
Session loop); this plan ends in a report with a short founder note, not a review packet —
nothing merges past the Session-loop packet regardless.

## 1. Outcome

All four Obligation nodes are wired behind `REDESIGN_ENABLED` inside the shipped `HomeView`
orchestrator, with the money path itself untouched: `fulfill`, `ledger`, and `obDebtSettle` are
pushes off Home through `navigationDestination`s Home already owns (rulings O1, O2, O7);
`obLapsed` is an in-shell Home surface, the same seam `ObPendingScreen` uses for `.pending`
(ruling O3). Every claim and attest call is a pass-through of the two shipped
`SettlementService` entry points Home itself already calls
(`settle(record:userId:)`, `HomeView.swift:1166`; `attestWithLiveCapability(record:userId:)`,
`:1176`), pinned by source scan (`RedesignObligationFlowPinTests
.test_theClaimAndTheAttestMakeExactlyTheShippedCalls`). Not one line of `SettlementService`,
`ConsequenceService`, `ConsequenceStore`, `ObligationPolicy`, `ObligationSurface`,
`DonationService`, `LinkedAccountStore`, or `FitnessExitDecisionView` changed on the lane
(`git diff --stat` against those eight files, checked at every task and again for this report,
is empty). Must-fix 18 (in-shell nodes losing their bottom control under the shipped tab bar)
and must-fix 20 (the Day-7 card's literal "carried 10 days") are both closed. The FD-6 give
routing (open a donation flow, close the Fitness debt on completion) is staged as a proposal,
never wired on the lane — Continue on the give card pops and writes nothing, exactly as the
plan's ruling O7 describes.

**Suite and floor.** The full iOS suite at this plan's final commit: 2205 total, 2201 passed,
4 skipped, 0 failed (§6). `MIN_IOS_TESTS` 2185 → 2205. Ship check PASS with the script's
defaults on an erased `iPhone 17`.

**Captures.** Of the four nodes, three are byte-identical seeded-vs-fixture through the real
push (~~`ledger`, `obDebtSettle`, and `fulfillNotLinked` after two fix rounds~~ `ledger`,
`obDebtSettle`, and `fulfillNotLinked` after Task 2's fix round 1. *(Corrected 2026-09-13,
Task 3 fix round 1: the not-linked capture closed under F4 in fix round 1; F5 in fix round 2
changed the linked INTO fallback and the seeds' keychain clearing.)*); `obLapsed`
(in-shell) differs by 266 px (0.008%), isolated entirely to the back chevron FD-33's own
ruling names as the expected divergence (`showsBack: false` in-shell vs the fixture's default
`true`) — closer than FD-33's glyph-edge-or-byte-identical gate asks for. Against the drop
references: `fulfill` 1.70%, `ledger` 1.02%, `obDebtSettle` 0.91%, `obLapsed` 2.49% (fixture-only
1.30%) — all within FD-11's thresholds, with FD-11 band attribution recorded for everything over
its 1.0% floor (§2).

**A cross-task gap, found and closed inside this task.** The full suite had not run since
before Task 0 (`2885c95`) — Tasks 0 through 2 verified with focused suites only, per their own
reports. Task 3's first full run (2205 total, 1 failed) caught a stale pin:
`HomeCopyPinTests.testEveryHomeStateCarriesItsPrototypeCopyByteVerbatim` still cited
`HomeScreen.swift` for the literal `"carried 10 days"` after Task 1 (`ded202c`) correctly moved
that literal into `ScreenFixtures.swift` (closing must-fix 20's live behavior while keeping the
fixture route byte-identical). Commit `227ccbc` re-cited that one pin row to `file: fixtures`
— a test-only, two-line change, not an app-code fix — and the suite went green (§5, §6).

## 2. Four-node table

| node | route / seam | seeded vs fixture | compare.mjs | recorded |
|---|---|---|---|---|
| `fulfill` | push off Home (`RedesignFulfillFlow`, `isPresentingFulfill`); reached from `completeTransfer` on both `obOutstanding`'s CTA and `obLapsed`'s "I've made the transfer" (ruling O2) | ~~`fulfillNotLinked`: byte-identical (after fix round 2's fallback, F5a/F5b)~~ `fulfillNotLinked`: byte-identical (closed in fix round 1, F4: `ObligationSeed.forcesAttestVisible`). *(Corrected 2026-09-13, Task 3 fix round 1: the not-linked capture closed under F4 in fix round 1; F5 in fix round 2 changed the linked INTO fallback and the seeds' keychain clearing.)* `fulfillLinked`: no fixture counterpart — the Debug router's one `.fulfill` node is fixed to the not-linked link state | `fulfill` (not-linked, fixture-only): 1.70% ✓, FD-11 band attribution: sub-pixel font-hinting/anti-aliasing gap, not layout/color/content | walked live (`obOutstanding` → fulfill push renders; `f5a-repro` confirmed and fixed the empty-INTO bug found on the walk) |
| `ledger` | push off Home (`RedesignLedgerFlow`); Home's two `LedgerView()` destinations under the flag render it (ruling O1); `loadAllWithStatus().isUnreadable` falls back to the shipped `LedgerView` (ruling O6) | byte-identical | 1.02% ✓, FD-11 attributed | walked live ("View details" from `obLapsed` → ledger push; the seeded record read OUTSTANDING there — must-fix 22, a shipped policy gap, not a plan 6 defect) |
| `obDebtSettle` | push off Home (`RedesignDebtSettleFlow`); the Day-7 card tap sets `isPresentingDebtSettle` (ruling O7); Release: nothing presented, as today | byte-identical | 0.91% ✓ (under FD-11's 1.0% attribution floor, no attribution needed) | walked live (Day-7 card → push, "CARRIED 8 DAYS"; Continue (carry) → pop to Home, nothing written) |
| `obLapsed` | in-shell Home surface (ruling O3), the same seam `ObPendingScreen` uses for `.pending`; rendered when `RedesignHomeVariants.outstandingIsLapsed` | pre-fix: **not** byte-identical / not glyph-edge-only (7.955%); after fix round 1's F2 (`TitheGroundScreen.respectsBottomInset`) and F3 (the seed-mode capture route): **266 px differ (0.008%)**, isolated entirely to the back-chevron box (`showsBack: false` in-shell vs the fixture's `true` default) — the ONE divergence ruling O3 itself names as expected. Meets FD-33's gate | 2.49% ✓ (barely under the 2.5% ceiling; fixture-only comparison 1.30%, the remaining ~1.2% is the in-shell tab-bar/no-chevron divergence) | walked live ("View details" → ledger push, confirming must-fix 22 on the real device path) |

Not walked: the claim's confirm-on-my-word / attest path (needs a signed-in member with a
non-available witness capability, per the plan's Task 3 brief); the give card beyond its pop
(FD-6, staged as a proposal, never wired).

## 3. Live walks

Walked 2026-09-13 on `tithe-p3-sim`, captures in `.planning/redesign/walks-2026-09-13/`:

- `obOutstanding` → "Complete transfer" pushed `fulfill` live. First walk found the INTO row
  empty (`fulfill-live-push-into-empty-F5.png`) because `settlementService.hasLinkedDestination`
  read true (a leftover SOURCE-role Keychain account survived uninstall) while
  `LinkedAccountStore().loadDestination()` returned nil. Fixed in fix round 2 (F5a: a fallback
  `fulfillRowValues` function; F5b: `ObligationSeed` clears both Keychain roles before any
  node-specific write) and reproduced-then-fixed with a scratch repro (`f5a-repro.png`).
- `obLapsed` → "View details" pushed the ledger live (`ledger-live-push-mustfix22.png`): the
  lapsed record read OUTSTANDING there — `SettlementService.runWitnessMaintenance`
  (`:295-303`, run on every `.active`) applies `ObligationPolicy.lapse` to a `.lapsed` record,
  which clears `claimedAt` but `ObligationPolicy.state(of:now:)` never reads the resulting
  `lapsedAt`, so the record resolves back to `.outstanding` after the first foreground. This is
  the shipped policy gap registered as **must-fix 22**, not a plan 6 wiring defect — it affects
  the shipped ledger's own lapsed caption exactly as much as the redesign's.
- The Day-7 card → `obDebtSettle` live with "CARRIED 8 DAYS" (`obDebtSettle-live-push.png`);
  Continue (carry) popped to Home, nothing written, matching ruling O7/G19.
- **Added 2026-09-13 (plan 6 final review).** The `obLapsed` row's byte-identical `cmp` in §2
  (266 px, 0.008%) compares two captures that both take Home's SEED-MODE branch
  (`respectsBottomInset: false`, `-titheSeedObligation obLapsed`'s own route through
  `HomeScreen.swift`'s fixture-shaped construction) — it therefore never exercises F2's
  `TitheGroundScreen.respectsBottomInset` conditional at all, only the pre-existing fixture path.
  The thing F2 actually fixed (the in-shell node clearing the real shipped tab bar) rests entirely
  on the separate TRUE in-shell live capture, `obLapsed-live.png`
  (`SIMCTL_CHILD_TITHE_OBLIGATION_STATE=lapsed`, no seed flag, `capture-obligation.sh`'s own
  comment says as much) — that capture, not the byte-identical `cmp`, is F2's actual evidence.
- `obPending` and `obDayTen` after Task 0's fix (`obPending-live-fixed18.png`,
  `obDayTen-live-scrolled-fd44.png`): the Done pill and the Day-7 card's full three-row content
  (including the previously-unreachable "Keep it open, or settle it another way" row) both clear
  the shipped tab bar; the bar renders dark over every in-shell node.

**Not walked:** the claim's "Confirm on my word" (attest) path — it needs a signed-in member
whose last witness check returned a non-available capability, which this session's seeded
routes cannot produce without a live Plaid/Dwolla witness check; and the give card beyond its
pop (FD-6, unwired by design).

## 4. Gap Audit disposition (G1 to G23)

| # | disposition |
|---|---|
| G1 | Closed before this plan started, by fix plan 17/19 (`3824374`) — Home now refreshes on `consequencePhase == .confirmed`. Outside this plan by ownership, as the plan text said. |
| G2 | Ruling O2, Task 2: `completeTransfer` pushes `RedesignFulfillFlow` instead of calling `settle` directly; the flow's own CTA makes the identical call. |
| G3 | Task 1: `fulfillRows(linkState:amount:source:destination:)`; Task 2's ruling R-b: `accountLabel(institution:type:)` ("Chase Checking"), not `LinkedAccount.displayName` (which appends the mask). |
| G4 | **FD-39**, carried: the not-linked node still claims (matching the shipped `FulfillSheet`); no link control is drawn. |
| G5 | Task 1: `attestVisible(capability:)` mirrors the shipped rule (`HomeView.swift:924`); ruling O4 hides the secondary link unless the witness cannot operate. Alternative (always-drawn, refusal shown) is **FD-40**. |
| G6 | Ruling O5: every `SettleResult` pops through the shipped `applyObligationResult`; Home re-resolves. Failure/withdrawal notice draws are **FD-40**. |
| G7 | Task 2, ruling O3: `obLapsed` renders in-shell when `RedesignHomeVariants.outstandingIsLapsed`; ~~the seven-day fact and the gate's reason are restored under the flag~~. **Correction, 2026-09-13 (plan 6 final review):** closed in wiring; not reachable in practice until must-fix 22 lands (the shipped `SettlementService.runWitnessMaintenance` rewrites a lapsed record to outstanding on the next foreground, `Tithe/Services/SettlementService.swift:295-303`), dated. |
| G8 | Task 1: `ObLapsedScreen.showsBack = false` in-shell (nothing is behind the node); Task 2 controller check confirmed the reference PNG itself draws the chevron, so the omission is a ruled divergence (O3), not a capture error. |
| G9 | Recorded, unchanged: a refused session start is silent on the shipped Home too; owner Eng mainline. `obLapsed` states the reason before the tap, which is the design's own answer to the gap. |
| G10 | Task 2: Home's two `LedgerView()` sites render `RedesignLedgerFlow` (ruling O1). Settings' and the paywall's `LedgerView()` sites are recorded, kept shipped — other sections' seams. |
| G11 | Task 1: `ledgerLabel`/`ledgerStatus`/`ledgerNote` mapping functions, P-6/P-7/P-8, all pinned against the five-row fixture. |
| G12 | Task 1: `ledgerRows` flattens `LedgerView.groupByDate(records).flatMap(\.1)` — the shipped newest-first order. |
| G13 | **FD-41**, carried: a second outstanding record has no per-row `fulfill` reach under the flag. |
| G14 | Task 2, ruling O6: `loadAllWithStatus().isUnreadable` → the shipped `LedgerView`; empty renders `LedgerScreen(rows: [])` with no dedicated empty-state draw yet. A drawn empty node and a redesign unreadable state are **FD-42**. |
| G15 | Task 2: `doneAction`/`backAction` both pop. |
| G16 | Task 2, ruling O7: the Day-7 card's tap is `RedesignDebtSettleFlow`'s destination; walked live. |
| G17 | Task 1 (P-5, `carriedEyebrow`); Task 2 closes must-fix 20 by threading `CopyBank.Home.carriedDaysLabel(daysCarried)` into `content.carriedWindowLabel`, read at `HomeScreen.swift:677`. |
| G18 | Task 1: `ObDebtSettleScreen.Choice`, `@State selected` fed by the deck's `onSettle`, the exact `FitnessExitScreen` precedent; pinned (`test_theChoiceMirrorsTheDeckOrder`). |
| G19 | Task 2: Continue on carry pops, writes nothing — the debt stays open with its stored `startDate`, unchanged from today. |
| G20 | Task 3: staged as a proposal (`.planning/proposals/2026-09-13-fitness-debt-give-instead.md`), **FD-6**. Continue on give pops and writes nothing on the lane. |
| G21 | Task 0 (must-fix 18): `respectsBottomInset` on the four in-shell screens plus `TitheGroundScreen` (fix round 1's F2); the standard Home column now scrolls on the live route so the Day-7 card's third row is reachable (fix round 1); residual scroll-under-the-status-bar recorded as **FD-44**, not a plan 6 defect. |
| G22 | Task 2: `ObligationSeed` (`#if DEBUG`), the five fixture ledger records (Aug 2/9/14/18 + now−2h), a seeded linked pair, `TITHE_WITNESS_LAUNCH_EPOCH` documented (and confirmed functionally inert for the ledger route specifically), auto-presentation on Home's appear for `fulfillLinked`/`fulfillNotLinked`/`obDebtSettle`; ~~`obLapsed` reuses the existing `TITHE_OBLIGATION_STATE=lapsed` seam~~. **Correction, 2026-09-13 (plan 6 final review):** `obLapsed` seeds through `ObligationSeed`'s own `case "obLapsed"` (`Tithe/Debug/ObligationSeed.swift:81`, listed in `ObligationSeed.nodes` at `:22`), not the `TITHE_OBLIGATION_STATE=lapsed` seam — the two are separate, DEBUG-only seeding paths that happen to reach the same state. |
| G23 | None needed: every state is derived from the store on `refresh()`; a relaunch mid-flow lands on Home, which re-resolves, unchanged. |

## 5. Rulings, session rulings, mutants

**Plan rulings (controller, founder can reverse):** O1 (the ledger seam) through O8 (seeds feed
inputs, never strings) — text in `.planning/plans/2026-09-13-redesign-obligation.md`, applied as
cited in §4 above.

**Controller/session rulings** (full text: `part2-plan6-task-reports/sdd-ledger.md`):
- Pre-flight: T2 adds `respectsBottomInset` to `ObLapsedScreen` too (a sixth site, Task 0's pin
  count 5 → 6); T3's floor base is the measured 2185 (the fix-plan-17/19 total), not 2181 as the
  plan's prose said.
- Task 1/Task 2 seam: `LinkedAccount.displayName` appends the mask; Task 2 formats fulfill rows
  through a new pure `accountLabel(institution:type:)` instead (ruling R-b).
- Task 2's `fileIsUnchangedSince` git-backed pin was ruled infeasible inside a simulator test
  bundle (no `Process` spawn); the diff-scope pin became a source scan plus a controller-run
  `git diff --stat` at review (ruling R-a).
- `TitheGroundScreen` gains `respectsBottomInset` and owns the conditional itself (ruling R-c);
  `ObLapsedScreen` passes it through — closing the "View details" quiet link's loss under the
  shipped tab bar in-shell.
- Every `#if REDESIGN_ENABLED` site carries a bare `#else` even where its enclosing function only
  ever compiles under an outer flag (ruling R-d) — the six new `HomeView.swift` sites this plan
  adds are documented as six sites for that reason, bringing the file's total from 11 to 17.
- Controller-confirmed fix items F1 (revert `ConsequenceRecord: Hashable`, present the fulfill
  push via `navigationDestination(isPresented:)` like the debt-settle site, not `item:`), F2
  (`TitheGroundScreen.respectsBottomInset`), F3 (`obLapsed`'s seeded capture takes Home's seed-
  mode branch so the residual is exactly the ruled chevron), F4 (`ObligationSeed
  .forcesAttestVisible` for the two fulfill seed nodes), F5a/F5b (the fulfill INTO fallback and
  the Keychain-clearing seeds) — all addressed, re-reviewed clean.
- **This report's own ruling** (2026-09-13, Task 3): the full suite was not run after Tasks 1
  and 2 (focused classes only), which let the copy pin's break reach Task 3. Ruling: from plan 7
  on, every task that changes a Redesign screen file runs `HomeCopyPinTests` and
  `ObligationScreensPinTests` alongside its focused classes.

**Named mutants**, each killed by exactly its test (task reports carry the full RED/GREEN logs):

| task | mutant | caught by | result |
|---|---|---|---|
| T0 | `ObPendingScreen`'s conditional `.ignoresSafeArea` reverted to bare `.ignoresSafeArea()` | `test_everyInShellNodeConditionsItsSafeAreaOnTheShippedBar` | killed |
| T0 (fix round 1) | the standard Home column's `ScrollView` replaced with `Group` | `test_theStandardHomeColumnScrollsOnTheLiveRoute` | killed |
| T1 (a) | `ledgerStatus` returns `("Verified", false)` for `.attested` | `test_ledgerRowsReproduceTheFiveFixtureRowsInTheShippedOrder` | killed |
| T1 (b) | `ledgerNote` drops the `"Opened "` prefix | both the fixture-rows test and `test_theNoteIsRelativeUnderADayAndADateOtherwise` | killed (two tests, both true positives) |
| T1 (c) | `attestVisible` forced to always `true` | `test_attestIsVisibleOnlyWhereTheWitnessCannotOperate` | killed |
| T1 (d) | `Choice.init(cardIndex:)` forced to `.carryForward` | `test_theChoiceMirrorsTheDeckOrder` | killed |
| T1 (e) | `carriedWindowLabel` always pluralises | `test_carriedLabelsGeneraliseTheFixtureTen` | killed |
| T2 (a) | a second `settle(record:` call added in the flow | `test_theClaimAndTheAttestMakeExactlyTheShippedCalls` | killed |
| T2 (c) | `showsLapsedNode` ignores `isLapsed` | `test_theLapsedVariantSelectsTheLapsedNodeAndNothingElseChanges` | killed |
| T2 (d) | `showsShippedView` returns `rowCount == 0` | `test_theLedgerFlowKeepsTheShippedViewOnlyWhenUnreadable` | killed |
| T2 (e) | dropped `"obLapsed"` from `ObligationSeed.nodes` | `test_everySeedNodeResolves` | killed |
| T2/F2 (ad hoc) | `TitheGroundScreen`'s conditional reverted to bare `.ignoresSafeArea()` | `test_everyInShellNodeConditionsItsSafeAreaOnTheShippedBar` (extended) | killed |
| T2/F4 | inverted `forcesAttestVisible`'s predicate | `test_forcesAttestVisibleIsTrueOnlyForTheTwoFulfillNodes` | killed |
| T2/F5a | swapped the fallback order in `fulfillRowValues` | `test_fulfillRowValuesFallBackWhenAnAccountIsMissing` | killed |
| T2/F5b | moved the Keychain-clear calls after `fulfillLinked`'s saves | `test_theSeedClearsBothKeychainRolesBeforeSavingAnyAccount` | killed |

(T2 mutant (b), the diff-scope pin, was dropped per ruling R-a — a sim test bundle cannot spawn
`git`; verified instead by a controller-run `git diff --stat` at every review, empty every time.)

### Carried from the same day's other work and the walks

Four items that touch this section's screens but were not decided by this plan's own rulings —
kept separate so O1-O8 above stay this plan's own record:

- **FD-43** — the record sheet with no record (registered by fix plan 17/19's final review,
  `redesign/walks-2026-09-13/homeSoon-live-norecord.png`); carried, not a plan 6 ruling.
- **FD-44** — the Home column and the status bar when scrolled (Task 0's re-review, this plan);
  ruling: the one-column scroll stands.
- **Must-fix 21** — the wellbeing path's analogous refresh race (recorded by fix plan 17/19's
  final review); carried, not yet exercised as a bug.
- **Must-fix 22** — a lapsed money obligation reads outstanding again after the first foreground
  (found in Task 2's controller walk, this plan); a mainline proposal, not a plan 6 defect.

## 6. Suite, floor, ship check

- Task 3's first full run (base `40d8458`, before the copy-pin fix): **2205 total, 2200 passed,
  4 skipped, 1 failed** — `HomeCopyPinTests.testEveryHomeStateCarriesItsPrototypeCopyByteVerbatim`
  (the `obDayTen` row still cited `HomeScreen.swift` for `"carried 10 days"` after Task 1 moved
  the literal into `ScreenFixtures.swift`). Reported BLOCKED per the task's own escalation rule
  ("do not fix app code"); full account in `part2-plan6-task-reports/task-3-report.md`.
- Fix: commit `227ccbc` re-cited that one `HomeCopyPinTests` row to `file: fixtures` (a two-line
  test-only change, not an app-code fix) — 4/4 `HomeCopyPinTests` green, mutant killed (an ad hoc
  revert of the citation reproduces the original failure).
- Second full run, after `227ccbc`, `tithe-p3-sim` erased first: **2205 total, 2201 passed, 4
  skipped, 0 failed** (`xcresulttool get test-results summary`, result bundle
  `scratchpad/plan6/fullsuite.xcresult`, session scratch).
- **Floor arithmetic:** 2185 (fix plan 17/19's floor) + 9 (`RedesignObligationFlowPinTests`,
  new file) + 11 (`RedesignObligationMappingTests`, new file) = **2205**, matching the measured
  total exactly. `RedesignHomeFlowPinTests` and `HomeCopyPinTests` were both modified (a count
  literal; a pin's `file:` citation) but neither gained nor lost a test function (3 → 3, 4 → 4,
  confirmed against both `2885c95` and `227ccbc`). `MIN_IOS_TESTS` 2185 → 2205
  (`scripts/ship-check.sh`); history line appended (`scripts/ship-check-history.md`).
- **Ship check**, `xcrun simctl shutdown all` + `xcrun simctl erase` on the default gate device
  (`iPhone 17`, `EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`), `bash scripts/ship-check.sh` with no
  environment overrides: **PASS** — iOS 2205/0 failures (4 skipped), backend 104/104, Release
  build clean, amount-clamp literals verified. Log: `scratchpad/plan6/shipcheck.log`; iOS log:
  the same run's embedded `xcodebuild` output (session scratch, not committed).

## 7. Commits on the lane

- `902ccff` fix(redesign): in-shell nodes respect the shipped tab bar's inset on the live route (must-fix 18)
- `9ce89c9` fix(redesign): the standard Home column scrolls on the live route so the Day-7 card's last row is reachable (must-fix 18, fix round 1)
- `ccdecc9` docs(redesign): FD-44 (the Home column and the status bar when scrolled); must-fix 18 captures
- `ded202c` feat(redesign): Obligation mapping and the four screens' parameters (plan 6 Task 1)
- `15768ea` feat(redesign): Obligation behind the flag: fulfill, ledger and debt-settle pushes, the lapsed surface, seeds, captures (plan 6 Task 2)
- `a07c8d6` fix(redesign): Task 2 fix round 1 (fulfill push without a model change, the lapsed node's inset, the seeded lapsed and not-linked captures)
- `02f92dd` fix(redesign): Task 2 fix round 2 (fulfill INTO fallback, seeds clear the keychain roles)
- `7b3381b` docs(redesign): must-fix 22 (a lapsed money obligation reads outstanding after the first foreground; a mainline proposal)
- `40d8458` docs(redesign): plan 6 Task 2 walk captures (fulfill push, ledger push, debt-settle push)
- `227ccbc` test(redesign): the Day-7 card's copy pin cites the fixture file (plan 6 Task 1 moved the literal)
- (this commit) docs(redesign): Part 2 plan 6 report (Obligation), FD-6 proposal, FD-39 to FD-42, floor 2185 -> 2205, status

## 8. Carried items, with owners

- **Founder:** FD-6 (the give-routing proposal, `.planning/proposals/2026-09-13-fitness-debt-give-instead.md`), FD-39 (a link control on the not-linked `fulfill` node), FD-40 (failure/withdrawal/relink notice draws; the attest-always alternative to ruling O4), FD-41 (a per-row `fulfill` action for a second outstanding record), FD-42 (the ledger's empty and unreadable draws).
- **Designer:** the four new FDs above each name a draw once the founder rules the underlying question; no new draw is commissioned by this report on its own.
- **Eng, next:** Other tabs (9 nodes; plan to write), Worthy Habits, Settings — the deferred live walks (the attest path, needing a signed-in member) whenever that becomes exercisable.
- **Already settled, not carried by this plan:** must-fix 17 and 19 (fix plan 17/19, landed before this plan started, `3824374`/`d6118cb`); FD-1 ("Lapsed" confirmed member-facing, in use); the Settings and paywall `LedgerView()` sites (other sections' own seams, unchanged); G9 (a refused session start is silent on the shipped Home — owner Eng mainline, recorded, not this plan's to fix).
- **Recorded, not this plan's to close:** must-fix 21 (the wellbeing path's analogous refresh race — not yet exercised as a bug, owner Eng with plan 6 or the FD-36 work); must-fix 22 (a lapsed money obligation reads outstanding again after the first foreground — a mainline policy proposal, owner Eng mainline via `.planning/proposals/`, found on this plan's own walk but explicitly not a plan 6 defect).

**Deferred minors** (from the task reports, none blocking):
- ~~The Day-7 card's live day count reads the TimelineView's minute-floored date
  (`HomeView.swift:238`) while the debt-settle eyebrow reads `Date()`
  (`RedesignDebtSettleFlow.swift:26`) — a one-minute lag once per day boundary. One-line fix
  (pass the same `Date()` the shipped card uses at `:624`) for a future fix wave.~~ **Fixed
  2026-09-13 (plan 6 final review):** `HomeView.swift:238` now reads `Date()`, agreeing with the
  shipped card (`:624`) and the debt-settle eyebrow.
- ~~A stale comment on `applyObligationResult` naming `navigationDestination(item:)`
  (`HomeView.swift` ~1261) — F1 moved the fulfill push to `navigationDestination(isPresented:)`;
  the comment was not updated.~~ **Fixed 2026-09-13 (plan 6 final review):** the comment now names
  `navigationDestination(isPresented:)` and cites the real site (`:818`).
- `pbxadd.py`'s anchor-clone regex assumes 24-hex Xcode-generated object ids and cannot clone
  from this repo's many mnemonic-short-id test files (`P9…`, `BBB…`, `AAA…`); worked around each
  time by finding a 24-hex anchor already in the right target. A latent tooling gap, not fixed.
  fixed here (out of scope for every task that hit it).
- `HomeScreen.swift` is over 400 lines (pre-existing, not grown materially by this plan beyond
  the `ScrollView` wrap and the parameter additions).
- Two iOS 26 chrome fixes live inside the new push flows (`.toolbar(.hidden, for: .tabBar)`,
  `.toolbar(.hidden, for: .navigationBar)` on `RedesignFulfillFlow`/`RedesignLedgerFlow`'s
  redesign branch/`RedesignDebtSettleFlow` — the floating tab bar does not auto-hide on a
  `NavigationStack` push, and a second back button draws behind the node's own chevron).
  Accepted, scoped, disclosed in Task 2's report. **Carried to plan 7 Task 0** (2026-09-13, plan 6
  final review): hoist the three flows' identical pair of `.toolbar(.hidden, for:)` calls into one
  shared modifier rather than repeating the pair a fourth time on every future push flow.

**Copy proposals for the founder (P-5 to P-8 and two fallbacks)** (added 2026-09-13, plan 6 final
review — these were proposed in the Gap Audit's §1 table and implemented in Task 1's mapping, but
never gathered in one place for a founder ruling; none has shipped as member-facing copy yet,
since every string below only renders under `REDESIGN_ENABLED`):

| id | string | where | source |
|---|---|---|---|
| P-5 | "Carried N days" (`obDebtSettle`'s eyebrow); "carried N days" (the Day-7 card's own sub-line) | `RedesignObligationMapping.carriedEyebrow(days:)`, `.carriedWindowLabel(days:)` | generalizes the fixture's literal "Carried 10 days" past ten; fixture value captured at N=10 |
| P-6 | "Outstanding" | `ledgerStatus` for a money record inside its window, unclaimed | the shipped `ConsequenceOutcome.ledgerLabel` for `.owed` (`LedgerView.swift:924`), design law 2026-08-28 |
| P-7 | "Settled" / "Completed" / "Carried" | `ledgerStatus` for a Fitness row (settled outcome / delivered / still open or lapsed at the ceiling); "Settled" also covers a completed cause donation | the shipped `outcomeLabel` (`LedgerView.swift:407-413`) |
| P-8 | "Opened N hours ago" (under 24h) / "MMM d" (otherwise) | `ledgerNote` | `RelativeDateTimeFormatter(.named)` for the relative form; `Date.FormatStyle` for the date form |
| fallback 1 | "Closed" | `ledgerStatus` for `.notAnObligation` — neither settled nor completed | no shipped precedent named; a plain word for a row that is not, and never was, an obligation |
| fallback 2 | "Checking" | `fulfillRowValues`'s source-account fallback, when the seeded/live pair is missing a SOURCE-role Keychain entry | the shipped `CopyBank.Obligation.putInstruction`'s own naming for the source account; the alternative is omitting the "From" row entirely, which this report does **not** recommend (Do NOT #8 — never fill an empty module with a placeholder, and an omitted row asserts less than "Checking" does about an account type Tithe cannot actually read) |

**Under the flag an unlinked member has no reach to linking** (added 2026-09-13, plan 6 final
review). Ruling O2 replaced the shipped unlinked→ledger route (`obligationPrimaryAction`,
`HomeView.swift`'s "S5-8") with the `fulfill` push for every claim, linked or not (G4). The
shipped route's CTA, "Link account", reaches `needsRelink` and draws a notice the redesign Home
does not draw at all (FD-40); ruling O1's `ledger` push has no per-row control either (FD-41,
G13). The compound effect: an unlinked member who lands on `fulfill` under the flag has no path
back to linking an account anywhere in the Obligation section — not from the node itself (G4,
draws no link control), not from the ledger (FD-41), not from the notice line Home would have
shown (FD-40, not drawn). **FD-39 is therefore the first draw the section needs** — without it,
an unlinked member is stuck claiming into an account Tithe can never verify, with no way to fix
that inside the flag. Debug-only until C7, so no member sees this today, but it is the gap the
founder's FD-39 ruling should close first among FD-39/FD-40/FD-41.

**The money-path gate has no test tripwire** (added 2026-09-13, plan 6 final review; registered as
must-fix 23, `.planning/redesign/must-fix-before-c7.md`). Ruling R-a reshaped the plan's intended
git-backed diff-scope pin into a source scan (a sim test bundle cannot spawn `git`), which is
sound for what it checks — but nothing pins the CONTENT of the money-path files against a
known-good state; only a controller-run `git diff --stat` at review catches a change, and that is
a human step, not a test. A digest pin (SHA-256 of the nine files below, pinned as constants and
updated only in a commit whose message says why) is implementable through `RedesignSourceScan`
and is owed to plan 7 Task 0: `SettlementService.swift`, `ConsequenceService.swift`,
`ConsequenceStore.swift`, `ObligationPolicy.swift`, `ObligationSurface.swift`,
`DonationService.swift`, `LinkedAccountStore.swift`, `FitnessExitDecisionView.swift`,
`ConsequenceRecord.swift`.


> **2026-09-13, after the final fix wave (`13eace9`).** The ship check re-ran green on the final tree: 2207 tests (the wave's two pins), 0 failures, backend 104, Release clean; floor 2205 -> 2207 in the close-out commit. The controller re-walked the Day-7 card on the live route: it scrolls into view with all three rows and reads "carried 8 days" (`walks-2026-09-13/obDayTen-live-scrolled-final.png`).
