# Tithe -- Brand Context

This file is the source of truth for brand identity, voice, and design intent.
Every session starts here. Every design decision is tested against it.

For technical scope and architecture, see `.planning/PROJECT.md` and `ARCHITECTURE.md`.

---

## What Tithe Is

Tithe is a native iOS app that blocks distracting apps during focus sessions. If you break focus early, your attention's value is redirected: savings transfer, charity donation, or physical activity. The consequence mechanism is what makes Tithe different from every other focus timer. The app frames attention as inherently valuable, wrapped in a heritage luxury aesthetic that feels like a private members' club, not a productivity tool.

---

## The Margot Archetype

Margot is the design north star. She is 31, a director of brand strategy at a fashion house, earns $240K. She is taste-driven, not wellness-driven. She does not need productivity advice. She needs tools that meet her standard.

Margot acquires Tithe through taste diffusion: she sees it on a friend's phone, recognizes it immediately as something designed for people like her, and downloads it without reading a feature list. The app's aesthetic is the acquisition channel.

Every screen, string, animation, and interaction is evaluated by asking: would Margot find this patronizing, generic, or beneath her? If yes, it does not ship.

---

## Brand Voice

Observational, factual, quietly authoritative. The app notices. It does not coach. It does not celebrate. It does not motivate. It states what happened and moves on.

### Hard Rules

- No em dashes
- No exclamation points
- No emoji
- No bold text for emphasis
- Italic is the only emphasis style
- No motivational cliches ("Let's go," "Start your journey," "You've got this")
- No feature lists on any surface
- No urgency language (countdown timers, data deletion warnings)
- No copy explaining what the user can already see
- Ownership language over product language ("Set your rate" not "Choose an amount")
- Declaration language over instruction language
- Headers are quiet convictions, not headlines

### Voice Test

Every string should pass: "Would a considered person find this patronizing?"

### Copy Examples

Good: "Your attention is the most valuable thing you own."
Good: "Noted."
Good: "This hour is accounted for."
Good: "Your tithe was chosen before this moment."

Wrong: "Great job staying focused!"
Wrong: "You're doing amazing -- keep going!"
Wrong: "Ready to crush your goals?"

### System Language

"Redirect" in system language. "Tithe" in brand copy. "Bail-out" never used.

---

## NVA Brand Palette

Four-color system delivered by Non-Verbal Agency, May 2026. All colors live in `TitheDesignSystem.swift` as `TitheColors` tokens.

### Skye -- calm, confident blue. Primary brand color.

| Token | Hex | Usage |
|-------|-----|-------|
| skye | #C8D4E5 | Accent on dark, highlights, dark-mode interactive |
| skyeMid | #6F94B4 | Tints, decorative, onboarding backgrounds |
| skyeDeep | #3D5A73 | Accent in light mode |

References: dusty heritage blue. Vintage Cadillac interiors. Cashmere felt. Rotary phones. Merit packaging. Not electric, not baby blue.

### Rouge -- consequence, weight, action.

| Token | Hex | Usage |
|-------|-----|-------|
| rouge | #9B332A | Primary red, light-mode interactive |
| rougeDark | #69161D | Deep red for dark contexts, destructive actions |

Rouge is punctuation, not decoration. Red heels on blue carpet. Red piping on blue pajamas. Sparse, deliberate.

### Cream -- warmth, light backgrounds, body.

| Token | Hex | Usage |
|-------|-----|-------|
| cream | #FAF6EE | Light-mode background |
| warmWhite | #FFFAF5 | Dark-mode text |
| creamDark | #F0EDE7 | Light-mode surface |

Breathing room. Linen, bedding. Not sterile white.

### Espresso -- dark backgrounds, light-mode text.

| Token | Hex | Usage |
|-------|-----|-------|
| espresso | #2A2025 | Light-mode text, dark-mode accent |
| espressoDeep | #1E1A17 | Dark-mode background |
| espressoMid | #2D2824 | Dark-mode surface |
| espressoDeepest | #151210 | Immersive session background |

Organic and warm. Burl wood, not tech-flat.

### Neutrals

| Token | Hex | Usage |
|-------|-----|-------|
| stone | #8E8B87 | Secondary text (dark mode) |
| stone adjusted | #6B6864 | Secondary text (light mode, WCAG AA 5.1:1 on cream) |
| parchment | #D8D0C4 | Light borders |

### Adaptive Semantic Tokens

