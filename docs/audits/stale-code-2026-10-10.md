# Stale TODOs and dead code, iOS targets

Audit date 2026-10-10. Worktree `Tithe-mods`, branch `mods/setup`, head `ef5a3ae8`. A list only: no source file was edited, nothing was built, no test was run.

Scope: `Tithe/` (340 Swift files, 100,779 lines), `ShieldConfigExtension/`, `ShieldActionExtension/`, `DeviceActivityMonitorExtension/`, `TitheWidgets/`, `TitheWatch/` (one Swift file each), `TitheTests/` (185 files, only for tests of dead code and skipped tests), `scripts/` (6 files). Not `backend/`.

## How to read this

**Which arm ships.** `SWIFT_ACTIVE_COMPILATION_CONDITIONS` is set once, at project level: `"DEBUG REDESIGN_ENABLED $(inherited)"` for Debug (`Tithe.xcodeproj/project.pbxproj:3298`) and `"REDESIGN_ENABLED $(inherited)"` for Release (`project.pbxproj:3354`). No target-level block sets it (verified by grep: 2 hits in the file). So in every target and both configurations the `#if REDESIGN_ENABLED` arm compiles and every `#else` arm of it compiles into no build. `TitheApp.swift:948` says the same in a comment. `RedesignFlagPinTests.swift` pins both facts and also requires every `#if REDESIGN_ENABLED` to keep an `#else`, so removing an arm is a test change too.

**What "dead" means here.** Dead in Release: no reference from code that compiles in the Release configuration, starting from the app and extension entry points. Found with a script (not a compiler) that:
1. strips comments, drops `#if DEBUG` bodies and non-shipping `#else` arms, and drops `#Preview` blocks;
2. walks references between top-level declarations from the roots (`@main`, the three `NSExtensionPrincipalClass` names, App Intents, widgets, extensions of system types);
3. marks a member dead when its name appears nowhere else in what is left, and repeats until nothing changes;
4. treats a SwiftUI view that is never constructed as a shell (its instance body is dead, its static members stay).

It matches identifiers by name, so a name that is reused elsewhere keeps a symbol alive: the list errs toward missing dead code, not toward inventing it. Every row was then re-checked by `grep -rnw <symbol>` over the six production directories, and each hit line was classified. The evidence column is that grep, written as:

`D` declaration lines, `C` comment lines, `P` `#Preview` lines, `G` lines inside `#if DEBUG`, `N` lines inside a non-shipping `#else` arm, `X` lines inside other code on this list, `L` lines in live Release code (0 on every row by construction, and re-counted to confirm). `T` is test lines / test files that name the symbol.

**Status labels (DEC-041).** *verified by grep*: the row's own grep counts are in the row. *inferred*: follows from routing or runtime logic that was read, not executed. *not checked*: said so.

**Confidence.** high: no hit outside declaration, comments, previews and other dead code. medium: a Debug build still uses it, or it is a redesign piece that is built and not wired yet. low: a stored or published property, or an inference from routing.

**Money path (DEC-042).** `MP` = the file or symbol is Plaid, StoreKit/Subscription, Settlement, Consequence, Witness, Donation or Dwolla by name (exit and paywall views included). `MP (calls)` = it calls one of those services. Every such row is **money path: founder-gated**: nothing in it changes without the founder's words.

Line numbers are as of `ef5a3ae8` and drift.

## Totals

| Section | Count |
|---|---|
| 1. Markers found (`TODO` `FIXME` `HACK` `XXX` `PLACEHOLDER` `TEMP` `WIP`) | 22: STALE 2, LIVE 16, UNKNOWN 2, not a marker 2. By target: Tithe 18, TitheTests 4, others 0 |
| 1b. Deferred-cleanup comments (`ios-clean`) | 17 |
| 2a. Non-shipping `#else` arms of `REDESIGN_ENABLED` | 17 arms with content, 120 lines |
| 2b. Whole files with no Release-live code | 50 files, 10,286 lines (7 money path) |
| 2c. Dead types in files that stay live | 80 types, 5,373 lines (4 money path) |
| 2d. Dead members of live types | 146 members, 1,060 code lines (28 money path) |
| 2e. Unused design tokens | 160 |
| 2f. Unused CopyBank constants | 214 of 467 static members; 10 namespaces fully unused |
| 2g. Views kept only for a static member; routing-orphaned screens | 2 shells; 5 screens with no route (inferred) |
| 2h. Defaults keys with no live reader | 8 |
| 2i. Imagesets with no reference | 13 (21.6 MB); 14 imagery slots mounted only from dead views (inferred) |
| 3. Debug-only code reachable in Release | 0 found. 4 test hooks and 5 mock branches compile into Release unguarded; 1 `if false` block |
| 4. Bundled fonts no Swift file names | 10 of 14 in the app, 3 of 7 in the widget |
| 5. Skipped tests | 4 unconditional `XCTSkip` (one file, money path), 1 conditional, 0 scheme skips, 0 renamed-off tests |

## 1. Stale TODOs

Search: `grep -rnE "\b(TODO|FIXME|HACK|XXX|PLACEHOLDER|TEMP|WIP)\b"` over the eight scoped directories (`.swift .sh .py .plist .md .json .strings .entitlements`). 22 hits; none in the five extension, widget and watch targets or in `scripts/`. Age is the `git blame --porcelain` author date of the line. All 22 were blamed.

