# Architecture Patterns — v2.0 Integration

**Domain:** iOS focus/productivity app — adding auth, persistence, monetization, social, and scheduling to an existing ObservableObject architecture
**Researched:** 2026-04-01
**Confidence:** HIGH (SwiftData, StoreKit 2, EventKit from official Apple docs + WWDC sessions; Firebase from official docs; Dynamic Links deprecation confirmed)

---

## Context: What This Document Addresses

v1.0 architecture is production-grade and must not break. This document covers only how v2.0 features integrate with it. The existing patterns (App Group UserDefaults, ObservableObject injection tree, SessionService state machine, protocol-based services) are unchanged — new features are added alongside, not replacing them.

Six integration domains:

1. SwiftData — new schema for UserProfile, Session history, FocusSchedule, AlgorithmAudit
2. Firebase Auth — Sign in with Apple + user identity propagated into existing services
3. StoreKit 2 — subscription entitlement gating features
4. EventKit — read-only calendar event pulling into FocusSchedule
5. Firestore real-time listeners — community stats and live session status
6. Deep links — Firebase Dynamic Links is shut down; replacement approach required

---

## Critical Pre-Integration Constraint

**SwiftData must never be loaded in extensions.** Extensions (ShieldConfigExtension, DeviceActivityMonitorExtension, ShieldActionExtension) have a 6 MB memory cap enforced by Jetsam. The Firebase iOS SDK alone would push extensions past this limit. SwiftData with a ModelContainer adds further overhead. The App Group UserDefaults boundary from v1.0 is non-negotiable and must stay.

This means the architecture has a hard split:
- **Extensions**: read/write App Group UserDefaults only. No SwiftData, no Firebase, no StoreKit.
- **Main app target**: owns all SwiftData, Firebase Auth, Firestore, StoreKit 2 operations.

---

## 1. SwiftData Integration

### What Changes vs. What Stays

The existing `SessionStore` reads and writes `[FocusSession]` to App Group UserDefaults as JSON. This works and must not break — extensions currently read from it. The v2.0 plan migrates session history to SwiftData for queryability (session history screen, analytics, community stats), while the App Group layer stays intact for extension communication.

**The dual-write pattern:** `SessionService.completeNaturally()` and `confirmEarlyExit()` both call `store.record(session)`. In v2.0, this call also writes to SwiftData. The App Group copy stays as the extension-visible signal.

### ModelContainer Setup

The `ModelContainer` attaches to the `WindowGroup` in `TitheApp.swift` using the `.modelContainer()` scene modifier. This is not injected as an `@EnvironmentObject` — SwiftUI injects the `modelContext` environment value automatically to all views in the hierarchy.

```swift
// TitheApp.swift — add to WindowGroup body
.modelContainer(for: [UserProfile.self, Session.self, FocusSchedule.self, AlgorithmAudit.self])
```

Services that need to write to SwiftData (SessionService, any audit service) must receive a `ModelContext` at construction time or at write time. Because `SessionService` is an `ObservableObject` constructed in `TitheApp.init()`, pass the `modelContext` via a method call rather than in init — the container is not available until after `init()` completes.

Preferred pattern: inject `modelContext` lazily via a method after construction:

```swift
// After WindowGroup body renders, pass context to SessionService
.onAppear {
    sessionService.setModelContext(modelContext)
    sessionService.reconcile()
}
```

### SwiftData Models (New Files)

Four new `@Model` classes. None of these go in extension targets.

**UserProfile** — one per device, created at sign-in completion.
- `id: String` (Firebase UID)
- `email: String?`
- `displayName: String?`
- `createdAt: Date`
- `subscriptionStatus: String` (raw value of a SubscriptionStatus enum)

**Session** — replaces the existing `FocusSession` struct for durable storage. Keep `FocusSession` as a value type for the App Group JSON layer (extensions read it); `Session` is the SwiftData durable copy.
- `id: UUID`
- `startedAt: Date`
- `endedAt: Date`
- `durationSeconds: Int`
- `targetDurationSeconds: Int`
- `outcome: String` (rawValue)
- `titheMethod: String?`

