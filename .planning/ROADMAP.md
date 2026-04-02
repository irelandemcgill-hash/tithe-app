# Roadmap: Tithe

## Milestones

- ✅ **v1.0 — Core Blocking Loop** - Phases 1-7 + 3.1 (shipped 2026-04-01)
- 🚧 **v2.0 — Full V1 Product** - Phases 8-13 (in progress)

## Phases

<details>
<summary>✅ v1.0 — Core Blocking Loop (Phases 1-7 + 3.1) — SHIPPED 2026-04-01</summary>

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [x] **Phase 1: App Group Infrastructure** - Shared state layer and protected data guard that every extension and persistence layer depends on
- [x] **Phase 2: Session Data Persistence** - Session recording via App Group UserDefaults, real dashboard stats replacing mock data, session presets (completed 2026-04-01)
- [x] **Phase 3: Session Management Service** - SessionService orchestrator, focus session state machine, and lifecycle wiring (completed 2026-03-23)
- [x] **Phase 3.1: UI Design Audit & Polish** [INSERTED] - Audit all 13 screens against Tithe Brand World, fix typography/color/spacing drift, remove countdown ring, polish session flow and Dashboard (completed 2026-04-01)
- [x] **Phase 4: Focus Enforcement** - DeviceActivityMonitorExtension applies and removes shields, detects early exit and permission revocation (completed 2026-04-01)
- [x] **Phase 5: Shield UI Branding** - ShieldConfigurationExtension renders Tithe brand identity with rotating quotes and defensive unknown-token fallback (completed 2026-03-24)
- [x] **Phase 6: Consequence Execution** - All three consequence flows (savings, charity, fitness) wired to early exit trigger (completed 2026-03-25)
- [x] **Phase 7: Ledger and Pre-launch Hardening** - Consequence history view, Keychain token migration, App Store review notes (completed 2026-03-25)

### Phase 1: App Group Infrastructure
**Goal**: The shared App Group container and protected data guard are in place so all targets (main app, DeviceActivityMonitorExtension, ShieldConfigurationExtension) can safely read and write cross-process state
**Depends on**: Nothing (first phase)
**Requirements**: INFRA-01, INFRA-02
**Success Criteria** (what must be TRUE):
  1. Main app can write a session state value to App Group and both extension targets can read it back in the same process launch
  2. App Group reads in all three targets return the correct typed value (not nil, not default) after a cold app launch
  3. A simulated reboot scenario (app launch before first unlock) does not destroy or overwrite any persisted user data — reads are deferred until isProtectedDataAvailable is true
  4. AppGroupKey constants are typed (no raw string literals scattered across targets)
**Plans:** 2 plans
Plans:
- [x] 01-01-PLAN.md — App Group constants, OnboardingStore, store refactoring, and data migration
- [x] 01-02-PLAN.md — Protected data availability guard in TitheApp and OnboardingState

### Phase 2: Session Data Persistence
**Goal**: Every focus session is durably recorded in App Group UserDefaults, dashboard stats are computed from real data, and session preferences (including presets) survive app restarts
**Depends on**: Phase 1
**Requirements**: SESS-01, SESS-02, SESS-03, SESS-04, SESS-05
**Success Criteria** (what must be TRUE):
  1. Dashboard streak count reflects consecutive days with at least one completed session — not a hardcoded number
  2. Dashboard total sessions and total focus hours update after each session completes
  3. Session preferences from the last session (blocked apps, duration) are still selected when the user relaunches the app
  4. User can save a named preset and launch a new session from it with one tap
  5. A recorded session includes start time, end time, duration, selected apps, and outcome (completed or early exit)
**Plans:** 4 plans
Plans:
- [x] 02-01-PLAN.md — Data layer: FocusSession/SessionPreset models, SessionStore, PresetStore, SessionPreferencesStore, AppGroup.Keys, full TDD test coverage
- [x] 02-02-PLAN.md — Dashboard wiring: replace mocks with real stats, session recording, preference restore, preset pills, save-preset sheet
- [x] 02-03-PLAN.md — Presets management: PresetsManagementView in Settings with edit/delete
- [x] 02-04-PLAN.md — Gap closure: duration stepper, selected apps restore, empty-state preset creation affordance

