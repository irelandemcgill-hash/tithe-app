---
phase: 09-storekit-2-paywall
plan: 03
subsystem: subscription
tags: [storekit2, notifications, UNUserNotificationCenter, trial-upsell, tdd]

# Dependency graph
requires:
  - phase: 09-01
    provides: SubscriptionService with trialExpirationDate, AppGroup.Keys.upsellNotificationsScheduled/trialStartDate
provides:
  - Trial upsell notifications (days 11-14) with identity-framed copy
  - Post-trial weekly notifications (4 weeks, 30 days) with progress-framed copy
  - NotificationService.scheduleTrialUpsellNotifications, schedulePostTrialNotifications, cancelAllSubscriptionNotifications
  - CopyBank.SubscriptionCopy with all subscription notification copy
  - SubscriptionService triggers wired to notification scheduling and cancellation
  - NotificationServiceTests (8 tests) verifying copy content, framing, and scheduling guard
affects: [PaywallView (09-02), UpsellModalView (09-02), SubscriptionService (09-04 if any)]

# Tech tracking
tech-stack:
  added: []
  patterns: [UNCalendarNotificationTrigger for date-specific notifications, App Group boolean guard for one-time scheduling, previousTrialExpired delta tracking for first-expiry detection]

key-files:
  created:
    - TitheTests/NotificationServiceTests.swift
  modified:
    - Tithe/Services/NotificationService.swift
    - Tithe/Utilities/CopyBank.swift
    - Tithe/Services/SubscriptionService.swift
    - Tithe.xcodeproj/project.pbxproj

key-decisions:
  - "Day 12 upsell copy uses static variant (not {sessionCount} placeholder) — no SessionStore dependency in NotificationService, keeps scheduling synchronous"
  - "Post-trial scheduling uses trialStartDate sentinel + 14-day offset — same source of truth as trialExpired derivation, no new App Group key needed"
  - "previousTrialExpired var on SubscriptionService ensures post-trial notifications fire exactly once — not on every app launch after trial expires"
  - "cancelAllSubscriptionNotifications called in refreshSubscriptionStatus on every paid-subscription detection — handles auto-renewals, restores, and entitlement recovery transparently"

patterns-established:
  - "App Group boolean guard for one-time notification scheduling: check before schedule, set after"
  - "Delta tracking for first-occurrence events: store previousState, compare on each refresh"

requirements-completed: [PAY-04]

# Metrics
duration: ~7min
completed: 2026-04-02
---

# Phase 9 Plan 3: Trial Upsell Notifications Summary

**Day 11-14 identity-framed push notifications via UNCalendarNotificationTrigger with App Group guard, plus 4-week post-trial progress-framed notifications and SubscriptionService wiring**

## Performance

- **Duration:** ~7 min
- **Started:** 2026-04-02T17:09:57Z
- **Completed:** 2026-04-02T17:16:30Z
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments

- NotificationService now schedules 4 identity-framed upsell notifications on days 11-14 of the trial, guarded by App Group boolean so they only schedule once across app launches
- NotificationService schedules 4 weekly post-trial notifications (weeks 1-4, 30 days) with progress-framed copy, final message: "Your data is still here."
- SubscriptionService wired: purchase() triggers upsell scheduling on trial start, refreshSubscriptionStatus() triggers post-trial scheduling on first expiry detection and cancels all notifications on paid subscription
- All copy centralized in CopyBank.SubscriptionCopy (8 strings) — identity-framed for days 11-14, progress-based for post-trial, zero price/subscribe mentions

## Task Commits

Each task was committed atomically:

1. **Task 1: NotificationService upsell + post-trial scheduling + CopyBank + tests** - `bd27c4f` (feat)
2. **Task 2: SubscriptionService wiring + PlanCardView Decimal bug fix** - `8c64060` (feat)

**Plan metadata:** (see final commit below)

## Files Created/Modified

- `Tithe/Services/NotificationService.swift` - Added scheduleTrialUpsellNotifications, schedulePostTrialNotifications, cancelUpsellNotifications, cancelPostTrialNotifications, cancelAllSubscriptionNotifications, and SubscriptionIdentifier enum
- `Tithe/Utilities/CopyBank.swift` - Added CopyBank.SubscriptionCopy nested enum with 8 notification copy strings
- `Tithe/Services/SubscriptionService.swift` - Added previousTrialExpired var, notification trigger calls in purchase() and refreshSubscriptionStatus()
- `TitheTests/NotificationServiceTests.swift` - 8 tests: copy existence, identity/progress framing, final message exact match, identifier patterns, scheduling guard
- `Tithe.xcodeproj/project.pbxproj` - Registered NotificationServiceTests.swift in TitheTests target

## Decisions Made

1. Day 12 upsell copy uses static variant ("You showed up. That is not a habit.") rather than injecting {sessionCount} at scheduling time — avoids requiring SessionStore access from NotificationService, keeps the scheduling call simple and synchronous.
2. Post-trial notifications derive expiry from trialStartDate sentinel + 14 days — the same source of truth SubscriptionService already uses for trialExpired, no new App Group key needed.
3. `previousTrialExpired` instance var on SubscriptionService (not App Group boolean) — post-trial scheduling needs to fire only once per app run on first detection, and App Group write adds complexity not needed here (the scheduling methods are idempotent via UNNotificationRequest replacement, but the goal is a single scheduling event per expiry lifecycle).
4. `cancelAllSubscriptionNotifications()` is called from both `purchase()` and `refreshSubscriptionStatus()` — belt-and-suspenders for the case where a user subscribes via App Store outside the app and the update arrives via Transaction.updates.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed PlanCardView.swift Decimal * Float16 type error**
- **Found during:** Task 2 build verification (clean build)
- **Issue:** `perMonth * 100` in PlanCardView.swift used `Float16` literal, incompatible with `Decimal` operand. Build succeeded on Task 1 due to derived data cache; clean build exposed the error.
- **Fix:** Changed `100` literals to `Decimal(100)` in the multiplication expression.
- **Files modified:** `Tithe/Screens/Paywall/PlanCardView.swift`
- **Verification:** `xcodebuild build` succeeded after fix.
- **Committed in:** `8c64060` (Task 2 commit)

---

**Total deviations:** 1 auto-fixed (1 bug fix)
**Impact on plan:** Pre-existing type error in 09-02 output. Fix required for build to succeed; no scope creep.

## Issues Encountered

None — the only issue was the pre-existing Decimal type mismatch in PlanCardView.swift, handled under deviation Rule 1.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- All three 09-storekit-2-paywall plans complete (09-01, 09-02, 09-03)
- SubscriptionService, PaywallView, UpsellModalView, and upsell notification system are all wired
- Phase 10 (Social / Community) can begin; no blockers from Phase 9

## Self-Check: PASSED

- [x] NotificationService.swift exists with scheduleTrialUpsellNotifications, schedulePostTrialNotifications, cancelAllSubscriptionNotifications
- [x] CopyBank.swift has SubscriptionCopy nested enum with 8 strings
- [x] SubscriptionService.swift has notification trigger calls in purchase() and refreshSubscriptionStatus()
- [x] NotificationServiceTests.swift exists with 8 passing tests
- [x] 09-03-SUMMARY.md exists
- [x] Task 1 commit bd27c4f exists
- [x] Task 2 commit 8c64060 exists
- [x] xcodebuild build succeeds
- [x] xcodebuild test NotificationServiceTests passes (8/8)

---
*Phase: 09-storekit-2-paywall*
*Completed: 2026-04-02*