| Where | Text (trimmed) | Line dated | Class | Why |
|---|---|---|---|---|
| `Tithe/Utilities/CopyBank.swift:1094` | Intake — PLACEHOLDER copy (CMO owns final wording) | 2026-06-05 | UNKNOWN | The five constants under it are live (frame 37, `StartingScheduleFlowView`). No row in `docs/` records that the CMO finalised them; not checked beyond `docs/`. |
| `Tithe/Utilities/CopyBank.swift:1135` | Settings entry — PLACEHOLDER label (CMO) | 2026-06-05 | UNKNOWN | Same. `settingsEntry` is live. |
| `Tithe/Components/TitheSuedeBackground.swift:172` | PHOTOGRAPHY IS PLACEHOLDER … real licensed photos swap in (flag F6) | 2026-06-10 | STALE | It sits on `TithePhotoBackdrop`, which has no reference at all (2c). `ImagerySlot.swift:45` already calls it dead. |
| `Tithe/Screens/Screen1_Thesis.swift:34` | INTERIM blue-suede … until that follow-up (task #48) lands | 2026-08-12 | STALE | The file is dead in Release (2b), and so is the `AuditFlowView` the follow-up is about (2c). |
| `Tithe/Assets.xcassets/{homeHero,welcomeBackdrop}-default.imageset/INTERIM-PLACEHOLDER.md:1` | INTERIM PLACEHOLDER — final imagery pending | 2026-08-12 | LIVE | Still the interim photograph: all 8 marked imagesets hold one identical JPEG (same md5). But see 2i: no Release-reachable view mounts these slots. |
| `Tithe/Assets.xcassets/{signinBackdrop,manifestoBeat1…5}-default.imageset/INTERIM-PLACEHOLDER.md:1 (6 files)` | same | 2026-08-13 | LIVE | same |
| `Tithe/Models/ImagerySlot.swift:132, :299, :325` | INTERIM PLACEHOLDER box (task #46) | 2026-08-12 / 08-13 | LIVE | Describes the 8 markers above; still accurate. |
| `Tithe/Models/ImagerySlot.swift:335` | carry NO INTERIM-PLACEHOLDER.md marker … candidates due at the submission build (~Sept 12–18) | 2026-08-29 | LIVE | Accurate about the markers. The date in it has passed; whether the candidates landed was not checked. |
| `TitheTests/SubscriptionServiceTests.swift:141, :157, :168, :182` | TODO: Implement using SKTestSession … | 2026-04-02 | LIVE | Oldest markers in scope. The tests still skip (section 5). The stated blocker is half stale: a StoreKit file is set on the scheme's Run action (`Tithe.xcscheme:72-74`, `Tithe-SK.storekit`; the comment names `Tithe.storekit`), but `StoreKitTest` is not linked (0 hits in `project.pbxproj`). **money path: founder-gated** |
| `Tithe/Design/TitheDesignSystem.swift:1948` | The custom-habit field's PLACEHOLDER | 2026-09-04 | not a marker | The word names a text-field placeholder. |
| `Tithe/Screens/Redesign/HabitsScreens.swift:1317` | THE PLACEHOLDER IS STILL THE SAME `Text` | 2026-09-15 | not a marker | Same. |

### 1b. Deferred-cleanup comments

Not one of the seven keywords, but the same thing by another name: 17 comments promise removal "by the ios-clean pass" (`grep -rn ios-clean`, verified). 10 are on Debug hooks, 7 on files or cases this audit finds dead or orphaned. All are LIVE as promises: the pass has not run.

| Where (under `Tithe/`) | Line dated | What it is on |
|---|---|---|
| `OnboardingContainerView.swift:74` | 2026-08-12 | legacy container, dead (2b) |
| `TitheApp.swift:594, :1115` | 2026-06-16 | Debug hooks, inside `#if DEBUG` |
| `OnboardingState.swift:132, :816` | 2026-06-17 | `Screen5_Intent` removal deferred; orphaned by routing (2g) |
| `OnboardingState.swift:404` | 2026-06-16 | Debug hook |
| `Screens/Screen3_SignIn.swift:227` | 2026-08-13 | Debug hook in a dead file |
| `Screens/Screen7_FamilyControlsPriming.swift:10, Screen10_HealthKitPriming.swift:9, Screen12_NotificationsPriming.swift:10, PermissionsSequenceView.swift:28` | 2026-08-12 | file removal deferred; all four views dead (2b, 2c) |
| `Screens/ManifestoView.swift:302` | 2026-08-13 | Debug hook in a dead file |
| `Services/DonationService.swift:39, :59` | 2026-07-02 | Debug hooks. **money path: founder-gated** |
| `Services/FocusAuthorizationService.swift:263` | 2026-09-13 | Debug hook |
| `Services/ObligationPolicy.swift:52` | 2026-08-24 | Debug hook. **money path: founder-gated** |
| `Services/SessionService.swift:212` | 2026-06-16 | Debug hook |

## 2. Dead code candidates

### 2a. Non-shipping arms of `REDESIGN_ENABLED`

Verified by parse and by grep (`grep -rn "REDESIGN_ENABLED"`: 32 `#if` sites in `TitheApp.swift`, `HomeView.swift`, `SessionSetupView.swift`). These lines compile into no build. They are also the last callers of most legacy views in 2b and 2c. Needs a plan: `RedesignFlagPinTests` and `ReleaseFixtureBoundaryPinTests` pin the 32 sites and their `#else` arms.

| Arm (under `Tithe/`) | Lines | Constructs | Money path |
|---|---|---|---|
| `Screens/Home/HomeView.swift:524-526` | 3 | `private var heroRollAt: Date? { nil }` |  |
| `Screens/Home/HomeView.swift:1169-1170` | 2 | `LedgerView` |  |
| `Screens/Home/HomeView.swift:1239-1292` | 54 | `FocusHomePalette`, `HomeEmptyCountLine`, `HomeHero`, `HomeOnPhoto`, `HomeType` |  |
| `Screens/Home/HomeView.swift:1456` | 1 | `HomeStandingCard` |  |
| `Screens/Home/HomeView.swift:2114` | 1 | `Binding(get: { sessionService.phase.isTerminal }, set: { _ i` |  |
| `Screens/Home/HomeView.swift:2135-2140` | 6 | `SetupFlowView` |  |
| `Screens/Home/HomeView.swift:2181-2184` | 4 | `ActiveSessionView` |  |
| `Screens/Home/HomeView.swift:2201-2209` | 9 | `ReceiptView`, `SessionCompleteView` | **money path: founder-gated** |
| `Screens/SessionSetupView.swift:761-767` | 7 | `HStack(alignment: .center) {` |  |
| `TitheApp.swift:572-588` | 17 | `CommitUnlockView`, `EarlyExitDecisionView`, `ExitConfirmView` | **money path: founder-gated** |
| `TitheApp.swift:637` | 1 | `OnboardingContainerView` |  |
| `TitheApp.swift:719` | 1 | `ScheduleMonthView` |  |
| `TitheApp.swift:732` | 1 | `ClarityHomeView` |  |
| `TitheApp.swift:746` | 1 | `CommunityFeedView` |  |
| `TitheApp.swift:894-896` | 3 | `ReAuthorizationModalView` |  |
| `TitheApp.swift:952-956` | 5 | `FitnessExitDecisionView` | **money path: founder-gated** |
| `TitheApp.swift:1055-1058` | 4 | `ConsequenceConfirmationView` | **money path: founder-gated** |

### 2b. Whole files with no Release-live code

50 files, 10,286 lines. Every top-level symbol in each file is dead by the rule above (`L0` for all of them, verified by grep). The evidence column sums the grep classes over the file's symbols. Not listed: the 10 files in `Tithe/Debug/`, which are wrapped whole in `#if DEBUG` on purpose. "Banned words" lists DEC-008/046/051 words found in the file's own string literals, because deleting the file removes them (rough match, not the vocabulary audit).

| File (under `Tithe/`) | Lines | Symbols : line | Evidence | T | Conf | Money path | Banned words | Note |
|---|---|---|---|---|---|---|---|---|
| `Screens/Screen9B_LinkAccounts.swift` | 723 | `Screen9B_LinkAccounts`:11, `DestinationRadioRow`:666 | D2 C40 P1 G0 N0 X3 L0 | 14/5 | high | MP |  | needs a plan (money path: founder-gated; tests reference it) |
| `Screens/ManifestoView.swift` | 608 | `ManifestoBeat`:63, `ManifestoFlow`:86, `ManifestoPalette`:209, `ManifestoMetrics`:229, `ManifestoView`:286 | D5 C9 P1 G1 N0 X70 L0 | 32/4 | medium |  |  | needs a plan (tests reference it; Debug build still uses it) |
| `Screens/Screen3_SignIn.swift` | 598 | `SignInThreshold`:66, `ThresholdPalette`:131, `ThresholdLayout`:197, `Screen3_SignIn`:217 | D4 C19 P1 G0 N0 X44 L0 | 18/4 | high |  |  | needs a plan (tests reference it) |
| `Screens/Redesign/ProfileScreen.swift` | 527 | `RedesignProfileScreen`:35, `ProfileChevron`:500 | D2 C2 P1 G1 N0 X3 L0 | 46/2 | medium |  |  | needs a plan (tests reference it; Debug build still uses it; redesign view not wired yet (FRAME-MAP marks it DBG or no call site), not legacy) |
| `Screens/SessionCompleteView.swift` | 496 | `SessionCompleteView`:46, `SessionCompleteBody`:430 | D2 C18 P1 G0 N1 X1 L0 | 32/6 | high | MP (calls) |  | needs a plan (money path: founder-gated; tests reference it; named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Screens/Screen13_Paywall.swift` | 472 | `Screen13_Paywall`:12 | D1 C40 P1 G0 N0 X1 L0 | 8/5 | high | MP |  | needs a plan (money path: founder-gated; tests reference it) |
| `Screens/Redesign/SettingsScreens.swift` | 406 | `SettingsRecordScreen`:35, `SettingsDeleteScreen`:320 | D2 C4 P5 G5 N0 X0 L0 | 78/4 | medium |  |  | needs a plan (tests reference it; Debug build still uses it; redesign view not wired yet (FRAME-MAP marks it DBG or no call site), not legacy) |
| `Screens/Redesign/ShieldPhaseScreens.swift` | 362 | `ShieldConfirmScreen`:57, `ShieldEndedScreen`:231, `FlexibleGap`:333 | D3 C5 P0 G4 N0 X4 L0 | 10/4 | medium |  |  | needs a plan (tests reference it; Debug build still uses it; redesign view not wired yet (FRAME-MAP marks it DBG or no call site), not legacy) |
| `Screens/Screen11_FitnessConfig.swift` | 339 | `Screen11_FitnessConfig`:37, `MetricDial`:290 | D2 C19 P1 G0 N0 X2 L0 | 9/3 | high |  |  | needs a plan (tests reference it) |
| `Screens/PermissionsVignettes.swift` | 317 | `PermissionsDeviceVignette`:24, `PermVignetteBrandAsset`:275 | D2 C3 P3 G0 N0 X4 L0 | 0 | high |  | unlock | likely safe to remove after founder OK |
| `Screens/Community/FriendsListView.swift` | 304 | `FriendsListView`:15 | D1 C7 P2 G0 N0 X1 L0 | 0 | high |  |  | likely safe to remove after founder OK |
| `Views/EarlyExitDecisionView.swift` | 292 | `EarlyExitDecisionView`:23, `ExitGateGrain`:154, `ExitGateLayout`:190, `ExitGateBody`:224 | D4 C21 P1 G0 N1 X6 L0 | 23/5 | high | MP |  | needs a plan (money path: founder-gated; tests reference it; named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Components/EditorialImageView.swift` | 275 | `EditorialImageView`:42, `DissolveMask`:257 | D2 C30 P0 G0 N0 X9 L0 | 5/2 | high |  |  | needs a plan (tests reference it) |
| `Screens/CommitUnlockView.swift` | 262 | `CommitUnlockView`:46 | D1 C13 P1 G0 N1 X0 L0 | 5/4 | high |  |  | needs a plan (tests reference it; named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Screens/Community/CommunityView.swift` | 262 | `CommunityView`:13 | D1 C12 P1 G0 N0 X0 L0 | 2/1 | high |  |  | needs a plan (tests reference it) |
| `Screens/CommitPathsView.swift` | 248 | `CommitPathsView`:28 | D1 C16 P1 G0 N0 X1 L0 | 7/4 | high |  |  | needs a plan (tests reference it) |
| `Screens/Community/InviteLinkView.swift` | 224 | `InviteLinkView`:11, `InviteShareSheet`:205 | D2 C6 P1 G0 N0 X2 L0 | 0 | high |  |  | likely safe to remove after founder OK |
| `OnboardingContainerView.swift` | 203 | `OnboardingContainerView`:3, `OnboardingProgressBar`:177 | D2 C2 P1 G0 N1 X2 L0 | 4/2 | high |  |  | needs a plan (tests reference it; named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Screens/Screen9_Amount.swift` | 197 | `Screen9_Amount`:10, `StakeDial`:150 | D2 C13 P1 G0 N0 X2 L0 | 6/4 | high |  |  | needs a plan (tests reference it) |
| `Screens/Screen14_Celebration.swift` | 196 | `Screen14_Celebration`:11 | D1 C3 P1 G0 N0 X1 L0 | 1/1 | high |  | step away×5 | needs a plan (tests reference it) |
| `Screens/Screen7_FamilyControlsPriming.swift` | 193 | `Screen7_FamilyControlsPriming`:23 | D1 C2 P1 G0 N0 X0 L0 | 0 | high |  |  | likely safe to remove after founder OK |
| `Services/AnnualAccountEngine.swift` | 192 | `AnnualAccountEngine`:19, `AnnualAccountPageView`:120 | D2 C3 P2 G0 N0 X1 L0 | 8/1 | high |  |  | needs a plan (tests reference it) |
| `Screens/Community/AggregateStatsView.swift` | 187 | `AggregateStatsView`:13, `BreathingGlowModifier`:144 | D2 C4 P1 G0 N0 X2 L0 | 1/1 | high |  |  | needs a plan (tests reference it) |
| `Screens/CommitReviewView.swift` | 181 | `CommitReviewView`:20 | D1 C15 P1 G0 N0 X1 L0 | 5/4 | high |  |  | needs a plan (tests reference it) |
| `Design/FocusHome.swift` | 159 | `FocusHomePalette`:19, `FocusHomeMetrics`:129, `FocusHomeType`:159 | D3 C11 P3 G0 N1 X6 L0 | 8/3 | high |  |  | needs a plan (tests reference it; named in a non-shipping `#else` arm that RedesignFlagPinTests keeps; frozen by DEC-025) |
| `Views/ExitConfirmView.swift` | 158 | `ExitConfirmView`:25 | D1 C14 P1 G0 N1 X0 L0 | 11/3 | high | MP |  | needs a plan (money path: founder-gated; tests reference it; named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Screens/Screen8_AppSelection.swift` | 149 | `Screen8_AppSelection`:11 | D1 C6 P1 G0 N0 X1 L0 | 2/2 | high |  |  | needs a plan (tests reference it) |
| `Components/Redesign/TitheTabGlyph.swift` | 139 | `TitheTabGlyph`:38 | D1 C4 P0 G0 N0 X0 L0 | 2/2 | medium |  |  | needs a plan (tests reference it; redesign view not wired yet (FRAME-MAP marks it DBG or no call site), not legacy) |
| `Screens/Screen1_Thesis.swift` | 108 | `Screen1_Thesis`:14 | D1 C7 P1 G0 N0 X1 L0 | 2/1 | high |  |  | needs a plan (tests reference it) |
| `Screens/Screen6C_TheDeal.swift` | 105 | `Screen6C_TheDeal`:10 | D1 C0 P1 G0 N0 X1 L0 | 0 | high |  |  | likely safe to remove after founder OK |
| `Components/Redesign/TitheDecisionScreen.swift` | 101 | `TitheDecisionScreen`:10 | D1 C5 P1 G0 N0 X0 L0 | 4/1 | medium |  | step away | needs a plan (tests reference it; redesign view not wired yet (FRAME-MAP marks it DBG or no call site), not legacy) |
| `Screens/Screen6B_PathConcrete.swift` | 97 | `Screen6B_PathConcrete`:13 | D1 C0 P1 G0 N0 X1 L0 | 0 | high |  | step away×3, unlock | likely safe to remove after founder OK |
| `Views/LegalConsentView.swift` | 92 | `LegalLinks`:7, `TitheConsentRow`:25 | D2 C0 P0 G0 N0 X1 L0 | 0 | high |  |  | likely safe to remove after founder OK |
| `Screens/Home/HomeInsight.swift` | 90 | `HomeInsightCard`:24 | D1 C0 P1 G0 N0 X1 L0 | 0 | high |  |  | likely safe to remove after founder OK |
| `Screens/Screen5B_HowItWorks.swift` | 90 | `Screen5B_HowItWorks`:14 | D1 C2 P1 G0 N0 X1 L0 | 1/1 | high |  | step away | needs a plan (tests reference it) |
| `Services/OccurrenceReconciler.swift` | 90 | `OccurrenceReconciler`:10 | D1 C1 P0 G0 N0 X0 L0 | 4/1 | high |  |  | needs a plan (tests reference it) |
| `Screens/Screen2_Problem.swift` | 89 | `Screen2_Problem`:11 | D1 C1 P1 G0 N0 X1 L0 | 0 | high |  |  | likely safe to remove after founder OK |
| `Screens/Screen12_NotificationsPriming.swift` | 86 | `Screen12_NotificationsPriming`:16 | D1 C2 P1 G0 N0 X0 L0 | 0 | high |  |  | likely safe to remove after founder OK |
| `Services/DashboardAccumulationEngine.swift` | 84 | `DashboardAccumulationEngine`:14 | D1 C3 P0 G0 N0 X0 L0 | 7/1 | high |  |  | needs a plan (tests reference it) |
| `Screens/Screen10_HealthKitPriming.swift` | 81 | `Screen10_HealthKitPriming`:15 | D1 C3 P1 G0 N0 X0 L0 | 1/1 | high |  |  | needs a plan (tests reference it) |
| `Components/TitheSuedeControls.swift` | 77 | `SuedeInfoSheet`:20 | D1 C4 P2 G0 N0 X3 L0 | 0 | high |  |  | likely safe to remove after founder OK |
| `Screens/Screen4_Tagline.swift` | 73 | `Screen4_Tagline`:26 | D1 C0 P1 G0 N0 X1 L0 | 0 | high |  |  | likely safe to remove after founder OK |
| `Services/GoalAttributionEngine.swift` | 69 | `GoalAttributionEngine`:30 | D1 C1 P0 G0 N0 X0 L0 | 8/1 | high |  |  | needs a plan (tests reference it) |
| `Services/TimeRestitutionEngine.swift` | 64 | `TimeRestitutionEngine`:17 | D1 C1 P0 G0 N0 X0 L0 | 8/1 | high |  |  | needs a plan (tests reference it) |
| `Services/GoalStore.swift` | 57 | `GoalStore`:8 | D1 C2 P0 G0 N0 X0 L0 | 2/1 | high |  |  | needs a plan (tests reference it) |
| `Services/SessionIntentInput.swift` | 41 | `SessionIntentInput`:13 | D1 C2 P0 G0 N0 X1 L0 | 11/1 | high |  |  | needs a plan (tests reference it) |
| `Models/Goal.swift` | 35 | `Goal`:14 | D1 C9 P0 G0 N0 X11 L0 | 20/7 | high |  |  | needs a plan (tests reference it) |
| `Components/TemperatureWash.swift` | 34 | `CommitmentCover`:14 | D1 C5 P0 G0 N0 X3 L0 | 0 | high |  |  | likely safe to remove after founder OK |
| `Services/WitnessConsentPrompt.swift` | 30 | `WitnessConsentPrompt`:14 | D1 C2 P0 G0 N0 X0 L0 | 7/2 | high | MP |  | needs a plan (money path: founder-gated; tests reference it) |
| `Services/PlaidConfiguration.swift` | 24 | `PlaidConfiguration`:7 | D1 C0 P0 G0 N0 X0 L0 | 0 | high | MP |  | needs a plan (money path: founder-gated) |

Notes on 2b:

- `Screens/Redesign/ProfileScreen.swift`, `SettingsScreens.swift`, `ShieldPhaseScreens.swift`, `Components/Redesign/TitheTabGlyph.swift` and `TitheDecisionScreen.swift` are redesign work that is built and not wired, not legacy. FRAME-MAP lists the first two as "LEGACY (redesign DBG)" and `ShieldConfirmScreen`, `ShieldEndedScreen` as "no live call site found". The Debug router is their only caller where `G` is above 0.
- `Design/FocusHome.swift` is frozen by DEC-025. All three of its symbols (`FocusHomePalette`, `FocusHomeMetrics`, `FocusHomeType`) are dead in Release. What still names them: other dead code (6 lines), previews (3), one non-shipping arm (`Screens/Home/HomeView.swift:1243`), and tests (`BrandFontTests.swift`, 8 lines in 3 files).
- `Design/AppDesignSystem.swift`, the other frozen file, is live. Release-live references outside it: `AppColor` 74 lines in 8 files, `AppFont` 39 in 6, `Space` 77 in 7, `Radius` 9 in 3, `AppMotion` 5 in 3, `AppGradient` 1, `Elevation` 1. The files: `Components/AppControls.swift`, `Screens/Screen6_Redirect.swift`, `Screens/Schedules/StartingScheduleFlowView.swift`, `Views/ReceiptView.swift`, `Screens/Screen5_Intent.swift`, `Views/StoreUnavailableView.swift`, `Screens/SessionSetupView.swift`. 20 of its own constants are unused (2e).
- `Components/EditorialImageView.swift`, `Screens/CommitPathsView.swift`, `Screens/CommitReviewView.swift` are dead only through the shell in 2g: their one constructor is `SetupFlowView`'s body, and nothing constructs `SetupFlowView` in Release. Status for these three: inferred.

### 2c. Dead types in files that stay live

80 types, 5,373 lines (declaration span). One grep per row.

| Where (under `Tithe/`) | Symbol | Lines | Evidence | T | Conf | Money path | Note |
|---|---|---|---|---|---|---|---|
| `Views/FitnessExitDecisionView.swift:28-590` | `FitnessExitDecisionView` | 563 | D1 C20 P1 G0 N1 X4 L0 | 40/10 | high | MP | needs a plan (money path: founder-gated; tests reference it; named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Screens/PermissionsSequenceView.swift:389-862` | `PermissionsSequenceView` | 474 | D1 C24 P1 G0 N0 X1 L0 | 8/5 | high |  | needs a plan (tests reference it) |
| `Screens/Redesign/SessionSetupScreen.swift:54-443` | `SessionSetupScreen` | 390 | D1 C5 P0 G4 N0 X0 L0 | 21/4 | medium |  | needs a plan (tests reference it; Debug build still uses it; redesign piece not wired yet, not legacy) |
| `Screens/AuditFlowView.swift:12-329` | `AuditFlowView` | 318 | D1 C10 P1 G0 N0 X1 L0 | 26/3 | high |  | needs a plan (tests reference it) |
| `Screens/ActiveSessionView.swift:48-290` | `ActiveSessionView` | 243 | D1 C33 P1 G0 N1 X0 L0 | 11/4 | high |  | needs a plan (tests reference it; named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Screens/Community/CommunityFeedView.swift:26-231` | `CommunityFeedView` | 206 | D1 C9 P1 G0 N1 X0 L0 | 2/2 | high |  | needs a plan (tests reference it; named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Components/Redesign/SessionLoopControls.swift:406-555` | `TitheKnobConfirm` | 150 | D1 C4 P1 G0 N0 X1 L0 | 13/3 | medium |  | needs a plan (tests reference it; redesign piece not wired yet, not legacy) |
| `Components/CoreLoopControls.swift:161-302` | `HoldToConfirm` | 142 | D1 C7 P0 G0 N0 X1 L0 | 6/2 | high |  | needs a plan (tests reference it) |
| `Screens/Screen6_Redirect.swift:16-153` | `Screen6_Redirect` | 138 | D1 C21 P1 G0 N0 X1 L0 | 18/4 | high |  | needs a plan (tests reference it) |
| `Components/AppControls.swift:696-825` | `SlideToAct` | 130 | D1 C10 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/AppControls.swift:826-940` | `SlideToCommit` | 115 | D1 C12 P0 G0 N0 X1 L0 | 2/1 | high |  | needs a plan (tests reference it) |
| `Screens/Home/HomeComponents.swift:928-1030` | `HomeUpcomingCard` | 103 | D1 C0 P1 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/CoreLoopControls.swift:373-456` | `CountdownDial` | 84 | D1 C10 P0 G0 N0 X1 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Screens/Community/CommunityFeedView.swift:336-419` | `CommunityPieceCard` | 84 | D1 C1 P0 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/CoreLoopControls.swift:78-160` | `HoldConfirmModel` | 83 | D1 C7 P0 G0 N0 X2 L0 | 12/2 | high |  | needs a plan (tests reference it) |
| `Screens/PermissionsSequenceView.swift:260-332` | `PermissionsTheme` | 73 | D1 C3 P0 G0 N0 X4 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/CoreLoopControls.swift:303-372` | `DialModel` | 70 | D1 C4 P0 G0 N0 X2 L0 | 10/1 | high |  | needs a plan (tests reference it) |
| `Components/CoreLoopControls.swift:524-593` | `SwipeDeck` | 70 | D1 C2 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/Redesign/SessionLoopControls.swift:177-246` | `TitheShieldDial` | 70 | D1 C3 P1 G0 N0 X0 L0 | 3/2 | medium |  | needs a plan (tests reference it; redesign piece not wired yet, not legacy) |
| `Screens/Home/HomeComponents.swift:432-494` | `HomeOutstandingHero` | 63 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/TitheSuedeBackground.swift:16-77` | `TitheSuedeBackground` | 62 | D1 C4 P3 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/Redesign/SessionLoopContentBlocks.swift:26-84` | `TitheCarriedBlock` | 59 | D1 C1 P0 G0 N0 X0 L0 | 0 | medium |  | needs a plan (redesign piece not wired yet, not legacy) |
| `Components/Redesign/TitheTermsSheet.swift:9-66` | `TitheTermsSheet` | 58 | D1 C2 P0 G0 N0 X2 L0 | 5/1 | medium |  | needs a plan (tests reference it; redesign piece not wired yet, not legacy) |
| `Components/AppControls.swift:595-650` | `ChecklistRow` | 56 | D1 C0 P0 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/CoreLoopControls.swift:22-77` | `SlideCommitModel` | 56 | D1 C7 P0 G0 N0 X1 L0 | 7/1 | high |  | needs a plan (tests reference it) |
| `Components/Redesign/SessionLoopControls.swift:40-95` | `TitheRadialGround` | 56 | D1 C3 P1 G0 N0 X2 L0 | 1/1 | medium |  | needs a plan (tests reference it; redesign piece not wired yet, not legacy) |
| `Screens/PermissionsSequenceView.swift:333-388` | `PermissionsMetrics` | 56 | D1 C0 P0 G0 N0 X37 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/Redesign/OnboardingContentBlocks.swift:427-480` | `TitheStepsList` | 54 | D1 C3 P0 G0 N0 X0 L0 | 0 | medium |  | needs a plan (redesign piece not wired yet, not legacy) |
| `Components/AppControls.swift:941-991` | `AccountCard` | 51 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Community/CommunityFeedView.swift:420-470` | `CommunityQuoteCard` | 51 | D1 C1 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Home/HomeComponents.swift:625-672` | `HomeTermsPair` | 48 | D1 C0 P0 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/AppControls.swift:345-390` | `FieldRow` | 46 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/AppControls.swift:651-695` | `SegmentedRating` | 45 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Home/HomeComponents.swift:495-538` | `HomeStatusHero` | 44 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/AppControls.swift:391-432` | `NoteBlock` | 42 | D1 C3 P0 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Home/HomeComponents.swift:308-349` | `HomeActiveHero` | 42 | D1 C1 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Home/HomeComponents.swift:350-391` | `HomeStartingSoonHero` | 42 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/AppControls.swift:207-247` | `CreamPill` | 41 | D1 C3 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Home/HomeComponents.swift:392-431` | `HomeReclaimedHero` | 40 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Community/AmbientPresenceBackground.swift:27-65` | `AmbientPresenceModifier` | 39 | D1 C3 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/Redesign/SessionLoopContentBlocks.swift:85-122` | `TitheTermsRowCell` | 38 | D1 C1 P0 G0 N0 X0 L0 | 1/1 | medium |  | needs a plan (tests reference it; redesign piece not wired yet, not legacy) |
| `Components/TitheSuedeBackground.swift:200-237` | `TitheGlassCTA` | 38 | D1 C1 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/CoreLoopControls.swift:490-523` | `ProtoPill` | 34 | D1 C1 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/CoreLoopControls.swift:457-489` | `FactCell` | 33 | D1 C8 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Home/HomeComponents.swift:539-570` | `HomeSettledHero` | 32 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Design/TitheDesignSystem.swift:2405-2435` | `Thirds` | 31 | D1 C11 P0 G4 N0 X2 L0 | 10/2 | medium |  | needs a plan (tests reference it; Debug build still uses it) |
| `Models/ScheduledOccurrence.swift:42-72` | `OccurrenceEvaluator` | 31 | D1 C1 P0 G0 N0 X0 L0 | 6/1 | high |  | needs a plan (tests reference it) |
| `Screens/AuditFlowView.swift:330-360` | `AuditContent` | 31 | D1 C1 P0 G1 N0 X9 L0 | 11/1 | medium |  | needs a plan (tests reference it; Debug build still uses it) |
| `Screens/Redesign/RedesignHomeState.swift:72-102` | `RedesignHomeStateResolver` | 31 | D1 C0 P0 G0 N0 X0 L0 | 26/2 | medium |  | needs a plan (tests reference it; redesign piece not wired yet, not legacy) |
| `Screens/Community/CommunityFeedView.swift:307-335` | `CommunityEditorialCopy` | 29 | D1 C1 P0 G0 N0 X3 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/PatternsEngine.swift:232-260` | `ShieldAttemptLedger` | 29 | D1 C3 P0 G0 N0 X1 L0 | 5/1 | high |  | needs a plan (tests reference it) |
| `Screens/Home/HomeComponents.swift:571-597` | `HomeRepairHero` | 27 | D1 C1 P0 G0 N0 X1 L0 | 2/2 | high |  | needs a plan (tests reference it) |
| `Screens/Home/HomeComponents.swift:598-624` | `HomeUnreadableHero` | 27 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/TitheSuedeBackground.swift:174-199` | `TithePhotoBackdrop` | 26 | D1 C2 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Models/CommunityModels.swift:206-231` | `Pact` | 26 | D1 C0 P0 G0 N0 X0 L0 | 5/1 | high |  | needs a plan (tests reference it) |
| `Components/Redesign/TitheTermsSheet.swift:108-130` | `TermsSheetPresentationAnimation` | 23 | D1 C0 P0 G0 N0 X1 L0 | 0 | medium |  | needs a plan (redesign piece not wired yet, not legacy) |
| `Screens/AuditFlowView.swift:374-396` | `AuditBackRow` | 23 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/TitheScreenWrapper.swift:58-78` | `TitheFadeInModifier` | 21 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/AppControls.swift:486-505` | `WordmarkLockup` | 20 | D1 C1 P0 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/AuditFlowView.swift:397-415` | `AuditSkipRow` | 19 | D1 C0 P0 G0 N0 X4 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Design/TitheDesignSystem.swift:2869-2886` | `TitheShadow` | 18 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Home/HomeComponents.swift:275-292` | `HomeEmptyHero` | 18 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Home/HomeComponents.swift:203-219` | `HomeTextButton` | 17 | D1 C0 P0 G0 N0 X5 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Home/HomeComponents.swift:258-274` | `HomeIdleHero` | 17 | D1 C0 P1 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Home/HomeComponents.swift:171-186` | `HomePrimaryButton` | 16 | D1 C0 P0 G0 N0 X5 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Home/HomeComponents.swift:187-202` | `HomeOutlineButton` | 16 | D1 C0 P0 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Home/HomeComponents.swift:293-307` | `HomeEmptyCountLine` | 15 | D1 C0 P0 G0 N1 X0 L0 | 0 | high |  | needs a plan (named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Models/Intention.swift:79-92` | `Territory` | 14 | D1 C1 P0 G0 N0 X1 L0 | 5/1 | high |  | needs a plan (tests reference it) |
| `Models/CommunityModels.swift:181-193` | `RedirectBreakdown` | 13 | D1 C0 P0 G0 N0 X1 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Models/LinkedAccount.swift:72-84` | `WitnessConsentReport` | 13 | D1 C2 P0 G0 N0 X1 L0 | 3/1 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Models/CommunityModels.swift:194-205` | `FocusPresence` | 12 | D1 C1 P0 G0 N0 X0 L0 | 4/1 | high |  | needs a plan (tests reference it) |
| `Screens/Home/HomeComponents.swift:246-257` | `HomeHero` | 12 | D1 C4 P1 G0 N1 X0 L0 | 2/1 | high |  | needs a plan (tests reference it; named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Screens/Redesign/RedesignHomeState.swift:60-71` | `RedesignHomeInputs` | 12 | D1 C1 P0 G0 N0 X1 L0 | 24/2 | medium |  | needs a plan (tests reference it; redesign piece not wired yet, not legacy) |
| `Views/FitnessExitDecisionView.swift:591-600` | `FitnessExitOption` | 10 | D1 C1 P0 G0 N0 X2 L0 | 0 | high | MP | needs a plan (money path: founder-gated) |
| `Models/CommunityModels.swift:172-180` | `CommunityAggregate` | 9 | D1 C1 P0 G0 N0 X0 L0 | 2/1 | high |  | needs a plan (tests reference it) |
| `Services/HabitsService.swift:21-29` | `HabitCompletionRecord` | 9 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Home/HomeView.swift:58-65` | `HomeHeroKind` | 8 | D1 C0 P0 G0 N0 X2 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Screens/Redesign/RedesignHomeState.swift:49-55` | `RedesignObligation` | 7 | D1 C0 P0 G0 N0 X1 L0 | 1/1 | medium | MP | needs a plan (money path: founder-gated; tests reference it; redesign piece not wired yet, not legacy) |
| `Design/TitheDesignSystem.swift:2912-2917` | `TitheShadowLevel` | 6 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `AppGroup.swift:467-471` | `BuildChannel` | 5 | D1 C2 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |

### 2d. Dead members of live types

146 members, 1,060 code lines. Design tokens and CopyBank are in 2e and 2f. `T` above 0 with no other caller means only tests call it.

| Where | Symbol | In | Lines | Evidence | T | Conf | Money path | Note |
|---|---|---|---|---|---|---|---|---|
| `AppGroup.swift:28` | `containerURL` | AppGroup | 6 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `AppGroup.swift:82` | `shieldAttemptCounts` | AppGroup | 1 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `AppGroup.swift:85` | `shieldAttemptNames` | AppGroup | 1 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `AppGroup.swift:415` | `scheduleDeferredID` | AppGroup | 1 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/Redesign/HabitsContentBlocks.swift:145` | `libraryRowCount` | HabitsFixture | 1 | D1 C0 P0 G0 N0 X0 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Components/Redesign/ObligationContentBlocks.swift:92` | `rule` | TitheMoveRows | 5 | D1 C271 P0 G0 N0 X2 L0 | 213/76 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Components/Redesign/ObligationContentBlocks.swift:100` | `blockTopMargin` | TitheMoveRows | 1 | D1 C0 P0 G0 N0 X1 L0 | 1/1 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Components/Redesign/ObligationContentBlocks.swift:103` | `rowVerticalPadding` | TitheMoveRows | 1 | D1 C0 P0 G0 N0 X1 L0 | 2/1 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Components/Redesign/TitheArrowGlyph.swift:129` | `chevronStrokeWidthInViewBox` | TitheArrowGlyph | 1 | D1 C0 P1 G0 N0 X0 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Components/Redesign/TitheFactCell.swift:249` | `isRendered` | TitheFactCell | 4 | D1 C0 P0 G0 N0 X0 L0 | 5/2 | high |  | needs a plan (tests reference it) |
| `Components/Redesign/TitheHeroFigure.swift:106` | `lineHeightMultiple` | TitheHeroFigure | 1 | D1 C0 P0 G0 N0 X0 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Components/Redesign/TitheTabBar.swift:286` | `standardInactiveOpacity` | TitheTabBar | 1 | D1 C0 P0 G0 N0 X0 L0 | 3/2 | high |  | needs a plan (tests reference it) |
| `Components/Redesign/TitheTermsSheet.swift:71` | `titheTermsSheet` | ext View | 24 | D1 C0 P1 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/TitheScreenWrapper.swift:81` | `titheFadeIn` | ext View | 3 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Components/TitheSuedeBackground.swift:245` | `progressFill` | TitheSuedeChrome | 1 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Design/AppDesignSystem.swift:252` | `enter` | AppMotion | 3 | D1 C7 P0 G0 N0 X0 L0 | 8/3 | high |  | needs a plan (tests reference it; frozen by DEC-025) |
| `Design/TitheDesignSystem.swift:2113` | `radial` | TitheDark | 14 | D1 C33 P0 G0 N0 X3 L0 | 2/1 | high |  | needs a plan (tests reference it) |
| `Design/TitheDesignSystem.swift:2889` | `titheShadow` | ext View | 21 | D1 C1 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Models/ImagerySlot.swift:518` | `legibilityFloor` | ImagerySlotContract | 1 | D1 C3 P0 G0 N0 X0 L0 | 7/1 | high |  | needs a plan (tests reference it) |
| `Models/ImagerySlot.swift:523` | `rampAxis` | ImagerySlotContract | 8 | D1 C3 P0 G0 N0 X3 L0 | 2/1 | high |  | needs a plan (tests reference it) |
| `Models/ImagerySlot.swift:542` | `photographicBand` | ImagerySlotContract | 12 | D1 C7 P0 G0 N0 X1 L0 | 9/1 | high |  | needs a plan (tests reference it) |
| `Models/Intention.swift:31` | `territory` | Intention | 1 | D1 C1 P0 G0 N0 X0 L0 | 4/1 | low |  | needs a plan (tests reference it; stored property: may be persisted or decoded; never read by name) |
| `Models/LedgerNarrative.swift:220` | `displayProgress` | LedgerNarrative | 1 | D1 C2 P0 G0 N0 X0 L0 | 7/2 | high |  | needs a plan (tests reference it) |
| `Models/LedgerNarrative.swift:223` | `isMet` | LedgerNarrative | 1 | D1 C0 P0 G0 N0 X0 L0 | 4/1 | high |  | needs a plan (tests reference it) |
| `Models/LedgerNarrative.swift:436` | `recapFocus` | LedgerNarrative | 1 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Models/LedgerNarrative.swift:440` | `recapRedirects` | LedgerNarrative | 1 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Models/LedgerNarrative.swift:443` | `recapNoRedirects` | LedgerNarrative | 1 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Models/LedgerNarrative.swift:447` | `recapDestinations` | LedgerNarrative | 1 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Models/LedgerNarrative.swift:450` | `recapForward` | LedgerNarrative | 1 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Models/LedgerNarrative.swift:474` | `reclaimedSeparator` | LedgerNarrative | 1 | D1 C1 P0 G0 N0 X0 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Models/LedgerNarrative.swift:887` | `fetchWeeklyRecap` | LedgerNarrative | 12 | D1 C0 P0 G0 N0 X0 L0 | 0 | high | MP (calls) | needs a plan (money path: founder-gated) |
| `Models/LedgerNarrative.swift:938` | `weeklyRecap` | LedgerNarrative | 27 | D1 C0 P0 G0 N0 X1 L0 | 5/1 | high |  | needs a plan (tests reference it) |
| `Models/LedgerNarrative.swift:976` | `methodWords` | LedgerNarrative | 13 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Models/LedgerNarrative.swift:1207` | `impactLines` | LedgerNarrative | 8 | D1 C0 P0 G0 N0 X0 L0 | 4/1 | high |  | needs a plan (tests reference it) |
| `Models/LinkedAccount.swift:32` | `granting` | LinkedAccount | 5 | D1 C1 P0 G0 N0 X1 L0 | 1/1 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Models/ScheduledOccurrence.swift:16` | `plannedStart` | ScheduledOccurrence | 1 | D1 C0 P0 G0 N0 X2 L0 | 16/2 | low |  | needs a plan (tests reference it; stored property: may be persisted or decoded; never read by name) |
| `Models/ScheduledOccurrence.swift:17` | `plannedEnd` | ScheduledOccurrence | 1 | D1 C0 P0 G0 N0 X3 L0 | 16/2 | low |  | needs a plan (tests reference it; stored property: may be persisted or decoded; never read by name) |
| `Models/SchemaV3.swift:88` | `totalCompletions` | SchemaV3 | 3 | D1 C0 P0 G0 N0 X0 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Models/SharedMoment.swift:77` | `writableFieldEnumeration` | SharedMoment | 4 | D1 C1 P0 G0 N0 X0 L0 | 7/1 | high |  | needs a plan (tests reference it) |
| `Models/SharedMoment.swift:85` | `allowedPathLabels` | SharedMoment | 1 | D1 C0 P0 G0 N0 X0 L0 | 2/1 | high |  | needs a plan (tests reference it) |
| `OnboardingState.swift:174` | `showsProgressBar` | OnboardingScreen | 6 | D1 C0 P0 G0 N0 X3 L0 | 2/2 | high |  | needs a plan (tests reference it) |
| `OnboardingState.swift:186` | `showsBackButton` | OnboardingScreen | 3 | D1 C3 P0 G0 N0 X3 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `OnboardingState.swift:194` | `usesSuedeChrome` | OnboardingScreen | 6 | D1 C1 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `OnboardingState.swift:210` | `usesAppChrome` | OnboardingScreen | 11 | D1 C2 P0 G0 N0 X1 L0 | 2/2 | high |  | needs a plan (tests reference it) |
| `OnboardingState.swift:605` | `configProgress` | OnboardingState | 7 | D1 C0 P0 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Community/AmbientPresenceBackground.swift:68` | `ambientPresence` | ext View | 3 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Community/CommunityFeedView.swift:276` | `isoWeekCalendar` | CommunityEditorial | 3 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Community/CommunityFeedView.swift:282` | `weeklyQuoteIndex` | CommunityEditorial | 4 | D1 C0 P0 G0 N0 X1 L0 | 6/1 | high |  | needs a plan (tests reference it) |
| `Screens/Community/CommunityFeedView.swift:291` | `weeklyQuote` | CommunityEditorial | 9 | D1 C1 P0 G0 N0 X1 L0 | 4/1 | high |  | needs a plan (tests reference it) |
| `Screens/Home/HomeView.swift:637` | `heroKind` | HomeView | 15 | D1 C2 P0 G0 N1 X0 L0 | 4/1 | high |  | needs a plan (tests reference it; named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Screens/Home/HomeView.swift:679` | `showsInsight` | HomeView | 3 | D1 C4 P0 G0 N0 X1 L0 | 3/1 | high |  | needs a plan (tests reference it) |
| `Screens/Home/HomeView.swift:689` | `showsEmptyCountLine` | HomeView | 3 | D1 C1 P0 G0 N1 X0 L0 | 2/1 | high |  | needs a plan (tests reference it; named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Screens/Home/HomeView.swift:701` | `showsUpcomingContext` | HomeView | 3 | D1 C1 P0 G0 N0 X1 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Screens/Home/HomeView.swift:937` | `upcomingWhenLine` | HomeView | 10 | D1 C0 P0 G0 N0 X1 L0 | 3/1 | high |  | needs a plan (tests reference it) |
| `Screens/Home/HomeView.swift:949` | `upcomingTimeLine` | HomeView | 3 | D1 C3 P0 G0 N0 X2 L0 | 3/2 | high |  | needs a plan (tests reference it) |
| `Screens/Home/HomeView.swift:1301` | `heroContent` | HomeView | 90 | D1 C2 P0 G0 N1 X0 L0 | 0 | high | MP (calls) | needs a plan (money path: founder-gated; named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Screens/Home/HomeView.swift:1516` | `actThree` | HomeView | 38 | D1 C1 P0 G0 N1 X0 L0 | 0 | high |  | needs a plan (named in a non-shipping `#else` arm that RedesignFlagPinTests keeps) |
| `Screens/Home/HomeView.swift:1675` | `obligationNote` | HomeView | 16 | D1 C2 P0 G0 N0 X1 L0 | 0 | high | MP | needs a plan (money path: founder-gated) |
| `Screens/Home/HomeView.swift:1692` | `obligationPrimaryAction` | HomeView | 15 | D1 C4 P0 G0 N0 X1 L0 | 0 | high | MP | needs a plan (money path: founder-gated) |
| `Screens/Home/HomeView.swift:1710` | `obligationAttest` | HomeView | 9 | D1 C1 P0 G0 N0 X1 L0 | 0 | high | MP | needs a plan (money path: founder-gated) |
| `Screens/PermissionsSequenceView.swift:132` | `escapeLabel` | PermissionsSequence | 10 | D1 C4 P0 G0 N0 X1 L0 | 13/3 | high |  | needs a plan (tests reference it) |
| `Screens/PermissionsSequenceView.swift:146` | `stepIndex` | PermissionsSequence | 1 | D1 C0 P0 G0 N0 X12 L0 | 3/1 | low |  | needs a plan (tests reference it; stored property: may be persisted or decoded; never read by name) |
| `Screens/PermissionsSequenceView.swift:159` | `entryState` | PermissionsSequence | 5 | D1 C1 P0 G0 N0 X1 L0 | 3/1 | high |  | needs a plan (tests reference it) |
| `Screens/Redesign/ClarityScreen.swift:709` | `standardPct` | RedesignClarityScreen | 1 | D1 C5 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Redesign/HabitsScreens.swift:296` | `isGated` | RedesignHabitsScreen | 7 | D1 C4 P0 G0 N0 X0 L0 | 3/1 | high |  | needs a plan (tests reference it) |
| `Screens/Redesign/HabitsScreens.swift:1642` | `bindCtaOn` | RedesignHabitsScreen | 1 | D1 C0 P0 G0 N0 X0 L0 | 3/1 | high |  | needs a plan (tests reference it) |
| `Screens/Redesign/HomeScreen.swift:1283` | `outstandingTransferNote` | RedesignHomeScreen | 1 | D1 C1 P0 G0 N0 X0 L0 | 6/1 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Screens/Redesign/Integration/LinkAccountsPolicy.swift:28` | `shippedDestinations` | LinkAccountsPolicy | 3 | D1 C1 P0 G0 N0 X1 L0 | 3/1 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Screens/Redesign/Integration/RedesignExitChain.swift:246` | `consequenceNodeApplies` | RedesignExitChain | 3 | D1 C1 P0 G0 N0 X0 L0 | 10/2 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Screens/Redesign/Integration/RedesignHabitsMapping.swift:336` | `cueOption` | RedesignHabitsMapping | 6 | D1 C0 P0 G1 N0 X0 L0 | 4/1 | medium |  | needs a plan (tests reference it; Debug build still uses it) |
| `Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:111` | `titheLabel` | RedesignSessionLoopMapping | 6 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Redesign/RedesignHomeContent.swift:176` | `hasRedirects` | RedesignHomeContent | 1 | D1 C0 P0 G0 N0 X0 L0 | 2/1 | high |  | needs a plan (tests reference it) |
| `Screens/Redesign/RedesignHomeContent.swift:177` | `hasInsight` | RedesignHomeContent | 1 | D1 C0 P0 G0 N0 X0 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Screens/Redesign/RedesignHomeContent.swift:188` | `hasReclaimedComparison` | RedesignHomeContent | 1 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Redesign/SessionExitScreens.swift:340` | `deliveredFormat` | FitnessExitScreen | 1 | D1 C0 P0 G0 N0 X0 L0 | 2/2 | high |  | needs a plan (tests reference it) |
| `Screens/Redesign/SignInScreen.swift:68` | `toCreateAccount` | SignInScreen | 1 | D1 C2 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Screens/Screen6_Redirect.swift:285` | `needsCharity` | MethodSwitcherSheet | 1 | D1 C0 P0 G0 N0 X0 L0 | 0 | high | MP | needs a plan (money path: founder-gated) |
| `Screens/SettingsView.swift:552` | `shouldShowDeletionFailedAlert` | SettingsView | 3 | D1 C1 P0 G0 N0 X0 L0 | 6/1 | high |  | needs a plan (tests reference it) |
| `Services/ActivationMilestones.swift:46` | `hasFired` | ActivationMilestones | 3 | D1 C0 P0 G0 N0 X0 L0 | 4/1 | high |  | needs a plan (tests reference it) |
| `Services/AppGroupPurge.swift:60` | `remainingTitheKeys` | AppGroupPurge | 4 | D1 C1 P0 G0 N0 X0 L0 | 2/1 | high |  | needs a plan (tests reference it) |
| `Services/AudioService.swift:46` | `playSessionStart` | AudioService | 4 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/AudioService.swift:55` | `playSessionComplete` | AudioService | 4 | D1 C1 P0 G0 N0 X1 L0 | 2/2 | high |  | needs a plan (tests reference it) |
| `Services/AuditService.swift:392` | `persistAuditState` | AuditService | 18 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/AuditService.swift:418` | `restoreAuditState` | AuditService | 32 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/BankConnectionService.swift:432` | `createDwollaFundingSource` | BankConnectionService | 4 | D1 C3 P0 G0 N0 X1 L0 | 11/3 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Services/CommunityFeedService.swift:205` | `weekAnchors` | CommunityFeedService | 3 | D1 C0 P0 G0 N0 X0 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Services/CommunityFeedService.swift:257` | `recentMoments` | CommunityFeedService | 11 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/CommunityFeedService.swift:297` | `unshare` | CommunityFeedService | 3 | D1 C3 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/CommunityFeedService.swift:371` | `filterVisible` | CommunityFeedService | 3 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/CommunityFeedService.swift:405` | `deriveFirstName` | CommunityFeedService | 7 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/CommunityService.swift:27` | `hasActiveFriends` | CommunityService | 1 | D1 C0 P0 G0 N0 X3 L0 | 2/1 | low |  | needs a plan (tests reference it; published state with no live reader) |
| `Services/CommunityService.swift:33` | `activeFriendCount` | CommunityService | 3 | D1 C0 P0 G0 N0 X1 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/CommunityService.swift:36` | `inviteURL` | CommunityService | 1 | D1 C2 P0 G0 N0 X5 L0 | 0 | low |  | needs a plan (published state with no live reader) |
| `Services/CommunityService.swift:37` | `connectionToast` | CommunityService | 1 | D1 C2 P0 G0 N0 X4 L0 | 8/1 | low |  | needs a plan (tests reference it; published state with no live reader) |
| `Services/CommunityService.swift:39` | `loadError` | CommunityService | 1 | D1 C0 P0 G0 N0 X4 L0 | 0 | low |  | needs a plan (published state with no live reader) |
| `Services/CommunityService.swift:43` | `inviteError` | CommunityService | 1 | D1 C3 P0 G0 N0 X7 L0 | 0 | low |  | needs a plan (published state with no live reader) |
| `Services/CommunityService.swift:51` | `inviteCount` | CommunityService | 1 | D1 C1 P0 G0 N0 X7 L0 | 0 | low |  | needs a plan (published state with no live reader) |
| `Services/CommunityService.swift:55` | `inviteLimit` | CommunityService | 1 | D1 C1 P0 G0 N0 X4 L0 | 0 | low |  | needs a plan (published state with no live reader) |
| `Services/CommunityService.swift:60` | `inviteCountLoaded` | CommunityService | 1 | D1 C0 P0 G0 N0 X4 L0 | 0 | low |  | needs a plan (published state with no live reader) |
| `Services/CommunityService.swift:66` | `maxFriendListeners` | CommunityService | 1 | D1 C2 P0 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/CommunityService.swift:107` | `startListening` | CommunityService | 94 | D1 C6 P0 G0 N0 X1 L0 | 4/1 | high |  | needs a plan (tests reference it) |
| `Services/CommunityService.swift:234` | `stopListening` | CommunityService | 10 | D1 C4 P0 G0 N0 X2 L0 | 3/1 | high |  | needs a plan (tests reference it) |
| `Services/CommunityService.swift:251` | `sortFriends` | CommunityService | 8 | D1 C0 P0 G0 N0 X2 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Services/CommunityService.swift:268` | `generateInviteLink` | CommunityService | 21 | D1 C2 P0 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/CommunityService.swift:297` | `resolveInviteToken` | CommunityService | 19 | D1 C2 P0 G0 N0 X2 L0 | 3/1 | high |  | needs a plan (tests reference it) |
| `Services/CommunityService.swift:329` | `inviteErrorMessage` | CommunityService | 9 | D1 C0 P0 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/CommunityService.swift:428` | `searchUsers` | CommunityService | 24 | D1 C2 P0 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/ConsequenceStore.swift:200` | `settledTotal` | ConsequenceStore | 5 | D1 C1 P0 G0 N0 X0 L0 | 5/1 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Services/FitnessConsequenceService.swift:256` | `simulatePollTick` | FitnessConsequenceService | 6 | D1 C0 P0 G0 N0 X0 L0 | 20/2 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Services/HabitsService.swift:147` | `setBound` | HabitsService | 9 | D1 C2 P0 G0 N0 X0 L0 | 12/2 | high |  | needs a plan (tests reference it) |
| `Services/HabitsService.swift:177` | `syncBindingPreferenceIfSignedIn` | HabitsService | 11 | D1 C0 P0 G0 N0 X1 L0 | 5/1 | high |  | needs a plan (tests reference it) |
| `Services/HealthKitService.swift:600` | `hasFulfilledTithe` | HealthKitService | 3 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/HealthKitService.swift:605` | `hasCompletedWorkoutToday` | HealthKitService | 3 | D1 C0 P0 G0 N0 X0 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Services/HealthKitService.swift:642` | `mockTickCount` | HealthKitService | 1 | D1 C0 P0 G0 N0 X4 L0 | 0 | low |  | needs a plan (stored property: may be persisted or decoded; never read by name) |
| `Services/HealthKitService.swift:644` | `loadMockData` | HealthKitService | 29 | D1 C1 P0 G3 N0 X0 L0 | 1/1 | medium |  | needs a plan (tests reference it; Debug build still uses it) |
| `Services/HealthKitService.swift:685` | `formattedDuration` | WorkoutRecord | 9 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/HealthKitService.swift:695` | `formattedCalories` | WorkoutRecord | 3 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/LinkedAccountStore.swift:57` | `recordWitnessConsent` | LinkedAccountStore | 6 | D1 C0 P0 G0 N0 X0 L0 | 0 | high | MP | needs a plan (money path: founder-gated) |
| `Services/ObligationPolicy.swift:112` | `countsTowardPublicTotal` | ObligationPolicy | 3 | D1 C0 P0 G0 N0 X0 L0 | 4/2 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Services/OnboardingStore.swift:355` | `saveDestinationName` | OnboardingStore | 7 | D1 C0 P0 G0 N0 X0 L0 | 8/2 | high |  | needs a plan (tests reference it) |
| `Services/PatternsEngine.swift:45` | `hasAWeekOfHistory` | PatternsEngine | 5 | D1 C0 P0 G0 N0 X0 L0 | 3/1 | high |  | needs a plan (tests reference it) |
| `Services/PatternsEngine.swift:55` | `mostFrequentRedirectTiming` | PatternsEngine | 3 | D1 C0 P0 G0 N0 X1 L0 | 2/1 | high |  | needs a plan (tests reference it) |
| `Services/PatternsEngine.swift:65` | `strongestTiming` | PatternsEngine | 3 | D1 C0 P0 G0 N0 X1 L0 | 2/1 | high |  | needs a plan (tests reference it) |
| `Services/PatternsEngine.swift:69` | `mostCommonTiming` | PatternsEngine | 7 | D1 C0 P0 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/PatternsEngine.swift:93` | `timingPatternCopy` | PatternsEngine | 4 | D1 C0 P0 G0 N0 X0 L0 | 2/1 | high |  | needs a plan (tests reference it) |
| `Services/PatternsEngine.swift:137` | `riskMinimumSessions` | PatternsEngine | 1 | D1 C0 P0 G0 N0 X2 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Services/PatternsEngine.swift:139` | `riskMinimumContextSessions` | PatternsEngine | 1 | D1 C0 P0 G0 N0 X2 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/PatternsEngine.swift:144` | `preSessionLine` | PatternsEngine | 3 | D1 C1 P0 G0 N0 X0 L0 | 4/1 | high |  | needs a plan (tests reference it) |
| `Services/PatternsEngine.swift:151` | `breakRisk` | PatternsEngine | 12 | D1 C0 P0 G0 N0 X0 L0 | 4/1 | high |  | needs a plan (tests reference it) |
| `Services/PatternsEngine.swift:167` | `riskiestContext` | PatternsEngine | 21 | D1 C0 P0 G0 N0 X0 L0 | 1/1 | high |  | needs a plan (tests reference it) |
| `Services/PatternsEngine.swift:210` | `triggerAppMinimumAttempts` | PatternsEngine | 1 | D1 C0 P0 G0 N0 X1 L0 | 2/1 | high |  | needs a plan (tests reference it) |
| `Services/PatternsEngine.swift:215` | `triggerAppsCopy` | PatternsEngine | 5 | D1 C0 P0 G0 N0 X0 L0 | 2/1 | high |  | needs a plan (tests reference it) |
| `Services/SavingsConsequenceService.swift:41` | `transferState` | SavingsConsequenceService | 1 | D1 C0 P0 G0 N0 X3 L0 | 3/1 | low | MP | needs a plan (money path: founder-gated; tests reference it; published state with no live reader) |
| `Services/SavingsConsequenceService.swift:70` | `initiateTransfer` | SavingsConsequenceService | 9 | D1 C1 P0 G0 N0 X0 L0 | 4/1 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Services/SavingsConsequenceService.swift:83` | `mockTransfer` | SavingsConsequenceService | 6 | D1 C0 P0 G0 N0 X1 L0 | 0 | high | MP | needs a plan (money path: founder-gated) |
| `Services/SavingsConsequenceService.swift:95` | `liveTransfer` | SavingsConsequenceService | 5 | D1 C0 P0 G0 N0 X2 L0 | 0 | high | MP | needs a plan (money path: founder-gated) |
| `Services/SessionPreferencesStore.swift:23` | `saveSelectedApps` | SessionPreferencesStore | 4 | D1 C0 P0 G0 N0 X0 L0 | 3/2 | high |  | needs a plan (tests reference it) |
| `Services/SessionPreferencesStore.swift:29` | `loadSelectedApps` | SessionPreferencesStore | 6 | D1 C0 P0 G0 N0 X0 L0 | 3/1 | high |  | needs a plan (tests reference it) |
| `Services/SessionService.swift:763` | `requestEarlyExit` | SessionService | 4 | D1 C7 P0 G0 N0 X1 L0 | 38/8 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Services/SessionService.swift:1022` | `chooseFitnessCharity` | SessionService | 21 | D1 C3 P0 G0 N0 X1 L0 | 3/2 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Services/SessionService.swift:1717` | `enterFitnessConsequenceActiveForTesting` | SessionService | 3 | D1 C0 P0 G0 N0 X0 L0 | 11/2 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Services/SessionService.swift:1723` | `simulateTick` | SessionService | 3 | D1 C1 P0 G0 N0 X0 L0 | 5/1 | high |  | needs a plan (tests reference it) |
| `Services/SessionService.swift:2112` | `remainingFormatted` | SessionService | 6 | D1 C0 P0 G0 N0 X0 L0 | 0 | high |  | likely safe to remove after founder OK |
| `Services/SettlementService.swift:280` | `hasRecentBilledCheck` | SettlementService | 3 | D1 C0 P0 G0 N0 X1 L0 | 4/1 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Services/WitnessRule.swift:96` | `firstMatch` | WitnessRule | 27 | D1 C0 P0 G0 N0 X0 L0 | 14/4 | high | MP | needs a plan (money path: founder-gated; tests reference it) |
| `Views/FitnessExitDecisionView.swift:742` | `clearDebt` | FitnessDebtManager | 3 | D1 C0 P0 G1 N0 X0 L0 | 8/4 | medium | MP | needs a plan (money path: founder-gated; tests reference it; Debug build still uses it) |

Notes on 2d:

- `SessionService.swift:763 requestEarlyExit` has 38 test lines in 8 files and one caller, `HomeView.swift:1347`, inside the dead `heroContent`. `HomeView.swift:508` records that Home stopped calling it. **money path: founder-gated**
- `BankConnectionService.swift:432 createDwollaFundingSource` only logs an error (`:433`, "Dwolla retired 2026-08-06"); no production code calls it (the grep's one other hit is its own log string); tests do (11 lines in 3 files). **money path: founder-gated**
- `SavingsConsequenceService.swift:70 initiateTransfer` and its two private branches (`:83`, `:95`) have no Release caller; tests call it (4 lines). **money path: founder-gated**
- `WitnessRule.swift:96 firstMatch` is called only by tests (14 lines in 4 files). **money path: founder-gated**
- `CommunityService.swift`: 17 members, 197 lines, were used only by the dead `CommunityView` family. The service object itself is still created.
- `AuditService.swift:392 persistAuditState` and `:418 restoreAuditState` have no caller in any target or test (0 hits besides the declarations).

### 2e. Unused design tokens

160 static constants with no reference outside their own declaration (`L0`, verified by grep, one per name). `T` is how many of them tests name; several are held by pin tests on purpose.

| File | Type | Unused | Named by tests | Names : line |
|---|---|---|---|---|
| `Design/AppDesignSystem.swift` | `AppColor` | 17 | 0 | `blueDeep`:53, `cream40`:62, `pearlTop`:76, `pearlMid`:77, `pearlBottom`:78, `slateTop`:79, `slateBottom`:80, `silverCardTop`:81, `silverCardBottom`:82, `redTop`:83, `redBottom`:84, `creamWarmTop`:85, `creamWarmBottom`:86, `skyTop`:87, `skyBottom`:88, `espressoCoverTop`:93, `espressoCoverBottom`:95. Frozen by DEC-025. |
| `Design/AppDesignSystem.swift` | `AppGradient` | 2 | 0 | `pearl`:107, `campaignRed`:113. Frozen by DEC-025. |
| `Design/AppDesignSystem.swift` | `AppMotion` | 1 | 0 | `snapBack`:238. Frozen by DEC-025. |
| `Design/TitheDesignSystem.swift` | `TitheAnimation` | 1 | 0 | `gentleSpring`:2608. |
| `Design/TitheDesignSystem.swift` | `TitheColors` | 62 | 25 | `rougeWarm`:33, `warmWhite`:37, `espressoMid`:49, `flowPaper`:67, `flowAlertInkPaper`:69, `flowAlertInkEspresso`:71, `courtGreen`:80, `forest`:82, `deepOlive`:84, `chartreuse`:86, `charcoal`:90, `sage`:92, `parchmentBorder`:94, `cognac`:96, `onboardingDark`:98, `interactiveForeground`:161, `statTileFill`:285, `statTileBorder`:295, `peerCardFill`:338, `peerCardBorder`:348, `suedePowder`:424, `suedeWash`:426, `nightBase`:438, `slateBase`:439, `espressoWarm`:443, `stakeKnobBorder`:447, `suedeSheenShadow`:451, `suedeVignette`:454, `ink28`:460, `inkControl`:471, `immersiveBackground`:475, `immersiveSurface`:476, `immersiveText`:477, `immersiveSubtle`:484, `holdProgress`:485, `immersiveAccent`:500, `immersiveAccentForeground`:501, `immersiveDestructive`:504, `pendingGold`:548, `backgroundPrimary`:551, `backgroundImmersive`:552, `backgroundPaper`:553, `backgroundUtility`:554, `surfaceSubtleDark`:555, `textPrimaryOnDark`:556, `textSecondaryOnDark`:557, `textTertiaryOnDark`:558, `textStatementSubOnDark`:559, `textPrimaryOnLight`:560, `textSecondaryOnLight`:561, `textTertiaryOnLight`:562, `dividerSubtleOnDark`:563, `dividerSubtleOnLight`:564, `borderStrongOnDark`:565, `borderStrongOnLight`:566, `actionPrimaryFill`:567, `actionPrimaryInk`:568, `actionCritical`:569, `stateCritical`:570, `financialAccent`:571, `stateCarriedSurface`:572, `stateSettlementSurface`:573. Includes the deprecated aliases the project rules ban (`courtGreen`, `forest`, `deepOlive`, `chartreuse`, `charcoal`, `sage`, `parchmentBorder`, `cognac`): no caller left. |
| `Design/TitheDesignSystem.swift` | `TitheDark` | 13 | 6 | `tabBarStandard`:1826, `rougeText`:1881, `termsGround`:2051, `termsCard`:2056, `confirmPillTop`:2065, `confirmPillBottom`:2066, `confirmKnob`:2067, `gateGround`:2075, `photoGround`:2086, `radialMid`:2099, `radialBase`:2101, `radialTopEspresso`:2104, `radialTopUnlock`:2107. |
| `Design/TitheDesignSystem.swift` | `TitheLayout` | 3 | 3 | `shieldCTAWidth`:2950, `shieldDialSize`:2955, `shieldDialTickCount`:2958. |
| `Design/TitheDesignSystem.swift` | `TitheOpacity` | 2 | 1 | `faintLight`:2842, `comparisonLine`:2864. |
| `Design/TitheDesignSystem.swift` | `TitheRadius` | 3 | 3 | `radius22`:2529, `planCard`:2539, `cardLarge`:2550. |
| `Design/TitheDesignSystem.swift` | `TitheSpacing` | 4 | 0 | `onboardingBottom`:2476, `radiusSm`:2490, `radiusLg`:2492, `radiusNone`:2494. |
| `Design/TitheDesignSystem.swift` | `TitheType` | 9 | 4 | `dialFigure58`:2176, `title32`:2179, `title34`:2182, `statement38`:2185, `small15`:2227, `small16`:2238, `commitUnlockHeadline27`:2293, `tileFigure27`:2296, `sessionCompleteHeadline38`:2299. |
| `Design/TitheDesignSystem.swift` | `TitheTypography` | 1 | 1 | `allIconTokens`:1655. |
| `Design/TitheTabsTheme.swift` | `TitheTabsTheme` | 15 | 15 | `tabBarFill`:123, `inkSoft`:144, `tabIdle`:174, `trackFill`:203, `selectionColumn`:218, `homeIndicatorFill`:227, `skeletonFill`:238, `skeletonSheen`:250, `shieldRail`:290, `shieldText`:297, `shieldInk`:301, `plainFill`:309, `tabBarFillOverPhoto`:333, `tabIdleOverPhoto`:339, `allSymbols`:368. |
| `Screens/Home/HomeComponents.swift` | `HomeComponentMetrics` | 4 | 0 | `primaryButtonHeight`:155, `outlineButtonHeight`:156, `cardButtonHeight`:157, `outstandingRadius`:162. |
| `Screens/Home/HomeComponents.swift` | `HomeOnPhoto` | 9 | 1 | `inkLead`:72, `inkTile`:74, `inkReceded`:77, `inkGhost`:80, `outlineBorder`:85, `tileBorder`:86, `cardWashDeep`:97, `ctaFill`:104, `ctaInk`:105. |
| `Screens/Home/HomeComponents.swift` | `HomeType` | 14 | 0 | `heroHeadline`:113, `heroHeadlineTracking`:114, `stateHeadline`:115, `stateHeadlineTracking`:116, `repairHeadline`:117, `repairHeadlineTracking`:118, `displayTime`:119, `displayTimeTracking`:120, `cardStake`:125, `cardStakeTracking`:126, `captionBody`:132, `ctaCompact`:145, `textButton`:146, `emptyCount`:148. |

`Screens/Home/HomeComponents.swift` rows are the legacy Home's private tokens; they went dead with the heroes in 2c. Likely safe to remove after founder OK where `Named by tests` is 0; otherwise needs a plan.

### 2f. Unused CopyBank constants

Not a sample: all 467 `static` members of `Tithe/Utilities/CopyBank.swift` were checked the same way. 214 have no Release-live reference (`L0`). Many are still named by copy tests (`(T)` after the name). Fully unused namespaces: `PredictiveFriction`, `Permissions.Vignette`, `Redesign.Shield`, `Redesign.UnlockFlow`, `Redesign.Dashboard`, `Redesign.Paywall`, `ShieldRestore`, `ExitConfirm`, `FitnessExit`, `FitnessConfig`. Needs a plan: copy changes go through the copy register (DEC-021), and `Redesign.Paywall`, `ExitConfirm`, `ExitPending`, `FitnessExit`, `Obligation`, `WitnessConsent`, `CommitUnlock` are **money path: founder-gated**.

| Namespace | Unused / total | Names : line |
|---|---|---|
| `CopyBank` | 3/4 | `blockScreenGreetings`:628, `randomGreeting`:1839, `randomComplete`:1845 |
| `CopyBank.AlgorithmAudit` | 6/26 | `onboardingIntro`:816, `introTitle`:820, `introBody`:822, `introSubtext`:824, `beginLabel`:826, `onboardingSkip`:829 |
| `CopyBank.CommitReview` | 9/10 | `factSetValueEyebrow`:2101 (T), `setValueMoney`:2102 (T), `factMoveEyebrow`:2104 (T), `factMoveValue`:2105 (T), `factVerifyEyebrow`:2107 (T), `factVerifyValue`:2108 (T), `honestyLine`:2111 (T), `slideLabel`:2114 (T), `slideReleaseLabel`:2115 (T) |
| `CopyBank.CommitUnlock` | 6/7 | `reclaimedSoFarEyebrow`:2170 (T), `monthTileEyebrow`:2180 (T), `yearTileEyebrow`:2181 (T), `yearLine`:2186 (T), `keepReclaimingCTA`:2192 (T), `endNowCTA`:2196 (T) |
| `CopyBank.Commitment` | 1/3 | `watchLine`:1900 (T) |
| `CopyBank.Community` | 17/20 | `emptyStateHeadline`:696, `emptyStateSubheadline`:699, `inviteButtonTitle`:703, `connectionToastPrefix`:706, `searchPlaceholder`:709, `statsHeaderTitle`:715, `friendsHeaderTitle`:718, `hoursLabel`:721, `redirectedLabel`:724, `liveLabel`:732, `statsSubtitle`:735, `loadErrorMessage`:741, `retryLabel`:744, `practicingLabel`:759, `practicingAccessibilityLabel`:767 (T), `feedUnreachableNotice`:780, `feedEmptyLine`:784 |
| `CopyBank.ExitConfirm` | 5/5 | `dueEyebrow`:2244 (T), `futureHeadline`:2254 (T), `causeHeadline`:2261 (T), `moveAndStepAwayCTA`:2270 (T), `goBackCTA`:2274 (T) |
| `CopyBank.ExitPending` | 3/4 | `stillYoursEyebrow`:2213 (T), `keepGoingCTA`:2220 (T), `holdToStepAwayLabel`:2227 (T) |
| `CopyBank.FitnessConfig` | 4/4 | `goalHeadline`:2349 (T), `goalSub`:2350 (T), `targetHeadline`:2351 (T), `changeableNote`:2352 (T) |
| `CopyBank.FitnessExit` | 1/1 | `goBackLabel`:2290 (T) |
| `CopyBank.Home` | 19/41 | `remainingCaption`:451 (T), `viewTermsCTA`:452 (T), `endEarlyCTA`:453 (T), `untilBeginsCaption`:456 (T), `startNowCTA`:457 (T), `reclaimedCaption`:460 (T), `protectMoreCTA`:462 (T), `outstandingInstruction`:464 (T), `pendingEyebrow`:468 (T), `viewDetailsCTA`:469 (T), `repairCTA`:477 (T), `termsAppsFormat`:485 (T), `shieldedCaption`:486 (T), `stakeCaption`:487 (T), `upcomingStakeCaption`:504 (T), `viewScheduleCTA`:505 (T), `upcomingToday`:576 (T), `upcomingTomorrow`:578 (T), `insightSeePatternsCTA`:604 |
| `CopyBank.Manifesto` | 15/16 | `beat1Line1`:42, `beat2Line1`:45, `beat2Line2`:46, `beat3Line1`:49, `beat3Line2`:50, `beat3Line3`:51, `beat4Line1`:54, `beat4Line2`:55, `beat4Line3`:56, `beat5Line1`:62, `beat5Line2`:63, `beat5Line3`:64, `closer`:67 (T), `ctaContinue`:71 (T), `ctaFinal`:73 (T) |
| `CopyBank.Obligation` | 7/17 | `putInstruction`:1914 (T), `giveInstruction`:1917 (T), `attestCTA`:1931 (T), `capabilityLine`:1938 (T), `reachedCaption`:1947 (T), `andMore`:1948 (T), `breakMomentLine`:1953 (T) |
| `CopyBank.Permissions.Vignette` | 3/3 | `notificationTitle`:1044 (T), `notificationBody`:1045 (T), `healthCaption`:1046 (T) |
| `CopyBank.PredictiveFriction` | 1/1 | `elevatedRiskLine`:685 (T) |
| `CopyBank.Reclaimed` | 2/4 | `anchorLabel`:325, `allTimeKicker`:329 (T) |
| `CopyBank.Redesign.AnnualAccount` | 4/5 | `hoursLine`:1577, `sessionsLine`:1578, `consequencesLine`:1581, `intentionsHeading`:1586 |
| `CopyBank.Redesign.Clarity` | 17/18 | `entryHeading`:1515, `entrySubheading`:1516, `auditCTA`:1517, `beat1Diagnosis`:1519, `beat2Evaluation`:1520, `beat3Redirection`:1521, `auditCardHeading`:1523, `retakePrompt`:1524, `retakeCTA`:1525, `goalsHeading`:1528, `addGoalCTA`:1529, `goalsEmptyState`:1530, `patternsHeading`:1533, `patternsEmptyState`:1534, `timingPattern`:1542, `triggerAppsPattern`:1554, `timingPhrase`:1558 |
| `CopyBank.Redesign.Dashboard` | 6/6 | `activeDefault`:1416 (T), `whyInputPrompt`:1425, `idleSecondary`:1427, `quickFocusCTA`:1443, `incompleteSetupPrompt`:1447, `incompleteSetupCTA`:1455 |
| `CopyBank.Redesign.Navigation` | 2/7 | `communityComingSoonHeadline`:1338, `communityComingSoonBody`:1339 |
| `CopyBank.Redesign.Onboarding` | 34/37 | `screen1Welcome`:1664, `screen2Line1`:1665, `screen2Line2`:1666, `screen3Line1`:1667, `screen3Line2`:1668, `screen4Line1`:1669, `screen4Line2`:1670, `screen5Line1`:1671, `screen5Line2`:1672, `screen6Heading`:1675, `screen6CTA`:1676, `changeableInSettingsCallout`:1677, `screen7Heading`:1680, `screen7CTA`:1701, `screen8RateHeading`:1709, `screen8FutureBody`:1710, `screen8PhilanthropyBody`:1711, `screen8RateCTA`:1712, `screen8CStandardHeading`:1714, `screen8CBody`:1715, `screen8CCTA`:1716, `screen8CStandHoursCallout`:1717, `screen9AHeading`:1720, `screen9ABody`:1721, `plaidFraming`:1743, `plaidSecurityNote`:1744, `screen9BHeading`:1746, `screen9BBody`:1747, `screen9BCauseCallout`:1748, `screen9CHeading`:1750, `screen9CBody`:1759, `screen9GotItCTA`:1761, `screen10Headline`:1764, `screen10CTA`:1765 |
| `CopyBank.Redesign.Paywall` | 10/10 | `day12PushNotification`:1634, `day12ModalHeadline`:1638, `day12DynamicStat`:1640, `day12StatFallback`:1644, `day12PrimaryCTA`:1645, `day12SecondaryCTA`:1646, `day15Headline`:1650, `day15Body`:1651, `day15PrimaryCTA`:1652, `day15HistoryLink`:1653 |
| `CopyBank.Redesign.Profile` | 14/17 | `memberSince`:1592, `redirectSectionTitle`:1596, `appsSectionTitle`:1597, `appearanceSectionTitle`:1603, `subscriptionSectionTitle`:1604, `subscriptionActive`:1606, `subscriptionTrial`:1610, `subscriptionLapsed`:1614, `subscriptionLapsedCTA`:1615, `manageInAppStore`:1616, `accountSectionTitle`:1618, `signOutConfirm`:1620, `deleteMyAccount`:1624, `deleteConfirm`:1625 |
| `CopyBank.Redesign.Schedule` | 6/7 | `emptyHeading`:1499, `emptySubline`:1500, `addScheduleCTA`:1501, `step1NamePrompt`:1504, `pausedLabel`:1506, `confirmCTA`:1508 |
| `CopyBank.Redesign.Shield` | 1/1 | `quotePool`:1355 (T) |
| `CopyBank.Redesign.UnlockFlow` | 7/7 | `confirmationHeading`:1375, `confirmationStayFocused`:1376, `confirmationSubtext`:1378, `activatingHeading`:1387, `activatingBodyFuture`:1397, `activatingBodyCause`:1401, `activatingBodyFitness`:1407 |
| `CopyBank.ScreenTimeFailure` | 1/9 | `settingsHint`:264 (T) |
| `CopyBank.SessionComplete` | 1/4 | `expiredFallback`:2334 (T) |
| `CopyBank.Shield` | 4/5 | `defaultSessionName`:2133 (T), `redirectingTo`:2139 (T), `stayFocused`:2147 (T), `unlockOptions`:2151 (T) |
| `CopyBank.ShieldRestore` | 3/3 | `failedTitle`:1806 (T), `failedBody`:1807, `failedDismiss`:1808 |
| `CopyBank.SignIn` | 1/24 | `aboutAccessibilityLabel`:133 (T) |
| `CopyBank.WitnessConsent` | 1/5 | `retention`:1873 (T) |

Dead constants that hold decision-cited strings (deleting them removes the string from the binary's source, not from a live screen):

| Decision cites | Line | State | Live copy of the same words |
|---|---|---|---|
| DEC-009, DEC-051 `CopyBank.swift:2227` | `holdToStepAwayLabel = "Hold to step away"` | dead; only caller `Views/EarlyExitDecisionView.swift:112` (dead) | `Screens/Redesign/SessionExitScreens.swift:69` |
| DEC-053 `CopyBank.swift:453` | `endEarlyCTA = "End early"` | dead; only caller `Screens/Home/HomeComponents.swift:340` (dead) | `Screens/Redesign/HomeScreen.swift:1382` |
| DEC-051 `CopyBank.swift:1680, 1710, 1711, 1715, 2270` | "step away" strings | dead (2f) | none of these five |
| DEC-008 "holds" `CopyBank.swift:1710` | `screen8FutureBody` | dead (2f) | none |
| DEC-051 "hour" `ShieldPhaseScreens.swift:180` | "Two hours. Reclaim them." | in a file with no live caller (2b) | none |

Of the 27 string-literal lines that contain "step away", 20 are in dead code or previews and 7 are live (verified by grep and the classification above). `docs/DECISIONS.md` cites the dead sites as shipped strings; under DEC-041 that is a document to correct, not done here.

### 2g. Shells and routing-orphaned screens

| Where (under `Tithe/`) | Symbol | Evidence | Status | Money path | Note |
|---|---|---|---|---|---|
| `Screens/SetupFlowView.swift:88` | `SetupFlowView` (view body) | `grep -rnE "SetupFlowView\("`: 2 hits, its own preview (`:270`) and `Screens/Home/HomeView.swift:2135` in a non-shipping arm. The one live use is the static `SetupFlowView.commitAndStartSession` at `Screens/Redesign/Integration/RedesignSetupFlow.swift:209` | inferred (a view that is never constructed never runs its body) | MP (calls) | needs a plan: the static function is the live session start |
| `Components/Redesign/ObligationContentBlocks.swift:44` | `TitheMoveRows` (view body) | never constructed; only `TitheMoveRows.Row` is used (`RedesignObligationMapping`, `FulfillScreen`) | inferred | MP | needs a plan |
| `Screens/Redesign/ThesisScreen.swift` (59 lines), `ProblemScreen.swift` (85), `TaglineScreen.swift` (51) | `ThesisScreen`, `ProblemScreen`, `TaglineScreen` | Constructed at `Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:63, :65, :67` under `case .thesis / .problem / .tagline`. Routing never produces those cases: cold open is `.manifesto` (`OnboardingState.swift:228`), `.manifesto` advances to `.howItWorks` (`:830-834`), back from `.howItWorks` returns `.manifesto` (`:887-890`); the only other writer of an arbitrary screen is inside `#if DEBUG` (`:419`) | inferred (DEC-036 says out of the flow; the code agrees) |  | needs a plan: enum raw values are frozen (`OnboardingState.swift:831-833`); 3 test files name them; their grounds `thesisGround-default`, `problemGround-default`, `taglineGround-default` would go unreferenced |
| `Screens/AuditHistoryView.swift:168` | `ClarityHomeView` | Two constructors: `TitheApp.swift:732` (non-shipping arm) and `Screens/Home/HomeView.swift:1212`, a destination bound to `showClarityFromInsight`. `grep -n "showClarityFromInsight = true"`: 1 hit, `HomeView.swift:1527`, inside the dead `actThree` (2d) | flag verified by grep; unreachable inferred |  | needs a plan (FRAME-MAP lists L4 Audit as `AuditRetakeView`, which stays live) |
| `Screens/Screen5_Intent.swift` (113 lines) | `Screen5_Intent` | Constructed at `RedesignOnboardingContainerView.swift:69` under `case .intent`; `.tagline` skips it (`OnboardingState.swift:813-817`) | inferred |  | needs a plan (same frozen enum) |

### 2h. Defaults and App Group keys with no live reader

Checked: every `static let … = "tithe.…"` key constant (121) and every raw `forKey: "…"` literal, classified read or write in Release-live code. Verified by grep.

| Key | Declared | Written | Read | Conf | Note |
|---|---|---|---|---|---|
| `tithe.notif.streaksEnabled` | `Services/NotificationService.swift:16` (`notifStreaksEnabled`) | Settings toggle "Absence Notifications" (`Screens/SettingsView.swift:71`, `:1230`); default registered at `NotificationService.swift:112` | nowhere: no `bool(forKey:)` for it in any target. The reminder it gated was removed (`NotificationService.swift:185-187`, `:202-207`) | high | a live Settings toggle that changes nothing; the doc comment at `:12-15` is stale. needs a plan (visible Settings row) |
| `tithe.shield.attemptCounts`, `tithe.shield.attemptNames` | `AppGroup.swift:82`, `:85` | `ShieldConfigExtension/ShieldConfigurationProvider.swift:205-221`, on every shield draw | only `Services/PatternsEngine.swift:256-257`, inside the dead `ShieldAttemptLedger` (2c) | high | the extension records data no screen reads; needs a plan (extension change) |
| `tithe.schedule.deferredScheduleID` | `AppGroup.swift:415` (`scheduleDeferredID`, unused) | `DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift:47` | nowhere | high | needs a plan (extension change) |
| `tithe.session.blockingConfirmed` | `AppGroup.swift:220` | monitor extension `:87`; cleared at `Services/ScheduleService.swift:210`, `ForeignShieldService.swift:116`, `SessionService.swift:388`, `:2019` | nowhere | medium | written and cleared, never read |
| `tithe.shield.lastForeignClear` | `AppGroup.swift:271` | `Services/ForeignShieldService.swift:118`, `ScheduleService.swift:212` | nowhere | medium | may be a diagnostic stamp; not checked |
| `tithe.clarity.occurrenceWatermark` | `AppGroup.swift:456` | removed at `Services/OnboardingStore.swift:443` | nowhere | medium | only ever cleared |
| `tithe.audit.inProgress` | `Services/AuditService.swift:574` | removed at `:463` | only in the dead `restoreAuditState` (`:420`) | high | goes with the two dead functions in 2d |

### 2i. Assets

Imagesets whose name appears in no Swift, plist or JSON file of any production target (`grep` for the exact name, verified). Asset names built at run time were not resolved: the `homePhoto-*` (12) and `community-*` (8) families are **not checked**.

| Imageset (under `Tithe/Assets.xcassets/`) | Size | Hits | Conf | Note |
|---|---|---|---|---|
| `manifestoRedesignBeat2-default` | 2.8 MB | 0 in production; 0 in tests | medium | likely safe to remove after founder OK |
| `manifestoRedesignBeat5-default` | 2.6 MB | 0 in production; 0 in tests | medium | likely safe to remove after founder OK |
| `homeStandardGround-default` | 2.5 MB | 0 in production; 1 in tests | medium | needs a plan (`HomeScreensPinTests.swift:755-756` asserts it is not read) |
| `homeIdleGround-default` | 2.3 MB | 0 in production; 1 in tests | medium | needs a plan (`HomeScreensPinTests.swift:755-756` asserts it is not read) |
| `conseqConfirmGround-default` | 2.3 MB | 0 in production; 0 in tests | medium | likely safe to remove after founder OK |
| `manifestoRedesignBeat1-default` | 2.2 MB | 0 in production; 0 in tests | medium | likely safe to remove after founder OK |
| `manifestoRedesignBeat3-default` | 2.1 MB | 0 in production; 0 in tests | medium | likely safe to remove after founder OK |
| `manifestoRedesignBeat4-default` | 2.1 MB | 0 in production; 0 in tests | medium | likely safe to remove after founder OK |
| `howItWorksGround-default` | 2.1 MB | 0 in production; 0 in tests | medium | likely safe to remove after founder OK |
| `SignInPhoto`, `ProblemPhoto`, `IntentPhoto`, `AuditPhoto` | 0.34 MB together | 1 each, the comment at `Models/ImagerySlot.swift:47` that calls them dead | medium | likely safe to remove after founder OK |

Imagery slots (inferred). `EditorialImageView` is the only view that draws an `ImagerySlot`, and it has no Release-reachable caller (2b). The 14 slots in `Models/ImagerySlot.swift:118-175` are mounted only from: `HomeHero` (homeHero), `Screen1_Thesis` (welcomeBackdrop), `ManifestoView` (manifestoBeat1 to 5), `Screen3_SignIn` (signinBackdrop), `SessionCompleteView` (sessionCompleteGround), `ActiveSessionView` (shieldPhotoGround), `CommitPathsView` (three commitPath slots), `CommitReviewView` (commitReviewGround). `ImageryService` still primes and refreshes at launch (`TitheApp.swift:311-312`, `:1301`). If the inference holds, the service fetches images no Release screen shows, and the 8 interim-placeholder imagesets in section 1 are not on any Release screen. One slot image is reused by name elsewhere: `commitReviewGround-default` at `Screens/Redesign/ShieldPhaseScreens.swift:189` (itself unwired). Needs a plan.

### 2j. Tests of dead code

73 of 185 test files name at least one symbol from 2b or 2c; 330 test functions do. Inferred from names in test bodies, not from running them. Many are source-pin tests that read the Swift file as text, so deleting a dead file fails them. The 25 with the most:

| Test file | Tests naming dead types / all | Dead types named (count) |
|---|---|---|
| `RedesignHomeStateTests.swift` | 22 / 23 | `RedesignHomeStateResolver` 24, `RedesignHomeInputs` 22, `RedesignObligation` 1 |
| `CoreLoopControlsTests.swift` | 19 / 31 | `HoldConfirmModel` 11, `DialModel` 10, `SlideCommitModel` 7, `HoldToConfirm` 3 |
| `CoreLoopCopyTests.swift` | 18 / 65 | `SessionCompleteView` 10, `ExitGateBody` 9, `EarlyExitDecisionView` 9, `ExitConfirmView` 8 |
| `SettingsPinTests.swift` | 18 / 52 | `RedesignProfileScreen` 41, `SettingsRecordScreen` 26, `ProfileChevron` 5, `SettingsDeleteScreen` 4 |
| `ManifestoTests.swift` | 14 / 25 | `ManifestoFlow` 32, `ManifestoBeat` 2, `ManifestoView` 2, `FocusHomePalette` 1 |
| `SettingsRecordPinTests.swift` | 13 / 22 | `SettingsRecordScreen` 26, `SettingsDeleteScreen` 24 |
| `FitnessExitDecisionCopyTests.swift` | 12 / 13 | `FitnessExitDecisionView` 14 |
| `RedesignSessionLoopFlowPinTests.swift` | 10 / 117 | `FitnessExitDecisionView` 4, `SessionSetupScreen` 3, `ShieldConfirmScreen` 3, `CommitPathsView` 2 |
| `ScheduledOccurrenceTests.swift` | 10 / 17 | `OccurrenceEvaluator` 6, `OccurrenceReconciler` 4 |
| `SessionCompleteCopyTests.swift` | 10 / 10 | `SessionCompleteView` 13, `FitnessExitDecisionView` 1 |
| `KillSwitchPathFilterTests.swift` | 9 / 36 | `Screen6_Redirect` 14 |
| `SessionIntentInputTests.swift` | 9 / 9 | `SessionIntentInput` 11 |
| `SessionLoopPinTests.swift` | 8 / 56 | `SessionSetupScreen` 16, `ShieldConfirmScreen` 3, `ShieldEndedScreen` 3, `TitheShieldDial` 2 |
| `RedesignFixPlanAPinTests.swift` | 8 / 31 | `ActiveSessionView` 6, `SessionCompleteView` 3, `CommitReviewView` 1, `PermissionsSequenceView` 1 |
| `GoalAttributionEngineTests.swift` | 8 / 8 | `GoalAttributionEngine` 8, `Goal` 6 |
| `DashboardAccumulationEngineTests.swift` | 7 / 7 | `DashboardAccumulationEngine` 7 |
| `AnnualAccountEngineTests.swift` | 7 / 7 | `AnnualAccountEngine` 8 |
| `TithePrimitivesPinTests.swift` | 6 / 42 | `TitheTermsSheet` 5, `TitheDecisionScreen` 4, `TitheTabGlyph` 1 |
| `FitnessConsequenceTests.swift` | 6 / 40 | `FitnessExitDecisionView` 5, `Goal` 3, `SessionCompleteView` 1 |
| `RedesignDesignLinterTests.swift` | 6 / 35 | `TitheKnobConfirm` 10, `TitheShieldDial` 1, `SessionSetupScreen` 1 |
| `AuditResultStoreTests.swift` | 6 / 18 | `AuditFlowView` 24, `AuditContent` 11 |
| `TimeRestitutionEngineTests.swift` | 6 / 6 | `TimeRestitutionEngine` 8 |
| `PatternsEngineTests.swift` | 5 / 25 | `ShieldAttemptLedger` 5 |
| `SignInThresholdTests.swift` | 5 / 12 | `SignInThreshold` 14, `Screen3_SignIn` 1 |
| `FitnessConfigCopyTests.swift` | 5 / 7 | `Screen11_FitnessConfig` 6, `FitnessExitDecisionView` 1 |

Test files whose every test names a dead type (candidates to retire with their subject, needs a plan): `SessionCompleteCopyTests.swift` (10), `SessionIntentInputTests.swift` (9), `GoalAttributionEngineTests.swift` (8), `DashboardAccumulationEngineTests.swift` (7), `AnnualAccountEngineTests.swift` (7), `TimeRestitutionEngineTests.swift` (6), `GoalStoreTests.swift` (5), `Seams/CarriedGapDefinitionSeamTests.swift` (4).

## 3. Debug-only code reachable in Release

None found. What was verified:

- All 115 reads of `ProcessInfo.processInfo.arguments`, `.environment` and `CommandLine.arguments` in the production targets sit inside `#if DEBUG` (parsed, 115 of 115). Launch arguments such as `-titheScreen` (`TitheApp.swift:1086`) cannot be read by a Release build.
- The 10 files in `Tithe/Debug/` (`DebugScreenRouter.swift`, `ScreenFixtures.swift` and eight `*Seed.swift`) are wrapped whole; the only lines outside the guard are two `import`s.
- The seed switches compile to `false` in Release: `isSeedMode` at `Screens/Redesign/Integration/RedesignClarityTab.swift:306`, `RedesignCommunityTab.swift:127`, `RedesignScheduleTab.swift:154`; `seededConsequenceConfirm` (`TitheApp.swift:536`); `debugSessionPhaseActive` (`TitheApp.swift:595`).
- `ReleaseFixtureBoundaryPinTests.swift` already pins this boundary.

Found next to it (not reachable from a Release launch, but compiled into Release without a guard):

| Where (under `Tithe/`) | What | Status | Money path |
|---|---|---|---|
| `Services/SessionService.swift:1717`, `:1723` | `enterFitnessConsequenceActiveForTesting`, `simulateTick`: "for testing only" by their own comments, internal, no Release caller (tests: 11 and 5 lines) | verified by grep | MP (calls): **money path: founder-gated** |
| `Services/FitnessConsequenceService.swift:256` | `simulatePollTick`: "used by unit tests only" (tests: 20 lines) | verified by grep | MP: **money path: founder-gated** |
| `Services/HealthKitService.swift:644` | `loadMockData` (29 lines) and `mockTickCount` (`:642`): the only callers are 3 lines inside `#if DEBUG` | verified by grep |  |
| `Services/BankConnectionService.swift:85-93`, `DonationService.swift:31-47`, `SavingsConsequenceService.swift:49-57` | `mode` defaults to `.mock` under `#if DEBUG` and `.live` otherwise; no production call site passes `mode:` (`grep -rnE "\(mode: *\.(mock\|live)"`: 0). So the mock branches compile into Release and cannot run there: `BankConnectionService.swift:223` `mockFetchLinkToken`, `:241` `mockLinkedAccount`, `DonationService.swift:160` `mockDonate`, `Screens/SettingsView.swift:1083` `settingsMockLinkSuccess`, `Screens/Redesign/Integration/LinkAccountsLiveBridge.swift:145` `resolveMockSuccess` | presence verified by grep; "cannot run" inferred | MP: **money path: founder-gated** |
| `Screens/SettingsView.swift:832-837` | `if false { … EmptyView() }`, dated 2026-08-03 in its own comment | verified |  |
| `Screens/Redesign/ClarityScreen.swift:45`, `CommunityScreen.swift:49`, `ScheduleScreen.swift:40`, `ObligationScreens.swift:461`, `HabitsScreens.swift:174`, `Integration/RedesignClarityTab.swift:46` | fixture content is the default value of live redesign views (`= .fixture`, `RedesignLedgerRow.fixture`). The live containers pass real content, and `RedesignClarityTab` draws nothing until its state is read (`:40-45`) | presence verified; whether a default can reach a Release screen was not traced | `ObligationScreens.swift` is MP |

## 4. Bundled fonts no Swift file names

`Tithe/Info.plist` `UIAppFonts` lists 14 files (`Info.plist:40-53`); all 14 are in the app's resources phase and in `Tithe/Fonts/`. Checked by PostScript name and by family name against every string literal in the six production targets. Verified by grep.

| Font file | PostScript name | Size | String-literal hits | In widget bundle too |
|---|---|---|---|---|
| `Inter_18pt-Regular.ttf` | Inter18pt-Regular | 343 KB | 0 | yes |
| `Inter_18pt-Medium.ttf` | Inter18pt-Medium | 343 KB | 0 |  |
| `Inter_18pt-SemiBold.ttf` | Inter18pt-SemiBold | 344 KB | 0 |  |
| `Inter_18pt-Light.ttf` | Inter18pt-Light | 344 KB | 0 |  |
| `Inter_18pt-Italic.ttf` | Inter18pt-Italic | 346 KB | 0 |  |
| `Figtree-SemiBold.ttf` | Figtree-SemiBold | 58 KB | 0 | yes |
| `Figtree-Medium.ttf` | Figtree-Medium | 57 KB | 0 | yes |
| `Figtree-Bold.ttf` | Figtree-Bold | 40 KB | 0 |  |
| `Figtree-ExtraBold.ttf` | Figtree-ExtraBold | 40 KB | 0 |  |
| `ArchivoBlack-Regular.ttf` | ArchivoBlack-Regular | 89 KB | 0 |  |

10 files, 2.0 MB, in the app; 3 of them (0.46 MB) again in `TitheWidgets` (`TitheWidgets/Info.plist` `UIAppFonts`). The four fonts that are named: `NeueHaasDisplay-Bold`, `-Mediu`, `-Roman` and `FuturaCyrillicBook`, all at `Tithe/Design/TitheDesignSystem.swift:637-644`. The code already knows: `TitheDesignSystem.swift:600-603` says the Figtree and Inter files "remain BUNDLED … as dead weight. Unbundle at the next housekeeping pass" (it does not mention Archivo Black, which `Design/AppDesignSystem.swift:15` says was replaced in 2026-06). Not checked: whether any font is asked for by family name through a system API with a computed string. Likely safe to remove after founder OK (touches `project.pbxproj` and two `Info.plist` files).

## 5. Disabled or skipped tests

| Where | What | Status |
|---|---|---|
| `TitheTests/SubscriptionServiceTests.swift:151, :162, :176, :187` | `throw XCTSkip("Requires StoreKit Configuration in scheme")` as the whole body of `testPurchaseMonthlySubscription`, `testTransactionUpdatesListenerRefreshesState`, `testTrialExpiredRouting`, `testAppGroupIsSubscribedWrittenOnPurchase`. Skipped since 2026-04-02. Purchase, renewal, trial expiry and the App Group write have no executing test here. **money path: founder-gated** | verified by grep |
| `TitheTests/FocusEnforcementTests.swift:281` | `XCTSkipIf(relaunched.isAuthorized, …)`: skips only when the host has Screen Time approved | verified by grep; a real conditional |
| `TitheTests/RedesignOnboardingContainerPinTests.swift:92, :98` | `throw XCTSkip` inside a helper when the source scan finds no `switch` or unbalanced braces. Two other files record replacing this same pattern with a failure because a skip hid a broken scan (`HomeScreensPinTests.swift:167`, `RedesignHabitsFlowPinTests.swift:1185`) | verified by grep; whether the helper's callers can skip silently is inferred |
| Schemes | `Tithe.xcscheme:41` and `Tithe (Release).xcscheme:41`: `skipped = "NO"`; no `SkippedTests` list; no `.xctestplan` file | verified |
| Renamed-off or commented-out tests | `grep -rnE "XCTExpectFailure\|func +(x_?test\|_test\|disabled_?test\|DISABLED_)\|^\s*//\s*func +test\|#if +false"` over `TitheTests/`: 0 hits | verified |

## 6. What was not checked

- Nothing was compiled. Reachability is by identifier name over stripped source, not by the compiler's index. A symbol whose name is reused elsewhere is counted alive, so some dead code is missing from this list. Dynamic dispatch through system protocols was handled with a fixed list of witness names; a witness outside that list could be listed as dead by mistake. Rows marked high were each re-grepped; that guards the count, not the semantics.
- Nested types, enum cases and local declarations were not analysed on their own.
- Runtime reachability inside live views (a branch that can never be taken) was not analysed, except the routing cases in 2g and the mock modes in section 3.
- Members reached only through `#if DEBUG` code are listed as dead in Release with `G` above 0; whether Debug should keep them is a product call.
- Assets: only exact-name imagesets. Run-time names (`homePhoto-*`, `community-*`), colour sets, the app icon, the watch and widget asset catalogues, sounds and JSON seeds were not checked.
- Extensions of system types (`extension View`, `extension Color` and the like) were treated as roots; only members that showed up with zero uses are listed.
- `TitheWidgets/`, `TitheWatch/` and the three extensions were included in the same pass (one Swift file each). Nothing dead was found in their own code; the keys they write that nothing reads are in 2h.
- `scripts/`: no markers. `scripts/import-handoff-photos.py` (49 lines, last changed 2026-09-30) is named by no doc, hook or other script (grep over `docs/`, `.claude/`, `CLAUDE.md`, `scripts/`): likely a one-off. The scripts were not run.
- Vocabulary (DEC-008, DEC-046, DEC-051) was not audited; only the dead-code overlap in 2b and 2f is noted.
- Git blame was run for section 1 only. No ages are given for dead code.
- The `.planning/` register and plans were not read for whether a listed item already has a removal plan.
- Tests were not run, so "tests reference it" means the name appears in a test file, not that a test would fail.
