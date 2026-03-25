# Requirements: Tithe

**Defined:** 2026-03-22
**Core Value:** Users can start a focus session that blocks selected apps, with real financial or physical consequences for breaking focus early.

## v1 Requirements

Requirements for initial release. Each maps to roadmap phases.

### Infrastructure

- [x] **INFRA-01**: App Group shared state layer supports read/write from main app and both extensions
- [x] **INFRA-02**: Protected data availability guard prevents UserDefaults writes before device is unlocked after reboot
- [x] **INFRA-03**: Plaid access tokens stored in encrypted Keychain (kSecAttrAccessibleWhenUnlockedThisDeviceOnly)
- [x] **INFRA-04**: App Store review notes drafted explaining financial consequence mechanism prior to submission

### Session Data

- [x] **SESS-01**: Every focus session is recorded with start time, end time, duration, selected apps, and outcome (completed/early-exit)
- [x] **SESS-02**: Dashboard displays real streak count (consecutive days with at least one completed session)
- [x] **SESS-03**: Dashboard displays real total sessions and total focus hours (replacing mock data)
- [x] **SESS-04**: User can save a session preset (blocked apps + duration) for one-tap repeat
- [x] **SESS-05**: Session preferences from Screen6 (blocked apps, duration) persist across app launches

### Focus Enforcement

- [x] **FOCUS-01**: Selected apps are blocked for the session duration via ManagedSettingsStore
- [x] **FOCUS-02**: Branded Tithe shield screen appears when user opens a blocked app during a session
- [x] **FOCUS-03**: Shield displays brand-appropriate content (rotating quotes from existing CopyBank pool)
- [x] **FOCUS-04**: App detects when user ends a focus session before the timer completes (early exit)
- [ ] **FOCUS-05**: App detects revoked Screen Time / Family Controls permission and prompts re-authorization before session start
- [x] **FOCUS-06**: Shield uses defensive unknown-token fallback (generic branded shield when token mismatch occurs)

### Consequences

- [x] **CONS-01**: Early exit triggers savings redirect flow (Plaid transfer initiation, sandbox for v1)
- [x] **CONS-02**: Early exit triggers charity redirect flow (Every.org donation via Safari)
- [x] **CONS-03**: Early exit triggers fitness redirect flow (HealthKit goal prompt)
- [x] **CONS-04**: Consequence type matches user's selected tithe method from onboarding
- [x] **CONS-05**: Every triggered consequence is recorded with date, type, amount, and outcome
- [x] **CONS-06**: User can view consequence history (ledger of all tithes triggered)

### Session Lifecycle

- [x] **LIFE-01**: End-to-end session flow: select apps → set duration → start → block apps → timer → complete or early exit → consequence if early
- [x] **LIFE-02**: Session state survives app backgrounding and foregrounding
- [x] **LIFE-03**: Session completion triggers existing notification (NotificationService.fireSessionComplete)
- [x] **LIFE-04**: Natural session completion (timer reaches zero) removes shields and shows success state

### UI Design & Polish

- [x] **POLISH-01**: Every screen uses only Tithe Brand World color tokens (Court Green, Heritage Gold, Cream, Ink, Sage, Cognac, Parchment Border) — no system blue, no unthemed defaults
- [x] **POLISH-02**: All headlines use Cormorant Garamond, all body/interface text uses Inter — no SF Pro or system font leakage across any screen
- [x] **POLISH-03**: Active session screen displays time as large Cormorant Garamond typography — no circular countdown ring or circular progress indicator
- [x] **POLISH-04**: All 13 screens (7 onboarding + Dashboard + Settings + PresetsManagement + SessionSetup + ActiveSession + SessionComplete) pass visual audit against Brand World with consistent spacing, card styling, and interaction patterns

## v2 Requirements

Deferred to future release. Tracked but not in current roadmap.

### Session Enhancements

- **SESS-V2-01**: Live Activity / Dynamic Island showing remaining session time
- **SESS-V2-02**: Session scheduling (start a session at a future time)
- **SESS-V2-03**: Recurring session schedules (e.g., weekdays 9am-12pm)

### Consequence Enhancements

- **CONS-V2-01**: Plaid production transfers (Auth + Transfer products, requires separate Plaid application)
- **CONS-V2-02**: Configurable consequence escalation (amount increases with consecutive early exits)
- **CONS-V2-03**: Weekly/monthly tithe summary with totals

### Platform

- **PLAT-V2-01**: User authentication (server-side identity, multi-device sync)
- **PLAT-V2-02**: Widget showing current streak and next scheduled session
- **PLAT-V2-03**: Siri Shortcuts integration ("Start my focus session")

## Out of Scope

| Feature | Reason |
|---------|--------|
| iPad / landscape support | iPhone-only for v1, portrait lock |
| Android version | Native iOS first |
| Social features / leaderboards | Conflicts with private club brand aesthetic |
| Gamification badges | Anti-pattern for Tithe's brand (research confirmed) |
| In-app purchases / paywall | Free for v1, monetization TBD |
| Real-time chat / multiplayer | Solo focus tool |
| One Sec-style delay friction | Soft friction dilutes Tithe's hard consequence differentiator |
| SwiftData persistence | Documented bugs with extensions on iOS 17-26 (research confirmed) |

## Traceability

Which phases cover which requirements. Updated during roadmap creation.

| Requirement | Phase | Status |
|-------------|-------|--------|
| INFRA-01 | Phase 1 | Complete (2026-03-22) |
| INFRA-02 | Phase 1 | Complete (2026-03-22) |
| INFRA-03 | Phase 7 | Complete |
| INFRA-04 | Phase 7 | Complete |
| SESS-01 | Phase 2 | Complete |
| SESS-02 | Phase 2 | Complete |
| SESS-03 | Phase 2 | Complete |
| SESS-04 | Phase 2 | Complete |
| SESS-05 | Phase 2 | Complete |
| FOCUS-01 | Phase 4 | Complete |
| FOCUS-02 | Phase 5 | Complete |
| FOCUS-03 | Phase 5 | Complete |
| FOCUS-04 | Phase 4 | Complete |
| FOCUS-05 | Phase 4 | Pending |
| FOCUS-06 | Phase 5 | Complete |
| CONS-01 | Phase 6 | Complete |
| CONS-02 | Phase 6 | Complete |
| CONS-03 | Phase 6 | Complete |
| CONS-04 | Phase 6 | Complete |
| CONS-05 | Phase 6 | Complete |
| CONS-06 | Phase 7 | Complete |
| LIFE-01 | Phase 3 | Pending (needs session screens + wiring) |
| LIFE-02 | Phase 3 | Complete (2026-03-23) |
| LIFE-03 | Phase 3 | Complete (2026-03-23) |
| LIFE-04 | Phase 3 | Pending (needs session screens + wiring) |
| POLISH-01 | Phase 3.1 | Complete |
| POLISH-02 | Phase 3.1 | Complete |
| POLISH-03 | Phase 3.1 | Complete |
| POLISH-04 | Phase 3.1 | Complete |

**Coverage:**
- v1 requirements: 29 total
- Mapped to phases: 29
- Unmapped: 0

---
*Requirements defined: 2026-03-22*
*Last updated: 2026-03-23 after 03-01 completion (LIFE-02, LIFE-03 satisfied at service layer)*
