import SwiftUI

// MARK: - HomeSoonScreen / HomeReclaimedScreen
//
// Step 2, Task 9 (2026-09-29). H4 "Starting soon" and H5 "Came back to you", rebuilt to the handoff
// board (`design_handoff_tithe_launch/boards/Home Workbench.dc.html`; the pictures
// `screenshots/home/H4 Starting soon.png` and `H5 Came back to you.png`) and the founder's rulings
// (`revision.md`): H4 "P-102 and P-103. "View terms" opens the Schedule tab." H5 "P-108 comparison
// line. The "moved to Future, pending" widget is removed."
//
// Until this task both drew the retired Commit Flow variant (`Tithe Commit Flow.dc.html`'s
// `isHomeish` block): a 620pt photograph under a sliding record sheet with a drag handle, the
// hero bottom-anchored over it, and on H5 a butter widget. The board draws neither sheet nor
// widget: the photograph in a 400pt slot, one column from 344pt (`margin-top:-56px`, `gap:18px`),
// the headline, the sub line, H4's "View terms", then the record card (`margin-top:14px`).
//
// BOUNDARY: router-only visual; built from `Tithe/Components/Redesign/` primitives and the shared
// Home views in `HomeScreen.swift` (`RedesignHomeDateHeader`, `HomeBoardPhoto`, `HomeRecordCard`,
// `HomeQuietLink`).
struct HomeSoonScreen: View {
    let dateLabel: String
    let heroLine: String
    let subLine: String
    let reclaimedValueLabel: String
    /// P-108 ("38h 2m in August"), empty unless both months have data.
    let comparisonLabel: String
    /// Plan 4, Task 1 (G4): the "View terms" link's action, default no-op (fixture route
    /// unchanged). Step 2, Task 9: the container passes the Schedule tab (her H4 ruling).
    var viewTerms: () -> Void = {}
    /// Plan 4, Task 1 (G6, ruling H2).
    var showsTabBar: Bool = true
    /// Obligation plan Task 0 (must-fix 18): true in the shipped tab shell, false (default) on
    /// the fixture route. Threaded straight through to `HomeCommitFlowLayout`.
    var respectsBottomInset: Bool = false
    /// Fix plan A Task 2, fix round 2 (row A3, ruling R-AD). The one-render obligation notice, a
    /// caption in the column, empty by default so the fixture capture does not move. Threaded to
    /// `HomeCommitFlowLayout`.
    var notice: String = ""
    /// Fix wave (ruling W-1, 2026-09-16). Called from the caption's own `.onAppear`, inside the
    /// `notice.isEmpty` gate, so it fires when a member can actually see the line and never when
    /// the caption is absent. `HomeView.refresh()` retires a notice only once this has been
    /// reported. No-op by default, which is every fixture capture.
    var onNoticeShown: () -> Void = {}

    var body: some View {
        HomeCommitFlowLayout(
            dateLabel: dateLabel,
            heroLine: heroLine,
            hero: .soon,
            subLine: subLine,
            cta: .viewTermsLink,
            photoAssetName: RedesignHomeScreen.photoAsset(for: .startingSoon),
            notice: notice,
            onNoticeShown: onNoticeShown,
            reclaimedValueLabel: reclaimedValueLabel,
            comparisonLabel: comparisonLabel,
            viewTerms: viewTerms,
            showsTabBar: showsTabBar,
            respectsBottomInset: respectsBottomInset
        )
    }
}

struct HomeReclaimedScreen: View {
    let dateLabel: String
    let heroLine: String
    /// The `after` state's own sub line — the session's REAL finish time, composed by
    /// `RedesignHomeMapping.reclaimedSubLine(endedAt:)` from the recorded session's `endedAt`
    /// stamp and handed in by `RedesignHomeFlow`.
    ///
    /// D-1 (copy test, Task 3; FD-85, 2026-09-16). This parameter carried the prototype's own
    /// fixture literal as its DEFAULT, and the live route never overrode it — so every member who
    /// finished a session was told the same fabricated time. The default is EMPTY and an empty sub
    /// line draws NO LINE: a missing stamp shows nothing, never a fabricated time.
    var subLine: String = ""
    let reclaimedValueLabel: String
    /// P-108 ("38h 2m in August"), empty unless both months have data.
    let comparisonLabel: String
    /// Plan 4, Task 1 (G6, ruling H2).
    var showsTabBar: Bool = true
    /// Obligation plan Task 0 (must-fix 18): true in the shipped tab shell, false (default) on
    /// the fixture route. Threaded straight through to `HomeCommitFlowLayout`.
    var respectsBottomInset: Bool = false
    /// Fix round 2 (ruling R-AD) — see `HomeSoonScreen.notice`.
    var notice: String = ""
    /// Fix wave (ruling W-1, 2026-09-16) — see `HomeSoonScreen.onNoticeShown`.
    var onNoticeShown: () -> Void = {}

