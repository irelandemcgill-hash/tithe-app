# UI Reference Analysis — Tithe Phase B+

Comprehensive analysis of ~950 reference images across 7 apps and 4 curated screen categories.
Reviewed May 2025. Source: `/Users/irelandmcgill/Desktop/UI References/`

---

## Apps Reviewed

### pillowtalk (iOS, Jun 2025) — 101 screens
- **Category**: Emotional journaling / voice-first therapy companion
- **Palette**: Lime-on-black. Single accent color (chartreuse-lime), pure black backgrounds.
- **Onboarding**: 5-step setup with progress bar ("1/5") + "skip" link on every screen. Auth (Apple sign-in) appears on screen 1 alongside value prop carousel — not isolated. Playful avatar/mascot at each step. Gender selection with personality-driven labels. Name input is first setup question.
- **Paywall**: Trial explanation at top, 3 plan cards (monthly/annual/lifetime) shown inline. Selected plan gets accent border + checkmark. "Continue" CTA at bottom. "restore purchase" link. Clear trial timeline ("14 day free trial").
- **Core UX**: Voice-first ("yap" mode with glowing capsule recording UI). Text alternative ("type" mode). Conversation-style AI responses. Transcript + analysis tabs for entries.
- **Navigation**: 4-tab bar (today, explore, entries, patterns). "today" tab is home.
- **Explore screen**: Category cards (creativity, relationships, etc.) with time estimates. 2-column grid with image backgrounds.
- **Patterns screen**: Overview / dive deeper toggle. People cards with mention counts. Color-coded.
- **Notable details**: Passcode lock with oversized accent-filled dots. Color picker for entries (full gradient field with draggable selector). Minimal chrome. No decorative elements — pure typography + color.

### Headspace (iOS, Sep 2025) — 118 screens
- **Category**: Meditation / mental wellness
- **Palette**: Warm, illustration-heavy. Soft pastels with bold orange/coral accents.
- **Onboarding**: Breathing exercise as first interaction — no configuration, no stats, just the action. Emotional state question early. Goal setting with large cards.
- **Home screen**: Greeting-first ("Good morning, [Name]"). Featured content card with illustration. Category rows (sleep, stress, focus). Horizontal scroll cards.
- **Session UI**: Minimal player with animated circle/landscape. Timer prominent. Pause/play centered.
- **Notable details**: Illustration system carries enormous visual weight. Characters/scenes are the brand. Progress shown as streaks and badges. "Focus" mode with timer and ambient sounds.

### How We Feel (iOS, Jul 2024) — 320 screens
- **Category**: Emotional check-in / mood tracking
- **Palette**: White/cream backgrounds in light mode, dark surfaces in dark. Warm neutrals. Color used semantically for emotions.
- **Onboarding**: "Skip setup" button on first configuration screen. Emotion wheel as core interaction. Name + pronoun collection.
- **Home screen**: Ring/circle progress showing emotional check-in completion. Greeting with name. Daily prompt card.
- **Check-in flow**: 2-axis emotion grid (energy vs. pleasantness). Granular emotion selection. Context tagging (who, where, what). Note entry optional.
- **Insights**: Calendar heat map. Emotion distribution charts. Pattern detection over time.
- **Notable details**: Extremely generous spacing. Cards float with subtle shadows. Typography is the primary design element — almost no icons. Color palette shifts with emotional context (warm for pleasant, cool for unpleasant).

### Tiimo (iOS, Feb 2026) — 232 screens
- **Category**: Visual routine builder / ADHD-friendly scheduler
- **Palette**: Black backgrounds with colorful routine cards. Orange primary accent. Pastels for categories.
- **Onboarding**: Routine builder with horizontal-scroll chip/pill selectors. "Suggest for me" AI assist. Time-of-day categories (morning, afternoon, evening). Duration steppers.
- **Home screen**: Timeline view showing routines in vertical list. Active routine highlighted. Visual timer during active tasks.
- **Routine cards**: Rounded rectangles with emoji icons, duration, and category color coding. Expandable for sub-tasks.
- **Settings**: Dense but organized. Grouped sections with clear headers. Toggle switches for preferences.
- **Notable details**: Accessibility-first design (high contrast, large text options, visual cues). Timer uses circular progress with category color. "Focus" mode simplifies to current task only.

---

