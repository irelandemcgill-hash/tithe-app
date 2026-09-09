# `setData` claims vs. shipping code — verification memo

**Date:** 2026-09-07
**Verified against:** main checkout `ui-ux-audit-polish` @ `86afcb6` (2026-09-03), sources under `Tithe/` and `backend/` only.
**Claims source:** `.claude/worktrees/redesign/Tithe/Screens/Redesign/SettingsScreens.swift:228-243` (redesign worktree), reproduced from
`scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/_claude_code/screens/10-settings.md` §`setData` lines 65-75.
**Method:** read-only. No file under `Tithe/` or `backend/` was modified; nothing was run.

**Label key** — every statement below is one of:
- **verified-in-code** — cites `file:line` under `Tithe/` or `backend/`
- **asserted-by-others** — comes from a doc, comment, or another agent; quarantined as theirs
- **not-yet-checked** — said out loud, not assumed away

The spec's own acceptance box says it: *"`setData` claims match the shipped storage behaviour"*
(`10-settings.md:104`, **asserted-by-others** — a checklist, not code) and *"every claim must be true of the
shipped app"* (`:74-75`). Two of the four are not.

---

## Summary table

| # | Row | Verdict | Counsel flag |
|---|---|---|---|
| 1 | App usage and shield activity · On device · Never leaves your iPhone | **PARTLY TRUE** | **YES** |
| 2 | Reclaimed time and history · Synced · So your record survives a new phone | **FALSE** | **YES** |
| 3 | Bank connection · Read only · Balances and transfers in, nothing out | **PARTLY TRUE** | **YES** |
| 4 | Health activity · On device · Steps and workouts, read when a Tithe is carried | **PARTLY TRUE** | **YES** (health data) |

All four carry a counsel flag: each is a data-location / retention / third-party statement of exactly
the kind App Review and a privacy policy are held to.

---

## Claim 1 — App usage and shield activity

**Verbatim** (`SettingsScreens.swift:229-230`, redesign worktree):
> label: `"App usage and shield activity"` · value: `"On device"` · note: `"Never leaves your iPhone"`

### What the code does — verified-in-code

**No per-app usage data is collected at all.** There is no `DeviceActivityReport`, no
`totalActivityDuration`, no `DeviceActivityFilter`, and no report extension target anywhere in the
repo (**verified-in-code by exhaustive absence**). What the app holds instead:

| Thing held | Where | Cite |
|---|---|---|
| `FamilyActivitySelection` (opaque Apple app/category tokens — no bundle IDs) | App Group `UserDefaults`, key `tithe.session.blockedAppsData` | `Tithe/AppGroup.swift:198-199`; written `Tithe/Services/SessionService.swift:318`, `Tithe/Screens/Screen8_AppSelection.swift:55`, `Tithe/Screens/SessionSetupView.swift:241`, `Tithe/Screens/AuditDetailView.swift:298` |
| Shield-render counts per app token + display names | App Group `UserDefaults`, `tithe.shield.attemptCounts` / `tithe.shield.attemptNames` | `Tithe/AppGroup.swift:82,85`; written `ShieldConfigExtension/ShieldConfigurationProvider.swift:126-150`; read `Tithe/Services/PatternsEngine.swift:232-259` |
| Active-session app-name list | App Group `UserDefaults`, `tithe.session.activeAppNames` | `Tithe/Services/SessionService.swift:1653-1659` |
| Shield application / clearing | `ManagedSettingsStore(named: .titheSession)` — OS-local | `Tithe/Services/ShieldEnforcementService.swift:45-46, 55`; `DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift:78-81, 90, 106` |
| Shield button taps | nothing persisted, nothing sent | `ShieldActionExtension/ShieldActionExtension.swift:55-71` |

