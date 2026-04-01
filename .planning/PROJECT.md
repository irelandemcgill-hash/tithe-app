# Tithe

## What This Is

Tithe is a native iOS app that blocks distracting apps during focus sessions. If you break focus early, your attention's value is redirected — via savings transfer (Plaid ACH), charity donation (Every.org), or physical activity (HealthKit). The app frames attention as inherently valuable, wrapped in a heritage luxury aesthetic that feels like a private club, not a productivity tool.

Built for productivity-focused professionals. iPhone only, portrait orientation, iOS 17+.

## Core Value

Users can start a focus session that blocks selected apps, with real financial or physical consequences for breaking focus early. The consequence mechanism (savings/charity/fitness) is what makes Tithe different from every other focus timer.

## Current Milestone: v2.0 — Full V1 Product

**Goal:** Transform Tithe from a working prototype into a complete, shippable product with authentication, monetization, social features, and App Store submission.

**Target features:**
- Sign in with Apple + Firebase Auth
- SwiftData migration (UserProfile, Session, FocusSchedule, AlgorithmAudit)
- Scheduled focus windows + Quick Focus
- Google Calendar integration (EventKit)
- Algorithm Audit Tool (onboarding entry + periodic check-in)
- Community tab (aggregate layer + friends layer)
- Onboarding revision (6 screens + 3.5, copy locked)
- StoreKit 2 paywall ($9.99/mo, $79.99/yr, 14-day trial)
- Plaid ACH Transfer Cloud Function
- Session history screen
- App Store submission

## Requirements

### Validated

<!-- Shipped and confirmed valuable in v1.0. -->

