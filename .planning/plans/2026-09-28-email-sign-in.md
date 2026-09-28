# Email sign-in at launch (backend track) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. In every subagent brief: no background pollers or wait loops, no desktop automation, no banned git (`push`, `reset`, `stash`, `clean`, `rebase`, `checkout --`), never read `.env` or `GoogleService-Info.plist`, never print a key, token or password. Treat every agent report as asserted-by-others until checked in code.

**Goal:** a member can create an account or sign in with an email address and password beside Sign in with Apple, on the onboarding threshold (atlas 22 / O14) and on the sign-in-again gate (G2), before submission on 2026-10-01 (founder rulings: addendum 29 §7, reaffirmed by addendum 32 "Email sign-in stays at launch per Rulings 2026-09-28 §7").

**Architecture:** one new pure register (`EmailAuthRegister`: field validation and Firebase error mapping, no SwiftUI), three new methods on the existing `AuthService` (`signInWithEmail`, `createAccountWithEmail`, `sendPasswordReset`) that reuse the Apple path's profile creation, error register and logging discipline, and one new sheet (`EmailAuthSheet`) presented from both entry points. The threshold's `SignInScreen` (redesign, the launch route since both configurations compile `REDESIGN_ENABLED`) gains an email button in its panel; the gate's `SignInView` gains a quiet "Sign in with email" pill beneath the Apple button. A DEBUG-only launch argument points Firebase Auth and Firestore at the local emulators so the walk never touches a real account.

**Tech Stack:** SwiftUI, FirebaseAuth 11.0.0 (`Package.resolved`, unchanged), Firebase Local Emulator Suite (CLI 15.16.0 installed at `/usr/local/bin/firebase`), XCTest.

**Spec:** `design_handoff_tithe_launch/Playbook.md:49` (the threshold is the only sign-in screen; G2 leads with Sign in with Apple as a glass pill, "Sign in with email" as a quiet-tone pill beneath), `screenshots/onboarding/22 The threshold.png`, `screenshots/system/G2 Sign in again.png`, `Findings.md:88` (G2/O14: email sign-in requested; needs an email auth path, magic link or password), register §T addendum 29 §7, 31 (reversed), 32.

---

## Decision the founder makes before Task 1 (one word): RULED 2026-09-28 evening, "Password, not magic link." (addendum 33)

> **Revised 2026-09-28 evening against her `Tithe Handoff Docs.html` (addendum 33).** Password is ruled. The sheet is the board's **G2e** (System Surfaces board, Turn 2; four states: create, sign in, refused, reset sent), not the drawing in §3 below: §3 stays as the engineering state model and is corrected where her rules differ (large detent only; the error line is a notice in cream 100% Medium, never rouge). P-88 and P-91 are hers and FINAL. **Read against the board 2026-09-28, 19:45** (the package she dropped at `~/Tithe/Tithe/design_handoff_tithe_launch 2/`; `screenshots/system/G2e Create with email.png`, `G2e Sign in with email.png`, `G2e Refused.png`, `G2e Reset sent.png`; notes on `boards/System Surfaces Workbench.dc.html`). Confirmed verbatim by the board: "Create an account", "Sign in" (the title is the mode, a headline, not an eyebrow), "Email", "Password", "Continue", "Reset your password.", "That email and password don't match. Try again, or reset your password.", "A reset link is on its way to your email.", and the entry labels "Create with email" (from 22) and "Sign in with email" (from G2). Board rules taken into Task 3: large detent only ("a medium sheet fights the keyboard"); fields are quiet-tone cells, 18 radius, 6pt air; Continue is the glass pill, disabled at 55% until the register says ok; the error is a notice at 15 Medium, cream 100%, under the fields and above Continue, any field edit clears it, Continue stays enabled; the reset link is replaced in place by the sent line at 70%, shown for an unknown address too; no show/hide control. Not on the board: P-83 "Continue with email" (the threshold's sign-in route) and the four pre-call and Firebase lines P-91 to P-94 beyond the one drawn; P-91 is hers; P-83, P-92, P-93, P-94 stay PROPOSED.

**Password, or magic link.** Ruling 7 allows either. Verified in the code on 2026-09-28:

- The pinned Firebase iOS SDK is **11.0.0** (`Tithe.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`, `firebase-ios-sdk` version 11.0.0). Its `ActionCodeSettings` has `dynamicLinkDomain` and no `linkDomain` (`~/Library/Developer/Xcode/DerivedData/tithe-lane-origmac/SourcePackages/checkouts/firebase-ios-sdk/FirebaseAuth/Sources/Swift/ActionCode/ActionCodeSettings.swift:24-43`). Firebase Dynamic Links was shut down in August 2025, so a magic link on this SDK cannot be delivered. A magic link needs: an SDK bump to a version with `linkDomain` (verified at bump time against the SDK changelog, not assumed), a Hosting link domain on `app.takeyourtithe.com` that the founder provisions in the Firebase console, a new path in `backend/public/.well-known/apple-app-site-association` (today only `/invite/*` and `/oauth`), a new branch in `TitheApp.handleUniversalLink` (`Tithe/TitheApp.swift:439-457`), and the email held locally between send and tap.
- Password sign-in needs none of that: `createUser(withEmail:password:)`, `signIn(withEmail:password:)` and `sendPasswordReset(withEmail:)` exist on the pinned SDK (`.../FirebaseAuth/Sources/Swift/Auth/Auth.swift:836,924,1113`). The founder enables the Email/Password provider in the Firebase console; password reset uses Firebase's hosted action page by default (no app link).

**Recommendation for 2026-10-01: password.** This plan is written for password. If she rules magic link, Tasks 1 to 4 stay and Tasks 5 to 7 are rewritten around `sendSignInLink` after the SDK bump; that is a second plan, not an edit.

Standing rule kept: the agent never enters or handles a real password. Every credential in this plan is a generated test value against the local emulator, recorded in `backend/functions/.env.example` by NAME only if any is needed (none is), and never typed into a screen served by a non-local host.

---

## Gap Audit (founder standing rule, 2026-09-09)

### 1. Gap Audit Checklist