**FocusSchedule** — scheduled focus windows.
- `id: UUID`
- `title: String`
- `dayOfWeek: Int` (0 = Sunday)
- `startHour: Int`
- `startMinute: Int`
- `durationMinutes: Int`
- `isEnabled: Bool`
- `blockedAppsData: Data?` (encoded FamilyActivitySelection)

**AlgorithmAudit** — per-platform audit responses.
- `id: UUID`
- `completedAt: Date`
- `platform: String`
- `responses: Data` (JSON-encoded [String: String])
- `commitmentText: String?`

### Migration from UserDefaults

One-time migration on first launch after v2.0 install. Pattern: read existing `[FocusSession]` JSON from App Group UserDefaults, insert each as a `Session` model into SwiftData, then clear the UserDefaults key. A sentinel in `UserDefaults.standard` prevents re-running:

```swift
// In TitheApp.onAppear, after modelContext is available
if !UserDefaults.standard.bool(forKey: "tithe.migration.swiftdata.v1") {
    migrateSessionsToSwiftData(context: modelContext)
    UserDefaults.standard.set(true, forKey: "tithe.migration.swiftdata.v1")
}
```

**Caution:** `AppGroup.Keys.sessionHistory` must NOT be cleared until the migration is verified complete. If migration fails silently (e.g. container error), re-running on next launch must still work. Check for non-empty results in SwiftData before clearing the source.

### Files Modified

| File | Change |
|------|--------|
| `TitheApp.swift` | Add `.modelContainer()` modifier; pass context to SessionService on appear |
| `SessionService.swift` | Add `setModelContext(_ ctx: ModelContext)` method; dual-write on record |
| `SessionStore.swift` | Keep intact — still writes to App Group for extension access |

### New Files

| File | Purpose |
|------|---------|
| `Models/UserProfile.swift` | SwiftData `@Model` |
| `Models/Session.swift` | SwiftData `@Model` (durable session record) |
| `Models/FocusSchedule.swift` | SwiftData `@Model` |
| `Models/AlgorithmAudit.swift` | SwiftData `@Model` |
| `Services/SwiftDataMigrationService.swift` | One-time UserDefaults → SwiftData migration |

---

## 2. Firebase Auth Integration

### What Changes vs. What Stays

Auth state is a new concern. No existing service touches user identity — the hardcoded `"temp-user-id"` in `ConsequenceService.triggerSavings()` is the only reference. Auth needs to propagate `userId` into `ConsequenceService` (for Plaid) and into any Firestore write.

### AuthService Design

A new `AuthService: ObservableObject` class, created in `TitheApp.init()` alongside the existing services and injected via `.environmentObject`. It wraps Firebase Auth state changes and the Sign in with Apple credential flow.

```swift
@MainActor
final class AuthService: ObservableObject {
    @Published private(set) var currentUser: User? = nil
    @Published private(set) var isSignedIn: Bool = false
    private var stateListenerHandle: AuthStateDidChangeListenerHandle?
}
```

`Auth.auth().addStateDidChangeListener` fires on every auth state change. The listener must be started in `AuthService.init()` and removed in `deinit`. Store the handle to remove it.

The Sign in with Apple flow requires:
- A cryptographic nonce generated by the app (SHA-256 hashed, raw stored for Firebase)
- `ASAuthorizationAppleIDProvider` request + `ASAuthorizationController` presentation
- `AuthorizationController` delegate → Firebase `OAuthProvider.credential(withProviderID: "apple.com", IDToken:, rawNonce:)` → `Auth.auth().signIn(with:)`
- `NSObject` conformance on `AuthService` for the delegate

Because `TitheApp.swift` already uses `UIApplicationDelegateAdaptor` pattern implicitly through SwiftUI lifecycle, no additional `AppDelegate` scaffold is needed unless Firebase requires explicit configuration. Firebase 10+ auto-configures from `GoogleService-Info.plist` without `FirebaseApp.configure()` in the `@main` struct — verify this is already in place.

### UserProfile Creation

After sign-in succeeds, check if a `UserProfile` already exists in SwiftData. If not, insert one. This is the only time a `UserProfile` record is created.