### Phase 3: Session Management Service
**Goal**: A dedicated SessionService orchestrator owns the session state machine and wires the countdown timer and session lifecycle (start, background, foreground, complete, early exit) to live data
**Depends on**: Phase 2
**Requirements**: LIFE-01, LIFE-02, LIFE-03, LIFE-04
**Success Criteria** (what must be TRUE):
  1. User can move through the full session flow end-to-end: select apps, set duration, start session, timer counts down, session completes
  2. Backgrounding and foregrounding the app during an active session does not reset or corrupt the timer or session state
  3. When the timer reaches zero, shields are removed and the success state is shown — the session does not hang or require manual dismissal
  4. A completed session fires the existing NotificationService.fireSessionComplete notification
**Plans:** 3/3 plans complete
Plans:
- [x] 03-01-PLAN.md — SessionPhase enum, SessionService state machine with wall-clock timer persistence, unit tests
- [x] 03-02-PLAN.md — Session flow screens: SessionSetupView, ActiveSessionView, SessionCompleteView
- [x] 03-03-PLAN.md — TitheApp wiring, DashboardView refactor, fullScreenCover navigation, scenePhase reconcile

### Phase 3.1: UI Design Audit & Polish [INSERTED]
**Goal**: Every screen in the app faithfully implements the Tithe Brand World — correct typography (Cormorant Garamond headlines, Inter body), correct color tokens (Court Green, Heritage Gold, Cream, Ink), proper spacing rhythm, and on-brand interaction patterns. The countdown ring is removed in favor of large typography-only time display. No screen shows default iOS styling or mismatched fonts.
**Depends on**: Phase 3
**Requirements**: POLISH-01, POLISH-02, POLISH-03, POLISH-04
**Success Criteria** (what must be TRUE):
  1. Every screen uses only Tithe Brand World colors — no system blue, no unthemed defaults, no hardcoded hex values outside DashboardColors/Theme
  2. All headlines use Cormorant Garamond, all body/interface text uses Inter — no SF Pro or system font leakage
  3. The active session screen shows time as large typography only — no circular countdown ring or progress indicator
  4. Dashboard, Settings, and all session flow screens pass a visual audit against the Brand World document with no critical deviations
  5. Onboarding screens (1-7) maintain visual consistency with post-onboarding screens
**Plans:** 4/4 plans complete
Plans:
- [x] 03.1-01-PLAN.md — Create TitheDesignSystem.swift (unified token file) + fix Theme.swift fonts and colors
- [x] 03.1-02-PLAN.md — Migrate adaptive screens: Dashboard, PresetPillsRow, Settings, PresetsManagement
- [x] 03.1-03-PLAN.md — Migrate session flow screens: SessionSetup, ActiveSession, SessionComplete
- [x] 03.1-04-PLAN.md — Full visual QA checkpoint (dark + light mode, all 13 screens)

### Phase 4: Focus Enforcement
**Goal**: The DeviceActivityMonitorExtension reliably applies and removes app shields at session boundaries, detects early exit, and handles Family Controls permission revocation as an early exit trigger
**Depends on**: Phase 3
**Requirements**: FOCUS-01, FOCUS-04, FOCUS-05
**Success Criteria** (what must be TRUE):
  1. Opening a blocked app during an active session shows a shield — not the app itself
  2. Shields are removed automatically when the session timer completes — no manual intervention required
  3. When the user ends a session before the timer completes, the app detects this as an early exit and proceeds to the consequence flow
  4. If the user revokes Screen Time / Family Controls permission during a session, the app detects the revocation and treats it as an early exit
  5. Re-opening the app after permission revocation prompts re-authorization before a new session can start
**Plans:** 3 plans
Plans:
- [x] 04-01-PLAN.md — Foundation: App Group keys, named ManagedSettingsStore, FocusAuthorizationService with 3-strike system, unit tests, ShieldActionExtension target creation
- [x] 04-02-PLAN.md — Enforcement wiring: DeviceActivityMonitorExtension, ShieldActionExtension, SessionService shield enforcement, FamilyActivityPicker in SessionSetupView
- [x] 04-03-PLAN.md — UI: Remove ActiveSessionView exit button, Gate 2 decision screen, re-authorization modal, TitheApp wiring

### Phase 5: Shield UI Branding
**Goal**: The system shield overlay displays Tithe brand identity (Cormorant Garamond typography, Court Green palette, rotating on-brand quotes) and always returns a valid branded configuration regardless of token state
**Depends on**: Phase 1
**Requirements**: FOCUS-02, FOCUS-03, FOCUS-06
**Success Criteria** (what must be TRUE):
  1. Opening a blocked app during a session shows the Tithe-branded shield (Court Green background, Cormorant Garamond type) — not the generic iOS system shield
  2. The quote displayed on the shield rotates across sessions, drawing from the existing CopyBank pool
  3. An unknown or stale ApplicationToken always returns a valid branded ShieldConfiguration — no blank or system-default shield appears
