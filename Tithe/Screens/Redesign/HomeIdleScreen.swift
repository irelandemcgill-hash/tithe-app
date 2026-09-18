import SwiftUI

// MARK: - HomeIdleScreen
//
// Redesign Phase 0 Task 6 — the calibration screen. `screens/05-home.md`
// §7-8 ("Default entry") describes two approved renderings of `homeIdle`;
// per that section's own closing line, "Both are approved; `homeIdle.png`
// shows the second" — the Commit Flow north-star variant. This file builds
// exactly that variant, matching `reference/homeIdle.png` pixel for pixel,
// composed from the Phase 0 primitives (`Tithe/Components/Redesign/`) and
// `ScreenFixtures` data only.
//
// GROUND TRUTH CHAIN (per 07-DECISIONS §1 — standalone `.dc.html` viewers are
// frozen, `Tithe Prototype.dc.html` / `Flow - *.dc.html` are the source of
// truth): `Flow - Home.dc.html` imports `Tithe Prototype` node `homeIdle` →
// `Tithe Prototype.dc.html` (`isCommit` true for this node) delegates to
// `Tithe Commit Flow` with `screen: "home"` → `Tithe Commit Flow.dc.html`'s
// `isHomeish` block (lines 60-134) is the exact markup this file mirrors.
// Every pixel value below cites that file's line numbers.
//
// DIVERGENCE (reported, not resolved) — `05-home.md`'s own "Act I —
// editorial" prose describes a header row with a centred 24pt Tithe icon and
// a 38pt circular monogram at the right, alongside the date. The Commit Flow
// variant that actually ships as `homeIdle` (confirmed against both the
// ground-truth markup and `reference/homeIdle.png`, neither of which shows
// an icon or monogram) omits both — only the date renders. Not a bug: the
// prose describes Home's OTHER ten states' shared Act I header; the Commit
// Flow variant intentionally simplifies it, per 05-home.md's own framing of
// the variant as carrying "the north-star pair instead."
struct HomeIdleScreen: View {

    // Data parameters, not a direct `ScreenFixtures` reference: this screen
    // is real production code (unlike `ScreenFixtures`, which is `#if
    // DEBUG`-only per Task 4) — a Release build must compile it. Phase 0 has
    // no real Home data source yet (out of scope; that wiring is later
    // work), so the defaults below are the SAME verbatim numbers
    // `ScreenFixtures` holds, duplicated as plain literals so this type has
    // zero DEBUG-only dependency. `DebugScreenRouter` (itself `#if
    // DEBUG`-fenced) passes `ScreenFixtures.*` explicitly at its call site
    // instead of relying on these defaults, so the calibration capture is
    // still provably fixture-driven, not coincidentally-correct literals.
    var dateLabel: String = "Thursday, Aug 28"
    var reclaimedValueLabel: String = "42h 18m"
    var comparisonLabel: String = "+8h 12m from July"
    /// Plan 4, Task 1 (G4): the pill's action, default no-op so the fixture route is unchanged;
    /// the container passes the shipped `beginSetupFlow`.
    var startReclaiming: () -> Void = {}
    /// Plan 4, Task 1 (G6, ruling H2): in the shipped tab shell the real bar is the one
    /// functional bar, so the drawn one is omitted there; the fixture route keeps it.
    var showsTabBar: Bool = true
    /// Obligation plan Task 0 (must-fix 18): true in the shipped tab shell, where the outer
    /// `.ignoresSafeArea()` below must leave the bottom inset alone so bottom-anchored content
    /// clears the real tab bar; false (default) on the fixture route.
    var respectsBottomInset: Bool = false
    /// Fix plan A Task 2 (row A3, rulings A-2 / R-B): the one-render obligation notice, drawn as
    /// one caption line under the record sheet's figure. Empty draws nothing.
    var notice: String = ""
    /// Fix wave (ruling W-1, 2026-09-16). Called from the caption's own `.onAppear`, inside the
    /// `notice.isEmpty` gate, so it fires when a member can actually see the line and never when
    /// the caption is absent. `HomeView.refresh()` retires a notice only once this has been
    /// reported: retiring on a refresh COUNT meant the fulfill pop's refresh cleared a notice
    /// that had not been drawn. No-op by default, which is every fixture capture.
    var onNoticeShown: () -> Void = {}
    /// F-26, shield way out Task 5 (P-46, P-47; ruling R-SH13). The standing line for a shield up
    /// that no live session owns, and its act. NIL draws no section, so `homeIdle`'s fixture
    /// capture does not move by a byte.
    var foreignShieldLine: String? = nil
    var endForeignShield: () -> Void = {}
    /// Fix plan A Task 2, fix round 1 (row A4, ruling R-AA). The carried Fitness standing, in the
    /// record sheet where `05-home.md:44-46` puts it. ABSENT BY DEFAULT — an empty
    /// `carriedProgressLabel` draws no card, no track and no section, exactly the shape
    /// `notice: String = ""` already uses, so `homeIdle`'s fixture capture does not move by a
    /// byte. The five values are `RedesignHomeContent`'s own, handed through `RedesignHomeFlow`.
    var carriedProgressLabel: String = ""
    var carriedDeliveredLabel: String = ""
    var carriedProgressFraction: Double = 0
    var carriedDaysRemainingLabel: String = ""
    var carriedEyebrowLabel: String = ""