    var body: some View {
        HomeCommitFlowLayout(
            dateLabel: dateLabel,
            heroLine: heroLine,
            hero: .reclaimed,
            subLine: subLine,
            cta: .none,
            photoAssetName: RedesignHomeScreen.photoAsset(for: .justReclaimed),
            notice: notice,
            onNoticeShown: onNoticeShown,
            reclaimedValueLabel: reclaimedValueLabel,
            comparisonLabel: comparisonLabel,
            showsTabBar: showsTabBar,
            respectsBottomInset: respectsBottomInset
        )
    }
}

/// The shared layout for H4 and H5 (the board draws them as one pattern): the photograph slot, the
/// date, one top-anchored column. What varies at the call site is the headline's size, the
/// "View terms" link, and the photograph.
struct HomeCommitFlowLayout: View {
    enum CTAKind { case none, viewTermsLink }

    /// The headline's rung. The board draws H4 at Bold 44 and H5 at Bold 46, both `line-height:
    /// 0.98;letter-spacing:-0.03em`; drawn at the faces' natural 1.0 line (0.9pt a line taller than
    /// the markup, as H1's statement is, `homeStatementHeadline`'s note).
    enum Hero {
        case soon, reclaimed

        var font: Font {
            switch self {
            case .soon: return TitheTypography.displayHeadline
            case .reclaimed: return TitheTypography.homeStatementHeadline
            }
        }

        var tracking: CGFloat {
            switch self {
            case .soon: return TitheTypography.RedesignTracking.homeSoonHeadline
            case .reclaimed: return TitheTypography.RedesignTracking.homeStatementHeadline
            }
        }
    }

    let dateLabel: String
    let heroLine: String
    let hero: Hero
    let subLine: String
    let cta: CTAKind
    /// Step 2, Task 6: this layout serves two states, each with its own photograph (H4 and H5).
    let photoAssetName: String?
    /// Fix round 2 (ruling R-AD). The one-render obligation notice, drawn as ONE caption line in
    /// the column — the same view and the same tokens as `HomeIdleScreen.noticeLine` and
    /// `RedesignHomeScreen.noticeLine`. Empty draws nothing, which is both fixture captures.
    var notice: String = ""
    /// Fix wave (ruling W-1, 2026-09-16). Called from the caption's own `.onAppear`, inside the
    /// `notice.isEmpty` gate, so it fires when a member can actually see the line and never when
    /// the caption is absent. No-op by default, which is every fixture capture.
    var onNoticeShown: () -> Void = {}
    let reclaimedValueLabel: String
    let comparisonLabel: String
    /// Plan 4, Task 1 (G4, G6): the terms link's action and whether the drawn bar renders.
    var viewTerms: () -> Void = {}
    var showsTabBar: Bool = true
    /// Obligation plan Task 0 (must-fix 18): true in the shipped tab shell, where the outer
    /// `.ignoresSafeArea()` below must leave the bottom inset alone so the column clears the real
    /// tab bar; false (default) on the fixture route.
    var respectsBottomInset: Bool = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheDark.ground.ignoresSafeArea()

            HomeBoardPhoto(assetName: photoAssetName, height: Metrics.photoHeight)
                .frame(maxHeight: .infinity, alignment: .top)
                .allowsHitTesting(false)

