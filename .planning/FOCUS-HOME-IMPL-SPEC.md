# Focus Home — implementation spec (from Claude Design)

**Source:** `Focus Home.dc.html`, project `abf92f6c-36d1-42fc-90d0-843fa6a06544`, option **4a** — the turn titled **"Dashboard — locked."** Read via the design MCP 2026-07-25. Target: SwiftUI, **2.1 lane (worktree), not the Aug 1 launch build.**

---

## 0. What the source actually is

One canvas doc, 9 turns, 18 options, covering the **whole app** (dashboard → session/unlock → schedule → clarity → community → settings → onboarding → paywall → edge states). Only the Dashboard is explicitly marked **locked** (turn 4). This spec implements **4a** plus its three in-screen overlays. The rest are designed but not called locked — treat as the follow-on queue.

Ground truth: warm **paper canvas**, not skye. Single family **Neue Haas Grotesk Display Pro** (Bold 700 / Medium 500 / Roman 400) — matches the shipped app. Real .ttf files ship in the project.

## 1. Tokens (verbatim from the design system)

**Color** — brand: blue `#A8C8E6` · butter `#FFF6D0` · red `#D32929` · bone `#F1F1EB` · espresso `#1E1515`.
Ramps used by 4a: `espresso-900 #120C0C` · `espresso-800 #1E1515` · `espresso-700 #332525` · `espresso-600 #514040` · `espresso-400 #9C8A8A` · `espresso-300 #C2B6B2` · `blue-50 oklch(.97 .012 240)` · `blue-100 oklch(.93 .03 240)` · `blue-400 oklch(.74 .075 244)` · `blue-600 oklch(.53 .09 248)` · `butter-100 #FFFBEC` · `butter-200 #FFF6D0` · `red-100 #F7D9D5` · `red-700 #8E1818` · `paper #FAF8F0` · `bone-100 #F1F1EB` · `bone-200 #E7E6DC`.
Semantic: text-primary=espresso-800, text-secondary=espresso-600, text-muted=espresso-400, border-subtle=rgba(30,21,21,.10), hairline=rgba(30,21,21,.14), accent=red-500.

**Type scale (px):** 12 / 14 / 16 / 18 / 20 / 24 / 28 / 36 / 48 / 64 / 88 / 120.
**Line heights:** tight 1.02 · snug 1.14 · normal 1.35 · relaxed 1.6 · loose 1.75.
**Tracking:** wordmark .16em · eyebrow .22em · wide .08em · tight -.02em · tighter -.035em.
**Spacing:** 4/8/12/16/20/24/32/40/48/64… **Radius:** xs6 sm10 md16 **lg22 (default card)** xl30 2xl40 pill999.
**Shadow:** sm `0 2px 6px rgba(30,21,21,.07)` · md `0 8px 24px rgba(30,21,21,.09)`.
**Motion:** ease-out `cubic-bezier(.16,1,.3,1)` · dur-fast 140 · base 220 · slow 420.

### ⚠️ Undefined tokens — derived, must be ratified
`--card-bg`, `--card-border`, `--card-blur`, `--card-shadow`, `--dash-veil` are **referenced by 4a but defined nowhere** (checked the doc, all five token files, and styles.css — which is @imports only). They may live in `_ds_bundle.js`, or be a genuine gap. Derivation used, flagged for founder/designer confirmation:
- `card-bg` → white @ 55% over the blue-50 ground (SwiftUI: `.ultraThinMaterial` + white 0.45 tint)
- `card-border` → `border-subtle` rgba(30,21,21,.10), 1px hairline
- `card-blur` → ~20px (SwiftUI: `.ultraThinMaterial`)
- `card-shadow` → `shadow-sm` 0 2px 6px rgba(30,21,21,.07)
- `dash-veil` → subtle vertical wash over `blue-50`; **no asset shipped for it** — use a soft gradient until the designer supplies one.

## 2. Screen 4a — Dashboard, module order (reading order is the design's argument)

Ground: `blue-50` + veil. Scroll padding `2px 22px 24px`. Tab bar pinned, `paper` bg, hairline top.

