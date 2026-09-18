# Scheduled blocks are sessions — plan report (closed 2026-09-18, as of `9d22979`)

Plan: `.planning/plans/2026-09-18-scheduled-blocks-are-sessions.md`. Origin: FD-119, the founder's
ruling that rejected the shield plan's Task 5 as wrong logic — "a scheduled block IS a session" —
plus FD-113 (a scheduled block was a shield timer with no session behind it) and F-26 (the
Messages-shielded-with-no-way-out defect). Ledger with rulings B-1 to B-13, task reports, and
review diffs archived in `part2-scheduled-blocks-task-reports/` (copied at `9d22979`); logs and
captures stay in the git-ignored workspace
`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/`.

This report also closes `.planning/plans/2026-09-18-shield-way-out.md` (Task 6, folded into this
plan's Task 5) — see `.planning/redesign/part2-shield-way-out-report.md` for that plan's own
task-by-task account.

## What landed

| Task | Commits | Result |
|---|---|---|
| 0 · revert the wrong-logic build | `afc4f2e` + `3f7e7c2` (reverts), `1b68fa2` (register) | tree returns to `bdcf75e` for every file the shield plan's Task 5 touched; the P-46/P-47 copy-register rows marked `withdrawn 2026-09-18 (FD-119)` |
| 1 · `ScheduleAdoption`, the pure policy | `ed389d6` | `candidate`, `minutesToEnd`, `dayStamp`, the once-a-day consumed mark |
| 2 · `ScheduleService.ingest` — adopt through the engine's chokepoint | `d7d6e78` | the injected `startScheduledSession` closure (unwired ⇒ adopts nothing), ownership hand-off, B-6's `leftEarly` |
| 3 · wiring: launch, foreground, background refresh, in order | `25a8f1f` + fix round 1 `10dd7dc` | source-order pins (`reconcile()` → `reRegisterAll` → `ingest` → sweep); B-7/B-13's background-handler order; B-12's dual-source `EarlyExitLookup` |
| 4 · simulator evidence with a seeded block | `ff63cb2` | `-titheSeedScheduleBlockNow`, `ScheduleSeedTests`, five live captures |
| 5 · gates, truth documents, hardware leg | `9ba58d8`, `9d22979`, this commit | this report |

## Gates (verified by run)

- Task 0: full suite 2452 executed / 0 failed / 4 skipped (shield's 2458 minus Task 5's +6).
- Task 1: full suite 2462 executed / 4 skipped / 0 failed (+10); gates 47/0; five mutants incl. `b1-ignores-consumed`, `b1-ignores-enabled`, `b1-zero-minutes`, `b1-latest-wins` (adapted to the tie-break comparator).
- Task 2: full suite 2478 executed / 2474 passed / 0 failed / 4 skipped (+16); gates 106/106; six mutants killed by name.
- Task 3 + fix round 1: full suite 2499 executed / 2495 passed / 0 failed / 4 skipped (+11 then +4); gates 181/0; seventeen mutants across both passes, incl. `b3-ingest-after-sweep`, `b3-unwired`, `b3-wrong-source`, `b3f-mirror-only`, `b3f-chain-after-reconcile`.
- Task 4: full suite 2495 executed / 2491 passed / 0 failed / 4 skipped (+6 `ScheduleSeedTests`); thirteen of thirteen Home fixture nodes byte-identical vs the Task 0 tree.
- This close-out (both plans together): full suite **2499 executed / 4 skipped / 0 failed**
  (`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/task-5-logs/full.log:8215`, erased
  lane sim `21BBED78-…`); ship check **PASS** on an erased default `iPhone 17`
  (`task-5-logs/ship-check.log`: iOS 2499/0, backend 104/104, Release build clean, amount-clamp
  sweep clean). Floor `2416 → 2499`, arithmetic in `scripts/ship-check-history.md`.

## What the reviews caught that the tasks missed

1. **Ruling B-9's choice of the mirror was a controller error, corrected by B-12.** Task 3's own
   recon specified `EarlyExitLookup.mostRecent` as reading only the SwiftData mirror of session
   history. The review's Important 1 traced a reachable case where that mirror lags the canonical
   App Group `SessionStore` during the Fitness earn-back lock — a member pays to leave via earn-back,
   the app is killed before the mirror catches up, and a relaunch's `reconcile()` autoCompletes and
   writes a NEW mirrored row, so the early-exit row is never mirrored at all. Reachable: a manual
   session inside a schedule block, paid to leave via earn-back, app killed, reopened inside the same
   block — the lookup would answer nil and the block would be adopted again, thirty minutes after the
   member paid to leave it. Ruling B-12 amended the source: the lookup now returns the LATER of the
   mirror and the canonical store, still throwing (and adopting nothing) if either read fails.
   > **Corrected 2026-09-18, fix wave commit `d3395b7` (ruling B-16 / parked w1).** "If either read
   > fails" overstated the canonical side as it shipped at `10dd7dc`: `SessionStore.load()` swallows
   > a decode failure and returns `[]` behind a private flag `EarlyExitLookup` may not read, so an
   > unreadable canonical record read as "never paid to leave", not as a failure. As of this fix
   > wave the injected `canonicalSessions` closure is `() throws -> [FocusSession]`, and the default
   > throws (`EarlyExitLookup.canonicalReadIsSuspect`) when the App Group's raw session-history blob
   > is present and non-empty but decoded to no sessions — the one externally visible shape a decode
   > failure leaves. The mirror fetch still throws on its own read failure, unchanged. What remains
   > undetected: a blob that decodes PARTIALLY (some sessions read back, some silently dropped)
   > leaves no signature this check can see.
2. **The background-handler order needed a second correction after the first.** Ruling B-7 first
   put `reconcile()` ahead of the calendar rescan to close F-27 (below), but the review's Important 2
   found the fix had also moved `scheduleNextRescan()` out of its deliberately-first position — a
   position it held because the 15-minute wake cadence has to survive the pass being cut short by
   expiration, and `scheduleNextRescan()` reads no session state, so nothing was gained by moving it.
   Ruling B-13 restored `scheduleNextRescan()` as the first statement, `reconcile()` second, ahead of
   adoption and the calendar rescan.
3. **F-27 — the background refresh handler never reconciled — was found independently by the
   implementer and the reviewer**, on the same commit, before either had seen the other's note: a
   process iOS launches in the background starts idle with nothing reconciled, so the pre-existing
   calendar auto-start could already have started a session over a live persisted one. Closed for the
   background path by B-7's ordering; filed as `F-27` in `QA-FINDINGS-BUILD29.md`, labelled
   "verified-in-code by two agents, not reproduced" because no true background launch was produced on
   the simulator.
4. **Task 4's capture 3 (ending early through the money path) is PARTIAL, not full evidence.** The
   simulated hold on the consequence screen was refused by the permission classifier as a real-world
   transaction, and the implementer did not work around it — so no money-path capture exists for this
   plan; the founder's word on that step comes only from Leg A2 on hardware.

## Carried to the founder

- **D-B2** (the schedule editor's Method/amount controls do nothing and never will under standing
  terms) — restated in `FOUNDER-OPEN-DECISIONS.md`, recommending the controls be removed.
- **D-B3** (the engine refuses the start; today: adopt nothing, clear nothing) — restated, recommending
  the block's shield be lifted and marked consumed for the day instead.
- **D-B4** (the record starts at adoption, not at the block's own start) — restated, recommending
  accepting it as what the engine actually witnessed.
- **D-B5** is accepted as documented: a block during which Tithe is never opened and never
  background-refreshed stays a bare shield and leaves no record — Apple's limit, not a defect.
- **FD-120** (new row): eleven findings from this plan's own reviews and controller passes, lettered
  (a)–(m), each with a `file:line` — an unrelated early exit spending a block it did not belong to,
  a same-day schedule edit that cannot re-arm a consumed block, a two-statement crash window between
  session start and ownership hand-off, the up-to-59-second early session end from integer-minute
  flooring, two pre-existing display defects (the reclaimed figure's indentation, the narrow-space
  gap before "PM"), the Dynamic Type ceiling missing from Design Law §11, a session-engine backlog
  (mid-block session end unshields the rest of a block; the earn-back lock's `reconcile()`
  resurrection; the extension's shield-before-owner write order; `SessionPhase.shieldsUp`'s zero
  production callers), `SessionStore.sessions`'s unbounded growth, and three parked minors in
  `EarlyExitLookup`'s hardening (w1–w3).

## Not yet true on hardware

Nothing in this plan has run on a physical phone. All evidence is the lane simulator with a seeded
block. Hardware verification is **Leg A2** in `.planning/QA-RUNSHEET-BUILD29.md`, which requires a
fresh install (build 29 was deleted from the founder's phone the day this work started, F-26).

## Next, by the founder's word

Per `STATUS.md`: the token migration (`.planning/plans/2026-09-18-token-migration.md`, approved),
then the Home plan for FD-111 (not yet written). This plan and the shield plan are both closed
pending the whole-plan review and its one fix wave.
