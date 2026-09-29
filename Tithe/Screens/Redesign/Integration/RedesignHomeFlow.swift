import SwiftUI

// MARK: - RedesignHomeActions / RedesignHomeFlow
//
// Part 2 plan 4, Task 2 (G1, G4, G6, G13, G14; rulings H1, H2, H6, H7). The redesign Home
// surface as ONE view over the answer the shipped `HomeStateResolver` already gives: the
// shipped `HomeView` keeps every piece of orchestration (inputs, refresh, the minute timeline,
// the four covers, the ledger and schedule destinations, the money-path obligation actions) and,
// under `REDESIGN_ENABLED`, renders this in place of its own hero-and-record surface. This view
// receives data and closures; it reads no service and decides nothing about money.
//
// One state, one screen: `RedesignHomeScreen` for the eight standard-variant states,
// `HomeIdleScreen` for `idle` (the Commit Flow variant the router uses for `homeIdle`; `idle`
// with an alert standing is `obDayTen`, drawn by `RedesignHomeScreen` as the router draws it),
// `HomeSoonScreen`, `HomeReclaimedScreen` and `ObPendingScreen` for their own variants. The
// switch is exhaustive with no default (pinned).

/// The shipped Home's actions, passed through verbatim from `HomeView`'s hero call sites.
struct RedesignHomeActions {
    var restoreAccess: () -> Void = {}
    var completeTransfer: () -> Void = {}
    var viewTerms: () -> Void = {}
    var endEarly: () -> Void = {}
    var startReclaiming: () -> Void = {}
    var settledDone: () -> Void = {}
    var pendingDone: () -> Void = {}
    var tryAgain: () -> Void = {}
    var carriedAlertTap: () -> Void = {}
}

/// The values the three bespoke variants render beyond `RedesignHomeContent`.
struct RedesignHomeVariants: Equatable {
    /// `homeSoon`: the frame's two sentences with live numbers (ruling H5); the sub line is nil
    /// when the slot has no countable apps.
    var soonHeroLine: String = ""
    var soonSubLine: String? = nil
    /// `homeReclaimed`: the frame's sentence with the session's duration. Step 2, Task 9: the
    /// "moved to Future, pending" widget is removed (her H5 ruling; it was always nil live).
    var reclaimedHeroLine: String = ""
    /// D-1 (copy test, Task 3; FD-85, 2026-09-16). "Finished at 21:22." — the sub line with the
    /// session's REAL end stamp, from `RedesignHomeMapping.reclaimedSubLine(endedAt:)`. Nil when
    /// the record carries no stamp, and the screen then draws no line: the screen's parameter
    /// default used to carry the prototype's fixture literal and nothing here ever overrode it.
    var reclaimedSubLine: String? = nil
    /// `obPending`: the record's amount, the destination sentence, the attested stamp.
    var pendingFigure: String = ""
    var pendingHeadline: String = ""
    var pendingAttestedValue: String = ""
    /// Obligation plan Task 2: whether the `.actionOutstanding` state's card is the LAPSED
    /// variant (`obLapsed`) rather than the standard outstanding card. Carried on `variants`
    /// rather than folded into `RedesignHomeState` because the state's own resolver (`04-STATE-
    /// MODEL.md §2`) already groups outstanding/lapsed under one rank — this is a display fact
    /// about that rank, not a different rank.
    var outstandingIsLapsed: Bool = false
    /// Step 2, Task 10 (D4, addendum 36): which of H7's two forms to draw, the `attested` bool of
    /// `ObligationSurface.settledRecede` (`RedesignHomeMapping.settledIsAttested`). False, the
    /// matched form the board draws, by default.
    var settledIsAttested: Bool = false

    static func == (lhs: RedesignHomeVariants, rhs: RedesignHomeVariants) -> Bool {
        lhs.soonHeroLine == rhs.soonHeroLine && lhs.soonSubLine == rhs.soonSubLine
            && lhs.reclaimedHeroLine == rhs.reclaimedHeroLine
            && lhs.reclaimedSubLine == rhs.reclaimedSubLine
            && lhs.pendingFigure == rhs.pendingFigure && lhs.pendingHeadline == rhs.pendingHeadline
            && lhs.pendingAttestedValue == rhs.pendingAttestedValue
            && lhs.outstandingIsLapsed == rhs.outstandingIsLapsed
            && lhs.settledIsAttested == rhs.settledIsAttested
    }
}

