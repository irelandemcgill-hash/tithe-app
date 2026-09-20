# App Review Notes — DRAFT for the first submission

> **DRAFT. NOT SENT. The founder sends this, not an agent.**
> Date: **2026-09-20**. As-of commit: **`70f315c`** (`redesign-2026-09`, clean tree).
> Nothing was built, run, deployed or committed for this document. No file under `Tithe/` or
> `backend/` was modified.
>
> **Sourcing.** Every behavioural claim below cites a `file:line` under `Tithe/` or `backend/`
> that was opened and read while writing this. Claims are labelled **V** (verified-in-code),
> **A** (asserted-by-others, quarantined as theirs), **N** (not-yet-checked). Planning docs are
> cited only where they are the subject, never as evidence of behaviour.
>
> **What ships.** Release carries `REDESIGN_ENABLED`:
> `Tithe.xcodeproj/project.pbxproj:3310` sets
> `SWIFT_ACTIVE_COMPILATION_CONDITIONS = "REDESIGN_ENABLED $(inherited)"` on the build
> configuration named `Release` at `:3314` (Debug at `:3254` carries `DEBUG` as well). So
> `TitheApp.swift:583-588` renders `RedesignOnboardingContainerView()`, not the pre-redesign
> container. **V**

---

## 1. The notes, ready to paste

Plain text. No em dashes, no exclamation points, no marketing voice. The bracketed
`[DEPENDS: …]` tags are **editorial markers for the founder and are stripped before pasting** —
each marks a sentence whose truth depends on an open item in §4.

```text
TITHE - APP REVIEW NOTES

WHAT THE APP IS
Tithe is a self-accountability app for adults. A member picks their own apps, a length of time,
and a path; for that time those apps are shielded using Apple's Family Controls, and if the
member ends early, the amount they set beforehand goes to the destination they chose beforehand,
after a separate confirmation step. This is not a loan and nothing is charged without consent.
Tithe never holds, receives, or transfers money, and takes no cut. Revenue is the subscription.

SIGNING IN
Sign in with Apple is the only sign-in method, so a shared demo account is not possible. Please
sign in with any Apple Account on the review device. An account is created on first sign-in and
can be deleted in the app (see DELETING AN ACCOUNT). A recording of the flow is attached.

FASTEST PATH TO A RUNNING SESSION
Choose Philanthropy at "Choose your path". It is the only path needing no outside account and no
data on the device: Future asks for a bank link through Plaid, and Fitness reads Apple Health,
which is empty on a fresh review device.

1. Launch and tap through the opening screens.
2. At "Choose your path", select Philanthropy and continue.
3. Continue through the next two screens. The Algorithm Audit can be skipped.
4. Sign in with Apple.
5. Permissions: please allow Screen Time (required, see below). Notifications are optional.
6. Choose at least one app to shield. A session will not start on an empty selection.
7. Set an amount between 10 and 200 dollars.
8. Choose a cause from the built-in list of five.
9. Subscription screen: start the 14 day free trial. [DEPENDS: ASC-PRODUCTS]
10. Accept or decline the suggested weekly schedule, then continue to the home screen.
11. Tap "Start reclaiming", step through terms, path and review, then commit. The session is
    running and the chosen apps are shielded.
12. Open a shielded app to see the shield. To end early, return to Tithe and use "End now" on
    the session screen; the shield has no exit control.

SCREEN TIME (FAMILY CONTROLS)
Family Controls is requested for individual use, on the reviewer's own device. No child account,
no parental monitoring, no MDM, no enterprise profile. It shields the member's own chosen apps
for the length of a session the member started; nothing outside a session is monitored. Without
it the app presents a full screen notice asking for it, and the rest of the app stays behind
that notice.

APPLE HEALTH
Health is requested only on the Fitness path. Tithe reads step count, active energy, exercise
minutes and workouts. Tithe writes nothing to Health.

HOW MONEY WORKS
Tithe moves no money. There is no transfer function in the backend.
On Philanthropy, the member gives on Every.org in an in-app Safari view. The charge is between
the member and Every.org.
On Future, the member makes the transfer themselves, between their own two accounts, in their
own banking app. Tithe then reads that account's transactions through Plaid to see whether a
matching transfer happened. That read is a witness and is read only. No ACH is initiated by
Tithe, and Tithe is never a party. [DEPENDS: FUNCTIONS-DEPLOY] [DEPENDS: SAVINGS-FLAG]
On Fitness no money is involved. An unmet movement goal carries forward.

SUBSCRIPTION
StoreKit 2, 14 day free trial.
Monthly: com.takeyourtithe.tithe.subscription.monthly, 9.99 USD
Annual: com.takeyourtithe.tithe.subscription.annual, 79.99 USD
Restore purchases is on that screen. A member past onboarding with no active entitlement is
returned to it. [DEPENDS: ASC-PRODUCTS]

DELETING AN ACCOUNT
Profile tab, scroll to the bottom, Delete Account, confirm. This deletes the account, its stored
records, and any linked bank item.

TERMS AND PRIVACY
https://takeyourtithe.com/terms and https://takeyourtithe.com/privacy. In the app both open from
the Profile tab. [DEPENDS: FD-130C]

CONTENT
The Community tab is read-only editorial content written by Tithe. Nothing is created or posted
by members: no posting, comments, profiles or messaging. The only outbound action is the system
share sheet.

Contact: support@takeyourtithe.com
```

