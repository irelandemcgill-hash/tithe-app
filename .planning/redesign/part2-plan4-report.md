# Part 2 plan 4 report: Home (eleven states), founder hard stop

Plan: `.planning/plans/2026-09-12-redesign-home.md`. Branch `redesign-2026-09`, checkout `~/Tithe`.
Start HEAD `13e5970` (plan 3 closed). Review packet: `part2-plan4-review-packet.md` and
https://claude.ai/code/artifact/24d8a530-cf5d-47eb-b45c-039b642612d4. Ledger and task notes:
`part2-plan4-task-reports/`. **Nothing merges past the packet; the founder rules first.**

## 1. Outcome

All eleven Home states are wired behind `REDESIGN_ENABLED` on the shipped state machine, with the
shipped `HomeView` kept as the orchestrator (ruling H1): its inputs, refresh, minute
re-resolution, four covers, ledger and schedule reaches and money-path obligation actions are
untouched; one flag site inside its surface renders `RedesignHomeFlow` over the resolver's
answer, renamed case for case by `RedesignHomeMapping`, with the eleven display strings built
from the values the shipped heroes read through the shipped formatters, and the shipped closures
handed to the redesign screens' new action parameters. Nine of the eleven states were captured
through Gate 4 on a simulator; two (`homeFailure`, `homeReclaimed`) are masked by shipped covers
by design (FD-33). `homeActiveBound` is unreachable until Schema V5 is enabled.

**Suite and floor.** The full iOS suite at `d809f18` measured **2151 total, 2147 passed, 4 skipped, 0 failed** (`xcresulttool`, session scratch `plan4/fullsuite2-*.xcresult`); `MIN_IOS_TESTS` 2124 -> 2151 (`38ce6ba`), arithmetic in the history line. The first full run at `43ab198` failed one house pin (`RedesignFlagPinTests.test_everyRedesignEnabledIfHasAnElse`: two of the three new flag sites lacked a bare `#else`), fixed in `d809f18`.

## 2. Eleven-state table

| node | container route | seam that selects it (live) | seeded args | seeded vs fixture | compare.mjs | recorded (G17) |
|---|---|---|---|---|---|---|
| homeFailure | masked by cover 1 | `!isAuthorized` | not capturable live | (fixture route only) | n/a | 2.02 ✓ |
| obOutstanding | `RedesignHomeScreen(.actionOutstanding)` | `TITHE_OBLIGATION_STATE=outstanding` | `-titheSeedHome obOutstanding` | 76 px | 5.28 ✗ (photo gate 4.5) | 5.64 ✗ |
| obDayTen | `RedesignHomeScreen(.idle, .alert)` | `-titheSeedHomeDebtDays 8` | `-titheSeedHome obDayTen` | 91 px | 3.94 ✓ | 4.46 ✓ |
| homeActive | `RedesignHomeScreen(.sessionActive)` | `TITHE_SESSION_PHASE=active -titheSeedHomeCoverHidden` | `-titheSeedHome homeActive` | 85 px | 6.14 ✗ | 7.14 ✗ |
| homeSoon | `HomeSoonScreen` | `-titheSeedHomeUpcoming 20` | `-titheSeedHome homeSoon` | 127 px | 2.96 ✓ | 4.09 ✓ |
| homeReclaimed | masked by the terminal cover | `phase == .completed` | not capturable live | (fixture route only) | n/a | 2.56 ✓ |
| obPending | `ObPendingScreen` | `TITHE_OBLIGATION_STATE=pending` | `-titheSeedHome obPending` | **0 px** | 1.56 ✓ | 1.62 ✓ |
| obVerified | `RedesignHomeScreen(.transferSettled)` | `TITHE_OBLIGATION_STATE=verified` | `-titheSeedHome obVerified` | 92 px | 3.99 ✓ | 4.61 ✗ |
| homeIdle | `HomeIdleScreen` | `TITHE_DEMO_DATA=1` | `-titheSeedHome homeIdle` | 111 px | 1.30 ✓ | 2.14 ✓ |
| homeEmpty | `RedesignHomeScreen(.empty)` | no history | `-titheSeedHome homeEmpty` | 81 px | 4.35 ✗ (text gate 2.5) | 4.99 ✗ |
| homeUnreadable | `RedesignHomeScreen(.unreadable)` | a corrupt ledger blob in the container | `-titheSeedHome homeUnreadable` | 92 px | 3.88 ✗ | 4.45 ✗ |

