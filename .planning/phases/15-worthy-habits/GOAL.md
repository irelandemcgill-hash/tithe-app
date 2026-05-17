# Phase 15: Worthy Habits

## Goal

Users complete a personalized values quiz that identifies what matters to them, then receive a curated set of daily "worthy habits" — small, values-aligned actions tied to their life priorities. Habits integrate into the Dashboard and active session flow, giving users a constructive alternative when they break focus early. The feature closes Tithe's core loop: consequences redirect value; habits redirect attention. Your attention should always go somewhere worthy.

**Revised from Discovery (2026-05-14).** Changes informed by Tithe Market Research Reference, NVA Brand Identity Deck '26, and Brand World. See `DISCOVERY.md` for full rationale.

## Depends On

Phase 12 (SwiftData SchemaV2 established)

## Requirements

- HABIT-01: Personalized values quiz (what matters to you, where stress comes from, your pace) that generates a tailored habit set. The quiz is a values exercise — introspective in tone, not feature configuration. Copy follows brand voice: "We do not convince... we let people decide." Per Messaging Pillar No. 3: "Tithe speaks to those who already understand."
- HABIT-02: SwiftData SchemaV3 with WorthyHabit model, HabitCategory enum, quiz response persistence, and optional persona-signal fields derived from quiz answers
- HABIT-03: Dashboard habit card showing today's progress (X of Y complete) — quiet acknowledgment, not gamified celebration
- HABIT-04: Full Habits View with category card grid (2-column layout), expandable category detail, habit completion tracking
- HABIT-05: Active session "Do something worthy" integration — suggest habits during/after focus breaks. This is the most novel interaction: no competitor redirects attention to a worthy alternative in the post-exit moment.
- HABIT-06: Progress tracking per habit — show "days active" and total completions. No streak counters, no streak resets, no penalty framing for missed days. Brand identity is explicit: "no gamification, no streaks, no pressure" (The Anchor), "absence of pressure" (The Selective activation trigger), "no pressure and pushing" (tone of voice).
- HABIT-07: Add/remove habits from the curated library or create custom habits
- HABIT-08 *(stretch)*: Curated app suggestions via URL scheme launching. Deprioritized from core — The Feed Native's tension ("I opened this for work... why am I scrolling?") means sending users to other apps risks recreating the drift problem. Build without this first; add if validated post-launch.

## Success Criteria

1. User completes the 4-screen values quiz during onboarding or from Settings, reflecting on what matters to them, where stress comes from, and their preferred pace — the app generates a personalized set of 4-6 habits *(reduced from 6-10; "keep it simple" brand principle — users can add more from library)*
2. Dashboard shows a "Worthy Habits" card with today's progress (e.g., "3 of 5 complete") that navigates to the full Habits View on tap
3. Habits View displays categories in a 2-column card grid with colored category icons and progress indicators; tapping a category card expands to show its habits with completion toggles
4. Completing a habit increments a quiet "days active" counter. Missed days are neutral — no reset, no penalty, no shame. Return copy: "Pick up where you left off." Show "days active" and "total completions" — never "current streak" or "streak broken"
5. During an active session exit, the user sees a "Do something worthy" prompt that suggests 2-3 habits relevant to the current moment — surfaced after the consequence screen, before the user is released back to their phone
6. Users can add habits from a curated library or create custom habits, and can remove any habit from their active set
7. All habit data persists in SwiftData (SchemaV3) and survives app restarts
8. *(Target)* Post-exit habit engagement: >30% of early exits lead to a habit completion within 10 minutes — outperforming the 52% effectiveness rate of existing screen time tools
9. *(Target)* 7-day habit retention: >50% of habit users still completing habits after 7 days
10. *(Target)* Quiz completion rate: >70% of users who start the quiz finish it
11. *(Target)* Subscription conversion lift: habit users convert from trial to paid at a higher rate than non-habit users

## Design Principles (from Discovery)

These are guardrails for every screen, component, and string in this phase:

1. **"Worthy" not "productive."** Habits are values alignment, not optimization. "Things that matter to you" — never "things that make you more efficient." The Anchor is drawn to intention and curation; the Optimizer will adopt for performance; the Selective wants to feel like they're choosing, not being managed.

2. **Quiet progress, not gamified celebration.** No streak badges, no flame icons, no points, no levels. Progress is a calm tally — present but not pushy. Per brand: "Absence of pressure — nothing is pushing them to act, which is exactly why they trust it."

3. **The quiz puts structure around something the user already knows.** Don't explain why attention matters. Don't educate. The user already feels that something about their phone use is off. The quiz gives language and form to that awareness.

4. **Every exit leads somewhere.** The post-exit habit prompt is the feature's center of gravity. Consequences redirect value; habits redirect attention. Both must fire for the loop to close.

5. **Write like a person, not a brand.** Per NVA tone of voice. No motivational language, no convincing, no pressure. Direct, clear, slightly understated. "You have 20 minutes. Here's something worthy." — never "Great job! Keep your streak alive!"

## Plans

- [ ] 15-01-PLAN.md — SwiftData SchemaV3: WorthyHabit model, HabitCategory enum, HabitQuizResponse model, persona-signal fields, curated habit library, V2-to-V3 migration
- [ ] 15-02-PLAN.md — Values Quiz: 4-screen quiz flow (what matters, stress sources, pace/capacity, personalized results), HabitRecommendationEngine, Settings entry point for retaking quiz. Tone: introspective, not configurational.
- [ ] 15-03-PLAN.md — Habits Tracker Views: Dashboard habit card, HabitsView with 2-column category grid, category detail expansion, habit completion UI with "days active" progress (no streaks), Add Habit sheet
- [ ] 15-04-PLAN.md — Session Integration: Post-exit "Do something worthy" prompt (after consequence, before release), 2-3 contextual habit suggestions, in-app completion flow
- [ ] 15-05-PLAN.md — Visual QA + Brand Audit: On-device verification of all habit screens, typography/color/spacing audit against brand system, copy review against NVA tone of voice principles, persona-alignment spot check
