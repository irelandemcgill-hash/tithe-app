import SwiftUI

// MARK: - HomeSoonScreen / HomeReclaimedScreen
//
// Redesign Phase 5 (`_claude_code/screens/05-home.md` §4/§5). The Commit
// Flow variant of `startingSoon`/`justReclaimed` — `Tithe Commit
// Flow.dc.html`'s own `isHomeish` block (lines 60-134), the SAME component
// `HomeIdleScreen` (Phase 0 Task 6, untouched this phase) already rebuilt
// for its own `home` (`s === 'home'`) state. This file mirrors that
// screen's exact architecture (fixed-position Act I photo + Act II sliding
// sheet, not the standard variant's single scrolling column
// `RedesignHomeScreen` uses) for the `soon`/`after` branches of the SAME
// ground-truth component, confirmed against `reference/homeSoon.png` and
// `reference/homeReclaimed.png` directly (both show the identical
// bedroom-photo / house-icon tab bar treatment `homeIdle`'s own reference
// shows, not the tennis-photo standard variant the other 8 states use).
//
// Ground truth citations below are `Tithe Commit Flow.dc.html:60-134`,
// specifically the `heroLine`/`subLine`/`showStartPill`/`showViewTerms`/
// `showWidget`/`reclaimedValue`/`sheetTop` computed props (lines 510-529).
//
// BOUNDARY: router-only visual, built only from `Tithe/Components/Redesign/`
// primitives as they ship today — no edits to that directory this phase.
struct HomeSoonScreen: View {
    let dateLabel: String
    let heroLine: String
    let subLine: String
    let reclaimedValueLabel: String
    let comparisonLabel: String
    /// Plan 4, Task 1 (G4): the "View terms" link's action, default no-op (fixture route
    /// unchanged); the container passes the shipped terms surface.
    var viewTerms: () -> Void = {}
    /// Plan 4, Task 1 (G6, ruling H2).
    var showsTabBar: Bool = true
    /// Obligation plan Task 0 (must-fix 18): true in the shipped tab shell, false (default) on
    /// the fixture route. Threaded straight through to `HomeCommitFlowLayout`.
    var respectsBottomInset: Bool = false
    /// Fix plan A Task 2, fix round 2 (row A3, ruling R-AD). The one-render obligation notice, in
    /// the same shape `ObLapsedScreen` took under R-W: a caption in the record sheet, empty by
    /// default so `homeSoon`'s fixture capture does not move by a byte. Round 1 reached three of
    /// the six redesign Home surfaces, so a withdrawn transfer or a refused start that landed
    /// while a session was about to begin still said nothing. Threaded to `HomeCommitFlowLayout`.
    var notice: String = ""
    /// Fix wave (ruling W-1, 2026-09-16). Called from the caption's own `.onAppear`, inside the
    /// `notice.isEmpty` gate, so it fires when a member can actually see the line and never when
    /// the caption is absent. `HomeView.refresh()` retires a notice only once this has been
    /// reported: retiring on a refresh COUNT meant the fulfill pop's refresh cleared a notice
    /// that had not been drawn. No-op by default, which is every fixture capture.
    var onNoticeShown: () -> Void = {}
    /// F-26, shield way out Task 5 (P-46, P-47; ruling R-SH13). The standing line for a shield up
    /// that no live session owns, and its act. NIL draws no section, so this node's fixture
    /// capture does not move by a byte. Threaded to `HomeCommitFlowLayout`.
    var foreignShieldLine: String? = nil
    var endForeignShield: () -> Void = {}

