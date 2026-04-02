---
phase: 08-auth-swiftdata-foundation
plan: 03
subsystem: auth
tags: [firebase, firebaseauth, firebasefirestore, sign-in-with-apple, swiftdata, spm]

# Dependency graph
requires:
  - phase: 08-auth-swiftdata-foundation/08-01
    provides: SchemaV1.UserProfile model and ModelContainer wired into TitheApp

provides:
  - AuthService: @MainActor ObservableObject with Sign in with Apple (nonce flow), email/password auth, and auth state persistence
  - Firebase iOS SDK 11.0.0 integrated via SPM (FirebaseAuth + FirebaseFirestore)
  - GoogleService-Info.plist placeholder at Tithe/GoogleService-Info.plist (user must replace with real file)
  - UserProfile created in SwiftData + mirrored to Firestore on first sign-in
  - FirebaseApp.configure() called first in TitheApp.init()
  - AuthService injected as environmentObject to dashboard and onboarding branches

affects:
  - 08-04-auth-routing (adds sign-in screen gate using authService.currentUser)
  - 09-community (uses Firebase UID for Firestore community queries)
  - 10-session-audit (uses UserProfile from SwiftData)

# Tech tracking
tech-stack:
  added:
    - FirebaseAuth 11.0.0 (via firebase-ios-sdk SPM package, upToNextMinorVersion from 11.0.0)
    - FirebaseFirestore 11.0.0 (same package)
    - FirebaseCore 11.0.0 (transitive, used for FirebaseApp.configure())
    - AuthenticationServices (system framework — ASAuthorizationAppleIDProvider)
    - CryptoKit (system framework — SHA256 nonce hashing)
  patterns:
    - Sign in with Apple 3-step nonce flow: raw nonce stored locally, SHA256 hash sent to Apple, raw nonce sent to Firebase
    - Apple single-use credential pattern: capture displayName/email in didCompleteWithAuthorization, write to Firestore before session ends
    - isNewUser guard on signInToFirebase: prevents duplicate Firestore and SwiftData writes on repeat sign-ins
    - doc.exists guard on Firestore write: second layer of protection against duplicate profile creation
    - Non-fatal Firestore writes: local SwiftData UserProfile is authoritative; Firestore failures are logged but do not surface to user
    - pending-auth migration sentinel: createUserProfile checks for firebaseUID == "pending-auth" to upgrade pre-auth profiles

key-files:
  created:
    - Tithe/Services/AuthService.swift
    - Tithe/GoogleService-Info.plist (placeholder — must replace with real file from Firebase Console)
  modified:
    - Tithe/TitheApp.swift (FirebaseApp.configure, AuthService init + injection)
    - Tithe.xcodeproj/project.pbxproj (Firebase SPM, -ObjC flag, file references)
    - Tithe.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved

key-decisions:
  - "Firebase SDK pinned to upToNextMinorVersion from 11.0.0 — 11.x resolved to 11.0.0 via SPM, all transitive deps resolved"
  - "-ObjC added to OTHER_LDFLAGS in both Debug and Release Tithe build configurations — per locked CONTEXT.md decision"
  - "ASAuthorizationControllerDelegate methods are NOT nonisolated — whole class is @MainActor, delegates run on main actor"
  - "GoogleService-Info.plist is a placeholder — user must download real file from Firebase Console before auth works at runtime"
  - "AuthService.configure(modelContext:) called after ModelContainer init in TitheApp — single point of SwiftData wiring"

patterns-established:
  - "Firebase nonce pattern: randomNonceString (SecRandomCopyBytes) + sha256 (CryptoKit SHA256.hash) — reuse for any future OAuth flows"
  - "Non-fatal cloud writes: catch Firestore errors, print, return — local SwiftData is authoritative source of truth"
  - "Two-layer duplicate guard: isNewUser flag + doc.exists check — both required because isNewUser can be wrong on edge cases"

requirements-completed: [AUTH-01, AUTH-02, AUTH-03]

# Metrics
duration: 35min
completed: 2026-04-02
---

# Phase 8 Plan 3: Firebase Auth Service Summary

**Firebase Auth 11.0.0 integrated via SPM with Sign in with Apple nonce flow, email/password auth, SwiftData UserProfile creation, and Firestore cloud mirroring on first sign-in**

## Performance

- **Duration:** 35 min
- **Started:** 2026-04-02T06:00:00Z
- **Completed:** 2026-04-02T06:35:00Z
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments

- Firebase iOS SDK 11.0.0 added to project via SPM (`project.pbxproj`) — FirebaseAuth + FirebaseFirestore linked to Tithe target only, all transitive dependencies resolved
- AuthService created with full Sign in with Apple 3-step nonce flow (random nonce + SHA256 + OAuthProvider.appleCredential), email/password sign-up/sign-in/sign-out, and auth state persistence via `addStateDidChangeListener`
- UserProfile created in SwiftData and mirrored to Firestore on first sign-in — Apple's single-use credential captured immediately, two-layer duplicate guard (isNewUser + doc.exists) prevents repeat writes
- TitheApp wired: `FirebaseApp.configure()` called first in `init()`, AuthService initialized with `container.mainContext`, injected as `environmentObject` to both dashboard and onboarding branches
- Extension targets (ShieldConfigExtension, DeviceActivityMonitorExtension) confirmed still building without Firebase imports

## Task Commits

