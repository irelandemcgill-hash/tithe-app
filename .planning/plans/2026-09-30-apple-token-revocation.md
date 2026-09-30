# Apple token revocation on account deletion (Guideline 5.1.1(v)) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. In every subagent brief: no background pollers or wait loops, no desktop automation, no banned git (`push`, `reset`, `stash`, `clean`, `rebase`, `checkout --`, `--amend`, `add -p`), never read `.env` or `GoogleService-Info.plist`, never open the Apple, Firebase or Plaid consoles, never print or handle a key, token, authorization code or password. Treat every agent report as asserted-by-others until checked in code.

**Goal:** when a member who signed in with Apple deletes the account, Tithe revokes the member's Sign in with Apple tokens before the account is removed, as Apple requires of every app that offers Sign in with Apple; a member who signed in with email only is unaffected.

**Architecture (client side, no backend change):** at deletion, `AuthService` asks Apple to re-authorize (a fresh `ASAuthorizationAppleIDCredential` carries a fresh `authorizationCode`), re-authenticates the Firebase user with that credential (proves it is the same Apple ID), then calls `Auth.auth().revokeToken(withAuthorizationCode:)`, and only then calls the existing `deleteAccount` callable. Firebase Authentication performs the Apple code exchange and revocation server side, using the Apple provider's Services ID and OAuth code flow configuration (Team ID, Key ID, private key) that the founder enters in the Firebase console. One new file holds a pure register (who carries Apple, what each failure means to the member) and a small single-use Apple re-authorizer; `SettingsView` gains one alert. Nothing is deployed.

**Tech Stack:** SwiftUI, AuthenticationServices, FirebaseAuth 11.0.0 (`Package.resolved`, unchanged), XCTest.

**Label key used throughout:** *verified-in-code* (file:line, read 2026-09-30 in `~/Tithe-lane` at `ef65c5fd`), *verified-in-docs* (URL, fetched 2026-09-30), *not-yet-checked* (said out loud).

---

## Why this is needed, and why this design (reconnaissance, 2026-09-30)

