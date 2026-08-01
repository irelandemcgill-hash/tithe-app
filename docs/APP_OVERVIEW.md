# Tithe — Application Overview

**Purpose of this document:** get an engineer with zero prior context productive in this
codebase in minutes. Every claim below was verified against source on **2026-07-31**
(`git` HEAD `94e4d6d`). Where a claim could not be verified from source alone, it says so.

**Precedence:** `/TITHE.md` at the repo root is the canonical product definition. This
document is the engineering companion — it explains structure, sequencing, and rationale.
Where either disagrees with the code, **the code is the fact and the document is the bug.**

> ⚠️ **Navigation trap:** `Tithe/RedesignRootTabView.swift` contains a second, complete
> 5-tab `TabView` and reads like the source of truth. It has **zero instantiations
> repo-wide** and is never constructed at runtime; its own header comment is stale too.
> The live root is Gate 4 of the boot chain at `Tithe/TitheApp.swift:374-433`. `/TITHE.md`
> cited the dead file until 2026-07-31 and now points at the live one.

---

## 1. What the app does

Tithe is an iPhone focus app in which breaking your own commitment costs you real money —
but the money never goes to Tithe.

A member selects a set of apps, a block of time, and a dollar rate. For the duration of the
block those apps are shielded at the OS level through Apple's Family Controls framework.
If the member sees the block through, nothing happens. If they break it early, the rate they
set moves to a destination **they chose in advance**: their own savings account, a charity
they picked, or — on the fitness path — it is worked off through physical movement rather
than paid at all.

The load-bearing decision is that second half. Every comparable commitment device either
forfeits the stake to the company or donates it to something the user actively dislikes
(an "anti-charity"). Tithe does neither. **It never takes custody of the money and takes no
cut of it.** Revenue is the subscription, only: `$9.99/month` or `$79.99/year` after a
14-day free trial (`Tithe/Services/SubscriptionService.swift:60-65,81-82`).

The audience is people who already know their attention is being taken and want a
consequence with enough weight to change behavior without being punitive. The product's
voice reflects that — it is deliberately unsentimental, never gamified. There is no streak
counter in any form; that is a settled product decision, not an omission.

---

## 2. How it's supposed to function

### Platform shape

SwiftUI, iOS 17+, iPhone-only, portrait. The Xcode project builds **six** targets:

| Target | Role |
|---|---|
| `Tithe` | The app (168 Swift files, ~37.9k LOC) |
| `DeviceActivityMonitorExtension` | Applies/clears shields on schedule boundaries |
| `ShieldConfigExtension` | Renders the shield overlay a blocked app shows |
| `ShieldActionExtension` | Handles taps on that overlay |
| `TitheWidgets` | Live Activity + Dynamic Island + a ledger widget |
| `TitheWatch` | watchOS companion (start/observe only — never adjudicates money) |

Extensions run in separate processes. They cannot open the app's SwiftData store, so all
cross-process state moves through a shared **App Group UserDefaults** suite,
`group.com.takeyourtithe.tithe` (`Tithe/AppGroup.swift:12`). That constraint explains most
of the persistence design in §4.

### Backend

Firebase: Auth (Sign in with Apple only), Firestore, and 23 Cloud Functions in
`backend/functions/index.js` (2,556 LOC; 4,590 LOC backend-wide excluding `node_modules`).
Firestore holds community/social state and analytics mirrors — **never** the source of truth
for money or session logic, both of which are local-first.

### The three consequence rails

| Rail | Method | Mechanism | Status |
|---|---|---|---|
| Savings | `.future` | Dwolla me-to-me ACH, funded via Plaid processor tokens | **Dark** |
| Charity | `.cause` | Every.org hosted web checkout via `SFSafariViewController` | **Live** |
| Fitness | `.wellbeing` | HealthKit goal + Family Controls; no money moves | **Live** |

**Savings is dark for two independent reasons**, and both must be fixed to revive it:

1. A server kill-switch that **fails closed**. `isSavingsEnabled()`
   (`backend/functions/index.js:48-67`) returns `true` only if Firestore
   `config/launch.savingsEnabled === true`; a missing doc, missing field, or read error all
   return `false`. Enforced in `createDwollaCustomer` (:452), `createDwollaFundingSource`
   (:565), and `initiateDwollaTransfer` (:678). Mirrored client-side by
   `LaunchConfigService` (`Tithe/Services/LaunchConfigService.swift:21,44-60`), which
   `Screen6_Redirect.swift:32` uses to filter the savings card out of the method picker.