**No app token, app name, or shield-tap event is ever sent off device.** The complete iOS Firestore
write inventory is `Tithe/Services/CommunityService.swift:359` and `:418`,
`Tithe/Services/ConsequenceTelemetry.swift:196` and `:282`,
`Tithe/Services/CommunityFeedService.swift:310`, `Tithe/Services/AuthService.swift:356`,
`Tithe/Services/ActivationMilestones.swift:54` — none carries app or shield payload. Grepping
`backend/` (excluding `node_modules`) for `blockedApps|appNames|familyActivity|screenTime|shield`
returns zero hits.

**But shield-session activity does leave the device, three ways:**

1. **Session start/end events go to Firestore.** `Tithe/Services/CommunityService.swift:350-358`
   writes `users/{uid}/sessionEvents/{UUID}` with `{type: "start"|"end", timestamp,
   sessionStartTimestamp?}`, called from `Tithe/Services/SessionService.swift:360, 432, 497, 587,
   1511, 1639`. A Tithe session *is* the shield being on, so the fact, timing and duration of every
   shielded block are on Tithe's servers. The backend consumes them:
   `backend/functions/index.js:739-800` sets `isInSession`, `lastSessionAt`, and increments
   community counters.
2. **Consequence and onboarding telemetry counters go to Firestore.**
   `Tithe/Services/ConsequenceTelemetry.swift:196-199` increments
   `telemetry_<armed|fired|rearmed|settled|owed>_<method>` on the member's user doc;
   `:282` does the same for onboarding beat reach/dwell. Behavioral, per-member, linked to uid.
   No app names — but this is product-interaction data leaving the phone.
3. **Crashlytics ships enabled in Release, keyed to the member's uid.**
   `Tithe/TitheApp.swift:76-78` disables collection only inside `#if DEBUG`;
   `Tithe/Services/AuthService.swift:62` calls `Crashlytics.crashlytics().setUserID(user?.uid ?? "")`.
   Linked product at `Tithe.xcodeproj/project.pbxproj:2693-2713`.

*(Presence writes at `CommunityService.swift:418` are gated on `communityOptIn`, which defaults
false and is never set in V1 — `CommunityService.swift:401-405`. Not a live leak.)*

### Verdict — **PARTLY TRUE**

True in its strongest and most sensitive half: **app selection and per-app shield data never leave
the iPhone**, and there is no usage tracking at all. False as written for "shield activity," because
session start/end — which is the shield turning on and off — is written to Firestore on every
session, along with per-method consequence counters and uid-linked crash reports.

### Counsel flag — **YES**

A blanket "never leaves your iPhone" over a row explicitly naming *shield activity* is the kind of
absolute a regulator or App Review reads literally. The honest split is two rows: the app selection
(genuinely device-only) and the session record (timestamps synced). Note also
`Tithe/PrivacyInfo.xcprivacy:67-79` declares `NSPrivacyCollectedDataTypeProductInteraction` as
**collected, Linked: true, purpose Analytics** — the app's own privacy manifest contradicts "never
leaves your iPhone" for behavioral data.

---

## Claim 2 — Reclaimed time and history

**Verbatim** (`SettingsScreens.swift:231-232`, redesign worktree):
> label: `"Reclaimed time and history"` · value: `"Synced"` · note: `"So your record survives a new phone"`

### What the code does — verified-in-code

**Session history is device-local. There is no sync and no restore.**

- `Tithe/Services/SessionStore.swift:7` — *"Persists sessions as a JSON-encoded [FocusSession] array
  in App Group UserDefaults."* Written `:126` to `AppGroup.Keys.sessionHistory`, read `:135`.
- Key declared `Tithe/AppGroup.swift:163` (`"tithe.session.history"`).
- A second, local mirror: every terminal phase dual-writes the session into `SchemaV4.FocusSession`
  (`Tithe/TitheApp.swift:872-899`, insert at `:888-889`; model `Tithe/Models/SchemaV4.swift:276-326`).
  That mirror is what the history UI reads (`Tithe/Screens/SessionHistoryView.swift:395-401`) and
  what the ledger reads (`Tithe/Models/LedgerNarrative.swift:904-907`). Still local.
