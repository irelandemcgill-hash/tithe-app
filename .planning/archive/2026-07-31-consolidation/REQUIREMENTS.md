# Requirements: Tithe

**Defined:** 2026-03-22 (v1.0), updated 2026-04-01 (v2.0)
**Core Value:** Users can start a focus session that blocks selected apps, with real financial or physical consequences for breaking focus early.

## v1.0 Requirements (COMPLETE)

All 29 v1.0 requirements shipped. See MILESTONES.md for details.

- [x] **INFRA-01**: App Group shared state layer — v1.0
- [x] **INFRA-02**: Protected data availability guard — v1.0
- [x] **INFRA-03**: Keychain storage for Plaid tokens — v1.0
- [x] **INFRA-04**: App Store review notes — v1.0
- [x] **SESS-01** through **SESS-05**: Session persistence, dashboard stats, presets — v1.0
- [x] **FOCUS-01** through **FOCUS-06**: Focus enforcement, shields, early exit detection — v1.0
- [x] **CONS-01** through **CONS-06**: Consequence execution + ledger — v1.0
- [x] **LIFE-01** through **LIFE-04**: Session lifecycle state machine — v1.0
- [x] **POLISH-01** through **POLISH-04**: UI design audit — v1.0

## v2.0 Requirements

Requirements for Full V1 Product release. Each maps to roadmap phases.

### Authentication

- [x] **AUTH-01**: User can sign in with Apple and a UserProfile is created in SwiftData + mirrored to Firestore
- [x] **AUTH-02**: User can sign in with email and password as secondary auth method
- [x] **AUTH-03**: Auth state persists across app launches — authenticated users skip sign-in
- [x] **AUTH-04**: Unauthenticated users are routed to sign-in screen before accessing the app

### Data Layer

- [x] **DATA-01**: SwiftData schema defines UserProfile, FocusSchedule, AlgorithmAudit, PlatformAudit, AuditResponse, and AuditCommitment models
- [x] **DATA-02**: UserProfile onboarding data migrates from App Group UserDefaults to SwiftData in Phase 8 (sentinel guard + dual-read fallback); FocusSession/preset/consequence migration deferred to Phase 12
- [x] **DATA-03**: Extensions continue using App Group UserDefaults only (no SwiftData in extensions)
- [x] **DATA-04**: User can view paginated session history with per-session details (date, duration, completed/redirected, method, amount)

### Scheduled Sessions

- [ ] **SCHED-01**: User can create a focus schedule with day of week, start time, end time, and app list
- [ ] **SCHED-02**: Each schedule can have its own redirect method and amount
- [ ] **SCHED-03**: Scheduled sessions auto-activate via DeviceActivitySchedule at the configured time
- [ ] **SCHED-04**: User can start a Quick Focus (ad-hoc session with scroll wheel duration picker)

### Calendar Integration

- [ ] **CAL-01**: User can opt in to calendar integration via Settings toggle (EventKit permission requested on toggle)
- [ ] **CAL-02**: Confirmed calendar events auto-trigger focus sessions using CalendarEventProxy via App Group
- [ ] **CAL-03**: Calendar-triggered sessions defer to active sessions (never override a running session)
- [ ] **CAL-04**: BGAppRefreshTask rescans calendar every 15 minutes with foreground rescan fallback

### Algorithm Audit [DEFERRED — post-launch]

- [ ] **AUDIT-01**: Onboarding screen 3.5 presents 4 audit questions per platform (skippable)
- [ ] **AUDIT-02**: Audit responses generate AuditCommitment records with platform-specific actions
- [ ] **AUDIT-03**: Periodic check-in triggers at 30-day intervals and on behaviour triggers (new platform, redirect rate increase)
- [ ] **AUDIT-04**: Prior commitments shown at start of each check-in for mark-complete or skip
- [ ] **AUDIT-05**: Audit data mirrors to Firestore (survives reinstall)

### Monetization

- [x] **PAY-01**: StoreKit 2 paywall with 14-day free trial, monthly ($9.99) and annual ($79.99) plans
- [x] **PAY-02**: Annual plan highlighted as recommended with "4 months free" framing
- [x] **PAY-03**: Post-trial hard wall prevents new sessions (history remains viewable)
- [x] **PAY-04**: Day 12-13 upsell surfaces push notification + in-app modal with dynamic trial stats

### Community

- [x] **COMM-01**: Aggregate layer shows collective stats (total hours focused, total redirected, active streaks, live member count)
- [x] **COMM-02**: Friends layer shows opted-in connections by display name with live session status
- [x] **COMM-03**: Invite link (Universal Links + AASA) generates mutual connection request
- [x] **COMM-04**: isInSession written by Cloud Function only (Firestore security rules deny client writes)
- [x] **COMM-05**: Firestore real-time listener active only while Community tab visible

