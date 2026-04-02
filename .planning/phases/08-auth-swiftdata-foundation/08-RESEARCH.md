# Phase 8: Auth + SwiftData Foundation — Research

**Researched:** 2026-04-02
**Domain:** Firebase Auth (Sign in with Apple + Email/Password), SwiftData VersionedSchema, UserDefaults→SwiftData migration, auth routing
**Confidence:** HIGH (all major claims verified via official Firebase docs, Apple developer documentation, and multiple corroborating sources)

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

1. **Auth Flow Placement:** Auth lives at the end of onboarding, after Screen 6. Routing: `!onboardingComplete → onboarding`, `!authenticated → sign-in`, `else → dashboard`.

2. **Existing User Routing:** Non-issue — no external v1.0 users exist. No grace period, no soft prompt, no skip-for-now logic needed.

3. **Sign-In Screen UX:**
   - Hierarchy: Sign in with Apple button dominant. Email/password secondary — subtle "or sign in with email" text link below that expands to a combined sign-in/sign-up form.
   - Headline copy: "Let's make it official."
   - Skip option: None. Auth is mandatory.
   - Brand alignment: Cormorant Garamond headline, Inter body, Court Green/Cream palette.

4. **Migration Strategy:** Build the UserDefaults→SwiftData migration service (plan 08-02 stays). Dual-read fallback (SwiftData first, UserDefaults fallback if sentinel not set). Old data stays untouched until migration is verified.

### Already Decided (Technical)
- Firebase SDK 11.x (not 12.x — requires Swift 6/Xcode 16.2+)
- SwiftData main app only; extensions stay on App Group UserDefaults permanently (6MB memory cap)
- Apple OAuth credential is single-use — store display name + email to Firestore on first sign-in only
- Migration needs sentinel guard + dual-read fallback, no rollback
- `-ObjC` linker flag required for FirebaseAuth
- Firebase project: `tithe-app-192e5` on Blaze plan

### Deferred Ideas (OUT OF SCOPE)
- Firebase SDK 12.x
- SwiftData in extensions
- Firebase Dynamic Links (shut down August 25, 2025)
- RevenueCat
- Any skip/soft-prompt auth flow
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| AUTH-01 | User can sign in with Apple and a UserProfile is created in SwiftData + mirrored to Firestore | ASAuthorizationAppleIDProvider nonce flow + OAuthProvider.appleCredential + Firestore setData doc-exists guard |
| AUTH-02 | User can sign in with email and password as secondary auth method | Auth.auth().createUser + signIn async/await pattern |
| AUTH-03 | Auth state persists across app launches — authenticated users skip sign-in | Auth.auth().addStateDidChangeListener + Firebase Keychain-backed session persistence |
| AUTH-04 | Unauthenticated users are routed to sign-in screen before accessing the app | TitheApp root Group conditional + @Published authUser nil-check |
| DATA-01 | SwiftData schema defines UserProfile, FocusSchedule, AlgorithmAudit, PlatformAudit, AuditResponse, and AuditCommitment models | VersionedSchema V1 with empty migration plan + ModelContainer in App struct |
| DATA-02 | Existing session/preset/consequence data migrates from App Group UserDefaults to SwiftData with dual-read fallback | @ModelActor background migration + sentinel guard pattern |
| DATA-03 | Extensions continue using App Group UserDefaults only (no SwiftData in extensions) | Target membership exclusion + confirmed no @Model files in extension targets |
</phase_requirements>

---

## Summary

Phase 8 introduces two major systems that have never existed in the codebase: Firebase Auth and SwiftData. Neither has prior art in the Tithe project — there are currently zero Firebase imports and zero @Model classes. This research confirms the locked technical decisions are sound and fills in the exact code patterns needed for all four plans.

Firebase iOS SDK 11.x is installed via SPM at `https://github.com/firebase/firebase-ios-sdk`. The latest 11.x release is 11.13.0. For this project (no FirebaseAnalytics), the `-ObjC` linker flag concern is minimal — the flag is required specifically for FirebaseAnalytics, not FirebaseAuth or FirebaseFirestore alone. However, the project's CONTEXT.md has already locked `-ObjC` as a requirement, so it should be added regardless.

SwiftData must start with VersionedSchema from day one. Multiple community sources confirm that failing to version the initial schema causes an unrecoverable crash ("Cannot use staged migration with an unknown model version") the moment any schema change is attempted. The V1 migration plan has an empty `stages: []` array — this is intentional and correct for a first release.

The UserDefaults→SwiftData migration follows an established sentinel guard pattern that already exists in this codebase (see `MigrationTests.swift` and `AppGroup.Keys.didMigrateToAppGroup`). The new migration adds a second sentinel key scoped to `UserDefaults.standard` (not App Group) using the same pattern already used for the AppGroup migration in `OnboardingState.migrateLegacyDataIfNeeded()`.