- Reclaimed-hours totals are App Group primitives too: `tithe.ledger.hoursTotal`,
  `tithe.ledger.sessionsCount`, `tithe.ledger.updatedAt` — `Tithe/AppGroup.swift:68-75`.
- The obligation ledger is the same shape: `Tithe/Services/ConsequenceStore.swift:6` — *"Stores
  records as a JSON-encoded array in UserDefaults (App Group by default)."*
- History migrates App Group → **local** SwiftData: `Tithe/Services/SwiftDataMigrationService.swift:52-56, 76-88`.
- **No CloudKit.** The only `ModelConfiguration` call sites are
  `Tithe/Services/ModelContainerLoader.swift:180` (`isStoredInMemoryOnly: true`, tests) and `:204`
  (URL probe). `cloudKitDatabase`, `NSPersistentCloudKit`, `NSUbiquitous` return zero hits repo-wide.
- **Nothing writes history to Firestore.** `Tithe/Services/AuthService.swift:344-346` states and
  enforces the rule: *"users/{uid} carries account identity only — displayName, email, createdAt."*
  The write at `:356` is exactly those three fields, once, guarded by a doc-exists check at `:354`.
- **Nothing reads history back.** The complete Firestore read inventory is
  `Tithe/Services/AuthService.swift:354` (existence check only, result used solely to skip the write
  at `:355`), `Tithe/Services/BankConnectionService.swift:186-192` (relink flags),
  `Tithe/Services/CommunityService.swift:126-143, 147, 167, 213, 431-435`,
  `Tithe/Services/CommunityFeedService.swift:129, 138`, `Tithe/Services/ImageryService.swift:314`.
  None rehydrates sessions, reclaimed hours, or the ledger. On a new device after sign-in,
  `createUserProfile` inserts a **fresh empty** `SchemaV4.UserProfile`
  (`Tithe/Services/AuthService.swift:326-333`) and returns early from the Firestore branch because
  the doc exists (`:355`).
- What *is* on the server is derived, not restorable: `users/{uid}/sessionEvents` holds start/end
  timestamps (`CommunityService.swift:350-358`), which `backend/functions/index.js:739-800` folds
  into `lastSessionAt` and anonymous community shard counters. There is no per-session record a new
  device could read back.
- `users/{uid}/consequences` — the one subcollection that could carry ledger history — **has no iOS
  writer at all** (verified by exhaustive grep). `backend/functions/index.js:895` triggers on it and
  is therefore dormant.

### Verdict — **FALSE**

Reclaimed time and session history are stored only in App Group `UserDefaults` and a local SwiftData
store. On a new phone, signing in restores **nothing** — the member's record does not survive.
"Synced" is wrong and "so your record survives a new phone" is a promise the code does not keep.

### Counsel flag — **YES**

This is not merely inaccurate marketing; it is an inducement a member could rely on before wiping or
replacing a device, and it will be trivially falsified by any reviewer who installs on a second
device. It also sits one row above a **"Delete account"** button, in a screen headed *"What Tithe
holds, and where it sits."*

The failure runs in both directions, which is the part to carry to counsel: history **does not
follow the member to a new phone** (this claim), and it **does survive deleting the account on the
old one** (finding C.1 below — the SwiftData mirror is never deleted). The screen promises
persistence where there is none and implies erasure where there is none.

**Fix is a copy change, not an engineering one:** the honest row is `On device` /
*"Stays on this iPhone"* — or the claim becomes a feature request.

---

## Claim 3 — Bank connection

**Verbatim** (`SettingsScreens.swift:233-234`, redesign worktree):
> label: `"Bank connection"` · value: `"Read only"` · note: `"Balances and transfers in, nothing out"`

### What the code does — verified-in-code

**"Read only" and "nothing out" are true, and structurally so.**

- **No money-movement path exists.** `backend/functions/index.js:358-363`: *"The legacy Plaid-based
  `initiateTransfer` export was removed (2026-05-31), and the Dwolla me-to-me rail that replaced it
  was itself deleted entirely on 2026-08-06 … No transfer callable exists, ever."* The full callable
  list at `index.js:90, 128, 185, 373, 443, 572, 1028, 1090, 1187, 1226, 1269, 1487, 1583, 1611`
  contains no transfer.
