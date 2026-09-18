# Tithe — Design Tokens

**Status:** Canonical working draft  
**Last updated:** September 18, 2026  
**Canonical implementation:** `Tithe/Design/TitheDesignSystem.swift`

Tokens translate Tithe’s visual system into reusable implementation values.

> **Every reusable design value must resolve to a canonical token.**

One-off values may exist only when they represent an intentional, documented exception rather than an unmodeled pattern.

---

## 1. Token Architecture

Tithe uses three levels of design-system values:

### Primitive tokens

Primitive tokens define the underlying value itself.

Examples:

- a color
- a spacing value
- a radius
- a font family
- a type size

Primitive tokens should not describe the UI role they happen to serve on one screen.

### Semantic tokens

Semantic tokens define what a value **does**.

Examples:

- primary background
- primary text on dark
- primary action fill
- carried-state surface
- subtle divider

Components should consume semantic tokens whenever the value represents a role rather than an intrinsic design value.

### Component tokens

Component tokens define values intentionally tied to a specific reusable component or composition.

Examples:

- amount figure
- clock figure
- record-cell radius
- primary-button height

A component token may resolve to a primitive or semantic token.

### Preferred relationship

```text
Primitive
skye

    ↓

Semantic
actionPrimaryFill

    ↓

Component
PrimaryButton.fill
```

Do not mint a new primitive when an existing value already matches.

---

## 2. Source of Truth

`TitheDesignSystem.swift` is the only canonical implementation source for new design tokens.

The following are legacy layers:

| Legacy layer | Status |
|---|---|
| `Design/AppDesignSystem.swift` | Frozen |
| `Design/FocusHome.swift` | Frozen |

Legacy layers may remain during migration, but they must not:

- define new canonical values
- introduce new token names
- determine future design decisions
- override `TitheDesignSystem.swift`

Where legacy files use different names for the same underlying value, the canonical token in this document governs future implementation.

Duplicate legacy values should resolve to one canonical primitive token and, where needed, separate semantic aliases.

---

# 3. Color

> **A primitive says what a color is. A semantic token says what the color does.**

Color identifies brand, hierarchy, state, and interaction.

It does not assign moral value to Member behavior.

Do not automatically map:

- red → bad
- green → good
- yellow → warning

Color must never be the only indicator of meaning.

---

## 3.1 Primitive Palette

### Canonical primitives

| Primitive | Hex | Notes |
|---|---:|---|
| `skye` | `#A8C8E6` | Baby blue |
| `butter` | `#FFF6D0` | Formerly `cream` |
| `rouge` | `#D32929` | Accent primitive |
| `bone` | `#F1F1EB` | Formerly `creamDark`; also replaces duplicate `creamInk` |
| `paper` | `#FAF8F0` | Warm light ground |
| `espressoDeep` | `#1E1515` | Primary espresso; also replaces duplicate `ground` |
| `espressoDeepest` | `#151210` | Immersive dark ground |
| `espressoTile` | `#241A18` | Formerly `groundTile` |
| `espressoInk` | `#2B1F14` | Formerly `inkLightMode` |

### Provisional primitives under review

These values existed in the September prototype and should remain only if visual review confirms that the distinction is perceptible and useful.

| Provisional primitive | Hex | Current source |
|---|---:|---|
| `ivory` | `#F5F1EA` | Formerly `statementInk` |
| `scrimBase` | `#140E0C` | Existing photo-scrim base |

Do not preserve a near-duplicate primitive solely because it appeared in a prototype.

### Removed

The following prototype colors are no longer part of the Tithe palette:

- `insightSlate` / `#1F2A31`
- `pendingGold` / `#E3C87E`

Clarity does not receive a proprietary color.

Pending does not receive a proprietary color.

---

## 3.2 Semantic Color Tokens

Components should use semantic roles rather than raw color names whenever the color communicates function.

### Backgrounds

```text
backgroundPrimary        → espressoDeep
backgroundImmersive      → espressoDeepest
backgroundPaper          → paper
backgroundUtility        → bone
surfaceSubtleDark        → espressoTile
```

If the provisional `scrimBase` survives review, it may remain as a dedicated visual primitive for photographic scrims.

### Text on dark

```text
textPrimaryOnDark        → bone @ 1.00
textSecondaryOnDark      → bone @ 0.66
textTertiaryOnDark       → bone @ 0.58
textStatementSubOnDark   → bone @ 0.76
```

If `ivory` survives review, statement headlines may resolve to `ivory` where the distinction is intentional.

### Text on light

