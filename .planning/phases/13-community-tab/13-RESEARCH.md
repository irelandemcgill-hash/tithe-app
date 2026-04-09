# Phase 13: Community Tab - Research

**Researched:** 2026-04-09
**Domain:** SwiftUI TabView, Firestore real-time listeners, Firebase Cloud Functions v2, Universal Links / AASA, Firebase Hosting, distributed counters, deferred deep linking
**Confidence:** HIGH (core patterns), MEDIUM (deferred deep link token flow)

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Community tab navigation**
- Bottom tab bar with 2 tabs — Dashboard (home icon) and Community (people icon). Settings stays as a NavigationLink within Dashboard. Refactor TitheApp root to use TabView
- Minimal brand-styled tab bar — icons only, no text labels. Court Green tint on active tab. Thin, understated bar matching heritage luxury aesthetic
- Subtle dot indicator on Community tab — small Court Green dot when 1+ friends are currently in session. Disappears when no friends are active
- Session tab bar behavior — Claude's discretion (active sessions already use fullScreenCover which covers the tab bar)

**Aggregate stats presentation**
- Four key metrics — total hours focused (all users), total redirected amount (all consequences), active streaks count, live member count (users with session in last 7 days)
- Breathing glow effect — slow-pulsing Court Green glow behind the live member count that breathes in/out. Indicates real-time activity. Stops pulsing if no one is active
- Animated counter transitions — when Firestore listener fires, stats animate from old value to new (slot-machine style). Updates only while Community tab is visible
- Update frequency — Claude's discretion (balance cost vs responsiveness; 5-min rollup for aggregate totals, potentially more frequent for live member count)

**Friends layer experience**
- Name + status dot rows — display name (Cormorant Garamond), small green dot if in session / gray if not. Sorted: active friends first, then alphabetical. Minimal, like a private members list
- Connection method: invite link + username search — generate tithe.app/invite links to share, plus ability to search by display name within the app
- Always visible to friends — if you accept a connection, your session status is always visible to that friend. The connection IS the opt-in. Want privacy? Don't connect. Accountability is the point
- Empty state: brand-styled invite CTA — "This is a members' table. Invite someone worth sitting with." Big button to generate and share an invite link. Exclusivity framing

**Invite link + onboarding flow**
- New user flow: App Store → onboarding → auto-connect — link goes to App Store if app isn't installed. After install + onboarding + sign-in, the invite token is resolved and connection created automatically
- Existing user flow: auto-accept + navigate to Community — app opens directly to Community tab with a toast: "Connected with [Name]." Mutual and immediate — no pending state for existing users
- AASA hosting: Firebase Hosting — serve AASA file at tithe.app/.well-known/apple-app-site-association via Firebase Hosting config. Firebase already hosts Cloud Functions
- Sharing: iOS share sheet — tap "Invite" → generate unique link → iOS share sheet opens. User picks Messages, AirDrop, email, etc.

### Claude's Discretion
- Tab bar behavior during active sessions (fullScreenCover already covers it)
- Update frequency strategy for aggregate stats vs live member count
- Distributed counter shard count and rollup scheduling
- Username search UI and Firestore query strategy
- Invite token format and expiration policy
- Connection request notification copy
- Cloud Function implementation details (onSessionStart/onSessionEnd)
- Firestore security rules structure
- AASA file content and Firebase Hosting config
- App Store review account setup details
- Breathing glow animation implementation (SwiftUI animation modifiers)
- Toast design for "Connected with [Name]"

### Deferred Ideas (OUT OF SCOPE)
- Username search / contacts import for friends (SOCL-02) — noted as future v3.0+ requirement, but basic username search included in Phase 13 scope per user decision
- Friends activity feed / session history visible to others (SOCL-03) — future phase
- Per-friend visibility toggles — rejected in favor of "connection IS the opt-in"
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| COMM-01 | Aggregate layer shows collective stats (total hours focused, total redirected, active streaks, live member count) | Distributed counter sharding + rollup Cloud Function pattern; Firestore `stats/global` document as rollup target |
| COMM-02 | Friends layer shows opted-in connections by display name with live session status | Firestore real-time listener on `connections/{uid}` subcollection; `isInSession` field on user documents |
| COMM-03 | Invite link (Universal Links + AASA) generates mutual connection request | AASA at `/.well-known/apple-app-site-association` via Firebase Hosting; `onContinueUserActivity` in SwiftUI; invite token stored in Firestore |
| COMM-04 | isInSession written by Cloud Function only (Firestore security rules deny client writes) | Security rules using `!request.resource.data.keys().hasAny(['isInSession'])`; Cloud Functions admin SDK bypasses rules |
| COMM-05 | Firestore real-time listener active only while Community tab visible | `onAppear`/`onDisappear` + `scenePhase` observer in CommunityService; Firestore `ListenerRegistration.remove()` on tab exit |
</phase_requirements>