```swift
// In AuthService, after successful sign-in:
func createUserProfileIfNeeded(context: ModelContext, user: User) {
    let uid = user.uid
    let descriptor = FetchDescriptor<UserProfile>(predicate: #Predicate { $0.id == uid })
    if (try? context.fetch(descriptor))?.isEmpty == true {
        context.insert(UserProfile(id: uid, email: user.email, createdAt: .now))
    }
}
```

### Propagating userId into ConsequenceService

Replace the hardcoded `"temp-user-id"` string in `ConsequenceService.triggerSavings()` with a property sourced from `AuthService`. Two options:

- **Preferred:** Inject `AuthService` into `ConsequenceService` at construction time (same pattern as `linkedAccountStore` injection). Access `authService.currentUser?.uid` inside `triggerSavings`.
- **Alternative:** Pass `userId: String` as a parameter to `triggerSavings`. This avoids adding a new dependency to ConsequenceService but requires callers to thread the value.

Prefer the injection approach — it keeps `triggerSavings` internally consistent.

### TitheApp.swift Changes

Add `AuthService` to the initialization block in `TitheApp.init()`. Inject into the view hierarchy via `.environmentObject`. The onboarding gate (`isOnboardingComplete`) coexists with auth — a user can complete onboarding before signing in (the paywall gating is separate from onboarding completion). Auth state lives on `AuthService`, not on `OnboardingState`.

The sign-in UI is either a standalone screen or an onboarding step (screen 1 or 2 in the revised flow). It uses `authService.signIn()` and transitions to the main app on `authService.isSignedIn == true`.

### Files Modified

| File | Change |
|------|--------|
| `TitheApp.swift` | Create `@StateObject var authService = AuthService()`; inject `.environmentObject(authService)`; add `FirebaseApp.configure()` if not present |
| `Services/ConsequenceService.swift` | Replace `"temp-user-id"` with `authService?.currentUser?.uid ?? "anonymous"` |
| `Tithe/backend/functions/index.js` | Add Firebase Auth token verification to Cloud Functions (reject unauthenticated calls) |

### New Files

| File | Purpose |
|------|---------|
| `Services/AuthService.swift` | ObservableObject wrapping Firebase Auth + Sign in with Apple |

---

## 3. StoreKit 2 Integration

### Architecture Pattern

A `SubscriptionService: ObservableObject` class manages all entitlement state. It is the only source of truth for "is this user subscribed". Created in `TitheApp.init()` and injected via `.environmentObject`.

```swift
@MainActor
final class SubscriptionService: ObservableObject {
    @Published private(set) var isPremium: Bool = false
    @Published private(set) var purchasedProductIDs: Set<String> = []
    private var updatesTask: Task<Void, Never>?
}
```

On init, start two things:
1. `Task { await refreshEntitlements() }` — checks `Transaction.currentEntitlements` for current state
2. A `Task` iterating `Transaction.updates` — handles renewals, refunds, family sharing changes arriving while the app is running

Both tasks must be cancelled in `deinit`.

Use `Transaction.currentEntitlements(for:)` (the 2025 API, not the deprecated `currentEntitlement(for:)`) to handle Family Sharing correctly.

### SubscriptionStoreView Usage

The paywall is a `SubscriptionStoreView` initialized with the product IDs for the monthly and annual plans. The 14-day trial eligibility is set in App Store Connect, not in code — the `SubscriptionStoreView` renders trial messaging automatically when the user is eligible.

```swift
SubscriptionStoreView(productIDs: ["com.takeyourtithe.tithe.monthly", "com.takeyourtithe.tithe.annual"])
    .subscriptionStoreButtonLabel(.multiline)
    .onInAppPurchaseCompletion { _, result in
        if case .success = result {
            await subscriptionService.refreshEntitlements()
        }
    }
```

The paywall screen dismisses and unlocks the app when `subscriptionService.isPremium` becomes `true`.

### Feature Gating

Features gated behind premium:
- Community tab (any access)
- Scheduled focus windows (creation of new schedules)
- Session history analytics beyond last 7 days
- Algorithm Audit Tool

