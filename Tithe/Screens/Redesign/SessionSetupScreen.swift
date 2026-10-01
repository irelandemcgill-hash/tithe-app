import SwiftUI
import FamilyControls
import ManagedSettings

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
// MARK: - SetupTermsScreen (S1 Terms, step 3, Task 7)

/// S1 Terms (`design_handoff_tithe_launch/screenshots/session/S1 Terms.png` and the S1 frame of
/// `boards/Session Loop Workbench.dc.html`). The live setup screen draws this under
/// `REDESIGN_ENABLED` (`SessionSetupView(boardLayout: true)`, which owns every read and action:
/// the picker, the stake, the length, the Health gate, the start); this view holds the drawing only.
///
/// The board: the X at `right:24px;top:52px` (40pt); a pinned header (`padding:100px 28px 22px;
/// gap:16px`): the quiet destination line "To %@" with a chevron (Medium 15 at 80%; opens S2), the
/// stake (Bold 80, -0.04em) over "What's your attention worth?" (Roman 17 at 75%, `gap:6px`), and
/// the slider (`height:6px` track at 15%, the fill `#A8C8E6`, a 24pt cream knob; the end labels
/// Roman 13 at 55%); the terms scrolling beneath (`padding:6px 28px 0; gap:24px`): "Time to
/// reclaim" with Starts, Ends and Length as separate cells (`min-height:56px; padding:0 18px;
/// border-radius:16px; gap:6px`; label Roman 16, value Medium 17), "Shielded" with the app row
/// (the 3px red edge, the member's app icons at 26pt, "N apps" and a chevron), the consequence
/// line (Roman 16 at 75%); and the glass "Start reclaiming" pinned at the foot over the board's
/// fade (`padding:48px 28px 34px`, the ground from 45%).
///
/// Her rulings through the approved plan: Starts reads "Now" and takes no tap (Q1); Ends takes a
/// tap (it sets the length); Length is derived and has no chevron; the calendar card and the
/// calendar toggle are off S1 for launch (REVISION item 21); "Recurring" goes; a Fitness member's
/// hero is the goal in its units and there is no slider (Q3).
struct SetupTermsScreen: View {

    /// Every string the screen draws, composed by the live screen (`SessionSetupView`).
    struct Content: Equatable {
        var destinationLine: String
        var heroValue: String
        /// A Fitness goal's unit ("steps"), drawn after the figure; nil on money.
        var heroUnit: String?
        var heroCaption: String
        /// Q3: money draws the slider; a Fitness goal does not.
        var showsSlider: Bool
        var rangeLow: String
        var rangeHigh: String
        var timeEyebrow: String
        var startsLabel: String
        var startsValue: String
        var endsLabel: String
        var endsValue: String
        var lengthLabel: String
        var lengthValue: String
        var shieldedEyebrow: String
        var appsLabel: String
        var consequence: String
        var ctaLabel: String
    }

