---
gsd_state_version: 1.0
milestone: v2.0
milestone_name: — Full V1 Product
status: completed
stopped_at: Phase 9 Plan 2 complete (re-executed) — PaywallView, PlanCardView, UpsellModalView, TrialBannerCardView, 4-gate routing, Dashboard trial banner + upsell modal, Settings manage subscription
last_updated: "2026-04-02T17:25:00.000Z"
last_activity: "2026-04-02 — Phase 8 complete: Auth + SwiftData Foundation shipped"
progress:
  total_phases: 14
  completed_phases: 8
  total_plans: 29
  completed_plans: 27
  percent: 25
---

# Project State

## Project Reference

See: .planning/PROJECT.md (updated 2026-04-01)

**Core value:** Users can start a focus session that blocks selected apps, with real financial or physical consequences for breaking focus early.
**Current focus:** Phase 9 complete — next: Phase 10 (Scheduled Sessions + Calendar)

## Current Position

Phase: 9 of 13 (StoreKit 2 Paywall) — COMPLETE
Plan: 3 of 3 — all complete (09-02 visual QA checkpoint deferred)
Status: Phase complete
Last activity: 2026-04-03 — Phase 9 complete: StoreKit 2 Paywall shipped

Progress: [█░░░░░░░░░] 25% (v2.0 milestone)

## Performance Metrics

**Velocity (v1.0 baseline):**
- Total plans completed: 22
- Average duration: 12 min
- Total execution time: ~4.4 hours

**By Phase (v1.0):**

| Phase | Plans | Total | Avg/Plan |
|-------|-------|-------|----------|
| 01-app-group-infrastructure | 2 | ~20 min | 10 min |
| 02-session-data-persistence | 4 | ~55 min | 14 min |
| 03-session-management-service | 3 | ~22 min | 7 min |
| 03.1-ui-design-audit-polish | 4 | ~20 min | 5 min |
| 04-focus-enforcement | 3 | ~24 min | 8 min |
| 05-shield-ui-branding | 1 | 6 min | 6 min |
| 06-consequence-execution | 3 | ~28 min | 9 min |
| 07-ledger-pre-launch-hardening | 2 | ~55 min | 28 min |
| 08-auth-swiftdata-foundation | 1/4 complete | 12 min (08-01) | 12 min |

**Recent Trend:**
- Last 5 plans (v1.0): 40 min, 15 min, 5 min, 4 min, 4 min
- Trend: Stable
| Phase 08-auth-swiftdata-foundation P02 | 14 | 2 tasks | 3 files |
| Phase 08-auth-swiftdata-foundation P03 | 35 | 2 tasks | 5 files |
| Phase 08-auth-swiftdata-foundation P04 | 10 | 2 tasks | 4 files |
| Phase 09-storekit-2-paywall P01 | 10 | 2 tasks | 6 files |
| Phase 09-storekit-2-paywall P02 | 8 | 2 tasks | 8 files |
| Phase 09-storekit-2-paywall P03 | 7 | 2 tasks | 5 files |

## Accumulated Context

### Decisions

Key decisions for v2.0 (from PROJECT.md and research):
- [Roadmap v2.0]: SwiftData main app only — extensions keep App Group UserDefaults (6MB OOM cap)
- [Roadmap v2.0]: Firebase SDK pinned to 11.x — 12.x requires Swift 6, too risky on 4-week timeline
- [Roadmap v2.0]: Apple OAuth credential is single-use — store display name/email to Firestore on first sign-in only
- [Roadmap v2.0]: isInSession written by Cloud Function only — Firestore field-level security rule denies client writes
- [Roadmap v2.0]: Universal Links + AASA for invite links — Firebase Dynamic Links shut down August 25 2025
- [Roadmap v2.0]: UserDefaults-to-SwiftData migration requires sentinel guard + dual-read fallback — no rollback possible
- [08-01]: VersionedSchema V1 established as SwiftData baseline — ModelContainer uses explicit Schema(versionedSchema:) + migrationPlan init, not convenience .modelContainer(for:)
- [08-01]: All 6 @Model classes defined as extensions on SchemaV1 enum — UserProfile has full auth fields, others are stubs for Phase 10-11
- [Phase 08-02]: Sentinel for SwiftData migration stored in UserDefaults.standard (tithe.migration.v2_swiftdata), matching v1 App Group migration pattern
- [Phase 08-02]: SwiftDataMigration uses mainContext directly — trivial operation (5 reads + 1 insert), no benefit from background actor
- [Phase 08-02]: firebaseUID set to pending-auth placeholder in migrated UserProfile — AuthService (08-03) updates on first sign-in
- [Phase 08-auth-swiftdata-foundation]: ASAuthorizationControllerDelegate methods are not nonisolated — @MainActor class annotation covers all delegate methods, removing nonisolated required
- [Phase 08-auth-swiftdata-foundation]: Firebase SDK 11.0.0 resolved via SPM; GoogleService-Info.plist is a placeholder pending user download from Firebase Console project tithe-app-192e5
- [Phase 08-auth-swiftdata-foundation]: Custom Button (not SwiftUI SignInWithAppleButton) for Apple sign-in — preserves Firebase nonce flow via ASAuthorizationControllerDelegate
- [Phase 08-auth-swiftdata-foundation]: Three-gate routing uses negated booleans (!onboardingComplete, currentUser == nil) in TitheApp WindowGroup — unauthenticated users always reach SignInView
- [Phase 09-01]: transaction.offer?.paymentMode guarded with #available(iOS 17.2, *) — deployment target is iOS 17.0; falls back to trialStartDate sentinel for trialExpired on older iOS
- [Phase 09-01]: TrialStats struct lives in SubscriptionService.swift — per plan guidance, minimises import surface for test target
- [Phase 09-02]: TitheMethod enum cases are future/cause/wellbeing — UpsellModalView tagline switch updated to match (not savings/charity as plan pseudocode suggested)
- [Phase 09-02]: TrialBannerCardView dismissal keyed to trialDaysRemaining via @AppStorage — resets naturally as days decrease
- [Phase 09-02]: SubscriptionService.setup() fires in .task on root Group in TitheApp — refreshes trial status on every foreground
- [Phase 09-03]: Day 12 upsell copy uses static variant — avoids SessionStore dependency in NotificationService
- [Phase 09-03]: previousTrialExpired instance var ensures post-trial notifications schedule exactly once per trial expiry
- [Phase 09-03]: cancelAllSubscriptionNotifications called in both purchase() and refreshSubscriptionStatus() — handles out-of-app subscription events via Transaction.updates

### Pending Todos

None yet.

### Blockers/Concerns

- **Plaid production access approval**: External process running in parallel — start application immediately, do not wait for Phase 12. Sandbox path is complete without approval.
- **AASA file serving on GoDaddy**: Must verify Content-Type: application/json before first TestFlight. Fallback: serve AASA from Firebase Hosting Cloud Function.
- **App Store reviewer account for Community tab**: Pre-seeded Firebase Auth account with active subscription + friend connections + Cloud Function keeping isInSession: true required before Phase 13 ships.

## Session Continuity

Last session: 2026-04-02T17:18:34.226Z
Stopped at: Phase 9 Plan 3 complete — trial upsell and post-trial notifications implemented
Resume file: None