**Primary recommendation:** Follow plans 08-01 through 08-04 in order. Do not add SwiftData files to extension targets under any circumstances — this will cause APPLICATION_EXTENSION_API_ONLY build errors or silent OOM kills at runtime.

---

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| FirebaseAuth | 11.x (pin to `upToNextMinor from: "11.0.0"`) | Sign in with Apple + email/password auth | Official Firebase iOS SDK; Keychain-backed session persistence built in |
| FirebaseFirestore | 11.x (same package) | Cloud mirror for UserProfile | Official; required for community and audit features in later phases |
| SwiftData | iOS 17 system framework | On-device persistent model store | Apple-first; no external dependency; integrates with SwiftUI @Query |
| AuthenticationServices | iOS 13+ system framework | ASAuthorizationAppleIDProvider | Required for Sign in with Apple |
| CryptoKit | iOS 13+ system framework | SHA256 nonce hashing | Required by Firebase nonce flow |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| FirebaseCore | 11.x (transitive via FirebaseAuth) | FirebaseApp.configure() | Required at app launch |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| SwiftData | Core Data | SwiftData is the Apple-recommended modern layer; this is a new schema with no legacy Core Data store, so SwiftData is the correct choice |
| Firebase 11.x | Firebase 12.x | Firebase 12.x requires Swift 6/Xcode 16.2+ — locked out per CONTEXT.md |
| Direct Firestore writes | Firebase Realtime Database | Firestore is document-based and supports per-user collections; better fit for UserProfile structure |

**Installation:**
```
In Xcode: File > Add Package Dependencies
URL: https://github.com/firebase/firebase-ios-sdk
Version rule: Up to Next Minor Version, 11.0.0
Products to add to Tithe target ONLY: FirebaseAuth, FirebaseFirestore
```

Add to Tithe target Build Settings → Other Linker Flags: `-ObjC`
(Required per locked constraint in CONTEXT.md. Specifically required if FirebaseAnalytics is ever added; safe to add now.)

**GoogleService-Info.plist setup:**
1. Firebase Console → Project `tithe-app-192e5` → Add iOS App → Bundle ID `com.takeyourtithe.tithe`
2. Download `GoogleService-Info.plist`
3. Add to Xcode project root, membership: **Tithe target only** (not extensions)
4. Add `FirebaseApp.configure()` in `TitheApp.init()` before any Firebase usage

---

## Architecture Patterns

### Recommended Project Structure
```
Tithe/
├── Services/
│   ├── AuthService.swift           # Sign in with Apple, email/password, auth state
│   └── SwiftDataMigrationService.swift  # UserDefaults→SwiftData one-time migration
├── Models/
│   ├── SchemaV1.swift              # VersionedSchema enum + all @Model classes
│   └── TitheMigrationPlan.swift    # SchemaMigrationPlan (empty stages for V1)
└── Screens/
    └── Auth/
        └── SignInView.swift        # Apple button + email/password form
```

### Pattern 1: VersionedSchema V1 Initial Setup

**What:** All SwiftData models live inside a `SchemaV1` enum conforming to `VersionedSchema`. The migration plan has an empty `stages` array. This is the required starting point.

**When to use:** First and only SwiftData setup — do not introduce unversioned @Model classes.

**Example:**
```swift
// Source: Apple Developer Documentation + community consensus (mertbulan.com, atomicrobot.com)
import SwiftData

enum SchemaV1: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] {
        [
            SchemaV1.UserProfile.self,
            SchemaV1.FocusSchedule.self,
            SchemaV1.AlgorithmAudit.self,
            SchemaV1.PlatformAudit.self,
            SchemaV1.AuditResponse.self,
            SchemaV1.AuditCommitment.self
        ]
    }
}

extension SchemaV1 {
    @Model final class UserProfile {
        var firebaseUID: String
        var displayName: String
        var email: String
        var createdAt: Date
        // Relationships use var (NOT let — runtime crash with let)
        var schedules: [FocusSchedule]
        var audits: [AlgorithmAudit]

        init(firebaseUID: String, displayName: String, email: String) {
            self.firebaseUID = firebaseUID
            self.displayName = displayName
            self.email = email
            self.createdAt = Date()
            self.schedules = []
            self.audits = []
        }
    }

    @Model final class FocusSchedule {
        var id: UUID
        var dayOfWeek: Int
        var startTime: Date
        var endTime: Date
        var appNames: [String]
        // NOTE: [String] stored as Codable blob — cannot be queried by predicate
        // If queryable app names are needed later, wrap in a @Model
        var userProfile: UserProfile?

        init(id: UUID = UUID(), dayOfWeek: Int, startTime: Date, endTime: Date, appNames: [String]) {
            self.id = id
            self.dayOfWeek = dayOfWeek
            self.startTime = startTime
            self.endTime = endTime
            self.appNames = appNames
        }
    }

    @Model final class AlgorithmAudit {
        var id: UUID
        var platform: String
        var completedAt: Date
        var responses: [AuditResponse]
        var commitments: [AuditCommitment]
        var userProfile: UserProfile?

        init(id: UUID = UUID(), platform: String, completedAt: Date = Date()) {
            self.id = id
            self.platform = platform
            self.completedAt = completedAt
            self.responses = []
            self.commitments = []
        }
    }

    @Model final class PlatformAudit {
        var id: UUID
        var platform: String
        var auditedAt: Date

        init(id: UUID = UUID(), platform: String, auditedAt: Date = Date()) {
            self.id = id
            self.platform = platform
            self.auditedAt = auditedAt
        }
    }

    @Model final class AuditResponse {
        var id: UUID
        var questionText: String
        var responseText: String
        var recordedAt: Date
        var audit: AlgorithmAudit?

        init(id: UUID = UUID(), questionText: String, responseText: String) {
            self.id = id
            self.questionText = questionText
            self.responseText = responseText
            self.recordedAt = Date()
        }
    }

    @Model final class AuditCommitment {
        var id: UUID
        var platform: String
        var actionDescription: String
        var isCompleted: Bool
        var createdAt: Date
        var completedAt: Date?
        var audit: AlgorithmAudit?

        init(id: UUID = UUID(), platform: String, actionDescription: String) {
            self.id = id
            self.platform = platform
            self.actionDescription = actionDescription
            self.isCompleted = false
            self.createdAt = Date()
        }
    }
}

// TitheMigrationPlan.swift
enum TitheMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [SchemaV1.self] }
    static var stages: [MigrationStage] { [] }  // No migrations for V1
}
```