**Plans:** 1/1 plans complete
Plans:
- [x] 05-01-PLAN.md — Branded shield: Court Green palette, App Group quote rotation, TitheLogo icon, defensive all-override fallback

### Phase 6: Consequence Execution
**Goal**: Early exit from a focus session triggers the correct consequence flow (savings transfer, charity donation, or fitness goal prompt) matching the user's selected tithe method, and every triggered consequence is recorded
**Depends on**: Phase 4
**Requirements**: CONS-01, CONS-02, CONS-03, CONS-04, CONS-05
**Success Criteria** (what must be TRUE):
  1. A user who selected "Your Future" (savings) and exits a session early sees the Plaid transfer initiation flow — not the charity or fitness flow
  2. A user who selected "A Worthy Cause" (charity) and exits early is taken to the Every.org donation flow via Safari
  3. A user who selected "Your Wellbeing" (fitness) and exits early sees the HealthKit fitness goal prompt
  4. Every triggered consequence is recorded with date, type, amount, and outcome — and that record persists across app restarts
  5. Triggering a consequence twice for the same early exit (e.g., by foregrounding the app multiple times) does not create duplicate records
**Plans:** 3/3 plans complete
Plans:
- [x] 06-01-PLAN.md — Data layer: ConsequenceRecord model, ConsequenceStore, ConsequenceService dispatch, HealthKit step/exercise extensions (TDD)
- [x] 06-02-PLAN.md — Savings + charity flows: SavingsConsequenceService, charity wiring, ConsequenceConfirmationView, SessionService + TitheApp wiring
- [x] 06-03-PLAN.md — Fitness consequence: FitnessConsequenceService polling, SessionPhase fitness states, fitness-aware shield variant

### Phase 7: Ledger and Pre-launch Hardening
**Goal**: Users can view their consequence history, Plaid access tokens are stored in encrypted Keychain, and App Store review notes accurately describe the financial consequence mechanism
**Depends on**: Phase 6
**Requirements**: CONS-06, INFRA-03, INFRA-04
**Success Criteria** (what must be TRUE):
  1. User can navigate to a consequence history view (ledger) that lists all triggered tithes with date, type, amount, and outcome
  2. Plaid access tokens are stored in Keychain with kSecAttrAccessibleWhenUnlockedThisDeviceOnly — not in UserDefaults, Firestore, or any unencrypted store
  3. App Store review notes exist that explain the savings transfer mechanism is sandbox-only for v1 and no real money moves
**Plans:** 2/2 plans complete
Plans:
- [x] 07-01-PLAN.md — Keychain migration: KeychainService, LinkedAccountStore update, TDD tests (INFRA-03)
- [x] 07-02-PLAN.md — Ledger view: LedgerView with date-grouped history, SettingsView nav link, App Store review notes (CONS-06, INFRA-04)

</details>

---

## 🚧 v2.0 — Full V1 Product (In Progress)

**Milestone Goal:** Transform Tithe from a working prototype into a complete, shippable product with authentication, monetization, social features, and App Store submission.

**Build order is dependency-constrained:** Auth + SwiftData (8) → StoreKit 2 paywall (9) → Scheduled sessions + Calendar (10) → Algorithm Audit + Onboarding (11) → Plaid ACH + Settings + History (12) → Community (13)

- [x] **Phase 8: Auth + SwiftData Foundation** - Sign in with Apple, Firebase Auth, SwiftData schema, and UserDefaults migration — the dependency root for everything downstream (completed 2026-04-02)
- [ ] **Phase 9: StoreKit 2 Paywall** - Two-SKU subscription paywall with 14-day trial; entitlement gating must exist before features it gates are built
- [ ] **Phase 10: Scheduled Sessions + Calendar** - Per-day-of-week focus schedules, Quick Focus duration picker, and EventKit calendar integration
- [ ] **Phase 11: Algorithm Audit + Onboarding Revision** - Per-platform audit questionnaire, commitment generator, periodic check-in, and renumbered onboarding screens
- [ ] **Phase 12: Plaid ACH + Settings + Notifications + Session History** - ACH Cloud Function, full settings screen, complete notification implementation, and paginated session history
- [ ] **Phase 13: Community Tab** - Aggregate stats, friends layer, invite links via Universal Links, and isInSession anti-spoof enforcement