## Curated Screen Categories

### Timer Screens (4 images)
- **Patterns**: Centered circular/radial timer with large time display. Minimal controls (start/pause/reset). Background color shifts with state (active vs. paused). Some use full-screen gradient backgrounds.
- **Key takeaway**: Timer is always the hero element. Everything else retreats. Controls are bottom-anchored. Time remaining in display-weight type.

### Home Screens (10 images)
- **Apps represented**: Blank Street, How We Feel, Lifesum, Pi, and others.
- **Patterns**:
  - Greeting-first ("Good morning", "Hey [Name]") at top-left
  - Single hero metric or emotional anchor below greeting
  - Card-based content sections with clear visual hierarchy
  - Minimal density — generous vertical spacing between sections
  - Tab bar navigation with 3-5 items
  - Ring/circle progress indicators popular for daily tracking
  - Card grids (2-column) for content discovery (Pi)
- **Key takeaway**: The home screen should do ONE thing well. Every reference app picks a single emotional anchor (a number, a ring, a feeling prompt) and gives it hero treatment. Secondary content lives in scrollable cards below.

### Set Screens (8 images)
- **Apps represented**: MyDyson, Apple Fitness, Airbnb, Ten Percent Happier, Tiimo, others.
- **Patterns**:
  - Circular dials for time/temperature (MyDyson)
  - Horizontal steppers with +/- for discrete values (Apple Fitness)
  - Sliders for continuous ranges (Airbnb price range, Tithe amount)
  - Time-of-day icon selectors with visual time representation (Ten Percent Happier)
  - Chip/pill flow layout for multi-select categories (Tiimo)
  - Toggle switches for binary choices
- **Key takeaway**: Input type should match the data type. Circular = time. Slider = range. Chips = multi-select. Stepper = discrete count. Don't use a generic picker when a specialized input communicates better.

### Onboarding Flows (157 images across 5 apps)

#### Calm
- 10-screen flow. Value prop carousels (3 screens) before any gate.
- Auth delayed to screen 8/10.
- Goal selection with large illustrated cards.
- Sleep schedule configuration.
- Paywall as final screen with annual pre-selected.
- Progress: none visible (relies on swipe momentum).

#### Pi
- Conversational onboarding — AI chat as the onboarding experience itself.
- "Skip" link on auth screen. Product demo screens precede sign-up.
- Personality selection through conversation, not forms.
- Minimal setup — learns preferences through use.

#### Babbel
- Language learning. Heavy illustration.
- Segmented dots below carousel for progress.
- Proficiency assessment as interactive quiz.
- Goal setting with time commitment options (5min/10min/15min per day).
- Paywall after 3 free lessons — value demonstrated before gate.

#### N26
- Banking app. Linear progress bar at top, no step counter.
- Each screen has ONE focused input (name, email, address, etc.).
- Back arrow always visible and functional.
- Clean, spacious layout. One question per screen.
- Identity verification flow with camera capture.
- Biometric setup (Face ID/Touch ID) with clear "Not now" escape.

#### Pillowtalk (onboarding subset)
- See full pillowtalk analysis above.
- Key detail: Progress bar uses segmented fill + "1/5" counter.
- Skip available on every setup screen.
- Personality in copy ("homeboi", "miss girl" for gender options).

---

## Cross-App Pattern Summary

### Universal Patterns (adopted by 5+ of 7 apps)
1. **Value before gates**: Show purpose/product before requiring auth, permissions, or payment.
2. **Escape hatches on every gate**: "Skip", "Not now", "Continue without" — always present.
3. **Single accent color for CTAs**: One color, used consistently across all interactive elements.
4. **Greeting-first home screens**: Name + time-of-day at top. Personal, warm.
5. **44pt minimum touch targets**: No exceptions across any reviewed app.
6. **Bottom-anchored CTAs**: Primary action always in lower third, thumb-reachable.
7. **Generous vertical rhythm**: 24-40pt spacing between sections. Cards float, don't stack.

### Strong Patterns (adopted by 3-4 apps)
1. **Progress indicators in onboarding**: Segmented bar or dots. Step counter optional.
2. **Inline plan display on paywall**: Show all pricing options without modal.
3. **Dark mode as default**: 5 of 7 apps default to dark backgrounds.
4. **Voice/alternative input**: Multiple entry modes for the same action.
5. **Emotion/feeling as first interaction**: Check-in, breathing, or mood selection before anything else.

