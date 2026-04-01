# Project Research Summary

**Project:** Tithe iOS App — v2.0 Full V1 Product
**Domain:** iOS focus/productivity app with financial consequences (Family Controls + Plaid + Firebase)
**Researched:** 2026-04-01
**Confidence:** HIGH

## Executive Summary

Tithe v2.0 transforms a working proof-of-concept (focus enforcement, consequence triggering, basic session tracking) into a shippable product with authentication, monetization, social proof, and a richer onboarding experience. The recommended approach follows a strict dependency chain: Auth first, because it unlocks everything downstream — Plaid production transfers, community features, and Firestore user identity. SwiftData is added in parallel with Auth because the `UserProfile` model requires a Firebase UID as its primary key. StoreKit 2 comes next because it gates the premium features being built afterward, and it is operationally independent of the backend. The remaining features (scheduled sessions, EventKit, Algorithm Audit, Community, Plaid ACH Cloud Function) layer on top in a sequence that mirrors their dependency graph.

The recommended stack is almost entirely native iOS frameworks: SwiftData for structured persistence, StoreKit 2 for subscriptions, EventKit for calendar integration, AuthenticationServices for Sign in with Apple, and Firebase iOS SDK 11.x (pinned, not 12.x — avoid Swift 6 requirement) for Auth and Firestore. No RevenueCat, no Firebase Dynamic Links (shut down August 25, 2025), no Google Calendar API, no GRDB. The strategy is minimum external dependencies with native-first patterns. The sole third-party SDK additions are Firebase iOS SDK 11.x (`FirebaseAuth` + `FirebaseFirestore`) added to the main target only — never to extension targets.

The top risk is the hard architectural boundary between the main app and extensions. Extensions have a 6 MB Jetsam memory cap; SwiftData, Firebase, and StoreKit must never touch extension targets. Any violation produces a silent OOM kill with no crash log, which is nearly impossible to diagnose in the field. The second major risk is the UserDefaults-to-SwiftData migration: there is no automatic rollback, and corrupting user data (streaks, session history) on update is a trust-destroying failure for an app built around commitment tracking. Both risks have concrete prevention strategies documented in the pitfalls research.

---

## Key Findings

### Recommended Stack

The v2.0 stack adds exactly one SPM package (Firebase iOS SDK 11.x, providing `FirebaseAuth` and `FirebaseFirestore`) to the main target. All other additions — SwiftData, StoreKit 2, EventKit, AuthenticationServices, CryptoKit — are native iOS 17+ frameworks with no package overhead. Firebase SDK 11.x is pinned with `upToNextMinor(from: "11.0.0")` to avoid SDK 12.x, which requires Swift 6 strict concurrency — a toolchain risk on a 4-week timeline. Firebase Dynamic Links is explicitly dead (shut down August 25, 2025; removed from SDK 12+); Universal Links with an AASA file hosted on the existing GoDaddy domain is the replacement. The existing backend (Node.js 20, `firebase-admin ^12.0.0`, `plaid ^26.0.0`) needs no new npm packages — only two new Cloud Functions added to `index.js`.

**Core technologies (v2.0 additions):**
- `FirebaseAuth 11.x`: Sign in with Apple credential exchange and auth state persistence — Firebase is already the backend; this closes the iOS client loop without adding infrastructure
- `FirebaseFirestore 11.x`: `UserProfile` documents, community aggregate stats, friends layer, `isInSession` anti-spoof reads — binary distribution only, not source-build; `FirebaseFirestoreSwift` is deprecated (merged into `FirebaseFirestore` in SDK 11+)
- `SwiftData` (native, iOS 17+): `UserProfile`, `Session`, `FocusSchedule`, `AlgorithmAudit` models — main app target only; iOS 17 performance issues acknowledged by Apple, real-world launch users will be iOS 18+
- `StoreKit 2` (native, iOS 17+): Two-SKU subscription paywall ($9.99/mo, $79.99/yr, 14-day trial) — `SubscriptionStoreView` makes UI trivial; `Transaction.updates` listener is the critical non-trivial piece
- `EventKit` (native, iOS 17+): Read-only calendar event fetching for focus window suggestions — single `EKEventStore` instance, mapped to value types for SwiftUI, Settings opt-in only
- Universal Links: Community invite links (`tithe.app/invite/[token]`) — AASA file at `/.well-known/apple-app-site-association`, `Associated Domains` capability in Xcode, `onContinueUserActivity` handler in SwiftUI

### Expected Features

