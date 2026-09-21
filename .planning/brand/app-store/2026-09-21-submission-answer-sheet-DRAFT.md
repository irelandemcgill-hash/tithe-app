# Tithe — App Store submission answer sheet — DRAFT

> **Controller's check, 2026-09-21:** drafted by a background agent. Re-verified in code by the controller: judgment calls 1 and 2 below and the ungated `sessionEvents` write (see FD-142). Everything else in this file is the agent's reading, *asserted-by-others* until checked. Read it as a worksheet, not as settled fact.
>
> **DRAFT. Not submitted anywhere. The founder types these answers into App Store Connect
> herself.**
> Date: **2026-09-21**. Commit read: **`a147ef4e`** (branch `redesign-2026-09`).
> Nothing under `Tithe/` or `backend/` was built, run, or modified to write this document. No
> simulator was launched, no deploy happened, no file was changed except this one.
>
> **Labels used throughout:** **V** = verified by opening the cited file at this commit.
> **NC** = not checked, or not settleable from code alone — the note says what would settle it.
> No claim in this document is asserted from a task title, a planning doc, or a prior session's
> summary; every V cites `Tithe/` or `backend/`.

## Judgment calls for the founder

1. **Fitness data type is declared in the manifest but not found leaving the device anywhere in
   code** (§1). Either the manifest over-declares, or there is a flow this document missed —
   decide which before submitting.
2. **Crashlytics tags crash reports with the Firebase UID in Release**, but the manifest says
   Crash Data is not linked to identity (§1). This is a real mismatch, not a wording issue.
3. **Family Controls / Screen Time selection and HealthKit values never leave the device** — both
   can be answered "not collected" on the nutrition label with code behind it (§1).
4. **Gambling/contests answer on the age questionnaire is a judgment call** — the app attaches a
   real dollar amount to a commitment, but nothing is chance-based (§2).
5. **Whether "Connect Google Calendar" belongs in a privacy label at all** — it stores an OAuth
   token server-side but doesn't cleanly match one of Apple's fixed data-type names (§1).
6. **Six shot-list steps depend on things not yet true today** (products attached, backend
   deployed, savings flag) — see the DEPENDS tags in §4.

---

## 1. App Privacy ("nutrition label") answers

### 1a. Data that leaves the device

| Apple data type | Collected | Linked to identity | Used for tracking | Apple purpose(s) | Evidence | Label |
|---|---|---|---|---|---|---|
| Name | Yes | Yes | No | App Functionality | Sign in with Apple requests `.fullName` (`Tithe/Services/AuthService.swift:101`); the resulting `displayName` is written to `users/{uid}.displayName` on first sign-in (`Tithe/Services/AuthService.swift:365-378`) | V |
| Email Address | Yes | Yes | No | App Functionality | Sign in with Apple requests `.email` (`Tithe/Services/AuthService.swift:101`, captured `:129`); written to `users/{uid}.email` (`Tithe/Services/AuthService.swift:365-378`) | V |
| User ID | Yes | Yes | No | App Functionality | The Firebase Auth UID is the Firestore document key for every per-member write cited in this table (`Tithe/Services/AuthService.swift:370` is the first of many) | V |
| Crash Data | Yes | **Yes** (see §1c mismatch) | No | App Functionality | `Crashlytics.crashlytics().setUserID(user?.uid ?? "")` runs on every auth-state change (`Tithe/Services/AuthService.swift:61-62`). Collection is enabled by default; it is turned off only inside `#if DEBUG` (`Tithe/TitheApp.swift:84-87`), so Release ships it on | V |
| Product Interaction | Yes | Yes | No | Analytics, App Functionality | Best-effort counters mirrored to `users/{uid}`, all guarded by "no PII beyond the method/screen name already stored": consequence engagement (armed/fired/rearmed/settled/owed) by method (`Tithe/Services/ConsequenceTelemetry.swift:191-202`); onboarding funnel beat reach/dwell (`Tithe/Services/ConsequenceTelemetry.swift:264-282`, comment at `:207-213`); activation milestones with timestamps (`Tithe/Services/ActivationMilestones.swift:49-59`); community-feed-viewed count (`Tithe/Services/CommunityFeedService.swift:487-497`); a `habitsBound` boolean (`Tithe/Services/HabitsService.swift:169-179`). **Also**, unconditionally on every session start and end (not gated by any opt-in): a session-event doc with `type` and `timestamp` written to `users/{uid}/sessionEvents/{uuid}` (`Tithe/Services/CommunityService.swift:339-363`), called from `Tithe/Services/SessionService.swift:399-400, 471-472, 536-537, 626-629, 1627-1628, 1755-1756` | V |
| Other Financial Info | Yes | Yes | No | App Functionality | The Plaid access token, item ID, `purpose` ("source"/"destination"), and the selected `accountId` are stored server-side at `users/{uid}/plaidItems/{itemId}` (`backend/functions/index.js:485-504`), reached from the client's `exchangePublicToken` call (`Tithe/Services/BankConnectionService.swift:126-136, 282-297`). The access token never returns to the client (`backend/functions/index.js:477`, comment). Institution name, account nickname, and last-4 mask stay on-device — see §1b | V |
| Fitness | **Declared in the manifest; not found in code** | — | — | — | `Tithe/PrivacyInfo.xcprivacy:100-111` declares this type collected and linked. No file that reads a raw HealthKit value (`stepCount`, `activeEnergyBurned`, `exerciseTime`, `HKWorkout`) makes any network or Firestore call: `grep`-ing `Tithe/Services/HealthKitService.swift` and `Tithe/Screens/PermissionsSequenceView.swift` (the only two files touching those identifiers) for `Firestore`, `httpsCallable`, or `URLSession` returns nothing. See §1c | NC — flagged as a likely over-declaration; see the founder note above |