Gate using `subscriptionService.isPremium` at the view layer with a consistent `PremiumGateView` wrapper component. Do not gate at the service layer — services should function regardless; only views enforce the paywall.

### StoreKit Testing

Add a StoreKit Configuration file at the project root for local testing. In the scheme Run options, set StoreKit Configuration to the file. This prevents hitting App Store servers during development and enables accelerated subscription renewal testing.

### Files Modified

| File | Change |
|------|--------|
| `TitheApp.swift` | Create `@StateObject var subscriptionService = SubscriptionService()`; inject `.environmentObject` |

### New Files

| File | Purpose |
|------|---------|
| `Services/SubscriptionService.swift` | ObservableObject wrapping StoreKit 2 Transaction API |
| `Views/PaywallView.swift` | SubscriptionStoreView wrapper with Tithe brand header |
| `Views/PremiumGateView.swift` | Reusable gate wrapper that shows paywall when not premium |
| `Tithe.storekit` | StoreKit Configuration file (at project root) |

---

## 4. EventKit Integration

### Scope

Read-only. EventKit access is an optional Settings toggle (`isCalendarEnabled: Bool`). When disabled, the feature does not exist. When enabled, the app reads upcoming calendar events and surfaces them as suggestions for FocusSchedule creation. It does not write any events.

### Permission

Fetching events requires Full Access (`requestFullAccessToEvents`). There is no read-only permission tier in EventKit — "full access" is the only way to fetch events. The Info.plist must include `NSCalendarsFullAccessUsageDescription`.

On iOS 17+, use `requestFullAccessToEvents(completion:)`. The legacy `requestAccess(to: .event)` still works on iOS 17 but is deprecated.

### CalendarService Design

A new `CalendarService: ObservableObject`. Because calendar access is optional and the authorization request is async, the service starts in an uninitialized state and only activates when the user opts in.

```swift
@MainActor
final class CalendarService: ObservableObject {
    @Published private(set) var authorizationStatus: EKAuthorizationStatus = .notDetermined
    @Published private(set) var upcomingEvents: [EKEvent] = []
    private let eventStore = EKEventStore()  // single instance, reuse always
}
```

Fetch events for a rolling 7-day window. `EKEvent` objects do not trigger SwiftUI updates — map them to a local `CalendarEvent` value type and store that in `upcomingEvents`.

EventKit sends a `EKEventStoreChangedNotification` when the calendar changes. Listen for it and re-fetch. This notification is "something changed, refetch everything" — there is no granular diff.

### Relationship to FocusSchedule

`CalendarService` provides suggestions. The user confirms and saves a `FocusSchedule` (SwiftData) from the suggestion. The two are not automatically linked — a saved schedule is independent of the calendar event that inspired it.

### Files Modified

| File | Change |
|------|--------|
| `TitheApp.swift` | Create `@StateObject var calendarService = CalendarService()`; inject `.environmentObject` (conditional on entitlement) |
| `Info.plist` | Add `NSCalendarsFullAccessUsageDescription` |

### New Files

| File | Purpose |
|------|---------|
| `Services/CalendarService.swift` | ObservableObject wrapping EKEventStore |
| `Models/CalendarEvent.swift` | Value type mapping from EKEvent (no EventKit import at view layer) |

---

## 5. Firestore Real-Time Listeners

### Architecture Pattern

Firestore listener code belongs in a `CommunityService: ObservableObject`. Never put Firestore listeners directly in views.

Use `AsyncThrowingStream` to bridge Firestore's callback-based `addSnapshotListener` into Swift structured concurrency. The stream's `onTermination` handler calls `listener.remove()` — this is the primary lifecycle management mechanism and prevents listener leaks.

```swift
func communityStatsStream() -> AsyncThrowingStream<CommunityStats, Error> {
    AsyncThrowingStream { continuation in
        let listener = db.collection("stats").document("global")
            .addSnapshotListener { snapshot, error in
                if let error { continuation.finish(throwing: error); return }
                // decode and yield
                continuation.yield(decoded)
            }
        continuation.onTermination = { _ in listener.remove() }
    }
}
```

A `Task` in `CommunityService.init()` (or `startListening()`) iterates this stream and writes results to `@Published` properties. The task is stored and cancelled in `deinit` or `stopListening()`.

