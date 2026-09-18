# Tokens — design value → Swift token

Every number in the prototypes resolves to one of the tokens below. Add the missing ones to
`Tithe/Design/TitheDesignSystem.swift` in Phase 0 (so the design linter, which requires
`TitheColors.*` / `TitheTypography.*`, keeps passing). Do not mint a new namespace, and do not
extend `AppDesignSystem.swift` or `FocusHome.swift` — both are frozen.

## 1 · The three conflicting layers

| Layer | File | Status |
|---|---|---|
| `TitheColors` / `TitheTypography` | `Design/TitheDesignSystem.swift` | **Canonical.** Extend this. |
| `AppDesignSystem` (NVA) | `Design/AppDesignSystem.swift` | Frozen. `babyBlue #A8C8E6` = `TitheColors.skye`. |
| `FocusHome` | `Design/FocusHome.swift` | Frozen. `espresso800 #1E1515` = `espressoDeep`; `paper #FAF8F0` = new `paper`. |

Where two layers hold the same hex under different names, the canonical name in the middle
column below wins.

## 2 · Color

Already in `TitheColors` — reuse, do not redefine:

| Design value | Hex | Token |
|---|---|---|
| Baby blue (primary / CTA fill / progress) | `#A8C8E6` | `skye` |
| Butter (carried, alert, settlement warmth) | `#FFF6D0` | `cream` |
| Rouge (accent only — shield failure, money moment) | `#D32929` | `rouge` |
| Bone (light utility ground) | `#F1F1EB` | `creamDark` |
| Espresso ink | `#1E1515` | `espressoDeep` |
| Immersive session ground | `#151210` | `espressoDeepest` |

Add these — the redesign's grounds and inks:

```swift
// MARK: - Redesign grounds (Sept 2026) — values read from the prototype source
static let ground       = Color(hex: "1E1515")  // app default dark ground (== espressoDeep)
static let groundTile   = Color(hex: "241A18")  // unselected path tile, used at 0.92 alpha
static let scrimBase    = Color(hex: "140E0C")  // photo scrim gradient base
static let paper        = Color(hex: "FAF8F0")  // warm paper ground (light screens)
static let creamInk     = Color(hex: "F1F1EB")  // primary text on dark grounds
static let statementInk = Color(hex: "F5F1EA")  // statement headlines and block titles
static let inkLightMode = Color(hex: "2B1F14")  // primary text on paper/bone
static let insightSlate = Color(hex: "1F2A31")  // Clarity insight surface
static let pendingGold  = Color(hex: "E3C87E")  // transfer pending eyebrow / value
```

Ink opacity ladder — these are the prototype's actual alphas. The ladder is **not symmetric**:
0.58 cream on espresso clears 6:1, while 0.58 espresso on paper is only 3.98:1, so the light
mode values are deliberately heavier.

| Role | On dark (`creamInk`) | On light (`inkLightMode`) |
|---|---|---|
| Primary | 1.00 | 1.00 |
| Soft (supporting sentence, secondary CTA) | 0.66 | 0.70 |
| Faint (labels, footnotes, captions) | 0.58 | 0.68 |
| Statement sub | 0.76 | — |
| Hairline / divider | 0.14 | 0.12 |
| Hairline strong (selector ring, stepper border) | 0.30 | 0.24 |
| Cell fill | 0.06 | — |
| Home indicator | 0.50 | 0.35 |

Add: `TitheOpacity.soft = 0.66`, `.faint = 0.58`, `.statementSub = 0.76`, `.hairline = 0.14`,
`.hairlineStrong = 0.30`, `.cellFill = 0.06`, plus the light-mode pair `.softLight = 0.70`,
`.faintLight = 0.68`.

**Never** auto-color a negative number red or a completed state green. Rouge is reserved for
shield failure and the money moment; a month-over-month decrease is neutral ink.

## 3 · Typography

Font files already in the repo at `Tithe/Fonts/` — PostScript names exactly:
`NeueHaasDisplay-Bold`, `NeueHaasDisplay-Mediu` (truncated name, not a typo),
`NeueHaasDisplay-Roman`, `FuturaCyrillicBook`.

The sizes below are the exact set the prototype uses. Do not interpolate new ones.

| Role | Font | Size | Line | Tracking | Token |
|---|---|---|---|---|---|
| Amount hero (`$25`, `1,500`) | Bold | **88** | 0.92 | −0.045em | `amountFigure` (add) |
| Clock hero (remaining time) | Bold | **76** | 0.92 | −0.045em | `clockFigure` (add) |
| Figure / carried hero | Bold | **68** | 0.92 | −0.045em | `heroFigure` (add) |
| Deal money value | Bold | 54 | 1.22 | −0.035em | — (inline on `dealCells`) |
| Display headline | Bold | **44** | 1.02 | −0.038em | `displayHeadline` (add) |
| Statement headline | Bold | **38** | 1.02 | −0.038em | `statementHeadline` (add) |
| Title headline | Bold | **34** | 1.10 | −0.030em | `headlineBold` (add) |
| Card price / deck value | Bold | 26 | 1.16 | −0.026em | `priceFigure` (add) |
| Clock cell value | Medium | 24 | 1.16 | −0.026em | `cellFigure` (add) |
| Block / path title | Bold | 22 | 1.24 | −0.020em | `blockTitle` (add) |
| Step text, deal sentence | Medium | 20–21 | 1.24 | −0.020em | `stepBody` (add) |
| Sub / supporting sentence | Roman | **19** | 1.45 (1.5 statement) | −0.015em | `subLarge` (add) |
| Choice name, settle title | Medium | 19 | 1.32 | −0.015em | `labelLarge` |
| Terms value | Medium | 18 | 1.32 | −0.015em | `labelMedium` |
| Record cell label | Roman | 17 | 1.32 | 0 | `bodyMedium` |
| Secondary CTA, choice line | Roman | 16 | 1.45 | 0 | `bodySmall` |
| Footnote, caption, note, pill label | Roman | **14** | 1.40 | 0 | `subtitleSmall` |
| Micro label — eyebrow, figure label, terms key | FuturaCyrillicBook | 11 | 1.20 | **0.22em** | `microLabel` (add) |
| Micro label — record cell value | FuturaCyrillicBook | 12 | 1.20 | **0.16em** | `microValue` (add) |
| CTA label | **Bold** | 17 | 1.20 | 0.02em | `ctaLabel` (add) |