| Token | Light Mode | Dark Mode |
|-------|-----------|-----------|
| background | cream (#FAF6EE) | espressoDeep (#1E1A17) |
| surface | creamDark (#F0EDE7) | espressoMid (#2D2824) |
| primaryText | espresso (#2A2025) | warmWhite (#FFFAF5) |
| secondaryText | #6B6864 | stone (#8E8B87) |
| accent | espresso (#2A2025) | skye (#C8D4E5) |
| interactive | rouge (#9B332A) | skye (#C8D4E5) |
| destructive | rougeDark (#69161D) | rouge (#9B332A) |

### Mood Board Direction

Chateau Marmont. The Peninsula. Olivia von Halle. Proenza Schouler. Private club luxury that whispers. Thread of irreverence: zebra print accents, "You're Not Real" post-it. Not stuffy. Gold and brass hardware accents (warm metallic, not silver).

---

## Typography

All tokens live in `TitheDesignSystem.swift` as `TitheTypography`. Every custom font uses `relativeTo:` for Dynamic Type scaling.

### Romelu Vomelu (Display Serif)

All display, headlines, titles, subtitles, CTA text, brand voice moments.
- Regular: headlines, display numbers, CTA buttons
- Italic: subtitles, descriptive emphasis, secondary labels

Files: `RomeluVomelu-Regular.otf`, `RomeluVomelu-Italic.otf`

### Royale Couture Sans (Body)

Functional layer: body copy, labels, captions, supporting text.

File: `RoyaleCouture-Sans.otf`

### Royale Couture Serif (Accent)

Available for special labels. Used sparingly.

File: `RoyaleCouture-Serif.otf`

### Luxurious Script (Script)

Quotes, session completion messages. Used sparingly.

File: `LuxuriousScript-Regular.ttf`

### Emphasis Rule (Locked)

Italic is the only emphasis style. No bold. No underline. Hierarchy comes from size, spacing, and opacity. Never weight.

---

## Design Principles

### Three Tests for Every Decision

1. Does this feel like a room in a private members' club, or a screen in an app?
2. Is this element earning its place, or present by convention?
3. Does this interaction feel weighted and physical, or digital and frictionless?

### What We Do

- Restraint over celebration. Quiet acknowledgment, not confetti.
- Intentional friction. Slide-to-confirm, not tap-to-dismiss.
- Display typography as the primary visual element, not icons or illustrations.
- Dissolve transitions only. Never slide, push, or swipe between screens.
- Generous tap targets without button-like appearance.
- Ruthless option reduction. Three redirect methods, not five.
- Cream on espresso for figure-ground depth.
- Haptics that match the moment: light impact for acknowledgment, medium for confirmation.

### What We Never Do

- Filled pill or card buttons (CTAs are text links or slide gestures)
- Icon sets or illustrated UI states
- Feature benefit bullets on any surface
- Bold text for emphasis
- Countdown timers or urgency indicators
- Loading spinners (transitions absorb wait states)
- Error states with red warning iconography or alarm language
- Onboarding tooltips or coach marks
- Confetti, celebration animations, or gamification
- Navigation chrome visible during onboarding
- Badges, streaks with resets, or leaderboards
- Default template aesthetics (uniform card grids, stock hero sections, generic gradients)

---

## Animation and Interaction

### Transitions

- Screen-to-screen: dissolve only, approximately 400ms ease-in-out, fading through black
- Exception: modal sheets (Plaid, HealthKit) use standard iOS bottom-sheet presentation
- Content reveal: opacity fade only. No movement, no scale.

### Haptics

| Moment | Feedback |
|--------|----------|
| Dial increment | Light impact |
| Slide-to-confirm | Medium impact |
| Session complete | Light impact |
| Selection states | No haptic. Visual change only. |

### Motion Tokens (TitheAnimation)

| Token | Duration | Curve | Use |
|-------|----------|-------|-----|
| quick | 150ms | easeInOut | Button press, toggle |
| standard | 250ms | easeInOut | Default transitions |
| slow | 400ms | easeOut | Content reveal, card expansion |
| entrance | 600ms | easeOut | Screen entrance, first appearance |
| spring | response 0.4, damping 0.75 | spring | Interactive drag, pull |
| gentleSpring | response 0.5, damping 0.85 | spring | Subtle shifts |

---

## Locked Copy

| Surface | Copy |
|---------|------|
| Welcome screen | For those who know what their attention is worth. |
| App-wide tagline | Your attention should always go somewhere worthy. |
| Logo subheading | The world profits from your attention. It's time you did too. |
| Brand pillar | All are invited. Not all will stay. |
| Supporting line | We don't decide who belongs. Your habits do. |
| Shield quote | The world profits from your attention every day. This is the hour it profits you. |
| Paywall headline | Not everyone stays. You should. |
| Paywall CTA | Accept my invitation. |

---

## CopyBank

All user-facing strings live in `Tithe/Utilities/CopyBank.swift`. No hardcoded strings in views.

The CopyBank is organized by surface: block screen greetings, redirect confirmation, redirect prompts, session complete, dashboard greetings, community tab, subscription notifications.

When adding new copy, match the existing register. Read the file before writing new strings.

---

## Messaging Pillars (from NVA Brand Identity Deck)

1. **Attention is Capital.** Your attention has monetary value. Every hour you spend has a return, or it doesn't.
2. **Every Exit Has Value.** Breaking focus is not failure. It is redirection. The consequence mechanism turns every outcome into a worthy one.
3. **Speaks to Those Who Already Understand.** The app does not explain why focus matters. It assumes you already know.
4. **You Decide What Your Time Is For.** No prescriptions. No recommendations. The user sets the terms.

---

## Buyer Personas (from NVA)

| Persona | Age | Core Trait |
|---------|-----|-----------|
| The Anchor | 25-50 | Taste and standards. Acquires through aesthetic recognition. |
| The Optimizer | 27-40 | Performance-driven. Acquires through measurable outcomes. |
| The Selective | 18-29 | Wants their life back. Acquires through peer influence. |
| The Feed Native | 26-39 | Platform-dependent professional. Acquires through self-awareness trigger. |

Margot is an Anchor. Design for her first.

---

*Last updated: 2026-05-28*