Flow audited end to end: cold start → onboarding → threshold (22) → account → paywall → Home; and signed-out relaunch → G2 → Home. Entry, every exit, the return path.

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| 1 | Threshold draws two actions | `SignInScreen.swift:434-437` Copy `createAccount`, `signIn`, `createWithApple`, `continueWithApple`; the panel draws the Apple control only (FD-124(a), `SignInScreen.swift:27-38`) | No email control; the board's panel is not drawn beyond the two pills, so the email control's placement is a design decision (below) | blocks launch (ruling 7) | E, with F on placement |
| 2 | G2 draws Sign in with Apple only | `Tithe/Screens/Auth/SignInView.swift:36-48`; inline strings `:20,25,40` | No "Sign in with email" pill (board G2 draws it, quiet tone) | blocks launch | E |
| 3 | Email entry | none; `AuthService.swift` has one entry point, `startSignInWithApple()` (`:86-105`) | No screen to enter an email and password; not among the 139 | blocks launch | E draws, F approves the picture before it lands |
| 4 | Create with an email that already has an account | none | Needs the "sign in instead" branch (Firebase `emailAlreadyInUse`) | blocks launch | E |
| 5 | Sign in with a wrong password or unknown email | none | Needs one message for both (Firebase returns `invalidCredential` for both, by design, so accounts cannot be enumerated) and a path to reset | blocks launch | E |
| 6 | Forgot password | none | `sendPasswordReset(withEmail:)` exists on the SDK (`Auth.swift:1113`); needs a control and a sent state | blocks launch | E |
| 7 | Member created the account with Apple, later taps "Create with email" using the same address | Apple path captures `email` on first sign-in (`AuthService.swift:135`) | Firebase answers `emailAlreadyInUse`; the recovery is #6 (reset sets a password on the same account, the account then has both providers) | degrades | E (copy names the path) |
| 8 | Offline or network failure mid sign-in | Apple path maps Firebase failure to `errorGeneric` (`AuthService.swift:224-230`) | Same mapping for email; no new screen | polish | E |
| 9 | Password rules | none | Firebase minimum is 6; the register enforces 8 client-side before the call, so the member never sees a server rule | polish | E |
| 10 | Loading state | `SignInScreen` `isWorking` (`:83`), `SignInView` scrim + spinner (`:65-71`) | The sheet needs the same two facts; no spinner (house rule: transitions absorb waits) — the CTA reads "Working" as VoiceOver value per U-10 (P-61) | polish | E |
| 11 | After sign-in from G2 | `TitheApp.swift:614-617`: the gate disappears when `currentUser != nil` | The sheet must dismiss itself on `currentUser` change, or it sits over Home | blocks launch | E |
| 12 | After sign-in from 22 | `RedesignOnboardingContainerView.swift:128-130` `.onChange(of: authService.currentUser)` advances | Same: sheet dismisses on `currentUser` change | blocks launch | E |
| 13 | Account deletion for an email account | `backend/functions/index.js:1283-1475` keys on `request.auth.uid` only; `AuthService.deleteAccount()` (`:267-297`) | none: provider-agnostic, verified | none | — |
| 14 | Firestore rules for an email account | `backend/firestore.rules` keys on `request.auth.uid` only | none | none | — |
| 15 | App Review | Sign in with Apple present (guideline 4.8 satisfied); reviewers need a working email account | Founder creates a demo account on TestFlight and enters it in App Store Connect review notes | blocks submission | F |
| 16 | Console | not in repo | Email/Password provider must be enabled in Firebase Authentication for project `tithe-app-192e5` (`backend/.firebaserc:3`) | blocks launch | F |
| 17 | The redesign of G2 to the handoff (full photo, glass Apple pill, wordmark) | `SignInView.swift` is the pre-redesign visual system | Out of this plan: step 7 (system surfaces). This plan adds the email pill to the shipped view in the app's existing tokens | carried | step 7 |
| 18 | Verification without real credentials | no `useEmulator` anywhere in `Tithe/` (grep) | DEBUG launch flag routes Auth and Firestore to the local emulators; `backend/firebase.json:22-26` lists functions and firestore emulators, not auth | blocks the walk | E |

### 2. Interaction model (the one async, multi-step gap: email sign-in and reset)

Design decision: one sheet for both create and sign-in, opened with a mode; one CTA; errors as a single line under the fields in the register's voice (states the condition and the path back, never apologises, never alarms); the forgot-password control lives on the sign-in mode only and turns into a sent line in place. No spinner; the CTA's VoiceOver value reads "Working" while the call is out (P-61).

```mermaid
sequenceDiagram
    participant M as Member
    participant S as EmailAuthSheet (UI)
    participant R as EmailAuthRegister (pure)
    participant A as AuthService
    participant F as Firebase Auth
    participant D as Firestore users/{uid}
    M->>S: taps "Create with email" (22) or "Sign in with email" (G2)
    S->>M: sheet, mode create or signIn, fields empty, CTA disabled
    M->>S: types email and password
    S->>R: validate(email, password, mode)
    R-->>S: ok, or invalidEmail, or weakPassword
    M->>S: taps Continue
    S->>A: createAccountWithEmail / signInWithEmail
    A->>F: createUser(withEmail:password:) | signIn(withEmail:password:)
    alt success, new user
        F-->>A: AuthDataResult(isNewUser: true)
        A->>D: createUserProfile(uid, displayName: "Tithe Member", email)
        A-->>S: currentUser set (listener)
        S-->>M: sheet dismisses, 22 advances, G2 disappears
    else success, existing user
        F-->>A: AuthDataResult
        A-->>S: currentUser set
        S-->>M: sheet dismisses
    else failure
        F-->>A: NSError(AuthErrorCode)
        A->>R: memberMessage(forEmailError:)
        R-->>A: CopyBank string
        A-->>S: errorMessage
        S-->>M: error line under the fields, CTA enabled again
    end
    opt forgot password (signIn mode)
        M->>S: taps "Reset your password."
        S->>A: sendPasswordReset(email)
        A->>F: sendPasswordReset(withEmail:)
        F-->>A: ok, or error
        A-->>S: resetSent, or errorMessage
        S-->>M: "A reset link is on its way to your email." in place of the control
    end
```

```mermaid
stateDiagram-v2
    [*] --> Closed
    Closed --> Editing: open(mode)
    state Editing {
        [*] --> Incomplete
        Incomplete --> Valid: register says ok
        Valid --> Incomplete: a field changes and fails
    }
    Editing --> Submitting: Continue (Valid only)
    Submitting --> SignedIn: Firebase success (system: Auth user exists, Firestore profile created if new)
    Submitting --> Failed: Firebase error (system: no user change)
    Failed --> Editing: any field edit clears the line
    SignedIn --> Closed: currentUser observed, sheet dismisses
    state "Reset (signIn mode only)" as Reset {
        [*] --> ResetIdle
        ResetIdle --> ResetSending: tap Reset your password (email valid)
        ResetSending --> ResetSent: Firebase ok (system: reset mail queued by Firebase)
        ResetSending --> ResetFailed: Firebase error
        ResetFailed --> ResetIdle: field edit
    }
    Editing --> Reset
    Closed --> [*]
```

### 3. Component and state specification: `EmailAuthSheet` (the missing screen)

State matrix

