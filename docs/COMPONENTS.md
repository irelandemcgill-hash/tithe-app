# Shared component to consumer map

Which screens draw each shared SwiftUI component, so an edit to a shared component can be
checked on every screen that shows it. Companion to `docs/FRAME-MAP.md` (DEC-026).

Mapped 2026-10-10 on `mods/setup` at `ef5a3ae8` (the same head FRAME-MAP was mapped at). No
build was run and nothing was looked at on a device. Every consumer below is a grep hit
(DEC-041); the frame IDs and live statuses are copied from `docs/FRAME-MAP.md`, not
re-verified. Line numbers drift: re-grep the declaration before relying on one.

## 1. How to use this file

1. Before editing a shared component, list its consumers from the tables below.
2. Re-grep to confirm (section 10 has the commands): this file goes stale with every commit.
3. Include every consumer's frame in the visual check, and ask first for any consumer marked **$**.

### Legend

- Paths: `C/R/` = `Tithe/Components/Redesign/`, `C/` = `Tithe/Components/`, `D/` =
  `Tithe/Design/`, `R/` = `Tithe/Screens/Redesign/`, `I/` = `Tithe/Screens/Redesign/Integration/`,
  `T/` = `Tithe/`.
- A consumer is written `` `TopLevelType` (File.swift) [frames · status] ``. The type is the
  top-level struct, class, enum or extension that contains the grep hit. Frames and status are
  that view's row in FRAME-MAP (RD, older, LEGACY, DBG, out of flow, post-launch and its other
  wordings, shortened).
- `[via X …]`: the containing type has no FRAME-MAP row of its own; X is the FRAME-MAP view
  that embeds it, found by following embed hits (`Type(`, `Type {`, `Type<`, `.modifier(`)
  upward and stopping at the first FRAME-MAP view. Each hop is a grep hit; the chain is static,
  not a runtime trace.
- `[shared, see its row]`: the consumer is itself a shared component in this file.
- `[no frame · root-reachable]`: no FRAME-MAP row. Root-reachable means a static reference
  chain exists from `TitheApp` (`Tithe/TitheApp.swift:14`) that stays outside `Tithe/Debug/`,
  previews and `#if DEBUG`. Feature flags and runtime gating were not evaluated, so this is an
  upper bound on "live", not proof.
- **$** = money-path consumer, founder-gated (DEC-042). Marked by name only: the type or file
  name matches `Plaid|Link(Choose|Checking|Consent|Complete|Flow|Accounts)|Paywall|Upsell|Subscription|StoreKit|Consequence|Settle|Witness|Donation|Charity|Fulfill|Ledger|Obligation|ObPending|ObDebt|GiftIncomplete|EarnBack|Receipt|ExitConfirm|CommitReview|Claim|Screen6_Redirect|MethodSwitcher|MonthlyStandard|Dwolla|Savings`.
  The logic behind each screen was not traced. FRAME-MAP says most session and consequence
  files are money path; treat an unmarked session screen as "ask" too.
- Consumer count = files in the app target that reference the component, excluding its own
  file, `Tithe/Debug/`, preview blocks and `#if DEBUG` regions (those are noted after a dash).
  "Reaches N live mapped views" adds the views found through other shared components, and
  "Frames" lists their frame IDs: that list is what a visual check has to cover.
- Tests = `TitheTests/` files that reference the symbol / number of references. A reference
  count, not coverage.

### What counts as shared here

A View, ViewModifier, ButtonStyle, Shape, Layout or `extension View` helper that is declared
under `Tithe/Components/**`, `Tithe/Design/**` or `Tithe/Theme.swift`, or that is declared
elsewhere and referenced from two or more other app files outside `Tithe/Debug/`. 138
components are mapped in sections 2, 3, 4 and 6; 43 screen-level views that are
reused by two or more files are in section 3c; token namespaces and `CopyBank` are in section 5.

### Grep used, by family

- Types (views, styles, shapes, layouts): `\bSymbol\b\s*(\(|\.|<|\{)` over `Tithe/`,
  `TitheWidgets/`, `TitheWatch/`, `ShieldActionExtension/`, `ShieldConfigExtension/`,
  `DeviceActivityMonitorExtension/` and `TitheTests/`, with `//` and `/* */` comments and
  string literals removed, the declaration line and the symbol's own file excluded. The `\{`
  alternative was added to the brief's pattern because `Symbol { … }` (trailing-closure init)
  is a real call form.
- Nested shapes (`TitheArrowGlyph.Left`, `TitheTabGlyph.Community` …): `Parent\.Name` only,
  because the bare names collide with ordinary words.
- `extension View` helpers: `\.name\s*(\(|\{)`.
- Token namespaces and `CopyBank`: `(?<![\w.])Name\s*[.(]`.

## 2. Redesign primitives

The nine named at `docs/CLAUDE-REFERENCE.md:62-65`, all in `Tithe/Components/Redesign/`.

| Component | Declared in | What it is | Consumer screens (view, frame IDs, live status) | Consumer count | Money-path consumers | Tests |
|---|---|---|---|---|---|---|
| `TithePillButton` | `C/R/TithePillButton.swift:10` | The one CTA: 58pt capsule, sentence-case label | 47 consumer files (redesign 44, pre-redesign 3). Mapped views reached by status: RD 24, older 21, out of flow 3, DBG 2, unreachable at launch 1, live 1, RD (S1h) / older (23-26) 1, RD skin over legacy host 1, LEGACY 1. Boards: community-settings, home, onboarding, schedule-clarity, session, system, universal. — preview only: TitheStatementScreen.swift | 47 files; reaches 49 live mapped views (+6 not live); boards: community-settings, home, onboarding, schedule-clarity, session, system, universal | 16: CharityPickerScreen, ConsequenceCarriedScreen, ConsequenceCompletedScreen, ConsequenceConfirmScreen, ExitConfirmScreen, FulfillScreen, GiftIncompleteScreen, LedgerScreen, LinkCheckingScreen, LinkChooseScreen, LinkCompleteScreen, LinkConsentScreen, ObDebtSettleScreen, ObPendingScreen, PaywallScreen, ShieldRestoreFailedSheet | 7 files / 79 refs: EmailAuthSheetPinTests, OutlinePillBorderAlphaPinTests, RedesignDesignLinterTests, RedesignSessionLoopFlowPinTests, +3 |
| `TitheHoldButton` | `C/R/TitheHoldButton.swift:110` | 900ms hold-to-confirm capsule with progress fill | `TitheDecisionScreen` [shared, see its row]<br>`ExitPendingScreen` (SessionExitScreens.swift) [E2 · RD]<br>`SettingsDeleteScreen` (SettingsScreens.swift) [Delete account · DBG] | 3 files; reaches 1 live mapped views (+1 not live); boards: session. Frames: E2 | 0 | 5 files / 20 refs: HoldControlAccessibilityTests, RedesignDesignLinterTests, SessionLoopPinTests, SettingsRecordPinTests, +1 |
| `TitheHeroFigure` | `C/R/TitheHeroFigure.swift:8` | The dominant number on a screen; never wraps | `TitheCarriedBlock` (SessionLoopContentBlocks.swift) [shared, see its row]<br>`TitheDecisionScreen` [shared, see its row]<br>`RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD] | 3 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 1 files / 9 refs: TithePrimitivesPinTests |
| `TitheMicroLabel` | `C/R/TitheMicroLabel.swift:11` | Futura 11pt tracked uppercase micro label | `HabitsEyebrowRow` (HabitsContentBlocks.swift) [shared, see its row]<br>`TitheMoveRows` (ObligationContentBlocks.swift) [shared, see its row] **$**<br>`TitheDealCell` (OnboardingContentBlocks.swift) [shared, see its row]<br>`TitheStepsList` (OnboardingContentBlocks.swift) [shared, see its row]<br>`TitheTermsRowCell` (SessionLoopContentBlocks.swift) [shared, see its row]<br>`TitheSlideToCommit` (SessionLoopControls.swift) [shared, see its row]<br>`TitheFactCell` [shared, see its row]<br>`TitheHeroFigure` [shared, see its row]<br>`TitheTabBar` [shared, see its row]<br>`AppSelectionScreen` [27 · older]<br>`RedesignClarityScreen` (ClarityScreen.swift) [L1-L3 · RD]<br>`RedesignCommunityScreen` (CommunityScreen.swift) [M1,M2 · post-launch]<br>`ConsequenceCarriedScreen` (ConsequenceScreens.swift) [E8,E8c · RD] **$**<br>`EarnBackScreen` (ConsequenceScreens.swift) [E7 · RD] **$**<br>`RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD]<br>`HomeMicroCaption` (HomeScreen.swift) [via HomeCarriedAlertCard H12 · RD; HomeCarriedStandingCard H11 Carried · RD; HomeIdleScreen H11,H12 · RD]<br>`RedesignHomeScreen` (HomeScreen.swift) [H1,H2,H2b,H3,H7,H8,H9,H10,U1,R6 · RD]<br>`ObPendingScreen` [H6 · RD] **$**<br>`LedgerScreen` (ObligationScreens.swift) [B7 · RD] **$**<br>`ObDebtSettleScreen` (ObligationScreens.swift) [B8 · RD] **$**<br>`RedesignProfileScreen` (ProfileScreen.swift) [T1 · DBG]<br>`RedesignScheduleScreen` (ScheduleScreen.swift) [D1-D4 · RD]<br>`SessionSetupScreen` [no frame · not root-reachable] | 19 files; reaches 20 live mapped views (+3 not live); boards: community-settings, home, onboarding, schedule-clarity, session, system, universal. Frames: H12, H11 Carried, H11, H5, H4, H6, H1, H2, H2b, H3, H7, H8, H9, H10, U1, S3, E8, E8c, E7, B7, B8, 27, 32, 38, 14-16, L1-L3, K1-K9, D1-D4, M0, R6 | 6: ConsequenceCarriedScreen, EarnBackScreen, LedgerScreen, ObDebtSettleScreen, ObPendingScreen, TitheMoveRows | 2 files / 13 refs: SettingsPinTests, TithePrimitivesPinTests |
| `TitheFactCell` | `C/R/TitheFactCell.swift:8` | Label and value fact row or tile | `TitheDecisionScreen` [shared, see its row]<br>`.titheTermsSheet()` in `TitheTermsSheet.swift` [shared, see its row]<br>`TitheTermsSheet` [shared, see its row]<br>`LinkCompleteScreen` [32 · older] **$**<br>`SettingsRecordScreen` (SettingsScreens.swift) [T11,Your data,T17 · DBG]<br>`StartingScheduleScreen` [38 · older] | 5 files; reaches 2 live mapped views (+1 not live); boards: onboarding. Frames: 32, 38 | 1: LinkCompleteScreen | 2 files / 14 refs: ObligationScreensPinTests, TithePrimitivesPinTests |
| `TitheGroundScreen` | `C/R/TitheGroundScreen.swift:23` | Screen scaffold: ground, gutters, bottom safe gap | `TitheHabitsShell` (HabitsContentBlocks.swift) [shared, see its row]<br>`TitheDecisionScreen` [shared, see its row]<br>`TitheStatementScreen` [shared, see its row]<br>`AmountPickerScreen` (AmountFutureScreen.swift) [via AmountCauseScreen 28 · older; AmountFutureScreen 28 · older]<br>`AppSelectionScreen` [27 · older]<br>`AuditCommitmentsScreen` [20 · older]<br>`AuditPlatformsScreen` [18 · older]<br>`AuditRatingsScreen` [19 · older]<br>`CharityPickerScreen` [35 · unreachable at launch] **$**<br>`FitGoalScreen` [33 · older]<br>`FitTargetScreen` [34 · older]<br>`GateScreenTimeScreen` [G5 · RD]<br>`LinkCheckingScreen` [30 · older] **$**<br>`LinkChooseScreen` [29 · older] **$**<br>`LinkCompleteScreen` [32 · older] **$**<br>`ObDebtSettleScreen` (ObligationScreens.swift) [B8 · RD] **$**<br>`PaywallScreen` [36 · older] **$**<br>`SettingsDeleteScreen` (SettingsScreens.swift) [Delete account · DBG]<br>`SettingsRecordScreen` (SettingsScreens.swift) [T11,Your data,T17 · DBG]<br>`StartingScheduleScreen` [38 · older] — preview only: AuditContentBlocks.swift, BranchContentBlocks.swift, ConvergenceContentBlocks.swift, TitheTermsSheet.swift | 19 files; reaches 26 live mapped views (+6 not live); boards: home, onboarding, schedule-clarity, session, system, universal. Frames: H1, H2, H2b, H3, H7, H8, H9, H10, U1, B8, S1h, 28, 27, 20, 17, 21, 18, 19, 39, 33, 34, 10, 30, 29, 32, 31, 11-13, 36, 23-26, 22, 38, 14-16, K1-K9, G5, R6 | 6: CharityPickerScreen, LinkCheckingScreen, LinkChooseScreen, LinkCompleteScreen, ObDebtSettleScreen, PaywallScreen | 1 files / 18 refs: TithePrimitivesPinTests |
| `TitheStatementScreen` | `C/R/TitheStatementScreen.swift:21` | Full-bleed photograph with bottom-anchored statement | `AuditIntroScreen` [17 · older]<br>`AuditNotedScreen` [21 · older]<br>`CelebrationScreen` [39 · older]<br>`ForkScreen` [10 · older]<br>`PathConcreteScreen` [11-13 · older]<br>`ProblemScreen` [07 · out of flow]<br>`TaglineScreen` [08 · out of flow]<br>`TheDealScreen` [14-16 · older]<br>`ThesisScreen` [06 · out of flow] | 9 files; reaches 6 live mapped views (+3 not live); boards: onboarding. Frames: 17, 21, 39, 10, 11-13, 14-16 | 0 | 1 files / 2 refs: TithePrimitivesPinTests |
| `TitheDecisionScreen` | `C/R/TitheDecisionScreen.swift:10` | Centered-thirds scaffold for commit, exit, consequence | none outside its own file (1 refs inside it) | 0 files; reaches 0 mapped views | 0 | 1 files / 3 refs: TithePrimitivesPinTests |
| `TitheTermsSheet` | `C/R/TitheTermsSheet.swift:9` | Bottom sheet: icon, sentence, three fact cells, Done | none outside its own file (2 refs inside it) | 0 files; reaches 0 mapped views | 0 | 1 files / 4 refs: TithePrimitivesPinTests |

Verified in code by grep: `TitheDecisionScreen` and `TitheTermsSheet` (and its modifier
`.titheTermsSheet()`) have no caller outside their own files and `TitheTests/TithePrimitivesPinTests.swift`.
`TitheDecisionScreen` is listed above as a consumer of `TitheHoldButton`, `TitheHeroFigure`,
`TitheFactCell` and `TitheGroundScreen`; because nothing calls it, that consumer is on no screen.

## 3. Shared chrome and shells

### 3a. Chrome, shells, sheets, notice modules and cards in `Components/Redesign/` and `Design/`

