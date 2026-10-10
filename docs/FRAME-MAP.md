# Frame to view map

Each frame in `design_handoff_tithe_launch/screenshots/<board>/` and the SwiftUI view that
draws it. Used by `screen-fix` and `ui-sweep`.

Mapped 2026-10-10 at lane head `ef5a3ae8` by grep of structs and live call sites. No pixel
comparison was done: "maps to" means the view is the one that draws that screen, not that it
matches the frame. Line numbers drift; re-grep the struct before relying on one.

- `R/` = `Tithe/Screens/Redesign/`, `I/` = `Tithe/Screens/Redesign/Integration/`.
- **Conf**: clear (a filename, doc or code symbol supports it), probable (indirect), none.
- **Live**: RD (the redesign view is what a member sees in Release), LEGACY (a pre-redesign
  view is what a member sees), DBG (a redesign view exists but only the Debug router reaches
  it), older (the redesign view is live but still draws the pre-handoff chrome).

## home (14)

| Frame | View and state | Conf | Live |
|---|---|---|---|
| H1 Screen Time off | `R/HomeScreen.swift` `RedesignHomeScreen`, `.shieldFailure` | clear | RD |
| H2 Complete transfer | same, `.actionOutstanding` | clear | RD |
| H2b The 7 days passed | same, `.actionOutstanding` lapsed variant | clear | RD |
| H3 Active | same, `.sessionActive` | clear | RD, covered by the shield cover |
| H4 Starting soon | `R/HomeCommitFlowScreens.swift` `HomeSoonScreen` | clear | RD |
| H5 Came back to you | same file, `HomeReclaimedScreen` | clear | RD, covered by the terminal cover |
| H6 On its way | `R/ObPendingScreen.swift` `ObPendingScreen` | clear | RD |
| H7 Settled | `RedesignHomeScreen`, `.transferSettled` | clear | RD |
| H8 Upcoming | `RedesignHomeScreen`, `.upcomingRelevant` | clear | RD |
| H9 Unreadable | `RedesignHomeScreen`, `.unreadable` | clear | RD |
| H10 Empty | `RedesignHomeScreen`, `.empty` | clear | RD |
| H11 Idle full | `R/HomeIdleScreen.swift` `HomeIdleScreen`, `.idle` | clear | RD |
| H11 Carried | `HomeIdleScreen` with `RedesignFitnessStanding.carried` (`HomeCarriedStandingCard`) | clear | RD |
| H12 Carried alert | `HomeIdleScreen` with `RedesignFitnessStanding.alert` (`HomeCarriedAlertCard`) | clear | RD |

H2 and H2b: the code follows the founder's later v2 pictures (full-bleed), not these framed
PNGs (`R/HomeScreen.swift:262-269`).

## universal (7)

| Frame | View and state | Conf | Live |
|---|---|---|---|
| U1 Home Screen Time revoked | `RedesignHomeScreen` `.shieldFailure` (same as H1) | clear | RD |
| U2 Active Screen Time revoked | `R/CommitFlowSessionScreens.swift` `ShieldScreen`, paused state | clear | RD |
| U3 Active offline | `ShieldScreen`, `offlineNotice(isOnline:)` | clear | RD |
| U4 Clarity Health revoked | none | none | first update |
| U5 Community first day | none (superseded by M0) | none | first update |
| U6 Your Data unreadable | none | none | first update |
| U7 Transfer pending offline | `R/ConsequenceScreens.swift` `ConsequenceConfirmScreen`, `Variant.claim` offline | probable | RD |

## session (28)

