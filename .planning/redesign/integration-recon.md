# Integration reconnaissance — redesign-2026-09 → shipped app

READ-ONLY recon. As of `5dd7515` (branch `redesign-2026-09`, worktree
`.claude/worktrees/redesign`) against mainline `ui-ux-audit-polish` @ `86afcb6`
(`/Users/irelandmcgill/Tithe`). Literal `main` is stale and is not used here.

**Verification labels** used throughout: **[V]** verified-in-code (file:line under `Tithe/`,
`backend/`, `scripts/` or a git command run in this session) · **[A]** asserted-by-others
(a planning doc / founder register / commit body — quarantined as their claim) ·
**[N]** not-yet-checked.

**Headline counts**

| measure | value |
|---|---|
| prototype nodes | **99** [V] `Tithe/Debug/DebugScreenRouter.swift:31-46` |
| nodes with a shipped counterpart on mainline | **83** |
| nodes that are NEW surfaces (nothing on mainline renders them) | **16** |
| old-lane commits (3 branches) | **123** |
| — visual | **37** |
| — non-visual | **70** |
| — mixed | **16** |
| conflicts merging all three lanes into mainline HEAD | **1 file** (`.planning/SPEC-DELTA-REGISTER-2026-08-11.md`, docs) |
| conflicts merging each lane into `redesign-2026-09` | **3 files per lane** (see §3.4) |

