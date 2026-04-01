# Domain Pitfalls

**Domain:** iOS focus/productivity app with financial consequences (Family Controls + Plaid + HealthKit)
**Researched:** 2026-04-01 (v2.0 update — auth, SwiftData, StoreKit 2, EventKit, Firestore community)
**Milestone scope:** v2.0 — adding authentication, SwiftData persistence, scheduled focus windows, Google Calendar, Algorithm Audit, Community tab, StoreKit 2 paywall, Plaid ACH Cloud Function to existing working app.

---

## How to Read This File

Pitfalls 1–12 are from v1.0 research and remain valid. Pitfalls 13 onward are new for v2.0. The Phase-Specific Warnings table at the bottom covers all phases.

---

## Critical Pitfalls (v2.0 additions)

Mistakes that cause rewrites, data loss, or App Store rejection.

---

### Pitfall 13: SwiftData Cannot Be Used in Any Extension Target

**What goes wrong:** The existing app has 4 targets: main app, ShieldConfigurationExtension, DeviceActivityMonitorExtension, ShieldActionExtension. The PROJECT.md constraint is explicit: extensions have a 6MB memory cap. SwiftData's ModelContainer initialization alone loads SQLite, Core Data internals, and the full schema — this routinely exceeds 6MB before any model objects are loaded. Any attempt to initialize a SwiftData ModelContainer inside an extension target will cause the extension process to be killed by the OS memory watchdog, silently. The extension appears to work, then stops responding without a crash log.

**Why it happens:** SwiftData is built on Core Data. Core Data's persistent store coordinator, SQLite, and WAL journal loading consume substantial memory at initialization. Apple's own documentation notes extensions cannot use SwiftData (the constraint is confirmed, not speculative).

**Consequences:** If SwiftData is added to the App Group container and any extension code tries to read session state via SwiftData instead of UserDefaults, the extension silently dies. Blocking stops. Consequence triggers stop. No crash log is emitted because it is an OOM kill, not a code crash.

**Warning signs:**
- Extension works in Simulator (no memory limit enforced in Simulator) but fails on device
- DeviceActivityMonitor callbacks stop firing after SwiftData migration
- Shield extension shows default Apple UI instead of branded UI

**Prevention:**
- Keep SwiftData strictly in the main app target. Never add `SwiftData` import to any extension target.
- Extensions must continue to read session state from App Group UserDefaults only. The main app is responsible for writing session state to UserDefaults before any session starts, so extensions can read it without touching SwiftData.
- Design a clear two-tier persistence layer: SwiftData for durable user profile, session history, and audit data in the main app; UserDefaults for the live cross-target session state machine.
- Enforce this with a code review rule: no `@Model`, `ModelContainer`, or `ModelContext` reference in any file that is a member of an extension target.

**Phase:** SwiftData migration — establish this boundary before writing any model code.

---

### Pitfall 14: Migrating App Group UserDefaults Data to SwiftData Has No Rollback

**What goes wrong:** The app currently stores session history, streak counts, total focus hours, and session presets in 7 App Group UserDefaults stores. SwiftData migration runs on first launch after update. If the migration crashes (due to a model version mismatch, a nil-unexpected-optional in the migrator, or a SwiftData schema bug), the app is in an unrecoverable state: UserDefaults data was partially read, SwiftData insert failed, and the user's history is gone. There is no automatic rollback.

**Why it happens:** SwiftData's migration system (SchemaMigrationPlan, MigrationStage) does not wrap the migration in an atomic transaction visible to the app. Apple has not provided a migration tool from UserDefaults to SwiftData — this is all custom code. Custom migration code is the most common source of production data loss.

**Consequences:** Users lose their streak, session history, and consequence ledger data on app update. Given Tithe's brand promise of meaningful commitment tracking, this is a trust-destroying failure.

**Warning signs:**
- TestFlight crash reports on first launch after an update
- Beta testers report stats "reset to zero"
- Crash stack includes `ModelContext.insert` or `SchemaMigrationPlan`

**Prevention:**
- Do NOT delete UserDefaults data until SwiftData migration is verified complete. Set a `UserDefaults` boolean flag (`swiftDataMigrationV1Complete`) that is only written after every model has been successfully inserted and the context saved. On subsequent launches, check the flag first — skip migration if it is already done.
- Run the migration in a background Task with a ModelActor, not on the main actor. If it throws, log the error and leave UserDefaults intact — the app continues to work on UserDefaults while the migration retries.
- Write a separate `MigrationValidator` that reads back the first and last inserted records and compares them to the UserDefaults source. Only set the migration-complete flag if validation passes.
- Keep UserDefaults reads working in parallel with SwiftData for at least one app release cycle after migration. This means the 7 store classes should read from SwiftData if migration is complete, and fall back to UserDefaults if not — without the caller needing to know which source is active.

**Phase:** SwiftData migration phase — migration strategy must be designed before writing a single model.

---

### Pitfall 15: SwiftData ModelContext Is Not Thread-Safe — the SessionService Concurrency Trap

**What goes wrong:** Tithe's `SessionService` is an `ObservableObject` that drives UI state and also manages session start/stop logic. When SwiftData is introduced, the natural instinct is to inject a `ModelContext` into `SessionService` and call `context.insert(session)` inside session lifecycle methods. This will crash in production under Swift 6 strict concurrency checking, and cause subtle data corruption without it. A `ModelContext` created on the main actor cannot be used from a background task. A `ModelContext` created on a background actor cannot update `@Published` properties that drive SwiftUI views.

**Why it happens:** `ModelContext` is not `Sendable`. It cannot be passed across actor boundaries. `ModelContainer` IS `Sendable` — it is the shared factory, not the per-actor context. This distinction is easy to miss when reading SwiftData tutorials, most of which use simple single-actor examples.

