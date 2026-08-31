# Aug 30 Audit Deltas — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development
> (recommended) or superpowers:executing-plans. Steps use checkbox (`- [ ]`) syntax.

**Goal:** Land the founder-approved Aug 30 audit rulings (R-V2-1..4) on their SHIPPED
surfaces: the Manifesto cold-open CTA, Ledger status-color neutralization, the fitness
exit escape label, and the full removal of the Clarity "Habits" module — plus the
documentation that routes every remaining locked change to its owning future slice.

**Architecture:** Copy/pin swaps on three shipped surfaces; one large module removal
with a SwiftData schema stage; docs. No new systems.

**Spec:** The v2 bundle's audit (`scratchpad/design-drop-2026-08-30/design_handoff_tithe_app/feedback.md`,
the two Aug 30 sections) + founder rulings R-V2-1..4 (quotable: "approved on all four
rulings and the sequencing, proceed", 2026-08-30 — recorded in the core-loop ledger,
preserved at `scratchpad/core-loop-gate-evidence/progress.md`). Recon inventory below
is verified-in-code (2026-08-31); the plan argues from it.

## Scope corrections vs the original ruling framing (recon findings, 2026-08-31)

- **R-V2-2 (Reached→Verified) lands NOTHING now.** The v2 prototype's own Home settled
  hero still reads "reached Future" ("Tithe Tabs.dc.html":179); "Verified" belongs to
  the prototype's Ledger row shape, which is NOT built. Shipped Ledger rows say
  settled/Completed/Carried/Outstanding — no "Reached", no "Claimed". The wording
  change + the one-line counsel notice ride the future Ledger/Tabs rebuild slice.
  Only the audit's COLOR neutralization applies to the shipped Ledger (Task 2).
- **Onboarding-surface items route to the onboarding-redesign slice** (they are that
  slice's copy targets, and shipped copy on those screens matches NEITHER the audit's
  before nor after text): howItWorks "your Tithe moves", audit "All that apply." +
  answers-reflection, Permissions register ("Tithe shields through Screen Time" etc.),
  fork fitness cell "Your Tithe is repaid in movement.", celebration/starting-schedule
  strings. Task 5 records each verbatim in the spec-delta register so the onboarding
  plan inherits them as locked requirements.
- **Already done, no work:** Permissions CTA red→blue and the denied-state "cannot
  hold" removal (prior R8/B2 rulings). **Never existed, no work:** "Session defaults"
  row, "Keep it accruing" card, `endRemainLine`.
- **R-V2-4 clarified:** `CopyBank.ScreenTimeFailure.cancelledHeadline` (CopyBank.swift:185)
  is the Home re-authorization repair surface, NOT the onboarding permissions register —
  it stays; the onboarding register change routes with the onboarding slice.

## Global Constraints

- Vocabulary law (banned member-facing: failure/fail/winning/losing/punishment/fine(s)/
  streak(s)/discipline/guilt/owed/window); brand voice rules (no exclamation, no emoji).
- TDD: RED first, named mutants killed/reverted. Floors by execution — MIN_IOS_TESTS
  currently 1317, MIN_BACKEND_TESTS 99 (`scripts/ship-check.sh`); re-baseline from
  xcresulttool totals only, never grep counts.
- Worktree: new branch `audit-deltas` off `ui-ux-audit-polish` (a concurrent founder
  session works the CommitPathsView deep-tap fix — do not touch that file).
- pbxproj: 4-entry convention; removals delete all entries per file.
- Never `git checkout --` / `reset --hard` / `clean`. Witness/money paths untouched.
- Test command: `xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination
  'platform=iOS Simulator,name=iPhone 17' -only-testing:TitheTests/<Class> -quiet`.

---

### Task 1: Manifesto cold-open CTA → "Continue" (R-V2-1)

**Files:** Modify `Tithe/Utilities/CopyBank.swift:73`, Test `TitheTests/ManifestoTests.swift:93-97,190-199`.
**Interfaces:** `CopyBank.Manifesto.ctaFinal` consumed by ManifestoView.swift:182.

- [ ] **Step 1 — failing pins.** Update ManifestoTests: `XCTAssertEqual(CopyBank.Manifesto.ctaFinal, "Continue")`
      (was "Begin"); the CTA-morph test now asserts beats 1–4 outline "Continue" and the
      final beat FILLED "Continue" — the morph is fill-only, label constant (v2 prototype:
      `final-label="Continue"`). Run RED.
