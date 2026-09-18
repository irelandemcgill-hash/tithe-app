# Shield way out — plan report (closed 2026-09-18 in part, superseded in part by FD-119, as of `9d22979`)

Plan: `.planning/plans/2026-09-18-shield-way-out.md`. Origin: F-26 — the founder's Messages app was
shielded on hardware with no way out in Tithe; the founder deleted the app to resolve it. Ledger with
rulings R-SH1 to R-SH15, task reports, and review diffs archived in
`part2-shield-way-out-task-reports/` (copied at `9d22979`); logs and captures stay in the git-ignored
workspace `.superpowers/sdd/2026-09-18-shield-way-out/`.

**Tasks 1–4 stand. Task 5 was built, shown to the founder, and REJECTED as wrong logic — not wrong
layout — under FD-119.** Task 6 (gates, registers, `/TITHE.md`, the hardware leg) never ran on its
own: it is folded into `.planning/plans/2026-09-18-scheduled-blocks-are-sessions.md` Task 5, this
session's close-out, which closes both plans together.

## What landed

| Task | Commits | Result |
|---|---|---|
| 1 · the three pure policies (ownership, interval, orphan verdict) | `f77ae74` | `ScheduleInterval`, `ShieldOrphanPolicy.phaseHoldsShields`, `ShieldIntervalArbitration.unregisterClears` — pure, pinned against `SessionPhase`'s twelve cases |
| 2 · unregister lifts a schedule's own shield | `56e50d1` + fix round 1 `fe7d6f8` | `ForeignShieldService`'s `ShieldStore` seam; `ScheduleService.unregister`'s lift path, corrected by ruling R-SH6 (below) before it shipped |
| 3 · the sweep, and the cold-launch gap | `5d5f18d` | `ForeignShieldService.standing/lift/sweep`; the launch and foreground sweep calls, after `reconcile()` |
| 4 · the shield says why it is up (P-44, P-45) | `7cddf02` + `bdcf75e` | `ShieldCopy.title(isActive:ownerIsForeign:)`, `.foreignSubtitle(endsAt:)`; three copy-register rows (909–911) |
| 5 · Home's foreign-shield section | `b3f5a05` + `cbdbfee` | **REJECTED under FD-119** and reverted by the scheduled-blocks-are-sessions plan's Task 0 (`afc4f2e`, `3f7e7c2`) |
| 6 · gates, registers, hardware leg | — | folded into the scheduled-blocks-are-sessions plan's Task 5 (this close-out) |

## Gates (verified by run, per task)

- Task 1: full suite 2424 executed / 4 skipped / 0 failed (+8); gate 70/70; four mutants killed by name.
- Task 2 + fix round 1: full suite 2433 executed / 4 skipped / 0 failed (+6 then +3); gate 79/79; mutants `s2-no-lift`, `s2-lift-always`, `s2-no-end-key`, plus `s2f-no-flag-guard`, `s2f-no-phase-guard`, `s2f-default-lifts`, `s2f-unwired`.
- Task 3: full suite 2446 executed / 4 skipped / 0 failed (+13); gate 120/0; six mutants incl. `s3-sweep-ignores-phase`, `s3-standing-during-session`, `s3-no-breadcrumb`.
- Task 4: full suite 2452 executed / 2448 passed / 0 failed / 4 skipped (+6); gate 118/118; five mutants incl. `s4-title-always-session`, `s4-no-way-out`.
- Task 5 (rejected, not carried forward): full suite 2458 executed / 2454 passed / 0 failed / 4 skipped (+6) at the point it was built; gate 265/265; four mutants — all superseded by the revert.
- This close-out's gate (both plans together): full suite **2499 executed / 4 skipped / 0 failed**, ship check **PASS** on an erased default `iPhone 17` — see `.planning/redesign/part2-scheduled-blocks-report.md` for the combined arithmetic.

## What the reviews caught that the tasks missed

