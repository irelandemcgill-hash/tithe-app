# Phase 8 Context: Auth + SwiftData Foundation

## Phase Goal
Authenticated users have a persistent identity in SwiftData and Firestore, existing session data migrates from UserDefaults without loss, and the app correctly routes unauthenticated users to sign-in.

## Requirements
AUTH-01, AUTH-02, AUTH-03, AUTH-04, DATA-01, DATA-02, DATA-03

## Decisions

### 1. Auth Flow Placement
**Decision:** Auth lives at the end of onboarding, after Screen 6.
**Rationale:** Best practice for consumer apps (Headspace, Calm, Duolingo pattern). User sees the full value prop and commits emotionally before being asked to sign in. Maximizes conversion. Simplifies routing logic: `!onboardingComplete → onboarding`, `!authenticated → sign-in`, `else → dashboard`.

### 2. Existing User Routing
**Decision:** Non-issue — no external v1.0 users exist.
**Rationale:** v1.0 has not shipped to the App Store. By the time the app launches, auth will already be integrated. The only "existing user" is the developer's test device. No grace period, no soft prompt, no skip-for-now logic needed.

### 3. Sign-In Screen UX
**Decision:**
- **Hierarchy:** Sign in with Apple button dominant (ASAuthorizationAppleIDButton, large, centered). Email/password secondary — subtle "or sign in with email" text link below that expands to a combined sign-in/sign-up form.
- **Headline copy:** "Let's make it official."
- **Skip option:** None. Auth is mandatory — it's a hard dependency for Firestore, community, and subscriptions. One-tap Apple sign-in is low enough friction.
- **Brand alignment:** Heritage luxury aesthetic — RomeluVomelu headline, RoyaleCouture-Sans body (via TitheTypography tokens), Court Green/Cream palette, consistent with post-onboarding screens.

### 4. Migration Strategy
**Decision:** Build the UserDefaults→SwiftData migration service (plan 08-02 stays).
**Rationale:** TestFlight testers will have UserDefaults data before any SwiftData update ships. Migration code is hardest to write after the fact when key shapes may have changed. Dual-read fallback (SwiftData first, UserDefaults fallback if sentinel not set) is cheap insurance with zero data loss risk. Old data stays untouched until migration is verified.

## Technical Context (from research)

### Already Decided (prior sessions)
- Firebase SDK 11.x (not 12.x — requires Swift 6/Xcode 16.2+)
- SwiftData main app only; extensions stay on App Group UserDefaults permanently (6MB memory cap)
- Apple OAuth credential is single-use — store display name + email to Firestore on first sign-in only
- Migration needs sentinel guard + dual-read fallback, no rollback
- `-ObjC` linker flag required for FirebaseAuth
- Firebase project: `tithe-app-192e5` on Blaze plan

### Codebase State
- **No auth code exists** — no Firebase imports, no Sign in with Apple, no GoogleService-Info.plist
- **No SwiftData usage** — zero @Model classes, no ModelContainer
- **8 UserDefaults stores** to migrate: SessionStore, PresetStore, SessionPreferencesStore, OnboardingStore, ConsequenceStore, LinkedAccountStore, DonationStore (inner), plus AppGroup.Keys enum with ~25 keys
- **TitheApp.swift** currently gates on `onboardingState.isOnboardingComplete` — auth gate needs to be added as a second condition
- **16 services** with protocol-based design — architecture ready for AuthService addition
- **7 models** exist; 3+ new ones needed (UserProfile, FocusSchedule, AlgorithmAudit family)

### Extension Boundary (critical constraint)
Extensions (DeviceActivityMonitorExtension, ShieldConfigurationExtension, ShieldActionExtension) must NEVER import SwiftData or Firebase. They continue using App Group UserDefaults exclusively. The 6MB extension memory cap means SwiftData's overhead would cause silent OOM kills.

## Plans
- 08-01: SwiftData schema — ModelContainer setup, VersionedSchema, UserProfile/FocusSchedule/AlgorithmAudit models, main app target only
- 08-02: UserDefaults-to-SwiftData migration — SwiftDataMigrationService with sentinel guard, dual-read fallback, background ModelActor migration, validate-before-clear
- 08-03: AuthService — Sign in with Apple + Firebase Auth nonce flow, UserProfile creation on first sign-in (display name + email stored to Firestore on first sign-in only), auth state persistence
- 08-04: Auth UI + routing — SignInView (Apple button + email/password form), TitheApp root routing based on auth state, sign-out action in Settings
