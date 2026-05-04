---
gsd_state_version: 1.0
milestone: v2.0
milestone_name: — Full V1 Product
status: All phases complete + pre-launch hardening done. Awaiting branding deliverables.
stopped_at: Pre-launch hardening 12/12 complete, Phase 9 UAT 8/8 pass
last_updated: "2026-05-04T00:00:00.000Z"
last_activity: 2026-05-03 — Pre-launch hardening complete (12/12), Phase 9 UAT 8/8 pass, upsell modal timing fix
progress:
  total_phases: 14
  completed_phases: 13
  total_plans: 43
  completed_plans: 43
  percent: 100
---

# Project State

## Project Reference

See: .planning/PROJECT.md (updated 2026-04-01)

**Core value:** Users can start a focus session that blocks selected apps, with real financial or physical consequences for breaking focus early.
**Current focus:** Awaiting branding agency deliverables (~2 weeks from 2026-05-03). All code phases and pre-launch hardening complete.

## Current Position

Phase: 13 of 13 complete (Phase 11 deferred to post-launch)
Pre-launch hardening: 12/12 items complete
Phase 9 UAT: 8/8 tests pass
Status: Awaiting branding agency deliverables for UI polish pass, then TestFlight
Last activity: 2026-05-03 — Pre-launch hardening complete, Phase 9 UAT 8/8, upsell modal timing fix