```text
textPrimaryOnLight       → espressoInk @ 1.00
textSecondaryOnLight     → espressoInk @ 0.70
textTertiaryOnLight      → espressoInk @ 0.68
```

### Actions

```text
actionPrimaryFill        → skye
actionPrimaryInk         → espressoDeep
```

Quiet and outline actions should resolve through semantic foreground and border tokens for the current surface rather than through separate dark/light component variants.

### State and accent

Semantic state and accent roles remain separate even when they resolve to the same primitive.

```text
stateCritical            → rouge
financialAccent          → rouge

stateCarriedSurface      → butter
stateSettlementSurface   → butter
```

A critical state and a financial moment are not the same semantic concept.

A carried state and a settlement state are not the same semantic concept.

Their current shared color does not merge their meanings.

### Pending

Pending should be communicated through:

- language
- hierarchy
- provenance
- opacity or surface treatment where appropriate

Do not create a proprietary pending hue.

---

## 3.3 Opacity and Contrast

The prototype’s dark and light opacity ladders are intentionally asymmetric.

On dark surfaces, lower-opacity Bone remains sufficiently legible.

On light surfaces, Espresso must remain heavier.

### Reference values

| Role | On dark | On light |
|---|---:|---:|
| Primary | 1.00 | 1.00 |
| Secondary | 0.66 | 0.70 |
| Tertiary | 0.58 | 0.68 |
| Statement sub | 0.76 | — |
| Divider subtle | 0.14 | 0.12 |
| Border strong | 0.30 | 0.24 |
| Surface subtle | 0.06 | — |
| Home indicator | 0.50 | 0.35 |

Low-level opacity values may remain available internally, but product components should consume semantic composite tokens whenever possible.

Prefer:

```swift
TitheColors.textSecondaryOnDark
```

over:

```swift
TitheColors.bone.opacity(TitheOpacity.soft)
```

The component should not need to know whether “secondary” means `0.66` or `0.70` on a given surface.

---

# 4. Typography

> **Typography is Tithe’s primary instrument of hierarchy and attitude.**

The system should preserve editorial range without turning every prototype size into a global text style.

Typography is organized into:

1. font primitives
2. semantic text styles
3. component figure styles

---

## 4.1 Font Primitives

Font files in `Tithe/Fonts/` use the following PostScript names:

```text
NeueHaasDisplay-Bold
NeueHaasDisplay-Mediu
NeueHaasDisplay-Roman
FuturaCyrillicBook
```

`NeueHaasDisplay-Mediu` is intentionally truncated in the current font metadata. Do not silently “correct” it in code unless the font file itself is replaced or verified.

### Roles

**Neue Haas Display**  
Primary interface and editorial type.

**Futura Cyrillic Book**  
Functional micro metadata only.

> **Futura is metadata, not personality.**

Do not use Futura simply to make a screen feel more branded.

---

## 4.2 Semantic Text Styles

The reusable text hierarchy is:

| Style | Weight | Size | Tracking | Notes |
|---|---|---:|---:|---|
| `display` | Bold | 44 | −0.038em | Largest reusable headline |
| `statement` | Bold | 38 | −0.038em | Editorial statement |
| `title` | Bold | 34 | −0.030em | Primary screen title |
| `sectionTitle` | Bold | 22 | −0.020em | Block / section title |
| `bodyLarge` | Medium | **TBD: 20 or 21** | −0.020em | Must resolve to one exact value |
| `body` | Roman | 19 | −0.015em | Supporting sentence |
| `labelLarge` | Medium | 19 | −0.015em | Choice / settlement title |
| `label` | Medium | 18 | −0.015em | Terms value |
| `bodyMedium` | Roman | 17 | 0 | Record-cell label |
| `bodySmall` | Roman | 16 | 0 | Secondary copy |
| `caption` | Roman | 14 | 0 | Footnote / pill label |
| `micro` | Futura Cyrillic | 11 | +0.22em | Uppercase metadata only |
| `microValue` | Futura Cyrillic | 12 | +0.16em | Compact metadata value |
| `cta` | Bold | 17 | +0.02em | Button label |

### `bodyLarge` must be resolved

The prototype contains `20–21pt`.

A canonical token cannot contain a range.

Before implementation, determine whether:

- `20pt` is the reusable semantic style and `21pt` was prototype drift, or
- the two sizes represent genuinely distinct roles that should be documented separately.

Do not ship `20–21pt` as a token definition.

---

## 4.3 Component Figure Styles

Large figures are intentionally expressive and tied to specific compositions.

They should not be treated as general-purpose type sizes.