**Must have (table stakes for v2.0 launch):**
- Sign in with Apple + Firebase Auth — App Store requires SIWA when any third-party auth is present; community tab is hard-gated on verified UID
- StoreKit 2 paywall with 14-day trial — required for App Store submission; `SubscriptionStoreView` reduces UI work dramatically
- `Transaction.updates` listener registered at app launch — handles renewals and revocations arriving outside the app; missing it causes silent entitlement failures
- SwiftData migration with no data loss — streaks and session history are the product's core retention signal; corrupting them on update is trust-destroying
- Versioned SwiftData schema from day one — `VersionedSchema` + `SchemaMigrationPlan` must be set up before any data is written, not retrofitted
- Scheduled focus windows with per-day recurrence — `FocusSchedule` SwiftData model with `FamilyActivitySelection` serialized to Data
- Algorithm Audit at onboarding Screen 3.5 — behavioral framing before first session; shifts blame to platform design, not user willpower
- Community tab with aggregate stats + binary friend status — social proof without privacy compromise; `isInSession` written by Cloud Function only
- Plaid ACH transfer Cloud Function with NACHA Proof of Authorization — the Cloud Function code is ~100 lines; the compliance requirement (POA stored in Firestore, 2-year retention) is the non-trivial piece

**Should have (differentiators shipping with v2.0):**
- Quick Focus scroll-wheel duration picker — ad-hoc sessions without preset selection; fast and brand-consistent
- EventKit calendar integration (Settings opt-in) — auto-suggest sessions from free calendar blocks; no Google API needed
- Algorithm Audit summary card on dashboard — "Your relationship with TikTok: Compulsive scroll pattern detected"; retention signal
- Community live pulse visualization — ambient animation keyed to active session count; collective effort framing, not leaderboard
- Invite link mutual connection flow — `tithe://connect?inviter=UID` via Universal Links; pending/accepted state machine in Firestore

**Defer to v2+:**
- Friends activity feed — requires content moderation architecture
- Audit response history / before-after tracking — explicit v2 per PROJECT.md
- Leaderboard / rankings — contradicts brand voice
- Siri Shortcuts / App Intents — explicit v2 per PROJECT.md
- Group sessions, Apple Watch, Live Activities — explicit v2 per PROJECT.md
- Anonymous auth with later upgrade — adds state machine complexity with no benefit

### Architecture Approach

The v2.0 architecture preserves the existing ObservableObject service injection tree and adds four new services (`AuthService`, `SubscriptionService`, `CalendarService`, `CommunityService`) that are independent at construction time in `TitheApp.init()`. The hard architectural constraint from v1.0 is strengthened and non-negotiable: extensions interact with App Group UserDefaults only — no SwiftData, no Firebase, no StoreKit. SwiftData is the main app's private persistence layer only. Firestore listener code belongs in `CommunityService` using `AsyncThrowingStream` to bridge callbacks into structured concurrency, with `onTermination` calling `listener.remove()` to prevent leaks. Cloud Functions perform all writes to `isInSession` and all counter shard updates; the iOS app fires these as detached `Task` blocks and never blocks session start on network latency.

**Major components:**
1. `AuthService` — Firebase Auth state, Sign in with Apple credential flow, `UserProfile` creation in SwiftData on first sign-in; propagates `uid` into `ConsequenceService` lazily at call time (replaces hardcoded `"temp-user-id"`)
2. `SubscriptionService` — StoreKit 2 entitlement state; writes `isSubscribed` to App Group UserDefaults so extensions can read subscription status without touching StoreKit directly
3. `SessionService` (modified) — dual-writes completed sessions to both App Group UserDefaults (extension access) and SwiftData `ModelContext`; fires Cloud Function `onSessionStart`/`onSessionEnd` as non-blocking detached Tasks
4. `CommunityService` — all Firestore listeners for aggregate stats and friend session status; `AsyncThrowingStream` pattern with `onTermination` listener cleanup; disconnects on `ScenePhase.background`
5. `CalendarService` — single `EKEventStore` instance, maps `EKEvent` to `CalendarEvent` value types for SwiftUI, re-fetches on `EKEventStoreChangedNotification`
6. `SwiftDataMigrationService` — one-time migration from App Group UserDefaults JSON to SwiftData on first launch post-update; guarded by sentinel flag, validates before clearing source

### Critical Pitfalls