| Frame | View and state | Conf | Live |
|---|---|---|---|
| S1 Terms | `R/SessionSetupScreen.swift` `SetupTermsScreen`, hosted by `Tithe/Screens/SessionSetupView.swift` `SessionSetupView(boardLayout: true)` | clear | RD skin over a legacy host |
| S1h Health | `R/PermissionsScreen.swift` `PermissionsScreen`, step `.health` | clear | RD |
| S2 Where it redirects | `R/CommitFlowSessionScreens.swift` `CommitPathsScreen` | clear | RD |
| S3 Review | same file, `CommitReviewScreen` | clear | RD |
| S5 Shield | same file, `ShieldScreen` (`I/RedesignShieldFlow.swift`) | clear | RD |
| S6 Reclaimed | `R/SessionExitScreens.swift` `SessionCompleteScreen` | clear | RD |
| S7 Keep this shape | `Tithe/Screens/Home/HomeView.swift` `savePresetSheet` | probable | LEGACY |
| E1 Gate 1 | `R/CommitFlowSessionScreens.swift` `CommitUnlockScreen` | clear | RD |
| E2 Gate 2 | `R/SessionExitScreens.swift` `ExitPendingScreen` | clear | RD |
| E3 Gate 3 Future, E3 Gate 3 Philanthropy | `R/SessionExitScreens.swift` `ExitConfirmScreen` | clear | RD |
| E4 Future, E4 Philanthropy | `R/ConsequenceScreens.swift` `ConsequenceConfirmScreen` (`.claim` / `.given`) | clear | RD |
| E5 Gift not completed | `R/ConsequenceScreens.swift` `GiftIncompleteScreen` | clear | RD, legacy fallback remains |
| E6 Fitness decision | `R/SessionExitScreens.swift` `FitnessExitScreen` | clear | RD |
| E7 Earn back | `R/ConsequenceScreens.swift` `EarnBackScreen` | clear | RD |
| E8 Carried | `R/ConsequenceScreens.swift` `ConsequenceCarriedScreen` | clear | RD |
| E8b Settled | `R/ConsequenceScreens.swift` `ConsequenceCompletedScreen` | clear | RD |
| E8c Passed | `ConsequenceCarriedScreen`, expired state | probable | RD |
| E9 Shield alert | `R/ConsequenceScreens.swift` `ShieldRestoreFailedSheet` | clear | RD |
| B4 Fulfil linked, not linked, Philanthropy, Checking | `R/ObligationScreens.swift` `FulfillScreen` (four states) | clear | RD |
| B7 Ledger, B7 Ledger empty | `R/ObligationScreens.swift` `LedgerScreen`, `State.rows` | clear | RD |
| B7 Ledger unreadable | `LedgerScreen`, `State.unreadable` | clear | RD |
| B8 Settle another way | `R/ObligationScreens.swift` `ObDebtSettleScreen` | clear | RD |

Most session and consequence files are money path (DEC-042): visual changes only, and ask first.

## onboarding (39)

Container: `I/RedesignOnboardingContainerView.swift`.

| Frame | View | Conf | Live |
|---|---|---|---|
| 01 to 05 Beats | `R/ManifestoScreen.swift` `ManifestoScreen` | clear | RD |
| 06 Thesis | `R/ThesisScreen.swift` `ThesisScreen` | clear | out of the flow (DEC-036) |
| 07 Problem | `R/ProblemScreen.swift` `ProblemScreen` | clear | out of the flow |
| 08 Tagline | `R/TaglineScreen.swift` `TaglineScreen` | clear | out of the flow |
| 09 How it works | `R/HowItWorksScreen.swift` `HowItWorksScreen` | clear | RD |
| 10 What do you value | `R/ForkScreen.swift` `ForkScreen` | clear | older |
| 11, 12, 13 Nothing is lost | `R/PathConcreteScreen.swift` `PathConcreteScreen(path:)` | clear | older |
| 14, 15, 16 Your Tithe | `R/TheDealScreen.swift` `TheDealScreen(path:)` | clear | older |
| 17 Audit intro | `R/AuditIntroScreen.swift` | clear | older |
| 18 Which takes the most | `R/AuditPlatformsScreen.swift` | clear | older |
| 19 What did it give back | `R/AuditRatingsScreen.swift` | clear | older |
| 20 What do you want back | `R/AuditCommitmentsScreen.swift` | clear | older |
| 21 Noted | `R/AuditNotedScreen.swift` | clear | older |
| 22 The threshold | `R/SignInScreen.swift` `SignInScreen` (with `EmailAuthSheet`) | clear | older |
| 23, 24, 25, 26 Permissions | `R/PermissionsScreen.swift` `PermissionsScreen`, steps `.screenTime`, `.notifications`, `.health`, `.done` | clear | older |
| 27 What gets shielded | `R/AppSelectionScreen.swift` | clear | older |
| 28 Set your Tithe | `R/AmountFutureScreen.swift` `AmountFutureScreen`, `AmountCauseScreen` | clear | older |
| 29 Where does your Tithe go | `R/LinkChooseScreen.swift` | clear | older |
| 30 Which account does it leave from | `R/LinkCheckingScreen.swift` | probable | older |
| 31 Link consent | `R/LinkConsentScreen.swift` | clear | older; strings counsel-locked |
| 32 Linked | `R/LinkCompleteScreen.swift` | clear | older |
| 33 How do you want it measured | `R/FitGoalScreen.swift` | clear | older |
| 34 How much | `R/FitTargetScreen.swift` | clear | older |
| 35 Which cause | `R/CharityPickerScreen.swift` | clear | built, unreachable at launch (DEC-040) |
| 36 Paywall | `R/PaywallScreen.swift` `PaywallScreen` | clear | older |
| 37 A few questions | `Tithe/Screens/Schedules/StartingScheduleFlowView.swift` `StartingScheduleFlowView(onSuede: true)` | clear | LEGACY, no redesign view exists |
| 38 Your schedule | `R/StartingScheduleScreen.swift` | clear | older |
| 39 Enter | `R/CelebrationScreen.swift` `CelebrationScreen` | clear | older design |

