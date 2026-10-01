import Foundation

// MARK: - ScreenFixtures
//
// Redesign Phase 0 Task 4 (`_claude_code/05-VISUAL-VERIFICATION.md` §2). The fixture numbers
// the section specifies VERBATIM — the same numbers the prototypes show, so a diff between a
// simulator capture and `reference/<nodeId>.png` is a design difference, never a data
// difference:
//
//   fixed date `Thursday 28 August`, time `9:41`, `42h 18m` reclaimed this month, `$25` Tithe
//   into Future, 14 apps shielded, `2h 30m` duration, `1,500 steps` Fitness target.
//
// Entirely `#if DEBUG`: these are launch-arg-driven calibration values, never real member
// data, and must have zero release-path footprint. `DebugScreenRouter`'s Phase 0 placeholders
// consume `dateLabel`/`timeLabel` today; screens rebuilt from Task 6 onward read the rest of
// this file when driven by `-titheScreen`.
#if DEBUG
enum ScreenFixtures {

    /// "Thursday 28 August" — the fixed date every fixture-driven screen shows, in the live header's
    /// `EEEE d MMMM` shape (`RedesignHomeMapping.dateLabel`). A pin in `DebugScreenRouterPinTests`
    /// derives it from a fixed date through that same formatter, so the two cannot drift.
    static let dateLabel = "Thursday 28 August"

    /// "9:41" — the in-screen clock reads this; the runbook additionally sets the simulator's
    /// OWN status bar to match via `simctl status_bar override`, so the status bar is never
    /// the thing a pixel diff reports.
    static let timeLabel = "9:41"

    /// 42h 18m reclaimed this month.
    static let reclaimedThisMonth = HoursMinutes(hours: 42, minutes: 18)

    /// "+8h 12m from July" — `homeIdle`'s month-over-month comparison line
    /// (`Tithe Commit Flow.dc.html:84`, a literal string in the source, not
    /// itself computed from another fixture). Added Task 6.
    static let reclaimedComparisonLabel = "+8h 12m from July"
    /// Step 2, Task 8 (P-108, "%@ in %@"): the record card's comparison line as her v2 draws it
    /// ("38h 02m in August" under "Saturday 26 September"), in the app's duration idiom ("2m", her
    /// durations rule). Task 12, fix round 1 (controller ruling): the board's month, "August", so
    /// the pictures compare; it was "July", read against this table's own August date.
    static let recordComparisonLabel = "38h 2m in August"

    /// $25 Tithe into Future.
    static let futureAmount = Decimal(25)
    static let futureAmountLabel = "$25"

    /// `amountFuture`/`amountCause`'s initial slider position — `futureAmount`
    /// above put through those screens' own [10, 200] clamp. It lived in the
    /// two screens' property defaults until the Release-compile boundary work
    /// (integration plan Part 1, Task 1) moved every fixture read out of
    /// `Tithe/Screens/Redesign/`; the expression is carried here byte for
    /// byte, so the captured pixel is unchanged.
    static let redesignAmountInitialValue = RedesignAmountPolicy.clamped(
        Double(truncating: futureAmount as NSNumber), min: 10, max: 200)

    /// 14 apps shielded.
    static let shieldedAppCount = 14

    /// 2h 30m session / consequence duration.
    static let sessionDuration = HoursMinutes(hours: 2, minutes: 30)

    /// 1,500 steps Fitness target.
    static let fitnessStepTarget = 1_500
    static let fitnessStepTargetLabel = "1,500 steps"

    /// The `fork`-chosen path, for `pathConcrete`/`theDeal`'s own router-only calibration
    /// builds (Phase 2). Defaults to `.future`, consistent with `futureAmountLabel` ("$25") above
    /// — the same path the rest of this fixture file already assumes.
    static let redesignPath: RedesignOnboardingPath = .future

    /// Phase 2 batch 2 (audit screens) — `auditPlatforms`'s initial selection. Empty: every one
    /// of this batch's 5 reference PNGs shows an unselected/nothing-chosen state (verified by
    /// direct inspection, not assumed — see `AuditContentBlocks.swift`'s header note), unlike
    /// `redesignPath` above, whose reference DOES show a pre-selected state.
    static let auditPlatformSelection: Set<String> = []

    /// `auditCommitments`'s initial selection. Same empty-state reasoning as
    /// `auditPlatformSelection` above.
    static let auditCommitmentSelection: [AuditCommitmentOption] = []

    /// FD-19 (2026-09-08): the post-pick state's sample counts, matching the regenerated
    /// `reference/appSelectionSet.png` ("Apps 4", "Categories 1", footnote "4 selected").
    static let appSelectionSetApps = 4
    static let appSelectionSetCategories = 1

    /// Phase 3 (`_claude_code/screens/03-branches.md`) — `linkChoose`'s initial selection.
    /// Reference (`reference/linkChoose.png`) shows Savings pre-selected, verified by direct
    /// inspection (not assumed) — same "verified against the reference" discipline this file's
    /// fixtures generally follow (the FD-19 note above is the current worked example on this
    /// screen; the prior `appSelectionSelection` example this comment used to point to was
    /// removed 2026-09-08 when that fixed list was deleted).
    static let linkChooseDestination: RedesignLinkDestination? = .savings