| Component | idle | editing | submitting | error | success |
|---|---|---|---|---|---|
| Email field | empty, placeholder P-86 | text, cream ink | disabled | text kept | — |
| Password field | empty, placeholder P-87, secure | text | disabled | text kept | — |
| Continue pill (glass) | disabled at 55% cream ink | enabled once the register says ok | enabled look, VoiceOver value "Working" (P-61), taps ignored | enabled | sheet dismisses |
| Error line | hidden | hidden | hidden | a notice: `TitheDark.ink` at 100%, Medium weight, never rouge (her rule, addendum 33; Playbook: "Notices: own module, solid surface, medium weight. The sentence is the signal.") | hidden |
| Forgot control (signIn mode) | quiet text link P-89 | same | disabled | same | — |
| Reset sent line | hidden | hidden | — | — | replaces the control: P-90, 70% cream |
| Back / close | close X top right (cover entered from a flow: Playbook chrome rule) | same | same | same | — |

Component hierarchy with tokens (all from `Tithe/Design/TitheDesignSystem.swift`)

```
Sheet (presentationDetents .large only (her rule, addendum 33); presentationBackground TitheDark.tile   // surface #2E1F13
      presentationCornerRadius 28)                                                 // Playbook: sheet radius 28
└── VStack(spacing: TitheSpacing.lg)
    ├── HStack: title (createAccount | signInAction) as a headline, 44 Bold −0.03em, TitheDark.ink 100% (board: "the title is the mode"), Spacer, close X (44pt)
    ├── TextField  email    — TitheType body, TitheDark.ink; field ground TitheDark.quietTone (cream 8%, no stroke); radius TitheRadius.cell (18)
    ├── SecureField password — same recipe, 6pt beneath the email field (board: "6px air")
    ├── error line — a notice: TitheType notice (15 Medium), TitheDark.ink at 100%
    ├── Button Continue — TithePillButton .glass (fill TitheDark.glassFill, stroke TitheDark.glassStroke 1.5) height 56
    └── signIn mode only: quiet text link "Reset your password." (TitheType link 16, 70%) | sent line
```

Interaction rules: presented as a sheet from both entry points; dissolve only (`TitheAnimation` defaults, no slide); keyboard avoidance via the sheet's own scroll; Return in the email field moves focus to the password; Return in the password submits when valid; the close X dismisses without side effects; on `authService.currentUser` becoming non-nil the sheet dismisses itself; VoiceOver reads the error line when it appears (same announcement pattern as `SignInView.swift:75-79`).

Carried, not settled (listed, not widened): #17 G2 reskin (step 7); a magic-link variant (second plan if ruled); account linking UI for a member who wants both providers (not requested).

---

## Global Constraints (verbatim where quoted)

- Copy is FINAL through `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`; the strings below are PROPOSED P-83 to P-95 until she says "P-83 to P-95 final" or edits by number. "Never rewrite copy to fit a layout."
- Brand voice: no em dashes, no exclamation points, no emoji; italic is the only emphasis; ownership language.
- Dark-only; no hairlines, drop shadows or middle dots; nothing below 55% opacity on the ground; sheets on the dark ground, surface `#2E1F13`, 28 radius; only glass blue carries a stroke.
- Money path untouched: no gated file changes. `AuthService.swift` is not on the gated list; `backend/functions/index.js` is not edited; nothing is deployed.
- `REDESIGN_ENABLED` sites stay at 32 (this plan adds none: `SignInView` and `SignInScreen` are both compiled on the launch route). No `#if` in `PaywallScreen.swift`.
- Logging: never an email address, uid, name or password in any log line (`SignInThresholdTests.test_everySignInOutcomeIsRecordedAndNoPersonalValueEverIs`, `TitheTests/SignInThresholdTests.swift:191-203`, pins the forbidden tokens; the new sites keep to domain and code).
- Test floor 2785 rises by the count of tests this plan adds, with the history entry in the same `chore(gate)` commit (`scripts/ship-check.sh:58-82`).
- Pictures before landing: sheet in create mode, sign-in mode, error state, reset-sent state, and the two entry points, labelled (simulator iPhone 17, Debug, text size 100%, emulator accounts).
- Git: no push, reset, stash, clean, rebase or `checkout --`; commits end with `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`; one writer per branch: this plan runs on `staged/email-sign-in` in worktree `~/Tithe-staged-email` from the lane head.

## Proposed strings (P-batch, for her word)

| P | String | Where | Note |
|---|---|---|---|
| P-83 | Continue with email | 22 panel, sign-in route, quiet pill under the Apple control | mirrors `continueWithApple` |
| P-84 | Create with email | 22 panel, create route | mirrors `createWithApple` |
| P-85 | Sign in with email | G2, quiet pill under the Apple pill | verbatim from the G2 board |
| P-86 | Email | field placeholder | |
| P-87 | Password | field placeholder | |
| P-88 | Reset your password. | sign-in mode, quiet text link | **FINAL, her words (addendum 33)**; the agent's "Forgot your password?" is withdrawn |
| P-89 | A reset link is on its way to your email. | replaces P-88 once sent | |
| P-90 | That email and password don't match. Try again, or reset your password. | `wrongPassword`, `userNotFound`, `invalidCredential` | one line for all three so accounts are not enumerated |
| P-91 | That isn't an email address. | register `invalidEmail`, before the call | **FINAL, her words (addendum 33)**; the agent's line is withdrawn |
| P-92 | An account already exists for that email. Sign in instead. | `emailAlreadyInUse` | names the recovery |
| P-93 | Choose a password with at least 8 characters. | register `weakPassword`, before the call | |
| P-94 | Too many attempts. Wait a little, then try again. | `tooManyRequests` | |
| P-95 | Continue | the sheet's CTA | already FINAL as `CopyBank.SignIn.continueSignedIn`; listed so the batch is complete; no new string |

Existing FINAL strings reused: "Create an account", "Sign in", "Back", "Sign in did not complete. Try again." (network and unknown errors).

---

### Task 1: The pure register (validation and error mapping)

**Files:**
- Create: `Tithe/Services/EmailAuthRegister.swift`
- Modify: `Tithe/Utilities/CopyBank.swift:76-134` (add the email strings to `enum SignIn`)
- Test: `TitheTests/EmailAuthRegisterTests.swift` (new file; add its four project lines by hand, never the `xcodeproj` gem)

**Interfaces:**
- Produces: `enum EmailAuthRegister { enum Mode { case create, signIn }; enum Validation: Equatable { case ok, incomplete, invalidEmail, weakPassword }; static func validate(email: String, password: String, mode: Mode) -> Validation; static let minimumPasswordLength = 8; static func memberMessage(forFirebaseError error: Error) -> String }`

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
import FirebaseAuth
@testable import Tithe

// The email path's pure register: what the sheet may submit, and what the member reads
// when Firebase refuses. No SwiftUI, no network. Copy pinned byte-for-byte (P-90 to P-94
// PROPOSED 2026-09-28, plan 2026-09-28-email-sign-in).
final class EmailAuthRegisterTests: XCTestCase {