2. **The rail is structurally broken even if the flag is flipped.**
   `BankConnectionService.createDwollaCustomer` (`Tithe/Services/BankConnectionService.swift:393-444`)
   — the function that creates the *verified* Dwolla customer me-to-me ACH requires — has
   **zero call sites in the app**. Its intended caller was a KYC screen that no longer
   exists. Without a `dwollaCustomerUrl` on the user doc, `createDwollaFundingSource`
   returns `dwollaCustomerNotFound` (`index.js:576-578`) for every user, so account linking
   fails on the first attempt. **Flipping the flag alone will not restore savings.**

### Authentication and entitlement

Sign in with Apple → Firebase Auth (`Tithe/Services/AuthService.swift:74-193`), deferred
until screen 12 of onboarding, immediately before the money setup. StoreKit 2 drives
subscription state; `SubscriptionService.refreshSubscriptionStatus()`
(`SubscriptionService.swift:331-409`) is the only writer of `isSubscribed`, `isInTrial`,
`trialExpired`, and `hasResolvedEntitlements`.

### Boot gate chain

`TitheApp.body` (`Tithe/TitheApp.swift:323-738`) is an ordered `if/else if`; first match wins.

| Gate | Condition | Shows |
|---|---|---|
| 0 | `storeOutcome == .ephemeral` (:326) | `StoreUnavailableView` |
| 1 | `!onboardingState.isOnboardingComplete` (:334) | `OnboardingContainerView` |
| 2 | `authService.currentUser == nil` (:347) | `SignInView` |
| 3 | `hasResolvedEntitlements && !isSubscribed && phase == .idle` (:351) | `PaywallView` |
| 4 | else (:372) | 5-tab `TabView` |

Ordering rationale is in §4.

---

## 3. Where everything lives

Grouped by responsibility. Paths relative to repo root.

### Root

```
TITHE.md                     Canonical product definition (code-derived, file-cited)
CLAUDE.md                    Agent instructions; opens with the sourcing rule
Tithe.xcodeproj/             6 targets
Tithe-SK.storekit            Local StoreKit test configuration
docs/                        This file, plus PDFs and market/investor docs
.planning/                   43 working docs + .planning/archive/ (superseded)
backend/                     Firebase project
```

**Cruft — not part of any build, safe to ignore:** `Tithe 2026-06-11 10-05-43/` (15 MB
stale backup, **zero references in `project.pbxproj`**), `build/` (2.8 GB artifacts),
`Archives/` (618 MB). `mockups/`, `CEO/`, `substack-drafts/` are non-code assets.

### App entry and global state — `Tithe/*.swift` (6 files)

| File | Purpose |
|---|---|
| `TitheApp.swift` | `@main`. Service construction + injection in `init()`, the 5-gate chain, all `fullScreenCover` overlays, scene-phase handlers, deep-link routing |
| `OnboardingState.swift` | `ObservableObject` for the whole onboarding flow. **Also defines `TitheMethod` (:38) and `DestinationType`** — not in `Models/` |
| `OnboardingContainerView.swift` | Maps `OnboardingScreen` → screen view |
| `AppGroup.swift` | Every cross-process key, as typed constants. The shared-state contract |
| `RedesignRootTabView.swift` | **DEAD** — zero instantiations repo-wide. Its own header is also factually stale about the live app |
| `Theme.swift` | `Color(hex:)` + one legacy button. Not the real token source |

### Session lifecycle and enforcement

| File | Purpose |
|---|---|
| `Services/SessionService.swift` | **The core state machine** (972 lines). Every phase transition |
| `Models/SessionPhase.swift` | 11-case phase enum + `isActive`/`isTerminal` |
| `Services/ShieldEnforcementService.swift` | `ManagedSettingsStore` + `DeviceActivityCenter` wrapper |
| `Services/FocusAuthorizationService.swift` | Family Controls authorization + the strike counter |
| `Services/SessionLiveActivityController.swift` | ActivityKit + ledger-widget snapshot writes |
| `Services/WatchSessionBridge.swift` | Phone→watch mirror via WatchConnectivity |
| `Views/ActiveSessionView.swift` | The running-session screen; owns the only early-exit entry point |

### Consequences and money

