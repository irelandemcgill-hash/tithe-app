import SwiftUI

// MARK: - DebugScreenRouter
//
// Redesign Phase 0 Task 4 (`_claude_code/05-VISUAL-VERIFICATION.md` §2). Every screen must be
// reachable in one launch, without walking the flow, or the visual-verification loop is too
// slow to run and gets skipped. `TitheApp` fences the call site with `#if DEBUG` (see
// `TitheApp.gatedRootContent`'s sibling branch) and passes the `-titheScreen <node>` launch
// argument straight through as `node`.
//
// Entirely `#if DEBUG`: this type — and the launch-arg parsing helper below it — must have
// zero release-path footprint, proved by the fact that it does not exist outside a DEBUG
// build at all (see `DebugScreenRouterPinTests`'s source-scan pins, §5).
//
// §2's pseudocode is `AnyView(DebugScreenRouter(node: node))`; that literal shape does not
// compile at the `Scene` level `TitheApp.body` returns from, so the real hook wraps
// `TitheApp`'s existing four-gate root (`storeOutcome` → onboarding → auth → paywall → tab
// shell) in a sibling `Group` branch instead of replacing the whole `Scene` — see that file's
// `#if DEBUG` block for the actual wiring, documented there.
#if DEBUG
struct DebugScreenRouter: View {
    let node: String

    /// The full screen universe: every node id in `_claude_code/screen-index.json`'s
    /// `"Flow - All Flows.dc.html"` array (99 entries, verified unique), in that array's own
    /// order, PLUS `appSelectionSet` (100 entries) — FD-19 (2026-09-08) split `appSelection`'s
    /// prototype node into two states (Task 1 of the Part 2 plan 1a SDD), and `appSelectionSet`
    /// is the second state's own debug-router node so both are independently reachable.
    /// Generated 2026-09-02 from `screen-index.json`; regenerate this list by hand if the
    /// handoff's screen-index.json ever changes its id set or count; nothing here re-parses
    /// the JSON at build or run time.
    /// 2026-10-11 (fidelity program Wave 2, gap D3): `startingScheduleIntake`, screen 37, sits
    /// before `startingSchedule`, its reveal. It is not in `screen-index.json`.
    enum ScreenNode: String, CaseIterable {
        case splash, gateScreenTime, manifesto, thesis, problem, tagline, howItWorks, fork,
             pathConcrete, theDeal, auditIntro, auditPlatforms, auditRatings, auditCommitments,
             auditNoted, signIn, permissions, permissionsNotifications, permissionsHealth,
             permissionsDone, permissionsDenied, appSelection, appSelectionSet, amountFuture, linkChoose,
             linkChecking, linkConsent, linkComplete, fitGoal, fitTarget, amountCause,
             charityPicker, paywall, startingScheduleIntake, startingSchedule, celebration, homeFailure, obOutstanding,
             obDayTen, homeActive, homeSoon, homeReclaimed, obPending, obVerified, homeIdle,
             homeEmpty, homeUnreadable, homeUpcoming, sessionSetup, commitPaths, commitReview,
             sessionSetupDark, sessionActive, shield, shieldConfirm, shieldEnded, commitUnlock,
             exitPending, exitConfirm, sessionComplete, fitnessExit, conseqActive,
             conseqCompleted, conseqExpired, conseqConfirm, obLapsed, obDebtSettle, fulfill,
             ledger, schedNormal, schedEmpty, schedPerm, schedUnread, clarNormal, clarEmpty,
             clarUnread, commNormal, commQuiet, clarHabits, habQuizValues, habQuizWeighs,
             habQuizPace, habProposal, habView, habAdd, habCustom, clarHabitsUnset,
             habQuizUnanswered, habNone, habAll, habEmpty, habUnreadable, habViewLight,
             habBind, habViewBound, clarHabitsBound, homeActiveBound, habHold, habHoldClear,
             habLifted, profile, setLinked, setPresets, setHistory, setData, setDelete
    }