### Pattern 2: ModelContainer in @main App Struct

**What:** ModelContainer initialized in `App.init()`, passed via `.modelContainer()` scene modifier. Never use the convenience `modelContainer(for:)` modifier — use the custom initializer to attach the migration plan.

**Example:**
```swift
// Source: Apple Developer Documentation + hackingwithswift.com SwiftData
import SwiftUI
import SwiftData

@main
struct TitheApp: App {
    let container: ModelContainer

    // ... existing @StateObject declarations ...

    init() {
        // Firebase configuration (before any Firebase usage)
        FirebaseApp.configure()

        // SwiftData container — must use Schema(versionedSchema:) not Schema([Model.self])
        do {
            let schema = Schema(versionedSchema: SchemaV1.self)
            container = try ModelContainer(
                for: schema,
                migrationPlan: TitheMigrationPlan.self
            )
        } catch {
            fatalError("SwiftData: Failed to initialize ModelContainer — \(error)")
        }

        // ... existing service wiring ...
    }

    var body: some Scene {
        WindowGroup {
            // ... existing content ...
        }
        .modelContainer(container)
    }
}
```

### Pattern 3: Sign in with Apple + Firebase Auth Nonce Flow

**What:** Required 3-step flow: generate nonce → start Apple auth with SHA256 hash → Firebase sign-in with OAuthProvider.appleCredential. The Apple credential provides displayName and email ONLY on first sign-in.

**Example:**
```swift
// Source: https://firebase.google.com/docs/auth/ios/apple
import AuthenticationServices
import CryptoKit
import FirebaseAuth

@MainActor
class AuthService: NSObject, ObservableObject, ASAuthorizationControllerDelegate {
    @Published var currentUser: FirebaseAuth.User?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var currentNonce: String?
    private var authStateHandle: AuthStateDidChangeListenerHandle?

    override init() {
        super.init()
        // Auth state persists in Keychain automatically — listener fires immediately with current state
        authStateHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            self?.currentUser = user
        }
    }

    deinit {
        if let handle = authStateHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }

    // MARK: - Sign in with Apple

    func startSignInWithApple() {
        let nonce = randomNonceString()
        currentNonce = nonce
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce)   // Apple receives the HASH
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }

    func authorizationController(controller: ASAuthorizationController,
                                 didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let appleCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let nonce = currentNonce,
              let tokenData = appleCredential.identityToken,
              let tokenString = String(data: tokenData, encoding: .utf8) else {
            errorMessage = "Sign in with Apple: invalid credential"
            return
        }
        // Build Firebase credential — pass fullName here (only populated on FIRST sign-in)
        let firebaseCredential = OAuthProvider.appleCredential(
            withIDToken: tokenString,
            rawNonce: nonce,            // Firebase receives the RAW nonce for verification
            fullName: appleCredential.fullName
        )
        Task {
            await signInToFirebase(with: firebaseCredential,
                                   appleFullName: appleCredential.fullName,
                                   appleEmail: appleCredential.email)
        }
    }

    private func signInToFirebase(with credential: OAuthCredential,
                                   appleFullName: PersonNameComponents?,
                                   appleEmail: String?) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let result = try await Auth.auth().signIn(with: credential)
            let isNewUser = result.additionalUserInfo?.isNewUser ?? false
            if isNewUser {
                // Store displayName + email to Firestore — credential is single-use
                let displayName = appleFullName.map {
                    PersonNameComponentsFormatter().string(from: $0)
                } ?? result.user.displayName ?? "Tithe Member"
                let email = appleEmail ?? result.user.email ?? ""
                await createFirestoreProfile(uid: result.user.uid,
                                             displayName: displayName,
                                             email: email)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Email/Password

    func signUp(email: String, password: String) async throws {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        await createFirestoreProfile(uid: result.user.uid,
                                     displayName: result.user.displayName ?? "",
                                     email: email)
    }

    func signIn(email: String, password: String) async throws {
        try await Auth.auth().signIn(withEmail: email, password: password)
    }

    func signOut() throws {
        try Auth.auth().signOut()
    }

    // MARK: - Firestore Profile (first sign-in only)

    private func createFirestoreProfile(uid: String, displayName: String, email: String) async {
        let db = Firestore.firestore()
        let ref = db.collection("users").document(uid)
        do {
            let doc = try await ref.getDocument()
            guard doc.exists == false else { return }  // Guard: first sign-in only
            try await ref.setData([
                "displayName": displayName,
                "email": email,
                "createdAt": FieldValue.serverTimestamp()
            ])
        } catch {
            // Non-fatal: local UserProfile in SwiftData is still valid
            print("AuthService: Firestore profile write failed — \(error)")
        }
    }

    // MARK: - Nonce Helpers

    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var remaining = length
        while remaining > 0 {
            let randoms: [UInt8] = (0..<16).map { _ in
                var r: UInt8 = 0
                SecRandomCopyBytes(kSecRandomDefault, 1, &r)
                return r
            }
            randoms.forEach { r in
                guard remaining > 0 else { return }
                if r < charset.count {
                    result.append(charset[Int(r)])
                    remaining -= 1
                }
            }
        }
        return result
    }

    private func sha256(_ input: String) -> String {
        let data = Data(input.utf8)
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }
}
```

