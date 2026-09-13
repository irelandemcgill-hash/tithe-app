import Foundation

// MARK: - RedesignHomeContent
//
// Every member-facing VALUE `RedesignHomeScreen`'s state blocks render, in one
// required parameter.
//
// Before the Release-compile boundary work (integration plan Part 1, Task 1)
// these eleven values were read inline from `ScreenFixtures` inside
// `HomeScreen.swift`'s view body — not as property defaults, so removing
// "defaults" would not have moved them. `ScreenFixtures` is `#if DEBUG` in its
// entirety, so every one of those reads took `HomeScreen.swift` out of the
// Release build. They come in as data now, and `DebugScreenRouter` — the only
// consumer of `ScreenFixtures` — supplies them via
// `ScreenFixtures.homeContent(for:)`.
//
// The screen renders these strings and formats none of them: where the body
// previously interpolated a fixture into a sentence (`"\(appCount) apps"`),
// this type carries the finished display string instead, so the formatting
// decision lives with whoever knows the data. Part 2's mapping layer
// constructs this the same way the router does.
//
// COPY BOUNDARY: these are member-facing VALUES (figures, counts, a headline
// the prototype states as data). The screen's locked, founder-reviewed labels
// stay in `RedesignHomeScreen.Copy` where the copy pins already hold them.
struct RedesignHomeContent: Equatable {

    // MARK: obOutstanding

    /// The reclaimed-time figure the outstanding state states first
    /// (`05-home.md` §2).
    let outstandingReclaimedLabel: String
    /// The Tithe amount sitting in the outstanding transfer card.
    let outstandingAmountLabel: String

    // MARK: homeActive

    /// The active session's headline — data in the prototype, not a locked
    /// string (`Tithe Tabs.dc.html`'s own `activeHeadline`).
    let activeHeadline: String
    /// The remaining-time figure.
    let activeRemainingLabel: String
    /// Finished display string for the shielded-apps terms tile, e.g. "4 apps"
    /// — the count is formatted before it reaches the screen.
    let appsShieldedLabel: String
    /// The "Future if ended early" terms tile's value.
    let futureIfEndedLabel: String
    /// `homeActiveBound`'s third cell: the count of habits still to mark. A
    /// count and nothing else — no colour, no warning, nothing that reads as
    /// owed (`09-worthy-habits.md`'s second law).
    let boundHabitsCountLabel: String

    // MARK: obVerified

    /// The settled figure. Settled recedes (`05-home.md` §6b).
    let settledFigureLabel: String

    // MARK: carried Fitness standing

    /// The ten-day carried card's figure, in native units.
    let carriedRemainingLabel: String
    /// The alert card's "carried N days" sub-line (`CopyBank.Home.carriedDaysLabel`), generalized
    /// past the fixture's literal ten (plan 6 Task 1). `HomeScreen.swift`'s alert card reads this
    /// in place of the old `Copy.carriedTenDays` constant.
    let carriedWindowLabel: String

    // MARK: the reclaimed record card

    /// "42h 18m" — reclaimed this month.
    let reclaimedThisMonthLabel: String
    /// "+8h 12m from July" — the month-over-month comparison line.
    let reclaimedComparisonLabel: String

    /// Must-fix 19 (plan 4's H4 made real): an empty reclaimed label is an absent module. The
    /// standard screen omits its record card; the Commit Flow sheets omit the figure block.
    var hasReclaimedRecord: Bool { Self.showsReclaimedBlock(value: reclaimedThisMonthLabel) }
    static func showsReclaimedBlock(value: String) -> Bool { !value.isEmpty }

    /// Final review finding (2026-09-13): a member in their first month has a reclaimed figure
    /// but no prior month to compare against — `reclaimedComparisonLabel` is empty independent
    /// of `reclaimedThisMonthLabel`. The comparison line gates on its own value so it never
    /// draws a reserved blank line inside an otherwise-populated record module.
    var hasReclaimedComparison: Bool { Self.showsComparison(value: reclaimedComparisonLabel) }
    static func showsComparison(value: String) -> Bool { !value.isEmpty }
}