1. **The plan's own Task 2 code block could clear a live session's shield.** The plan's written
   step for `unregister`'s lift omitted a conjunct its own Global Constraints required. Reachable
   path: a schedule window's shield is up (owner = schedule), the member starts a session on top of
   it, then disables that schedule — `unregister` as WRITTEN would call `clearAll()` on the shared
   store, tearing down the running session's shield with a consequence still attached. The review
   caught this as Critical 1 before it shipped; ruling R-SH6 added the missing `tithe.session.isActive`
   and injected `liveSessionHoldsShields` conjuncts, landed in fix round 1 (`fe7d6f8`), and the
   plan file itself now carries a dated correction next to the original block rather than a silent
   edit.
2. **The Home state was built from prose, without ever showing the founder a picture of it.** Task
   5's foreign-shield section on Home was designed and implemented against the plan's own written
   spec; the founder's FD-111 instruction — to be shown the screen flow before deciding — was never
   honoured for this state. The first picture the founder saw was a broken accessibility-size
   capture (below), under-labelled, and the founder's response was "wait hold — what is this? what
   changes were made? this looks very bad." Recorded as a controller error at the time (`progress.md`,
   the "CONTROLLER ERROR recorded" entry), not corrected retroactively.
3. **The capture sent as "the largest accessibility size" was mislabelled.** It was rendered at the
   app's Dynamic Type CEILING (`.accessibility1`, ~135%, `TitheApp.swift:1221`, a founder ruling from
   2026-07-19 that the largest notches render at the ceiling rather than break composition), not at
   the true largest OS size. The controller had not checked for a ceiling before describing the
   picture to the founder, and the fix-round ruling that followed (R-SH15(b)) over-asked — "through
   AX5" — for a range the app does not render past. Corrected visibly in the ledger the same session.
4. **The whole state was wrong logic, not wrong layout.** Once the founder saw the real options
   drawn — three boards on the canvas, all three rejected outright — the ruling (FD-119) was that no
   version of "a schedule is on, tap to end it" was ever the right state for a member who opens Tithe
   mid-block. The correct state was the ACTIVE SESSION screen the app already has. This reframed the
   remaining work as adoption (a new plan) rather than a fix to Task 5's copy or layout.

## Carried to the founder

- **D-S1 is withdrawn** (ending a shield was to be free; under FD-119 ending a session early is
  never free — it carries the member's standing terms).
- **D-S3** (convert Part Two to real sessions) is answered — FD-119 ruled it, and
  `plans/2026-09-18-scheduled-blocks-are-sessions.md` is that plan.
- **D-S4** (essential apps — Messages, Phone) is still open, restated in `FOUNDER-OPEN-DECISIONS.md`
  with the plan's own recommendation: nothing beyond the shield's P-44/P-45 line now, a standing
  line under the app picker later with the intake redesign (FD-93).
- **D-S5** (shipped, non-redesign Home gets Tasks 2–4 but not a Task 5 section) is moot — there is no
  Task 5 section to withhold; adoption is route-independent.
- **S7 is CARRIED, not closed** (R-SH10): `CalendarService` keeps no stored scanned-event set, so a
  calendar-owned shield is always kept by the sweep and clears only at its own padded interval end.
- Findings (n1)–(n5) from Task 3's and Task 4's reviews are folded into the new `FOUNDER-OPEN-DECISIONS.md`
  row **FD-120**, alongside the scheduled-blocks findings, rather than duplicated here.

## Not yet true on hardware

Nothing in this plan has run on a physical phone. Build 29, the last one on the founder's device,
was deleted the same day F-26 (the defect this plan fixes) was found. Hardware verification is
**Leg A2** in `.planning/QA-RUNSHEET-BUILD29.md`, pending a fresh install.

## Next, by the founder's word

Tasks 1–4 stand as the safety net under the scheduled-blocks-are-sessions plan, which is the
member-facing fix. Next in order per `STATUS.md`: the token migration
(`.planning/plans/2026-09-18-token-migration.md`, approved), then the Home plan for FD-111 (not yet
written).