| Component | Declared in | What it is | Consumer screens (view, frame IDs, live status) | Consumer count | Money-path consumers | Tests |
|---|---|---|---|---|---|---|
| `TitheOnboardingSpineChrome` | `C/R/OnboardingContentBlocks.swift:63` | Onboarding chrome: Tithe mark, back, progress rail | `AmountPickerScreen` (AmountFutureScreen.swift) [via AmountCauseScreen 28 · older; AmountFutureScreen 28 · older]<br>`AppSelectionScreen` [27 · older]<br>`AuditCommitmentsScreen` [20 · older]<br>`AuditIntroScreen` [17 · older]<br>`AuditNotedScreen` [21 · older]<br>`AuditPlatformsScreen` [18 · older]<br>`AuditRatingsScreen` [19 · older]<br>`CelebrationScreen` [39 · older]<br>`CharityPickerScreen` [35 · unreachable at launch] **$**<br>`FitGoalScreen` [33 · older]<br>`FitTargetScreen` [34 · older]<br>`ForkScreen` [10 · older]<br>`LinkCheckingScreen` [30 · older] **$**<br>`LinkChooseScreen` [29 · older] **$**<br>`LinkCompleteScreen` [32 · older] **$**<br>`PathConcreteScreen` [11-13 · older]<br>`PaywallScreen` [36 · older] **$**<br>`ProblemScreen` [07 · out of flow]<br>`SignInScreen` [22 · older]<br>`StartingScheduleScreen` [38 · older]<br>`TaglineScreen` [08 · out of flow]<br>`TheDealScreen` [14-16 · older]<br>`ThesisScreen` [06 · out of flow] | 23 files; reaches 19 live mapped views (+4 not live); boards: onboarding. Frames: 28, 27, 20, 17, 21, 18, 19, 39, 33, 34, 10, 30, 29, 32, 11-13, 36, 38, 14-16 | 5: CharityPickerScreen, LinkCheckingScreen, LinkChooseScreen, LinkCompleteScreen, PaywallScreen | 2 files / 4 refs: BackGlyphPinTests, RedesignCorpusAccessibilityTests |
| `TitheSessionChrome` | `C/R/SessionLoopControls.swift:96` | Session-loop chrome: mark, optional back, home indicator | `ObDebtSettleScreen` (ObligationScreens.swift) [B8 · RD] **$**<br>`SettingsDeleteScreen` (SettingsScreens.swift) [Delete account · DBG]<br>`SettingsRecordScreen` (SettingsScreens.swift) [T11,Your data,T17 · DBG] | 2 files; reaches 1 live mapped views (+2 not live); boards: session. Frames: B8 | 1: ObDebtSettleScreen | 2 files / 4 refs: BackGlyphPinTests, RedesignCorpusAccessibilityTests |
| `TitheHabitsChrome` | `C/R/HabitsContentBlocks.swift:441` | Habits chrome: mark, back target, quiz progress | none outside its own file (1 refs inside it) | 0 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 1 files / 1 refs: RedesignCorpusAccessibilityTests |
| `TitheHabitsShell` | `C/R/HabitsContentBlocks.swift:502` | Scaffold every Habits screen sits in | `RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD]<br>`RedesignHabitsFlow` [no frame · root-reachable] | 2 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 0 |
| `TitheTabSurface` | `C/R/TabSurfaceBlocks.swift:40` | Frame every non-Home tab renders into | `RedesignClarityScreen` (ClarityScreen.swift) [L1-L3 · RD]<br>`RedesignCommunityPlaceholder` (CommunityScreen.swift) [M0 · RD]<br>`RedesignCommunityScreen` (CommunityScreen.swift) [M1,M2 · post-launch]<br>`RedesignClarityTab` [shared, see its row]<br>`RedesignProfileScreen` (ProfileScreen.swift) [T1 · DBG]<br>`RedesignScheduleScreen` (ScheduleScreen.swift) [D1-D4 · RD] | 5 files; reaches 3 live mapped views (+2 not live); boards: community-settings, schedule-clarity. Frames: L1-L3, D1-D4, M0 | 0 | 0 |
| `TitheTabBar` | `C/R/TitheTabBar.swift:42` | The drawn five-item tab bar | `TitheTabSurface` (TabSurfaceBlocks.swift) [shared, see its row]<br>`TitheTabSurfaceMetrics` (TabSurfaceBlocks.swift) [no frame · root-reachable]<br>`EnvironmentValues` (TitheTabShell.swift) [extension of a system type]<br>`TitheSelectTabKey` (TitheTabShell.swift) [no frame · not root-reachable]<br>`TitheTabShell` [shared, see its row]<br>`RedesignClarityScreen` (ClarityScreen.swift) [L1-L3 · RD]<br>`RedesignCommunityScreen` (CommunityScreen.swift) [M1,M2 · post-launch]<br>`HomeCommitFlowLayout` (HomeCommitFlowScreens.swift) [via HomeReclaimedScreen H5 · RD; HomeSoonScreen H4 · RD]<br>`HomeIdleScreen` [H11,H12 · RD]<br>`RedesignHomeScreen` (HomeScreen.swift) [H1,H2,H2b,H3,H7,H8,H9,H10,U1,R6 · RD]<br>`ObPendingScreen` [H6 · RD] **$**<br>`RedesignProfileScreen` (ProfileScreen.swift) [T1 · DBG]<br>`RedesignScheduleScreen` (ScheduleScreen.swift) [D1-D4 · RD] | 10 files; reaches 8 live mapped views (+2 not live); boards: community-settings, home, schedule-clarity, system, universal. Frames: H11, H12, H5, H4, H6, H1, H2, H2b, H3, H7, H8, H9, H10, U1, L1-L3, D1-D4, M0, R6 | 1: ObPendingScreen | 6 files / 45 refs: OtherTabsPinTests, RedesignCorpusAccessibilityTests, TabBarDynamicTypePinTests, TabShellAccessibilityTests, +2 |
| `TitheTabShell` | `D/TitheTabShell.swift:110` | TabView shell that overlays the drawn tab bar | `TitheApp` [no frame · root-reachable] | 1 files; reaches 0 mapped views | 0 | 1 files / 1 refs: TabShellAccessibilityTests |
| `TabBarInsetWriter` | `D/TitheTabShell.swift:179` | Sets the hidden native bar inset (UIKit bridge) | none outside its own file (1 refs inside it) | 0 files; reaches 0 mapped views | 0 | 0 |
| `.titheHidesShellTabBar()` | `D/TitheTabShell.swift:101` | Modifier: hide the shell tab bar on a pushed page | `.titheRedesignPush()` in `RedesignPushChrome.swift` [shared, see its row]<br>`RedesignClarityTab` [shared, see its row]<br>`RedesignCommunityTab` [no frame · root-reachable]<br>`RedesignScheduleTab` [no frame · root-reachable] — `#if DEBUG` only: HomeView.swift | 4 files; reaches 2 live mapped views; boards: community-settings, session. Frames: S7, T1, T11, T12, Sign out, Delete account, Delete failed | 0 | 1 files / 1 refs: TabShellAccessibilityTests |
| `TitheExitGateFrame` | `C/R/SessionLoopContentBlocks.swift:164` | Exit-gate frame: flat ground, left column | `CommitUnlockScreen` (CommitFlowSessionScreens.swift) [E1 · RD]<br>`ConsequenceCarriedScreen` (ConsequenceScreens.swift) [E8,E8c · RD] **$**<br>`ConsequenceCompletedScreen` (ConsequenceScreens.swift) [E8b · RD] **$**<br>`ConsequenceConfirmScreen` (ConsequenceScreens.swift) [U7,E4 · RD] **$**<br>`GiftIncompleteScreen` (ConsequenceScreens.swift) [E5 · RD] **$**<br>`LedgerScreen` (ObligationScreens.swift) [B7 · RD] **$**<br>`ExitConfirmScreen` (SessionExitScreens.swift) [E3 · RD] **$**<br>`ExitPendingScreen` (SessionExitScreens.swift) [E2 · RD]<br>`FitnessExitScreen` (SessionExitScreens.swift) [E6 · RD] | 4 files; reaches 9 live mapped views; boards: session, universal. Frames: U7, E1, E8, E8c, E8b, E4, E3, E2, E6, E5, B7 | 6: ConsequenceCarriedScreen, ConsequenceCompletedScreen, ConsequenceConfirmScreen, ExitConfirmScreen, GiftIncompleteScreen, LedgerScreen | 0 |
| `TitheRadialGround` | `C/R/SessionLoopControls.swift:40` | Radial dark ground for review, shield, unlock | `ShieldConfirmScreen` (ShieldPhaseScreens.swift) [no frame · not root-reachable]<br>`ShieldEndedScreen` (ShieldPhaseScreens.swift) [no frame · not root-reachable] | 1 files; reaches 0 mapped views | 0 | 0 |
| `GrainLayer` | `C/R/TitheGroundScreen.swift:189` | Tiled soft-light grain overlay | `TitheStatementScreen` [shared, see its row]<br>`RedesignHomeScreen` (HomeScreen.swift) [H1,H2,H2b,H3,H7,H8,H9,H10,U1,R6 · RD]<br>`LinkConsentScreen` [31 · older] **$**<br>`PermissionsScreen` [S1h,23-26 · RD (S1h) / older (23-26)]<br>`ShieldConfirmScreen` (ShieldPhaseScreens.swift) [no frame · not root-reachable]<br>`ShieldEndedScreen` (ShieldPhaseScreens.swift) [no frame · not root-reachable]<br>`SignInScreen` [22 · older] | 6 files; reaches 26 live mapped views (+6 not live); boards: home, onboarding, schedule-clarity, session, system, universal. Frames: H1, H2, H2b, H3, H7, H8, H9, H10, U1, B8, S1h, 28, 27, 20, 17, 21, 18, 19, 39, 33, 34, 10, 30, 29, 32, 31, 11-13, 36, 23-26, 22, 38, 14-16, K1-K9, G5, R6 | 1: LinkConsentScreen | 0 |
| `TitheDegradedBlock` | `C/R/TabSurfaceBlocks.swift:177` | Takeover block for degraded tab states | `RedesignClarityScreen` (ClarityScreen.swift) [L1-L3 · RD]<br>`RedesignScheduleScreen` (ScheduleScreen.swift) [D1-D4 · RD] | 2 files; reaches 2 live mapped views; boards: schedule-clarity. Frames: L1-L3, D1-D4 | 0 | 1 files / 6 refs: OtherTabsPinTests |
| `.titheTermsSheet()` | `C/R/TitheTermsSheet.swift:71` | Modifier that presents TitheTermsSheet | none outside its own file (1 refs inside it) | 0 files; reaches 0 mapped views | 0 | 0 |
| `.titheRedesignPush()` | `C/R/RedesignPushChrome.swift:19` | Modifier: redesign chrome for a pushed page | `RedesignClarityTab` [shared, see its row]<br>`RedesignCommunityTab` [no frame · root-reachable]<br>`RedesignDebtSettleFlow` [via HomeView S7 · LEGACY] **$**<br>`RedesignLedgerFlow` [shared, see its row] **$** | 4 files; reaches 2 live mapped views; boards: community-settings, session. Frames: S7, T1, T11, T12, Sign out, Delete account, Delete failed | 2: RedesignDebtSettleFlow, RedesignLedgerFlow | 0 |
| `.titheShieldRestoreFailedSheet()` | `R/ConsequenceScreens.swift:580` | Modifier that presents the E9 shield alert sheet | `TitheApp` [no frame · root-reachable] — Debug: DebugScreenRouter.swift | 1 files; reaches 0 mapped views | 0 | 0 |
| `HomeRedirectsModule` | `C/R/HomeRedirectsModule.swift:42` | Home module listing where the Tithe redirects | `HomeIdleScreen` [H11,H12 · RD]<br>`RedesignHomeMapping` [no frame · root-reachable]<br>`RedesignObligationMapping` [no frame · root-reachable] **$** | 3 files; reaches 1 live mapped views; boards: home. Frames: H11, H12 | 1: RedesignObligationMapping | 1 files / 5 refs: RedesignHomeMappingTests |
| `TitheFramedPhoto` | `C/R/TitheFramedPhoto.swift:9` | 150pt framed photo for decision states | `RedesignHomeScreen` (HomeScreen.swift) [H1,H2,H2b,H3,H7,H8,H9,H10,U1,R6 · RD]<br>`ObPendingScreen` [H6 · RD] **$** | 2 files; reaches 2 live mapped views; boards: home, system, universal. Frames: H6, H1, H2, H2b, H3, H7, H8, H9, H10, U1, R6 | 1: ObPendingScreen | 1 files / 2 refs: HomeScreensPinTests |
| `TitheCoverPhoto` | `C/R/SessionLoopContentBlocks.swift:466` | Cover-fit photo with CSS-style focal position | `EarnBackScreen` (ConsequenceScreens.swift) [E7 · RD] **$**<br>`ShieldConfirmScreen` (ShieldPhaseScreens.swift) [no frame · not root-reachable] | 2 files; reaches 2 live mapped views; boards: session. Frames: S2, E7 | 1: EarnBackScreen | 0 |
| `TithePathPanel` | `C/R/SessionLoopContentBlocks.swift:501` | S2 photographed path panel with scrim | `CommitPathsScreen` (CommitFlowSessionScreens.swift) [S2 · RD] | 1 files; reaches 1 live mapped views; boards: session. Frames: S2 | 0 | 1 files / 2 refs: SessionLoopPinTests |
| `TitheStatTile` | `C/R/SessionLoopContentBlocks.swift:123` | Stat tile: label above value (E1) | `CommitUnlockScreen` (CommitFlowSessionScreens.swift) [E1 · RD] | 1 files; reaches 1 live mapped views; boards: session. Frames: E1 | 0 | 1 files / 1 refs: SessionLoopPinTests |
| `TithePlansBlock` | `C/R/ConvergenceContentBlocks.swift:94` | Paywall plan picker block | `PaywallScreen` [36 · older] **$** | 1 files; reaches 1 live mapped views; boards: onboarding. Frames: 36 | 1: PaywallScreen | 0 |
| `TithePlanCard` | `C/R/ConvergenceContentBlocks.swift:123` | One paywall plan card | none outside its own file (1 refs inside it) | 0 files; reaches 1 live mapped views; boards: onboarding. Frames: 36 | 0 | 1 files / 4 refs: PlanCardGeometryPinTests |
| `TitheSwipeDeck` | `C/R/SessionLoopContentBlocks.swift:251` | Horizontal card deck (the one sanctioned shadow) | `ObDebtSettleScreen` (ObligationScreens.swift) [B8 · RD] **$** | 1 files; reaches 1 live mapped views; boards: session. Frames: B8 | 1: ObDebtSettleScreen | 1 files / 5 refs: RedesignDesignLinterTests |
| `TitheCarriedBlock` | `C/R/SessionLoopContentBlocks.swift:26` | Carried value, track and window line | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |

### 3b. Shared pieces declared inside redesign screen files

Not in a shared folder, but used by two or more other files, so an edit to the screen file
that declares them reaches the consumers listed.