1. **Header row** — "Thursday, Nov 6" (14, espresso-600) · profile avatar 36pt circle, 1px border rgba(30,21,21,.16), white 50% fill, initial in display bold 14.
2. **Hero balance card** — espresso-800, radius **26**, padding 22. Tappable; pages **hours → dollars → steps** (3 dots below, 7pt).
   - Row: label (14, espresso-300) + chip (12.5, paper on white 14%, pill, padding 5×11).
   - Value: **display bold 72**, line-height .86, tracking **-.045em**, paper — with unit (15, espresso-300) on the baseline.
   - Progress: 6pt bar, track white 16%, fill **tithe-blue**, animated width (.4s cubic-bezier(.22,.7,.3,1)).
   - Footer: 13, espresso-300, left `hFoot` + right `hTarget`.
3. **Milestone rule** — display bold 18/1.32, tracking -.015em, espresso-800, **padding-left 14, border-left 2px solid tithe-red**. "Ten hours back. Twelve days worthy of attention." *(A quiet rule, not a second ink block — this was the explicit fix in turn 4.)*
4. **Confirmation banner** (conditional) — butter-200, radius 18, padding 13×15, icon + 14/1.45 espresso-700.
5. **Shield card** (glass) — radius 22, padding 18. 34pt blue-100 circle w/ blue-600 glyph; "Shield holding — 14 apps locked" (16, medium); "Deep Work Mornings · until 11:00 · $25/session" (13, muted). **7-segment week bar**, 6pt, radius 3: espresso-800 = held, **tithe-red = redirect**, bone-200 = future. Caption 13 muted.
6. **Carried-steps card** (glass) — "{n} steps" display bold 20 **uppercase** tracking -.02em + "carried forward" pill (12.5, bone-100). Body 14/1.5 secondary. **"Lock in →"** accent red, 15 medium.
7. **Completion-vs-redirect card** (glass) — title 15 medium 2 lines + **Tabs (pill variant)** range switch, 34pt tall. Chart **96pt** tall, 7 day-pairs, gap 9 between days / 2 within: held bar espresso-700 (today blue-400), redirect bar red-100 (**tithe-red when notable**), radius 3 top only. Day letters 11 muted. Footer row above a `border-subtle` top rule: note (14 secondary) + stat (display bold 15).
8. **Savings row** — **butter-200**, radius 22, padding 16×18: "{$} moved to savings this month" (16 medium) + "Checking •••• 4821 · $25 per session" (13, espresso-600) + chevron.
9. **Quick-session card** (glass, centered) — "Lock in, start a quick focus session" display bold 17 **uppercase** tracking -.01em; "Twenty-five minutes, redirecting to Future." 14/1.45; **Button (blue, md, block, 44pt)** "Stay focused".
10. **Tab bar** — 5 tabs (Dashboard · Schedule · Clarity · Community · Settings), icon + 10.5 medium label, active espresso-800 / inactive muted.

## 3. Overlays (same screen, z-stacked)

- **`dInSession`** — full-bleed `blue-50`. Wordmark TITHE (display bold 12, tracking .22em, espresso-600). **236pt dial**, center time display bold 44 tracking -.035em + "time left" 14. "DEEP WORK" display bold 20 uppercase tracking .02em; "Redirecting to Future · $25" 15. Bottom: blue Button "Stay focused" + text button "Unlock options".
- **`dInUnlock`** — full-bleed **`red-700 #8E1818`**. Wordmark white 70%. "Your attention is about to redirect." display bold 22/1.2 **uppercase** white; "Your rate moves from checking to savings." 14/1.5 white 78%. Center: 3-up image row, middle `assets/still-life-blue.png` radius 18 with bottom scrim + rate display bold 26. **Slide-to-confirm**: 56pt pill, `butter-100`, 46pt espresso-800 knob, label fades on drag. Below: "Never mind, stay focused".
- **`dInMoved`** — full-bleed **`espresso-700`**. "It moved." display bold 24 uppercase; "Your attention redirected. $25 is moving to savings." 14/1.5 white 75%. Center: rate display bold **64** tracking -.04em. Secondary Button "Back to dashboard".

## 4. Copy + data rules from the design notes
- **Rate range $10–$200, default $25**, propagated everywhere a rate is quoted.
  (Cap raised from $100 by founder ruling F2a, 2026-08-13. `TitheAmountPolicy` is
  the single authority — quote the range from it, never as a literal.)
- Philanthropy = **Every.org**, user-chosen cause.
- Hero pages three denominations: **hours → dollars → steps**.
- Turn 9 adds required states: onboarding standard-setting, **Health refused**, **honour-system debt** (card failed, shield still held), and **first run** (honest zero, single action).

