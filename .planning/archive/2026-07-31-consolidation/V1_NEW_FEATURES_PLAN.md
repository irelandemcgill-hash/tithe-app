# V1 New Features — Phases 8-11

**Created**: 2026-03-28
**Source**: Tithe_Decision_Log_v2.docx
**Priority**: Calendar → UserProfile → Audit → Paywall
**Persistence**: Codable + UserDefaults (no SwiftData migration)
**Firebase**: Configured

---

## Build Sequence

| Order | Phase | Goal | Key Files |
|-------|-------|------|-----------|
| Finish 3.1 | UI Polish | Session flow, spacing, accessibility | Existing screens |
| Phase 8 | Calendar Integration | Auto-block during confirmed events | CalendarService, CalendarEventProxy, SessionSource |
| Phase 9 | UserProfile Model | V2 community foundation + streak refactor | UserProfile, UserProfileStore, UserProfileSyncService |
| Phase 10 | Algorithm Audit | Guided social media audit + onboarding 3.5 | AlgorithmAuditView, AuditDashboardCard, 4 models |
| Phase 11 | StoreKit 2 Paywall | 14-day trial → $9.99/mo or $79.99/yr | SubscriptionService, PaywallView |

---

## Phase 8: Google Calendar Integration

**Goal**: Auto-block during confirmed calendar events. EventKit read-only, Settings-only permission.

### New Files
- `Models/CalendarEventProxy.swift` — Codable struct (eventID, title, startDate, endDate, status)
- `Services/CalendarService.swift` — EventKit permission, event scanning, BGAppRefreshTask (15min), foreground rescan

### Modified Files
- `Models/FocusSession.swift` — add `source: String` property
- `Models/SessionPhase.swift` — add `SessionSource` enum (.scheduled, .quickFocus, .calendar)
- `Services/SessionService.swift` — source param, priority lock (calendar defers to active session)
- `Screens/SettingsView.swift` — calendar toggle (ON → permission, denied → Settings.app deep link)
- `AppGroup.swift` — calendar keys
- `Info.plist` — NSCalendarsUsageDescription

### Risk Mitigations
- Session priority lock: calendar never overrides running session
- Only `event.status == .confirmed` triggers sessions
- Permission requested only in Settings, never onboarding
- Extension reads CalendarEventProxy from App Group (no EventKit in extensions)

---

## Phase 9: UserProfile Model (V2 Foundation)

**Goal**: Data-only model for community features. No social UI in V1.

### New Files
- `Models/UserProfile.swift` — Codable struct (id, displayName, joinDate, streaks, redirectCount, amountRedirected, V2 hooks)
- `Services/UserProfileStore.swift` — Codable + UserDefaults persistence
- `Services/UserProfileSyncService.swift` — Firestore mirror (users/{uid}/profile)

### Modified Files
- `Services/SessionService.swift` — streak events → UserProfileStore
- `Services/ConsequenceService.swift` — increment redirectCount + amountRedirected
- `Services/SessionStore.swift` — delegate streak calc to UserProfileStore
- `Screens/DashboardView.swift` — read stats from UserProfileStore
- `AppGroup.swift` — profile keys

### Critical Rule
Never derive currentStreak from session history at query time. Increment/decrement on lifecycle events. Streak never < 0.

---

## Phase 10: Algorithm Audit Tool

**Goal**: Guided audit → personalized action list for social media algorithm curation.

### New Files
- `Models/AlgorithmAudit.swift` — 4 Codable structs (AlgorithmAudit, PlatformAudit, AuditResponse, AuditCommitment)
- `Services/AlgorithmAuditStore.swift` — persistence + Firestore mirror
- `Screens/AlgorithmAuditView.swift` — multi-step question engine
- `Screens/Screen3_5_AuditEntry.swift` — onboarding entry point
- `Views/AuditDashboardCard.swift` — 24hr post-install + 30-day periodic

### Modified Files
- `Models/OnboardingState.swift` — add .auditEntry screen case
- `Screens/DashboardView.swift` — audit card
- `AppGroup.swift` — audit keys

### Question→Commitment Mapping
- Drained/Anxious → "Turn off Suggested Posts"
- Alignment ≤ 2 → "Reset interest topics"
- Boredom trigger → "Turn off badge notifications"
- "I want off" → "Add to Tithe block list"

---

## Phase 11: StoreKit 2 Paywall

**Goal**: 14-day Apple-native trial → hard wall.

### New Files
- `Services/SubscriptionService.swift` — entitlements, trial status, transaction listener
- `Screens/PaywallView.swift` — Day 1 + Day 12-13 + Day 15+ surfaces
- `Products.storekit` — local testing config

### Modified Files
- `Services/SessionService.swift` — entitlement gate before sessions
- `Screens/DashboardView.swift` — paywall state when trial expired
- `Services/NotificationService.swift` — Day 12-13 trial ending push
- `TitheApp.swift` — transaction listener on launch

### Paywall Surfaces
- **Day 1**: "Start My Free Trial" — defaults monthly, annual highlighted ("4 months free")
- **Day 12-13**: Annual upsell modal with dynamic trial stats
- **Day 15+**: Hard wall — "Your attention is still worth something." Both plans. "View my history" link.