**Not on Apple's fixed list, found anyway.** Tapping "Connect Google Calendar" in Settings
(`Tithe/Screens/SettingsView.swift:57-59, 236-239`) sends a PKCE auth code to
`connectGoogleCalendar`, which exchanges it for a Google OAuth refresh token and access token and
stores the refresh token server-side (`backend/functions/index.js:1519-1608`). This is a real data
flow but doesn't map cleanly to one of Apple's named types (it isn't Contact Info, isn't a
Financial type, isn't a User ID in Apple's sense). **NC** — flag for the founder rather than
guess a bucket. Separately, native calendar reads (`NSCalendarsFullAccessUsageDescription`,
`Tithe/Info.plist:32-33`) for the auto-start feature stay on-device: `Tithe/Services/CalendarService.swift`
makes no Firestore or network call (grepped, none found). V.

### 1b. Data that stays on the device only

| Data | Evidence | Label |
|---|---|---|
| HealthKit values (steps, active energy, exercise minutes, workouts) | `Tithe/Services/HealthKitService.swift:169-173` reads four types, `:245` requests read-only (`toShare: []`). No file touching these values makes a network or Firestore call (grepped) | V |
| Family Controls / Screen Time app selection | Encoded `FamilyActivitySelection` is written only to the shared App Group container for the shield extensions to read (`Tithe/Services/SessionService.swift:348-359`); `Tithe/Services/AuditService.swift:549-556` compares two on-device snapshots of the same App Group blob, never sends it anywhere | V |
| Linked bank account display info (institution name, account nickname, last-4 mask) | `Tithe/Models/LinkedAccount.swift:1-26` is a local struct; `Tithe/Services/LinkedAccountStore.swift:1-25` persists it to the Keychain with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` (doc comment `:3-4`), never to Firestore | V |
| Native calendar event content (titles, times) used for auto-start | `Tithe/Services/CalendarService.swift` — no Firestore/httpsCallable/URLSession call found in the file (grepped) | V |
| Location, Contacts, Photos, Camera, Microphone | None of these permission keys appear in `Tithe/Info.plist` (checked in full, read at this commit) and no code references `CLLocationManager`, `CNContactStore`, or `PHPhotoLibrary` anywhere under `Tithe/` (grepped, zero matches) | V |
| Push notification device tokens | No file under `Tithe/` calls `registerForRemoteNotifications`; `Tithe/Services/NotificationService.swift` only wraps `UNUserNotificationCenter` for local, on-device scheduled notifications (`:36, 131-133`). `FirebaseMessaging` is not a linked SPM product (checked `Tithe.xcodeproj/project.pbxproj`, only `FirebaseAuth`, `FirebaseFirestore`, `FirebaseFunctions`, `FirebaseCrashlytics` are) | V |

### 1c. Manifest vs. code — line-by-line consistency check

Comparing `Tithe/PrivacyInfo.xcprivacy` (the only one of the six manifests in the repo that
declares any collected data type — the five extension/widget/watch manifests all have an empty
`NSPrivacyCollectedDataTypes` array) against the flows traced above:

- **Declared in the manifest, found in code, and the Linked flag matches:** Name, Email Address,
  User ID, Product Interaction, Other Financial Info. V.
- **Declared in the manifest, found in code, but the Linked flag does NOT match:** Crash Data.
  The manifest says `NSPrivacyCollectedDataTypeLinked = false`
  (`Tithe/PrivacyInfo.xcprivacy:63-74`). Code ships Crashlytics linked to the member's UID in every
  Release build (`Tithe/Services/AuthService.swift:61-62`, only suppressed under `#if DEBUG` at
  `Tithe/TitheApp.swift:84-87`). This should read `true`, or the app should stop calling
  `setUserID` in Release. V (the mismatch itself, not a guess).