    /// Part 2 plan 2, Task 5. The fixture linked SOURCE account for the seeded link-flow route
    /// (`-titheSeedLink checking|consent|complete`). "Chase Checking, ending 4289" matches
    /// `LinkCompleteScreen.Copy.headline`'s own hardcoded string verbatim — that screen's copy
    /// is static, never account-driven, so this fixture and the reference agree on the same
    /// account regardless.
    static let linkedSourceAccount = LinkedAccount(institutionName: "Chase", accountName: "Checking", accountMask: "4289", accountType: "checking")

    /// `fitGoal`'s initial selection / `fitTarget`'s unit — `s.unit` defaults to `'steps'`
    /// (`Tithe Prototype.dc.html`), matching `fitnessStepTargetLabel`'s own "1,500 steps"
    /// fixture above (same unit, verified consistent, not two independent guesses).
    static let redesignFitnessUnit: RedesignFitnessUnit = .steps

    /// `charityPicker`'s initial selection. "No cause is preselected" (`03-branches.md`'s own
    /// acceptance line) — `nil`, matching the reference's own nothing-chosen state.
    static let redesignCauseSelection: RedesignCause? = nil

    /// Phase 4 (`_claude_code/screens/04-convergence.md`) — `paywall`'s initial plan selection.
    /// "Annual is selected by default" (the section's own acceptance line), matching
    /// `reference/paywall.png`'s own pre-selected Annual card.
    static let redesignPlanSelection: RedesignPlan = .annual

    /// Plan 3, Task 1. The seeded paywall bridge's `.pending` message: the SHIPPED approval
    /// string (`Screen13_Paywall.swift:346`), verbatim, so a seeded pending capture shows the
    /// copy a real member reads.
    static let paywallPendingMessage = PaywallLiveBridge.Copy.pendingApproval

    /// The seeded `.failed` message. On the live route this text is StoreKit's own upstream
    /// error (`purchaseError ?? error.localizedDescription`, `Screen13_Paywall.swift:357`),
    /// never Tithe-authored; this stand-in exists only so a seeded failed capture has a message
    /// to show. DEBUG only, never member-facing.
    static let paywallFailedMessage = "The purchase did not go through."

    /// Hunt #9 capture aid (2026-09-20). The DEBUG paywall bridge resolves `refreshProducts()`
    /// with no suspension point, so tapping "Try again" through the seeded flow flips
    /// `isRetrying` true then false inside one run-loop pass — there is no frame in which a
    /// screenshot can land on it. `-titheSeedPaywallStore <ready|unavailable|retrying>` sets the
    /// `paywall` fixture route's two new `PaywallScreen` parameters directly, no bridge and no
    /// flow, exactly like every other `-titheSeed*` fixture that seeds a screen's own state.
    /// Absent, the route is unchanged (`ready`), so `paywall-ready-after.png` stays
    /// byte-identical to `paywall-ready-before.png`. An unrecognized value falls back to
    /// `ready`, the same "no crash on a bad seed" discipline `OnboardingSeed.screen(named:)`
    /// establishes.
    ///
    /// Fix round 1 (2026-09-20; ruling T3-1). `isPrimaryEnabled` is carried here too, not left to
    /// the call site: the controller's review of `paywall-unreachable.png` found "Start the
    /// trial" rendered at full brightness because the fixture route did not wire it at all
    /// (`PaywallScreen`'s own default is `true`). One expression — `productsAvailable &&
    /// !isRetrying`, the same rule `RedesignPaywallFlowModel.isPrimaryEnabled` applies once
    /// `isPrepared` — so the two can never drift apart again at this call site.
    ///
    /// Fix round 2 (2026-09-20, review finding 4). `isRestoreEnabled` carried the same way:
    /// `paywall-retrying.png` showed "Restore purchases" bright while the real flow
    /// (`RedesignPaywallFlowModel.isRestoreEnabled`) dims it during a retry — the fixture route
    /// simply never named it. `!isRetrying` alone (not `productsAvailable`), matching the model's
    /// own rule that a returning subscriber needs restore most exactly when products can't load.
    /// FD-129(a) capture aid (2026-09-20). `-titheSeedPaywallStore annualOnly|monthlyOnly` seeds
    /// the one-of-two-products defect's fixed state directly (no bridge, no StoreKit) — the same
    /// shape as `unavailable`/`retrying` above. `visiblePlans` defaults to `RedesignPlan.
    /// allCases` so the existing `ready`/`unavailable`/`retrying` captures stay byte-identical.
    static func paywallStoreState(from arguments: [String]) -> (productsAvailable: Bool, isRetrying: Bool, isPrimaryEnabled: Bool, isRestoreEnabled: Bool, visiblePlans: [RedesignPlan]) {
        let (productsAvailable, isRetrying, visiblePlans): (Bool, Bool, [RedesignPlan])
        switch arguments.value(after: "-titheSeedPaywallStore") {
        case "unavailable": (productsAvailable, isRetrying, visiblePlans) = (false, false, [])
        case "retrying": (productsAvailable, isRetrying, visiblePlans) = (false, true, [])
        case "annualOnly": (productsAvailable, isRetrying, visiblePlans) = (true, false, [.annual])
        case "monthlyOnly": (productsAvailable, isRetrying, visiblePlans) = (true, false, [.monthly])
        default: (productsAvailable, isRetrying, visiblePlans) = (true, false, RedesignPlan.allCases)
        }
        return (productsAvailable, isRetrying, productsAvailable && !isRetrying, !isRetrying, visiblePlans)
    }