**Character count:** 4,105 with the `[DEPENDS: …]` tags; **3,986 without them**, which is what
goes in the field, 14 under the 4,000 limit. **Strip the tags before pasting**, and do not add a
sentence without cutting one.

> The draft also carries one line that is a founder action, not a claim: "A recording of the flow
> is attached." Remove it if no video is attached (see §4).

### Evidence for each sentence in the notes

| Claim in the notes | Evidence | Label |
|---|---|---|
| Apps shielded at OS level for a chosen time; amount set in advance; destination chosen in advance | `Tithe/Services/SessionService.swift:280-334` (the one start chokepoint); `Tithe/OnboardingState.swift:53-55` (`TitheMethod` three cases) | V |
| Tithe holds and transfers no money, ever | `backend/functions/index.js:421-426`: "the Dwolla me-to-me rail … was itself deleted entirely on 2026-08-06 … Tithe moves no money at all … No transfer callable exists, ever." Confirmed by enumerating every export in that file: `getLaunchConfig:90`, `createLinkToken:129`, `witnessCheck:222`, `exchangePublicToken:437`, `verifyAccountOwnership:524`, `createRelinkToken:549`, `onSessionEvent:716`, `onConsequenceRecord:872`, `rollupStats:948`, `generateInviteToken:1005`, `resolveInviteToken:1067`, `keepAliveReviewer:1134`, `recordConsent:1164`, `revokeBankAuthorization:1203`, `deleteAccount:1246`, `connectGoogleCalendar:1487`, `getGoogleCalendarStatus:1583`, `disconnectGoogleCalendar:1611`, `plaidWebhook:1742`. No Dwolla export exists. | V |
| Sign in with Apple only; no demo account possible | `Tithe/Services/AuthService.swift:93-99` (`ASAuthorizationAppleIDProvider`), `:107-134` (Apple credential is the only accepted credential), `:182` (`Auth.auth().signIn(with: credential)` is the only sign-in call in the file). `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:114-125` wires the Release sign-in screen to `authService.startSignInWithApple()` and nothing else; the comment at `:98-103` records that the email and password fields on `SignInScreen` are cosmetic and `toCreateAccount` is never called. `Tithe/Tithe.entitlements:17-20` carries `com.apple.developer.applesignin`. | V |
| Philanthropy is the least-setup path | Future routes to `.linkAccounts` (`Tithe/OnboardingState.swift:750-760`) which renders the live Plaid bridge in Release (`RedesignOnboardingContainerView.swift:141-171`, `#else liveLinkAccountsFlow`). Fitness routes to `.fitnessConfig` and is the only path that asks for Health (`RedesignOnboardingContainerView.swift:80-89`, `includesHealth: state.selectedMethod == .wellbeing`). Philanthropy routes `.amount → .charityPicker → .paywall` (`OnboardingState.swift:738-766`) and picks from a bundled list of five (`Tithe/Models/Charity.swift:13-19`). | V |
| The tap path, step by step | First screen is the manifesto (`Tithe/OnboardingState.swift:178`, `currentScreen = .manifesto`), then `.thesis` (`:734-737`). Routing: `.tagline → .howItWorks` (`:717-721`), `.algorithmAudit → .signIn` (`:722-727`), `.signIn → .familyControls` (`:728-733`), `.appSelection →` amount for non-Fitness (`:738-749`), `.amount → .charityPicker` (`:750-760`), `.charityPicker → .paywall` (`:761-766`), then `.startingSchedule`, `.celebration` by linear advance (`:779-782`). Screens rendered at `RedesignOnboardingContainerView.swift:55-266`. Audit skip: `:79`, `onSkip: { state.skipAlgorithmAudit() }`. | V |
| At least one app must be selected | `Tithe/Services/SessionService.swift:325-332` refuses an empty `FamilyActivitySelection` when `BlockedApps.requiresSomethingToShield` (true on device). | V |
| Amount 10 to 200 dollars | `Tithe/Services/OnboardingStore.swift:30-32`, `TitheAmountPolicy.floor = 10`, `cap = 200`. | V |
| Home control is "Start reclaiming"; three-step commit | `Tithe/Screens/Redesign/HomeScreen.swift:1070` (`startReclaimingCTA = "Start reclaiming"`), used at `:713` and `:765`. `Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift:38-64`: `.setup` (the shipped `SessionSetupView`) → `.paths` → `.review`, whose `commitAction` calls `SetupFlowView.commitAndStartSession`. | V |
| The shield is informational; exit is in the app | `ShieldConfigExtension/ShieldConfigurationProvider.swift:166-186`: comment "Shield is informational only — early exit is handled in the main app"; `secondaryButtonLabel: nil`; primary label is `ShieldCopy.primaryButtonLabel` = `"Stay focused"` (`Tithe/ShieldCopy.swift:215`). Session titles: `"In session"` (`Tithe/ShieldCopy.swift:36`) or `"Reclaiming"` (`:42`). The session screen's exit control is `"End now"` (`Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:590`). | V |
| Family Controls is individual, not child | `Tithe/Services/FocusAuthorizationService.swift:297-299`, `AuthorizationCenter.shared.requestAuthorization(for: .individual)`. *(The doc comment one line above at `:294` says "individual (child) use" — the comment is wrong, the code is `.individual`. Worth correcting in a later pass; it changes nothing about behaviour.)* | V |
| No Screen Time means the app is behind a full-screen notice | `Tithe/TitheApp.swift:794-812`: a `.fullScreenCover` on the five-tab shell whose binding is `focusAuthService.isMembershipRevoked \|\| !focusAuthService.isAuthorized`, `set: { _ in }`, `.interactiveDismissDisabled()`. In Release it renders `GateScreenTimeScreen` whose primary action opens iOS Settings and whose secondary is a no-op (`:820-833`). | V |
| Health is read only, four types, nothing written | `Tithe/Services/HealthKitService.swift:169-173` (`readTypes`: `activeEnergyBurned`, `stepCount`, `appleExerciseTime`, `workoutType`), `:245` `requestAuthorization(toShare: [], read: readTypes)`. The entitlement now exists: `Tithe/Tithe.entitlements:15-16`, `com.apple.developer.healthkit`. The whole Health I/O is `#else` of `#if DEBUG` (`:224-265`), so Release is the real device path and Debug is a mock. | V |
| Every.org in an in-app Safari view | `Tithe/Services/DonationService.swift:80-96` builds `https://www.every.org/{slug}` with `amount`, `frequency=ONCE`, `success_url=tithe://donation-complete`, `exit_url=tithe://donation-exit`. `Tithe/TitheApp.swift:926-944` presents `SafariView(url:…)` on `donationState == .donating`; `Tithe/Views/SafariView.swift:4,20-21` is an `SFSafariViewController` wrapper. Release mode is `.live` (`DonationService.swift:44-46`, the `#else` arm). | V |
| Plaid Transactions is a read-only witness | `backend/functions/index.js:222` (`witnessCheck`), `:295` (`transactionsRefresh`), `:307` (`syncCandidates` over `transactionsSync.js`), `:406` (cursor persist). The match rule is `backend/functions/witnessRule.js` (`GRACE_DAYS = 1` at `:48`, `WINDOW_DAYS = 7` at `:29`, calendar-day comparison at `:88-89`). Nothing in that file or `index.js` initiates a movement. | V |
| Subscription products, prices, trial, restore | `Tithe/Services/SubscriptionService.swift:60-61` (product IDs), `:65` (`trialDurationDays = 14`), `:80-81` (`$9.99`, `$79.99` fallbacks). Restore control: `Tithe/Screens/Redesign/PaywallScreen.swift:214` (`TitheQuietTextButton(title: Copy.restore…)`), copy at `:228`. Restore is wired to `SubscriptionService.restore()` through `Tithe/Screens/Redesign/Integration/PaywallLiveBridge.swift:55-58`. | V |
| No entitlement returns the member to the subscription screen | `Tithe/TitheApp.swift:604-623`, Gate 3: `hasResolvedEntitlements && !isSubscribed && phase == .idle` renders `PaywallView()` **in place of the whole five-tab shell**. | V |
| Delete account path | `Tithe/Screens/SettingsView.swift:405-441` (button, confirmation dialog) → `Tithe/Services/AuthService.swift:253-258` (`Functions.functions().httpsCallable("deleteAccount")`) → `backend/functions/index.js:1246`. The Profile tab root is `SettingsView()` unconditionally (`Tithe/TitheApp.swift:699-703`). | V |
| Terms and Privacy URLs and where they open | `Tithe/Views/TermsOfServiceView.swift:10` and `Tithe/Views/PrivacyPolicyView.swift:10` load `https://takeyourtithe.com/terms` and `/privacy`. Reachable from `Tithe/Screens/SettingsView.swift:1280` and `:1286`, and from the lapsed-entitlement paywall `Tithe/Screens/Paywall/PaywallView.swift:309,323`. **Not** from the Release onboarding paywall — see FD-130(c) in §4. | V |
| Community is read-only, no UGC | `Tithe/Screens/Redesign/Integration/RedesignCommunityTab.swift:64-101` reads `feedService.posts` and opens a reader; the file contains no invite, friend, post, comment or message surface (grepped). | V |