    let content: Content
    @Binding var stakeFraction: Double
    /// The member's chosen apps, drawn as icons in the Shielded row (at most `Metrics.maxTiles`).
    var appTokens: [ApplicationToken] = []
    var closeAction: () -> Void = {}
    var destinationAction: () -> Void = {}
    var endsAction: () -> Void = {}
    var appsAction: () -> Void = {}
    var startAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .bottom) {
            TitheDark.ground.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    terms
                }
                .scrollBounceBehavior(.basedOnSize)
            }

            ctaBar

            closeButton
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
        }
        // The board's coordinates are the screen's (the header at 100, the X at 52, the CTA 34
        // above the bottom edge).
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }

    // MARK: Header (pinned)

    private var header: some View {
        VStack(alignment: .leading, spacing: Metrics.headerGap) {
            Button(action: destinationAction) {
                HStack(spacing: Metrics.destinationChevronGap) {
                    // R1 (step 3 picture fixes, T4, 2026-09-30): the destination line at 16, Medium as
                    // the board draws it (fix-b, batch A review: it was Roman `bodySmall`).
                    Text(content.destinationLine)
                        .font(TitheTypography.linkMedium16)
                        .foregroundStyle(TitheDark.ink80)
                        .lineLimit(1)
                    Image(systemName: "chevron.right")
                        .font(.system(size: Metrics.chevronSize, weight: .medium))
                        .foregroundStyle(TitheDark.ink60)
                        .accessibilityHidden(true)
                }
                // Net-zero idiom: the line grows to a 44pt tap and VoiceOver area without moving.
                .padding(.vertical, Metrics.destinationHitInset)
                .contentShape(Rectangle())
                .contentShape(.accessibility, Rectangle())
                .padding(.vertical, -Metrics.destinationHitInset)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: Metrics.heroGap) {
                HStack(alignment: .lastTextBaseline, spacing: Metrics.heroUnitGap) {
                    Text(content.heroValue)
                        .font(TitheTypography.setupStakeFigure)
                        .tracking(TitheTypography.RedesignTracking.setupStakeFigure)
                        .monospacedDigit()
                        .foregroundStyle(TitheDark.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(Metrics.figureMinimumScale)
                    if let unit = content.heroUnit {
                        Text(unit)
                            .font(TitheTypography.bodyMedium)
                            .foregroundStyle(TitheDark.ink75)
                    }
                }
                .accessibilityElement(children: .combine)
                Text(content.heroCaption)
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheDark.ink75)
            }

            if content.showsSlider {
                VStack(spacing: Metrics.sliderLabelGap - Metrics.knobOverhang) {
                    slider
                    HStack {
                        Text(content.rangeLow)
                        Spacer()
                        Text(content.rangeHigh)
                    }
                    .font(TitheTypography.subtitleSmall13)
                    .foregroundStyle(TitheDark.ink55)
                    .accessibilityHidden(true)
                }
                // The knob overhangs the 6pt track by 9pt above; the board's `padding-top:6px`
                // is measured to the track.
                .padding(.top, Metrics.sliderTop - Metrics.knobOverhang)
            }
        }
        .padding(.top, Metrics.headerTop)
        .padding(.horizontal, Metrics.gutter)
        .padding(.bottom, Metrics.headerBottom)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TitheDark.ground)
    }

    private var slider: some View {
        GeometryReader { geo in
            let width = max(geo.size.width, 1)
            let knobCenter = min(width, max(0, width * stakeFraction))
            ZStack(alignment: .leading) {
                Capsule().fill(TitheDark.ink.opacity(Metrics.trackOpacity)).frame(height: Metrics.trackHeight)
                Capsule().fill(TitheDark.blue).frame(width: knobCenter, height: Metrics.trackHeight)
                Circle()
                    .fill(TitheDark.ink)
                    .frame(width: Metrics.knobSize, height: Metrics.knobSize)
                    .offset(x: knobCenter - Metrics.knobSize / 2)
            }
            .frame(maxHeight: .infinity, alignment: .center)
            .padding(.vertical, Metrics.sliderHitInset)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in stakeFraction = min(1, max(0, value.location.x / width)) }
            )
            .padding(.vertical, -Metrics.sliderHitInset)
        }
        .frame(height: Metrics.knobSize)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(content.heroCaption)
        .accessibilityValue(content.heroValue)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: stakeFraction = min(1, stakeFraction + Metrics.adjustStep)
            case .decrement: stakeFraction = max(0, stakeFraction - Metrics.adjustStep)
            @unknown default: break
            }
        }
    }

    // MARK: Terms (scrolling)

    private var terms: some View {
        VStack(alignment: .leading, spacing: Metrics.sectionGap) {
            section(content.timeEyebrow) {
                row(label: content.startsLabel, value: content.startsValue, action: nil)
                row(label: content.endsLabel, value: content.endsValue, action: endsAction)
                row(label: content.lengthLabel, value: content.lengthValue, action: nil, isDerived: true)
            }
            section(content.shieldedEyebrow) {
                appsRow
            }
            Text(content.consequence)
                .font(TitheTypography.subtitleMedium)
                .foregroundStyle(TitheDark.ink75)
                .fixedSize(horizontal: false, vertical: true)
            // Clearance so the line is never under the pinned CTA and its fade.
            Color.clear.frame(height: Metrics.ctaClearance)
        }
        .padding(.top, Metrics.termsTop)
        .padding(.horizontal, Metrics.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func section<Rows: View>(_ eyebrow: String, @ViewBuilder rows: () -> Rows) -> some View {
        VStack(alignment: .leading, spacing: Metrics.eyebrowToRows) {
            Text(eyebrow)
                .font(TitheTypography.microValue)
                .tracking(TitheTypography.RedesignTracking.microValue)
                .textCase(.uppercase)
                .foregroundStyle(TitheDark.ink60)
                .titheLineBox(.microValue)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: Metrics.rowGap) { rows() }
        }
    }

    /// A terms cell. `action` nil draws no chevron and takes no tap (Starts, Q1; Length, derived).
    @ViewBuilder
    private func row(label: String, value: String, action: (() -> Void)?, isDerived: Bool = false) -> some View {
        let cell = HStack(spacing: Metrics.rowInnerGap) {
            Text(label)
                .font(TitheTypography.subtitleMedium)
                .foregroundStyle(isDerived ? TitheDark.ink70 : TitheDark.ink)
            Spacer(minLength: Metrics.rowInnerGap)
            Text(value)
                .font(TitheTypography.ctaLabel)
                .monospacedDigit()
                .foregroundStyle(isDerived ? TitheDark.ink85 : TitheDark.ink)
            if action != nil {
                Image(systemName: "chevron.right")
                    .font(.system(size: Metrics.chevronSize, weight: .medium))
                    .foregroundStyle(TitheDark.ink60)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, Metrics.rowPadding)
        .frame(minHeight: Metrics.rowMinHeight)
        .background(RoundedRectangle(cornerRadius: Metrics.rowRadius).fill(TitheDark.tile))
        .contentShape(RoundedRectangle(cornerRadius: Metrics.rowRadius))
        if let action {
            Button(action: action) { cell }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isButton)
        } else {
            cell.accessibilityElement(children: .combine)
        }
    }

    private var appsRow: some View {
        Button(action: appsAction) {
            HStack(spacing: Metrics.rowInnerGap) {
                HStack(spacing: Metrics.tileGap) {
                    ForEach(Array(appTokens.prefix(Metrics.maxTiles)), id: \.self) { token in
                        Label(token)
                            .labelStyle(.iconOnly)
                            .frame(width: Metrics.tileSize, height: Metrics.tileSize)
                            .clipShape(RoundedRectangle(cornerRadius: Metrics.tileRadius))
                    }
                }
                .accessibilityHidden(true)
                Spacer(minLength: Metrics.rowInnerGap)
                Text(content.appsLabel)
                    .font(TitheTypography.ctaLabel)
                    .foregroundStyle(TitheDark.ink)
                Image(systemName: "chevron.right")
                    .font(.system(size: Metrics.chevronSize, weight: .medium))
                    .foregroundStyle(TitheDark.ink60)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Metrics.rowPadding)
            .frame(minHeight: Metrics.rowMinHeight)
            .background(RoundedRectangle(cornerRadius: Metrics.rowRadius).fill(TitheDark.tile))
            .overlay(alignment: .leading) { HomeShieldEdge() }
            .clipShape(RoundedRectangle(cornerRadius: Metrics.rowRadius))
            .contentShape(RoundedRectangle(cornerRadius: Metrics.rowRadius))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: CTA (pinned) and close

    private var ctaBar: some View {
        TithePillButton(content.ctaLabel, style: .glass, action: startAction)
            .padding(.top, Metrics.ctaFadeTop)
            .padding(.horizontal, Metrics.gutter)
            .padding(.bottom, Metrics.ctaBottom)
            .background(
                LinearGradient(stops: [.init(color: TitheDark.ground.opacity(0), location: 0),
                                       .init(color: TitheDark.ground, location: Metrics.ctaFadeSolidAt)],
                               startPoint: .top, endPoint: .bottom)
                    .allowsHitTesting(false)
            )
            .ignoresSafeArea(edges: .bottom)
    }

    private var closeButton: some View {
        Button(action: closeAction) {
            Image(systemName: "xmark")
                .font(.system(size: Metrics.closeGlyphSize, weight: .regular))
                .foregroundStyle(TitheDark.ink80)
                .frame(width: Metrics.closeFrame, height: Metrics.closeFrame)
                // Net-zero idiom: 40 + 2*2 = 44 of tap and VoiceOver area.
                .padding(2)
                .contentShape(Rectangle())
                .contentShape(.accessibility, Rectangle())
                .padding(-2)
        }
        .padding(.trailing, Metrics.closeTrailing)
        .padding(.top, Metrics.closeTop)
        .ignoresSafeArea()
        .accessibilityLabel(Copy.close)
    }

    enum Copy {
        /// The same label the node's own close control carries (`SessionSetupScreen`).
        static let close = "Close"
    }

    enum Metrics {
        static let gutter: CGFloat = 28
        /// The header: `padding:100px 28px 22px; gap:16px`.
        static let headerTop: CGFloat = 100
        static let headerBottom: CGFloat = 22
        static let headerGap: CGFloat = 16
        static let destinationChevronGap: CGFloat = 6
        static let chevronSize: CGFloat = 13
        /// The destination line (Medium 15, 18pt tall) grows 13pt each way to a 44pt target.
        static let destinationHitInset: CGFloat = 13
        static let heroGap: CGFloat = 6
        static let heroUnitGap: CGFloat = 9
        static let figureMinimumScale: CGFloat = 0.5
        /// The slider block: `gap:10px; padding-top:6px`; the track `height:6px` at 15%; the knob 24.
        static let sliderTop: CGFloat = 6
        static let sliderLabelGap: CGFloat = 10
        static let trackHeight: CGFloat = 6
        static let trackOpacity: Double = 0.15
        static let knobSize: CGFloat = 24
        /// `top:-9px`: the knob's overhang above (and below) the 6pt track.
        static let knobOverhang: CGFloat = 9
        /// The 24pt slider row grows 10pt each way to a 44pt drag target.
        static let sliderHitInset: CGFloat = 10
        static let adjustStep: Double = 0.02
        /// The terms: `padding:6px 28px 0; gap:24px`; sections `gap:10px`; cells `gap:6px`.
        static let termsTop: CGFloat = 6
        static let sectionGap: CGFloat = 24
        static let eyebrowToRows: CGFloat = 10
        static let rowGap: CGFloat = 6
        static let rowMinHeight: CGFloat = 56
        static let rowPadding: CGFloat = 18
        static let rowRadius: CGFloat = 16
        static let rowInnerGap: CGFloat = 12
        /// The app tiles: `26px`, `border-radius:7px`, `gap:5px`; the board draws five.
        static let tileSize: CGFloat = 26
        static let tileRadius: CGFloat = 7
        static let tileGap: CGFloat = 5
        static let maxTiles = 5
        /// The CTA bar: `padding:48px 28px 34px`, the fade reaching the ground at 45%.
        static let ctaFadeTop: CGFloat = 48
        static let ctaBottom: CGFloat = 34
        static let ctaFadeSolidAt: Double = 0.45
        static let ctaClearance: CGFloat = 138
        /// The X: `right:24px;top:52px;width:40px;height:40px`, the glyph 22.
        static let closeTrailing: CGFloat = 24
        static let closeTop: CGFloat = 52
        static let closeFrame: CGFloat = 40
        static let closeGlyphSize: CGFloat = 20
    }
}

#if DEBUG
#Preview("sessionSetup") {
    SessionSetupScreen(variant: .hostedInCommitFlow, amountLabel: ScreenFixtures.futureAmountLabel)
}
#Preview("sessionSetupDark") {
    SessionSetupScreen(variant: .standalone, amountLabel: ScreenFixtures.futureAmountLabel)
}
#endif