    /// What a resolved node id renders as. Pure — no SwiftUI dependency — so it is pinnable
    /// without instantiating a view, per house test convention (mirrors Task 3's `Metrics`
    /// namespaces on the primitives).
    enum Resolution: Equatable {
        /// Task 6: `homeIdle` rebuilt for real from `Tithe/Components/Redesign/` primitives —
        /// see `Tithe/Screens/Redesign/HomeIdleScreen.swift`.
        case homeIdle
        /// Phase 1 (Cold Start): the app's SHIPPED `SplashView` (`Tithe/Screens/SplashView.swift`),
        /// already wired into the real launch sequence in `TitheApp.swift`. Routing here does
        /// NOT touch that call site or any launch-sequencing logic — it only reuses the same
        /// pure, side-effect-free view from a second, debug-only call site. See the Phase 1
        /// report for the boundary trace.
        case splash
        /// Phase 1 (Cold Start): `Tithe/Screens/Redesign/GateScreenTimeScreen.swift` — the
        /// Screen Time re-authorization screen. CORRECTED 2026-09-29 (step 2, Task 7, D3): it is
        /// the content of `TitheApp`'s full-screen re-authorization cover, which presents on
        /// `ScreenTimeGate.showsFullScreenGate` (never granted, revoked mid-session, or a revoked
        /// membership); every other off-state is H1 on Home, the redesign's `.shieldFailure`
        /// (`RedesignHomeScreen`, node `homeFailure`), not `HomeRepairHero`.
        case gateScreenTime
        /// Phase 2 (Onboarding statement beats) — the 8 screens this phase built, all
        /// router-only: `Tithe/Screens/Redesign/{Manifesto,Thesis,Problem,Tagline,HowItWorks,
        /// Fork,PathConcrete,TheDeal}Screen.swift`. See each screen file's own header note for
        /// the boundary trace (identical reasoning to `gateScreenTime`'s above, not repeated per
        /// case).
        case manifesto, thesis, problem, tagline, howItWorks, fork, pathConcrete, theDeal
        /// Phase 2 batch 2 (Onboarding audit screens) — the 5 screens this batch built, all
        /// router-only: `Tithe/Screens/Redesign/Audit{Intro,Platforms,Ratings,Commitments,
        /// Noted}Screen.swift`. Same boundary trace as the batch 1 cases above, not repeated.
        case auditIntro, auditPlatforms, auditRatings, auditCommitments, auditNoted
        /// Phase 2 batch 3 (Onboarding final screens) — the 3 screens this batch built, all
        /// router-only: `Tithe/Screens/Redesign/{SignIn,Permissions,AppSelection}Screen.swift`.
        /// See each file's own header note for its boundary trace — `signIn`/`permissions` are
        /// bespoke "own screens" (no shared shell, exempt from the spine progress bar);
        /// `appSelection` uses the shared shell and IS on the spine (index 15, the last step).
        /// FD-19 (2026-09-08): `appSelectionSet` renders the SAME `AppSelectionScreen` in its
        /// second state (`.set`) — same shared shell, same spine index 15 — not a new screen
        /// file, so it is grouped here rather than getting its own case block.
        /// Plan 1b (2026-09-09): `permissionsNotifications`/`permissionsHealth`/`permissionsDone`/
        /// `permissionsDenied` render the SAME `PermissionsScreen`, now a pure view over
        /// `PermissionsScreenState` — one node per state the screen can show, same reasoning as
        /// `appSelectionSet` above, same bespoke/no-spine class as `permissions`.
        case signIn, permissions, permissionsNotifications, permissionsHealth, permissionsDone,
             permissionsDenied, appSelection, appSelectionSet
        /// Phase 3 (the three branches) — the 9 screens this batch built, all router-only:
        /// `Tithe/Screens/Redesign/{AmountFuture,LinkChoose,LinkChecking,LinkConsent,
        /// LinkComplete,FitGoal,FitTarget,AmountCause,CharityPicker}Screen.swift`. See each
        /// file's own header note for its boundary trace — `linkConsent` is a bespoke "own
        /// screen" (no shared shell, exempt from the spine progress bar, same status as
        /// `signIn`/`permissions`/`manifesto`); the other 8 use the shared shell with
        /// `index: nil` (no progress bar — none of these 9 node ids are on `ONBOARD_SPINE`,
        /// confirmed by reading the array, not assumed).
        case amountFuture, linkChoose, linkChecking, linkConsent, linkComplete,
             fitGoal, fitTarget, amountCause, charityPicker
        /// Phase 4 (Convergence) — the 3 screens this batch built, all router-only:
        /// `Tithe/Screens/Redesign/{Paywall,StartingSchedule,Celebration}Screen.swift`. Every
        /// path arrives here: `paywall` → `startingSchedule` → `celebration` → `homeIdle`. Same
        /// boundary-trace status as every prior phase's cases above — see each screen file's
        /// own header note. None of the 3 are on `ONBOARD_SPINE` (confirmed by reading the
        /// array, not assumed — same check Phase 3's own comment already ran for its 9 nodes).
        case paywall, startingSchedule, celebration
        /// Fidelity program Wave 2 (gap D3): screen 37, the intake the live flow shows before
        /// `startingSchedule`'s reveal. See `DebugLiveIntakeNode` at the foot of this file.
        case startingScheduleIntake
        /// Phase 5 (Home, 11 states) — `_claude_code/screens/05-home.md`. The
        /// remaining ten node ids of the eleven; `homeIdle` was already a
        /// case above (Phase 0 Task 6). Seven render from `RedesignHomeScreen`
        /// (`Tithe Tabs.dc.html`'s standard variant, one shared switch on
        /// `RedesignHomeState`): `homeFailure`, `obOutstanding`, `obDayTen`
        /// (`.idle` + `fitnessStanding: .alert`), `homeActive`, `obVerified`,
        /// `homeEmpty`, `homeUnreadable`. Three are bespoke "own screens"
        /// per each file's own header note: `homeSoon`/`homeReclaimed`
        /// (`HomeCommitFlowScreens.swift`, the Commit-Flow variant `homeIdle`
        /// already established) and `obPending` (`ObPendingScreen.swift`,
        /// the Commit-Flow "isMoved" variant).
        case homeFailure, obOutstanding, obDayTen, homeActive, homeSoon,
             homeReclaimed, obPending, obVerified, homeEmpty, homeUnreadable
        /// Step 2, Task 11 (her H8 ruling: "This state needs a debug route before it can be
        /// captured."). H8 Upcoming, `RedesignHomeState.upcomingRelevant` with a fixture slot; not
        /// one of `screen-index.json`'s ids, a capture route like `fulfill`.
        case homeUpcoming
        /// Phase 6 (Session loop, 17 screens) —
        /// `_claude_code/screens/06-session-loop.md`. Router-only, exactly
        /// like every phase above; see each screen file's own header for its
        /// boundary trace and its reported spec/markup divergences.
        ///
        /// Two node-id pairs resolve to ONE view driven by state, per
        /// `06-SCREEN-INDEX.md`'s "Cross-section variants" rule:
        ///   - `sessionSetup` / `sessionSetupDark` -> `SessionSetupScreen`
        ///     (`Variant.hostedInCommitFlow` / `.standalone`)
        ///   - `sessionActive` / `shield` -> `ShieldScreen`. NOT a decision
        ///     made here: `Tithe Prototype.dc.html:517-518` maps BOTH node ids
        ///     to `Tithe Commit Flow` with `commitScreen: 'shield'`, and the
        ///     two reference PNGs are the same picture. The spec's separate
        ///     `sessionActive` description is a reported divergence, resolved
        ///     in favour of the markup per `07-DECISIONS.md` §1.
        /// A third pair — `conseqActive` / `conseqExpired` — shares
        /// `ConsequenceCarriedScreen` for the same reason.
        case sessionSetup, commitPaths, commitReview, sessionSetupDark,
             sessionActive, shield, shieldConfirm, shieldEnded, commitUnlock,
             exitPending, exitConfirm, sessionComplete, fitnessExit,
             conseqActive, conseqCompleted, conseqExpired, conseqConfirm
        /// Phase 7 (Obligation, 4 screens) —
        /// `_claude_code/screens/07-obligation.md`. Router-only, same boundary
        /// as every phase above; see `ObligationScreens.swift`'s own header
        /// for the trace and for this phase's reported divergences (chiefly
        /// `obDebtSettle`'s gutter, which is the shell default 34 and not the
        /// section prose's 24 — the shipped reference agrees with the markup).
        ///
        /// KNOWN DOC DEFECT, reported not acted on: `06-SCREEN-INDEX.md`'s
        /// Phase 7 table lists `obLapsed`, `setData`, `setDelete`. The last
        /// two are Settings rows pasted into the wrong section — the sheet
        /// (`Flow - Obligation.dc.html:56-87`), `screen-index.json`,
        /// `07-obligation.md` and the four shipped reference PNGs all agree
        /// the section is `obLapsed`, `obDebtSettle`, `fulfill`, `ledger`.
        /// `setData`/`setDelete` stay `.notYetRebuilt` (Phase 10).
        case obLapsed, obDebtSettle, fulfill, ledger

        /// Phase 8 (`_claude_code/screens/08-other-tabs.md`): the nine
        /// Schedule / Clarity / Community nodes the index places in this
        /// section. `profile` is described in the same section's prose but
        /// `06-SCREEN-INDEX.md` and `screen-index.json` both place it in
        /// Phase 10 (the Settings sheet), so it is deliberately NOT here.
        case schedNormal, schedEmpty, schedPerm, schedUnread
        case clarNormal, clarEmpty, clarUnread
        case commNormal, commQuiet