Every launch carried `TITHE_SESSION_PHASE=idle` (or the state's own value) so the auth and
paywall gates step aside (`debugSessionPhaseActive`). No compare.mjs value got worse; the four
that fail their gate failed before wiring by the same screen-build residuals (photography
placeholders and the outline stroke, `coverage-matrix.md:47-57`).

**The seeded-vs-fixture residual.** Fixture-vs-fixture relaunch: 0 px. Seeded-vs-fixture through
Gate 4: 76 to 127 px on eight of nine nodes, all on glyph edges (bounding boxes span the header
row and the hero text; photograph and geometry identical); the one non-photo node is 0 px. The
tab shell's hosting shifts text rasterization by a sub-pixel phase. Recorded under FD-33 as a gate
question for the founder, not tuned. Live-route captures (`<node>-live.png`, real date, monogram
and the shipped bar) filed beside every seeded capture.

## 3. Live walks

Not walked interactively (the simulator integration is blocked on the developer-directory switch,
plan 3 S4). What stands in: every closure the redesign screens receive is the shipped hero's own
expression, copied line for line into `HomeView.redesignActions` (*verified-in-code*); the
nine live-route captures prove the seams put the real resolver in each state (*verified by
capture*); the mapping and the seed parses are pinned (*verified by test*). The tap paths
themselves are *not-yet-walked* and are the first item once the switch is made.

## 4. Gap Audit disposition (G1 to G17)

| G# | disposition |
|---|---|
| G1 | Done, Task 2 (ruling H1). |
| G2 | Done, Task 1 (`RedesignHomeMapping.state/standing`, 11 + 4 rows pinned). |
| G3 | Done, Task 1 (`content`, `dateLabel`, `monogram`; rulings H3, H4). |
| G4 | Done, Tasks 1 and 2 (additive action parameters; closures passed through). |
| G5 | Carried, **FD-31** (Founder); the wiring invokes the right shipped action. |
| G6 | Done, Tasks 1 and 2 (ruling H2, `showsTabBar`). |
| G7, G8 | Held by H1: covers, destinations and refresh untouched. |
| G9 | Carried, **FD-32** (Designer / Founder). |
| G10 | Done, Task 1 (ruling H5); the reclaimed widget is never shown live (`.completed` is never an early exit). |
| G11 | Reframed: the terminal cover masks the state entirely, **FD-33**. |
| G12 | Recorded; the locked pair renders. |
| G13, G14 | Done, Task 2. |
| G15 | Carried to the Worthy Habits plan; the count maps. |
| G16 | Done, Task 2 (ruling H6, four seeds). |
| G17 | Recorded; no value worse. |

## 5. Rulings and session rulings

H1 to H8 as written in the plan (H8 added in Task 1: the outstanding figure is joined to the
session that ended within 120 s of the record's trigger, else absent). Session rulings S1 to S6
in `part2-plan4-task-reports/sdd-ledger.md`, including the `simctl defaults` finding: writes to a
group domain land in the simulator user's preferences, not the app-group container.

## 6. Suite, floor, ship check

Suite and floor as in §1 (2151, `38ce6ba`). `bash scripts/ship-check.sh` at `38ce6ba` with the
script's defaults, after `xcrun simctl erase` on the default `iPhone 17` device: **PASS**. iOS
2151 executed, 4 skipped, 0 failures; backend 104/104; Release build clean; clamp guard clean.
Log: session scratch `plan4/ship-check-plan4b.log`. The attempt before it, same commit and same
defaults but on the device as left after the day's capture launches, died in the test runner
("hung before establishing connection", zero tests), the fifth such hang today. The pattern
across all of them: a simulator that has been booted and driven by `simctl launch` (with a
status-bar override) since its last erase hangs the runner under the gate, while direct
`xcodebuild test` by device id on the same simulator passes; an erased device passes the gate
first time. Rule for this machine, superseding plan 3's S7: erase the gate device before a ship
check. Ledger S8.

## 7. Commits on the lane

`3e99c6c` (the plan), `548216e` (Task 1, mutants a to e), `63bf613` (Task 2, mutant f),
`43ab198` (Task 3, the packet), `d809f18` (the flag-pin fix), `38ce6ba` (floor 2151), then this report's commit.

## 8. Carried items, with owners

- **Founder (the hard stop):** rulings H1 and H2; FD-31 (CTA labels, attest affordance); FD-32
  (record sheet modules, the reclaimed variant's Done and Protect more, the em dash); FD-33 (the two
  masked states, and the in-shell capture gate); the "T" monogram fallback; the developer-directory
  switch so the tap paths can be walked.
- **Designer:** the record-sheet modules if FD-32 keeps them; the three obligation labels if FD-31
  keeps them; the Day-7 card's destination (`obDebtSettle`, still unwired in the shipped code).
- **Eng, next:** the live walks; then the Session loop (the second hard stop), which owns the
  covers that mask two Home states.
