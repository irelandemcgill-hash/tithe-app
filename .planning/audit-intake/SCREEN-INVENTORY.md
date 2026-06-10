# Screen Inventory — Tithe iOS

Shared map for annotating the audit. Grouped by flow. File paths are relative to repo root
(`/Users/irelandmcgill/Tithe`). Onboarding order + conditional routing are authoritative
(from `OnboardingState.swift`); main-app nav specifics are confirmed per screen at intake.

> Annotate freely: mark each screen **edit / redesign / new element / new screen / leave as-is**.

---

## A. Onboarding (linear state machine — `OnboardingState.OnboardingScreen`)

Advances via `state.advance()`; conditional screens skip based on `selectedMethod`
(`.future` = savings, `.cause` = charity, `.wellbeing` = fitness) and `destinationType`.
Container: `OnboardingContainerView.swift`. Gates live in `TitheApp.swift`.

| # | Enum case | File | Purpose | Shows when |
|---|-----------|------|---------|-----------|
| 0 | `thesis` | `Screens/Screen1_Thesis.swift` | Opening thesis | always (no back) |
| 1 | `problem` | `Screens/Screen2_Problem.swift` | The problem | always |
| 2 | `tagline` | `Screens/Screen4_Tagline.swift` | Brand tagline beat | always |
| 3 | `intent` | `Screens/Screen5_Intent.swift` | Declare intents (multi-select) | always (progress bar starts) |
| 4 | `redirect` | `Screens/Screen6_Redirect.swift` | Choose method (future/cause/wellbeing) + destination | always |
| 5 | `algorithmAudit` | `Screens/AuditOnboardingView.swift` (+ multi-step, see F) | Algorithm Audit sub-flow | always (own internal back) |
| 6 | `signIn` | `Screens/Screen3_SignIn.swift` | Sign in with Apple | always |
| 7 | `familyControls` | `Screens/Screen7_FamilyControlsPriming.swift` | Family Controls priming | always |
| 8 | `appSelection` | `Screens/Screen8_AppSelection.swift` | Pick apps to lock | always |
| 9 | `amount` | `Screens/Screen9_Amount.swift` | Consequence amount | savings/charity only |
| 10 | `kycCollection` | `Screens/Screen9A_KYCCollection.swift` | KYC for verified Dwolla customer (SSN-last4/DOB/address) | savings (`.future`) only |
| 11 | `linkAccounts` | `Screens/Screen9B_LinkAccounts.swift` | Plaid link source + destination + ACH authorization | savings (`.future`) only |
| 12 | `healthKitPriming` | `Screens/Screen10_HealthKitPriming.swift` | HealthKit priming | fitness only |
| 13 | `fitnessConfig` | `Screens/Screen11_FitnessConfig.swift` | Steps/calories benchmark | fitness only |
| 14 | `notifications` | `Screens/Screen12_NotificationsPriming.swift` | Notifications priming | always (progress bar ends) |
| 15 | `paywall` | `Screens/Screen13_Paywall.swift` | Trial paywall (onboarding) | always |
| 16 | `startingSchedule` | `Screens/Schedules/StartingScheduleFlowView.swift` | Draft starting schedule (intake → reveal) | always (no back) |
| 17 | `celebration` | `Screens/Screen14_Celebration.swift` | Onboarding complete | always |

> Note the file-number ≠ enum-order drift (Screen3 = signIn at position 6, Screen4 = tagline at position 2). Trust the enum, not the filename.

---

## B. Main app (post-onboarding) — `TitheApp` Gate 4, TabView

| Surface | File | Purpose |
|---------|------|---------|
| App root / router | `TitheApp.swift`, `HomeView.swift` | Gates: onboarding → auth → trial-expired paywall → TabView |
| Dashboard tab | `Screens/DashboardView.swift`, `Screens/DashboardAuditCard.swift` | Home: quick focus, stats, audit card, habits |
| Community tab | `Screens/Community/CommunityView.swift` (+ `AggregateStatsView`, `FriendsListView`, `InviteLinkView`, `AmbientPresenceBackground`) | Community presence, friends, invites |
| Settings | `Screens/SettingsView.swift` | Account, linked accounts, method/destination, schedules, legal, haptics/sound |
| Founding member | `Screens/FoundingAcknowledgmentView.swift` | Founding-member acknowledgment (fullScreenCover) |

