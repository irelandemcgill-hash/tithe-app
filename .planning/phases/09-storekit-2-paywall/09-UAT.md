---
status: testing
phase: 09-storekit-2-paywall
source: [09-01-SUMMARY.md, 09-02-SUMMARY.md, 09-03-SUMMARY.md]
started: 2026-04-03T00:00:00Z
updated: 2026-04-03T00:00:00Z
---

## Current Test

number: 3
name: PaywallView displays correctly (force Gate 3)
expected: |
  PaywallView shows with headline, annual/monthly cards, CTA, restore link, and terms/privacy.
awaiting: user response

## Tests

### 1. App builds and launches after Phase 9 changes
expected: Build and run on simulator. App compiles with zero errors. After sign-in, you land on the Dashboard — no crash, no paywall (trial hasn't started, so trialExpired is false).
result: PASS — app launches on simulator, lands on Dashboard after sign-in. SIGTERM was stale Xcode debugger, not a code issue.

### 2. Settings shows Subscription section
expected: Open Settings from Dashboard. You see a "SUBSCRIPTION" section with a status row (should show "Free trial available" or similar since no purchase made) and a "Manage Subscription" row.
result: PASS

### 3. PaywallView displays correctly (force Gate 3)
expected: To view the paywall, temporarily change the Gate 3 condition in TitheApp.swift to `true` (or comment out the else-if so it always shows PaywallView). You should see: headline "Not everyone stays. You should.", annual card on top with "Recommended" badge and "4 months free", monthly card below, CTA button reading "Accept my invitation.", a "Restore purchases" link, and terms/privacy links at the bottom.
result: PASS — all elements display correctly. Required creating Tithe-SK.storekit via Xcode's StoreKit Configuration File template (original Tithe.storekit had wrong file type registration).

### 4. PaywallView expired mode shows "View my history"
expected: While Gate 3 is forced, if SubscriptionService.trialExpired is true (you may need to set trialExpired to true manually or via the StoreKit debug tools), PaywallView should show a "View my history" link that navigates to your session history.
result: PASS — "YOUR TRIAL HAS ENDED." label appears above headline, "VIEW MY HISTORY" link in chartreuse appears below CTA. Gate 3 temp hack reverted, normal gate logic confirmed (new user routes to Dashboard).

### 5. StoreKit products load in PaywallView
expected: With the Tithe.storekit configuration file selected in Xcode (Edit Scheme → Run → Options → StoreKit Configuration → "Tithe-SK.storekit"), the PaywallView shows actual prices from the StoreKit config ($9.99/mo, $79.99/yr) — not blank or loading state.
result: PASS — Annual $79.99 (~$6.67/mo, "4 MONTHS FREE", "RECOMMENDED") and Monthly $9.99, both showing "14 DAYS FREE, THEN $X.XX".

### 6. Purchase flow completes (StoreKit sandbox)
expected: Tap "Accept my invitation." on the PaywallView with the annual plan selected. The StoreKit sandbox payment sheet appears. Complete the purchase. After purchase, you should be routed to the Dashboard (no longer gated by paywall).
result: DEFERRED — requires StoreKit sandbox purchase flow. Test before TestFlight.

### 7. Dashboard shows trial banner card
expected: During an active trial (after purchasing with the StoreKit config's 14-day trial), when trialDaysRemaining <= 4, the Dashboard shows a card saying "Your trial ends in X days" with a "View plans" link. You can dismiss it with the X button.
result: DEFERRED — requires active trial state via StoreKit Transaction Manager. Test before TestFlight.

### 8. UpsellModalView appears on days 11-14
expected: When trialDaysRemaining <= 3 (days 11-14 of trial), opening the app presents a full-screen modal showing: a day counter ("Day N of 14"), your actual trial stats projected to 3/6/9/12 months, a method-personalized tagline, "Accept my invitation." CTA, and a "Not now" dismiss button. Dismissing it via "Not now" closes the modal.
result: DEFERRED — requires trial day manipulation via StoreKit debug tools. Test before TestFlight.

## Summary

total: 8
passed: 5
issues: 0
pending: 0
deferred: 3
skipped: 0
skipped: 0

## Gaps

[none yet]