### Pattern 4: TitheApp Root Routing (Three-Gate)

**What:** The existing two-gate routing (`onboardingComplete` → Dashboard / else → Onboarding) gains a third gate for auth. The auth gate sits between onboarding and dashboard.

**Example:**
```swift
// Extension of existing TitheApp.swift body
var body: some Scene {
    WindowGroup {
        Group {
            if !onboardingState.isOnboardingComplete {
                OnboardingContainerView()
                    // ... environmentObjects ...
            } else if authService.currentUser == nil {
                SignInView()
                    .environmentObject(authService)
            } else {
                NavigationStack {
                    DashboardView(healthKit: healthKitService)
                }
                // ... full environmentObject chain ...
            }
        }
        // ... existing scene modifiers (onOpenURL, onReceive, etc.) ...
    }
    .modelContainer(container)
}
```

### Pattern 5: UserDefaults→SwiftData Migration (@ModelActor)

**What:** Background migration using @ModelActor. Sentinel key in UserDefaults.standard (not App Group) prevents re-execution. Dual-read fallback: services check SwiftData first, fall back to UserDefaults if sentinel not set.

**Example:**
```swift
// Source: Established sentinel pattern from existing MigrationTests.swift + @ModelActor docs
import SwiftData

private let migrationSentinelKey = "tithe.migration.v2_swiftdata"

@ModelActor
actor SwiftDataMigrationActor {

    func runIfNeeded() async {
        guard !UserDefaults.standard.bool(forKey: migrationSentinelKey) else { return }

        // 1. Read from App Group UserDefaults (source of truth until sentinel is set)
        let sessions = loadSessionsFromUserDefaults()
        let presets = loadPresetsFromUserDefaults()
        let consequences = loadConsequencesFromUserDefaults()

        // 2. Insert into SwiftData (via modelContext from @ModelActor)
        // Sessions and presets are NOT @Model types in phase 8 —
        // they stay in UserDefaults for now (DATA-04 is Phase 12).
        // Only UserProfile is inserted here if a Firebase user exists.

        // 3. Set sentinel ONLY after successful insert
        UserDefaults.standard.set(true, forKey: migrationSentinelKey)
    }
}

// Usage in TitheApp or AppDelegate:
// Task.detached {
//     let actor = SwiftDataMigrationActor(modelContainer: container)
//     await actor.runIfNeeded()
// }
```

**IMPORTANT SCOPE NOTE:** Phase 8 migration (DATA-02) migrates onboarding preferences and UserProfile-relevant data to SwiftData. FocusSession, SessionPreset, and ConsequenceRecord remain in App Group UserDefaults until Phase 12 (DATA-04 — session history). The migration service for phase 8 is specifically scoped to creating the UserProfile in SwiftData from onboarding data that already exists in UserDefaults.

### Anti-Patterns to Avoid