    var body: some View {
        HomeCommitFlowLayout(
            dateLabel: dateLabel,
            heroLine: heroLine,
            subLine: subLine,
            cta: .viewTermsLink,
            notice: notice,
            onNoticeShown: onNoticeShown,
            foreignShieldLine: foreignShieldLine,
            endForeignShield: endForeignShield,
            sheetTop: HomeCommitFlowLayout.Metrics.sheetTopResting,
            reclaimedValueLabel: reclaimedValueLabel,
            comparisonLabel: comparisonLabel,
            widget: nil,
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
    /// fixture literal ("Finished at 21:22.", `Tithe Commit Flow.dc.html:524`) as its DEFAULT,
    /// and the live route never overrode it — so every member who finished a session was told
    /// their session finished at 21:22 whatever the clock had said. The default is now EMPTY and
    /// an empty sub line draws NO LINE (`HomeCommitFlowLayout.heroBlock` renders `Text("")`,
    /// which puts no glyph on the screen and keeps only its reserved box — see the rung note
    /// there). That is the rule this screen's own widget already follows
    /// (`widgetValue.isEmpty ? nil : …` below) and the rule `RedesignHomeMapping.attestedValue`
    /// follows on `obPending`: a missing stamp shows nothing, never a fabricated time.
    var subLine: String = ""
    let reclaimedValueLabel: String
    let comparisonLabel: String
    let widgetValue: String
    let widgetLabel: String
    /// Plan 4, Task 1 (G6, ruling H2).
    var showsTabBar: Bool = true
    /// Obligation plan Task 0 (must-fix 18): true in the shipped tab shell, false (default) on
    /// the fixture route. Threaded straight through to `HomeCommitFlowLayout`.
    var respectsBottomInset: Bool = false
    /// Fix round 2 (ruling R-AD) — see `HomeSoonScreen.notice`. A member whose transfer was
    /// withdrawn right as a session finished was told nothing on this screen.
    var notice: String = ""
    /// Fix wave (ruling W-1, 2026-09-16). Called from the caption's own `.onAppear`, inside the
    /// `notice.isEmpty` gate, so it fires when a member can actually see the line and never when
    /// the caption is absent. `HomeView.refresh()` retires a notice only once this has been
    /// reported: retiring on a refresh COUNT meant the fulfill pop's refresh cleared a notice
    /// that had not been drawn. No-op by default, which is every fixture capture.
    var onNoticeShown: () -> Void = {}
    /// F-26, shield way out Task 5 (P-46, P-47; ruling R-SH13). The standing line for a shield up
    /// that no live session owns, and its act. NIL draws no section, so this node's fixture
    /// capture does not move by a byte. Threaded to `HomeCommitFlowLayout`.
    var foreignShieldLine: String? = nil
    var endForeignShield: () -> Void = {}

    var body: some View {
        HomeCommitFlowLayout(
            dateLabel: dateLabel,
            heroLine: heroLine,
            subLine: subLine,
            cta: .none,
            notice: notice,
            onNoticeShown: onNoticeShown,
            foreignShieldLine: foreignShieldLine,
            endForeignShield: endForeignShield,
            sheetTop: HomeCommitFlowLayout.Metrics.sheetTopRestingAfter,
            reclaimedValueLabel: reclaimedValueLabel,
            comparisonLabel: comparisonLabel,
            // Plan 4 (ruling H5): an empty value means nothing moved (a completed session);
            // the card is absent, never a zero. The fixture route always carries a value.
            widget: widgetValue.isEmpty ? nil : (value: widgetValue, label: widgetLabel),
            showsTabBar: showsTabBar,
            respectsBottomInset: respectsBottomInset
        )
    }
}

/// Shared layout for the two screens above — extracted so `soon`/`after`'s
/// real differences (CTA shape, sheet resting position, the optional
/// pending-transfer widget card) are the only things that vary at the call
/// site, matching `HomeIdleScreen`'s own single-file precedent's structure
/// without duplicating its Act I/II geometry twice.
struct HomeCommitFlowLayout: View {
    enum CTAKind { case none, viewTermsLink }

    let dateLabel: String
    let heroLine: String
    let subLine: String
    let cta: CTAKind
    /// Fix round 2 (ruling R-AD). The one-render obligation notice, drawn as ONE caption line in
    /// the record sheet — the same view and the same tokens as `HomeIdleScreen.noticeLine` and
    /// `RedesignHomeScreen.noticeLine`. Empty draws nothing, which is both fixture captures.
    var notice: String = ""
    /// Fix wave (ruling W-1, 2026-09-16). Called from the caption's own `.onAppear`, inside the
    /// `notice.isEmpty` gate, so it fires when a member can actually see the line and never when
    /// the caption is absent. `HomeView.refresh()` retires a notice only once this has been
    /// reported: retiring on a refresh COUNT meant the fulfill pop's refresh cleared a notice
    /// that had not been drawn. No-op by default, which is every fixture capture.
    var onNoticeShown: () -> Void = {}
    /// F-26, shield way out Task 5 (P-46, P-47; ruling R-SH13). The standing line for a shield up
    /// that no live session owns, and its act. NIL draws no section, so this node's fixture
    /// capture does not move by a byte. Threaded to `HomeCommitFlowLayout`.
    var foreignShieldLine: String? = nil
    var endForeignShield: () -> Void = {}
    let sheetTop: CGFloat
    let reclaimedValueLabel: String
    let comparisonLabel: String
    let widget: (value: String, label: String)?
    /// Plan 4, Task 1 (G4, G6): the terms link's action and whether the drawn bar renders.
    var viewTerms: () -> Void = {}
    var showsTabBar: Bool = true
    /// Obligation plan Task 0 (must-fix 18): true in the shipped tab shell, where the outer
    /// `.ignoresSafeArea()` below must leave the bottom inset alone so bottom-anchored content
    /// clears the real tab bar; false (default) on the fixture route.
    var respectsBottomInset: Bool = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheDark.ground.ignoresSafeArea()

            actI

            recordSheet
                .offset(y: sheetTop)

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
            GrainLayer(opacity: Metrics.grainOpacity)
                .frame(height: Metrics.photoHeight)
                .containerRelativeFrame(.horizontal)
                .allowsHitTesting(false)

            // F-26, Task 5. The date row and, directly under it, the foreign-shield standing
            // (plan §3). This variant positions its date ABSOLUTELY over the photo, so the two
            // are one offset column — the same `padding + containerRelativeFrame + offset` idiom
            // `heroBlock` below already uses, which is what gives the section the frame width its
            // pill needs. With no line the column holds the date alone and nothing moves.
            VStack(alignment: .leading, spacing: 0) {
                Text(dateLabel)
                    .font(TitheTypography.homeDateLabel)
                    .tracking(TitheTypography.RedesignTracking.homeDateLabel)
                    .foregroundStyle(TitheColors.statementInk.opacity(0.85))
                    .titheLineBox(.homeDateLabel)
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
        if UIImage(named: Metrics.photoAssetName) != nil {
            Image(Metrics.photoAssetName)
                .resizable()
                .scaledToFill()
        } else {
            TitheDark.ground
        }
    }

    private var scrimLayer: some View {
        LinearGradient(stops: Metrics.scrimStops, startPoint: .bottom, endPoint: .top)
    }

    /// F-26, Task 5. Absent unless there is a line to draw (Do-NOT #8).
    @ViewBuilder
    private var foreignShieldSection: some View {
        if let foreignShieldLine {
            HomeForeignShieldSection(line: foreignShieldLine, endForeignShield: endForeignShield)
                .padding(.top, HomeForeignShieldSection.Metrics.topGap)
        }
    }

    private var heroBlock: some View {
        VStack(alignment: .leading, spacing: Metrics.heroGap) {
            Text(heroLine)
                .font(TitheTypography.homeCommitHero)
                .tracking(TitheTypography.RedesignTracking.homeCommitHero)
                .multilineTextAlignment(.leading)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.homeCommitHero)
                .frame(maxWidth: Metrics.heroMaxWidth, alignment: .leading)
            // D-1 (copy test, Task 3; FD-85, 2026-09-16). An empty sub line draws NO LINE:
            // `Text("")` renders no glyph, so a member with no recorded end stamp reads nothing
            // here rather than a fabricated time. Its LINE BOX is deliberately kept rather than
            // collapsed, and that is a measured decision, not an oversight — Act I's hero block
            // is bottom-anchored inside a fixed-height frame (`heroBlockHeight` 528 at
            // `heroTop` 56, so its content bottom sits at 584) and the record sheet rests over
            // it from `sheetTopRestingAfter` (540). Collapsing the slot slides the hero DOWN by
            // one line box plus `heroGap`, and the sheet then covers its last line: measured on
            // `homeReclaimed`, the hero read "38 minutes came" with "back to you." entirely
            // behind the sheet. Absent beats fabricated; a headline that moves under a sheet is
            // neither. (The `widget` slot below DOES collapse — it sits in the sheet's own
            // top-anchored column, where collapsing costs nothing.)
            Text(subLine)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheColors.statementInk.opacity(0.78))
                .titheLineBox(.bodySmall)
            switch cta {
            case .none:
                EmptyView()
            case .viewTermsLink:
                Button(action: viewTerms) {
                    Text("View terms")
                        .font(TitheTypography.bodyMedium)
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.bodyMedium)
                        .padding(.bottom, 2)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(TitheColors.statementInk.opacity(0.42))
                                .frame(height: 1)
                        }
                }
                .buttonStyle(.plain)
                    .padding(.top, 6)
            }
        }
        .padding(.horizontal, Metrics.heroGutter)
        .frame(height: Metrics.heroBlockHeight, alignment: .bottomLeading)
        .containerRelativeFrame(.horizontal, alignment: .bottomLeading)
        .offset(y: Metrics.heroTop)
    }

    private var recordSheet: some View {
        VStack(alignment: .leading, spacing: Metrics.sheetGap) {
            Capsule()
                .fill(TitheColors.statementInk.opacity(0.22))
                .frame(width: Metrics.dragHandleWidth, height: Metrics.dragHandleHeight)
                .frame(maxWidth: .infinity, alignment: .center)

            if RedesignHomeContent.showsReclaimedBlock(value: reclaimedValueLabel) {
                VStack(alignment: .leading, spacing: 0) {
                    TitheHeroFigure(
                        reclaimedValueLabel,
                        label: "Reclaimed this month",
                        variant: .record,
                        labelPosition: .below,
                        ink: TitheColors.statementInk,
                        labelTone: .half,
                        labelGap: 6
                    )
                    if RedesignHomeContent.showsComparison(value: comparisonLabel) {
                        Text(comparisonLabel)
                            .font(TitheTypography.subtitleSmall)
                            .foregroundStyle(TitheColors.statementInk.opacity(TitheOpacity.comparisonLine))
                            .titheLineBox(.subtitleSmall)
                            .padding(.top, 6)
                    }
                }
                .padding(.top, 4)
            }

            noticeLine

            if let widget {
                widgetCard(widget)
            }

            Spacer(minLength: 0)
        }
        .padding(.top, 12)
        .padding(.horizontal, 26)
        .padding(.bottom, 80)
        .frame(height: Metrics.sheetHeight, alignment: .top)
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

    /// Fix round 2 (ruling R-AD). ONE caption line, `TitheDark.ink62` / `subtitleSmall`, inside
    /// the record sheet — never a modal, never a control. Byte-for-byte the same view as
    /// `HomeIdleScreen.noticeLine` and `RedesignHomeScreen.noticeLine`.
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

    /// The pending-transfer widget (`homeReclaimed` only) — butter fill,
    /// value + "moved to Future — pending", chevron. `Tithe Commit
    /// Flow.dc.html:87-95`.
    private func widgetCard(_ widget: (value: String, label: String)) -> some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                Text(widget.value)
                    .font(TitheTypography.priceFigure)
                    .tracking(TitheTypography.RedesignTracking.priceFigure)
                    .foregroundStyle(TitheColors.espresso)
                    .titheLineBox(.priceFigure)
                Text(widget.label)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheColors.espresso.opacity(0.62))
                    .titheLineBox(.bodySmall)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(TitheColors.espresso.opacity(0.4))
        }
        .padding(.horizontal, 17)
        .frame(height: 84)
        .background(RoundedRectangle(cornerRadius: 18).fill(TitheColors.cream))
    }

    enum Metrics {
        /// H-3(ii) (whole-branch review, 2026-09-07). This was
        /// `static let frameWidth: CGFloat = 402`, applied as
        /// `.frame(width: frameWidth, ...)` at every layout site in this file
        /// — the layout pinned to one device's width. The width now comes from
        /// the CONTAINER, via `.containerRelativeFrame(.horizontal)`, which is
        /// 402pt on this device: verified 0 differing pixels on every affected
        /// node. `containerRelativeFrame` rather than `maxWidth: .infinity`
        /// deliberately — the flexible-frame form was tried first and moved
        /// ten nodes by 4.5-38.5%, because it changes what is PROPOSED to the
        /// children, not just the reported width.
        static let photoAssetName = "homeIdleGround-default"
        static let photoHeight: CGFloat = 620
        static let grainOpacity: Double = 0.05
        static let dateLeft: CGFloat = 26
        static let dateTop: CGFloat = 64
        static let heroTop: CGFloat = 56
        static let heroBlockHeight: CGFloat = 874 - 290 - 56
        static let heroGutter: CGFloat = 26
        static let heroGap: CGFloat = 12 // `Tithe Commit Flow.dc.html:67`: `gap:12`; same revert as HomeIdleScreen's twin constant.  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value — the nudge was line-box compensation, now supplied at the source by `.titheLineBox(_:)`.
        static let heroMaxWidth: CGFloat = 320
        static let sheetTopResting: CGFloat = 583
        static let sheetTopRestingAfter: CGFloat = 540
        static let sheetHeight: CGFloat = 754
        static let sheetRadius: CGFloat = 28
        static let sheetGap: CGFloat = 18
        static let dragHandleWidth: CGFloat = 38
        static let dragHandleHeight: CGFloat = 4

        static var scrimStops: [Gradient.Stop] {
            [
                .init(color: TitheColors.scrimBase.opacity(0.92), location: 0.0),
                .init(color: TitheColors.scrimBase.opacity(0.38), location: 0.44),
                .init(color: TitheColors.scrimBase.opacity(0.06), location: 0.76),
                .init(color: TitheColors.scrimBase.opacity(0.24), location: 1.0),
            ]
        }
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
        comparisonLabel: ScreenFixtures.reclaimedComparisonLabel
    )
}

#Preview("homeReclaimed") {
    HomeReclaimedScreen(
        dateLabel: ScreenFixtures.dateLabel,
        heroLine: ScreenFixtures.homeReclaimedHeroLine,
        reclaimedValueLabel: ScreenFixtures.homeReclaimedMonthLabel,
        comparisonLabel: ScreenFixtures.reclaimedComparisonLabel,
        widgetValue: ScreenFixtures.homeReclaimedWidgetValue,
        widgetLabel: ScreenFixtures.homeReclaimedWidgetLabel
    )
}
#endif