| Component style | Weight | Size | Tracking | Use |
|---|---|---:|---:|---|
| `amountFigure` | Bold | 88 | −0.045em | Amount selection |
| `clockFigure` | Bold | 76 | −0.045em | Remaining time |
| `heroFigure` | Bold | 68 | −0.045em | Large accumulated / carried figure |
| `valueFigure` | Bold | 54 | −0.035em | Large value in decision surfaces |
| `priceFigure` | Bold | 26 | −0.026em | Plan / deck value |
| `cellFigure` | Medium | 24 | −0.026em | Clock / value cell |

The abandoned “deal” terminology is retired from token names.

---

## 4.4 Line Height

Bare prototype multipliers such as `0.92`, `1.02`, and `1.45` are not sufficient implementation specifications on their own.

For any multi-line style, document:

- font size
- intended line height
- tracking

Only encode line height where line height affects the rendered composition.

Do not create runtime complexity for large figure styles that are always single-line.

---

## 4.5 Tracking

Design tracking is defined proportionally.

SwiftUI accepts tracking in points, so implementation must preserve the intended proportional relationship as type scales.

Do not freeze tracking to a single reference-frame point value if the type style scales with Dynamic Type.

Example at the reference size:

```text
38pt × −0.038em ≈ −1.44pt
```

At larger accessibility sizes, the effective tracking should scale with the type rather than remain permanently fixed at `−1.44pt`.

---

## 4.6 Dynamic Type

> **Type scales; composition adapts. Type does not shrink to protect the reference layout.**

When accessibility text grows:

- containers may grow
- rows may stack
- labels may wrap
- figures may recompose
- buttons may expand where needed

Do not use aggressive `minimumScaleFactor()` behavior merely to preserve the prototype screenshot.

---

## 4.7 Numeric Typography

Any number that updates in place should use tabular / monospaced digits unless a documented component reason requires otherwise.

This includes:

- countdowns
- dollar amounts
- step progress
- accumulated reclaimed time

Number formatting rules belong to the Data & Number Formatting specification, not Typography.

---

# 5. Metrics

> **Tokenize relationships, not screenshots.**

Reusable spacing, dimensions, and geometry must resolve to canonical tokens.

Absolute prototype coordinates do not become global layout tokens.

---

## 5.1 Spacing

The current reusable relationships include:

| Role | Value |
|---|---:|
| Tight stack gap | 8 |
| Default stack gap | 16 |
| Section gap | 32 |
| Default screen gutter | 34 |
| Dense / utility gutter | 24 |
| Content bottom inset | 38 |

The existing code names these using the current spacing scale (`sm`, `lg`, `xxxl`, etc.).

Before final implementation, the token document should expose the **full canonical spacing ladder** so designers and engineers can see what `md`, `xl`, and any other existing values represent.

Do not invent intermediate spacing values merely to complete a mathematical sequence.

> **Spacing tokens create rhythm, not mathematical purity.**

The system may retain intentional editorial values such as 34pt and 38pt where they are consistently reused.

---

## 5.2 Control Dimensions

| Component | Visual height |
|---|---:|
| Primary / Quiet / Outline / Critical button | 58 |
| Amount stepper | 52 |
| Compact rating / selector pill | 40 |
| Minimum interactive target | 44 |

Visual size and interactive target size are not the same thing.

A control may render below 44pt visually only when:

- its tappable area remains at least 44 × 44pt
- adjacent targets preserve adequate separation

---

## 5.3 Radius

Current component relationships:

| Component | Radius |
|---|---:|
| Record cell | 16 |
| Choice / block cell | 18 |
| Plan card | 22 |
| Exit deck | 24 |
| CTA | Capsule |

Do not use a mixed naming system such as `card`, `block`, `cardLarge`, and `deck` as though these are one coherent scale.

Preferred structure:

### Primitive radii

```text
radius16
radius18
radius22
radius24
radiusCapsule
```

### Component aliases

```text
recordCellRadius      → radius16
choiceBlockRadius     → radius18
planCardRadius        → radius22
exitDeckRadius        → radius24
ctaRadius             → radiusCapsule
```

---

## 5.4 Borders

```text
hairlineWidth = 1
```

Border color and opacity should resolve through semantic color tokens rather than being embedded in the border-width token.

---

## 5.5 Layout

Remove the following as global tokens:

```text
contentTopDefault = 124
contentTopCentered = 142
contentTopLow = 583
```

These are prototype positions, not reusable design-system relationships.

Production layout should resolve through:

- safe areas
- available geometry
- content height
- accessibility settings
- relational alignment
- bottom anchoring
- task-specific composition