---

## Summary

Phase 13 introduces the Community tab, a bottom TabView refactor, and a set of Firebase-backed social features. The technical work spans four domains: (1) refactoring TitheApp's Gate 4 from `NavigationStack` to a `TabView` with 2 tabs; (2) building `CommunityService` as an `@StateObject` that manages Firestore real-time listeners with strict lifecycle management; (3) implementing Firestore distributed counters + scheduled Cloud Function rollups for aggregate stats; and (4) wiring Universal Links via Firebase Hosting AASA + a token-based invite flow including deferred deep linking for new installs.

The most architecturally sensitive requirement is COMM-04: `isInSession` must never be writable by the iOS client. Firestore security rules can enforce this with a `hasAny(['isInSession'])` check that rejects client writes containing the field. Cloud Functions (admin SDK) bypass these rules entirely, so `onSessionStart`/`onSessionEnd` Firestore triggers can write `isInSession` safely. The second most complex requirement is COMM-03's deferred deep link flow for new users: Universal Links alone cannot carry parameters across an App Store install. The standard pattern is server-side token storage — when a user taps the invite link, the web landing page stores the token keyed to a click ID, and on first app launch the app fetches and resolves that token.

**Primary recommendation:** Structure all work around a new `CommunityService` (@StateObject, environment-injected) that owns every Firestore listener, manages their lifecycle via `onAppear`/`onDisappear` + `scenePhase`, and exposes `@Published` state to the views. All Cloud Functions go in `backend/functions/index.js` alongside existing Plaid functions.

---

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| FirebaseFirestore (iOS SDK) | 11.x (pinned) | Real-time listeners, distributed counter reads, invite token writes | Already in project; pinned to 11.x per roadmap decision |
| FirebaseAuth (iOS SDK) | 11.x (pinned) | UID for Firestore document paths | Already in project |
| firebase-functions v2 | Current (already used) | Cloud Functions: onSessionStart, onSessionEnd, rollupStats, keepAliveReviewer | Already in project (index.js) |
| firebase-admin | Current (already used) | Admin SDK in Cloud Functions — bypasses security rules for isInSession writes | Already in project |
| SwiftUI TabView | iOS 17+ | Bottom tab bar | Platform native — no third-party library needed |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| Firebase Hosting (CLI) | Current | Serve AASA file at tithe.app/.well-known/... | Required for Universal Links |
| firebase-functions/v2/scheduler | Current | `onSchedule` for periodic stats rollup | Aggregate stats need 5-min cadence |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Firestore distributed counter shards | Single counter doc | Single doc hits 1 write/sec limit; shards scale to 10 writes/sec per shard. At low user count either works, but shard pattern future-proofs without added complexity |
| Server-side invite token | iOS Clipboard trick for deferred deep link | Clipboard approach is fragile, requires permission prompt on iOS 16+; server-side token is more reliable |
| `onContinueUserActivity` in SwiftUI | AppDelegate scene callback | SwiftUI modifier is cleaner with existing @main App struct |

**Installation:** No new Swift packages needed. Cloud Functions already exist in `backend/functions/`.

---

## Architecture Patterns

### Recommended Project Structure
```
Tithe/
├── Services/
│   └── CommunityService.swift       # New — Firestore listeners, friend/stats state
├── Screens/
│   └── Community/
│       ├── CommunityView.swift      # Root community tab screen
│       ├── AggregateStatsView.swift # Four-metric stat display with glow
│       ├── FriendsListView.swift    # Live friends list
│       └── InviteLinkView.swift     # Generate + share invite link
├── Models/
│   └── CommunityModels.swift        # CommunityStats, FriendStatus value types
├── Utilities/
│   └── CopyBank.swift               # Add community copy section

backend/
├── public/
│   └── .well-known/
│       └── apple-app-site-association   # Served by Firebase Hosting
├── functions/
│   └── index.js                        # Add onSessionStart, onSessionEnd, rollupStats, keepAliveReviewer
├── firebase.json                        # Add hosting config with appAssociation: NONE
├── .firebaserc                          # Project alias (tithe-app-192e5)
└── firestore.rules                      # Add field-level rules for isInSession
```

