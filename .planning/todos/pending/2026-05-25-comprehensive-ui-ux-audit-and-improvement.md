---
created: 2026-05-25T15:04:12.503Z
title: Comprehensive UI UX audit and improvement
area: ui
files:
  - Tithe/Design/TitheDesignSystem.swift
  - Tithe/Screens/DashboardView.swift
  - Tithe/Screens/Onboarding/Screen1_Thesis.swift
  - Tithe/Screens/Onboarding/Screen2_Problem.swift
  - Tithe/Screens/Onboarding/Screen3_SignIn.swift
  - Tithe/Screens/Onboarding/Screen4_Tagline.swift
  - Tithe/Screens/Onboarding/Screen5_Intent.swift
  - Tithe/Screens/Onboarding/Screen6_Redirect.swift
  - Tithe/Screens/Onboarding/Screen7_FamilyControlsPriming.swift
  - Tithe/Screens/Onboarding/Screen8_AppSelection.swift
  - Tithe/Screens/Onboarding/Screen9_Amount.swift
  - Tithe/Screens/Onboarding/Screen9B_LinkAccounts.swift
  - Tithe/Screens/Onboarding/Screen10_HealthKitPriming.swift
  - Tithe/Screens/Onboarding/Screen11_FitnessConfig.swift
  - Tithe/Screens/Onboarding/Screen12_NotificationsPriming.swift
  - Tithe/Screens/Onboarding/Screen13_Paywall.swift
  - Tithe/Screens/Onboarding/Screen14_Celebration.swift
  - Tithe/Screens/Community/CommunityView.swift
  - Tithe/Screens/Community/AggregateStatsView.swift
  - Tithe/Screens/Community/FriendsListView.swift
  - Tithe/Screens/Habits/HabitsView.swift
  - Tithe/Screens/Habits/DashboardHabitCard.swift
  - Tithe/Screens/Auth/SignInView.swift
  - Tithe/Screens/Paywall/PaywallView.swift
  - Tithe/Screens/SettingsView.swift
  - Tithe/Screens/SessionHistoryView.swift
  - Tithe/Views/ActiveSessionView.swift
---

## Problem

The Tithe app is code-complete and approaching TestFlight launch, but a comprehensive UI/UX audit has not been performed. Individual screens were built across 15 phases by different planning sessions, and the NVA brand palette was shipped mid-development (commit a626670). This means:

1. **Visual consistency gaps** — Screens built before the NVA palette swap may not fully express the new Skye/Rouge/Cream/Espresso identity. Per-screen visual review was paused pending final creative direction from NVA agency. Only Screen1_Thesis has been refined.

2. **UX flow optimization** — The 15-screen onboarding, dashboard, community tab, habits views, and session flow need holistic review for engagement, friction points, and drop-off risk. No end-to-end UX audit has been done.

3. **Design system compliance** — While TitheDesignSystem.swift centralizes all tokens, each screen needs verification that it fully leverages the design system (spacing, typography scale, color semantics, animation timing) rather than using ad-hoc values.

4. **Brand voice alignment** — Copy across all surfaces needs review against NVA brand identity guidelines: tone of voice, messaging pillars, the four persona activation triggers (Anchor, Optimizer, Selective, Feed Native).

5. **Interaction design** — Micro-interactions, haptic system, transition timing (400ms dissolve-only rule), and Fitts' Law compliance (generous tap targets) need per-screen verification.

6. **Accessibility** — VoiceOver labels, Dynamic Type support, contrast ratios against NVA palette combinations have not been audited.

This is the highest-impact pre-launch workstream. First impressions during TestFlight will determine early retention and word-of-mouth.

## Solution

Conduct a multi-pass audit leveraging design intelligence skills:

**Pass 1: Visual audit** — Screenshot every screen in both light/dark mode. Review against NVA brand direction board (Skye blue as soul, Rouge as punctuation, burl wood textures, frosted glass, private club aesthetic). Flag screens that feel "productivity app" instead of "private members club."

**Pass 2: UX flow audit** — Walk the complete user journey (onboarding through daily use) applying UX best practices: Fitts' Law, Hick's Law, Gestalt principles. Identify friction, confusion, and drop-off points. Benchmark against competitor onboarding flows (Opal, Headspace, Calm).

**Pass 3: Design system compliance** — Verify every screen uses TitheDesignSystem tokens exclusively. No hardcoded colors, fonts, spacing. Check animation timing matches brand rules (400ms dissolve, no slide/push/swipe).

**Pass 4: Copy and brand voice** — Review all user-facing text against brand voice rules (no em dashes, no exclamation points, no emoji, ownership language, declaration language, lowercase headers as quiet convictions).

**Pass 5: Accessibility** — VoiceOver pass, contrast ratio checks, Dynamic Type rendering, minimum tap target sizes (44pt).

Skills to leverage: /frontend-design, /ckm:brand, /ckm:design, /ckm:design-system, /ckm:ui-styling

Output: Per-screen audit findings with priority-ranked improvements, mockups for proposed changes, and implementation plan.