- ✓ App Group shared state layer for cross-target communication — v1.0
- ✓ Protected data availability guard — v1.0
- ✓ Session data persistence with real dashboard stats — v1.0
- ✓ Session presets (save/load/manage) — v1.0
- ✓ Session management state machine (idle → active → complete/earlyExit) — v1.0
- ✓ Focus enforcement via FamilyActivityPicker + ManagedSettingsStore + DeviceActivityMonitor — v1.0
- ✓ Branded shield UI with rotating quotes and fitness variant — v1.0
- ✓ Two-gate early exit flow (shield → Gate 2 hold-to-confirm) — v1.0
- ✓ FocusAuthorizationService with 3-strike revocation — v1.0
- ✓ Consequence execution: savings (Plaid mock), charity (Every.org), fitness (HealthKit) — v1.0
- ✓ Consequence ledger view — v1.0
- ✓ Keychain storage for Plaid tokens — v1.0
- ✓ TitheDesignSystem unified tokens across all screens — v1.0
- ✓ Plaid Link integration (sandbox, mock/live) — existing
- ✓ Every.org donation flow with deep link callbacks — existing
- ✓ HealthKit authorization and queries — existing
- ✓ Local notifications (focus reminders, streak nudges, session complete, re-engagement) — existing
- ✓ Privacy Policy and Terms of Service views — existing
- ✓ URL scheme (tithe://) with deep link handler — existing
- ✓ CopyBank centralized copy system — existing
- ✓ App Store metadata — existing

### Active

<!-- v2.0 scope. Building toward these. -->

- [ ] Sign in with Apple + Firebase Auth with UserProfile creation
- [ ] SwiftData schema (UserProfile, Session, FocusSchedule, AlgorithmAudit models)
- [ ] Scheduled focus windows (per day of week, per-schedule app lists)
- [ ] Quick Focus (ad-hoc sessions with scroll wheel)
- [ ] Google Calendar integration (EventKit read-only, Settings-only opt-in)
- [ ] Algorithm Audit Tool (onboarding screen 3.5, 4 questions per platform, commitment generator)
- [ ] Algorithm Audit periodic check-in (30-day + behaviour triggers)
- [ ] Community tab aggregate layer (anonymous collective stats, live pulse)
- [ ] Community tab friends layer (invite link, mutual connection, live session status)
- [ ] Onboarding revision (6 screens + 3.5, copy locked)
- [ ] StoreKit 2 paywall (14-day trial, monthly $9.99, annual $79.99)
- [ ] Plaid ACH Transfer Cloud Function
- [ ] Session history screen with analytics
- [ ] Full settings screen (schedules, calendar, accent color, appearance)
- [ ] Full notification implementation (all types including audit triggers)
- [ ] App Store submission

### Out of Scope

<!-- Explicit boundaries. Includes reasoning to prevent re-adding. -->

- iPad / landscape support — iPhone-only, portrait lock
- Android version — native iOS first
- Investment account integration — securities regulation, indefinitely deferred
- Full social graph / activity feed — V2 social feature
- Fitbit / Garmin / third-party wearables — small audience on iOS-only, revisit post-launch
- Apple Watch companion / Home Screen widget / Siri Shortcuts — V2
- AI-powered session recommendations — V2
- Multiplayer / group focus sessions — V2, requires real-time sync
- Username search / contacts import for friends — V2, invite link only in V1
- Friends activity feed / session history visible to others — V2
- Audit response history / before-after tracking — V2

## Context

**Brand identity**: Heritage luxury / private club aesthetic. Cormorant Garamond (display) + Inter (body). Court Green (#1B3A2D) primary, Ink (#0F0F0E) background, Heritage Gold (#C5A55A) secondary. "Higher Self" voice: composed, unhurried, direct. Never punish, always elevate. No em dashes, no emojis, no exclamation marks.

**Architecture**: SwiftUI with ObservableObject state management. 4 Xcode targets (main app + ShieldConfigExtension + DeviceActivityMonitorExtension + ShieldActionExtension). App Group shared container for cross-target data. Services use mock/live dual-mode pattern. Protocol-based services for testability.

**Backend**: Firebase (Auth + Firestore + Cloud Functions, Node.js). Project `tithe-app-192e5` on Blaze plan. Sandbox Plaid credentials in `.env` (gitignored). Firestore distributed counters for community stats.

**External dependencies**: Plaid LinkKit SDK v5.6.1 (SPM), Firebase/Firestore, HealthKit, Family Controls framework, Every.org API (URL-based), EventKit, StoreKit 2.

**Codebase**: 62 Swift files. Architecture grade A. Design system B+ (onboarding uses legacy aliases). No SwiftData yet. No auth yet. 3 TODOs (Plaid OAuth redirect, real user ID).

**Known tech debt**: Screen5_MethodSetup.swift is 733 lines (decompose during onboarding rewrite), onboarding screens use legacy Color.tithe* aliases, print() in PlaidLinkView.

**Key files**:
- Decision Log v2: `~/Downloads/Tithe_Decision_Log_v2.docx` (source of truth)
- 4-Week Roadmap: `~/Desktop/Tithe/Tithe_4Week_Roadmap.md`
- Status Report: `~/Desktop/Tithe/Tithe_Status_2026-04-01.md`

## Constraints

- **Platform**: iOS 17+, iPhone only, portrait — SwiftUI exclusively
- **Family Controls**: APPROVED (as of 2026-03-31)
- **Plaid**: Sandbox for TestFlight/review; production Transfer access application runs in parallel
- **Auth**: Required before community tab or Firestore user data
- **SwiftData + Extensions**: Extensions have 6MB memory cap — no SwiftData in extensions, App Group only
- **Timeline**: 4 weeks to App Store submission
- **Budget**: Solo developer, AI-assisted, Firebase Blaze + GoDaddy

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| SwiftUI-only (no UIKit) | Modern framework, faster iteration | ✓ Good |
| Three tithe methods (savings/charity/fitness) | Broadens appeal, different emotional weight | ✓ Good |
| Heritage luxury brand aesthetic | Differentiation from clinical productivity apps | ✓ Good |
| Every.org for charity donations | Free API, handles payments, deep link callbacks | ✓ Good |
| UserDefaults (App Group) for cross-target state | SwiftData race conditions with extensions on iOS 17 | ✓ Good |
| Protocol-based services | Testability via mock injection | ✓ Good |
| Two-gate early exit | Shield → Gate 2 hold-to-confirm prevents accidental exits | ✓ Good |
| Block screen: hard wall + "Take My Tithe" via long press | Forces deliberate pause before redirect option appears | — Pending |
| Plaid ACH fees absorbed ($0.30/transfer) | Disclosing fee at redirect moment undercuts brand | — Pending |
| SwiftData for UserProfile/Session/Audit (v2.0) | Queryable, durable, supports community + audit features | — Pending |
| Sign in with Apple (primary) + Email/Password | Required for community, Firestore, multi-device | — Pending |
| StoreKit 2, 14-day trial, $9.99/mo, $79.99/yr | Standard iOS monetization, annual highlighted | — Pending |
| Firebase Auth + Firestore | Already using Firebase for Cloud Functions | — Pending |
| Calendar sessions defer to active sessions | Never override running session; SessionSource priority | — Pending |
| isInSession written by Cloud Function only | Anti-spoof for community live session status | — Pending |

---
*Last updated: 2026-04-01 after v2.0 milestone start*