- **`let` for @Model relationships:** Relationships declared `let` compile fine but crash at runtime. All @Model properties must be `var`.
- **Inserting parent AND children manually:** @Model auto-inserts related objects. Insert only the parent; SwiftData inserts children automatically. Inserting both causes a fatal "Duplicate registration attempt" crash.
- **Unversioned initial schema:** Any @Model class without VersionedSchema will crash the moment a migration is needed. Non-negotiable: use VersionedSchema from day one.
- **`.modelContainer(for: [UserProfile.self])`:** The convenience modifier bypasses the migration plan. Always use `ModelContainer(for: schema, migrationPlan:)` and pass it via `.modelContainer(container)`.
- **`modelContext.save()` with cascade delete:** Calling `save()` explicitly while autosave is on breaks cascade delete rules. For phase 8 models, use autosave (the default) and avoid explicit `save()` calls except in @ModelActor contexts.
- **Adding @Model files to extension targets:** This causes APPLICATION_EXTENSION_API_ONLY build errors. SwiftData @Model files must have Tithe target membership only.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Nonce generation + hashing | Custom random/hash utility | CryptoKit + `SecRandomCopyBytes` (pattern from Firebase docs) | Edge cases in randomness; CryptoKit is FIPS-certified |
| Auth state persistence | Custom Keychain token storage | Firebase Auth built-in Keychain persistence | Firebase handles refresh, revocation, and expiry automatically |
| Sign in with Apple display name capture | Re-request on subsequent sign-ins | Store to Firestore on first sign-in only | Apple only provides name/email on first sign-in — it is not available again |
| Schema migration versioning | Custom migration flags | `VersionedSchema` + `SchemaMigrationPlan` | SwiftData handles version ordering and multi-step chaining |
| Duplicate Firestore profile writes | Client-side timestamp guard | `doc.exists == false` server check | Race conditions on first launch; server check is authoritative |

**Key insight:** The Firebase Auth + Sign in with Apple nonce flow has exactly one correct implementation. Deviating from the SHA256-hash-sent-to-Apple / raw-nonce-sent-to-Firebase pattern will result in `MissingOrInvalidNonce` errors that are difficult to debug.

---

## Common Pitfalls

### Pitfall 1: Apple Credential displayName Is Nil After First Sign-In

**What goes wrong:** On second sign-in (or sign-out + sign-in), `appleCredential.fullName` is nil and `appleCredential.email` is nil. The developer tries to update the user's profile and gets empty strings.

**Why it happens:** Apple's OAuth credential is single-use by design. Name and email are only transmitted on the very first authorization.

**How to avoid:** Use the `isNewUser` flag from `result.additionalUserInfo` to gate the Firestore write. Only write `displayName` and `email` when `isNewUser == true`. The Firestore `doc.exists == false` check is a redundant second guard.

**Warning signs:** `appleCredential.fullName?.givenName` returns nil on simulator where the user has previously authorized the app.

---

### Pitfall 2: VersionedSchema Crash — "Cannot Use Staged Migration with Unknown Model Version"

**What goes wrong:** App launches, crashes immediately with `fatalError` in SwiftData internal code referencing "unknown model version".

**Why it happens:** A @Model class was added without wrapping it in a VersionedSchema enum. When the `ModelContainer` attempts to set up the persistent store, SwiftData cannot reconcile the on-disk schema version with the in-memory model definition.

**How to avoid:** All @Model classes in phase 8 must be defined inside `extension SchemaV1 { ... }`. Never define a top-level @Model class outside the VersionedSchema.

**Warning signs:** Any build that adds a @Model class at the top level of a Swift file (not inside a VersionedSchema extension).

---

### Pitfall 3: SwiftData Files Added to Extension Targets

**What goes wrong:** Build fails with APPLICATION_EXTENSION_API_ONLY errors, or worse — the extension silently crashes at runtime due to OOM (6MB cap) when SwiftData initializes its stack.

**Why it happens:** SwiftData imports system frameworks that are marked unavailable in app extension contexts. The @Model macro generates code that calls non-extension-safe APIs.

**How to avoid:** Every SwiftData file (SchemaV1.swift, TitheMigrationPlan.swift, SwiftDataMigrationService.swift) must have Xcode target membership set to Tithe only. Verify in File Inspector for each file after creation.

**Warning signs:** Any compilation error in DeviceActivityMonitorExtension, ShieldConfigExtension, or ShieldActionExtension that mentions SwiftData, PersistentModel, or Observable.

---

### Pitfall 4: Firebase Auth Listener Never Removing — Memory Leak

**What goes wrong:** AuthService is deallocated but the listener callback still fires, potentially calling into a nil self. In practice this is a memory leak and potential crash.

**Why it happens:** `Auth.auth().addStateDidChangeListener` returns an opaque handle. The developer stores `currentUser` in the callback but forgets to remove the listener in `deinit`.

**How to avoid:** Store the `AuthStateDidChangeListenerHandle` in a property. Call `Auth.auth().removeStateDidChangeListener(handle)` in `deinit`.

**Warning signs:** Xcode Memory Graph shows multiple AuthService instances.

---

### Pitfall 5: @ModelActor Migration Actor — Multiple Instances

