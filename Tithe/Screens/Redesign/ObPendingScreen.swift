import SwiftUI

// MARK: - ObPendingScreen
//
// H6 On its way (step 2, Task 10). The build reference is the founder's v2 `rulings-v2/H6 On its
// way.jpg`; the numbers are the handoff board's H6 markup (`design_handoff_tithe_launch/boards/
// Home Workbench.dc.html`, `data-screen-label="H6 On its way"`). Her words: "P-104 headline, P-105
// body, and the Attested and Verified cells. "Done" dismisses the screen (today it opens the
// ledger)."
//
// The column (`padding:96px 28px 0;gap:22px`): the date, the framed photograph (150pt, radius 22),
// the eyebrow (Futura 12 caps at 60%), the figure (Bold 64 at -0.03em) with P-104 10pt under it
// (Medium 28 / 1.15 at -0.02em), P-105 (Roman 17 / 1.4 at 75%), and two tile cells side by side
// (`gap:12px`; radius 18, padding 18, the label Roman 14 at 60%, the value Medium 18, "Not yet" at
// 70%). The glass "Done" sits at the foot (`margin-top:auto;margin-bottom:20px`), 20pt above the
// bar. This replaces the retired Commit Flow "isMoved" layout (a gold eyebrow, stacked caps cells,
// a skye pill) the screen was first built from.
//
// The column scrolls, so a large text size never pushes P-105 or the cells under the pill; the
// pill stays at the foot.
struct ObPendingScreen: View {
    let figureLabel: String
    let headline: String
    let attestedValue: String
    /// The date header the framed photograph sits under. Empty (the default) draws no header.
    var dateLabel: String = ""
    /// The standard tab bar, drawn on the fixture route only. In the shipped tab shell the real
    /// bar is the one functional bar, so the flow passes false (the rule every Home screen follows).
    var showsTabBar: Bool = true
    /// "Done". Step 2, Task 10: the container passes `HomeView.dismissPending`, which dismisses
    /// this screen for the record (her ruling); it used to open the ledger.
    var done: () -> Void = {}
    /// True in the shipped tab shell, where the outer `.ignoresSafeArea()` below must leave the
    /// bottom inset alone so the Done pill clears the real tab bar; false (default) on the fixture
    /// route, which lays out for the full frame.
    var respectsBottomInset: Bool = false
    /// Fix plan A Task 2, fix round 2 (row A3, ruling R-AD). The one-render obligation notice: a
    /// caption under the cells, empty by default so the fixture capture carries none.
    var notice: String = ""
    /// Fix wave (ruling W-1). Called from the caption's own `.onAppear`, inside the
    /// `notice.isEmpty` gate, so `HomeView.refresh()` retires a notice only once it was drawn.
    var onNoticeShown: () -> Void = {}

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheDark.homeGround.ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(.vertical, showsIndicators: false) {
                    column
                }
                .scrollBounceBehavior(.basedOnSize)

