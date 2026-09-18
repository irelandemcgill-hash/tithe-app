# Task 4 report — gates and registers

**Commits** `f615e28` (`chore(gate):` floor 2402 → 2414) and `c9a0f7f` (`docs:` registers + STATUS),
on `redesign-2026-09`. No Swift source touched — verified by the diff stat of both commits (script,
history doc, and four `.planning/` docs only).

**Status** DONE.

---

## 1. Measured counts

Full suite on the erased lane simulator (`21BBED78-8619-4DEC-863D-BC0822AC0764`, shutdown-all +
erase run first, DerivedData `tithe-redesign-p3`):

**2414 executed / 2410 passed / 0 failed / 4 skipped**, `TEST SUCCEEDED`.

Log: `.superpowers/sdd/2026-09-17-setup-flow-truth-fixes/task-4-logs/measure-full-suite.log:7994-7996`
(`Executed 2414 tests, with 4 tests skipped and 0 failures (0 unexpected)`, printed twice — the
per-target and the run-level summary — then `EXIT:0`).

Arithmetic: 2402 + 1 (`41e682a`, `ShieldCopyTests` pin, landed before this plan and never bumped
the floor) + 3 (Task 1, `71725c2`/`fdf3dea`) + 4 (Task 2, `be1718d`) + 4 (Task 3 incl. fix round,
`14d59b1`/`67883b5`) = **2414**, matching the measurement exactly. No divergence to explain.

Floor bumped 2402 → 2414 in `scripts/ship-check.sh:84`, arithmetic recorded in
`scripts/ship-check-history.md` (new entry, "2026-09-18 — iOS floor 2402 → 2414"), both in
`f615e28`.

## 2. Ship-check verdict

Ran with defaults after `xcrun simctl shutdown all` and erasing the default gate simulator
(`EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`, `iPhone 17`):

**PASS** — "PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md."

- iOS tests: `Executed 2414 tests, with 4 tests skipped and 0 failures (0 unexpected)` (a harmless
  CoreData sandbox log line appears mid-run from a stale AppGroup container path on the freshly
  erased simulator; it is not a test failure and the run-level summary confirms 0 failures)
- Backend tests: `Tests: 104 passed, 104 total`
- Release build: clean (no `error:` lines)
- Amount-clamp literal sweep: clean (no findings)

Log: `.superpowers/sdd/2026-09-17-setup-flow-truth-fixes/task-4-logs/ship-check.log`.

## 3. Register edits (before → after, quoted)

### `.planning/QA-FINDINGS-BUILD29.md`

**F-20**, fix-shape paragraph gained a closing line:

> **FIXED 2026-09-18** (`71725c2` + `fdf3dea`, setup-flow truth-fixes plan Task 1 and its fix
> round). The review states the goal the member just chose; its fallback is the member's own
> stored `OnboardingStore` goal, never the App Group's last session record. Fixed on the
> simulator; not re-walked on hardware (the founder deleted build 29 on 2026-09-18, F-26).

**F-12**, fix-shape paragraph gained a closing line:

> **FIXED 2026-09-18** (`be1718d`, setup-flow truth-fixes plan Task 2). The panels now name the
> member's own destinations — composed only from shipped values and the terms screen's own
> fallbacks — never the prototype's "Vanguard brokerage" / "Direct Relief" literals. Fixed on the
> simulator; not re-walked on hardware (the founder deleted build 29 on 2026-09-18, F-26).

**F-16**, a new dated correction block inserted after the existing 2026-09-17 correction, before
the struck-through original cause paragraph:

> **FIXED 2026-09-18** (`14d59b1` Task 3 + `67883b5` fix round 1). The pill now opens
> `CommitPathsScreen`; the hero figure's hit-testing is flag-gated so Release is untouched; the
> chosen path re-seeds the stake only on a real path change. Fixed on the simulator; not
> re-walked on hardware (the founder deleted build 29 on 2026-09-18, F-26).

### `.planning/FOUNDER-OPEN-DECISIONS.md`

**FD-107** — prefixed (old text kept, struck nothing, status prefix added per the file's own
correction convention):

> Before: `DEFECT 2026-09-17 (device pass, build 29). **The review screen shows "0 goal"...`
>
> After: `**CLOSED 2026-09-18** (`71725c2` Task 1 + `fdf3dea` fix round 1, setup-flow
> truth-fixes plan, ruling S-4). The review states the goal the member just chose; its fallback
> is the member's own stored `OnboardingStore` goal, never `ConsequenceRecord`'s App Group keys
> or a prior session's record. Fixed on the simulator; not re-walked on hardware (the founder
> deleted build 29 on 2026-09-18, F-26). DEFECT 2026-09-17 (device pass, build 29). **The review
> screen shows "0 goal"...` (rest of original text unchanged)

**FD-101** — same pattern:

> Before: `**CAUSE CORRECTED 2026-09-17, same morning:** the cause below is wrong...`
>
> After: `**CLOSED 2026-09-18** (`14d59b1` Task 3 + `67883b5` fix round 1, setup-flow
> truth-fixes plan). The pill opens `CommitPathsScreen`; the hero figure's hit-testing is
> flag-gated (Release untouched); the pick re-seeds the stake only on a real path change. Fixed
> on the simulator; not re-walked on hardware (the founder deleted build 29 on 2026-09-18,
> F-26). **CAUSE CORRECTED 2026-09-17, same morning:** ...` (rest unchanged)

