---
phase: 09-storekit-2-paywall
plan: 02
subsystem: subscription-ui
tags: [storekit2, paywall, subscription, trial, upsell, routing]
dependency_graph:
  requires: [09-01]
  provides: [PaywallView, PlanCardView, UpsellModalView, TrialBannerCardView, 4-gate-routing]
  affects: [TitheApp (gate routing), DashboardView (trial banner + upsell modal), SettingsView (subscription section)]
tech_stack:
  added: []
  patterns: [EnvironmentObject injection, fullScreenCover, AppStorage for dismissal persistence, .task for async launch setup]
key_files:
  created:
    - Tithe/Screens/Paywall/PaywallView.swift
    - Tithe/Screens/Paywall/PlanCardView.swift
    - Tithe/Screens/Paywall/UpsellModalView.swift
    - Tithe/Views/TrialBannerCardView.swift
  modified:
    - Tithe/TitheApp.swift
    - Tithe/Screens/DashboardView.swift
    - Tithe/Screens/SettingsView.swift
    - Tithe.xcodeproj/project.pbxproj
decisions:
  - "UpsellModalView titheMethod cases match TitheMethod enum: future/cause/wellbeing (not savings/charity as plan pseudocode suggested)"
  - "DashboardView adds authService as @EnvironmentObject to support SettingsView injection in NavigationLink"
  - "TrialBannerCardView uses @AppStorage(tithe.trialBannerDismissedForDays) keyed to trialDaysRemaining — resets naturally as days count down"
  - "SubscriptionService.setup() called in TitheApp .task modifier on WindowGroup Group — fires once at launch regardless of which gate is shown"
metrics:
  duration: "~8 min"
  completed: "2026-04-02"
  tasks: 2
  files_created: 4
  files_modified: 4
requirements: [PAY-02, PAY-03, PAY-04]
---

# Phase 9 Plan 2: Paywall UI and 4-Gate Routing Summary

Full custom paywall experience — PaywallView with annual/monthly plan cards, UpsellModalView with forward-projected stats, TrialBannerCardView soft nudge, and 4-gate routing in TitheApp that hard-gates the app post-trial.

## Tasks Completed

| Task | Description | Commit |
|------|-------------|--------|
| 1 | Create PaywallView, PlanCardView, UpsellModalView, TrialBannerCardView, wire into project | ede4ac2 |
| 2 | Wire 4-gate routing in TitheApp, Dashboard trial banner + upsell modal trigger, Settings manage subscription | 4a00c8a |
| 3 | Human verify — visual fidelity checkpoint | (awaiting) |

## What Was Built

### Tithe/Screens/Paywall/PaywallView.swift
Full custom membership invitation screen:
- Two modes: `.newUser` (trial offer) and `.expired` (post-trial gate with "View my history" link)
- Headline: **"Not everyone stays. You should."**
- Annual PlanCardView on top with "Recommended" badge and "4 months free" savings text
- Monthly PlanCardView below, understated
- CTA: **"Accept my invitation."** — purchases selected plan (default: annual), shows loading state
- Restore purchases link + Terms of Service + Privacy Policy links
- `@EnvironmentObject var subscriptionService: SubscriptionService`

### Tithe/Screens/Paywall/PlanCardView.swift
Reusable subscription plan card:
- Props: `product` (StoreKit Product), `isRecommended`, `badgeText`, `savingsText`, `isEligibleForTrial`, `isSelected`, `onSelect` closure
- Recommended card: larger, chartreuse border, "Recommended" badge top-right, annual price with per-month breakdown
- All prices via `product.displayPrice` — never hardcoded
- Trial sub-copy: "14 days free, then {price}" when `isEligibleForTrial`, else just "{price}"

### Tithe/Screens/Paywall/UpsellModalView.swift
Day 11–14 full-screen upsell modal (`trialDaysRemaining <= 3`):
- Day counter pill: "Day N of 14"
- Trial-end text: "Your trial ends in X days / tomorrow / today"
- Actual stats: "In N days, you've reclaimed X hours."
- Forward projections table: 3, 6, 9, 12 months via `trialStats.projected(months:)`
- Method-personalized closing tagline (future/cause/wellbeing matching `TitheMethod` enum)
- CTA: "Accept my invitation." + "Not now" dismiss button
- `@Environment(\.dismiss)` for "Not now"

### Tithe/Views/TrialBannerCardView.swift
Soft dismissible Dashboard card:
- Shows when `subscriptionService.isInTrial && subscriptionService.trialDaysRemaining <= 4`
- Copy: "Your trial ends in X days / tomorrow / today"
- "View plans" link opens PaywallView as sheet
- X dismiss button — persists via `@AppStorage("tithe.trialBannerDismissedForDays")` keyed to current daysRemaining value
- Card aesthetic: TitheColors.surface, rounded corners, chartreuse border accent

