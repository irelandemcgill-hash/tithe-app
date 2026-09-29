#if DEBUG
import Foundation

/// Part 2 plan 4, Task 2 (G16; ruling H6). `-titheSeedHome <node>` makes the redesign Home surface
/// inside the shipped `HomeView` render the FIXTURE values the router renders for that node (the
/// same `ScreenFixtures` table, the same date, the drawn tab bar with the shell's
/// bar hidden), so a capture through Gate 4 can be byte-identical to the fixture-route capture
/// while the STATE still comes from the real resolver over the real seams
/// (`TITHE_OBLIGATION_STATE`, `TITHE_SESSION_PHASE`, `-titheSeedRevokedScreenTime`). If the
/// resolver answers a different state than the node names, the capture differs, which is the
/// point: the seed proves the route, never the state.
enum HomeSeed {
    /// The eleven Home nodes plus the Worthy Habits variant, `06-SCREEN-INDEX.md` ids.
    static let nodes: [String] = ["homeFailure", "obOutstanding", "obDayTen", "homeActive", "homeSoon", "homeReclaimed",
                                  "obPending", "obVerified", "homeIdle", "homeEmpty", "homeUnreadable", "homeActiveBound"]

    /// Pure parser: the node named after `-titheSeedHome`, or nil when absent or unrecognized
    /// (the "no crash on a bad seed" discipline `OnboardingSeed.screen(named:)` establishes).
    static func node(arguments: [String]) -> String? {
        guard let name = arguments.value(after: "-titheSeedHome"), nodes.contains(name) else { return nil }
        return name
    }

    /// `-titheSeedHomeUpcoming <minutes>`: a scheduled session that many minutes out, with the
    /// fixture's app count and stake, so `homeSoon` resolves on a simulator with no schedules.
    ///
    /// Fix plan A Task 2 (gap-audit row A5): the ceiling was 60, i.e. exactly
    /// `HomeView.imminentThresholdMinutes`, so this seed could only ever reach `.startingSoon`
    /// and the state on the far side of that boundary — `.upcomingRelevant`, the one this task
    /// makes visible — had no way to be captured at all. Widened to a week so a seed PAST the
    /// threshold reaches it. Values at or under 60 behave exactly as before.
    static func upcomingMinutes(arguments: [String]) -> Int? {
        guard let raw = arguments.value(after: "-titheSeedHomeUpcoming"), let m = Int(raw),
              (0...10_080).contains(m) else { return nil }
        return m
    }

    /// `-titheSeedHomeDebtDays <days>`: a stored fitness debt started that many days ago (steps,
    /// 1,500 owed, nothing delivered), so `obDayTen`'s carried standing resolves past the Day-7
    /// threshold on a simulator with no HealthKit history.
    static func debtDays(arguments: [String]) -> Int? {
        guard let raw = arguments.value(after: "-titheSeedHomeDebtDays"), let d = Int(raw), (0...30).contains(d) else { return nil }
        return d
    }

    /// Fix plan A Task 2, fix round 1 (ruling R-AB). Two capture seams for states the fixture
    /// route otherwise has no node for, both DEBUG-only and both purely presentational.
    ///
    /// `-titheSeedHomeNotice`: the one-render obligation notice. It writes the STRING and nothing
    /// else — no record, no settlement, no money movement of any kind. The lane never executes or
    /// simulates the money path, which is why round 0 had no notice capture at all; this gives
    /// the caption a photograph without going near a `SettleResult`. The string is the shipped
    /// `CopyBank.Obligation.withdrawnNotice`, so the capture shows a real one rather than a lorem
    /// line.
    ///
    /// EXTENDED 2026-09-16 (fix wave, ruling W-1). Round 1 read this on the FIXTURE route only
    /// (`DebugScreenRouter`), which is the one route row A3's defect was not about: the notice is
    /// retired by `HomeView.refresh()`, and the walk that exposed the defect is a push and a pop
    /// on the LIVE route. `HomeView` now reads the same argument, on the pop of its schedule
    /// destination, so the live caption can be walked and photographed. One argument, one string,
    /// two routes.
    static func notice(arguments: [String]) -> String? {
        arguments.contains("-titheSeedHomeNotice") ? CopyBank.Obligation.withdrawnNotice : nil
    }

