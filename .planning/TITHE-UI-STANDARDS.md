# Tithe UI Standards — the always-on design bar

**Every Tithe screen is built against this. Not a reference — a gate.** Synthesized 2026-07-24 from four sources (Figma *7 UI Principles* + *Typography Guide*; Bakusevych *58 Rules for Beautiful UI*; Nguyen *20 Graphic-Design Rules for UI*) and reconciled to our shipped system (`AppDesignSystem.swift`). The two areas we are weakest on — **typography** and **spacing/layout** — lead. What we deliberately *reject* is at the end; following rules blindly is its own failure.

---

## 1. Layout & spacing (our #1 gap)

The failure mode in the proofs was "Spacer, content-blob, Spacer, button." That is not composition — it is defaulting. Fix it with structure:

- **One grid, one spacing scale.** Everything lands on the 4pt base grid; major rhythm in 8pt steps. Use the `Space` tokens (4 / 8 / 14 / 18 / 24 / 28 / 44 / 60) — never a raw gap. Horizontal page margin is always `Space.xl` (28). Top inset `Space.top` (60), bottom `Space.xxl` (44).
- **Negative space is a tool, not leftover.** Empty space must *frame the focal point*, not sit dead at the top of the screen. A void that isn't doing compositional work is a bug. (58-Rules #5; 20-Rules #5.)
- **One clear focal point per screen, placed intentionally.** Use the rule of thirds — the focal element sits on a third-line, not crammed against an edge. Balance the space above and below it so it reads as *placed*, not floating. (58-Rules #6, #9; 20-Rules #2, #9.)
- **Vertical rhythm is deliberate.** Space between elements encodes their relationship: tight within a group, generous between groups. No two equal Spacers doing different jobs.
- **Proximity = meaning (Gestalt).** Elements that belong together are grouped tightly; unrelated zones (a message vs. an action control) are clearly separated. (7-Principles #6.)
- **Alignment is a straight edge.** One left margin, held across every screen. Repeated elements (a title, a wordmark) sit in the *same position* on every screen — that consistency is most of what "considered" means. (Typography Guide "Details"; 7-Principles #7.)
- **Visual weight balances asymmetry.** A small dense element can balance a large light one. Asymmetric is fine; unbalanced is not. (20-Rules #9.)

## 2. Typography (our #1 gap, tied)

- **A real type scale, used in steps.** Hierarchy comes from *jumps* between tiers, not nudges. Our ramp exists (`numeralHero 72 · displayHero 46 · displayTitle 30 · displaySection 28 · labelStrong 17 · bodyLarge 16.5 · body 15 · eyebrow 11`). Use distinct tiers; don't set two near-equal sizes next to each other.
- **Hierarchy uses four levers, not one:** size + weight + color + spacing. Never carry hierarchy on size alone. (7-Principles #1; 58-Rules #7, #23.)
- **Line height by role.** Display/hero `1.0–1.1`; headlines `1.1–1.2`; **body `1.4–1.5`** (our body currently runs tight at ~1.3 — loosen it). (Typography Guide "Leading.")
- **Measure: 40–60 characters** for body. Longer → raise line height. Set `maxWidth` to hit this, and check it. (Typography Guide "Details.")
- **Kill danglies (widows/orphans).** No single word alone on the last line. Tune the measure or the copy until body sets in clean lines. (Typography Guide.)
- **Case & tracking.** ALL-CAPS only for eyebrows/labels/buttons, and always with positive tracking (our `Track.eyebrow` etc.). Sentence case for anything you actually read. (Typography Guide; 58-Rules #27.)
- **Limit families/variations.** Neue Haas (display+body) + Futura (micro-labels only). That is the whole system — no third face, no decorative exceptions. (58-Rules #26–27.)

## 3. Color & contrast

- **60–30–10.** ~60% dominant ground, ~30% secondary, ~10% accent. On Tithe: espresso/skye ground dominant, cream/stone secondary, the *single* rouge accent at ~10%. (58-Rules #31.)
- **One accent, held.** Max one rouge element per screen — the money/consequence focal, on *light* grounds. (Our `AppDesignSystem` hard law.)
- **Contrast is legibility, and dark grounds are where it breaks.** Explicitly check text/number contrast on espresso — a saturated accent on near-black can drop below the bar and read muddy. Measure, don't eyeball. (20-Rules #10 warns about exactly this; it's why the espresso amount goes cream, not red.)
- **Semantic color stays semantic.** Rouge = weight/consequence; skye = calm/trust; the `settled` taupe *recedes* (a closed obligation is not a green win). (58-Rules #33.)

## 4. Hierarchy & guidance

- **Design the first view.** Decide deliberately what the eye hits first and what waits for a scroll; the content hierarchy mirrors what the member cares about most. (7-Principles #1.)
- **Progressive disclosure.** One decision per screen; reveal only what's needed at each step. Orient the member (where am I, how many steps left). (7-Principles #2; 58-Rules #15, #20.)
- **Feedback for every action** — visual/haptic acknowledgment on every tap. (58-Rules #22; our `TitheHaptics`.)

## 5. Consistency

- **The design system is the single source of truth.** Tokens only — zero raw values in views. A deviation from an established pattern needs a stated reason. (58-Rules #47–49; 7-Principles #3.)
- **Standard layouts for repeated screen types** (the consequence moment, the priming card, the settlement outcome) so structure is predictable.

## 6. What Tithe deliberately REJECTS (discernment, not blind rule-following)

The sources' *Engagement* category (58-Rules #53–58) prescribes **gamification: points, badges, leaderboards, progress-as-competition, variable rewards, social comparison.** Tithe's brand law forbids all of it — no streaks, no badges, no confetti, no "win" states. We take these authors' rules on **layout, type, hierarchy, contrast, and consistency**, and we refuse their engagement mechanics. A rule that contradicts the brand loses to the brand. (This is the difference between designing to a standard and cargo-culting one.)

---

---

## 7. Measured laws (added 2026-07-26 — each one caught a real shipped defect)

These are not principles, they are **numbers with a pass/fail**. Every one below was found by measuring a rendered screen, not by inspection. Re-measure on every new surface; do not inherit a "it looked fine" judgment.

### 7.1 The ground determines the text ramp — recompute per ground
A muted-text token is only valid **against a specific ground**. The imported design's muted tier (`espresso-400 #9C8A8A`) measures:
- on `blue-50 #EEF6FD` → **2.92:1 — FAILS** AA (needs 4.5:1)
- on `skye #A8C8E6` → **2.57:1 — FAILS** worse

It carried two of the most-read dashboard lines. **Law:** when the ground changes, every text tier is re-measured, and the muted tier is the first suspect. Text luminance must be ≤ **0.164** to clear 4.5:1 on blue-50.

### 7.2 State-bearing UI needs 3:1, and "invisible" is a bug not a style
Week-bar "future" segments (`bone-200`) measured **1.12:1** against the card — they encode *which days haven't happened yet* and were functionally invisible. **Law:** any element that carries state (progress, empty, pending, disabled) clears **3:1** against its immediate background. Decorative-only elements are exempt; state is never decorative.

### 7.3 Data must be legible as data
The completion chart's redirect series (`red-100 #F7D9D5`) was so pale the card's own promise ("completion vs. redirect") didn't read. **Law:** in any comparison visual, every series a caption references must be legible at a glance. A series you have to hunt for is not a comparison.

### 7.4 Empty space above ~25% of a screen is a layout bug until proven otherwise
The unlock screen put **317pt of an 874pt screen (36%) into two dead voids**, because two unbounded `Spacer`s split the slack evenly. It read as three disconnected events, not one composition.
**Law:** never let two unbounded `Spacer`s divide the same slack. Cap at least one (`Spacer().frame(maxHeight:)`) so surplus falls where you intend. **Corollary — the optical-centre rule:** a focal's optical centre sits *above* its block centroid, so an even split always reads low. To place a focal at the true optical middle, bias the surplus below it.
**Cause to remember:** designs authored as HTML at a short viewport hide this. Spacers that resolve to ~50pt in the mock blow out to ~160pt on a 6.3" phone. Always re-measure a web-authored layout on-device.

### 7.5 Dynamic Type is a launch gate, not a polish item
Fixed `.custom(face, size:)` with no `relativeTo:` means **nothing scales with the user's text size** — an instant accessibility fail and an Apple-review risk. **Law:** every type token carries `relativeTo:`. Display numerals may be *capped* (`.dynamicTypeSize(...)`) but never frozen. Any fixed height near scalable text becomes a `minHeight`. Verify by rendering at an accessibility size — not by reading the code.

### 7.6 The masthead pattern (solves the empty-top problem)
Proven on the consequence screen: a **wordmark + one status element + a hairline rule** at the top converts an empty upper region from *void* into *letterhead*. The space below then reads as the body of a statement. **Use this on every full-bleed cover/moment screen** (consequence, shield, settlement) rather than leaving the top bare or padding the focal down.

### 7.7 Imported designs get audited, not trusted
The Claude Design import was well-built and still shipped: an AA-failing text tier, an invisible state indicator, an illegible data series, a 36%-void layout, zero Dynamic Type, and money copy describing a **retired architecture** (the Dwolla model — factually false under self-transfer). **Law:** an imported design is a strong starting point and an unaudited one. Run §7.1–7.5 plus a copy-truth check against current product reality before implementing, and send every deviation back to the designer rather than silently absorbing it.

---

## Pre-ship checklist (run on every screen)
- [ ] Every element on the 4pt grid; every gap a `Space` token.
- [ ] One clear focal point, placed on a third-line, framed by balanced negative space (no dead top void).
- [ ] Vertical rhythm encodes grouping (tight within, generous between); no two equal Spacers doing different jobs.
- [ ] Body line-height 1.4–1.5, measure 40–60 chars, zero danglies.
- [ ] Hierarchy uses size + weight + color + spacing — not size alone; tiers are distinct, not near-equal.
- [ ] Contrast measured (esp. on espresso); text ≥ 4.5:1, large graphics ≥ 3:1.
- [ ] One accent, held; 60–30–10 roughly holds.
- [ ] Repeated elements in the same position as on sibling screens.
- [ ] Tokens only, zero raw values.
- [ ] No gamification: no streak, badge, confetti, or green "win."
