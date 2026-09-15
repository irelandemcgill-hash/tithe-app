# Scanner brief — loved-products ecosystem pass 1 (app surfaces), 2026-09-15

You are scoring ONE surface of the Tithe iOS app against the loved-products rubric. Read-only:
change nothing, commit nothing, run no builds. Repo `/Users/irelandmcgill/Tithe`, branch
`redesign-2026-09` at `8c50865`. Read first, in this order:
1. `.planning/research/2026-09-15-loved-products/ecosystem-rubric.md` §1 (the ten questions).
2. `.planning/research/2026-09-15-loved-products/gap-analysis.md` §2 (the bar, with the evidence
   each quality rests on) and §6 (the fourteen changes already approved: do NOT re-propose them;
   cite them as "covered by PC-n" where your surface is affected).
3. `CLAUDE.md` "Brand Voice Rules" and "Do NOT", and `.planning/ENGINEERING-METHOD.md` sourcing
   rule: every claim cites `file:line` under `Tithe/`, `ShieldConfigExtension/`,
   `ShieldActionExtension/`, `DeviceActivityMonitorExtension/`, `TitheWidgets/` or `TitheWatch/`.

Code is truth. Score the surface as the CODE renders it: the redesign under `#if REDESIGN_ENABLED`
(Debug) is the product being shipped at C7; the shipped route is what a member sees today. Score
the redesign; note where the shipped route differs if it matters to a member before C7. Copy is
final: never propose a rewrite of a member-facing string; if a string is the problem, name it and
say a founder P-item is needed.

Write your scorecard to the path named in your dispatch, in this shape:

```
# <Surface> — loved-products scorecard (pass 1, 2026-09-15)
## Surface as read (files, the states it has, the copy it carries: 5 to 10 lines)
## Scorecard
| Q | Score (Ahead / At / Behind / Missing) | Evidence (file:line) | One-line reason |
(ten rows, Q1 to Q10; "n/a" only when the question genuinely cannot apply, with the reason)
## Findings (ranked most severe first; at most 8)
- F<n> · <severity high/medium/low> · <file:line> · what is wrong against which Q · what the
  member experiences · effect if fixed · cost (trivial/low/medium/high) · covered by PC-n? or new
## Proposed changes (only for NEW findings; each names the decision it needs: eng / plan / FD / P)
## Not verified (what you could not settle from the code)
```

Label every claim verified (cited) or inferred. Prefer six good findings to twelve thin ones.
Reply with only: the file path, the ten scores in one line, and the top three findings in one
line each.