### Firestore Schema

```
/stats/global
    totalSessions: Int          (distributed counter — sum of shards)
    totalFocusMinutes: Int      (distributed counter)
    activeSessions: Int         (distributed counter — live pulse)
    lastUpdatedAt: Timestamp

/stats/global/shards/{0..N}     (distributed counter shards)
    totalSessions: Int
    totalFocusMinutes: Int
    activeSessions: Int

/users/{uid}
    displayName: String
    isInSession: Bool           (written by Cloud Function only — anti-spoof)
    lastSessionAt: Timestamp
    streakCount: Int

/friendConnections/{connectionId}
    userAId: String
    userBId: String
    createdAt: Timestamp
```

### Distributed Counter Write Pattern

The `activeSessions` counter must be increment-on-start, decrement-on-end. Because it can receive many simultaneous writes (all users starting sessions), use distributed counter shards. **Cloud Functions do all writes to counter shards** — the iOS app never writes counter values directly. This prevents spoofing and contention.

When `SessionService.startSession()` is called, a Cloud Function `onSessionStart` is triggered (callable function). The function increments the active sessions shard and writes `isInSession: true` to the user document. `SessionService.completeNaturally()` and `confirmEarlyExit()` call `onSessionEnd`.

**The `isInSession` field is written by Cloud Function only** — this is a confirmed architectural decision in the project brief. The iOS app reads it but never writes it.

### Community Tab Data Flow

```
CommunityService (main app)
    │
    ├── Aggregate Layer: listens to /stats/global
    │       → @Published var stats: CommunityStats
    │       → drives anonymous community view (total sessions, live pulse count)
    │
    └── Friends Layer: listens to /users/{uid} for each friend UID
            → @Published var friendStatuses: [FriendStatus]
            → drives friend live session indicators
```

The friends layer only activates when the user has friends (non-empty `friendConnections`). Start listeners lazily, not at app launch.

### isInSession Anti-Spoof

The `isInSession` field is only writable by authenticated Cloud Functions. The Firestore security rule for `/users/{uid}`:

```javascript
// users document: user can read their own, cannot write isInSession
match /users/{uid} {
    allow read: if request.auth.uid == uid || isFriend(uid);
    allow write: if request.auth.uid == uid
                 && !request.resource.data.keys().hasAny(['isInSession']);
}
```

Cloud Functions run with Admin SDK and bypass security rules. This is intentional.

### Files Modified

| File | Change |
|------|--------|
| `TitheApp.swift` | Create `@StateObject var communityService = CommunityService()`; inject `.environmentObject` |
| `backend/functions/index.js` | Add `onSessionStart`, `onSessionEnd` callable functions; add `updateIsInSession` helper |

### New Files

| File | Purpose |
|------|---------|
| `Services/CommunityService.swift` | ObservableObject wrapping all Firestore listeners |
| `Models/CommunityStats.swift` | Value type for aggregate stats |
| `Models/FriendStatus.swift` | Value type for friend live session status |
| `Screens/CommunityView.swift` | Community tab UI |

---

## 6. Deep Links — Firebase Dynamic Links Replacement

### Critical Status

Firebase Dynamic Links shut down on August 25, 2025. All FDL links return HTTP 404. This affects the community invite link feature (friends layer) and any planned deep link marketing flows.

**The existing `tithe://` URL scheme (for Every.org and Plaid OAuth) is unaffected.** Custom URL schemes do not use FDL. Only HTTPS-based smart links that needed to route to the app (install fallback, deferred deep linking) used FDL.

### Replacement Architecture

For v2.0's friends invite link, the requirement is: user taps a link, link opens Tithe if installed. Deferred deep linking (install detection) is not required for v1 of the friends feature — the invite link model is link + display name, not a tracked install campaign.

Recommendation: **iOS Universal Links with a simple redirect server.**

