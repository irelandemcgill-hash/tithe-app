# Tithe — Plan

The one living plan. `docs/DECISIONS.md` says what is decided; this file says what is being
worked on. `.planning/STATUS.md` remains the dated launch log (DEC-017).

Rules: **Now holds exactly one item.** `/pivot` moves it. `/handoff` updates this file at the
end of every session, and every completed task checkpoints here. Done keeps the last 10 only.

Last updated: 2026-10-11 (branch `mods/setup`; the launch lane is `redesign-2026-09`).

## Now

- **Launch Readiness Docket** (DEC-093, DEC-099): one artifact that is also the task ledger for
  launch, in P0, P1, P2, each line with a state (approved, implemented, verified, deferred,
  blocked). Written 2026-10-11 at `docs/LAUNCH-DOCKET.md` (task contract `docs/tasks/TOS-002.md`):
  122 lines, P0 57, P1 50, P2 15, built from the Next items below, the implementation-state
  table, the fidelity plan, the status log and `docs/audits/stale-sources-2026-10-10.md`. Its
  Coverage table maps every Next item to its lines. Waiting on her read: priorities and owners
  are the agent's first reading and hers to correct.
  Done when every open launch item has one line, an owner and a state, and she has read it.

## Next

1. **Launch fidelity program** (approved, DEC-071; plan
   `.planning/plans/2026-10-09-launch-fidelity-program.md`). Lane work: Wave 1, the entitlement
   fix and the lapsed-member paywall (granted, DEC-072); waves 2 and 3; 4a; then build 34.
   Scope: Fitness and Future live, Philanthropy coming soon (DEC-105). Submission target
   15 October (DEC-073). The embargo is lifted (DEC-074).
2. **Two proposals to write now, both launch blockers** (DEC-082): a lapsed money obligation
   that reads as outstanding after the first foreground; the 59 second window in which a
   scheduled block ending can strip a new reclaim's shields. Proposals only; conversion is hers.
3. **Briefs owed, one page each with code cited** (DEC-082): settle survives a kill; the two
   first-break versions; the earn-back start guard; the three money rules of 1 October; "Confirm
   on my word"; the privacy manifest and questionnaire answers; the second Apple Account; the
   charity link nonce; the in-app money terminal; month view; essential apps (DEC-080); her
   money questions M1, M3, M4, M6; and the ten asked for from the August spec cards (DEC-125). Her provisional money answers stay pending until these are
   in (DEC-083).
4. **Merged onboarding flow** (DEC-129, DEC-130, DEC-132 to DEC-136, DEC-138 to DEC-145; her Consolidated UX Direction of 2026-10-11,
   the outcome of DEC-076): one journey from app selection to the schedule reveal, then
   Clarity's three sections. In order: the engineering trace she asked for (screen 19's
   consumers, daypart time defaults, authorization constraints, measurable history; done
   2026-10-11, `docs/audits/merged-intake-trace-2026-10-11.md`, task contract
   `docs/tasks/TOS-003.md`); her rulings on the points still open in DEC-137; the draw, since no frame exists; P-numbers
   for her strings; then a plan with a Gap Audit. The schema changes were approved by name on 2026-10-11 (DEC-141); a migration plan comes
   next, and any money-path schema change needs its own reviewed plan. Screens 17 to 21, 37 and 38 are no longer built to the board under item 1.
5. **Fix-before-launch rulings** (DEC-092): ten items. First check which the rebuilds already
   overtook, then plan each; several need her draw.
6. **App Review package** (DEC-084, DEC-085, DEC-107): the four Settings rows; the review notes
   draft; one conversion push at trial end; the trial-ending notice plan; remove the dead
   switch; the keyword list; the App Store Connect walk-through with her; a page of every
   screen that needs a final photograph (DEC-071); the counsel packet (two overstating lines,
   the link consent button and the "Agreed" row); Terms of Service final and hosted.