## Phase Details

### Phase 8: Auth + SwiftData Foundation
**Goal**: Authenticated users have a persistent identity in SwiftData and Firestore, existing session data migrates from UserDefaults without loss, and the app correctly routes unauthenticated users to sign-in
**Depends on**: Phase 7 (v1.0 complete)
**Requirements**: AUTH-01, AUTH-02, AUTH-03, AUTH-04, DATA-01, DATA-02, DATA-03
**Success Criteria** (what must be TRUE):
  1. User can sign in with Apple and a UserProfile is immediately available in SwiftData with their display name; the profile is mirrored to Firestore with the correct Firebase UID
  2. User can sign in with email and password as an alternative to Sign in with Apple
  3. An authenticated user who closes and relaunches the app lands directly on the Dashboard — no sign-in screen shown
  4. A user who has never signed in (or has signed out) is routed to the sign-in screen before any app content is visible
  5. After updating to the SwiftData version, all existing sessions, presets, and consequences from UserDefaults appear correctly in the app — no data is lost
  6. Extension targets (DeviceActivityMonitorExtension, ShieldConfigurationExtension, ShieldActionExtension) continue functioning normally — they never import SwiftData or Firebase
**Plans:** 4/4 plans complete

Plans:
- [ ] 08-01-PLAN.md — SwiftData schema — ModelContainer setup with VersionedSchema, UserProfile/FocusSchedule/AlgorithmAudit/PlatformAudit/AuditResponse/AuditCommitment models, main app target only
- [ ] 08-02-PLAN.md — UserDefaults-to-SwiftData migration — SwiftDataMigrationService with sentinel guard, dual-read fallback, background ModelActor migration, validate-before-clear
- [ ] 08-03-PLAN.md — AuthService — Sign in with Apple + Firebase Auth nonce flow, UserProfile creation on first sign-in (display name + email stored to Firestore on first sign-in only), auth state persistence
- [ ] 08-04-PLAN.md — Auth UI + routing — SignInView (Apple button + email/password form), TitheApp root routing based on auth state, sign-out action in Settings

### Phase 9: StoreKit 2 Paywall
**Goal**: Users can subscribe to Tithe with a 14-day free trial; the app enforces the paywall after trial expiry; all premium features can be tested in both free and subscribed states
**Depends on**: Phase 8
**Requirements**: PAY-01, PAY-02, PAY-03, PAY-04
**Success Criteria** (what must be TRUE):
  1. User sees a paywall with monthly ($9.99) and annual ($79.99) options; the annual plan is visually highlighted as recommended with "4 months free" framing
  2. User can start a 14-day free trial and begin a focus session without entering payment details
  3. After the trial ends, attempting to start a new session shows a hard paywall — existing session history remains fully viewable
  4. On day 12 or 13 of the trial, the user receives a push notification and sees an in-app modal with personalized trial stats (sessions completed, hours focused) prompting subscription
  5. Subscription status is readable by extension targets via App Group UserDefaults boolean — extensions never call StoreKit directly
**Plans:** 3 plans

Plans:
- [ ] 09-01: SubscriptionService — StoreKit 2 product loading, purchase flow, Transaction.updates listener registered at app launch, App Group isSubscribed boolean write
- [ ] 09-02: PaywallView + PremiumGateView — SubscriptionStoreView with annual highlighted, StoreKit configuration file for local testing, showManageSubscriptions in Settings
- [ ] 09-03: Paywall enforcement + day 12-13 upsell — PremiumGateView wrapper for session start, trial expiry hard wall, day 12-13 notification + in-app modal with dynamic trial stats

### Phase 10: Scheduled Sessions + Calendar
**Goal**: Users can create recurring focus schedules that auto-activate at configured times, start ad-hoc Quick Focus sessions, and optionally let confirmed calendar events trigger sessions
**Depends on**: Phase 8
**Requirements**: SCHED-01, SCHED-02, SCHED-03, SCHED-04, CAL-01, CAL-02, CAL-03, CAL-04
**Success Criteria** (what must be TRUE):
  1. User can create a focus schedule with day of week, start/end time, app list, redirect method, and amount; the schedule appears in Settings and activates automatically at the configured time via DeviceActivitySchedule
  2. User can start a Quick Focus session from the Dashboard using a scroll-wheel duration picker without selecting a preset
  3. User can opt in to calendar integration via a Settings toggle; on toggle, EventKit permission is requested; confirmed calendar events within the next 15 minutes auto-trigger a focus session
  4. A calendar-triggered session never overrides a running session — SessionSource priority is enforced (manual/preset/scheduled > calendar)
  5. Calendar data is rescanned every 15 minutes via BGAppRefreshTask, with an immediate foreground rescan fallback when the app becomes active