| Component | Declared in | What it is | Consumer screens (view, frame IDs, live status) | Consumer count | Money-path consumers | Tests |
|---|---|---|---|---|---|---|
| `RedesignHomeDateHeader` | `R/HomeScreen.swift:1888` |  | `HomeCommitFlowLayout` (HomeCommitFlowScreens.swift) [via HomeReclaimedScreen H5 · RD; HomeSoonScreen H4 · RD]<br>`HomeIdleScreen` [H11,H12 · RD]<br>`ObPendingScreen` [H6 · RD] **$** | 3 files; reaches 5 live mapped views; boards: home, system, universal. Frames: H11, H12, H5, H4, H6, H1, H2, H2b, H3, H7, H8, H9, H10, U1, R6 | 1: ObPendingScreen | 1 files / 2 refs: HomeScreensPinTests |
| `HomeRecordCard` | `R/HomeScreen.swift:1929` |  | `HomeCommitFlowLayout` (HomeCommitFlowScreens.swift) [via HomeReclaimedScreen H5 · RD; HomeSoonScreen H4 · RD]<br>`HomeIdleScreen` [H11,H12 · RD] | 2 files; reaches 4 live mapped views; boards: home, system, universal. Frames: H11, H12, H5, H4, H1, H2, H2b, H3, H7, H8, H9, H10, U1, R6 | 0 | 0 |
| `HomeBoardPhoto` | `R/HomeScreen.swift:1992` |  | `ShieldScreen` (CommitFlowSessionScreens.swift) [U2,U3,S5 · RD]<br>`HomeCommitFlowLayout` (HomeCommitFlowScreens.swift) [via HomeReclaimedScreen H5 · RD; HomeSoonScreen H4 · RD]<br>`HomeIdleScreen` [H11,H12 · RD]<br>`SessionCompleteScreen` (SessionExitScreens.swift) [S6 · RD] | 4 files; reaches 6 live mapped views; boards: home, session, system, universal. Frames: H11, H12, H5, H4, H1, H2, H2b, H3, H7, H8, H9, H10, U1, U2, U3, S6, S5, R6 | 0 | 0 |
| `HomeShieldEdge` | `R/HomeScreen.swift:2038` |  | `CommitReviewScreen` (CommitFlowSessionScreens.swift) [S3 · RD] **$**<br>`ShieldScreen` (CommitFlowSessionScreens.swift) [U2,U3,S5 · RD]<br>`SetupTermsScreen` (SessionSetupScreen.swift) [S1 · RD skin over legacy host] | 2 files; reaches 5 live mapped views; boards: home, session, system, universal. Frames: H11, H12, H1, H2, H2b, H3, H7, H8, H9, H10, U1, U2, U3, S3, S1, S5, R6 | 1: CommitReviewScreen | 0 |
| `HomeQuietLink` | `R/HomeScreen.swift:2063` |  | `ShieldScreen` (CommitFlowSessionScreens.swift) [U2,U3,S5 · RD]<br>`HomeCommitFlowLayout` (HomeCommitFlowScreens.swift) [via HomeReclaimedScreen H5 · RD; HomeSoonScreen H4 · RD] | 2 files; reaches 4 live mapped views; boards: home, session, system, universal. Frames: H5, H4, H1, H2, H2b, H3, H7, H8, H9, H10, U1, U2, U3, S5, R6 | 0 | 1 files / 1 refs: HomeScreensPinTests |
| `TitheQuietLink` | `R/SessionExitScreens.swift:387` |  | `EarnBackScreen` (ConsequenceScreens.swift) [E7 · RD] **$**<br>`FulfillScreen` (ObligationScreens.swift) [B4 · RD] **$**<br>`ShieldConfirmScreen` (ShieldPhaseScreens.swift) [no frame · not root-reachable]<br>`ShieldEndedScreen` (ShieldPhaseScreens.swift) [no frame · not root-reachable] | 3 files; reaches 2 live mapped views; boards: session. Frames: E7, B4 | 2: EarnBackScreen, FulfillScreen | 1 files / 1 refs: RedesignSessionLoopFlowPinTests |
| `TitheWordmark` | `R/SignInScreen.swift:515` |  | `PermissionsScreen` [S1h,23-26 · RD (S1h) / older (23-26)]<br>`ShieldConfirmScreen` (ShieldPhaseScreens.swift) [no frame · not root-reachable]<br>`ShieldEndedScreen` (ShieldPhaseScreens.swift) [no frame · not root-reachable] | 2 files; reaches 2 live mapped views; boards: onboarding, session. Frames: S1h, 23-26, 22 | 0 | 0 |

### 3c. Screen-level views reused by two or more files

Whole screens, flows, tabs and sheets that more than one file references. Many of the
references are a host plus a mapper or model that names the screen's nested types, so read the
consumer files before treating all of them as places the screen is drawn. `Tithe/Debug/`
consumers are noted after a dash and are not counted.

| View | Declared in | Frames · status | Consumer files | Tests |
|---|---|---|---|---|
| `ClarityHomeView` | `T/Screens/AuditHistoryView.swift:168` | no frame · root-reachable | 2: HomeView.swift, TitheApp.swift | 0 |
| `AuditRetakeView` | `T/Screens/AuditRetakeView.swift:12` | L4 · LEGACY | 4: AuditCheckInView.swift, AuditHistoryView.swift, RedesignClarityTab.swift, SettingsView.swift | 0 |
| `EmailAuthSheet` | `T/Screens/Auth/EmailAuthSheet.swift:18` | G2e · live | 3: SignInView.swift, RedesignOnboardingContainerView.swift, Screen3_SignIn.swift | 0 |
| `CommunityPieceReaderView` | `T/Screens/Community/CommunityPieceReaderView.swift:20` | M3 · post-launch | 2: CommunityFeedView.swift, RedesignCommunityTab.swift | 0 |
| `HabitsView` | `T/Screens/Habits/HabitsView.swift:9` | no frame · root-reachable | 2: DashboardHabitCard.swift, SettingsView.swift | 0 |
| `HomeView` | `T/Screens/Home/HomeView.swift:136` | S7 · LEGACY | 4: RedesignClarityTab.swift, RedesignDebtSettleFlow.swift, TitheApp.swift, ReceiptView.swift — Debug: ScreenFixtures.swift | 4 files / 79 refs: HomeInsightTests, HomeViewTests, LedgerViewTests, ScheduleServiceTests |
| `LedgerView` **$** | `T/Screens/LedgerView.swift:14` | no frame · root-reachable | 3: HomeView.swift, PaywallView.swift, RedesignObligationMapping.swift | 1 files / 30 refs: LedgerViewTests |
| `RedesignClarityScreen` | `R/ClarityScreen.swift:34` | L1-L3 · RD | 4: ConsequenceScreens.swift, HomeScreen.swift, RedesignClarityMapping.swift, RedesignClarityTab.swift — Debug: DebugScreenRouter.swift, HabitsSeed.swift | 6 files / 106 refs: HomeScreensPinTests, OtherTabsPinTests, RedesignCorpusAccessibilityTests, RedesignHabitsMappingTests, +2 |
| `CommitPathsScreen` | `R/CommitFlowSessionScreens.swift:51` | S2 · RD | 2: RedesignSetupFlow.swift, SessionSetupView.swift — Debug: DebugScreenRouter.swift | 2 files / 10 refs: RedesignSessionLoopFlowPinTests, SessionLoopPinTests |
| `ShieldScreen` | `R/CommitFlowSessionScreens.swift:403` | U2,U3,S5 · RD | 4: HomeView.swift, ConsequenceScreens.swift, RedesignSessionLoopMapping.swift, RedesignShieldFlow.swift — Debug: DebugScreenRouter.swift | 2 files / 56 refs: RedesignSessionLoopFlowPinTests, SessionLoopPinTests |
| `RedesignCommunityScreen` | `R/CommunityScreen.swift:37` | M1,M2 · post-launch | 2: RedesignCommunityMapping.swift, RedesignCommunityTab.swift — Debug: DebugScreenRouter.swift | 3 files / 45 refs: OtherTabsPinTests, RedesignCorpusAccessibilityTests, RedesignTabsMappingTests |
| `ConsequenceCarriedScreen` **$** | `R/ConsequenceScreens.swift:35` | E8,E8c · RD | 2: RedesignSessionLoopMapping.swift, RedesignTerminalFlow.swift — Debug: DebugScreenRouter.swift, ScreenFixtures.swift | 2 files / 14 refs: RedesignSessionLoopFlowPinTests, SessionLoopPinTests |
| `EarnBackScreen` **$** | `R/ConsequenceScreens.swift:305` | E7 · RD | 2: RedesignExitChain.swift, RedesignSessionLoopMapping.swift — Debug: DebugScreenRouter.swift | 2 files / 13 refs: RedesignSessionLoopFlowPinTests, RedesignSessionLoopMappingTests |
| `ConsequenceConfirmScreen` **$** | `R/ConsequenceScreens.swift:686` | U7,E4 · RD | 2: RedesignConsequenceClaimFlow.swift, RedesignExitChain.swift — Debug: DebugScreenRouter.swift | 3 files / 12 refs: ObligationScreensPinTests, RedesignSessionLoopFlowPinTests, SessionLoopPinTests |
| `RedesignHabitsScreen` | `R/HabitsScreens.swift:35` | K1-K9 · RD | 3: HabitsContentBlocks.swift, RedesignHabitsFlow.swift, RedesignHabitsMapping.swift — Debug: DebugScreenRouter.swift | 4 files / 109 refs: HabitsQuizCopyTests, RedesignHabitsFlowPinTests, RedesignHabitsMappingTests, WorthyHabitsPinTests |
| `RedesignHomeScreen` | `R/HomeScreen.swift:40` | H1,H2,H2b,H3,H7,H8,H9,H10,U1,R6 · RD | 8: CommitFlowSessionScreens.swift, HomeCommitFlowScreens.swift, HomeIdleScreen.swift, RedesignExitChain.swift, RedesignHomeFlow.swift, RedesignHomeMapping.swift, RedesignObligationMapping.swift, ObPendingScreen.swift — Debug: DebugScreenRouter.swift, ScreenFixtures.swift | 5 files / 47 refs: HomeCopyPinTests, HomeIdleScreenPinTests, HomeScreensPinTests, ObligationScreensPinTests, +1 |
| `RedesignClarityTab` | `I/RedesignClarityTab.swift:26` | no frame · root-reachable | 2: HomeView.swift, TitheApp.swift | 1 files / 4 refs: RedesignTabsFlowPinTests |
| `RedesignConsequenceClaimFlow` **$** | `I/RedesignConsequenceClaimFlow.swift:24` | no frame · root-reachable | 2: RedesignExitChain.swift, TitheApp.swift | 1 files / 8 refs: RedesignSessionLoopFlowPinTests |
| `RedesignFulfillFlow` **$** | `I/RedesignFulfillFlow.swift:19` | no frame · root-reachable | 4: HomeView.swift, RedesignConsequenceClaimFlow.swift, RedesignExitChain.swift, RedesignLedgerFlow.swift | 2 files / 16 refs: RedesignHomeMappingTests, RedesignObligationFlowPinTests |
| `RedesignLedgerFlow` **$** | `I/RedesignLedgerFlow.swift:19` | no frame · root-reachable | 2: HomeView.swift, SettingsView.swift | 1 files / 3 refs: RedesignObligationFlowPinTests |
| `RedesignLinkFlow` **$** | `I/RedesignLinkFlow.swift:26` | no frame · root-reachable | 2: RedesignFulfillFlow.swift, RedesignOnboardingContainerView.swift | 1 files / 3 refs: RedesignLinkFlowModelTests |
| `RedesignSetupFlow` | `I/RedesignSetupFlow.swift:17` | no frame · root-reachable | 2: HomeView.swift, SessionSetupView.swift | 2 files / 21 refs: RedesignSessionLoopFlowPinTests, SessionLoopPinTests |
| `RedesignShieldFlow` | `I/RedesignShieldFlow.swift:37` | no frame · root-reachable | 2: HomeView.swift, RedesignExitChain.swift | 3 files / 18 refs: RedesignFixPlanAPinTests, RedesignSessionLoopFlowPinTests, RedesignSessionLoopMappingTests |
| `RedesignTerminalFlow` | `I/RedesignTerminalFlow.swift:15` | no frame · root-reachable | 2: HomeView.swift, TitheApp.swift | 1 files / 15 refs: RedesignSessionLoopFlowPinTests |
| `ManifestoScreen` | `R/ManifestoScreen.swift:10` | 01-05 · RD | 2: HowItWorksScreen.swift, RedesignOnboardingContainerView.swift — Debug: DebugScreenRouter.swift | 4 files / 48 refs: ManifestoTests, NavChromeGeometryPinTests, OnboardingStatementBeatsPinTests, RedesignCorpusAccessibilityTests |
| `FulfillScreen` **$** | `R/ObligationScreens.swift:181` | B4 · RD | 2: RedesignFulfillFlow.swift, RedesignObligationMapping.swift — Debug: DebugScreenRouter.swift, ScreenFixtures.swift | 4 files / 42 refs: HomeCopyPinTests, ObligationScreensPinTests, RedesignObligationFlowPinTests, RedesignObligationMappingTests |
| `PermissionsScreen` | `R/PermissionsScreen.swift:135` | S1h,23-26 · RD (S1h) / older (23-26) | 5: RedesignPermissionsFlow.swift, RedesignPermissionsFlowModel.swift, RedesignSetupFlow.swift, SessionSetupView.swift, SetupFlowView.swift — Debug: DebugScreenRouter.swift | 3 files / 21 refs: OnboardingFinalScreensPinTests, PermissionsScreenPinTests, SessionLoopPinTests |
| `RedesignScheduleScreen` | `R/ScheduleScreen.swift:26` | D1-D4 · RD | 2: RedesignScheduleMapping.swift, RedesignScheduleTab.swift — Debug: DebugScreenRouter.swift | 3 files / 71 refs: OtherTabsPinTests, RedesignCorpusAccessibilityTests, RedesignTabsMappingTests |
| `ExitConfirmScreen` **$** | `R/SessionExitScreens.swift:85` | E3 · RD | 2: RedesignExitChain.swift, RedesignSessionLoopMapping.swift — Debug: DebugScreenRouter.swift | 1 files / 6 refs: SessionLoopPinTests |
| `FitnessExitScreen` | `R/SessionExitScreens.swift:243` | E6 · RD | 2: RedesignExitChain.swift, RedesignSessionLoopMapping.swift — Debug: DebugScreenRouter.swift | 3 files / 24 refs: ObligationScreensPinTests, RedesignSessionLoopMappingTests, SessionLoopPinTests |
| `ScheduleEditorView` | `T/Screens/Schedules/ScheduleEditorView.swift:4` | T2e · LEGACY | 3: ScheduleDayView.swift, ScheduleListView.swift, ScheduleMonthView.swift | 0 |
| `ScheduleMonthView` | `T/Screens/Schedules/ScheduleMonthView.swift:36` | no frame · root-reachable | 3: HomeView.swift, RedesignScheduleTab.swift, TitheApp.swift | 1 files / 8 refs: ScheduleServiceTests |
| `StartingScheduleFlowView` | `T/Screens/Schedules/StartingScheduleFlowView.swift:25` | 37 · LEGACY | 3: OnboardingContainerView.swift, RedesignStartingScheduleFlow.swift, SettingsView.swift | 0 |
| `Screen9C_CharityPicker` **$** | `T/Screens/Screen6_Redirect.swift:154` | T9c · LEGACY | 4: OnboardingContainerView.swift, RedesignConsequenceClaimFlow.swift, RedesignFulfillFlow.swift, SettingsView.swift | 0 |
| `SessionSetupView` | `T/Screens/SessionSetupView.swift:36` | S1 host · LEGACY host | 2: RedesignSetupFlow.swift, SetupFlowView.swift | 3 files / 29 refs: RedesignSessionLoopFlowPinTests, SessionLoopPinTests, SessionSetupPeripheralsTests |
| `SetupFlowView` | `T/Screens/SetupFlowView.swift:88` | no frame · root-reachable | 2: HomeView.swift, RedesignSetupFlow.swift | 1 files / 1 refs: CalendarServiceTests |
| `ConsequenceConfirmationView` **$** | `T/Views/ConsequenceConfirmationView.swift:9` | no frame · root-reachable | 2: RedesignExitChain.swift, TitheApp.swift | 0 |
| `FitnessExitDecisionView` | `T/Views/FitnessExitDecisionView.swift:28` | no frame · root-reachable | 2: SessionCompleteView.swift, TitheApp.swift | 4 files / 24 refs: FitnessConsequenceTests, FitnessExitDecisionCopyTests, AlreadyMetGoalSeamTests, CarriedGapDefinitionSeamTests |
| `LegalWebView` | `T/Views/LegalWebView.swift:7` | T18 · LEGACY | 2: PrivacyPolicyView.swift, TermsOfServiceView.swift | 0 |
| `PlaidLinkView` **$** | `T/Views/PlaidLinkView.swift:10` | T11 · LEGACY | 3: RedesignLinkFlow.swift, Screen9B_LinkAccounts.swift, SettingsView.swift | 0 |
| `PrivacyPolicyView` | `T/Views/PrivacyPolicyView.swift:7` | T18 · LEGACY | 3: PaywallView.swift, RedesignPaywallFlow.swift, SettingsView.swift | 0 |
| `ReceiptView` **$** | `T/Views/ReceiptView.swift:12` | no frame · root-reachable | 2: HomeView.swift, RedesignTerminalFlow.swift | 0 |
| `TermsOfServiceView` | `T/Views/TermsOfServiceView.swift:7` | T18 · LEGACY | 3: PaywallView.swift, RedesignPaywallFlow.swift, SettingsView.swift | 0 |