- Client side agrees: `Tithe/Services/SavingsConsequenceService.swift:96-108` refuses and records as
  owed; `Tithe/Services/BankConnectionService.swift:412-413` refuses.
- Plaid products requested: `products: ["auth"]`, `required_if_supported_products: ["identity",
  "transactions"]`, `transactions: { days_requested: 30 }` —
  `backend/functions/linkTokenRequest.js:29-37`. All read scopes.
- **"Transfers in" is exact.** `backend/functions/transactionsSync.js:98-101` — *"The filter:
  destination account, money in."* Only credits (`row.amount < 0`) on the member's chosen destination
  account survive the function's scope; the rest *"dies in this scope"* (`:20`).
- Access token never reaches the client: `backend/functions/index.js:399-400`; rules deny all client
  access to `plaidItems` (`backend/firestore.rules:72-74`).

**Two inaccuracies:**

1. **Balances are never read.** There is no `accountsBalanceGet`, `accountsGet`, or `authGet` call
   anywhere — repo-wide grep for `balance` across `Tithe/` and `backend/` returns only unrelated UI
   comments. The `auth` product is requested for account identification, not balance polling. The
   row over-states what Tithe sees.
2. **Identity data is read and is not mentioned.** `backend/functions/index.js:497-499` calls
   `plaidClient.identityMatch` with the member's legal name and email, and **stores the match scores
   in Firestore** at `:529-538` (`plaidItems.identityMatch`, and `users/{uid}.identityVerified` /
   `identityMatchScores`). "Balances and transfers in" does not describe this.
3. Plaid returns **all** transactions in the 30-day window to the Cloud Function before the filter
   runs (`transactionsSync.js:93-101`). Nothing but matched credits is persisted, but a strict reader
   of "transfers in" would say Tithe's server sees more than that, transiently.

### Verdict — **PARTLY TRUE**

"Read only" and "nothing out" — **TRUE**, and load-bearing: no rail exists. "Balances" — **FALSE**,
never read. "Transfers in" — TRUE for what is retained; incomplete in that identity (legal name,
email match scores) is also read and stored, and the raw 30-day transaction window transits Tithe's
server before filtering.

### Counsel flag — **YES**

Third-party sharing plus financial-data scope. Note the shipping app already has founder-authored,
test-pinned consent copy that says this more carefully and does **not** claim balances:
`Tithe/Utilities/CopyBank.swift:1795` *"Tithe gets read-only access to the financial account you
link."*, `:1798` *"We look back 30 days to verify your transfer. We cannot move your money, and we do
not keep your transaction history."*, `:1801` *"Once the transfer is matched, we keep that match and
discard the rest."* Those lines are pinned verbatim by `WitnessConsentCopyTests`
(`CopyBank.swift:1781-1783`). **The `setData` row should defer to them rather than invent a second,
looser description of the same integration.**

---

## Claim 4 — Health activity

**Verbatim** (`SettingsScreens.swift:241-242`, redesign worktree):
> label: `"Health activity"` · value: `"On device"` · note: `"Steps and workouts, read when a\nTithe is carried"`

### What the code does — verified-in-code

**Read scope — four types, not two.** `Tithe/Services/HealthKitService.swift:149-154`:
`activeEnergyBurned`, `stepCount`, `appleExerciseTime`, `workoutType`.
`:225` — `requestAuthorization(toShare: [], read: readTypes)`: **read-only, nothing written back**.

**Values stay on device.** `stepsToday` / `exerciseMinutesToday` / `activeCaloriesToday` have no
reader outside `HealthKitService.swift` that forwards them anywhere (verified by exhaustive grep).
Derived progress is written to App Group `UserDefaults` for the shield extension
(`Tithe/Services/FitnessConsequenceService.swift:184, 190`) — still on device. No Firestore write and
no callable carries a health value.

