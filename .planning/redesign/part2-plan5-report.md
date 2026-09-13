# Part 2 plan 5 report: Session loop (seventeen nodes), founder hard stop

Plan: `.planning/plans/2026-09-12-redesign-session-loop.md`. Branch `redesign-2026-09`, checkout `~/Tithe`.
Start HEAD `db4e4e7` (plan 4 closed). Review packet: `part2-plan5-review-packet.md` and
https://claude.ai/code/artifact/ed938b34-e31b-41bf-ba27-25355019bb16. Ledger and task notes:
`part2-plan5-task-reports/`. **Nothing merges past the packet; the founder rules first.**

## 1. Outcome

Every session node is a cover's content, and the six shipped covers are untouched in what they
present on and how they dismiss (ruling L1): Home's setup, active and terminal covers and
TitheApp's exit-chain, fitness-exit and consequence covers each render a redesign flow view under
`REDESIGN_ENABLED` with a bare `#else`, over the phase `SessionService` already publishes. Every
tap makes the call the shipped screen at that cover makes; the money gate is a pass-through of
`confirmTitheAndExit()` and nothing else (ruling L2), pinned. Thirteen nodes sit on a live cover:
twelve redesign screens plus the shipped terms builder for `sessionSetup` (ruling L3, FD-34).
Three nodes are OS-shield phases and one has no route; those render on the fixture route only.

**Captures** (`tithe-p3-sim`, fresh install per launch, status bar 9:41): ten of the twelve
redesign screens are byte-identical fixture route vs seeded route through the real cover;
`sessionComplete` and `conseqConfirm` differ by 14 and 22 pixels, each one channel off by one
unit on four scrim rows over the photograph (ledger S4). Against the drop references: `shield`
1.90%, `commitReview` 1.02%, `sessionComplete` 0.85%, `exitConfirm` 0.55%, all within their gates.
The shipped terms builder scores 9.93% against the node's reference, which is FD-34, not a residual.

**Suite and floor.** The full iOS suite at the plan's final commit: see §6 (xcresulttool totals);
`MIN_IOS_TESTS` 2151 → 2181. Eight named mutants, each killed by exactly its test (§5).

## 2. Seventeen-node table

