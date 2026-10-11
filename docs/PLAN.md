# Tithe — Plan

The one living plan. `docs/DECISIONS.md` says what is decided; this file says what is being
worked on. `.planning/STATUS.md` remains the dated launch log (DEC-017).

Rules: **Now holds exactly one item.** `/pivot` moves it. `/handoff` updates this file at the
end of every session, and every completed task checkpoints here. Done keeps the last 10 only.

Last updated: 2026-10-11 (branch `mods/setup`; the launch lane is `redesign-2026-09`).

## Now

- **TOS-001, the preflight validator and scope guard** (contract `docs/tasks/TOS-001.md`;
  DEC-094, DEC-096, DEC-099). Built on `mods/setup`: `scripts/os-preflight.py`,
  `scripts/os-scope-guard.py` (warning only), their tests, the implementation-state table in
  `docs/DECISIONS.md`, and the task contract template. In review: the tests pass and the
  preflight passes; the regression guard's verdict is pending. Done when that verdict is PASS.

## Next

1. **Launch Readiness Docket** (DEC-093, DEC-099): one artifact that is also the task ledger
   for launch, in P0, P1, P2, each line with a state. Built from the items below and from the
   open founder items listed in `docs/audits/stale-sources-2026-10-10.md`.
2. **Launch fidelity program** (approved, DEC-071; plan
   `.planning/plans/2026-10-09-launch-fidelity-program.md`). Lane work: Wave 1, the entitlement
   fix and the lapsed-member paywall (granted, DEC-072); waves 2 and 3; 4a; then build 34.
   Scope: Fitness and Future live, Philanthropy coming soon (DEC-105). Submission target
   15 October (DEC-073). The embargo is lifted (DEC-074).
3. **Two proposals to write now, both launch blockers** (DEC-082): a lapsed money obligation
   that reads as outstanding after the first foreground; the 59 second window in which a
   scheduled block ending can strip a new reclaim's shields. Proposals only; conversion is hers.
4. **Briefs owed, one page each with code cited** (DEC-082): settle survives a kill; the two
   first-break versions; the earn-back start guard; the three money rules of 1 October; "Confirm
   on my word"; the privacy manifest and questionnaire answers; the second Apple Account; the
   charity link nonce; the in-app money terminal; month view; essential apps (DEC-080); her
   money questions M1, M3, M4, M6. Her provisional money answers stay pending until these are
   in (DEC-083).
5. **Audit and intake session** (DEC-076): its own session and branch; decisions merge back.
6. **Fix-before-launch rulings** (DEC-092): ten items. First check which the rebuilds already
   overtook, then plan each; several need her draw.
7. **App Review package** (DEC-084, DEC-085, DEC-107): the four Settings rows; the review notes
   draft; one conversion push at trial end; the trial-ending notice plan; remove the dead
   switch; the keyword list; the App Store Connect walk-through with her; a page of every
   screen that needs a final photograph (DEC-071); the counsel packet (two overstating lines,
   the link consent button and the "Agreed" row); Terms of Service final and hosted.
8. **Copy through the register**: P-numbers for the strings in DEC-066, DEC-067, DEC-072,
   DEC-077, DEC-086, DEC-087, DEC-102, DEC-103, DEC-104 and DEC-106; show her the two habit
   strings shipped without her word; one sheet with pictures of the roughly 25 strings still
   proposed; send her the 20 voice rules from `CONTEXT.md` to pick from; website wording to
   the `tithe-website` agent (DEC-047).
9. **Money policy into proposals** (DEC-042): savings and brokerage (DEC-078); stakes below $10
   move to $10 (DEC-079); the rulings in DEC-081.
10. **Retire the August UI spec** (DEC-108): the extraction audit
    (`docs/audits/ui-spec-rules-2026-10-11.md`), then her cards, then the transfer, then the
    archive move.
11. **Toolkit and repo housekeeping** (DEC-088, DEC-089), in this order: the verification
    standard gets its own file under docs; the archive move (files cited from code stay);
    the linter hooks; retire the GSD tracker; reconcile the founder decisions file; the token
    migration plan (DEC-060); snapshot testing on its own branch (DEC-058); the habits data
    migration plan (DEC-082); a stale-code removal plan for after launch.
12. **Worktrees** (DEC-101): two removed. Nine wait on her review: each holds an ignored task
    ledger under `.superpowers/sdd/` that exists nowhere else.
13. **Operating system, after submission** (DEC-095, DEC-097, DEC-098): the agent mapping with
    a context guardian and a release manager; a design QA reviewer; the visual harness; CI
    gates; the Control Center Mods.
14. **Hers**: push (the two staged branches holding unlanded work first, they exist only on
    this Mac; then the lane, 485 commits ahead of origin; then `mods/setup`); the $200 note to
    counsel; the revocation walk and phone checks; the walk that separates the two causes of
    the $10 Future record; the hardware walk and screenshots; email sign-in on the real
    project; the original photographs.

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

1. 2026-10-11 — Operating system, Phase 0: gap report and 28 decision cards, all answered
   (DEC-094 to DEC-108). The plan document is committed under docs.
2. 2026-10-11 — Mods toolkit setup: decisions log, this plan, four commands, three skills, the
   regression guard, the frame and component maps, four audits. The founder answered 101 of
   106 open questions on one sheet (DEC-062 to DEC-093).
3. 2026-10-09 — Build 33 archived, uploaded and walked on TestFlight; three faults found.
4. 2026-10-09 — The opening 01 to 05 landed, 06 to 08 cut, 09 rebuilt (addendum 70).
5. 2026-10-09 — P-182 to P-185 landed and build 32 uploaded (addendum 66).
6. 2026-10-07 — Sign in with Apple token revocation landed (addendum 64).
7. 2026-10-06 — S-1 landed and deployed by the founder (addendum 63).
8. 2026-10-03 — C-5 witness results landed (addendum 61).
9. 2026-10-02 — ENG-3 C-1 to C-4 landed (addendum 59).
10. 2026-10-02 — U2/M4 handoff and Philanthropy coming soon landed (addendum 58).
