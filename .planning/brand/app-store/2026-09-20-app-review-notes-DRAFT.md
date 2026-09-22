# App Review Notes — DRAFT for the first submission

> **2026-09-22, controller: three dependencies are now SETTLED and their tags below can be stripped when pasting.** `[DEPENDS: FUNCTIONS-DEPLOY]`: the functions were deployed by the founder on 2026-09-22 10:22 UTC with `PLAID_ENV=production` (`backend/functions/DEPLOYED.md`); `[DEPENDS: SAVINGS-FLAG]`: `config/launch.savingsEnabled` is `true`, verified live from the deployed `getLaunchConfig` callable; `[DEPENDS: FD-126]`: closed 2026-09-21 (certificate, association file, Apple's CDN). The rules are deployed too. **Still open:** `[DEPENDS: ASC-PRODUCTS]` (both subscriptions purchasable) and FD-130(b). The sentence in §0 below that says "Three backend changes, in source and NOT deployed" and the §4 lines for those three tags are superseded by this note and left in place, dated, rather than rewritten.

> **DRAFT. NOT SENT. The founder sends this, not an agent.**
> Date: **2026-09-20**. First drafted as of commit `70f315c`.
> **Re-verified 2026-09-20 evening, as of `4f6da572`** — 34 commits touched `Tithe/` and
> `backend/` since the first draft (`git log 70f315c..4f6da572 -- Tithe backend`). Every cite
> below was re-opened at this commit; line numbers moved and are corrected throughout.
> Nothing was built, run, deployed, committed or pushed for this document. No file under
> `Tithe/` or `backend/` was modified.
>
> **Sourcing.** Every behavioural claim cites a `file:line` under `Tithe/` or `backend/` that was
> opened and read while writing this. Claims are labelled **V** (verified-in-code), **D**
> (asserted by a document, quarantined as theirs), **N** (not-yet-checked). Planning docs are
> cited only where they are the subject, never as evidence of behaviour.
>
> **What ships.** Release carries `REDESIGN_ENABLED`: `Tithe.xcodeproj/project.pbxproj:3314`
> sets `SWIFT_ACTIVE_COMPILATION_CONDITIONS = "REDESIGN_ENABLED $(inherited)"` on the build
> configuration named `Release` at `:3318` (Debug at `:3258` carries `DEBUG` as well). So
> `TitheApp.swift:599` renders `RedesignOnboardingContainerView()`, not the pre-redesign
> container. **V**

---

## 0. What changed since the first draft

Six behavioural changes landed that the first draft's notes described wrongly. Each was
re-verified in code at `4f6da572`.

| # | What landed | Verified at | Effect on the notes |
|---|---|---|---|
| 1 | **Terms and Privacy on the purchase screen.** `PaywallScreen.legalLinksRow` (`Tithe/Screens/Redesign/PaywallScreen.swift:337-357`) draws two `TitheQuietTextButton`s, `Copy.terms = "Terms of Service"` / `Copy.privacy = "Privacy Policy"` (`:383-384`), under the disclosure. It is called unconditionally at `:167`, outside the `productsAvailable` branch, so it is drawn even in the store-unreachable state. `RedesignPaywallFlow.swift:61-62` passes the two closures; `:81-86` presents `NavigationStack { TermsOfServiceView() }` and `NavigationStack { PrivacyPolicyView() }` as in-app sheets. **V** | `4f6da572` | TERMS AND PRIVACY rewritten; `[DEPENDS: FD-130C]` **removed** |
| 2 | **A plan card is drawn only for a product that loaded.** `PaywallScreen.swift:129-131`: `if productsAvailable { TithePlansBlock(plans: visiblePlans, …) }`. `visiblePlans` comes from `RedesignPlan.visiblePlans(loadedProductIDs:)` (`Tithe/Components/Redesign/ConvergenceContentBlocks.swift:79-81`, `allCases.filter { loadedProductIDs.contains($0.productID) }`), fed at `RedesignPaywallFlow.swift:67` from `subscriptionService.products`. With no products, `storeNotice` (`PaywallScreen.swift:271-318`) shows "The App Store can't be reached, so the plans can't load." then "Try again", then the legal links, in that order (`:167-168`). **V** | `4f6da572` | Step 9 rewritten |
| 3 | **A member with no trial is not promised one.** `PaywallScreen.headlineText` / `ctaText` (`:249-258`) return `"Choose your plan."` / `"Subscribe"` (`Copy.headlineNoTrial` `:367`, `Copy.ctaNoTrial` `:370`) when `productsAvailable && !isEligibleForTrial`; `footnoteText` (`:329-333`) drops the "Fourteen days free." sentence on the same condition. `isEligibleForTrial` is computed by `SubscriptionService.checkTrialEligibility()` (`:208-220`), called from `setup()` (`:162-166`). **V** | `4f6da572` | Step 9 and SUBSCRIPTION rewritten |
| 4 | **The start gate answers every tap.** `SessionSetupView.startTapAction` (`Tithe/Screens/SessionSetupView.swift:163-172`) is one pure decision in a pinned order: `.screenTimeGate`, `.chooseApps`, `.connectHealth`, `.begin`. The terms CTA is `"Start reclaiming"` (`Tithe/Utilities/CopyBank.swift:1988`) and is disabled only when `durationMinutes <= 0` (`SessionSetupView.swift:145`, `:867`), so with no apps chosen it opens the picker (`presentAppPicker()` `:918-925`) rather than doing nothing. The same gate guards the review step's commit on both arms: `RedesignSetupFlow.attemptCommit()` (`Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift:128-150`, `.chooseApps` at `:143` opens `familyActivityPicker` `:102`) and `SetupFlowView.attemptCommit()` (`Tithe/Screens/SetupFlowView.swift:175-195`). **V** | `4f6da572` | Steps 6 and 11 rewritten |
| 5 | **A Fitness session asks for Health before it starts, twice if the path changed.** `startTapAction` returns `.connectHealth` when `isFitness && !healthVerified` (`SessionSetupView.swift:170`); `startTapActionFromPersistedState` (`:219-229`) re-reads the method live at the commit step, because the path can change on the chooser after the terms gate (`:210-218`). A decline starts nothing: `requestHealthThenStart` (`:969-1000`) re-enters `beginSession()` only on `.granted`. **V** | `4f6da572` | APPLE HEALTH and the "fastest path" reasoning rewritten |
| 6 | **A failed account deletion is shown.** `SettingsView.swift:446-454`: `.alert("Your account was not deleted.", isPresented: $showDeletionFailedAlert)` with a "Try again" button that re-runs `performAccountDeletion()` (`:461-470`). **V** | `4f6da572` | DELETING AN ACCOUNT gained one sentence |

Two more landed that change **no** sentence in the notes, recorded so the next reader does not
re-derive them:

- **Onboarding resumes at the path screen after a relaunch before sign-in** (`Tithe/OnboardingState.swift:338-340`: `if self.selectedMethod != nil { self.currentScreen = .redirect }`). **V.** It makes the reviewer's walk more forgiving; the numbered steps still read correctly from a cold first launch, where `currentScreen` starts at `.manifesto` (`:178`).
- **Three backend changes, in source and NOT deployed**: a 60-second server cooldown on the billed Plaid refresh (`backend/functions/index.js:292-320`, `shouldSkipRefresh(item.lastBilledRefreshAt, nowSeconds)`); the community-totals trigger ignores an amount outside 10 to 200 dollars (`:897-898`); `inviteCount` / `inviteLimit` are server-managed in `backend/firestore.rules:70,92`. **V** in source. None of them changes what HOW MONEY WORKS says: the read is still read-only, and `backend/functions/index.js:447` still states "No transfer callable exists, ever." The `[DEPENDS: FUNCTIONS-DEPLOY]` tag stays, and now covers these three as well.

**Unchanged and re-confirmed at `4f6da572`:** Sign in with Apple is still the only method; the
backend still has no transfer callable (19 exports, none Dwolla); Release still fails closed on
`savingsEnabled`; the deploy ledger still has no stamp after 2026-08-23.

---

## 1. The notes, ready to paste

Plain text. No em dashes, no exclamation points, no marketing voice. The bracketed
`[DEPENDS: …]` tags are **editorial markers for the founder and are stripped before pasting** —
each marks a sentence whose truth depends on an open item in §4.

```text
TITHE - APP REVIEW NOTES

WHAT THE APP IS
Tithe is a self-accountability app for adults. A member picks their own apps, a length of time
and a path; those apps are shielded with Apple's Family Controls for that time. If the member
ends early, the amount they set beforehand goes to the destination they chose beforehand, after
a separate confirmation. Not a loan; nothing is charged without consent. Tithe never holds or
transfers money and takes no cut. Revenue is the subscription.

SIGNING IN
Sign in with Apple is the only method, so a shared demo account is not possible. Please sign in
with any Apple Account on the device. An account is created on first sign-in and can be deleted
in the app. A recording of the flow is attached.

FASTEST PATH TO A SESSION
Choose Philanthropy at "Choose your path". It needs no outside account and no data on the
device. Future asks for a bank link through Plaid; Fitness will not start until Apple Health is
granted, and a fresh device has nothing to read.

1. Launch and tap through the opening screens.
2. At "Choose your path", select Philanthropy and continue.
3. Continue through the next two screens. The Algorithm Audit can be skipped.
4. Sign in with Apple.
5. Permissions: allow Screen Time (required, see below). Notifications are optional.
6. Choose at least one app to shield.
7. Set an amount between 10 and 200 dollars.
8. Choose a cause from the built-in list of five.
9. Subscription screen: tap "Start the trial", or "Subscribe" if the trial was already used.
   With no plans loaded the screen says so and offers "Try again". [DEPENDS: ASC-PRODUCTS]
10. Accept or decline the suggested weekly schedule, then continue to the home screen.
11. Tap "Start reclaiming", step through terms, path and review, then commit. With no apps
    chosen this opens the app picker; on Fitness it asks for Health first.
12. Open a shielded app to see the shield. To end early, return to Tithe and use "End now"; the
    shield has no exit.

SCREEN TIME (FAMILY CONTROLS)
Family Controls is requested for individual use on the reviewer's own device. No child account,
no parental monitoring, no MDM. It shields the member's own chosen apps for the length of a
session they started; nothing outside a session is monitored. Without it the app shows a full
screen notice and nothing else.

APPLE HEALTH
Health is requested only on the Fitness path, and a Fitness session will not start without it: a
goal Tithe cannot measure would carry forward unfairly. Tithe reads step count, active energy,
exercise minutes and workouts, and writes nothing to Health.

HOW MONEY WORKS
Tithe moves no money. There is no transfer function in the backend.
On Philanthropy, the member gives on Every.org in an in-app Safari view; the charge is between
the member and Every.org.
On Future, the member transfers between their own two accounts in their own banking app. Tithe
then reads that account's transactions through Plaid to see whether it happened: a witness, read
only. Tithe initiates no ACH.
On Fitness no money is involved. An unmet movement goal carries forward.

SUBSCRIPTION
StoreKit 2. Monthly com.takeyourtithe.tithe.subscription.monthly, 9.99 USD; annual
com.takeyourtithe.tithe.subscription.annual, 79.99 USD. A 14 day free trial is offered to an
eligible account; one that has used it sees the price alone. Restore purchases, Terms of Service
and Privacy Policy are all on that screen. [DEPENDS: ASC-PRODUCTS]

DELETING AN ACCOUNT
Profile tab, scroll to the bottom, Delete Account, confirm. This deletes the account, its stored
records, and any linked bank item. The app says so if it does not work, and offers a retry.

TERMS AND PRIVACY
https://takeyourtithe.com/terms and https://takeyourtithe.com/privacy. Both open in the app,
from the subscription screen and from Profile.

CONTENT
The Community tab is read-only editorial content written by Tithe. Nothing is created or posted
by members; the only outbound action is the system share sheet.

Contact: support@takeyourtithe.com
```

**Character count:** 4,075 with the `[DEPENDS: …]` tags; **3,975 without them**, which is what
goes in the field, 25 under the 4,000 limit. **Strip the tags before pasting**, and do not add a
sentence without cutting one.

> One line in the draft is a founder action, not a claim: "A recording of the flow is attached."
> Remove it if no video is attached (see §4).

### Evidence for each sentence in the notes

| Claim in the notes | Evidence at `4f6da572` | Label |
|---|---|---|
| Apps shielded at OS level for a chosen time; amount and destination set in advance | `Tithe/Services/SessionService.swift:280-334` (the one start chokepoint); `Tithe/OnboardingState.swift:53-55` (`TitheMethod`, three cases) | V |
| Tithe holds and transfers no money, ever | `backend/functions/index.js:441-447`: the Dwolla rail "was itself deleted entirely on 2026-08-06 … Tithe moves no money at all … No transfer callable exists, ever." Confirmed by enumerating all **19** exports in that file (`grep -c "^exports\."`): `getLaunchConfig`, `createLinkToken`, `witnessCheck`, `exchangePublicToken`, `verifyAccountOwnership`, `createRelinkToken`, `onSessionEvent`, `onConsequenceRecord`, `rollupStats`, `generateInviteToken`, `resolveInviteToken`, `keepAliveReviewer`, `recordConsent`, `revokeBankAuthorization`, `deleteAccount`, `connectGoogleCalendar`, `getGoogleCalendarStatus`, `disconnectGoogleCalendar`, `plaidWebhook`. No Dwolla export exists. | V |
| Sign in with Apple only; no demo account possible | `Tithe/Services/AuthService.swift:98` (`ASAuthorizationAppleIDProvider`), `:191` (`Auth.auth().signIn(with: credential)` is the only sign-in call in the file), `:164` (`.unknown` maps to "no Apple Account"). `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:94-125` wires the Release sign-in screen to `authService.startSignInWithApple()` and nothing else; the comment there records that `SignInScreen`'s email and password fields are cosmetic and `toCreateAccount` is never called. `Tithe/Tithe.entitlements:17-20` carries `com.apple.developer.applesignin`. | V |
| Philanthropy is the least-setup path | Future routes to `.linkAccounts` (`OnboardingState.swift:771-781`), which renders the live Plaid bridge in Release (`RedesignOnboardingContainerView.swift:143-173`, the `#else liveLinkAccountsFlow` arm). Fitness is the only path that asks for Health in onboarding (`RedesignOnboardingContainerView.swift:82-93`, `includesHealth: state.selectedMethod == .wellbeing`) **and** the only path the start gate blocks on Health (`SessionSetupView.swift:170`). Philanthropy routes `.amount → .charityPicker → .paywall` (`OnboardingState.swift:771-787`), picking from five bundled charities (`Tithe/Models/Charity.swift:13-19`). | V |
| The tap path, step by step | First screen is the manifesto (`OnboardingState.swift:178`), then `.thesis` (`:755-758`). Routing: `.tagline → .howItWorks` (`:738-742`), `.algorithmAudit → .signIn` (`:743-748`), `.signIn → .familyControls` (`:749-754`), `.appSelection →` amount for non-Fitness (`:759-770`), `.amount → .charityPicker` (`:771-781`), `.charityPicker → .paywall` (`:782-787`), then `.startingSchedule` and `.celebration` by linear advance (`:800-803`). Screens rendered at `RedesignOnboardingContainerView.swift:55-268`. Audit skip at `:80-81`. | V |
| "Start reclaiming" always answers; no apps opens the picker | `Tithe/Utilities/CopyBank.swift:1988` (`SetTerms.ctaLabel = "Start reclaiming"`), disabled only on `durationMinutes <= 0` (`SessionSetupView.swift:145,867`). Gate: `startTapAction` (`:163-172`); `.chooseApps` opens `presentAppPicker()` (`:918-925`), which itself falls back to the Screen Time prompt when the grant is missing. Review-step commit: `RedesignSetupFlow.swift:128-150`, `SetupFlowView.swift:175-195`. | V |
| Fitness asks for Health before starting | `SessionSetupView.swift:170` (`if isFitness && !healthVerified { return .connectHealth }`), `:195-198` (`healthReadsVerified` resolves an absent verdict pessimistically), `:219-229` (the commit-time re-read, live on the method), `:969-1000` (`requestHealthThenStart` re-enters `beginSession()` only on `.granted`). | V |
| Amount 10 to 200 dollars | `Tithe/Services/OnboardingStore.swift:26-27`, `TitheAmountPolicy.floor = 10`, `cap = 200`. | V |
| Shield is informational; the exit is in the app | `ShieldConfigExtension/ShieldConfigurationProvider.swift:169` ("Shield is informational only — early exit is handled in the main app"), `:183` (primary label), `:185` (`secondaryButtonLabel: nil`). `Tithe/ShieldCopy.swift:36` (`"In session"`), `:215` (`"Stay focused"`). The session screen's exit control is `"End now"` (`Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:590`). | V |
| Family Controls is individual, not child | `Tithe/Services/FocusAuthorizationService.swift:297-299`, `AuthorizationCenter.shared.requestAuthorization(for: .individual)`. *(The doc comment at `:294` still says "individual (child) use" — the comment is wrong, the code is `.individual`. Cosmetic; unchanged since the first draft.)* | V |
| No Screen Time means the app sits behind a full-screen notice | `Tithe/TitheApp.swift:824-826`: a `.fullScreenCover` on the five-tab shell, binding `focusAuthService.isMembershipRevoked \|\| !focusAuthService.isAuthorized`, `set: { _ in }`, `.interactiveDismissDisabled()`. Release renders `GateScreenTimeScreen` (`:844`), whose primary action opens iOS Settings and whose secondary is a no-op. | V |
| Health read only, four types, nothing written | `Tithe/Services/HealthKitService.swift:169-173` (`activeEnergyBurned`, `stepCount`, `appleExerciseTime`, `workoutType`), `:245` (`requestAuthorization(toShare: [], read: readTypes)`). Entitlement present: `Tithe/Tithe.entitlements:15-16`. The whole Health I/O is the `#else` of `#if DEBUG` (`:224-265`), so Release is the real device path. | V |
| Every.org in an in-app Safari view | `Tithe/Services/DonationService.swift:81-96` builds `https://www.every.org/{slug}` with `amount`, `frequency=ONCE`, `success_url=tithe://donation-complete`, `exit_url=tithe://donation-exit`. `Tithe/TitheApp.swift:946` presents `SafariView(url:…)`; `Tithe/Views/SafariView.swift:4,20-21` wraps `SFSafariViewController`. Release mode is `.live` (`DonationService.swift:44-46`). | V |
| Plaid Transactions is a read-only witness | `backend/functions/index.js:222` (`witnessCheck`), `:292-320` (the billed `transactionsRefresh`, now behind a 60-second per-member cooldown), `:307`-onward (`syncCandidates`), `:406` (cursor persist). Match rule: `backend/functions/witnessRule.js` (`GRACE_DAYS = 1` `:48`, `WINDOW_DAYS = 7` `:29`, calendar-day comparison `:88-89`). Nothing initiates a movement. | V |
| Products, prices, trial, restore, legal links | `Tithe/Services/SubscriptionService.swift:60-61` (IDs), `:65` (`trialDurationDays = 14`), `:81-82` (fallback prices), `:208-220` (`checkTrialEligibility`), `:162-166` (`setup()` calls it). Paywall: `PaywallScreen.swift:249-258` (headline/CTA by eligibility), `:329-333` (disclosure by eligibility), `:129-131` + `ConvergenceContentBlocks.swift:79-81` (cards only for loaded products), `:271-318` (store-unreachable notice and "Try again"), `:334` (`Restore purchases`), `:337-357` (`legalLinksRow`), `RedesignPaywallFlow.swift:61-62,81-86` (the two in-app sheets). | V |
| No entitlement returns the member to the subscription screen | `Tithe/TitheApp.swift:619-638`, Gate 3: `hasResolvedEntitlements && !isSubscribed && phase == .idle` renders `PaywallView()` **in place of the whole five-tab shell**. | V |
| Delete account path, and a failure is shown | `Tithe/Screens/SettingsView.swift:404-454` (button, confirmation dialog, failure alert with "Try again"), `:461-470` (`performAccountDeletion`) → `Tithe/Services/AuthService.swift:272` (`httpsCallable("deleteAccount")`) → `backend/functions/index.js` `deleteAccount`. Profile tab root is `SettingsView()` (`TitheApp.swift:718`). | V |
| Terms and Privacy URLs, and where they open | `Tithe/Views/TermsOfServiceView.swift:10`, `Tithe/Views/PrivacyPolicyView.swift:10` load `https://takeyourtithe.com/terms` and `/privacy`. Reachable from the purchase screen (`PaywallScreen.swift:337-357` → `RedesignPaywallFlow.swift:81-86`), from Profile (`SettingsView.swift:1315,1321`), and from the lapsed-entitlement paywall (`Tithe/Screens/Paywall/PaywallView.swift:309,323`). | V |
| Community is read-only, no member content | `Tithe/Screens/Redesign/Integration/RedesignCommunityTab.swift:64-101` reads `feedService.posts` and opens a reader; the file contains no invite, friend, post, comment or message surface (grepped). | V |

---

## 2. What a reviewer will actually hit in the Release binary

Re-walked against `4f6da572`. Changed rows are marked **(updated)**.

| # | Step | What Release shows | Blocker | Smallest truthful thing to say, or the founder action that removes it |
|---|---|---|---|---|
| 1 | Cold launch | Manifesto, then thesis / problem / tagline / how it works (`OnboardingState.swift:178`, `:738-758`). **(updated)** A relaunch after a path was picked resumes at the path screen, not the cold open (`:338-340`) | none | The numbered steps read from a cold first launch, which is what a reviewer gets |
| 2 | "Choose your path" | Two or three paths. `RedesignPathMapping.offeredPaths(savingsEnabled:)` (`Tithe/Screens/Redesign/Integration/RedesignPathMapping.swift:39-41`) filters Future out when the flag is false. In **Release** `LaunchConfigService` **fails closed**: a fresh install with no cached value returns `false` (`Tithe/Services/LaunchConfigService.swift:40` seeds from `cachedSavingsEnabled()`, `:57-60` returns `false` on a missing key), and `savingsEnabled(from:)` at `:49-53` enables only on an explicit server `true` | **Future may not appear at all** on a fresh review device unless `config/launch.savingsEnabled` is `true` in Firestore and the fetch returns before the screen renders | Say nothing about Future beyond the money paragraph, which is what the draft does. Founder action: set the flag, or accept that Review never sees Future. See §4 SAVINGS-FLAG |
| 3 | Algorithm Audit | A multi-step audit with a skip (`RedesignOnboardingContainerView.swift:80-81`) | none | The notes say it can be skipped |
| 4 | Sign in | Sign in with Apple only; error line and working state render (`RedesignOnboardingContainerView.swift:94-125`) | **A reviewer on a device with no Apple Account signed in cannot proceed** (`AuthService.swift:164`) | The notes say Apple is the only method and no demo account exists. Founder action: attach a **demo video** in App Store Connect, which Apple accepts for account-gated flows |
| 5 | Screen Time ask | Permissions step, skippable (`Tithe/Screens/Redesign/Integration/RedesignPermissionsFlow.swift:29-30`) | **If skipped or denied, the whole five-tab shell sits behind an undismissable notice** (`TitheApp.swift:824-826, 844`). Family Controls cannot be authorised on a simulator (`FocusAuthorizationService.swift:174-182`) | The notes ask Review to allow it and say what happens if they do not. No founder action removes it; it is the product |
| 6 | App selection | `FamilyActivityPicker` | Needs the grant from step 5 | Covered by step 5. **(updated)** Skipping it is now recoverable: the start gate opens the picker instead of refusing (`SessionSetupView.swift:169`, `:918-925`) |
| 7 | Amount | Dial, 10 to 200 (`OnboardingStore.swift:26-27`) | none | — |
| 8 | Cause picker | Five bundled charities (`Charity.swift:13-19`) | none | — |
| 9 **(updated)** | Subscription screen | `PaywallScreen`, no skip control (`:323-336`: pill plus restore only). **Three states now, all honest:** products loaded and trial-eligible → "Fourteen days, then you decide." / "Start the trial"; products loaded and not eligible → "Choose your plan." / "Subscribe", disclosure without the trial sentence (`:249-258`, `:329-333`); **no products → no cards at all**, the notice "The App Store can't be reached, so the plans can't load.", "Try again", then the legal links (`:129-131`, `:167-168`, `:271-318`). One of two products loads → only that card draws and the pill is disabled for the other (`ConvergenceContentBlocks.swift:79-89`, `PaywallScreen.swift:321-322`) | **Still a hard stop if neither product is purchasable in App Store Connect.** The screen is now truthful about it rather than quoting a price it does not have, but there is no way past it | Nothing the notes can say fixes this. **Founder action:** both subscriptions "Ready to Submit" and attached to this version before the build is submitted. See §4 ASC-PRODUCTS |
| 10 | Starting schedule, celebration | Draft weekly blocks, accept or decline | none | — |
| 11 **(updated)** | Home → "Start reclaiming" → terms → path → review → commit | `RedesignSetupFlow.swift:55-80`. The gate runs at the terms CTA and again at the review commit (`:128-150`), re-reading the method live | On Fitness, **a Health denial starts nothing** (`SessionSetupView.swift:969-1000`) — correct, and a reviewer on the Philanthropy path never meets it | Step 11 of the notes states both branches in one sentence |
| 12 | Open a shielded app | OS shield: "In session", one button "Stay focused", no exit (`ShieldConfigurationProvider.swift:169-186`, `ShieldCopy.swift:36,215`) | none, given step 5 | The notes say where the exit is |
| 13 | End early on Philanthropy | Exit chain → Every.org in `SFSafariViewController` (`TitheApp.swift:946`) | **A real card charge on Every.org.** A reviewer will not complete it; closing Safari routes to `handleDonationExit()` and the obligation is recorded outstanding | The notes do not ask Review to complete a gift. If asked, say the gift is a real charge on Every.org and we do not ask them to make one; offer the video |
| 14 | A gift the reviewer does **not** complete | The obligation stays outstanding and refuses the next start (`SessionService.swift:261-265`) | **A reviewer who tries an early exit on Philanthropy can lock themselves out of a second session**, and "Confirm on my word" is hidden for Philanthropy (FD-130(b), **D**) | Until FD-130(b) is ruled, the notes should not invite an early exit. If it must be shown, show it on **Fitness**, where no money is involved |
| 15 | Future path, if offered | Plaid Link, live bridge in Release (`RedesignOnboardingContainerView.swift:143-173`) | **A real bank login.** The client has no sandbox affordance: `Tithe/Services/PlaidConfiguration.swift:11-17` returns `false` in Release and has **zero call sites** (grepped); the environment is entirely the deployed `PLAID_ENV` (`backend/functions/index.js:98-100`), a value not in this repo | Never give Review sandbox credentials again (§3.1). The notes steer to Philanthropy. Founder action: leave Future out of the walk, or attach a video |
| 16 **(updated)** | Plaid OAuth return, for a bank that signs in through its own app | Redirect to `https://app.takeyourtithe.com/oauth` (`PlaidConfiguration.swift:23`; `Tithe/Tithe.entitlements:11-13`) | **The CNAME is in and the HTTPS certificate is pending** (`.planning/STATUS.md:109-111`, **D**; not independently checked here). Until the certificate issues, the return still fails | Do not put Future in the reviewer walk until the certificate has issued and the two `curl` checks pass. See §4 FD-126 |
| 17 **(updated)** | Profile tab | Shipped `SettingsView` (`TitheApp.swift:718`): Privacy Policy `:1315`, Terms `:1321`, Delete Account `:404-454` | A failed deletion now raises "Your account was not deleted." with "Try again" (`:446-454`), so the 5.1.1(v) optics risk the first draft flagged is **closed** | The notes give the path and say a failure is shown |
| 18 | Community tab | Read-only editorial feed (`RedesignCommunityTab.swift:64-101`) | The aggregate count renders only if the server field exists | The notes claim no member-created content, which is true, and claim nothing about live counts |

---

## 3. Every sentence in the OLD notes that is false for this binary

Sources: `.planning/risk/COUNSEL-PACK/03-APP-REVIEW-NOTES.md` and `AppStoreMetadata.md` (review
notes at `:187-311`). Quotes are short and verbatim. **All sixteen findings survive
re-verification at `4f6da572`**; cites updated where lines moved.

### 3.1 The savings / bank block

| # | Quoted from the old notes | Why it is false for this binary |
|---|---|---|
| 1 | "This build runs Plaid in **sandbox** … use username `user_good`, password `pass_good`." (`03-APP-REVIEW-NOTES.md:87-90`) | The binary has no sandbox affordance. `Tithe/Services/PlaidConfiguration.swift:11-17` returns `false` in Release and is **dead code with zero call sites**; the environment is whatever the deployed `PLAID_ENV` is (`backend/functions/index.js:98-100`), which exists only in the deployed function. **V** that the app cannot choose sandbox; **N** what the deployed value is. Unverifiable before sending, so it must not be sent. |
| 2 | "**Dwolla** is the ACH transfer rail that moves money between the user's own accounts." (`:33-34`) | `backend/functions/index.js:441-447`: the rail "was itself deleted entirely on 2026-08-06 … No transfer callable exists, ever." None of the 19 exports is a Dwolla function. **V** |
| 3 | "the Dwolla transfer rail runs in **sandbox** (`DWOLLA_ENV=sandbox`). No real ACH transfers are processed" (`AppStoreMetadata.md`, Financial Mechanism ACTIVE) | Same. There is no Dwolla rail in either environment. **V** |
| 4 | "For the savings method, a **Dwolla sandbox transfer record is created**." (`03-APP-REVIEW-NOTES.md:105-106`) | Same. On Future the member transfers, and `witnessCheck` (`backend/functions/index.js:222`) reads it afterwards. **V** |
| 5 | "**No transaction history is accessed.**" (`AppStoreMetadata.md`, Financial Mechanism ACTIVE) | False, and the most dangerous line in the old notes. `witnessCheck` drains the linked account through Plaid Transactions: `backend/functions/index.js:292-320` (the billed refresh, now cooldown-guarded), `:307`-onward (sync), `:406` (cursor); the link token requests Transactions consent at a 30-day floor. **V** |
| 6 | "account-ownership **Identity Match**" (`03-APP-REVIEW-NOTES.md:32-33`, and four more times in `AppStoreMetadata.md`) | `backend/functions/index.js` `verifyAccountOwnership` "no longer performs an ownership check … Identity and Identity Match are not enabled"; it is a no-op kept exported so installed builds do not error. **V** |
| 7 | "a me-to-me ACH transfer between the user's own two linked accounts (checking → savings) **via Dwolla**" (3.2.1(viii) section) | The me-to-me framing survives; "via Dwolla" does not. Same cite as #2. **V** |
| 8 | "`PLAID_ENV = sandbox` … If Plaid stays production, the reviewer cannot complete the savings demo" (checklist, `:52-58`) | Structurally obsolete: it presumes a Dwolla demo that no longer exists, and presumes handing Review bank credentials, which must not happen. **V** on the premise, **N** on today's deployed value. |

### 3.2 The reviewer walk-through

| # | Quoted from the old notes | Why it is false for this binary |
|---|---|---|
| 9 | "**Fitness goal is configured automatically from HealthKit step data.**" (`:83-84`) | The member picks type and target at `.fitnessConfig` (`OnboardingState.swift:759-770` routes `.wellbeing` there; rendered at `RedesignOnboardingContainerView.swift:175-181`). Nothing is automatic. **V** |
| 10 | "**choose A Worthy Cause (charity) or Your Wellbeing (fitness)**" for the fastest path (`:78-80`) | Stronger now than at the first draft: Fitness will not start a session at all without a verified Health grant (`SessionSetupView.swift:170`, `:969-1000`), and a fresh review device has nothing to read. Philanthropy is the only least-setup path. **V** |
| 11 | "From the **Dashboard**, use the **scroll wheel** … tap **Start Focus**" (`:92-93`) | Release renders the redesign (`project.pbxproj:3314`). The control is "Start reclaiming" (`HomeScreen.swift:1086`, used `:729,781`; the terms screen's own CTA is the same string, `CopyBank.swift:1988`) and it opens a three-step commit flow (`RedesignSetupFlow.swift:55-80`). No "Start Focus", no dashboard scroll wheel. **V** |
| 12 | "branded shield with a **rotating quote**. **Long press** to reveal the **'Take My Tithe'** CTA." (`:99-101`) | One primary button, "Stay focused"; secondary slot `nil`; "Shield is informational only" (`ShieldConfigurationProvider.swift:169-186`; `ShieldCopy.swift:36,42,215`). No quote, no long press, no CTA. "Take My Tithe" survives only in the pre-redesign `ActiveSessionView` (`SessionService.swift:742`), which Release does not render. **V** |
| 13 | "For **fitness**, a HealthKit step goal is set." (`:107`) | Fitness never reaches the money exit; an unmet goal is spread over two days (`Tithe/Models/FitnessDebt.swift`, `carryForwardDays = 2`) via the fitness exit cover. **V** |
| 14 | "Navigate to **Settings > Session History**" (`:110`) | **N.** Still not opened. Do not restate it without checking. |
| 15 | "A **pre-seeded reviewer account** ensures the Community tab displays live data" (`:124`) | Unusable. Only Sign in with Apple is accepted (`AuthService.swift:98,191`), so no reviewer can sign into a pre-seeded UID; `keepAliveReviewer` writes `isInSession` to a fixed `REVIEWER_UID` no reviewer can reach. **V** |

### 3.3 Product-description sentences

| # | Quoted from the old notes | Why it is false for this binary |
|---|---|---|
| 16 | "the Algorithm Audit, scheduling, and the **invite-only community**" (4.10 section) | No invite surface ships (`RedesignCommunityTab.swift:64-101`). The backend's `generateInviteToken` is not reachable from the app. **V** |
| 17 | "Post-trial hard wall: … **existing session history remains viewable**." (Subscription section) | Gate 3 replaces the entire five-tab shell with `PaywallView()` (`TitheApp.swift:619-638`). History is not viewable. **V** |
| 18 | "The user explicitly chooses their tithe method … **before any session begins**" (`:19-21`) | True at onboarding, incomplete as stated: the path can also change inside the commit flow's chooser step (`RedesignSetupFlow.swift:59-71`) — which is exactly why the Health gate re-reads the method at commit (`SessionSetupView.swift:210-229`). The consent framing holds; the sentence should say the member chooses before each session. **V** |
| 19 | "Family Controls is used for the user's own device, by the user, for the user." | **TRUE, keep it.** `FocusAuthorizationService.swift:297-299`. **V** |
| 20 | "Monthly: $9.99/month · Annual: $79.99/year" and "14-day free trial" | **TRUE, keep them**, with the eligibility caveat the new SUBSCRIPTION paragraph carries. `SubscriptionService.swift:60-61,65,81-82,208-220`. **V** |

---

## 4. Open items the founder must settle before sending

Each tag matches a `[DEPENDS: …]` marker in §1. **No founder decision is invented here.**
`[DEPENDS: FD-130C]` is **retired** — the paywall now carries both links (§0 item 1).

- [ ] **FD-126** — `app.takeyourtithe.com`. **Updated 2026-09-20 evening:** the founder added the CNAME to Firebase Hosting and the HTTPS certificate is pending (`.planning/STATUS.md:109-111`, **D**; not independently checked here). The app claims the host for universal links (`Tithe/Tithe.entitlements:11-13`, **V**) and the Plaid OAuth redirect is `https://app.takeyourtithe.com/oauth` (`Tithe/Services/PlaidConfiguration.swift:23`, **V**). Remaining: wait for the certificate, then `firebase deploy --only hosting` from `backend/` and stamp `backend/functions/DEPLOYED.md`; verify `curl -I https://app.takeyourtithe.com/.well-known/apple-app-site-association` returns 200 with `Content-Type: application/json`, and that Apple's CDN copy resolves; confirm the deployed `PLAID_REDIRECT_URI` equals that URL. **Until all of that passes, do not put the Future path in the reviewer's walk-through.** The draft does not.
- [ ] **FUNCTIONS-DEPLOY** — nothing is deployed. `backend/functions/DEPLOYED.md`'s last real stamp is **2026-08-23**; its 2026-09-20 section is headed "PENDING, NOT DEPLOYED". Now covers, in source only: the witness fixes; the `users/{uid}` create branch; the 60-second Plaid refresh cooldown (`backend/functions/index.js:292-320`); the community-totals amount bound (`:897-898`); the `inviteCount`/`inviteLimit` rules (`backend/firestore.rules:70,92`, whose emulator tests are written and **NOT RUN**). Until the deploy, the notes' sentence "Tithe then reads that account's transactions through Plaid" describes source, not the live server.
- [ ] **SAVINGS-FLAG** — `config/launch.savingsEnabled`. Release fails closed (`LaunchConfigService.swift:40,49-53,57-60`, **V**), so on a fresh review device Future is filtered out of all three choosers (`RedesignPathMapping.swift:39-41`, called at `ForkScreen.swift:106,146` and `CommitFlowSessionScreens.swift:111`, **V**). Decide before sending: **(a)** set the flag and describe three paths, or **(b)** leave it off. The draft's money paragraph describes Future as a mechanism without promising Review can reach it, which is true either way; under (b), consider cutting the Future paragraph entirely.
- [ ] **ASC-PRODUCTS** — both subscriptions purchasable and attached to this version. The paywall is now honest in every state (§0 items 2 and 3) but still has no skip (`PaywallScreen.swift:323-336`), so with neither product purchasable it remains a dead end. Step 9 and the SUBSCRIPTION paragraph both depend on this.
- [ ] **FD-130(b)** — a gift whose `tithe://donation-complete` return never fires stays outstanding and gates the next start, with "Confirm on my word" hidden for Philanthropy (**D**). Settle before Review is invited to exercise an early exit. The draft does not invite one.
- [ ] **FD-127(1)(2)** — privacy manifests, recorded as landed (**D**, `.planning/STATUS.md`); **not re-verified here.** Confirm before upload: ITMS-91053 bounces the upload, not the review.
- [ ] **Demo video** — because Sign in with Apple is the only method (**V**) and Screen Time cannot be granted on a simulator (**V**), attach a recording of the full Philanthropy flow. The notes' sign-in paragraph promises one; remove that sentence if no video is attached.
- [ ] **Counsel** — the old notes' 3.2.1(viii) and 4.10 sections are not reproduced here, because both rest on the deleted Dwolla rail. Whether either is still needed, and in what words, is a counsel question. Nothing in §1 asserts a licensing posture.

### Things this draft could not verify

1. **The deployed `PLAID_ENV`.** Not in the repo; `backend/functions/index.js:98-100` shows only the key. **N.** The draft avoids every sentence depending on it.
2. **Whether the Future path works end to end against the live server**, and whether the `app.takeyourtithe.com` certificate has issued. **N** (the CNAME is a founder report, **D**).
3. **"Settings > Session History"** from the old notes (§3.2 #14). **N** — still not opened.
4. **Whether a real member can reach the paywall ineligible for the trial** (a lapsed subscriber, a reinstall after a used trial). The screen now handles it correctly either way (`PaywallScreen.swift:249-258`, **V**), but the scenario itself has not been produced on a signed build. **N.**
5. **The rules and emulator suites** for the `users/{uid}` create branch and the invite-limit keys: written, **NOT RUN** (**D**, `backend/functions/DEPLOYED.md`). Run before any rules deploy.