| node | cover, phase | seam that selects it | each tap reaches | seeded vs fixture | compare.mjs |
|---|---|---|---|---|---|
| sessionSetup | Home setup cover, step 1 | `TITHE_SESSION_PHASE=setup` | shipped `beginSession()` → step 2 | shipped view (L3): 93.7% differ | 9.93% (the shipped view vs the node's reference; FD-34) |
| commitPaths | setup cover, step 2 | `-titheSeedSession commitPaths` | writes `selectedMethod`, advances | **0 px** | recorded 2.83% |
| commitReview | setup cover, step 3 | `-titheSeedSession commitReview -titheSeedSessionShieldedCount 14` | `SetupFlowView.commitAndStartSession` → `startSession` | **0 px** | 1.02% ✓ |
| sessionActive | Home active cover, `.active` | `TITHE_SESSION_PHASE=active` + seed | haptic no-op; `requestUnlockOptions()` | **0 px** (after S3) | 1.90% ✓ (as `shield`) |
| shield | OS panel | — | writes `earlyExitRequested` | fixture route only | 1.90% ✓ |
| shieldConfirm | OS panel | — | — | fixture route only | recorded 2.02% |
| shieldEnded | OS panel | — | — | fixture route only | recorded 1.32% |
| commitUnlock | exit-chain cover, `.earlyExitUnlock` | `TITHE_SESSION_PHASE=earlyExitUnlock` + seed | `keepReclaiming()` / `endNow()` | **0 px** | recorded 3.68% |
| exitPending | `.earlyExitPending` | seed | `reapplyShields()` / hold → `confirmEarlyExit()` | **0 px** | recorded 0.84% |
| exitConfirm | `.earlyExitConfirm` | seed | `confirmTitheAndExit()` / `reapplyShields()` | **0 px** | 0.55% ✓ |
| sessionComplete | Home terminal cover, `.completed` | seed | `returnToIdle()` | 14 px, scrim ±1 | 0.85% ✓ |
| fitnessExit | fitness cover, `.fitnessExitDecision`, first break | seed | card 0 `chooseFitnessDebt()`, card 1 `reapplyShields()` | **0 px** | recorded 2.05% |
| conseqActive | terminal cover, `.earlyExit` on Fitness | seed (stored debt) | `returnToIdle()` | **0 px** | recorded 1.32% |
| conseqCompleted | `.fitnessConsequenceCompleted` | seed | `returnToIdle()` | **0 px** | recorded 0.92% |
| conseqExpired | `.fitnessConsequenceExpired` | seed (debt −3 days) | `returnToIdle()` | **0 px** | recorded 1.09% |
| conseqConfirm | cover 5, `.confirmed` | seed forces the cover binding in TitheApp | `ConsequenceConfirmationView.acknowledge` | 22 px, scrim ±1 | recorded 1.68% |
| sessionSetupDark | no route | — | — | fixture route only | recorded 3.58% |

"-live" captures (the 2026-07 seam's own values) exist for `sessionActive`, `commitUnlock`,
`exitPending`, `exitConfirm`, `sessionComplete`; they differ from the seeded ones only in the
figures (0.5 to 0.7% each, ledger S5).

## 3. Live walks

~~Deferred with the Home walks until the developer directory is switched (the iOS Simulator tool
needs it). The seeded captures went through the real covers with the real engine phase set by the
existing DEBUG seam; the CTA wiring is covered by the pins in §5, not by a walk.~~

**Walked 2026-09-13** (`part2-live-walks-2026-09-13.md`): idle → terms → paths → review → slide →
active → unlock → pending hold → money gate → cover 5 → Done, every CTA reaching the state §2
names. One finding corrects this report and the plan: the trigger is NOT awaited before
`.earlyExit` (`SessionService.swift:610-618`, an unawaited `Task`), so under L9 Home refreshes
before the record lands and shows idle over an owed record after Done (W1, must-fix 17). §4's G17
line ("covered by L9's auto-return") is wrong for the same reason. Not walked: `fulfill`, the
Fitness exit, the return paths, the natural end.

## 4. Gap Audit disposition (G1 to G22)

| # | disposition |
|---|---|
| G1 | Home's `beginSetupFlow` unchanged; the cover's content is the seam. |
| G2 | Ruling L3, **FD-34**: the shipped terms builder stays; the node is router-only and draws no app picker. |
| G3 | `sessionSetupDark` Debug-only, recorded. |
| G4 | Ruling L4: linear order kept; the spec's "returns to the terms" recorded. |
| G5 | Task 1: four cells from live reads; `CommitReviewScreen.headline` parameter; P-1. |
| G6 | `SetupFlowView.commitAndStartSession` extracted as a static, body unchanged (pinned). |
| G7 | Ruling L6; `ShieldScreen.progress`; P-2 for the name; **FD-35** for the hide affordance. |
| G8 | Ruling L5: OS-shield phases are references, not routes. |
| G9 | Ruling L7: tiles follow the spec; divergence recorded. |
| G10 | Wired; the node's own 900 ms hold. |
| G11 | Ruling L2: pass-through; philanthropy headline names the charity; fitness headline unreachable live. |
| G12 | Ruling L9, **FD-37**: no in-app money terminal; auto-return; cover 5 carries the confirmation. |
| G13 | Ruling L11, **FD-38**; P-4. |
| G14 | Task 1: `FitnessExitScreen.Choice`, `TitheSwipeDeck.onSettle`; ruling L8; **FD-36**. |
| G15 | Ruling L8; `ConsequenceCarriedScreen.windowLabel`; the earn-back/carry-forward semantic gap recorded under FD-36. |
| G16 | Ruling L10; **FD-33 carried** with the alternative seam specified. |
| G17 | Covered by L9's auto-return; noted under FD-37. |
| G18–G20 | None; shipped behaviour stands. |
| G21 | `SessionSeed`, the seam extension inside `#if DEBUG`, `OnboardingState`'s seed hook. |
| G22 | Ten byte-identical; two within one unit on the scrim; three OS nodes fixture-only. |

## 5. Rulings, session rulings, mutants

Rulings L1 to L12 and session rulings S1 to S7: `part2-plan5-task-reports/sdd-ledger.md`.

Named mutants, each run against exactly its test (session scratch `plan5/m-*.log`):

| mutant | change | caught by | result |
|---|---|---|---|
| a | review headline drops its period | `test_reviewHeadlineSpellsWholeHoursAndFallsBackToTheFigure` | killed (6 failures) |
| b | clock label stops padding minutes | `test_clockLabelPadsMinutesAndDropsSeconds` | killed (3) |
| c | unlock tiles multiply elapsed time | `test_unlockTilesFollowTheSpecDurationTimesFourAndFiftyTwo` | killed (2) |
| d | every card index reads as carry-forward | `test_fitnessExitChoiceMirrorsTheDeckOrder` | killed (1) |
| e | the one-day window line pluralises | `test_windowLineSingularAndClosed` | killed (1) |
| f | a second engine call rides on the money gate | `test_theMoneyGateMoveActionMakesExactlyTheShippedCallAndNothingElse` | killed (1) |
| g | the L9 auto-return inverts its method guard | `test_aMoneyEarlyExitPresentsNoCoverAndReturnsToIdleWhileEveryOtherTerminalPresents` | killed (7) |
| h | the terminal switch gains a `default:` | `test_theTerminalFlowAndTheFlaggedExitChainSwitchExhaustively` | killed (9) |

## 6. Suite, floor, ship check

- First full run at `bdf1077`: 2181 total, 2176 passed, 1 failed, 4 skipped. The failure was
  plan 4's own count pin (`RedesignHomeFlowPinTests.test_homeViewFlagSitesEachCarryAReleaseBranch`,
  "exactly three flag sites"): plan 5 adds six to `HomeView`. Updated to nine, naming them.
- Second run: the runner hung after the build (no test output for an hour), the S8 mode from
  plan 4; `xcrun simctl erase` on `tithe-p3-sim`, rerun.
- Final run (after the erase): **2181 total, 2177 passed, 0 failed, 4 skipped** (`xcresulttool`, session scratch `plan5/fullsuite3-*.xcresult`).
- `MIN_IOS_TESTS` 2151 → 2181 (`scripts/ship-check.sh`).
- Ship check, defaults only: the first attempt (gate device erased, the lane simulator still booted beside it) timed out "while preparing execution worker" and failed; every simulator shut down, the gate device erased again, rerun alone: **PASS** (iOS 2181/0 failures, backend 104/104, Release build clean, clamp literals). Ledger S8.

## 7. Commits on the lane

- `bdf1077` feat(redesign): Session loop behind the flag inside the shipped covers; seeds; thirteen seeded captures (Tasks 1–2)
- `af13204` fix(redesign): HomeView flag-site count pin names plan 5's six sites (three -> nine)
- `47d2e00` chore(gate): bump iOS test floor 2151 -> 2181 (plan 5 pins)
- (this commit) docs(redesign): plan 5 report, packet, ledger; register FD-34 to FD-38; must-fix items 12 to 16; status

## 8. Carried items, with owners

- **Founder:** the packet's rulings (L2 pass-through or the shipped gate view; L3/FD-34; FD-35;
  FD-36 with FD-3; FD-37; FD-38 with P-4; FD-33 with the hide-the-cover seam; P-1 to P-3; L7).
- **Designer:** the shield's hide affordance (FD-35), the fitness-exit variants if kept (FD-36),
  a money terminal if wanted (FD-37), a state-driven terms builder if commissioned (FD-34).
- **Eng, next:** Obligation (4 nodes), then Other tabs, Worthy Habits, Settings; the deferred
  live walks once the developer directory is switched.
- **Must-fix list:** items 12 to 16 (`redesign/must-fix-before-c7.md`).