---

## 2. What a reviewer will actually hit in the Release binary

Columns: the step, what the Release binary shows, and what blocks a reviewer without
credentials or hardware.

| # | Step | What Release shows | Blocker | Smallest truthful thing to say, or the founder action that removes it |
|---|---|---|---|---|
| 1 | Cold launch | Manifesto, then thesis / problem / tagline / how it works (`OnboardingState.swift:178`, `:717-737`) | none | — |
| 2 | "Choose your path" | Two or three paths. `RedesignPathMapping.offeredPaths(savingsEnabled:)` (`Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift:39-41`) filters Future out when the flag is false. In **Release**, `LaunchConfigService` **fails closed**: a fresh install with no cached value returns `false` (`Tithe/Services/LaunchConfigService.swift:36-39` seeds from `cachedSavingsEnabled()`, `:57-60` returns `false` when no key exists), and `savingsEnabled(from:)` at `:47-52` only enables on an explicit server `true` | **Future may not appear at all** on a fresh review device unless `config/launch.savingsEnabled` is `true` in Firestore and the fetch (`:69-84`) returns before the screen renders | Say nothing about Future in the notes beyond the money paragraph, which is what the draft does. Founder action: set the flag, or accept that Review never sees Future. See §4 SAVINGS-FLAG |
| 3 | Algorithm Audit | A multi-step audit with a skip (`RedesignOnboardingContainerView.swift:79`) | none | The notes tell Review it can be skipped |
| 4 | Sign in | Sign in with Apple only; error line and working state now render (`RedesignOnboardingContainerView.swift:114-125`) | **A reviewer on a device with no Apple Account signed in cannot proceed.** `AuthService.memberMessage(for:)` maps `ASAuthorizationError.unknown` to `errorNoAppleAccount` (`AuthService.swift:152-156`) | The notes say Apple is the only method and no demo account exists. Founder action that removes it: attach a **demo video** of the full flow in App Store Connect's review attachment, which Apple accepts for account-gated flows |
| 5 | Screen Time ask | Permissions step; can be skipped (`Tithe/Screens/Redesign/Integration/RedesignPermissionsFlow.swift:29-30`, `secondaryAction: { model.skip() }`) | **If skipped or denied, the whole five-tab shell is covered by an undismissable notice** (`TitheApp.swift:794-812, 820-833`). Family Controls cannot be authorised on a simulator (`FocusAuthorizationService.swift:174-182` records this) | The notes ask Review to allow it and say plainly what happens if they do not. No founder action removes it; it is the product |
| 6 | App selection | `FamilyActivityPicker` | Needs the grant from step 5; on a simulator it always returns empty | Covered by step 5's sentence |
| 7 | Amount | Dial, 10 to 200 (`OnboardingStore.swift:30-32`) | none | — |
| 8 | Cause picker | Five bundled charities (`Charity.swift:13-19`) | none | — |
| 9 | Subscription screen | `PaywallScreen`, no skip control anywhere (`PaywallScreen.swift:208-215`: pill + restore only) | **Hard stop if the two products are not purchasable in App Store Connect.** With zero products the screen shows "The App Store can't be reached…" (`PaywallScreen.swift:168`, `Copy.storeUnreachable` at `:231`) and the CTA is disabled. With **one** of two products returned the screen quotes fallback prices and the CTA silently returns cancelled (FD-129(a)) | Nothing the notes can say fixes this. **Founder action:** both subscriptions in "Ready to Submit" and attached to this app version before the build is submitted. See §4 ASC-PRODUCTS |
| 10 | Starting schedule, celebration | Draft weekly blocks, accept or decline | none | — |
| 11 | Home → "Start reclaiming" → terms → path → review → commit | `RedesignSetupFlow.swift:38-64` | Needs a non-empty app selection (`SessionService.swift:325-332`) | Step 6 of the notes |
| 12 | Open a shielded app | OS shield: title "In session", primary button "Stay focused", no exit (`ShieldConfigurationProvider.swift:176-186`, `ShieldCopy.swift:36,215`) | none, given step 5 | The notes say where the exit is |
| 13 | End early on Philanthropy | Exit chain → Every.org in `SFSafariViewController` (`TitheApp.swift:926-944`) | **A real card charge on Every.org.** A reviewer will not complete it. Closing Safari without completing routes to `handleDonationExit()` and the obligation is recorded `.owed` | The notes do not ask Review to complete a gift. If Review asks, the truthful line is that the gift is a real charge on Every.org and we do not ask them to make one; offer the video |
| 14 | A gift the reviewer does **not** complete | The obligation stays outstanding and gates the next session start (`SessionService.swift:261-265`, `obligationGate()`) | **A reviewer who tries an early exit on Philanthropy can lock themselves out of starting a second session**, and since 2026-09-20 "Confirm on my word" is hidden for Philanthropy (FD-130(b)) | Until FD-130(b) is ruled: the notes should not invite an early exit. If it must be demonstrated, do it on **Fitness**, where no money is involved. Founder action: rule FD-130(b) |
| 15 | Future path, if offered | Plaid Link, live bridge in Release (`RedesignOnboardingContainerView.swift:141-171`) | **A real bank login.** The client has no sandbox affordance: `Tithe/Services/PlaidConfiguration.swift:11-17` returns `false` in Release and has **zero call sites** anywhere in `Tithe/` (grepped) — the environment is entirely the deployed backend's `PLAID_ENV` (`backend/functions/index.js:98-100`), a value that is not in this repo | Never give Review sandbox credentials again (see §3.1). The notes steer to Philanthropy instead. Founder action: leave Future unmentioned as a demo step, or attach a video |
| 16 | Plaid OAuth return, if a reviewer uses a bank that signs in through its own app | Redirect to `https://app.takeyourtithe.com/oauth` (`PlaidConfiguration.swift:23`; `Tithe/Tithe.entitlements:9-12` claims `applinks:app.takeyourtithe.com`) | **That host does not resolve** (FD-126, founder-verified 2026-09-19, **A**) | Do not put Future in the reviewer path until FD-126 is done. See §4 FD-126 |
| 17 | Profile tab | Shipped `SettingsView` (`TitheApp.swift:699-703`): Privacy Policy `:1280`, Terms `:1286`, Delete Account `:405-441` | A failed deletion only logs and the sheet closes (`SettingsView.swift:438-440`, FD-127(6)) — the member sees nothing | The notes give the path. The optics risk under 5.1.1(v) is real but is not a notes problem |
| 18 | Community tab | Read-only editorial feed (`RedesignCommunityTab.swift:64-101`) | The aggregate count renders only if the server field exists | The notes claim no UGC, which is true, and claim nothing about live counts |

