# Feature Landscape

**Domain:** iOS Focus / App Blocking with financial consequences
**Researched:** 2026-04-01 (updated for v2.0 milestone)
**Scope note:** Section 1 covers v1.0 features (already validated). Section 2 covers v2.0 new features — the focus of this research update.

---

## Section 1: V1.0 Feature Landscape (Reference)

### Table Stakes

Features users expect. Missing = product feels incomplete or untrustworthy.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Real app blocking | Core promise of any focus tool — users leave if blocking can be bypassed | High | Requires Family Controls entitlement. APPROVED 2026-03-31. |
| Session timer with visual indicator | Users need to see how much time remains. All competitors have a countdown ring or progress bar. | Low | Exists as countdown ring in DashboardView. |
| Saved session preferences | Users expect their blocked apps and duration to persist between sessions | Low | Implemented as session presets. |
| Session history (streaks, totals) | Users expect to see their progress over time. Missing history = no retention signal | Low-Med | Real persistence shipped in v1.0. |
| Consequence enforcement on early exit | The core differentiator is the consequence — but consequence must actually fire | High | Two-gate exit flow + tithe methods wired end-to-end. |
| Notifications | Session start, session end, re-engagement reminders | Low | Scaffold implemented. Full implementation is v2.0 scope. |
| Blocking cannot be trivially bypassed | Users choose focus apps over iOS Screen Time because they want something harder to cheat | Med | Two-gate exit (shield + hold-to-confirm) is the mechanism. |
| Quick session start | Users expect to start a focus session in one or two taps from the main screen | Low | Dashboard start flow exists. |

### Differentiators (V1)

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Financial / physical consequence for early exit | No other focus app does this. Tithe's core identity. | High | Implemented: Plaid mock, Every.org, HealthKit. |
| Heritage luxury aesthetic | Competitors feel clinical (Opal) or playful (Forest). Tithe's private-club tone is a real gap. | Low | TitheDesignSystem in place. |
| Tithe method choice (savings / charity / fitness) | Different emotional weight for different users. Charity path has no direct competitor. | Med | Three methods implemented. |
| Session presets (saved configurations) | Power users want one-tap start with their preferred apps and duration | Low-Med | Implemented with preset management. |
| Tithe history (consequence ledger) | A log of what was donated, saved, or earned — makes the consequence feel real and cumulative | Med | LedgerView implemented. |

---

## Section 2: V2.0 New Features

### 2.1 Sign in with Apple + Firebase Auth

#### Table Stakes

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Sign in with Apple button | App Store rejects apps with third-party auth that omit SiWA; users expect Apple-first on iOS | Low UI, Medium integration | Apple Developer Program enrollment required; SiWA capability added in Xcode |
| SHA256 nonce generation | Apple's OAuth flow requires a hashed nonce; Firebase validates the unhashed version | Low | CryptoKit handles this; standard implementation pattern |
| Auth state persistence across launches | Users expect to stay logged in | Low | `Auth.auth().addStateDidChangeListener()` handles this |
| Handle private relay emails | Apple lets users hide real email (`privaterelay.appleid.com`); app must not break on these | Low | Never assume email format; store as-is |
| Apple credential state check on cold launch | Apple ID can be revoked; `credentialState(forUserID:)` detects this | Low-Medium | Handle `.revoked` and `.notFound` states gracefully |
| UserProfile creation on first sign-in | Firestore document must be initialized on account creation | Medium | Idempotent write — check for existence before creating; use transaction if needed |

#### Differentiators

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Email/password as secondary option | Users who want web access later; Firebase already supports it | Low | Secondary to SiWA; present as "other options" not primary |

#### Anti-Features

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| Sign in with Google | App Store requires SiWA when Google is offered; adds Google dependency | SiWA + email/password only |
| Phone number auth | SMS cost, international complexity, wrong audience | Not needed |
| Username/password only without SiWA | App Store guideline violation if app qualifies for SiWA requirement | Always include SiWA |
| Anonymous auth with later upgrade | Adds state machine complexity; current users have no data to migrate | Start with auth required after onboarding |

#### Dependencies on Existing Codebase