                TithePillButton(Copy.doneCTA, style: .glass, action: done)
                    .padding(.top, Metrics.moduleGap)
                    .padding(.horizontal, Metrics.gutter)
                    .padding(.bottom, Metrics.pillBottomMargin)
                    // On the fixture route the drawn bar overlays the frame's foot, so the pill
                    // clears it by the board's 20pt.
                    .padding(.bottom, showsTabBar ? TitheTabBar.Metrics.height(for: .standard) : 0)
            }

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
            Spacer().frame(height: Metrics.headerTop)
            if !dateLabel.isEmpty {
                RedesignHomeDateHeader(label: dateLabel)
            }
            TitheFramedPhoto(assetName: Metrics.photoAssetName)
                .padding(.top, Metrics.framedPhotoTopGap)

            VStack(alignment: .leading, spacing: Metrics.moduleGap) {
                TitheMicroLabel(Copy.eyebrow, variant: .value, tone: .flat, ink: TitheDark.ink60)

                VStack(alignment: .leading, spacing: Metrics.figureGap) {
                    Text(figureLabel)
                        .font(TitheTypography.homeHeroFigure)
                        .tracking(TitheTypography.RedesignTracking.homeStatusFigure)
                        .foregroundStyle(TitheDark.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(Metrics.figureMinimumScale)
                    Text(headline)
                        .font(TitheTypography.headlineMedium)
                        .tracking(TitheTypography.RedesignTracking.homeStatusHeadline)
                        .foregroundStyle(TitheDark.ink)
                        .titheLineBox(.homeStatusHeadline)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                }
                .accessibilityElement(children: .combine)

                Text(Copy.note)
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.homeStatusBody)
                    .fixedSize(horizontal: false, vertical: true)

                // The board's grid stretches both cells to the taller one. An empty attested
                // value (a record with no claim stamp) draws no cell, never an empty one.
                HStack(alignment: .top, spacing: Metrics.cellGap) {
                    if !attestedValue.isEmpty {
                        cell(label: Copy.attested, value: attestedValue, valueInk: TitheDark.ink)
                    }
                    cell(label: Copy.verified, value: Copy.notYet, valueInk: TitheDark.ink70)
                }
                .fixedSize(horizontal: false, vertical: true)

                // Fix round 2 (ruling R-AD). ONE caption line, `TitheDark.ink62` / `subtitleSmall`,
                // the same view and tokens as the other Home screens' notice. Never a modal.
                if !notice.isEmpty {
                    Text(notice)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheDark.ink62)
                        .titheLineBox(.subtitleSmall)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityLabel(notice)
                        .onAppear(perform: onNoticeShown)
                }
            }
            .padding(.top, Metrics.moduleGap)
        }
        .padding(.horizontal, Metrics.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// One of the two cells (`background:#2E1F13;border-radius:18px;padding:18px;gap:6px`).
    private func cell(label: String, value: String, valueInk: Color) -> some View {
        VStack(alignment: .leading, spacing: Metrics.cellLineGap) {
            Text(label)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheDark.ink60)
                .titheLineBox(.homeStatusCellLabel)
            Text(value)
                .font(TitheTypography.labelMedium)
                .foregroundStyle(valueInk)
                .titheLineBox(.homeStatusCellValue)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Metrics.cellPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: Metrics.cellRadius).fill(TitheDark.tile))
        .accessibilityElement(children: .combine)
    }

    private enum Copy {
        static let eyebrow = "Transfer pending"
        /// P-105 (step 2 rulings, addendum 36; H6). Replaces "Attested from your side now. Your
        /// bank confirms within two business days, and only then does it read as verified."
        static let note = "On your word for now. Tithe checks for it each time you open the app, for seven days. Only a matched transfer reads as verified."
        static let attested = "Attested"
        static let verified = "Verified"
        static let notYet = "Not yet"
        static let doneCTA = "Done"
    }

    /// Internal (not `private`) so `HomeScreensPinTests` can pin the board's numbers directly.
    enum Metrics {
        /// The date row's top: the one shared figure, `RedesignHomeDateHeader.top` (58).
        static let headerTop: CGFloat = RedesignHomeDateHeader.top
        /// The frame sits 24pt under the date (`H6 On its way.png`: date line box ends 72pt, frame
        /// 96 to 246pt).
        static let framedPhotoTopGap: CGFloat = 24
        static let photoAssetName = RedesignHomeScreen.photoAsset(for: .transferPending) ?? ""
        /// The column: `padding:96px 28px 0;gap:22px`.
        static let gutter: CGFloat = 28
        static let moduleGap: CGFloat = 22
        /// The figure and P-104: `gap:10px`.
        static let figureGap: CGFloat = 10
        /// At accessibility sizes the one-line figure scales down rather than wrap.
        static let figureMinimumScale: CGFloat = 0.5
        /// The two cells: `grid-template-columns:1fr 1fr;gap:12px`, `border-radius:18px;
        /// padding:18px;gap:6px`.
        static let cellGap: CGFloat = 12
        static let cellRadius: CGFloat = 18
        static let cellPadding: CGFloat = 18
        static let cellLineGap: CGFloat = 6
        /// The pill's `margin-bottom:20px` above the bar.
        static let pillBottomMargin: CGFloat = 20
    }
}

// `#Preview` is NOT implicitly DEBUG-only — it expands in Release too, so a preview
// that names the `#if DEBUG` `ScreenFixtures` breaks the Release build exactly the way
// a property default did. The previews stay fixture-driven; the fence is what keeps
// them out of Release (integration plan Part 1, Task 1).
#if DEBUG
#Preview("obPending") {
    ObPendingScreen(
        figureLabel: ScreenFixtures.obPendingFigureLabel,
        headline: ScreenFixtures.obPendingHeadline,
        attestedValue: ScreenFixtures.obPendingAttestedValue
    )
}
#endif