    /// FD-130(c), landed, capture aid. `-titheSeedPaywallTrial ineligible` drives the `paywall`
    /// fixture route's `isEligibleForTrial` directly — no bridge, no StoreKit — same shape as
    /// `paywallStoreState` above. Absent, `true`, matching `PaywallScreen`'s own default so every
    /// existing capture is unaffected.
    static func paywallTrialEligible(from arguments: [String]) -> Bool {
        arguments.value(after: "-titheSeedPaywallTrial") != "ineligible"
    }

    /// U-10 capture aid (UX audit group 3, PROPOSAL 2026-09-20). `-titheSeedPaywallPurchasing`
    /// drives `PaywallScreen.isPurchasing` directly, same shape as the two above. Absent, `false`,
    /// matching `PaywallScreen`'s own default so every existing capture is unaffected.
    static func paywallPurchasing(from arguments: [String]) -> Bool {
        arguments.contains("-titheSeedPaywallPurchasing")
    }

    /// `celebration`'s start hour — "You start reclaiming tomorrow at 7" (`Tithe Prototype.
    /// dc.html:1284`, literal), matching this batch's own `startingSchedule` fixture rows
    /// above ("Morning routine", 7:00–8:30 AM starts at 7). `nil` would drop the sub line
    /// entirely (`CelebrationScreen`'s own no-draft-variant doc comment) — the calibration
    /// capture always exercises the drafted-schedule state, matching the reference PNG.
    static let redesignStartHour: Int? = 7

    /// An hours+minutes pair with the prototypes' literal "NNh NNm" formatting, shared by the
    /// two duration fixtures above rather than each carrying its own raw Int pair.
    struct HoursMinutes: Equatable {
        let hours: Int
        let minutes: Int

        /// "42h 18m" / "2h 30m" — matches the prototypes' formatting byte for byte.
        var label: String { "\(hours)h \(minutes)m" }
    }

    // MARK: - Phase 5 (Home, 11 states) — `_claude_code/screens/05-home.md`

    /// The EIGHT "standard" Home states (`Tithe Tabs.dc.html`'s own `isHome`
    /// block — everything except `homeIdle`/`homeSoon`/`homeReclaimed`'s
    /// Commit-Flow variant and `obPending`'s own `isMoved` variant) all
    /// capture from the PROTOTYPE's own unmodified default date, "Tuesday,
    /// Aug 11" — verified by direct inspection of `reference/homeFailure.png`,
    /// `obOutstanding.png`, `homeActive.png`, `obDayTen.png`, `obVerified.png`,
    /// `homeEmpty.png`, `homeUnreadable.png` (all seven), which do NOT show
    /// `dateLabel`'s "Thursday, Aug 28" above. A real, reported divergence
    /// from `dateLabel` above — not a duplicate constant by mistake.
    static let homeStandardDateLabel = "Tuesday 11 August"

    /// `obOutstanding` — the reclaimed-time figure shown FIRST, per
    /// `05-home.md` §2 ("The reclaimed time is still stated first").
    static let obOutstandingReclaimedLabel = "1h 13m"

    /// `homeActive` — headline and remaining-time figure
    /// (`Tithe Tabs.dc.html`'s own `activeHeadline`/`activeTime` defaults).
    ///
    /// Step 2, Task 9: P-100 in the live shape ("Protected until %@.", `CopyBank.Home
    /// .activeHeadlineFormat`), as the fixture dates took the live shape: the picture she approves
    /// shows what a member reads. It was the retired board's "Your morning is protected until 11."
    static let homeActiveHeadline = String(format: CopyBank.Home.activeHeadlineFormat, "11:00 AM")
    /// The literal value baked into `reference/homeActive.png` — measured
    /// by direct inspection, NOT `Tithe Tabs.dc.html`'s own schema default
    /// ("1h 42m"/"14 apps"); matching the reference's own capture values
    /// keeps a diff a design difference, never a data difference (same
    /// discipline every other fixture in this file already follows).
    static let homeActiveRemainingLabel = "2h 52m"
    static let homeActiveAppCount = 4
    /// `homeActiveBound` — `Tithe Tabs.dc.html:1501` derives `boundLeft` from
    /// the tab surface's own five-habit table with two marked, i.e. THREE
    /// outstanding, and `reference/homeActiveBound.png` shows "3". Read off
    /// the reference the same way the two values above were.
    static let homeActiveBoundHabitsLeft = "3"

