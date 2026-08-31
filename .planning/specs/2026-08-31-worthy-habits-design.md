# Worthy Habits — design spec

**Slice:** HABITS (22 nodes: clarHabits, habQuiz* ×3 + habQuizUnanswered, habProposal,
habView/habViewLight/habViewBound, habAdd, habCustom, habBind, habHold, habHoldClear,
habLifted, homeActiveBound, clarHabitsBound, clarHabitsUnset, habNone, habAll, habEmpty,
habUnreadable). Runs PARALLEL with TABS-SURFACES under the hard file border (§8).
Design authority: `WORTHY_HABITS.md` + `Tithe Habits.dc.html` +
`Flow - Worthy Habits.dc.html` in the 2026-08-31 bundle. Product rationale:
`.planning/HABITS-FEATURE-HANDOFF.md`. Shield-ceiling research:
`scratchpad/shield-hold-ceiling-recon.md` (+ `.planning/DESIGNER-NOTES-2026-08-31.md`).

## 1. What this is

The Worthy Habits register: habits a member ATTESTS to — never verified, never
measured, never judged. The feature's entire integrity rests on that register
staying attestation-only. Three subsystems:

1. **The quiz + proposal** (values / weighs / pace → a proposed habit set).
2. **The register** (view, add from vocabulary, add custom, states: none/all/empty/
   unreadable/light).
3. **Habits-in-the-terms** (opt-in binding: a session's exit chain gains a habit
   attestation step; the shield holds briefly for it).

## 2. Rulings needed at THIS spec review (blocking the plan)

- **R-H1 — the hold ceiling. 30 MINUTES IS REJECTED (founder, 2026-08-31):** a member
  expecting access back at 3:00 and still blocked at 3:29 experiences Tithe as taking
  control away — against the autonomy-first philosophy. Founder direction: attestation
  post-shield, or a much shorter ceiling, leaning 5-10 minutes maximum. The spec now
  carries a **10-MINUTE maximum ceiling** (top of the founder's stated range) via the
  recon's Option A pre-padded interval, never violating the fitness invariant
  (SessionService.swift:1267-1270 untouched), with the founder free to tighten to 5 or
  to zero (post-shield attestation) at plan review — the number is a plan-review
  confirmation, no longer an open ratification. The 4 device tests still run BEFORE any
  binding task builds; the post-shield fallback (§4) remains fully specced either way.
  Until the plan-review confirmation: quiz + register tasks proceed;
  habBind/habHold/habHoldClear/habLifted tasks are gated.

## 3. Custom habits (HARD constraints, from the corrected handoff)

- Custom text bypasses the vocabulary sweep, therefore it must NEVER render to anyone
  but its author. No Community surface, no aggregate, no analytics event carrying the
  string. Export, stated precisely (reconciled with Tabs spec §2 J.4, 2026-08-31): the
  v1 support-fulfilled data request EXCLUDES custom habit text (a human fulfills it —
  non-author eyes); the post-submission automated author-direct JSON export MAY include
  it (author-only is satisfied). A source-scan pin enforces the isolation: the
  custom-habit field name must not appear in any Community/telemetry file or in the v1
  export path.
- 60-character cap, enforced at entry with an honest counter.
- Stored on-device + member-scoped sync only.

## 4. Habits-in-the-terms

**Naming guard (founder, 2026-08-31):** "terms" is working vocabulary, not settled
product language — the product noun may become something more ownable (Set your Tithe /
Take your Tithe). No user-facing string hard-codes "terms" without a CopyBank pin that
makes it a one-string swap, and ARCHITECTURAL names stay neutral: the engine calls this
`sessionBinding` (service, model, and case names), never `terms`.

- Off by default. Binding is chosen per-session at setup, never sticky-defaulted.
- The bound exit chain adds ONE attestation step (habHold → attest → habLifted, or
  habHoldClear when nothing is bound that day). "End now instead" is always present
  and always runs the ORDINARY exit chain — same consequences as any early exit,
  nothing extra, no penalty copy, no judgment copy. A copy pin bans judgment
  vocabulary on these screens.
- The hold uses the R-H1 mechanism; if R-H1's device tests fail, binding ships
  WITHOUT a shield hold (attestation happens post-shield-drop) — the fallback is
  specced now so the ruling never blocks the visual build.

## 5. Screens

All 22 nodes as full visual builds per WORTHY_HABITS.md's drawings — node CSS
transcribed exactly from the served prototype. clarHabits/clarHabitsBound/
clarHabitsUnset render inside Clarity's habits section (HABITS-owned content in a
TABS-owned shell). homeActiveBound renders inside Home's habits chip (same shell
arrangement). Quiz screens follow the audit-question grammar already shipped
(cells, "All that apply" where the comp draws it). habUnreadable follows the
established unreadable-state pattern.

## 6. Engine

New `HabitsService` (attestation register, quiz state, binding state) — value-type
records, on-device truth, additive Firestore sync. No existing service is modified
except: SessionService gains the binding hook (gated on R-H1) and SettingsView's
"Manage habits" row routes to habView. Zero contact with money-path, consequence
execution, or WitnessConsent.

## 7. Testing

House standard (xcresulttool floors, named mutants, copy pins). Specific pins:
custom-text isolation source-scan (§3), judgment-vocabulary ban (§4), binding
off-by-default config pin, fitness invariant regression pin (SessionService:1267-1270
untouched), attestation-only pin (no verification API calls exist in HabitsService).

## 8. Hard border with TABS-SURFACES (binding)

HABITS owns: SettingsView habitsSection "Manage habits" row (SettingsView.swift:960-964),
Clarity habits CONTENT, Home habits chip CONTENT, the Quiz, HabitsService, all hab*
screens. TABS owns everything else including the shells. Shared-file needs route
through the controller as a Ruling.

## 9. Refusals

- No verification, measurement, streaks, scores, or judgment anywhere in the register.
- No rendering of custom-habit text to any non-author surface, ever.
- No shield-hold implementation before R-H1 ratification + 4 device tests pass.
- CopyBank.WitnessConsent + pledge untouchable; no TestFlight (embargo).
