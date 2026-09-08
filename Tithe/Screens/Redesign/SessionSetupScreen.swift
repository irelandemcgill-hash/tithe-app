import SwiftUI

// MARK: - SessionSetupScreen (`sessionSetup` AND `sessionSetupDark`)
//
// `_claude_code/screens/06-session-loop.md` §`sessionSetup`. Ground truth is
// `SetTermsADark.dc.html`'s own terms step (`:73-244`), reached two ways:
//
//   sessionSetupDark -> `Tithe Prototype.dc.html:51` imports SetTermsADark
//                       directly (no `hide-status`, so it draws its own fake
//                       status row).
//   sessionSetup     -> `Tithe Prototype.dc.html:57` routes to
//                       `Tithe Commit Flow`, whose `isTerms` branch (`:137`)
//                       imports THE SAME COMPONENT with
//                       `hide-status="true"` and `cta-label="Start reclaiming"`.
//
// So the two node ids are ONE SURFACE in two states, exactly as
// `06-SCREEN-INDEX.md`'s "Cross-section variants" requires ("build the base
// surface once and drive the variant from state — do not fork the view").
// Measured confirmation, not assumption: `reference/sessionSetup.png` and
// `reference/sessionSetupDark.png` differ by 0.571% of all pixels, and by only
// **0.1235%** below `compare.mjs`'s own top-7% island mask — the whole
// difference is the fake status row inside the masked band.
//
// The `hideStatus` branch swaps a 62pt drawn status row for a bare 62pt
// spacer (`:76-77` vs `:35`), so the two states are the SAME HEIGHT and every
// element below sits at the same y in both. The simulator draws the real OS
// status bar in either case, so this view renders the spacer in both states
// and `variant` records which ground truth it is standing in for — see
// `Variant`'s own doc comment.
//
// MAJOR DIVERGENCE, REPORTED, NOT RESOLVED (`07-DECISIONS.md` §1 — the markup
// wins and the divergence goes back to the prototype source):
// `06-session-loop.md` §`sessionSetup` describes duration pills (1/2/3 hours),
// a bare time range "20:00 to 22:00", a draggable Tithe amount with a
// per-path note, and a path row with a value at Bold 32 plus a quiet "Change"
// button. NONE of that is what `SetTermsADark.dc.html` draws, and none of it
// is in either reference PNG. What ships is: a path selector row with its
// destination, a Bold 62 amount over a slider with $10/$500 rails, a
// "Time to reclaim" list (Date / Starts / Ends / Length), a consequence line,
// and a "From your calendar" suggestion card. The spec prose appears to
// describe an earlier terms design.
//
// SECOND DIVERGENCE, REPORTED: §`sessionSetup` gives the money note as "Held
// on your card and moved to Chase Savings only if you end early." That string
// is `Tithe Commit Flow.dc.html:534`'s own `titheNote`, which this component
// never renders — SetTermsADark's own consequence line is "End early and $25
// redirects to your Future." (`:563`), which is what both references show.
//
// BOUNDARY: router-only visual, no engine, no money path. Every control is
// inert with a fixture callback.

struct SessionSetupScreen: View {

    /// Which ground truth this render stands in for. The two differ ONLY in
    /// whether the prototype draws its own 62pt status row; both reserve the
    /// same 62pt, and the simulator supplies the real status bar in both
    /// cases, so this drives no geometry today. It exists so the router can
    /// name the two nodes honestly and a pin can assert they are one view.
    enum Variant: String, CaseIterable {
        /// `sessionSetup` — hosted by Commit Flow, `hide-status="true"`.
        case hostedInCommitFlow
        /// `sessionSetupDark` — imported directly, draws its own status row.
        case standalone

        /// `Tithe Commit Flow.dc.html:137` passes `cta-label="Start
        /// reclaiming"`; `SetTermsADark.dc.html:533`'s own default is the same
        /// string. Identical either way — recorded so the equality is a fact
        /// in the code and not a coincidence a later edit could break.
        var ctaLabel: String { "Start reclaiming" }
    }

    var variant: Variant = .hostedInCommitFlow
    let amountLabel: String
    var closeAction: () -> Void = {}
    var pathAction: () -> Void = {}
    var beginAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {
            TitheDark.termsGround.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer().frame(height: Metrics.statusRowHeight)
                closeRow
                header
                scrollBody
                Spacer(minLength: 0)
            }
            .ignoresSafeArea()