- [ ] **Step 2 — implement.** `static let ctaFinal = "Continue"   // R-V2-1 (v2 prototype,
      founder 2026-08-30); supersedes D15's "Begin"`. GREEN.
- [ ] **Step 3 — mutant:** revert to "Begin" — pin dies. Restore. Commit
      `fix(onboarding): manifesto cold-open CTA to Continue (R-V2-1)`.

### Task 2: Ledger status colors neutralized

**Files:** Modify `Tithe/Screens/LedgerView.swift:357-364` (`OutcomeTone.color`);
Test `TitheTests/LedgerViewTests.swift:157-201` (tone table).
**Interfaces:** Audit lock: "status colors neutralized — Pending in baby blue,
everything else cream (no green-success/amber)". Transcribe the Tabs node's ledger
`stateFg` mappings ("Tithe Tabs.dc.html", the sessions/ledger rows — Settled uses
`t.inkFaintest`-family) as the exact targets.

- [ ] **Step 1 — failing pins.** Rewrite the tone table: rows whose state is
      pending/watching → `TitheColors.skye`; every other outcome (settled, carried,
      completed, outstanding) → the cream/ink-faint ladder per the node's `stateFg`
      (no `TitheColors.success` green-role, no destructive rouge on `.owed`-backed
      rows — "Outstanding" renders cream like the rest). RED.
- [ ] **Step 2 — implement** in `OutcomeTone.color` (and add a `.pending` tone case if
      the pending rows currently fall through `.neutral`/`.carried` — classify per the
      existing `outcomeTone()` mapping, exhaustively). GREEN.
- [ ] **Step 3 — mutant:** map `.owed` rows back to destructive — tone pin dies. Restore.
      Commit `fix(ledger): status colors neutralized per Aug 30 audit (pending skye, rest cream)`.

### Task 3: Fitness exit escape label → "Keep reclaiming"

**Files:** Modify `Tithe/Views/FitnessExitDecisionView.swift:571-583` (goBackButton,
currently `Text("Continue session")`); CopyBank if the string is CopyBank-routed (check;
if it's a view literal, move it into the existing FitnessExit CopyBank block per
convention). Test: the fitness-exit copy class (find `FitnessExitDecision`-covering
tests; add the pin if none exists).

