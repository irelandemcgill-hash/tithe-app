# TITHE INTELLIGENCE BRIEF — DESIGNER EDITION
*June 23, 2026 | For: Incoming Freelance UX/UI Designer*

---

## Before You Read the Brief

This document has two jobs: orient you on Tithe as a product and a brand, then hand you the current cultural intelligence that should be informing your design decisions during this sprint. Read both sections before touching anything in the app.

---

## Part 1: Tithe — What It Is and What It Stands For

### The product in one sentence

Tithe is a consequence-based iOS focus app. When a user exits a focus session early, real money redirects to a destination they chose in advance: personal savings (via Plaid/Dwolla), charitable giving (via Every.org), or fitness (via HealthKit). The consequence is self-set. Tithe executes it.

### What it is not

Tithe is not a productivity app. It does not coach, congratulate, or report. It does not use streaks, badges, gamification, or motivational language. It does not shame. It gives the user's prior decision a cost, and it executes that cost quietly.

This distinction matters because most of your design instincts from other apps — progress celebrations, friendly error states, encouraging microcopy — are wrong here. The register is different.

### The user

Her name internally is "The Anchor." She is early 30s, likely working in a creative or brand-adjacent field, financially literate, and self-aware about her screen time. She has tried every soft intervention and is done with apps that report the problem. She wants a system that holds the line she drew. She does not want to be coached. She does not want to be congratulated. She discovers products through peer networks, not the App Store. She responds to restraint, specificity, and calm credibility.

Design for her, not for the average App Store user. These are different people.

### Launch context

The app is feature-complete and in pre-launch QA. Launch target is July 27, 2026. This sprint is not about adding features. It is about quality, precision, and ensuring every surface holds the brand standard at the level the audience expects.

---

## Part 2: Design System Rules — Non-Negotiable

These are hard constraints. They exist because the brand has a defined voice and the design system encodes it. Violating them — even with good UX intentions — breaks the product's cultural position.

**Color**
All colors use `TitheColors.*` tokens from `TitheDesignSystem.swift`. Never use `Color(hex:)` directly in Screens/, Views/, or Components/. Never use deprecated aliases: courtGreen, forest, deepOlive, chartreuse, ink, charcoal, sage, parchmentBorder, cognac. The canonical replacements are in TitheDesignSystem.swift — check there first.

**Typography**
All fonts use `TitheTypography.*` tokens. No `.custom("fontName"` calls directly in view files. `.system(size:)` is allowed only for SF Symbol sizing on `Image(systemName:)`.

**Hierarchy**
Hierarchy is expressed through size, spacing, and opacity — not weight. No bold or semibold. Italic is the only emphasis style. This is intentional and important: the product should feel like editorial print, not a dashboard.

**Animation**
Screen transitions: dissolve only. Never slide, push, or swipe. Approximately 400ms ease-in-out. Text fade-ins: opacity only, no movement, no scale. No loading spinners — transitions absorb wait states. No confetti, celebration animations, or gamification of any kind.

**Copy rules for any surface you write or edit**
No em dashes. No exclamation points. No emoji in user-facing text. No motivational clichés ("Let's go," "Start your journey," "You got this"). No urgency language ("hurry," "limited time," "don't miss"). Use ownership language — "Set your rate" not "Choose an amount." Headers are lowercase quiet convictions, not headlines. No feature-benefit bullets on any surface.

One specific term: when a user exits a focus session early, their attention "redirects." That is the system term. Never "bail-out," never "attention break," never "missed session."

---

## Part 3: Today's Intelligence Brief — Translated for Design

The brief below is your cultural context. Every signal connects to a design decision. Read it as a set of constraints and permissions, not just background.

---

### 1. Cultural Signals

- **46% of Americans self-identify as phone-addicted. Usage keeps rising anyway.** The gap between knowing and changing is the structural problem Tithe is built to solve. What this means for design: every surface should assume a user who is intelligent, self-aware, and has already failed at soft interventions. Do not design for someone who needs education. Design for someone who needs execution. The product should feel like a system, not a teacher.

- **Going offline is crossing into luxury territory.** Root-Nation and KeyMyHome published pieces this week framing digital absence as premium behavior — joining a TIME cover story from May. When absence becomes status, the tool that enables it carries the same register. This means Tithe's visual language should sit closer to a high-end physical object than a utility app. Think: a quality pen, a leather-bound notebook. Not a Silicon Valley productivity tool.

- **The anti-hustle backlash has been colonized by productivity vocabulary.** "Slow productivity." "Sustainable output." "Rest is the new hustle." The market is full of products that look like they reject hustle culture but still speak its language. Tithe does not. The design implication: any pattern that signals effort, optimization, or achievement — progress bars as accomplishment, completion animations, streak counters — undermines the position. Tithe does not reward you for using it. It holds a commitment you made.

- **The millennial midlife cohort is structurally drawn to ritual-based, waitlist-gated, scarcity-coded products.** Multiple trend reports this week identify this audience as moving toward products designed around ritual rather than impulse. Tithe's onboarding and setup flow should feel like entering something considered, not downloading something casual. The friction in setup is not a UX problem to be smoothed away. It is part of the experience.