    /// `homeSoon` — the Commit Flow variant `05-home.md` §4 names and
    /// `reference/homeSoon.png` confirms (not the non-commit "Deep Work /
    /// 12 min" rendering — both are "approved" per that section, this batch
    /// builds the one the shipped reference shows, matching `homeIdle`'s own
    /// established precedent for the same either/or framing).
    static let homeSoonHeroLine = "You start reclaiming in 20 minutes."
    static let homeSoonSubLine = "14 apps will be shielded until 22:00."

    /// `homeReclaimed` — the Commit Flow ("after") variant
    /// (`Tithe Commit Flow.dc.html`'s own `s === 'after'` branch,
    /// `reference/homeReclaimed.png` confirms): the hero line and the record
    /// card's reclaimed-this-month figure (which has already moved to "42h
    /// 56m" per `05-home.md` §5).
    ///
    /// Step 2, Task 9: the hero reads the duration her rule gives ("38m", `TitheType.fmtDur`), the
    /// sub line is the live template over a fixture clock, and the pending widget is gone.
    static let homeReclaimedHeroLine = "38m came back to you."
    static let homeReclaimedSubLine = "Finished at 9:22 PM."
    static let homeReclaimedMonthLabel = "42h 56m"

    /// `obPending` (H6). Step 2, Task 10: the values the founder's v2 `H6 On its way.jpg` and the
    /// board picture draw ("$40", "Today 4:12 PM"), and P-104 over the fixture destination
    /// (`homeDestination`, "Chase Savings", which `homeContent(for:)` passes), composed by the live
    /// template so the fixture cannot drift from it. The retired Commit Flow values ("$25",
    /// "On its way to Vanguard\nbrokerage.", "Today 21:22") and their embedded break are gone
    /// with that layout: the board's headline is one line at Medium 28.
    static let obPendingFigureLabel = "$40"
    static let obPendingHeadline = RedesignHomeMapping.pendingHeadline(destination: homeDestination)
    static let obPendingAttestedValue = "Today 4:12 PM"

    /// `obVerified` (H7). Step 2, Task 10: "$40", as both H7 pictures draw it.
    static let obVerifiedFigureLabel = "$40"

    /// Carried Fitness standing — the ten-day butter alert card
    /// (`obDayTen`) and the non-alert carried card, `Tithe Tabs.dc.html`'s
    /// own `carriedRemaining`/`carriedProgress` defaults.
    /// Task 12, fix round 1 (controller ruling): the board's H12 figure, "3,000 steps", so the
    /// pictures compare (it was `fitnessStepTargetLabel`, "1,500 steps").
    static let carriedRemainingLabel = "3,000 steps"

    /// H2's days-left line (T addendum 40): the FINAL P-60 format for a fresh Future record,
    /// through the same function `HomeView` uses, so the fixture cannot drift from the live words.
    static var outstandingWindowLabel: String {
        let now = Date()
        return RedesignObligationMapping.daysLeftToMoveLabel(now: now, windowCloses: now.addingTimeInterval(6 * 86_400 + 1)) ?? ""
    }

    /// The alert card's "carried N days" sub-line — the fixture's own literal ten
    /// (`RedesignObligationMapping.carriedWindowLabel(days: 10)`, `CopyBank.Home.carriedDaysLabel`).
    static let carriedWindowLabel = "carried 10 days"

    /// Every value `RedesignHomeScreen`'s state blocks render, assembled into
    /// the one `RedesignHomeContent` that screen now takes as a required
    /// parameter (integration plan Part 1, Task 1 — the screen used to read
    /// this file inline from its own view body, which is a `#if DEBUG` type in
    /// a Release-built file).
    ///
    /// Every value below is the constant the corresponding body line read
    /// before, verbatim, so the captured pixel is unchanged.
    ///
    /// The eight standard-variant states read DISJOINT subsets of this table
    /// (`obOutstanding` reads the outstanding pair, `homeActive` the active
    /// four, and so on), and no fixture differs by state — so every state gets
    /// the same table today. The parameter is the seam: Part 2's mapping layer
    /// builds a `RedesignHomeContent` from real member data, where the values
    /// very much do depend on which state resolved.
    ///
    /// Step 2, Task 8: `recentSession` false leaves the outstanding figure empty, which is what
    /// the live route hands H2 once her 120 s have passed (the record becomes the hero).
    static func homeContent(for state: RedesignHomeState, windowLabel: String? = nil,
                            recentSession: Bool = true) -> RedesignHomeContent {
        RedesignHomeContent(
            outstandingReclaimedLabel: recentSession ? obOutstandingReclaimedLabel : "",
            outstandingAmountLabel: futureAmountLabel,
            outstandingWindowLabel: windowLabel ?? "",
            activeHeadline: homeActiveHeadline,
            activeRemainingLabel: homeActiveRemainingLabel,
            appsShieldedLabel: "\(homeActiveAppCount) apps",
            futureIfEndedLabel: futureAmountLabel,
            boundHabitsCountLabel: homeActiveBoundHabitsLeft,
            settledFigureLabel: obVerifiedFigureLabel,
            carriedRemainingLabel: carriedRemainingLabel,
            carriedWindowLabel: carriedWindowLabel,
            reclaimedThisMonthLabel: reclaimedThisMonth.label,
            reclaimedComparisonLabel: reclaimedComparisonLabel,
            // Step 2, Task 11: H8's slot, only on the state that draws it, so no other fixture
            // (and no `RedesignHomeMappingTests` default check) sees a scheduled session.
            upcomingTitle: state == .upcomingRelevant ? homeUpcomingTitle : "",
            // Final review fix (2026-09-29): the board's name, passed here, since the content's
            // own default is now the rulings' fallback.
            destination: homeDestination,
            stakeDestination: homeDestination,
            recordComparisonLabel: recordComparisonLabel
        )
    }