**Plans:** 4 plans

Plans:
- [ ] 10-01: FocusSchedule SwiftData model + ScheduleService — per-day-of-week recurrence, per-schedule app list and redirect method, DeviceActivitySchedule registration, SessionSource enum
- [ ] 10-02: Quick Focus UI — scroll-wheel duration picker on Dashboard, SessionSource.adHoc path through SessionService, no preset required
- [ ] 10-03: Schedule CRUD UI — ScheduleEditorView, schedule list in Settings, per-schedule FamilyActivityPicker
- [ ] 10-04: CalendarService + EventKit integration — single EKEventStore instance, requestFullAccessToEvents (Settings opt-in only), CalendarEventProxy via App Group, BGAppRefreshTask rescan, active session priority guard

### Phase 11: Algorithm Audit + Onboarding Revision
**Goal**: New users encounter a platform-specific algorithm audit during onboarding that generates behavioral commitments; existing users receive periodic check-in prompts; onboarding screens are renumbered and copy-locked
**Depends on**: Phase 10
**Requirements**: AUDIT-01, AUDIT-02, AUDIT-03, AUDIT-04, AUDIT-05, ONBD-01, ONBD-02, ONBD-03
**Success Criteria** (what must be TRUE):
  1. During onboarding, after the app selection screen, users see Screen 3.5 presenting 4 audit questions per blocked platform; screen is skippable and results are persisted to SwiftData
  2. Completing the audit generates AuditCommitment records with platform-specific recommended actions; prior commitments are shown at the start of each subsequent check-in
  3. A periodic check-in notification fires at 30-day intervals and when behaviour triggers occur (new platform blocked, redirect rate increases); the check-in shows prior commitments for mark-complete or skip
  4. Audit data survives app reinstall — it is mirrored to Firestore under the user's UID
  5. Onboarding runs as 6 screens plus Screen 3.5; Screen 1 has two beats (animated logo reveal, then tagline + "Tithe makes sure you do too."); all onboarding state is written to SwiftData UserProfile on completion
**Plans:** 4 plans

Plans:
- [ ] 11-01: AlgorithmAudit SwiftData models — AlgorithmAudit/PlatformAudit/AuditResponse/AuditCommitment, Firestore mirror writes, AuditService
- [ ] 11-02: Onboarding revision — 6 screens renumbered (all navigation references updated in one pass), Screen 1 two-beat animation, copy locked, Screen5_MethodSetup.swift decomposed, legacy Color.tithe* aliases removed
- [ ] 11-03: Screen 3.5 audit UI + commitment generator — per-platform question flow, template-based commitment generator, skippable, results persisted on completion
- [ ] 11-04: Periodic check-in — 30-day UNCalendarNotificationTrigger, behaviour trigger detection (3 consecutive early exits, new platform), check-in view with prior commitments mark-complete/skip

### Phase 12: Plaid ACH + Settings + Notifications + Session History
**Goal**: Savings redirects trigger a real ACH transfer via Cloud Function with NACHA-compliant authorization; the Settings screen is complete; all notification types are implemented; users can view paginated session history
**Depends on**: Phase 11
**Requirements**: SETT-01, SETT-02, SETT-03, DATA-04
**Success Criteria** (what must be TRUE):
  1. When a user with the savings redirect method confirms an early exit, a Plaid ACH transfer Cloud Function fires and records the transfer in Firestore with NACHA Proof of Authorization (user UID, session ID, amount, timestamp, authorization text); the app shows a pending/completed/failed status in the ledger
  2. Settings includes schedule management (create/edit/delete schedules), calendar integration toggle, accent color picker, and appearance mode selector
  3. All notification types are implemented and fire at the correct times: focus reminders, session complete, streak nudges, re-engagement, audit check-in triggers, and day 12-13 subscription upsell
  4. User can navigate to a Session History screen showing paginated sessions with date, duration, completed/redirected outcome, method, and amount; history is loaded from SwiftData
**Plans:** 4 plans

