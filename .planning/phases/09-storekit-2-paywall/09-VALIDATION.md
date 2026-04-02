---
phase: 9
slug: storekit-2-paywall
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-04-02
---

# Phase 9 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | XCTest (built into Xcode) + StoreKitTest |
| **Config file** | `Tithe.storekit` (Wave 0 creation) |
| **Quick run command** | `xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests` |
| **Full suite command** | `xcodebuild test -scheme Tithe` |
| **Estimated runtime** | ~30 seconds |

---

## Sampling Rate

- **After every task commit:** Run `xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests`
- **After every plan wave:** Run `xcodebuild test -scheme Tithe`
- **Before `/gsd:verify-work`:** Full suite must be green
- **Max feedback latency:** 30 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 09-01-01 | 01 | 1 | PAY-01 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests/testPurchaseMonthly` | ❌ W0 | ⬜ pending |
| 09-01-02 | 01 | 1 | PAY-01 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests/testTransactionUpdatesListener` | ❌ W0 | ⬜ pending |
| 09-02-01 | 02 | 2 | PAY-02 | manual | Manual — visual layout test | N/A | ⬜ pending |
| 09-03-01 | 03 | 2 | PAY-03 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests/testTrialExpiredRouting` | ❌ W0 | ⬜ pending |
| 09-03-02 | 03 | 2 | PAY-03 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests/testAppGroupWrite` | ❌ W0 | ⬜ pending |
| 09-03-03 | 03 | 2 | PAY-04 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/NotificationServiceTests/testUpsellNotificationsScheduled` | ❌ W0 | ⬜ pending |
| 09-03-04 | 03 | 2 | PAY-04 | unit | `xcodebuild test -scheme Tithe -only-testing TitheTests/TrialStatsTests/testProjectedStats` | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `TitheTests/SubscriptionServiceTests.swift` — stubs for PAY-01, PAY-03 (purchase, entitlement, App Group write)
- [ ] `TitheTests/NotificationServiceTests.swift` — extends existing; stubs for PAY-04 upsell scheduling
- [ ] `TitheTests/TrialStatsTests.swift` — stubs for PAY-04 stat projection math
- [ ] `Tithe.storekit` configuration file — required for all SubscriptionService tests; defines monthly + annual products with 14-day free trial introductory offer

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Annual plan card renders "Recommended" badge and "4 months free" | PAY-02 | Visual layout — no automated snapshot infra | Open PaywallView in preview/simulator, verify annual card on top with badge |
| PaywallView brand styling matches Court Green palette | PAY-02 | Design fidelity — requires human eye | Compare PaywallView against TitheDesignSystem tokens |
| Day 11-14 upsell modal forward-projected stats display | PAY-04 | UX fidelity — projection copy correctness | Open UpsellModalView with mock trial data, verify 3/6/9/12 month projections |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 30s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