### Pattern 1: TitheApp Gate 4 Refactor — NavigationStack → TabView

**What:** Replace the `NavigationStack { DashboardView }` in Gate 4 with `TabView(selection: $selectedTab)` containing Dashboard and Community tabs.

**When to use:** Required — this is the entry point for the new UI.

**Example:**
```swift
// In TitheApp.swift — Gate 4
@State private var selectedTab: Int = 0

TabView(selection: $selectedTab) {
    NavigationStack {
        DashboardView(healthKit: healthKitService)
    }
    .tabItem { Image(systemName: "house") }
    .tag(0)

    NavigationStack {
        CommunityView()
    }
    .tabItem { Image(systemName: "person.2") }
    .tag(1)
}
.tint(TitheColors.courtGreen)
.environmentObject(communityService)
// ... all existing environmentObjects
```

The `fullScreenCover` modifiers (earlyExitPending, consequenceConfirmed, reauth) remain on the `TabView` itself — they already cover the tab bar by design.

### Pattern 2: CommunityService — Listener Lifecycle Management

**What:** `CommunityService` owns all Firestore listeners as stored `ListenerRegistration` references. It exposes methods `startListening()` / `stopListening()` called by `CommunityView` via `onAppear`/`onDisappear` and `scenePhase`.

**When to use:** COMM-05 requires zero listener leaks across tab visits.

**Example:**
```swift
// CommunityService.swift
@MainActor
final class CommunityService: ObservableObject {
    @Published var stats: CommunityStats = .empty
    @Published var friends: [FriendStatus] = []

    private var statsListener: ListenerRegistration?
    private var friendsListener: ListenerRegistration?
    private let db = Firestore.firestore()

    func startListening(uid: String) {
        // Stats rollup doc — single document read, low cost
        statsListener = db.document("stats/global").addSnapshotListener { [weak self] snap, _ in
            guard let data = snap?.data() else { return }
            self?.stats = CommunityStats(from: data)
        }
        // Friends — listener on user's connections subcollection
        friendsListener = db.collection("users/\(uid)/connections")
            .addSnapshotListener { [weak self] snap, _ in
                self?.friends = snap?.documents.compactMap { FriendStatus(from: $0) } ?? []
            }
    }

    func stopListening() {
        statsListener?.remove(); statsListener = nil
        friendsListener?.remove(); friendsListener = nil
    }
}

// CommunityView.swift
.onAppear { communityService.startListening(uid: uid) }
.onDisappear { communityService.stopListening() }
.onChange(of: scenePhase) { _, phase in
    if phase == .background { communityService.stopListening() }
    if phase == .active { communityService.startListening(uid: uid) }
}
```

### Pattern 3: Distributed Counter — Firestore Shard + Rollup

**What:** Aggregate stats (totalHoursFocused, totalRedirected, activeStreaks, liveMemberCount) use a two-tier approach: shard subcollection for writes, rollup document for reads.

**When to use:** COMM-01. High-volume writes need shards; clients only read the rolled-up `stats/global` document.

**Firestore structure:**
```
stats/
  global/                   ← Rollup target — clients read this only
    totalHoursFocused: 1842
    totalRedirected: 410.00
    activeStreaksCount: 203
    liveMemberCount: 47
    updatedAt: timestamp

  shards/                   ← Write target — Cloud Functions increment here
    shard_0/
      hoursDelta: 12.5
    shard_1/
      hoursDelta: 8.0
    ...                     ← 10 shards recommended for this scale
```

**Cloud Function rollup (every 5 minutes):**
```javascript
// Source: firebase.google.com/docs/functions/schedule-functions
const { onSchedule } = require("firebase-functions/v2/scheduler");

exports.rollupStats = onSchedule(
  { schedule: "every 5 minutes", region: "us-central1" },
  async () => {
    const db = admin.firestore();
    // Sum shards, update stats/global, reset shard deltas atomically
    const shards = await db.collection("stats/shards").get();
    let hoursDelta = 0;
    shards.forEach(doc => { hoursDelta += doc.data().hoursDelta || 0; });
    await db.document("stats/global").update({
      totalHoursFocused: admin.firestore.FieldValue.increment(hoursDelta),
      updatedAt: admin.firestore.FieldValue.serverTimestamp()
    });
    // Reset shard deltas
    const batch = db.batch();
    shards.forEach(doc => batch.update(doc.ref, { hoursDelta: 0 }));
    await batch.commit();
  }
);
```