**"Read when a Tithe is carried" — mostly, with one exception.** Read sites:
- `Tithe/Services/FitnessConsequenceService.swift:179` — polling during an active earn-back. Carried.
- `Tithe/Services/SessionService.swift:1121` — the fitness exit decision. Carried.
- `Tithe/Screens/Home/HomeView.swift:1038-1044` — guarded on `storedDebt != nil`, i.e. only when a
  fitness debt is standing. Carried.
- **`Tithe/Services/HealthKitService.swift:238`** — `if verified { await refreshAll() }`, inside
  `requestAuthorization()`, which runs at **onboarding**
  (`Tithe/Screens/Screen10_HealthKitPriming.swift:64`,
  `Tithe/Screens/PermissionsSequenceView.swift:813`). This read happens the moment permission is
  granted, before any Tithe exists. Also the read-access probe at `:277-282`.

**The app's own privacy manifest says the opposite of "On device."**
`Tithe/PrivacyInfo.xcprivacy:92-103` declares `NSPrivacyCollectedDataTypeFitness` with
`NSPrivacyCollectedDataTypeLinked: true`. Under Apple's definition, "collected" means transmitted off
device and linked to the member's identity. The code shows no such transmission — so either the
manifest over-declares, or a transmission path exists that this review did not find.
**not-yet-checked:** whether uid-linked Crashlytics payloads could carry fitness values in a crash
report; that is the only remaining candidate I did not chase to ground.

### Verdict — **PARTLY TRUE**

"On device" and "read-only" — **TRUE in code**: nothing is written back to HealthKit, and no health
value is transmitted. "Steps and workouts" — **incomplete**: active energy burned and Apple exercise
time are also read. "Read when a Tithe is carried" — **PARTLY TRUE**: three of the four read sites
are gated on a carried obligation; the fourth fires once at onboarding when permission is granted.

### Counsel flag — **YES — health data, the highest-sensitivity category on this screen**

Two specific items:
1. **The privacy manifest contradicts the screen.** `PrivacyInfo.xcprivacy:92-103` declares Fitness
   *collected and linked*; the row says *On device*. App Review reads the manifest. One of the two is
   wrong and it must be settled before submission — **this is the single most likely App Review
   collision on this screen.**
2. The shipping app already tells the member a narrower, more accurate version:
   `Tithe/Screens/Screen10_HealthKitPriming.swift:54-56` — *"What it reads: Your steps and active
   minutes from Apple Health. Read-only."* / *"What it can't: Write anything back, or see any other
   health data."* Note that copy names **active minutes** where the redesign names **workouts**, and
   neither names active energy. Three surfaces, three different lists, one `readTypes` set.

---

## Additional findings on the same screen

### A. "Export everything" has no implementation — **verified-in-code (by absence)**

The `setData` primary CTA is `"Export everything"` (`SettingsScreens.swift:190`; spec
`10-settings.md:72`). There is **no data-export feature in the shipping app**: grep for
`DataExport`, `exportData`, `exportAll`, `export everything` returns nothing, and the only
`ShareLink` / `UIActivityViewController` uses are community quote-sharing and invite links
(`Tithe/Screens/Community/CommunityFeedView.swift:388, 438`,
`Tithe/Screens/Community/InviteLinkView.swift:207-214`,
`Tithe/Screens/Community/CommunityPieceReaderView.swift:93`,
`Tithe/Screens/Community/FriendsListView.swift:14`).

**Counsel flag — YES.** A visible "Export everything" control that does nothing is worse than no
control: data portability is a GDPR/CCPA-adjacent representation. Either build it or cut the CTA
before this screen ships. *(The redesign file is a fixture — `SettingsDeleteScreen`'s own header at
`SettingsScreens.swift:310` says "nothing here deletes anything" — so this is a shipping-readiness
flag, not a bug in the redesign.)*

### B. The shipping app has no "Your data" screen at all

