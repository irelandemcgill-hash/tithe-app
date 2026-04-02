# Phase 9: StoreKit 2 Paywall - Context

**Gathered:** 2026-04-02
**Status:** Ready for planning

<domain>
## Phase Boundary

Two-SKU subscription paywall with 14-day Apple-native trial, full app gate post-trial, day 11-14 upsell modal with forward-projected stats, and extension-readable entitlement status via App Group. StoreKit 2 native — no RevenueCat.

</domain>

<decisions>
## Implementation Decisions

### Paywall Screen Design
- **Fully custom PaywallView** — no SubscriptionStoreView. Full brand control over every pixel.
- **Headline:** "Not everyone stays. You should." (ties to brand pillar "All are invited. Not all will stay.")
- **Plan layout:** Stacked cards, annual on top (dominant, highlighted, "Recommended" badge + "4 months free"), monthly below (smaller, understated). Vertical scroll.
- **CTA button copy:** "Accept my invitation." — membership acceptance framing, not a purchase.
- **Pricing:** $9.99/month, $79.99/year (annual = ~$6.67/mo)
- **Brand styling:** Court Green palette, RomeluVomelu headlines, RoyaleCouture-Sans body, consistent with rest of app.
- **Compliance:** Restore purchases button, terms/privacy links — added manually (not via SubscriptionStoreView).

### Paywall Placement & Gating
- **During trial (~day 10):** Soft dismissible Dashboard card appears. "Your trial ends in X days" with subtle "View plans" link. Not a modal, not aggressive.
- **Post-trial:** Full app gate. Paywall is the first and only screen. User cannot access Dashboard, Settings, or any feature until they subscribe.
- **"View my history" link** on the paywall — they can still see their session history and stats. Data is never held hostage, but the app is.
- **4-gate routing in TitheApp:**
  1. `!onboardingComplete` → Onboarding
  2. `!authenticated` → SignInView
  3. `!subscribed && trialExpired` → PaywallView (with "View my history")
  4. Else → Dashboard

### Post-Trial Notifications
- **Continue at reduced frequency:** 1 notification per week for 30 days post-trial, then stop entirely.
- **Framing:** Streak and progress-based, not subscription-based. "Your 12-day streak is fading" not "Subscribe now for $9.99."
- **Final message at 30 days:** "Your data is still here." Then silence.

### Day 11-14 Upsell Modal
- **Fires days 11, 12, 13, and 14** of the trial — unless user subscribes, at which point it stops.
- **Format:** Full-screen modal, same layout each day. Copy evolves with countdown urgency.
- **Stats approach:** Forward-projected extrapolation. Take user's actual trial data (hours focused, sessions completed) and project it forward to 3, 6, 9, and 12 months.
  - Example: "In 12 days, you've reclaimed 6.5 hours. In 3 months, that's 48 hours. In 12 months, that's 192 hours — 8 full days you own."
- **Method-personalized closing tagline:**
  - Savings: "That's $X invested in your future."
  - Fitness: "That's X workouts you showed up for."
  - Charity: "That's $X given to causes you believe in."
- **Push notification tone:** Identity-framed, all 4 days. Speaks to who they're becoming, not what they're losing. Copy evolves but tone stays consistent.
  - Example: "You showed up 8 times. That's not a trial — that's a habit."

### Claude's Discretion
- Exact day 11-14 push notification copy (identity-framed direction is locked, specific wording is flexible)
- Exact day 10 Dashboard card design and copy
- Loading states and error handling for StoreKit purchase flow
- Restore purchases UX flow
- Manage subscription entry point design in Settings

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- **TitheDesignSystem:** Full color, typography, and spacing tokens. PaywallView should use TitheColors.accent, TitheTypography.headlineLarge, TitheSpacing.onboardingHorizontal for consistency.
- **SessionStore:** Has `computeStreak()`, `totalFocusMinutes`, `sessions.count` — all needed for upsell stat projections.
- **AppGroup.Keys:** Existing pattern for cross-target booleans. Add `isSubscribed`, `trialStartDate`, `subscriptionExpiryDate`.
- **SignInView:** Reference for full-screen brand-styled auth screen. PaywallView follows same visual language.

### Established Patterns
- **Service injection:** `@StateObject` in TitheApp.init(), injected via `.environmentObject()`. SubscriptionService follows this pattern.
- **App Group for extensions:** Extensions read booleans from App Group UserDefaults. `isSubscribed` flag follows `sessionIsActive` pattern.
- **Three-gate routing (now four-gate):** TitheApp.body already has onboarding → auth gates. Subscription gate inserts between auth and dashboard.

### Integration Points
- **TitheApp.swift:** Add SubscriptionService as @StateObject, add gate 3 (subscription check), add Transaction.updates listener at launch.
- **SessionSetupView.swift / SessionService.swift:** Paywall gate before session start (belt-and-suspenders with the full app gate).
- **SettingsView.swift:** Add "Manage Subscription" row in Account section.
- **AppGroup.swift:** Add subscription-related keys.
- **NotificationService.swift:** Add day 11-14 upsell notifications + post-trial reduced frequency notifications.

</code_context>

<specifics>
## Specific Ideas

- Paywall should feel like a membership invitation, not a purchase screen. "Accept my invitation." CTA reinforces this.
- "Not everyone stays. You should." headline directly references the brand pillar "All are invited. Not all will stay."
- The upsell modal projects the user's actual data forward — it's not generic. "In 12 days, you've reclaimed 6.5 hours. In 12 months, that's 8 full days you own."
- Method-personalized tagline at the bottom of projections makes the consequence real and specific to their chosen redirect.
- Push notifications speak to identity ("That's not a trial — that's a habit"), never to price or features.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope.

</deferred>

---

*Phase: 09-storekit-2-paywall*
*Context gathered: 2026-04-02*
