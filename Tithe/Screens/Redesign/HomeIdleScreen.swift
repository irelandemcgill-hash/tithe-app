import SwiftUI

// MARK: - HomeIdleScreen
//
// H11, the everyday Home (step 2, Task 12). The build reference is the founder's v2
// `.planning/proposals/2026-09-29-step2-visuals/rulings-v2/H11 Idle.jpg`, the numbers the handoff
// board's H11 markup (`design_handoff_tithe_launch/boards/Home Workbench.dc.html`, "H11 Idle full"
// and "H11 Carried"; pictures `screenshots/home/H11 Idle full.png` and `H11 Carried.png`).
//
// One scrolling column at the screen's width:
//   1. the photograph slot (`homePhoto-h11f`, 420pt; `homePhoto-h11c`, 340pt, behind a carried
//      standing) under the board's gradient, with the date at `top:58px`;
//   2. at `margin-top:-56px`, `gap:16px`: "Decide / where your / attention goes." (Bold 46; 44 on
//      the carried frame), "And what it’s worth." (Roman 22 at 75%; 20 on the carried frame), the
//      glass "Start reclaiming" (`margin-top:8px` on the idle frame), and, when a Fitness standing
//      is carried, its card under the pill ("Carried standing sits directly under the CTA, above
//      the record");
//   3. at `padding-top:40px`, `gap:28px`: the record card (Bold 52, her "Comparison line" rule:
//      P-108 when both months have data), "Where it redirects" (`HomeRedirectsModule`, absent with
//      no records), the one insight line (Clarity's weekday line, absent when there is none), and
//      the Upcoming card with the red edge (absent without a scheduled session).
// Every module is absent rather than zero (Do-NOT #8). The header is the date alone.
//
// HEADER (Step 2, Playbook chrome): every Home state draws the date alone, through the shared
// `RedesignHomeDateHeader` at its shared `top` (58pt; this screen drew 64 until Task 12).
struct HomeIdleScreen: View {

    // Data parameters, not a direct `ScreenFixtures` reference: this screen is production code
    // and must compile in Release, where `ScreenFixtures` (`#if DEBUG`) does not exist. The
    // defaults are the fixture's own numbers as plain literals; `DebugScreenRouter` passes
    // `ScreenFixtures.*` explicitly, so the capture is provably fixture-driven.
    var dateLabel: String = "Thursday 28 August"
    var reclaimedValueLabel: String = "42h 18m"
    /// P-108 ("38h 2m in August"), `RedesignHomeContent.recordComparisonLabel`: empty unless both
    /// months have data, and then the card draws no line.
    var comparisonLabel: String = "38h 2m in August"
    /// Plan 4, Task 1 (G4): the pill's action, default no-op so the fixture route is unchanged;
    /// the container passes the shipped `beginSetupFlow`.
    var startReclaiming: () -> Void = {}
    /// Plan 4, Task 1 (G6, ruling H2): in the shipped tab shell the real bar is the one
    /// functional bar, so the drawn one is omitted there; the fixture route keeps it.
    var showsTabBar: Bool = true
    /// Obligation plan Task 0 (must-fix 18): true in the shipped tab shell, where the outer
    /// `.ignoresSafeArea()` below must leave the bottom inset alone so the column clears the real
    /// tab bar; false (default) on the fixture route.
    var respectsBottomInset: Bool = false
    /// Fix plan A Task 2 (row A3, rulings A-2 / R-B): the one-render obligation notice, one
    /// caption line. Empty draws nothing.
    var notice: String = ""
    /// Fix wave (ruling W-1, 2026-09-16). Called from the caption's own `.onAppear`, inside the
    /// `notice.isEmpty` gate, so it fires when a member can actually see the line.
    var onNoticeShown: () -> Void = {}
    /// Fix plan A Task 2, fix round 1 (row A4, ruling R-AA). The carried Fitness standing. ABSENT
    /// BY DEFAULT: an empty `carriedProgressLabel` draws no card. The five values are
    /// `RedesignHomeContent`'s own, handed through `RedesignHomeFlow`.
    var carriedProgressLabel: String = ""
    var carriedDeliveredLabel: String = ""
    var carriedProgressFraction: Double = 0
    var carriedDaysRemainingLabel: String = ""
    var carriedEyebrowLabel: String = ""
    /// Step 2, Task 12: "Where it redirects", read from records (`RedesignHomeMapping.redirects`).
    /// Empty is the absent module.
    var redirectCells: [RedirectCell] = []
    /// Step 2, Task 12: Clarity's one insight line. Empty draws nothing.
    var insightLine: String = ""
    /// Step 2, Task 12: the Upcoming card's slot. Empty draws no card.
    var upcomingTitle: String = ""
    /// The Upcoming card's reach to the Schedule tab (`RedesignHomeActions.viewTerms`).
    var viewUpcoming: () -> Void = {}

    private var hasCarriedStanding: Bool { !carriedProgressLabel.isEmpty }