    func test_emptyFieldsAreIncomplete() {
        XCTAssertEqual(EmailAuthRegister.validate(email: "", password: "", mode: .signIn), .incomplete)
        XCTAssertEqual(EmailAuthRegister.validate(email: "a@b.co", password: "", mode: .create), .incomplete)
    }

    func test_anAddressWithoutAnAtOrADotIsInvalid() {
        XCTAssertEqual(EmailAuthRegister.validate(email: "ireland", password: "12345678", mode: .signIn), .invalidEmail)
        XCTAssertEqual(EmailAuthRegister.validate(email: "ireland@mail", password: "12345678", mode: .signIn), .invalidEmail)
        XCTAssertEqual(EmailAuthRegister.validate(email: " a@b.co ", password: "12345678", mode: .signIn), .ok,
                       "surrounding whitespace is trimmed, not rejected")
    }

    func test_createNeedsEightCharactersSignInDoesNot() {
        XCTAssertEqual(EmailAuthRegister.validate(email: "a@b.co", password: "1234567", mode: .create), .weakPassword)
        XCTAssertEqual(EmailAuthRegister.validate(email: "a@b.co", password: "12345678", mode: .create), .ok)
        XCTAssertEqual(EmailAuthRegister.validate(email: "a@b.co", password: "1", mode: .signIn), .ok,
                       "an existing password is whatever it is; only creation enforces the length")
        XCTAssertEqual(EmailAuthRegister.minimumPasswordLength, 8)
    }

    func test_firebaseRefusalsReadInTheRegistersVoice() {
        func err(_ code: AuthErrorCode) -> NSError {
            NSError(domain: AuthErrorDomain, code: code.rawValue, userInfo: nil)
        }
        for code in [AuthErrorCode.wrongPassword, .userNotFound, .invalidCredential] {
            XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: err(code)),
                           "That email and password don't match. Try again, or reset your password.",
                           "\(code): one line for all three, so accounts cannot be enumerated")
        }
        XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: err(.emailAlreadyInUse)),
                       "An account already exists for that email. Sign in instead.")
        XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: err(.invalidEmail)),
                       "That isn\u{2019}t an email address.")   // P-91, her words
        XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: err(.weakPassword)),
                       "Choose a password with at least 8 characters.")
        XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: err(.tooManyRequests)),
                       "Too many attempts. Wait a little, then try again.")
        XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: err(.networkError)),
                       CopyBank.SignIn.errorGeneric)
        XCTAssertEqual(EmailAuthRegister.memberMessage(forFirebaseError: NSError(domain: "x", code: 1)),
                       CopyBank.SignIn.errorGeneric, "anything unknown is the generic line, never plumbing")
    }

    func test_theEmailCopyIsPinned() {
        XCTAssertEqual(CopyBank.SignIn.continueWithEmail, "Continue with email")
        XCTAssertEqual(CopyBank.SignIn.createWithEmail, "Create with email")
        XCTAssertEqual(CopyBank.SignIn.signInWithEmail, "Sign in with email")
        XCTAssertEqual(CopyBank.SignIn.emailPlaceholder, "Email")
        XCTAssertEqual(CopyBank.SignIn.passwordPlaceholder, "Password")
        XCTAssertEqual(CopyBank.SignIn.resetPassword, "Reset your password.")   // P-88, her words
        XCTAssertEqual(CopyBank.SignIn.resetSent, "A reset link is on its way to your email.")
    }
}
```

- [ ] **Step 2: Add the four project lines for the test file by hand** (PBXBuildFile, PBXFileReference, the TitheTests group child, the Sources build phase entry), following the `CoreLoopPhaseTests.swift` quad in `Tithe.xcodeproj/project.pbxproj`. Never the `xcodeproj` gem.

- [ ] **Step 3: Run the tests to verify they fail**

```bash
cd ~/Tithe-staged-email && mkdir ~/.tithe-gate.lock && T=(-only-testing:TitheTests/EmailAuthRegisterTests) && DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild test -scheme Tithe -destination "platform=iOS Simulator,id=3B1D3859-0777-4F3F-AFF6-BEE14DA67F54" -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/tithe-email" COMPILATION_CACHE_ENABLE_CACHING=NO "${T[@]}" 2>&1 | grep -E 'error:|Executed' | head; rmdir ~/.tithe-gate.lock
```
Expected: compile errors, `EmailAuthRegister` and the seven `CopyBank.SignIn` members undefined.

- [ ] **Step 4: Add the strings to CopyBank**

In `Tithe/Utilities/CopyBank.swift`, inside `enum SignIn` after `aboutAccessibilityLabel`:

```swift
        // ── Email path (plan 2026-09-28-email-sign-in; ruling 7 of addendum 29, addendum 32) ──
        // PROPOSED P-83 to P-94, 2026-09-28. The register's voice: the condition and the
        // path back; never plumbing, never an apology. One line for a wrong password and
        // an unknown address so accounts cannot be enumerated.

        /// 22 panel, sign-in route. Mirrors `continueWithApple`. // PROPOSED P-83
        static let continueWithEmail = "Continue with email"
        /// 22 panel, create route. Mirrors `createWithApple`. // PROPOSED P-84
        static let createWithEmail = "Create with email"
        /// G2, the quiet pill under the Apple pill; verbatim from the G2 board. // PROPOSED P-85
        static let signInWithEmail = "Sign in with email"
        /// Field placeholders. // PROPOSED P-86, P-87
        static let emailPlaceholder = "Email"
        static let passwordPlaceholder = "Password"
        /// Sign-in mode only. // P-88 FINAL, founder 2026-09-28 (addendum 33)
        static let resetPassword = "Reset your password."
        /// Replaces the control once Firebase has queued the mail. // PROPOSED P-89
        static let resetSent = "A reset link is on its way to your email."
        /// wrongPassword, userNotFound, invalidCredential. // PROPOSED P-90
        static let errorEmailMismatch = "That email and password don't match. Try again, or reset your password."
        /// Register check before the call, and Firebase invalidEmail. // P-91 FINAL, founder 2026-09-28 (addendum 33)
        static let errorInvalidEmail = "That isn\u{2019}t an email address."
        /// emailAlreadyInUse. Names the recovery. // PROPOSED P-92
        static let errorEmailInUse = "An account already exists for that email. Sign in instead."
        /// Register check before the call, and Firebase weakPassword. // PROPOSED P-93
        static let errorWeakPassword = "Choose a password with at least 8 characters."
        /// tooManyRequests. // PROPOSED P-94
        static let errorTooManyAttempts = "Too many attempts. Wait a little, then try again."
```

- [ ] **Step 5: Write the register**

`Tithe/Services/EmailAuthRegister.swift`:

```swift
import Foundation
import FirebaseAuth

