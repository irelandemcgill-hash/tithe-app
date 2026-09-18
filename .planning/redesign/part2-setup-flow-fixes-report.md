# Setup-flow truth fixes — plan report (closed 2026-09-18, as of e0fcfce)

Plan: `.planning/plans/2026-09-17-setup-flow-truth-fixes.md`. Origin: three defects the founder hit on hardware in build 29's session setup (F-20, F-12, F-16). Task reports, the ledger with rulings S-1 to S-10, and the fix-wave report are archived in `part2-setup-flow-fixes-task-reports/` (copied at e0fcfce); logs and captures stay in the git-ignored workspace `.superpowers/sdd/2026-09-17-setup-flow-truth-fixes/`.

## What landed

| Task | Commits | Result |
|---|---|---|
| 1 · the review states the goal just chosen (F-20) | 71725c2, fdf3dea | `SetupFlowModel.chosenGoal` handed forward by `SessionSetupView.onGoalChosen`; the review no longer reads the App Group's last-session keys |
| 2 · the path panels name the member's own destinations (F-12) | be1718d | `CommitPathsScreen.destinations`, `RedesignSessionLoopMapping.pathDestinations` from shipped values and fallbacks only |
| 3 · the terms pill opens the chooser; a 45pt target clear of the exit control (F-16, FD-101/102) | 14d59b1, 67883b5 | button and cover under the flag; re-seed only on a real path change |
| 4 · gates and registers | f615e28, c9a0f7f | floor 2402 → 2414 |
| final fix wave | d300842, 26fe9d8, e0fcfce | the review's fallback reads what the session arms (`CompoundFitnessGoal.fromOnboarding()`): "8,000 steps", never "0 goal"; floor → 2416 |

## Gates (verified by run)

- Full suite 2416 executed / 4 skipped / 0 failed (fix wave `full.log:8508`; close-out ship check).
- Ship check PASS on an erased iPhone 17: iOS 2416/0, backend 104/104, Release build clean, amount-clamp clean (`closeout-logs/ship-check.log`).
- Fixtures `sessionSetup`, `commitPaths`, `commitReview`: byte-identical before and after every task. The seeded `sessionSetup` capture is not a cmp gate (live "Ends" clock, rows 496–509pt); plan constraint corrected.
- Twelve named mutants across the plan, each killed by its named pin's assertion, zero build-failure kills.
- Release route: the whole-plan review walked all eight hunks in the two shipped files and found every one inert or inside the flag; flag sites in `SessionSetupView.swift` = 3, pinned.
- Money-path files and the session engine: untouched. `CompoundFitnessGoal.fromOnboarding()` is READ, as two shipped screens already read it.

## What the reviews caught that the tasks missed

1. Task 1 called a live route hypothetical (Future at terms, Fitness on the chooser). Corrected in fix round 1.
2. Task 3 shipped a hit-testing modifier outside the flag, and re-seeded the slider on a same-path re-pick (a lost drag). Fix round 1.
3. The whole-plan review found the review saying "0 goal" against an 8,000-step session. Fix wave.
4. The controller's own brief gave a tap-target recipe that does not work in SwiftUI (hit testing clips to the layout frame). The implementer measured it dead and built the target by real layout.

## Carried to the founder (FD-118 unless noted)

- The terms pill's line says "Apple Health" for Fitness while the chooser names the goal: copy call.
- The pill is a third door onto Fitness that never requests Health (F-16, F-23, FD-108); bounded by the earn-back lock's refusal, not fixed.
- The chooser writes the member's DURABLE path from the terms screen, with no undo but re-picking.
- "…, change path" is now two member-facing sites of a word the Design Law has under review (FD-115 b).
- Never seen on a running app: the Future panel's linked-account display name; the 45.33pt target on hardware. Build 29 was deleted from the founder's phone on 2026-09-18 (F-26).
- Four copies of the path-destination mapping now exist (FD-104 should collapse them).

## Next, by the founder's word

"approved, run shield tasks 1-3 first, then the token plan" — `plans/2026-09-18-shield-way-out.md` Tasks 1–3, then Tasks 4–6 (strings final, D-S1 yes), and `plans/2026-09-18-token-migration.md`.