- `TODO: real user ID` in PlaidLinkView resolves with auth UID
- Keychain storage for Plaid tokens (already exists) keyed by user ID
- Community tab is a hard blocker — cannot build without verified UID in Firestore
- SwiftData `UserProfile` model (being added this milestone) stores UID as primary key

**Complexity:** Medium. Integration is well-documented. Complexity is in the launch-state machine (new user vs returning user, pre-auth onboarding data preservation) and gating downstream features.

---

### 2.2 StoreKit 2 Paywall — $9.99/mo, $79.99/yr, 14-Day Trial

#### Table Stakes

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Free trial prominently displayed | Users won't subscribe without trying; 14-day trial configured in App Store Connect, surfaced automatically by StoreKit | Low | Trial badge renders automatically in `SubscriptionStoreView` |
| Annual plan with savings callout | Standard iOS subscription pattern; annual highlighted as best value | Low | "Save X%" badge expected; pre-select annual |
| Restore purchases button | App Store requirement; users expect it in paywall and Settings | Low | `Transaction.currentEntitlements` handles entitlement state |
| Transaction verification | Must not grant access on unverified purchases | Low | `VerificationResult` wraps every StoreKit 2 transaction |
| `Transaction.updates` listener on app launch | Handles renewals, cancellations, billing retries that occur outside the app | Medium | Must be registered at app start, not just at purchase time |
| Paywall dismissal without purchase | Locking paywall causes App Store rejection | Low | Clear close/dismiss action required |

#### Differentiators

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| `SubscriptionStoreView` native UI | Matches iOS native feel; minimal custom work; available iOS 17+ | Low | Single parameter: subscription group ID |
| Annual plan as default selection | Increases annual conversion rate; best LTV signal | Low | Pre-select annual, monthly listed below |
| Contextual paywall (not on cold launch) | Heritage brand does not hard-gate on first open; feels premium | Low | Present after onboarding or when accessing a gated feature |

#### Anti-Features

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| RevenueCat or similar SDK | Adds external dependency and cost for a two-product paywall that StoreKit 2 handles natively | Direct StoreKit 2 |
| Lifetime purchase option | Complicates business model; odd fit for a recurring-consequence app | Monthly + Annual only |
| Aggressive upsell during sessions | Breaks the focus experience; brand violation | Present paywall only at natural entry points |
| Server-side entitlement validation for basic access | Overkill for V1; adds latency | `Transaction.currentEntitlements` is sufficient; revisit if fraud detected post-launch |
| Free tier with full feature access | Undermines monetization; scheduled sessions and community are natural premium gates | Use feature gates at session scheduling and community entry |

#### Dependencies on Existing Codebase

- Auth should be in place before tying subscription state to user identity in Firestore (optional for V1 StoreKit-only entitlement check)
- `SettingsView` needs "Manage Subscription" entry linking to system subscription management (`showManageSubscriptions` environment action)
- Feature gating decision: scheduled sessions and community tab are candidates for premium-only — not yet locked in PROJECT.md

**Complexity:** Low-Medium. StoreKit 2 is the most mature area in this milestone. `SubscriptionStoreView` reduces UI work to near-trivial. Main complexity is the `Transaction.updates` listener architecture and StoreKit configuration file setup for local testing.

---

### 2.3 SwiftData Migration (UserProfile, Session, FocusSchedule, AlgorithmAudit)

#### Table Stakes

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Preserve existing session data during migration | Users expect nothing to be lost during app update | Medium | One-time migration from UserDefaults on first launch post-update; delete UserDefaults keys after migration |
| UserProfile model with Firebase UID | Required for community features and multi-device; UID is the primary key | Low | Simple flat model; no complex relationships needed at V1 |
| Session history queryable by date range | Session history screen requires date-range filtering | Low | SwiftData `#Predicate` handles this natively |
| Versioned schema from day one | App will iterate post-launch; schema changes without versioning cause data loss | Medium | Use `VersionedSchema` + `SchemaMigrationPlan` from initial schema definition |