Do not encode global y-coordinates from the prototype.

---

## 5.6 Reference Frame

```text
Reference frame: 402 × 874
Device reference: iPhone 16 Pro
```

The reference frame exists for prototype comparison and visual QA only.

It does not define runtime geometry.

> **The reference frame is a composition reference, not a cage.**

---

## 5.7 Component-Specific Dimensions

Specialized controls may define their own dimensions when the interaction model materially differs from the primary Button component.

This is not an “exception.”

Examples:

- Amount Stepper: 52pt
- Primary Button: 58pt

### Shield / protected-app panel CTA

The prototype uses a 272pt CTA width.

Do not promote `272pt` to a global token until the component is reviewed responsively.

If the design intention is a deliberately constrained centered CTA, document the relationship and responsive behavior rather than blindly preserving the reference-frame width.

---

# 6. Buttons

> **Button styling communicates action hierarchy, not moral judgment.**

Canonical variants:

1. Primary
2. Quiet
3. Outline
4. Critical

Light and dark surface behavior is handled through semantic color tokens, not separate button variants.

---

## 6.1 Primary

The dominant continuation of the current state.

```text
Fill   → actionPrimaryFill
Ink    → actionPrimaryInk
Height → 58
Shape  → Capsule
Type   → cta
```

### Rule

A decision surface should normally contain one Primary action.

Primary means:

**the clearest continuation of the current interaction state**

not:

- the action Tithe prefers
- the action with the best business outcome
- the action that keeps the Member inside the product

---

## 6.2 Quiet

An available action that should not compete visually with the Primary action.

Typical uses:

- Not now
- Back
- View terms
- Maybe later

```text
Fill   → clear
Ink    → semantic secondary-action ink
Height → 58
Shape  → Capsule
Type   → cta
```

---

## 6.3 Outline

A meaningful alternate action requiring clearer affordance than Quiet.

```text
Fill   → clear
Ink    → semantic foreground for current surface
Border → semantic subtle border for current surface
Height → 58
Shape  → Capsule
Type   → cta
```

Outline automatically adapts to light and dark surfaces.

Do not create separate `outlineDark` and `outlinePaper` variants.

---

## 6.4 Critical

Reserved for genuinely irreversible, destructive, or materially consequential actions.

```text
Fill   → clear
Ink    → actionCritical
Height → 58
Shape  → Capsule
Type   → cta
```

`actionCritical` currently resolves to `rouge`.

Rouge does not indicate that the Member has made a “bad” choice.

Do not style an action as Critical merely because it triggers a consequence.

For example, **End early** should not become Critical by default simply because the Member’s chosen consequence will execute.

---

## 6.5 Labels

All canonical CTA buttons use `cta`.

Button labels are:

- sentence case
- not uppercase
- not artificially tracked out

---

## 6.6 Press State

Pressed feedback should be subtle and tactile.

Use:

- a small tonal change
- a 1pt visual settle

Do not use:

- bounce
- glow
- shadow
- celebratory motion
- exaggerated scale

The previous prototype instruction `.brightness(0.96)` is not canonical.

The exact implementation value should be confirmed through visual QA and implemented once in the shared Button style.

---

## 6.7 Decision Integrity

> **Visual hierarchy may clarify a decision. It may not manipulate a Member toward Tithe’s preferred outcome.**

Take particular care in flows involving:

- money
- account connection
- permissions
- philanthropy
- settlement
- irreversible actions

Hierarchy should reflect interaction logic, not conversion preference.

---

# 7. Layout Grammars

> **Tithe uses a small set of compositional grammars so every screen feels related without feeling repetitive.**

A grammar defines:

- hierarchy
- spatial relationship
- visual tempo
- where attention lands first

A grammar does not define fixed coordinates.

Choose the grammar based on the Member’s task, not on which composition looks better.

---

## 7.1 Statement

One dominant idea, minimal supporting copy, immersive visual treatment, and a clear action region.

Typical uses:

- onboarding beats
- major brand moments
- selected reclaimed-state moments
- selected Home states
- editorial transitions

A Statement surface may use:

- full-bleed photography
- a bottom-up Espresso scrim
- a bold statement
- a bottom-anchored action region

These are compositional tools, not fixed-coordinate requirements.

Do not use “celebration” as the governing concept for completion states.

Use **significant acknowledgement** or **reclaimed-state moment** where appropriate.

---

## 7.2 Decision

One dominant value or choice, necessary context, terms, and a resolved action area.

Preferred hierarchy:

