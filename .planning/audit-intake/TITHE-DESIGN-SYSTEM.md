# Tithe Design System — Suede (canonical)

**The single source of truth for onboarding UI.** Every screen maps to a documented pattern;
every variation has a use case; zero raw values in views. Supersedes
`DESIGN-TOKENS-CHEATSHEET.md`. Derived from the designer's coded canvas
(`DESIGN-REFERENCE-SPEC.md`) + the computed WCAG audit (`EXPERT-AUDIT-PACKAGE.md`).
Implementation lives in `Tithe/Design/TitheDesignSystem.swift`,
`Tithe/Components/TitheSuedeBackground.swift`, `Tithe/Components/TitheSuedeControls.swift`.

**Scope:** the complete first-run (Welcome → Celebration). The main app (Dashboard, Settings,
Community) stays on the adaptive light/dark system until a post-launch pass. The active
session stays always-dark immersive — that contrast is intentional: onboarding is daylight,
the session is the held dark room.

---

## 1 · Foundations

### 1.1 Grounds — which world a screen lives in

| Ground | Token / component | Use case | Screens |
|---|---|---|---|
| **Flat wash** | `suedeWash`, no texture | Brand instants — the held first impression | Welcome (01) |
| **Suede powder** | `TitheSuedeBackground(.suedePowder)` | Acts 1–2: warm-up + the branch | Reclaim, How it works, Choose path, Concrete |
| **Suede wash** | `TitheSuedeBackground(.suedeWash)` | Act 3+: commitment, money, setup — the ground-shift marks the act change | The deal → Celebration (everything after) |
| **Photo / night** | `TithePhotoBackdrop(base: nightBase)` | Cinematic beats over photography | Problem, Sign-in |
| **Photo / slate** | `TithePhotoBackdrop(base: slateBase)` | Same, warmer | Tagline |
| **Immersive espresso** | existing immersive tokens | The active session (NOT suede) | ActiveSession, exit decisions |

**HARD RULE — fixed tokens only on suede.** Suede grounds are always light. Never use
adaptive tokens (`primaryText`, `secondaryText`, `TitheColors.surface`, `.destructive`,
`accent`, `interactive`) on a suede screen — they flip illegible in system dark mode. Use the
ink ramp + fixed brand colors below.

### 1.2 Ink ramp & fixed colors (WCAG values baked in — do not lower)

