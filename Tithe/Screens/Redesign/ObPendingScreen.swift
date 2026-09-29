import SwiftUI

// MARK: - ObPendingScreen
//
// Redesign Phase 5 (`_claude_code/screens/05-home.md` §6a). The Commit Flow
// "isMoved" variant — `Tithe Commit Flow.dc.html:270-296` — confirmed as
// ground truth for `obPending`'s own node by direct pixel inspection of
// `reference/obPending.png`: full-bleed flat ground, no photo, no tab bar,
// eyebrow/figure/headline/note/two-cell layout, a single "Done" pill at the
// bottom. This is NOT `Tithe Tabs.dc.html`'s own standard `hsPending` block
// (`05-home.md`'s own prose describes THAT rendering — eyebrow, "$25", "to
// Future", a 16pt note, a quiet "View details" link); the reference PNG
// settles which of the two the calibration build matches, per this
// program's own "never build a screen you have not looked at" discipline.
//
// One further reported divergence: `05-home.md`'s own prose gives the
// destination as "Chase Savings" ("headline 'On its way to Chase
// Savings.'"); the ground truth (`Tithe Commit Flow.dc.html:393`,
// `Future: { dest: 'Vanguard brokerage', ... }`) and the reference PNG both
// read "Vanguard brokerage." Ground truth wins per `07-DECISIONS.md` §1 —
// this is what ships; the prose mismatch is reported here, not resolved in
// the doc.
//
// BOUNDARY: router-only visual, built only from `Tithe/Components/Redesign/`
// primitives as they ship today — no edits to that directory this phase.
struct ObPendingScreen: View {
    let figureLabel: String
    let headline: String
    let attestedValue: String
    /// Step 2, Task 6 (H6 board picture): the date header the framed photograph sits under. Empty
    /// (the default) draws no header.
    var dateLabel: String = ""
    /// Step 2, Task 6 (H6 board picture): the standard tab bar, drawn on the fixture route only.
    /// In the shipped tab shell the real bar is the one functional bar, so the flow passes false
    /// (the same rule the four other Home screens follow).
    var showsTabBar: Bool = true
    /// Plan 4, Task 1 (G4; ruling H7): Done's action, default no-op (fixture route unchanged);
    /// the container passes the shipped view-details route.
    var done: () -> Void = {}
    /// Obligation plan Task 0 (must-fix 18): true in the shipped tab shell, where the outer
    /// `.ignoresSafeArea()` below must leave the bottom inset alone so the Done pill clears the
    /// real tab bar; false (default) on the fixture route, which lays out for the full 874pt
    /// frame and keeps this screen byte-identical to before.
    var respectsBottomInset: Bool = false
    /// Fix plan A Task 2, fix round 2 (row A3, ruling R-AD). The one-render obligation notice, in
    /// the R-W shape: a caption under the record's two cells, empty by default so `obPending`'s
    /// fixture capture does not move by a byte. This screen is a member's transfer in flight —
    /// exactly where a `withdrawn` or `needsRelink` result lands — and round 1 left it silent.
    var notice: String = ""
    /// Fix wave (ruling W-1, 2026-09-16). Called from the caption's own `.onAppear`, inside the
    /// `notice.isEmpty` gate, so it fires when a member can actually see the line and never when
    /// the caption is absent. `HomeView.refresh()` retires a notice only once this has been
    /// reported: retiring on a refresh COUNT meant the fulfill pop's refresh cleared a notice
    /// that had not been drawn. No-op by default, which is every fixture capture.
    var onNoticeShown: () -> Void = {}

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheDark.ground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // Step 2, Task 6: the framed photograph under the date (`H6 On its way.png`: date
                // row, then a 150pt frame with radius 22, then the eyebrow). This replaces the
                // source's flat 132pt top spacer with the header, the frame and the gap under it;
                // the eyebrow onward is Task 10's to re-lay against the board.
                Spacer().frame(height: Metrics.headerTop)
                if !dateLabel.isEmpty {
                    RedesignHomeDateHeader(label: dateLabel)
                }
                TitheFramedPhoto(assetName: Metrics.photoAssetName)
                    .padding(.top, Metrics.framedPhotoTopGap)
                Spacer().frame(height: Metrics.framedPhotoBottomGap)