            ctaBar
        }
        .preferredColorScheme(.dark)
    }

    // MARK: Close row — `SetTermsADark.dc.html:88-92`

    private var closeRow: some View {
        HStack(spacing: 0) {
            Button(action: closeAction) {
                Image(systemName: "xmark")
                    .font(.system(size: Metrics.closeGlyphSize, weight: .regular))
                    .foregroundStyle(TitheColors.statementInk.opacity(Metrics.closeInkOpacity))
                    .frame(width: Metrics.closeTapTarget, height: Metrics.closeTapTarget)
            }
            .padding(.leading, Metrics.closePull)
            .accessibilityLabel("Close")
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.bottom, Metrics.closeRowBottomPadding)
    }

    // MARK: Header — `SetTermsADark.dc.html:94-121`

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                Button(action: pathAction) {
                    HStack(spacing: Metrics.pathChevronGap) {
                        TitheMicroLabel(Copy.pathName, tone: .flat)
                        Image(systemName: "chevron.down")
                            .font(.system(size: Metrics.pathChevronSize, weight: .semibold))
                            .foregroundStyle(TitheColors.statementInk)
                    }
                    .padding(.vertical, Metrics.pathButtonVerticalPadding)
                }
                .padding(.leading, Metrics.pathButtonPull)
                .accessibilityLabel("\(Copy.pathName), change path")

                Spacer(minLength: Metrics.headerRowGap)

                Text(Copy.pathDestination)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheColors.statementInk.opacity(Metrics.destinationOpacity))
                    .titheLineBox(.subtitleSmall)
            }

            Spacer().frame(height: Metrics.pathRowToAmount)

            Text(amountLabel)
                .font(TitheTypography.heroFigure)   // Bold 68 for a 62pt role — REPORTED
                .tracking(TitheTypography.RedesignTracking.heroFigure)
                .monospacedDigit()
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.heroFigure)

            Spacer().frame(height: Metrics.amountToNote)

            Text(Copy.amountNote)
                .font(TitheTypography.bodySmall)    // Roman 16 for a 15pt role — REPORTED
                .foregroundStyle(TitheColors.statementInk.opacity(Metrics.amountNoteOpacity))
                .titheLineBox(.bodySmall)

            Spacer().frame(height: Metrics.noteToSlider)

            slider

            HStack {
                TitheMicroLabel(Copy.rangeLow, tone: .flat, ink: TitheColors.statementInk.opacity(Metrics.railOpacity))
                Spacer(minLength: 0)
                TitheMicroLabel(Copy.rangeHigh, tone: .flat, ink: TitheColors.statementInk.opacity(Metrics.railOpacity))
            }
        }
        .padding(.top, Metrics.headerTopPadding)
        .padding(.horizontal, Metrics.gutter)
        .padding(.bottom, Metrics.headerBottomPadding)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(TitheColors.statementInk.opacity(Metrics.headerRuleOpacity))
                .frame(height: TitheLayout.hairline * 2)
        }
    }

    /// `:113-117` — a 34pt row holding a 3pt track, a filled portion and a
    /// 22pt knob. Inert: the fixture amount never moves, and the terms value
    /// is not wired to anything.
    private var slider: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(TitheColors.statementInk.opacity(TitheOpacity.hairline))
                    .frame(height: Metrics.trackHeight)
                Capsule()
                    .fill(TitheColors.statementInk)
                    .frame(width: geo.size.width * Metrics.fillFraction, height: Metrics.trackHeight)
                Circle()
                    .fill(TitheColors.statementInk)
                    .frame(width: Metrics.knobSize, height: Metrics.knobSize)
                    .offset(x: geo.size.width * Metrics.fillFraction - Metrics.knobSize / 2)
            }
            .frame(maxHeight: .infinity)
        }
        .frame(height: Metrics.sliderRowHeight)
    }

    // MARK: Scroll body — `SetTermsADark.dc.html:129-176` (visible portion)

    private var scrollBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionLabel(Copy.timeSection)

            termsRow(Copy.dateLabel, value: Copy.dateValue, showsChevron: true, labelDimmed: false)
            termsRow(Copy.startsLabel, value: Copy.startsValue, showsChevron: true, labelDimmed: false)
            termsRow(Copy.endsLabel, value: Copy.endsValue, showsChevron: true, labelDimmed: false)
            termsRow(Copy.lengthLabel, value: Copy.lengthValue, showsChevron: false, labelDimmed: true)

            Text(Copy.consequence)
                .font(TitheTypography.bodySmall)   // Roman 16 for a 15pt role — REPORTED
                .foregroundStyle(TitheColors.statementInk.opacity(Metrics.consequenceOpacity))
                .titheLineBox(.bodySmall)
                .padding(.top, Metrics.consequenceTopPadding)
                .fixedSize(horizontal: false, vertical: true)

            suggestionCard
                .padding(.top, Metrics.suggestionTopPadding)
        }
        .padding(.horizontal, Metrics.gutter)
    }

    private func sectionLabel(_ text: String) -> some View {
        TitheMicroLabel(text, tone: .flat, ink: TitheColors.statementInk.opacity(Metrics.sectionLabelOpacity))
            .padding(.top, Metrics.sectionLabelTopPadding)
            .padding(.bottom, Metrics.sectionLabelBottomPadding)
    }

    private func termsRow(_ label: String, value: String, showsChevron: Bool, labelDimmed: Bool) -> some View {
        HStack(spacing: Metrics.termsRowGap) {
            Text(label)
                .font(TitheTypography.bodyMedium)   // Roman 17 — exact
                .foregroundStyle(TitheColors.statementInk.opacity(labelDimmed ? Metrics.dimmedLabelOpacity : 1))
                .titheLineBox(.bodyMedium)
            Spacer(minLength: Metrics.termsRowGap)
            Text(value)
                .font(TitheTypography.labelMedium)  // Medium 18 for a 17pt role — REPORTED
                .monospacedDigit()
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.labelMedium)
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: Metrics.rowChevronSize, weight: .medium))
                    .foregroundStyle(TitheColors.statementInk.opacity(Metrics.rowChevronOpacity))
            }
        }
        .padding(.vertical, Metrics.termsRowVerticalPadding)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(TitheColors.statementInk.opacity(Metrics.rowRuleOpacity))
                .frame(height: TitheLayout.hairline * 2)
        }
    }

    /// `:170-176` — the "From your calendar" sunken card.
    private var suggestionCard: some View {
        VStack(alignment: .leading, spacing: Metrics.suggestionGap) {
            TitheMicroLabel(
                Copy.suggestionEyebrow,
                tone: .flat,
                ink: TitheColors.statementInk.opacity(Metrics.suggestionEyebrowOpacity)
            )
            Text(Copy.suggestionText)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.bodyMedium)
                .fixedSize(horizontal: false, vertical: true)
            Text(Copy.suggestionCTA)
                .font(TitheTypography.homeDateLabel)   // Medium 14 for a 15pt role — REPORTED
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.homeDateLabel)
                .padding(.vertical, Metrics.suggestionButtonVerticalPadding)
                .padding(.horizontal, Metrics.suggestionButtonHorizontalPadding)
                .overlay(
                    Capsule().stroke(
                        TitheColors.statementInk.opacity(Metrics.suggestionButtonBorderOpacity),
                        lineWidth: 1
                    )
                )
                .titheLineBox(.homeDateLabel)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Metrics.suggestionCardVerticalPadding)
        .padding(.horizontal, Metrics.suggestionCardHorizontalPadding)
        .background(RoundedRectangle(cornerRadius: Metrics.suggestionCardRadius).fill(TitheDark.termsCard))
    }

    // MARK: CTA bar — `SetTermsADark.dc.html:212-214`

    private var ctaBar: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            // CREAM, not skye. `SetTermsADark.dc.html:388-389` computes
            // `btnBg = bgIsDark ? '#F5F1EA' : '#1E1515'` and `btnFg` as its
            // contrast, so on this dark ground the pill is cream with
            // espresso ink — which is what both reference PNGs show.
            // Measured: shipping `.primary` (skye) put 56% of this screen's
            // whole diff in the bottom tenth on iteration 1.
            TithePillButton(variant.ctaLabel, style: .cream, action: beginAction)
                .padding(.top, Metrics.ctaBarTopPadding)
                .padding(.horizontal, Metrics.gutter)
                .padding(.bottom, Metrics.ctaBarBottomPadding)
                .background(
                    LinearGradient(
                        stops: [
                            .init(color: TitheDark.termsGround.opacity(0), location: 0.0),
                            .init(color: TitheDark.termsGround, location: Metrics.ctaFadeStop),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
        .ignoresSafeArea()
    }

    // MARK: - Copy (verbatim — `SetTermsADark.dc.html`'s own computed strings)

    enum Copy {
        /// `PATHS[0]` (`:321`) — `name` and `dest`. NOT `Tithe Commit
        /// Flow.dc.html`'s own `pathData`, whose Future destination is
        /// "Vanguard brokerage"; this component ships its own table and
        /// both references show THIS one.
        static let pathName = "Future"
        static let pathDestination = "Chase savings 4021"
        /// `:426` — `valueNote` for the money paths. The apostrophe is the
        /// source's own U+2019.
        static let amountNote = "What\u{2019}s your attention worth?"
        /// `:427-428` — `'$' + DOLLARS.min` / `'$' + group(DOLLARS.max)`.
        static let rangeLow = "$10"
        static let rangeHigh = "$500"
        static let timeSection = "Time to reclaim"
        static let dateLabel = "Date"
        /// `fmtDay(sel)` with `sel == today` (`:449`).
        static let dateValue = "Today"
        static let startsLabel = "Starts"
        static let endsLabel = "Ends"
        static let lengthLabel = "Length"
        /// `win` defaults to `{ start: '9:00 AM', end: '11:30 AM', mins: 150 }`
        /// (`:432`), and `duration` formats 150 as "2h 30m" (`:434`).
        static let startsValue = "9:00 AM"
        static let endsValue = "11:30 AM"
        static let lengthValue = "2h 30m"
        /// `:564` — `End early and ${bigValue} redirects to your ${path}.`
        static let consequence = "End early and $25 redirects to your Future."
        static let suggestionEyebrow = "From your calendar"
        static let suggestionText = "Deep Work is on your calendar, 9:00 AM to 11:30 AM."
        static let suggestionCTA = "Use this time"
    }

    enum Metrics {
        /// `:76`/`:78` — 62pt either way.
        static let statusRowHeight: CGFloat = 62
        /// `padding:0 24px` / `padding:2px 24px 22px` throughout.
        static let gutter: CGFloat = 24
        static let closeTapTarget: CGFloat = 44
        static let closeGlyphSize: CGFloat = 20
        /// The source's own `margin-left:-12px`.
        static let closePull: CGFloat = -12
        static let closeInkOpacity: Double = 0.62
        static let closeRowBottomPadding: CGFloat = 2

        static let headerTopPadding: CGFloat = 2
        static let headerBottomPadding: CGFloat = 22
        static let headerRuleOpacity: Double = 0.12
        static let headerRowGap: CGFloat = 12
        static let pathChevronGap: CGFloat = 7
        static let pathChevronSize: CGFloat = 13
        static let pathButtonVerticalPadding: CGFloat = 8
        /// `margin-left:-2px`.
        static let pathButtonPull: CGFloat = -2
        static let destinationOpacity: Double = 0.52
        static let pathRowToAmount: CGFloat = 14
        static let amountToNote: CGFloat = 6
        static let amountNoteOpacity: Double = 0.6
        static let noteToSlider: CGFloat = 16

        static let sliderRowHeight: CGFloat = 34
        static let trackHeight: CGFloat = 3
        static let knobSize: CGFloat = 22
        /// `pctFromDollars(25)` = `((25-10)/490)^(1/2.2)` = 0.2049, rendered
        /// by the source as `fillPct` 20.5% (`:552`, rounded to one decimal).
        /// Recorded as the resolved fraction rather than the formula because
        /// the amount is a fixture here, not a live control.
        static let fillFraction: CGFloat = 0.205
        static let railOpacity: Double = 0.38

        static let sectionLabelTopPadding: CGFloat = 24
        static let sectionLabelBottomPadding: CGFloat = 4
        static let sectionLabelOpacity: Double = 0.42
        static let termsRowVerticalPadding: CGFloat = 17
        static let termsRowGap: CGFloat = 9
        static let rowRuleOpacity: Double = 0.1
        static let rowChevronSize: CGFloat = 16
        static let rowChevronOpacity: Double = 0.34
        static let dimmedLabelOpacity: Double = 0.62

        static let consequenceTopPadding: CGFloat = 16
        static let consequenceOpacity: Double = 0.62

        static let suggestionTopPadding: CGFloat = 18
        static let suggestionCardVerticalPadding: CGFloat = 18
        static let suggestionCardHorizontalPadding: CGFloat = 20
        static let suggestionCardRadius: CGFloat = TitheRadius.block   // 18
        static let suggestionGap: CGFloat = 11
        static let suggestionEyebrowOpacity: Double = 0.46
        static let suggestionButtonVerticalPadding: CGFloat = 10
        static let suggestionButtonHorizontalPadding: CGFloat = 18
        static let suggestionButtonBorderOpacity: Double = 0.24

        static let ctaBarTopPadding: CGFloat = 22
        static let ctaBarBottomPadding: CGFloat = 34
        /// `linear-gradient(180deg, fade(bg) 0%, bg 26%)`.
        static let ctaFadeStop: CGFloat = 0.26
    }
}

// `#Preview` is NOT implicitly DEBUG-only — it expands in Release too, so a preview
// that names the `#if DEBUG` `ScreenFixtures` breaks the Release build exactly the way
// a property default did. The previews stay fixture-driven; the fence is what keeps
// them out of Release (integration plan Part 1, Task 1).
#if DEBUG
#Preview("sessionSetup") {
    SessionSetupScreen(variant: .hostedInCommitFlow, amountLabel: ScreenFixtures.futureAmountLabel)
}
#Preview("sessionSetupDark") {
    SessionSetupScreen(variant: .standalone, amountLabel: ScreenFixtures.futureAmountLabel)
}
#endif