**FD-102** — same pattern:

> Before: `FOUNDER DIRECTION 2026-09-17 (device pass, build 29). **"YOUR METHOD." (the legacy
> method sheet) is replaced...`
>
> After: `**CLOSED 2026-09-18** (`14d59b1` Task 3 + `67883b5` fix round 1, setup-flow
> truth-fixes plan, same fix as FD-101 — one defect, one commit pair). The terms screen's pill
> now opens `CommitPathsScreen` directly; the legacy "YOUR METHOD." sheet's Settings route is
> unchanged pending plan 9. Fixed on the simulator; not re-walked on hardware (the founder
> deleted build 29 on 2026-09-18, F-26). FOUNDER DIRECTION 2026-09-17 ... (rest unchanged)`

**FD-97** — gained one sentence, appended before the "Notes in" clause:

> **2026-09-18 (setup-flow truth-fixes plan, `be1718d`/`14d59b1`/`67883b5`): F-12 and the pill's
> cover are fixed in place, so a reorder now inherits a real data flow rather than starting from
> nothing** — `SetupFlowModel.chosenGoal` → `RedesignSetupFlow.chosenElseStoredGoal` feeds both
> the review and the chooser panels, `CommitPathsScreen`'s panels draw the member's own
> destinations, and the pill in `SessionSetupView` already opens the chooser; FD-97's ordering
> decision moves that flow's entry point, it does not have to build it.

**FD-104** — gained one sentence, appended before the "Notes in" clause:

> **2026-09-18 (setup-flow truth-fixes plan):** FD-101, FD-102 and FD-107 (this screen's own
> defects) are fixed in place ahead of the redesign, so whatever the founder draws inherits a
> real data flow rather than building one fresh — `SetupFlowModel.chosenGoal` →
> `RedesignSetupFlow.chosenElseStoredGoal` feeds both the review and the chooser panels,
> `CommitPathsScreen`'s panels already name the member's own destinations, and the pill's cover
> in `SessionSetupView` already opens that chooser.

**FD-118** — new row, numbered after the highest existing FD number (FD-117):

> | FD-118 | OPEN 2026-09-18, founder follow-ups from the setup-flow truth-fixes plan's three
> task reviews (Tasks 1–3, `.superpowers/sdd/2026-09-17-setup-flow-truth-fixes/`). Six items,
> each one clause, no recommendation beyond it: (a) a Fitness member with no stored goal who
> reaches the review through the chooser sees "0 goal" — a copy decision on the nil-unit
> fallback (`LedgerNarrative.movementPhrase(nil, 0)`). (b) the terms screen's path pill line
> says "Apple Health" for Fitness unconditionally (`SessionSetupView.pathDestination`) while the
> chooser one tap later names the goal. (c) the chooser writes the member's DURABLE path
> (`onboardingState.selectedMethod`, persisted by its `didSet`) from the terms screen, with no
> undo but re-picking. (d) the pill's accessibility label reuses the shipped "…, change path"
> (`SessionSetupView.swift:411`, `SessionSetupScreen.swift:129`), a second member-facing site of
> a word the new Design Law has under review (FD-115 b). (e) the Future panel's linked-account
> display name (`onboardingState.linkedDestinationAccount`, Keychain-backed
> `LinkedAccountStore`, no seam added) has never been seen on a running app, and the 45.33pt tap
> target (`SessionSetupView.pathPillHitGrowth`) has not been checked on hardware. (f) an
> empty-but-present display name or charity name draws a blank panel line, parity with the
> shipped terms screen's own `pathDestination`. |

### `.planning/STATUS.md` / `.planning/.continue-here.md`

Both stamped in place (no new status doc): a new top blockquote and "Last updated" line in
STATUS.md, the Tests row's floor updated to 2414, a new "Do next" item 0; `.continue-here.md`'s
frontmatter (`task: 4`, `total_tasks: 4`, `last_updated`, `as_of: f615e28`) and a new top entry,
in the same append-then-supersede pattern the file already uses. As-of hash `f615e28` (the gate
commit; the docs commit `c9a0f7f` that carries this stamp is itself the "plus this session's
docs commit" the entry names, per the file's own precedent at line 107 for the same
chicken-and-egg problem).

## 4. Commits

- `f615e28` — `chore(gate): floor 2402 → 2414 (setup-flow truth-fixes, measured)` —
  `scripts/ship-check.sh`, `scripts/ship-check-history.md`
- `c9a0f7f` — `docs: setup-flow truth-fixes Task 4 — registers closed, STATUS stamped` —
  `.planning/QA-FINDINGS-BUILD29.md`, `.planning/FOUNDER-OPEN-DECISIONS.md`,
  `.planning/STATUS.md`, `.planning/.continue-here.md`

One controller commit (`3c8c0f5`, `plan: shield way out...`, a new file under `.planning/plans/`)
landed between the two, as the brief warned it might; it touched no file this task edited, and
both commits here applied cleanly on top of it.

## 5. No Swift source changed

`git show --stat` on both commits lists only `scripts/*` and `.planning/*` paths. Confirmed by
inspection, not by a money-path digest run (out of scope for a docs-only task).