```text
Value
↓
Meaning
↓
Terms
↓
Action
```

Typical uses:

- setting a Tithe
- reviewing terms
- ending early
- choosing a consequence
- settlement choices
- any screen where the Member must understand a decision before acting

The screen should not present more information than is necessary to make the decision safely.

Do not hardcode an “upper-third” y-position as the definition of the grammar.

---

## 7.3 Record

Structured information intended to be scanned, compared, reviewed, or revisited.

Typical uses:

- Schedule
- Settings
- History
- Ledger
- Habits
- structured Clarity output

Prefer:

- grouped surfaces
- spacing
- typography
- conceptual cells

over full-width divider-list styling.

Do not introduce a cell boundary when spacing and type hierarchy can communicate the grouping more clearly.

---

## 7.4 Grammar Transitions

Tithe flows often move through a predictable cognitive sequence:

```text
frame → decide → live → record
```

### Statement → Decision

Worldview or emotional framing resolves into a concrete choice.

### Decision → Active state

Once a decision is committed, the interface quiets.

### Active state → Record

Once complete, the action becomes part of the Member’s history.

These transitions are design heuristics, not mandatory navigation patterns.

---

## 7.5 Surface Modes

Active reclaiming may use the immersive Espresso ground.

Utility and dense information surfaces may use Paper or Bone.

Use no more than two primary **ground families** within a single flow unless a meaningful state transition requires otherwise.

Visual distinction should reinforce behavioral state, not become decoration.

---

## 7.6 Content Variance

Every grammar must survive:

- Dynamic Type
- longer localized copy
- missing optional content
- additional consent or legal text
- smaller devices
- changed safe areas

A grammar is defined by relationships, not by the exact dimensions of one prototype screenshot.

---

# 8. Data & Number Formatting

Formatting rules are separate from typography.

Current canonical rules:

- digit-group thousands
- durations use compact notation such as `2h 30m`

This section should be expanded before final implementation to define:

- currency
- percentages
- decimal precision
- dates
- time ranges
- zero treatment
- unavailable values
- large-number abbreviations
- signed changes
- comparison syntax

All formatting must comply with the Design Law’s **Truth & Data** principles.

---

# 9. Migration Constraints

These instructions govern migration from the current legacy system.

### Extend only

Add missing canonical tokens to:

```text
Tithe/Design/TitheDesignSystem.swift
```

### Frozen

Do not extend:

```text
Tithe/Design/AppDesignSystem.swift
Tithe/Design/FocusHome.swift
```

unless a separate migration decision explicitly reopens them.

### Linting

The current design linter expects canonical design-system usage rather than arbitrary one-off values.

New implementation should resolve through the canonical Tithe token system rather than creating local visual constants.

### Legacy aliases

Legacy aliases may temporarily map to canonical tokens during migration.

They must not:

- become new sources of truth
- create additional canonical names for identical primitives
- justify retaining duplicate values indefinitely

### Removal criteria

A legacy alias or file should be eligible for removal once:

- no active production surface depends on it
- the replacement token or component is canonical
- migration has been verified through visual QA and regression testing

---

# 10. Open Decisions

The following items remain intentionally unresolved and should not be silently decided in implementation.

### Color

- Does `ivory #F5F1EA` create a meaningful enough distinction from `bone #F1F1EB` to remain?
- Does `scrimBase #140E0C` need to remain separate from `espressoDeepest #151210`?

### Typography

- Resolve `bodyLarge` to one exact size: `20pt` or `21pt`.
- Confirm final line-height values for multi-line semantic styles.
- Confirm the Dynamic Type implementation for proportional tracking.

### Metrics

- Surface the full existing spacing ladder and reconcile its naming.
- Confirm responsive behavior for the prototype’s 272pt constrained CTA.

### Component language

- Member-facing terminology for apps made inaccessible remains under review.
- The umbrella term for Future / Fitness / Philanthropy remains unresolved and should not be encoded into new token or component names.

---

# 11. Governing Principles

Before adding a new token, ask:

1. Is this value reusable?
2. Is it a primitive, semantic role, or component-specific value?
3. Does an equivalent canonical token already exist?
4. Is this an intentional system decision or prototype residue?
5. Does the token name describe what the value **is** or what it **does** at the correct layer?
6. Will this remain meaningful if the visual implementation changes?
7. Does it comply with Tithe Design Law?
8. Can the component consume a semantic token instead of a raw primitive?
9. Is an “exception” actually a different component?
10. Are we tokenizing a relationship — or merely preserving a screenshot?

When in doubt:

> **Tokenize relationships, not screenshots.**