/// The email sign-in path's pure register (house pattern: `SignInThreshold`,
/// `FocusAuthorizationPrompt`): what the sheet may submit, and what the member reads
/// when Firebase refuses. No SwiftUI, no network, no logging. Pinned by
/// `EmailAuthRegisterTests`.
///
/// Plan `.planning/plans/2026-09-28-email-sign-in.md`; ruling 7 of register §T
/// addendum 29, reaffirmed by addendum 32.
enum EmailAuthRegister {

    enum Mode: Equatable { case create, signIn }

    enum Validation: Equatable { case ok, incomplete, invalidEmail, weakPassword }

    /// Creation enforces this before the call so the member never meets a server rule.
    /// Firebase's own floor is 6; the house floor is 8.
    static let minimumPasswordLength = 8

    /// Trims the address; requires one `@` with a dot after it. Deliberately loose: the
    /// authority on whether an address exists is the mail that arrives, not a regex.
    static func validate(email: String, password: String, mode: Mode) -> Validation {
        let address = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if address.isEmpty || password.isEmpty { return .incomplete }
        guard let at = address.firstIndex(of: "@"), at != address.startIndex,
              address[address.index(after: at)...].contains("."),
              !address[address.index(after: at)...].hasPrefix("."),
              !address.hasSuffix(".") else { return .invalidEmail }
        if mode == .create && password.count < minimumPasswordLength { return .weakPassword }
        return .ok
    }

    /// Members never see plumbing (register rule; `AuthService.memberMessage(for:)` is the
    /// Apple-path twin). Domain and code decide; the message never carries the address.
    static func memberMessage(forFirebaseError error: Error) -> String {
        let ns = error as NSError
        guard ns.domain == AuthErrorDomain, let code = AuthErrorCode(rawValue: ns.code) else {
            return CopyBank.SignIn.errorGeneric
        }
        switch code {
        case .wrongPassword, .userNotFound, .invalidCredential: return CopyBank.SignIn.errorEmailMismatch
        case .emailAlreadyInUse:                                 return CopyBank.SignIn.errorEmailInUse
        case .invalidEmail:                                      return CopyBank.SignIn.errorInvalidEmail
        case .weakPassword:                                      return CopyBank.SignIn.errorWeakPassword
        case .tooManyRequests:                                   return CopyBank.SignIn.errorTooManyAttempts
        default:                                                 return CopyBank.SignIn.errorGeneric
        }
    }
}
```

- [ ] **Step 6: Add the four project lines for `EmailAuthRegister.swift` by hand** (same quad, in the Tithe target's Services group and Sources phase).

- [ ] **Step 7: Run the tests to verify they pass**. Expected: `Executed 5 tests, with 0 failures`.

- [ ] **Step 8: Named mutants** (each applied, run, seen to die, reverted by inverse edit; never `checkout --`): (a) `minimumPasswordLength = 6` → `test_createNeedsEightCharactersSignInDoesNot` dies; (b) map `.userNotFound` to `errorGeneric` → the enumeration test dies; (c) `errorEmailInUse` text changed by one character → the copy pin dies.

- [ ] **Step 9: Commit**

```bash
git add Tithe/Services/EmailAuthRegister.swift Tithe/Utilities/CopyBank.swift TitheTests/EmailAuthRegisterTests.swift Tithe.xcodeproj/project.pbxproj
git commit -m "feat(auth): the email path's pure register and its copy (PROPOSED P-83 to P-94)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

---

### Task 2: AuthService email methods

**Files:**
- Modify: `Tithe/Services/AuthService.swift` (after `startSignInWithApple`, `:105`; reuse `createUserProfile(uid:displayName:email:)` at `:321-383` and `isLoading`/`errorMessage`)
- Test: `TitheTests/SignInThresholdTests.swift:191-203` (the log-site count and forbidden-token scan already cover the new lines; add one source-scan test in `EmailAuthRegisterTests.swift`)

**Interfaces:**
- Produces on `AuthService`: `func signInWithEmail(_ email: String, password: String) async`, `func createAccountWithEmail(_ email: String, password: String) async`, `func sendPasswordReset(to email: String) async -> Bool`, `@Published private(set) var resetSent: Bool`

- [ ] **Step 1: Write the failing source-scan test** (append to `EmailAuthRegisterTests`)

```swift
    /// The three email entry points exist on AuthService, each clears the prior error first
    /// (the Apple path's own rule, `AuthService.swift:90`), and none logs a member value.
    func test_authServiceCarriesTheThreeEmailEntryPointsAndLogsNoMemberValue() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/AuthService.swift"))
        for signature in ["func signInWithEmail(_ email: String, password: String) async",
                          "func createAccountWithEmail(_ email: String, password: String) async",
                          "func sendPasswordReset(to email: String) async -> Bool"] {
            XCTAssertTrue(code.contains(signature), "missing: \(signature)")
        }
        XCTAssertEqual(code.components(separatedBy: "email path:").count - 1, 6,
                       "six email-path log lines: requested, signed in, failed, for each of sign-in and create, plus reset requested and reset failed")
        for forbidden in ["\\(email", "\\(password", "\\(address"] {
            XCTAssertFalse(code.contains(forbidden), "\(forbidden) must never reach a log line")
        }
    }
```

- [ ] **Step 2: Run it to verify it fails** (same command as Task 1 Step 3). Expected: the three signatures missing.

- [ ] **Step 3: Implement**

In `Tithe/Services/AuthService.swift`, after `startSignInWithApple()` (`:105`):

```swift
    // MARK: - Email and password (plan 2026-09-28-email-sign-in; ruling 7, addendum 29 / 32)

    /// True once Firebase has queued a password-reset mail for the address the member
    /// typed; the sheet swaps its control for the sent line. Reset by the next attempt.
    @Published private(set) var resetSent: Bool = false

    /// Signs an existing member in with email and password. Outcomes reach the member
    /// through `errorMessage` (register voice, never plumbing) and `currentUser` (the
    /// listener). Never logs the address.
    func signInWithEmail(_ email: String, password: String) async {
        errorMessage = nil
        resetSent = false
        TitheLog.auth.notice("email path: sign-in requested")
        isLoading = true
        defer { isLoading = false }
        do {
            _ = try await Auth.auth().signIn(withEmail: email.trimmingCharacters(in: .whitespacesAndNewlines),
                                             password: password)
            TitheLog.auth.notice("email path: signed in")
        } catch {
            TitheLog.auth.error("email path: sign-in failed, \((error as NSError).domain, privacy: .public) \((error as NSError).code, privacy: .public)")
            errorMessage = EmailAuthRegister.memberMessage(forFirebaseError: error)
        }
    }

    /// Creates the account, then the Firestore profile the Apple path creates on a first
    /// sign-in (`createUserProfile`, same call, same fields). Apple gives a name; email
    /// does not, so the profile carries the placeholder the Apple path already uses.
    func createAccountWithEmail(_ email: String, password: String) async {
        errorMessage = nil
        resetSent = false
        TitheLog.auth.notice("email path: create requested")
        isLoading = true
        defer { isLoading = false }
        let address = email.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            let result = try await Auth.auth().createUser(withEmail: address, password: password)
            TitheLog.auth.notice("email path: created and signed in")
            await createUserProfile(uid: result.user.uid, displayName: "Tithe Member", email: address)
        } catch {
            TitheLog.auth.error("email path: create failed, \((error as NSError).domain, privacy: .public) \((error as NSError).code, privacy: .public)")
            errorMessage = EmailAuthRegister.memberMessage(forFirebaseError: error)
        }
    }

    /// Asks Firebase to mail a reset link. Returns true when queued; the address is never
    /// logged. Firebase answers `userNotFound` for an unknown address; the sheet shows the
    /// sent line either way so the control does not reveal which addresses exist.
    func sendPasswordReset(to email: String) async -> Bool {
        errorMessage = nil
        TitheLog.auth.notice("email path: reset requested")
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email.trimmingCharacters(in: .whitespacesAndNewlines))
            resetSent = true
            return true
        } catch let error as NSError where error.domain == AuthErrorDomain
                    && AuthErrorCode(rawValue: error.code) == .userNotFound {
            resetSent = true   // deliberate: no enumeration through the reset control
            return true
        } catch {
            TitheLog.auth.error("email path: reset failed, \((error as NSError).domain, privacy: .public) \((error as NSError).code, privacy: .public)")
            errorMessage = EmailAuthRegister.memberMessage(forFirebaseError: error)
            return false
        }
    }
```

