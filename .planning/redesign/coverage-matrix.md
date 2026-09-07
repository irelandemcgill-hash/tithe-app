# Redesign coverage matrix — all 99 prototype nodes

As of `ed2ab50` (branch `redesign-2026-09`). Numbers are from a single re-run of
`_claude_code/tools/compare.mjs --all` against the existing `build/shots/` set on
2026-09-07 (no recapture) — 99 rows, **75 within the FD-11 gate (photo 4.5 / text 2.5)**,
24 over. Against the design drop's own published gate (`05-VISUAL-VERIFICATION.md §1`:
photo 2.0 / text 1.0) only **16 of 99** pass; every number below is measured.

Column notes: `copy pin` = the node id appears in an assertion in the branch's pin
suite. `A11y checked` = this review captured and read it at Dynamic Type L / XL / AX5.
`Attribution` is only filled where a screen is over gate. `Integration dependency` is
the shipped service or state the screen will need when it is wired past the DEBUG router
— **not-yet-checked** against those services in every case; nothing on this branch calls one.

| node | phase | file | diff % | tier | gate | attribution class | copy pin | A11y checked | divergences reported | integration dependency |
|---|---|---|---|---|---|---|---|---|---|---|
| `splash` | Phase 1 Cold Start | `Screens/SplashView.swift` (shipping, **unchanged on this branch** — the only node of the 99 not rebuilt) | 0.3 | photo | ✓ | — | y | n | — | none (reuses shipping SplashView) |
| `gateScreenTime` | Phase 1 Cold Start | `GateScreenTimeScreen.swift` | 1.68 | text | ✓ | — | y | n | — | Screen Time (FamilyControls) re-authorization |
| `manifesto` | Phase 2 Onboarding | `ManifestoScreen.swift` | 2.74 | photo | ✓ | — | y | n | outline pill alpha 0.55 (02-TOKENS §5 names one value, markup draws five) | none |
| `thesis` | Phase 2 Onboarding | `ThesisScreen.swift` | 1.33 | photo | ✓ | — | y | n | — | none |
| `problem` | Phase 2 Onboarding | `ProblemScreen.swift` | 2.93 | photo | ✓ | — | y | n | — | none |
| `tagline` | Phase 2 Onboarding | `TaglineScreen.swift` | 1.69 | photo | ✓ | — | y | n | — | none |
| `howItWorks` | Phase 2 Onboarding | `HowItWorksScreen.swift` | 3.02 | photo | ✓ | — | y | n | — | none |
| `fork` | Phase 2 Onboarding | `ForkScreen.swift` | 2.5 | photo | ✓ | — | y | n | — | none |
| `pathConcrete` | Phase 2 Onboarding | `PathConcreteScreen.swift` | 1.69 | photo | ✓ | — | y | n | — | none |
| `theDeal` | Phase 2 Onboarding | `TheDealScreen.swift` | 2.53 | photo | ✓ | — | y | n | — | none |
| `auditIntro` | Phase 2 Onboarding | `AuditIntroScreen.swift` | 1.81 | photo | ✓ | — | y | n | — | none |
| `auditPlatforms` | Phase 2 Onboarding | `AuditPlatformsScreen.swift` | 2.49 | text | ✓ | — | y | n | — | AuditService |
| `auditRatings` | Phase 2 Onboarding | `AuditRatingsScreen.swift` | 2.27 | text | ✓ | — | y | n | — | AuditService |
| `auditCommitments` | Phase 2 Onboarding | `AuditCommitmentsScreen.swift` | 2.34 | text | ✓ | — | y | n | — | AuditService |
| `auditNoted` | Phase 2 Onboarding | `AuditNotedScreen.swift` | 2.0 | photo | ✓ | — | y | n | — | AuditService |
| `signIn` | Phase 2 Onboarding | `SignInScreen.swift` | 1.48 | photo | ✓ | — | y | n | bespoke Apple/email pills — hand-rolled, not TithePillButton (F-5) | AuthService (Apple + email) |
| `permissions` | Phase 2 Onboarding | `PermissionsScreen.swift` | 2.26 | text | ✓ | — | y | n | D11 ground #2B1F14 vs #1E1515 (Color(hex:) minted, F-4) | Screen Time, HealthKit, notifications |
| `appSelection` | Phase 2 Onboarding | `AppSelectionScreen.swift` | 3.37 | text | **✗** | OTHER — back glyph F-2; UNATTRIBUTED | y | n | — | Screen Time (FamilyActivityPicker) |
| `amountFuture` | Phase 3 Future Branch | `AmountFutureScreen.swift` | 4.18 | text | **✗** | unknown (pre-Phase-9 report lost); back glyph F-2 applies | y | n | — | Plaid link + Dwolla read models, amount policy |
| `linkChoose` | Phase 3 Future Branch | `LinkChooseScreen.swift` | 2.93 | text | **✗** | unknown (pre-Phase-9 report lost); back glyph F-2 applies | y | n | — | Plaid link + Dwolla read models, amount policy |
| `linkChecking` | Phase 3 Future Branch | `LinkCheckingScreen.swift` | 1.72 | text | ✓ | — | y | n | — | Plaid link + Dwolla read models, amount policy |
| `linkConsent` | Phase 3 Future Branch | `LinkConsentScreen.swift` | 4.27 | text | **✗** | unknown (pre-Phase-9 report lost); back glyph F-2 applies | y | n | CTA string divergence vs CopyBank.WitnessConsent (pinned) | Plaid link + Dwolla read models, amount policy |
| `linkComplete` | Phase 3 Future Branch | `LinkCompleteScreen.swift` | 1.74 | text | ✓ | — | y | n | — | Plaid link + Dwolla read models, amount policy |
| `fitGoal` | Phase 3 Fitness Branch | `FitGoalScreen.swift` | 2.33 | text | ✓ | — | y | n | — | HealthKit read models, amount policy |
| `fitTarget` | Phase 3 Fitness Branch | `FitTargetScreen.swift` | 3.78 | text | **✗** | unknown (pre-Phase-9 report lost); back glyph F-2 applies | y | n | — | HealthKit read models, amount policy |
| `amountCause` | Phase 3 Philanthropy Branch | `AmountFutureScreen.swift` | 4.21 | text | **✗** | unknown (pre-Phase-9 report lost); back glyph F-2 applies | y | n | — | DonationService / charity catalogue |
| `charityPicker` | Phase 3 Philanthropy Branch | `CharityPickerScreen.swift` | 8.09 | text | **✗** | OTHER — back glyph is chevron.left where the markup draws Lucide arrow-left (review F-2); UNATTRIBUTED | y | n | — | DonationService / charity catalogue |
| `paywall` | Phase 4 Convergence | `PaywallScreen.swift` | 3.59 | text | **✗** | unknown (pre-Phase-9 report lost); back glyph F-2 applies | y | n | — | StoreKit (SubscriptionService) |
| `startingSchedule` | Phase 4 Convergence | `StartingScheduleScreen.swift` | 1.51 | text | ✓ | — | y | n | — | ScheduleService |
| `celebration` | Phase 4 Convergence | `CelebrationScreen.swift` | 1.61 | photo | ✓ | — | y | n | — | ScheduleService |
| `homeFailure` | Phase 5 Home | `HomeScreen.swift` | 2.02 | photo | ✓ | — | n | n | — | SessionService/SessionPhase, HomeStateResolver, obligation engine, Plaid/Dwolla read models |
| `obOutstanding` | Phase 5 Home | `HomeScreen.swift` | 5.64 | photo | **✗** | photography placeholder | n | n | — | SessionService/SessionPhase, HomeStateResolver, obligation engine, Plaid/Dwolla read models |
| `obDayTen` | Phase 5 Home | `HomeScreen.swift` | 4.46 | photo | ✓ | — | n | n | — | SessionService/SessionPhase, HomeStateResolver, obligation engine, Plaid/Dwolla read models |
| `homeActive` | Phase 5 Home | `HomeScreen.swift` | 7.14 | photo | **✗** | photography placeholder (660-770pt band, 13,481px) | n | y | — | SessionService/SessionPhase, HomeStateResolver, obligation engine, Plaid/Dwolla read models |
| `homeSoon` | Phase 5 Home | `HomeCommitFlowScreens.swift` | 4.09 | photo | ✓ | — | n | n | — | SessionService/SessionPhase, HomeStateResolver, obligation engine, Plaid/Dwolla read models |
| `homeReclaimed` | Phase 5 Home | `HomeCommitFlowScreens.swift` | 2.56 | photo | ✓ | — | n | n | — | SessionService/SessionPhase, HomeStateResolver, obligation engine, Plaid/Dwolla read models |
| `obPending` | Phase 5 Home | `ObPendingScreen.swift` | 1.62 | photo | ✓ | — | n | n | — | SessionService/SessionPhase, HomeStateResolver, obligation engine, Plaid/Dwolla read models |
| `obVerified` | Phase 5 Home | `HomeScreen.swift` | 4.61 | photo | **✗** | per-glyph + 0.40 border stroke now registering (Task 0(b)) | n | n | outline pill alpha 0.40 | SessionService/SessionPhase, HomeStateResolver, obligation engine, Plaid/Dwolla read models |
| `homeIdle` | Phase 5 Home | `HomeIdleScreen.swift` | 2.14 | photo | ✓ | — | y | y | — | SessionService/SessionPhase, HomeStateResolver, obligation engine, Plaid/Dwolla read models |
| `homeEmpty` | Phase 5 Home | `HomeScreen.swift` | 4.99 | text | **✗** | unknown (pre-Phase-9 report lost) | n | n | — | SessionService/SessionPhase, HomeStateResolver, obligation engine, Plaid/Dwolla read models |
| `homeUnreadable` | Phase 5 Home | `HomeScreen.swift` | 4.45 | text | **✗** | per-glyph + 0.40 border stroke now registering (Task 0(b)) | n | n | outline pill alpha 0.40 | SessionService/SessionPhase, HomeStateResolver, obligation engine, Plaid/Dwolla read models |
| `sessionSetup` | Phase 6 Session Loop | `SessionSetupScreen.swift` | 3.58 | text | **✗** | unknown (pre-Phase-9 report lost) | y | n | prose divergence; 3h fixture | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `commitPaths` | Phase 6 Session Loop | `CommitFlowSessionScreens.swift` | 2.83 | text | **✗** | unknown (pre-Phase-9 report lost) | y | n | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `commitReview` | Phase 6 Session Loop | `CommitFlowSessionScreens.swift` | 2.78 | text | **✗** | unknown (pre-Phase-9 report lost) | y | y | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `sessionSetupDark` | Phase 6 Session Loop | `SessionSetupScreen.swift` | 3.58 | text | **✗** | unknown (pre-Phase-9 report lost); pixel-identical to sessionSetup 40-836pt | y | n | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `sessionActive` | Phase 6 Session Loop | `CommitFlowSessionScreens.swift` | 1.66 | text | ✓ | — | y | n | routes to shield panel per markup | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `shield` | Phase 6 Session Loop | `CommitFlowSessionScreens.swift` | 1.66 | text | ✓ | — | y | y | CTA 338 vs 272 spec | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `shieldConfirm` | Phase 6 Session Loop | `ShieldPhaseScreens.swift` | 2.02 | text | ✓ | — | y | n | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `shieldEnded` | Phase 6 Session Loop | `ShieldPhaseScreens.swift` | 1.32 | text | ✓ | — | y | n | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `commitUnlock` | Phase 6 Session Loop | `CommitFlowSessionScreens.swift` | 3.68 | text | **✗** | unknown (pre-Phase-9 report lost) | y | n | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `exitPending` | Phase 6 Session Loop | `SessionExitScreens.swift` | 0.84 | text | ✓ | — | y | n | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `exitConfirm` | Phase 6 Session Loop | `SessionExitScreens.swift` | 0.74 | text | ✓ | — | y | y | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `sessionComplete` | Phase 6 Session Loop | `SessionExitScreens.swift` | 1.36 | photo | ✓ | — | y | y | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `fitnessExit` | Phase 6 Session Loop | `SessionExitScreens.swift` | 2.05 | text | ✓ | — | y | n | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `conseqActive` | Phase 6 Session Loop | `ConsequenceScreens.swift` | 1.32 | text | ✓ | — | y | n | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `conseqCompleted` | Phase 6 Session Loop | `ConsequenceScreens.swift` | 0.92 | text | ✓ | — | y | n | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `conseqExpired` | Phase 6 Session Loop | `ConsequenceScreens.swift` | 1.09 | text | ✓ | — | y | n | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `conseqConfirm` | Phase 6 Session Loop | `ConsequenceScreens.swift` | 1.68 | text | ✓ | — | y | n | — | SessionService/SessionPhase, consequence + settlement services, Screen Time shield |
| `obLapsed` | Phase 7 Obligation | `ObligationScreens.swift` | 1.95 | text | ✓ | — | y | n | — | obligation engine |
| `obDebtSettle` | Phase 7 Obligation | `ObligationScreens.swift` | 1.24 | text | ✓ | — | y | n | gutter 34 | Day-10 debt engine |
| `fulfill` | Phase 7 Obligation | `ObligationScreens.swift` | 2.5 | text | ✓ | — | y | y | footnote order | settlement service (attested transfer) |
| `ledger` | Phase 7 Obligation | `ObligationScreens.swift` | 1.32 | text | ✓ | — | y | n | — | obligation ledger read model |
| `schedNormal` | Phase 8 Other Tabs | `ScheduleScreen.swift` | 1.7 | text | ✓ | — | y | n | — | ScheduleService / EventKit |
| `schedEmpty` | Phase 8 Other Tabs | `ScheduleScreen.swift` | 1.2 | text | ✓ | — | y | n | — | ScheduleService / EventKit |
| `schedPerm` | Phase 8 Other Tabs | `ScheduleScreen.swift` | 1.41 | text | ✓ | — | y | n | — | EventKit permission |
| `schedUnread` | Phase 8 Other Tabs | `ScheduleScreen.swift` | 1.95 | text | ✓ | — | y | n | — | ScheduleService (store unreadable) |
| `clarNormal` | Phase 8 Other Tabs | `ClarityScreen.swift` | 2.55 | text | **✗** | Clarity family — ledger records 'no source for a nudge' | y | n | — | Clarity aggregates |
| `clarEmpty` | Phase 8 Other Tabs | `ClarityScreen.swift` | 1.82 | text | ✓ | — | y | n | — | Clarity aggregates |
| `clarUnread` | Phase 8 Other Tabs | `ClarityScreen.swift` | 2.06 | text | ✓ | — | y | n | — | Clarity aggregates |
| `commNormal` | Phase 8 Other Tabs | `CommunityScreen.swift` | 2.56 | photo | ✓ | — | y | n | — | Firestore community feed |
| `commQuiet` | Phase 8 Other Tabs | `CommunityScreen.swift` | 1.43 | photo | ✓ | — | y | n | — | Firestore community feed |
| `clarHabits` | Phase 9 Worthy Habits | `ClarityScreen.swift` | 3.84 | text | **✗** | Clarity family | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habQuizValues` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 1.32 | text | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habQuizWeighs` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 1.15 | text | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habQuizPace` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 1.33 | text | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habProposal` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 2.06 | text | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habView` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 1.93 | text | ✓ | — | y | n | 'Add a habit' outlineDark was invisible on paper — fixed with two markup-exact styles | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habAdd` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 2.48 | text | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habCustom` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 1.18 | text | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `clarHabitsUnset` | Phase 9 Worthy Habits | `ClarityScreen.swift` | 4.43 | text | **✗** | Clarity family (geometry-on-reference + 0.53% tab-bar floor + per-glyph set-width) | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habQuizUnanswered` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 1.17 | text | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habNone` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 2.32 | text | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habAll` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 2.3 | text | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habEmpty` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 0.69 | text | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habUnreadable` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 1.15 | text | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habViewLight` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 2.85 | photo | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habBind` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 3.2 | text | **✗** | 0.5pt program-wide registration offset | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habViewBound` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 2.04 | text | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `clarHabitsBound` | Phase 9 Worthy Habits | `ClarityScreen.swift` | 4.01 | text | **✗** | Clarity family | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `homeActiveBound` | Phase 9 Worthy Habits | `HomeScreen.swift` | 6.98 | photo | **✗** | photography placeholder (carried from homeActive) | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habHold` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 1.87 | text | ✓ | — | y | y | FD-5 line applied to prototype source (d17c2e8); reference regenerated | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habHoldClear` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 1.17 | text | ✓ | — | y | n | — | HabitsService, SessionService (bound sessions), Screen Time shield |
| `habLifted` | Phase 9 Worthy Habits | `HabitsScreens.swift` | 0.96 | photo | ✓ | — | y | n | FD-5 ceiling sub 'Three of five marked, on your word.' has no node (designer gap) | HabitsService, SessionService (bound sessions), Screen Time shield |
| `profile` | Phase 10 Settings | `ProfileScreen.swift` | 2.62 | photo | ✓ | — | y | n | chevron viewBox; 'Sign out' pill 0.80 ink; profileMeta props default | AuthService |
| `setLinked` | Phase 10 Settings | `SettingsScreens.swift` | 1.29 | text | ✓ | — | y | n | — | Plaid/Dwolla read models |
| `setPresets` | Phase 10 Settings | `SettingsScreens.swift` | 0.79 | text | ✓ | — | y | n | — | ScheduleService |
| `setHistory` | Phase 10 Settings | `SettingsScreens.swift` | 1.03 | text | ✓ | — | y | y | — | SessionService history |
| `setData` | Phase 10 Settings | `SettingsScreens.swift` | 2.19 | text | ✓ | — | y | n | 10-settings.md CAPS row values vs sentence case in source | ALL FOUR STORAGE CLAIMS UNVERIFIED (see review §3) |
| `setDelete` | Phase 10 Settings | `SettingsScreens.swift` | 1.48 | text | ✓ | — | y | y | 02-TOKENS §5 Destructive row: rouge FILL + paper ink per markup, not clear+rouge | account-deletion service |

## Roll-up

| phase | nodes | over gate |
|---|---|---|
| Phase 1 Cold Start | 2 | 0 |
| Phase 2 Onboarding | 16 | 1 |
| Phase 3 Future Branch | 5 | 3 |
| Phase 3 Fitness Branch | 2 | 1 |
| Phase 3 Philanthropy Branch | 2 | 2 |
| Phase 4 Convergence | 3 | 1 |
| Phase 5 Home | 11 | 5 |
| Phase 6 Session Loop | 17 | 5 |
| Phase 7 Obligation | 4 | 0 |
| Phase 8 Other Tabs | 9 | 1 |
| Phase 9 Worthy Habits | 22 | 5 |
| Phase 10 Settings | 6 | 0 |
| **total** | **99** | **24** |

Copy pins: 89 of 99 node ids appear in an assertion. A11y checked: 10 of 99.