1. Register a domain (e.g. `link.takeyourtithe.com`) or a subdomain of an existing GoDaddy domain.
2. Host an `apple-app-site-association` (AASA) file at `https://link.takeyourtithe.com/.well-known/apple-app-site-association`. This file maps path patterns to the app's bundle ID and team ID.
3. Links of the form `https://link.takeyourtithe.com/invite/{code}` open directly in Tithe when installed. When not installed, they go to the App Store or a fallback web page.
4. Handle the universal link in `TitheApp.onContinueUserActivity` (not `onOpenURL` — Universal Links arrive via `NSUserActivity`).

The redirect server can be a single Firebase Cloud Function or a Cloudflare Worker — it just needs to serve the AASA file and provide a sensible App Store fallback URL.

The existing `tithe://invite/{code}` URL scheme can be added as a fallback path in the AASA file for compatibility during the transition period.

### Existing Deep Link Handler

`TitheApp.handleDeepLink(_:)` handles `tithe://` URLs. Add Universal Link handling as a separate handler:

```swift
// In TitheApp.body WindowGroup
.onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
    guard let url = activity.webpageURL else { return }
    handleUniversalLink(url)
}
```

### Files Modified

| File | Change |
|------|--------|
| `TitheApp.swift` | Add `.onContinueUserActivity` handler for Universal Links |
| `backend/functions/index.js` | Add `aasa` Cloud Function serving the apple-app-site-association JSON |

---

## Revised TitheApp.swift Initialization Map

The current `TitheApp.init()` constructs 6 services with cross-injection. v2.0 adds 4 more. The init block grows but stays linear — new services do not need cross-injection with existing ones (AuthService, SubscriptionService, CalendarService, CommunityService are all independent at construction time).

```
TitheApp.init() constructs:
    Existing (unchanged construction):
        HealthKitService
        DonationService
        SavingsConsequenceService
        FitnessConsequenceService (← HealthKitService, ConsequenceStore)
        ConsequenceService (← ConsequenceStore, LinkedAccountStore, savingsService, donationService, onTriggerFitness)
        SessionService (← SessionStore, NotificationService, ConsequenceService)

    New (independent, no cross-injection at construction):
        AuthService
        SubscriptionService
        CalendarService
        CommunityService

    Injected via .environmentObject (TitheApp.body):
        All existing + all new
```

`AuthService` is the only new service that needs to propagate data into an existing service (`ConsequenceService.userId`). Handle this lazily: `ConsequenceService` reads `AuthService.currentUser?.uid` at call time, not at construction time.

---

## Build Order — Dependency Chain

This order minimizes integration risk and respects the dependency chain between new components.

### Step 1: Firebase Auth + UserProfile (Blocker for everything downstream)

Auth gates Firestore writes, community features, and Plaid user identity. It must exist before any of those can be tested. SwiftData must also exist for UserProfile creation.

**Includes:** AuthService, SwiftData ModelContainer setup, UserProfile model, migration service (sessions).

**What is testable after this step:** Sign in with Apple flow, UserProfile creation, session history in SwiftData (migration), `TODO: real userId` in ConsequenceService resolved.

### Step 2: StoreKit 2 (Blocks Community, Schedule, Audit features)

Paywall gates community tab, scheduled windows, and the audit tool. Build entitlement checking before building any gated feature — otherwise you build UI you cannot test in its locked state.

**Includes:** SubscriptionService, PaywallView, PremiumGateView, StoreKit config file.

**What is testable after this step:** Full purchase flow in local StoreKit sandbox, premium/free state toggling, paywall UI.

### Step 3: SwiftData Models + FocusSchedule (Blocks Scheduled Focus, Calendar)

`FocusSchedule`, `AlgorithmAudit` models must exist before building the UI that creates and reads them.

**Includes:** FocusSchedule model, AlgorithmAudit model, schedule management in SettingsView.

**What is testable after this step:** Creating, editing, and persisting focus schedules; schedule-to-session triggering logic.

### Step 4: EventKit CalendarService (Depends on FocusSchedule existing)

Calendar suggestions feed into FocusSchedule creation. FocusSchedule must exist first.

**Includes:** CalendarService, CalendarEvent value type, Settings toggle, calendar suggestion UI in schedule creation.

**What is testable after this step:** Calendar permission request flow, event fetching, schedule creation from calendar event.