- [ ] **Step 4: Run `EmailAuthRegisterTests` and `SignInThresholdTests`**. Expected: all pass; `test_everySignInOutcomeIsRecordedAndNoPersonalValueEverIs` still passes (site count rises, forbidden tokens absent).

- [ ] **Step 5: Named mutant**: log `\(address, privacy: .public)` in the create failure line → the forbidden-token test dies. Revert by inverse edit.

- [ ] **Step 6: Commit** `feat(auth): email sign-in, account creation and password reset on AuthService`.

---

### Task 3: The sheet

**Files:**
- Create: `Tithe/Screens/Auth/EmailAuthSheet.swift`
- Test: `TitheTests/EmailAuthSheetPinTests.swift` (new; four project lines by hand)

**Interfaces:**
- Consumes: `EmailAuthRegister`, `AuthService.signInWithEmail/createAccountWithEmail/sendPasswordReset/resetSent/errorMessage/isLoading/currentUser`, `TitheDark.tile/ink/quietTone/glassFill/glassStroke`, `TithePillButton` (glass style, `Tithe/Components/Redesign/`), `TitheType`.
- Produces: `struct EmailAuthSheet: View { init(mode: EmailAuthRegister.Mode) }`, presented with `.sheet(isPresented:)` by both entry points.

- [ ] **Step 0: Open `design_handoff_tithe_launch/screenshots/system/G2e *.png` (four states) and the G2e frames on `boards/System Surfaces Workbench.dc.html`.** Read every string and the layout from the board; where the board differs from this task's code (order of elements, labels, the notice module's shape, the close control), the board wins and this task is corrected in place, dated, before any code is written. If the captures are still absent, stop and say so.

- [ ] **Step 1: Write the failing pin tests** (source scans, the house convention for auth-adjacent screens)

```swift
import XCTest
@testable import Tithe

final class EmailAuthSheetPinTests: XCTestCase {
    private func source() throws -> String {
        RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Auth/EmailAuthSheet.swift"))
    }
    func test_theSheetDrawsOnTheSurfaceWithTheSheetRadius() throws {
        let s = try source()
        XCTAssertTrue(s.contains("presentationBackground(TitheDark.tile)"))
        XCTAssertTrue(s.contains("presentationCornerRadius(28)"))
        XCTAssertTrue(s.contains("presentationDetents([.large])"), "large detent only (founder, addendum 33)")
        XCTAssertFalse(s.contains("rougeText"), "the error line is a notice in cream, never rouge (founder, addendum 33)")
    }
    func test_everyStringComesFromCopyBankOrTheRegister() throws {
        let s = try source()
        for literal in ["\"Email\"", "\"Password\"", "\"Continue\"", "\"Reset your", "\"Sign in\"", "\"Create an account\""] {
            XCTAssertFalse(s.contains(literal), "\(literal) must be a CopyBank constant, not a literal")
        }
        XCTAssertTrue(s.contains("CopyBank.SignIn.emailPlaceholder"))
        XCTAssertTrue(s.contains("CopyBank.SignIn.resetPassword"))
        XCTAssertTrue(s.contains("CopyBank.SignIn.continueSignedIn"))
    }
    func test_theSheetDismissesItselfWhenTheMemberIsSignedIn() throws {
        XCTAssertTrue(try source().contains(".onChange(of: authService.currentUser)"))
    }
    func test_theSheetNeverCallsFirebaseDirectly() throws {
        XCTAssertFalse(try source().contains("Auth.auth()"), "the sheet talks to AuthService only")
    }
    func test_workingIsSpokenNotSpun() throws {
        let s = try source()
        XCTAssertFalse(s.contains("ProgressView"), "no spinners (house animation rule)")
        XCTAssertTrue(s.contains("accessibilityValue(authService.isLoading ? CopyBank.Redesign.Primitives.working : \"\")"),
                      "P-61: the pill says it is working (U-10)")
    }
}
```
(`CopyBank.Redesign.Primitives.working` is the existing P-61 constant landed at `9be62ea1`; confirm its exact path with `grep -n 'working' Tithe/Utilities/CopyBank.swift` and correct the pin before running.)

- [ ] **Step 2: Add the project lines; run; expect failure** (file missing).

- [ ] **Step 3: Write the sheet**