**The single most consequential fact in this document:** mainline `ui-ux-audit-polish` has
changed **zero code** since the old lanes branched. `git diff --name-only 26f0b4e
ui-ux-audit-polish -- Tithe backend scripts` returns empty, and the nine commits since are all
`docs:` [V]. `26f0b4e` is the merge-base of `tabs-surfaces` and `worthy-habits`; `219ebc0`
(onboarding-redesign's base) is its ancestor [V]. So the old-lane port is a near-fast-forward
onto mainline, and every real conflict is against the *redesign* branch, not against mainline.

---

## 0 · Route map of the shipped app (the surfaces any wiring must reach)

| gate / route | file:line | what it selects | label |
|---|---|---|---|
| Gate 0 store-unavailable | `Tithe/TitheApp.swift:431` → `StoreUnavailableView()` | `storeOutcome == .ephemeral` | [V] |
| Gate 1 onboarding | `Tithe/TitheApp.swift:439` → `OnboardingContainerView()` | `!onboardingState.isOnboardingComplete` | [V] |
| Gate 2 auth net | `Tithe/TitheApp.swift:452` → `SignInView()` | `authService.currentUser == nil` | [V] |
| Gate 3 hard paywall | `Tithe/TitheApp.swift:456` → `PaywallView()` | resolved entitlements + not subscribed + idle | [V] |
| Gate 4 five-tab shell | `Tithe/TitheApp.swift:477` → `TitheTabShell` | authenticated + entitled | [V] |
| tab roots | `TitheApp.swift:492` Home · `:507` Schedule · `:519` Clarity · `:530` Community · `:536` Settings | `HomeView`, `ScheduleMonthView`, `ClarityHomeView`, `CommunityFeedView`, `SettingsView` | [V] |
| cover 1 re-auth | `TitheApp.swift:581` | `focusAuthService.isMembershipRevoked \|\| !isAuthorized` | [V] |
| cover 2 exit chain | `TitheApp.swift:614` → `exitChainCover` (`:393` switch) | `SessionPhase.isExitChainGate` | [V] |
| cover 3 fitness exit | `TitheApp.swift:622` | `phase == .fitnessExitDecision` | [V] |
| cover 4 donation (on `.background`) | `TitheApp.swift:654` | `donationService.mode == .live && donationState == .donating` | [V] |
| cover 5 consequence confirm | `TitheApp.swift:676` | `isConsequenceConfirmed` (`:376`) | [V] |
| sheet audit check-in | `TitheApp.swift:686` | `showAuditCheckIn` | [V] |
| Home's own covers | `Tithe/Screens/Home/HomeView.swift:569-583` | setup / active / terminal / upsell / preset / ledger×2 / schedule / clarity | [V] |
| onboarding step switch | `Tithe/OnboardingContainerView.swift:12-102` over `OnboardingScreen` (`Tithe/OnboardingState.swift:76-118`) | 23 cases | [V] |
| session setup flow | `Tithe/Screens/SetupFlowView.swift:75,78,81` → `SessionSetupView` / `CommitPathsView` / `CommitReviewView` | `flow.advance()` | [V] |
| settings destinations | `SettingsView.swift:731` Ledger · `:963` Habits · `:1119` Presets · `:1125` History | NavigationLink | [V] |
| DEBUG router (redesign branch only) | `Tithe/TitheApp.swift:712` `-titheScreen <node>` → `DebugScreenRouter(node:)` at `:721`; else `gatedRootContent` (`:434`) | launch argument | [V] |

**A cover-count constraint that any wiring must respect.** `TitheApp.swift:589-607` records
empirically that a *sixth* chained `fullScreenCover` on the TabView **silently never
presents**; the donation cover was moved onto a `Color.clear` background node
(`:642-653`) for exactly this reason, and the exit chain was consolidated from two covers to
one to stay at four chained. Wiring the redesign's exit/shield/consequence screens must not
add chained covers past four. [V]

---

## 1 · Shipped surface inventory — all 99 nodes

Node ids and the redesign view each resolves to are from `DebugScreenRouter.swift:404-671` [V].
"Shipped view" is the mainline surface that renders the same moment today. **NEW** = nothing on
mainline renders it. `Integration inputs` names the state/services the wired screen consumes.

### Phase 1 — Cold Start (2)

| node | redesign view | shipped view (mainline) | route | integration inputs | label |
|---|---|---|---|---|---|
| `splash` | `SplashView` (the SHIPPED view, reused) | `Tithe/Screens/SplashView.swift` | `TitheApp.swift:44` `splashVisible` | boot chain, `AuthService` restore watchdog (`TitheApp.swift:50`) | [V] |
| `gateScreenTime` | `GateScreenTimeScreen` | `Tithe/Views/ReAuthorizationModalView.swift:8` | cover 1, `TitheApp.swift:581` | `FocusAuthorizationService` (FamilyControls) | [V] |

### Phase 2 — Onboarding (16)

| node | redesign view | shipped view | route | integration inputs | label |
|---|---|---|---|---|---|
| `manifesto` | `ManifestoScreen` | `Tithe/Screens/ManifestoView.swift` | `OnboardingContainerView.swift:96` `.manifesto` | `OnboardingState.advance()` | [V] |
| `thesis` | `ThesisScreen` | `Screens/Screen1_Thesis.swift` | `:12` | none | [V] |
| `problem` | `ProblemScreen` | `Screens/Screen2_Problem.swift` | `:14` | none | [V] |
| `tagline` | `TaglineScreen` | `Screens/Screen4_Tagline.swift` | `:16` | none | [V] |
| `howItWorks` | `HowItWorksScreen` | `Screens/Screen5B_HowItWorks.swift` | `:20` | none | [V] |
| `fork` | `ForkScreen` | `Screens/Screen6_Redirect.swift` | `:22` | `OnboardingState.selectedMethod` (`TitheMethod`, `OnboardingState.swift:38`) | [V] |
| `pathConcrete` | `PathConcreteScreen` | `Screens/Screen6B_PathConcrete.swift` | `:24` | `selectedMethod` | [V] |
| `theDeal` | `TheDealScreen` | `Screens/Screen6C_TheDeal.swift` | `:26` | `selectedMethod` | [V] |
| `auditIntro` | `AuditIntroScreen` | `Screens/AuditFlowView.swift:41` `.intro` | `:28` `.algorithmAudit` | `AuditService` | [V] |
| `auditPlatforms` | `AuditPlatformsScreen` | `AuditFlowView` `.platforms` / `AuditPlatformSelectionView.swift` | same | `AuditService`, `AuditResultStore` | [V] |
| `auditRatings` | `AuditRatingsScreen` | `AuditFlowView` `.ratings` / `AuditQuestionView.swift` | same | `AuditQuestionBank`, `AuditResult` | [V] |
| `auditCommitments` | `AuditCommitmentsScreen` | `AuditFlowView` `.commitments` / `AuditCommitmentView.swift` | same | `AuditResultStore` | [V] |
| `auditNoted` | `AuditNotedScreen` | `AuditFlowView.swift:22,41` `.noted` | same | `AuditResultStore` | [V] |
| `signIn` | `SignInScreen` | `Screens/Auth/SignInView.swift` + `Screens/Screen3_SignIn.swift` | `:44` and Gate 2 `:452` | `AuthService` (Apple + email) | [V] |
| `permissions` | `PermissionsScreen` | `Screens/PermissionsSequenceView.swift` | `:40` `.familyControls` | `FocusAuthorizationService`, `HealthKitService`, `NotificationService` | [V] |
| `appSelection` | `AppSelectionScreen` | `Screens/Screen8_AppSelection.swift` | `:42` | FamilyControls `FamilyActivityPicker`, `BlockedApps` | [V] |

### Phase 3 — Future / Fitness / Philanthropy branches (9)

| node | redesign view | shipped view | route | integration inputs | label |
|---|---|---|---|---|---|
| `amountFuture` | `AmountFutureScreen` | `Screens/Screen9_Amount.swift` | `OnboardingContainerView.swift:46` `.amount` | `TitheAmountPolicy` floor **$10** / cap **$200** (`Services/OnboardingStore.swift:26-27`) | [V] |
| `linkChoose` | `LinkChooseScreen` | `Screens/Screen9B_LinkAccounts.swift` | `:66` `.linkAccounts` | `BankConnectionService`, `LinkedAccountStore`, Plaid | [V] |
| `linkChecking` | `LinkCheckingScreen` | `Screen9B_LinkAccounts` + `Views/PlaidLinkView.swift` | same | Plaid link token (`backend/functions/linkTokenRequest.js`) | [V] |
| `linkConsent` | `LinkConsentScreen` | `Views/LegalConsentView.swift` / `Screen9B_LinkAccounts` consent step | same | `LinkedAccountStore`, consent copy (`CopyBank.WitnessConsent`) | [V] |
| `linkComplete` | `LinkCompleteScreen` | `Screen9B_LinkAccounts` complete step | same | `LinkedAccountStore` | [V] |
| `fitGoal` | `FitGoalScreen` | `Screens/Screen11_FitnessConfig.swift` | `:77` `.fitnessConfig` | `HealthKitService`; steps 8,000–30,000 (`OnboardingStore.swift:51-52`), active minutes 30–180 (`:54`) | [V] |
| `fitTarget` | `FitTargetScreen` | `Screen11_FitnessConfig` | same | same | [V] |
| `amountCause` | `AmountCauseScreen` | `Screen9_Amount` (`.cause` variant) | `:46` | `OnboardingStore` | [V] |
| `charityPicker` | `CharityPickerScreen` | `Screen9C_CharityPicker` (lives in `Screens/Screen6_Redirect.swift:134`) | `:95` `.charityPicker` | `DonationService` charity catalogue (`Services/DonationService.swift:81`) | [V] |

### Phase 4 — Convergence (3)

| node | redesign view | shipped view | route | integration inputs | label |
|---|---|---|---|---|---|
| `paywall` | `PaywallScreen` | `Screens/Screen13_Paywall.swift` (onboarding) + `Screens/Paywall/PaywallView.swift` (Gate 3) | `:85` and `TitheApp.swift:474` | StoreKit `SubscriptionService` — 14-day trial (`SubscriptionService.swift:65`), monthly+annual (`:60`) | [V] |
| `startingSchedule` | `StartingScheduleScreen` | `Screens/Schedules/StartingScheduleFlowView.swift` | `:87` | `StartingScheduleBuilder`, `ScheduleService` | [V] |
| `celebration` | `CelebrationScreen` | `Screens/Screen14_Celebration.swift` | `:89` | `ScheduleService` | [V] |

### Phase 5 — Home (11)

All eleven route through **Gate 4 → Home tab** (`TitheApp.swift:492` → `HomeView(healthKit:)`),
whose state comes from `HomeStateResolver.resolve(HomeInputs)`
(`Tithe/Screens/Home/HomeStateResolver.swift:44-66`) and is mapped to chrome at
`HomeView.swift:238-249` [V]. Shared integration inputs: `SessionService` / `SessionPhase`
(`Tithe/Models/SessionPhase.swift:9`), `ObligationSurface`
(`Services/ObligationSurface.swift:7-11`), `ConsequenceService`, `HealthKitService`,
`ScheduleService`, `SettlementService`, Plaid/Dwolla read models via `LinkedAccountStore`.

| node | redesign view (props) | shipped state | shipped view:line | label |
|---|---|---|---|---|
| `homeFailure` | `RedesignHomeScreen(state:.shieldFailure)` | `HomeState.shieldFailure` | `HomeView.swift:239,676` `HomeRepairHero` | [V] |
| `obOutstanding` | `…(state:.actionOutstanding)` | `.outstandingAction` | `HomeView.swift:240` | [V] |
| `obDayTen` | `…(state:.idle, fitnessStanding:.alert)` | **NEW** — `FitnessStandingKind` has only `.none/.carried/.settled` (`HomeStateResolver.swift:24`); `.alert` exists only on `tabs-surfaces` | — | [V] |
| `homeActive` | `…(state:.sessionActive)` | `.active` | `HomeView.swift:241,702` | [V] |
| `homeSoon` | `HomeSoonScreen` | `.startingSoon` | `HomeView.swift:242,717` | [V] |
| `homeReclaimed` | `HomeReclaimedScreen` | `.reclaimed` | `HomeView.swift:243,727` | [V] |
| `obPending` | `ObPendingScreen` | `.transferPending` | `HomeView.swift:244` | [V] |
| `obVerified` | `…(state:.transferSettled)` | `.transferSettled` | `HomeView.swift:245` | [V] |
| `homeIdle` | `HomeIdleScreen` | `.idle` | `HomeView.swift:247,768` | [V] |
| `homeEmpty` | `…(state:.empty)` | `.empty` | `HomeView.swift:248,771` | [V] |
| `homeUnreadable` | `…(state:.unreadable)` | `.unreadable` | `HomeView.swift:249,774` | [V] |

### Phase 6 — Session loop (17)

Shared inputs: `SessionService` (1,829 lines), `SessionPhase`, `ConsequenceService` (586),
`SettlementService` (374), `DonationService` (243), `ShieldEnforcementService`,
`FocusAuthorizationService`, App Group flags. [V]

| node | redesign view | shipped view:line | route | label |
|---|---|---|---|---|
| `sessionSetup` | `SessionSetupScreen(variant:.hostedInCommitFlow)` | `Screens/SessionSetupView.swift` via `SetupFlowView.swift:75` | Home cover `HomeView.swift:569` | [V] |
| `commitPaths` | `CommitPathsScreen` | `Screens/CommitPathsView.swift` via `SetupFlowView.swift:78` | same | [V] |
| `commitReview` | `CommitReviewScreen` | `Screens/CommitReviewView.swift` via `SetupFlowView.swift:81` | same | [V] |
| `sessionSetupDark` | `SessionSetupScreen(variant:.standalone)` | `SessionSetupView` standalone (`Screens/SessionSetupView.swift:676` preview host) | — (no standalone route today) | [V] |
| `sessionActive` | `ShieldScreen` | `Screens/ActiveSessionView.swift` | Home cover `HomeView.swift:570,1187` | [V] |
| `shield` | `ShieldScreen` (same view as `sessionActive`) | OS-drawn: `ShieldConfigExtension/ShieldConfigurationProvider.swift` + `Tithe/ShieldCopy.swift:29-74` | Family Controls shield | [V] |
| `shieldConfirm` | `ShieldConfirmScreen` | partial — `ShieldActionExtension/ShieldActionExtension.swift:60` `.primaryButtonPressed` writes `earlyExitRequested`; the confirm UI is `Views/EarlyExitDecisionView.swift` | cover 2 | [V] |
| `shieldEnded` | `ShieldEndedScreen` | **NEW** — no in-app "shield ended, $X moved to <destination>" surface | — | [V] |
| `commitUnlock` | `CommitUnlockScreen` | `Screens/CommitUnlockView.swift` | cover 2, `TitheApp.swift:395` (`.earlyExitUnlock`) | [V] |
| `exitPending` | `ExitPendingScreen` | `Views/EarlyExitDecisionView.swift` | cover 2, `TitheApp.swift:398` | [V] |
| `exitConfirm` | `ExitConfirmScreen` | `Views/ExitConfirmView.swift` | cover 2, `TitheApp.swift:403` (**the money gate**) | [V] |
| `sessionComplete` | `SessionCompleteScreen` | `Screens/SessionCompleteView.swift` | Home terminal cover `HomeView.swift:571,1205` | [V] |
| `fitnessExit` | `FitnessExitScreen` | `Views/FitnessExitDecisionView.swift` | cover 3, `TitheApp.swift:622` | [V] |
| `conseqActive` | `ConsequenceCarriedScreen(state:.open)` | **NEW** — `ConsequenceStandingView` exists only on `tabs-surfaces` | — | [V] |
| `conseqCompleted` | `ConsequenceCompletedScreen` | **NEW** — same | — | [V] |
| `conseqExpired` | `ConsequenceCarriedScreen(state:.expired)` | **NEW** — same | — | [V] |
| `conseqConfirm` | `ConsequenceConfirmScreen` | `Views/ConsequenceConfirmationView.swift:98` (`consequencePhase == .confirmed`) | cover 5, `TitheApp.swift:676` | [V] |

### Phase 7 — Obligation (4)

| node | redesign view | shipped view:line | integration inputs | label |
|---|---|---|---|---|
| `obLapsed` | `ObLapsedScreen` | `HomeView.swift:685-686` `obligationCard(surface)`, `ObligationSurface.lapsed` (`Services/ObligationSurface.swift:9`) — an inline card, not a full-screen escalation | obligation engine, `ObligationPolicy` | [V] |
| `obDebtSettle` | `ObDebtSettleScreen` | **NEW** — `DebtSettleView`/`DebtSettleMiniSheet` exist only on `tabs-surfaces` | Day-10 debt engine (`FitnessDebt`, needs `.alert`) | [V] |
| `fulfill` | `FulfillScreen(linkState:)` | `Screens/LedgerView.swift:11-12,29` `FulfillSheet` (a sheet, redesign draws a full screen) | `SettlementService` (attested transfer), `LinkedAccountStore` | [V] |
| `ledger` | `LedgerScreen` | `Screens/LedgerView.swift` | `SettlementService`, `ConsequenceStore` read model | [V] |

### Phase 8 — Other tabs (9)

| node | redesign view | shipped view:line | route | integration inputs | label |
|---|---|---|---|---|---|
| `schedNormal` | `RedesignScheduleScreen(state:.normal)` | `Screens/Schedules/ScheduleMonthView.swift` | tab 2, `TitheApp.swift:507` | `ScheduleService`, `ScheduledOccurrenceStore`, `OccurrenceReconciler` | [V] |
| `schedEmpty` | `…(.empty)` | same | same | same | [V] |
| `schedPerm` | `…(.permission)` | **divergent** — `ScheduleMonthView.swift:122-146`: calendar permission is *deliberately NOT a screen state*, it is a banner; the redesign draws a full-screen takeover | `CalendarService` / EventKit | [V] |
| `schedUnread` | `…(.unreadable)` | `ScheduleMonthView(isStoreUnreadable:)` (`TitheApp.swift:507`) | same | `storeOutcome` | [V] |
| `clarNormal` | `RedesignClarityScreen(state:.normal)` | `ClarityHomeView` — **lives in `Screens/AuditHistoryView.swift:168`** | tab 3, `TitheApp.swift:519` | Clarity aggregates, `PatternsEngine`, `GoalStore`, `AuditResultStore` | [V] |
| `clarEmpty` | `…(.empty)` | same | same | same | [V] |
| `clarUnread` | `…(.unreadable)` | same | same | same | [V] |
| `commNormal` | `RedesignCommunityScreen(state:.normal)` | `Screens/Community/CommunityFeedView.swift` | tab 4, `TitheApp.swift:530` | Firestore `CommunityFeedService`; V2 social layer (`CommunityView`) is parked (`TitheApp.swift:524-529`) | [V] |
| `commQuiet` | `…(.quiet)` | same | same | same | [V] |

### Phase 9 — Worthy Habits (22)

Shared inputs: **`HabitsService` does not exist on mainline** (`grep -rn HabitsService Tithe`
returns nothing) [V]; it lives only on `worthy-habits`. Also required: `SchemaV5` +
`isBindingSchemaLive` (absent from mainline [V]) and, for the hold/bind family, the FD-5
ten-minute shield ceiling ruling (`07-DECISIONS.md §5`) [A].

| node | redesign view (props) | shipped view:line | label |
|---|---|---|---|
| `clarHabits` | `RedesignClarityScreen(focus:.habits, habitsState:.chosen)` | `Screens/Habits/DashboardHabitCard.swift` | [V] |
| `clarHabitsUnset` | `…(habitsState:.unset)` | `DashboardHabitCard.swift` | [V] |
| `habQuizValues` | `RedesignHabitsScreen(screen:.quizValues(.some))` | `Screens/Quiz/QuizScreen1_WhatMatters.swift` | [V] |
| `habQuizUnanswered` | `…(.quizValues(.none))` | same | [V] |
| `habQuizWeighs` | `…(.quizWeighs)` | `Screens/Quiz/QuizScreen2_StressSources.swift` | [V] |
| `habQuizPace` | `…(.quizPace)` | `Screens/Quiz/QuizScreen3_Pace.swift` | [V] |
| `habProposal` | `…(.proposal)` | `Screens/Quiz/QuizScreen4_Results.swift` + `HabitRecommendationEngine` | [V] |
| `habView` | `…(.habits(marked:.some))` | `Screens/Habits/HabitsView.swift` (route `SettingsView.swift:963`) | [V] |
| `habNone` | `…(.habits(marked:.none))` | `HabitsView.swift` | [V] |
| `habAll` | `…(.habits(marked:.all))` | `HabitsView.swift` | [V] |
| `habEmpty` | `…(.empty)` | `HabitsView.swift:23-24,56` `emptyState` | [V] |
| `habViewLight` | `…(marked:.some, mode:.paper)` | `HabitsView.swift` (light appearance) | [V] |
| `habAdd` | `…(.addLibrary)` | `Screens/Habits/AddHabitSheet.swift` | [V] |
| `habCustom` | `…(.custom)` | **NEW** — `HabitCustomView` exists only on `worthy-habits` | [V] |
| `habUnreadable` | `…(.unreadable)` | **NEW** — `HabitsView` has an empty state but no unreadable state | [V] |
| `habBind` | `…(.bind)` | **NEW** — binding needs `SchemaV5.habitsBound` | [V] |
| `habViewBound` | `…(marked:.some, bound:true)` | **NEW** | [V] |
| `clarHabitsBound` | `RedesignClarityScreen(habitsState:.bound)` | **NEW** | [V] |
| `homeActiveBound` | `RedesignHomeScreen(state:.sessionActive, habitsBound:true)` | **NEW** | [V] |
| `habHold` | `…(.hold(marked:.none))` | **NEW** — FD-5 ten-minute shield hold | [V] |
| `habHoldClear` | `…(.hold(marked:.all))` | **NEW** | [V] |
| `habLifted` | `…(.lifted)` | **NEW** | [V] |

### Phase 10 — Settings (6)

| node | redesign view | shipped view:line | integration inputs | label |
|---|---|---|---|---|
| `profile` | `RedesignProfileScreen(showsBalance:true)` | `Screens/SettingsView.swift:106` member header; tab 5 `TitheApp.swift:536` | `AuthService`, obligation balance | [V] |
| `setLinked` | `SettingsRecordScreen(node:.setLinked)` | `SettingsView.swift:541` `titheSection` | `LinkedAccountStore`, `BankConnectionService`, Plaid/Dwolla read models | [V] |
| `setPresets` | `…(.setPresets)` | `Screens/PresetsManagementView.swift` (`SettingsView.swift:1119`) | `PresetStore`, `ScheduleService` | [V] |
| `setHistory` | `…(.setHistory)` | `Screens/SessionHistoryView.swift` (`SettingsView.swift:1125`) | `SessionStore` history | [V] |
| `setData` | `…(.setData)` | **NEW** — no "Your Data" screen on mainline | four storage claims **NOT-YET-CHECKED** against shipped services [A: `progress.md`, `redesign-setdata-claims-check.md`: 1 FALSE, 3 PARTLY TRUE] | [V]/[A] |
| `setDelete` | `SettingsDeleteScreen` | partial — `SettingsView.swift:417,432,436` "Delete Account" button + alert, not a screen | `AuthService.deleteAccount()`, `backend/functions/__tests__/deleteAccount.test.js`, `AppGroupPurge`, `KeychainService` | [V] |

### 1.1 · The 16 new surfaces, in one list

`obDayTen` · `shieldEnded` · `conseqActive` · `conseqCompleted` · `conseqExpired` ·
`obDebtSettle` · `habCustom` · `habUnreadable` · `habBind` · `habViewBound` ·
`clarHabitsBound` · `homeActiveBound` · `habHold` · `habHoldClear` · `habLifted` · `setData`.

Eight of the sixteen (`obDayTen`, `conseqActive/Completed/Expired`, `obDebtSettle`,
`habCustom`, `habUnreadable`) already have a *shipped-shaped* implementation on an old lane;
only `shieldEnded`, `habBind`, `habViewBound`, `clarHabitsBound`, `homeActiveBound`,
`habHold`, `habHoldClear`, `habLifted`, `setData` are genuinely un-engineered anywhere [V].

---

## 2 · Redesign view inputs → shipped types

Every redesign screen takes **plain value props with fixture defaults and closure callbacks** —
none takes an `@EnvironmentObject`, none calls a service. That is the whole boundary: the
mapping layer is where all the work is. Signatures below from
`Tithe/Screens/Redesign/*.swift` [V]; fixtures from `Tithe/Debug/ScreenFixtures.swift` (whole
file is `#if DEBUG`, `:16`) [V].

### 2.1 · Pure mirrors (no mapping layer beyond a case-for-case switch)

| redesign type | shipped type | delta | label |
|---|---|---|---|
| `RedesignHomeState` (`RedesignHomeState.swift:31-42`) | `HomeState` (`HomeStateResolver.swift:5-9`) | same 11 states, renamed: `actionOutstanding`↔`outstandingAction`, `sessionActive`↔`active`, `startingSoon`, `justReclaimed`↔`reclaimed`, `transferPending`, `transferSettled`, `upcomingRelevant`↔`upcoming` | [V] |
| `RedesignHomeStateResolver.resolve` (`:70+`) | `HomeStateResolver.resolve` (`:45-65`) | **identical precedence and identical tie rule** (obligation never displaces a running session); the redesign file says so in its own header (`:5-12`) | [V] |
| `RedesignHomeInputs` (`:60-69`) | `HomeInputs` (`HomeStateResolver.swift:32-41`) | field-for-field except `upcomingSession: Bool` vs `UpcomingStub?`, and `fitnessStanding` (below) | [V] |
| `RedesignObligation` (`:49`) `none/outstanding/lapsed/pending/settled` | `ObligationSurface` (`ObligationSurface.swift:7-11`) `none/outstanding(record,othersCount)/lapsed(...)/pending(record)/settledRecede(record,attested)` | **mapping needed** — shipped cases carry `ConsequenceRecord` payloads the redesign enum drops | [V] |
| `RedesignFitnessStanding` (`:57`) `none/carried/alert/settled` | `FitnessStandingKind` (`HomeStateResolver.swift:24`) `none/carried/settled` | **`.alert` has no shipped case** — supplied by `tabs-surfaces` `9e47053` | [V] |

### 2.2 · Screens whose props map to a shipped model with a formatter in between

| redesign screen | props | shipped feed | mapping needed | label |
|---|---|---|---|---|
| `AmountFutureScreen` / `AmountCauseScreen` (`AmountFutureScreen.swift:19,55`) | `initialValue: Double`, clamped `min:10, max:200` | `TitheAmountPolicy.floor = 10` / `.cap = 200` (`OnboardingStore.swift:26-27`) | **none — the numbers already agree.** Wire `RedesignAmountPolicy` through to `TitheAmountPolicy.clamp` so there is one clamp, not two | [V] |
| `AppSelectionScreen` (`:32`) | `initialSelection: Set<String>` of labels | `FamilyActivitySelection` tokens (opaque, not strings) — `BlockedApps` | **hard mapping**: `ApplicationToken` is not a `String`; the redesign's label set cannot round-trip | [V] |
| `FitTargetScreen` (`:20-21`) | `initialValue: Double`, `unit: RedesignFitnessUnit` | `OnboardingStore.swift:51-54`; `onboarding-redesign` `739344a` introduced a single-unit model + engine migration | mapping + the OB-2 single-unit migration | [V] |
| `PaywallScreen` (`:27`) | `initialSelection: RedesignPlan` | `SubscriptionService` monthly+annual (`:60`), 14-day trial (`:65`) | plan-id mapping; FD-7 compliance footnote (`07-DECISIONS §7`) is copy, already locked [A] | [V]/[A] |
| `CharityPickerScreen` (`:30`) | `initialSelection: RedesignCause?` | `DonationService` catalogue → `every.org/{slug}` (`DonationService.swift:81`) | slug mapping | [V] |
| `StartingScheduleScreen` (`:25`) | `rows: [RedesignScheduleRow]` (`label/value/note`) | `StartingScheduleBuilder` → `ScheduleService` occurrences | formatter | [V] |
| `LedgerScreen` (`ObligationScreens.swift:439`) | `rows: [RedesignLedgerRow]` (`label/status/note/isPending`, `id = UUID()` `:512`) | `ConsequenceStore` / `SettlementService` records | formatter. **Note** `progress.md`: keying rows on the label drew a duplicate row at a *passing* 1.00% diff — the `UUID` is load-bearing | [V] |
| `FulfillScreen` (`:289-290`) | `linkState: LinkState`, `amount: String` | `LinkedAccountStore` + `SettlementService` attested transfer | **money path** | [V] |
| `ExitConfirmScreen` (`SessionExitScreens.swift:132-133`) | `amountLabel: String`, `headline: String` | `ConsequenceService` pending amount + `TitheMethod` | **money gate** — a `String` prop in front of the real consequence | [V] |
| `ShieldEndedScreen` (`ShieldPhaseScreens.swift:214-215`) | `value`, `destination` | `ConsequenceService` outcome + `TitheMethod` | **money path**, and the surface itself is new | [V] |
| `ObDebtSettleScreen` (`ObligationScreens.swift:155-156`) | `carryValue`, `giveValue` | `FitnessDebt` + `ConsequenceService` | needs Day-10 engine | [V] |
| `RedesignHabitsScreen` (`HabitsScreens.swift:83-100`) | `screen: Screen` (13 cases incl. `.hold(marked:)`, `.bind`, `.lifted`), `mode`, `bound`, 8 closures | `HabitsService` (absent on mainline) + `SchemaV5.habitsBound` | **service + schema must land first** | [V] |
| `RedesignClarityScreen` (`ClarityScreen.swift:40,70-71`) | `state`, `focus`, `habitsState` | Clarity aggregates + `HabitsService` | two sources, one view | [V] |
| `RedesignScheduleScreen` (`ScheduleScreen.swift:32`) | `state: State` incl. `.permission` | `ScheduleMonthView` treats permission as a **banner, not a state** (`ScheduleMonthView.swift:122-146`) | **shape mismatch** — a founder/design decision, not a mapping | [V] |
| `SettingsRecordScreen` (`SettingsScreens.swift:43`) | `node: Node` (4 cases) | four different shipped surfaces (`titheSection`, `PresetsManagementView`, `SessionHistoryView`, nothing) | one redesign view fans out to four shipped destinations | [V] |
| `RedesignProfileScreen` (`ProfileScreen.swift:43-46`) | `showsBalance: Bool`, `rowAction: (String)->Void` | `SettingsView` 12 sections (`:79-90`) | the redesign profile is one screen; shipped Settings is a 1,348-line 12-section form | [V] |

### 2.3 · Screens that take nothing but callbacks (pure statements)

`ThesisScreen`, `ProblemScreen`, `TaglineScreen`, `HowItWorksScreen`, `ManifestoScreen`,
`AuditIntroScreen`, `LinkCheckingScreen`, `LinkCompleteScreen`, `GateScreenTimeScreen`,
`SignInScreen`, `PermissionsScreen`, `ObLapsedScreen`, `SessionCompleteScreen`,
`ExitPendingScreen`, `SettingsDeleteScreen` — wiring is route + action only, no model. [V]

### 2.4 · The fixture boundary

`ScreenFixtures` is `#if DEBUG` in its entirety (`ScreenFixtures.swift:16`, `#endif` at EOF) and
several redesign screens use it as a **default property value** — e.g.
`CommitPathsScreen.selected = ScreenFixtures.redesignPath`
(`CommitFlowSessionScreens.swift:46`), `ShieldScreen.sessionName`/`pathLine`/`clock` (`:303-305`),
`ExitConfirmScreen.amountLabel` (`SessionExitScreens.swift:132`), `AmountFutureScreen.initialValue`
(`:19`). **These screens will not compile in a Release build as written.** Every such default
must be removed or replaced before any of them can be reached outside `#if DEBUG`. [V]

Count of redesign screen files referencing `ScreenFixtures` as a default: `AmountFutureScreen`,
`AppSelectionScreen`, `CommitFlowSessionScreens`, `ConsequenceScreens`, `FitTargetScreen`,
`HomeCommitFlowScreens`, `HomeScreen`, `ObPendingScreen`, `ObligationScreens`,
`SessionExitScreens`, `SessionSetupScreen`, `ShieldPhaseScreens` — **12 files** [V].

---

## 3 · Old-lane non-visual work to port

Founder ruling (`07-DECISIONS.md §2`): *"Port forward the non-visual work intact: engine and
schema work, `HabitsService` and its isolation pins, the Day-10 debt engine, Firestore rules and
their emulator suite, the migration guards, and the test corpus. The three in-flight visual
branches become reference, not foundation … don't rebase them onto the new work."* [A]

### 3.1 · Classification roll-up

| branch | merge-base | commits | visual | non-visual | mixed |
|---|---|---|---|---|---|
| `onboarding-redesign` | `219ebc0` | 44 | 18 | 22 | 4 |
| `tabs-surfaces` | `26f0b4e` | 36 | 9 | 22 | 5 |
| `worthy-habits` | `26f0b4e` | 43 | 10 | 26 | 7 |
| **total** | — | **123** | **37** | **70** | **16** |

[V] — counts derived from `git log --name-only` per commit, run in this session.
"non-visual" includes the 47 `chore(gate)` floor bumps and 11 `docs(plan)/docs(register)`
commits, which carry no rendering change.

### 3.2 · The non-visual and mixed payload, by artifact

| artifact | branch · commits | files | what it adds | on mainline? | label |
|---|---|---|---|---|---|
| **`HabitsService`** value-type register | worthy-habits `2aa42d6`, `982b25f`, `19a5506`, `df717d9`, `be60a6c`, `77b15fe`, `d255275` | `Tithe/Services/HabitsService.swift`, `TitheApp.swift` | the whole habits register + load-failure surface; binding accessors physically no-op until SchemaV5 (`982b25f`) | **ABSENT** — `grep -rn HabitsService Tithe` on mainline returns nothing | [V] |
| **`SchemaV5` + `habitsBound`** | worthy-habits `2aa42d6` | `Tithe/Models/SchemaV5.swift`, `Tithe/Models/TitheMigrationPlan.swift` | migration stage V4→V5 | **ABSENT** (`SchemaV5.swift` missing; mainline migration reads `SchemaV4.UserProfile` at `Services/SwiftDataMigrationService.swift:30`) | [V] |
| **`isBindingSchemaLive`** | worthy-habits `982b25f` | `HabitsService.swift` | the guard that keeps binding inert pre-migration | **ABSENT** (`grep -rn isBindingSchemaLive` on mainline: nothing) | [V] |
| **Habits isolation pins** | worthy-habits `2aa42d6`, `d255275`, `6d97832` | `TitheTests/HabitsIsolationTests.swift` (+ extension-target sweep, service-accessor allowlist) | proves habits never leaks into money/session paths | **ABSENT** | [V] |
| **Day-10 debt engine + `HomeStanding.alert`** | tabs-surfaces `9e47053` (mixed) | `Tithe/Models/FitnessDebt.swift`, `Screens/Home/HomeStateResolver.swift`, `HomeComponents.swift`, `HomeView.swift`, `Services/SessionService.swift`, `Views/FitnessExitDecisionView.swift`, `Utilities/CopyBank.swift` + 4 test files | the `.alert` standing that `obDayTen` requires | `FitnessDebt.swift` **present** (`carryForwardDays = 2`, `:42`) but `FitnessStandingKind` has **no `.alert`** (`HomeStateResolver.swift:24`) — engine partly present, Day-10 arm absent | [V] |
| **Firestore rules + emulator suite** | tabs-surfaces `9d262d5`, `0b94355` | `backend/firestore.rules`, `backend/firestore-rules-tests/{jest.config.js,package.json,sharedMoments.rules.test.js}`, `backend/functions/index.js`, `backend/functions/__tests__/deleteAccount.test.js` | shared-moment rules + their emulator tests; `MIN_BACKEND_TESTS` 99→104 | `backend/firestore-rules-tests/` **does not exist** on mainline; `MIN_BACKEND_TESTS=99` (`scripts/ship-check.sh:1186`) | [V] |
| **`SharedMoment` model + feed service** | tabs-surfaces `9d262d5` | `Tithe/Models/SharedMoment.swift`, `Services/CommunityFeedService.swift`, `TitheTests/SharedMomentTests.swift` | peer shared-moment write path | `SharedMoment.swift` **ABSENT** | [V] |
| **`ClarityRecord` + SessionStore seams** | tabs-surfaces `627a878` (mixed) | `Tithe/Models/ClarityRecord.swift`, `Services/SessionStore.swift`, `Screens/Clarity/ClarityHomeView.swift` | v1 analytics foundation + reserved planning-loop seams | `ClarityRecord.swift` **ABSENT**; mainline's `ClarityHomeView` is a struct inside `Screens/AuditHistoryView.swift:168` | [V] |
| **Consequence-service changes** | tabs-surfaces `f99a9df`, `79fc0a3` (mixed) | `Services/ConsequenceService.swift`, `Views/ConsequenceConfirmationView.swift`, `TitheTests/SessionGateTests.swift` | obligation-gate dependency pin; conseq* trio backing | **MONEY PATH** — must be staged as a proposal, never auto-ported | [V] |
| **Fitness single-unit model + engine migration** | onboarding-redesign `739344a` (mixed) | `Models/ConsequenceRecord.swift`, `Services/OnboardingStore.swift`, `TitheTests/FitnessGoalMigrationTests.swift`, `TitheTests/FitnessConsequenceTests.swift` | OB-2: one unit instead of steps+minutes, with a migration | **ABSENT**; **touches `ConsequenceRecord` → money-adjacent** | [V] |
| **Audit additive model** | onboarding-redesign `493195b`, `32af1e7` (mixed) | `Models/AuditResult.swift`, `TitheTests/AuditResultStoreTests.swift` | the WANTS question + single-pick ratings, model preserved | **ABSENT** | [V] |
| **`ImagerySlot` slots** | onboarding-redesign `82a3fa6` + 5 more | `Models/ImagerySlot.swift`, 8 imagesets | 8 named imagery slots | `ImagerySlot.swift` **present**; the 8 onboarding slots are not (redesign added its own `*Ground-default` sets instead) | [V] |
| **`OnboardingState` / `StartingScheduleBuilder`** | onboarding-redesign `e322721` (mixed) | `Tithe/OnboardingState.swift`, `Services/StartingScheduleBuilder.swift`, `TitheTests/StartingScheduleBuilderTests.swift` | schedule-reveal hybrid | partially [N] — file content diff not read | [N] |
| **Test corpus** | all three | `TitheTests/*` | net-new tests behind 47 floor bumps: onboarding-redesign 1321→1562, tabs-surfaces 1321→1458, worthy-habits 1321→1415 | mainline floor is **1321** (`scripts/ship-check.sh:1185`); redesign branch floor is **1764** | [V] |

### 3.3 · What is already on mainline (checked by content, not by hash)

`FitnessDebt.swift` (with `carryForwardDays = 2`) · `TitheMigrationPlan.swift` · `ImagerySlot.swift` ·
`HabitCategory.swift` · `Screens/Habits/{HabitsView,AddHabitSheet,DashboardHabitCard}.swift` ·
`Screens/Quiz/*` · `HabitRecommendationEngine.swift` · `ClarityHomeView` (inside `AuditHistoryView.swift`).
Everything else in the table above is absent. [V]

### 3.4 · Conflicts (read-only dry runs, `git merge-tree --write-tree --name-only`)

**Into mainline `ui-ux-audit-polish` @ `86afcb6`:**

| lane | rc | conflicted files |
|---|---|---|
| `onboarding-redesign` | 1 | `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` **(docs only)** |
| `tabs-surfaces` | 0 | **none** |
| `worthy-habits` | 0 | **none** |

**Into `redesign-2026-09` @ `5dd7515`:**

| lane | rc | conflicted files |
|---|---|---|
| `onboarding-redesign` | 1 | `.planning/SPEC-DELTA-REGISTER-2026-08-11.md`, `Tithe.xcodeproj/project.pbxproj`, `scripts/ship-check.sh` |
| `tabs-surfaces` | 1 | `Tithe.xcodeproj/project.pbxproj`, `Tithe/TitheApp.swift`, `scripts/ship-check.sh` |
| `worthy-habits` | 1 | `Tithe/Screens/Habits/HabitsView.swift`, `Tithe/TitheApp.swift`, `scripts/ship-check.sh` |

**Lane-vs-lane (all three must coexist):**

| pair | conflicted files |
|---|---|
| onboarding-redesign × tabs-surfaces | register, `Tithe/Design/TitheDesignSystem.swift`, `Tithe/Models/ImagerySlot.swift`, `TitheTests/ImagerySlotTests.swift`, `scripts/ship-check.sh` |
| onboarding-redesign × worthy-habits | register, `Tithe/Utilities/CopyBank.swift`, `scripts/ship-check.sh` |
| tabs-surfaces × worthy-habits | `scripts/ship-check.sh` only |

**Per-commit spot checks** (merge-tree of each named commit against each tip):

| commit | mainline | redesign-2026-09 conflicts |
|---|---|---|
| `2aa42d6` HabitsService+SchemaV5 | clean | `TitheApp.swift`, `ship-check.sh` |
| `982b25f` binding no-op guard | clean | `TitheApp.swift`, `ship-check.sh` |
| `6d97832` isolation sweep | clean | `HabitsView.swift`, `TitheApp.swift`, `ship-check.sh` |
| `9e47053` Day-10 engine | clean | **none** |
| `9d262d5` Firestore rules + emulator suite | clean | `ship-check.sh` |
| `0b94355` rules hardening | clean | `ship-check.sh` |
| `627a878` ClarityRecord | clean | `pbxproj`, `TitheApp.swift`, `ship-check.sh` |
| `739344a` fitness single-unit + migration | register only | register, `pbxproj`, `ship-check.sh` |
| `82a3fa6` imagery slots | clean | **none** |
| `493195b` audit additive model | register only | register, `pbxproj`, `ship-check.sh` |

**Reading:** the entire old-lane port is conflict-free against mainline apart from one docs
file. Against the redesign branch, every conflict is one of four files — `ship-check.sh` (a
one-line floor number), `project.pbxproj` (auto-merges textually but is the classic silent
corrupter — **regenerate/verify in Xcode, never trust the merge**), `TitheApp.swift` (the
redesign extracted `gatedRootContent`, `TitheApp.swift:434`, so any lane hunk in `body` lands
in a moved region), and `HabitsView.swift` (the redesign repointed `TitheOpacity.faint` and
patched one call site to `.faintPreRedesign`, `git diff … Tithe/Screens/Habits/HabitsView.swift`).
None is an engine conflict. [V]

---

## 4 · Gates and risks

### 4.1 · Money-path files any wiring will inevitably touch

Founder rule (`CLAUDE.md`, Engineering Method): *"Money-path is a HARD GATE. Dwolla / Plaid /
StoreKit / settlement / consequence-execution logic is NEVER changed autonomously — findings are
staged as proposals; the founder converts them with an explicit approval."* [V]

| file | lines | why wiring touches it | label |
|---|---|---|---|
| `Tithe/Services/ConsequenceService.swift` | 586 | `conseqActive/Completed/Expired/Confirm`, `exitConfirm`, `obLapsed`, `fulfill` all read the consequence lifecycle; `donationTimeoutInterval = 300` (`:71`) | [V] |
| `Tithe/Services/SettlementService.swift` | 374 | `fulfill`, `ledger`, `setLinked` — attested transfer | [V] |
| `Tithe/Services/DonationService.swift` | 243 | `charityPicker`, `exitConfirm` `.cause` path; `every.org/{slug}` (`:81`) | [V] |
| `Tithe/Services/SavingsConsequenceService.swift` | 126 | `linkChoose/linkComplete`, `.future` destination | [V] |
| `Tithe/Services/BankConnectionService.swift` | 416 | `linkChoose`, `linkChecking`, `linkConsent`, `setLinked` — Plaid | [V] |
| `Tithe/Services/SubscriptionService.swift` | 435 | `paywall` × 2 routes; Gate 3 depends on `hasResolvedEntitlements` — a wiring mistake here paywalls real subscribers (`TitheApp.swift:456-473`) | [V] |
| `Tithe/Services/SessionService.swift` | 1,829 | every Phase 5/6 node; `SessionPhase.isExitChainGate` drives cover 2 | [V] |
| `Tithe/Models/ConsequenceRecord.swift` | — | `onboarding-redesign 739344a` modifies it (fitness single-unit) | [V] |
| `Tithe/Views/ExitConfirmView.swift` | — | **the money gate** — "Confirm and step away" (`TitheApp.swift:592`) | [V] |
| `Tithe/Services/LinkedAccountStore.swift`, `PlaidConfiguration.swift` | — | link state for `fulfill.linkState` | [V] |
| `backend/functions/index.js`, `linkTokenRequest.js`, `transactionsSync.js`, `witnessRule.js`, `e2e-money-path.js` | — | Plaid/Dwolla callables; `tabs-surfaces 9d262d5` edits `index.js` | [V] |
| `backend/firestore.rules` | — | edited by `9d262d5`/`0b94355`; a rules change is a deploy | [V] |

**Savings is dark by rail, not by build** — Dwolla was acquired and onboarding disrupted; the
replacement is member-executed self-transfer with Plaid verification and that UI does not exist
(`TITHE.md`, "The three destinations") [A]. `FulfillScreen(linkState:)` is the first redesign
surface that *implies* that UI. Treat it as a product decision, not a wiring task.

### 4.2 · Schema migration points

| point | file:line | status | label |
|---|---|---|---|
| current live stage | `Tithe/Services/SwiftDataMigrationService.swift:30,40,96` reads `SchemaV4.UserProfile` / `SchemaV4.FocusSession` | V4 is live on mainline | [V] |
| next stage | `SchemaV5.swift` + `TitheMigrationPlan.swift` (worthy-habits `2aa42d6`) adds `habitsBound` | not on mainline | [V] |
| migration guard | `isBindingSchemaLive` (worthy-habits `982b25f`) — binding accessors physically no-op until V5 lands | not on mainline | [V] |
| store-open recovery | `Tithe/Services/ModelContainerLoader.swift`; a failed migration falls to `.ephemeral` → Gate 0 blocks the whole app (`TitheApp.swift:431`) | live | [V] |

`CLAUDE.md` multi-session governance: **schema migrations hard-stop even under blanket grants.**
Landing SchemaV5 is a founder-approval item on its own, independent of any visual work. [V]

### 4.3 · TestFlight embargo

Quotable, `.planning/SPEC-DELTA-REGISTER-2026-08-11.md:441-445` (2026-08-31, standing):
*"I don't want to push anything out to TestFlight until we have a fully cohesive, comprehensive,
in-app experience with every single screen reflecting the updated design."*
Effect recorded there: **no new TestFlight builds** until the coverage matrix reads design-built;
**branch merges continue as internal plumbing**; visual/structural fidelity first, copy trails. [V]

**Which nodes still show shipped visuals if wired section by section.** Because a section-wired
build still boots through the same four gates, any *unwired* section renders its shipped view.
Worst-case ordering exposure, by section size:

| if wired in this order… | nodes still shipped-visual after each step |
|---|---|
| Home (11) first | 88 |
| + Session loop (17) | 71 |
| + Onboarding (16) | 55 |
| + Branches (9) + Convergence (3) | 43 |
| + Worthy Habits (22) | 21 |
| + Other tabs (9) | 12 |
| + Obligation (4) + Settings (6) + Cold start (2) | 0 |

So a section-by-section wiring is **embargo-compatible only if the flag defaults OFF for
TestFlight** and is flipped once, at the end. That is approach (A)'s central claim; it is not
an argument for shipping partial sections.

### 4.4 · DEBUG-only reach — what `redesignEnabled` would have to switch

Today the redesign layer is reachable **only** through
`ProcessInfo.processInfo.arguments.value(after: "-titheScreen")` at `Tithe/TitheApp.swift:712`,
inside `#if DEBUG`, falling through to `gatedRootContent` (`:434`) otherwise; `DebugScreenRouter`
and `ScreenFixtures` do not exist outside a DEBUG build at all (source-scan pinned by
`TitheTests/DebugScreenRouterPinTests.swift` §5). [V]

A `redesignEnabled` flag must switch these exact route points:

| # | route point | file:line | switches to |
|---|---|---|---|
| 1 | Gate 1 onboarding root | `TitheApp.swift:439` | a redesign onboarding container over `OnboardingScreen` |
| 2 | Gate 2 auth net | `TitheApp.swift:452` | `SignInScreen` |
| 3 | Gate 3 hard paywall | `TitheApp.swift:474` | `PaywallScreen` |
| 4 | Gate 4 tab shell chrome | `TitheApp.swift:487` `TitheTabShell` | `Components/Redesign/TitheTabBar.swift` |
| 5–9 | the five tab roots | `TitheApp.swift:492,507,519,530,536` | `RedesignHomeScreen`, `RedesignScheduleScreen`, `RedesignClarityScreen`, `RedesignCommunityScreen`, `RedesignProfileScreen` |
| 10 | cover 1 re-auth | `TitheApp.swift:581` | `GateScreenTimeScreen` |
| 11 | cover 2 exit chain (3-way switch) | `TitheApp.swift:393-405,614` | `CommitUnlockScreen` / `ExitPendingScreen` / `ExitConfirmScreen` |
| 12 | cover 3 fitness exit | `TitheApp.swift:622` | `FitnessExitScreen` |
| 13 | cover 5 consequence confirm | `TitheApp.swift:676` | `ConsequenceConfirmScreen` |
| 14–17 | Home's four covers | `HomeView.swift:569,570,571,572` | `SessionSetupScreen`+`CommitPathsScreen`+`CommitReviewScreen`, `ShieldScreen`, `SessionCompleteScreen` |
| 18–19 | Home's ledger destinations | `HomeView.swift:574,575` | `LedgerScreen` |
| 20–23 | Settings destinations | `SettingsView.swift:731,963,1119,1125` | `LedgerScreen`, `RedesignHabitsScreen`, `SettingsRecordScreen(.setPresets)`, `SettingsRecordScreen(.setHistory)` |
| 24 | splash handoff | `TitheApp.swift:44` | unchanged (`splash` reuses the shipped view) |
| 25 | OS shield | `ShieldConfigExtension/ShieldConfigurationProvider.swift` + `Tithe/ShieldCopy.swift` | separate target — **a flag in the app does not reach it**; needs its own App Group flag |

**Two blockers on any flag, both verified:**
1. **12 redesign screen files use `ScreenFixtures` as a default property value** (§2.4). Those
   files fail to compile in Release. The flag cannot be the first change.
2. **The four-chained-cover ceiling** (`TitheApp.swift:589-607`). A flag that adds parallel
   redesign covers alongside the shipped ones would put the file at six chained covers and the
   sixth would silently never present.

### 4.5 · Test-corpus impact

Mainline: **1,327 `func test`** across `TitheTests/` (`scripts/ship-check.sh:1185` floor 1321).
Redesign branch floor: **1764**. There is **no `TitheUITests` target** — everything is unit-level,
so "UI tests" here means view-coupled unit tests. [V]

| test file | funcs | couples to | breaks when the shipped view goes |
|---|---|---|---|
| `LedgerViewTests` | 79 | `LedgerView` | yes |
| `CoreLoopCopyTests` | 65 | SessionSetup/CommitPaths/CommitReview/CommitUnlock/EarlyExit/ExitConfirm copy | yes |
| `CoreLoopControlsTests` | 31 | `Components/CoreLoopControls.swift` | yes |
| `CoreLoopPhaseTests` | 28 | `SessionPhase` + cover routing | partly (phase logic survives) |
| `ManifestoTests` | 24 | `ManifestoView` | yes |
| `CoreLoopDesignTokenTests` | 22 | shipped core-loop tokens | yes |
| `PermissionsSequenceTests` | 19 | `PermissionsSequenceView` | yes |
| `TitheTabsThemeTests` | 15 | `TitheTabsTheme` / `UITabBarAppearance` (`TitheApp.swift:init`) | yes — the redesign uses its own `TitheTabBar` |
| `HomeViewTests` | 11 | `HomeView` | yes |
| `SessionCompleteCopyTests` | 10 | `SessionCompleteView` | yes |
| `CommitmentCopyTests` | 8 | commitment copy | yes |
| `HomeCopyTests` | 8 | `HomeView` copy | yes |
| `SignInThresholdTests` | 8 | `SignInView` | yes |
| `HomeInsightTests` | 7 | `HomeInsight` | yes |
| `SplashViewTests` | 7 | `SplashView` | **no** (splash is reused) |
| `RedirectOrderTests` | 7 | `Screen6_Redirect` order | yes |
| `HomeStateResolverTests` | 5 | `HomeStateResolver` | **no** — the resolver survives; `RedesignHomeStateTests` mirrors it |
| `ShieldBrandingTests` | 4 | `ShieldCopy` / extension | **no** (extension untouched) |
| `SettingsViewTests` | 2 | `SettingsView` | yes |
| `TabShellAccessibilityTests` | 2 | `TitheTabShell` VoiceOver names | yes |
| `SessionSetupPeripheralsTests` | 2 | `SessionSetupPeripherals` | yes |

**≈ 330 of 1,327 tests (≈25%) are view-coupled to surfaces the redesign replaces.** The floor in
`scripts/ship-check.sh:1185` is a *minimum executed count*, so deleting shipped views without
replacing their pins **fails the gate**, not silently. That is a feature: it forces the redesign
pins to be written before the shipped view is removed. Engine tests (`SessionServiceTests`,
`ConsequenceServiceTests`, `SettlementServiceTests`, `ObligationSurfaceTests`,
`MigrationTests`, `SchemaV3Tests`, the `Seams/` directory) are view-independent and survive. [V]

---

## 5 · Three candidate approaches

### (A) Flag-switched, section-by-section

**Steps.** 1) Strip `ScreenFixtures` defaults from the 12 files (§2.4) and add a
`RedesignFixtures`-free init to each. 2) Land the old-lane non-visual port on the redesign
branch (3 conflict files per lane, §3.4). 3) Add `redesignEnabled` (Release-default OFF) and the
25 route points of §4.4, section by section, shipped views kept behind the flag. 4) After the
last section, delete the shipped views and their ~330 pins in the same commit that adds the
redesign pins. 5) Remove the flag.