`Tithe/Screens/SettingsView.swift` has a Privacy Policy link (`:1257-1258` →
`Tithe/Views/PrivacyPolicyView.swift`, which is a web view onto
`https://takeyourtithe.com/privacy`, `:10`) and a delete-account flow (`:425-446`). There is no
storage-transparency surface today. `setData` would be the **first** place the app makes these four
statements in its own voice — which is precisely why each one has to hold.

### C. Adjacent contradiction: `setDelete` vs. shipping delete copy

Not one of the four claims, but on the same node's secondary path. The redesign's `setDelete` sub
reads *"Your record, your schedule and your linked accounts are removed. Open Tithes are not
cancelled by deleting."* (`SettingsScreens.swift:375-376`). The **shipping** dialog says *"This will
permanently delete your account, bank connections, session history, and all associated data."*
(`Tithe/Screens/SettingsView.swift:446`). Two different promises about the same button.

What deletion actually does — **verified-in-code**:
- Server (`backend/functions/index.js:1269-1437`): Plaid `itemRemove` per stored item (`:1284`);
  deletes subcollections `plaidItems, transfers, sessionEvents, connections, consequences, consents,
  integrations, counters, presence` (`:1310-1314`); reciprocal connections on friends' docs
  (`:1386-1394`); invite tokens (`:1399-1407`); `transferLookup` orphans (`:1413-1421`); the user doc
  (`:1426`); the Firebase Auth account (`:1432`). ACH retention hold exists but is **off**
  (`ACH_RETENTION_HOLD = false`, `:1325`).
- Client (`Tithe/Services/AuthService.swift:250-278`): deletes local SwiftData `UserProfile`,
  Keychain bank data (`Self.purgeLocalBankData()`), imagery cache. Then
  `Tithe/Screens/SettingsView.swift:437` calls `onboardingState.reset()`, whose last statement is
  `AppGroupPurge.everything()` (`Tithe/OnboardingState.swift:604`) — a live prefix sweep of every
  `tithe.` key, which is what removes session history, the ledger, shield attempt counts, and the app
  selection.
**Deletion gaps — verified-in-code, and they matter for this screen:**