Plans:
- [ ] 12-01: Plaid ACH Cloud Function — transferCreate Cloud Function (Node.js), POA acknowledgment UI in consequence confirmation, POA records in Firestore, ledger entry with ACH status tracking, sandbox verification
- [ ] 12-02: Full Settings screen — schedule CRUD nav, calendar toggle, accent color picker, appearance mode, manage subscription entry point, sign-out
- [ ] 12-03: Full notification implementation — all notification types wired (audit triggers, day 12-13 upsell, all session types), NotificationService completion
- [ ] 12-04: Session History screen — DATA-04 paginated history view, SwiftData FetchDescriptor with pagination, per-session detail (date, duration, outcome, method, amount)

### Phase 13: Community Tab
**Goal**: Users can see collective focus stats, view the live session status of opted-in friends, and invite friends via Universal Links; isInSession is written only by Cloud Function and never spoofable by client
**Depends on**: Phase 12
**Requirements**: COMM-01, COMM-02, COMM-03, COMM-04, COMM-05
**Success Criteria** (what must be TRUE):
  1. The Community tab shows aggregate stats (total hours focused, total redirected, active streaks, live member count) sourced from Firestore distributed counter rollup documents; stats update in real time while the tab is visible
  2. The friends layer lists opted-in connections by display name with a live binary session status (in session / not in session); status is sourced from Firestore and never written by the iOS client
  3. User can generate an invite link (tithe.app/invite/[token] via Universal Links); the recipient tapping the link creates a mutual pending connection request; both users see the accepted connection in the friends layer
  4. The Firestore real-time listener disconnects when the Community tab is backgrounded or left; no listener leak occurs across tab visits
  5. App Store review account has an active subscription, pre-seeded friend connections, and a Cloud Function keeping isInSession: true on a schedule — the community tab shows live data for reviewers
**Plans:** 5 plans

Plans:
- [ ] 13-01: Firestore schema + security rules — users/{uid} document, friendConnections subcollection, distributed counter shards (10 shards), rollup doc, field-level rule denying client writes to isInSession
- [ ] 13-02: Cloud Functions — onSessionStart/onSessionEnd (counter shard increment + isInSession write), 5-minute scheduled rollup aggregation, AASA file serving at /.well-known/apple-app-site-association
- [ ] 13-03: CommunityService — AsyncThrowingStream Firestore listeners for aggregate stats + friends, onTermination listener cleanup, ScenePhase.background disconnect
- [ ] 13-04: Community tab UI — aggregate stats view with live pulse visualization, friends layer list with binary status, invite link generation, mutual connection pending/accepted state machine
- [ ] 13-05: Universal Links + AASA — Associated Domains capability in Xcode, onContinueUserActivity handler, AASA validation via swcutil and Apple CDN validator, App Store review account setup

---

## Progress

**Execution Order (v2.0):**
Phases execute in dependency order: 8 → 9 → 10 → 11 → 12 → 13

| Phase | Milestone | Plans Complete | Status | Completed |
|-------|-----------|----------------|--------|-----------|
| 1. App Group Infrastructure | v1.0 | 2/2 | Complete | 2026-03-22 |
| 2. Session Data Persistence | v1.0 | 4/4 | Complete | 2026-04-01 |
| 3. Session Management Service | v1.0 | 3/3 | Complete | 2026-03-23 |
| 3.1 UI Design Audit & Polish | v1.0 | 4/4 | Complete | 2026-04-01 |
| 4. Focus Enforcement | v1.0 | 3/3 | Complete | 2026-04-01 |
| 5. Shield UI Branding | v1.0 | 1/1 | Complete | 2026-03-24 |
| 6. Consequence Execution | v1.0 | 3/3 | Complete | 2026-03-25 |
| 7. Ledger and Pre-launch Hardening | v1.0 | 2/2 | Complete | 2026-03-25 |
| 8. Auth + SwiftData Foundation | 4/4 | Complete   | 2026-04-02 | - |
| 9. StoreKit 2 Paywall | v2.0 | 0/3 | Not started | - |
| 10. Scheduled Sessions + Calendar | v2.0 | 0/4 | Not started | - |
| 11. Algorithm Audit + Onboarding Revision | v2.0 | 0/4 | Not started | - |
| 12. Plaid ACH + Settings + Notifications + Session History | v2.0 | 0/4 | Not started | - |
| 13. Community Tab | v2.0 | 0/5 | Not started | - |