**Risks.** The 25 route points double the surface area of `TitheApp.swift` (already 5 covers,
4 chained max) and `HomeView.swift` (1,330 lines, 4 covers) for the whole duration. Two parallel
tab bars means `TitheTabsTheme.applyTabBarAppearance()` (`TitheApp.swift:init`) has to be
conditional at `init()` time, before any flag can be read from a service. Dead-flag rot: the
shipped path stays compiled and testable but stops being *looked at*, so it decays silently.

**What the founder sees first.** A build where a single named section is redesigned and the rest
is the old app — visually incoherent, which is precisely the state the embargo names. They see
value only at step 4.

### (B) Big-bang replacement on a new branch from mainline

**Steps.** 1) Branch from `ui-ux-audit-polish`. 2) Port the whole non-visual old-lane payload
(near-conflict-free, §3.4). 3) Cherry-pick the redesign's `Screens/Redesign` +
`Components/Redesign` + assets + `TitheDesignSystem` delta wholesale. 4) Rewrite `TitheApp`'s
gates, `HomeView`'s covers, `SettingsView`'s destinations to the redesign views in one pass.
5) Delete the shipped views and rewrite ~330 pins in the same pass.

**Order of operations for the old-lane port:** engine first, entirely, before any view change.

**Risks.** One un-reviewable commit range across the money path, the session engine, the schema
and the visual layer simultaneously — directly against `CLAUDE.md`'s money-path hard gate and the
plan-first rule. No intermediate build is shippable, so the embargo cannot be lifted early even
if a section finishes. The ~330 pin rewrite has no checkpoint. Highest chance of a silent
money-path regression.