---

## 3. Every sentence in the OLD notes that is false for this binary

Sources: `.planning/risk/COUNSEL-PACK/03-APP-REVIEW-NOTES.md` and `AppStoreMetadata.md`
(review notes at `:187-311`). Quotes are short and verbatim.

### 3.1 The savings / bank block

| # | Quoted from the old notes | Why it is false for this binary |
|---|---|---|
| 1 | "This build runs Plaid in **sandbox** … use username `user_good`, password `pass_good`." (`03-APP-REVIEW-NOTES.md:87-90`) | The binary has no sandbox affordance. `Tithe/Services/PlaidConfiguration.swift:11-17` returns `false` in Release and is **dead code with zero call sites**; the environment is whatever the deployed backend's `PLAID_ENV` is (`backend/functions/index.js:98-100`), a value that exists only in the deployed function, not in this repo. **V** that the app cannot choose sandbox; **N** what the deployed value is today. Either way the instruction cannot be verified before sending, so it must not be sent. |
| 2 | "**Dwolla** is the ACH transfer rail that moves money between the user's own accounts." (`:33-34`) | `backend/functions/index.js:421-426`: the Dwolla rail "was itself deleted entirely on 2026-08-06 … No transfer callable exists, ever." No Dwolla export remains in the file (full export enumeration in §1). **V** |
| 3 | "the Dwolla transfer rail runs in **sandbox** (`DWOLLA_ENV=sandbox`). No real ACH transfers are processed" (`AppStoreMetadata.md`, Financial Mechanism ACTIVE) | Same. There is no Dwolla rail in either environment. **V** |
| 4 | "For the savings method, a Dwolla sandbox transfer record is created (no real money moves)." (`03-APP-REVIEW-NOTES.md:105-106`) | Same. On Future the member makes the transfer themselves and `WitnessCheckService` / `witnessCheck` reads it afterwards (`backend/functions/index.js:222`). **V** |
| 5 | "No transaction history is accessed." (`AppStoreMetadata.md`, Financial Mechanism ACTIVE) | False and the single most dangerous line in the old notes. `witnessCheck` drains the member's linked account through Plaid Transactions: `backend/functions/index.js:295` (`transactionsRefresh`), `:307` (`syncCandidates`), `:406` (cursor persist); the link token requests Transactions consent at a 30-day floor (`:542-546`, `:575-576`). **V** |
| 6 | "account-ownership **Identity Match**" (`03-APP-REVIEW-NOTES.md:32-33`; repeated four more times in `AppStoreMetadata.md`) | `backend/functions/index.js:490-510`: `verifyAccountOwnership` "no longer performs an ownership check … Identity and Identity Match are not enabled". It is a no-op kept exported so installed builds do not error (`:524`). **V** |
| 7 | "The savings consequence is a **me-to-me ACH transfer between the user's own two linked accounts** (checking → savings) **via Dwolla**" (3.2.1(viii) section, `AppStoreMetadata.md`) | The me-to-me framing survives; "via Dwolla" does not. The member executes the transfer in their own banking app and Tithe witnesses it. Same cite as #2. **V** |
| 8 | "`PLAID_ENV = sandbox` … If Plaid stays production, the reviewer cannot complete the savings demo" (checklist, `03-APP-REVIEW-NOTES.md:52-58`) | Structurally obsolete: it presumes a Dwolla demo that no longer exists, and presumes the notes will hand Review bank credentials, which they must not. **V** on the premise, **N** on today's deployed value. |

