# Tithe UI Audit Checklist

Screen-level quality gate. Run through this before merging any new screen or major UI change.

---

## 1. Color Tokens

- [ ] **No raw hex values.** Every color reference uses `TitheColors.*` tokens.
- [ ] **No legacy aliases.** None of: `chartreuse`, `courtGreen`, `forest`, `cognac`, `ink`, `sage`, `onboardingDark`, `deepOlive`, `charcoal`, `parchmentBorder`.
- [ ] **Semantic mapping is correct:**
  - Status indicators (success/completion) use `.success`
  - Error states and destructive actions use `.destructive`
  - Interactive accents (buttons, selections, links) use `.interactive`
  - Surfaces and card backgrounds use `.surface`
  - Always-dark backgrounds use `.espressoDeep`
  - Primary text uses `.primaryText`, secondary uses `.secondaryText`
- [ ] **Immersive screens** (full-screen dark overlays like exit decisions) use `immersive*` tokens, not standard semantic tokens.
- [ ] **Opacity values are intentional.** Cream text opacity follows the scale: 1.0 (primary), 0.7 (body), 0.6 (secondary), 0.5 (hint), 0.4 (disabled), 0.25 (border), 0.15 (subtle border), 0.1 (track).

---

## 2. Typography

- [ ] **Every text element uses `TitheTypography.*`** — no inline `.font(.system(...))` for user-facing text.
- [ ] **Hierarchy is correct:** One headline per screen, body text for descriptions, labels for UI controls, captions for metadata.
- [ ] **Cormorant Garamond is placeholder only.** Do not add new Cormorant references or tokenize further until final serif is chosen.
- [ ] **Line spacing is set** on multi-line body text (typically `.lineSpacing(4)` to `.lineSpacing(6)`).
- [ ] **No truncation without reason.** Prefer wrapping. If truncating, provide `.lineLimit` with a clear rationale.

---

## 3. Spacing

- [ ] **Uses `TitheSpacing.*` tokens** for radius, padding constants.
- [ ] **Vertical rhythm uses `Spacer().frame(height:)`** with values from the 4pt/8pt grid: 4, 8, 12, 16, 20, 24, 28, 32, 40, 48, 60, 80, 100, 120, 140.
- [ ] **Horizontal padding is consistent:** 24pt for main content areas, 32pt for onboarding/modal content, 40pt for narrower body text blocks.
- [ ] **Bottom padding on CTAs:** 60pt for onboarding, 40pt for sheets/modals.

---

## 4. Shared Components

Use these instead of reimplementing:

| Pattern | Component | When to use |
|---------|-----------|-------------|
| Multi-select pills | `TitheSelectionPill` | Any list of tappable options that fill on select |
| Single-select cards | `TitheSelectionCard` | Card-style selection with indicator dot |
| Info modals | `TitheInfoSheet` | "What Tithe does/reads/sends" disclosure sheets |
| Onboarding wrapper | `TitheOnboardingScreen` | Any always-dark screen with espressoDeep bg + fade-in |
| Fade-in modifier | `.titheFadeIn()` | Fade-in animation for content that isn't wrapped by `TitheOnboardingScreen` |
| Primary button | `TitheContinueButton` | Primary CTA at bottom of screens |
| Primary button style | `TithePrimaryButtonStyle` | Styling for standalone buttons matching the primary CTA look |

- [ ] **No inline pill/card implementations.** If you're writing a `Button` with `strokeBorder` + haptic + accessibility traits, use `TitheSelectionPill` or `TitheSelectionCard`.
- [ ] **No inline info modals.** If you're building a sheet with bullet list + close button, use `TitheInfoSheet`.
- [ ] **No inline onboarding wrappers.** If you're writing `ZStack { TitheColors.espressoDeep.ignoresSafeArea() ... }` with a fade-in, use `TitheOnboardingScreen`.

---

## 5. Accessibility

- [ ] **Every selection element** has `.accessibilityAddTraits(isSelected ? .isSelected : [])`.
- [ ] **Every interactive element** has `.accessibilityHint(...)` describing the action.
- [ ] **Decorative elements** (chevrons, dividers, ornamental icons) have `.accessibilityHidden(true)`.
- [ ] **Custom controls** (sliders, toggles, drag-to-confirm) have VoiceOver fallbacks via `.accessibilityAction` or proper labels.
- [ ] **Toggle labels are descriptive** — never pass `""` as a Toggle label.
- [ ] **Touch targets are at least 44x44pt.** If the visual element is smaller, extend the hit area with `.frame(width: 44, height: 44).contentShape(Circle())`.
- [ ] **Disabled states** communicate reason: accessibility hint says "Maximum selections reached" or equivalent, not just "Double tap to select".

---

## 6. Animation

- [ ] **Onboarding screens** use `TitheOnboardingScreen` (built-in fade-in) or `.titheFadeIn()`.
- [ ] **Selection state changes** animate with `.animation(.easeInOut(duration: 0.15), value: isSelected)`.
- [ ] **CTA enable/disable** transitions animate with `.animation(.easeInOut(duration: 0.2), value: ...)`.
- [ ] **No animation on app-content screens** (Dashboard, Habits, Settings) without specific purpose — keep light-mode screens calm.
- [ ] **Haptic feedback** uses `.light` for selections, `.medium` for confirmations/CTAs.

---

## 7. Brand Voice

- [ ] **No em dashes.** Use periods or rewrite.
- [ ] **No exclamation points.** The voice is calm and certain.
- [ ] **No emoji** in UI copy.
- [ ] **Ownership language.** "Your habits." not "Great job on your habits."
- [ ] **Register: calm, certain, slightly distant.** Screens should feel like a quiet room, not a coach.

---

## 8. Screen Structure Patterns

### Onboarding screens (always-dark)
```
TitheOnboardingScreen {
    Spacer().frame(height: 100-140)
    Headline (headlineMedium or titleLarge)
    Spacer().frame(height: 8-24)
    Body text (bodySmall, cream 0.5-0.7)
    Spacer().frame(height: 32-48)
    Content (pills, cards, scroll)
    Spacer()
    CTA (TitheContinueButton, padded .horizontal 32, .bottom 60)
}
```

### App screens (adaptive)
```
ScrollView {
    VStack(spacing: 0) {
        Content sections with Spacer() separators
    }
    .padding(.horizontal, 24)
}
.background(TitheColors.background.ignoresSafeArea())
.navigationTitle("...")
.navigationBarTitleDisplayMode(.inline)
```

---

## Quick Grep Checks

Run these to catch regressions:

```bash
# Legacy aliases (should return 0 results outside TitheDesignSystem.swift)
grep -rn "\.chartreuse\|\.courtGreen\|\.forest\|\.cognac\|\.ink\b\|\.sage\b\|\.onboardingDark\|\.deepOlive\|\.charcoal\b\|\.parchmentBorder" --include="*.swift" Tithe/ | grep -v TitheDesignSystem

# Raw hex colors (should only appear in TitheDesignSystem.swift and Theme.swift)
grep -rn 'Color(hex:' --include="*.swift" Tithe/ | grep -v TitheDesignSystem | grep -v Theme.swift

# Missing accessibility on buttons with selection state
grep -rn "isSelected.*Button" --include="*.swift" Tithe/ | grep -v accessibilityAddTraits

# Inline onboarding wrappers that should use TitheOnboardingScreen
grep -rn "espressoDeep.ignoresSafeArea" --include="*.swift" Tithe/ | grep -v TitheDesignSystem | grep -v TitheScreenWrapper | grep -v TitheInfoSheet | grep -v Components
```