| Token | Value | Role | Contrast (worst ground) |
|---|---|---|---|
| `espressoDeep` | #1E1515 | headlines, primary text, progress fill | 11.9:1 |
| `ink70` | ink @ .66 | sub/body copy | 4.8:1 ✓AA |
| `ink45` | ink @ .65 | micro, links, kickers (raised from design's .45 — audit) | 4.7:1 ✓AA |
| `inkControl` | ink @ .55 | unselected control strokes (radio, checkbox) | 3.5:1 ✓UI |
| `inkLine` | ink @ .12 | decorative hairlines on faces only (never sole indicator) | exempt |
| `suedeFace` | #FFFDF7 @ .62 | option/card/field surfaces | — |
| `selectionCream` | #FBF3D6 | selected pill surface | — |
| `skye` | #A8C8E6 | selected radio-card fill | ink on it: 10.3:1 |
| `denim` | #4E6E8D | neutral-forward CTA fill (darkened from design — audit) | bone label 4.8:1 ✓ |
| `rouge` | #D32929 | consequence CTA fill; large-text accents (≥24pt or hero) | bone label 4.55:1 ✓ |
| `rougeDark` | #69161D | **errors + small rouge links on suede** (rouge fails <4.5 at small sizes) | 9.4:1 ✓ |
| `bone` | #F4F2EC | labels on denim/rouge/espresso; stake-screen CTA fill | — |
| `cream` | #FFF6D0 | low-stakes CTA fill; check on suede consent box | — |
| `espressoWarm` | #3A2A2A | Welcome subline + micro | 10.6:1 ✓ |
| `skyeDeep` | #3D5A73 | success/affirmation marks on suede (e.g. linked-account check) | 5.6:1 ✓ |
| `nightBase` / `slateBase` | #0C1118 / #23282D | photo-screen bases + scrims | — |

Documented exception: the progress **track** (ink @ .22) sits below 3:1 — the ink **fill**
carries the value at ~12:1.

### 1.3 Type roles (Figtree display · Inter text — all Dynamic Type via `relativeTo`)

| Token | Spec | Use case |
|---|---|---|
| `suedeHero` | Figtree EB 41 | Welcome hero only |
| `suedeMomentLarge / suedeMoment / suedeMomentCompact` | EB 40 / 38 / 36 | moment-screen headlines (stake / permission / naming) |
| `suedeTerminal / suedeTerminalPhrase` | EB 46 / 34 | terminal words ("Set.", "Noted.") / terminal phrases |
| `suedeTitle / suedeTitleEmphatic` | EB 28 / 30 | list-screen / concrete-screen headlines |
| `suedeYourTitheTerms / suedeYourTitheClose` | SB 24 / EB 26 | display-treatment body / weighted close |
| `suedeStatHero / suedeStakeAmount` | EB 118 / 92 + `.monospacedDigit()` | the stat / the stake numeral |
| `suedeCardTitle` | Figtree Bold 19 | option-card titles |
| `suedePill` | Figtree SB 18 | selection-pill labels (17.5 audit variant inline) |
| `suedeSub` | Inter 15.5/1.5 | sub/body under headlines, field text |
| `suedeKicker` | Inter SB 11.5, track .28em, UPPER | kickers + field labels |
| `suedeMicro` | Inter 12.5 | micro under CTAs, footnote links |
| `suedeCTA` | Inter SB 14.5, track .16em, UPPER | every CTA label |

Tracking is applied at call sites (`.tracking(em × size)`): headlines ≈ −0.7…−1.4, kicker 2.2–3.2, CTA 2.3.

### 1.4 Radii · spacing · motion · haptics

- **Radii:** `ctaRect 14` (Act 1/photo CTAs) · `ctaPill 27` (Act 2+ CTAs) · 16 option cards ·
  25–26 pills · `md 12` fields · 24 editorial image card.
- **Gutters:** 22 (suede list/moment/form) · 26 (sign-in) · 30 (Welcome/photo) · 32 (tagline).
  CTA bottom padding 38. Header: inline back+progress row, top 54.
- **Motion:** entrances = `TitheAnimation.suedeEnter(d)` (cubic-bezier .2,.7,.2,1), staggered
  ~.10–.15s apart, CTA last at d=0.8; state changes = `TitheAnimation.default` (.2 easeInOut);
  press = `SuedePressStyle` (12% darken + scale .985). **Reduce Motion: every reveal chain
  collapses to instant; every `withAnimation` goes through `TitheAnimation.motion(_:reduceMotion:)`.**
  Reduce Transparency: suede texture collapses to flat ground (built into TitheSuedeBackground).
- **Haptics:** `.selection` on option toggles · `.tap` on dial ticks · `.action` on CTAs
  (built into TitheSuedeCTA/GlassCTA) · `.commit/.consequence` reserved for session moments.

---

## 2 · CTA kind × use case (TitheSuedeCTA)

| Kind | Fill / label | Use case | Screens |
|---|---|---|---|
| `espresso` | espressoDeep / bone | Brand instants | Welcome "Begin" |
| `glass` (`TitheGlassCTA`) | material + bone | Photo screens | Problem, Tagline |
| `denim` | denim / bone | **Neutral forward motion** — lists, optional asks, drafts | Reclaim, How it works, Choose path, Fitness goals, Notifications, Starting Schedule |
| `red` | rouge / bone | **Money / commitment weight** — the ask costs something | Concrete, The deal, Audit, Permission (FC), KYC, Link accounts, Paywall, Celebration "Begin" |
| `cream` | cream / espressoDeep | Low-stakes naming asks | Select apps |
| `bone` | bone / espressoDeep | The stake screen (numeral owns the color) | Your tithe |
| disabled (any) | face .34 / ink .34 | gated CTAs until selection/validity | — |

Geometry: `rect` (h≥58, r14) on Act 1 + photo screens; `pill` (h≥54, r27) from the list
screens on. Labels always `suedeCTA` tracked uppercase. Always `minHeight` (Dynamic Type).

## 3 · Selection & input control × use case

| Control | Use case | Spec | Used by |
|---|---|---|---|
| `SuedeRadioCard` | **Single choice with descriptions** | face .62 → skye selected; icon chip 40; radio 21 w/ inkControl stroke | Choose path, 9B destination, Schedule intake |
| `AuditPill` | **List select, short labels** (single or multi) | minH 50 r25; face .62 → selectionCream selected + trailing check | Audit platforms/commitments, Fitness metric+threshold |
| Reclaim pill (in-screen) | **Long-form multi-select** | minH 52 r26, leading-aligned text → skye selected | Reclaim |
| `StakeDial` | **Quantitative in-range** | ink track h5 + rouge knob 30, whole-unit snap, VoiceOver-adjustable | Your tithe |
| `SuedeField` | **Form input** (identity/money) | kicker label + face r12 input surface; fixed ink text | KYC |
| `TitheConsentRow(onSuede:)` | **Legal consent gate** | box stroke inkControl → espressoDeep fill + cream check | KYC ToS, 9B ACH |
| Segmented control | **AVOIDED** | crushes at accessibility type sizes — use AuditPill stacks | — |

**Selected state contract:** fill change + border change + explicit mark (radio dot / check) —
never color alone. Unselected stroke ≥3:1 (`inkControl`) when the stroke is the indicator.

## 4 · Screen anatomies (pattern × use case)

| Pattern | Anatomy | Use case | Examples |
|---|---|---|---|
| **List screen** | header row (back+progress) → `suedeTitle` → `suedeSub` helper → options (gap 8–10) → spacer → CTA | choices & collections | Reclaim, Choose path, Audit steps, Fitness goals |
| **Moment screen** | vertically centered block; left-aligned EB 36–40 headline ≤15ch → body ink70 ≤30ch → CTA (+links 44pt) | one big ask | Permission, Select apps, HealthKit, Notifications |
| **Form screen** | `suedeTitle` → `suedeSub` → `SuedeField` stack → consent row → error (rougeDark) → CTA red | identity/money entry | KYC, Link accounts |
| **Photo screen** | `TithePhotoBackdrop` + screen-specific scrim → minimal type → glass CTA | cinematic narrative beats | Problem, Tagline, Sign-in |
| **Terminal beat** | centered `suedeTerminal` word → one-line ink70 → CTA | closure moments | "Set.", "Noted.", Celebration |
| **Display treatment** | kicker row (chip 44 + tracked label) → display-weight terms → weighted close at foot | the deal/manifesto moments | Concrete, The deal |

## 5 · Hard rules (enforced, not advisory)

1. **Fixed tokens only on suede** — grep check before commit:
   `grep -nE "primaryText|secondaryText|TitheColors.surface|\.destructive|TitheColors.accent|TitheColors.interactive"` in suede files = 0 hits.
2. **`OnboardingScreen.usesSuedeChrome`** must list every light screen — a missing entry
   renders an invisible cream chevron; a premature entry renders an invisible ink chevron.
3. **WCAG floors:** text ≥4.5:1, large text (≥24pt or ≥18.7 bold) ≥3:1, UI strokes ≥3:1.
   New color pair ⇒ run the python contrast recipe (EXPERT-AUDIT-PACKAGE.md) before commit.
4. **Touch:** every tappable ≥44pt (`.frame(minHeight: 44)` on text links).
5. **Motion:** reveals via `suedeEnter`; all imperative animation through
   `TitheAnimation.motion(_:reduceMotion:)`; no perpetual animation under Reduce Motion.
6. **No raw values** — new value ⇒ new token + doc row, in the same PR.
7. **Copy is not the system's** — strings come from the locked v2 doc / CopyBank / CMO. The
   system styles them; it never rewrites them.
8. **Legacy dark components** (`TitheOnboardingScreen`, `TitheContinueButton`,
   `TitheSelectionPill/Card`, `TitheInfoSheet`) are frozen for dark surfaces + the Quiz
   orphan; new onboarding work never adopts them.

## 6 · Per-screen mapping (the whole first-run)

| Screen | Ground | Pattern | CTA |
|---|---|---|---|
| Launch (pending lockup) | flat powder | brand instant | — |
| Welcome | flat wash | brand instant | espresso rect |
| Problem | photo/night | photo, 2 beats | glass |
| Tagline | photo/slate | photo | glass |
| Reclaim | powder | list (long-pill multi) | denim |
| How it works | powder | list (info cards) | denim |
| Choose path | powder | list (`SuedeRadioCard`) | denim |
| Concrete | powder | display treatment | red |
| The deal | **wash** (act shift) | display treatment | red |
| Audit ×5 | wash | list / terminal | red |
| Permission (+denied) | wash | moment | red |
| Select apps (+"Set.") | wash | moment / terminal | cream |
| Sign-in | photo/night | photo (brand stack) | glass capsule |
| Your tithe | wash | moment (StakeDial) | bone |
| KYC | wash | form | red |
| Link accounts ×4 | wash | form (radio cards, badges, consent) | red |
| HealthKit | wash | moment | red |
| Fitness goals | wash | list (AuditPill) | denim |
| Notifications | wash | moment | denim |
| Paywall | wash | list (plan cards) + CTA | red |
| Starting Schedule | wash | list (`SuedeRadioCard` / reveal rows) | denim |
| Celebration | wash | terminal beat | red |
