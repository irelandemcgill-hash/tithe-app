# Technology Stack

**Project:** Tithe iOS App — Milestone: v2.0 Full V1 Product
**Researched:** 2026-04-01
**Scope:** Additive research for new v2.0 features only. Does NOT re-research SwiftUI, Plaid LinkKit, HealthKit, FamilyControls / ManagedSettings / DeviceActivity, TitheDesignSystem, UserDefaults App Group cross-target communication, or KeychainAccess — those are settled in the prior STACK.md (2026-03-22).

---

## Existing Stack (Settled — Do Not Change)

| Technology | Status | Notes |
|------------|--------|-------|
| Plaid LinkKit SDK v5.6.1 | SPM, locked | Only SPM package currently in project |
| FamilyControls / ManagedSettings / DeviceActivity | Native iOS frameworks | APPROVED entitlement as of 2026-03-31 |
| HealthKit | Native iOS framework | Queries + mock in DEBUG |
| KeychainAccess (kishikawakatsumi) | SPM, existing | Plaid token storage |
| UserDefaults (App Group) | Native | `group.com.takeyourtithe.tithe` shared container |
| Firebase Cloud Functions (Node.js 20) | Backend, existing | `firebase-admin ^12.0.0`, `firebase-functions ^5.0.0`, `plaid ^26.0.0` |
| TitheDesignSystem | Internal | Color/typography tokens |

---

## New Stack — v2.0 Additions

### 1. Firebase iOS SDK (FirebaseAuth + FirebaseFirestore)

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| FirebaseAuth | 11.x (pinned to `firebase-ios-sdk` 11.x tag) | Sign in with Apple credential exchange, `Auth.auth().currentUser`, `authStateDidChangeListeners` | Firebase is already in the backend (`firebase-admin`, `firebase-functions`). FirebaseAuth on the iOS client closes the loop: the nonce-based Sign in with Apple flow calls `OAuthProvider.appleCredential(withIDToken:rawNonce:fullName:)` then `Auth.auth().signIn(with:)`. No additional backend auth plumbing needed. |
| FirebaseFirestore | 11.x (same `firebase-ios-sdk` package) | UserProfile document, community aggregate stats, friends layer, session write confirmation for `isInSession` anti-spoof | Already the project's Firestore (`tithe-app-192e5`, Blaze plan). iOS SDK completes the read path the backend Cloud Functions write to. |