| File | Purpose |
|---|---|
| `Services/ConsequenceService.swift` | Dispatch + `ConsequencePhase` machine. Charity timeout/recovery |
| `Services/DonationService.swift` | Every.org URL construction; `DonationStore` lives here too |
| `Services/SavingsConsequenceService.swift` | Calls the Dwolla transfer callable |
| `Services/FitnessConsequenceService.swift` | 30s HealthKit poll; clears shields on goal met/expiry |
| `Services/SettlementService.swift` | Settles previously-`.owed` obligations |
| `Services/BankConnectionService.swift` | Plaid Link + Dwolla funding sources |
| `Services/SubscriptionService.swift` | StoreKit 2 |
| `Models/ConsequenceRecord.swift` | The money record + `FitnessGoal`/`CompoundFitnessGoal` |
| `Models/FitnessDebt.swift` | Carry-forward debt math; `carryForwardDays = 2` (:33) |
| `Views/ExitConfirmView.swift` | The money gate — point of no return |
| `Views/FitnessExitDecisionView.swift` | Fitness three-way choice |
| `Views/ConsequenceConfirmationView.swift` | Post-consequence confirmation |

### Persistence

| File | Purpose |
|---|---|
| `Models/SchemaV1–V4.swift` + `TitheMigrationPlan.swift` | SwiftData versioned schemas; all stages lightweight |
| `Services/ModelContainerLoader.swift` | The store-open recovery ladder |
| `Services/SwiftDataMigrationService.swift` | Two one-time sentinel-guarded backfills |
| `Services/SessionStore.swift` | **Canonical** session history (App Group JSON) |
| `Services/ConsequenceStore.swift` | **Canonical** money ledger (App Group JSON) |
| `Services/OnboardingStore.swift` | Onboarding scalars + `TitheAmountPolicy`/`FitnessGoalPolicy` |
| `Services/LinkedAccountStore.swift`, `KeychainService.swift` | Bank accounts (Keychain only) |
| `Services/PresetStore.swift`, `SessionPreferencesStore.swift`, `GoalStore.swift` | Smaller stores |

### Surfaces (post-onboarding)

| Tab | Root view | File |
|---|---|---|
| Dashboard | `DashboardView` | `Screens/DashboardView.swift` (1,528 lines) |
| Schedule | `ScheduleMonthView` | `Screens/Schedules/` (6 files) |
| Clarity | `ClarityHomeView` | **`Screens/AuditHistoryView.swift:160-222`** — not its own file |
| Community | `CommunityFeedView` | `Screens/Community/` (7 files) |
| Profile | `SettingsView` | `Screens/SettingsView.swift` (1,224 lines) |

Onboarding screens are `Screens/Screen1_*` … `Screen14_*` plus `AuditFlowView.swift`.
`Screens/Habits/` (4), `Screens/Quiz/` (6, isolated from `OnboardingState`),
`Screens/Paywall/` (3), `Screens/Auth/` (1).

### Design and copy

| Path | Purpose |
|---|---|
| `Design/AppDesignSystem.swift` | **Current** tokens: `AppColor`, `AppFont`, `Space`, `Radius`, `AppMotion`. Light-only by decision |
| `Design/TitheDesignSystem.swift` | Older adaptive system: `TitheColors`, `TitheTypography`, `TitheSpacing`, `TitheAnimation`, `TitheHaptics`, `TitheAccessibility` |
| `Design/FocusHome.swift` | Third, narrower layer for the Dashboard hero |
| `Components/AppControls.swift` | The UI kit: pills, `PageHeader`, `SlideToAct`, `SilverCard` |
| `Utilities/CopyBank.swift` | Centralized strings (1,063 lines) |

> **Three token systems coexist**, and `DashboardView.swift` mixes all three in one file.
> `TitheTypography`'s doc comment (`TitheDesignSystem.swift:274-293`) describes a
> Figtree + Inter pairing, but **every token resolves to Neue Haas Display** — a repo-wide
> grep for `Font.custom("Figtree"` / `Font.custom("Inter"` returns zero hits. Nine bundled
> font files in `Tithe/Fonts/` are dead weight.

> **CopyBank adoption is partial and uneven.** `DashboardView.swift` references it for
> **0%** of its render calls; `SettingsView.swift` ~27%, with 0 of 11 button labels.
> `Screens/` holds 175 raw `Text(` literals. Some of this is deliberate (structural strings
> stay inline by policy) but some is drift — `DashboardView.swift:1454` hand-copies
> `CopyBank.dashboardGreetings[1]` verbatim instead of referencing it.