### Pattern 4: isInSession — Cloud Function Only (COMM-04)

**What:** Two Cloud Function triggers fire on session start/end, writing `isInSession` via admin SDK. Firestore security rules block any client write that includes the `isInSession` field.

**Cloud Functions:**
```javascript
// Source: firebase.google.com/docs/functions/firestore-events
const { onDocumentWritten } = require("firebase-functions/v2/firestore");

// SessionService writes a sentinel doc to kick off the trigger.
// Pattern: client writes users/{uid}/sessionEvents/{eventId} → function writes users/{uid}.isInSession
exports.onSessionStart = onDocumentWritten(
  "users/{uid}/sessionEvents/{eventId}",
  async (event) => {
    const data = event.data?.after?.data();
    if (!data || data.type !== "start") return;
    await admin.firestore()
      .collection("users").doc(event.params.uid)
      .update({ isInSession: true });
  }
);

exports.onSessionEnd = onDocumentWritten(
  "users/{uid}/sessionEvents/{eventId}",
  async (event) => {
    const data = event.data?.after?.data();
    if (!data || data.type !== "end") return;
    await admin.firestore()
      .collection("users").doc(event.params.uid)
      .update({ isInSession: false });
  }
);
```

**Firestore security rule:**
```
match /users/{uid} {
  allow read: if request.auth != null;
  allow write: if request.auth.uid == uid
    && !request.resource.data.keys().hasAny(['isInSession']);
}
```

### Pattern 5: Universal Links + AASA via Firebase Hosting

**What:** Firebase Hosting serves the AASA file with `appAssociation: NONE` so Firebase doesn't auto-generate an empty AASA that overrides the real one.

**firebase.json:**
```json
{
  "hosting": {
    "public": "public",
    "appAssociation": "NONE",
    "headers": [
      {
        "source": "/.well-known/apple-app-site-association",
        "headers": [
          { "key": "Content-Type", "value": "application/json" }
        ]
      }
    ],
    "ignore": ["firebase.json", "**/.*", "**/node_modules/**"]
  },
  "functions": [{ "source": "functions" }]
}
```

**AASA file at `backend/public/.well-known/apple-app-site-association`:**
```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appID": "TEAM_ID.com.takeyourtithe.tithe",
        "paths": ["/invite/*"]
      }
    ]
  }
}
```

**Tithe.entitlements — add Associated Domains:**
```xml
<key>com.apple.developer.associated-domains</key>
<array>
  <string>applinks:tithe.app</string>
</array>
```

**SwiftUI handler in TitheApp.swift:**
```swift
// Source: Apple Developer Documentation — Supporting Universal Links
.onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
    guard let url = activity.webpageURL else { return }
    handleUniversalLink(url)
}

private func handleUniversalLink(_ url: URL) {
    // tithe.app/invite/{token}
    let components = url.pathComponents
    guard components.count >= 3,
          components[1] == "invite" else { return }
    let token = components[2]
    Task { await communityService.resolveInviteToken(token) }
}
```

### Pattern 6: Deferred Deep Link — Token Persistence for New Users

**What:** When a new user taps an invite link and installs the app, the invite token parameter must survive the App Store redirect. iOS does not pass URL parameters through the App Store install. The standard pattern: the web landing page writes the token to a Firestore document keyed by a short-lived session ID stored in the redirect URL. On first launch, if no Universal Link fires, the app calls a Cloud Function with available device context to retrieve the pending token.

**Flow:**
1. Sender taps "Invite" → Cloud Function generates `inviteTokens/{token}` doc with `fromUid`, `expiresAt` (48h TTL)
2. Landing page at `tithe.app/invite/{token}` — if app installed, Universal Link fires immediately. If not, page writes `pendingInstalls/{clickId}` = `{token}` and redirects to App Store.
3. On first app launch after install, Cloud Function `resolvePendingInstall` is called with available identifiers. If match found, auto-creates connection.

**Confidence note:** The exact device-identifier matching strategy for step 3 is MEDIUM confidence — Apple's privacy restrictions (Private Relay, ATT) make deterministic fingerprinting unreliable. The most reliable fallback is to store the token in the redirect URL itself and have the landing page write it to a Firestore `pendingInstalls` collection, then look it up on first launch using a UUID the landing page can pass via the App Store campaign token mechanism (SKAdNetwork). For v1, an acceptable simplification is: deferred install just shows an empty community tab with no auto-connection; the user can manually re-tap the invite link after install.