Progress: [██████████] 100% (v2.0 milestone — all code phases complete)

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
| Phase 12-plaid-ach-settings-notifications-session-history P00 | 18 | 1 tasks | 7 files |
| Phase 12-plaid-ach-settings-notifications-session-history P01 | 55 | 2 tasks | 8 files |
| Phase 12-plaid-ach-settings-notifications-session-history P02 | 19 | 2 tasks | 8 files |
| Phase 12-plaid-ach-settings-notifications-session-history P03 | 5 | 2 tasks | 4 files |
| Phase 13-community-tab P01 | 14 | 2 tasks | 4 files |
| Phase 13-community-tab P00 | 8 | 1 tasks | 3 files |
| Phase 13-community-tab P02 | 11 | 2 tasks | 6 files |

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
- [Phase 10-01]: DeviceActivityCenter wrapped in DeviceActivityCenterProtocol with explicit startMonitoring bridge — events: default param not visible through protocol
- [Phase 10-01]: Per-schedule AppGroup keys use dynamic prefix: "tithe.schedule.{uuid}.{field}" — no static constants for per-UUID keys
- [Phase 10-01]: makeWeeklySchedule uses DateComponents(hour:, minute:, weekday:) with repeats: true — NO year/month/day (ensures weekly recurrence, not one-shot)
- [Phase 10-01]: extendActiveSessionIfNeeded compares timestamps via timeIntervalSince1970 double max()
- [Phase 10-02]: Dashboard beginFocusCard restructured from single Button to ZStack — Picker(.wheel) needs independent scrolling from Start button
- [Phase 10-02]: Uses SessionPreferencesStore().loadSelectedApps() for app count — JSON-encoded Data in AppGroup defaults
- [Phase 10-02]: Fallback path: if blockedAppsData (FamilyActivitySelection) unavailable but selectedAppNames exist, uses legacy startSession overload
- [Roadmap v2.0]: Phase 11 (Algorithm Audit + Onboarding Revision) deferred to post-launch — v2.0 critical path is now 10 → 12 → 13. SwiftData model stubs for AlgorithmAudit/PlatformAudit/AuditResponse/AuditCommitment remain in SchemaV1 but are unused until post-launch
- [Phase 12-00]: SchemaV2.swift was on disk but not in Xcode project — registered in main target Sources to fix TitheMigrationPlan compile error
- [Phase 12-00]: ConsequenceServiceProtocol.trigger gained userId: String param — all call sites updated to use Auth.auth().currentUser?.uid or test placeholder
- [Phase 12-plaid-ach-settings-notifications-session-history]: sessionId for ACH transfer sourced from AppGroup consequenceTriggeredSessionId dedup guard UUID — avoids new AppGroup key
- [Phase 12-plaid-ach-settings-notifications-session-history]: POA authorization text stored dual-write: UserDefaults.standard for fast transfer access, Firestore users/{uid}/poaAuthorization for audit trail
- [Phase 12-plaid-ach-settings-notifications-session-history]: ConsequenceServiceProtocol.trigger() adds userId param — SessionService imports FirebaseAuth, passes Auth.auth().currentUser?.uid ?? 'unknown'
- [Phase 12-plaid-ach-settings-notifications-session-history]: ConsequenceRecord.transferStatus stores 'pending' on successful transfer initiation — completion requires webhook/polling in later Phase 12 plans
- [Phase 12-plaid-ach-settings-notifications-session-history]: [12-02] SchemaV2.FocusSession uses String for outcome — SwiftData cannot store custom enums; sessionOutcome computed var provides typed access
- [Phase 12-plaid-ach-settings-notifications-session-history]: [12-02] Dual-write via onChange(of: sessionService.phase) in TitheApp — avoids passing ModelContext into SessionService
- [Phase 12-03]: NotificationPreferenceKeys uses UserDefaults.standard (not App Group) — extensions don't need category prefs
- [Phase 12-03]: scheduleScheduleReminder uses per-UUID identifier prefix tithe.schedule.reminder.{uuid} — one notification per schedule per weekday
- [Phase 12-03]: fireSessionComplete and fireRedirectComplete NOT gated by category prefs — immediate feedback during active use
- [Phase 13-community-tab]: isInSession set exclusively via admin SDK in onSessionEvent — field-level Firestore rule denies all client writes to isInSession (COMM-04 anti-spoof enforcement)
- [Phase 13-community-tab]: Distributed counter pattern with 10 shards (shard_0..shard_9) for redirectDelta and hoursDelta — avoids write contention on single stats doc; rollupStats uses atomic batch to prevent double-counting
- [Phase 13-community-tab]: AASA appID uses Team ID L3H8JK34PA sourced from Xcode project.pbxproj; firebase.json appAssociation: NONE prevents Firebase from auto-generating empty AASA override
- [Phase 13-community-tab]: CommunityModels.swift and CommunityService.swift were pre-created during Phase 13 context gathering — CommunityModelsTests uses real assertions since types already exist
- [Phase 13-community-tab]: CommunityService.sortFriends is static for unit testability without Firestore; SessionService.communityService var wiring deferred to TitheApp Plan 03; Task @MainActor bridges nonisolated SessionService to @MainActor CommunityService; FriendStatus uses direct-value init to avoid FirebaseFirestore import in Models

### Pending Todos

- ~~Phase 12: Discuss → Research → Plan → Execute~~ DONE
- ~~Phase 9 UAT Tests 6-8~~ DONE (8/8 pass, 2026-05-03)
- Small UI tweaks noted during Phase 10 visual checkpoint review
- Integrate branding agency deliverables (expected ~mid May 2026)
- Version bump to 2.0
- App Store screenshots
- TestFlight upload

### Blockers/Concerns

- **Plaid production access approval**: External process — sandbox path complete, production approval running in parallel
- **AASA file Content-Type**: Verify `curl -I https://app.takeyourtithe.com/.well-known/apple-app-site-association` before TestFlight
- ~~App Store reviewer account~~ DONE (2026-05-03): UID 2B6YWlf387Wxif7CaCBzKYTlsxq1, Firestore seeded, keepAliveReviewer deployed
- **Node.js 20 deprecation**: Upgrade Cloud Functions to Node.js 22 before 2026-10-30
- **Branding agency deliverables**: Blocks UI polish pass (Phase 3.1). Expected ~2 weeks from 2026-05-03.

## Session Continuity

Last session: 2026-05-03
Stopped at: Pre-launch hardening 12/12 complete. Phase 9 UAT 8/8 pass.
Resume file: .planning/HANDOFF.json + .planning/.continue-here.md