        /// Phase 9a (`_claude_code/screens/09-worthy-habits.md`, whose full
        /// per-screen spec is the drop's own `WORTHY_HABITS.md`): the first
        /// eleven of the section's twenty-two nodes. `clarHabits` /
        /// `clarHabitsUnset` are the CLARITY surface scrolled to the Worthy
        /// Habits card (`Tithe Prototype.dc.html:1309-1310`), so they resolve
        /// to `RedesignClarityScreen` with a focus, not to a habits screen.
        /// The other nine are `Tithe Habits.dc.html`'s own single component
        /// under nine `screen`/`marked`/`selection` prop combinations
        /// (`Tithe Prototype.dc.html:799-806`).
        ///
        /// `habAll` renders the SAME view as `habView`/`habNone` with
        /// `marked: .all`; Phase 9b adds it and the ten remaining nodes below,
        /// none of which is a new screen — every one is a PROP on a view that
        /// already existed (`marked`, `mode`, `bound`, `habitsState`,
        /// `habitsBound`), which is what `09-worthy-habits.md` files them as.
        case clarHabits, clarHabitsUnset
        case habQuizValues, habQuizWeighs, habQuizPace, habQuizUnanswered
        case habProposal, habView, habNone, habAdd, habCustom
        // --- Phase 9b ---
        case habAll, habEmpty, habUnreadable, habViewLight
        case habBind, habViewBound, clarHabitsBound, homeActiveBound
        case habHold, habHoldClear, habLifted

        /// Phase 10 (`_claude_code/screens/10-settings.md`), the program's last
        /// section. `profile` is the Settings TAB ROOT and renders from
        /// `Tithe Tabs.dc.html:707-780` (see `ProfileScreen.swift`); the five
        /// sub-screens are shared-shell nodes from
        /// `Tithe Prototype.dc.html:1484-1538`. Four of those five are ONE
        /// view under a case (`SettingsRecordScreen`) because the markup makes
        /// them one — same gutter, same gap, same `rows` block, different
        /// content. `setDelete` is the exception and has its own view.
        case profile
        case setLinked, setPresets
        /// Second dispatch. `setDelete` is the one node in the section that is
        /// not a record screen — `Tithe Prototype.dc.html:764` derives it as a
        /// STATEMENT screen because it carries no block — so it has its own
        /// view, `SettingsDeleteScreen`.
        case setHistory, setData, setDelete
        /// Every other node id — and any string that is not a recognized node id at all: an
        /// honest labeled placeholder, never a blank screen. `nodeId` carries through the raw
        /// argument verbatim, so an unrecognized string is still labeled with what was
        /// actually asked for rather than silently substituting something else.
        case notYetRebuilt(nodeId: String)
    }

    /// Resolves a raw `-titheScreen` argument. Never returns nil: an unrecognized string still
    /// resolves to `.notYetRebuilt`, which is the whole point — the router must never produce
    /// a blank screen, so "not mapped" and "not a real node id at all" are the SAME outcome.
    static func resolve(_ rawNodeId: String) -> Resolution {
        guard let node = ScreenNode(rawValue: rawNodeId) else {
            return .notYetRebuilt(nodeId: rawNodeId)
        }
        switch node {
        case .homeIdle:
            return .homeIdle
        case .splash:
            return .splash
        case .gateScreenTime:
            return .gateScreenTime
        case .manifesto:
            return .manifesto
        case .thesis:
            return .thesis
        case .problem:
            return .problem
        case .tagline:
            return .tagline
        case .howItWorks:
            return .howItWorks
        case .fork:
            return .fork
        case .pathConcrete:
            return .pathConcrete
        case .theDeal:
            return .theDeal
        case .auditIntro:
            return .auditIntro
        case .auditPlatforms:
            return .auditPlatforms
        case .auditRatings:
            return .auditRatings
        case .auditCommitments:
            return .auditCommitments
        case .auditNoted:
            return .auditNoted
        case .signIn:
            return .signIn
        case .permissions:
            return .permissions
        case .permissionsNotifications:
            return .permissionsNotifications
        case .permissionsHealth:
            return .permissionsHealth
        case .permissionsDone:
            return .permissionsDone
        case .permissionsDenied:
            return .permissionsDenied
        case .appSelection:
            return .appSelection
        case .appSelectionSet:
            return .appSelectionSet
        case .amountFuture:
            return .amountFuture
        case .linkChoose:
            return .linkChoose
        case .linkChecking:
            return .linkChecking
        case .linkConsent:
            return .linkConsent
        case .linkComplete:
            return .linkComplete
        case .fitGoal:
            return .fitGoal
        case .fitTarget:
            return .fitTarget
        case .amountCause:
            return .amountCause
        case .charityPicker:
            return .charityPicker
        case .paywall:
            return .paywall
        case .startingScheduleIntake:
            return .startingScheduleIntake
        case .startingSchedule:
            return .startingSchedule
        case .celebration:
            return .celebration
        case .homeFailure:
            return .homeFailure
        case .obOutstanding:
            return .obOutstanding
        case .obDayTen:
            return .obDayTen
        case .homeActive:
            return .homeActive
        case .homeSoon:
            return .homeSoon
        case .homeReclaimed:
            return .homeReclaimed
        case .obPending:
            return .obPending
        case .obVerified:
            return .obVerified
        case .homeEmpty:
            return .homeEmpty
        case .homeUnreadable:
            return .homeUnreadable
        case .homeUpcoming:
            return .homeUpcoming
        case .sessionSetup:
            return .sessionSetup
        case .sessionSetupDark:
            return .sessionSetupDark
        case .commitPaths:
            return .commitPaths
        case .commitReview:
            return .commitReview
        case .sessionActive:
            return .sessionActive
        case .shield:
            return .shield
        case .shieldConfirm:
            return .shieldConfirm
        case .shieldEnded:
            return .shieldEnded
        case .commitUnlock:
            return .commitUnlock
        case .exitPending:
            return .exitPending
        case .exitConfirm:
            return .exitConfirm
        case .sessionComplete:
            return .sessionComplete
        case .fitnessExit:
            return .fitnessExit
        case .conseqActive:
            return .conseqActive
        case .conseqCompleted:
            return .conseqCompleted
        case .conseqExpired:
            return .conseqExpired
        case .conseqConfirm:
            return .conseqConfirm
        case .obLapsed:
            return .obLapsed
        case .obDebtSettle:
            return .obDebtSettle
        case .fulfill:
            return .fulfill
        case .ledger:
            return .ledger
        case .schedNormal:
            return .schedNormal
        case .schedEmpty:
            return .schedEmpty
        case .schedPerm:
            return .schedPerm
        case .schedUnread:
            return .schedUnread
        case .clarNormal:
            return .clarNormal
        case .clarEmpty:
            return .clarEmpty
        case .clarUnread:
            return .clarUnread
        case .commNormal:
            return .commNormal
        case .commQuiet:
            return .commQuiet
        case .clarHabits:
            return .clarHabits
        case .clarHabitsUnset:
            return .clarHabitsUnset
        case .habQuizValues:
            return .habQuizValues
        case .habQuizWeighs:
            return .habQuizWeighs
        case .habQuizPace:
            return .habQuizPace
        case .habQuizUnanswered:
            return .habQuizUnanswered
        case .habProposal:
            return .habProposal
        case .habView:
            return .habView
        case .habNone:
            return .habNone
        case .habAdd:
            return .habAdd
        case .habCustom:
            return .habCustom
        case .habAll:
            return .habAll
        case .habEmpty:
            return .habEmpty
        case .habUnreadable:
            return .habUnreadable
        case .habViewLight:
            return .habViewLight
        case .habBind:
            return .habBind
        case .habViewBound:
            return .habViewBound
        case .clarHabitsBound:
            return .clarHabitsBound
        case .homeActiveBound:
            return .homeActiveBound
        case .habHold:
            return .habHold
        case .habHoldClear:
            return .habHoldClear
        case .habLifted:
            return .habLifted
        case .profile:
            return .profile
        case .setLinked:
            return .setLinked
        case .setPresets:
            return .setPresets
        case .setHistory:
            return .setHistory
        case .setData:
            return .setData
        case .setDelete:
            return .setDelete
        }
    }