### Pattern 7: Animated Stats Counter (slot-machine style)

**What:** iOS 17 provides `.contentTransition(.numericText())` as a native solution for animating number changes in Text views.

**When to use:** COMM-01 animated counter transitions.

**Example:**
```swift
// Source: sarunw.com/posts/animating-number-changes-in-swiftui
Text("\(stats.totalHoursFocused, format: .number)")
    .contentTransition(.numericText())
    .animation(.spring(duration: 0.4), value: stats.totalHoursFocused)
```

### Pattern 8: Breathing Glow Animation

**What:** A looping `withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true))` drives a `@State var glowOpacity: Double` between 0.3 and 1.0 on a Court Green shadow overlay.

**Example:**
```swift
// Source: SwiftUI animation docs + community patterns
@State private var isGlowing = false

Circle()
    .fill(TitheColors.courtGreen)
    .shadow(color: TitheColors.courtGreen.opacity(isGlowing ? 0.8 : 0.2), radius: isGlowing ? 16 : 4)
    .animation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: isGlowing)
    .onAppear { isGlowing = stats.liveMemberCount > 0 }
    .onChange(of: stats.liveMemberCount) { _, count in
        isGlowing = count > 0
    }
```

### Anti-Patterns to Avoid

- **Creating listeners in View init or body:** Listeners must live in a service/ViewModel, not in View body — SwiftUI recreates Views on every state change.
- **Retaining ListenerRegistration without removing:** Always store the handle and call `.remove()` in `stopListening()`.
- **Client writing isInSession directly:** Even with good intentions, the client must never write this field — security rules enforce it.
- **Serving AASA without `appAssociation: NONE`:** Firebase Hosting auto-generates an empty AASA if this flag is absent, which iOS will download instead of the real file and break Universal Links.
- **Using Firebase Dynamic Links:** Shut down August 25, 2025 — already noted in REQUIREMENTS.md as out of scope.
- **Querying all users for live member count:** Use the rollup document `stats/global.liveMemberCount`; never query the full `users` collection client-side.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Distributed high-write counter | Increment a single Firestore doc | Shard subcollection + scheduled rollup | Single doc caps at 1 sustained write/sec; shards needed at scale |
| Field-level write protection | Custom validation in app | Firestore security rules + admin SDK bypass | Rules are enforced server-side; client code is bypassable |
| Universal Link routing | Custom URL scheme parser | `onContinueUserActivity(NSUserActivityTypeBrowsingWeb)` | Native iOS mechanism — handles cold/warm launch correctly |
| Animated number display | Custom digit-flip animation | `.contentTransition(.numericText())` (iOS 17+) | Native, performant, zero code |
| AASA self-hosting infrastructure | Custom HTTPS server | Firebase Hosting | Already in project; correct Content-Type headers with 2-line config |

**Key insight:** Firestore's admin SDK bypass is the cornerstone of COMM-04 — you cannot replicate this with client-side rules alone. All `isInSession` writes must route through Cloud Functions.

---

## Common Pitfalls

### Pitfall 1: AASA Not Picked Up by iOS
**What goes wrong:** Universal Links silently fall back to Safari — the app never receives the link.
**Why it happens:** iOS downloads AASA at install time, not on every open. If the file is wrong at install time, it won't work until the app is reinstalled. Also: Firebase Hosting auto-generates an empty AASA unless `appAssociation: NONE` is set.
**How to avoid:** Set `"appAssociation": "NONE"` in `firebase.json`. Serve AASA at BOTH `/.well-known/apple-app-site-association` AND `/apple-app-site-association` (iOS checks both). Verify `Content-Type: application/json` in response headers.
**Warning signs:** Tapping `tithe.app/invite/...` opens Safari instead of the app. Check with `xcrun simctl openurl booted "https://tithe.app/invite/test"` on simulator.

### Pitfall 2: Listener Leaks on Tab Revisit
**What goes wrong:** Multiple snapshot listeners accumulate with each Community tab visit, causing duplicate state updates and Firestore read charges.
**Why it happens:** `onAppear` fires every time the tab is selected, not just on first appear. If `startListening()` doesn't guard against double-subscription, a second listener is added without removing the first.
**How to avoid:** Guard `startListening()` with a nil check: `guard statsListener == nil else { return }`. Always call `stopListening()` in `onDisappear`.
**Warning signs:** Stats update twice simultaneously; Firestore usage shows 2x expected reads.