struct RedesignHomeFlow: View {
    let state: RedesignHomeState
    let standing: RedesignFitnessStanding
    let content: RedesignHomeContent
    let variants: RedesignHomeVariants
    let dateLabel: String
    let habitsBound: Bool
    let actions: RedesignHomeActions
    /// Ruling H2: false in the shipped tab shell (its real bar is the functional one); true on the
    /// fixture route and on a DEBUG `-titheSeedHome` capture, where the shell's bar is hidden.
    let showsTabBar: Bool
    /// Fix plan A Task 2 (gap-audit row A3; rulings A-2, R-B). The one-render notice
    /// `HomeView.applyObligationResult` already writes — a withdrawn transfer, a bank that needs
    /// relinking, a failed check, a refused start. Its only renderer sat in `HomeView`'s `#else`
    /// arm, so under the flag the member was never told their money had not moved. Passed
    /// through here and drawn by the two screens that own the states it can land in; nil (the
    /// default) draws nothing, which is every fixture capture.
    ///
    /// It is a CAPTION and never a modal: `RedesignFulfillFlow` keeps dismissing, and the notice
    /// is Home's, drawn on Home's next render.
    ///
    /// CORRECTED 2026-09-15 (fix round 1, ruling R-V; again in fix round 2, ruling R-AF). This
    /// claimed the notice was "cleared by the next `refresh()`" when no code cleared it — ruling
    /// A-2's contract was asserted in a comment and never written. It is written now, in
    /// `HomeView.refresh()` behind `REDESIGN_ENABLED` with a bare `#else`, as a LATCH.
    ///
    /// Round 1's correction then over-stated the lifetime as "exactly one refresh". That holds
    /// for a SETTLE notice, which `HomeView.applyObligationResult` writes (`:1391`, `:1393`,
    /// `:1395`) immediately before calling `refresh()` (`:1402`); a REFUSAL notice is written by
    /// an observer (`HomeView.swift:860-862`, the write at `:861`) that does not refresh, so it
    /// survives two refreshes. Both are bounded, neither is a modal, and the exact count is in
    /// `HomeView.refresh()`'s own note. The SHIPPED route still never clears it — a shipped
    /// defect whose own comment says otherwise, carried to the founder rather than fixed here.
    ///
    /// (Line citations re-read at fix round 3, ruling R-AI — round 2's were four lines stale.)
    var notice: String? = nil

    /// Fix wave (ruling W-1, 2026-09-16). The render half of `HomeView`'s latch. Every screen
    /// below reports the notice's appearance from the caption's own `.onAppear`, and
    /// `HomeView.refresh()` retires a notice only once that has happened. Round 1 counted
    /// REFRESHES instead, and `RedesignFulfillFlow.claim`'s `dismiss()`-then-`onResult` order
    /// meant the pop's own refresh retired the notice before any of these screens had drawn it —
    /// row A3 silent on the live route. No-op by default (every fixture capture).
    var onNoticeShown: () -> Void = {}

    /// Obligation plan Task 2: `.actionOutstanding` is one rank, but two nodes — the standard
    /// outstanding card, and `obLapsed` when the gating record's own state is `.lapsed`. Pure so
    /// the branch is assertable without a render pass (`RedesignObligationFlowPinTests`).
    /// Step 2, Task 8: both nodes are the standard screen now; this answers its
    /// `outstandingIsLapsed` (H2b's photograph, hero and card lines).
    static func showsLapsedNode(state: RedesignHomeState, isLapsed: Bool) -> Bool {
        state == .actionOutstanding && isLapsed
    }