    /// The destination name her v2 screens and the board draw on every Home fixture.
    static let homeDestination = "Chase Savings"

    // MARK: - Step 2, Task 12 (H11)

    /// H11's "Where it redirects", READ FROM FIXTURE RECORDS through the live mapping
    /// (`RedesignHomeMapping.redirects`), so the capture shows the path and not a typed figure:
    /// two matched transfers ($80 and $40), one claimed and unmatched ($25), one settled on the
    /// member's word ($15), two delivered step goals (10,000 and 14,000). Her v2's three cells:
    /// "$120", "$40", "24,000 steps". Every record is stamped `now`, so the month is always this one.
    ///
    /// Capture aid (T addendum 41, DEBUG only): `-titheSeedHomeExitGift` adds one exit-time gift
    /// ($30, the shape `ConsequenceService`'s donation completion writes) under the cause "Water.org",
    /// so the Verified reading of a gift given at the moment of ending early can be photographed.
    /// Absent, the cells are exactly as before.
    static func homeRedirectCells(now: Date = Date(),
                                  arguments: [String] = ProcessInfo.processInfo.arguments) -> [RedirectCell] {
        func money(_ amount: Double, outcome: ConsequenceOutcome, settled: Bool = false, claimed: Bool = false,
                   witnessed: Bool = false, attested: Bool = false) -> ConsequenceRecord {
            ConsequenceRecord(id: UUID(), triggeredAt: now, method: .future, amountOrGoal: amount, goalType: nil,
                              outcome: outcome, settledAt: settled ? now : nil, claimedAt: claimed ? now : nil,
                              witnessedTransactionID: witnessed ? "fixture" : nil, attestedAt: attested ? now : nil)
        }
        func steps(_ goal: Double) -> ConsequenceRecord {
            ConsequenceRecord(id: UUID(), triggeredAt: now, method: .wellbeing, amountOrGoal: goal, goalType: .steps,
                              outcome: .completed)
        }
        var records = [
            money(80, outcome: .completed, settled: true, witnessed: true),
            money(40, outcome: .completed, settled: true, witnessed: true),
            money(25, outcome: .owed, claimed: true),
            money(15, outcome: .completed, settled: true, attested: true),
            steps(10_000), steps(14_000),
        ]
        if arguments.contains("-titheSeedHomeExitGift") {
            records.append(ConsequenceRecord(id: UUID(), triggeredAt: now, method: .cause, amountOrGoal: 30,
                                             goalType: nil, outcome: .completed))
        }
        return RedesignHomeMapping.redirects(records: records, now: now) { $0 == .cause ? "Water.org" : "Chase Savings" }
    }

    /// H11's insight line as her v2 draws it, through Clarity's own string.
    static let homeInsightLine = CopyBank.Redesign.Clarity.weekdayPattern(weekdayName: "Tuesday")

    /// H11 carried's capture route (her ruling: "The H11 Carried capture still has to be taken,
    /// behind sign-in"; the controller's route): `-titheScreen homeIdle -titheSeedHomeDebtDays <d>`
    /// draws the carried card from a steps debt started `d` days ago, through the live mapping and
    /// `HomeView.carriedDaysRemaining`. 20,000 owed across two days is the board's "of 10,000";
    /// 7,000 delivered is its "7,000". Past the alert day (7) the route draws no card: that
    /// standing is H12's, `obDayTen`.
    static func homeIdleCarried(arguments: [String] = ProcessInfo.processInfo.arguments,
                                now: Date = Date()) -> RedesignHomeContent? {
        guard let days = HomeSeed.debtDays(arguments: arguments), days < FitnessDebt.alertThresholdDays else { return nil }
        let start = now.addingTimeInterval(-TimeInterval(days) * 86_400)
        let debt = FitnessDebt(goalType: .steps, originalGoal: 20_000, completedProgress: 0,
                               startDate: start, weeklyBreakCount: 1, latestBreakDate: start)
        return RedesignHomeMapping.content(.init(
            carriedProgress: .init(delivered: 7_000, target: debt.carriedDailyGap, goalType: .steps),
            carriedDaysRemaining: HomeView.carriedDaysRemaining(endDate: debt.endDate, now: now)
        ))
    }