### Pitfall 3: Client Writes Rejected — Partial Update Confusion
**What goes wrong:** iOS client calls `Firestore.document("users/{uid}").updateData(["displayName": "..."])` and gets a permission denied error because the security rule also catches benign updates that don't include `isInSession`.
**Why it happens:** Firestore `updateData` only sends the fields specified. The rule `!request.resource.data.keys().hasAny(['isInSession'])` checks the INCOMING write payload, not the full doc. A `displayName` update will NOT contain `isInSession`, so it passes. The issue only occurs if code accidentally includes `isInSession` in a client update.
**How to avoid:** Never include `isInSession` in any client-side `updateData` call. Namespace the security rule to the specific document path (`/users/{uid}`) so other collections aren't affected.
**Warning signs:** Unexpected permission-denied errors on user profile updates.

### Pitfall 4: `appAssociation: NONE` Missing — Empty AASA Served
**What goes wrong:** Firebase Hosting silently serves an empty `{"applinks":{}}` file at both AASA paths, overriding the real file in the `public/` directory.
**Why it happens:** Firebase Hosting has built-in AASA generation for Dynamic Links compatibility. Even post-Dynamic-Links shutdown, this behavior may persist.
**How to avoid:** Explicitly set `"appAssociation": "NONE"` in `firebase.json`'s `hosting` section.
**Warning signs:** `curl https://tithe.app/.well-known/apple-app-site-association` returns `{}` or an empty applinks block.

### Pitfall 5: Deferred Deep Link Token Lost for New Users
**What goes wrong:** New user installs app from App Store after tapping invite link; app opens to empty community tab with no auto-connection.
**Why it happens:** Universal Links cannot carry parameters through the App Store redirect — iOS drops all path info when redirecting to the store.
**How to avoid:** For v1, design the flow to gracefully handle this: after install + onboarding + sign-in, show a prompt "Did someone invite you? Enter their name to connect." OR store the token in `UserDefaults` on the landing page via a Firestore-backed lookup on first launch. The server-side token storage pattern is the correct long-term solution, but adds complexity.
**Warning signs:** QA testers report "nothing happened" after fresh install from invite link.

### Pitfall 6: Scheduled Rollup Function Doubles Stats
**What goes wrong:** Stats in `stats/global` grow faster than actual usage; rollup seems to double-count.
**Why it happens:** The rollup function sums shard deltas and increments `totalHoursFocused` by that delta — but if the shard reset (zeroing deltas) fails atomically, the next rollup re-counts the same delta.
**How to avoid:** Use a Firestore batch write to increment the rollup AND zero the shards in the same atomic operation. Use `FieldValue.increment()` on the rollup (not a read-modify-write) so concurrent rollup invocations don't double-count.
**Warning signs:** Stats grow at 2x the rate of actual sessions.

---

## Code Examples

Verified patterns from official and authoritative sources:

### Universal Links — SwiftUI Handler
```swift
// Source: Apple Developer Documentation (onContinueUserActivity)
// Place on the root WindowGroup body in TitheApp.swift
.onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
    guard let url = activity.webpageURL else { return }
    let pathComponents = url.pathComponents
    guard pathComponents.count >= 3,
          pathComponents[1] == "invite" else { return }
    let token = pathComponents[2]
    Task { await communityService.resolveInviteToken(token) }
}
```

### Firestore Security Rule — isInSession Protection
```
// Source: firebase.google.com/docs/firestore/security/rules-fields
match /users/{uid} {
  allow read: if request.auth != null;
  allow write: if request.auth.uid == uid
    && !request.resource.data.keys().hasAny(['isInSession']);
}

// Cloud Functions (admin SDK) bypass this rule entirely — privileged writes
```

### Cloud Function v2 — onSchedule Rollup
```javascript
// Source: firebase.google.com/docs/functions/schedule-functions
const { onSchedule } = require("firebase-functions/v2/scheduler");

exports.rollupStats = onSchedule(
  { schedule: "every 5 minutes", region: "us-central1" },
  async () => {
    const db = admin.firestore();
    const shards = await db.collection("stats/shards").get();
    let hoursDelta = 0, redirectDelta = 0;
    shards.forEach(doc => {
      const d = doc.data();
      hoursDelta += d.hoursDelta || 0;
      redirectDelta += d.redirectDelta || 0;
    });
    const batch = db.batch();
    batch.update(db.doc("stats/global"), {
      totalHoursFocused: admin.firestore.FieldValue.increment(hoursDelta),
      totalRedirected: admin.firestore.FieldValue.increment(redirectDelta),
      updatedAt: admin.firestore.FieldValue.serverTimestamp()
    });
    shards.forEach(doc => batch.update(doc.ref, { hoursDelta: 0, redirectDelta: 0 }));
    await batch.commit();
  }
);
```