### Backend — `backend/`

`functions/index.js` (23 exported functions), `firestore.rules` (191 lines),
`functions/__tests__/` (3 Jest specs). `e2e-money-path.js` and `test-pipeline.js` are
**manual** sandbox scripts — `jest.config.js:14` scopes `testMatch` to `__tests__/`, so
`npm test` never runs them.

> **Backend test coverage is thin.** Only `initiateDwollaTransfer`, `rollupStats`/
> `onSessionEvent`, and `disconnectGoogleCalendar` have specs. Untested:
> `createDwollaCustomer`, `createDwollaFundingSource`, `getDwollaTransferStatus`,
> `plaidWebhook`, `dwollaWebhook`, `deleteAccount`, `recordConsent`,
> `revokeBankAuthorization`, `connectGoogleCalendar`, `verifyAccountOwnership`, invites.
> iOS-side money coverage is much stronger (~2,158 lines across 9 test files).

---

## 4. Why the implementation works the way it does

### The gate chain is ordered by irreversibility, not by frequency

Gate 0 (store unavailable) sits ahead of onboarding, auth, and the paywall because Tithe is
a money app. A session run against a store that cannot record it **can still fire a real
consequence** — the member would be charged with no local record. There is no correct
degraded mode, so the app blocks entirely (`TitheApp.swift:47-49,326`).

Gate 3's `hasResolvedEntitlements` conjunct exists because `isSubscribed` is `false` both
for a non-subscriber *and* for a subscriber whose StoreKit check hasn't returned yet. The
gate fails **closed** (no entitlement ⇒ paywall), which is only safe once the question has
actually been asked. `setup()` awaits a network product fetch *before* the entitlement check
(`SubscriptionService.swift:141-145`), so the unresolved window is as long as the App Store
takes — without the flag, every paying subscriber would hit a hard paywall on cold launch.
The flag is set **last and unconditionally** in `refreshSubscriptionStatus()` (:399): "we
looked" is true even when the answer is "no entitlement," which is exactly the case the gate
must act on.

Gate 3 also requires `sessionService.phase == .idle`, so the paywall can never interrupt a
running session — a member mid-focus with shields up must not be ejected into a purchase
screen.

### App Group UserDefaults is canonical for sessions and money, not SwiftData

Three extension processes need session state, and none can open a SwiftData store. So
`SessionStore` and `ConsequenceStore` persist JSON arrays into the shared suite, and
SwiftData holds a **best-effort mirror** of `FocusSession` only (`TitheApp.swift:721-724`
logs that the mirror "may lag"). `ConsequenceRecord` — the money ledger — has no SwiftData
model at all.

The cost is real and worth knowing: both stores fully decode and re-encode their entire
history on every read and write, with no pagination or cap. Long-lived installs grow one
ever-larger blob per key in `UserDefaults`, which Apple documents as unsuitable for large
data.

`SessionStore` and `ConsequenceStore` both carry a `loadFailed` guard: if the persisted blob
exists but fails to decode, `save()` **refuses to write**. Without it, one corrupt read
would let an empty in-memory array overwrite real history — silent, total data loss on a
money ledger.

`LinkedAccountStore.load()` runs a four-step migration ladder (keyed Keychain → legacy
Keychain → App Group prefixed → App Group bare) and **verifies the new location reads back
before deleting the old one** at every step. Bank account data has no other copy.

`OnboardingStore` clamps `titheAmount` and the fitness benchmarks on **both save and load**
(`OnboardingStore.swift:62-64`). Clamping only on save would let a value persisted under an
older policy band ride forward and be displayed or dispatched out of range.

### Shields are applied twice, deliberately

`startSession` calls `shieldService.applyShields()` directly from the app
(`SessionService.swift:222`) *and* `startMonitoring()` (:252) so the DeviceActivity extension
applies them again on `intervalDidStart`. The direct call means shields are up the instant
the session starts rather than whenever the system schedules the extension; the extension
call means they survive the app being killed.

The extension guards against stomping: `intervalDidStart` returns early if a session is
already active (`DeviceActivityMonitorExtension.swift:46`), and `intervalDidEnd` only clears
if `shieldOwnerActivity` matches itself (:73-76), so an unrelated schedule window ending
cannot tear down a live session's shields.

Session start is also **ordered to fail safely**: the `FamilyActivitySelection` encode
happens first, and on failure the function returns `false` **before** touching shields or
phase (`SessionService.swift:213-219`). No partial state is ever left behind.