            // One scrolling column: at 100% text it fits above the bar and does not bounce; at an
            // accessibility size the record card stays reachable.
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    RedesignHomeDateHeader(label: dateLabel)
                        .padding(.top, RedesignHomeDateHeader.top)
                    Spacer().frame(height: Metrics.headerToColumn)
                    column
                }
                .padding(.horizontal, Metrics.gutter)
                .padding(.bottom, Metrics.columnBottom)
                .frame(maxWidth: .infinity, alignment: .topLeading)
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

    /// The board's column (`gap:18px`): the headline, the sub line (Roman 20 / 1.35 at 75%),
    /// H4's "View terms", the notice caption when there is one, then the record card with its
    /// own extra `margin-top:14px`.
    private var column: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(heroLine)
                .font(hero.font)
                .tracking(hero.tracking)
                .foregroundStyle(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            // D-1 (copy test, Task 3; FD-85, 2026-09-16). An empty sub line draws NO LINE: a
            // member with no recorded end stamp reads nothing here rather than a fabricated time.
            // The column is top-anchored now, so the empty slot simply collapses.
            if !subLine.isEmpty {
                Spacer().frame(height: Metrics.gap)
                Text(subLine)
                    .font(TitheTypography.homeStatementBody)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.homeStatementBody)
                    .fixedSize(horizontal: false, vertical: true)
            }
            switch cta {
            case .none:
                EmptyView()
            case .viewTermsLink:
                Spacer().frame(height: Metrics.gap)
                HomeQuietLink(title: RedesignHomeScreen.viewTermsTitle, action: viewTerms)
            }
            noticeLine
            if RedesignHomeContent.showsReclaimedBlock(value: reclaimedValueLabel) {
                Spacer().frame(height: Metrics.gap + Metrics.recordCardTopMargin)
                HomeRecordCard(figure: reclaimedValueLabel, comparison: comparisonLabel)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Fix round 2 (ruling R-AD). ONE caption line, `TitheDark.ink62` / `subtitleSmall`, in the
    /// column — never a modal, never a control. The same view as `HomeIdleScreen.noticeLine` and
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
                .padding(.top, Metrics.gap)
                .accessibilityLabel(notice)
                // Fix wave (ruling W-1, 2026-09-16). The render half of the latch: the caption
                // reports its own appearance, and only then may `HomeView.refresh()` retire the
                // notice. Inside the gate, so an absent caption reports nothing.
                .onAppear(perform: onNoticeShown)
        }
    }

    /// The board's H4 and H5 geometry (`Home Workbench.dc.html`, 2026-09-29).
    enum Metrics {
        /// `position:relative;height:400px` — the photograph's slot.
        static let photoHeight: CGFloat = 400
        /// The column's `padding:0 28px`, the shared Home gutter.
        static let gutter: CGFloat = 28
        /// The column starts at 400 - 56 = 344pt (`margin-top:-56px`).
        static let contentTop: CGFloat = 344
        static let headerToColumn: CGFloat = contentTop - RedesignHomeDateHeader.top
            - TitheTypography.LineBox.microValue.height
        /// `gap:18px` between the column's elements.
        static let gap: CGFloat = 18
        /// The record card's own `margin-top:14px`, on top of the gap.
        static let recordCardTopMargin: CGFloat = 14
        /// Air under the record card, so it never sits flush on the bar when the column scrolls.
        static let columnBottom: CGFloat = 28
    }
}

// `#Preview` is NOT implicitly DEBUG-only — it expands in Release too, so a preview
// that names the `#if DEBUG` `ScreenFixtures` breaks the Release build exactly the way
// a property default did. The previews stay fixture-driven; the fence is what keeps
// them out of Release (integration plan Part 1, Task 1).
#if DEBUG
#Preview("homeSoon") {
    HomeSoonScreen(
        dateLabel: ScreenFixtures.dateLabel,
        heroLine: ScreenFixtures.homeSoonHeroLine,
        subLine: ScreenFixtures.homeSoonSubLine,
        reclaimedValueLabel: ScreenFixtures.reclaimedThisMonth.label,
        comparisonLabel: ScreenFixtures.recordComparisonLabel
    )
}

#Preview("homeReclaimed") {
    HomeReclaimedScreen(
        dateLabel: ScreenFixtures.dateLabel,
        heroLine: ScreenFixtures.homeReclaimedHeroLine,
        subLine: ScreenFixtures.homeReclaimedSubLine,
        reclaimedValueLabel: ScreenFixtures.homeReclaimedMonthLabel,
        comparisonLabel: ScreenFixtures.recordComparisonLabel
    )
}
#endif