### Cloud Function v2 — onDocumentWritten Session Trigger
```javascript
// Source: firebase.google.com/docs/functions/firestore-events
const { onDocumentWritten } = require("firebase-functions/v2/firestore");

exports.onSessionEvent = onDocumentWritten(
  { document: "users/{uid}/sessionEvents/{eventId}", region: "us-central1" },
  async (event) => {
    const data = event.data?.after?.data();
    if (!data) return;
    const isInSession = data.type === "start";
    await admin.firestore()
      .collection("users").doc(event.params.uid)
      .update({ isInSession });
  }
);
```

### Firestore Real-Time Listener with Cleanup
```swift
// Source: Firebase iOS SDK documentation
var listener: ListenerRegistration?

// Start
listener = Firestore.firestore()
    .document("stats/global")
    .addSnapshotListener { snapshot, error in
        guard let data = snapshot?.data() else { return }
        // update published state
    }

// Stop — call from onDisappear / scenePhase .background
listener?.remove()
listener = nil
```

### SwiftUI Numeric Text Animation (iOS 17+)
```swift
// Source: sarunw.com/posts/animating-number-changes-in-swiftui
Text("\(displayValue)")
    .contentTransition(.numericText())
    .animation(.spring(duration: 0.4), value: displayValue)
```

### Tab Bar — Icons Only, Court Green Tint
```swift
// Source: Apple SwiftUI documentation
TabView(selection: $selectedTab) {
    dashboardTab.tag(0)
    communityTab.tag(1)
}
.tint(TitheColors.courtGreen)
// Icons only: tabItem { Image(systemName: "...") } — no Text() inside tabItem
```

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Firebase Dynamic Links | Universal Links + AASA hosted on custom domain | August 2025 (Dynamic Links shutdown) | Manual AASA hosting required; no SDK magic |
| Manual digit animation | `.contentTransition(.numericText())` | iOS 17 (WWDC 2023) | Zero-code animated number changes |
| onDocumentCreated / onDocumentUpdated separately | `onDocumentWritten` (v2) covers create+update+delete | Cloud Functions v2 | Simpler trigger setup |
| AppDelegate scene callbacks for Universal Links | SwiftUI `.onContinueUserActivity` modifier | SwiftUI 2.0+ | Cleaner integration with @main App struct |

**Deprecated/outdated:**
- Firebase Dynamic Links: Shut down August 25, 2025 — do not use. Universal Links + AASA is the replacement.
- Cloud Functions v1 (`functions.firestore.document(...).onWrite()`): v2 API preferred for new functions; existing v1 Plaid functions are fine but new community functions should use v2.

---

## Open Questions

1. **Deferred deep link reliability for new users**
   - What we know: Universal Links cannot carry parameters through App Store installs. Server-side token + device identifier matching is the standard pattern but has reliability issues with Apple privacy (Private Relay).
   - What's unclear: Whether a simple TTL-based Firestore token store + on-launch fetch (without fingerprinting) is sufficient for v1 acceptance, or whether QA will require deterministic match.
   - Recommendation: Implement graceful fallback — if deferred link fails, show a manual invite code entry field in the Community empty state. Document the limitation clearly in App Store review notes.

2. **App Store review account — Cloud Function keepAlive schedule**
   - What we know: A Cloud Function keeping `isInSession: true` on a pre-seeded account is required per CONTEXT.md success criteria.
   - What's unclear: Exact schedule interval (every 5 min? every 30 min?) and whether this function should also seed aggregate stats.
   - Recommendation: Run every 15 minutes via `onSchedule`. Write `isInSession: true` + reset `lastSessionAt` to `now`. Also seed `stats/global` with reasonable aggregate values on deploy.

