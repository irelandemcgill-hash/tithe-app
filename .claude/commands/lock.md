---
description: Lock a decision into docs/DECISIONS.md, mark what it supersedes, and show the diff.
argument-hint: <decision>
---

Lock this decision: $ARGUMENTS

If no decision was given, ask for it and stop.

1. Read `docs/DECISIONS.md` in full. Find every row the new decision contradicts, narrows or
   replaces, including rows marked "conflicts with shipped code".
2. If it is unclear whether a row is replaced or only narrowed, or which area the decision
   belongs to (UI / copy / brand / architecture / product), ask one question and wait.
3. Append one new row at the end of the Decisions table. Never insert, reorder or renumber.
   - ID: the next `DEC-nnn`.
   - Date: today.
   - Decision: the founder's meaning in one or two plain sentences. Keep her own words for
     anything that is copy.
   - Supersedes: each replaced `DEC-nnn`, or the document and line it overrides, or `none`.
   - Status: `ACTIVE`. Add "conflicts with shipped code" with a `file:line` if you checked
     and it does; say "not checked against code" if you did not.
   - Source: "Founder, <date>" with her words quoted when short.
4. For each replaced row, change only its Status cell to `SUPERSEDED by DEC-nnn`. Leave every
   other cell and every other row untouched. Never delete a row.
5. If the decision changes scope, update `docs/PLAN.md`: adjust the Now item's wording or
   governing decisions, or add, move or park items. Keep exactly one Now item. If it does not
   change scope, leave PLAN.md alone.
6. Edit only `docs/DECISIONS.md` and, if needed, `docs/PLAN.md`. Change no code, no copy
   register row and no other document, even where they now disagree; list those under
   "Now out of step" in your reply so they can be planned.
7. Add the row to the Implementation state table (or to the rules of practice line), then run
   `python3 scripts/os-preflight.py` and fix anything it reports. A replaced row's Status must
   name the new row, and any row the new one lists under Supersedes must mention it.
8. Show `git diff -- docs/DECISIONS.md docs/PLAN.md` and stop. Do not commit unless asked.