    /// Step 2, Task 6: H11's two photographs. `homePhoto-h11c` behind a carried Fitness standing,
    /// `homePhoto-h11f` otherwise (`RedesignHomeScreen.photoAsset`).
    private var photoAssetName: String? {
        RedesignHomeScreen.photoAsset(for: .idle, standing: hasCarriedStanding ? .carried : .none)
    }

    /// The board draws the two H11 frames at two sizes: the full idle page with a 420pt slot, a
    /// 46pt statement and a 22pt sub; the carried frame with a 340pt slot, 44 and 20. Pure, so the
    /// fork pins without a render.
    ///
    /// Fix round 1 (controller: "H11 carried sits 5-6pt low"): the two gaps around the sub line are
    /// per frame, the board's `gap:16px` (and the idle pill's `margin-top:8px`) corrected by what
    /// was measured against the board pictures, because this build draws the statement at its
    /// natural 1.0 line (0.02em per line taller than the board's 0.98) and the sub in a 1.20 or 1.35
    /// box where the board's is 1.30. See `Metrics.idleStatementToSub` and its three siblings.
    struct Frame: Equatable {
        let photoSlotHeight: CGFloat
        let photoOffsetY: CGFloat
        let isCarried: Bool
        let statementToSub: CGFloat
        let subToPill: CGFloat

        static func `for`(carried: Bool) -> Frame {
            carried
                ? Frame(photoSlotHeight: Metrics.carriedPhotoSlot, photoOffsetY: Metrics.carriedPhotoOffsetY, isCarried: true,
                        statementToSub: Metrics.carriedStatementToSub, subToPill: Metrics.carriedSubToPill)
                : Frame(photoSlotHeight: Metrics.idlePhotoSlot, photoOffsetY: 0, isCarried: false,
                        statementToSub: Metrics.idleStatementToSub, subToPill: Metrics.idleSubToPill)
        }
    }

    private var frame: Frame { .for(carried: hasCarriedStanding) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheDark.homeGround.ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                column
            }
            .scrollBounceBehavior(.basedOnSize)