#### Anti-Features

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| SwiftData in extensions | Extensions have 6MB memory cap; SwiftData crashes DeviceActivityMonitor and ShieldAction extensions | App Group UserDefaults for extension-shared state only; SwiftData for main app only |
| Bidirectional UserDefaults + SwiftData sync | Two sources of truth create race conditions | One-time migration, then UserDefaults keys deleted for migrated data |
| Deep object relationship graphs | SwiftData relationship handling has known iOS 17 bugs; `@ModelActor` required for concurrent writes | Keep models flat; use arrays and optionals |
| Assigning relationship properties in initializers | SwiftData inserts object first, then resolves context; initializer relationships break | Assign after insertion |

#### Dependencies on Existing Codebase

- App Group UserDefaults for `isInSession` and extension-shared flags must NOT be migrated — extensions require UserDefaults
- Existing `SessionData` struct in UserDefaults is the migration source for SwiftData `Session` model
- `FocusPreset` persistence can migrate from UserDefaults to a SwiftData `FocusPreset` model

**Complexity:** Medium. The framework is clean but iOS 17 SwiftData has documented edge cases. Flat models and no initializer-assigned relationships avoid most issues. The migration one-shot is straightforward once the pattern is established.

---

### 2.4 Scheduled Focus Windows + Quick Focus

#### Table Stakes

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Per-day-of-week recurring schedule | Users expect "every Monday 9–11am" style scheduling | Medium | `FocusSchedule` SwiftData model: day of week + start time + duration + app selection |
| Local notification as session reminder | Users expect a notification to trigger awareness of scheduled session | Low | `UNCalendarNotificationTrigger` with `repeats: true`; tap to open and start |
| Quick Focus scroll-wheel duration picker | Ad-hoc sessions without preset selection; fast to initiate | Low | `Picker` with `WheelPickerStyle` or custom scroll; initiates session directly |
| Scheduled session defers to active session | Never interrupt a running session; calendar/scheduled events are advisory | Low-Medium | `SessionSource` priority logic in session state machine |
| Per-schedule app selection | Different schedule blocks may need different blocked app sets | Medium | Each `FocusSchedule` stores its own `FamilyActivitySelection` serialized to Data |

#### Differentiators

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| "Protected time" framing | Not "scheduled block" — "protected time"; brand-consistent language | Low | Copy decision only |
| Next scheduled session shown on dashboard | Visual reinforcement of upcoming commitment; countdown to "next protected window" | Medium | Dashboard queries `FocusSchedule` for next upcoming window |

#### Anti-Features

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| Background session auto-start without user action | iOS does not allow autonomous background session start; also removes user agency | Notification taps to open app; user confirms start |
| Siri Shortcuts / App Intents | V2 scope per PROJECT.md | Not this milestone |
| Auto-resolving schedule overlaps | Complex edge case for V1 | Validate and surface warning; require user to resolve manually |

#### Dependencies on Existing Codebase

- Session state machine needs a `SessionSource` enum (`.manual`, `.preset`, `.scheduled`, `.calendar`) — add this parameter to session start
- `NotificationService` scaffold already exists; full implementation of schedule reminders goes here
- `FamilyActivityPicker` already used in onboarding; scheduled sessions reuse same component for per-schedule app selection

**Complexity:** Medium. Schedule data model and notification setup are low-complexity individually. Complexity accumulates in the UX for managing multiple schedules, per-schedule `FamilyActivitySelection` serialization, and the `SessionSource` priority logic integration with the existing state machine.

---

### 2.5 EventKit Calendar Integration (Read-Only, Settings Opt-In)

#### Table Stakes

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Permission request with clear explanation | `NSCalendarsUsageDescription` required; users expect to understand why access helps | Low | Request only when user enables the toggle in Settings; use `.fullAccess` on iOS 17+ |
| Google Calendar surfaced without Google API | Users with Google Calendar synced to iOS Calendar get it automatically via EventKit | Low | EventKit reads all iOS-synced calendars including Google; no Google API needed |
| Graceful degradation on permission denial | Calendar is an optional enhancement; app must function fully without it | Low | Disable calendar features, show Settings deep-link to re-enable |
| EKEventStore wrapped in ObservableObject | `EKEvent` objects do not trigger SwiftUI view updates | Medium | `CalendarService: ObservableObject` with `@Published var upcomingEvents: [EKEvent]`; register for `EKEventStore.changedNotification` |

