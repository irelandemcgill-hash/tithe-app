# Roadmap: Tithe

## Overview

Tithe already has its brand, onboarding, and UI scaffolding. This milestone delivers the working product: real app blocking during focus sessions, genuine consequences on early exit, and the durable data layer that makes sessions and tithes matter over time. The build order follows a strict dependency chain — shared infrastructure first, then persistence, then the session state machine, then the extensions that enforce focus, then the consequence flows that execute when users break. Pre-launch hardening (Keychain migration, App Store review notes) closes the milestone.

## Phases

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

## Phase Details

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

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 3 → 4 → 5 → 6 → 7
Note: Phase 5 (Shield UI Branding) depends only on Phase 1 and can run in parallel with Phases 2-4 if desired.

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. App Group Infrastructure | 2/2 | Complete | 2026-03-22 |
| 2. Session Data Persistence | 4/4 | Complete | 2026-04-01 |
| 3. Session Management Service | 3/3 | Complete | 2026-03-23 |
| 3.1 UI Design Audit & Polish | 4/4 | Complete | 2026-04-01 |
| 4. Focus Enforcement | 3/3 | Complete | 2026-04-01 |
| 5. Shield UI Branding | 1/1 | Complete   | 2026-03-24 |
| 6. Consequence Execution | 3/3 | Complete   | 2026-03-25 |
| 7. Ledger and Pre-launch Hardening | 2/2 | Complete   | 2026-03-25 |