### 3.2 The reviewer walk-through

| # | Quoted from the old notes | Why it is false for this binary |
|---|---|---|
| 9 | "**Your Wellbeing** (fitness): Fitness goal is configured automatically from HealthKit step data." (`:83-84`) | The member chooses the goal type and the target on the fitness config step: `OnboardingState.swift:738-749` routes `.wellbeing` to `.fitnessConfig`, rendered by `RedesignFitnessFlow` (`RedesignOnboardingContainerView.swift:172-178`) over `FitnessGoalPolicy`'s band. Nothing is configured automatically. **V** |
| 10 | "**For the fastest review path, choose A Worthy Cause (charity) or Your Wellbeing (fitness)**" (`:78-80`) | Fitness is not a fast path on a fresh device. Health is requested only there (`RedesignOnboardingContainerView.swift:80-89`), reads four types (`HealthKitService.swift:169-173`), and a fresh review device has no history to read. Philanthropy is the only least-setup path. **V** |
| 11 | "From the **Dashboard**, use the **scroll wheel** to set a duration, then tap **Start Focus**" (`:92-93`) | Release renders the redesign (`project.pbxproj:3310`). The control is "Start reclaiming" (`Tithe/Screens/Redesign/HomeScreen.swift:1070`, used `:713,765`) and it opens a three-step commit flow (`RedesignSetupFlow.swift:38-64`). There is no "Start Focus" button and no dashboard scroll wheel in this binary. **V** |
| 12 | "open a blocked app to see the branded shield with a **rotating quote**. **Long press** to reveal the **"Take My Tithe"** CTA." (`:99-101`) | The shield has a title, an optional subtitle and one primary button labelled "Stay focused"; the secondary slot is `nil` and the comment states "Shield is informational only — early exit is handled in the main app" (`ShieldConfigurationProvider.swift:166-186`; `ShieldCopy.swift:36,42,215`). There is no quote, no long press, no CTA on the shield. "Take My Tithe" survives only in the pre-redesign `ActiveSessionView` (`SessionService.swift:742`), which Release does not render. **V** |
| 13 | "For **fitness**, a HealthKit step goal is set." (`:107`) | Fitness never reaches the money exit. An unmet goal is spread over the next two days (`Tithe/Models/FitnessDebt.swift`, `carryForwardDays = 2`), through the fitness exit decision cover (`TitheApp.swift:884-905`). **V** |
| 14 | "Navigate to **Settings > Session History**" (`:110`) | **N.** Not checked — the redesign moved the ledger; do not restate this without opening the file. |
| 15 | "A **pre-seeded reviewer account** ensures the Community tab displays live data during review" (`:124`) | Unusable. The app accepts only Sign in with Apple (`AuthService.swift:93-134`), so a reviewer cannot sign into a pre-seeded UID. `backend/functions/index.js:1134-1143` (`keepAliveReviewer`) writes `isInSession` to a fixed `REVIEWER_UID` every three minutes, which no reviewer can reach. **V** |