            if showsTabBar {
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    TitheTabBar(active: .home, style: .standard)
                }
                .ignoresSafeArea(edges: .bottom)
            }
        }
        .ignoresSafeArea(edges: respectsBottomInset ? [.top, .horizontal] : .all)
        .preferredColorScheme(.dark)
    }

    private var column: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                HomeBoardPhoto(assetName: photoAssetName, height: frame.photoSlotHeight,
                               verticalOffset: frame.photoOffsetY)
                RedesignHomeDateHeader(label: dateLabel)
                    .padding(.top, RedesignHomeDateHeader.top)
                    .padding(.leading, Metrics.gutter)
            }

            heroColumn
                .padding(.top, -Metrics.heroOverlap)
                .padding(.horizontal, Metrics.gutter)

            noticeLine

            recordSection
                .padding(.top, Metrics.recordSectionTop)
                .padding(.horizontal, Metrics.gutter)

            // The drawn bar (fixture) or the shipped one (live) floats over the column; the column
            // ends the bar's height below its last module so that module can scroll clear of it.
            Spacer().frame(height: TitheTabBar.Metrics.height(for: .standard) + Metrics.bottomClearance)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    // MARK: - The statement, the pill and the carried standing

    private var heroColumn: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Copy.heroLine)
                .font(frame.isCarried ? TitheTypography.displayHeadline : TitheTypography.homeStatementHeadline)
                .tracking(frame.isCarried ? TitheTypography.RedesignTracking.homeSoonHeadline
                                          : TitheTypography.RedesignTracking.homeStatementHeadline)
                .foregroundStyle(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Spacer().frame(height: frame.statementToSub)
            subLine
            Spacer().frame(height: frame.subToPill)
            // Fix round 1 (ruling R-Y). The container passes `HomeView.beginSetupFlow`, which
            // plays `TitheHaptics.action()` itself; the pill defers rather than double-firing.
            // The board's glass tone.
            TithePillButton(Copy.startCTA, style: .glass, haptic: .none, action: startReclaiming)
            // Row A4 (ruling R-AA): the one drawing, under the pill, absent when nothing is carried.
            if hasCarriedStanding {
                HomeCarriedStandingCard(
                    progressLabel: carriedProgressLabel,
                    deliveredLabel: carriedDeliveredLabel,
                    fraction: carriedProgressFraction,
                    daysRemainingLabel: carriedDaysRemainingLabel,
                    eyebrowLabel: carriedEyebrowLabel
                )
                .padding(.top, Metrics.heroGap + Metrics.carriedCardExtraTop)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var subLine: some View {
        if frame.isCarried {
            Text(Copy.subLine)
                .font(TitheTypography.homeStatementBody)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.homeStatementBody)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            Text(Copy.subLine)
                .font(TitheTypography.homeIdleSub)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.homeSettledLine)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - The record, the module, the insight, the upcoming card

    private var recordSection: some View {
        VStack(alignment: .leading, spacing: Metrics.recordSectionGap) {
            if RedesignHomeContent.showsReclaimedBlock(value: reclaimedValueLabel) {
                HomeRecordCard(figure: reclaimedValueLabel, comparison: comparisonLabel, isDisplay: true)
            }
            if !redirectCells.isEmpty {
                HomeRedirectsModule(cells: redirectCells)
            }
            if !insightLine.isEmpty {
                // "Type only: reflection" (the board's surface grammar): no container.
                Text(insightLine)
                    .font(TitheTypography.homeInsightLine)
                    .tracking(TitheTypography.RedesignTracking.homeInsightLine)
                    .foregroundStyle(TitheDark.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, Metrics.insightPadV)
            }
            if !upcomingTitle.isEmpty {
                HomeScheduledCard(title: upcomingTitle, action: viewUpcoming)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Row A3 (rulings A-2, R-B). ONE caption line, `TitheDark.ink62` / `subtitleSmall`, under the
    /// pill — never a modal, never a control. Same view, same tokens as
    /// `RedesignHomeScreen.noticeLine`.
    @ViewBuilder
    private var noticeLine: some View {
        if !notice.isEmpty {
            Text(notice)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheDark.ink62)
                .titheLineBox(.subtitleSmall)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Metrics.gutter)
                .padding(.top, Metrics.noticeTopGap)
                .accessibilityLabel(notice)
                // Fix wave (ruling W-1, 2026-09-16). The render half of the latch: the caption
                // reports its own appearance, and only then may `HomeView.refresh()` retire the
                // notice. Inside the gate, so an absent caption reports nothing.
                .onAppear(perform: onNoticeShown)
        }
    }

    // MARK: - Locked copy

    private enum Copy {
        /// "Decide where your attention goes." (`Tithe Commit Flow.dc.html:68`; the board's H11).
        /// The embedded newlines are a LAYOUT decision, not a copy change: they pin the board's
        /// and her v2's wrap ("Decide" / "where your" / "attention goes.").
        static let heroLine = "Decide\nwhere your\nattention goes."
        /// Curly apostrophe (U+2019), verbatim from the source's `’`.
        static let subLine = "And what it\u{2019}s worth."
        static let startCTA = "Start reclaiming"
    }

    // MARK: - Metrics (`Home Workbench.dc.html`, H11 Idle full and H11 Carried)

    enum Metrics {
        /// `padding:0 28px`, the handoff's column.
        static let gutter: CGFloat = 28
        /// The photograph slots: `height:420px` (idle), `height:340px` (carried).
        static let idlePhotoSlot: CGFloat = 420
        static let carriedPhotoSlot: CGFloat = 340
        /// `homePhoto-h11c` in its slot: `user-map.json` gives h11c `view.y` -25.2 (the board
        /// editor's units, which did not reproduce the picture for h9 in Task 6). Matched against
        /// `H11 Carried.png` at every offset (2026-09-29, grayscale correlation 0.9989): the
        /// photograph sits 86pt above its centred fill. h11f matches centred (0.9994).
        static let carriedPhotoOffsetY: CGFloat = -86
        /// The column's `margin-top:-56px` over the slot, plus 1pt: the statement's first line drew
        /// 0.7pt (idle) and 1.2pt (carried) below the board's (fix round 1, measured on
        /// `H11 Idle full.png` and `H11 Carried.png`).
        static let heroOverlap: CGFloat = 56 + 1
        /// The column's `gap:16px`, and the pill's own `margin-top:8px` on the idle frame.
        static let heroGap: CGFloat = 16
        static let pillExtraTop: CGFloat = 8
        /// Fix round 1, measured at 402pt against the board pictures (ink rows; before: idle sub
        /// +2.2pt, pill +0.3; carried sub +3.7, pill +4.0, card +4.0). The statement's three lines
        /// at the natural 1.0 line run 0.02em each taller than the board's 0.98 (2.8pt at 46, 2.6 at
        /// 44); the idle sub's 1.20 box is 2.2pt shorter than the board's 22/1.3, the carried sub's
        /// 1.35 box 1pt taller than its 20/1.3. After the 1pt lift above, these put the sub and the
        /// pill on the board's rows: idle 16 - 1.2 and 16 + 8 + 1.9; carried 16 - 2.7 and 16 - 0.3.
        static let idleStatementToSub: CGFloat = heroGap - 1.2
        static let idleSubToPill: CGFloat = heroGap + pillExtraTop + 1.9
        static let carriedStatementToSub: CGFloat = heroGap - 2.7
        static let carriedSubToPill: CGFloat = heroGap - 0.3
        /// The carried card's own `margin-top:8px` on the column's gap.
        static let carriedCardExtraTop: CGFloat = 8
        /// The record section: `padding:40px 28px 0;gap:28px`.
        static let recordSectionTop: CGFloat = 40
        static let recordSectionGap: CGFloat = 28
        /// The insight line's own `padding:8px 0`.
        static let insightPadV: CGFloat = 8
        /// The board's `margin-top:36px` above its bar.
        static let bottomClearance: CGFloat = 36
        /// The notice caption's gap under the pill, the standard screen's 18.
        static let noticeTopGap: CGFloat = 18
    }
}

#Preview("homeIdle") {
    HomeIdleScreen()
}