                // 2026-09-03 (Phase 6 carry-in). `Tithe Commit Flow.dc.html:274`
                // sets this eyebrow `color:#E3C87E` FLAT — no alpha. It shipped
                // as `.faint` (0.58), measured `rgb(143,124,80)` against the
                // reference's own full-strength `rgb(227,200,126)`; a tolerance
                // match on the literal colour found ZERO gold pixels in the
                // build (fix6-geometry-report.md PART A). `.flat` is the tone
                // added for exactly this row.
                TitheMicroLabel(Copy.eyebrow, tone: .flat, ink: TitheDark.gold)
                Spacer().frame(height: 18)

                // 74pt Bold — one point off `clockFigure` (76pt), the
                // nearest existing rung on the hero-figure ladder
                // (68/76/88/54). Reported rather than adding a fifth,
                // single-call-site font token for a 2pt difference.
                Text(figureLabel)
                    .font(TitheTypography.clockFigure)
                    .tracking(TitheTypography.RedesignTracking.clockFigure)
                    .monospacedDigit()
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.clockFigure)
                Spacer().frame(height: 14)

                // 27pt Bold — one point off `priceFigure` (26pt), the
                // nearest existing rung. Same "report, don't add a
                // single-use token" reasoning as the figure above.
                Text(headline)
                    .font(TitheTypography.priceFigure)
                    .tracking(TitheTypography.RedesignTracking.priceFigure)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.priceFigure)
                Spacer().frame(height: 12)

                Text(Copy.note)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheColors.statementInk.opacity(0.66))
                    .titheLineBox(.bodySmall)
                    .frame(maxWidth: Metrics.noteMaxWidth, alignment: .leading)
                Spacer().frame(height: 26)

                VStack(spacing: 8) {
                    cell(label: Copy.attested, value: attestedValue, valueOpacity: 1)
                    cell(label: Copy.verified, value: Copy.notYet, valueOpacity: 0.5)
                }

                // Fix round 2 (ruling R-AD). ONE caption line, `TitheDark.ink62` /
                // `subtitleSmall` — the same view and the same tokens as the other four Home
                // screens' `noticeLine`. Never a modal, never a control. Its own preceding gap
                // sits inside the gate, so an empty notice adds no spacer either.
                if !notice.isEmpty {
                    Spacer().frame(height: Metrics.noticeGap)
                    Text(notice)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheDark.ink62)
                        .titheLineBox(.subtitleSmall)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityLabel(notice)
                        // Fix wave (ruling W-1, 2026-09-16). The render half of the latch: the
                        // caption reports its own appearance, and only then may
                        // `HomeView.refresh()` retire the notice. Inside the gate, so an absent
                        // caption reports nothing.
                        .onAppear(perform: onNoticeShown)
                }

                Spacer(minLength: 0)

                TithePillButton(Copy.doneCTA, action: done)
            }
            .padding(.horizontal, Metrics.gutter)
            .padding(.bottom, Metrics.bottomInset)
            // Task 6: on the fixture route the drawn bar overlays the frame's foot, so the pill
            // clears it (`H6 On its way.png`: pill bottom 26pt above the bar's top edge).
            .padding(.bottom, showsTabBar ? TitheTabBar.Metrics.height(for: .standard) : 0)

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

    private func cell(label: String, value: String, valueOpacity: Double) -> some View {
        HStack(alignment: .firstTextBaseline) {
            TitheMicroLabel(label, tone: .faint)
            Spacer(minLength: 14)
            Text(value)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(TitheColors.statementInk.opacity(valueOpacity))
                .titheLineBox(.bodyMedium)
        }
        .padding(.vertical, 15)
        .padding(.horizontal, 17)
        .background(RoundedRectangle(cornerRadius: 18).fill(TitheDark.tile))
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

    /// Internal (not `private`) so `HomeScreensPinTests` can pin the measured
    /// values directly rather than only source-scanning for them — the note
    /// width in particular is a runtime font measurement, not a literal, and a
    /// source scan alone cannot check the number it produces.
    enum Metrics {
        /// 2026-09-03 DATED CORRECTION (fix6 geometry round). The comment
        /// that stood here argued `topPadding` should stay at 76 and that
        /// the CTA needed no bottom inset, from an "iteration 1" percent-of-
        /// frame-height eyeball of the Done pill. Both halves were wrong,
        /// and a real pixel measurement settles it. Measured with PIL on
        /// `reference/obPending.png` (804x1750px @2x) against
        /// `build/shots/obPending.png` (1206x2622px @3x), both normalised to
        /// pt: the eyebrow's own gold (`#E3C87E`) ink started at 136.50pt in
        /// the reference and 79.33pt in the build (57pt too high), and the
        /// Done pill's skye (`#A8C8E6`) fill ended 25.50pt above the frame
        /// bottom in the reference and 0.33pt above it in the build (24pt
        /// too low — the pill hugged the frame edge). The markup says the
        /// same thing directly, and it is the markup these two constants now
        /// cite, not a percentage.
        ///
        /// `Tithe Commit Flow.dc.html:272` — the `isMoved` content container
        /// is `position:absolute;left:0;right:0;top:56px;bottom:0;
        /// padding:0 26px 26px`.
        static let containerTop: CGFloat = 56
        /// `Tithe Commit Flow.dc.html:273` — that container's FIRST child,
        /// a bare `<div style="height:76px"></div>` spacer sitting above the
        /// eyebrow. The eyebrow's own box therefore starts at 56 + 76 = 132pt
        /// from the frame top; the two constants are kept separate because
        /// they are two distinct values in the source, not one number.
        static let eyebrowSpacer: CGFloat = 76
        static let topPadding: CGFloat = containerTop + eyebrowSpacer
        /// Step 2, Task 6. The date row's top: 58pt puts its centre at 65pt, where `H6 On its way.png`
        /// draws it (the frame then starts at 96pt, the picture's own figure). The standard Home
        /// column's 80 was 22pt lower than the same picture; Task 7 moved both onto the one shared
        /// figure, `RedesignHomeDateHeader.top`.
        static let headerTop: CGFloat = RedesignHomeDateHeader.top
        /// The frame sits 24pt under the date and the eyebrow 24pt under the frame
        /// (`H6 On its way.png`: date line box ends 72pt, frame 96 to 246pt, eyebrow ~270pt).
        static let framedPhotoTopGap: CGFloat = 24
        static let framedPhotoBottomGap: CGFloat = 24
        static let photoAssetName = RedesignHomeScreen.photoAsset(for: .transferPending) ?? ""
        /// Fix round 2 (ruling R-AD). The caption's own gap under the record's two cells — the
        /// same 26 the note above the cells takes (`:104`), which is the only gap value this
        /// column uses between blocks. Read only inside the notice gate, so an absent notice
        /// costs nothing.
        static let noticeGap: CGFloat = 26
        /// The `26px` bottom half of that container's own `padding:0 26px
        /// 26px` — absent before this fix, which is why the Done pill sat
        /// flush against the frame's bottom edge.
        static let bottomInset: CGFloat = 26
        /// The `26px` horizontal half of the same `padding` declaration.
        static let gutter: CGFloat = 26

        /// `Tithe Commit Flow.dc.html:279` — the note's own `max-width:34ch`.
        /// fix6-geometry-report.md left this open ("`ch` is font-metric-
        /// dependent and not directly transcribable — reported, not guessed
        /// at"), and the build approximated it with a literal `300`, which
        /// wraps one word differently from the reference. Resolved here by
        /// measuring the unit instead of guessing a point value: see
        /// `TitheMeasure`. The note renders in `bodySmall` (Roman 16), which
        /// is the font the `ch` is measured against — the two must stay in
        /// step, so the size is named once below and used for both.
        static let noteMeasureCharacters: CGFloat = 34
        static let noteFontSize: CGFloat = 16
        static var noteMaxWidth: CGFloat {
            TitheMeasure.ch(
                noteMeasureCharacters,
                face: TitheTypography.Face.roman,
                size: noteFontSize
            )
        }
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