    /// `-titheSeedLedgerEmpty`: the ledger with no rows, so `LedgerScreen`'s empty branch — a
    /// member's first week — can be looked at. Reads nothing and writes nothing.
    static func emptyLedger(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedLedgerEmpty")
    }

    /// `-titheSeedHomeCoverHidden`: the member has dismissed the active-session cover (build 24
    /// made it dismissible; the session keeps running), so `homeActive` itself is on screen
    /// rather than the shipped `ActiveSessionView` cover over it.
    static func coverHidden(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedHomeCoverHidden")
    }

    /// Step 2, Task 10 capture aid. `-titheSeedHomeAttested`: `obVerified` draws H7's attested
    /// form (D4: "moved to %@" + "On your word") rather than the matched form the board draws.
    /// Reads nothing and writes nothing; the live form comes from `ObligationSurface.settledRecede`.
    static func attested(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedHomeAttested")
    }

    /// Step 2, Task 12 capture aid. `-titheSeedHomeNoRedirects`: `homeIdle` with no record this
    /// month, so "Where it redirects" is absent (her rule). Reads nothing and writes nothing.
    static func noRedirects(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedHomeNoRedirects")
    }

    /// Step 2, Task 12 capture aid. `-titheSeedHomeScrolledToEnd`: `homeIdle` opens at the end of
    /// its column, so the modules below the fold can be photographed. Reads and writes nothing.
    static func scrolledToEnd(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedHomeScrolledToEnd")
    }

    /// Everything the fixture router hands the node's screen, gathered for the flow. `state` is
    /// what the router's own case resolves to (`DebugScreenRouter.swift`); the flow renders the
    /// REAL resolver's state and these values, so a mismatch shows.
    struct Fixture {
        let content: RedesignHomeContent
        let variants: RedesignHomeVariants
        let dateLabel: String
        let habitsBound: Bool
    }

    static func fixture(for node: String) -> Fixture {
        let standardDate = ScreenFixtures.homeStandardDateLabel
        let commitDate = ScreenFixtures.dateLabel
        var content = ScreenFixtures.homeContent(for: .idle)
        var variants = RedesignHomeVariants()
        var date = standardDate
        var habitsBound = false
        switch node {
        case "homeIdle":
            date = commitDate
        case "homeSoon":
            date = commitDate
            variants.soonHeroLine = ScreenFixtures.homeSoonHeroLine
            variants.soonSubLine = ScreenFixtures.homeSoonSubLine
        case "homeReclaimed":
            date = commitDate
            // The router hands `homeReclaimed` the sheet's own "42h 56m" (the figure has already
            // moved), not the standard "42h 18m" (`DebugScreenRouter.swift`, `.homeReclaimed`).
            content = withReclaimedMonth(content, ScreenFixtures.homeReclaimedMonthLabel)
            variants.reclaimedHeroLine = ScreenFixtures.homeReclaimedHeroLine
            variants.reclaimedSubLine = ScreenFixtures.homeReclaimedSubLine
        case "obPending":
            variants.pendingFigure = ScreenFixtures.obPendingFigureLabel
            variants.pendingHeadline = ScreenFixtures.obPendingHeadline
            variants.pendingAttestedValue = ScreenFixtures.obPendingAttestedValue
        case "homeActiveBound":
            habitsBound = true
        default:
            break
        }
        return Fixture(content: content, variants: variants, dateLabel: date, habitsBound: habitsBound)
    }

    private static func withReclaimedMonth(_ c: RedesignHomeContent, _ label: String) -> RedesignHomeContent {
        RedesignHomeContent(
            outstandingReclaimedLabel: c.outstandingReclaimedLabel, outstandingAmountLabel: c.outstandingAmountLabel,
            activeHeadline: c.activeHeadline, activeRemainingLabel: c.activeRemainingLabel, appsShieldedLabel: c.appsShieldedLabel,
            futureIfEndedLabel: c.futureIfEndedLabel, boundHabitsCountLabel: c.boundHabitsCountLabel,
            settledFigureLabel: c.settledFigureLabel, carriedRemainingLabel: c.carriedRemainingLabel,
            carriedWindowLabel: c.carriedWindowLabel,
            reclaimedThisMonthLabel: label, reclaimedComparisonLabel: c.reclaimedComparisonLabel,
            destination: c.destination, stakeDestination: c.stakeDestination,
            recordComparisonLabel: c.recordComparisonLabel
        )
    }
}
#endif