**The requirement.**
- Guideline 5.1.1(v): "If your app supports account creation, you must also offer account deletion within the app." *verified-in-docs* https://developer.apple.com/app-store/review/guidelines/
- Apple's account-deletion guidance: "Apps that support Sign in with Apple should use the Sign in with Apple REST API to revoke user tokens." *verified-in-docs* https://developer.apple.com/support/offering-account-deletion-in-your-app/
- The REST endpoint is `POST https://appleid.apple.com/auth/revoke`, `application/x-www-form-urlencoded`, with `client_id` (App ID or Services ID), `client_secret` (a JWT signed with the Sign in with Apple private key), `token` (a refresh or access token) and optional `token_type_hint`; 200 means "revoked successfully or was previously invalid". *verified-in-docs* https://developer.apple.com/documentation/signinwithapplerestapi/revoke-tokens (read through the page's JSON at `developer.apple.com/tutorials/data/documentation/signinwithapplerestapi/revoke-tokens.json`)
- The token to revoke comes from exchanging an authorization code, which "is single-use only and valid for five minutes". *verified-in-docs* https://developer.apple.com/documentation/signinwithapplerestapi/generate-and-validate-tokens
- When no token or code can be had: "you must still fulfill the user's account deletion request", delete the data, and "Direct the user to manually revoke access" (https://support.apple.com/en-us/102571). *verified-in-docs* TN3194, https://developer.apple.com/documentation/technotes/tn3194-handling-account-deletions-and-revoking-tokens-for-sign-in-with-apple

**What the app does today.**
- Sign in with Apple is offered: `startSignInWithApple()` and the delegate at `Tithe/Services/AuthService.swift:86-179`, Firebase sign-in at `:183-232`. *verified-in-code*
- Email and password sign-in is also offered (`AuthService.swift:234-309`). *verified-in-code*
- Deletion: Settings row "Delete Account" (`Tithe/Screens/SettingsView.swift:408-429`), confirmation dialog (`:431-442`), failure alert P-57 "Your account was not deleted." with Try again (`:443-456`), `performAccountDeletion()` (`:463-477`), seam `shouldShowDeletionFailedAlert` (`:484-486`, always true). *verified-in-code*
- `AuthService.deleteAccount()` (`:344-374`) calls the callable `deleteAccount` (`:349-350`), then clears SwiftData, the Keychain and the imagery cache; the auth listener (`:55-63`) turns `currentUser` nil. *verified-in-code*
- The callable (`backend/functions/index.js:1283-1478`) removes Plaid items, Firestore data and finally the Auth user (`:1469-1474`); it never touches Apple. *verified-in-code*
- Nothing revokes an Apple token: `grep -rn "revokeToken\|authorizationCode\|auth/revoke" Tithe backend TitheTests` returns zero matches. *verified-in-code*
- The shipped deletion surface is the legacy `SettingsView` (presented from `Tithe/TitheApp.swift:716`). The redesign `SettingsDeleteScreen` (`Tithe/Screens/Redesign/SettingsScreens.swift:320-398`) is a fixture reachable only through the DEBUG router (`Tithe/Debug/DebugScreenRouter.swift:49,213`); its `deleteAction` is a closure that deletes nothing. *verified-in-code*

**What the pinned SDK offers.**
- FirebaseAuth is 11.0.0 (`Tithe.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved:23-28`). *verified-in-code*
- `Auth.revokeToken(withAuthorizationCode:)` exists in 11.0.0, completion form at `FirebaseAuth/Sources/Swift/Auth/Auth.swift:1435` and `async throws` form at `:1456` (checkout at `~/Library/Developer/Xcode/DerivedData/tithe-lane-gate/SourcePackages/checkouts/firebase-ios-sdk`, tag 11.0.0). It sends `accounts:revokeToken` with `providerId: apple.com`, `tokenType: authorizationCode`, the code and the user's ID token (`Backend/RPC/RevokeTokenRequest.swift:18-80`). *verified-in-code (SDK)*
- **Hazard:** the method starts with `currentUser?.internalGetToken { ... }` (`Auth.swift:1437`). With no current user the optional chain does nothing and the completion is never called, so the `async` form never returns. The plan guards `Auth.auth().currentUser` before the call. *verified-in-code (SDK)*
- `User.reauthenticate(with:) async throws` exists (`User/User.swift:431`); `AuthErrorCode.userMismatch = 17024`, `.networkError = 17020`, `.nullUser = 17067` (`Utilities/AuthErrors.swift:114,102,241`); `AuthProviderID.apple.rawValue == "apple.com"`, `.email == "password"` (`AuthProvider/AuthProviderStrings.swift:18-21`). *verified-in-code (SDK)*
- Firebase's documented pattern, verbatim steps: "Make sure you filled out the Services ID and OAuth code flow configuration section of the Sign in with Apple provider configuration" and "Since Firebase does not store user tokens when users are created with Sign in with Apple, you must ask the user to sign in again before revoking their token and deleting the account"; then "Obtain the authorization code from the ASAuthorizationAppleIDCredential, and use it to call Auth.auth().revokeToken(withAuthorizationCode:)". The OAuth code flow section takes "your Apple Team ID and the private key and key ID". *verified-in-docs* https://firebase.google.com/docs/auth/ios/apple (section "Token revocation" and "Enable Apple as a sign-in provider")

**Design chosen: client side through Firebase.** Reasons, in order:
1. No backend edit, no new Functions secret, no deploy. The `.p8` key lives only in the Firebase console, entered by the founder; the agent never sees it, and nothing in the repo refers to it.
2. It is Firebase's documented path for exactly this case, on the SDK already pinned; no SDK bump.
3. The server-side alternative (a `client_secret` JWT signed in a callable with the `.p8` as a Functions secret, the app sending the fresh authorization code to `deleteAccount`, the callable exchanging it at `/auth/token` and posting to `/auth/revoke`) needs a new secret, a JWT library or hand-rolled ES256 signing, a callable contract change, a backend test suite change, and a deploy stamped in `DEPLOYED.md`. It needs the same fresh authorization code from the same Apple re-prompt, so it saves the member nothing. Rejected as more moving parts for the same result.
4. A fresh re-authorization is unavoidable in either design: the app has never stored a refresh token, and a code is single-use and five minutes long (docs above).

**Not-yet-checked, said out loud:**
- Whether the Firebase Apple provider for project `tithe-app-192e5` (`backend/.firebaserc:3`) already has the Services ID and OAuth code flow fields filled. Hers to look; the agent does not open consoles.
- Whether Firebase's revocation accepts a code minted for the native App ID (`com.takeyourtithe.tithe`, `Tithe.xcodeproj/project.pbxproj:3371`) with the key configured there. Firebase's own sample is a native iOS flow, which suggests yes, but the only proof is her walk in Task 5 (Tithe gone from the device's Sign in with Apple list afterwards).

---

## Gap Audit (founder standing rule, 2026-09-09)

### 1. Gap Audit Checklist

Flow audited end to end: Settings → Delete Account → confirmation → (Apple members) Apple re-authorization → same-account check → revoke → `deleteAccount` callable → local cleanup → signed out (auth listener) → onboarding reset. Plus every exit: cancel at each step, failure at each step, offline, the email-only member, the member with both providers.

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| 1 | Settings entry | "Delete Account" row, destructive ink, disabled while deleting (`SettingsView.swift:408-429`) | none | — | — |
| 2 | Confirmation | `confirmationDialog` "Delete your account?" with message (`SettingsView.swift:431-442`) | An Apple member meets an Apple sheet next with no warning; one added sentence for Apple members only (P-170) | polish | E (F approves P-170) |
| 3 | Apple re-authorization | none (`grep authorizationCode` zero) | No fresh credential, so no code to revoke | **blocks launch** (5.1.1(v)) | E |
| 4 | Same-account check | none | Without it, a device signed into a different Apple ID would revoke that ID's grant and leave the member's own grant standing | degrades | E |
| 5 | Revoke | none (`grep revokeToken` zero); SDK has it (`Auth.swift:1435,1456`) | The requirement itself | **blocks launch** | E, with F's console step |
| 6 | Callable | `AuthService.swift:349-350` → `index.js:1283-1478` | none; must run AFTER revoke, since revoke needs the live user's ID token and the callable deletes that user (`index.js:1469-1474`) | ordering rule | E |
| 7 | Local cleanup and sign-out | `AuthService.swift:352-373`; listener `:55-63`; `onboardingState.reset()` `SettingsView.swift:468` | none | — | — |
| 8 | Apple sheet cancelled | sign-in's cancel is silent (`AuthService.memberMessage(for:)` `:161-163`, pinned by `SignInThresholdTests.test_aCancelledSignInIsSilent`) | Deletion must stop, nothing deleted, and say nothing (the member changed their mind), not show P-57 | degrades | E; F confirms (open question 1) |
| 9 | Apple cannot confirm (no Apple Account on the device, `ASAuthorizationError.unknown`; the credential is incomplete; a different Apple ID, `userMismatch`; revoke refused, e.g. console not configured) | none | The member must never be unable to delete. Offer deletion without Apple, and name the manual path (TN3194). New alert P-167 to P-169 | **blocks launch** | E; F approves copy |
| 10 | Offline or network failure at re-auth, same-account check or revoke | P-57 alert with Try again (`SettingsView.swift:443-456`) | Route network failures to P-57 (nothing deleted; retry re-prompts Apple). Do not offer "Delete anyway" offline: the callable would fail too | degrades | E |
| 11 | Callable fails after revoke succeeded | P-57 (`shouldShowDeletionFailedAlert` `:484-486`) | Apple grant is gone but the account stands and the Firebase session survives (revoking Apple does not sign Firebase out). Try again re-prompts Apple and revokes again; Apple answers 200 for an already invalid token (revoke docs). Idempotent, no new UI | none (covered) | — |
| 12 | Email-only member | email path `AuthService.swift:251-309`; provider id `password` | Must skip Apple entirely; there is no Apple token | **blocks launch** if wrong | E |
| 13 | Member with Apple and a password (Apple account later reset a password, email plan gap #7) | `providerData` carries both | Revoke Apple; the password provider goes with the Auth user | covered by #12's rule | E |
| 14 | revokeToken with no current user | SDK hangs (`Auth.swift:1437`) | Guard before the call | **blocks** (a hung await leaves "Deleting..." forever) | E |
| 15 | Loading state | `ProgressView` + "Deleting..." (`SettingsView.swift:414-420`) | Pre-existing spinner against the house animation rule; not widened here | carried | step 7 (system surfaces) |
| 16 | Console configuration | not in repo | Services ID + OAuth code flow (Team ID, Key ID, private key) on the Firebase Apple provider | **blocks launch** | F |
| 17 | Backend swallows an Auth-user deletion failure and returns success (`index.js:1469-1476`) | exists | Member told deleted while the Auth user may survive. Backend edit plus deploy, out of this plan | carried | FOUNDER-OPEN-DECISIONS, silent-failure lane |
| 18 | Apple credential-revoked notice (`ASAuthorizationAppleIDProvider.credentialRevokedNotification`, `getCredentialState`) | none (`grep credentialRevokedNotification\|getCredentialState Tithe` zero) | TN3194 asks the client to return to signed-out when a member revokes from Apple's side. Separate feature | carried | E, next plan |
| 19 | Redesign `setDelete` | fixture only (`SettingsScreens.swift:318-321`) | When wired, `deleteAction` must call the same `performAccountDeletion` path, never a second copy | carried | redesign step that wires Settings |
| 20 | App Review | not in repo | Review notes should say deletion re-prompts Apple for Apple accounts | polish | F |

### 2. Interaction model (the async, multi-step gap: rows 3 to 12)

Design decisions:
- Order is fixed: re-authorize, same-account check, revoke, callable, local cleanup. Revoke first because it needs the live Firebase user; the callable deletes that user.
- The member sees at most one extra surface on the happy path: Apple's own sheet (Face ID). No Tithe screen is added for it; the existing "Deleting..." row state covers the wait.
- Failures resolve to exactly three member-facing outcomes, decided by one pure function (`AppleRevocationRegister.response(to:)`): **silent** (cancelled at Apple), **not deleted, try again** (P-57, network), **Apple did not confirm, delete anyway?** (P-167 to P-169, anything else from the Apple steps). Any error that is not from the Apple steps keeps today's behaviour (P-57).
- "Delete anyway" deletes without revoking and says, before the member commits, where to remove Tithe from Sign in with Apple by hand (TN3194's fallback). Deletion is never held hostage to Apple.

```mermaid
sequenceDiagram
    participant M as Member
    participant S as SettingsView (UI)
    participant A as AuthService
    participant AP as Apple (ASAuthorizationController)
    participant F as Firebase Auth (Identity Platform)
    participant C as deleteAccount callable
    M->>S: taps Delete Account
    S->>M: confirmation dialog (+ P-170 if Apple member)
    M->>S: Delete Account
    S->>A: deleteAccount(revokingApple: true)
    alt member carries apple.com
        A->>AP: re-authorization request (nonce hash, no scopes)
        alt cancelled
            AP-->>A: ASAuthorizationError.canceled
            A-->>S: AppleRevocationFailure(.reauthorization)
            S-->>M: nothing shown, account intact
        else authorized
            AP-->>A: credential (identityToken, authorizationCode)
            A->>F: user.reauthenticate(apple credential, raw nonce)
            alt different Apple ID or refused
                F-->>A: userMismatch / other
                A-->>S: AppleRevocationFailure(.sameAccountCheck)
                S-->>M: P-167 alert: Delete anyway / Cancel
            else same account
                A->>F: revokeToken(withAuthorizationCode:)
                Note over F: Firebase exchanges the code with Apple<br/>using the console's Team ID, Key ID, key,<br/>then revokes the tokens
                alt network failure
                    F-->>A: networkError
                    A-->>S: AppleRevocationFailure(.revoke)
                    S-->>M: P-57 "Your account was not deleted." Try again
                else refused
                    F-->>A: error
                    A-->>S: AppleRevocationFailure(.revoke)
                    S-->>M: P-167 alert: Delete anyway / Cancel
                else revoked
                    F-->>A: ok
                end
            end
        end
    end
    A->>C: httpsCallable("deleteAccount")
    alt callable fails
        C-->>A: error
        A-->>S: throws
        S-->>M: P-57 Try again (re-runs from the top)
    else deleted
        C-->>A: success (Auth user deleted server side)
        A->>A: SwiftData, Keychain, imagery cleared
        F-->>A: listener: currentUser = nil
        S->>S: onboardingState.reset()
        S-->>M: signed out, onboarding from the start
    end
    opt Delete anyway (from P-167)
        M->>S: Delete anyway
        S->>A: deleteAccount(revokingApple: false)
        A->>C: httpsCallable("deleteAccount")
    end
```

```mermaid
stateDiagram-v2
    [*] --> Idle
    state "UI: Settings" as UI {
        Idle --> Confirming: tap Delete Account
        Confirming --> Idle: Cancel
        Confirming --> Working: Delete Account
        Working --> Idle: cancelled at Apple (silent)
        Working --> NotDeletedAlert: network failure, or callable failure
        Working --> AppleNotConfirmedAlert: Apple could not confirm
        NotDeletedAlert --> Working: Try again (revokingApple true)
        NotDeletedAlert --> Idle: Cancel
        AppleNotConfirmedAlert --> WorkingWithoutApple: Delete anyway
        AppleNotConfirmedAlert --> Idle: Cancel
        WorkingWithoutApple --> NotDeletedAlert: callable failure
        WorkingWithoutApple --> SignedOut: callable success
        Working --> SignedOut: callable success
    }
    state "System" as SYS {
        AccountIntact --> Reauthorized: Apple credential + same-account check ok
        Reauthorized --> AppleRevoked: revokeToken ok (Apple grant gone, Firebase session alive)
        AccountIntact --> AccountIntact: any Apple-step failure (nothing changed)
        AppleRevoked --> AccountDeleted: callable ok (Firestore + Auth user gone)
        AppleRevoked --> AppleRevoked: callable fails (retry re-revokes, 200 for invalid token)
        AccountIntact --> AccountDeleted: Delete anyway, callable ok (member removes Tithe from Apple by hand)
        AccountDeleted --> [*]
    }
    SignedOut --> [*]
```

### 3. Component and state specification

No new screen. One new system alert and one state change on the existing row. `SettingsView` is the pre-redesign visual system; its tokens are unchanged (`TitheColors.destructive`, `TitheTypography.bodySmall`, `TitheSpacing.lg`, `SettingsView.swift:414-427`). Alerts and confirmation dialogs are system components and take no tokens.

State matrix

| Component | idle | confirming | working | cancelled at Apple | not deleted (network / callable) | Apple did not confirm | deleted |
|---|---|---|---|---|---|---|---|
| Delete Account row | enabled, "Delete Account" | enabled | disabled, "Deleting..." (existing) | back to idle | idle under the alert | idle under the alert | view torn down by sign-out |
| Confirmation dialog | hidden | shown; message + P-170 for Apple members | hidden | hidden | hidden | hidden | — |
| Apple sheet (system) | — | — | shown for Apple members only | dismissed | — | — | — |
| P-57 alert (existing) | hidden | hidden | hidden | **hidden** (new rule) | shown: Try again / Cancel | hidden | — |
| P-167 alert (new) | hidden | hidden | hidden | hidden | hidden | shown: P-169 Delete anyway (destructive) / Cancel; message P-168 | — |

Hierarchy (unchanged row; new alert attached beside the existing one)

```
Button "Delete Account" (TitheTypography.bodySmall, TitheColors.destructive, padding TitheSpacing.lg / 14)
├── .confirmationDialog("Delete your account?") message: deletionConfirmationMessage(signedInWithApple:)
├── .alert(P-57 "Your account was not deleted.")  Try again · Cancel          (existing)
└── .alert(P-167 "Apple did not confirm.") message P-168  Delete anyway · Cancel   (new)
```

Interaction rules: Try again on P-57 re-runs the whole path with `revokingApple: true` (Apple asks again; a code is single use). Delete anyway on P-167 runs with `revokingApple: false` and never re-prompts Apple. Cancel anywhere leaves the account intact and changes nothing. VoiceOver reads system alerts natively. No animation is added.

Carried, not settled (listed, not widened): #15 spinner on the legacy row (step 7); #17 backend success on a failed Auth deletion (backend, deploy, founder); #18 credential-revoked listener (next plan); #19 redesign `setDelete` wiring (redesign Settings step); #20 review notes (founder).

---

## Global Constraints

- Money path untouched. No edit to the gated files: `SettlementService`, `ConsequenceService`, `ConsequenceStore`, `ObligationPolicy`, `ObligationSurface`, `DonationService`, `LinkedAccountStore`, `FitnessExitDecisionView`, `ConsequenceRecord`, `BankConnectionService`, `WitnessRule`, `SessionService`, `SessionPhase`, `ShieldEnforcementService`, `LaunchConfigService`, `Schema*.swift`, `TitheMigrationPlan`, `QuizViewModel`, `HabitRecommendationEngine`, `SubscriptionService`. This plan edits `AuthService.swift`, `SettingsView.swift`, `CopyBank.swift`, one new service file, `SettingsPinTests.swift`, and `project.pbxproj` (one quad). `AuthService.deleteAccount` already calls `purgeLocalBankData()` (`:366`), which uses `LinkedAccountStore` (`:379-383`); that seam is not touched.
- Backend untouched: `backend/functions/index.js` is not edited; no deploy; `DEPLOYED.md` unchanged.
- Secrets: nothing in this plan reads, writes or names a key value. The founder enters the private key in the Firebase console herself. The agent never logs an authorization code, identity token, nonce, uid or email: log lines carry step names, error domain and code only (`privacy: .public` on those two only, the FD-124(g) pattern, `AuthService.swift:224-227`).
- Copy is FINAL through `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`; P-167 to P-170 below are **PROPOSED** until she says "P-167 to P-170 final" or edits by number. Existing FINAL strings reused unchanged: P-57 "Your account was not deleted.", "Try again", "Cancel", "Delete Account", the confirmation title and message.
- Brand voice: no em dashes, no exclamation points, no emoji; italic is the only emphasis; no urgency.
- Test floor: `MIN_IOS_TESTS` (2876 at `ef65c5fd`, `scripts/ship-check.sh:84`) rises by the tests this plan adds, measured, with the `ship-check-history.md` entry in the same commit.
- Verification standard (house, `2026-08-12-design-implementation.md`): gate lock `~/.tithe-gate.lock`, lane-private DerivedData `tithe-apple-revoke`, named mutants applied, seen to die, reverted by inverse edit (never `checkout --`).
- Git: runs on branch `staged/apple-revoke` in worktree `~/Tithe-staged-apple-revoke` from the lane head (one writer per branch). No push, reset, stash, clean, rebase, `checkout --`, amend, `add -p`. Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- The simulator cannot prove revocation (Firebase's revoke runs against the real project's Apple configuration; the Auth emulator is not the proof). Proof is the founder's TestFlight walk in Task 5.

## Proposed strings (P-batch, for her word)

| P | String | Where | Note |
|---|---|---|---|
| P-167 | Apple did not confirm. | new alert title | states the condition, no blame |
| P-168 | Your account can still be deleted. Afterwards, remove Tithe from Sign in with Apple in your Apple Account settings. | new alert message | TN3194's manual path, named before she commits |
| P-169 | Delete anyway | new alert, destructive button | |
| P-170 | Apple will ask you to confirm it is you. | appended to the confirmation message, Apple members only | the handoff before Apple's sheet |

All **PROPOSED 2026-09-30**.

---

### Task 1: The pure register and its copy

**Files:**
- Create: `Tithe/Services/AppleTokenRevocation.swift` (register and failure type now; the re-authorizer joins in Task 2)
- Modify: `Tithe/Utilities/CopyBank.swift` (new `enum AccountDeletion` after `enum SignIn`, which starts at `:83`)
- Modify: `Tithe.xcodeproj/project.pbxproj` (four lines for the new file, Tithe target, Services group, Sources phase; by hand following the `EmailAuthRegister.swift` quad, never the `xcodeproj` gem)
- Test: `TitheTests/SettingsPinTests.swift` (new class `AppleTokenRevocationTests` after `AccountDeletionFailureAlertTests`, which ends at `:503`; add `import AuthenticationServices` and `import FirebaseAuth` under the imports at `:1-4`; no new test file, so no test-target project lines)

**Interfaces produced:** `struct AppleRevocationFailure: Error { enum Step { case reauthorization, incompleteCredential, sameAccountCheck, revoke }; let step: Step; let underlying: Error }`; `enum AppleRevocationRegister { enum Response { case silent, notDeleted, offerDeleteWithoutApple }; static let appleProviderID: String; static func carriesApple(providerIDs:) -> Bool; static func authorizationCodeString(_:) -> String?; static func response(to:) -> Response }`; `CopyBank.AccountDeletion.{appleNotConfirmedTitle, appleNotConfirmedMessage, deleteWithoutApple, appleWillConfirm}`.

- [ ] **Step 1: Write the failing tests** (append to `TitheTests/SettingsPinTests.swift`)

```swift
// MARK: - AppleTokenRevocationTests

/// Guideline 5.1.1(v): an Apple member's tokens are revoked before the account is deleted
/// (plan 2026-09-30-apple-token-revocation). Pins the pure register that decides who carries
/// Apple and what each Apple-step failure means to the member. P-167 to P-170 PROPOSED
/// 2026-09-30.
final class AppleTokenRevocationTests: XCTestCase {

    private struct StubError: Error {}

    private func failure(_ step: AppleRevocationFailure.Step, _ underlying: Error) -> AppleRevocationFailure {
        AppleRevocationFailure(step: step, underlying: underlying)
    }

    /// *** NAMED MUTANT (revoke-provider-id) — set `appleProviderID = "apple"`: dies here. ***
    func test_onlyAnAccountCarryingAppleIsRevoked() {
        XCTAssertEqual(AppleRevocationRegister.appleProviderID, AuthProviderID.apple.rawValue,
                       "the register's id is the SDK's own, never a guess")
        XCTAssertTrue(AppleRevocationRegister.carriesApple(providerIDs: ["apple.com"]))
        XCTAssertTrue(AppleRevocationRegister.carriesApple(providerIDs: ["password", "apple.com"]),
                      "an Apple account that later set a password still carries Apple")
        XCTAssertFalse(AppleRevocationRegister.carriesApple(providerIDs: ["password"]),
                       "an email-only member has no Apple token to revoke")
        XCTAssertFalse(AppleRevocationRegister.carriesApple(providerIDs: []))
    }

    func test_anEmptyOrMissingAuthorizationCodeIsNoCode() {
        XCTAssertNil(AppleRevocationRegister.authorizationCodeString(nil))
        XCTAssertNil(AppleRevocationRegister.authorizationCodeString(Data()))
        XCTAssertEqual(AppleRevocationRegister.authorizationCodeString(Data("c0de".utf8)), "c0de")
    }

    /// *** NAMED MUTANT (revoke-cancel-speaks) — return `.offerDeleteWithoutApple` for
    ///     `.canceled`: dies here. ***
    func test_aCancelledAppleSheetIsSilent() {
        XCTAssertEqual(AppleRevocationRegister.response(
            to: failure(.reauthorization, ASAuthorizationError(.canceled))), .silent)
    }

    /// *** NAMED MUTANT (revoke-offline-offers-delete) — drop the `NSURLErrorDomain` branch:
    ///     dies here. ***
    func test_aNetworkFailureIsNotDeletedTryAgain() {
        XCTAssertEqual(AppleRevocationRegister.response(to: failure(.revoke,
            NSError(domain: AuthErrorDomain, code: AuthErrorCode.networkError.rawValue))), .notDeleted)
        XCTAssertEqual(AppleRevocationRegister.response(to: failure(.sameAccountCheck,
            NSError(domain: NSURLErrorDomain, code: NSURLErrorNotConnectedToInternet))), .notDeleted)
    }

    func test_whenAppleCannotConfirmTheMemberMayStillDelete() {
        for f in [failure(.reauthorization, ASAuthorizationError(.unknown)),
                  failure(.incompleteCredential, ASAuthorizationError(.invalidResponse)),
                  failure(.sameAccountCheck, NSError(domain: AuthErrorDomain, code: AuthErrorCode.userMismatch.rawValue)),
                  failure(.revoke, NSError(domain: AuthErrorDomain, code: AuthErrorCode.invalidCredential.rawValue))] {
            XCTAssertEqual(AppleRevocationRegister.response(to: f), .offerDeleteWithoutApple,
                           "\(f.step): deletion is never held hostage to Apple (TN3194)")
        }
    }

    func test_anyOtherDeletionErrorKeepsTodaysAlert() {
        XCTAssertEqual(AppleRevocationRegister.response(to: StubError()), .notDeleted,
                       "the callable's own failures still read P-57 (FD-132)")
    }

    func test_theDeletionCopyIsPinned() {
        XCTAssertEqual(CopyBank.AccountDeletion.appleNotConfirmedTitle, "Apple did not confirm.")
        XCTAssertEqual(CopyBank.AccountDeletion.appleNotConfirmedMessage,
                       "Your account can still be deleted. Afterwards, remove Tithe from Sign in with Apple in your Apple Account settings.")
        XCTAssertEqual(CopyBank.AccountDeletion.deleteWithoutApple, "Delete anyway")
        XCTAssertEqual(CopyBank.AccountDeletion.appleWillConfirm, "Apple will ask you to confirm it is you.")
        for s in [CopyBank.AccountDeletion.appleNotConfirmedTitle, CopyBank.AccountDeletion.appleNotConfirmedMessage,
                  CopyBank.AccountDeletion.deleteWithoutApple, CopyBank.AccountDeletion.appleWillConfirm] {
            XCTAssertFalse(s.contains("\u{2014}") || s.contains("!"), "brand voice: no em dash, no exclamation")
        }
    }
}
```

- [ ] **Step 2: Run to verify failure**

```bash
cd ~/Tithe-staged-apple-revoke && mkdir ~/.tithe-gate.lock && T=(-only-testing:TitheTests/AppleTokenRevocationTests -only-testing:TitheTests/AccountDeletionFailureAlertTests) && DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,name=iPhone 17" -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-apple-revoke" COMPILATION_CACHE_ENABLE_CACHING=NO "${T[@]}" 2>&1 | grep -E 'error:|Executed' | head; rmdir ~/.tithe-gate.lock
```
Expected: compile errors, `AppleRevocationRegister`, `AppleRevocationFailure` and `CopyBank.AccountDeletion` undefined.

- [ ] **Step 3: Add the copy.** In `Tithe/Utilities/CopyBank.swift`, after the closing brace of `enum SignIn`:

```swift
    // MARK: - Account deletion, Apple token revocation
    // Plan 2026-09-30-apple-token-revocation (Guideline 5.1.1(v)). PROPOSED P-167 to P-170,
    // 2026-09-30. The member is never blocked from deleting by Apple; when Apple cannot
    // confirm, the manual path is named before the member commits (Apple TN3194).
    enum AccountDeletion {
        /// Alert title when the Apple step could not complete. // PROPOSED P-167
        static let appleNotConfirmedTitle = "Apple did not confirm."
        /// Alert message; names the manual removal path. // PROPOSED P-168
        static let appleNotConfirmedMessage = "Your account can still be deleted. Afterwards, remove Tithe from Sign in with Apple in your Apple Account settings."
        /// Destructive button: delete without revoking. // PROPOSED P-169
        static let deleteWithoutApple = "Delete anyway"
        /// Appended to the confirmation message for Apple members only. // PROPOSED P-170
        static let appleWillConfirm = "Apple will ask you to confirm it is you."
    }
```

- [ ] **Step 4: Write the register.** `Tithe/Services/AppleTokenRevocation.swift`:

```swift
import Foundation
import AuthenticationServices
import FirebaseAuth

/// An Apple-side step of account deletion failed. Carries which step and the raw error,
/// so `AppleRevocationRegister.response(to:)` can decide what the member sees. Never
/// logged whole; log lines carry the step, domain and code only.
struct AppleRevocationFailure: Error {
    enum Step: String { case reauthorization, incompleteCredential, sameAccountCheck, revoke }
    let step: Step
    let underlying: Error
}

/// Guideline 5.1.1(v): who carries Apple, and what each Apple-step failure means to the
/// member (house pattern: `EmailAuthRegister`, `SignInThreshold`). Pure: no UI, no network,
/// no logging. Pinned by `AppleTokenRevocationTests` in `SettingsPinTests.swift`.
///
/// Plan `.planning/plans/2026-09-30-apple-token-revocation.md`.
enum AppleRevocationRegister {

    /// What the Settings screen does after a failed deletion.
    enum Response: Equatable {
        /// Cancelled at Apple's sheet: the member changed their mind. Nothing is shown.
        case silent
        /// P-57 "Your account was not deleted." with Try again. Network failures and every
        /// non-Apple failure (the callable), exactly as before this plan (FD-132).
        case notDeleted
        /// P-167: Apple could not confirm; the member may delete without revoking and is told
        /// where to remove Tithe from Sign in with Apple by hand (Apple TN3194).
        case offerDeleteWithoutApple
    }

    /// Firebase's provider id for Sign in with Apple (`AuthProviderID.apple.rawValue` on
    /// FirebaseAuth 11.0.0, `AuthProviderStrings.swift:19`).
    static let appleProviderID = "apple.com"

    /// True when the account has an Apple grant to revoke. An email-only account
    /// (`password`) has none.
    static func carriesApple(providerIDs: [String]) -> Bool {
        providerIDs.contains(appleProviderID)
    }

    /// Apple hands the authorization code as UTF-8 data; empty is no code.
    static func authorizationCodeString(_ data: Data?) -> String? {
        guard let data, let code = String(data: data, encoding: .utf8), !code.isEmpty else { return nil }
        return code
    }

    static func response(to error: Error) -> Response {
        guard let failure = error as? AppleRevocationFailure else { return .notDeleted }
        if let asError = failure.underlying as? ASAuthorizationError, asError.code == .canceled {
            return .silent
        }
        let underlying = failure.underlying as NSError
        if underlying.domain == NSURLErrorDomain { return .notDeleted }
        if underlying.domain == AuthErrorDomain,
           AuthErrorCode(rawValue: underlying.code) == .networkError { return .notDeleted }
        return .offerDeleteWithoutApple
    }
}
```

- [ ] **Step 5: Add the four project lines for `AppleTokenRevocation.swift` by hand.**

- [ ] **Step 6: Run the tests (Step 2 command).** Expected: `AppleTokenRevocationTests` 7 tests, 0 failures; `AccountDeletionFailureAlertTests` still 1 passing.

- [ ] **Step 7: Named mutants**, each applied, run, seen to die, reverted by inverse edit: (a) `revoke-provider-id`; (b) `revoke-cancel-speaks`; (c) `revoke-offline-offers-delete`.

- [ ] **Step 8: Commit**

```bash
git add Tithe/Services/AppleTokenRevocation.swift Tithe/Utilities/CopyBank.swift TitheTests/SettingsPinTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(auth): the Apple revocation register and its copy (PROPOSED P-167 to P-170)

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 2: Re-authorize, check, revoke, then delete (AuthService)

**Files:**
- Modify: `Tithe/Services/AppleTokenRevocation.swift` (append `AppleReauthorizer`)
- Modify: `Tithe/Services/AuthService.swift` (new section before `// MARK: - Account Deletion` at `:316`; `deleteAccount()` at `:344-350` gains the parameter and the revoke call; doc comment `:318-343` gains the Apple step)
- Test: `TitheTests/SettingsPinTests.swift` (`AppleTokenRevocationTests`, three source scans)

**Interfaces produced:** `AuthService.signedInWithApple: Bool`; `AuthService.revokeAppleTokenForDeletion() async throws` (throws `AppleRevocationFailure`); `AuthService.deleteAccount(revokingApple: Bool = true) async throws` (the one existing call site, `SettingsView.swift:467`, compiles unchanged through the default).

- [ ] **Step 1: Write the failing source scans** (append inside `AppleTokenRevocationTests`)

```swift
    private func authCode() throws -> String {
        RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/AuthService.swift"))
    }

    /// Revoke needs the live user's ID token; the callable deletes that user
    /// (`backend/functions/index.js:1469-1474`). So the revoke must come first.
    /// *** NAMED MUTANT (revoke-after-delete) — move the revoke call below
    ///     `httpsCallable("deleteAccount")`: dies here. ***
    func test_theAppleTokenIsRevokedBeforeTheAccountIsDeleted() throws {
        let code = try authCode()
        guard let deletion = code.range(of: "func deleteAccount(revokingApple: Bool = true) async throws {"),
              let revoke = code.range(of: "try await revokeAppleTokenForDeletion()", range: deletion.upperBound..<code.endIndex),
              let callable = code.range(of: "httpsCallable(\"deleteAccount\")", range: deletion.upperBound..<code.endIndex) else {
            return XCTFail("deleteAccount must call revokeAppleTokenForDeletion and then the callable")
        }
        XCTAssertLessThan(revoke.lowerBound, callable.lowerBound)
        XCTAssertTrue(code.contains("if revokingApple && signedInWithApple {"),
                      "an email-only member, and Delete anyway, skip Apple")
    }

    /// FirebaseAuth 11.0.0 `Auth.swift:1437`: `revokeToken` never calls back without a current
    /// user, so the await would hang and "Deleting..." would never clear.
    /// *** NAMED MUTANT (revoke-without-user) — delete the `guard let user = Auth.auth().currentUser`
    ///     line: dies here. ***
    /// *** NAMED MUTANT (revoke-any-apple-id) — delete the `user.reauthenticate(with:` call:
    ///     dies here. ***
    func test_revokeRunsOnlyForTheSignedInSameAppleAccount() throws {
        let code = try authCode()
        guard let fn = code.range(of: "func revokeAppleTokenForDeletion() async throws {"),
              let guardUser = code.range(of: "guard let user = Auth.auth().currentUser", range: fn.upperBound..<code.endIndex),
              let reauth = code.range(of: "try await user.reauthenticate(with:", range: fn.upperBound..<code.endIndex),
              let revoke = code.range(of: "try await Auth.auth().revokeToken(withAuthorizationCode: authorizationCode)", range: fn.upperBound..<code.endIndex) else {
            return XCTFail("revokeAppleTokenForDeletion must guard the user, re-authenticate, then revoke")
        }
        XCTAssertLessThan(guardUser.lowerBound, reauth.lowerBound)
        XCTAssertLessThan(reauth.lowerBound, revoke.lowerBound)
    }

    /// *** NAMED MUTANT (revoke-logs-the-code) — add `\(authorizationCode, privacy: .public)` to
    ///     a log line: dies here. ***
    func test_noAppleSecretOrPersonalValueIsEverLogged() throws {
        let code = try authCode() + RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Services/AppleTokenRevocation.swift"))
        for forbidden in ["\\(authorizationCode", "\\(idToken", "\\(nonce", "\\(credential", "\\(user.uid"] {
            XCTAssertFalse(code.contains(forbidden), "\(forbidden) must never reach a log line")
        }
        XCTAssertTrue(code.contains("request.nonce = nonceHash"), "Apple receives the hash, never the raw nonce")
    }
```

- [ ] **Step 2: Run to verify failure** (Task 1 Step 2 command). Expected: the three new tests fail on missing symbols in the scanned source.

- [ ] **Step 3: Append the re-authorizer** to `Tithe/Services/AppleTokenRevocation.swift`:

```swift
/// One Apple re-authorization, awaited. Used only at account deletion, so the sign-in
/// delegate on `AuthService` (`:108-150`) and its pins stay untouched. Single use: make one
/// per attempt; the instance holds itself and its controller until Apple answers.
@MainActor
final class AppleReauthorizer: NSObject, ASAuthorizationControllerDelegate,
                               ASAuthorizationControllerPresentationContextProviding {

    private var continuation: CheckedContinuation<ASAuthorizationAppleIDCredential, Error>?
    private var controller: ASAuthorizationController?

    /// Presents Apple's sheet. No scopes: a re-authorization needs no name or email.
    func authorize(nonceHash: String) async throws -> ASAuthorizationAppleIDCredential {
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = []
        request.nonce = nonceHash
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        self.controller = controller
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            controller.performRequests()
        }
    }

    func authorizationController(controller: ASAuthorizationController,
                                 didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            finish(.failure(ASAuthorizationError(.invalidResponse)))
            return
        }
        finish(.success(credential))
    }

    func authorizationController(controller: ASAuthorizationController,
                                 didCompleteWithError error: Error) {
        finish(.failure(error))
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first ?? UIWindow()
    }

    private func finish(_ result: Result<ASAuthorizationAppleIDCredential, Error>) {
        continuation?.resume(with: result)
        continuation = nil
        controller = nil
    }
}
```
(Add `import UIKit` at the top of the file. `AuthService` itself is a `@MainActor` class conforming to these same delegate protocols without `nonisolated` (`AuthService.swift:26-27`), so this shape compiles under the project's current concurrency settings; if the build disagrees, the implementer corrects this step in place, dated, and says so.)

- [ ] **Step 4: Add the AuthService section** before `// MARK: - Account Deletion` (`AuthService.swift:316`):

```swift
    // MARK: - Apple token revocation at deletion
    // Guideline 5.1.1(v); Apple: "Apps that support Sign in with Apple should use the Sign in
    // with Apple REST API to revoke user tokens." Firebase performs the REST exchange and
    // revocation with the Apple provider's OAuth code flow configuration (Team ID, Key ID,
    // private key) held in the Firebase console, never in this repo.
    // Plan .planning/plans/2026-09-30-apple-token-revocation.md.

    /// True when the signed-in account has an Apple grant to revoke. Email-only is false.
    var signedInWithApple: Bool {
        AppleRevocationRegister.carriesApple(
            providerIDs: Auth.auth().currentUser?.providerData.map(\.providerID) ?? [])
    }

    /// Asks Apple to re-authorize, confirms the credential is this account's Apple ID, then
    /// asks Firebase to revoke the Apple tokens. Throws `AppleRevocationFailure`; the Settings
    /// screen decides what the member sees through `AppleRevocationRegister.response(to:)`.
    /// Logs step, domain and code only; never the code, token, nonce or uid.
    func revokeAppleTokenForDeletion() async throws {
        TitheLog.auth.notice("apple revoke: re-authorization requested")
        // FirebaseAuth 11.0.0 `Auth.swift:1437`: revokeToken never calls back without a
        // current user; an await on it would hang. Refuse here instead.
        guard let user = Auth.auth().currentUser else {
            TitheLog.auth.error("apple revoke: no signed-in user")
            throw AppleRevocationFailure(step: .revoke,
                                         underlying: NSError(domain: AuthErrorDomain, code: AuthErrorCode.nullUser.rawValue))
        }
        let nonce = randomNonceString()
        let reauthorizer = AppleReauthorizer()
        let credential: ASAuthorizationAppleIDCredential
        do {
            credential = try await reauthorizer.authorize(nonceHash: sha256(nonce))
        } catch {
            TitheLog.auth.notice("apple revoke: re-authorization ended, \((error as NSError).domain, privacy: .public) \((error as NSError).code, privacy: .public)")
            throw AppleRevocationFailure(step: .reauthorization, underlying: error)
        }
        guard let identityData = credential.identityToken,
              let idToken = String(data: identityData, encoding: .utf8),
              let authorizationCode = AppleRevocationRegister.authorizationCodeString(credential.authorizationCode) else {
            TitheLog.auth.error("apple revoke: the Apple credential was incomplete")
            throw AppleRevocationFailure(step: .incompleteCredential, underlying: ASAuthorizationError(.invalidResponse))
        }
        do {
            // Same account: Firebase answers userMismatch if this Apple ID is not the member's.
            _ = try await user.reauthenticate(with: OAuthProvider.appleCredential(
                withIDToken: idToken, rawNonce: nonce, fullName: nil))
        } catch {
            TitheLog.auth.error("apple revoke: same-account check failed, \((error as NSError).domain, privacy: .public) \((error as NSError).code, privacy: .public)")
            throw AppleRevocationFailure(step: .sameAccountCheck, underlying: error)
        }
        do {
            try await Auth.auth().revokeToken(withAuthorizationCode: authorizationCode)
            TitheLog.auth.notice("apple revoke: tokens revoked")
        } catch {
            TitheLog.auth.error("apple revoke: revoke failed, \((error as NSError).domain, privacy: .public) \((error as NSError).code, privacy: .public)")
            throw AppleRevocationFailure(step: .revoke, underlying: error)
        }
    }
```

- [ ] **Step 5: Change `deleteAccount`** (`AuthService.swift:344-350`) to:

```swift
    func deleteAccount(revokingApple: Bool = true) async throws {
        isLoading = true
        defer { isLoading = false }

        // Guideline 5.1.1(v). BEFORE the callable: revokeToken needs this user's ID token, and
        // the callable deletes the user (`backend/functions/index.js:1469-1474`). Skipped for an
        // email-only account, and when the member chose "Delete anyway" (P-169) after Apple
        // could not confirm; that alert has already named the manual path (P-168).
        if revokingApple && signedInWithApple {
            try await revokeAppleTokenForDeletion()
        } else if signedInWithApple {
            TitheLog.auth.notice("apple revoke: skipped at the member's word")
        }

        // Call server to delete Plaid items, Firestore data, and Auth account
        let callable = Functions.functions().httpsCallable("deleteAccount")
        let _ = try await callable.call([:])
```
and in the doc comment (`:318-343`) add, above "Server-side": `/// Apple members first (plan 2026-09-30-apple-token-revocation): Apple re-authorizes, the credential is checked against this account, Firebase revokes the Apple tokens. See revokeAppleTokenForDeletion().`

- [ ] **Step 6: Run** `AppleTokenRevocationTests`, `AccountDeletionFailureAlertTests`, `DeleteAccountKeychainPurgeTests`, `SignInThresholdTests`. Expected: all pass; `test_everySignInOutcomeIsRecordedAndNoPersonalValueEverIs` still passes (site count only rises; the forbidden tokens are absent).

- [ ] **Step 7: Named mutants**: `revoke-after-delete`, `revoke-without-user`, `revoke-any-apple-id`, `revoke-logs-the-code`. Each dies; each reverted by inverse edit.

- [ ] **Step 8: Commit** `feat(auth): revoke the Apple tokens before the account is deleted (Guideline 5.1.1(v))` with the trailer.

---

### Task 3: Settings wiring (one alert, silent cancel, the confirmation sentence)

**Files:**
- Modify: `Tithe/Screens/SettingsView.swift` (`@State` block `:18-21`; confirmation message `:440-442`; alerts `:443-456`; `performAccountDeletion` `:463-477`; `shouldShowDeletionFailedAlert` `:484-486`)
- Test: `TitheTests/SettingsPinTests.swift` (`AccountDeletionFailureAlertTests` keeps its test unchanged; `AppleTokenRevocationTests` gains three)

- [ ] **Step 1: Write the failing tests** (append inside `AppleTokenRevocationTests`)

```swift
    /// The member who cancels Apple's sheet changed their mind: no "not deleted" alert.
    /// *** NAMED MUTANT (deletion-cancel-alerts) — make `shouldShowDeletionFailedAlert` return
    ///     `true` unconditionally again: dies here. ***
    func test_aCancelledAppleSheetDoesNotShowTheNotDeletedAlert() {
        XCTAssertFalse(SettingsView.shouldShowDeletionFailedAlert(afterCatching:
            AppleRevocationFailure(step: .reauthorization, underlying: ASAuthorizationError(.canceled))))
        XCTAssertTrue(SettingsView.shouldShowDeletionFailedAlert(afterCatching:
            AppleRevocationFailure(step: .revoke, underlying: NSError(domain: NSURLErrorDomain, code: NSURLErrorTimedOut))))
    }

    /// *** NAMED MUTANT (confirm-drops-apple-line) — return the base message for Apple members:
    ///     dies here. ***
    func test_theConfirmationTellsAnAppleMemberAppleWillAsk() {
        let base = "This will permanently delete your account, bank connections, session history, and all associated data. This cannot be undone."
        XCTAssertEqual(SettingsView.deletionConfirmationMessage(signedInWithApple: false), base,
                       "the existing FINAL message is unchanged for an email-only member")
        XCTAssertEqual(SettingsView.deletionConfirmationMessage(signedInWithApple: true),
                       base + " " + CopyBank.AccountDeletion.appleWillConfirm)
    }

    /// *** NAMED MUTANT (delete-anyway-reprompts) — make Delete anyway call
    ///     `performAccountDeletion()` with no argument: dies here. ***
    func test_deleteAnywayDeletesWithoutAskingAppleAgain() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/SettingsView.swift"))
        XCTAssertTrue(code.contains("Button(CopyBank.AccountDeletion.deleteWithoutApple, role: .destructive) {\n                        performAccountDeletion(revokingApple: false)"))
        XCTAssertTrue(code.contains(".alert(\n                    CopyBank.AccountDeletion.appleNotConfirmedTitle,"))
        XCTAssertTrue(code.contains("Text(CopyBank.AccountDeletion.appleNotConfirmedMessage)"))
    }
```
(The two multi-line pins encode the indentation the Step 3 code below produces; if Xcode's re-indent differs, the implementer adjusts the pin string to the landed indentation, never the reverse, and notes it in the commit body.)

- [ ] **Step 2: Run; expect failure** (missing `deletionConfirmationMessage`, cancel still alerts, alert absent).

- [ ] **Step 3: Implement.**

State, beside `showDeletionFailedAlert` (`:21`):
```swift
    /// Plan 2026-09-30-apple-token-revocation. Shown when Apple could not confirm at
    /// deletion; offers deletion without revoking and names the manual path (P-167 to P-169).
    @State private var showAppleNotConfirmedAlert = false
```

Confirmation message (`:440-442`) becomes:
```swift
                } message: {
                    Text(Self.deletionConfirmationMessage(signedInWithApple: authService.signedInWithApple))
                }
```

After the P-57 `.alert { ... }` closing brace (`:456`), on the same chain:
```swift
                .alert(
                    CopyBank.AccountDeletion.appleNotConfirmedTitle,
                    isPresented: $showAppleNotConfirmedAlert
                ) {
                    Button(CopyBank.AccountDeletion.deleteWithoutApple, role: .destructive) {
                        performAccountDeletion(revokingApple: false)
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text(CopyBank.AccountDeletion.appleNotConfirmedMessage)
                }
```

`performAccountDeletion` and the seams (`:463-486`) become:
```swift
    private func performAccountDeletion(revokingApple: Bool = true) {
        Task {
            isDeletingAccount = true
            do {
                try await authService.deleteAccount(revokingApple: revokingApple)
                onboardingState.reset()
            } catch {
                TitheLog.auth.error("Account deletion failed: \(error.localizedDescription)")
                if Self.shouldShowDeletionFailedAlert(afterCatching: error) {
                    showDeletionFailedAlert = true
                } else if AppleRevocationRegister.response(to: error) == .offerDeleteWithoutApple {
                    showAppleNotConfirmedAlert = true
                }
            }
            isDeletingAccount = false
        }
    }

    /// FD-132, amended by plan 2026-09-30-apple-token-revocation. The not-deleted alert shows
    /// for every failure the member did not choose and that Apple did not refuse: the
    /// callable's failures and network failures, exactly as before. A cancelled Apple sheet
    /// is silent (the member changed their mind); an Apple refusal gets its own alert.
    static func shouldShowDeletionFailedAlert(afterCatching error: Error) -> Bool {
        AppleRevocationRegister.response(to: error) == .notDeleted
    }

    /// The confirmation's message; Apple members are told Apple will ask (P-170, PROPOSED).
    static func deletionConfirmationMessage(signedInWithApple: Bool) -> String {
        let base = "This will permanently delete your account, bank connections, session history, and all associated data. This cannot be undone."
        return signedInWithApple ? base + " " + CopyBank.AccountDeletion.appleWillConfirm : base
    }
```
The P-57 alert's "Try again" (`:451-453`) keeps calling `performAccountDeletion()`, so a retry re-prompts Apple (a code is single use).

- [ ] **Step 4: Run** the four classes from Task 2 Step 6; expect all pass, including the untouched `test_deletionFailureAlwaysShowsTheFailureAlert` (a `StubError` is not an Apple failure, so it still reads `.notDeleted`). Update that test's doc comment only (not its assertion) to cite this plan's amendment.

- [ ] **Step 5: Named mutants**: `deletion-cancel-alerts`, `confirm-drops-apple-line`, `delete-anyway-reprompts`. Each dies; each reverted.

- [ ] **Step 6: Simulator pictures (Debug, iPhone 17, text size 100%):** the confirmation dialog for an email-only emulator account (unchanged message). The Apple alert states are forced for the picture only by a throwaway local edit that throws `AppleRevocationFailure(step: .revoke, underlying: NSError(domain: AuthErrorDomain, code: AuthErrorCode.invalidCredential.rawValue))` at the top of `revokeAppleTokenForDeletion`, captured, then reverted by inverse edit before any commit (`git diff` shows nothing of it). Labels on every capture: `simulator iPhone 17 · Debug · forced state · no real account`. If both alerts on one chain fail to present the second on iOS 17.5, move the new alert to the enclosing section container and record the move here, dated.

- [ ] **Step 7: Commit** `feat(settings): Apple re-confirms at deletion; a cancelled sheet is silent; delete anyway names the manual path` with the trailer.

---

### Task 4: Gate and close-out docs

- [ ] **Step 1: Ship check** on the branch (`scripts/ship-check.sh`, gate lock, lane-private DerivedData). Floor: measured count; expected +13 over the floor at the branch base (7 in Task 1, 3 in Task 2, 3 in Task 3). Record the executed count in `scripts/ship-check-history.md` with the `MIN_IOS_TESTS` bump in the same commit. Backend floor unchanged (no backend test touched).
- [ ] **Step 2: Gated-file check:** `git diff --name-only <base>..HEAD` lists only `Tithe/Services/AppleTokenRevocation.swift`, `Tithe/Services/AuthService.swift`, `Tithe/Screens/SettingsView.swift`, `Tithe/Utilities/CopyBank.swift`, `TitheTests/SettingsPinTests.swift`, `Tithe.xcodeproj/project.pbxproj`, `scripts/*`, `.planning/*`. Anything else stops the lane.
- [ ] **Step 3: Copy register:** add rows P-167 to P-170 as PROPOSED in `copy-register.csv`; STATUS and `.continue-here.md` stamps; carried gaps #17 to #20 into `FOUNDER-OPEN-DECISIONS.md`.
- [ ] **Step 4: Commit** `docs(status): Apple token revocation staged; P-167 to P-170 proposed; her console steps` with the trailer.

---

### Task 5: The proof is hers (TestFlight, real Apple ID, after her console steps)

The agent does not perform any step here; it hands her the list and reads back only what she reports.

- [ ] On a TestFlight build containing Tasks 1 to 3, on her own device: sign in with Apple as a fresh account (a test Apple ID if she has one), confirm iOS Settings → her name → Sign-In & Security → Sign in with Apple lists Tithe.
- [ ] In Tithe: Settings → Delete Account → the dialog carries P-170 → Delete Account → Apple's sheet → confirm → signed out to the start.
- [ ] iOS Settings → Sign in with Apple: **Tithe is no longer listed.** This is the only proof of revocation; if Tithe is still listed, the console configuration or Firebase's native-code exchange is wrong (open question 3), and the lane stops.
- [ ] Repeat once with the Apple sheet cancelled (nothing shown, account intact), and once in Airplane Mode after confirming (P-57 "Your account was not deleted.").
- [ ] An email-only account deletes with no Apple sheet.

---

## What the founder does herself (consoles; by name only, no values ever pass through the agent)

Apple Developer (Certificates, Identifiers & Profiles):
1. **Identifiers → App IDs → `com.takeyourtithe.tithe`:** confirm "Sign in with Apple" is enabled and the App ID is enabled as a primary App ID. (The app's entitlement already carries `com.apple.developer.applesignin` = `Default`, `Tithe/Tithe.entitlements:17-20`, *verified-in-code*.)
2. **Identifiers → Services IDs:** if Tithe has none, register one (a reverse-DNS identifier that is not the bundle ID). Enable "Sign in with Apple" on it → Configure → Primary App ID `com.takeyourtithe.tithe`; Domains: `tithe-app-192e5.firebaseapp.com`; Return URL: `https://tithe-app-192e5.firebaseapp.com/__/auth/handler` (Firebase's documented return URL pattern, *verified-in-docs* https://firebase.google.com/docs/auth/ios/apple). Save. Note the Services ID identifier.
3. **Keys → +:** name it, tick "Sign in with Apple" → Configure → primary App ID `com.takeyourtithe.tithe` → Continue → Register. **Download the `.p8` once** (Apple allows one download) into her password manager. Note the Key ID shown on the key.
4. **Membership details:** note the Team ID.

Firebase console (project `tithe-app-192e5`):
5. **Authentication → Sign-in method → Apple:** confirm enabled. Enter the **Services ID** from step 2. In **OAuth code flow configuration**, enter the **Apple Team ID** (step 4), the **Key ID** (step 3), and paste the **private key** (the `.p8` contents, step 3). Save. (Firebase: "Make sure you filled out the Services ID and OAuth code flow configuration section", *verified-in-docs*.)
6. If the fields were already filled (not-yet-checked), change nothing and say so; the Task 5 walk is the proof either way.

App Store Connect:
7. **App Review Information → Notes:** one line: "Deleting an account signed in with Apple asks Apple to confirm, then revokes the Sign in with Apple tokens before the account is removed."

Nothing in Google Cloud Secret Manager or Functions config: **no functions deploy is needed.**

## Open questions (hers)

1. **Cancel at Apple's sheet: silent (recommended) or the P-57 alert?** Silent matches the sign-in rule (a cancel is a changed mind) but amends FD-132's "every deletion failure shows the alert" (`SettingsView.swift:478-486`) for this one case.
2. **"Delete anyway" when Apple cannot confirm (recommended) or block deletion until Apple confirms?** Blocking would leave a member with no Apple Account on the device, or a misconfigured console, unable to delete, which fails 5.1.1(v) outright; TN3194 says deletion must still be fulfilled and the member directed to revoke by hand.
3. **Does Firebase's revoke accept a code minted for the native App ID with her configured key?** not-yet-checked; Firebase's sample is native iOS, so expected yes. Settled only by Task 5.
4. **P-167 to P-170** wording: PROPOSED.
5. **Carried:** backend reports success when the Auth user deletion fails (`index.js:1469-1476`); a credential-revoked listener (TN3194); the redesign `setDelete` wiring; the legacy row's spinner. Each needs its own plan and, for the first, a deploy with her approval.

## Self-review

Spec coverage: Apple's revocation requirement → Tasks 2 and 5; the member never blocked from deleting → Task 1 register + Task 3 alert; email-only unaffected → `carriesApple` + the `if revokingApple && signedInWithApple` pin; offline → register + P-57; cancel → register + seam; the SDK hang → guard pin. Placeholder scan: every code step carries its code; two items are marked for in-place correction if the build disagrees (the re-authorizer's concurrency annotations, the multi-line pin indentation), each with the rule for correcting it. Gated files: none touched. Backend: none touched; no deploy.