1. **Task 1: Configure project for Firebase SDK** - `1b990cd` (chore)
2. **Task 2: Create AuthService and wire into TitheApp** - `1d102e9` (feat)

**Plan metadata:** _(committed with this SUMMARY)_

## Files Created/Modified

- `Tithe/Services/AuthService.swift` — Created: @MainActor ObservableObject with Sign in with Apple nonce flow, email/password auth, createUserProfile (SwiftData + Firestore)
- `Tithe/GoogleService-Info.plist` — Created: placeholder plist with instructions; must be replaced with real file from Firebase Console before auth works at runtime
- `Tithe/TitheApp.swift` — Modified: added `import FirebaseCore`, `FirebaseApp.configure()` first in init, AuthService wiring, `.environmentObject(authService)` on both branches
- `Tithe.xcodeproj/project.pbxproj` — Modified: Firebase SPM package + product deps, `OTHER_LDFLAGS = -ObjC`, file references for AuthService.swift + GoogleService-Info.plist, Frameworks and Resources build phase entries
- `Tithe.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved` — Updated: Firebase 11.0.0 + all transitive deps (AppCheck, GTMSessionFetcher, GoogleUtilities, gRPC, abseil, leveldb, nanopb, SwiftProtobuf, etc.)

## Decisions Made

- **Firebase SDK version:** Pinned to `upToNextMinorVersion from: "11.0.0"` per locked CONTEXT.md decision. Resolved to 11.0.0 via SPM.
- **`-ObjC` linker flag:** Added to both Debug and Release Tithe build configurations. Required per locked CONTEXT.md decision; harmless without FirebaseAnalytics, required if it is ever added.
- **`@MainActor` delegates:** `ASAuthorizationControllerDelegate` methods are not `nonisolated` — the entire class is `@MainActor`, so delegates run on the main actor. Removing `nonisolated` was required to fix a Swift concurrency error accessing `@Published` properties.
- **GoogleService-Info.plist is a placeholder:** The file is added to the project with correct target membership (Tithe only), but contains placeholder values. Firebase will crash at launch until the real file from Firebase Console project `tithe-app-192e5` is in place. This is documented in the file itself and in User Setup Required below.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Removed nonisolated from ASAuthorizationControllerDelegate methods**
- **Found during:** Task 2 (AuthService compilation)
- **Issue:** The plan's AuthService skeleton used `nonisolated` on the delegate methods, but the entire class is `@MainActor`. Accessing `currentNonce` (a `@MainActor` property) from `nonisolated` context is a Swift concurrency error. The compiler also warned about UIKit main-actor properties in `presentationAnchor(for:)`.
- **Fix:** Removed `nonisolated` keyword from all three delegate methods. The `ASAuthorizationController` delegate is called on the main thread so no isolation change is needed — the `@MainActor` class annotation ensures correctness.
- **Files modified:** `Tithe/Services/AuthService.swift`
- **Verification:** `xcodebuild build` succeeds with `** BUILD SUCCEEDED **` and zero errors
- **Committed in:** `1d102e9` (Task 2 commit)

---

**Total deviations:** 1 auto-fixed (Rule 1 — Bug)
**Impact on plan:** Essential correctness fix. The delegate pattern used in the research/plan was valid for Swift 5.5 strict concurrency mode but not for @MainActor-annotated classes. No scope creep.

## Issues Encountered

- **SPM resolution transiently failed twice** before succeeding on a third `xcodebuild -resolvePackageDependencies` run. The error referenced `grpc-binary 1.36.1` and a corrupted local Swift package cache. Retrying without cache clearing resolved it. Firebase 11.0.0 and all 14 transitive dependencies now in `Package.resolved`.

## User Setup Required

Before Firebase Auth will work at runtime, the user must complete these steps:

### 1. Replace GoogleService-Info.plist

1. Go to [Firebase Console](https://console.firebase.google.com/project/tithe-app-192e5/settings/general)
2. Under "Your apps" find iOS app with bundle ID `com.takeyourtithe.tithe`
3. Click "GoogleService-Info.plist" to download
4. Replace `/Users/irelandmcgill/Tithe/Tithe/GoogleService-Info.plist` with the downloaded file
5. Verify target membership: in Xcode, select the file and check File Inspector — Tithe ONLY (not extensions)

### 2. Enable Firebase Auth providers

In [Firebase Console > Authentication > Sign-in method](https://console.firebase.google.com/project/tithe-app-192e5/authentication/providers):
- Enable **Apple** provider
- Enable **Email/Password** provider

### 3. Add Sign in with Apple capability

In [Apple Developer Portal](https://developer.apple.com/account/resources/identifiers/list):
- Find identifier `com.takeyourtithe.tithe`
- Enable **Sign In with Apple**

In Xcode:
- Tithe target > Signing & Capabilities > `+` > Sign in with Apple

## Next Phase Readiness

- `AuthService` is fully wired and available as `@EnvironmentObject` throughout the app
- `currentUser: FirebaseAuth.User?` is the single source of truth for auth state — nil means unauthenticated
- Plan 08-04 can add the auth routing gate: `if !onboardingState.isOnboardingComplete → onboarding` / `else if authService.currentUser == nil → SignInView()` / `else → dashboard`
- GoogleService-Info.plist placeholder will cause a crash at launch until replaced — must be done before first TestFlight build

---
*Phase: 08-auth-swiftdata-foundation*
*Completed: 2026-04-02*