## 4. Shared content blocks and helpers

View modifiers, button styles, shapes, layouts and content blocks in `Components/Redesign/`
and `Design/` that are not chrome. Sorted by file, then line.

| Component | Declared in | What it is | Consumer screens (view, frame IDs, live status) | Consumer count | Money-path consumers | Tests |
|---|---|---|---|---|---|---|
| `TitheQuietTextButton` | `C/R/AuditContentBlocks.swift:29` | Secondary transparent text button, 44pt | `AuditIntroScreen` [17 · older]<br>`LinkCheckingScreen` [30 · older] **$**<br>`LinkChooseScreen` [29 · older] **$**<br>`LinkConsentScreen` [31 · older] **$**<br>`PaywallScreen` [36 · older] **$**<br>`SettingsDeleteScreen` (SettingsScreens.swift) [Delete account · DBG]<br>`SettingsRecordScreen` (SettingsScreens.swift) [T11,Your data,T17 · DBG] | 6 files; reaches 5 live mapped views (+2 not live); boards: onboarding. Frames: 17, 30, 29, 31, 36 | 4: LinkCheckingScreen, LinkChooseScreen, LinkConsentScreen, PaywallScreen | 0 |
| `TitheChoiceList` | `C/R/AuditContentBlocks.swift:142` | Multi-select choice list | `AuditCommitmentsScreen` [20 · older]<br>`AuditPlatformsScreen` [18 · older] | 2 files; reaches 2 live mapped views; boards: onboarding. Frames: 20, 18 | 0 | 0 |
| `TitheSingleChoiceList` | `C/R/AuditContentBlocks.swift:185` | Single-select choice list | `CharityPickerScreen` [35 · unreachable at launch] **$**<br>`FitGoalScreen` [33 · older] | 2 files; reaches 1 live mapped views (+1 not live); boards: onboarding. Frames: 33 | 1: CharityPickerScreen | 0 |
| `TitheChoiceRow` | `C/R/AuditContentBlocks.swift:207` | One choice row | none outside its own file (2 refs inside it) | 0 files; reaches 3 live mapped views (+1 not live); boards: onboarding. Frames: 20, 18, 33 | 0 | 0 |
| `TitheRateRow` | `C/R/AuditContentBlocks.swift:326` | One audit rating row | none outside its own file (1 refs inside it) | 0 files; reaches 1 live mapped views; boards: onboarding. Frames: 19 | 0 | 0 |
| `TitheRateRows` | `C/R/AuditContentBlocks.swift:437` | Audit rating rows list | `AuditRatingsScreen` [19 · older] | 1 files; reaches 1 live mapped views; boards: onboarding. Frames: 19 | 0 | 0 |
| `TitheAmountBlock` | `C/R/BranchContentBlocks.swift:27` | Amount figure with stepper | `AmountPickerScreen` (AmountFutureScreen.swift) [via AmountCauseScreen 28 · older; AmountFutureScreen 28 · older]<br>`FitTargetScreen` [34 · older] | 2 files; reaches 3 live mapped views; boards: onboarding. Frames: 28, 34 | 0 | 0 |
| `TitheAmountStepper` | `C/R/BranchContentBlocks.swift:141` | 52pt outline amount stepper | none outside its own file (2 refs inside it) | 0 files; reaches 3 live mapped views; boards: onboarding. Frames: 28, 34 | 0 | 0 |
| `TitheWeightedChoiceBlock` | `C/R/BranchContentBlocks.swift:238` | Weighted choice list block | `LinkChooseScreen` [29 · older] **$** | 1 files; reaches 1 live mapped views; boards: onboarding. Frames: 29 | 1: LinkChooseScreen | 0 |
| `HabitsBackArrow` | `C/R/HabitsContentBlocks.swift:394` | Back arrow shape (Habits) | none outside its own file (1 refs inside it) | 0 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 0 |
| `HabitsForwardArrow` | `C/R/HabitsContentBlocks.swift:408` | Forward arrow shape (Habits) | `RedesignClarityScreen` (ClarityScreen.swift) [L1-L3 · RD] | 1 files; reaches 2 live mapped views; boards: schedule-clarity. Frames: L1-L3, K1-K9 | 0 | 0 |
| `HabitsCheck` | `C/R/HabitsContentBlocks.swift:422` | Check shape (Habits) | none outside its own file (1 refs inside it) | 0 files; reaches 2 live mapped views; boards: schedule-clarity. Frames: L1-L3, K1-K9 | 0 | 0 |
| `HabitsFlowLayout` | `C/R/HabitsContentBlocks.swift:569` | Wrapping flow layout for chips | `RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD] | 1 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 0 |
| `HabitsChip` | `C/R/HabitsContentBlocks.swift:613` | Selectable chip | `RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD] | 1 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 0 |
| `HabitsMarkCircle` | `C/R/HabitsContentBlocks.swift:649` | Marked or unmarked habit circle | `RedesignClarityScreen` (ClarityScreen.swift) [L1-L3 · RD] | 1 files; reaches 2 live mapped views; boards: schedule-clarity. Frames: L1-L3, K1-K9 | 0 | 0 |
| `HabitsHabitRow` | `C/R/HabitsContentBlocks.swift:687` | Habit row with mark and tenure | `RedesignClarityScreen` (ClarityScreen.swift) [L1-L3 · RD]<br>`RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD] | 2 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 1 files / 2 refs: RedesignHabitsFlowPinTests |
| `HabitsBorderedRow` | `C/R/HabitsContentBlocks.swift:796` | Bordered invitation row with forward arrow | `RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD] | 1 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 0 |
| `HabitsEyebrowRow` | `C/R/HabitsContentBlocks.swift:853` | Eyebrow row | `RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD] | 1 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 0 |
| `HabitsHeadline` | `C/R/HabitsContentBlocks.swift:875` | Habits headline text | `RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD] | 1 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 0 |
| `HabitsSub` | `C/R/HabitsContentBlocks.swift:893` | Habits sub text | `RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD] | 1 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 0 |
| `HabitsCTABlock` | `C/R/HabitsContentBlocks.swift:915` | Bottom CTA pill with optional footnote | `RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD] | 1 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 0 |
| `.habitsFlexRole()` | `C/R/HabitsContentBlocks.swift:989` | Modifier tagging a view for HabitsFlexColumn | `RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD] | 1 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 0 |
| `HabitsFlexSpacer` | `C/R/HabitsContentBlocks.swift:995` | Shrinkable spacer for HabitsFlexColumn | `RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD] | 1 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 0 |
| `HabitsScrollFloor` | `C/R/HabitsContentBlocks.swift:1020` | Layout host between scroll view and flex column | none outside its own file (1 refs inside it) | 0 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 0 |
| `HabitsFlexColumn` | `C/R/HabitsContentBlocks.swift:1038` | Column layout that shrinks tagged spacers | `RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD] | 1 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: K1-K9 | 0 | 1 files / 3 refs: WorthyHabitsPinTests |
| `TitheMoveRows` | `C/R/ObligationContentBlocks.swift:44` | Ledger-style move rows | `RedesignObligationMapping` [no frame · root-reachable] **$**<br>`FulfillScreen` (ObligationScreens.swift) [B4 · RD] **$** — Debug: ScreenFixtures.swift | 2 files; reaches 0 mapped views | 2: FulfillScreen, RedesignObligationMapping | 1 files / 5 refs: ObligationScreensPinTests |
| `TithePathCell` | `C/R/OnboardingContentBlocks.swift:196` | Selectable path cell | `ForkScreen` [10 · older] | 1 files; reaches 1 live mapped views; boards: onboarding. Frames: 10 | 0 | 0 |
| `TitheDealCell` | `C/R/OnboardingContentBlocks.swift:316` | Key and value deal cell | `TheDealScreen` [14-16 · older] | 1 files; reaches 1 live mapped views; boards: onboarding. Frames: 14-16 | 0 | 0 |
| `TitheStepsList` | `C/R/OnboardingContentBlocks.swift:427` | Numbered steps list | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `TitheTermsRowCell` | `C/R/SessionLoopContentBlocks.swift:85` | Commit-review terms cell | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `TitheExitGateFigure` | `C/R/SessionLoopContentBlocks.swift:211` | Exit-gate figure and label | `CommitUnlockScreen` (CommitFlowSessionScreens.swift) [E1 · RD]<br>`ConsequenceCarriedScreen` (ConsequenceScreens.swift) [E8,E8c · RD] **$**<br>`ConsequenceConfirmScreen` (ConsequenceScreens.swift) [U7,E4 · RD] **$**<br>`EarnBackScreen` (ConsequenceScreens.swift) [E7 · RD] **$**<br>`GiftIncompleteScreen` (ConsequenceScreens.swift) [E5 · RD] **$**<br>`ExitConfirmScreen` (SessionExitScreens.swift) [E3 · RD] **$**<br>`ExitPendingScreen` (SessionExitScreens.swift) [E2 · RD] | 3 files; reaches 7 live mapped views; boards: session, universal. Frames: U7, E1, E8, E8c, E4, E7, E3, E2, E5 | 5: ConsequenceCarriedScreen, ConsequenceConfirmScreen, EarnBackScreen, ExitConfirmScreen, GiftIncompleteScreen | 0 |
| `TitheSentenceFlow` | `C/R/SessionLoopContentBlocks.swift:591` | Word-by-word wrapping sentence layout | `ShieldPausedNamedLine` (RedesignShieldFlow.swift) [via HomeView S7 · LEGACY] | 1 files; reaches 1 live mapped views; boards: session. Frames: S7 | 0 | 1 files / 4 refs: RedesignSessionLoopFlowPinTests |
| `TitheShieldDial` | `C/R/SessionLoopControls.swift:177` | 296pt sixty-tick shield dial | none outside its own file (1 refs inside it) | 0 files; reaches 0 mapped views | 0 | 1 files / 1 refs: SessionLoopPinTests |
| `TitheSlideToCommit` | `C/R/SessionLoopControls.swift:247` | Slide-to-commit track | `CommitReviewScreen` (CommitFlowSessionScreens.swift) [S3 · RD] **$** | 1 files; reaches 1 live mapped views; boards: session. Frames: S3 | 1: CommitReviewScreen | 3 files / 12 refs: HoldControlAccessibilityTests, RedesignDesignLinterTests, SessionLoopPinTests |
| `TitheKnobConfirm` | `C/R/SessionLoopControls.swift:406` | Cream pill with draggable knob confirm | `ShieldConfirmScreen` (ShieldPhaseScreens.swift) [no frame · not root-reachable] | 1 files; reaches 0 mapped views | 0 | 2 files / 8 refs: HoldControlAccessibilityTests, RedesignDesignLinterTests |
| `TitheAccessibilitySizeFallback` | `C/R/TitheAccessibilitySizeFallback.swift:47` | Modifier: scroll fallback at accessibility type sizes | none outside its own file (1 refs inside it) | 0 files; reaches 3 live mapped views; boards: schedule-clarity, session. Frames: S3, B4, K1-K9 | 0 | 1 files / 2 refs: AccessibilitySizeFallbackPinTests |
| `.titheAccessibilitySizeFallback()` | `C/R/TitheAccessibilitySizeFallback.swift:92` | Applies TitheAccessibilitySizeFallback | `CommitReviewScreen` (CommitFlowSessionScreens.swift) [S3 · RD] **$**<br>`RedesignHabitsScreen` (HabitsScreens.swift) [K1-K9 · RD]<br>`FulfillScreen` (ObligationScreens.swift) [B4 · RD] **$** | 3 files; reaches 3 live mapped views; boards: schedule-clarity, session. Frames: S3, B4, K1-K9 | 2: CommitReviewScreen, FulfillScreen | 0 |
| `TitheArrowGlyph.Left` | `C/R/TitheArrowGlyph.swift:45` | TitheArrowGlyph.Left shape | none outside its own file (1 refs inside it) | 0 files; reaches 22 live mapped views (+6 not live); boards: onboarding, session. Frames: B8, S1h, 28, 27, 20, 17, 21, 18, 19, 39, 33, 34, 10, 30, 29, 32, 11-13, 36, 23-26, 22, 38, 14-16 | 0 | 1 files / 3 refs: BackGlyphPinTests |
| `TitheArrowGlyph.ChevronLeft` | `C/R/TitheArrowGlyph.swift:71` | TitheArrowGlyph.ChevronLeft shape | none outside its own file (1 refs inside it) | 0 files; reaches 6 live mapped views; boards: onboarding, session. Frames: S2, S3, E1, 09, 31, 01-05 | 0 | 1 files / 2 refs: BackGlyphPinTests |
| `TitheArrowGlyph.Right` | `C/R/TitheArrowGlyph.swift:90` | TitheArrowGlyph.Right shape | none outside its own file (1 refs inside it) | 0 files; reaches 1 live mapped views; boards: onboarding, session. Frames: S1h, 23-26 | 0 | 1 files / 2 refs: BackGlyphPinTests |
| `TitheBackGlyph` | `C/R/TitheArrowGlyph.swift:138` | Back arrow glyph view | `TitheOnboardingSpineChrome` (OnboardingContentBlocks.swift) [shared, see its row]<br>`TitheSessionChrome` (SessionLoopControls.swift) [shared, see its row]<br>`PermissionsScreen` [S1h,23-26 · RD (S1h) / older (23-26)]<br>`SignInScreen` [22 · older] | 4 files; reaches 22 live mapped views (+6 not live); boards: onboarding, session. Frames: B8, S1h, 28, 27, 20, 17, 21, 18, 19, 39, 33, 34, 10, 30, 29, 32, 11-13, 36, 23-26, 22, 38, 14-16 | 0 | 0 |
| `TitheChevronBackGlyph` | `C/R/TitheArrowGlyph.swift:159` | Bare chevron back glyph view | `CommitPathsScreen` (CommitFlowSessionScreens.swift) [S2 · RD]<br>`CommitReviewScreen` (CommitFlowSessionScreens.swift) [S3 · RD] **$**<br>`CommitUnlockScreen` (CommitFlowSessionScreens.swift) [E1 · RD]<br>`HowItWorksScreen` [09 · RD]<br>`LinkConsentScreen` [31 · older] **$**<br>`ManifestoScreen` [01-05 · RD]<br>`ShieldConfirmScreen` (ShieldPhaseScreens.swift) [no frame · not root-reachable] | 5 files; reaches 6 live mapped views; boards: onboarding, session. Frames: S2, S3, E1, 09, 31, 01-05 | 2: CommitReviewScreen, LinkConsentScreen | 0 |
| `TitheForwardGlyph` | `C/R/TitheArrowGlyph.swift:178` | Forward arrow glyph view | `PermissionsScreen` [S1h,23-26 · RD (S1h) / older (23-26)] | 1 files; reaches 1 live mapped views; boards: onboarding, session. Frames: S1h, 23-26 | 0 | 0 |
| `.titheAnnouncesScreenChange()` | `C/R/TitheHoldButton.swift:80` | Modifier: VoiceOver screen-change announcement | `RedesignAuditFlow` [no frame · root-reachable]<br>`RedesignFitnessFlow` [no frame · root-reachable]<br>`RedesignHabitsFlow` [no frame · root-reachable]<br>`RedesignLinkFlow` [shared, see its row] **$**<br>`RedesignOnboardingContainerView` [no frame · root-reachable]<br>`RedesignPermissionsFlow` [no frame · root-reachable]<br>`RedesignSetupFlow` [shared, see its row]<br>`RedesignStartingScheduleFlow` [no frame · root-reachable]<br>`TitheApp` [no frame · root-reachable] | 9 files; reaches 1 live mapped views; boards: session. Frames: S7 | 1: RedesignLinkFlow | 0 |
| `.titheMarkAccessibility()` | `C/R/TitheMarkAccessibility.swift:39` | Modifier: accessibility for the Tithe mark | `TitheHabitsChrome` (HabitsContentBlocks.swift) [shared, see its row]<br>`TitheOnboardingSpineChrome` (OnboardingContentBlocks.swift) [shared, see its row]<br>`TitheSessionChrome` (SessionLoopControls.swift) [shared, see its row]<br>`SessionCompleteScreen` (SessionExitScreens.swift) [S6 · RD]<br>`SignInScreen` [22 · older]<br>`TitheWordmark` (SignInScreen.swift) [shared, see its row] | 5 files; reaches 24 live mapped views (+6 not live); boards: onboarding, schedule-clarity, session. Frames: B8, S1h, S6, 28, 27, 20, 17, 21, 18, 19, 39, 33, 34, 10, 30, 29, 32, 11-13, 36, 23-26, 22, 38, 14-16, K1-K9 | 0 | 0 |
| `TitheTabGlyph.Schedule` | `C/R/TitheTabGlyph.swift:42` | TitheTabGlyph.Schedule shape | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `TitheTabGlyph.Clarity` | `C/R/TitheTabGlyph.swift:62` | TitheTabGlyph.Clarity shape | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `TitheTabGlyph.Community` | `C/R/TitheTabGlyph.swift:86` | TitheTabGlyph.Community shape | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `TitheTabGlyph.Settings` | `C/R/TitheTabGlyph.swift:126` | TitheTabGlyph.Settings shape | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `.titheLineBox()` | `D/TitheDesignSystem.swift:2393` | Modifier: house line-box (line height) treatment | 60 consumer files (redesign 60). Mapped views reached by status: RD 31, older 21, out of flow 3, DBG 3, unreachable at launch 1, live 1, RD (S1h) / older (23-26) 1, post-launch 1, RD skin over legacy host 1, LEGACY 1. Boards: community-settings, home, onboarding, schedule-clarity, session, system, universal. — preview only: TitheGroundScreen.swift, TitheStatementScreen.swift | 60 files; reaches 56 live mapped views (+8 not live); boards: community-settings, home, onboarding, schedule-clarity, session, system, universal | 20: CharityPickerScreen, CommitReviewScreen, ConsequenceCarriedScreen, ConsequenceCompletedScreen, ConsequenceConfirmScreen, EarnBackScreen, ExitConfirmScreen, FulfillScreen, GiftIncompleteScreen, InertRow, LedgerScreen, LinkCheckingScreen, LinkChooseScreen, LinkCompleteScreen, LinkConsentScreen, ObDebtSettleScreen, ObPendingScreen, PaywallScreen, ShieldRestoreFailedSheet, TitheMoveRows | 1 files / 5 refs: RedesignTokenPinTests |
| `.showThirds()` | `D/TitheDesignSystem.swift:2449` | Modifier: DEBUG thirds grid overlay | `ActiveSessionView` [via HomeView S7 · LEGACY]<br>`CommitPathsView` [via HomeView S7 · LEGACY]<br>`CommitReviewView` [via HomeView S7 · LEGACY] **$**<br>`CommitUnlockView` [no frame · root-reachable]<br>`SessionCompleteView` [via HomeView S7 · LEGACY]<br>`SessionSetupView` [S1 host · LEGACY host]<br>`EarlyExitDecisionView` [no frame · root-reachable]<br>`ExitConfirmView` [no frame · root-reachable] **$** | 8 files; reaches 2 live mapped views; boards: session. Frames: S7, S1 host | 2: CommitReviewView, ExitConfirmView | 0 |
| `.titheShadow()` | `D/TitheDesignSystem.swift:2889` | Modifier: shadow by level | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `.titheTypeCeiling()` | `D/TitheDesignSystem.swift:3104` | Modifier: Dynamic Type ceiling | 28 consumer files (pre-redesign 20, redesign 8). Mapped views reached by status: LEGACY 5, RD 1, LEGACY host 1. Boards: community-settings, session, system. | 28 files; reaches 7 live mapped views; boards: community-settings, session, system | 7: LedgerView, LinkAccountsPlaidSheetModifier, PaywallView, RedesignConsequenceClaimFlow, RedesignFulfillFlow, RedesignPaywallFlow, Screen9B_LinkAccounts | 0 |
| `TitheLogo` | `D/TitheDesignSystem.swift:3111` | Tithe logo image with text fallback | `TitheTermsSheet` [shared, see its row]<br>`SignInView` [G2 · LEGACY]<br>`PaywallView` [G3 · LEGACY] **$** | 3 files; reaches 2 live mapped views; boards: system. Frames: G3, G2 | 1: PaywallView | 0 |
| `TithePrimaryButtonStyle` | `D/TitheDesignSystem.swift:3135` | Primary button style | `ScheduleDayView` [via HomeView S7 · LEGACY]<br>`ScheduleMonthView` [shared, see its row]<br>`ScheduleOverviewRow` [via HomeView S7 · LEGACY] | 3 files; reaches 1 live mapped views; boards: session. Frames: S7 | 0 | 0 |

File-private helpers in the shared folders (cannot have outside consumers; they change the look
of the component that owns them):

- `PressBody` `C/AppControls.swift:46` (View)
- `DissolveMask` `C/EditorialImageView.swift:257` (ViewModifier)
- `HabitsCueGesture` `C/R/HabitsContentBlocks.swift:775` (ViewModifier)
- `UndimmedStyle` `C/R/TithePillButton.swift:254` (ButtonStyle)
- `TabBarContainer` `C/R/TitheTabBar.swift:137` (ViewModifier)
- `LargeContentViewer` `C/R/TitheTabBar.swift:192` (ViewModifier)
- `TermsSheetPresentationAnimation` `C/R/TitheTermsSheet.swift:108` (ViewModifier)
- `TitheLineBoxModifier` `D/TitheDesignSystem.swift:2363` (ViewModifier)
- `ThirdsOverlay` `D/TitheDesignSystem.swift:2416` (ViewModifier)
- `HidesShellTabBar` `D/TitheTabShell.swift:77` (ViewModifier)

## 5. Token namespaces and CopyBank

Counts only. Every screen is a consumer of the first rows; a value change here is a
whole-app visual change. `TitheDesignSystem.swift` is canonical (DEC-025).

| Namespace | Declared in | App files (non-Debug) | Debug files | Test files | Other targets | Note |
|---|---|---|---|---|---|---|
| `TitheColors` | `D/TitheDesignSystem.swift:7` | 111 files / 1049 refs | 1 files / 3 refs | 8 files / 83 refs | TitheWidgets: 1 file / 15 refs | Colour tokens |
| `TitheTypography` | `D/TitheDesignSystem.swift:622` | 116 files / 957 refs | 1 files / 2 refs | 13 files / 258 refs | TitheWidgets: 1 file / 12 refs | Type tokens |
| `TitheType` | `D/TitheDesignSystem.swift:2148` | 13 files / 104 refs | 0 | 4 files / 30 refs | 0 | Redesign type ramp |
| `TitheDark` | `D/TitheDesignSystem.swift:1800` | 42 files / 560 refs | 0 | 6 files / 70 refs | 0 | Dark-ground colour set |
| `TitheSpacing` | `D/TitheDesignSystem.swift:2464` | 44 files / 319 refs | 0 | 2 files / 8 refs | TitheWidgets: 1 file / 7 refs | Spacing tokens |
| `TitheRadius` | `D/TitheDesignSystem.swift:2499` | 33 files / 73 refs | 0 | 2 files / 26 refs | 0 | Radius tokens |
| `TitheOpacity` | `D/TitheDesignSystem.swift:2766` | 67 files / 169 refs | 1 files / 1 refs | 5 files / 18 refs | TitheWidgets: 1 file / 5 refs | Opacity ladder |
| `TitheLayout` | `D/TitheDesignSystem.swift:2918` | 17 files / 44 refs | 0 | 3 files / 14 refs | 0 | Layout constants |
| `TitheMeasure` | `D/TitheDesignSystem.swift:2982` | 3 files / 6 refs | 0 | 1 files / 1 refs | 0 | Text measure |
| `TitheSubMeasure` | `D/TitheDesignSystem.swift:3030` | 17 files / 19 refs | 0 | 2 files / 11 refs | 0 | Sub-text measure |
| `Thirds` | `D/TitheDesignSystem.swift:2405` | 2 files / 2 refs | 0 | 1 files / 2 refs | 0 | Thirds grid |
| `TitheAnimation` | `D/TitheDesignSystem.swift:2563` | 44 files / 147 refs | 0 | 2 files / 3 refs | 0 | Motion tokens |
| `TitheButtonMotion` | `D/TitheDesignSystem.swift:3067` | 3 files / 6 refs | 0 | 1 files / 2 refs | 0 | Button press motion |
| `TitheHaptics` | `D/TitheDesignSystem.swift:2651` | 49 files / 92 refs | 0 | 0 | 0 | Haptics |
| `TitheAccessibility` | `D/TitheDesignSystem.swift:3082` | 6 files / 9 refs | 0 | 0 | 0 | Accessibility constants |
| `TitheShadow` | `D/TitheDesignSystem.swift:2869` | 0 | 0 | 0 | 0 | Shadow tokens |
| `TitheShadowLevel` | `D/TitheDesignSystem.swift:2912` | 0 | 0 | 0 | 0 | Shadow levels |
| `TitheTabsTheme` | `D/TitheTabsTheme.swift:72` | 5 files / 25 refs | 0 | 1 files / 40 refs | 0 | Tab surfaces theme |
| `HabitsMetrics` | `C/R/HabitsContentBlocks.swift:248` | 3 files / 83 refs | 0 | 1 files / 1 refs | 0 | Habits metrics (component-local) |
| `HabitsTheme` | `C/R/HabitsContentBlocks.swift:167` | 0 | 0 | 1 files / 10 refs | 0 | Habits theme (component-local) |
| `TitheExitGateMetrics` | `C/R/SessionLoopContentBlocks.swift:193` | 3 files / 8 refs | 0 | 2 files / 7 refs | 0 | Exit-gate metrics (component-local) |
| `TitheTabSurfaceMetrics` | `C/R/TabSurfaceBlocks.swift:121` | 1 files / 1 refs | 0 | 1 files / 3 refs | 0 | Tab surface metrics (component-local) |
| `TitheConfirmAccessibility` | `C/R/TitheHoldButton.swift:45` | 1 files / 6 refs | 0 | 1 files / 14 refs | 0 | Hold/confirm accessibility strings |
| `CopyBank` | `T/Utilities/CopyBank.swift:26` | 72 files / 436 refs | 3 files / 5 refs | 38 files / 428 refs | 0 | All member-facing strings |

`Tithe/Theme.swift:5` also declares `Color.init(hex:)`, the initialiser the token files are
built on; DEC-025 bans it in Screens/, Views/ and Components/. Its call sites were not mapped
here (not checked).

## 6. FROZEN and pre-redesign shared components

### 6a. FROZEN: do not extend (DEC-025)

`Tithe/Design/AppDesignSystem.swift` and `Tithe/Design/FocusHome.swift`. Neither file declares
a View; they declare token namespaces. `AppText`, `AppSurface` and `TitheSuedeChrome` are shown
for completeness and are not in a frozen file.

| Namespace | Declared in | App files (non-Debug) | Debug files | Test files | Other targets | Note |
|---|---|---|---|---|---|---|
| `AppColor` | `D/AppDesignSystem.swift:36` | 25 files / 264 refs | 0 | 1 files / 1 refs | 0 | AppDesignSystem |
| `AppGradient` | `D/AppDesignSystem.swift:103` | 4 files / 4 refs | 0 | 0 | 0 | AppDesignSystem |
| `AppFont` | `D/AppDesignSystem.swift:142` | 21 files / 128 refs | 0 | 1 files / 9 refs | 0 | AppDesignSystem; typealias of `TitheTypography.Handoff` |
| `Space` | `D/AppDesignSystem.swift:148` | 24 files / 229 refs | 0 | 0 | 0 | AppDesignSystem |
| `Radius` | `D/AppDesignSystem.swift:164` | 5 files / 22 refs | 0 | 0 | 0 | AppDesignSystem |
| `Elevation` | `D/AppDesignSystem.swift:177` | 2 files / 3 refs | 0 | 0 | 0 | AppDesignSystem |
| `AppMotion` | `D/AppDesignSystem.swift:206` | 11 files / 27 refs | 0 | 0 | 0 | AppDesignSystem |
| `FocusHomePalette` | `D/FocusHome.swift:19` | 6 files / 10 refs | 0 | 2 files / 3 refs | 0 | FocusHome |
| `FocusHomeMetrics` | `D/FocusHome.swift:129` | 0 | 0 | 0 | 0 | FocusHome |
| `FocusHomeType` | `D/FocusHome.swift:159` | 0 | 0 | 1 files / 3 refs | 0 | FocusHome; typealias of `TitheTypography.Focus` |
| `AppText` | `C/AppControls.swift:85` | 21 files / 47 refs | 0 | 0 | 0 | declared in `AppControls.swift`, not in a frozen file |
| `AppSurface` | `C/AppControls.swift:101` | 0 | 0 | 0 | 0 | declared in `AppControls.swift`, not in a frozen file |
| `TitheSuedeChrome` | `C/TitheSuedeBackground.swift:238` | 2 files / 4 refs | 0 | 0 | 0 | declared in `TitheSuedeBackground.swift` |

Who still uses the frozen namespaces (app target, tests excluded). "Statically live" is the
root-reachable test from the legend, or a FRAME-MAP live status; "not checked" means the hit
is in file-level code or an extension of a system type, which the chain cannot place.

| Consumer file | Frozen namespaces used (refs) | Top-level types that use them → frame · status | Statically live? |
|---|---|---|---|
| `C/AppControls.swift` | AppColor 65, AppFont 34, Radius 11, Space 8, AppMotion 3, Elevation 2, AppGradient 1 | `AccountCard` [shared component; reaches 0 live mapped views; root-reachable]<br>`AppPressStyle` [shared component; reaches 7 live mapped views; root-reachable]<br>`AppText` [no frame · root-reachable]<br>`ChecklistRow` [shared component; reaches 0 live mapped views; root-reachable]<br>`CreamPill` [shared component; reaches 0 live mapped views; root-reachable]<br>`FieldRow` [shared component; reaches 0 live mapped views; not root-reachable]<br>`GhostPill` [shared component; reaches 1 live mapped views; root-reachable]<br>`Monogram` [shared component; reaches 25 live mapped views; root-reachable]<br>`NoteBlock` [shared component; reaches 0 live mapped views; not root-reachable]<br>`PageHeader` [shared component; reaches 4 live mapped views; root-reachable]<br>`QuietAction` [shared component; reaches 1 live mapped views; root-reachable]<br>`SegmentedRating` [shared component; reaches 0 live mapped views; root-reachable]<br>`SilverCard` [shared component; reaches 3 live mapped views; root-reachable]<br>`SlideToAct` [shared component; reaches 0 live mapped views; not root-reachable]<br>`SlideToCommit` [shared component; reaches 1 live mapped views; root-reachable]<br>`SolidPill` [shared component; reaches 7 live mapped views; root-reachable]<br>`WordmarkLockup` [shared component; reaches 0 live mapped views; root-reachable] | yes |
| `C/CoreLoopControls.swift` | AppMotion 1 | `HoldToConfirm` [shared component; reaches 0 live mapped views; root-reachable] | yes |
| `C/EditorialImageView.swift` | FocusHomePalette 1 | `EditorialImageView` [shared component; reaches 1 live mapped views; root-reachable] | yes |
| `C/TemperatureWash.swift` | AppColor 4 | `CommitmentCover` [shared component; reaches 0 live mapped views; root-reachable] | yes |
| `T/Screens/AuditFlowView.swift` | Space 27, AppColor 22, AppFont 9, AppGradient 1 | `AuditBackRow` [no frame · root-reachable]<br>`AuditFlowView` [no frame · root-reachable]<br>`AuditMistGround` [shared component; reaches 2 live mapped views; root-reachable]<br>`AuditSkipRow` [no frame · root-reachable] | yes |
| `T/Screens/Home/HomeComponents.swift` | FocusHomePalette 1 | file-level code | not checked |
| `T/Screens/Home/HomeDestinations.swift` | FocusHomePalette 1 | file-level code | not checked |
| `T/Screens/Home/HomeInsight.swift` | FocusHomePalette 1 | file-level code | not checked |
| `T/Screens/Home/HomeView.swift` | FocusHomePalette 1 | `HomeView` [S7 · LEGACY] | yes |
| `T/Screens/Schedules/StartingScheduleFlowView.swift` | AppColor 12, Space 9, AppFont 6, Radius 4 | `StartingScheduleFlowView` [37 · LEGACY] | yes |
| `T/Screens/Screen10_HealthKitPriming.swift` | Space 6, AppColor 2, AppFont 1 | `Screen10_HealthKitPriming` [no frame · not root-reachable] | no |
| `T/Screens/Screen11_FitnessConfig.swift` | AppColor 17, Space 13, AppFont 5 | `MetricDial` [no frame · root-reachable]<br>`Screen11_FitnessConfig` [no frame · root-reachable] | yes |
| `T/Screens/Screen12_NotificationsPriming.swift` | Space 4, AppColor 2, AppFont 1 | `Screen12_NotificationsPriming` [no frame · not root-reachable] | no |
| `T/Screens/Screen13_Paywall.swift` **$** | AppColor 13, Space 7, AppFont 6, Radius 3, AppMotion 2 | `Screen13_Paywall` [no frame · root-reachable] | yes |
| `T/Screens/Screen14_Celebration.swift` | AppColor 10, Space 7, AppMotion 4, AppFont 3 | `Screen14_Celebration` [no frame · root-reachable] | yes |
| `T/Screens/Screen1_Thesis.swift` | Space 6, AppColor 4, AppFont 3, AppMotion 3 | `Screen1_Thesis` [no frame · root-reachable] | yes |
| `T/Screens/Screen2_Problem.swift` | Space 5, AppMotion 3, AppColor 2, AppGradient 1 | `Screen2_Problem` [no frame · root-reachable] | yes |
| `T/Screens/Screen3_SignIn.swift` | AppFont 9, AppColor 6, FocusHomePalette 5, Space 2, AppMotion 1 | `Screen3_SignIn` [no frame · root-reachable]<br>`ThresholdPalette` [no frame · root-reachable] | yes |
| `T/Screens/Screen4_Tagline.swift` | Space 4, AppMotion 2, AppColor 1, AppGradient 1 | `Screen4_Tagline` [no frame · root-reachable] | yes |
| `T/Screens/Screen5B_HowItWorks.swift` | Space 9, AppColor 4, AppMotion 2, AppFont 1 | `Screen5B_HowItWorks` [no frame · root-reachable] | yes |
| `T/Screens/Screen5_Intent.swift` | Space 9, AppColor 7, Radius 2, AppFont 1 | `Screen5_Intent` [shared component; reaches 0 live mapped views; root-reachable] | yes |
| `T/Screens/Screen6B_PathConcrete.swift` | Space 4, AppColor 2, AppFont 2 | `Screen6B_PathConcrete` [no frame · root-reachable] | yes |
| `T/Screens/Screen6C_TheDeal.swift` | Space 4, AppColor 3, AppFont 3 | `Screen6C_TheDeal` [no frame · root-reachable] | yes |
| `T/Screens/Screen6_Redirect.swift` **$** | Space 47, AppColor 27, AppFont 11, AppMotion 4 | `FitnessGoalEditorSheet` [T9f · LEGACY]<br>`MethodSwitcherSheet` [T9 · LEGACY]<br>`MonthlyStandardEditorSheet` [T10,T10r · LEGACY]<br>`Screen6_Redirect` [no frame · root-reachable]<br>`Screen9C_CharityPicker` [T9c · LEGACY] | yes |
| `T/Screens/Screen7_FamilyControlsPriming.swift` | Space 9, AppColor 7, AppFont 3 | `Screen7_FamilyControlsPriming` [no frame · not root-reachable] | no |
| `T/Screens/Screen8_AppSelection.swift` | Space 7, AppColor 4, AppFont 3 | `Screen8_AppSelection` [no frame · root-reachable] | yes |
| `T/Screens/Screen9B_LinkAccounts.swift` **$** | AppColor 25, Space 21, AppFont 14, Radius 2 | `DestinationRadioRow` [no frame · root-reachable]<br>`Screen9B_LinkAccounts` [no frame · root-reachable] | yes |
| `T/Screens/Screen9_Amount.swift` | AppColor 10, AppFont 5, Space 5 | `Screen9_Amount` [no frame · root-reachable]<br>`StakeDial` [no frame · root-reachable] | yes |
| `T/Screens/SessionSetupPeripherals.swift` | Space 3, AppColor 1 | `SessionSetupView` [S1 host · LEGACY host] | yes |
| `T/Screens/SessionSetupView.swift` | Elevation 1 | `SessionSetupView` [S1 host · LEGACY host] | yes |
| `T/Views/ReceiptView.swift` **$** | AppColor 9, Space 6, AppFont 5, AppMotion 2 | `ReceiptView` [shared component; reaches 1 live mapped views; root-reachable] | yes |
| `T/Views/StoreUnavailableView.swift` | Space 7, AppColor 5, AppFont 3 | `StoreUnavailableView` [G1 · LEGACY] | yes |

### 6b. Pre-redesign shared components (`Tithe/Components/*.swift`, `Tithe/Theme.swift`)

Pre-redesign by location: they sit outside `Components/Redesign/`, where
`docs/CLAUDE-REFERENCE.md:62-65` says screens compose from. No decision freezes these files;
only 6a is frozen. Redesign chrome still draws `Monogram` from `C/AppControls.swift:460`
(`C/R/OnboardingContentBlocks.swift:98`, `C/R/SessionLoopControls.swift:106`,
`C/R/HabitsContentBlocks.swift:453`), so that file is not legacy-only.

| Component | Declared in | What it is | Consumer screens (view, frame IDs, live status) | Consumer count | Money-path consumers | Tests |
|---|---|---|---|---|---|---|
| `PressOpacityStyle` | `C/AppControls.swift:22` | Opacity-only press style | `ActiveSessionView` [via HomeView S7 · LEGACY]<br>`AuditBackRow` (AuditFlowView.swift) [no frame · root-reachable]<br>`AuditSkipRow` (AuditFlowView.swift) [no frame · root-reachable]<br>`CommitPathsView` [via HomeView S7 · LEGACY]<br>`CommitReviewView` [via HomeView S7 · LEGACY] **$**<br>`CommitUnlockView` [no frame · root-reachable]<br>`ManifestoView` [no frame · root-reachable]<br>`PermissionsSequenceView` [no frame · root-reachable]<br>`StartingScheduleFlowView` [37 · LEGACY]<br>`Screen10_HealthKitPriming` [no frame · not root-reachable]<br>`Screen11_FitnessConfig` [no frame · root-reachable]<br>`Screen12_NotificationsPriming` [no frame · not root-reachable]<br>`Screen13_Paywall` [no frame · root-reachable] **$**<br>`Screen3_SignIn` [no frame · root-reachable]<br>`Screen5_Intent` [shared, see its row]<br>`FitnessGoalEditorSheet` (Screen6_Redirect.swift) [T9f · LEGACY] **$**<br>`MonthlyStandardEditorSheet` (Screen6_Redirect.swift) [T10,T10r · LEGACY] **$**<br>`Screen7_FamilyControlsPriming` [no frame · not root-reachable]<br>`Screen8_AppSelection` [no frame · root-reachable]<br>`DestinationRadioRow` (Screen9B_LinkAccounts.swift) [no frame · root-reachable] **$**<br>`Screen9B_LinkAccounts` [no frame · root-reachable] **$**<br>`Screen9_Amount` [no frame · root-reachable]<br>`SessionCompleteView` [via HomeView S7 · LEGACY]<br>`SessionSetupView` (SessionSetupPeripherals.swift) [S1 host · LEGACY host]<br>`SessionSetupView` [S1 host · LEGACY host]<br>`EarlyExitDecisionView` [no frame · root-reachable]<br>`ExitConfirmView` [no frame · root-reachable] **$**<br>`ReceiptView` [shared, see its row] **$** | 25 files; reaches 7 live mapped views; boards: community-settings, onboarding, session. Frames: S7, S1 host, 37, T9f, T9, T10, T10r, T9c | 8: CommitReviewView, DestinationRadioRow, ExitConfirmView, FitnessGoalEditorSheet, MonthlyStandardEditorSheet, ReceiptView, Screen13_Paywall, Screen9B_LinkAccounts | 0 |
| `AppPressStyle` | `C/AppControls.swift:37` | Scale and dim press style | none outside its own file (3 refs inside it) | 0 files; reaches 7 live mapped views; boards: community-settings, onboarding, session. Frames: S7, S1 host, 37, T9f, T9, T10, T10r, T9c | 0 | 0 |
| `.appReveal()` | `C/AppControls.swift:74` | Modifier: reveal animation | `Screen1_Thesis` [no frame · root-reachable]<br>`Screen2_Problem` [no frame · root-reachable]<br>`Screen4_Tagline` [no frame · root-reachable]<br>`Screen5B_HowItWorks` [no frame · root-reachable]<br>`ReceiptView` [shared, see its row] **$** | 5 files; reaches 1 live mapped views; boards: session. Frames: S7 | 1: ReceiptView | 0 |
| `SolidPill` | `C/AppControls.swift:107` | Full-width ink capsule CTA | `AuditFlowView` [no frame · root-reachable]<br>`ClarityHomeView` (AuditHistoryView.swift) [shared, see its row]<br>`StartingScheduleFlowView` [37 · LEGACY]<br>`Screen10_HealthKitPriming` [no frame · not root-reachable]<br>`Screen11_FitnessConfig` [no frame · root-reachable]<br>`Screen12_NotificationsPriming` [no frame · not root-reachable]<br>`Screen14_Celebration` [no frame · root-reachable]<br>`Screen5B_HowItWorks` [no frame · root-reachable]<br>`Screen5_Intent` [shared, see its row]<br>`FitnessGoalEditorSheet` (Screen6_Redirect.swift) [T9f · LEGACY] **$**<br>`MethodSwitcherSheet` (Screen6_Redirect.swift) [T9 · LEGACY] **$**<br>`MonthlyStandardEditorSheet` (Screen6_Redirect.swift) [T10,T10r · LEGACY] **$**<br>`Screen6_Redirect` [no frame · root-reachable] **$**<br>`Screen9C_CharityPicker` (Screen6_Redirect.swift) [T9c · LEGACY] **$**<br>`Screen7_FamilyControlsPriming` [no frame · not root-reachable]<br>`Screen8_AppSelection` [no frame · root-reachable]<br>`Screen9B_LinkAccounts` [no frame · root-reachable] **$**<br>`Screen9_Amount` [no frame · root-reachable]<br>`SessionSetupView` (SessionSetupPeripherals.swift) [S1 host · LEGACY host] | 15 files; reaches 7 live mapped views; boards: community-settings, onboarding, session. Frames: S7, S1 host, 37, T9f, T9, T10, T10r, T9c | 6: FitnessGoalEditorSheet, MethodSwitcherSheet, MonthlyStandardEditorSheet, Screen6_Redirect, Screen9B_LinkAccounts, Screen9C_CharityPicker | 0 |
| `GhostPill` | `C/AppControls.swift:160` | Transparent hairline capsule | `AuditFlowView` [no frame · root-reachable]<br>`Screen1_Thesis` [no frame · root-reachable]<br>`Screen2_Problem` [no frame · root-reachable]<br>`Screen4_Tagline` [no frame · root-reachable]<br>`Screen6B_PathConcrete` [no frame · root-reachable]<br>`Screen6C_TheDeal` [no frame · root-reachable]<br>`ReceiptView` [shared, see its row] **$** | 7 files; reaches 1 live mapped views; boards: session. Frames: S7 | 1: ReceiptView | 0 |
| `CreamPill` | `C/AppControls.swift:207` | Champagne capsule CTA for dark grounds | `Screen13_Paywall` [no frame · root-reachable] **$** | 1 files; reaches 0 mapped views | 1: Screen13_Paywall | 0 |
| `QuietAction` | `C/AppControls.swift:248` | Borderless centered text button | `StartingScheduleFlowView` [37 · LEGACY]<br>`Screen12_NotificationsPriming` [no frame · not root-reachable]<br>`Screen13_Paywall` [no frame · root-reachable] **$**<br>`Screen7_FamilyControlsPriming` [no frame · not root-reachable]<br>`Screen8_AppSelection` [no frame · root-reachable]<br>`Screen9B_LinkAccounts` [no frame · root-reachable] **$** | 6 files; reaches 1 live mapped views; boards: onboarding. Frames: 37 | 2: Screen13_Paywall, Screen9B_LinkAccounts | 0 |
| `PageHeader` | `C/AppControls.swift:273` | Inline page header with back chevron | `Screen13_Paywall` [no frame · root-reachable] **$**<br>`Screen2_Problem` [no frame · root-reachable]<br>`Screen4_Tagline` [no frame · root-reachable]<br>`Screen5B_HowItWorks` [no frame · root-reachable]<br>`Screen5_Intent` [shared, see its row]<br>`Screen6B_PathConcrete` [no frame · root-reachable]<br>`Screen6C_TheDeal` [no frame · root-reachable]<br>`FitnessGoalEditorSheet` (Screen6_Redirect.swift) [T9f · LEGACY] **$**<br>`MethodSwitcherSheet` (Screen6_Redirect.swift) [T9 · LEGACY] **$**<br>`MonthlyStandardEditorSheet` (Screen6_Redirect.swift) [T10,T10r · LEGACY] **$**<br>`Screen6_Redirect` [no frame · root-reachable] **$**<br>`Screen9C_CharityPicker` (Screen6_Redirect.swift) [T9c · LEGACY] **$** | 8 files; reaches 4 live mapped views; boards: community-settings. Frames: T9f, T9, T10, T10r, T9c | 6: FitnessGoalEditorSheet, MethodSwitcherSheet, MonthlyStandardEditorSheet, Screen13_Paywall, Screen6_Redirect, Screen9C_CharityPicker | 0 |
| `FieldRow` | `C/AppControls.swift:345` | Hairline label and value field row | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `NoteBlock` | `C/AppControls.swift:391` | Hairline-framed label and value note | `Screen10_HealthKitPriming` [no frame · not root-reachable]<br>`Screen7_FamilyControlsPriming` [no frame · not root-reachable] | 2 files; reaches 0 mapped views | 0 | 0 |
| `.appGround()` | `C/AppControls.swift:434` | Modifier: app ground | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `Monogram` | `C/AppControls.swift:460` | Monogram glyph | `TitheHabitsChrome` (HabitsContentBlocks.swift) [shared, see its row]<br>`TitheOnboardingSpineChrome` (OnboardingContentBlocks.swift) [shared, see its row]<br>`TitheSessionChrome` (SessionLoopControls.swift) [shared, see its row]<br>`ActiveSessionView` [via HomeView S7 · LEGACY]<br>`CommitPathsView` [via HomeView S7 · LEGACY]<br>`CommitReviewView` [via HomeView S7 · LEGACY] **$**<br>`GateScreenTimeScreen` [G5 · RD]<br>`PermissionsScreen` [S1h,23-26 · RD (S1h) / older (23-26)]<br>`SessionCompleteScreen` (SessionExitScreens.swift) [S6 · RD]<br>`Screen14_Celebration` [no frame · root-reachable] | 10 files; reaches 25 live mapped views (+6 not live); boards: onboarding, schedule-clarity, session, system. Frames: S7, B8, S1h, S6, 28, 27, 20, 17, 21, 18, 19, 39, 33, 34, 10, 30, 29, 32, 11-13, 36, 23-26, 38, 14-16, K1-K9, G5 | 1: CommitReviewView | 0 |
| `WordmarkLockup` | `C/AppControls.swift:486` | Glyph and TITHE lockup | `Screen1_Thesis` [no frame · root-reachable] | 1 files; reaches 0 mapped views | 0 | 0 |
| `SilverCard` | `C/AppControls.swift:506` | Metallic selectable destination card | `Screen5B_HowItWorks` [no frame · root-reachable]<br>`FitnessGoalEditorSheet` (Screen6_Redirect.swift) [T9f · LEGACY] **$**<br>`MethodSwitcherSheet` (Screen6_Redirect.swift) [T9 · LEGACY] **$**<br>`Screen6_Redirect` [no frame · root-reachable] **$**<br>`Screen9C_CharityPicker` (Screen6_Redirect.swift) [T9c · LEGACY] **$** | 2 files; reaches 3 live mapped views; boards: community-settings. Frames: T9f, T9, T9c | 4: FitnessGoalEditorSheet, MethodSwitcherSheet, Screen6_Redirect, Screen9C_CharityPicker | 0 |
| `ChecklistRow` | `C/AppControls.swift:595` | Row with trailing checkbox | `AuditFlowView` [no frame · root-reachable] | 1 files; reaches 0 mapped views | 0 | 0 |
| `SegmentedRating` | `C/AppControls.swift:651` | Four-segment frequency control | `AuditFlowView` [no frame · root-reachable] | 1 files; reaches 0 mapped views | 0 | 0 |
| `SlideToAct` | `C/AppControls.swift:696` | Slide-to-act track | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `SlideToCommit` | `C/AppControls.swift:826` | Commit-review slider (legacy) | `CommitReviewView` [via HomeView S7 · LEGACY] **$** | 1 files; reaches 1 live mapped views; boards: session. Frames: S7 | 1: CommitReviewView | 0 |
| `AccountCard` | `C/AppControls.swift:941` | Linked-account confirmation row | `Screen9B_LinkAccounts` [no frame · root-reachable] **$** | 1 files; reaches 0 mapped views | 1: Screen9B_LinkAccounts | 0 |
| `HoldToConfirm` | `C/CoreLoopControls.swift:161` | 900ms hold pill (legacy) | `EarlyExitDecisionView` [no frame · root-reachable] | 1 files; reaches 0 mapped views | 0 | 0 |
| `CountdownDial` | `C/CoreLoopControls.swift:373` | 296pt countdown dial (legacy) | `ActiveSessionView` [via HomeView S7 · LEGACY] | 1 files; reaches 1 live mapped views; boards: session. Frames: S7 | 0 | 0 |
| `FactCell` | `C/CoreLoopControls.swift:457` | Slim fact row (legacy) | `CommitReviewView` [via HomeView S7 · LEGACY] **$** | 1 files; reaches 1 live mapped views; boards: session. Frames: S7 | 1: CommitReviewView | 0 |
| `ProtoPill` | `C/CoreLoopControls.swift:490` | Small labeled pill | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `SwipeDeck` | `C/CoreLoopControls.swift:524` | Horizontal paging deck (legacy) | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `EditorialImageView` | `C/EditorialImageView.swift:42` | Editorial photograph view with dissolve | `ActiveSessionView` [via HomeView S7 · LEGACY]<br>`CommitPathsView` [via HomeView S7 · LEGACY]<br>`CommitReviewView` [via HomeView S7 · LEGACY] **$**<br>`HomeHero` (HomeComponents.swift) [via HomeView S7 · LEGACY]<br>`ManifestoView` [no frame · root-reachable]<br>`Screen1_Thesis` [no frame · root-reachable]<br>`Screen3_SignIn` [no frame · root-reachable]<br>`SessionCompleteView` [via HomeView S7 · LEGACY] | 8 files; reaches 1 live mapped views; boards: session. Frames: S7 | 1: CommitReviewView | 0 |
| `CommitmentCover` | `C/TemperatureWash.swift:14` | Dusk-espresso gradient cover ground | `Screen13_Paywall` [no frame · root-reachable] **$**<br>`Screen6B_PathConcrete` [no frame · root-reachable]<br>`Screen6C_TheDeal` [no frame · root-reachable] | 3 files; reaches 0 mapped views | 1: Screen13_Paywall | 0 |
| `TitheOnboardingScreen` | `C/TitheScreenWrapper.swift:14` | Dark onboarding template wrapper | `QuizScreen1_WhatMatters` [via SettingsView T1,T11,T12,Sign out,Delete account,Delete failed · LEGACY]<br>`QuizScreen2_StressSources` [via SettingsView T1,T11,T12,Sign out,Delete account,Delete failed · LEGACY]<br>`QuizScreen3_Pace` [via SettingsView T1,T11,T12,Sign out,Delete account,Delete failed · LEGACY] | 3 files; reaches 1 live mapped views; boards: community-settings. Frames: T1, T11, T12, Sign out, Delete account, Delete failed | 0 | 0 |
| `TitheFadeInModifier` | `C/TitheScreenWrapper.swift:58` | Standard fade-in modifier | none outside its own file (1 refs inside it) | 0 files; reaches 0 mapped views | 0 | 0 |
| `.titheFadeIn()` | `C/TitheScreenWrapper.swift:81` | Applies TitheFadeInModifier | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `TitheSelectionPill` | `C/TitheSelectionPill.swift:26` | Selection pill for single or multi select | `QuizScreen1_WhatMatters` [via SettingsView T1,T11,T12,Sign out,Delete account,Delete failed · LEGACY]<br>`QuizScreen2_StressSources` [via SettingsView T1,T11,T12,Sign out,Delete account,Delete failed · LEGACY]<br>`QuizScreen3_Pace` [via SettingsView T1,T11,T12,Sign out,Delete account,Delete failed · LEGACY] | 3 files; reaches 1 live mapped views; boards: community-settings. Frames: T1, T11, T12, Sign out, Delete account, Delete failed | 0 | 0 |
| `TitheSuedeBackground` | `C/TitheSuedeBackground.swift:16` | Suede textured blue ground | `SuedeInfoSheet` (TitheSuedeControls.swift) [shared, see its row] | 1 files; reaches 0 mapped views | 0 | 0 |
| `SuedePressStyle` | `C/TitheSuedeBackground.swift:78` | Suede CTA press style | none outside its own file (2 refs inside it) | 0 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: L4 | 0 | 0 |
| `TitheSuedeCTA` | `C/TitheSuedeBackground.swift:98` | Suede-system CTA | `AuditCommitmentView` [via AuditRetakeView L4 · LEGACY]<br>`AuditPlatformSelectionView` [via AuditRetakeView L4 · LEGACY]<br>`AuditQuestionView` [via AuditRetakeView L4 · LEGACY] | 3 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: L4 | 0 | 0 |
| `TithePhotoBackdrop` | `C/TitheSuedeBackground.swift:174` | Full-bleed photo ground with scrim | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `TitheGlassCTA` | `C/TitheSuedeBackground.swift:200` | Frosted glass CTA | none outside its own file | 0 files; reaches 0 mapped views | 0 | 0 |
| `SuedeInfoSheet` | `C/TitheSuedeControls.swift:20` | Explainer sheet on suede ground | `Screen12_NotificationsPriming` [no frame · not root-reachable]<br>`Screen3_SignIn` [no frame · root-reachable]<br>`Screen7_FamilyControlsPriming` [no frame · not root-reachable] | 3 files; reaches 0 mapped views | 0 | 0 |
| `TitheContinueButton` | `T/Theme.swift:37` | Continue button (Theme.swift) | `QuizScreen1_WhatMatters` [via SettingsView T1,T11,T12,Sign out,Delete account,Delete failed · LEGACY]<br>`QuizScreen2_StressSources` [via SettingsView T1,T11,T12,Sign out,Delete account,Delete failed · LEGACY]<br>`QuizScreen3_Pace` [via SettingsView T1,T11,T12,Sign out,Delete account,Delete failed · LEGACY]<br>`QuizScreen4_Results` [via SettingsView T1,T11,T12,Sign out,Delete account,Delete failed · LEGACY]<br>`StartingScheduleFlowView` [37 · LEGACY] | 5 files; reaches 2 live mapped views; boards: community-settings, onboarding. Frames: 37, T1, T11, T12, Sign out, Delete account, Delete failed | 0 | 0 |

### 6c. Pre-redesign shared pieces declared inside screen files

| Component | Declared in | What it is | Consumer screens (view, frame IDs, live status) | Consumer count | Money-path consumers | Tests |
|---|---|---|---|---|---|---|
| `AuditMistGround` | `T/Screens/AuditFlowView.swift:361` |  | `StartingScheduleFlowView` [37 · LEGACY]<br>`Screen10_HealthKitPriming` [no frame · not root-reachable]<br>`Screen11_FitnessConfig` [no frame · root-reachable]<br>`Screen12_NotificationsPriming` [no frame · not root-reachable]<br>`Screen7_FamilyControlsPriming` [no frame · not root-reachable]<br>`Screen8_AppSelection` [no frame · root-reachable]<br>`Screen9B_LinkAccounts` [no frame · root-reachable] **$**<br>`Screen9_Amount` [no frame · root-reachable]<br>`ReceiptView` [shared, see its row] **$** | 9 files; reaches 2 live mapped views; boards: onboarding, session. Frames: S7, 37 | 2: ReceiptView, Screen9B_LinkAccounts | 0 |
| `AuditPill` | `T/Screens/AuditPlatformSelectionView.swift:76` |  | `AuditCommitmentView` [via AuditRetakeView L4 · LEGACY]<br>`AuditQuestionView` [via AuditRetakeView L4 · LEGACY] | 2 files; reaches 1 live mapped views; boards: schedule-clarity. Frames: L4 | 0 | 0 |
| `ScheduleOverviewSection` | `T/Screens/Schedules/ScheduleOverviewRow.swift:170` |  | `ScheduleDayView` [via HomeView S7 · LEGACY]<br>`ScheduleMonthView` [shared, see its row] | 2 files; reaches 1 live mapped views; boards: session. Frames: S7 | 0 | 0 |
| `Screen5_Intent` | `T/Screens/Screen5_Intent.swift:10` |  | `OnboardingContainerView` [no frame · root-reachable]<br>`RedesignOnboardingContainerView` [no frame · root-reachable] | 2 files; reaches 0 mapped views | 0 | 0 |
| `ExitGateGrain` | `T/Views/EarlyExitDecisionView.swift:154` |  | `SessionCompleteView` [via HomeView S7 · LEGACY]<br>`ExitConfirmView` [no frame · root-reachable] **$** | 2 files; reaches 1 live mapped views; boards: session. Frames: S7 | 1: ExitConfirmView | 0 |

## 7. Extension, widget and watch targets

Target membership read from the Sources build phases in `Tithe.xcodeproj/project.pbxproj`
(verified in the project file; not verified by building).

| Target | Swift sources compiled (pbxproj line of the Sources phase) | Shares with the app | Redeclares its own |
|---|---|---|---|
| TitheWidgets | `TitheWidgetsBundle.swift`, `Tithe/Design/TitheDesignSystem.swift`, `Tithe/Theme.swift`, `Tithe/Models/TitheSessionAttributes.swift` (`:2458`, design system at `:2464`, Theme at `:2465`) | Token namespaces: `TitheColors` 15 refs, `TitheTypography` 12, `TitheSpacing` 7, `TitheOpacity` 5 (first uses `TitheWidgets/TitheWidgetsBundle.swift:36-52`), and `TitheSessionAttributes`. No shared View, modifier or style is referenced, although `TitheLogo`, `TithePrimaryButtonStyle`, `TitheContinueButton` and the `extension View` helpers in those two files are compiled into the target. | All its views: `TitheSessionLiveActivity` (`:31`), `LockScreenSessionView` (`:86`, private), `TitheLedgerWidget` (`:120`), `LedgerWidgetView` (`:168`), and a private `widgetContainerBackground` modifier (`:229`). Frames X1, X2. |
| TitheWatch | `TitheWatch/TitheWatchApp.swift` only (`:2450`) | Nothing. | `WatchPalette` with literal RGB values (`TitheWatch/TitheWatchApp.swift:36-39`), system fonts, and `WatchSessionView` (`:142`). Frames X6. |
| ShieldConfigExtension | `ShieldConfigurationProvider.swift`, `Tithe/ShieldCopy.swift`, `Tithe/AppGroup.swift`, `Tithe/Models/ScheduleInterval.swift` (`:2816`) | `ShieldCopy` (8 refs), `AppGroup` (10), `ScheduleInterval` (1). Strings only; no SwiftUI. | Its colours: hardcoded `UIColor` duplicates of the tokens (`ShieldConfigExtension/ShieldConfigurationProvider.swift:58-62`). Frames X3. |
| ShieldActionExtension | `ShieldActionExtension.swift`, `Tithe/Models/ManagedSettingsStore+Tithe.swift` (`:2441`) | No look. | Nothing drawn. |
| DeviceActivityMonitorExtension | `DeviceActivityMonitorExtension.swift`, `Tithe/AppGroup.swift`, `Tithe/Models/ManagedSettingsStore+Tithe.swift` (`:2827`) | No look. | Nothing drawn. |

What follows from this:

- A token value change in `TitheDesignSystem.swift` reaches the widget and Live Activity
  (X1, X2) as well as the app. A component change does not.
- The watch (X6) and the shield (X3) do not follow token changes. A palette change has to be
  repeated by hand in `WatchPalette` and in the shield's `UIColor` constants.
- No `CopyBank` reference exists outside the app target and tests.

## 8. Highest blast radius

Ranked by the number of live FRAME-MAP views a change reaches (direct consumers plus those
reached through other shared components). Token namespaces are left out: they reach everything.

| # | Component | Declared in | Live mapped views reached | Direct consumer files | Boards |
|---|---|---|---|---|---|
| 1 | `.titheLineBox()` | `D/TitheDesignSystem.swift:2393` | 56 | 60 | community-settings, home, onboarding, schedule-clarity, session, system, universal |
| 2 | `TithePillButton` | `C/R/TithePillButton.swift:10` | 49 | 47 | community-settings, home, onboarding, schedule-clarity, session, system, universal |
| 3 | `TitheGroundScreen` | `C/R/TitheGroundScreen.swift:23` | 26 | 19 | home, onboarding, schedule-clarity, session, system, universal |
| 4 | `GrainLayer` | `C/R/TitheGroundScreen.swift:189` | 26 | 6 | home, onboarding, schedule-clarity, session, system, universal |
| 5 | `Monogram` | `C/AppControls.swift:460` | 25 | 10 | onboarding, schedule-clarity, session, system |
| 6 | `.titheMarkAccessibility()` | `C/R/TitheMarkAccessibility.swift:39` | 24 | 5 | onboarding, schedule-clarity, session |
| 7 | `TitheBackGlyph` | `C/R/TitheArrowGlyph.swift:138` | 22 | 4 | onboarding, session |
| 8 | `TitheArrowGlyph.Left` | `C/R/TitheArrowGlyph.swift:45` | 22 | 0 | onboarding, session |
| 9 | `TitheMicroLabel` | `C/R/TitheMicroLabel.swift:11` | 20 | 19 | community-settings, home, onboarding, schedule-clarity, session, system, universal |
| 10 | `TitheOnboardingSpineChrome` | `C/R/OnboardingContentBlocks.swift:63` | 19 | 23 | onboarding |

`GrainLayer` and `TitheArrowGlyph.Left` rank high through their owners (`TitheGroundScreen`
and `TitheBackGlyph`, same files). By direct consumer files alone the order is:

1. `.titheLineBox()` — 60 files
2. `TithePillButton` — 47 files
3. `.titheTypeCeiling()` — 28 files
4. `PressOpacityStyle` — 25 files
5. `TitheOnboardingSpineChrome` — 23 files
6. `TitheGroundScreen` — 19 files
7. `TitheMicroLabel` — 19 files
8. `SolidPill` — 15 files
9. `Monogram` — 10 files
10. `TitheTabBar` — 10 files

## 9. Shared components with zero or one consumer

Candidates for the stale-code audit. Listed, not judged: a zero here means no grep hit outside
the component's own file, not that deleting it is safe.

Zero consumers outside their own file:

- `AppPressStyle` `C/AppControls.swift:37` (3 refs in own file)
- `FieldRow` `C/AppControls.swift:345` (no reference anywhere)
- `.appGround()` `C/AppControls.swift:434` (no reference anywhere)
- `SlideToAct` `C/AppControls.swift:696` (no reference anywhere)
- `ProtoPill` `C/CoreLoopControls.swift:490` (no reference anywhere)
- `SwipeDeck` `C/CoreLoopControls.swift:524` (no reference anywhere)
- `TitheChoiceRow` `C/R/AuditContentBlocks.swift:207` (2 refs in own file)
- `TitheRateRow` `C/R/AuditContentBlocks.swift:326` (1 refs in own file)
- `TitheAmountStepper` `C/R/BranchContentBlocks.swift:141` (2 refs in own file)
- `TithePlanCard` `C/R/ConvergenceContentBlocks.swift:123` (1 refs in own file; 1 test files)
- `HabitsBackArrow` `C/R/HabitsContentBlocks.swift:394` (1 refs in own file)
- `HabitsCheck` `C/R/HabitsContentBlocks.swift:422` (1 refs in own file)
- `TitheHabitsChrome` `C/R/HabitsContentBlocks.swift:441` (1 refs in own file; 1 test files)
- `HabitsScrollFloor` `C/R/HabitsContentBlocks.swift:1020` (1 refs in own file)
- `TitheStepsList` `C/R/OnboardingContentBlocks.swift:427` (no reference anywhere)
- `TitheCarriedBlock` `C/R/SessionLoopContentBlocks.swift:26` (no reference anywhere)
- `TitheTermsRowCell` `C/R/SessionLoopContentBlocks.swift:85` (no reference anywhere)
- `TitheShieldDial` `C/R/SessionLoopControls.swift:177` (1 refs in own file; 1 test files)
- `TitheAccessibilitySizeFallback` `C/R/TitheAccessibilitySizeFallback.swift:47` (1 refs in own file; 1 test files)
- `TitheArrowGlyph.Left` `C/R/TitheArrowGlyph.swift:45` (1 refs in own file; 1 test files)
- `TitheArrowGlyph.ChevronLeft` `C/R/TitheArrowGlyph.swift:71` (1 refs in own file; 1 test files)
- `TitheArrowGlyph.Right` `C/R/TitheArrowGlyph.swift:90` (1 refs in own file; 1 test files)
- `TitheDecisionScreen` `C/R/TitheDecisionScreen.swift:10` (1 refs in own file; 1 test files)
- `TitheTabGlyph.Schedule` `C/R/TitheTabGlyph.swift:42` (no reference anywhere)
- `TitheTabGlyph.Clarity` `C/R/TitheTabGlyph.swift:62` (no reference anywhere)
- `TitheTabGlyph.Community` `C/R/TitheTabGlyph.swift:86` (no reference anywhere)
- `TitheTabGlyph.Settings` `C/R/TitheTabGlyph.swift:126` (no reference anywhere)
- `TitheTermsSheet` `C/R/TitheTermsSheet.swift:9` (2 refs in own file; 1 test files)
- `.titheTermsSheet()` `C/R/TitheTermsSheet.swift:71` (1 refs in own file)
- `TitheFadeInModifier` `C/TitheScreenWrapper.swift:58` (1 refs in own file)
- `.titheFadeIn()` `C/TitheScreenWrapper.swift:81` (no reference anywhere)
- `SuedePressStyle` `C/TitheSuedeBackground.swift:78` (2 refs in own file)
- `TithePhotoBackdrop` `C/TitheSuedeBackground.swift:174` (no reference anywhere)
- `TitheGlassCTA` `C/TitheSuedeBackground.swift:200` (no reference anywhere)
- `.titheShadow()` `D/TitheDesignSystem.swift:2889` (no reference anywhere)
- `TabBarInsetWriter` `D/TitheTabShell.swift:179` (1 refs in own file)

Exactly one consumer file:

- `CreamPill` `C/AppControls.swift:207` → `T/Screens/Screen13_Paywall.swift` (Screen13_Paywall)
- `WordmarkLockup` `C/AppControls.swift:486` → `T/Screens/Screen1_Thesis.swift` (Screen1_Thesis)
- `ChecklistRow` `C/AppControls.swift:595` → `T/Screens/AuditFlowView.swift` (AuditFlowView)
- `SegmentedRating` `C/AppControls.swift:651` → `T/Screens/AuditFlowView.swift` (AuditFlowView)
- `SlideToCommit` `C/AppControls.swift:826` → `T/Screens/CommitReviewView.swift` (CommitReviewView)
- `AccountCard` `C/AppControls.swift:941` → `T/Screens/Screen9B_LinkAccounts.swift` (Screen9B_LinkAccounts)
- `HoldToConfirm` `C/CoreLoopControls.swift:161` → `T/Views/EarlyExitDecisionView.swift` (EarlyExitDecisionView)
- `CountdownDial` `C/CoreLoopControls.swift:373` → `T/Screens/ActiveSessionView.swift` (ActiveSessionView)
- `FactCell` `C/CoreLoopControls.swift:457` → `T/Screens/CommitReviewView.swift` (CommitReviewView)
- `TitheRateRows` `C/R/AuditContentBlocks.swift:437` → `R/AuditRatingsScreen.swift` (AuditRatingsScreen)
- `TitheWeightedChoiceBlock` `C/R/BranchContentBlocks.swift:238` → `R/LinkChooseScreen.swift` (LinkChooseScreen)
- `TithePlansBlock` `C/R/ConvergenceContentBlocks.swift:94` → `R/PaywallScreen.swift` (PaywallScreen)
- `HabitsForwardArrow` `C/R/HabitsContentBlocks.swift:408` → `R/ClarityScreen.swift` (RedesignClarityScreen)
- `HabitsFlowLayout` `C/R/HabitsContentBlocks.swift:569` → `R/HabitsScreens.swift` (RedesignHabitsScreen)
- `HabitsChip` `C/R/HabitsContentBlocks.swift:613` → `R/HabitsScreens.swift` (RedesignHabitsScreen)
- `HabitsMarkCircle` `C/R/HabitsContentBlocks.swift:649` → `R/ClarityScreen.swift` (RedesignClarityScreen)
- `HabitsBorderedRow` `C/R/HabitsContentBlocks.swift:796` → `R/HabitsScreens.swift` (RedesignHabitsScreen)
- `HabitsEyebrowRow` `C/R/HabitsContentBlocks.swift:853` → `R/HabitsScreens.swift` (RedesignHabitsScreen)
- `HabitsHeadline` `C/R/HabitsContentBlocks.swift:875` → `R/HabitsScreens.swift` (RedesignHabitsScreen)
- `HabitsSub` `C/R/HabitsContentBlocks.swift:893` → `R/HabitsScreens.swift` (RedesignHabitsScreen)
- `HabitsCTABlock` `C/R/HabitsContentBlocks.swift:915` → `R/HabitsScreens.swift` (RedesignHabitsScreen)
- `.habitsFlexRole()` `C/R/HabitsContentBlocks.swift:989` → `R/HabitsScreens.swift` (RedesignHabitsScreen)
- `HabitsFlexSpacer` `C/R/HabitsContentBlocks.swift:995` → `R/HabitsScreens.swift` (RedesignHabitsScreen)
- `HabitsFlexColumn` `C/R/HabitsContentBlocks.swift:1038` → `R/HabitsScreens.swift` (RedesignHabitsScreen)
- `TithePathCell` `C/R/OnboardingContentBlocks.swift:196` → `R/ForkScreen.swift` (ForkScreen)
- `TitheDealCell` `C/R/OnboardingContentBlocks.swift:316` → `R/TheDealScreen.swift` (TheDealScreen)
- `TitheStatTile` `C/R/SessionLoopContentBlocks.swift:123` → `R/CommitFlowSessionScreens.swift` (CommitUnlockScreen)
- `TitheSwipeDeck` `C/R/SessionLoopContentBlocks.swift:251` → `R/ObligationScreens.swift` (ObDebtSettleScreen)
- `TithePathPanel` `C/R/SessionLoopContentBlocks.swift:501` → `R/CommitFlowSessionScreens.swift` (CommitPathsScreen)
- `TitheSentenceFlow` `C/R/SessionLoopContentBlocks.swift:591` → `I/RedesignShieldFlow.swift` (ShieldPausedNamedLine)
- `TitheRadialGround` `C/R/SessionLoopControls.swift:40` → `R/ShieldPhaseScreens.swift` (ShieldConfirmScreen, ShieldEndedScreen)
- `TitheSlideToCommit` `C/R/SessionLoopControls.swift:247` → `R/CommitFlowSessionScreens.swift` (CommitReviewScreen)
- `TitheKnobConfirm` `C/R/SessionLoopControls.swift:406` → `R/ShieldPhaseScreens.swift` (ShieldConfirmScreen)
- `TitheForwardGlyph` `C/R/TitheArrowGlyph.swift:178` → `R/PermissionsScreen.swift` (PermissionsScreen)
- `TitheSuedeBackground` `C/TitheSuedeBackground.swift:16` → `C/TitheSuedeControls.swift` (SuedeInfoSheet)
- `TitheTabShell` `D/TitheTabShell.swift:110` → `T/TitheApp.swift` (TitheApp)

## 10. Not checked, and how to regenerate

Not checked:

- Nothing was built or run. Every claim is a static grep hit at `ef5a3ae8`.
- FRAME-MAP's frame IDs, live statuses and confidence levels were copied as written.
- "Root-reachable" ignores feature flags, launch arguments and runtime gating.
- The money-path mark is a name rule (legend). No Plaid, StoreKit, settlement or consequence
  logic was traced. `RedesignHomeScreen` draws transfer states (H2, H2b) and is not caught by
  the name rule.
- Private and fileprivate helper views inside screen files are not rows; hits inside them are
  attributed to the top-level type that contains them.
- Components declared in a screen file with fewer than two outside consumers are not listed.
- Data types that live in shared files (`TermsCell`, `RedirectCell`, `RedesignPlan`,
  `RedesignOnboardingPath`, `SlideCommitModel`, `HoldConfirmModel`, `DialModel` and similar)
  are not mapped.
- Asset-catalog images and font files as shared sources of look are not mapped.
- `Color(hex:)` call sites are not mapped.
- A call split so the symbol ends one line and `(` starts the next is missed.
- No `extension ButtonStyle where Self ==` style sugar exists in the six targets (grep,
  no hits), so no style is used without its name. Environment-injected looks were not traced.
- Whether a consumer that only names a nested type (for example `TitheTabBar.Tab`) draws the
  component was not separated from one that does, except in the "reaches" chain, which
  follows embed hits only.
- Test counts are references, not coverage. Tests were not run.

Regenerate (run from the repo root; zsh needs `${=T}` where bash takes `$T`):

```sh
T="Tithe TitheWidgets TitheWatch ShieldActionExtension ShieldConfigExtension DeviceActivityMonitorExtension"

# 1. Declarations of view-like types
grep -rnE '^\s*(public |internal |private |fileprivate )?(final )?(struct|class|enum) \w+.*: .*\b(View|ViewModifier|ButtonStyle|PrimitiveButtonStyle|Shape|InsettableShape|LabelStyle|Layout|UIViewRepresentable|UIViewControllerRepresentable|Widget)\b' $T --include='*.swift'

# 2. extension View helpers
awk '/^(private |fileprivate )?extension View/{e=1} e&&/func [a-zA-Z]+/{print FILENAME":"FNR": "$0} /^}/{e=0}' \
  $(grep -rlE '^(private |fileprivate )?extension View' $T --include='*.swift')

# 3. Consumers of one type (set sym and own)
sym=TithePillButton; own=Tithe/Components/Redesign/TithePillButton.swift
grep -rnE "\b$sym\b\s*(\(|\.|<|\{)" $T --include='*.swift' | grep -v "^$own:" | grep -vE ':[0-9]+:\s*(//|\*)'
#    consumer files only, Debug excluded:
grep -rnE "\b$sym\b\s*(\(|\.|<|\{)" $T --include='*.swift' | grep -v "^$own:" | grep -vE ':[0-9]+:\s*(//|\*)' | cut -d: -f1 | sort -u | grep -v '^Tithe/Debug/'
#    (gives 48 for TithePillButton at ef5a3ae8: the 47 in section 2 plus one preview-only file)

# 4. Consumers of one modifier
grep -rnE "\.titheLineBox\s*(\(|\{)" $T --include='*.swift' | grep -v '^Tithe/Design/TitheDesignSystem.swift:' | grep -vE ':[0-9]+:\s*(//|\*)' | cut -d: -f1 | sort -u

# 5. Tests that reference a symbol
grep -rcE "\b$sym\b" TitheTests --include='*.swift' | grep -v ':0$'

# 6. Token namespace file count (raw; includes comment-only files, so a little above section 5)
grep -rlE '(^|[^A-Za-z0-9_.])TitheColors\.' Tithe --include='*.swift' | grep -v '^Tithe/Debug/' | grep -v 'Design/TitheDesignSystem.swift' | wc -l

# 7. Target membership
grep -nE '/\* Sources \*/ = \{' Tithe.xcodeproj/project.pbxproj   # then read each files = ( … ) list
```

The tables were produced by a throwaway script that applies the same patterns after stripping
comments and string literals, attributes each hit to its containing top-level type, and joins
the result to FRAME-MAP. The script is not in the repo (this file was the only one allowed).
The raw greps above over-count slightly because they keep trailing-comment and preview hits;
when the two disagree, read the hit.