**What the founder sees first.** Nothing, for a long time; then the whole app at once.

### (C) Mainline-first: port the non-visual work to mainline behind guards, then wire the redesign on top

**Steps.** 1) Merge the three old lanes' **non-visual + mixed** work into `ui-ux-audit-polish`
in three reviewed PRs (habits/schema, Day-10 + Firestore rules, fitness/audit models), each
behind its existing guard (`isBindingSchemaLive` already exists for the schema one, `982b25f`).
Money-path hunks (`f99a9df`, `79fc0a3`, `739344a`) split out and staged as founder proposals.
2) Bump `MIN_IOS_TESTS` / `MIN_BACKEND_TESTS` per lane as the tests land. 3) Rebase / re-cut the
redesign visual layer onto the updated mainline (its conflicts are the same four files, §3.4).
4) Wire section by section on the updated engine, with `redesignEnabled` as the *build-config*
switch (Release OFF) rather than 25 runtime branches. 5) One removal commit at the end.

**Order of operations for the old-lane port:** *first*, and onto mainline, not onto the
redesign branch.

**Risks.** The redesign branch must absorb a moving mainline for a few weeks (small: the
conflicts are `ship-check.sh`, `pbxproj`, `TitheApp.swift`, `HabitsView.swift`). Schema V5 lands
before any screen needs it, so it carries founder-approval cost with no visible payoff at the
time it is paid.