### Reaching `.earlyExit` does not mean a consequence fired

This is the single most important non-obvious fact in the codebase. Five code paths set
`phase = .earlyExit`; only **two** dispatch a consequence:

| Site | Consequence? |
|---|---|
| `confirmTitheAndExit()` — dispatch at `SessionService.swift:424`, phase at :445 | **Yes** |
| `chooseFitnessCharity()` — dispatch at :576, phase at :586 | **Yes** |
| `chooseFitnessDebt()` — phase at :641 | No — writes a `.pending` record + `FitnessDebt` directly to `ConsequenceStore`, bypassing `ConsequenceService` |
| `reapplyShields()` double-failure — phase at :543 | **No, by design** |
| `chooseFitnessEarnBack()` guard-fail — phase at :672 | **No** |

Never infer "money moved" from the phase. Check the dispatch site.

The `reapplyShields()` case encodes a product principle in code: if shields cannot be
restored — retried once, because a transient App Group read is worth a second attempt
(:522-526) — the session ends with **no charge at all** (:530-539). Tithe does not hold a
member to a stake for a session it failed to protect. It sets
`AppGroup.Keys.shieldRestoreFailed` so the app can explain itself on the next phase change
(`TitheApp.swift:623-637`).

The `chooseFitnessEarnBack()` guard exists so a member is never locked behind a target the
app cannot compute (:668-669) — an unmeetable goal would mean permanently shielded apps.

### Session records are deferred, not written, at the decision point

`confirmEarlyExit()` builds the `FocusSession` but holds it in `deferredEarlyExitSession` /
`deferredFitnessSession` rather than persisting it (`SessionService.swift:348-384`). If the
member backs out via "Keep going," `reapplyShields()` discards both. Writing at the decision
point would record a broken session that never actually broke.

### Consequence dispatch is fire-and-forget, and the UI knows it

Both dispatch sites wrap the call in `Task { await consequenceService.trigger(...) }` and
transition phase **synchronously immediately after creating the task**. The receipt
presents before the transfer or donation has necessarily completed. This is why
`ConsequencePhase` has its own machine (`idle → executing → awaitingDonation /
confirmingSavings → confirmed(outcome)`) independent of `SessionPhase` — the session is over
while the consequence is still resolving.

Charity resolution is bounded by `donationTimeoutInterval = 300`
(`ConsequenceService.swift:71`). The in-process timer alone is insufficient — the app can be
killed inside Safari — so `awaitingDonationSince`/`awaitingDonationAmount` persist to the App
Group and `recoverFromStaleAwaitingDonation()` (:466-505) reconciles on the next foreground.
Past five minutes with no callback, the record resolves `.owed` rather than being silently
lost.

`checkPendingTransfers()` will revert a previously-settled savings record back to `.owed` if
Dwolla later reports `failed`/`cancelled` (:312-323). The comment states the principle
directly: if the money didn't move, the price isn't real.

`ConsequenceService` refuses to dispatch a savings debit when the POA authorization text is
missing or blank (:235-250) — a compliance guard placed at dispatch rather than at link
time, so a member who skipped the consent screen cannot be debited later.

### `SessionPhase.didSet` is the single synchronization seam

Every transition funnels through `syncPlatformSurfaces(oldPhase:)`
(`SessionService.swift:40-48, 931-961`), which drives the Live Activity, the Watch mirror,
and the ledger widget refresh. Any new phase automatically propagates to all three; no call
site has to remember to update them.

### Strikes and session state are deliberately decoupled — with a consequence

`FocusAuthorizationService.checkAuthorization(isApproved:)` increments a strike only when
authorization is lost **while a session is active** (`:118-121`); losing it while idle is
ignored. Three strikes sets `isMembershipRevoked`, which opens an undismissable modal
(`TitheApp.swift:459-465`).

**Verified: `SessionService` never reacts to authorization loss.** A grep for
`FocusAuthorization|focusAuth|Authorization` across `SessionService.swift` returns zero
matches. The two services are sibling, independent calls inside the same scene-phase handler
(`TitheApp.swift:655-657`). So revoking permission mid-session drops the shields, the
session keeps running, and **no consequence fires** — the modal covers Tithe's own UI while
the member uses the apps they wanted. The strike system does not close the bypass it appears
to address. Flagging as current behavior, not a recommendation.