### Step 5: Firestore Community (Depends on Auth, StoreKit gate existing)

Community tab requires Auth (uid for user document), Firestore listeners, and StoreKit gating. Cloud Function additions (`onSessionStart`, `onSessionEnd`, AASA) can be deployed independently.

**Includes:** CommunityService, community Firestore schema, Cloud Functions update, CommunityView, FriendStatus, invite link (Universal Links).

**What is testable after this step:** Community stats aggregation, live pulse, friend invite and connection flow, `isInSession` anti-spoof verification.

### Step 6: Algorithm Audit Tool (Depends on AlgorithmAudit model, Auth for periodic trigger)

Audit data persists to SwiftData (`AlgorithmAudit` model from Step 3) and optionally syncs to Firestore. Auth must be available for any server-side audit tracking.

**Includes:** Onboarding screen 3.5, audit check-in logic, notification triggers, commitment generator.

---

## Component Boundary Summary (v2.0)

| Component | New in v2.0 | Communicates With | Does NOT Touch |
|-----------|-------------|-------------------|----------------|
| AuthService | Yes | Firebase Auth, Firestore `/users/{uid}`, SwiftData (UserProfile) | Extensions, App Group |
| SubscriptionService | Yes | StoreKit 2 Transaction API | Extensions, Firestore, App Group |
| CalendarService | Yes | EKEventStore, FocusSchedule (SwiftData) | Extensions, Firebase, App Group |
| CommunityService | Yes | Firestore listeners, Cloud Functions | Extensions, App Group |
| SessionService | Modified | Existing + SwiftData ModelContext (dual-write) | Firestore (no direct writes), StoreKit |
| ConsequenceService | Modified | Existing + AuthService.currentUser?.uid | SwiftData directly |
| TitheApp.swift | Modified | All services (construction + injection) | — |
| Extensions (all 3) | Unchanged | App Group UserDefaults only | All new services |

---

## Data Flow Changes

### Session Start (v2.0 additions)

```
User taps Start Session
    │
    Existing v1.0 path (unchanged):
    ├── Write App Group UserDefaults (for extensions)
    ├── Apply ManagedSettingsStore shields
    ├── Start DeviceActivityCenter monitoring
    │
    New v2.0 additions:
    └── Call Cloud Function onSessionStart (async, non-blocking)
            → CF increments activeSessions counter shard
            → CF sets /users/{uid}.isInSession = true
```

Session start must not block on the Cloud Function call. Fire-and-forget with `Task { try? await CloudFunctionService.shared.onSessionStart() }`.

### Session End (v2.0 additions)

```
Session completes (naturally or early exit)
    │
    Existing v1.0 path (unchanged):
    ├── Clear shields, stop monitoring
    ├── Record FocusSession to SessionStore (App Group JSON)
    │
    New v2.0 additions:
    ├── Dual-write Session to SwiftData ModelContext
    └── Call Cloud Function onSessionEnd (async, non-blocking)
            → CF decrements activeSessions shard
            → CF sets /users/{uid}.isInSession = false
            → CF updates /users/{uid}.lastSessionAt, streakCount
```

### Auth State → App Routing (new)

```
App launch
    │
    AuthService.init() starts Auth.auth().addStateDidChangeListener
    │
    ├── Listener fires: user == nil → show sign-in screen (or skip if in onboarding)
    └── Listener fires: user != nil → createUserProfileIfNeeded → proceed to app
```

The existing `onboardingState.isOnboardingComplete` gate stays. Auth state is a parallel gate — both must be true to reach the main app. Order: onboarding complete AND signed in → DashboardView.

---

## Anti-Patterns to Avoid (v2.0 Specific)

### Anti-Pattern 1: SwiftData in Extensions

**What goes wrong:** Adding `@Model` imports or `ModelContainer` init to any extension target.
**Why bad:** Hard Jetsam memory kill at 6 MB. SwiftData's persistence stack alone will exceed this.
**Prevention:** Extensions import only `Foundation` and `AppGroup`. SwiftData code in main app target only.

### Anti-Pattern 2: Writing isInSession from iOS App