**What goes wrong:** Two parts of the app create separate `SwiftDataMigrationActor` instances from the same container. One migration completes and sets the sentinel; the other is still running. Race condition overwrites data.

**Why it happens:** @ModelActor creates its own ModelContext. If two actors share a container but have independent contexts, they can conflict.

**How to avoid:** Create the migration actor exactly once in `TitheApp.init()` (or a dedicated app-lifecycle coordinator) and pass it via environment or a shared service.

**Warning signs:** Migration runs appear to succeed but SwiftData data is missing or duplicated.

---

### Pitfall 6: Cascade Delete + Autosave Interaction

**What goes wrong:** Deleting a `UserProfile` does not delete its related `FocusSchedule` children. The orphaned children remain in the SQLite store.

**Why it happens:** A known SwiftData bug: calling `context.save()` explicitly while autosave is enabled breaks cascade delete rules. The two mechanisms interfere.

**How to avoid:** For cascade deletes on UserProfile.schedules and UserProfile.audits, define the relationship with `.cascade` delete rule and do NOT call `context.save()` explicitly when deleting. Let autosave handle it. In @ModelActor contexts where explicit save is needed, manually delete children before the parent.

**Warning signs:** Orphaned child records visible in SwiftData debug output; `FetchDescriptor` returning child objects after parent deletion.

---

### Pitfall 7: -ObjC Linker Flag with Firebase SPM — Duplicate Symbol Errors

**What goes wrong:** Adding `-ObjC` to Other Linker Flags causes duplicate symbol linker errors when mixing Firebase SPM packages with other Objective-C based dependencies.

**Why it happens:** `-ObjC` force-loads all ObjC categories globally. SPM handles this differently from CocoaPods, and some Firebase binary XCFrameworks get double-loaded.