- **Declared in the manifest, NOT found in code:** Fitness
  (`Tithe/PrivacyInfo.xcprivacy:100-111`). See §1a. NC on why the declaration exists — it may
  describe a flow this pass didn't find, or it may be stale from before the Health-reads-stay-local
  design became final.
- **Found in code, NOT declared in any manifest:** Google Calendar OAuth token storage (§1a). Not
  declared anywhere, and doesn't map cleanly to a fixed Apple type. NC — founder call.
- **Not a mismatch, but worth knowing:** `Tithe/Services/CommunityFeedService.swift:269-286`
  (`share(session:pathLabel:firstName:)`, writing `firstName`, `durationMinutes`, `pathLabel`,
  `sourceSessionID` to a `sharedMoments` collection) exists in source but has **zero call sites**
  anywhere under `Tithe/` (grepped) and `Tithe/Screens/Redesign/Integration/RedesignCommunityTab.swift`
  — the only Community tab Release renders — never calls it (`:64-101`, only `feedService.load()`
  and `.posts`). Same for `CommunityService.searchUsers`/`generateInviteToken`/friend connections:
  their only caller, the pre-redesign `CommunityView`/`FriendsListView`, "never mounts in V1"
  (`Tithe/TitheApp.swift:704-711`, comment). Present in the compiled binary; unreachable from any
  screen a member can navigate to in the Release build. Not claimed as "collected" above for that
  reason, but worth the founder knowing the code exists.

### 1d. Tracking and the advertising identifier

**Not used.** `grep -r` for `ATTrackingManager`, `ASIdentifierManager`, `NSUserTrackingUsageDescription`,
and `AppTrackingTransparency` across `Tithe/`, `backend/`, and every extension target returns zero
matches. `Tithe/Info.plist` carries no `NSUserTrackingUsageDescription` key. `Tithe/PrivacyInfo.xcprivacy`
declares `NSPrivacyTracking = false` with an empty `NSPrivacyTrackingDomains` array
(`Tithe/PrivacyInfo.xcprivacy:113-116`), consistent with the code. V. The App Privacy question "Do
you use data to track users" should be answered **No**.

---

## 2. Age rating questionnaire

Apple's current (2026) age-rating questionnaire categories, with the recommended answer and the
one-line reason from code.

| Category | Recommended answer | Reason | Label |
|---|---|---|---|
| Cartoon or Fantasy Violence | None | No such content anywhere in the app; the Community tab is Tithe-authored editorial text (`Tithe/Screens/Redesign/Integration/RedesignCommunityTab.swift`) | V |
| Realistic Violence | None | Same | V |
| Sexual Content or Nudity | None | Same | V |
| Profanity or Crude Humor | None | No such content found; brand voice rules ban it entirely (`CLAUDE.md`, not app code — cited only for context, not as evidence) | NC on exhaustiveness, but nothing found |
| Alcohol, Tobacco, or Drug Use | None | No such content | V |
| Mature/Suggestive Themes | None | No such content | V |
| Horror/Fear Themes | None | No such content | V |
| Medical/Treatment Information | None | The app reads HealthKit step/energy/exercise/workout data to compare against a member-set goal (`Tithe/Services/HealthKitService.swift:169-173`); it does not present medical or treatment information, and never writes to Health (`:245`, `toShare: []`) | V |
| **Gambling and Contests** | **Judgment call** | The app is not chance-based: nothing here is a game of chance, a lottery, or a contest with a prize pool. But it does attach a real, member-set dollar amount ($10-$200, `Tithe/Services/OnboardingStore.swift:26-27`) to a commitment the member can break, with the amount moving to a destination they chose in advance (`Tithe/OnboardingState.swift:53-55` for the three `TitheMethod` cases; `Tithe/Services/DonationService.swift:81-96` for the Every.org charge; `backend/functions/witnessRule.js` for the Future/savings witness check). Apple's own guidance on "Simulated Gambling" targets games that mimic casino mechanics; this app has none. **NC on how Apple's questionnaire tooling will classify a real-money commitment mechanic that isn't chance-based** — this is the flag for the founder |
| Unrestricted Web Access | No | The only web surfaces are: (1) `WKWebView` loading two fixed, hardcoded URLs (`takeyourtithe.com/terms`, `/privacy`) with no navigation controls or address bar (`Tithe/Views/LegalWebView.swift:1-21`), and (2) `SFSafariViewController` opened to a single constructed Every.org donation URL (`Tithe/Services/DonationService.swift:81-96`, presented at `Tithe/TitheApp.swift:946`, wrapped at `Tithe/Views/SafariView.swift:4,20-21`). Neither is a general-purpose in-app browser | V |
| **User-Generated Content** | **Judgment call, lean No for what ships** | Two UGC-shaped features exist in source (member-authored "shared moments," friend search/invites) but neither has a live call site in the Release Community tab (see §1c). What a member CAN publish to others in the shipped app: nothing found. What ships is read-only editorial content plus a system share sheet (`grep` of `RedesignCommunityTab.swift` finds no invite/friend/post/comment/message surface). **NC on whether Apple's questionnaire should still answer Yes because the code exists in the binary even though no screen reaches it** — flag for the founder | V on what's reachable; NC on the classification implication |
| In-App Purchases | Yes | StoreKit 2, two auto-renewing subscriptions (`Tithe/Services/SubscriptionService.swift:60-61,65`) | V |