    var body: some View {
        switch Self.resolve(node) {
        case .homeIdle:
            // Explicit fixture pass-through (rather than relying on
            // `HomeIdleScreen`'s own defaults) so the calibration capture is
            // provably driven by `ScreenFixtures`, not by coincidentally
            // matching literals — see `HomeIdleScreen`'s own doc comment.
            //
            // Step 2, Task 12: H11 as her v2 draws it. The record card carries P-108
            // (`recordComparisonLabel`); "Where it redirects" is read from fixture records through
            // the live mapping (`-titheSeedHomeNoRedirects` draws it absent); the insight line and
            // the Upcoming slot are the picture's. `-titheSeedHomeDebtDays <d>` draws H11 carried.
            let args = ProcessInfo.processInfo.arguments
            // The board's carried frame draws the card alone under the pill (no record, no module),
            // so the carried capture passes none; live, they follow the card when they exist.
            let carried = ScreenFixtures.homeIdleCarried(arguments: args)
            let full = carried == nil
            HomeIdleScreen(
                dateLabel: ScreenFixtures.dateLabel,
                reclaimedValueLabel: full ? ScreenFixtures.reclaimedThisMonth.label : "",
                comparisonLabel: ScreenFixtures.recordComparisonLabel,
                // Fix plan A Task 2, fix round 1 (ruling R-AB): `-titheSeedHomeNotice` gives the
                // obligation caption a capture on this route. Absent by default.
                notice: HomeSeed.notice(arguments: args) ?? "",
                carriedProgressLabel: carried?.carriedProgressLabel ?? "",
                carriedDeliveredLabel: carried?.carriedDeliveredLabel ?? "",
                carriedProgressFraction: carried?.carriedProgressFraction ?? 0,
                carriedDaysRemainingLabel: carried?.carriedDaysRemainingLabel ?? "",
                carriedEyebrowLabel: carried?.carriedEyebrowLabel ?? "",
                redirectCells: full && !HomeSeed.noRedirects(arguments: args) ? ScreenFixtures.homeRedirectCells() : [],
                insightLine: full ? ScreenFixtures.homeInsightLine : "",
                upcomingTitle: full ? ScreenFixtures.homeUpcomingTitle : ""
            )
            // Capture aid, DEBUG only (fix round 1: kept off the Release screen's parameters).
            // `-titheSeedHomeScrolledToEnd` opens the column at its end so the modules below the
            // fold can be photographed; absent, the default anchor (the top).
            .defaultScrollAnchor(HomeSeed.scrolledToEnd(arguments: args) ? .bottom : nil)
        case .splash:
            SplashView()
        case .gateScreenTime:
            GateScreenTimeScreen()
        case .manifesto:
            // Opening plan T4 capture seed: `-titheSeedOpeningBeat N` (1-based) opens the opening at beat N.
            ManifestoScreen(initialBeat: (ProcessInfo.processInfo.arguments.value(after: "-titheSeedOpeningBeat")
                .flatMap(Int.init) ?? 1) - 1)
        case .thesis:
            ThesisScreen()
        case .problem:
            ProblemScreen()
        case .tagline:
            TaglineScreen()
        case .howItWorks:
            HowItWorksScreen()
        case .fork:
            ForkScreen(initialSelection: ScreenFixtures.redesignPath)
        case .pathConcrete:
            PathConcreteScreen(path: ScreenFixtures.redesignPath)
        case .theDeal:
            TheDealScreen(path: ScreenFixtures.redesignPath)
        case .auditIntro:
            AuditIntroScreen()
        case .auditPlatforms:
            AuditPlatformsScreen(initialSelection: ScreenFixtures.auditPlatformSelection)
        case .auditRatings:
            AuditRatingsScreen()
        case .auditCommitments:
            AuditCommitmentsScreen(initialSelection: Set(ScreenFixtures.auditCommitmentSelection.map(\.label)))
        case .auditNoted:
            AuditNotedScreen(commitments: ScreenFixtures.auditCommitmentSelection)
        case .signIn:
            // Hunt #6 (2026-09-20). `-titheSeedSignInError` / `-titheSeedSignInWorking` render the
            // panel's Noticed/Working states directly for a capture — never by driving Apple
            // sign-in, which this fixture route does not touch. Absent by default, so the
            // threshold/panel-normal capture is unchanged.
            SignInScreen(
                errorLine: ScreenFixtures.signInErrorLine(arguments: ProcessInfo.processInfo.arguments),
                isWorking: ScreenFixtures.signInIsWorking(arguments: ProcessInfo.processInfo.arguments)
            )
        case .permissions:
            PermissionsScreen(state: .init(step: .screenTime))
        case .permissionsNotifications:
            PermissionsScreen(state: .init(step: .notifications))
        case .permissionsHealth:
            PermissionsScreen(state: .init(step: .health))
        case .permissionsDone:
            PermissionsScreen(state: .init(step: .done, checklist: ScreenFixtures.permissionsChecklistAllGranted))
        case .permissionsDenied:
            PermissionsScreen(state: .init(step: .screenTime, deniedLine: ScreenFixtures.permissionsDeniedLine))
        case .appSelection:
            AppSelectionScreen(state: .choose)
        case .appSelectionSet:
            AppSelectionScreen(state: .set(apps: ScreenFixtures.appSelectionSetApps, categories: ScreenFixtures.appSelectionSetCategories))
        case .amountFuture:
            AmountFutureScreen(initialValue: ScreenFixtures.redesignAmountInitialValue)
        case .linkChoose:
            LinkChooseScreen(initialSelection: ScreenFixtures.linkChooseDestination)
        case .linkChecking:
            // D13 capture aid (UX audit fix wave 1, 2026-09-20): `-titheSeedLinkChecking
            // requesting` renders the in-flight state directly, no bridge — same shape as
            // `-titheSeedPaywallStore` above. Absent, both default `true`, so today's
            // `linkChecking` reference capture is unaffected.
            LinkCheckingScreen(
                // CORRECTED 2026-09-20 (fix round 1, reviewer, U-10). This tied `isPrimaryEnabled`
                // to the same flag as `isWorking` below, which is the exact call-site bug the
                // reviewer's recapture caught in production (`RedesignLinkFlow.swift`'s own dated
                // correction, same day): `enabled: false` overrides `isWorking`'s full-strength
                // fill. `true`, matching the corrected production wiring exactly.
                isPrimaryEnabled: true,
                showsLater: ProcessInfo.processInfo.arguments.value(after: "-titheSeedLinkChecking") != "requesting",
                // U-10 capture aid (UX audit group 3, PROPOSAL). Same flag, same shape.
                isWorking: ProcessInfo.processInfo.arguments.value(after: "-titheSeedLinkChecking") == "requesting"
            )
        case .linkConsent:
            LinkConsentScreen()
        case .linkComplete:
            LinkCompleteScreen()
        case .fitGoal:
            FitGoalScreen(initialSelection: ScreenFixtures.redesignFitnessUnit)
        case .fitTarget:
            FitTargetScreen(initialValue: Double(ScreenFixtures.fitnessStepTarget),
                            unit: ScreenFixtures.redesignFitnessUnit)
        case .amountCause:
            AmountCauseScreen(initialValue: ScreenFixtures.redesignAmountInitialValue)
        case .charityPicker:
            // Plan 2, Task 4 (G15, ruling B5). Fixture route renders the spec's five names
            // (`RedesignCause.allCases.map(\.row)`), matching `RedesignCause.row`'s own mapping,
            // so this reference capture is unchanged by the row-model switch.
            CharityPickerScreen(rows: RedesignCause.allCases.map(\.row), initialSelection: ScreenFixtures.redesignCauseSelection?.rawValue)
        case .paywall:
            // Hunt #9 capture aid (2026-09-20), fix round 1 (ruling T3-1): `-titheSeedPaywallStore
            // unavailable|retrying` sets the screen's own store-unreachable / in-flight-retry
            // parameters directly, no bridge involved — including `isPrimaryEnabled`, which the
            // first round of this capture aid left wired to `PaywallScreen`'s own default `true`
            // and which is exactly what let "Start the trial" render at full brightness in
            // `paywall-unreachable.png`. Fix round 2: `isRestoreEnabled` too — the same gap, same
            // shape, caught by the same review (`paywall-retrying.png` showed "Restore purchases"
            // bright). Absent, `paywallStoreState` returns `(true, false, true, true)` — today's
            // shape — so this call site stays byte-identical to the reference capture.
            let paywallArgs = ProcessInfo.processInfo.arguments
            let store = ScreenFixtures.paywallStoreState(from: paywallArgs)
            PaywallScreen(
                initialSelection: ScreenFixtures.redesignPlanSelection,
                isPrimaryEnabled: store.isPrimaryEnabled,
                isRestoreEnabled: store.isRestoreEnabled,
                productsAvailable: store.productsAvailable,
                isRetrying: store.isRetrying,
                // FD-130(c), landed, capture aid: `-titheSeedPaywallTrial ineligible` is a
                // no-op absent (see `ScreenFixtures`' own doc comment), so today's capture is
                // unaffected.
                isEligibleForTrial: ScreenFixtures.paywallTrialEligible(from: paywallArgs),
                // FD-129(a) capture aid: `-titheSeedPaywallStore annualOnly|monthlyOnly` drives
                // this directly; absent, `RedesignPlan.allCases`, so today's capture is unaffected.
                visiblePlans: store.visiblePlans,
                // U-10 capture aid: `-titheSeedPaywallPurchasing`. Absent, false, so today's
                // capture is unaffected.
                isPurchasing: ScreenFixtures.paywallPurchasing(from: paywallArgs)
            )
        case .startingScheduleIntake:
            DebugLiveIntakeNode()
        case .startingSchedule:
            StartingScheduleScreen()
        case .celebration:
            CelebrationScreen(startHour: ScreenFixtures.redesignStartHour)
        case .homeFailure:
            RedesignHomeScreen(
                state: .shieldFailure,
                content: ScreenFixtures.homeContent(for: .shieldFailure),
                dateLabel: ScreenFixtures.homeStandardDateLabel
            )
        case .obOutstanding:
            // Step 2, Task 8: `-titheSeedNoRecentSession` draws H2 past her 120 s (the record is
            // the hero), `-titheSeedHomeNotice` the notice module. The U-12 line is back on the H2
            // card (founder, T addendum 40): the fixture's six days, or `-titheWindowLabel` to pick.
            RedesignHomeScreen(
                state: .actionOutstanding,
                content: ScreenFixtures.homeContent(for: .actionOutstanding,
                                                    windowLabel: ScreenFixtures.windowLabelOverride() ?? ScreenFixtures.outstandingWindowLabel,
                                                    recentSession: ScreenFixtures.recentSession()),
                dateLabel: ScreenFixtures.homeStandardDateLabel,
                notice: HomeSeed.notice(arguments: ProcessInfo.processInfo.arguments) ?? ""
            )
        case .obDayTen:
            RedesignHomeScreen(
                state: .idle,
                content: ScreenFixtures.homeContent(for: .idle),
                fitnessStanding: .alert,
                dateLabel: ScreenFixtures.homeStandardDateLabel
            )
        case .homeActive:
            RedesignHomeScreen(
                state: .sessionActive,
                content: ScreenFixtures.homeContent(for: .sessionActive),
                dateLabel: ScreenFixtures.homeStandardDateLabel
            )
        case .homeSoon:
            HomeSoonScreen(
                dateLabel: ScreenFixtures.dateLabel,
                heroLine: ScreenFixtures.homeSoonHeroLine,
                subLine: ScreenFixtures.homeSoonSubLine,
                reclaimedValueLabel: ScreenFixtures.reclaimedThisMonth.label,
                // Step 2, Task 9: P-108 on the record card.
                comparisonLabel: ScreenFixtures.recordComparisonLabel,
                // Fix round 2 (ruling R-AD): `-titheSeedHomeNotice` gives the caption a capture
                // on this route too. Absent by default, so `homeSoon` does not move.
                notice: HomeSeed.notice(arguments: ProcessInfo.processInfo.arguments) ?? ""
            )
        case .homeReclaimed:
            HomeReclaimedScreen(
                dateLabel: ScreenFixtures.dateLabel,
                heroLine: ScreenFixtures.homeReclaimedHeroLine,
                subLine: ScreenFixtures.homeReclaimedSubLine,
                reclaimedValueLabel: ScreenFixtures.homeReclaimedMonthLabel,
                // Step 2, Task 9: P-108 on the record card; the widget is removed (her H5 ruling).
                comparisonLabel: ScreenFixtures.recordComparisonLabel,
                notice: HomeSeed.notice(arguments: ProcessInfo.processInfo.arguments) ?? ""
            )
        case .obPending:
            ObPendingScreen(
                figureLabel: ScreenFixtures.obPendingFigureLabel,
                headline: ScreenFixtures.obPendingHeadline,
                attestedValue: ScreenFixtures.obPendingAttestedValue,
                dateLabel: ScreenFixtures.homeStandardDateLabel,
                notice: HomeSeed.notice(arguments: ProcessInfo.processInfo.arguments) ?? ""
            )
        case .obVerified:
            RedesignHomeScreen(
                state: .transferSettled,
                content: ScreenFixtures.homeContent(for: .transferSettled),
                dateLabel: ScreenFixtures.homeStandardDateLabel,
                // Step 2, Task 10 (D4): `-titheSeedHomeAttested` draws the attested form.
                settledIsAttested: HomeSeed.attested(arguments: ProcessInfo.processInfo.arguments)
            )
        case .homeEmpty:
            RedesignHomeScreen(
                state: .empty,
                content: ScreenFixtures.homeContent(for: .empty),
                dateLabel: ScreenFixtures.homeStandardDateLabel
            )
        case .homeUnreadable:
            RedesignHomeScreen(
                state: .unreadable,
                content: ScreenFixtures.homeContent(for: .unreadable),
                dateLabel: ScreenFixtures.homeStandardDateLabel
            )
        case .homeUpcoming:
            RedesignHomeScreen(
                state: .upcomingRelevant,
                content: ScreenFixtures.homeContent(for: .upcomingRelevant),
                dateLabel: ScreenFixtures.homeStandardDateLabel
            )

        // MARK: Phase 6 — session loop
        case .sessionSetup:
            SessionSetupScreen(variant: .hostedInCommitFlow,
                               amountLabel: ScreenFixtures.futureAmountLabel)
        case .sessionSetupDark:
            SessionSetupScreen(variant: .standalone,
                               amountLabel: ScreenFixtures.futureAmountLabel)
        case .commitPaths:
            CommitPathsScreen(selected: ScreenFixtures.redesignPath, destinations: ScreenFixtures.commitPathsDestinations)
        case .commitReview:
            CommitReviewScreen(cells: ScreenFixtures.commitReviewCells, headline: ScreenFixtures.commitReviewHeadline)
        case .sessionActive, .shield:
            ShieldScreen(
                sessionName: ScreenFixtures.shieldSessionName,
                timeLeft: ScreenFixtures.shieldClockLabel,
                shieldedLabel: ScreenFixtures.shieldShieldedLabel,
                stake: ScreenFixtures.shieldStake,
                // `-titheSeedReachability offline` is U3 (S5 offline).
                isOnline: ReachabilityMonitor.debugOverride(arguments: ProcessInfo.processInfo.arguments) ?? true
            )
        case .shieldConfirm:
            ShieldConfirmScreen(consequenceLine: ScreenFixtures.shieldConfirmLine)
        case .shieldEnded:
            ShieldEndedScreen(
                value: ScreenFixtures.futureAmountLabel,
                destination: ScreenFixtures.shieldEndedDestination
            )
        case .commitUnlock:
            CommitUnlockScreen(
                reclaimedLabel: ScreenFixtures.commitUnlockReclaimedLabel,
                monthLabel: ScreenFixtures.commitUnlockMonthLabel,
                yearLabel: ScreenFixtures.commitUnlockYearLabel,
                yearHoursLabel: ScreenFixtures.commitUnlockYearHoursLabel
            )
        case .exitPending:
            ExitPendingScreen(remainingLabel: ScreenFixtures.sessionRemainingLabel)
        case .exitConfirm:
            // Step 3, Task 9 capture aid: `-titheSeedExitPath philanthropy` draws E3's
            // Philanthropy arm (P-156's line, P-126's verb). Absent, the Future arm, as before.
            let gift = ProcessInfo.processInfo.arguments.value(after: "-titheSeedExitPath") == "philanthropy"
            ExitConfirmScreen(
                amountLabel: ScreenFixtures.futureAmountLabel,
                headline: ScreenFixtures.exitConfirmHeadline(for: gift ? .philanthropy : .future),
                act: gift ? .give : .move
            )
        case .sessionComplete:
            SessionCompleteScreen(durationLabel: ScreenFixtures.sessionDurationLabel)
        case .fitnessExit:
            // Step 3, M1 / Task 12: the board's E6 figures. `-titheSeedFitnessExit discharged`
            // draws the discharged variant (every goal met, one action).
            // B2 fix round: `compoundStepsMet` / `compoundBothShort` draw a compound goal (steps and
            // minutes) through the live mapping.
            let seed = ProcessInfo.processInfo.arguments.value(after: "-titheSeedFitnessExit")
            let compound = (seed == "compoundStepsMet" || seed == "compoundBothShort")
                ? RedesignSessionLoopMapping.fitnessExitLabels(components: ScreenFixtures.fitnessCompound(stepsMet: seed == "compoundStepsMet"))
                : nil
            FitnessExitScreen(
                deliveredLine: compound?.delivered ?? (seed == "discharged" ? "" : ScreenFixtures.fitnessExitDeliveredLine),
                moveNowLine: compound?.moveNow ?? ScreenFixtures.fitnessExitMoveNowLine,
                carryLine: compound?.carry ?? ScreenFixtures.fitnessExitCarryLine,
                isDischarged: seed == "discharged"
            )
        case .conseqActive:
            // Step 3, Task 13 capture aid: `-titheSeedEarnBack single|compound` draws E7 (the earn-
            // back lock) at the board's figures, through the live mapping. U2F (2026-10-01): `none`
            // draws it with no goal readable (no components), the I4 state the real restore no
            // longer reaches since T3b P1-A (no goal keys clear out).
            if let earnBack = ProcessInfo.processInfo.arguments.value(after: "-titheSeedEarnBack") {
                // Her handoff (addendum 56): `reading` draws the restored frame before its first read
                // (P-176); `none` draws the no-goal frame with no goal on record; `timeout` draws it with a
                // goal on record (the 60 s fall-through, fix round 1).
                // P-184 (addendum 65): `readingCompound` draws the reading frame over the compound goal.
                let components = earnBack == "none" ? [] : ScreenFixtures.earnBackComponents(
                    compound: earnBack == "compound" || earnBack == "readingCompound")
                let labels = RedesignSessionLoopMapping.earnBackLabels(
                    components: components, scheduledEnd: ScreenFixtures.earnBackEnd)
                EarnBackScreen(frame: earnBack.hasPrefix("reading") ? .reading : (["none", "timeout"].contains(earnBack) ? .noGoal : .counting),
                               readingLine: RedesignSessionLoopMapping.readingLine(for: components),
                               eyebrow: ScreenFixtures.earnBackEyebrow, figure: labels.figure, figureLabel: labels.figureLabel,
                               goals: labels.goals, untilLine: labels.untilLine, endTimeLine: labels.endTimeLine)
            } else {
            // B2 fix round: `-titheSeedFitnessExit compoundBothShort` draws a compound E8 (a row per
            // goal still short).
            ConsequenceCarriedScreen(
                state: .open,
                rows: ProcessInfo.processInfo.arguments.value(after: "-titheSeedFitnessExit") == "compoundBothShort"
                    ? RedesignSessionLoopMapping.carriedRows(components: ScreenFixtures.fitnessCompound(stepsMet: false))
                    : ScreenFixtures.carriedRows
            )
            }
        case .conseqCompleted:
            // Step 3, Task 14 capture aids: `-titheSeedTerminal nofigure` draws E8b with no figure
            // on record; `-titheSeedTerminal shieldRestoreFailed` presents E9's sheet over it.
            let seed = ProcessInfo.processInfo.arguments.value(after: "-titheSeedTerminal")
            ConsequenceCompletedScreen(target: seed == "nofigure" ? nil : ScreenFixtures.fitnessStepTargetLabel)
                .titheShieldRestoreFailedSheet(isPresented: .constant(seed == "shieldRestoreFailed"), onContinue: {})
        case .conseqExpired:
            // Her E8c (addendum 56): `-titheSeedFitnessExit compoundBothShort` draws R-E8c-1's derived form.
            ConsequenceCarriedScreen(
                state: .expired,
                rows: ProcessInfo.processInfo.arguments.value(after: "-titheSeedFitnessExit") == "compoundBothShort"
                    ? RedesignSessionLoopMapping.carriedRows(components: ScreenFixtures.fitnessCompound(stepsMet: false))
                    : ScreenFixtures.carriedRows
            )
        case .conseqConfirm:
            // Pre-release fixes Task 4 (hunt #17), 2026-09-20. `-titheCauseVariant` draws the
            // PHILANTHROPY state of this same node — a completed gift — through the live resolver,
            // so the proposal capture shows what a member sees rather than a hand-posed screen.
            // No new `ScreenNode` (the id universe stays 104, `DebugScreenRouterPinTests:105`);
            // without the flag this case is byte-identical to before.
            //
            // Step 3, Tasks 10 and 11: the board's E4. `-titheCauseVariant` is E4 Philanthropy;
            // `-titheSeedConsequence gift` is E5 (a gift that did not complete);
            // `-titheSeedReachability offline` is U7 (E4 Future offline).
            if ProcessInfo.processInfo.arguments.value(after: "-titheSeedConsequence") == "gift" {
                GiftIncompleteScreen(amountLabel: ScreenFixtures.futureAmountLabel,
                                     destinationLabel: ScreenFixtures.conseqConfirmCauseDestinationLabel)
            } else {
                ConsequenceConfirmScreen(
                    amountLabel: ScreenFixtures.futureAmountLabel,
                    destinationLabel: ScreenFixtures.causeVariant ? ScreenFixtures.conseqConfirmCauseDestinationLabel
                                                                  : ScreenFixtures.conseqConfirmDestinationLabel,
                    variant: ScreenFixtures.causeVariant ? .given : .claim,
                    isOnline: ReachabilityMonitor.debugOverride(arguments: ProcessInfo.processInfo.arguments) ?? true
                )
            }

        // MARK: Phase 7 — obligation
        case .obLapsed:
            // Step 2, Task 8 (the founder's v2, `H2b Home.jpg`): H2b is the standard screen's
            // `.actionOutstanding` card with `outstandingIsLapsed`; the full-screen node is retired.
            RedesignHomeScreen(
                state: .actionOutstanding,
                content: ScreenFixtures.homeContent(for: .actionOutstanding),
                dateLabel: ScreenFixtures.homeStandardDateLabel,
                outstandingIsLapsed: true,
                notice: HomeSeed.notice(arguments: ProcessInfo.processInfo.arguments) ?? ""
            )
        case .obDebtSettle:
            // Native units on the carry card, the member's own set Tithe on
            // the give card — both fixtures, both rendered, neither routed.
            ObDebtSettleScreen(
                carryValue: ScreenFixtures.fitnessStepTargetLabel,
                giveValue: ScreenFixtures.futureAmountLabel
            )
        case .fulfill:
            // `s.linked` is false in the prototype's own default state and
            // `reference/fulfill.png` is the not-linked rendering — the
            // calibration capture exercises the state the reference shows.
            // Pre-release fixes Task 4 (hunt #20), 2026-09-20: `-titheCauseVariant` draws the same
            // node's PHILANTHROPY state through the live resolver. Without the flag every value
            // below is what `FulfillScreen`'s own defaults already drew, so this route does not
            // move (`fulfillCaptureCopy`'s non-cause arm IS `FulfillScreen.Copy`).
            // Step 3, Task 15 capture aid: `-titheSeedSheetChecking` draws the linked sheet mid-check
            // (the visible P-144 line).
            let checking = ProcessInfo.processInfo.arguments.contains("-titheSeedSheetChecking")
            FulfillScreen(
                linkState: checking ? .linked : ScreenFixtures.fulfillLinkState,
                amount: ScreenFixtures.futureAmountLabel,
                rows: checking ? FulfillScreen.Copy.rows(for: .linked, amount: ScreenFixtures.futureAmountLabel)
                               : ScreenFixtures.fulfillCaptureCopy.rows,
                attestVisible: checking ? false : ScreenFixtures.fulfillCaptureAttestVisible,
                working: checking,
                headlineOverride: ScreenFixtures.fulfillCaptureCopy.headline,
                subVisible: checking ? false : ScreenFixtures.fulfillCaptureCopy.sub != nil,
                footnoteVisible: ScreenFixtures.fulfillCaptureCopy.footnote != nil,
                footnoteOverride: ScreenFixtures.fulfillCaptureCopy.footnote,
                ctaOverride: checking ? FulfillScreen.Copy.cta : ScreenFixtures.fulfillCaptureCopy.cta,
                // U-12 capture aid: `-titheWindowLabel <sixDays|oneDay|lastDay>`. Without it this
                // node is byte-identical to before the item.
                windowLabel: ScreenFixtures.windowLabelOverride()
            )
        case .ledger:
            // Fix plan A Task 2, fix round 1 (ruling R-AB): `-titheSeedLedgerEmpty` renders the
            // empty branch (a member's first week) on this route. Without the flag the five
            // fixture rows render exactly as before, so `ledger` does not move.
            // Step 3, Task 16: `-titheSeedLedgerUnreadable` draws B7's unreadable arm.
            LedgerScreen(
                rows: HomeSeed.emptyLedger(arguments: ProcessInfo.processInfo.arguments) ? [] : RedesignLedgerRow.fixture,
                state: ProcessInfo.processInfo.arguments.contains("-titheSeedLedgerUnreadable") ? .unreadable : .rows
            )

        case .schedNormal:
            RedesignScheduleScreen(state: .normal)
        case .schedEmpty:
            RedesignScheduleScreen(state: .empty)
        case .schedPerm:
            RedesignScheduleScreen(state: .permission)
        case .schedUnread:
            RedesignScheduleScreen(state: .unreadable)

        case .clarNormal:
            RedesignClarityScreen(state: .normal)
        case .clarEmpty:
            RedesignClarityScreen(state: .empty)
        case .clarUnread:
            RedesignClarityScreen(state: .unreadable)

        case .commNormal:
            RedesignCommunityScreen(state: .normal)
        case .commQuiet:
            RedesignCommunityScreen(state: .quiet)

        // MARK: Phase 9a — Worthy Habits (11 of 22)
        case .clarHabits:
            RedesignClarityScreen(state: .normal, focus: .habits, habitsState: .chosen)
        case .clarHabitsUnset:
            RedesignClarityScreen(state: .normal, focus: .habits, habitsState: .unset)
        case .habQuizValues:
            RedesignHabitsScreen(screen: .quizValues(selection: .some))
        case .habQuizWeighs:
            RedesignHabitsScreen(screen: .quizWeighs)
        case .habQuizPace:
            RedesignHabitsScreen(screen: .quizPace)
        case .habQuizUnanswered:
            RedesignHabitsScreen(screen: .quizValues(selection: .none))
        case .habProposal:
            RedesignHabitsScreen(screen: .proposal)
        case .habView:
            RedesignHabitsScreen(screen: .habits(marked: .some))
        case .habNone:
            RedesignHabitsScreen(screen: .habits(marked: .none))
        case .habAdd:
            RedesignHabitsScreen(screen: .addLibrary)
        case .habCustom:
            RedesignHabitsScreen(screen: .custom)

        // --- Phase 9b (`Tithe Prototype.dc.html:800-806`) ---
        case .habAll:
            RedesignHabitsScreen(screen: .habits(marked: .all))
        case .habEmpty:
            RedesignHabitsScreen(screen: .empty)
        case .habUnreadable:
            RedesignHabitsScreen(screen: .unreadable)
        case .habViewLight:
            // `:801` — the ONE node that passes `mode: 'paper'`. Same screen,
            // same `marked: 'some'`, same everything else.
            RedesignHabitsScreen(screen: .habits(marked: .some), mode: .paper)
        case .habBind:
            RedesignHabitsScreen(screen: .bind)
        case .habViewBound:
            // `:803` — `bound` is TRUE on this node alone.
            RedesignHabitsScreen(screen: .habits(marked: .some), bound: true)
        case .clarHabitsBound:
            RedesignClarityScreen(state: .normal, focus: .habits, habitsState: .bound)
        case .homeActiveBound:
            // `:1315` — `{ homeState: 'active', habitsState: 'bound' }`: the
            // active card with a third cell, not a different card.
            RedesignHomeScreen(
                state: .sessionActive,
                content: ScreenFixtures.homeContent(for: .sessionActive),
                dateLabel: ScreenFixtures.homeStandardDateLabel,
                habitsBound: true
            )
        case .habHold:
            // `:802` — `habHold` is `marked: 'none'`, so five outstanding.
            RedesignHabitsScreen(screen: .hold(marked: .none))
        case .habHoldClear:
            // `:802` — `habHoldClear` is `marked: 'all'`, so zero.
            RedesignHabitsScreen(screen: .hold(marked: .all))
        case .habLifted:
            RedesignHabitsScreen(screen: .lifted)

        // MARK: Phase 10 — Settings
        case .profile:
            // `Tithe Prototype.dc.html:1299` — the node's whole state is
            // `{ fitnessStanding: 'carried' }`, which `Tithe Tabs.dc.html:1391`
            // turns into `hasBalance: true`. Passed explicitly rather than
            // relying on the view's default, so the capture exercises the state
            // the reference shows.
            RedesignProfileScreen(showsBalance: true)
        case .setLinked:
            SettingsRecordScreen(node: .setLinked)
        case .setPresets:
            SettingsRecordScreen(node: .setPresets)
        case .setHistory:
            SettingsRecordScreen(node: .setHistory)
        case .setData:
            SettingsRecordScreen(node: .setData)
        case .setDelete:
            SettingsDeleteScreen()

        case .notYetRebuilt(let nodeId):
            NotYetRebuiltPlaceholder(nodeId: nodeId)
        }
    }
}