The blocking modal is also gated on `!isAuthorized` alone, so it appears at strike 1. The
only thing three strikes adds is one extra red line of copy
(`ReAuthorizationModalView.swift:47-53`).

### The double-M key typo must never be corrected

`AppGroup.Keys.titheMethod` has the literal string value `"tithe.session.titheMMethod"`
(`AppGroup.swift:220-225`). It is mirrored **by hand** in
`ShieldConfigExtension/ShieldConfigurationProvider.swift:31`. Correcting it in one place and
not the other silently breaks fitness-vs-money shield rendering for every existing install;
correcting it in both orphans the value on every device that already has one. Extensions do
not import `AppGroup.Keys` — each hardcodes its own raw strings, so there is **no compiler
check on any cross-process key name.**

### Fitness carry-forward derives from one constant

`FitnessDebt.carryForwardDays = 2` (`Models/FitnessDebt.swift:33`) sets both the debt window
and the daily bar, since `elevatedDailyGoal = originalGoal + deficit / carryForwardDays`.
Fewer days means a *harder day*, not just a shorter run. Both the model and
`FitnessExitDecisionView`'s preview math read the same constant, and the member-facing
sentence interpolates it — the number shown and the number enforced cannot drift.

---

## 5. Interactive workflow, start to finish

### A. First launch

1. **`TitheApp.init()`** (`TitheApp.swift:62`) — `FirebaseApp.configure()`, register opt-out
   defaults, then `ModelContainerLoader.load()` (:85).
2. **Store open** (`Services/ModelContainerLoader.swift:114-167`) — attempt 1 opens SwiftData
   with `TitheMigrationPlan`. On throw: log to Crashlytics, **quarantine** the store by
   *renaming* (never deleting) it plus its `-shm`/`-wal` sidecars, then retry into a fresh
   store → `.recoveredFresh`. If that fails too → in-memory `.ephemeral`. Only if even that
   fails does it `fatalError` — there is no mode below "nothing persists."
3. **Services constructed and cross-wired** (`TitheApp.swift:89-200`) — one shared
   `ConsequenceStore` is injected into all three consequence-writing services so a future
   cache or lock protects every writer.
4. **Gate evaluation** — `.ephemeral` → `StoreUnavailableView` and stop. Otherwise Gate 1
   fires: `!isOnboardingComplete` → `OnboardingContainerView`.

### B. Onboarding

Routing is `OnboardingState.nextScreen(after:)` (`OnboardingState.swift:447-486`) — **not**
the enum declaration order, which differs. Real order:

```
thesis(0) → problem(1) → tagline(2) → [.intent SKIPPED] → howItWorks(4) → redirect(5)
  → pathConcrete(6) → theDeal(7) → algorithmAudit(8) → familyControls(9)
  → appSelection(10) → signIn(11)
       ├─ .wellbeing → healthKitPriming(15) → fitnessConfig(16) ─┐
       └─ .future/.cause → amount(12) ─┬─ .future → linkAccounts(14) ─┤
                                        └─ .cause ──────────────────────┤
                                                                        ▼
                        notifications(17) → paywall(18) → startingSchedule(19) → celebration(20)
```

5. **Screens 1–3** — `Screen1_Thesis` ("YOUR ATTENTION HAS A PRICE."), `Screen2_Problem`,
   `Screen4_Tagline` ("With Tithe, you get to set the price."). No data collected.
6. **`Screen6_Redirect` (5)** — the method picker; writes `state.selectedMethod`. The savings
   card is filtered out when `LaunchConfigService.shared.savingsEnabled == false` (:32).
7. **`AuditFlowView` (8)** — the Algorithm Audit, mounted via `OnboardingContainerView.swift:29`.
   > ⚠️ **Collects into local `@State` and persists nothing.** It never references
   > `AuditService`. Separately, `AuditOnboardingView.swift` is a complete, well-banked
   > implementation of the same step that *does* persist — with **zero call sites**.
8. **`Screen7_FamilyControlsPriming` (9)** — requests Family Controls. Fully skippable.
   Its "Why this matters" sheet (:39) carries the 3-strike disclosure.
9. **`Screen8_AppSelection` (10)** — system `FamilyActivityPicker`; writes
   `AppGroup.Keys.blockedAppsData` directly (:55), bypassing `OnboardingState`.
10. **`Screen3_SignIn` (11)** — Sign in with Apple → `AuthService.startSignInWithApple()`.
    Deferred to here, immediately before money setup.