## schedule-clarity (18)

| Frame | View and state | Conf | Live |
|---|---|---|---|
| D1 Week board, D2 Nothing scheduled, D3 Calendar access off, D4 Unreadable | `R/ScheduleScreen.swift` `RedesignScheduleScreen.State` `.normal`, `.empty`, `.permission`, `.unreadable` | clear | RD |
| L1 The record full, L2 Empty, L3 Unreadable | `R/ClarityScreen.swift` `RedesignClarityScreen.State` `.normal`, `.empty`, `.unreadable` | clear | RD |
| L4 Audit | `Tithe/Screens/AuditRetakeView.swift` `AuditRetakeView` | probable | LEGACY |
| K1 Habits, K2 Nothing chosen, K3 Unreadable | `R/HabitsScreens.swift` `RedesignHabitsScreen` `.habits`, `.empty`, `.unreadable` | clear | RD |
| K4, K5, K6 Quiz 1 to 3 | same struct, `.quizValues`, `.quizWeighs`, `.quizPace` | clear | RD |
| K6p Proposed | same, `.proposal` | clear | RD |
| K7 The library | same, `.addLibrary` | clear | RD |
| K8 Write your own | same, `.custom` | clear | RD |
| K9 When | same, `.cue` | probable | RD |

## community-settings (24)

| Frame | View | Conf | Live |
|---|---|---|---|
| M0 Coming soon | `R/CommunityScreen.swift` `RedesignCommunityPlaceholder` | clear | RD |
| M0b After invites | none (ruled out, DEC-037) | none | not at launch |
| M1 Members this week | `R/CommunityScreen.swift` `RedesignCommunityScreen.State.normal` | clear | post-launch |
| M2 Quiet | same, `.quiet` | clear | post-launch |
| M2u Unreadable | none | none | post-launch |
| M3 Piece | `Tithe/Screens/Community/CommunityPieceReaderView.swift` | probable | post-launch |
| T1 Settings unclipped | live `Tithe/Screens/SettingsView.swift` `SettingsView`; redesign `R/ProfileScreen.swift` `RedesignProfileScreen` | clear | LEGACY (redesign DBG) |
| T2 Schedules, T2 Schedules empty | `Tithe/Screens/Schedules/ScheduleListView.swift` | probable | LEGACY |
| T2e New schedule | `Tithe/Screens/Schedules/ScheduleEditorView.swift` | probable | LEGACY |
| T9 Where it goes | `Tithe/Screens/Screen6_Redirect.swift` `MethodSwitcherSheet` | probable | LEGACY |
| T9c Your cause | `Screen6_Redirect.swift` `Screen9C_CharityPicker` | probable | LEGACY |
| T9f Fitness goal | `Screen6_Redirect.swift` `FitnessGoalEditorSheet` | probable | LEGACY |
| T10 Monthly standard, T10r Remove standard | `Screen6_Redirect.swift` `MonthlyStandardEditorSheet` | probable | LEGACY |
| T11 Checking account | `SettingsView` linked-account section and `Tithe/Views/PlaidLinkView.swift`; redesign `R/SettingsScreens.swift` `SettingsRecordScreen(.setLinked)` | probable | LEGACY (redesign DBG) |
| T12 Remove linked | `SettingsView` confirmation dialog | probable | LEGACY |
| Sign out | `SettingsView` dialog | probable | LEGACY |
| Delete account | `SettingsView` dialog; redesign `R/SettingsScreens.swift` `SettingsDeleteScreen` | probable | LEGACY (redesign DBG) |
| Delete failed | `SettingsView` alert | probable | LEGACY |
| Your data | `SettingsRecordScreen(.setData)` | clear | DBG only |
| T15 Audit history | `Tithe/Screens/AuditHistoryView.swift` | probable | LEGACY |
| T17 Time reclaimed | `Tithe/Screens/SessionHistoryView.swift`; redesign `SettingsRecordScreen(.setHistory)` | probable | LEGACY (redesign DBG) |
| T18 Legal | `Tithe/Views/PrivacyPolicyView.swift`, `TermsOfServiceView.swift`, `LegalWebView.swift` | probable | LEGACY |

