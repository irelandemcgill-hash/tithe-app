# Tithe

## What This Is

Tithe is a native iOS app that blocks distracting apps during focus sessions. If you break focus early, your attention's value is redirected — via savings transfer, charity donation, or physical activity commitment. The app frames distraction as a cost and focus as an investment, wrapped in a heritage luxury aesthetic that feels like a private club, not a productivity tool.

Built for productivity-focused professionals. iPhone only, portrait orientation, iOS 17+.

## Core Value

Users can start a focus session that blocks selected apps, with real financial or physical consequences for breaking focus early. The consequence mechanism (savings/charity/fitness) is what makes Tithe different from every other focus timer.

## Requirements

### Validated

<!-- Shipped and confirmed valuable. -->

- ✓ 7-screen onboarding flow ("The Pledge") with method selection, amount/benchmark configuration, and bank/charity/health linking — existing
- ✓ Three tithe methods: "Your Future" (savings transfer via Plaid), "A Worthy Cause" (charity donation via Every.org), "Your Wellbeing" (fitness goals via HealthKit) — existing
- ✓ Custom input fields on all metric selectors (dollars, steps, calories, duration) — existing
- ✓ Plaid Link integration (sandbox working, mock mode for DEBUG) with Firebase Cloud Functions backend — existing
- ✓ Every.org donation flow with 5 curated nonprofits and deep link callbacks — existing
- ✓ HealthKit authorization and queries (active energy, workout sessions, mock in DEBUG) — existing
- ✓ Dashboard with countdown ring timer, session stats, weekly activity chart — existing
- ✓ Settings screen with tithe config display, notification toggle, legal links, app version — existing
- ✓ Full onboarding state persistence (all values survive app relaunch via UserDefaults) — existing
- ✓ Local notifications (focus reminders, streak nudges, session complete, re-engagement) — existing
- ✓ Privacy Policy and Terms of Service in-app views — existing
- ✓ App Store metadata and listing copy — existing
- ✓ Landing page (takeyourtithe.com) with brand copy and email capture CTA — existing
- ✓ Shield configuration with rotating quote pool — existing
- ✓ URL scheme (tithe://) with deep link handler — existing
- ✓ Centralized copy system (CopyBank) — existing

### Active

<!-- Current scope. Building toward these. -->

- [ ] Persist session data (streak, total sessions, focus hours) — replace mock stats in DashboardView
- [ ] Persist Screen6 session preferences (blocked apps, focus duration)
- [ ] Focus enforcement via Family Controls (blocked by Apple entitlement approval)
- [ ] End-to-end blocking loop: start session → block apps → timer → consequence on early exit
- [ ] Shield UI with premium brand styling (ShieldConfigurationDataSource)
- [ ] Wire HealthKitService into onboarding (wellbeing path needs it during Screen5)
- [ ] Test Plaid Link on physical device (sandbox bank connection verification)
- [ ] Email capture backend for landing page (currently no-op)
- [ ] GoDaddy SSL certificate for takeyourtithe.com

### Out of Scope

<!-- Explicit boundaries. Includes reasoning to prevent re-adding. -->

- iPad / landscape support — iPhone-only for v1, portrait lock
- Android version — native iOS first, cross-platform later
- User accounts / authentication — local-only for v1, no server-side user identity
- Real-time multiplayer / social features — solo focus tool
- Plaid production (Auth + Transfer) — requires separate application to Plaid, defer to post-launch
- In-app purchases / subscription paywall — free for v1, monetization strategy TBD

## Context

**Brand identity**: Heritage luxury / private club aesthetic. Cormorant Garamond (display) + Inter (body). Court Green (#1B3A2D) primary, Ink (#0F0F0E) background, Heritage Gold (#C5A55A) secondary. "Higher Self" voice: composed, unhurried, direct. Never punish, always elevate. No em dashes, no emojis, no exclamation marks.

**Architecture**: SwiftUI MVVM with ObservableObject state management. 3 Xcode targets (main app + ShieldConfigExtension + DeviceActivityMonitorExtension). App Group shared container for cross-target data. Services use mock/live dual-mode pattern for development.

**Backend**: Firebase Cloud Functions (Node.js) for Plaid token exchange. Project `tithe-app-192e5` on Blaze plan. Sandbox credentials in `.env` (gitignored).

**External dependencies**: Plaid LinkKit SDK v5.6.1 (SPM), Firebase/Firestore, HealthKit, Family Controls framework, Every.org API (URL-based, no SDK).

**Known tech debt**: Screen5_MethodSetup.swift is 733 lines (should decompose into 3 views), duplicate color systems between onboarding and dashboard, duplicate persistence layers for charity/linkedAccount, hardcoded Firebase URLs with force-unwrap, no test coverage.

**Blocker**: Family Controls entitlement submitted ~March 5, awaiting Apple approval. This blocks the core product feature (app blocking during focus sessions). DeviceActivityMonitor extension is a stub until approved.

## Constraints

- **Platform**: iOS 17+, iPhone only, portrait — SwiftUI exclusively
- **Entitlement**: Family Controls approval required before focus enforcement can ship
- **Plaid**: Sandbox only for v1 — production requires separate Transfer access application
- **No backend auth**: Firebase functions are unauthenticated — acceptable for v1 sandbox but must be addressed before production Plaid
- **Budget**: Solo developer, no paid services beyond Firebase Blaze and GoDaddy hosting

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| SwiftUI-only (no UIKit) | Modern framework, faster iteration, declarative UI | ✓ Good |
| Three tithe methods (savings/charity/fitness) | Broadens appeal, each method has different emotional weight | — Pending |
| Plaid for savings transfers | Industry standard, sandbox free, production requires approval | — Pending |
| Every.org for charity donations | Free API, handles payment processing, deep link callbacks | ✓ Good |
| UserDefaults for persistence | Simple, sufficient for v1 user preferences | ⚠️ Revisit (no migration strategy, fragile) |
| Firebase Cloud Functions for backend | Serverless, free tier sufficient for sandbox | — Pending |
| No user authentication for v1 | Simplifies launch, local-only data acceptable initially | ⚠️ Revisit (blocks multi-device, data association) |
| Heritage luxury brand aesthetic | Differentiation from clinical productivity apps | ✓ Good |

---
*Last updated: 2026-03-22 after initialization*
