# Per-Screen Audit Spec — TEMPLATE

Copy this block per screen. Format is flexible (written / screenshot callouts / Figma export) —
this is just the shape I normalize everything into before building. Fill what you can; I'll
flag gaps and conflicts back to you rather than guessing.

Reference `DESIGN-TOKENS-CHEATSHEET.md` for token names and `SCREEN-INVENTORY.md` for screen IDs.

---

## Screen: `<name>`

- **Inventory ref / file(s):** `<e.g. Screens/DashboardView.swift, or "NEW">`
- **Flow position:** `<onboarding step / tab / sheet / nav push — where it lives>`
- **Change type:** ☐ edit existing  ☐ full redesign  ☐ new element/component  ☐ new screen  ☐ leave as-is
- **Goal / why:** `<what this change accomplishes for the user>`

### Layout
`<structure, hierarchy, order. Reference tokens: title = displayLarge, section gap = TitheSpacing.lg,`
`card radius = TitheRadius.card, surface = TitheColors.surface. Note any NEW value as "new token needed".>`

### Components
- **Reuse:** `<TitheContinueButton, TitheSelectionPill, DashboardHabitCard, …>`
- **New / variant:** `<describe; flag if an existing component needs a new prop/variant>`

### States  (the part audits usually miss — please be explicit)
- Default: `<…>`
- Loading: `<skeleton / spinner / disabled?>`
- Empty: `<message + action>`
- Error: `<message placement + recovery path>`
- Disabled: `<when, and the hint that explains why>`
- Success / confirmation: `<…>`
- Interaction: `<press / focus / active / selected visuals>`

### Copy
- **Status:** ☐ final  ☐ draft (route to `tithe-cmo`/`tithe-copywriter`)
- **Register:** ☐ warm  ☐ clear (money/identity/error = clear)
- Strings: `<key: value, …  — these land in CopyBank>`

### Accessibility
- Tap targets ≥ 44pt: `<confirm any sub-44 controls>`
- VoiceOver: `<labels / hints / reading order / what to hide>`
- Contrast: `<intended pairing; flag anything not from a semantic token>`
- Dynamic Type: `<any text that must not truncate>`
- Reduced motion: `<which animations drop vs stay>`

### Motion
`<entrance, transitions, micro-interactions. Map to TitheAnimation named tokens. Mark decorative vs meaningful.>`

### New screen wiring (only if change type = new screen)
- **Entry point(s):** `<button/route/sheet that opens it>`
- **Exit / dismiss:** `<advance, dismiss, back behavior>`
- **Slots into:** `<onboarding enum position + routing rule / nav stack / TabView / fullScreenCover>`
- **New state/data:** `<@State, @Published on which object, persistence (App Group / Keychain / SwiftData)>`
- **pbxproj:** new file → I register it manually (no synchronized groups). Just a heads-up that it's handled.

### Conflicts to flag (I fill this during intake)
`<token gaps, brand-spec deltas, a11y risks, technical limits — surfaced for your call before I diverge>`

### Acceptance criteria
- `<observable checks: "Continue enabled only when X", "empty state shows Y", "VoiceOver reads Z">`
- Build green on `ui-ux-audit-polish`; both light/dark intentional (if supported); reduced-motion respected.