**What the founder sees first.** No visual change at all from steps 1–2 — the value is that the
engines the new screens require (`HabitsService`, `.alert`, `SchemaV5`, the rules suite) become
real and *tested* on the branch that ships, while the visual layer stays intact and reviewable.
Then the same section-by-section walk as (A), but on an engine that already answers.

### Recommendation — **(C)**

Four reasons, all measured:

1. **The port is free right now and will not stay free.** All three lanes merge into mainline
   with exactly one conflict, in a docs file, because mainline has changed zero code since they
   branched (§3.4). Every week that passes is a week that number can only go up.
2. **The redesign's own screens are blocked on engines that do not exist.** Nine of the 22
   Worthy Habits nodes need `HabitsService` + `SchemaV5.habitsBound`; `obDayTen` and
   `obDebtSettle` need `FitnessStandingKind.alert`. Wiring cannot start on those sections until
   the port lands, whichever approach is chosen — so doing the port first costs nothing and
   unblocks the largest section.
3. **It keeps the money path on its own reviewable track.** The three mixed commits that touch
   `ConsequenceService` / `ConsequenceRecord` get split into founder proposals *before* they are
   entangled with a visual rewrite. (A) and (B) both merge them in flight.
4. **The test floor works for us instead of against us.** `MIN_IOS_TESTS` rises with each ported
   lane while the shipped pins are still valid, so the ~330 view-coupled tests stay green
   throughout the port and only come due at the single removal commit.