**How to avoid:** For this project (no FirebaseAnalytics), the `-ObjC` flag is technically required only if FirebaseAnalytics is added. It is locked in CONTEXT.md regardless. If duplicate symbol errors appear after adding the flag, investigate whether other SPM packages (e.g., Plaid's LinkKit) are being double-loaded and add `-force_load` for specific libraries instead of the global `-ObjC`.

**Warning signs:** Linker errors mentioning "duplicate symbol" for ObjC class names after adding `-ObjC`.

---

## Code Examples

### Nonce Generation (Required for Sign in with Apple)
```swift
// Source: https://firebase.google.com/docs/auth/ios/apple
import CryptoKit

private func randomNonceString(length: Int = 32) -> String {
    precondition(length > 0)
    let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
    var result = ""
    var remaining = length
    while remaining > 0 {
        let randoms: [UInt8] = (0..<16).map { _ in
            var r: UInt8 = 0
            SecRandomCopyBytes(kSecRandomDefault, 1, &r)
            return r
        }
        randoms.forEach { r in
            guard remaining > 0 else { return }
            if r < charset.count {
                result.append(charset[Int(r)])
                remaining -= 1
            }
        }
    }
    return result
}

private func sha256(_ input: String) -> String {
    SHA256.hash(data: Data(input.utf8))
        .compactMap { String(format: "%02x", $0) }
        .joined()
}
```

### Firebase Auth State Listener Pattern
```swift
// Source: https://firebase.google.com/docs/auth/ios/start
// Auth state persists automatically in iOS Keychain — no manual token storage needed
// Listener fires IMMEDIATELY with current state on attachment (use for initial routing)

private var authStateHandle: AuthStateDidChangeListenerHandle?

init() {
    authStateHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
        Task { @MainActor in
            self?.currentUser = user
        }
    }
}

deinit {
    if let handle = authStateHandle {
        Auth.auth().removeStateDidChangeListener(handle)
    }
}
```

### First-Sign-In Firestore Write Guard
```swift
// Source: Community pattern verified against Firebase manage-users docs
private func createFirestoreProfileIfNeeded(uid: String, displayName: String, email: String) async {
    let ref = Firestore.firestore().collection("users").document(uid)
    do {
        let doc = try await ref.getDocument()
        guard doc.exists == false else { return }  // Idempotent guard
        try await ref.setData([
            "displayName": displayName,
            "email": email,
            "createdAt": FieldValue.serverTimestamp()
        ])
    } catch {
        // Log but don't surface — local SwiftData profile is the authoritative local source
        print("Firestore profile write failed: \(error)")
    }
}
```

### Email/Password Auth (Async/Await)
```swift
// Source: https://firebase.google.com/docs/auth/ios/password-auth
func signUp(email: String, password: String) async throws {
    let result = try await Auth.auth().createUser(withEmail: email, password: password)
    await createFirestoreProfileIfNeeded(uid: result.user.uid,
                                         displayName: result.user.displayName ?? "",
                                         email: email)
}

func signIn(email: String, password: String) async throws {
    try await Auth.auth().signIn(withEmail: email, password: password)
    // Auth state listener automatically updates currentUser
}

func signOut() throws {
    try Auth.auth().signOut()
    // Auth state listener automatically sets currentUser = nil
}
```

### Sentinel Guard Migration Pattern (matches existing codebase convention)
```swift
// Source: Established pattern from existing MigrationTests.swift + OnboardingState.migrateLegacyDataIfNeeded()
// Note: sentinel stored in UserDefaults.standard (not App Group) — matches AppGroup.Keys.didMigrateToAppGroup precedent

private static let migrationSentinelKeyV2 = "tithe.migration.v2_swiftdata"

static func runIfNeeded(context: ModelContext) {
    guard !UserDefaults.standard.bool(forKey: migrationSentinelKeyV2) else { return }

    // Read from App Group UserDefaults
    // Insert into SwiftData context
    // Only set sentinel after successful validation

    do {
        try context.save()
        UserDefaults.standard.set(true, forKey: migrationSentinelKeyV2)
    } catch {
        // Do NOT set sentinel on failure — will retry next launch
        print("SwiftData migration failed, will retry: \(error)")
    }
}
```

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `Auth.auth().signIn { result, error in ... }` | `try await Auth.auth().signIn(...)` | Firebase 7.x+ | Async/await is the preferred pattern in new Firebase iOS SDK; callbacks still work but result in callback nesting |
| `OAuthProvider.credential(withProviderID:)` | `OAuthProvider.appleCredential(withIDToken:rawNonce:fullName:)` | Firebase 8.x+ | Type-safe dedicated Apple credential builder; old method still works but deprecated |
| Unversioned SwiftData models | VersionedSchema from day one | SwiftData 1.0 (iOS 17) | Apple's own WWDC samples always start with V1; no migration path exists without it |
| `modelContainer(for: Schema([Model.self]))` | `ModelContainer(for: Schema(versionedSchema:), migrationPlan:)` | iOS 17 | Required when using VersionedSchema; convenience modifier bypasses migration plan |
| `@Model class Foo { let relationship: [Bar] }` | `@Model final class Foo { var relationship: [Bar] }` | SwiftData 1.0 | `let` relationships crash at runtime; `final` prevents subclassing bugs |

**Deprecated/outdated:**
- Firebase Dynamic Links: shut down August 25, 2025 — project already uses Universal Links (confirmed in REQUIREMENTS.md)
- `import Firebase` umbrella import: deprecated in Firebase 11.x — import specific products (`import FirebaseAuth`, `import FirebaseFirestore`)
- `Auth.auth().signIn(withEmail:password:completion:)` callback style: works but async/await is the project convention given iOS 17 minimum deployment

---

## Open Questions

1. **UserProfile creation timing for email sign-up (new user vs. returning user)**
   - What we know: Firebase `result.additionalUserInfo?.isNewUser` correctly identifies first sign-in
   - What's unclear: Whether the email/password flow should also show a `displayName` input field during sign-up, or infer it from email prefix
   - Recommendation: Add an optional displayName field to the email sign-up form. Fall back to email prefix if left blank.

2. **Firestore Security Rules for `users` collection**
   - What we know: The write pattern uses `db.collection("users").document(uid)` — writes must be authenticated
   - What's unclear: Whether Firestore rules for the `users` collection are already configured in `tithe-app-192e5` or need to be set up
   - Recommendation: Rules should allow `create` only when `request.auth.uid == uid` and `update` / `delete` blocked (or limited). Verify in Firebase Console before testing.

3. **SwiftData migration scope for phase 8 (DATA-02)**
   - What we know: The requirement says "existing session/preset/consequence data migrates from App Group UserDefaults to SwiftData"
   - What's unclear: FocusSession, SessionPreset, and ConsequenceRecord are NOT @Model types in phase 8's schema (only UserProfile and related audit/schedule models are). DATA-04 (phase 12) covers session history paging.
   - Recommendation: Phase 8 migration service (08-02) should migrate onboarding data → UserProfile in SwiftData, with dual-read fallback for the new UserProfile fields. FocusSession/PresetStore/ConsequenceStore STAY in UserDefaults and are NOT touched in this phase. Clarify scope with planner before implementing 08-02.

---

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | XCTest (existing, no additional setup) |
| Config file | None — Xcode scheme-based |
| Quick run command | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:TitheTests/AuthServiceTests` |
| Full suite command | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16'` |

### Phase Requirements → Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| AUTH-01 | UserProfile created in SwiftData after Apple sign-in | unit (mock AuthResult) | `xcodebuild test ... -only-testing:TitheTests/AuthServiceTests` | ❌ Wave 0 |
| AUTH-02 | createUser + signIn email/password flows | unit (mock Auth) | `xcodebuild test ... -only-testing:TitheTests/AuthServiceTests` | ❌ Wave 0 |
| AUTH-03 | Auth state listener publishes user on relaunch | unit (mock listener) | `xcodebuild test ... -only-testing:TitheTests/AuthServiceTests` | ❌ Wave 0 |
| AUTH-04 | Unauthenticated user routed to SignInView | manual-only (requires UI) | — | manual |
| DATA-01 | ModelContainer initializes without crash; all 6 model types inserted/fetched | unit | `xcodebuild test ... -only-testing:TitheTests/SwiftDataSchemaTests` | ❌ Wave 0 |
| DATA-02 | Migration sentinel prevents re-run; UserProfile created from UserDefaults data | unit | `xcodebuild test ... -only-testing:TitheTests/SwiftDataMigrationTests` | ❌ Wave 0 |
| DATA-03 | Extension targets compile without SwiftData symbols | build verification | `xcodebuild build -scheme DeviceActivityMonitorExtension` | implicit |

### Sampling Rate
- **Per task commit:** `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:TitheTests/<TaskTestFile> 2>&1 | grep -E "Test Suite|FAILED|error:"`
- **Per wave merge:** Full suite: `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16'`
- **Phase gate:** Full suite green before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] `TitheTests/AuthServiceTests.swift` — covers AUTH-01, AUTH-02, AUTH-03
- [ ] `TitheTests/SwiftDataSchemaTests.swift` — covers DATA-01 (ModelContainer init, all 6 model CRUD)
- [ ] `TitheTests/SwiftDataMigrationTests.swift` — covers DATA-02 (sentinel guard, UserProfile creation from UserDefaults)
- [ ] Firebase test doubles (mock `Auth`, mock `Firestore`) — needed by AuthServiceTests. Use protocols or lightweight fakes, not the real Firebase SDK in unit tests.

