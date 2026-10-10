---
description: Change the work. Runs the handoff, moves the current Now item to Done or Parked, sets the new Now, and gives the first message for a fresh session.
argument-hint: <new work>
---

Pivot to: $ARGUMENTS

If no new work was given, ask for it and stop.

1. Read `docs/PLAN.md` and `docs/DECISIONS.md` in full.
2. If the new work contradicts an ACTIVE row in DECISIONS.md, stop and ask: "Lock this change
   or keep the existing decision?" Wait for the answer before going on.
3. Run the `/handoff` procedure now, in full (read `.claude/commands/handoff.md` and follow
   it): facts from git, each decision confirmed before it is locked, PLAN.md updated, the
   handoff file written. Do not skip it because the session was short.
4. Decide where the current Now item goes. If the session finished it (built,
   `regression-guard` PASS where code changed, and the founder approved the visuals where UI
   changed), it goes to Done. Otherwise it goes to Parked. If you cannot tell, ask "Done or
   Parked?" and wait.
5. Edit `docs/PLAN.md`:
   - Move the old Now item to the top of Done or Parked with today's date and a one-line
     note: the state it was left in and what would resume it.
   - Set `## Now` to the new work, as one item, with a one-line "done when" and its governing
     `DEC-nnn` rows. Now holds exactly one item.
   - If the new work was listed under Next or Parked, remove it from there.
   - Trim Done to the last 10. Update the "Last updated" line.
6. In your reply, list:
   - **No longer apply:** decisions that governed the old item and do not bear on the new one.
   - **Still govern:** ACTIVE decisions that bear on the new work, as `DEC-nnn: short gist`.
   - **Not locked:** any PENDING or OPEN row the new work touches. It cannot be built on.
   - **Stale instructions to drop:** anything said earlier in this session about the old item
     that must not carry into the new one.
7. Edit only `docs/PLAN.md`, `docs/DECISIONS.md` and the handoff file. Show
   `git diff -- docs/` and do not start the new work.
8. Recommend a fresh session, so nothing from the old work carries over, and give the exact
   first message to paste, in a code block, filled in from PLAN.md:

       /start
       Now: <the new Now item, one line>.
       Branch: <branch> at <short hash>. Handoff: docs/handoffs/<YYYY-MM-DD>.md.
       Governing: <DEC-nnn, DEC-nnn, …>. Not locked: <PENDING/OPEN rows, or "none">.
       Confirm the Now item with me before doing any work.