11. **`Screen9_Amount` (12)** — "What's it worth?"; `$10–$100` via `TitheAmountPolicy`.
12. **`Screen9B_LinkAccounts` (14, savings only)** — destination choice, Plaid Link, ACH
    consent. Both link steps are skippable; consequences then record as `.owed`.
13. **`Screen12_NotificationsPriming` (17)** → **`Screen13_Paywall` (18)** → Starting
    Schedule (19) → **`Screen14_Celebration` (20)**, whose "Begin" calls
    `completeOnboarding()` **directly** (`Screen14_Celebration.swift:127`), not `advance()`.

> ⚠️ Notifications and Family Controls are both skippable, so a member can finish onboarding
> having granted neither — meaning app blocking may never engage for that install.
> ⚠️ **No charity-picker UI exists anywhere in the app.** `.cause` members go from `amount`
> straight to `notifications`; `state.selectedCharity` stays `nil`, and
> `Screen14_Celebration.swift:31` renders `?? "the cause you chose"`.

### C. Steady state

14. Gates 2 and 3 pass → Gate 4 mounts the `TabView` (`TitheApp.swift:374-433`).
15. **`DashboardView`** renders greeting → hero card → modules → Begin Focus card → habits →
    audit card → stats → Attention Ledger.
    > ⚠️ The greeting name is **hardcoded to "Ireland"** (`DashboardView.swift:969-974`),
    > self-flagged as needing a profile store before multi-user shipping.
    > Demo data is opt-in via `TITHE_DEMO_DATA`, `#if DEBUG` only (:529-533).

### D. Running a session

16. **Start** — `SessionSetupView` (or the Dashboard quick-start) calls
    `focusAuthService.resetStrikes()` then `sessionService.startSession(...)`
    (`SessionService.swift:186-267`): priority lock → encode selection → write
    `blockedAppsData` → **apply shields** → set `sessionIsActive` → pick a shield quote →
    persist wall-clock state → **start DeviceActivity monitoring** → `phase = .active` →
    start the 1s timer.
17. **`phase.didSet`** → `syncPlatformSurfaces` starts the Live Activity, syncs the Watch,
    refreshes the ledger widget.
18. **Blocked app opened** → `ShieldConfigurationProvider` renders the overlay, choosing a
    fitness or standard variant by reading the `titheMMethod` key (:31), and increments
    per-app attempt counts (:103-128) that feed Clarity.
19. **Shield "Close" tapped** → `ShieldActionExtension` calls `completionHandler(.close)`.
    Nothing else happens.
    > ⚠️ There is **no secondary shield button** — `secondaryButtonLabel` is `nil` in both
    > variants. `ShieldActionExtension.swift:9`'s doc comment describes a "Take My Tithe"
    > button that writes `earlyExitRequested = true`; **no such code exists.** Verified: the
    > flag is never set `true` anywhere, so `SessionService.checkEarlyExitFlag()` (:497-501),
    > still called on every foreground (`TitheApp.swift:656`), can never pass.

### E. Ending the session

20. **Natural completion** — the timer reaches zero → `completeNaturally()` (:815) →
    `.completed`. If the app was backgrounded past the deadline, `reconcile()` (:454-486)
    detects it on foreground and calls `autoComplete()` (:819-875), which re-clears shields
    defensively in case the extension's `intervalDidEnd` never fired.
21. **Early exit, gate 1** — "Step away" in `ActiveSessionView` (:121-124) →
    `requestEarlyExit()` → `.earlyExitPending` → `EarlyExitDecisionView`.
22. **Gate 2** — `SlideToAct` → `confirmEarlyExit()` (:325-385). Branches on method:
    `.wellbeing` clears shields and goes to `.fitnessExitDecision`; everything else **keeps
    shields up** and goes to `.earlyExitConfirm`. "Keep going" instead calls
    `reapplyShields()`.
23. **Money gate** — `ExitConfirmView` shows the exact amount and destination. "Confirm and
    step away" → `confirmTitheAndExit()` → **dispatch at `SessionService.swift:424`** →
    `.earlyExit`.
24. **Fitness fork** — `FitnessExitDecisionView` offers earn-back (re-shields and polls
    HealthKit every 30s), charity (dispatches at :576), or carry-forward (writes a
    `FitnessDebt` + `.pending` record directly at :627-638).