    var body: some View {
        Group {
            switch state {
            case .shieldFailure, .sessionActive, .transferSettled, .upcomingRelevant, .empty, .unreadable:
                standard
            case .actionOutstanding:
                // Step 2, Task 8 (the founder's v2): H2 and H2b are one layout on the standard
                // screen, the lapsed record choosing H2b's photograph, hero and card lines. The
                // full-screen `ObLapsedScreen`, its headline and its "View details" are retired.
                standard
            case .idle:
                // `obDayTen` is `idle` plus the alert standing, drawn by the standard screen exactly as
                // the fixture router draws it (`DebugScreenRouter.swift`, `.obDayTen`); plain `idle` is
                // the Commit Flow variant the router draws for `homeIdle`.
                //
                // Fix plan A Task 2, fix round 1 (gap-audit row A4, ruling R-AA). Round 0 had
                // `.carried` join `.alert` here — a carried standing routed Home to the standard
                // variant, because the card `05-home.md:44-46` places in the Commit-Flow record
                // SHEET landed under the shipped tab bar and the bar cut it in half. The review
                // found the cure was no cure: the standard variant's own `.empty` capture
                // (`t2carried-standard.png`) clipped the card the same way, one state over. So
                // the routing is back to what it was, the card is back in the sheet where the
                // spec puts it, and the sheet's LIVE arm scrolls
                // (`HomeIdleScreen.recordSheet`'s `respectsBottomInset` fork) — which is the
                // thing that was actually missing. `obDayTen` (`.alert`) keeps its own route
                // here, unchanged since plan 4.
                if standing == .alert {
                    standard
                } else {
                    // Step 2, Task 12: H11 to the board and her v2. The record card carries P-108
                    // (`recordComparisonLabel`), and "Where it redirects", the insight line and the
                    // Upcoming card arrive as content, each absent when empty. The sheet and its
                    // `respectsBottomInset` scroll fork above are retired: the whole column scrolls.
                    HomeIdleScreen(
                        dateLabel: dateLabel,
                        reclaimedValueLabel: content.reclaimedThisMonthLabel,
                        comparisonLabel: content.recordComparisonLabel,
                        startReclaiming: actions.startReclaiming,
                        showsTabBar: showsTabBar,
                        respectsBottomInset: !showsTabBar,
                        notice: notice ?? "",
                        onNoticeShown: onNoticeShown,
                        carriedProgressLabel: content.carriedProgressLabel,
                        carriedDeliveredLabel: content.carriedDeliveredLabel,
                        carriedProgressFraction: content.carriedProgressFraction,
                        carriedDaysRemainingLabel: content.carriedDaysRemainingLabel,
                        carriedEyebrowLabel: content.carriedEyebrowLabel,
                        redirectCells: content.redirectCells,
                        insightLine: content.insightLine,
                        upcomingTitle: content.upcomingTitle,
                        viewUpcoming: actions.viewTerms
                    )
                }
            case .startingSoon:
                HomeSoonScreen(
                    dateLabel: dateLabel,
                    heroLine: variants.soonHeroLine,
                    subLine: variants.soonSubLine ?? "",
                    reclaimedValueLabel: content.reclaimedThisMonthLabel,
                    // Step 2, Task 9: P-108 on the record card (her "Comparison line" rule).
                    comparisonLabel: content.recordComparisonLabel,
                    viewTerms: actions.viewTerms,
                    showsTabBar: showsTabBar,
                    respectsBottomInset: !showsTabBar,
                    // Fix round 2 (ruling R-AD). Round 1 reached three of the six redesign Home
                    // surfaces; these three were the silent ones. Same shape as R-W's.
                    notice: notice ?? "",
                    onNoticeShown: onNoticeShown
                )
            case .justReclaimed:
                HomeReclaimedScreen(
                    dateLabel: dateLabel,
                    heroLine: variants.reclaimedHeroLine,
                    // D-1 (copy test, Task 3; FD-85, 2026-09-16). The half that was missing: the
                    // flow constructed this screen with no `subLine` at all, so the parameter's
                    // own fixture default ("Finished at 21:22.") was what every member read.
                    // Empty means no stamp, and an empty sub line draws no line.
                    subLine: variants.reclaimedSubLine ?? "",
                    reclaimedValueLabel: content.reclaimedThisMonthLabel,
                    // Step 2, Task 9: P-108 on the record card; the widget is gone (her H5 ruling).
                    comparisonLabel: content.recordComparisonLabel,
                    showsTabBar: showsTabBar,
                    respectsBottomInset: !showsTabBar,
                    notice: notice ?? "",
                    onNoticeShown: onNoticeShown
                )
            case .transferPending:
                ObPendingScreen(
                    figureLabel: variants.pendingFigure,
                    headline: variants.pendingHeadline,
                    attestedValue: variants.pendingAttestedValue,
                    dateLabel: dateLabel,
                    showsTabBar: showsTabBar,
                    done: actions.pendingDone,
                    respectsBottomInset: !showsTabBar,
                    notice: notice ?? "",
                    onNoticeShown: onNoticeShown
                )
            }
        }
    }

    private var standard: some View {
        RedesignHomeScreen(
            state: state,
            content: content,
            fitnessStanding: standing,
            dateLabel: dateLabel,
            habitsBound: habitsBound,
            outstandingIsLapsed: Self.showsLapsedNode(state: state, isLapsed: variants.outstandingIsLapsed),
            settledIsAttested: variants.settledIsAttested,
            restoreAccess: actions.restoreAccess,
            completeTransfer: actions.completeTransfer,
            viewTerms: actions.viewTerms,
            endEarly: actions.endEarly,
            startReclaiming: actions.startReclaiming,
            done: actions.settledDone,
            tryAgain: actions.tryAgain,
            carriedAlertTap: actions.carriedAlertTap,
            showsTabBar: showsTabBar,
            respectsBottomInset: !showsTabBar,
            notice: notice ?? "",
            onNoticeShown: onNoticeShown,
            // Fix plan A Task 2 (row A9): the live route is where `05-home.md:30`'s 380ms rise
            // belongs — the fixture route holds a reference PNG and keeps the settled render.
            entranceRise: true
        )
    }
}