**Version rationale:** Firebase iOS SDK 12.x requires **Xcode 16.2+ and Swift 6.0 toolchain**. SDK 11.x maintains iOS 13+ minimum (sufficient for this project's iOS 17+ target) and works with Xcode 15/16. Use `upToNextMinor(from: "11.0.0")` to stay on the 11.x line until a controlled Xcode upgrade. If you are already on Xcode 16.2+, pinning to the latest `11.x` tag is still preferred over 12.x until Swift 6 strict concurrency is addressed project-wide.

**Critical constraint — Firestore binary vs source:** The default SPM installation of FirebaseFirestore uses a binary distribution (XCFramework). This is the correct path for Tithe. Do NOT use `FIREBASE_SOURCE_FIRESTORE` unless specifically targeting visionOS. Binary distribution builds faster and avoids the source-build SPM issues documented in Firebase's own docs.

**FirebaseFirestoreSwift note:** In Firebase SDK 11+, `FirebaseFirestoreSwift` (the extension SDK) is deprecated. All Codable/`@DocumentID` APIs are now in `FirebaseFirestore` directly. Import only `FirebaseFirestore` — do not add `FirebaseFirestoreSwift` as a separate product.

**SPM package to add:**
```
URL: https://github.com/firebase/firebase-ios-sdk.git
Version: upToNextMinor(from: "11.0.0")
Products to link (main target only): FirebaseAuth, FirebaseFirestore
```

**Linker flag:** Add `-ObjC` to the main target's Other Linker Flags. FirebaseAuth requires this.

---

### 2. Sign in with Apple (Native — No New Package)

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| AuthenticationServices | Native (iOS 17+) | `ASAuthorizationAppleIDProvider`, `ASAuthorizationController`, nonce generation | Built into iOS. Provides the identity token that Firebase Auth exchanges for a Firebase credential. |
| CryptoKit | Native (iOS 13+) | SHA256 nonce hashing | Required by Apple to prevent replay attacks in the SIWA flow. |

**No new SPM package.** Both frameworks ship with iOS 17. The implementation pattern is:
1. Generate a random nonce (hex string).
2. Hash it with SHA256 (CryptoKit) and set on the `ASAuthorizationAppleIDRequest`.
3. Store the raw nonce.
4. In the delegate callback, call `OAuthProvider.appleCredential(withIDToken:rawNonce:fullName:)` and sign into Firebase.

**Apple capability:** Add "Sign in with Apple" capability to the main target in Xcode (Signing & Capabilities). This is a project-side configuration, not a package.

**UserProfile creation:** On first sign-in, write the UserProfile document to Firestore using the Firebase UID as the document ID. On subsequent sign-ins, read the existing document.

---

### 3. SwiftData (Main App Only — Extensions Excluded)

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| SwiftData | Native (iOS 17+) | `UserProfile`, `Session`, `FocusSchedule`, `AlgorithmAudit` model persistence | Queryable structured data for v2.0 features. Replaces ad-hoc UserDefaults serialization for these four entity types only. |

**Why SwiftData now (despite prior STACK.md caution):** The prior research (2026-03-22) correctly recommended against SwiftData for session stats because the data was scalar (streak integers, totals) and because of extension race conditions. The v2.0 scope changes the calculus: `UserProfile`, `FocusSchedule`, and `AlgorithmAudit` are structured, queryable entities with relationships that do not belong in UserDefaults. The iOS 18 refactor resolved the most critical crash bugs documented in iOS 17. Tithe targets iOS 17+ but real-world usage will be iOS 18+ at launch.

**Architecture boundary — this is non-negotiable:**

```
Main app target → SwiftData (ModelContainer)
DeviceActivityMonitorExtension → UserDefaults (App Group) only
ShieldConfigExtension → No persistence needed
ShieldActionExtension → No persistence needed
```

Extensions have a 6MB memory cap and a short process lifetime. Never create a `ModelContainer` in any extension. The App Group UserDefaults bridge (already in place) remains the cross-target communication mechanism. SwiftData is the main app's private persistence layer only.

**What goes in SwiftData vs UserDefaults:**

| Entity | Storage | Reason |
|--------|---------|--------|
| `UserProfile` (uid, email, name, joinDate, subscriptionTier) | SwiftData | Structured, queried by Auth state |
| `Session` (duration, startTime, consequence, wasCompleted, source) | SwiftData | Queryable for history screen + community stats |
| `FocusSchedule` (name, days, startTime, endTime, appList) | SwiftData | Relationship to app lists, queryable by day |
| `AlgorithmAudit` (platform, responses, completedAt) | SwiftData | Periodic check-in queries |
| Active session state (isRunning, duration, selectedApps) | UserDefaults (App Group) | Cross-target communication, unchanged |
| Streak, total sessions, focus hours (display counters) | UserDefaults (App Group) | Low-latency extension read, unchanged |
| Focus enforcement flags (broke_session, session_ended) | UserDefaults (App Group) | Extension writes only, unchanged |

**iOS 17 known issue:** SwiftData performance on iOS 17 was poor; Apple acknowledged this and advised testing on iOS 18. Given the 4-week timeline and iOS 17+ target, include a release note that session history analytics require iOS 18 for full performance, or use `@available(iOS 18, *)` gating on `@Query`-heavy views if needed.

**No SPM package required.** SwiftData is a native framework.

---

### 4. StoreKit 2 (Native — No RevenueCat)

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| StoreKit 2 | Native (iOS 17+) | Subscription paywall ($9.99/mo, $79.99/yr), 14-day trial, entitlement gating | Native framework, no new SPM dependency. StoreKit 2 is fully capable for a two-product subscription model. RevenueCat adds analytics and remote paywall config — valuable at scale, overkill for a solo developer's v1 launch. |

**Implementation pattern:**
- `Product.products(for:)` to fetch the two SKUs from App Store Connect.
- `product.purchase()` with async/await for the transaction.
- `Transaction.updates` async sequence as a long-lived Task in the app's `@main` entry point to catch renewals, revocations, and cross-device purchases.
- `Transaction.currentEntitlements` on app launch + foreground to verify entitlement status.
- `subscriptionStatusTask` modifier (iOS 17) for SwiftUI integration.

**Product IDs to configure in App Store Connect:**
- `com.takeyourtithe.tithe.monthly` ($9.99/mo)
- `com.takeyourtithe.tithe.annual` ($79.99/yr)

Both products need a 14-day free trial configured in App Store Connect, not in code.

**Testing:** Use Xcode StoreKit Configuration File (`.storekit` file) for local sandbox testing. No TestFlight or App Store review required for basic purchase flow validation.

**No new SPM package required.** StoreKit is a native framework.

---

### 5. EventKit (Native — No New Package)

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| EventKit | Native (iOS 17+) | Read-only Google Calendar event fetching for scheduled focus window suggestions | Native framework. Read-only access is sufficient for Tithe's use case (suggesting focus windows that align with calendar gaps). |

**Access level:** Request `requestFullAccessToEvents()` (iOS 17 API). Full access is required for reading existing events — "write-only" access only covers creating new events without prompting. Add `NSCalendarsFullAccessUsageDescription` to `Info.plist`.

**Scope:** Settings-only opt-in. User enables Google Calendar integration in Settings, `EKEventStore.requestFullAccessToEvents()` is called once, authorization state is stored in UserDefaults. Do not request calendar access during onboarding.

**Architecture:** Create a single `EKEventStore` instance and hold it in a service (`CalendarService`). Reuse this instance — creating multiple `EKEventStore` instances per request is documented as a performance problem. Follow the protocol-based mock injection pattern already in the project.

**SwiftUI limitation acknowledged:** `EKEvent` objects do not trigger SwiftUI Observation. Map fetched events to a simple `CalendarEvent` value type and publish those from the `CalendarService` via `@Published` or `Observation`. Do not attempt to pass `EKEvent` objects into view state.

**No new SPM package required.** EventKit ships with iOS.

---

### 6. Community Invite Links — Universal Links (NOT Firebase Dynamic Links)

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Universal Links (iOS native) | iOS 9+ | Community friend invite links (`tithe.app/invite/[token]`) | Firebase Dynamic Links shut down on August 25, 2025. Do not add `FirebaseDynamicLinks` — the SDK is removed from Firebase iOS SDK 12+ and the service no longer functions. Universal Links are Apple's recommended replacement and sufficient for Tithe's use case (invite-only friend connections, no deferred deep linking required). |

**Implementation requirements:**
1. Host an `apple-app-site-association` (AASA) file at `https://tithe.app/.well-known/apple-app-site-association` (or your production domain). Must be served over HTTPS with `Content-Type: application/json`, no redirect.
2. Add `Associated Domains` capability in Xcode, add `applinks:tithe.app`.
3. Handle the universal link in `UIApplicationDelegate.application(_:continue:restorationHandler:)` or SwiftUI's `.onOpenURL` modifier.
4. Generate invite tokens server-side in a Cloud Function, write to Firestore, decode in-app when the universal link is followed.

**GoDaddy hosting:** The project uses GoDaddy. Ensure the AASA file is served with the correct `Content-Type` header. GoDaddy's default file serving may require a `.htaccess` rule or a custom MIME type configuration. Test with Apple's CDN fetch: `https://app-site-association.cdn-apple.com/a/v1/tithe.app`.

**No new SPM package required.**

---

### 7. Firestore Distributed Counters (Cloud Function pattern)

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Firestore (existing) | — | Community aggregate stats (total focus hours, live active sessions, weekly streak leaders) | Already in the stack. The distributed counter pattern is a Firestore document design choice, not a new dependency. |

**Pattern for community stats:** The `isInSession` field on a user document is written by Cloud Function only (anti-spoof requirement from PROJECT.md). Community aggregate counters (total sessions today, collective focus hours) use the distributed counter shard pattern: a `community/stats` document with a `shards` subcollection. Each shard accepts one write/second; 10 shards supports 10 concurrent session completions/second.

**Read-time aggregation alternative:** Firestore's native `count()`, `sum()`, and `average()` aggregation queries are available. For community stats that don't need real-time updates (e.g., "total focus hours this week" displayed on a Community tab), use `getAggregateFromServer()` with a `sum` aggregation rather than maintaining distributed counters manually. Simpler to implement, no shard management.

**Recommendation:** Use native Firestore aggregation queries for display stats (simple reads). Use the distributed counter shard pattern only for the "live active sessions" counter that updates on every session start/end — this is the high-write case that needs sharding.

**No new SPM package or Cloud Functions runtime upgrade required.** Uses existing `firebase-admin ^12.0.0` on the backend and `FirebaseFirestore` iOS SDK (already being added above).

---

### 8. Backend: Cloud Functions additions for v2.0

The existing Cloud Functions runtime (Node.js 20, `firebase-admin ^12.0.0`, `firebase-functions ^5.0.0`) needs two additions:

| Addition | Type | Purpose |
|----------|------|---------|
| `plaid` Transfer API endpoint | New function in `index.js` | Plaid ACH Transfer: `transferCreate` after the existing `exchangePublicToken` flow |
| `isInSession` writer | New function in `index.js` | Called by the iOS app when a session starts/ends; writes to the user's Firestore document. Client cannot write this field directly (anti-spoof). |

**No new npm packages needed.** The `plaid` package (`^26.0.0`) already in `package.json` includes the Transfer API.

---

## Alternatives Considered

| Category | Recommended | Alternative | Why Not |
|----------|-------------|-------------|---------|
| Auth provider | FirebaseAuth + Sign in with Apple | Email/Password only | Apple requires SIWA for apps that support social login; email/password alone is permitted but inconsistent with PROJECT.md decision log |
| Auth provider | FirebaseAuth | Supabase Auth | Firebase is already the backend (Firestore, Cloud Functions). Adding Supabase Auth creates a split auth/database infrastructure with no benefit |
| Persistence (structured) | SwiftData (main app only) | CoreData | CoreData is mature but requires 200+ lines of boilerplate. SwiftData is the current Apple-recommended path for iOS 17+ apps and integrates directly with `@Observable`. The iOS 17 performance bugs are mitigated by iOS 18 fixes; real-world Tithe users will be on iOS 18+ by launch |
| Persistence (structured) | SwiftData (main app only) | GRDB | GRDB v7 requires Swift 6.1+ / Xcode 16.3+ — a toolchain risk on a 4-week timeline. Excellent library, revisit for v3 if SwiftData proves unstable |
| Subscription SDK | Native StoreKit 2 | RevenueCat | RevenueCat adds remote paywall config and analytics — valuable at scale. For a two-SKU paywall on a 4-week timeline, native StoreKit 2 is sufficient and eliminates a third-party dependency with its own update cycle |
| Invite links | Universal Links | Firebase Dynamic Links | Firebase Dynamic Links shut down August 25, 2025. SDK removed in Firebase iOS SDK 12+. Not viable |
| Invite links | Universal Links | Branch.io | Branch is enterprise-grade with attribution analytics. Tithe needs invite links only — no install attribution, no deferred deep linking. Branch adds cost and complexity that Universal Links handles for free |
| Invite links | Universal Links | Custom redirect server | Valid option, but Universal Links achieves the same result with Apple's native verification infrastructure. Custom server adds operational overhead |
| Community counters | Firestore native aggregation + distributed shards for hot path | Firebase Distributed Counter extension | Extension adds operational complexity (Cloud Function background worker). For Tithe's scale at launch, the in-SDK shard pattern is sufficient |

---

## Installation

```bash
# In Xcode: File > Add Package Dependencies
# Package URL: https://github.com/firebase/firebase-ios-sdk.git
# Dependency Rule: Up to Next Minor Version, 11.0.0
#
# Products to add to MAIN TARGET ONLY:
#   - FirebaseAuth
#   - FirebaseFirestore
#
# Do NOT add Firebase products to extension targets.
# Do NOT add FirebaseFirestoreSwift (deprecated, merged into FirebaseFirestore).
# Do NOT add FirebaseDynamicLinks (shut down Aug 25, 2025; removed from SDK 12+).
```

```
# Build setting — Main target only:
# Other Linker Flags: -ObjC
# Required by FirebaseAuth for proper Objective-C category loading.
```

```bash
# No changes to backend package.json needed for v2.0 features.
# Plaid Transfer API is already available via plaid ^26.0.0.
# Add new function handlers to existing index.js.
```

```
# Xcode Capabilities to add (main target):
# - Sign in with Apple
# - Associated Domains: applinks:tithe.app (for Universal Links)
#
# Info.plist keys to add:
# - NSCalendarsFullAccessUsageDescription (EventKit)
```

---

## Known Risks

| Risk | Severity | Mitigation |
|------|----------|------------|
| SwiftData iOS 17 performance regressions (known Apple-acknowledged issue) | Medium | Target iOS 18 for `@Query`-heavy views if needed. SwiftData in main app only — extensions unaffected. Accept limited history analytics on iOS 17. |
| Firebase SDK 11.x → 12.x breaking change requires Swift 6 / Xcode 16.2+ | Low | Pin to `upToNextMinor(from: "11.0.0")`. Defer SDK 12 upgrade until Xcode upgrade is planned. |
| AASA file caching — Universal Links changes take effect only on app install/update | Medium | Set up AASA correctly before first TestFlight build. Changes post-release require App Store update to propagate. Test in developer mode during development. |
| GoDaddy AASA serving — incorrect Content-Type can silently break Universal Links | High | Verify AASA serving with `swcutil dl -d tithe.app` and Apple's CDN validator before TestFlight submission. Configure MIME type explicitly if needed. |
| `isInSession` anti-spoof: client must not write directly | High | Firestore security rules must deny client writes to `isInSession` field. Cloud Function is the only writer. Implement Firestore rules before community tab ships. |
| StoreKit 2 `Transaction.updates` task must start at app launch | Medium | Start `Task { for await update in Transaction.updates { ... } }` in `TitheApp.init()` or `.task` on the root view. Missing this causes missed renewal events. |
| Apple private relay email — user may not share real email | Low | Store Apple's relay address as-is. Do not attempt to validate or normalize Apple-provisioned relay addresses. |

---

## Sources

- [Firebase Apple SDK Release Notes](https://firebase.google.com/support/release-notes/ios) — confirmed 11.x / 12.x minimum requirements (HIGH confidence)
- [firebase/firebase-ios-sdk GitHub Releases](https://github.com/firebase/firebase-ios-sdk/releases) — latest stable 12.11.0, March 2025 (HIGH confidence)
- [Firebase — Authenticate Using Apple](https://firebase.google.com/docs/auth/ios/apple) — nonce flow, `OAuthProvider.appleCredential` (HIGH confidence)
- [Firebase — SwiftPackageManager.md](https://github.com/firebase/firebase-ios-sdk/blob/main/SwiftPackageManager.md) — binary vs source Firestore (HIGH confidence)
- [Apple — EventKit documentation](https://developer.apple.com/documentation/eventkit) — `requestFullAccessToEvents`, `NSCalendarsFullAccessUsageDescription` (HIGH confidence)
- [Apple — Accessing Calendar using EventKit and EventKitUI](https://developer.apple.com/documentation/EventKit/accessing-calendar-using-eventkit-and-eventkitui) (HIGH confidence)
- [Apple — Configuring an associated domain](https://developer.apple.com/documentation/xcode/configuring-an-associated-domain) — AASA, `applinks:` prefix (HIGH confidence)
- [Apple — StoreKit Transaction.updates](https://developer.apple.com/documentation/storekit/transaction/updates) (HIGH confidence)
- [Firebase Dynamic Links Deprecation FAQ](https://firebase.google.com/support/dynamic-links-faq) — confirmed shutdown August 25, 2025 (HIGH confidence)
- [Firestore Distributed Counters](https://firebase.google.com/docs/firestore/solutions/counters) — shard pattern (HIGH confidence)
- [Firestore Aggregation Queries](https://firebase.google.com/docs/firestore/query-data/aggregation-queries) — `count()`, `sum()`, `average()` (HIGH confidence)
- [SwiftData Updates — Apple Developer Documentation](https://developer.apple.com/documentation/updates/swiftdata) — iOS 17/18 known issues (HIGH confidence)
- [fatbobman.com — SwiftData 2025](https://fatbobman.com/en/weekly/issue-116/) — stability assessment (MEDIUM confidence)
- [Michael Tsai — SwiftData and Core Data at WWDC25](https://mjtsai.com/blog/2025/06/19/swiftdata-and-core-data-at-wwdc25/) — ongoing stability concerns (MEDIUM confidence)
- [RevenueeCat — iOS In-App Subscription Tutorial with StoreKit 2](https://www.revenuecat.com/blog/engineering/ios-in-app-subscription-tutorial-with-storekit-2-and-swift/) — native StoreKit 2 sufficiency assessment (MEDIUM confidence)
- [iOS Universal Links Implementation Guide 2026](https://www.reversebits.tech/blog/ios-universal-links/) — AASA setup, GoDaddy considerations (MEDIUM confidence)