3. **Username search Firestore query**
   - What we know: User decided basic username search is in scope. Firestore doesn't support native full-text search.
   - What's unclear: Whether prefix matching (`displayName >= query && displayName <= query + '\uf8ff'`) is sufficient UX, or if Algolia/Typesense is needed.
   - Recommendation: Use Firestore range query for prefix match on `displayName` (case-sensitive limitation is acceptable for v1 where user count is small). Add `displayName_lowercase` field to enable case-insensitive prefix search. No external search service needed at this scale.

---

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | XCTest (existing TitheTests target) |
| Config file | Xcode project — TitheTests target |
| Quick run command | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:TitheTests/CommunityServiceTests` |
| Full suite command | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16'` |

### Phase Requirements → Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| COMM-01 | Aggregate stats parse and publish from Firestore snapshot data | unit | `xcodebuild test ... -only-testing:TitheTests/CommunityServiceTests/test_stats_parsesFromFirestoreData` | ❌ Wave 0 |
| COMM-02 | Friends list sorted: active first, then alphabetical | unit | `xcodebuild test ... -only-testing:TitheTests/CommunityServiceTests/test_friends_sortedActiveFirst` | ❌ Wave 0 |
| COMM-03 | Invite token URL parsed correctly from Universal Link path | unit | `xcodebuild test ... -only-testing:TitheTests/CommunityServiceTests/test_inviteToken_parsedFromURL` | ❌ Wave 0 |
| COMM-04 | Security rules deny client isInSession write | manual | Firebase Console Rules Playground | N/A |
| COMM-05 | Listener nil after stopListening() | unit | `xcodebuild test ... -only-testing:TitheTests/CommunityServiceTests/test_listeners_removedOnStop` | ❌ Wave 0 |

### Sampling Rate
- **Per task commit:** `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:TitheTests/CommunityServiceTests`
- **Per wave merge:** `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16'`
- **Phase gate:** Full suite green before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] `TitheTests/CommunityServiceTests.swift` — covers COMM-01, COMM-02, COMM-03, COMM-05
- [ ] `TitheTests/CommunityModelsTests.swift` — CommunityStats + FriendStatus parsing from Firestore mock data

---

## Sources

### Primary (HIGH confidence)
- [firebase.google.com/docs/firestore/solutions/counters](https://firebase.google.com/docs/firestore/solutions/counters) — distributed counter shard pattern
- [firebase.google.com/docs/functions/firestore-events](https://firebase.google.com/docs/functions/firestore-events) — onDocumentWritten v2 syntax
- [firebase.google.com/docs/functions/schedule-functions](https://firebase.google.com/docs/functions/schedule-functions) — onSchedule v2 syntax
- [firebase.google.com/docs/firestore/security/rules-fields](https://firebase.google.com/docs/firestore/security/rules-fields) — field-level security rules, hasAny() pattern
- [firebase.google.com/support/guides/app-links-universal-links](https://firebase.google.com/support/guides/app-links-universal-links) — AASA format, firebase.json config with appAssociation NONE
- [firebase.google.com/docs/hosting/full-config](https://firebase.google.com/docs/hosting/full-config) — Firebase Hosting headers configuration
- [sarunw.com/posts/animating-number-changes-in-swiftui](https://sarunw.com/posts/animating-number-changes-in-swiftui) — `.contentTransition(.numericText())` iOS 17 pattern

### Secondary (MEDIUM confidence)
- [WebSearch verified] `appAssociation: NONE` requirement — confirmed by multiple Firebase GitHub issues (#1169, #2134) and community tutorials
- [WebSearch verified] Admin SDK bypasses security rules — confirmed by Firebase official blog post "7 tips on Firebase security rules and the Admin SDK"
- [WebSearch verified] Server-side deferred deep link token pattern — confirmed by Adapty, Branch, and AppsFlyer documentation

### Tertiary (LOW confidence)
- Deferred deep link device-identifier matching reliability on iOS 16+ with Private Relay — single-source (AppsFlyer) without official Apple confirmation

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — all libraries already in project; no new dependencies
- Architecture: HIGH — patterns sourced from Firebase official docs and existing codebase conventions
- AASA/Universal Links: HIGH — verified against Firebase migration guide and Apple docs
- Distributed counters: HIGH — Firebase official docs confirmed
- Deferred deep link (new user flow): MEDIUM — server-side token pattern is standard, but reliability for fingerprint-free matching is LOW
- Pitfalls: HIGH — most derived from official docs + known Firebase Hosting AASA quirk

**Research date:** 2026-04-09
**Valid until:** 2026-07-09 (stable ecosystem; Firebase SDK pinned to 11.x)