---

## 3. Export compliance

**`ITSAppUsesNonExemptEncryption` is present and set to `false`** in the main app's Info.plist:
`Tithe/Info.plist:30-31`. It does not appear in any of the four extension or widget Info.plist
files (`ShieldActionExtension/Info.plist`, `DeviceActivityMonitorExtension/Info.plist`,
`ShieldConfigExtension/Info.plist`, `TitheWidgets/Info.plist` — all read in full, key absent in
each). The watch app target (`TitheWatch`) has no physical Info.plist file at all; its Info.plist
is generated at build time (`GENERATE_INFOPLIST_FILE = YES`,
`Tithe.xcodeproj/project.pbxproj`, the `TitheWatch` Release/Debug configuration blocks) and does
not set the key either. V.

**Encryption the app itself uses, beyond HTTPS and what the OS provides:** `CryptoKit`'s `SHA256`
is used in three places, all standard-protocol hashing, not custom encryption:
- Sign in with Apple's nonce hash, per Apple's own documented flow (`Tithe/Services/AuthService.swift:3,389-417`)
- A cache key hash for locally cached imagery (`Tithe/Services/ImageryService.swift:1,288`)
- A PKCE code-verifier hash for the Google Calendar OAuth flow (`Tithe/Services/GoogleCalendarService.swift:5,195`)