---

## Sources

### Primary (HIGH confidence)
- [firebase.google.com/docs/auth/ios/apple](https://firebase.google.com/docs/auth/ios/apple) — Nonce flow, OAuthProvider.appleCredential, first-sign-in displayName behavior
- [firebase.google.com/docs/ios/setup](https://firebase.google.com/docs/ios/setup) — SPM package URL, GoogleService-Info.plist setup
- [firebase.google.com/docs/auth/ios/password-auth](https://firebase.google.com/docs/auth/ios/password-auth) — createUser + signIn async patterns
- [firebase.google.com/docs/auth/ios/start](https://firebase.google.com/docs/auth/ios/start) — addStateDidChangeListener, Keychain persistence behavior
- [firebase.google.com/support/release-notes/ios](https://firebase.google.com/support/release-notes/ios) — SDK 11.13.0 confirmed as latest 11.x release
- [developer.apple.com/documentation/swiftdata/schemamigrationplan](https://developer.apple.com/documentation/swiftdata/schemamigrationplan) — SchemaMigrationPlan API
- [developer.apple.com/documentation/swiftdata/modelcontainer](https://developer.apple.com/documentation/swiftdata/modelcontainer) — ModelContainer initialization

### Secondary (MEDIUM confidence)
- [github.com/firebase/firebase-ios-sdk/blob/main/SwiftPackageManager.md](https://github.com/firebase/firebase-ios-sdk/blob/main/SwiftPackageManager.md) — -ObjC requirement scoped to FirebaseAnalytics specifically
- [hackingwithswift.com/quick-start/swiftdata/how-to-create-a-complex-migration-using-versionedschema](https://www.hackingwithswift.com/quick-start/swiftdata/how-to-create-a-complex-migration-using-versionedschema) — VersionedSchema patterns with code examples (multiple releases)
- [wadetregaskis.com/swiftdata-pitfalls](https://wadetregaskis.com/swiftdata-pitfalls/) — SwiftData `let` relationship crash, auto-save bugs
- [developer.apple.com/forums/thread/740649](https://developer.apple.com/forums/thread/740649) — SwiftData cascade delete + save() interaction bug confirmed
- [brightdigit.com/tutorials/swiftdata-modelactor](https://brightdigit.com/tutorials/swiftdata-modelactor/) — @ModelActor pattern, single-instance-per-container requirement

### Tertiary (LOW confidence — flagged for validation)
- Community consensus on "never unversioned @Model" — widely repeated but no single Apple doc states this definitively. The crash behavior itself is well-documented. LOW confidence only on the "always" framing; the underlying crash is confirmed.

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — Firebase 11.x SPM URL and product names confirmed via official docs; SwiftData is system framework
- Architecture: HIGH — VersionedSchema V1 pattern confirmed by Apple WWDC23 session + multiple authoritative sources
- Sign in with Apple nonce flow: HIGH — confirmed via firebase.google.com/docs/auth/ios/apple (official)
- Pitfalls: HIGH for `let` relationship crash (confirmed by Apple Developer Forums + multiple sources); MEDIUM for cascade delete bug (confirmed as bug in forums, workarounds vary)
- Migration pattern: HIGH — sentinel guard pattern already in use in this codebase (MigrationTests.swift confirms the pattern works)

**Research date:** 2026-04-02
**Valid until:** 2026-06-01 (Firebase 11.x is stable; SwiftData bugs documented are iOS 17/18 — check for iOS 19 changes if research is reused after WWDC 2026)
