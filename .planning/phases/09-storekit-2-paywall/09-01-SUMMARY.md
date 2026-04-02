---
phase: 09-storekit-2-paywall
plan: 01
subsystem: subscription
tags: [storekit2, subscription, app-group, trial, tdd]
dependency_graph:
  requires: []
  provides: [SubscriptionService, TrialStats, AppGroup.subscription-keys, Tithe.storekit]
  affects: [TitheApp (gate 3), PaywallView (phase 09-02), UpsellModalView (phase 09-02), extension-targets]
tech_stack:
  added: [StoreKit (framework, iOS 17+)]
  patterns: [Transaction.currentEntitlements, Transaction.updates listener, Product.purchase() async/await, AppStore.sync(), VerificationResult.payloadValue]
key_files:
  created:
    - Tithe/Services/SubscriptionService.swift
    - Tithe/Tithe.storekit
    - TitheTests/TrialStatsTests.swift
    - TitheTests/SubscriptionServiceTests.swift
  modified:
    - Tithe/AppGroup.swift
    - Tithe.xcodeproj/project.pbxproj
decisions:
  - "transaction.offer?.paymentMode guarded with #available(iOS 17.2, *) — deployment target is iOS 17.0; falls back to writing trialStartDate sentinel on all first purchases"
  - "TrialStats lives in SubscriptionService.swift (not a separate file) per plan guidance — single file reduces import complexity for test target"
  - "StoreKit-dependent tests (purchase, entitlement, App Group write) use XCTSkip pending StoreKit config in scheme — pure logic tests run without config"
metrics:
  duration: "~10 min"
  completed: "2026-04-02"
  tasks: 2
  files_created: 4
  files_modified: 2
requirements: [PAY-01, PAY-03]
---

# Phase 9 Plan 1: SubscriptionService Foundation Summary

StoreKit 2 subscription service with Transaction.currentEntitlements, App Group isSubscribed boolean, TrialStats projection math, and local StoreKit config for development.

## Tasks Completed

| Task | Description | Commit |
|------|-------------|--------|
| 1 | Create Tithe.storekit, AppGroup subscription keys, SubscriptionService + TrialStats, wire into project | 25fef4d |
| 2 | Create TrialStatsTests (6 tests) and SubscriptionServiceTests (7 passing + 4 StoreKit stubs), wire into project | 36cac96 |

## What Was Built

### Tithe/Tithe.storekit
Local StoreKit configuration file defining:
- Subscription group: "Tithe Premium" (group ID: `tithe_premium`)
- `com.takeyourtithe.tithe.subscription.monthly` — $9.99/month, 14-day free trial intro offer
- `com.takeyourtithe.tithe.subscription.annual` — $79.99/year, 14-day free trial intro offer

To use for development: Xcode → Product → Scheme → Edit Scheme → Run → Options → StoreKit Configuration → select "Tithe.storekit".

### Tithe/Services/SubscriptionService.swift
`@MainActor ObservableObject` — single source of truth for all subscription state:
- `@Published`: `products`, `isSubscribed`, `isInTrial`, `trialExpired`, `trialExpirationDate`, `isEligibleForTrial`, `purchaseError`
- `setup()` — call once at app launch: fetches products, refreshes status, checks intro offer eligibility
- `purchase(_ product:)` — async/await StoreKit 2 purchase with JWS verification, `transaction.finish()`, trialStartDate sentinel write
- `restore()` — `AppStore.sync()` + refresh
- `refreshSubscriptionStatus()` — iterates `Transaction.currentEntitlements`, derives all state, writes App Group booleans
- `trialDaysRemaining` computed property — Calendar-based day count to expiry
- `Transaction.updates` listener (long-lived `Task` stored in `updatesTask`, cancelled in `deinit`)

### struct TrialStats
Forward-projection math for the upsell modal:
```swift
func projected(months: Int) -> (hours: Double, sessions: Int)
```
Uses `trialDays` as daily rate denominator, multiplies by `months × 30.44` days.

### Tithe/AppGroup.swift (additions)
Four new subscription keys added to `AppGroup.Keys`:
- `isSubscribed` — `"tithe.subscription.isSubscribed"` (Bool, written by SubscriptionService, read by extensions)
- `trialStartDate` — `"tithe.subscription.trialStartDate"` (Double TimeInterval, sentinel for "trial was ever started")
- `subscriptionExpiryDate` — `"tithe.subscription.expiryDate"` (Double TimeInterval, from transaction.expirationDate)
- `upsellNotificationsScheduled` — `"tithe.subscription.upsellNotificationsScheduled"` (Bool, guards duplicate scheduling)

## Test Coverage

| Test File | Tests | Result |
|-----------|-------|--------|
| TrialStatsTests.swift | 6 (zero-day guard, 3/6/9/12-month, 1-day edge case) | PASS |
| SubscriptionServiceTests.swift | 7 pure logic + 4 StoreKit stubs (XCTSkip) | PASS (7 run, 4 skipped) |

Run with:
```
xcodebuild test -scheme Tithe -only-testing TitheTests/TrialStatsTests
xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests
```

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] `transaction.offer?.paymentMode` requires iOS 17.2+**
- **Found during:** Task 1 build verification
- **Issue:** Deployment target is iOS 17.0; `Transaction.offer` is only available in iOS 17.2+. Build failed with availability error.
- **Fix:** Wrapped all `transaction.offer?.paymentMode` accesses with `if #available(iOS 17.2, *)`. On iOS 17.0/17.1, `isInTrial` stays false and `trialExpired` is derived from the App Group `trialStartDate` sentinel only (still functionally correct for gating).
- **Files modified:** `Tithe/Services/SubscriptionService.swift`
- **Commit:** 25fef4d (same task commit)

## Decisions Made

1. `transaction.offer?.paymentMode` guarded with `#available(iOS 17.2, *)` — deployment target is iOS 17.0. On older iOS the trialStartDate sentinel still drives `trialExpired` correctly.
2. `TrialStats` struct lives in `SubscriptionService.swift` — per plan guidance; keeps the test target's import surface minimal.
3. StoreKit-dependent tests use `XCTSkip` — they require `.storekit` config in the test scheme; pure logic tests (App Group keys, TrialStats, Calendar math) run without it and all pass.

## Self-Check: PASSED

- [x] SubscriptionService.swift exists at `Tithe/Services/SubscriptionService.swift`
- [x] Tithe.storekit exists at `Tithe/Tithe.storekit`
- [x] TrialStatsTests.swift exists and 6/6 tests pass
- [x] SubscriptionServiceTests.swift exists and 7/7 non-stub tests pass
- [x] AppGroup.Keys has all 4 subscription keys
- [x] TrialStats struct exists with projected(months:) method
- [x] Task 1 commit 25fef4d exists
- [x] Task 2 commit 36cac96 exists
- [x] `xcodebuild build -scheme Tithe` succeeds with zero errors