---

## C. Focus session lifecycle

| Screen | File | Purpose |
|--------|------|---------|
| Session setup | `Screens/SessionSetupView.swift` | Configure a custom session |
| Active session | `Screens/ActiveSessionView.swift` | Immersive focus timer (always-dark immersive tokens) |
| Early-exit decision | `Views/EarlyExitDecisionView.swift` | Break-early consequence decision (savings/charity) |
| Fitness exit decision | `Views/FitnessExitDecisionView.swift` | Break-early consequence (fitness) |
| Consequence confirm | `Views/ConsequenceConfirmationView.swift` | Confirm the consequence that landed |
| Re-authorization | `Views/ReAuthorizationModalView.swift` | Re-auth Family Controls |
| Session complete | `Screens/SessionCompleteView.swift` | Completion ritual |

---

## D. Schedules

| Screen | File | Purpose |
|--------|------|---------|
| Schedule list | `Screens/Schedules/ScheduleListView.swift` | All focus schedules |
| Schedule editor | `Screens/Schedules/ScheduleEditorView.swift` | Create/edit a schedule |
| Starting schedule flow | `Screens/Schedules/StartingScheduleFlowView.swift` | Onboarding draft-schedule + Settings entry |

---

## E. Habits

| Screen | File | Purpose |
|--------|------|---------|
| Habits | `Screens/Habits/HabitsView.swift` | Worthy habits list (expand/collapse) |
| Add habit | `Screens/Habits/AddHabitSheet.swift` | Add a habit (sheet) |
| Habit card | `Screens/Habits/DashboardHabitCard.swift` | Reusable habit card (checkbox) |
| Worthy habit prompt | `Screens/Habits/WorthyHabitPrompt.swift` | Habit prompt |

---

## F. Multi-step assessment flows

**Algorithm Audit** (onboarding step 5; manages own back nav):
`AuditOnboardingView`, `AuditPlatformSelectionView`, `AuditQuestionView`, `AuditCommitmentView`,
`AuditCheckInView`, `AuditDetailView`, `AuditHistoryView`, `AuditRetakeView`
(service: `AuditService`, `AuditQuestionBank`).

**Values Quiz** (confirm invocation point at intake):
`Quiz/ValuesQuizContainerView`, `Quiz/QuizScreen1_WhatMatters`, `Quiz/QuizScreen2_StressSources`,
`Quiz/QuizScreen3_Pace`, `Quiz/QuizScreen4_Results` (`Quiz/QuizViewModel`).

---

## G. Paywall / subscription

| Surface | File | Purpose |
|---------|------|---------|
| Onboarding paywall | `Screens/Screen13_Paywall.swift` | Trial start during onboarding |
| Trial-expired paywall | `Screens/Paywall/PaywallView.swift` | Hard paywall (Gate 3) |
| Plan card | `Screens/Paywall/PlanCardView.swift` | Reusable plan card |
| Upsell modal | `Screens/Paywall/UpsellModalView.swift` | In-app upsell |
| Trial banner | `Views/TrialBannerCardView.swift` | Trial-status banner |

---

## H. Ledger / history / legal / auth / calendar

| Surface | File |
|---------|------|
| Ledger (money history) | `Screens/LedgerView.swift` |
| Session history | `Screens/SessionHistoryView.swift` |
| Presets | `Screens/PresetsManagementView.swift`, `Views/PresetPillsRow.swift` |
| Terms / Privacy | `Views/TermsOfServiceView.swift`, `Views/PrivacyPolicyView.swift`, `Views/LegalWebView.swift` |
| Legal consent row | `Views/LegalConsentView.swift` |
| Auth (standalone) | `Screens/Auth/SignInView.swift` |
| Calendar chooser | `Views/CalendarChooserView.swift` |
| Plaid link | `Views/PlaidLinkView.swift` |

---

## Reusable components → see `DESIGN-TOKENS-CHEATSHEET.md`

`TitheContinueButton`, `TitheOnboardingScreen`, `TitheSelectionCard`, `TitheSelectionPill`,
`TitheConsentRow`, `TitheInfoSheet`, `TitheScreenWrapper`, `TitheLogo`, `PlanCardView`,
`PresetPillsRow`, `TrialBannerCardView`, `DashboardHabitCard`.
