---
description: End a session. Updates docs/PLAN.md, confirms each decision before it is locked, and writes docs/handoffs/YYYY-MM-DD.md.
---

Close this session so the next one starts from the truth.

1. Gather the facts from git, not from memory: `git status --short --untracked-files=all`,
   `git diff --stat` against the head the session started from, and `git log --oneline` for
   the session's commits. Note the branch and the as-of hash.
2. List every decision the founder made in this session, numbered, each in one line with her
   words quoted where short. Include reversals and exceptions, and every row this session
   logged as `PENDING` at a checkpoint. Leave out anything you inferred, recommended or
   assumed that she did not say.
3. Ask her to confirm each one: "Lock 1? Lock 2? …". Wait for her answer.
   - Confirmed: a PENDING row's Status cell becomes `ACTIVE`; a decision not yet in the file
     is appended with the `/lock` procedure (mark what it supersedes, never delete).
   - Not confirmed: the row stays `PENDING` (or is not added) and is listed under Open
     questions in the handoff.
   - Rejected: append a new row that records the rejection in her words, and set the PENDING
     row's Status to `SUPERSEDED by` that row. There is no fifth status. The row stays in the file.
4. Update `docs/PLAN.md`: the Now item's real state; anything finished moves to Done with
   today's date; anything stopped moves to Parked with a one-line note; keep exactly one Now
   item; trim Done to the last 10; update "Last updated". UI work whose side-by-sides she has
   not approved is not Done; it stays in Now or Next as "awaiting visual approval".
5. Write `docs/handoffs/YYYY-MM-DD.md` (today's date; if it exists, append a new dated
   section, never overwrite). Sections, in this order:
   - **As of**: branch, head hash, clean or dirty tree.
   - **What changed**: what was done, in plain sentences.
   - **Files touched**: from `git diff --stat`, not from memory.
   - **Build status**: the last build and test result with the command that produced it and
     the `regression-guard` verdict. If nothing was built, write "Not built this session" and
     why. Never write "passing" without a run in this session.
   - **Visuals awaiting approval**: the side-by-side files in `docs/audits/compare/`.
   - **Decisions locked**: the `DEC-nnn` rows added, confirmed or superseded.
   - **Open questions**: what waits on the founder, including PENDING and OPEN rows.
   - **Next session starts with**: the Now item, one line.
6. Run `python3 scripts/os-preflight.py` and fix anything it reports before finishing.
7. Edit only `docs/PLAN.md`, `docs/DECISIONS.md` and the handoff file. Show
   `git diff -- docs/` and stop. Do not commit unless asked.