## system (30)

| Frame | View | Conf | Live |
|---|---|---|---|
| G0 Splash | `Tithe/Screens/SplashView.swift` `SplashView` | clear | LEGACY |
| G1 Storage | `Tithe/Views/StoreUnavailableView.swift` | clear | LEGACY |
| G2 Sign in again | `Tithe/Screens/Auth/SignInView.swift` `SignInView` | clear | LEGACY |
| G2e Create with email, Sign in with email, Refused, Reset sent | `Tithe/Screens/Auth/EmailAuthSheet.swift` `EmailAuthSheet` (four states) | clear | live |
| G3 Paywall again | `Tithe/Screens/Paywall/PaywallView.swift` `PaywallView` | clear | LEGACY; swap to `PaywallScreen` is a staged proposal |
| G5 Screen Time gate | `R/GateScreenTimeScreen.swift` `GateScreenTimeScreen` | clear | RD |
| G6 Revoked mid-session | `Tithe/Views/ReAuthorizationModalView.swift` | probable | LEGACY |
| R6 Refused start | Home notice in `RedesignHomeScreen` (`CopyBank.Obligation.refusalNotice`) | probable | RD notice, not a screen |
| R7 Reversed | `CopyBank.Obligation.withdrawnNotice`; drawing view not traced | probable | not checked |
| X1 Lock Screen | `TitheWidgets/TitheWidgetsBundle.swift` `LockScreenSessionView` | clear | widget target |
| X1 Dynamic Island, X1 Compact | `TitheSessionLiveActivity` in the same file | clear | widget target |
| X2 Inline, Rectangular widget, Small widget | `TitheWidgetsBundle.swift` `LedgerWidgetView` | clear | widget target |
| X3 Shield in session, scheduled, Fitness | `ShieldConfigExtension/ShieldConfigurationProvider.swift` with `Tithe/ShieldCopy.swift` | probable | extension; text only, cannot match the drawn card |
| X6 Watch ready, reclaiming, reclaimed, not set up | `TitheWatch/TitheWatchApp.swift` `WatchSessionView` | clear | watch target |
| X7 Complete, Reminder, Summary, Trial, Lapsed | not a view: `Tithe/Services/NotificationService.swift` | none | notification strings |

## Frames with no view

U4, U5, U6 (first update); M0b (ruled out); M2u (post-launch); the five X7 frames
(notification strings). No struct of their own, drawn inside `SettingsView` dialogs: T12
Remove linked, Sign out, Delete failed, T10r Remove standard. Weak: R7 Reversed, S7 Keep this
shape.

## Live screens with no frame

`AuditCheckInView`, `UpsellModalView`, `ReceiptView`, `DonationOpenFailedView`,
`PlaidLinkView`, `ScheduleMonthView`, `ScheduleDayView`; through legacy Settings:
`CalendarChooserView`, `HabitsView` (with `AddHabitSheet`), `ValuesQuizContainerView`,
`PresetsManagementView`, `AuditDetailView`. Redesign structs with no frame and no live call
site found: `ShieldConfirmScreen`, `ShieldEndedScreen`.

## Notes

- Filenames that share an ID (H11 x2, T2 x2, B4 x4, B7 x3, E3 x2, E4 x2, G2e x4, X1 x3,
  X2 x3, X3 x3, X6 x4, X7 x5) are state variants, not conflicts.
- `.planning/audit-intake/mockups-png/` (36 August mockups) is superseded as a set by this
  handoff.
- The frame map in `.planning/plans/2026-09-27-design-handoff-launch-plan.md` is stale at
  this head for H2b, S1, E5, E6, E7, E9, B7 unreadable, U2, U3, U7 and M0.