#### Differentiators

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Auto-suggest sessions from free calendar blocks | "You have a 90-minute block free at 2pm — start a focus session?" | Medium | Parse `EKEvent` durations; identify unscheduled windows; surface as suggestion card |
| Calendar event title as session label pre-fill | Reduce friction; session auto-labeled from the meeting block it follows | Low | Optional; user can override |

#### Anti-Features

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| Google Calendar API directly | Unnecessary; EventKit handles the use case without additional OAuth + Google dependency | EventKit reading system-synced calendars only |
| Write or create calendar events | Scope creep; focus app reads intent, does not manage calendars | Read-only; never write |
| Calendar as required onboarding permission | Permission fatigue; calendar should be an opt-in enhancement | Settings toggle only; never in onboarding flow |
| Contacts-adjacent calendar features | Never request contacts to "find team calendars" | Strict read-only event data within EventKit |

#### Technical Note

EKEvents do not trigger SwiftUI view updates. The `CalendarService` must be an `ObservableObject` that manually fetches and publishes events. `EKEventStore.changedNotification` is coarse — it signals "something changed, refetch everything." Design for a full refetch of the relevant date window, not incremental updates.

#### Dependencies on Existing Codebase

- `FocusSchedule` SwiftData model is the natural recipient of calendar-sourced session suggestions
- `SessionSource.calendar` case needed for the decision-log rule: calendar sessions defer to active sessions
- SettingsView calendar opt-in toggle feeds `CalendarService.isEnabled`; toggle must be guarded behind auth

**Complexity:** Low-Medium. Framework integration is straightforward. Nuance is in the EKEventStore-to-SwiftUI bridging ceremony and the `SessionSource` priority integration.

---

### 2.6 Algorithm Audit Tool

#### Table Stakes

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Per-platform question set | Users expect questions specific to Instagram vs TikTok vs LinkedIn; generic questions feel lazy | Medium | 4 questions per platform; platform list derived from consequence method selection in onboarding |
| Commitment generator output | Users expect a personalized output from their audit responses; generic text feels like a dead end | Medium | Template-based commitment string assembled from answer combinations; not AI-generated for V1 |
| Onboarding placement at Screen 3.5 | Audit belongs early — before first session — to frame the stakes; framing effect on consequence motivation | Low | Screen insertion between existing Screen 3 and Screen 4; all subsequent screens renumber |
| 30-day periodic check-in notification | Users expect re-engagement with a tool they set up in onboarding | Low-Medium | `UNCalendarNotificationTrigger` at +30 days from audit completion; in-app prompt on next open |

#### Differentiators

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Behavioral trigger check-in | Check-in triggered by usage anomalies (e.g., 3 consecutive early exits) in addition to calendar schedule | Medium | Requires session data analysis; monitor `earlyExitCount` in `AlgorithmAudit` model |
| "Audit your algorithm, not yourself" framing | Shifts blame to platform design, not user willpower; brand-consistent, clinically supported framing | Low | Copy decision with significant retention impact |
| Audit summary card on dashboard | Reminds users why they're here; "Your relationship with TikTok: Compulsive scroll pattern detected" | Medium | Dashboard reads latest `AlgorithmAudit` record |

#### Anti-Features

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| Audit response history / before-after tracking | Explicitly V2 per PROJECT.md; adds UI complexity and storage needs | Store only latest audit per platform |
| Screen Time API data pull for usage stats | API is restricted to Screen Time app; third-party access is not available | User self-reports via structured questions |
| More than 4 questions per platform | Onboarding drop-off increases sharply with length; brand is unhurried, not clinical | Hard cap at 4 questions per platform |
| AI-generated commitment text | V2 scope; adds API dependency; template approach sufficient for V1 | Template-based string interpolation |

#### Dependencies on Existing Codebase

- `AlgorithmAudit` SwiftData model (being added this milestone) stores latest audit per platform
- Onboarding screen numbering shifts: current Screens 4-7 become Screens 5-8 after Screen 3.5 insertion — all navigation references must be updated in one pass
- Notification service needs an `.auditReminder` notification type added alongside existing types
- Session `earlyExitCount` metric (or equivalent) needed in SwiftData `Session` model for behavioral trigger detection