    /// `homeUpcoming` (H8): the slot as the board and her v2 draw it, in the mapping's own shape
    /// (`RedesignHomeMapping.upcomingTitle`: weekday, start, "to", end).
    static let homeUpcomingTitle = "Tuesday 9:00 AM to 11:00 AM"

    /// Step 2, Task 8 capture aid (DEBUG only): `-titheSeedNoRecentSession` draws H2 as a member
    /// sees it once her 120 s have passed since the session ended. Reads nothing, writes nothing.
    static func recentSession(arguments: [String] = ProcessInfo.processInfo.arguments) -> Bool {
        !arguments.contains("-titheSeedNoRecentSession")
    }

    /// U-12 capture aid (UX audit group 3, PROPOSAL 2026-09-20, DEBUG only). `-titheWindowLabel
    /// <sixDays|oneDay|lastDay>` lets the founder look at all three P-60 wordings on `obOutstanding`
    /// and `fulfill` without a real record — reads nothing, writes nothing. Absent (the default
    /// on every other launch) leaves both nodes exactly as they were: no line.
    static func windowLabelOverride(arguments: [String] = ProcessInfo.processInfo.arguments) -> String? {
        guard let raw = arguments.value(after: "-titheWindowLabel") else { return nil }
        let now = Date()
        switch raw {
        case "sixDays":
            return RedesignObligationMapping.daysLeftToMoveLabel(now: now, windowCloses: now.addingTimeInterval(6 * 86_400 + 1))
        case "oneDay":
            return RedesignObligationMapping.daysLeftToMoveLabel(now: now, windowCloses: now.addingTimeInterval(86_400 + 1))
        case "lastDay":
            return RedesignObligationMapping.daysLeftToMoveLabel(now: now, windowCloses: now.addingTimeInterval(3_600))
        default:
            return nil
        }
    }

    // MARK: - Phase 6 (session loop, 17 screens) — `screens/06-session-loop.md`

    /// REPORTED FIXTURE DIVERGENCE. `05-VISUAL-VERIFICATION.md` §2 names
    /// `2h 30m` as the section-wide duration fixture, and
    /// `sessionDuration` above carries it. The prototype's own state
    /// (`Tithe Prototype.dc.html:612`) is `durationMin: 180`, which its
    /// `fmt()` renders as **"3h"** — and that is what
    /// `reference/sessionComplete.png` ("3h reclaimed."),
    /// `reference/exitPending.png` ("3h") and `reference/fitnessExit.png`
    /// ("3h" on the second card) actually show, verified by direct
    /// inspection. Ground truth wins per `07-DECISIONS.md` §1, so the
    /// session-loop screens read THIS constant, not `sessionDuration.label`.
    /// The two are deliberately separate rather than one being "corrected"
    /// into the other: `2h 30m` is still what `sessionSetup`'s own Length
    /// row shows (`SetTermsADark.dc.html:432`'s `win.mins = 150`), so both
    /// numbers are real and they belong to different components.
    static let sessionDurationLabel = "3h"

    /// `exitPending`/`fitnessExit`'s remaining time. `startedAt` is 0 in the
    /// prototype's own default state, so `leftMin == durationMin` and the
    /// figure reads the full duration.
    static let sessionRemainingLabel = sessionDurationLabel

    /// `exitConfirm`'s headline for the default `method: 'future'`
    /// (`Tithe Prototype.dc.html:1358`). The three-way table is kept here
    /// rather than inside the screen so the money gate's own copy is one
    /// lookup and a path can never silently pick up another path's line.
    static let exitConfirmHeadline = exitConfirmHeadline(for: .future)

    static func exitConfirmHeadline(for path: RedesignOnboardingPath) -> String {
        switch path {
        // Step 3, Task 2 (P-127): the resolver's destination, the fixture account Home draws.
        case .future: return "Into \(homeDestination), moved by you."
        case .philanthropy: return "To American Red Cross, given by you."
        case .fitness: return "Carried until you deliver it."
        }
    }

    /// `conseqActive`/`conseqExpired`'s carried block
    /// (`Tithe Prototype.dc.html:1400`, `:1416`): a literal `'1,100'` of the
    /// 1,500-step target at a literal `'73%'`.
    static let carriedDeliveredLabel = "1,100"
    static let carriedFraction: Double = 0.73
    /// `:1418` — `group(s.target - 1100) + ' ' + s.unit`.
    static let carriedShortfallLabel = "400 steps"
    /// Step 3, Task 14: E8c's P-155 line at the same figures.
    static let carriedPassedLine = "1,100 of 1,500 steps delivered. It stays on the record."
    /// E8's bare target figure and its delivered line (as H11 Carried).
    static let carriedTargetFigure = "1,500"
    static let carriedDeliveredCaption = "steps delivered"
    /// E8's one row at the fixture figures.
    static let carriedRows = [ConsequenceCarriedScreen.Row(delivered: carriedDeliveredLabel, target: carriedTargetFigure,
                                                           deliveredLabel: carriedDeliveredCaption, fraction: carriedFraction)]
    /// Step 3, Task 13: E7 at the board's figures (8,000 steps, 3,200 delivered, "or until 5:30 PM"),
    /// and a compound goal adding 30 min with 10 delivered.
    static let earnBackEyebrow = "Afternoon"
    static var earnBackEnd: Date {
        Calendar.current.date(bySettingHour: 17, minute: 30, second: 0, of: Date()) ?? Date()
    }
    static func earnBackComponents(compound: Bool) -> [RedesignSessionLoopMapping.FitnessComponent] {
        let steps = RedesignSessionLoopMapping.FitnessComponent(type: .steps, target: 8_000, current: 3_200)
        return compound ? [steps, .init(type: .exerciseMinutes, target: 30, current: 10)] : [steps]
    }

