 > **SUPERSEDED (2026-06-11):** the canonical design system is now
> **[TITHE-DESIGN-SYSTEM.md](TITHE-DESIGN-SYSTEM.md)** (suede system + use-case variation
> tables). This file describes the pre-suede adaptive token set, which still governs the
> MAIN APP surfaces (Dashboard/Settings/Community) until their post-launch pass.

# Design Tokens & Components Cheat-Sheet

The vocabulary to design and spec against. Source of truth: `Tithe/Design/TitheDesignSystem.swift`
(palette aligned to the 2026 NVA brand deck). **Specs should reference these names; views must
contain zero raw values.** If a design needs a value not listed here, name it as "new token
needed" and I'll mint it.

---

## Colors — `TitheColors`

### Use these (semantic, adaptive light/dark) for almost everything

| Token | Light | Dark | Use |
|-------|-------|------|-----|
| `background` | cream | espressoDeep | screen background |
| `surface` | creamDark | espressoMid | cards, fields, raised surfaces |
| `primaryText` | espresso | warmWhite | headings, body |
| `secondaryText` | darkened stone | stone | subtext, captions (AA-safe) |
| `accent` | espresso | skye | accent text/icons |
| `accentForeground` | cream | espresso | text on `accent` fills |
| `interactive` | rouge | skye | selections, CTA highlights, progress fills |
| `interactiveForeground` | cream | espresso | text on `interactive` fills |
| `destructive` | rougeDark | rougeWarm | delete / disconnect / cancel (AA-safe both modes) |
| `success` | skyeDeep | skye | success / completion |
| `settled` | warm taupe | muted parchment | a fulfilled obligation that should **recede**, not celebrate |
| `border` | parchment | skye 20% | borders |
| `divider` | espresso 8% | stone 20% | dividers |

### Immersive (active session — always dark)
`immersiveBackground`, `immersiveSurface`, `immersiveText`, `immersiveSubtle` (stone 75%, AA-checked), `holdProgress` (skye).

### Raw palette (only when a semantic token genuinely doesn't fit — flag it)
Skye `skye`/`skyeMid`/`skyeDeep` · Rouge `rouge`/`rougeDark`/`rougeWarm` · `cream`/`warmWhite`/`creamDark` · `espresso`/`espressoDeep`/`espressoMid`/`espressoDeepest` · `stone`/`parchment`.

> **Legacy aliases are deprecated** (`courtGreen`, `forest`, `chartreuse`, `ink`, `cognac`, `onboardingDark`, etc.). Never spec against them — they map to NVA names for back-compat only.

---

## Typography — `TitheTypography`

Two-tier system: **Figtree** (display/headline/title/CTA) + **Inter** (body/label/caption/data).
All tokens carry Dynamic Type via `relativeTo:`. Money/timer digits use `.monospacedDigit()` (Inter tnum).

| Token | Font / size | Role |
|-------|-------------|------|
| `displayLarge` / `displayMedium` / `displaySmall` | Figtree SemiBold 64 / 56 / 48 | hero numbers, feature titles |
| `headlineLarge` / `headlineMedium` / `headlineSmall` | Figtree Medium 32 / 28 / 24 | section + screen headers |
| `titleLarge` | Figtree Medium 26 | priming screens, sub-headers |
| `subtitleLarge` / `Medium` / `Small` | Inter 17 / 16 / 14 | descriptive secondary |
| `bodyLarge` / `bodyMedium` / `bodySmall` / `bodyXSmall` | Inter 18 / 16 / 16 / 14 | body (**16 = brand min**) |
| `labelLarge…XSmall` | Inter 17 / 15 / 14 / 13 | labels |
| `captionLarge` / `captionSmall` | Inter 12 / 12 | captions (**12 = UI floor**) |
| `ctaLarge` / `ctaMedium` | Figtree Medium 22 / 20 | buttons / CTAs |
| `scriptLarge` / `Medium` / `Small` | Inter Italic 28 / 22 / 18 | quotes, celebration (the one italic) |

> Body minimum is 16pt; smallest UI text is 12pt. Don't spec below these.

---

## Spacing — `TitheSpacing`  (4-pt scale)
`xs 4` · `sm 8` · `md 12` · `lg 16` · `xl 20` · `xxl 24` · `xxxl 32` · `bottom 40` · `safeBottom 48` · `onboardingHorizontal 40` · `onboardingBottom 60`

## Corner radius — `TitheRadius`
`none 0` · `xxs 4` · `xs 6` · `sm 8` · `md 12` · `lg 20` · `pill 24` · `circle 9999` · `card 16` · `cardEmphasis 18`

## Opacity — `TitheOpacity`
`subtle .06` · `light .15` · `faint .2` · `medium .3` · `muted .35` · `disabled .4` · `half .5` · `heavy .6` · `strong .7` · `intense .8` · `full 1`

## Motion — `TitheAnimation`
Durations: `durationQuick .15` · `durationDefault .2` · `durationStandard .25` · `durationSubtle .3` · `durationSlow .4` · `durationEntrance .6`.
Named: `quick` · `default` · `standard` · `subtle` · `slow` · `entrance` · `spring` · `gentleSpring`.
**Reduced-motion:** wrap every imperative animation in `TitheAnimation.motion(_:reduceMotion:)` (returns `nil` when Reduce Motion is on). Spec which animations are decorative (drop under reduce-motion) vs meaningful.

## Haptics — `TitheHaptics`
Semantic `Feel`: `.selection` · `.tap` · `.action` (CTA/advance) · `.commit` (begin session) · `.consequence` (felt cost) · `.success` · `.warning` · `.error`. Spec intent, not raw UIKit styles. Gated on `tithe.haptics.enabled`.

## Shadow — `TitheShadow` / `.titheShadow(_:)`
`.sm` (cards/fields) · `.md` (modals/floating) · `.lg` (popovers). Use the modifier; don't hand-roll shadows.

## Layout — `TitheLayout`
`minTapTarget 44` — every interactive element must meet this.

---

## Reusable components (reuse before building new)

| Component | File | What it is |
|-----------|------|-----------|
| `TitheContinueButton` | `Theme.swift` | Primary onboarding CTA (full-width, loading state) |
| `TitheOnboardingScreen` | `Theme.swift` | Onboarding screen scaffold (espresso bg, progress, back) |
| `TitheSelectionCard` | `Theme.swift` | Selectable card (method/option choices) |
| `TitheSelectionPill` | `Components/TitheSelectionPill.swift` | Selectable pill (multi-select chips) |
| `TitheConsentRow` | `Views/LegalConsentView.swift` | Checkbox + disclosure slot; **`onDark` param** (set true on espresso backgrounds) |
| `TitheInfoSheet` | `Components/TitheInfoSheet.swift` | Info/explainer sheet |
| `TitheScreenWrapper` | `Components/TitheScreenWrapper.swift` | Generic screen wrapper |
| `TitheLogo` | `Design/TitheDesignSystem.swift` | Wordmark/logo (asset or text fallback) |
| `TithePrimaryButtonStyle` | `Design/TitheDesignSystem.swift` | Press scale/opacity button style |
| `PlanCardView` | `Screens/Paywall/PlanCardView.swift` | Subscription plan card |
| `PresetPillsRow` | `Views/PresetPillsRow.swift` | Session-preset pills |
| `TrialBannerCardView` | `Views/TrialBannerCardView.swift` | Trial-status banner |
| `DashboardHabitCard` | `Screens/Habits/DashboardHabitCard.swift` | Habit card w/ checkbox |

> A new design that resembles one of these should extend it (add a prop/variant), not fork it. Flag if a variant is needed.