```swift
import SwiftUI

/// The email path's one screen: create or sign in, one CTA, one error line, the reset
/// control on sign-in only. Presented as a sheet from the threshold (22) and from the
/// sign-in-again gate (G2). Not among the handoff's 139; specified in
/// `.planning/plans/2026-09-28-email-sign-in.md` §3 and shown to the founder before landing.
struct EmailAuthSheet: View {
    let mode: EmailAuthRegister.Mode

    @EnvironmentObject private var authService: AuthService
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var password = ""
    @FocusState private var focus: Field?
    private enum Field { case email, password }

    private var validation: EmailAuthRegister.Validation {
        EmailAuthRegister.validate(email: email, password: password, mode: mode)
    }
    /// The line under the fields: the register's pre-call refusals, or Firebase's.
    private var line: String? {
        if let message = authService.errorMessage { return message }
        switch validation {
        case .invalidEmail where !email.isEmpty && focus != .email: return CopyBank.SignIn.errorInvalidEmail
        case .weakPassword where focus != .password:                 return CopyBank.SignIn.errorWeakPassword
        default:                                                     return nil
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.lg) {
            HStack {
                Text(mode == .create ? CopyBank.SignIn.createAccount : CopyBank.SignIn.signInAction)
                    .font(TitheType.headline44)   // board G2e: the title is the mode; 44 Bold, -0.03em
                    .foregroundStyle(TitheDark.ink)
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(TitheDark.ink)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(CopyBank.SignIn.back)
            }
            field(CopyBank.SignIn.emailPlaceholder, text: $email, secure: false, field: .email)
                .textContentType(mode == .create ? .username : .emailAddress)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.next)
                .onSubmit { focus = .password }
            field(CopyBank.SignIn.passwordPlaceholder, text: $password, secure: true, field: .password)
                .textContentType(mode == .create ? .newPassword : .password)
                .submitLabel(.go)
                .onSubmit { submit() }
            if let line {
                Text(line)   // a notice, not an alarm: cream 100%, Medium (founder, addendum 33)
                    .font(TitheType.notice)
                    .foregroundStyle(TitheDark.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel("Error: \(line)")
            }
            TithePillButton(CopyBank.SignIn.continueSignedIn, style: .glass, action: submit)
                .disabled(validation != .ok || authService.isLoading)
                .accessibilityValue(authService.isLoading ? CopyBank.Redesign.Primitives.working : "")
            if mode == .signIn {
                if authService.resetSent {
                    Text(CopyBank.SignIn.resetSent)
                        .font(TitheType.link)
                        .foregroundStyle(TitheDark.ink.opacity(0.70))
                } else {
                    Button(CopyBank.SignIn.resetPassword) {
                        Task { _ = await authService.sendPasswordReset(to: email) }
                    }
                    .font(TitheType.link)
                    .foregroundStyle(TitheDark.ink.opacity(0.70))
                    .disabled(EmailAuthRegister.validate(email: email, password: "x", mode: .signIn) != .ok)
                    .frame(minHeight: 44)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(28)
        .presentationDetents([.large])
        .presentationBackground(TitheDark.tile)
        .presentationCornerRadius(28)
        .onChange(of: email) { _, _ in authService.errorMessage = nil }
        .onChange(of: password) { _, _ in authService.errorMessage = nil }
        .onChange(of: authService.currentUser) { _, user in if user != nil { dismiss() } }
        .onChange(of: authService.errorMessage) { _, new in
            if let new { AccessibilityNotification.Announcement(new).post() }
        }
        .onAppear { focus = .email }
    }

    private func field(_ placeholder: String, text: Binding<String>, secure: Bool, field: Field) -> some View {
        Group {
            if secure { SecureField(placeholder, text: text) } else { TextField(placeholder, text: text) }
        }
        .font(TitheType.body)
        .foregroundStyle(TitheDark.ink)
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(TitheDark.quietTone))
        .focused($focus, equals: field)
    }

    private func submit() {
        guard validation == .ok, !authService.isLoading else { return }
        TitheHaptics.action()
        Task {
            switch mode {
            case .create: await authService.createAccountWithEmail(email, password: password)
            case .signIn: await authService.signInWithEmail(email, password: password)
            }
        }
    }
}
```
(`errorMessage` is `@Published var` on `AuthService` today (`:33`), so the sheet may clear it; `TitheType.eyebrow/caption/body/link` and `TithePillButton(_:style:action:)` names are to be confirmed against `TitheDesignSystem.swift` and `Tithe/Components/Redesign/TithePillButton.swift` by the implementer in the first five minutes and the plan corrected in place, dated, if a name differs.)

- [ ] **Step 4: Run the pin tests; expect pass. Build the app.**

- [ ] **Step 5: Commit** `feat(auth): the email sheet (create, sign in, reset)`.

---

### Task 4: Entry point 22, the threshold (redesign `SignInScreen`)

**Files:**
- Modify: `Tithe/Screens/Redesign/SignInScreen.swift` (`:68-83` closures; the panel around `:355`; `Copy` `:434-442`)
- Modify: `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:94-135` (wire the new closure, present the sheet)
- Test: `TitheTests/SignInThresholdTests.swift:23-31` (the A8 gate, updated with the reversal citation), `TitheTests/RedesignOnboardingContainerPinTests.swift` (add one pin)

- [ ] **Step 1: Update the A8 gate test to the ruling** (`SignInThresholdTests.swift:23-31`)