## 5. Conflicts with our current direction — ✅ ALL SETTLED (founder, 2026-07-26)

Settled against rendered A/B proofs, not description. Screenshots in scratchpad (`proof-G1/G2/U1/U2`).

1. **Ground → `blue-50` + veil (the design wins).** Founder ruled **G1** over **G2** (skye), against my recommendation — recorded so the reasoning trail stays honest. **System implication to carry forward:** the dashboard is no longer a *skye* surface. For consistency the other daily surfaces (Schedule, Clarity, Community, Profile) should follow blue-50 unless deliberately excepted, or the app splits between two grounds. Skye remains the brand color; it is no longer the daily *ground*. Espresso stays the ritual/session ground.
2. **Unlock ground → `espresso #1E1515` + cream focal (our direction wins).** Founder ruled **U2** over **U1** (full rouge `#8E1818`). On rouge the amount is swamped and the screen reads as a system alarm; on espresso the cream amount becomes the focal via scale and the screen stays continuous with the dark session it interrupts. **Zero rouge on the unlock screen.**
   - ⚠️ Caveat on record: U1/U2 rendered with **placeholder boxes** for the 3-up image row (`still-life-blue.png` absent from the worktree). The *ground* verdict is sound; the **composition** of this screen is not yet fairly judged and needs a re-render with real assets.
3. **Money copy → corrected.** Self-transfer, member-as-actor: "You move it from your checking to your savings." The Dwolla-era "your rate moves…" phrasing is retired. Not a taste call — the old line is factually false under the ratified architecture.
4. **Tab 5 → "Profile"**, not "Settings". Applied.

**Also locked (2026-07-26):** espresso **`#1E1515`** (the design's value) over the app's `#271B1B` on this surface. `AppDesignSystem.swift` is untouched — the value lives in the proof's local palette, **pending promotion** to the shipped token.

---

## 6. NEW conflict found 2026-07-26 — the in-session ground (unresolved, founder call)

**The design's `dInSession` is full-bleed `blue-50` (light). The shipped app's active session is DARK.** Verified in code, not assumed: `ActiveSessionView.swift:62` renders `AppGradient.slate`, which `AppDesignSystem.swift` defines as flat `deepEspresso`. The session has always been a dark ritual state.

Why this matters beyond one screen — it determines whether the core loop reads as one continuous experience:

| Step | Design says | App ships today |
|---|---|---|
| Dashboard | blue-50 (light) | *(locked → blue-50)* |
| **Active session** | **blue-50 (light)** | **espresso (dark)** |
| Unlock / consequence | rouge → *(locked → espresso, dark)* | — |
| Settled ("It moved") | espresso-700 (dark) | — |

**The tension:** the espresso unlock was chosen partly *because* it stays continuous with the dark session it interrupts — that argument only holds if the session is dark. If the session flips to light per the design, the flow becomes light → light → **dark** → dark, and the unlock's darkness becomes an abrupt tonal jump rather than a continuation.

**RESOLVED 2026-07-27 — the session stays DARK (option 1).** Founder ruled on rendered pixels after both grounds were built. The deciding fact was measured, not argued: the design's blue arc has **no accessible window on `blue-50`** at any track alpha (babyBlue best pair 1.23:1/2.74:1; blue-500 only at ≥86% track, a near-black ring on near-white; blue-700 none). The only accessible light dial is monochrome grey-on-black, which reads as a system stopwatch. Dark keeps the baby-blue arc and butter numeral. Full math in `SessionGroundLightProof.swift` and §F2 of DESIGN-DEVIATIONS-FOR-DESIGNER.md. The U2 espresso-unlock decision therefore stands unchanged.

**The two options as they were framed (retained for the record):**
1. **Keep the session dark (recommended).** Dark = "you are inside the ritual"; light = "you are managing your life." The loop reads dashboard(light) → session(dark) → unlock(dark) → settled(dark), i.e. one continuous dark passage bookended by the light dashboard. This preserves the shipped behavior, needs no change, and keeps the validated espresso-unlock logic intact.
2. **Adopt the design's light session.** Then reopen the unlock decision — a dark consequence screen sandwiched between two light screens is a different composition than the one that was A/B tested, and U2 would need re-judging in that context.

Not blocking the dashboard or unlock work. Blocking the *session* screen whenever it gets built.