    /// B2 fix round: a compound goal (8,000 steps and 30 min). `stepsMet` has steps done and 10 of
    /// 30 min; `bothShort` has 3,200 steps and 10 min. Drawn through the live mapping.
    static func fitnessCompound(stepsMet: Bool) -> [RedesignSessionLoopMapping.FitnessComponent] {
        [.init(type: .steps, target: 8_000, current: stepsMet ? 8_000 : 3_200),
         .init(type: .exerciseMinutes, target: 30, current: 10)]
    }


    /// S3 (step 3, Task 5): the board's cells over the fixture's values, 8:00 PM for two hours
    /// (the live seed's `reviewStart`), 14 apps, $25 to the resolver's "Chase Savings".
    static let commitReviewCells: [TermsCell] = [
        .init(key: "Time", value: "8:00 PM to 10:00 PM"),
        .init(key: "Shielded", value: "\(shieldedAppCount) apps", isFigure: true, marksShield: true),
        .init(key: "Your Tithe", value: futureAmountLabel, isFigure: true),
        .init(key: "To", value: homeDestination),
    ]
    /// S2 (step 3, Task 6): the board's three lines through the live mapping ("Chase Savings",
    /// P-121 "8,000 steps, Apple Health", "Feeding America").
    static let commitPathsDestinations = RedesignSessionLoopMapping.pathDestinations(
        linkedDestinationName: homeDestination, memberDestinationName: nil,
        goalType: .steps, goalTarget: 8_000, charityName: "Feeding America")
    /// P-158 over the fixture's two hours.
    static let commitReviewHeadline = RedesignSessionLoopMapping.reviewHeadline(durationMinutes: 120)

    /// `shield`/`sessionActive` (`Tithe Commit Flow.dc.html:209-214`, `:580`).
    /// The session name is a literal in the markup, not a state value.
    static let shieldSessionName = "Evening"
    /// Step 2 (her durations rule): the time left as a duration, never "1:12".
    static let shieldClockLabel = "1h 12m"
    /// Step 3, Task 3 (S5): the two cells, composed by the live mapping from the fixture's own
    /// values (14 apps; $25 to "Chase Savings", the resolver's linked-account answer).
    static let shieldShieldedLabel = RedesignSessionLoopMapping.shieldedCellValue(count: shieldedAppCount)
    static let shieldStake = RedesignSessionLoopMapping.shieldStake(method: .future, amount: 25, fitnessTarget: 0,
                                                                    goalType: nil, destination: homeDestination)

    /// `shieldConfirm` — `LINES.Future[0]` (`Tithe Shield.dc.html:139`). The
    /// prototype passes no `lineVariant`, so index 0 ships. See
    /// `ShieldPhaseScreens.swift`'s header for the reported spec divergence.
    static let shieldConfirmLine = "The value of this time now goes somewhere it compounds."

    /// `shieldEnded` — `endedDest` for the Future path (`:216`).
    static let shieldEndedDestination = "to Future"

    /// `commitUnlock` (`Tithe Commit Flow.dc.html:245`, `:582-583`): the figure is `38m`.
    /// 2026-09-30 (picture fixes T5, addendum 48): the tiles project the reclaimed figure, not the
    /// hour's length, so they are `fmtDur(38 * 60 * 4)` = "2h 32m" and `fmtDur(38 * 60 * 52)` =
    /// "32h 56m" (they were the length's "8h" / "104h" under the reversed ruling L7).
    static let commitUnlockReclaimedLabel = "38m"
    static let commitUnlockMonthLabel = "2h 32m"
    static let commitUnlockYearLabel = "32h 56m"
    /// Step 3, Task 9 (P-157): the year tile in whole hours, for E1's line.
    static let commitUnlockYearHoursLabel = "32"

    /// Step 3, M1 / Task 12: E6 at the board's figures (8,000-step goal broken at 3,200), each a
    /// row against `RedesignSessionLoopMapping.fitnessExitLabels` in the mapping tests.
    static let fitnessExitDeliveredLine = "3,200 of 8,000 steps delivered."
    static let fitnessExitMoveNowLine = "Apps stay shielded until 8,000 steps."
    /// Picture fixes T7 (her ruling 5, addendum 48): the per-day figure carries its unit.
    static let fitnessExitCarryLine = "2,400 steps a day for the next 2 days."