```swift
    func testTheShippedAuthRoutesAreAppleThenEmail_A8Reversed() {
        XCTAssertEqual(
            SignInThreshold.shippedAuthRoutes, [.apple, .email],
            "A8 (email/password PROPOSED, NOT SHIPPED) was REVERSED by the founder's rulings of "
            + "2026-09-28: ruling 7 (register §T addendum 29) keeps email sign-in at launch, addendum 32 "
            + "reaffirms it. Apple first (guideline 4.8), email second. Plan 2026-09-28-email-sign-in."
        )
    }
```
and add `case email` to `SignInThreshold.AuthRoute` with `shippedAuthRoutes = [.apple, .email]` in `Screen3_SignIn.swift:80-83` (the register is shared; `Screen3_SignIn`'s own panel `ForEach` at `:409-413` gains a `case .email:` arm that draws the same quiet button, so the pre-redesign threshold stays compilable and truthful even though the launch route does not show it).

- [ ] **Step 2: `SignInScreen`**: add `var toContinueWithEmail: () -> Void = {}` beside `toSignInWithApple` (`:69`); in the panel, beneath the Apple control, a quiet pill whose label follows the route in: `Copy.createWithEmail` on the create route, `Copy.continueWithEmail` on the sign-in route (add both constants to `SignInScreen.Copy` reading `CopyBank.SignIn.createWithEmail` / `.continueWithEmail`, so the screen's Copy block stays the one place its strings live, as the file's header requires). Quiet tone: `TitheDark.quietTone` fill, no stroke, height 56, `TitheDark.ink` label at 100%.

- [ ] **Step 3: `RedesignOnboardingContainerView.swift:118-125`**: add `toContinueWithEmail: { emailMode = signInPaneIsCreate ? .create : .signIn; showEmailSheet = true }` and `.sheet(isPresented: $showEmailSheet) { EmailAuthSheet(mode: emailMode).environmentObject(authService) }`. The existing `.onChange(of: authService.currentUser)` (`:128-130`) advances the flow once the sheet has signed the member in; the sheet dismisses itself first.

- [ ] **Step 4: Pin** in `RedesignOnboardingContainerPinTests`: the `.signIn` case passes `toContinueWithEmail` and presents `EmailAuthSheet`.

- [ ] **Step 5: Run `SignInThresholdTests`, `RedesignOnboardingContainerPinTests`, `EmailAuthSheetPinTests`; expect pass. Capture 22 with the panel open on both routes (`-titheScreen signIn` shows the mirror only; the wired panel is captured on a fresh install walk to the threshold).**

- [ ] **Step 6: Commit** `feat(onboarding): the threshold offers email beside Apple (A8 reversed, ruling 7)`.

---

### Task 5: Entry point G2, the sign-in-again gate (`SignInView`)

**Files:**
- Modify: `Tithe/Screens/Auth/SignInView.swift:36-50` (add the quiet pill), `:52-59` unchanged
- Test: `TitheTests/EmailAuthSheetPinTests.swift` (one more source scan on `SignInView.swift`)

- [ ] **Step 1: Pin first**: `SignInView.swift` contains `CopyBank.SignIn.signInWithEmail`, `EmailAuthSheet(mode: .signIn)`, and no literal `"Sign in with email"`.

- [ ] **Step 2: Implement**: beneath the Apple button (`:36-48`), a quiet pill: `Button { showEmailSheet = true } label: { Text(CopyBank.SignIn.signInWithEmail) ... }` with `TitheDark.quietTone` fill, no stroke, `minHeight: 54` (matching the Apple button's floor at `:43`), `TitheDark.ink` label; `@State private var showEmailSheet = false`; `.sheet(isPresented: $showEmailSheet) { EmailAuthSheet(mode: .signIn).environmentObject(authService) }`. The three inline strings at `:20,25,40` stay as they are (their move into CopyBank belongs to the G2 reskin in step 7; not widened here).

- [ ] **Step 3: Run the pins; capture G2 (`-titheScreen` has no G2 node; reach it by signing out from Settings on the emulator walk in Task 7).**

- [ ] **Step 4: Commit** `feat(gate): the sign-in-again gate offers email beneath Apple (ruling 7)`.

---

### Task 6: Emulator routing for the walk (DEBUG only)

**Files:**
- Modify: `Tithe/TitheApp.swift` `init()` (where `FirebaseApp.configure()` is called; find with `grep -n 'FirebaseApp.configure' Tithe/TitheApp.swift`)
- Modify: `backend/firebase.json:22-26` (add `"auth": { "port": 9099 }`; local emulator config only, nothing deployed)
- Test: `TitheTests/DebugScreenRouterPinTests.swift` (one pin: the emulator switch is inside `#if DEBUG` and keyed on `-titheEmulators`)

- [ ] **Step 1: Pin**: `TitheApp.swift` contains `#if DEBUG` … `"-titheEmulators"` … `Auth.auth().useEmulator(withHost: "127.0.0.1", port: 9099)` … `Firestore.firestore().useEmulator(withHost: "127.0.0.1", port: 8080)` … `#endif`, and `Release` never sees `useEmulator` (source scan asserts the call sits between `#if DEBUG` and `#endif`).

- [ ] **Step 2: Implement**, immediately after `FirebaseApp.configure()`:

```swift
        #if DEBUG
        // Plan 2026-09-28-email-sign-in, Task 6. The QA walk of the email path runs against
        // the Firebase Local Emulator Suite so no real account, address or password is ever
        // created or typed. DEBUG only; keyed on a launch argument so a normal Debug run
        // still talks to the project.
        if CommandLine.arguments.contains("-titheEmulators") {
            Auth.auth().useEmulator(withHost: "127.0.0.1", port: 9099)
            let settings = Firestore.firestore().settings
            settings.host = "127.0.0.1:8080"
            settings.isSSLEnabled = false
            Firestore.firestore().settings = settings
        }
        #endif
```

- [ ] **Step 3: `backend/firebase.json`**: `"emulators": { "auth": { "port": 9099 }, "functions": { "port": 5001 }, "firestore": { "port": 8080 }, "ui": { "enabled": true } }`.

- [ ] **Step 4: Run the pin; commit** `chore(debug): -titheEmulators routes Auth and Firestore to the local emulators (DEBUG only)`.

---

### Task 7: The walk, the pictures, the gate

- [ ] **Step 1: Start the emulators** in a terminal the founder can see (`cd ~/Tithe-staged-email/backend && firebase emulators:start --only auth,firestore`); this is a local process, not a deploy; it is stopped when the walk ends. No background poller is left running.

- [ ] **Step 2: Fresh install on the simulator with `-titheEmulators`**; walk onboarding to the threshold; "Create an account" → "Create with email" → the sheet; a generated test address on the emulator's reserved domain (`example.com`) and a generated 12-character test password (never shown in any report); Continue → the flow advances. Capture: the threshold panel with both controls, the sheet in create mode empty, with the weak-password line, and the moment after (the paywall or the next onboarding step).

- [ ] **Step 3: Settings → Sign out → G2**; "Sign in with email" → the sheet in sign-in mode; wrong password → P-90 line; "Reset your password." → the sent line; correct password → Home. Capture each state. Labels on every capture: `simulator iPhone 17 · Debug · REDESIGN_ENABLED on · text size 100% · emulator accounts (no real data)`.

- [ ] **Step 4: Sheet the captures** into `.planning/proposals/2026-09-28-email-sign-in/captures/` with a README carrying the labels; send to the founder. Nothing lands before her word on the pictures.

- [ ] **Step 5: Ship check** on the branch (`scripts/ship-check.sh`, gate lock, lane-private DerivedData); floor 2785 → 2785 + tests added (count them in the history entry); `PaywallScreen.swift` no `#if`; flag sites 32.

- [ ] **Step 6: STATUS and `.continue-here` stamps; commit.**

---

## What the founder does herself (checklist, by name only)

- [ ] Firebase console → Authentication → Sign-in method → **Email/Password: enabled** (project `tithe-app-192e5`). Without this every create or sign-in answers `operationNotAllowed`, which the register maps to the generic line.
- [ ] Firebase console → Authentication → Templates → Password reset: the default template is acceptable; sender name "Tithe" if she wants it (optional).
- [ ] After build 31 is on TestFlight: create the App Review demo account in the app with an address she controls, and put its email and password in App Store Connect → App Review Information (hers to type; the agent never sees it).
- [ ] ~~password vs magic link~~ ruled: password (addendum 33). P-88 and P-91 FINAL in her words. Still hers: the updated package with the G2e captures copied into the lane; her word on the remaining sheet strings once they are read against G2e; the pictures (before landing); "land email sign-in".

## Self-review

Spec coverage: Playbook 49 (two actions on the threshold; G2 leads with Apple, email beneath, quiet tone) → Tasks 4 and 5; Findings 88 → Tasks 1 to 3; ruling 7 → whole plan; the undrawn entry screen → Gap Audit §3 and Task 3. Placeholder scan: none; every code step carries its code; two names (`TitheType` roles, `TithePillButton` initialiser, the P-61 constant path) are marked for a five-minute confirmation by the implementer against the design system, with the plan corrected in place if they differ. Type consistency: `EmailAuthRegister.Mode` is the sheet's `mode` and the container's `emailMode`; `sendPasswordReset(to:) -> Bool` is used as `_ = await`.