**First three tasks, bite-sized**

| # | task | scope | verification |
|---|---|---|---|
| 1 | Merge `worthy-habits`' non-visual set onto `ui-ux-audit-polish`: `2aa42d6` (`HabitsService`, `SchemaV5`, `TitheMigrationPlan`), `982b25f` (`isBindingSchemaLive` no-op guard), `6d97832` (isolation sweep), `0f78232` (`HabitCategory` copy). No view files. | 4 commits, 0 mainline conflicts (§3.4) | `MIN_IOS_TESTS` 1321 → 1345+; `HabitsIsolationTests` green; **schema migration is a founder hard-stop — stage V5 behind `isBindingSchemaLive`, do not enable** |
| 2 | Merge `tabs-surfaces`' backend set onto mainline: `9d262d5` + `0b94355` (`backend/firestore.rules`, `backend/firestore-rules-tests/`, `SharedMoment.swift`, `CommunityFeedService`). No deploy. | 2 commits, 0 mainline conflicts | `MIN_BACKEND_TESTS` 99 → 104 (`scripts/ship-check.sh:1186`); emulator suite runs locally; **rules deploy is a separate founder item** |
| 3 | Split `9e47053` (Day-10) into its non-money half — `FitnessDebt.swift`, `FitnessStandingKind.alert` in `HomeStateResolver.swift:24`, and the four test files — and land that; stage the `SessionService.swift` + `FitnessExitDecisionView.swift` hunks as a written money-path proposal. | 1 commit + 1 proposal doc | `HomeStateResolverTests` + `FitnessDebtDayTenTests` green; `RedesignHomeStateTests`' `.alert` case now has a shipped counterpart; founder converts the proposal |