- **"Quiet luxury" is now in Walmart marketing copy.** The aesthetic signal has fully diluted. This is important: do not chase the quiet luxury visual vocabulary (neutral tones, minimal branding, restrained typography) as a trend. Tithe's visual restraint should come from the brand's specific logic, not from trend alignment. The difference is felt in specificity. Generic restraint reads as Walmart quiet luxury. Specific restraint reads as cultural authority.

---

### 2. Brand + Creator Moves — What They Mean for Your Decisions

**The behavioral fintech vocabulary is now being taught to junior designers.** Consequence design, savings locks, and commitment devices have been named, categorized, and published as UX best practices in 2026. This means two things for Tithe. First, you may have instincts from other fintech projects that fit this pattern — trust them where they align with Tithe's rules, override them where they conflict (especially around gamification and celebration). Second, Tithe's advantage is no longer the concept. It is the execution quality and the brand register. Every interaction detail matters more now, not less.

**Cult brand theory is active on Substack — the dinner circuit is being named as a brand-building mechanism.** Multiple essays this week describe monthly dinners and community tables as the defining brand touchpoint for taste-driven brands in 2026. Tithe has a cultural dinner planned for September. If any materials, invitations, or event design fall within this sprint's scope, they should carry the same visual and tonal precision as the app itself. The dinner is not a marketing activation — it is the brand made physical.

**TIME ran a cover story on the screen danger in May.** The mainstream conversation about attention is now open. Tithe is launching into a primed market, not an educating one. The design implication: onboarding should not spend time explaining why attention matters. The user already knows. Move quickly to the commitment setup. Respect her time.

---

### 3. Aesthetic Direction — Where Tithe Sits

The dominant design direction in 2026 is calm interfaces with editorial warmth. The rejection is aimed at two things: maximalist DTC energy and cold fintech precision. What is ascending is closer to print editorial — spacious, typographically confident, emotionally textured without being decorative.

Tithe lives in this direction, but with specific coordinates: it is not warm in the cozy wellness sense. It is warm in the way that a well-made physical object is warm — material, considered, slightly serious. The emotional tone is not comfort. It is steadiness.

Practical implications for this sprint:

- White space is structural, not decorative. If it feels like too much, it is probably right.
- Typography carries the emotional weight. Size, tracking, leading — these are the design decisions that communicate brand, not color or illustration.
- The color palette (warm whites, cream, deep burgundy, hot red) should feel like it was chosen for meaning, not trend. Burgundy and red appear at moments of consequence — the money redirect. Cream and warm white are the resting state. This is not arbitrary.
- Motion should be almost imperceptible. The dissolve at 400ms should feel like the screen has changed, not like something happened. If you notice the transition, it is too much.
- Error states and empty states should be calm and specific. Not apologetic, not cute. "No sessions yet" is fine. "Looks like you haven't started your journey!" is not.

---

### 4. Language Patterns — What to Use and What to Retire

**Use:** consequence design, commitment device, redirects, your attention, your rate, set, holds, precision, earned, real.

**Do not use:** authentic (use real, human, or earned), intentional (diluted past usefulness), journey, unlock, celebrate, grind, hustle, sustainable (in the productivity sense), quiet luxury (diluted), digital detox (mass-market category now).

**Tone test:** Before finalizing any copy, read it aloud and ask: does this sound like someone giving a quiet instruction, or someone trying to inspire? Tithe gives quiet instructions. Inspiration is the user's job.

**The ownership rule:** Tithe's copy always positions the user as the one who made the decision. Tithe executes it. "You set this consequence" not "Tithe will hold you accountable." The app has no authority over the user. The user has authority over herself, and the app keeps her word.

---

### 5. Design Priorities for This Sprint

These are the implications of everything above, translated into direction for your 30 days.

- **Treat every micro-interaction as brand expression.** Tithe is entering a market where the concept of consequence design has been commoditized. What differentiates it is execution precision and brand register. A tap state, a transition timing, a one-line error message — each one either holds the standard or erodes it. There is no neutral ground at this stage.

- **Resist the instinct to smooth friction.** Standard UX optimization removes friction from flows. Tithe's setup flow should be thoughtful, not frictionless. The user should feel like she is configuring something that matters. If onboarding feels like signing up for a newsletter, the product has failed before she has opened it once.

- **The consequence moment is the most important screen in the app.** When a user exits early and money redirects, that screen is the core product promise made visible. It should not be alarming, celebratory, or apologetic. It should be calm, specific, and exact. "your attention redirected. $15 to savings." Lowercase. No punctuation drama. No animation beyond the standard dissolve. This moment should feel like a quiet, inevitable thing — because the user made it inevitable when she set up the session.

- **Do not add. Interrogate.** Given that the app is feature-complete and pre-launch, the design priority is not enhancement — it is removal. Every element on every screen should earn its presence. If it does not communicate something specific and necessary, it should not be there.

---

## Files to Read Before Your First Session

- `TitheDesignSystem.swift` — canonical color, type, animation, haptics, and spacing tokens
- `BRAND_STRATEGY.md` — full positioning, personas, messaging pillars, voice and tone
- `CLAUDE.md` — project rules and design constraints
- `.planning/FOUNDER-FEEDBACK.md` — founder working preferences and corrections from prior sessions

When in doubt about a brand or voice decision, run it against the brand rules in `BRAND_STRATEGY.md` before shipping. When in doubt about a code-level design decision, check `TitheDesignSystem.swift` for the canonical token.

Welcome to the sprint.

---