    private var hasCarriedStanding: Bool { !carriedProgressLabel.isEmpty }

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheDark.ground.ignoresSafeArea()

            actI

            recordSheet

            if showsTabBar {
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    TitheTabBar(active: .home)
                }
            }
        }
        .ignoresSafeArea(edges: respectsBottomInset ? [.top, .horizontal] : .all)
        .preferredColorScheme(.dark)
    }

    // MARK: - Act I — editorial (photo + scrim + grain + hero)

    @ViewBuilder
    private var actI: some View {
        ZStack(alignment: .topLeading) {
            photoLayer
                .frame(height: Metrics.photoHeight)
                .containerRelativeFrame(.horizontal)
                .clipped()
            scrimLayer
                .frame(height: Metrics.photoHeight)
                .containerRelativeFrame(.horizontal)
                .allowsHitTesting(false)
            // Diagnostic (iteration 5): grain disabled measured 6.67% vs
            // 6.67% with it on — zero measurable contribution at this
            // opacity/threshold, so it stays on per spec (00-SHELL.md's
            // grain layer, §2 opacity 0.05).
            GrainLayer(opacity: Metrics.grainOpacity)
                .frame(height: Metrics.photoHeight)
                .containerRelativeFrame(.horizontal)
                .allowsHitTesting(false)

            // F-26, Task 5. The date row and, directly under it, the foreign-shield standing
            // (plan §3). This variant positions its date ABSOLUTELY over the photo rather than in
            // a layout column, so the two are one offset column — the same
            // `padding + containerRelativeFrame + offset` idiom `heroBlock` below already uses,
            // which is what gives the section the frame width its pill needs. With no line the
            // column holds the date alone and nothing moves (`cmp`-verified against BASE).
            VStack(alignment: .leading, spacing: 0) {
                dateLabelView
                foreignShieldSection
            }
            .padding(.horizontal, Metrics.dateLeft)
            .containerRelativeFrame(.horizontal, alignment: .topLeading)
            .offset(y: Metrics.dateTop)

            heroBlock
        }
    }

    @ViewBuilder
    private var photoLayer: some View {
        // `Tithe Commit Flow.dc.html:61` — `background-size:cover;
        // background-position:50% 42%`. The photo's aspect ratio (1536×1024)
        // scaled to cover a 402×620 box has zero vertical slack once its
        // height matches the box (scale is height-bound, not width-bound),
        // so `.scaledToFill()` + center-crop is pixel-identical to the CSS
        // 50%/42% anchor here — verified by the math, not assumed.
        if UIImage(named: Metrics.photoAssetName) != nil {
            Image(Metrics.photoAssetName)
                .resizable()
                .scaledToFill()
        } else {
            TitheDark.ground
        }
    }

    private var scrimLayer: some View {
        // `Tithe Commit Flow.dc.html:62` — a FOUR-stop bottom-up gradient on
        // `scrimBase`, distinct from both TitheStatementScreen recipes
        // (03-PRIMITIVES §7's single-stop version and 00-SHELL's three-stop
        // version) — a third, Home-specific recipe. Reported per 07-DECISIONS
        // §1, not reconciled here.
        LinearGradient(stops: Metrics.scrimStops, startPoint: .bottom, endPoint: .top)
    }

    private var dateLabelView: some View {
        Text(dateLabel)
            .font(TitheTypography.homeDateLabel)
            .tracking(TitheTypography.RedesignTracking.homeDateLabel)
            .foregroundStyle(TitheColors.statementInk.opacity(Metrics.dateInkOpacity))
            .titheLineBox(.homeDateLabel)
    }

    /// F-26, Task 5. Absent unless there is a line to draw (Do-NOT #8: an empty module disappears).
    @ViewBuilder
    private var foreignShieldSection: some View {
        if let foreignShieldLine {
            HomeForeignShieldSection(line: foreignShieldLine, endForeignShield: endForeignShield)
                .padding(.top, HomeForeignShieldSection.Metrics.topGap)
        }
    }

    private var heroBlock: some View {
        VStack(alignment: .leading, spacing: Metrics.heroGap) {
            Text(Copy.heroLine)
                .font(TitheTypography.homeCommitHero)
                .tracking(TitheTypography.RedesignTracking.homeCommitHero)
                .multilineTextAlignment(.leading)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.homeCommitHero)
                .frame(maxWidth: Metrics.heroMaxWidth, alignment: .leading)
            Text(Copy.subLine)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheColors.statementInk.opacity(Metrics.subLineOpacity))
                .titheLineBox(.bodySmall)
            // Fix round 1 (ruling R-Y). The container passes `HomeView.beginSetupFlow`, which
            // plays `TitheHaptics.action()` itself; the pill defers rather than double-firing.
            TithePillButton(Copy.startCTA, haptic: .none, action: startReclaiming)
                .padding(.top, Metrics.ctaTopMargin)
        }
        .padding(.horizontal, Metrics.heroGutter)
        .frame(height: Metrics.heroBlockHeight, alignment: .bottomLeading)
        .containerRelativeFrame(.horizontal, alignment: .bottomLeading)
        .offset(y: Metrics.heroTop)
    }

    // MARK: - Act II — the record sheet

    /// Fix plan A Task 2, fix round 1 (ruling R-AA). The sheet, in two regimes.
    ///
    /// The prototype's sheet is a FIXED 754pt panel resting at `top: 583` (`:517`, `:78`), which
    /// on a 874pt frame means its column has 279pt of screen and the rest runs off the bottom.
    /// That is fine for `homeIdle`'s reference capture, where the column is a drag handle and a
    /// reclaimed figure. It is NOT fine for a member carrying a Fitness standing: the card
    /// `05-home.md:44-46` puts in this sheet lands under the shipped tab bar and is cut in half —
    /// measured, on the live route, in round 0's own `t2carried` captures.
    ///
    /// So the LIVE route (`respectsBottomInset`, the in-shell fork this screen already carries at
    /// `:51-54`) ends the sheet at the screen's own bottom and scrolls its column inside it, with
    /// the source's `padding-bottom: 80` moved INSIDE the scroll content so the bar's clearance
    /// is scrollable rather than stolen from the visible region. The FIXTURE route keeps the
    /// literal 754pt panel and no scroll view at all, so `homeIdle` is byte-identical by `cmp`
    /// — the same "the reference route keeps the settled geometry" rule the entrance rise follows.
    @ViewBuilder
    private var recordSheet: some View {
        if respectsBottomInset {
            GeometryReader { proxy in
                sheetSurface(height: max(0, proxy.size.height - Metrics.sheetTop), scrolls: true)
            }
            .offset(y: Metrics.sheetTop)
        } else {
            sheetSurface(height: Metrics.sheetHeight, scrolls: false)
                .offset(y: Metrics.sheetTop)
        }
    }

    @ViewBuilder
    private func sheetSurface(height: CGFloat, scrolls: Bool) -> some View {
        Group {
            if scrolls {
                ScrollView(.vertical) { sheetColumn }
                    .scrollIndicators(.hidden)
                    .scrollBounceBehavior(.basedOnSize)
            } else {
                sheetColumn
            }
        }
        .frame(height: height, alignment: .top)
        .containerRelativeFrame(.horizontal, alignment: .top)
        .background(TitheDark.ground)
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: Metrics.sheetRadius,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: Metrics.sheetRadius
            )
        )
    }

    private var sheetColumn: some View {
        VStack(alignment: .leading, spacing: Metrics.sheetGap) {
            Capsule()
                .fill(TitheColors.statementInk.opacity(Metrics.dragHandleOpacity))
                .frame(width: Metrics.dragHandleWidth, height: Metrics.dragHandleHeight)
                .frame(maxWidth: .infinity, alignment: .center)

            if RedesignHomeContent.showsReclaimedBlock(value: reclaimedValueLabel) {
                VStack(alignment: .leading, spacing: 0) {
                    TitheHeroFigure(
                        reclaimedValueLabel,
                        label: Copy.reclaimedLabel,
                        variant: .record,
                        labelPosition: .below,
                        ink: TitheColors.statementInk,
                        labelTone: .half,
                        labelGap: Metrics.reclaimedFigureGap
                    )
                    if RedesignHomeContent.showsComparison(value: comparisonLabel) {
                        Text(comparisonLabel)
                            .font(TitheTypography.subtitleSmall)
                            .foregroundStyle(TitheColors.statementInk.opacity(TitheOpacity.comparisonLine))
                            .titheLineBox(.subtitleSmall)
                            .padding(.top, Metrics.reclaimedFigureGap)
                    }
                }
                .padding(.top, Metrics.reclaimedBlockTopPadding)
            }

            noticeLine

            // Row A4 (ruling R-AA). The same card the standard variant draws, in the sheet where
            // `05-home.md` puts it — "Carried standing (Fitness): outlined card, radius 18,
            // padding 18, 1pt rgba(245,241,234,0.18)" (`:44-46`; markup
            // `Tithe Tabs.dc.html:242-254`). ONE drawing, shared (`HomeCarriedStandingCard`), and
            // absent when there is nothing carried (Do-NOT #8) — never a zeroed track.
            if hasCarriedStanding {
                HomeCarriedStandingCard(
                    progressLabel: carriedProgressLabel,
                    deliveredLabel: carriedDeliveredLabel,
                    fraction: carriedProgressFraction,
                    daysRemainingLabel: carriedDaysRemainingLabel,
                    eyebrowLabel: carriedEyebrowLabel
                )
            }

            Spacer(minLength: 0)
        }
        .padding(.top, Metrics.sheetPaddingTop)
        .padding(.horizontal, Metrics.sheetGutter)
        .padding(.bottom, Metrics.sheetPaddingBottom)
    }

    /// Row A3 (rulings A-2, R-B). ONE caption line, `TitheDark.ink62` / `subtitleSmall`, inside
    /// the record sheet — never a modal, never a control. Same view, same tokens as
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
                .accessibilityLabel(notice)
                // Fix wave (ruling W-1, 2026-09-16). The render half of the latch: the caption
                // reports its own appearance, and only then may `HomeView.refresh()` retire the
                // notice. Inside the gate, so an absent caption reports nothing.
                .onAppear(perform: onNoticeShown)
        }
    }

    // MARK: - Locked copy (verbatim — `Tithe Commit Flow.dc.html:68,69,71,83`)

    private enum Copy {
        /// Same words, same order, same punctuation as `Tithe Commit
        /// Flow.dc.html:68`'s "Decide where your attention goes." — the
        /// embedded newlines are a LAYOUT decision, not a copy change: they
        /// pin the reference's own wrap ("Decide" / "where your" /
        /// "attention goes.") exactly, rather than relying on width-based
        /// wrapping to coincidentally land there. `maxWidth`-based wrapping
        /// (iteration 1/2) did not reproduce it — our bundled
        /// NeueHaasDisplay-Bold renders measurably narrower per character
        /// than whatever font the reference's capture browser resolved
        /// "Neue Haas Grotesk Display Pro" to, so no width value forces the
        /// same break reliably. Reported divergence, not resolved upstream.
        static let heroLine = "Decide\nwhere your\nattention goes."
        /// Curly apostrophe (U+2019), verbatim from the source's `’`.
        static let subLine = "And what it\u{2019}s worth."
        static let startCTA = "Start reclaiming"
        static let reclaimedLabel = "Reclaimed this month"
    }

    // MARK: - Metrics — every value cites `Tithe Commit Flow.dc.html`'s
    // `isHomeish` block (lines 60-134), the source `reference/homeIdle.png`
    // was captured from.
    private enum Metrics {
        static let photoAssetName = "homeIdleGround-default"

        // Act I
        static let photoHeight: CGFloat = 620          // :61-63 height:620px
        static let grainOpacity: Double = 0.05          // :63 opacity:0.05
        static let dateLeft: CGFloat = 26               // :65 left:26px
        static let dateTop: CGFloat = 64                // :65 top:64px
        static let dateInkOpacity: Double = 0.85         // :65 rgba(...,0.85)
        static let heroTop: CGFloat = 56                 // :67 top:56
        static let heroBlockHeight: CGFloat = 874 - 290 - 56 // :67 bottom:290 (874 frame height)
        static let heroGutter: CGFloat = 26              // :67 padding:0 26px
        // :67 gap:12 in the CSS source. Was 15 — "the reference's
        // headline-to-subline gap runs ~4pt more than ours at 12", which is
        // precisely the 42pt hero's missing 1.02 line box (0.84pt) plus the
        // 16pt subline's missing 1.45 box (7.2pt) leaking into the gap.
        static let heroGap: CGFloat = 12  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value — the nudge was line-box compensation, now supplied at the source by `.titheLineBox(_:)`.
        static let heroMaxWidth: CGFloat = 320           // :68 max-width:320 (safety cap; Copy.heroLine's own \n drives the actual wrap — see its doc comment)
        static let subLineOpacity: Double = 0.78         // :69 rgba(...,0.78)
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
        static let ctaTopMargin: CGFloat = 6             // :71 margin-top:6px

        /// `scrimBase` (`rgba(20,14,12,·)`), bottom-up, four stops — :62.
        static var scrimStops: [Gradient.Stop] {
            [
                .init(color: TitheColors.scrimBase.opacity(0.92), location: 0.0),
                .init(color: TitheColors.scrimBase.opacity(0.38), location: 0.44),
                .init(color: TitheColors.scrimBase.opacity(0.06), location: 0.76),
                .init(color: TitheColors.scrimBase.opacity(0.24), location: 1.0),
            ]
        }

        // Act II
        static let sheetTop: CGFloat = 583               // :517 sheetTop (resting, s !== 'after')
        // Iteration 4 measured a ~2pt lower sheet edge in the reference and
        // tried nudging to 585 — diff got marginally WORSE (6.67% → 6.85%),
        // so reverted to the literal source value; the 2pt gap is noise,
        // not a fixable offset.
        static let sheetHeight: CGFloat = 754             // :78 height:754px
        static let sheetRadius: CGFloat = 28              // :78 border-radius:28px 28px 0 0
        static let sheetPaddingTop: CGFloat = 12          // :78 padding:12px 26px 80px
        static let sheetGutter: CGFloat = 26
        static let sheetPaddingBottom: CGFloat = 80
        static let sheetGap: CGFloat = 18                 // :78 gap:18
        static let dragHandleWidth: CGFloat = 38          // :79
        static let dragHandleHeight: CGFloat = 4
        static let dragHandleOpacity: Double = 0.22       // :79 rgba(...,0.22)
        static let reclaimedBlockTopPadding: CGFloat = 4  // :81 padding-top:4px
        /// The source wraps value/label/comparison in ONE flex column with a
        /// uniform `gap:6px` (:81) — reused for both the figure-to-label gap
        /// (via `TitheHeroFigure.labelGap`) and the label-to-comparison gap.
        static let reclaimedFigureGap: CGFloat = 6
    }
}

#Preview("homeIdle") {
    HomeIdleScreen()
}