7. **Copy through the register**: P-numbers for the strings in DEC-066, DEC-067, DEC-072,
   DEC-077, DEC-086, DEC-087, DEC-102, DEC-103, DEC-104 and DEC-106; show her the two habit
   strings shipped without her word; one sheet with pictures of the roughly 25 strings still
   proposed; send her the 20 voice rules from `CONTEXT.md` to pick from; website wording to
   the `tithe-website` agent (DEC-047).
8. **Money policy into proposals** (DEC-042): savings and brokerage (DEC-078); stakes below $10
   move to $10 (DEC-079); the rulings in DEC-081.
9. **Retire the August UI spec** (DEC-108): the extraction audit is done and her 25 cards are
    answered (DEC-111 to DEC-125). Left: lift the rules that stand by reference into the log
    (DEC-111, about 48); check every rule has a home or a deferred status; then the archive move.
10. **Toolkit and repo housekeeping** (DEC-088, DEC-089), in this order: the verification
    standard gets its own file under docs; the archive move (files cited from code stay);
    the linter hooks; retire the GSD tracker; reconcile the founder decisions file; the token
    migration plan (DEC-060); snapshot testing on its own branch (DEC-058); the habits data
    migration plan (DEC-082); a stale-code removal plan for after launch.
11. **Operating system, after submission** (DEC-095, DEC-097, DEC-098): the agent mapping with
    a context guardian and a release manager; a design QA reviewer; the visual harness; CI
    gates; the Control Center Mods.
12. **Hers**: (the lane, `mods/setup` and the two staged branches are on origin as of 2026-10-11,
    DEC-110 and DEC-127); the $200 note to
    counsel; the revocation walk and phone checks; the walk that separates the two causes of
    the $10 Future record; the hardware walk and screenshots; email sign-in on the real
    project; the original photographs.
13. **Harden the preflight and the scope guard** (TOS-001's known limits, in
    `docs/tasks/TOS-001.md`). After submission (DEC-126); the scope guard stays warning only until then.

## Parked

- Frozen for this release (DEC-092): the Community spec, starting schedule phase two, the
  Clarity capture screen, one-off dated sessions, the errand exemption, two-way calendar sync,
  member-set monthly standards, full data export, Lucide icons, calendar events on the grid.
- After submission (DEC-081): the Health-read guard for scheduled, Watch and calendar starts.
- Until Philanthropy turns on: the charity hand-off kill case, the gift sheet, the 7 day gift
  deadline, "Give instead".
- FD-130(a), sign-out purges local data: its own plan in the first update.
- U4, U5, U6 universal states: first update (DEC-039). M0b and the invite token service
  (DEC-037). The Community presence caption, decided when the feed returns.
- `staged/remove-manifesto` (`d4b9fb55`): do not land (DEC-036).
- Stale-code removal: plan after launch (DEC-088). `npm audit`'s 24 findings: not acted on.

## Done (last 10)

1. 2026-10-11 — TOS-001, the preflight validator and scope guard: built, twice reviewed, regression
   guard PASS at `f98b7ae4`. Eleven landed worktrees removed, ledgers kept. The August spec was
   read in full and its 25 cards answered (DEC-109 to DEC-125).
2. 2026-10-11 — Operating system, Phase 0: gap report and 28 decision cards, all answered
   (DEC-094 to DEC-108). The plan document is committed under docs.
3. 2026-10-11 — Mods toolkit setup: decisions log, this plan, four commands, three skills, the
   regression guard, the frame and component maps, four audits. The founder answered 101 of
   106 open questions on one sheet (DEC-062 to DEC-093).
4. 2026-10-09 — Build 33 archived, uploaded and walked on TestFlight; three faults found.
5. 2026-10-09 — The opening 01 to 05 landed, 06 to 08 cut, 09 rebuilt (addendum 70).
6. 2026-10-09 — P-182 to P-185 landed and build 32 uploaded (addendum 66).
7. 2026-10-07 — Sign in with Apple token revocation landed (addendum 64).
8. 2026-10-06 — S-1 landed and deployed by the founder (addendum 63).
9. 2026-10-03 — C-5 witness results landed (addendum 61).
10. 2026-10-02 — ENG-3 C-1 to C-4 landed (addendum 59).
