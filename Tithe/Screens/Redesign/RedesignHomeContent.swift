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
    /// U-12 (UX audit group 3, PROPOSAL 2026-09-20). "N days left to move it." from
    /// `RedesignObligationMapping.daysLeftToMoveLabel`, Future path only — empty is absent
    /// (Do-NOT #8), which is also what a Philanthropy or Fitness record, or an already-lapsed
    /// one, reads (a lapsed record is a different screen's state, not this line's to state).
    var outstandingWindowLabel: String = ""

    // MARK: homeActive

    /// The active session's headline — data in the prototype, not a locked
    /// string (`Tithe Tabs.dc.html`'s own `activeHeadline`).
    let activeHeadline: String
    /// The remaining-time figure, a DURATION ("1h 27m", "42m" under an hour), never a clock
    /// (step 2, her durations rule).
    let activeRemainingLabel: String
    /// Finished display string for the shielded-apps terms tile, e.g. "4 apps"
    /// — the count is formatted before it reaches the screen.
    let appsShieldedLabel: String
    /// The stake cell's value ("$40"); its line is P-101 over `stakeDestination`.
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

    // MARK: carried Fitness standing, days 0 to 6 (fix plan A Task 2, gap-audit row A4; ruling R-D)
    //
    // The SHIPPED Home has drawn this card since Task 1 of the standing work
    // (`HomeView.standingCards` -> `HomeStandingCard(.carried)`); the redesign screen drew
    // `EmptyView()` for the whole earn-back and only spoke at day seven. These three values are
    // the same three the shipped `.carried` card renders, formatted by `RedesignHomeMapping`
    // through the same `CopyBank.Home` formats. Defaults are the ABSENT values ("" / 0), so a
    // fixture that does not set them draws no card and no track.

    /// "1,100 of 1,500 steps" — `CopyBank.Home.carriedProgressFormat` over today's delivered
    /// count and the daily obligation with its unit (`LedgerNarrative.movementPhrase`).
    var carriedProgressLabel: String = ""
    /// delivered / target, for the 5pt track (`Tithe Tabs.dc.html:247-249`). Never a fabricated
    /// fraction: it is 0 exactly when there is nothing carried.
    var carriedProgressFraction: Double = 0
    /// "2 days remaining" — `CopyBank.Home.carriedWindowFormat`.
    var carriedDaysRemainingLabel: String = ""
    /// Fix round 1 (ruling R-AB). "delivered" and "Carried" were literals inside the screen file;
    /// they are `CopyBank.Home.deliveredCaption` / `.carriedLabel` and arrive here as DATA, like
    /// every other string on this type. Defaults empty, which draws nothing — the card itself is
    /// gated on `hasCarriedProgress`, so the two are never read apart.
    var carriedDeliveredLabel: String = ""
    /// `CopyBank.Home.carriedLabel` — the card's tracked-caps micro value.
    var carriedEyebrowLabel: String = ""

    // MARK: the upcoming cell (row A5; ruling R-C)
    //
    // `Tithe Commit Flow.dc.html:113-117` draws it, `:532-534` values it; `05-home.md:56-58`
    // specifies it for the Home standard variant. A scheduled session more than an hour out was
    // invisible on Home before this.

    /// The scheduled session's own line — "Thursday 8:00 PM to 10:00 PM": weekday, start, "to",
    /// end, the prototype's own shape (`Tithe Commit Flow.dc.html:113-117`), composed by
    /// `RedesignHomeMapping.upcomingTitle(start:end:)`.
    ///
    /// CORRECTED 2026-09-15 (fix round 2, ruling R-AF). This said the line came "from the SHIPPED
    /// `HomeView.upcomingTimeLine(start:end:)` so the two routes cannot state the same session
    /// two different ways". That was true of round 0 and stopped being true in fix round 1: the
    /// shipped formatter renders a clock interval with NO DAY, and Home surfaces an upcoming
    /// session for a full 24 hours, so the member could not tell tonight from tomorrow night
    /// (ruling R-X). The shipped card's own line is unchanged; this one carries the day it omits.
    var upcomingTitle: String = ""
    // Step 2, Task 12 (Task 11 review): `upcomingNote` ("$25 to Future if it ends early") is
    // deleted with its mapping arm. The shipped route never passed it a stake (FD-D-B2-a), the
    // board and her v2 draw the card as two lines, and its template named a path.

    // MARK: the obligation cards' path (plan 2026-09-21-home-gift-card, Task 1; STAGED, unlanded)

    /// True when the record the outstanding or settled card states is a GIFT (`.cause`;
    /// `ObligationSurface.swift:21` admits it). The screen reads it to choose between Future's
    /// words, unchanged, and the gift's, which are PROPOSED (P-64a, P-65a, P-66a; not approved).
    /// A `var` with the absent default, like every optional value above it on this type: a `let`
    /// with an inline default would leave the synthesized memberwise init, so this is the form
    /// that keeps every fixture call site (`ScreenFixtures`, `HomeSeed`) unchanged and drawing
    /// Future's words exactly as before.
    var obligationIsGift: Bool = false

    // MARK: the destination (Task 4b; step 2 rulings, addendum 36; D6)

    /// The one destination string every destination line on Home fills (P-97 "to %@", P-101,
    /// P-104, P-106, P-115). Live: `DestinationNaming.destination(...)`, resolved once per render
    /// in `HomeView`. Final review fix (2026-09-29): the default is the rulings' own fallback
    /// (`DestinationNaming.noAccountFallback`), never a bank's name; the fixture routes pass the
    /// name her v2 screens draw explicitly (`ScreenFixtures.homeDestination`).
    var destination: String = DestinationNaming.noAccountFallback

    /// Step 2, Task 9 (H3's stake cell, P-101 "to %@ if ended early"). The destination of the
    /// member's CURRENT path, resolved by `HomeView` through the same `DestinationNaming
    /// .destination` with `onboardingState.selectedMethod`, not with the surfaced record's method:
    /// the stake is what ending THIS session would move, and a gift record receding while a Future
    /// session runs must not name the charity (Task 5 review). Same default as above.
    var stakeDestination: String = DestinationNaming.noAccountFallback

    // MARK: the record card's comparison line (step 2, Task 8; P-108)

    /// P-108, "38h 2m in August": last month's reclaimed time and its month, composed by
    /// `RedesignHomeMapping.recordComparisonLine`. Her rule ("Comparison line"): "Whenever both
    /// months have data, P-108 ("%@ in %@") shows on the record card, on every Home state that has
    /// one." Empty (the default) when either month has none, and then no line is drawn. H2 and H2b
    /// draw it from Task 8, H4 and H5 from Task 9 (`HomeRecordCard`); the remaining states' cards
    /// move to it in Tasks 10 to 12 (they still draw `reclaimedComparisonLabel` today).
    var recordComparisonLabel: String = ""

    // MARK: H11's "Where it redirects" and its insight line (step 2, Task 12)

    /// The module's cells, read from the month's records by `RedesignHomeMapping.redirects`. Empty
    /// (the default) is the absent module: her rule, "With no records, the module is absent."
    var redirectCells: [RedirectCell] = []
    /// The one insight line under the module ("Tuesdays are your most focused day."): the first
    /// line of `RedesignClarityMapping.insights(patternLine:)`, Clarity's own string path. Empty
    /// (the default) draws nothing.
    var insightLine: String = ""

    /// Do-NOT #8: an absent module DISAPPEARS. Nothing here is drawn as a zero.
    var hasCarriedProgress: Bool { !carriedProgressLabel.isEmpty }
    var hasUpcoming: Bool { !upcomingTitle.isEmpty }
    var hasRedirects: Bool { !redirectCells.isEmpty }
    var hasInsight: Bool { !insightLine.isEmpty }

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