### 3.3 Product-description sentences

| # | Quoted from the old notes | Why it is false for this binary |
|---|---|---|
| 16 | "the Algorithm Audit, scheduling, and the **invite-only community**" (4.10 section, `AppStoreMetadata.md`) | There is no invite surface in the shipping community tab (`RedesignCommunityTab.swift:64-101`, no invite/friend/message code). The backend's `generateInviteToken` (`index.js:1005`) is not reachable from the app. **V** |
| 17 | "Post-trial hard wall: no new sessions can be started, but **existing session history remains viewable**." (Subscription section, `AppStoreMetadata.md`) | Gate 3 replaces the entire five-tab shell with `PaywallView()` (`TitheApp.swift:604-623`). A member with no entitlement sees the paywall and nothing else, so history is not viewable. **V** |
| 18 | "The user explicitly chooses their tithe method … **before any session begins**" (`03-APP-REVIEW-NOTES.md:19-21`) | True at onboarding, incomplete as stated: the path can also be changed inside the commit flow's own chooser step, which writes `onboardingState.selectedMethod` (`RedesignSetupFlow.swift:42-54`). The consent framing still holds; the sentence should say the member chooses before each session, not only once. **V** |
| 19 | "Family Controls is used for the user's own device, by the user, for the user." | **TRUE, keep it.** `FocusAuthorizationService.swift:297-299`, `requestAuthorization(for: .individual)`. **V** |
| 20 | "Monthly: $9.99/month · Annual: $79.99/year" and "14-day free trial" | **TRUE, keep them.** `SubscriptionService.swift:60-61,65,80-81`. **V** |