No `CommonCrypto` or raw `SecKey` usage was found anywhere under `Tithe/` (grepped, zero matches
beyond the `SecKey`-free files already listed). All three CryptoKit call sites are hashing
(SHA256), not encryption, and all three are standard, publicly documented protocol steps (Sign in
with Apple's nonce, OAuth PKCE) rather than anything Tithe invented. V on what's in the code.

**What this document cannot settle:** whether the encryption Tithe does use (HTTPS via
`URLSession`/Firebase SDKs, standard TLS) qualifies for any of Apple's exemptions, and what the
correct annual self-classification report answer is, is a legal/export-classification question.
This document states the code facts above; **the final export compliance answer is the founder's
(or counsel's) call, not this document's.**

---

## 4. Shot list for the App Review screen recording

The review-notes draft (`.planning/brand/app-store/2026-09-20-app-review-notes-DRAFT.md`)
recommends attaching a recording because Sign in with Apple is the only auth method and Screen
Time cannot be granted on a simulator. Numbered for the founder to follow on her own phone. Every
quoted string below is copied exactly from the cited file, or from the copy register at
`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv` — nothing is reworded.

1. **Screen Time permission ask, and what declining does.** Show the ask screen: headline "Tithe
   shields through Screen Time.", CTA "Connect Screen Time"
   (`Tithe/Screens/Redesign/PermissionsScreen.swift:845-847`). This step shows no skip control the
   first time — a "Not now" only appears after a denial is recorded
   (`Tithe/Screens/Redesign/PermissionsScreen.swift:52-56`, string
   `CopyBank.Permissions.ScreenTime.deniedNotNow`, `Tithe/Utilities/CopyBank.swift:930`). If you
   decline, show the resulting full-screen notice: headline "Screen Time access was turned off.",
   "Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on.",
   CTA "Open Settings" (`Tithe/Screens/Redesign/GateScreenTimeScreen.swift:112-116`; the gate
   itself is `Tithe/TitheApp.swift:824-826,844`). ~20 seconds.
2. **Sign in.** She performs Sign in with Apple herself — this cannot be scripted or faked
   (`Tithe/Services/AuthService.swift:98,191`). ~15 seconds.
3. **Path chooser.** Screen name is "Choose your path" in comments
   (`Tithe/OnboardingState.swift:84`); the three paths are labeled "Your Future", "A Worthy
   Cause", "Your Wellbeing" (`Tithe/OnboardingState.swift:53-55`), in that fixed order. **DEPENDS:
   SAVINGS-FLAG** — Future only appears if `config/launch.savingsEnabled` is `true` in Firestore;
   on a fresh install it fails closed and only two paths show
   (`Tithe/Services/LaunchConfigService.swift:40,49-53,57-60`). Choose "A Worthy Cause" per the
   review notes' guidance (least setup, no outside account). ~15 seconds.
4. **The paywall, including Terms/Privacy links and Restore purchases.** Show the full screen:
   plan cards (if products loaded), "Restore purchases"
   (`Tithe/Screens/Redesign/PaywallScreen.swift:373`), and the two legal links "Terms of Service"
   / "Privacy Policy" (`Tithe/Screens/Redesign/PaywallScreen.swift:383-384`, opening in-app sheets
   via `Tithe/Screens/Redesign/Integration/RedesignPaywallFlow.swift:81-86`). **DEPENDS:
   ASC-PRODUCTS** — with neither subscription purchasable, the screen shows "The App Store can't
   be reached, so the plans can't load." and "Try again" instead of cards
   (`Tithe/Screens/Redesign/PaywallScreen.swift:271-318`); the legal links still show either way.
   Tap through the trial/subscribe CTA. ~30 seconds.
5. **Start a session.** From Home, tap "Start reclaiming"
   (`Tithe/Utilities/CopyBank.swift:1988`, used at `Tithe/Screens/Redesign/HomeScreen.swift:1086`),
   step through terms, path, review, and commit
   (`Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift:55-80`). With no apps chosen this
   opens the app picker automatically rather than doing nothing
   (`Tithe/Screens/SessionSetupView.swift:163-172,918-925`). ~20 seconds.
6. **The shield on a blocked app.** Open a shielded app. Shield shows "In session"
   (`Tithe/ShieldCopy.swift:36`), one button "Stay focused" (`:215`), no second button
   (`ShieldConfigExtension/ShieldConfigurationProvider.swift:185`, `secondaryButtonLabel: nil`).
   The shield states it is informational only, and that the exit is in the main app (comment,
   `ShieldConfigExtension/ShieldConfigurationProvider.swift:169`). ~10 seconds.
7. **Ending early, and the exit chain.** Return to Tithe, use "End now"
   (`Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:590`). On the Philanthropy path this
   opens Every.org in an in-app Safari view (`Tithe/Services/DonationService.swift:81-96`,
   `Tithe/TitheApp.swift:946`). **Do not complete the gift** — closing Safari without finishing
   records the obligation as outstanding rather than charging a real card
   (`Tithe/Services/SessionService.swift:261-265` refuses a second start while one is outstanding
   — a real risk to demonstrate live; consider narrating this instead of doing it on Fitness,
   where no money is involved). ~20 seconds if narrated only; do not show a completed charge.
8. **Where the obligation shows.** The "outstanding" figure and "Choose how to settle it."
   (`Tithe/Screens/Redesign/ObligationScreens.swift:262,494`) or, for Fitness, the carried-forward
   card on Home (`Tithe/Screens/Redesign/HomeScreen.swift:960-968`,
   `HomeCarriedStandingCard`). ~15 seconds.
9. **Account deletion in Settings.** Profile tab (`Tithe/TitheApp.swift:718`, root is
   `SettingsView()`), scroll to "Delete Account"
   (`Tithe/Screens/SettingsView.swift:420,435`), confirm. If it fails, the app shows "Your account
   was not deleted." with a retry (`Tithe/Screens/SettingsView.swift:446-454`). ~15 seconds.

**Total, if every DEPENDS is resolved and the gift is narrated rather than completed:** roughly
2.5-3 minutes.

**Steps that need something not true today, named:**
- Step 3 (Future path visible) — **DEPENDS: SAVINGS-FLAG**, the launch config flag
- Step 4 (plan cards, not the unreachable-store notice) — **DEPENDS: ASC-PRODUCTS**, both
  subscriptions "Ready to Submit" and attached to this app version
- Step 7 (a real Future/savings early exit, if shown instead of Philanthropy) —
  **DEPENDS: FUNCTIONS-DEPLOY** and **DEPENDS: FD-126** (the `app.takeyourtithe.com` certificate),
  per the review-notes draft's §2 rows 15-16. Not part of this shot list's recommended path, which
  stays on Philanthropy throughout for exactly this reason.