**Consequences:** Intermittent crashes under concurrency. Session insert succeeds sometimes and fails silently at other times depending on which thread the code happens to run on. Race conditions between session end and consequence trigger writes corrupt the session record.

**Warning signs:**
- Purple thread sanitizer warnings mentioning `ModelContext`
- Xcode strict concurrency warnings about `ModelContext` crossing actor boundaries
- Sessions occasionally not appearing in history screen

**Prevention:**
- Inject `ModelContainer` (not `ModelContext`) into `SessionService`. Create a new `ModelContext` locally inside any async function that needs to persist, using `ModelContext(container)`.
- For background session writes (saving a completed session after the DeviceActivity callback triggers), use `@ModelActor` with a `Task.detached` block. Pass only `PersistentIdentifier` values across actor boundaries, never model objects themselves.
- Annotate `SessionService` with `@MainActor` explicitly. All `@Published` property updates are already on main actor — make this explicit to get compiler enforcement.
- Enable Strict Concurrency Checking set to `Complete` in Xcode build settings for the main app target before writing SwiftData code. Fix all warnings before shipping.

**Phase:** SwiftData migration AND session data persistence phases.

---

### Pitfall 16: Firebase Auth Added to Existing Functions Breaks Unauthenticated Callers

**What goes wrong:** Tithe currently calls Firebase Cloud Functions without authentication (no Firebase Auth exists). In v2.0, Sign in with Apple + Firebase Auth is added. The natural next step is to add auth middleware to Cloud Functions so Firestore security rules can use `request.auth.uid`. If auth middleware is applied globally to all functions (via an Express app wrapper), the existing unauthenticated function calls — including the mock Plaid transfer function — will fail with `UNAUTHENTICATED` errors. The emulator also has a known issue where `FIREBASE_AUTH_EMULATOR_HOST` is not auto-detected by `admin.initializeApp()`, causing `verifyIdToken` to throw "Invalid signature" locally.

**Why it happens:** Developers reasonably apply auth middleware globally when adding authentication, not realizing which existing callers are unauthenticated. The Firebase emulator's auth emulator environment variable detection is a known bug that has persisted across multiple SDK versions.

**Consequences:** Plaid mock transfer calls fail. Any Cloud Function called before the user is authenticated (e.g., early in onboarding) breaks. The bug is especially insidious in emulator testing because the emulator auth issue makes it hard to test the auth middleware correctly, so problems only surface in production.

**Warning signs:**
- `UNAUTHENTICATED` (Code 16) errors from functions that previously worked
- Functions emulator returns "Invalid signature" for `verifyIdToken`
- `context.auth` is undefined on the backend even though `Auth.auth().currentUser` is non-nil on client

**Prevention:**
- Apply auth middleware per-route, not globally. Keep existing Cloud Functions callable without auth during the transition window. Add a migration plan: functions that will require auth get a new version (e.g., `transferV2`) that requires a token, while the old version remains callable during the transition.
- For the Plaid ACH Cloud Function specifically: it must require auth (transfers must be tied to a verified user). Introduce it as a new function from the start that requires a Firebase ID token. Do not retrofit auth onto the existing mock function.
- In the emulator, set `FIREBASE_AUTH_EMULATOR_HOST=localhost:9099` as an environment variable in the Cloud Functions shell before initializing the admin SDK, not just in `process.env`.
- Test the auth token attachment explicitly: log `context.auth?.uid` on the function side and verify it is non-nil before deploying auth-gated functions to production.

**Phase:** Firebase Auth phase — must be designed before writing any new Cloud Functions.

---

### Pitfall 17: Sign in with Apple User Data Is Only Available on First Sign-In

**What goes wrong:** Apple sends the user's display name and email ONCE — on the first time the user signs in to the app with their Apple ID. On every subsequent sign-in (including re-authentication after app reinstall or device migration), `ASAuthorizationAppleIDCredential.fullName` and `.email` are nil. If the Firebase user profile creation code assumes these fields are present, it will create a UserProfile with nil name and nil email for returning users, silently corrupting their profile.

**Why it happens:** This is a deliberate Apple design decision, documented in the Sign in with Apple guidelines. It is extremely easy to miss if you only test with a fresh Apple ID during development.

**Consequences:** Returning users (post-reinstall) have no display name in the community tab. The user's profile is incomplete. Firebase Auth's `Auth.auth().currentUser.displayName` will be nil unless it was stored on first sign-in.

**Warning signs:**
- Community tab shows blank names for users who reinstalled the app
- `ASAuthorizationAppleIDCredential.fullName` is nil in logs for returning users
- UserProfile.displayName is nil in Firestore for a subset of users

**Prevention:**
- On first sign-in: immediately write display name and email to both Firebase Auth user profile (`changeRequest.displayName = fullName`) AND to the Firestore `users/{uid}` document. This is the one and only opportunity to capture this data.
- On subsequent sign-ins: read display name and email from Firestore, not from the Apple credential.
- Handle the `privaterelay.appleid.com` anonymous email case: store the Apple-provided email verbatim (it is a valid relay address), but do not surface it to the user as their "email." Use it only for system-to-system communication.
- Test with a fresh Apple ID, then revoke and re-sign-in to validate the fallback path works before shipping.

**Phase:** Firebase Auth phase — implement profile storage correctly on the first build, not as a fix.

---

### Pitfall 18: StoreKit 2 On-Device Purchases Do Not Automatically Update the App Store Receipt