- [ ] **Step 1 — failing pin:** escape label == "Keep reclaiming" (audit lock; matches
      commitUnlock's keep-CTA register). RED.
- [ ] **Step 2 — implement** (label only; the resume action/wiring unchanged). GREEN.
- [ ] **Step 3 — mutant:** revert label — pin dies. Restore. Commit
      `fix(fitness): exit escape reads Keep reclaiming (Aug 30 audit)`.

### Task 4: Remove the Clarity "Habits" module (R-V2-3)

**Files (from verified recon):**
- Delete: `Tithe/Screens/Habits/HabitsView.swift`, `AddHabitSheet.swift`,
  `DashboardHabitCard.swift`; `Tithe/Models/HabitCategory.swift`;
  `Tithe/Services/HabitRecommendationEngine.swift`; the Values Quiz flow
  (`Tithe/Screens/Quiz/QuizViewModel.swift`, `QuizScreen1_WhatMatters.swift`,
  `QuizScreen2_StressSources.swift`, `QuizScreen3_Pace.swift`, `QuizScreen4_Results.swift`,
  `ValuesQuizContainerView.swift`) — it exists solely to feed habit recommendations
  (QuizViewModel writes `WorthyHabit`/`HabitQuizResponse` directly); flagged as a
  controller ruling in the ledger, founder may veto at review.
- Delete tests: `TitheTests/HabitRecommendationEngineTests.swift`,
  `TitheTests/QuizViewModelTests.swift`, the Habit cases in `TitheTests/SchemaV3Tests.swift`
  and `TitheTests/ModelContainerLoaderTests.swift:65-82` (retarget the loader test to a
  surviving model type — do not delete the round-trip coverage itself).
- Modify: `Tithe/Screens/AuditHistoryView.swift:194` (ClarityHomeView drops the
  DashboardHabitCard mount and its "Goals" section framing per the audit),
  `Tithe/Screens/SettingsView.swift:958-977` (remove `habitsSection` — both the
  HabitsView link and the Retake-values-quiz row), `Tithe.xcodeproj/project.pbxproj`
  (every entry for the deleted files — 27 "Habit" hits enumerated, plus Quiz files).
- Schema: `Tithe/Models/SchemaV4.swift:37-39` registers `SchemaV3.WorthyHabit`/
  `HabitCompletion`/`HabitQuizResponse`. Create **SchemaV5** WITHOUT the three types +
  a `TitheMigrationPlan` stage V4→V5 (lightweight; dropping entities deletes their
  rows). SchemaV3 historical definitions stay (migration history). **This deletes
  member habit data — sanctioned by R-V2-3 ("removed entirely", honest-numbers law);
  the plan states it plainly and the ledger records it.**

- [ ] **Step 1 — failing tests:** SchemaV5 migration test (seed a V4 container with a
      WorthyHabit row via the V4 schema, migrate, assert container opens and the type
      is absent from the live schema) following `TitheMigrationPlanTests`' existing
      pattern (find it; if none, model on ModelContainerLoaderTests). A source-scan
      tripwire: no live reference to `HabitsView`/`DashboardHabitCard`/`CuratedHabit`
      outside SchemaV3's historical namespace. RED (types still referenced).
- [ ] **Step 2 — remove** in dependency order (mounts → screens → quiz → engine →
      models/schema), pbxproj entries with each file, compile after each stage.
- [ ] **Step 3 — GREEN:** migration + tripwire + FULL TitheTests (floor DROPS —
      deleted test files; re-baseline `MIN_IOS_TESTS` from the run's xcresult total in
      the same commit, dated comment per ship-check convention). Run `./scripts/ship-check.sh` — PASS.
- [ ] **Step 4 — mutant:** re-register `WorthyHabit` in SchemaV5 — schema test dies. Restore.
- [ ] **Step 5 — commit** `feat(clarity)!: remove Habits module + values quiz (R-V2-3, honest-numbers law)`.

### Task 5: Documentation + routing record

**Files:** Modify `.planning/SCREEN-FLOW-MAP-2026-08-26.md` (§2 Clarity row — Habits
gone; §4 session-loop rewritten to the merged core-loop reality: SetupFlowView three-step
cover, dial shield, three-gate exit chain with commitUnlock, phases incl.
`.earlyExitUnlock`), `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` (append dated
entries: R-V2-1..4 with their quotable grant; the routed onboarding strings verbatim —
howItWorks "Step away early and your Tithe moves.", audit "All that apply." + the
noted-reflection line "You want your mornings back. Nothing is set yet. You set your
own Tithe.", Permissions "Tithe shields through Screen Time" + "It closes only the apps
you choose, for the time you set" + done-sub "Set the terms. Start reclaiming.", fork
fitness "Your Tithe is repaid in movement.", celebration "You start reclaiming tomorrow
at 7."; the deferred R-V2-2 wording + counsel-notice note pinned to the Ledger/Tabs
rebuild; the three no-op items).

- [ ] Edit both docs; commit `docs: Aug 30 audit deltas recorded — shipped changes, routed strings, deferred witness copy`.

### Task 6: Gate

- [ ] FULL TitheTests (xcresulttool counts; floor already re-baselined in Task 4);
      backend suite once (99 floor — untouched, prove it); `./scripts/ship-check.sh` PASS.
- [ ] On-simulator screenshots: Manifesto final beat, Ledger with mixed-state rows,
      FitnessExitDecision, Clarity tab post-removal, Settings post-removal → to the
      SDD workspace for the founder.
- [ ] **STOP — founder review before merge** (module removal + a D15-reversing CTA
      deserve eyes; also the Quiz-removal ruling awaits veto).

## What already exists / NOT in scope

Covered by the Scope corrections section above. Additionally NOT in scope: the
onboarding-redesign slice itself; the Ledger/Tabs rebuild; Community/Schedule surfaces;
any witness/money-path logic.

## Failure modes

| Codepath | Failure | Test | Member sees |
|---|---|---|---|
| SchemaV5 migration | V4 store fails to open post-migration | T4 migration test | app data intact minus habits |
| Clarity mount removal | dangling nav link crashes | T4 tripwire + compile | clean Clarity tab |
| Tone remap | pending row rendered cream (unfindable) | T2 tone table | pending stays skye |
| CTA morph | final beat loses fill emphasis | T1 morph pin | filled Continue |

## Execution notes

Sequential, one worktree (`audit-deltas` off ui-ux-audit-polish). T4 is the heavy task —
standard model, schema work reviewed carefully. Recon inventory (this plan's §Scope
corrections + the enumerated sites) is the dispatch source of truth; briefs carry it.