### Tithe/TitheApp.swift (updated)
4-gate routing:
```
Gate 1: !onboardingState.isOnboardingComplete → OnboardingContainerView
Gate 2: authService.currentUser == nil → SignInView
Gate 3: subscriptionService.trialExpired && !subscriptionService.isSubscribed → PaywallView
Gate 4: else → NavigationStack { DashboardView }
```
- `@StateObject private var subscriptionService = SubscriptionService()` added
- `.task { await subscriptionService.setup() }` on WindowGroup Group — fires at every launch
- `subscriptionService` injected as `.environmentObject()` on all routing branches

### Tithe/Screens/DashboardView.swift (updated)
- `@EnvironmentObject var subscriptionService: SubscriptionService` added
- `@EnvironmentObject var authService: AuthService` added (for SettingsView injection)
- `@State private var showUpsellModal = false` added
- `.task { if subscriptionService.isInTrial && subscriptionService.trialDaysRemaining <= 3 { showUpsellModal = true } }` — fires once per launch
- `.fullScreenCover(isPresented: $showUpsellModal)` → `UpsellModalView` with full TrialStats construction
- `TrialBannerCardView()` conditionally rendered when `isInTrial && trialDaysRemaining <= 4`
- SettingsView NavigationLink updated to inject `authService` and `subscriptionService`

### Tithe/Screens/SettingsView.swift (updated)
- `@EnvironmentObject var subscriptionService: SubscriptionService` added
- New `subscriptionSection` between account and tithe sections:
  - Status row: "Active" / "Trial (N days left)" / "Expired" / "Free trial available"
  - "Manage Subscription" row → opens `https://apps.apple.com/account/subscriptions` via `UIApplication.shared.open()`

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] `product.price as Decimal?` type error in PlanCardView**
- **Found during:** Task 1 build verification
- **Issue:** `product.price` is a non-optional `Decimal`; conditional cast `as Decimal?` failed compilation.
- **Fix:** Changed to `let decimalPrice: Decimal = product.price` direct assignment.
- **Files modified:** `Tithe/Screens/Paywall/PlanCardView.swift`
- **Commit:** ede4ac2

**2. [Rule 1 - Bug] UpsellModalView method cases didn't match TitheMethod enum**
- **Found during:** Task 2 integration — reading OnboardingState.swift revealed TitheMethod enum has cases `future/cause/wellbeing`, not `savings/charity/wellbeing` as plan pseudocode used.
- **Fix:** Updated `closingTagline` switch to match actual enum cases (future, cause, wellbeing) with string-lowercased matching.
- **Files modified:** `Tithe/Screens/Paywall/UpsellModalView.swift`
- **Commit:** 4a00c8a

**3. [Rule 2 - Missing critical functionality] DashboardView missing authService for SettingsView injection**
- **Found during:** Task 2 — SettingsView now requires `subscriptionService` and `authService` via `@EnvironmentObject`, but DashboardView's NavigationLink only injected `onboardingState` previously.
- **Fix:** Added `@EnvironmentObject var authService: AuthService` to DashboardView and updated SettingsView NavigationLink to inject both `authService` and `subscriptionService`.
- **Files modified:** `Tithe/Screens/DashboardView.swift`
- **Commit:** 4a00c8a

## Decisions Made

1. `TitheMethod` enum cases are `future/cause/wellbeing` — UpsellModalView tagline switch updated to match these raw values.
2. `TrialBannerCardView` dismissal keyed to `trialDaysRemaining` via `@AppStorage` — resets naturally as days decrease without needing to clear a "dismissed" flag.
3. `SubscriptionService.setup()` called in `.task` on the root `Group` in TitheApp — fires on every app foreground (not just first launch) ensuring trial status is always fresh.

## Self-Check: PASSED

- [x] `Tithe/Screens/Paywall/PaywallView.swift` exists (181 lines)
- [x] `Tithe/Screens/Paywall/PlanCardView.swift` exists
- [x] `Tithe/Screens/Paywall/UpsellModalView.swift` exists (267 lines)
- [x] `Tithe/Views/TrialBannerCardView.swift` exists
- [x] `PaywallView.swift` contains "Not everyone stays. You should."
- [x] `PaywallView.swift` contains "Accept my invitation."
- [x] `PaywallView.swift` has annual card on top with "Recommended" badge and "4 months free"
- [x] `TitheApp.swift` contains `subscriptionService.trialExpired && !subscriptionService.isSubscribed`
- [x] `DashboardView.swift` contains `TrialBannerCardView`
- [x] `DashboardView.swift` contains `fullScreenCover.*showUpsellModal`
- [x] `SettingsView.swift` contains "Manage Subscription"
- [x] Task 1 commit ede4ac2 exists
- [x] Task 2 commit 4a00c8a exists
- [x] `xcodebuild build -scheme Tithe` succeeds with BUILD SUCCEEDED
