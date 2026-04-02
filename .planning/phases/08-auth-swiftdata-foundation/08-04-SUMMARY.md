---
phase: 08-auth-swiftdata-foundation
plan: 04
subsystem: auth
tags: [swiftui, firebase, sign-in-with-apple, routing, authentication]

requires:
  - phase: 08-03
    provides: AuthService with startSignInWithApple, signIn, signUp, signOut, currentUser published property

provides:
  - SignInView with Apple sign-in button, expandable email/password form, Tithe brand styling
  - Three-gate routing in TitheApp: onboarding -> auth -> dashboard
  - Account section in SettingsView with sign-out button

affects: [dashboard, settings, onboarding, all screens requiring auth context]

tech-stack:
  added: []
  patterns:
    - Three-gate conditional routing via Group in WindowGroup body
    - EnvironmentObject propagation: authService injected at each routing branch

key-files:
  created:
    - Tithe/Screens/Auth/SignInView.swift
  modified:
    - Tithe/TitheApp.swift
    - Tithe/Screens/SettingsView.swift
    - Tithe.xcodeproj/project.pbxproj

key-decisions:
  - "Custom Button styled as Apple sign-in (not SwiftUI SignInWithAppleButton) to support Firebase nonce flow via ASAuthorizationController delegate"
  - "Three-gate routing uses negated conditions (!onboardingComplete, currentUser == nil) so each gate is the exceptional case, not the happy path"
  - "SignInView Auth group added to project.pbxproj with explicit file reference (SOURCE_ROOT path) matching project conventions"

patterns-established:
  - "Auth gate: authService.currentUser == nil as the routing predicate — Firebase auth state listener sets this on launch from Keychain"
  - "SettingsView receives authService via @EnvironmentObject — injected at NavigationStack level in TitheApp Gate 3 branch"

requirements-completed: [AUTH-04]

duration: 10min
completed: 2026-04-02
---

# Phase 8 Plan 4: SignInView, Three-Gate Routing, and Settings Sign-Out Summary

**SignInView with RomeluVomelu headline and custom Apple sign-in button wired to AuthService nonce flow, three-gate routing (onboarding -> auth -> dashboard) in TitheApp, and Account/Sign Out section in SettingsView**

## Performance

- **Duration:** 10 min
- **Started:** 2026-04-02T10:15:54Z
- **Completed:** 2026-04-02T10:26:00Z
- **Tasks:** 2 (Task 3 is a checkpoint:human-verify — pending user verification)
- **Files modified:** 4

## Accomplishments
- SignInView created with Tithe brand styling: "Let's make it official." headline in RomeluVomelu 32pt, Court Green/Cream palette, custom Apple button calling authService.startSignInWithApple(), expandable email/password form with sign-up/sign-in toggle, loading overlay, and error display
- Three-gate routing wired in TitheApp: unauthenticated users after onboarding see SignInView; authenticated users land on Dashboard; all existing fullScreenCovers and scene modifiers preserved
- Account section added to SettingsView at top with display name row and Sign Out button that calls authService.signOut()
- SignInView.swift added to Xcode project (Auth group under Screens, SOURCE_ROOT file reference, Tithe Sources build phase)

## Task Commits

1. **Task 1: Create SignInView** - `239de98` (feat)
2. **Task 2: Wire three-gate routing and Settings sign-out** - `2d4ccd8` (feat)

## Files Created/Modified
- `Tithe/Screens/Auth/SignInView.swift` - Sign-in screen with Apple button, expandable email/password form, brand styling
- `Tithe/TitheApp.swift` - Three-gate routing: onboarding -> auth (SignInView) -> dashboard
- `Tithe/Screens/SettingsView.swift` - Account section with sign-out button, @EnvironmentObject authService added
- `Tithe.xcodeproj/project.pbxproj` - Auth group + SignInView.swift file reference + Sources build phase entry

## Decisions Made
- Used a custom `Button` styled to look like Sign in with Apple (not the SwiftUI `SignInWithAppleButton` wrapper) so that the tap calls `authService.startSignInWithApple()` directly. The SwiftUI wrapper's `onCompletion` handler bypasses the Firebase nonce flow which requires ASAuthorizationControllerDelegate.
- Three-gate routing uses negated booleans (`!onboardingComplete`, `currentUser == nil`) so each `if` branch represents the exception/gate state, with the authenticated dashboard as the final `else`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Added SignInView.swift to Xcode project.pbxproj**
- **Found during:** Task 2 (build after TitheApp referenced SignInView)
- **Issue:** Build failed with "cannot find 'SignInView' in scope" — new file not registered in project.pbxproj
- **Fix:** Added PBXBuildFile entry (AAA00110), PBXFileReference entry (BBB00110), Auth group (EEE00008) under Screens, and Sources build phase entry
- **Files modified:** Tithe.xcodeproj/project.pbxproj
- **Verification:** BUILD SUCCEEDED after project.pbxproj update
- **Committed in:** 2d4ccd8 (Task 2 commit)

---

**Total deviations:** 1 auto-fixed (Rule 3 - Blocking)
**Impact on plan:** Required fix; new Swift files must be registered in project.pbxproj explicitly. No scope creep.

## Issues Encountered
- iPhone 16 simulator not available (OS 26.2 machines only have iPhone 17 series) — used iPhone 17 simulator (`id=3B1D3859-0777-4F3F-AFF6-BEE14DA67F54`). Build criteria unchanged.

## User Setup Required
None — no external service configuration required for this plan.

## Next Phase Readiness
- Task 3 (checkpoint:human-verify) awaiting user testing on physical device for Sign in with Apple end-to-end flow
- After verification: Phase 8 Auth + SwiftData Foundation complete
- Ready to proceed to Phase 9 (Community / invite links) once checkpoint approved

---
*Phase: 08-auth-swiftdata-foundation*
*Completed: 2026-04-02*