**What goes wrong:** If any server-side validation still reads the legacy App Store receipt (PKCS#7 format) after a StoreKit 2 purchase, it will not see the new transaction. The receipt is not updated by SK2 purchases. If the Plaid ACH Cloud Function or any other Firebase function checks subscription status via receipt validation, it will incorrectly report the user as unsubscribed, even after a successful SK2 purchase. This can also cause App Store review rejection if the reviewer's account shows a paid transaction but the app does not unlock premium features.

**Why it happens:** Apple added StoreKit 2 alongside StoreKit 1 without automatically synchronizing the two receipt systems. The SK2 transaction model (JWS) and SK1 receipt (PKCS#7) are parallel systems. Using SK2 on the client while checking SK1 receipts on the server is a common mistake because many backend implementations predate SK2.

**Consequences:** Users purchase a subscription and the app does not unlock. Or worse, the app unlocks locally (because the client correctly read `Transaction.currentEntitlements`) but a Cloud Function gates a feature behind a server-side check that reads the old receipt and denies access.

**Warning signs:**
- Purchase succeeds in the app but the Cloud Function returns "not subscribed"
- App Store reviewer rejects build because premium features don't unlock after purchase
- Sandbox testing shows inconsistent results (some fresh sandbox accounts work, others do not)

**Prevention:**
- Use the App Store Server API (with a signed JWT) for all server-side subscription validation. Never use the deprecated `verifyReceipt` endpoint or read PKCS#7 receipts if you are using SK2 on the client.
- For Cloud Functions that need to gate features on subscription status: use `Transaction.currentEntitlements` on the client to determine access, and pass the signed JWS transaction data to the Cloud Function for server-side verification via the App Store Server API.
- Test with fresh sandbox accounts. A sandbox account that has been used for many purchases can get into a confused state — switching to a fresh one often resolves test inconsistencies.
- The Plaid ACH transfer Cloud Function must be subscription-gated. Design this gate to check the Firestore `users/{uid}.subscriptionStatus` field, which should be updated by an App Store Server Notification webhook, not by reading the receipt on every call.

**Phase:** StoreKit 2 paywall phase — design server-side entitlement check before building the paywall UI.

---

### Pitfall 19: StoreKit 2 Entitlement State Is Not Automatically Shared with Extensions

**What goes wrong:** After a user subscribes, the main app correctly sees their entitlement via `Transaction.currentEntitlements`. However, the DeviceActivityMonitorExtension and ShieldActionExtension run in separate processes and cannot call `Transaction.currentEntitlements` because extensions do not have the same StoreKit entitlement context. If any extension code tries to check subscription status via StoreKit, it will always return unsubscribed, potentially locking out paying users from the blocking feature.

**Why it happens:** App extensions have limited StoreKit access. The subscription state is a main-app concern. Extensions need a different mechanism to discover subscription status.

**Consequences:** Paying users who start a focus session via an extension trigger find the extension behaves as if they are on the free tier.

**Prevention:**
- Store subscription status as a boolean flag in App Group UserDefaults: `UserDefaults(suiteName: appGroup).set(true, forKey: "isSubscribed")`. Update this flag in the main app whenever `Transaction.currentEntitlements` changes.
- Listen for `Transaction.updates` in the main app at launch and update the App Group flag immediately on any entitlement change.
- Extensions read this App Group boolean. They never call StoreKit directly.

**Phase:** StoreKit 2 paywall phase — implement the App Group flag pattern before building any extension code that needs to know about subscription status.

---

### Pitfall 20: Firestore Real-Time Listeners Cause Memory Leaks in SwiftUI ObservableObjects

**What goes wrong:** The Community tab will attach Firestore snapshot listeners to aggregate stats and friends list collections. If these listeners are added in `onAppear` without being removed in `onDisappear` (or in `deinit` of the view model), the listener holds a strong reference to the closure, which holds a strong reference to the view model, which holds a strong reference to the listener — a retain cycle. The view model is never deallocated. Each navigation to and from the Community tab adds another leaked listener and another leaked view model. Memory grows until the app is killed.

**Why it happens:** Firestore's `addSnapshotListener` returns a `ListenerRegistration` object. Developers commonly forget to store it and call `.remove()`. The problem is invisible in development (small amount of data, short sessions) and only manifests in production with real usage patterns.

**Consequences:** Memory grows monotonically with Community tab visits. App becomes sluggish. Firestore read costs increase (dead listeners keep reading). OOM crash eventually.

**Warning signs:**
- Memory profiler shows growing `CommunityViewModel` instances that are not deallocated
- Multiple "snapshot received" log entries for the same data after navigating away from Community tab
- Firestore console shows unexpectedly high read counts

**Prevention:**
- Always store `ListenerRegistration` as a property on the view model: `private var statsListener: ListenerRegistration?`
- Call `statsListener?.remove()` in `deinit` and whenever the view model is instructed to stop observing (e.g., user signs out).
- Use `[weak self]` in every listener closure without exception.
- Consider using a single `CommunityService` singleton that manages all Community listeners centrally, rather than per-view listeners. This gives one place to call `.remove()` on all listeners during sign-out or app backgrounding.
- Disconnect all listeners when the app enters background via `ScenePhase.background` — Firestore connections consume battery in background even when the UI is not visible.

**Phase:** Community tab phase — implement the listener management pattern before writing any Firestore query code.

---

### Pitfall 21: Firestore Community Stats Distributed Counters Are Read-Expensive

**What goes wrong:** The PROJECT.md notes that Tithe uses distributed counters for community stats. The correct pattern is to distribute writes across N shard documents and sum them on read. If the shard count is set too high (e.g., 100 shards), every read of the community aggregate stats requires fetching 100 documents. With a real-time listener on the stats collection, this means 100 document reads every time any shard changes — continuously, for every user on the Community tab simultaneously. Firestore costs escalate rapidly and the iOS client reads far more data than expected.

**Why it happens:** Distributed counter implementations are often copied from examples that optimize for write throughput without considering read cost. Real-time listeners on collections with many documents create O(users × shards) read operations.

**Consequences:** Firebase bill spike on high-engagement days. Slow Community tab initial load. Potential Firestore rate limiting under high traffic.

**Prevention:**
- Use 10 shards for community stats counters — sufficient for Tithe's expected write rate (well under 10 writes/second at launch), and reads only cost 10 document fetches.
- Add a Cloud Function that runs on a schedule (every 5 minutes) to roll up the shards into a single `stats/aggregate` document. The iOS client listens to this single rollup document, not the shards. This reduces real-time listener cost to 1 read per change instead of N shard reads.
- The live pulse ("X people focusing right now") is the one counter that needs to be accurate in real-time. Use a dedicated counter with 5 shards and a real-time listener on the rollup. All other stats (total sessions, total focus hours) can be 5-minute delayed via the scheduled rollup.

**Phase:** Community tab phase — design the counter architecture before writing any Firestore schema.

---

### Pitfall 22: EventKit Calendar Authorization Conflicts with Family Controls Authorization Flow

**What goes wrong:** Tithe will request two major system permissions in v2.0: Family Controls authorization (existing) and EventKit calendar access (new, for Google Calendar scheduled sessions). Both are presented as system permission dialogs. If both are requested in the same onboarding flow without careful ordering, the system may serialize them in a way that blocks the app, or the user may dismiss one thinking it is a duplicate of the other. More critically: EventKit calendar access must be requested at a contextually appropriate moment (when the user is in the schedule setup screen), not during the initial auth flow. Requesting it too early — before the user understands why Tithe needs calendar access — results in denial, and iOS will not show the permission dialog again.

**Why it happens:** Calendar permission is a one-shot request on iOS. If the user taps "Don't Allow," the app can never show the dialog again — only a deep link to Settings can remediate this. Timing and context are everything for permission dialogs.

**Consequences:** Users who deny calendar access during onboarding can never use Google Calendar scheduled sessions without manually going to Settings. Since the feature is an opt-in in Settings only, the permission should only be requested when the user explicitly attempts to enable calendar integration.

**Warning signs:**
- Beta testers report "calendar permission never appeared" or "it appeared at a weird time"
- `EKAuthorizationStatus.denied` in logs for users who report they never enabled calendar integration

**Prevention:**
- Request EventKit permission lazily, inside the Settings screen for calendar integration, after the user taps a toggle to enable it. Never request it during onboarding.
- Before calling `EKEventStore.requestFullAccessToEvents()` (iOS 17+ API — use this, not the deprecated `requestAccess(to:)`), show an in-app explanation of why calendar access is needed ("Tithe reads your upcoming events to suggest focus windows. Tithe never writes to your calendar.").
- Handle the `.denied` case gracefully: show a settings deep link, not an error message.
- EventKit's `EKEventStore.requestFullAccessToEvents()` is the iOS 17+ required API. The older `requestAccess(to:completion:)` is deprecated. Ensure the minimum deployment target and API call match — using the deprecated API on iOS 17+ generates a compiler warning and will eventually be rejected.

**Phase:** Scheduled focus windows phase (EventKit integration) — design permission flow before any implementation.

---

### Pitfall 23: isInSession Firestore Field Can Be Spoofed If Written by the Client

**What goes wrong:** The PROJECT.md Key Decisions table notes: "isInSession written by Cloud Function only — Anti-spoof for community live session status." This decision is correct but its enforcement is architectural. If any iOS client code ever calls `Firestore.firestore().document("users/\(uid)").updateData(["isInSession": true])` directly, the spoof protection is broken. A user can increment their "focusing" status in the community tab without actually starting a focus session, inflating community stats and their own social signal.

**Why it happens:** Under feature development time pressure, the direct client write is the path of least resistance. The Firestore security rule enforcement is the only technical backstop — if the rule is written correctly, direct client writes will fail. If the rule is written incorrectly (too permissive), the protection evaporates.

**Consequences:** Community stats lose integrity. Power users manipulate their status. The "live pulse" feature becomes noise.

**Prevention:**
- Write the Firestore security rule for `users/{uid}.isInSession` as: write denied for all clients, writable only by Cloud Functions with admin credentials. The rule: `allow write: if false;` for that specific field (use field-level rules via the `request.resource.data.diff()` pattern).
- The session-start Cloud Function receives the session parameters, validates them, starts the DeviceActivity schedule server-side if needed, and then sets `isInSession: true` as part of a batch write. Session-end Cloud Function sets it to `false`.
- Confirm the security rule works by attempting a direct client write in unit tests — it must fail.

**Phase:** Community tab phase — security rule must be written and tested before community feature goes live.

---

## Critical Pitfalls (from v1.0 — still applicable)

---

### Pitfall 1: ApplicationToken Invalidation (Shield Logic Breaks Silently)

**What goes wrong:** iOS periodically invalidates and replaces `ApplicationToken` values — the tokens that identify blocked apps across `ManagedSettings`, `ShieldConfigurationDataSource`, and `ShieldActionDelegate`. Your app stores tokens from `FamilyActivityPicker`, persists them to App Group UserDefaults, and wires them into the shield extension. Then iOS regenerates fresh tokens for the same apps, the stored tokens become stale, and the shield extension receives unknown token values it cannot map to any blocking context. Result: shield screens show the wrong UI, wrong copy, or fall back to blank/default state.

**Why it happens:** Apple does not document when or why token regeneration occurs. It has been confirmed to happen after iOS updates, after system reboots, and spontaneously.

**Consequences:** The entire blocking loop silently breaks for affected users. Users get blocked as expected but see the wrong shield UI, wrong reason text, or no brand customization.

**Warning signs:**
- TestFlight users report "blocked app shows weird screen"
- Token equality checks in `ShieldConfigurationDataSource` return false for all stored tokens

**Prevention:**
- Never assert that a received token will match stored tokens. Write a defensive fallback path in `ShieldConfigurationDataSource` that returns a valid branded `ShieldConfiguration` even when the token is completely unknown.
- Implement a "re-authorize" flow: if token mismatch is detected, prompt user to re-open `FamilyActivityPicker` and reselect apps.
- Do not use token identity as the sole signal for "which session is active."

**Phase:** Focus enforcement phase (v1.0) — defensive fallback already implemented or required.

---

### Pitfall 2: Family Controls Authorization Is User-Revocable at Any Time

**What goes wrong:** Individual authorization can be revoked by the user in Settings with only a Face ID / Touch ID prompt. A user who wants to break focus early can disable the permission for Tithe and all shields drop immediately.

**Prevention:**
- Detect authorization revocation by observing `AuthorizationCenter.shared.authorizationStatus` changes via Combine. When authorization drops to `.notDetermined`, treat this as an early session exit and trigger the consequence.
- Frame the consequence in onboarding as a commitment device, not a technical lock.

**Phase:** Focus enforcement phase.

---

### Pitfall 3: DeviceActivityMonitor Extension Cannot Write Data Back to the Main App

**What goes wrong:** App Group UserDefaults synchronize is a no-op inside the extension process by design. The extension can READ from App Group UserDefaults but cannot reliably WRITE back.

**Prevention:**
- Design one-directional data flow: main app writes session configuration to the extension before session start; extension reads it. Extension never writes session results back.

**Phase:** Focus enforcement phase.

---

### Pitfall 4: UserDefaults Prewarming Data Loss

**What goes wrong:** iOS prelaunches apps before first unlock. UserDefaults returns default values (zeros, nils) at this point. Writing these defaults back permanently destroys real user data (streak resets to 0, session count lost).

**Prevention:**
- Guard reads with `UIApplication.shared.isProtectedDataAvailable`. Defer reads until `UIApplicationProtectedDataDidBecomeAvailable` fires.
- This risk is reduced (not eliminated) once SwiftData migration is complete, as SwiftData uses Core Data's file protection.

**Phase:** Session persistence phase.

---

### Pitfall 5: App Store Review May Scrutinize the Financial Consequence Mechanism

**What goes wrong:** Apps that initiate financial transfers face elevated App Store scrutiny under Guideline 3.2.1(viii).

**Prevention:**
- In App Store Review Notes, proactively describe the architecture as a user-authorized commitment tool, not a financial service.
- v2.0 note: the Plaid ACH Cloud Function must be in sandbox mode for initial App Store submission. Production transfer access runs in parallel via Plaid's application process.
- Plaid SDK requires a privacy manifest in the app bundle (Apple now requires privacy manifests for third-party SDKs). Verify PlaidLinkKit v5.6.1 includes one; if not, create a local one documenting its data usage.

**Phase:** App Store submission phase.

---

### Pitfall 6: ManagedSettings Shield Not Refreshing for Foreground Apps

**Prevention:** After applying shields, force-navigate user back to Tithe or home screen before session is considered active.

**Phase:** Focus enforcement phase.

---

### Pitfall 7: DeviceActivity Schedule Precision Is Not Millisecond-Accurate

**Prevention:** Use the in-app timer as the user-visible countdown. Store session start timestamp and recompute elapsed time from it on resume.

**Phase:** Focus enforcement phase.

---

### Pitfall 8: OnboardingState as God Object Creates Cascade Failures

**What goes wrong (v2.0 update):** This is now especially relevant. Adding UserProfile creation to onboarding (Sign in with Apple), SwiftData context injection, and StoreKit paywall presentation all need a home during onboarding. If all of these are added to `OnboardingState`, it becomes unmanageable.

**Prevention:**
- `OnboardingState` owns: onboarding screen navigation, tithe configuration.
- `AuthService` owns: Firebase Auth state, user profile creation, sign-in/sign-out.
- `SubscriptionService` owns: StoreKit product loading, purchase, entitlement state.
- `SessionStore` owns: session history, streak, stats (backed by SwiftData in v2.0).

**Phase:** Firebase Auth phase — establish service boundaries before implementing auth.

---

### Pitfall 9: @AppStorage Reading Inside DeviceActivityMonitor Crashes on iOS 17

**Prevention:** Use `UserDefaults(suiteName: appGroup)` directly inside extension code. Never use `@AppStorage` in extension targets.

**Phase:** Focus enforcement phase.

---

### Pitfall 10: DeviceActivityReportExtension NSExtensionPrincipalClass Conflict

**Note:** Not applicable unless a Report extension is added. Tithe does not use a Report extension.

---

### Pitfall 11: Plaid LinkKit Requires Regular Updates or SDK Goes Out of Support

**Prevention:** Quarterly update cadence. Test on physical device after every update.

**Phase:** Post-launch maintenance.

---

### Pitfall 12: Family Controls Entitlement Requires All Extension Targets Separately

**Prevention:** On entitlement approval, immediately verify all extension bundle IDs are included. Contact Apple Developer Support proactively if they are not.

**Phase:** Immediately upon entitlement approval.

---

## Moderate Pitfalls (v2.0 additions)

---

### Pitfall 24: SwiftData iOS 18 Memory Regression with Relationships

**What goes wrong:** SwiftData on iOS 18 has confirmed regressions where calling `.count` on a relationship array loads all objects into memory (not just the count), and properties marked with `.externalStorage` are loaded eagerly rather than lazily. A `Session` model with a relationship to `AlgorithmAudit` responses, if the relationship array is counted for display ("12 sessions this week"), can trigger loading the entire session history into memory.

**Why it happens:** Apple acknowledged this in iOS 18 but the fix is incomplete. Memory usage for the same data set can be 7x higher on iOS 18 than iOS 17.

**Prevention:**
- Never call `.count` on a relationship array in SwiftData. Instead, use a `@Query` with a `#Predicate` and explicit count via `FetchDescriptor` with `fetchLimit`.
- Mark any binary data fields (if added later) with `.externalStorage`. This is not relevant for Tithe's current text/date models but becomes relevant if session screenshots or audio are ever added.
- Profile memory usage specifically on iOS 18 with a realistic session count (500+ sessions) during development.

**Phase:** SwiftData migration phase.

---

### Pitfall 25: Firebase Auth Anonymous Credential Is Single-Use — Cannot Retry Link

**What goes wrong:** If you use anonymous Firebase Auth as a temporary state (before the user signs in with Apple), and the `link(with: appleCredential)` call fails because the Apple ID is already associated with an existing Firebase account, the standard recovery is to call `Auth.auth().signIn(with: appleCredential)`. But Apple's OAuth credential/nonce is single-use. The credential was already consumed by the failed `link` call. The second `signIn` call returns `Duplicate credential received` error (Firebase error code 17094). The user is stuck.

**Why it happens:** Unlike other OAuth providers (Google, Facebook), Apple's `ASAuthorizationAppleIDCredential` authorization code is valid for only one request.

**Consequences:** User who previously installed the app, signed in with Apple, deleted the app, and reinstalls it gets stuck in a credential error loop with no recovery path visible.

**Prevention:**
- Tithe does not plan to use anonymous auth as a pre-sign-in state (the auth decision log calls for Sign in with Apple directly). This pitfall is only relevant if anonymous auth is introduced. Avoid the pattern entirely.
- If anonymous auth is ever used: on credential-already-in-use error from `link`, do NOT attempt to reuse the credential for `signIn`. Instead, dismiss the current auth flow and re-present the Sign in with Apple sheet from scratch (which generates a new credential). Update UI to indicate "we found your existing account — tap to sign in."

**Phase:** Firebase Auth phase — relevant if anonymous auth is introduced.

---

### Pitfall 26: Plaid ACH Transfer Cloud Function Requires NACHA Proof of Authorization

**What goes wrong:** NACHA (the ACH network governing body) requires apps that initiate ACH debit transfers to collect and store Proof of Authorization (POA) from the user. If Tithe initiates a transfer without a documented POA — an explicit user acknowledgment of the transfer terms, stored durably — the transfer can be returned and Plaid's production access can be revoked.

**Why it happens:** Developers building on Plaid's Transfer product commonly focus on the technical implementation (API calls, link token, public token exchange) and miss the compliance requirement. Plaid's documentation mentions it, but it is easy to overlook under development time pressure.

**Consequences:** Production Plaid Transfer access revoked. App Store review scrutiny if the transfer flow lacks visible user authorization step. Legal exposure if users dispute transfers they claim they did not authorize.

**Prevention:**
- The Cloud Function that initiates an ACH transfer must first verify a POA record exists in Firestore for that user and session. The iOS app must display and require explicit user acknowledgment ("By tapping Confirm, you authorize a transfer of $X to [destination]") before calling the Cloud Function.
- Store POA records in Firestore with: user UID, session ID, transfer amount, destination type, timestamp, and the text of the authorization the user saw. Retain for a minimum of 2 years (NACHA requirement).
- The Plaid production transfer access application must reference the POA collection mechanism as part of the compliance description.
- For sandbox/TestFlight mode: clearly indicate to App Store reviewers that transfers are in sandbox mode (no real money moves).

**Phase:** Plaid ACH Cloud Function phase.

---

### Pitfall 27: Scheduled Focus Windows Calendar Sessions Can Conflict with Active Sessions

**What goes wrong:** The PROJECT.md Key Decisions table correctly notes "Calendar sessions defer to active sessions — Never override running session; SessionSource priority." But the implementation detail that can break this: `DeviceActivitySchedule` fires `intervalWillStart` asynchronously when a scheduled window begins. If a user manually started a session 10 minutes earlier, there are now two competing DeviceActivity schedules, and two separate blocking contexts in `ManagedSettingsStore`. The second schedule's `intervalWillStart` will try to apply its own app list, potentially overwriting the manually selected app list.

**Why it happens:** `ManagedSettingsStore` has only one active shield policy at a time. If two schedules write to it concurrently, the last write wins — and the last write may not match what the user actually selected.

**Prevention:**
- Before starting a DeviceActivitySchedule for a calendar event, check `SessionService.isSessionActive`. If true, skip schedule activation entirely.
- In `DeviceActivityMonitorExtension.intervalWillStart`, read the App Group UserDefaults key `activeSessionId`. If it is non-nil, this means a manual session is running — do not apply the calendar session's app list.
- The `SessionSource` enum (manual vs. calendar vs. scheduled) should be written to App Group UserDefaults by the main app before any session starts, so the extension can always determine priority.
- Design the schedule registration to clear any calendar-triggered schedules when a manual session starts, and re-register them when the manual session ends.

**Phase:** Scheduled focus windows phase.

---

### Pitfall 28: App Store Review Will Require a Test Account for Community Features

**What goes wrong:** The Community tab requires authentication, real-time Firestore data, and at least one friend connection to show meaningful content. App Store reviewers will see a blank Community tab or an auth wall with no way past it if demo credentials are not provided in review notes. A blank tab is a reliable rejection trigger ("app has non-functional UI").

**Why it happens:** Community features are inherently social and rely on backend state that reviewers cannot produce themselves. Developers focus on building the feature and forget the reviewer experience.

**Prevention:**
- Create a dedicated "App Review" Firebase Auth account with pre-populated Firestore data: seeded aggregate stats, at least one friend connection, and a plausible session history.
- Provide the App Review account credentials in the App Store Connect review notes.
- The App Review account's `isInSession` status should be set to `true` by a Cloud Function that runs on a schedule every 5 minutes, so the "live pulse" shows a non-zero count during review.
- Ensure the App Review account has an active subscription entitlement in StoreKit sandbox so the reviewer does not hit the paywall while testing community features.

**Phase:** App Store submission phase.

---

## Minor Pitfalls (v2.0 additions)

---

### Pitfall 29: EKEventStore requestFullAccessToEvents Is iOS 17+ Only

**What goes wrong:** `EKEventStore.requestFullAccessToEvents()` (the non-deprecated calendar permission API) requires iOS 17. The deprecated `requestAccess(to:completion:)` is available on earlier iOS versions but generates compiler deprecation warnings on iOS 17+ builds and will eventually be rejected. Since Tithe already requires iOS 17, this is not a compatibility issue — but developers who copy EventKit code from StackOverflow or older tutorials will get the deprecated API and miss deprecation warnings if warnings are suppressed.

**Prevention:** Use `EKEventStore().requestFullAccessToEvents()` (async/await version). Enable "Treat Warnings as Errors" for the main target to catch this at compile time.

**Phase:** EventKit/scheduled focus windows phase.

---

### Pitfall 30: StoreKit Testing Requires Physical Device for Most Scenarios

**What goes wrong:** StoreKit sandbox purchase flows behave differently in Simulator vs. physical device. The Simulator uses a local StoreKit configuration file that does not reflect real App Store Connect product configuration. Several edge cases (restore purchases, Family Sharing entitlements, subscription cancellation) only surface on a physical device with a sandbox Apple ID. Developers who only test in Simulator will ship with undetected bugs in the purchase flow.

**Prevention:**
- Use a StoreKit configuration file in Xcode for basic layout testing.
- Run all purchase, restore, cancellation, and Family Sharing scenarios on a physical device with a dedicated sandbox Apple ID.
- Create at least 3 sandbox accounts: one for initial purchase, one for "already subscribed" restoration testing, one for the App Store reviewer.

**Phase:** StoreKit 2 paywall phase.

---

### Pitfall 31: Algorithm Audit Periodic Check-In Notifications Require Background App Refresh

**What goes wrong:** The 30-day Algorithm Audit check-in triggers from a combination of elapsed time and behavior signals. If this trigger is implemented as a background fetch (`BGAppRefreshTask`), it requires the user to have Background App Refresh enabled for Tithe. Many users disable Background App Refresh globally on battery-saver profiles. The trigger never fires for them.

**Prevention:**
- Use local notifications scheduled at algorithm audit time (computed at session end or app launch) rather than background fetch. `UNUserNotificationCenter.scheduleNotification` does not require Background App Refresh.
- The in-app check-in prompt (shown when the user opens the app after the trigger date) is a fallback for users who have notifications disabled.
- Store the next audit date in UserDefaults (written by the main app). Check it on every app foreground via `ScenePhase.active`.

**Phase:** Algorithm Audit phase.

---

## Phase-Specific Warnings

| Phase Topic | Likely Pitfall | Mitigation |
|-------------|---------------|------------|
| SwiftData migration | Extensions OOM from SwiftData ModelContainer (Pitfall 13) | Strict two-tier persistence boundary — SwiftData in main app only |
| SwiftData migration | UserDefaults migration has no rollback (Pitfall 14) | Migration guard flag, dual-read fallback, validation step |
| SwiftData migration | ModelContext concurrency in SessionService (Pitfall 15) | @MainActor on SessionService, ModelContainer injection, @ModelActor for writes |
| SwiftData migration | iOS 18 memory regression on relationship counts (Pitfall 24) | Use FetchDescriptor count, never call .count on relationship array |
| Firebase Auth | Adding auth middleware breaks existing unauthenticated functions (Pitfall 16) | Per-route auth, new versioned function for ACH, not retrofitted |
| Firebase Auth | Apple user data nil on second sign-in (Pitfall 17) | Store name/email in Firestore on first sign-in only |
| Firebase Auth | Service boundary creep into OnboardingState (Pitfall 8) | AuthService, SubscriptionService, SessionStore — defined before implementing |
| Scheduled focus windows | Calendar session conflicts with active manual session (Pitfall 27) | SessionSource priority check in extension before applying shields |
| EventKit integration | One-shot calendar permission denied if shown at wrong time (Pitfall 22) | Lazy permission in Settings, never during onboarding |
| EventKit integration | Deprecated requestAccess API on iOS 17 (Pitfall 29) | Use requestFullAccessToEvents() |
| StoreKit 2 paywall | SK2 purchases don't update App Store receipt (Pitfall 18) | App Store Server API for validation, never verifyReceipt |
| StoreKit 2 paywall | Entitlement not visible in extensions (Pitfall 19) | App Group UserDefaults boolean flag, updated by main app |
| StoreKit 2 paywall | Physical device required for purchase testing (Pitfall 30) | 3 sandbox accounts, all scenarios on device |
| Community tab | Firestore listener memory leaks in SwiftUI (Pitfall 20) | ListenerRegistration stored, .remove() in deinit, [weak self] always |
| Community tab | Distributed counter reads too expensive (Pitfall 21) | 10 shards, scheduled rollup Cloud Function, clients listen to rollup doc |
| Community tab | isInSession spoof via direct client write (Pitfall 23) | Firestore security rule denies client write, Cloud Function only |
| Algorithm Audit | 30-day check-in requires Background App Refresh (Pitfall 31) | Local notification + foreground date check, not BGAppRefreshTask |
| Plaid ACH Cloud Function | Missing NACHA Proof of Authorization (Pitfall 26) | Explicit UI acknowledgment step, POA stored in Firestore, 2yr retention |
| App Store submission | Community tab blank for reviewers (Pitfall 28) | Pre-seeded review account with active subscription and friend connection |
| App Store submission | Plaid SDK missing privacy manifest (Pitfall 5) | Verify PlaidLinkKit includes privacy manifest before submission |
| Session data persistence | UserDefaults prewarming data loss (Pitfall 4) | isProtectedDataAvailable guard on launch |
| Focus enforcement | ApplicationToken invalidation (Pitfall 1) | Defensive unknown-token fallback already implemented |
| Focus enforcement | Authorization revocation bypass (Pitfall 2) | authorizationStatus observation, consequence trigger on revoke |

---

## Sources

**SwiftData and persistence:**
- [Key Considerations Before Using SwiftData — fatbobman.com](https://fatbobman.com/en/posts/key-considerations-before-using-swiftdata/)
- [Migrating from UserDefaults to SwiftData — Thomas Ricouard, Medium](https://dimillian.medium.com/migrating-a-simple-structure-from-userdefault-to-swiftdata-6e6973b44bf9)
- [Concurrent Programming in SwiftData — fatbobman.com](https://fatbobman.com/en/posts/concurret-programming-in-swiftdata/)
- [Taking SwiftData Further: @ModelActor and @MainActor Pitfalls — Medium](https://killlilwinters.medium.com/taking-swiftdata-further-modelactor-swift-concurrency-and-avoiding-mainactor-pitfalls-3692f61f2fa1)
- [SwiftData iOS 18 extreme memory use — Apple Developer Forums](https://developer.apple.com/forums/thread/761522)
- [SwiftData with Swift Concurrency — HackingWithSwift](https://www.hackingwithswift.com/quick-start/swiftdata/how-swiftdata-works-with-swift-concurrency)
- [Dealing with memory limits in iOS app extensions — Igor Kulman](https://blog.kulman.sk/dealing-with-memory-limits-in-app-extensions/)

**Firebase Auth and Cloud Functions:**
- [Authenticate Using Apple — Firebase Documentation](https://firebase.google.com/docs/auth/ios/apple)
- [Link Multiple Auth Providers — Firebase Documentation](https://firebase.google.com/docs/auth/ios/account-linking)
- [Best Practices for Anonymous Authentication — Firebase Blog](https://firebase.blog/posts/2023/07/best-practices-for-anonymous-authentication/)
- [Sign in with Apple anonymous account link failure — firebase-ios-sdk issue #4434](https://github.com/firebase/firebase-ios-sdk/issues/4434)
- [Firebase Auth Middleware on Cloud Functions — Medium/Firelayer](https://medium.com/firelayer/firebase-auth-middleware-on-cloud-functions-cf2090626ce1)
- [Callable Function fails UNAUTHENTICATED — firebase-ios-sdk issue #15054](https://github.com/firebase/firebase-ios-sdk/issues/15054)

**StoreKit 2:**
- [iOS In-App Subscription Tutorial with StoreKit 2 — RevenueCat Engineering Blog](https://www.revenuecat.com/blog/engineering/ios-in-app-subscription-tutorial-with-storekit-2-and-swift/)
- [Mastering StoreKit 2 in SwiftUI 2025 — Medium](https://medium.com/@dhruvinbhalodiya752/mastering-storekit-2-in-swiftui-a-complete-guide-to-in-app-purchases-2025-ef9241fced46)
- [StoreKit 2 WWDC 2025 updates — DEV Community](https://dev.to/arshtechpro/wwdc-2025-whats-new-in-storekit-and-in-app-purchase-31if)
- [Sharing active purchases with extensions via StoreKit 2 — Medium](https://medium.com/@aisultanios/implement-inn-app-subscriptions-using-swift-and-storekit2-serverless-and-share-active-purchases-7d50f9ecdc09)
- [Receipt validation StoreKit 1 vs 2 — Qonversion](https://qonversion.io/blog/storekit1-storeki2-receipt-validation/)

**Firestore:**
- [Distributed counters — Firebase Documentation](https://firebase.google.com/docs/firestore/solutions/counters)
- [Memory Leak on addSnapshotListener — firebase-ios-sdk issue #2607](https://github.com/firebase/firebase-ios-sdk/issues/2607)
- [Swift memory leak while using Firebase listener — vincentbogousslavsky.com](https://vincentbogousslavsky.com/post/swift-memory-leak-while-using-firebase-listener)
- [Real-time queries at scale — Google Cloud Firestore Documentation](https://docs.cloud.google.com/firestore/native/docs/real-time_queries_at_scale)
- [Best practices for Cloud Firestore — Firebase Documentation](https://firebase.google.com/docs/firestore/best-practices)
- [Implementing Distributed Counters for High-Write Scenarios — OneUptime](https://oneuptime.com/blog/post/2026-02-17-how-to-implement-distributed-counters-in-firestore-for-high-write-scenarios/view)

**EventKit and Family Controls:**
- [A Developer's Guide to Apple's Screen Time APIs — Medium](https://medium.com/@juliusbrussee/a-developers-guide-to-apple-s-screen-time-apis-familycontrols-managedsettings-deviceactivity-e660147367d7)
- [FamilyActivityPicker crashes — Apple Developer Forums](https://developer.apple.com/forums/thread/766506)
- [EventKit — Apple Developer Documentation](https://developer.apple.com/documentation/eventkit)

**Plaid ACH:**
- [Plaid Transfer — Creating transfers](https://plaid.com/docs/transfer/creating-transfers/)
- [Plaid Transfer application requirements](https://plaid.com/docs/transfer/application/)

**v1.0 sources (still valid):**
- [Apple's Screen Time API has some major issues — riedel.wtf (2024)](https://riedel.wtf/state-of-the-screen-time-api-2024/)
- [Beware UserDefaults: a tale of hard to find bugs — Christian Selig (2024)](https://christianselig.com/2024/10/beware-userdefaults/)
- [App Store Review Guidelines — Apple Developer](https://developer.apple.com/app-store/review/guidelines/)