**Complexity:** Medium. Form/questionnaire mechanics are low-complexity. Non-trivial parts: commitment generator template system, behavioral trigger detection across session history, and the onboarding renumbering cascade (do this in a single coordinated pass to avoid reference drift).

---

### 2.7 Community Tab

#### Table Stakes

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Aggregate anonymous stats | Social proof without privacy compromise; "X people protecting their attention right now" | Medium | Firestore distributed counters for `activeSessionCount`; direct field increments do not scale past ~1 write/sec per document |
| Live session status for connected friends | Users expect to see if friends are in a session (not what they're blocking) | Medium | Firestore real-time listener on friend documents' `isInSession` field |
| Invite link generation | Share sheet with a deep link to connect with the inviter | Medium | `tithe://connect?inviter=UID` universal link; inviter UID encoded in URL |
| Mutual connection model | Both users must accept before either sees the other's status | Medium | Firestore `connections` subcollection with `pending` / `accepted` states; two writes required |
| `isInSession` written by Cloud Function only | Anti-spoof guarantee: client cannot fake being in session | Medium | Decision Log item; Cloud Function writes on session start/end events from app |

#### Differentiators

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| "Collective hours protected today" as primary stat | Aggregate stat as shared ritual, not leaderboard; community effort framing | Low | Copy decision with brand alignment |
| Live pulse visualization | Ambient visual keyed to `activeSessionCount` — simple waveform or dot animation | Medium | Subtle animation; not a real-time ticker |
| Strict privacy: binary status only | Friends see "in session" or "available" — no duration, no app list, no consequence method, no history | Low | Data model decision enforced at Firestore security rules level |

#### Anti-Features

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| Activity feed ("Jordan completed a 2hr session") | V2 per PROJECT.md; feeds require content moderation architecture | Aggregate + binary status only |
| Username search / contacts import | V2 per PROJECT.md; privacy risk, significant infrastructure | Invite link mutual connection only |
| Session history visible to friends | V2 per PROJECT.md; privacy trust must be established before exposing history | Binary status only |
| Leaderboard / rankings | Competitive framing contradicts "higher self" brand voice; creates a different kind of compulsion | Collective aggregate only; no individual rankings |
| Full social graph / follow system | V2 per PROJECT.md | Mutual connection via invite only |
| Client writing `isInSession` | Security anti-pattern; can be spoofed | Cloud Function writes only |

#### Technical Architecture Notes

- Distributed counters: use Firestore distributed counter pattern (multiple shard documents, aggregate query) for `activeSessionCount`. Do not use a single document field — it will throttle under concurrent writes at even modest scale.
- Real-time listeners on friend `isInSession` fields: efficient at V1 scale (users have few connections). One listener per friend document is acceptable.
- Firebase Dynamic Links are deprecated; use standard universal links or custom URL scheme for invite links.
- Firestore security rules must enforce: users can only read their own document and documents of accepted connections.

#### Dependencies on Existing Codebase

- Auth is a hard prerequisite — community tab cannot render without a verified UID
- Session state machine `sessionDidStart` and `sessionDidEnd` events must trigger the Cloud Function that writes `isInSession` and updates distributed counters
- `tithe://` URL scheme already exists; needs a `connect` path handler added to the deep link router
- Cloud Functions project already deployed (Firebase Blaze plan); add community functions to same project

**Complexity:** High. Not technically exotic, but has the highest number of moving parts: Firestore data model design, distributed counters, Cloud Functions for anti-spoof writes, real-time Firestore listeners, invite link generation and handling, mutual connection state machine (pending/accepted), and the aggregate stats layer. Auth is a hard prerequisite. Build last in the milestone sequence.

---

### 2.8 Plaid ACH Transfer Cloud Function

#### Table Stakes

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Server-side `public_token` → `access_token` exchange | Plaid requires this exchange server-side; cannot be done on-device without exposing secret key | Medium | Firebase Cloud Function (Node.js/Express); already planned and Firebase Blaze plan active |
| Sandbox mode for TestFlight / App Store review | Review builds must use sandbox Plaid credentials | Low | Dual-mode pattern already exists in codebase; Cloud Function mirrors with environment variable |
| ACH transfer initiation on confirmed early exit | Consequence fires; Cloud Function calls Plaid Transfer API with stored access token | Medium | Transfer amount set at method setup; not calculated from session duration |
| Error handling and graceful failure | Bank rejection, insufficient funds, Plaid API errors must not crash the app | Medium | Cloud Function returns structured error codes; app surfaces "transfer pending" or "transfer failed" state to ledger |
| Transfer logged to consequence ledger | Accountability loop requires a visible record | Low | Ledger already exists; add `.achTransfer` entry type with status (pending/completed/failed) |

#### Differentiators

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| $0.30 fee absorbed without disclosure at exit | Decision Log: disclosing fee at the redirect moment undercuts the consequence weight | Low | Implementation decision; fee is part of operating cost |

#### Anti-Features

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| Any Plaid API calls from the iOS client | Security violation; secret key would be on-device | All Plaid API calls through Cloud Functions only |
| Transfer triggered at session start (pre-authorization) | Confusing UX, legal risk, Plaid does not support this pattern for ACH | Transfer only on confirmed early exit |
| Transfer amount calculated from elapsed session fraction | Complex math, confusing user experience | Fixed amount set during consequence method setup |
| Polling the Cloud Function for transfer status | Inefficient; use Plaid webhooks or Firestore status document | Write transfer status to Firestore; app listens via real-time listener |

#### Dependencies on Existing Codebase

- Plaid Link integration and Keychain token storage already exist (sandbox, mock/live dual-mode)
- Auth UID is needed to look up the stored Plaid access token in Firestore — auth is a prerequisite for live production transfers
- Existing Cloud Functions project (Firebase Blaze); ACH function deployed alongside `isInSession` community function
- `LedgerView` and consequence ledger data model need an `.achTransfer` entry type with status tracking

**Complexity:** Medium-High. The Cloud Function code itself is approximately 100 lines. The overall complexity comes from: the Plaid production access application process (outside codebase, runs in parallel), OAuth redirect handling for major banks (Chase, Wells Fargo require OAuth), and webhook integration for transfer status. For TestFlight and App Store review, sandbox credentials are sufficient and well-understood.

---

## Feature Dependencies

```
Sign in with Apple + Firebase Auth
    → SwiftData UserProfile model (needs UID as primary key)
    → Community tab (hard prerequisite — cannot build without verified UID)
    → Plaid ACH live production transfers (UID needed to look up stored access token)
    → StoreKit subscription linked to user identity in Firestore (optional for V1)

SwiftData schema (UserProfile, Session, FocusSchedule, AlgorithmAudit)
    → Session history screen with analytics
    → Algorithm Audit periodic check-ins (reads AlgorithmAudit model)
    → Scheduled Focus Windows (FocusSchedule model)
    → Community tab aggregate stats (reads session count from SwiftData)

Scheduled Focus Windows (FocusSchedule model)
    → EventKit calendar integration (FocusSchedule + CalendarService interact via SessionSource)
    → NotificationService full implementation (schedule reminder notifications)

Algorithm Audit Tool (AlgorithmAudit model)
    → Onboarding screen renumbering (cascade update — do once, in a single pass)
    → Notification service audit reminder type

StoreKit 2 paywall
    → Feature gating decisions (scheduled sessions and community as premium candidates)
    → Auth (optional for V1 — entitlement can be checked locally without Firestore)

Community tab
    → Auth (hard prerequisite)
    → Cloud Functions (isInSession anti-spoof writes, distributed counter updates)
    → SwiftData UserProfile (UID for Firestore user document)
    → Session state machine sessionDidStart / sessionDidEnd events

Plaid ACH Transfer Cloud Function
    → Auth (for production; sandbox does not require auth)
    → Existing Plaid Link + Keychain infrastructure
    → LedgerView entry type for ACH transfer status
```

---

## MVP Recommendation (Build Sequence)

**Step 1 — Auth + SwiftData schema**
Unblocks everything. Auth resolves the `TODO: real user ID` in Plaid. SwiftData schema must be versioned from day one.

**Step 2 — StoreKit 2 paywall**
Independent of community. Feature gating can be applied incrementally as features are added. Needed for App Store submission. `SubscriptionStoreView` keeps this fast.

**Step 3 — SwiftData migration + Session history screen**
Migrates existing `SessionData` from UserDefaults. Session history screen is straightforward once the model exists.

**Step 4 — Scheduled focus windows + Quick Focus + EventKit**
Depends on `FocusSchedule` model from Step 3. NotificationService full implementation goes here. EventKit integration is additive.

**Step 5 — Algorithm Audit Tool + Onboarding revision**
Depends on `AlgorithmAudit` model. Onboarding renumbering is a cascade — do this in a single coordinated pass. Screen 3.5 insertion updates all navigation references.

**Step 6 — Plaid ACH Transfer Cloud Function**
Sandbox works independently of auth. Production path requires auth (Step 1) and Plaid production access approval (parallel process).

**Step 7 — Community tab**
Most moving parts. Requires auth, Cloud Functions, Firestore data model, distributed counters, real-time listeners, invite link handling, and mutual connection state machine. Build last to avoid blocking other features while it is in progress.

**Defer to V2:** Friends activity feed, audit response history, leaderboard, group sessions, Apple Watch, Live Activities, Siri Shortcuts — all explicitly out of scope per PROJECT.md.

---

## Confidence Assessment

| Area | Confidence | Basis |
|------|------------|-------|
| Sign in with Apple + Firebase Auth | HIGH | Firebase official docs (updated March 2026); established pattern |
| StoreKit 2 paywall | HIGH | Apple official docs + multiple verified implementation guides |
| EventKit calendar integration | HIGH | Apple official docs; behavior on SwiftUI bridging verified by community |
| SwiftData migration patterns | HIGH | Official docs + real-world case studies (Dimillian, AzamSharp 2025) |
| Scheduled sessions + notifications | HIGH | UserNotifications framework is stable and well-documented |
| Algorithm Audit UX patterns | MEDIUM | Digital wellbeing literature + iOS app pattern analysis; no direct competitor does this format |
| Community tab Firestore architecture | MEDIUM | Firebase patterns well-documented; distributed counter specific to Tithe's scale estimates |
| Plaid ACH Cloud Function | MEDIUM | Sandbox pattern confirmed; production access approval timeline is external and variable |

---

## Sources

- [Firebase — Authenticate Using Apple (iOS)](https://firebase.google.com/docs/auth/ios/apple)
- [Apple Developer — StoreKit 2](https://developer.apple.com/storekit/)
- [Swift with Majid — SubscriptionStoreView in SwiftUI](https://swiftwithmajid.com/2023/08/23/mastering-storekit2-subscriptionstoreview-in-swiftui/)
- [RevenueCat — StoreKit 2 Subscription Tutorial](https://www.revenuecat.com/blog/engineering/ios-in-app-subscription-tutorial-with-storekit-2-and-swift/)
- [Create with Swift — Implementing Subscriptions with StoreKit 2](https://www.createwithswift.com/implementing-subscriptions-in-app-purchases-with-storekit-2/)
- [Apple Developer — EventKit](https://developer.apple.com/documentation/eventkit)
- [Filip Nemecek — EventKit Blog Series](https://nemecek.be/blog/series/eventkit)
- [Tanaschita — iOS Local Notification Triggers](https://tanaschita.com/ios-local-notification-triggers/)
- [Dimillian (Medium) — Migrating UserDefaults to SwiftData](https://dimillian.medium.com/migrating-a-simple-structure-from-userdefault-to-swiftdata-6e6973b44bf9)
- [AzamSharp — SwiftData Architecture Patterns 2025](https://azamsharp.com/2025/03/28/swiftdata-architecture-patterns-and-practices.html)
- [BleepingSwift — AppStorage vs UserDefaults vs SwiftData](https://bleepingswift.com/blog/appstorage-vs-userdefaults-vs-swiftdata)
- [FintegrationFS — Plaid Integration Technical Guide 2026](https://www.fintegrationfs.com/post/how-to-integrate-plaid-with-your-fintech-app-a-complete-technical-guide-2026)
- [Designing for Digital Wellbeing — Bentley UX Center](https://www.bentley.edu/centers/user-experience-center/designing-digital-wellbeing)
- [iOS Notifications Complete Guide 2026 — Medium](https://medium.com/@thakurneeshu280/the-complete-guide-to-ios-notifications-from-basics-to-advanced-2026-edition-48cdcba8c18c)