1. **SwiftData in extension targets causes silent OOM kill** — Extensions have a 6 MB Jetsam cap; `ModelContainer` initialization alone can exceed it. Simulator does not enforce the limit, so this only surfaces on device. Prevention: enforce a code review rule — no `@Model`, `ModelContainer`, or `ModelContext` in any extension target file. Extensions import only `Foundation` and App Group utilities.

2. **UserDefaults-to-SwiftData migration has no rollback** — If migration crashes, user streak and session data is lost permanently. Prevention: guard with `swiftDataMigrationV1Complete` boolean in standard `UserDefaults`; only set it after every model is successfully inserted and context saved; maintain dual-read fallback for one app release cycle; run migration in a background `@ModelActor` Task so failure leaves `UserDefaults` intact.

3. **Sign in with Apple user data (name, email) is nil on every sign-in after the first** — On reinstall or re-authentication, `ASAuthorizationAppleIDCredential.fullName` and `.email` are nil. Prevention: write display name and email to both Firebase Auth profile and Firestore on the very first sign-in; read from Firestore on all subsequent sign-ins, never from the Apple credential.

4. **`isInSession` Firestore field is spoofable if written by the client** — Direct client writes break community trust and stats integrity. Prevention: Firestore security rule denies client writes to `isInSession` via `request.resource.data.diff()` field-level rule; Cloud Functions (Admin SDK) are the only writer, bypassing security rules by design.

5. **Firestore real-time listener leaks in ObservableObjects** — `addSnapshotListener` without `listener.remove()` in `deinit` creates retain cycles; memory grows monotonically with community tab visits, Firestore read costs increase, eventual OOM crash. Prevention: always use `AsyncThrowingStream` with `onTermination = { _ in listener.remove() }`; disconnect all listeners on `ScenePhase.background`.

---

## Implications for Roadmap

Based on cross-research dependency analysis, the build sequence is non-negotiable at the top and flexible toward the bottom. Auth + SwiftData is the hardest blocker; community is the most complex and should be built last.

### Phase 1: Firebase Auth + SwiftData Foundation

**Rationale:** Auth resolves the `TODO: real user ID` placeholder in `ConsequenceService`, enables Plaid production transfers, and is a hard prerequisite for community. SwiftData is added here because `UserProfile` requires the Firebase UID as its primary key — the schema must be versioned and correct from day one. The migration service must be built in this phase before any other SwiftData writes occur.
**Delivers:** Sign in with Apple flow, `UserProfile` in SwiftData, session history migrated from UserDefaults to SwiftData, `TODO: real userId` resolved, `TitheApp.swift` model container setup with all four `@Model` types registered.
**Addresses:** Auth + SwiftData migration (FEATURES.md MVP Steps 1 and 3)
**Avoids:** Pitfall 13 (extensions OOM — boundary established before any model code), Pitfall 14 (migration data loss — guard flag + dual-read pattern), Pitfall 15 (ModelContext concurrency — inject `ModelContainer` not `ModelContext`), Pitfall 17 (Apple nil user data on second sign-in), Pitfall 8 (OnboardingState god object — AuthService owns auth, not OnboardingState)

### Phase 2: StoreKit 2 Paywall