/// The honest placeholder for every screen Phase 0 has not rebuilt: dark ground, the node id,
/// and "not yet rebuilt" in plain text. Never a blank screen — this is the whole point of
/// `05-VISUAL-VERIFICATION.md` §2's router.
private struct NotYetRebuiltPlaceholder: View {
    let nodeId: String

    var body: some View {
        ZStack {
            TitheColors.ground.ignoresSafeArea()
            VStack(spacing: 12) {
                Text(nodeId)
                    .font(TitheTypography.headlineSmall)
                    .foregroundStyle(TitheColors.creamInk)
                Text("not yet rebuilt")
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
            }
            .padding(.horizontal, 34)
        }
    }
}

/// Fidelity program Wave 2, Task 2.1 (gap D3). Screen 37 through the flow type the live
/// container's `.startingSchedule` arm renders (`RedesignOnboardingContainerView.swift:237`), so
/// this node follows that arm when 37 is rebuilt; `DebugScreenRouterPinTests` reads the type out
/// of the arm and fails if the two part. Nothing here can write a schedule: the writer and both
/// handoffs do nothing. The two environment objects are the ones the shipped intake reads when
/// "Build it" is tapped (`StartingScheduleFlowView.swift:199-201`), which the router's call site
/// does not carry. `state` is a second `OnboardingState`, so its DEBUG `init` applies again any
/// launch seed passed beside `-titheScreen`; pass none with this node.
private struct DebugLiveIntakeNode: View {
    @StateObject private var state = OnboardingState()
    @StateObject private var auditService = AuditService()

    var body: some View {
        RedesignStartingScheduleFlow(
            writer: ScheduleWriter { _ in },
            makeSignal: { AuditSignal() },
            setEarliestHour: { _ in },
            onComplete: {}
        )
        .environmentObject(state)
        .environmentObject(auditService)
    }
}

extension Array where Element == String {
    /// Reads the value following `flag` in a `ProcessInfo.arguments`-shaped array, e.g.
    /// `["-titheScreen", "homeIdle"].value(after: "-titheScreen") == "homeIdle"`. Mirrors
    /// `05-VISUAL-VERIFICATION.md` §2's `arguments.value(after:)` call site. Returns nil both
    /// when the flag is absent and when it is the last argument (no value follows it) —
    /// either way there is nothing to route on, so `TitheApp` falls through to the normal
    /// boot gates rather than routing on a missing value.
    func value(after flag: String) -> String? {
        guard let flagIndex = firstIndex(of: flag) else { return nil }
        let valueIndex = index(after: flagIndex)
        guard valueIndex < endIndex else { return nil }
        return self[valueIndex]
    }
}
#endif