### Onboarding Revision [DEFERRED — post-launch]

- [ ] **ONBD-01**: Onboarding revised to 6 screens + screen 3.5 with locked copy
- [ ] **ONBD-02**: Screen 1 has two beats: animated logo reveal, then tagline + "Tithe makes sure you do too."
- [ ] **ONBD-03**: All onboarding state persisted to SwiftData UserProfile on completion

### Settings + Notifications + Plaid

- [x] **SETT-01**: Settings includes schedule management (CRUD), calendar toggle, accent color picker, appearance mode
- [x] **SETT-02**: Full notification implementation including audit triggers, day 12-13 upsell, and all session types
- [x] **SETT-03**: Plaid ACH Transfer Cloud Function fires on savings redirect confirmation

## Future Requirements (v3.0+)

- **SOCL-01**: Full social graph with activity feed — V2 social feature
- **SOCL-02**: Username search / contacts import for friends
- **SOCL-03**: Friends activity feed / session history visible to others
- **AUDIT-V3-01**: Audit response history / before-after change tracking
- **PLAT-01**: iPad / landscape support
- **PLAT-02**: Android version
- **PLAT-03**: Apple Watch companion
- **PLAT-04**: Home Screen widget
- **PLAT-05**: Siri Shortcuts integration
- **AI-01**: AI-powered session recommendations
- **MULTI-01**: Multiplayer / group focus sessions
- **FIT-01**: Fitbit / Garmin / third-party wearable support
- **INV-01**: Investment account integration (securities regulation)

## Out of Scope

| Feature | Reason |
|---------|--------|
| iPad / landscape support | iPhone-only, portrait lock |
| Android version | Native iOS first |
| Investment account integration | Securities regulation, indefinitely deferred |
| Real-time chat / multiplayer | Solo focus tool, V2 |
| Gamification badges | Anti-pattern for private club brand |
| SwiftData in extensions | 6MB extension memory cap — OOM kills with no crash log |
| Firebase Dynamic Links | Shut down August 25, 2025 — using Universal Links instead |
| RevenueCat | Overkill for 2 SKUs; StoreKit 2 native is sufficient |
| Firebase SDK 12.x | Requires Swift 6 / Xcode 16.2+ — pin to 11.x |

## Traceability

Updated 2026-04-01 during v2.0 roadmap creation.

| Requirement | Phase | Status |
|-------------|-------|--------|
| AUTH-01 | Phase 8 | Complete |
| AUTH-02 | Phase 8 | Complete |
| AUTH-03 | Phase 8 | Complete |
| AUTH-04 | Phase 8 | Complete |
| DATA-01 | Phase 8 | Complete |
| DATA-02 | Phase 8 | Complete |
| DATA-03 | Phase 8 | Complete |
| DATA-04 | Phase 12 | Complete |
| SCHED-01 | Phase 10 | Pending |
| SCHED-02 | Phase 10 | Pending |
| SCHED-03 | Phase 10 | Pending |
| SCHED-04 | Phase 10 | Pending |
| CAL-01 | Phase 10 | Pending |
| CAL-02 | Phase 10 | Pending |
| CAL-03 | Phase 10 | Pending |
| CAL-04 | Phase 10 | Pending |
| AUDIT-01 | Phase 11 | Pending |
| AUDIT-02 | Phase 11 | Pending |
| AUDIT-03 | Phase 11 | Pending |
| AUDIT-04 | Phase 11 | Pending |
| AUDIT-05 | Phase 11 | Pending |
| PAY-01 | Phase 9 | Complete |
| PAY-02 | Phase 9 | Complete |
| PAY-03 | Phase 9 | Complete |
| PAY-04 | Phase 9 | Complete |
| COMM-01 | Phase 13 | Complete |
| COMM-02 | Phase 13 | Complete |
| COMM-03 | Phase 13 | Complete |
| COMM-04 | Phase 13 | Complete |
| COMM-05 | Phase 13 | Complete |
| ONBD-01 | Phase 11 | Pending |
| ONBD-02 | Phase 11 | Pending |
| ONBD-03 | Phase 11 | Pending |
| SETT-01 | Phase 12 | Complete |
| SETT-02 | Phase 12 | Complete |
| SETT-03 | Phase 12 | Complete |

**Coverage:**
- v2.0 requirements: 36 total
- Mapped to phases: 36
- Unmapped: 0

---
*Requirements defined: 2026-03-22 (v1.0)*
*Last updated: 2026-04-01 — v2.0 traceability complete (phases 8-13)*