1. **The SwiftData session-history mirror survives account deletion.**
   `Tithe/Services/AuthService.swift:260-264` deletes only `SchemaV4.UserProfile`. Every
   `context.delete(` call site in the app is: that one line, user-initiated habit/schedule deletes
   (`Tithe/Screens/Habits/AddHabitSheet.swift:130, 237`, `HabitsView.swift:252`,
   `DashboardHabitCard.swift:98`, `Tithe/Screens/Schedules/ScheduleListView.swift:136`), and an audit
   rollback (`Tithe/Services/AuditService.swift:323`). `SchemaV4.FocusSession`, `FocusSchedule`,
   `AlgorithmAudit`, `AuditResponse`, `AuditCommitment` rows (`Tithe/Models/SchemaV4.swift:49, 170,
   201, 226, 249, 276`) are never deleted, and `AppGroupPurge` sweeps `UserDefaults` keys only
   (`Tithe/Services/AppGroupPurge.swift:38-40, 79-81`), not the store file. **The exact table
   `SessionHistoryView` renders (`Tithe/Screens/SessionHistoryView.swift:395-401`) outlives the
   account** — directly contradicting `Tithe/Screens/SettingsView.swift:446` ("session history … all
   associated data") and `AppGroupPurge.swift:6-8`'s founder ruling ("nothing survives account
   deletion").
2. **`UserDefaults.standard` member data escapes the sweep.** `AppGroupPurge` filters on the `tithe.`
   prefix over the App Group suite (`AppGroupPurge.swift:30, 39, 76`).
   `Tithe/Services/ActivationMilestones.swift:38-41` writes `milestone.*` keys to
   `UserDefaults.standard` — no `tithe.` prefix, so the filter cannot match them. The member-typed
   commitment text (`tithe.commitment.text` / `tithe.commitment.acceptedAt`,
   `Tithe/Screens/Screen9B_LinkAccounts.swift:481-482`) also lives in `.standard` and is removed only
   on the revoke-bank path (`Tithe/Screens/SettingsView.swift:785-786`), not on deletion.
   *not-yet-checked:* whether a suite `UserDefaults` search list incidentally surfaces `.standard`
   `tithe.`-prefixed keys to the sweep. The `milestone.*` keys are excluded either way.
3. **An active StoreKit subscription keeps billing.** No deletion path touches StoreKit;
   `Tithe/Screens/SettingsView.swift:495-498` only opens the App Store manage page.
4. **Open obligations are erased, not settled.** The ledger blob `tithe.consequence.records`
   (`Tithe/Services/ConsequenceStore.swift:14`) is wiped by the sweep; server `transfers` / `consents`
   are deleted outright (`backend/functions/index.js:1310-1314`). Nothing checks
   `outstandingTotal()` before deleting, and there is no owed gate on the delete button
   (`Tithe/Screens/SettingsView.swift:405-447`). The redesign's *"Open Tithes are not cancelled by
   deleting"* is therefore true only in the sense that the record of them is destroyed on both sides
   — worth counsel's eye alongside the retention question.

### D. Crashlytics is not disclosed on this screen

`Tithe/TitheApp.swift:76-78` leaves Crashlytics collection **on in Release**, and
`Tithe/Services/AuthService.swift:62` links crash reports to the member's uid. `setData` claims to be
"what Tithe holds, and where it sits" and does not mention a third-party crash reporter. The privacy
manifest does declare it (`PrivacyInfo.xcprivacy:55-66`, `CrashData`, Linked: false).

---

## What I could not determine

1. **Whether the published privacy policy contradicts any of the four claims.** `PrivacyPolicyView`
   is a web view onto `https://takeyourtithe.com/privacy`
   (`Tithe/Views/PrivacyPolicyView.swift:10`) — the text is not in this repo and I did not fetch it.
   **What would settle it:** read the live page (or the current draft counsel is reviewing) against
   these four rows, particularly retention of session history and the Fitness declaration.
2. **Whether `NSPrivacyCollectedDataTypeFitness` (Linked: true) is an over-declaration or evidence of
   a transmission path I missed.** I found no code that sends a health value off device.
   **What would settle it:** whoever authored the manifest saying why Fitness was declared collected;
   failing that, a network capture during a fitness earn-back session, plus an audit of what
   Crashlytics custom keys/logs may carry.
3. **Whether the App Group sweep incidentally reaches `tithe.`-prefixed `UserDefaults.standard`
   keys** (item C.2). A suite's search list can surface app-domain keys, which source alone does not
   settle. **What would settle it:** run `AppGroupPurge.everything()` against a seeded store and
   enumerate what remains. *(The `milestone.*` keys are unprefixed and escape regardless — that part
   is verified.)*
4. **Whether `ShieldActionExtension` needs a privacy manifest.** It reads and writes App Group
   `UserDefaults` (`ShieldActionExtension/ShieldActionExtension.swift:21`) but ships no
   `PrivacyInfo.xcprivacy`, where the other two extensions declare `CA92.1` for the same access.
   **What would settle it:** Apple's manifest requirement for app extensions that access required-
   reason APIs — a submission-time question, not a code question.

---

## Recommendation, in one line each

- **Claim 1** — split the row, or narrow the note to the app selection. "Never leaves your iPhone" cannot cover session timestamps.
- **Claim 2** — change to `On device` / *"Stays on this iPhone"*. As written it is false and member-relied-upon.
- **Claim 3** — drop "Balances"; defer to `CopyBank.WitnessConsent` (`CopyBank.swift:1795-1801`), which is already founder-authored and test-pinned.
- **Claim 4** — reconcile with `PrivacyInfo.xcprivacy:92-103` before anything else; then align the read-scope list across `setData`, `Screen10_HealthKitPriming`, and `readTypes`.
- **"Export everything"** — build it or cut it before ship.

*This memo is working material. Nothing in `Tithe/` or `backend/` was changed, and nothing was committed.*
