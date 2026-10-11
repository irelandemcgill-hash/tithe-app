# Tithe iOS — Claude Code instructions

SwiftUI iOS app (iPhone, portrait, iOS 17+), Firebase and Cloud Functions, StoreKit 2,
HealthKit, EventKit, Plaid (read-only verification), Every.org. Targets: Tithe,
ShieldConfigExtension, ShieldActionExtension, DeviceActivityMonitorExtension, TitheWidgets,
TitheWatch, TitheTests.

## Authoritative, in this order

1. **`docs/DECISIONS.md`** — every decision. Only `ACTIVE` rows are rules. `PENDING` and
   `OPEN` rows are not locked: never build on one; ask. Its Implementation state table says
   how far each decision has got; "approved" is not "built".
2. **`docs/PLAN.md`** — the one living plan: Now (exactly one item), Next, Parked, Done.
3. `TITHE.md` — what the app does, with file:line citations. The code outranks it.
4. `docs/CLAUDE-REFERENCE.md` — detailed implementation rules (design system, voice, motion,
   agent cadence, website). Where it disagrees with DECISIONS.md, DECISIONS.md wins.
5. `design_handoff_tithe_launch/` — the binding design spec. `docs/FRAME-MAP.md` maps frames
   to views; `docs/COMPONENTS.md` maps shared components to the screens that use them.
6. `.planning/STATUS.md` — the dated launch log. `.planning/FOUNDER-FEEDBACK.md` — how the
   founder wants to be worked with. `.planning/archive/` is never cited.

Start every session with `/start`. End every session with `/handoff`.

## Hard rules (every session, every mod)

- Only make changes directly requested. No extra files, abstractions or features.
- Scope lock: touch only the files named for the task. Ask before touching any other file.
- Stop and ask before: deleting files, adding dependencies, editing Firebase rules or Cloud
  Functions, touching Plaid / Every.org / payment code, changing entitlements, or editing
  `project.pbxproj` target settings.
- Loop guard: if the same build error survives 2 fix attempts, stop and report it with your
  diagnosis.
- Never report done without a successful build and a PASS from `regression-guard`.
- You do not mark UI done. The founder approves the frame-vs-build side-by-sides in
  `docs/audits/compare/`; until she does, UI work is "awaiting visual approval".
- If a mid-task instruction contradicts an ACTIVE decision, stop and ask: "Lock this change
  or keep the existing decision?" Do not silently follow either version.
- Checkpoint after every completed task, not only at `/handoff`: update `docs/PLAN.md`, and
  log any new decision to `docs/DECISIONS.md` as `PENDING` for her to confirm.
- After any `/compact`, re-read `docs/DECISIONS.md` and `docs/PLAN.md` before acting, and
  state the Now item in one line.
- Every subagent prompt includes the DECISIONS.md rows relevant to its task, by ID and gist.
- Before editing a shared component, list its consumers from `docs/COMPONENTS.md` (re-grep to
  confirm) and include every one in the visual check.
- Never delete or rewrite a decision. Replaced rows are marked `SUPERSEDED by <ID>`.
- Never invent member-facing copy. Flag where it is needed; strings go through the copy
  register with a P-number. (DEC-021)

## Standing gates (detail in DECISIONS.md and CLAUDE-REFERENCE.md)

- Money path (Dwolla, Plaid, StoreKit, settlement, consequences) is never changed
  autonomously; stage a proposal and wait for the founder's words. Never deploy. (DEC-042)
- Claims about app behaviour cite `file:line` under `Tithe/` or `backend/`. (DEC-041)
- Plan first: a written plan in `.planning/plans/` before code. (DEC-043)
- One writer per branch. No push, reset, stash, clean or rebase. (DEC-044)
- Tokens only: `TitheColors.*`, `TitheTypography.*`. (DEC-025)
- Website work routes to the `tithe-website` agent; never publish. (DEC-047)

## Mods

| Mod | Invoke | What it does |
|---|---|---|
| start | `/start` | States the Now item and its governing decisions in 10 lines or fewer; waits for confirmation. |
| lock | `/lock <decision>` | Appends the decision, marks what it supersedes, updates the plan if scope changed, shows the diff. |
| pivot | `/pivot <new work>` | Runs the handoff, moves Now to Done or Parked, sets the new Now, then gives the first message to paste into a fresh session. |
| handoff | `/handoff` | Updates the plan, confirms each decision before it is locked, writes `docs/handoffs/YYYY-MM-DD.md`. |
| screen-fix | `/screen-fix <frame or screen>` | One screen against one frame; edits that view only; builds; regression-guard; saves a side-by-side for approval. |
| ui-sweep | `/ui-sweep [board or screens]` | Audits many screens against frames and decisions, with side-by-sides, into `docs/audits/`. Fixes nothing. |
| consolidate | `/consolidate [folder]` | Classifies old plans, specs, briefs and prompts; shows the table; merges and archives only what is approved. |
| preflight | `python3 scripts/os-preflight.py` | Checks the decisions log and the plan for contradictions and prints the starting state. `/start` runs it. |
| scope guard | `python3 scripts/os-scope-guard.py docs/tasks/<task>.md` | Compares changed files with a task contract's allowed paths. Warning only. |
| regression-guard | "Run the regression-guard agent on <file scope>" | Fresh-context, read-only: builds every scheme, focused tests, vocabulary and token greps, scope check. PASS or FAIL. |