```swift
static let amountFigure      = Font.custom("NeueHaasDisplay-Bold",  size: 88, relativeTo: .largeTitle)
static let clockFigure       = Font.custom("NeueHaasDisplay-Bold",  size: 76, relativeTo: .largeTitle)
static let heroFigure        = Font.custom("NeueHaasDisplay-Bold",  size: 68, relativeTo: .largeTitle)
static let displayHeadline   = Font.custom("NeueHaasDisplay-Bold",  size: 44, relativeTo: .title)
static let statementHeadline = Font.custom("NeueHaasDisplay-Bold",  size: 38, relativeTo: .title)
static let headlineBold      = Font.custom("NeueHaasDisplay-Bold",  size: 34, relativeTo: .title)
static let blockTitle        = Font.custom("NeueHaasDisplay-Bold",  size: 22, relativeTo: .title3)
static let subLarge          = Font.custom("NeueHaasDisplay-Roman", size: 19, relativeTo: .body)
static let ctaLabel          = Font.custom("NeueHaasDisplay-Bold",  size: 17, relativeTo: .body)
static let microLabel        = Font.custom("FuturaCyrillicBook",    size: 11, relativeTo: .caption)
static let microValue        = Font.custom("FuturaCyrillicBook",    size: 12, relativeTo: .caption)
```

SwiftUI takes tracking in points, not em: `tracking(size × em)`. A 38pt headline at −0.038em is
`.tracking(-1.44)`; an 11pt micro label at 0.22em is `.tracking(2.42)`.

Rules: hero figures and any changing number use `.monospacedDigit()`. Micro labels are
`.textCase(.uppercase)` — nothing else is. Body never below 16pt; UI text never below 11pt
(micro labels only). Digit-group thousands; durations read `2h 30m`.

## 4 · Metrics

| Value | Number | Token |
|---|---|---|
| Screen gutter | **34** (24 on dense/utility screens) | `TitheSpacing.gutter` 34, `gutterDense` 24 (add) |
| Content bottom inset | 38 | `TitheSpacing.contentBottom` (add) |
| CTA block padding-top | 20 (0 on statement screens) | — |
| Stack gap, tight / default / section | 8 / 16 / 32 | `sm` / `lg` / `xxxl` |
| CTA height | **58** | `TitheLayout.ctaHeight` (add) |
| CTA radius | Capsule | `TitheRadius.circle` |
| Record cell radius | 16 | `TitheRadius.card` → 16 |
| Block / path cell radius | 18 | `TitheRadius.block` 18 (add) |
| Plan card radius | 22 | `TitheRadius.cardLarge` 22 (add) |
| Exit deck card radius | 24 | `TitheRadius.deck` 24 (add) |
| Amount stepper height | 52 | `TitheLayout.stepperHeight` (add) |
| Rating pill height | 40 | `TitheLayout.pillHeight` (add) |
| Content top (default / centered / low) | 124 / 142 / 583 | `TitheLayout.contentTop*` (add) |
| Content bottom inset | 38 | `TitheSpacing.contentBottom` (add) |
| Gutter (default / dense) | 34 / 24 | `TitheSpacing.gutter` 34, `gutterDense` 24 |
| Hairline width | 1 | — |
| Min tap target | 44 | `TitheLayout.minTapTarget` |
| Design frame | 402 × 874 (iPhone 16 Pro) | reference PNG size |

**Two sanctioned exceptions** — carried over from the audit, do not "fix" them:
1. The Shield panel CTA is **272pt wide**, not full width.
2. Amount steppers are **52pt outline** buttons, not 58pt filled pills.

## 5 · Buttons

| Style | Fill | Ink | Height | Border |
|---|---|---|---|---|
| Primary | `skye` | `espressoDeep` | 58 | none |
| Quiet (secondary) | clear | `creamInk` @ 0.78 | 58 | none |
| Outline (on dark) | clear | `creamInk` | 58 | 1pt `creamInk` @ 0.15 |
| Outline (on paper) | clear | `espressoDeep` | 58 | 1pt `espressoDeep` @ 0.14 |
| Destructive | clear | `rouge` | 58 | none |

All Capsule, all label `ctaLabel` sentence case. Press: `brightness(0.96)` and a 1pt settle.
No uppercase, no tracking-out, no square corners, no shadow.

## 6 · Layout grammars

Three, and every screen is one of them:

- **Statement** — full-bleed photograph, espresso scrim bottom-up, bold statement bottom-anchored
  above the CTA. Onboarding beats, celebration, some Home states.
- **Decision (centered thirds)** — hero figure + micro label in the upper third, one centered
  sentence, fact cells, CTAs bottom-anchored. Every commit / exit / consequence screen.
- **Record (list)** — heading, then surface-tone cells with `gap`, no hairline-divider rows.
  Clarity, Schedule, Settings, Ledger, Habits.

Sessions are dark and immersive. Utility and dense screens may use `paper`/`creamDark`.
Max two ground colors per flow.