**What goes wrong:** Setting `/users/{uid}.isInSession` directly in `SessionService.startSession()`.
**Why bad:** Spoofable — any client can set it true without actually running a session. Community trust breaks.
**Prevention:** Only Cloud Functions write `isInSession`. iOS reads it via Firestore listener.

### Anti-Pattern 3: Firestore Listener Leak

**What goes wrong:** `addSnapshotListener` called without storing the returned `ListenerRegistration` and calling `.remove()` on it.
**Why bad:** Listeners survive service deallocation. Costs money per read; can cause unexpected state updates.
**Prevention:** Always use the `AsyncThrowingStream` pattern with `onTermination = { _ in listener.remove() }`.

### Anti-Pattern 4: Blocking Session Start on Cloud Function

**What goes wrong:** `await cloudFunction.onSessionStart()` in the session start synchronous path.
**Why bad:** Network latency (100ms+) stalls the UI. Session start feels sluggish. User taps Start, nothing happens for a beat.
**Prevention:** Fire all Cloud Function calls in detached `Task` with `try? await` — never in the main flow.

### Anti-Pattern 5: ModelContext Captured in SessionService.init()

**What goes wrong:** Injecting `ModelContext` at `SessionService` construction time in `TitheApp.init()`.
**Why bad:** `ModelContainer` is not available during `TitheApp.init()`. The `@Environment(\.modelContext)` environment value only exists after the SwiftUI body renders.
**Prevention:** Use `setModelContext()` method called from `.onAppear`, not in init.

### Anti-Pattern 6: Showing Paywall on Auth

**What goes wrong:** Gating the app on `subscriptionService.isPremium` immediately after sign-in.
**Why bad:** `Transaction.currentEntitlements` is async. On first launch it may briefly return empty before resolving the purchased state. Users with valid subscriptions see the paywall for a fraction of a second.
**Prevention:** Show an indeterminate loading state while `SubscriptionService` completes its initial `refreshEntitlements()`. Gate the paywall on `isLoadingEntitlements == false && !isPremium`.

---

## Sources

- [Apple Developer Docs: SwiftData ModelContainer](https://developer.apple.com/documentation/swiftdata/modelcontainer) — HIGH confidence
- [Apple WWDC23: Migrate to SwiftData](https://developer.apple.com/videos/play/wwdc2023/10189/) — HIGH confidence
- [AzamSharp: SwiftData Architecture Patterns 2025](https://azamsharp.com/2025/03/28/swiftdata-architecture-patterns-and-practices.html) — MEDIUM confidence
- [Firebase Docs: Authenticate Using Apple](https://firebase.google.com/docs/auth/ios/apple) — HIGH confidence
- [Apple Developer Docs: EventKit](https://developer.apple.com/documentation/eventkit) — HIGH confidence
- [Apple WWDC23: Discover Calendar and EventKit](https://developer.apple.com/videos/play/wwdc2023/10052/) — HIGH confidence
- [Firebase Docs: Firestore Real-Time Listeners](https://firebase.google.com/docs/firestore/query-data/listen) — HIGH confidence
- [Firebase Docs: Distributed Counters](https://firebase.google.com/docs/firestore/solutions/counters) — HIGH confidence
- [Firebase Docs: Dynamic Links Deprecation FAQ](https://firebase.google.com/support/dynamic-links-faq) — HIGH confidence (shutdown confirmed August 25, 2025)
- [Apple Developer Docs: StoreKit 2](https://developer.apple.com/storekit/) — HIGH confidence
- [RevenueCat: StoreKit 2 Subscription Tutorial](https://www.revenuecat.com/blog/engineering/ios-in-app-subscription-tutorial-with-storekit-2-and-swift/) — MEDIUM confidence
- [Swift with Majid: Mastering StoreKit 2](https://swiftwithmajid.com/2023/08/01/mastering-storekit2/) — MEDIUM confidence
- [WWDC 2025: What's New in StoreKit (currentEntitlements API change)](https://dev.to/arshtechpro/wwdc-2025-whats-new-in-storekit-and-in-app-purchase-31if) — MEDIUM confidence

---

*Architecture research: 2026-04-01 — v2.0 integration patterns for existing Tithe iOS architecture*