    // MARK: - Phase 7 (obligation, 4 screens) — `screens/07-obligation.md`
    //
    // Three of the four screens read fixtures this file ALREADY carries, and
    // deliberately reuse them rather than declaring near-duplicates:
    // `futureAmountLabel` ("$25") is `obDebtSettle`'s give card, `fulfill`'s
    // figure and `ledger`'s dollar rows; `fitnessStepTargetLabel`
    // ("1,500 steps") is `obDebtSettle`'s carry card and `ledger`'s Fitness
    // row. `ledger`'s five rows are literals in the markup
    // (`Tithe Prototype.dc.html:1474-1478`), so they live on
    // `RedesignLedgerRow.fixture` next to the type that renders them, the same
    // placement `RedesignScheduleRow.draft` (Phase 4) already established.

    /// `fulfill`'s link state. `s.linked` is `false` in the prototype's own
    /// default state (`Tithe Prototype.dc.html:609`, and `:138`'s `reset()`
    /// restores the same), and `reference/fulfill.png` is the NOT-LINKED
    /// rendering — verified by direct inspection of that PNG ("Link the
    /// account you put it into.", "AMOUNT $25", "INTO Not linked"), NOT
    /// assumed from `07-obligation.md`, whose prose lists the linked copy
    /// first. Same "captured from the reference, not from the prose"
    /// discipline `homeStandardDateLabel` above already applied.
    static let fulfillLinkState: FulfillScreen.LinkState = .notLinked

    // MARK: - The Philanthropy variant of two existing nodes (pre-release fixes Task 4, 2026-09-20)
    //
    // `-titheCauseVariant` is a CAPTURE flag, not a node: `conseqConfirm` and `fulfill` each have a
    // `.cause` state a member reaches in Release (hunts #17 and #20), and the founder judges
    // pictures. The three values below resolve that state through the SAME live functions the app
    // uses, so a capture cannot show something the app would not. Without the flag every one of
    // them answers exactly what the fixture route answered before, which is what the byte-identical
    // Future captures prove. No `ScreenNode` case is added — the id universe stays 104.

    static var causeVariant: Bool { ProcessInfo.processInfo.arguments.contains("-titheCauseVariant") }

    /// The method the capture is posing: the flag's whole meaning, in one place.
    static var captureMethod: TitheMethod { causeVariant ? .cause : .future }

    /// Step 3, Tasks 10 and 11: E4 and E5's "to %@" lines, through Home's own format.
    static let conseqConfirmDestinationLabel = RedesignHomeScreen.destinationLine(destination: homeDestination)
    static let conseqConfirmCauseDestinationLabel = RedesignHomeScreen.destinationLine(destination: "American Red Cross")

    static var fulfillCaptureCopy: (headline: String, sub: String?, rows: [TitheMoveRows.Row], footnote: String?, cta: String) {
        RedesignObligationMapping.fulfillCopy(
            method: captureMethod,
            amount: 25,
            destination: "American Red Cross",
            linkState: fulfillLinkState,
            transferDestination: "Chase Savings"
        )
    }

    /// The live rule, posed past the window with no witness available — the one state in which the
    /// Future screen offers the word at all, so the gift's absence of it is the real difference.
    static var fulfillCaptureAttestVisible: Bool {
        RedesignObligationMapping.attestVisible(method: captureMethod, capability: .noDestination, windowHasPassed: true)
    }

    /// Plan 1b. The prototype's Done rows (Tithe Permissions.dc.html:235-239) and its own
    /// step-1 denied line (:150). The denied line is a FIXTURE ONLY: the real route renders the
    /// settled line from CopyBank through PermissionsSequence.deniedLine (FD-10, ruling PR-2).
    static let permissionsChecklistAllGranted: [PermissionsChecklistRow] = [
        .init(name: "Screen Time", state: "On", granted: true),
        .init(name: "Notifications", state: "Shield only", granted: true),
        .init(name: "Apple Health", state: "On", granted: true),
    ]
    static let permissionsDeniedLine = "Nothing is shielded without it. Open Settings, then Screen Time, and turn on access for Tithe."

    /// Hunt #6 (2026-09-20). `-titheSeedSignInError` renders the panel's Noticed state directly —
    /// one of the three shipped `CopyBank.SignIn` errors, never by driving Apple sign-in (that
    /// control is never tapped in a fixture capture). Absent by default, so `signIn`'s own
    /// calibration capture does not move.
    static func signInErrorLine(arguments: [String]) -> String? {
        arguments.contains("-titheSeedSignInError") ? CopyBank.SignIn.errorNoAppleAccount : nil
    }

    /// Hunt #6. `-titheSeedSignInWorking` renders the panel's Working state — Apple control
    /// disabled, progress shown — without ever starting the real Firebase exchange.
    static func signInIsWorking(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedSignInWorking")
    }
}
#endif