25. **Charity execution** — `DonationService.donateURL()` builds
    `every.org/{slug}?amount=…&success_url=tithe://donation-complete&exit_url=tithe://donation-exit`
    (`DonationService.swift:80-97`); `SafariView` presents it. Return is detected two ways:
    the deep link via `.onOpenURL` → `handleDeepLink` (`TitheApp.swift:283-305`), and
    Safari's own Close button via `onFinished`.
26. **Confirmation** — `ConsequenceConfirmationView` presents on
    `consequencePhase == .confirmed`, auto-dismissing after 3.5s (8s under VoiceOver), then
    calls `sessionService.returnToIdle()` (:739).

### F. Loop

27. Phase returns to `.idle`; the session is appended to `SessionStore` and mirrored into
    SwiftData; the ledger widget refreshes. The member is back on the Dashboard, and the
    loop restarts at step 16.

---

## Known gaps index

Consolidated. Each is verified, and none has been fixed.

**Dead code (zero call sites, verified by grep):** `RedesignRootTabView.swift` ·
`AuditOnboardingView.swift` · `Screen5_Intent.swift` (`.intent` unreachable) ·
`Views/FitnessRingPrototypeView.swift` · `Views/PresetPillsRow.swift` ·
`Screens/Habits/WorthyHabitPrompt.swift` · `Services/GoalStore.swift` +
`GoalAttributionEngine.swift` · `SessionService.checkEarlyExitFlag()` ·
`backend/functions/index.js:1473` `onConsequenceRecord` (nothing writes the Firestore path
it triggers on) · `AppGroup.Keys.shieldOwnerActivity` and `.scheduleDeferredID` (used only
as raw strings inside the extension) · `CopyBank.Reclaimed`.

**Built but unreachable:** the entire Community V2 surface (`CommunityView`,
`AggregateStatsView`, `FriendsListView`, `InviteLinkView`) — `CommunityService.startListening`
has exactly one caller, and it never mounts. `PatternsEngine`'s narrative methods are wired
to CopyBank but have no caller, so Clarity's "Patterns" card is permanently static.
`AnnualAccountEngine`, `TimeRestitutionEngine`, `DashboardAccumulationEngine` are staged.
`NotificationService.scheduleCalendarAlert` and `scheduleAuditCheckIn` have zero call sites.

**Wired but inert:** `communityOptIn` gates `CommunityService.writePresence`, and **nothing
in the app ever sets it `true`** — there is no UI toggle, so presence writes are permanently
a no-op. `AuditService.hasRedirectRateIncreased` (:529-538) reads two App Group counters
nothing writes, so it always returns `false`. `SubscriptionService.swift:41` claims it writes
App Group keys "so extension targets stay current"; no extension reads them.

**Incomplete UI:** no charity picker · Schedule month/day chevrons are decorative, no month
paging exists (`ScheduleMonthView.swift:147-148`) · `BankConnectionService.needsRelink` has
no UI consumer, self-flagged at `:134-138` · Starting Schedule intake copy is placeholder
(`StartingScheduleFlowView.swift:22-23`).

**Stubs:** `DeviceActivityMonitorExtension.eventDidReachThreshold` (explicit no-op) ·
`index.js:1906` `ACH_RETENTION_HOLD = false` (Nacha retention path written but dormant,
pending counsel) · `AppGroup.Keys.blockingConfirmed` is write-only, nothing branches on it.

**Documentation that contradicts the code:** `ShieldActionExtension.swift:6-11` ·
`TitheTypography`'s font comment · `RedesignRootTabView.swift:5-12` ·
`firestore.rules:51-53` ("ConsequenceService writes these" — it does not) ·
`AuthService.swift:183-186` (points at a deleted screen) ·
`SessionService.swift:571-572` (`"$5"` vs. a `$10` floor).

**Possible defects, reported not fixed:** `EarlyExitDecisionView.swift:54` renders
"Exit N of 3 this session." but `strikeCount` counts permission revocations, not exits ·
`ConsequenceService.swift:135-148` tags a nil-method record `.future`, so `SettlementService`
would later settle it through the real Dwolla rail · `reapplyShields()` (:548-551) returns
with no phase change if restore succeeds but the deadline has already passed · six chained
`fullScreenCover`s on the TabView, with `TitheApp.swift:526-530` documenting that a seventh
silently never presents — whether `ReAuthorizationModalView` reliably wins over a
later-chained exit cover is **not determinable from source** and needs a runtime check.