**Rationale:** Entitlement gating must exist before building the features it gates. Build the paywall now so all subsequent features can be tested in both free and premium states. `SubscriptionStoreView` keeps the UI fast to build. The `Transaction.updates` listener architecture is the only non-trivial piece.
**Delivers:** `$9.99/mo` and `$79.99/yr` subscriptions with 14-day trial, `SubscriptionService`, `PaywallView`, `PremiumGateView` wrapper component, App Group `isSubscribed` flag for extension reads, StoreKit configuration file for local testing, `showManageSubscriptions` entry in Settings.
**Uses:** StoreKit 2 (native), `SubscriptionStoreView` (iOS 17+)
**Avoids:** Pitfall 18 (SK2 purchases don't update legacy receipt — use App Store Server API, never `verifyReceipt`), Pitfall 19 (entitlement invisible to extensions — App Group boolean flag), Pitfall 30 (Simulator testing insufficient — 3 sandbox accounts, all flows on physical device)

### Phase 3: Scheduled Focus Windows + Quick Focus + EventKit

**Rationale:** `FocusSchedule` SwiftData model is the foundation for both scheduled sessions and calendar suggestions. `NotificationService` full implementation belongs here. EventKit is additive once `FocusSchedule` exists. The `SessionSource` enum needed for priority logic goes into the session state machine here.
**Delivers:** Per-day-of-week recurring focus schedules, Quick Focus duration picker, `UNCalendarNotificationTrigger` schedule reminders, EventKit permission flow (Settings opt-in only), calendar free-block suggestion cards, `SessionSource` enum (`.manual`, `.preset`, `.scheduled`, `.calendar`).
**Uses:** SwiftData `FocusSchedule` model (from Phase 1), EventKit (native), UserNotifications (native)
**Avoids:** Pitfall 22 (calendar permission shown at wrong time — lazy request in Settings, never onboarding), Pitfall 27 (scheduled session conflicts with active manual session — `SessionSource` priority check in extension), Pitfall 29 (deprecated `requestAccess` API — use `requestFullAccessToEvents()`)

### Phase 4: Algorithm Audit Tool + Onboarding Revision

**Rationale:** Algorithm Audit depends on the `AlgorithmAudit` SwiftData model (schema registered in Phase 1, UI built here). The onboarding screen renumbering cascade (inserting Screen 3.5) must be done in a single coordinated pass — doing it incrementally causes navigation reference drift. Build after Phase 3 so the notification service already has `UNCalendarNotificationTrigger` patterns established.
**Delivers:** Per-platform audit questionnaire at onboarding Screen 3.5, template-based commitment generator, 30-day periodic check-in notification (`.auditReminder` type), behavioral trigger detection (3 consecutive early exits), audit summary card on dashboard, renumbered onboarding screens 4-8 (all navigation references updated in one pass).
**Uses:** SwiftData `AlgorithmAudit` model, UserNotifications
**Avoids:** Pitfall 31 (audit check-in requires Background App Refresh — use local notifications + foreground date check, not `BGAppRefreshTask`)

### Phase 5: Plaid ACH Transfer Cloud Function

**Rationale:** Sandbox mode works without auth and can be verified early, but production mode requires Auth (Phase 1) to look up stored Plaid access tokens by UID. Plaid production access approval is an external parallel process — start the application as early as possible. NACHA compliance (POA storage in Firestore) must be designed before the function ships, not after.
**Delivers:** `transferCreate` Cloud Function, ACH transfer on confirmed early exit, explicit POA acknowledgment UI ("By tapping Confirm, you authorize a transfer of $X to [destination]"), POA records in Firestore (user UID, session ID, amount, timestamp, authorization text), `.achTransfer` ledger entry type with status tracking (pending/completed/failed), sandbox mode verified for App Store review.
**Uses:** Existing `plaid ^26.0.0` in Cloud Functions `package.json`, Firestore (POA records)
**Avoids:** Pitfall 26 (missing NACHA Proof of Authorization — POA stored 2yr minimum), Pitfall 5 (App Store financial mechanism scrutiny — sandbox credentials for reviewers)

### Phase 6: Community Tab

**Rationale:** Highest number of moving parts. Requires Auth (Phase 1), StoreKit gating (Phase 2), and Cloud Functions infrastructure. Build last to avoid blocking other features. Firestore schema design and security rules must be written before any iOS client code — the schema is the contract for both the Cloud Functions and the iOS listeners.
**Delivers:** `CommunityService` with `AsyncThrowingStream` Firestore listeners, aggregate stats (10-shard distributed counters + 5-minute scheduled rollup Cloud Function), live pulse visualization keyed to `activeSessions`, friend invite via Universal Links, mutual connection state machine (pending/accepted in Firestore `friendConnections` subcollection), binary friend session status, `isInSession` anti-spoof enforcement via Firestore field-level security rule, pre-seeded App Review account for App Store submission.
**Uses:** `FirebaseFirestore` iOS SDK 11.x, Cloud Functions (`onSessionStart`, `onSessionEnd`, AASA serving), Universal Links with AASA on GoDaddy domain
**Avoids:** Pitfall 20 (Firestore listener leaks — `AsyncThrowingStream` with `onTermination`), Pitfall 21 (distributed counter reads too expensive — 10 shards + rollup doc, clients listen to rollup only), Pitfall 23 (isInSession client write spoof — Firestore field-level rule), Pitfall 28 (community tab blank for App Store reviewers — pre-seeded review account with active subscription + friend connections)

### Phase Ordering Rationale

- Auth is the dependency root: Plaid production, Community, and correct `UserProfile` creation all require a verified Firebase UID before they can be built or tested end-to-end
- SwiftData schema is established once in Phase 1, versioned from day one, and never retrofitted — all four `@Model` types are registered in the `ModelContainer` at this point even if their UIs come in later phases
- StoreKit before any gated feature: every subsequent phase builds UI that must be testable in both premium and free states; `PremiumGateView` must exist first
- EventKit after `FocusSchedule` exists: calendar suggestions feed into `FocusSchedule` creation; building `CalendarService` before the model exists creates a headless service with no consumer
- Algorithm Audit's onboarding insertion is a cascade — all navigation references update in one pass; doing this while other onboarding changes are in flight causes double-rework
- Community last: it has the highest coordination cost (Firestore schema + security rules + Cloud Functions + iOS listeners + Universal Links + mutual connection state machine) and zero standalone value — it needs Auth, subscriptions, and at least minimal usage data to demonstrate anything meaningful

### Research Flags

Phases likely needing deeper research during planning:
- **Phase 6 (Community):** Firestore security rules for field-level `isInSession` write restriction (the `request.resource.data.diff()` pattern requires careful rule construction); distributed counter rollup Cloud Function scheduling; mutual connection state machine edge cases (simultaneous accepts, race conditions on disconnection)
- **Phase 5 (Plaid ACH):** Plaid production access application requirements and timeline (external dependency); OAuth redirect handling for Chase/Wells Fargo (known non-trivial complexity); App Store Server Notification webhook setup for keeping Firestore `subscriptionStatus` in sync

Phases with standard patterns (skip research-phase):
- **Phase 1 (Auth + SwiftData):** Firebase SIWA flow is thoroughly documented with official guides; SwiftData migration pattern is well-established by real-world case studies (Dimillian, AzamSharp 2025)
- **Phase 2 (StoreKit 2):** `SubscriptionStoreView` is trivial to implement; `Transaction.updates` listener is a two-dozen-line pattern; StoreKit config file setup is documented
- **Phase 3 (Scheduled Sessions + EventKit):** `UNCalendarNotificationTrigger` with `repeats: true` is well-documented; `requestFullAccessToEvents` pattern is straightforward; `FamilyActivitySelection` serialization to Data already proven in the project
- **Phase 4 (Algorithm Audit):** Form mechanics are low-complexity; template-based commitment generator is string interpolation; notification scheduling follows Phase 3 patterns

---

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | All new additions are either official Apple native frameworks or Firebase iOS SDK (official docs, verified behavior). Medium-confidence note: SwiftData iOS 17 performance regressions are Apple-acknowledged but real-world impact on Tithe's flat model set is unverified until profiled with large session counts. |
| Features | HIGH | Auth, StoreKit 2, EventKit, notifications — all well-documented patterns with multiple verified guides. Algorithm Audit UX patterns rated MEDIUM (no direct competitor does this exact format). Community Firestore architecture rated MEDIUM (scale estimates at Tithe's launch volume are assumptions). |
| Architecture | HIGH | Component boundaries, injection patterns, and the extension memory constraint are from official Apple documentation. `AsyncThrowingStream` Firestore bridging pattern is confirmed as the correct approach by Firebase docs and community consensus. |
| Pitfalls | HIGH | All critical pitfalls verified from official docs, Apple acknowledged issues, or real-world case studies. NACHA compliance requirement is from Plaid's own documentation. GoDaddy AASA serving risk confirmed by Universal Links implementation reports. |

**Overall confidence:** HIGH

### Gaps to Address

- **SwiftData iOS 17 performance under load:** Research acknowledges Apple-documented regressions (Pitfall 24 — memory regression when calling `.count` on relationship arrays). The actual impact on Tithe's flat model set (no deep relationships) is theoretical until profiled with 500+ sessions on device. Mitigation is in place (use `FetchDescriptor` count, never relationship `.count`), but should be validated early in Phase 1 testing.
- **Plaid production access approval timeline:** This is an external process running in parallel with development. Phase 5 production path depends on approval status. The sandbox path is complete without approval. Start the application immediately — do not wait until Phase 5 begins.
- **AASA file serving on GoDaddy:** GoDaddy's default static file serving may not serve AASA with the correct `Content-Type: application/json`. Must be verified before first TestFlight submission via `swcutil dl -d tithe.app` and Apple's CDN validator (`https://app-site-association.cdn-apple.com/a/v1/tithe.app`). If GoDaddy cannot be configured, the AASA Cloud Function (serving the file from Firebase Hosting) is the fallback.
- **App Store reviewer account for Community tab:** Pitfall 28 — the reviewer needs a pre-seeded Firebase Auth account with active StoreKit sandbox subscription, friend connections, and a Cloud Function keeping `isInSession: true` on a 5-minute schedule. This infrastructure must be created as part of Phase 6, not as an afterthought during submission.
- **Firebase Auth token verification in Cloud Functions emulator:** The emulator has a known bug where `FIREBASE_AUTH_EMULATOR_HOST` is not auto-detected; `verifyIdToken` throws "Invalid signature" locally. Set the environment variable explicitly before initializing the admin SDK in the emulator shell.

---

## Sources

### Primary (HIGH confidence)
- [Firebase Apple SDK Release Notes](https://firebase.google.com/support/release-notes/ios) — SDK 11.x/12.x version requirements
- [Firebase — Authenticate Using Apple](https://firebase.google.com/docs/auth/ios/apple) — SIWA nonce flow, `OAuthProvider.appleCredential`
- [Firebase — SwiftPackageManager.md](https://github.com/firebase/firebase-ios-sdk/blob/main/SwiftPackageManager.md) — binary vs source Firestore distribution
- [Firebase Dynamic Links Deprecation FAQ](https://firebase.google.com/support/dynamic-links-faq) — shutdown August 25, 2025 confirmed
- [Firebase Docs: Firestore Real-Time Listeners](https://firebase.google.com/docs/firestore/query-data/listen)
- [Firebase Docs: Distributed Counters](https://firebase.google.com/docs/firestore/solutions/counters)
- [Apple Developer — EventKit](https://developer.apple.com/documentation/eventkit) — `requestFullAccessToEvents`, `NSCalendarsFullAccessUsageDescription`
- [Apple Developer — Configuring an associated domain](https://developer.apple.com/documentation/xcode/configuring-an-associated-domain) — AASA, `applinks:` prefix
- [Apple Developer — StoreKit Transaction.updates](https://developer.apple.com/documentation/storekit/transaction/updates)
- [Apple Developer Docs: SwiftData ModelContainer](https://developer.apple.com/documentation/swiftdata/modelcontainer)
- [Apple WWDC23: Migrate to SwiftData](https://developer.apple.com/videos/play/wwdc2023/10189/)
- [SwiftData Updates — Apple Developer Documentation](https://developer.apple.com/documentation/updates/swiftdata) — iOS 17/18 known issues

### Secondary (MEDIUM confidence)
- [AzamSharp — SwiftData Architecture Patterns 2025](https://azamsharp.com/2025/03/28/swiftdata-architecture-patterns-and-practices.html)
- [Dimillian — Migrating UserDefaults to SwiftData](https://dimillian.medium.com/migrating-a-simple-structure-from-userdefault-to-swiftdata-6e6973b44bf9)
- [fatbobman.com — Key Considerations Before Using SwiftData](https://fatbobman.com/en/posts/key-considerations-before-using-swiftdata/)
- [fatbobman.com — Concurrent Programming in SwiftData](https://fatbobman.com/en/posts/concurret-programming-in-swiftdata/)
- [RevenueCat — iOS In-App Subscription Tutorial with StoreKit 2](https://www.revenuecat.com/blog/engineering/ios-in-app-subscription-tutorial-with-storekit-2-and-swift/)
- [Swift with Majid — Mastering StoreKit2 SubscriptionStoreView](https://swiftwithmajid.com/2023/08/23/mastering-storekit2-subscriptionstoreview-in-swiftui/)
- [iOS Universal Links Implementation Guide 2026](https://www.reversebits.tech/blog/ios-universal-links/)
- [WWDC 2025: What's New in StoreKit](https://dev.to/arshtechpro/wwdc-2025-whats-new-in-storekit-and-in-app-purchase-31if)
- [firebase/firebase-ios-sdk GitHub Releases](https://github.com/firebase/firebase-ios-sdk/releases) — confirmed latest stable 12.11.0, March 2025

### Tertiary (contextual)
- [Designing for Digital Wellbeing — Bentley UX Center](https://www.bentley.edu/centers/user-experience-center/designing-digital-wellbeing) — Algorithm Audit UX framing rationale
- [FintegrationFS — Plaid Integration Technical Guide 2026](https://www.fintegrationfs.com/post/how-to-integrate-plaid-with-your-fintech-app-a-complete-technical-guide-2026) — NACHA compliance context
- [Michael Tsai — SwiftData and Core Data at WWDC25](https://mjtsai.com/blog/2025/06/19/swiftdata-and-core-data-at-wwdc25/) — ongoing stability concerns

---
*Research completed: 2026-04-01*
*Ready for roadmap: yes*
