# Redesign Phase 0 — Calibration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development.

**Goal:** Calibrate the entire redesign pipeline on one screen (homeIdle) so every later screen
inherits correct primitives, tokens, and the pixel-diff gate.

**Spec:** The founder's handoff at
`/Users/irelandmcgill/Tithe/scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/` —
`_claude_code/00-START-HERE.md` through `07-DECISIONS.md` + `screens/00-SHELL.md` +
`screens/05-home.md` (homeIdle row). THE HANDOFF FILES CARRY THE EXACT VALUES AND CODE; every
task below cites its sections as the verbatim requirements source. Register §M binds the
authority and rulings.

## Global Constraints
- Ground truth: `Tithe Prototype.dc.html` + `Flow - *.dc.html`. Standalone .html = frozen
  viewers; divergences REPORTED, never self-resolved (07-DECISIONS §1).
- Copy locked; vocabulary law (design-law.md); no drop shadows (Shield exception); honest
  numbers; money-path hard gate; TestFlight embargo.
- Visual gate: simulator screenshot vs reference PNG, <1.0% (<2.0% photo rows), numbers
  recorded. No screen done on lint/build/description (05-VISUAL-VERIFICATION).
- Fonts: NeueHaasDisplay-Bold/-Mediu/-Roman + FuturaCyrillicBook (present + registered).
  CL-2/Helvetica is dead. TitheType is FROZEN (not deleted — old screens reference it until
  their phase rebuilds them); AppDesignSystem + FocusHome FROZEN per 01-CLAUDE-APPEND.
- Floors: xcresulttool only, pinned -resultBundlePath, exact net-new arithmetic, feat before
  chore. Lane-private DerivedData + pinned sim UDID per dispatch. Honesty rule on all claims.

### Task 1: CLAUDE.md replacement (01-CLAUDE-APPEND, one dated commit)
Replace/append the four blocks exactly as 01-CLAUDE-APPEND.md specifies, each replaced section
carrying a dated supersede note (07-DECISIONS §3). Commit: `docs: CLAUDE.md redesign rules —
supersedes pre-redesign visual language (07-DECISIONS §3)`.

### Task 2: Tokens (02-TOKENS verbatim)
TitheDesignSystem.swift: add the redesign grounds/inks (§2 swift block verbatim), the opacity
ladder additions, the typography tokens (§3 swift block verbatim + the remaining table rows),
metrics/radii/layout (§4), button table constants (§5). Freeze-mark TitheType with a dated doc
comment. Token-value pin tests for every added token (RED first); mutant: flip ctaLabel face to
Roman → pin dies. Commit per house convention + chore(gate) floor bump.

### Task 3: The nine primitives (03-PRIMITIVES verbatim)
Tithe/Components/Redesign/ — TithePillButton, TitheHoldButton, TitheHeroFigure, TitheMicroLabel,
TitheFactCell, TitheGroundScreen, TitheStatementScreen, TitheDecisionScreen, TitheTermsSheet —
each per its section's exact spec (geometry, tracking in points, press behavior, variants).
pbxproj 4-entry each. Behavior/value pins per primitive; named mutants (capsule→rect on pill;
hold duration; tracking values). Commit + chore floor.

### Task 4: DEBUG screen router + fixtures (05 §2)
TitheApp.swift #if DEBUG router (-titheScreen arg), DebugScreenRouter mapping node ids from
_claude_code/screen-index.json (Phase 0 maps homeIdle; unmapped ids render a named placeholder
listing the id — honest, not blank), ScreenFixtures.swift with the fixture numbers (05 §2).
Status-bar override documented in the runbook. Pins: router resolves homeIdle; fixture values.

### Task 5: Reference + diff tooling live
In the handoff's tools/: npm install playwright pixelmatch pngjs, npx playwright install
chromium; run capture-references.mjs → all 99 reference PNGs generated (verify count + spot
dimensions 804×1748). compare.mjs smoke-tested. Nothing committed to the repo except a short
runbook note (tooling lives in scratchpad). Report divergences between shipped calibration PNGs
and freshly generated ones (frozen-viewer rule).

### Task 6: homeIdle rebuild + the loop + HARD STOP
Rebuild homeIdle from primitives only (screens/05-home.md row + 00-SHELL), wire via the router,
capture per 05 §2, diff vs reference (<2.0% — photo row), iterate to pass, record the number.
Per-screen checklist ticked. Full suite green at floor. Then STOP: side-by-side (reference |
simulator) delivered to the founder. NOTHING past Phase 0 without founder word (07-DECISIONS §4).

---

## Phases 1-10 — execution addendum (approved 2026-09-02)

**Founder gate record:** Phase 0 APPROVED on the homeIdle side-by-side (4.56%, island unmasked).
Island masking in compare.mjs approved. The divergence log rides forward for prototype-source
reconciliation; the CTA font-stack question gets a diagnosis with the mask work.

Each phase = one dispatch batch: read `screens/0N-*.md` + the matching `Flow - *.dc.html`,
build every screen in the section from the primitives via the router, run the loop per screen
(mask applied; thresholds per 06-SCREEN-INDEX), tick the per-screen checklist, file the section
report with every screen's percentage + screenshots. Copy pins per screen; floors exact;
divergences REPORTED never self-resolved. Hard founder stops after Phase 5 (Home) and Phase 6
(Session loop); other phases proceed on green diffs with reports filed (07-DECISIONS §4).
Phase order: 1 Cold Start → 2 Onboarding → 3 Branches → 4 Convergence → 5 Home → 6 Session
loop → 7 Obligation → 8 Other tabs → 9 Worthy Habits → 10 Settings.