---

## 4. Open items the founder must settle before sending

Each tag matches a `[DEPENDS: …]` marker in §1. **No founder decision is invented here.**

- [ ] **FD-126** — `app.takeyourtithe.com` does not resolve (founder-verified 2026-09-19; **A**, recorded in `.planning/FOUNDER-OPEN-DECISIONS.md` FD-126). The app claims it for universal links (`Tithe/Tithe.entitlements:9-12`, **V**) and the Plaid OAuth redirect is `https://app.takeyourtithe.com/oauth` (`Tithe/Services/PlaidConfiguration.swift:23`, **V**). **Until the custom domain and `firebase deploy --only hosting` are done, do not put the Future path anywhere in the reviewer's walk-through.** The draft does not.
- [ ] **FUNCTIONS-DEPLOY** — the witness fixes are in source and not deployed. `backend/functions/DEPLOYED.md`'s last real stamp is **2026-08-23** at `9d7aefa`; the 2026-09-20 section in that file is explicitly headed "PENDING, NOT DEPLOYED". Until the deploy, the sentence "Tithe reads the linked account's transactions … to see whether a matching transfer happened" describes source, not the live server. Keep the sentence only if the deploy lands first; otherwise it is a claim the server will not honour on a same-day transfer.
- [ ] **SAVINGS-FLAG** — `config/launch.savingsEnabled`. Release fails closed (`LaunchConfigService.swift:36-39,47-52,57-60`, **V**), so on a fresh review device Future is filtered out of every path surface (`RedesignPathMapping.swift:39-41`, and its three call sites `ForkScreen.swift:106,146`, `CommitFlowSessionScreens.swift:111`, **V**). Decide before sending: **(a)** set the flag and describe three paths, or **(b)** leave it off and say two. The draft's money paragraph describes Future as a mechanism without promising Review can reach it, which is true either way; if (b) is chosen, consider cutting the Future paragraph entirely.
- [ ] **FD-130(c)** — the Release onboarding paywall carries no Terms or Privacy link (**V**: `PaywallScreen.swift` has no legal control anywhere; the only in-app routes are `SettingsView.swift:1280,1286` and `PaywallView.swift:309,323`). Guideline 3.1.2 expects them on the purchase screen. The drawn proposal is at `.planning/proposals/2026-09-20-paywall-terms-links/`, nothing landed. **If the founder ships the links, the notes' TERMS AND PRIVACY paragraph should say they are on the subscription screen as well.** As drafted it says only "from the Profile tab", which is true today.
- [ ] **ASC-PRODUCTS** — both subscriptions purchasable and attached to this version in App Store Connect. With no products the paywall is a documented dead end ("The App Store can't be reached…", `PaywallScreen.swift:168`); with one of two it quotes fallback prices and the CTA cancels silently (FD-129(a), **A**). Steps 9 and the SUBSCRIPTION paragraph both depend on this.
- [ ] **FD-130(b)** — decide before Review is invited to exercise an early exit on Philanthropy: a gift whose `tithe://donation-complete` return never fires stays outstanding forever and gates the next session, and "Confirm on my word" is hidden for Philanthropy. The draft does not invite an early exit at all.
- [ ] **FD-127(1)(2)** — privacy manifests. Landed in the pre-release fixes plan per `.planning/STATUS.md` (**A**); **not re-verified here.** Confirm before upload, since ITMS-91053 bounces the upload, not the review.
- [ ] **Demo video** — because Sign in with Apple is the only method (**V**) and Screen Time cannot be granted on a simulator (**V**), attach a screen recording of the full Philanthropy flow to the App Store Connect review attachment. Apple accepts a video for hardware- and account-gated flows. The notes' sign-in paragraph offers it.
- [ ] **Counsel** — the old notes' 3.2.1(viii) and 4.10 sections are not reproduced here because both rest on the deleted Dwolla rail. Whether either section is still needed, and in what words, is a counsel question, not an engineering one. Nothing in §1 asserts a licensing posture.

### Things this draft could not verify

1. **The deployed `PLAID_ENV`.** Not in the repo; `backend/functions/index.js:98-100` only shows the key. **N.** The draft avoids every sentence that depends on it.
2. **Whether the Future path currently works end to end against the live server.** `.planning/STATUS.md` records that nothing past sign-in has been walked on hardware in Release (**A**). **N.**
3. **"Settings > Session History"** from the old notes (§3.2 #14). **N** — not opened.
4. **Trial eligibility for a returning member.** `SubscriptionService.isEligibleForTrial` exists (`:204-219`) and only the pre-redesign paywall reads it, so the Release paywall says "Fourteen days, then you decide." and "Start the trial" unconditionally (`PaywallScreen.swift:224-225`, **V**). Whether a real member can be ineligible at that screen is **N** and is part of FD-130(c).
