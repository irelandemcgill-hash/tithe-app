---
description: Start a session from the current truth. States the Now item and the decisions that govern it, then waits for confirmation.
---

Start this session from the current truth. Do no work yet.

1. Run `python3 scripts/os-preflight.py`. If its RESULT line says FAIL, show the errors and
   stop: the log or the plan contradicts itself and must be fixed, with the founder's word
   where a decision is involved, before any work starts.
2. Read `CLAUDE.md`, `docs/DECISIONS.md` and `docs/PLAN.md` in full. Run `git status --short`
   and `git log --oneline -1` so you know the branch, the head and whether the tree is dirty.
3. Reply in 10 lines or fewer, in this shape:
   - Branch and head (one line; say so if the tree is dirty), and the preflight result.
   - **Now:** the single item under `## Now` in PLAN.md, in one or two lines.
   - **Governing decisions:** only the ACTIVE rows of DECISIONS.md relevant to that item, as
     `DEC-nnn: short gist`. Leave out every row that does not bear on it. Skip SUPERSEDED rows.
   - **Not locked:** any PENDING or OPEN row that touches the item, and any "conflicts with
     shipped code" note. These cannot be built on until the founder rules.
   - One closing question: "Confirm this is the work, or tell me what changed."
4. If PLAN.md has no Now item, or more than one, say so and ask which is right. Do not pick.
5. Stop. Do not read further files, plan, edit or build until the founder confirms. If she
   names different work, tell her that is a `/pivot` and wait for her word.

The same re-read applies after any `/compact`: read DECISIONS.md and PLAN.md again before
acting, and state the Now item in one line.