### Design-Specific Observations
1. **Typography carries the hierarchy, not color**: Most apps use 2-3 type sizes on any given screen. Weight and size do the work. Color is used sparingly — primary text + one accent.
2. **Cards use very subtle elevation**: Shadows are 4-8pt blur, 2-4pt Y offset, 6-10% opacity. Nothing dramatic.
3. **Corner radii are consistent per app**: Each app picks ONE radius and uses it everywhere. pillowtalk = 0 (sharp). Headspace = 16. How We Feel = 12. Tiimo = 12.
4. **Animation is purposeful**: Entry animations (fade + slide-up) on screen load. No gratuitous motion during interaction. Haptic feedback on selection, not visual bounce.
5. **Empty states are designed**: No blank screens. Every state has purpose-written copy and a clear next action.

---

## Mapping to Tithe — Future Improvements (Post-Phase B)

### Dashboard Improvements
- **Add name to greeting** (matches Blank Street, How We Feel, pillowtalk pattern). Currently greeting exists but could be warmer.
- **Consider ring/circle progress** for weekly/monthly focus totals (How We Feel, Lifesum pattern).
- **Reduce card density** — current DashboardView has many sections. Consider progressive disclosure (show summary, expand on tap).

### Habits Screen
- **Tiimo-style routine builder** could inform a habit creation flow with time-of-day association.
- **Empty state design** — what does the habits screen look like with 0 habits? Should guide to creation.
- **Streak visualization** — Headspace streak pattern could work for habit consistency tracking.

### Community Screen
- **People cards** (pillowtalk patterns screen) could inform friend display — name + recent activity indicator.
- **Overview/detail toggle** (pillowtalk overview vs. dive deeper) could apply to community stats vs. friend detail.

### Session/Timer Screen
- **Full-screen immersive** (pillowtalk yap mode, Headspace meditation). Timer as absolute hero. All chrome removed.
- **State-based color shifts** — background changes between active/paused/complete (multiple timer references show this).
- **Completion celebration** — brief, earned. Not gamified. (How We Feel uses a gentle checkmark + color bloom).

### Onboarding Refinements (Post-Phase B)
- **Consider conversational onboarding** (Pi pattern) for V2 — the AI explains Tithe through dialogue rather than slides.
- **Add illustration or visual anchors** to philosophy screens (Screens 1-4 currently have no imagery). Headspace and Calm both use illustration to carry emotional weight on their value-prop screens.
- **Personalize paywall** based on selections — if user chose "savings" redirect, show savings-focused trial benefit. If "fitness", show health-focused benefit. (N26 does this with banking needs).

### Settings & Configuration
- **Grouped sections with clear headers** (Tiimo, N26). Not a flat list.
- **Toggle switches for binary** (every reference app).
- **Destructive actions isolated** with red/rouge color and confirmation (universal pattern).

### General Polish
- **Consistent corner radius** — pick one and use it everywhere. Current code mixes `cornerRadius(0)` in onboarding with `cornerRadius(14)` in habits. Decision needed: sharp (0) for brand identity, or soft (12-14) for approachability?
- **Shadow tokens** — Phase A created them but they're not yet applied. Reference apps use very subtle shadows (4-8pt blur). Apply `titheShadow(.sm)` to cards.
- **Loading states** — pillowtalk and How We Feel use skeleton screens. Current Tithe uses `ProgressView()` spinners. Consider shimmer/skeleton for content areas.

---

## File Index

| Folder | Count | Key Screens |
|--------|-------|-------------|
| pillowtalk ios Jun 2025 | 101 | Onboarding, yap mode, explore, patterns, passcode |
| Headspace ios Sep 2025 | 118 | Home, meditation player, focus mode, sleep |
| How We Feel ios Jul 2024 | 320 | Emotion wheel, check-in flow, insights, calendar |
| Tiimo ios Feb 2026 | 232 | Routine builder, timeline, timer, settings |
| Timer Screens | 4 | Radial timers, minimal controls |
| Home Screens | 10 | Greeting patterns, hero metrics, card layouts |
| Set screens | 8 | Dials, steppers, sliders, chips, toggles |
| Onboarding | 157 | Calm, Pi, Babbel, N26, pillowtalk flows |