---

## 6 · Open items this recon did not settle

| item | why | label |
|---|---|---|
| **`TITHE.md` is stale on the amount range** — it states "$10 – $100" citing `OnboardingStore.swift:10`; the code reads `TitheAmountPolicy.cap = 200` at `OnboardingStore.swift:27` (founder ruling F2a, re-ruled 2026-08-13). Per `TITHE.md`'s own precedence rule the code wins and `TITHE.md` is the bug — needs a dated correction. | doc-vs-code conflict found while checking the redesign clamp | [V] |
| `setData`'s four storage claims | flagged in `progress.md` as NOT-YET-CHECKED; a separate memo reports 1 FALSE / 3 PARTLY TRUE and counsel flags (privacy manifest vs "on device"; delete leaves history + billing; Export has no implementation) | [A] |
| `schedPerm` full-screen takeover vs mainline's deliberate banner (`ScheduleMonthView.swift:122-146`) | design-vs-shipped disagreement, not a bug | [V] |
| `AppSelectionScreen`'s `Set<String>` vs FamilyControls opaque tokens | no round-trip exists; needs a design answer, not a mapper | [V] |
| `e322721` (`OnboardingState` + `StartingScheduleBuilder`) content | file diff not read in this pass | [N] |
| Whether `project.pbxproj` auto-merges cleanly *in Xcode* for any lane | textual merge is clean for 2 of 3; Xcode-level validity unverified | [N] |
| Polish-round carry-over: 7 `chevron.left` back controls, 3 AX5 residuals (`fulfill`, `habHold`, `commitReview`), 3 MEDIUM, 5 LOW | from the scoped re-review `61c9585` | [A] |
