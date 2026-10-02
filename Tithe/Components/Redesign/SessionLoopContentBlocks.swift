import SwiftUI

// MARK: - Session-loop content blocks (Phase 6)
//
// `00-SHELL.md` names `carried` and `swipeCards` as content-block GRAMMARS
// shared by every row that needs them — the same status `pathCells`/`dealCells`/
// `steps` already have in `OnboardingContentBlocks.swift`: shared views for a
// 00-SHELL grammar with no primitive of its own, flagged as promotion
// candidates rather than a bypass of an existing primitive's contract.
//
// Also here: the three row/tile shapes the Commit Flow family draws that
// `TitheFactCell` cannot produce — its `.value`-emphasis row is
// label-then-value both left-aligned, where these are a left micro key against
// a right-aligned value (`reviewCells`), or a vertical value-over-label tile
// (`commitUnlock`). Phase 5's report already raised that gap
// (`phase5-report.md` §7.4); this section is the second call site to hit it,
// so it is reported again with a concrete shape rather than patched into
// `TitheFactCell`.

// MARK: - TitheCarriedBlock

/// `00-SHELL.md`'s `carried` block: "VStack gap 16, margin-top 34. Value Bold
/// 68 centered tabular. `of ...` Roman 14 `inkFaint`, margin-top -8. Track 3pt
/// with `#A8C8E6` fill. Window line Roman 14 `inkFaint`, centered." Ground
/// truth `Tithe Prototype.dc.html:373-382`.
struct TitheCarriedBlock: View {
    let value: String
    let ofLine: String
    let fraction: Double
    let windowLine: String

    var body: some View {
        VStack(spacing: 0) {
            TitheHeroFigure(value, ink: TitheColors.creamInk)
                .frame(maxWidth: .infinity)

            Spacer().frame(height: Metrics.gap + Metrics.ofLinePull)

            Text(ofLine)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                .titheLineBox(.subtitleSmall)
                .frame(maxWidth: .infinity, alignment: .center)

            Spacer().frame(height: Metrics.gap)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(TitheColors.creamInk.opacity(TitheOpacity.hairline))
                    Rectangle()
                        .fill(TitheColors.skye)
                        .frame(width: geo.size.width * min(1, max(0, fraction)))
                }
            }
            .frame(height: Metrics.trackHeight)
            // Decoration only (G3): the lines above and below state the same figures.
            .accessibilityHidden(true)

            Spacer().frame(height: Metrics.gap)

            Text(windowLine)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                .titheLineBox(.subtitleSmall)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.top, Metrics.topMargin)
    }

    enum Metrics {
        static let gap: CGFloat = 16
        /// The `of ...` line's own `margin-top:-8px`.
        static let ofLinePull: CGFloat = -8
        static let trackHeight: CGFloat = 3
        static let topMargin: CGFloat = 34
    }
}

// MARK: - TitheTermsRowCell

/// `commitReview`'s terms cell — `Tithe Commit Flow.dc.html:174-177`:
/// "radius 16, fill `rgba(245,241,234,0.09)`, padding 14/17, key Futura 11 /
/// 0.22em at 0.56, value Medium 19 tabular right-aligned."
struct TitheTermsRowCell: View {
    let key: String
    let value: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Metrics.gap) {
            TitheMicroLabel(key, tone: .flat, ink: TitheColors.statementInk.opacity(Metrics.keyOpacity))
            Spacer(minLength: Metrics.gap)
            Text(value)
                .font(TitheTypography.labelLarge)      // Medium 19 — exact
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.labelLarge)
        }
        .padding(.vertical, Metrics.verticalPadding)
        .padding(.horizontal, Metrics.horizontalPadding)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: Metrics.radius).fill(TitheColors.statementInk.opacity(Metrics.fillOpacity)))
    }

    enum Metrics {
        static let radius: CGFloat = TitheRadius.card   // 16
        static let fillOpacity: Double = 0.09
        static let keyOpacity: Double = 0.56
        static let verticalPadding: CGFloat = 14
        static let horizontalPadding: CGFloat = 17
        static let gap: CGFloat = 14
    }
}

// MARK: - TitheStatTile

/// Step 3, Task 9 fix (E1 laid out as the board draws it, `Session Loop Workbench.dc.html`, E1):
/// `background:#2E1F13;border-radius:18px;padding:18px;gap:6px`, the label ("A month of this",
/// Roman 14 at 60%) ABOVE the value ("2h 12m", Bold 24 at -0.02em). Replaces the Commit Flow tile
/// (value over an uppercase micro label at 0.56, below the 55% floor). E1 is its one caller.
struct TitheStatTile: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.gap) {
            Text(label)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheDark.ink60)
                .titheLineBox(.homeStatusCellLabel)
            Text(value)
                .font(TitheTypography.exitGateTileValue)
                .tracking(TitheTypography.RedesignTracking.exitGateTileValue)
                .foregroundStyle(TitheDark.ink)
                .lineLimit(1)
                .minimumScaleFactor(Metrics.valueMinimumScale)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Metrics.padding)
        .background(RoundedRectangle(cornerRadius: Metrics.radius).fill(TitheDark.tile))
        .accessibilityElement(children: .combine)
    }

    enum Metrics {
        static let radius: CGFloat = 18
        static let padding: CGFloat = 18
        static let gap: CGFloat = 6
        /// At accessibility sizes the one-line value scales down rather than wrap.
        static let valueMinimumScale: CGFloat = 0.5
    }
}

// MARK: - TitheExitGateFrame (E1 to E3)

/// Step 3, Task 9 fix: the exit gates' frame as the board draws it (`Session Loop
/// Workbench.dc.html`, E1 to E3): the flat ground, a LEFT-aligned column (`padding:<top>px 28px
/// 28px;display:flex;flex-direction:column;gap:<gap>px`), and the two pills at its foot
/// (`flex:1` spacer above them, the same gap between them). The column scrolls so a large text
/// size never pushes it under the pills; the pills stay at the foot. No mark, no tab bar (a
/// cover). The numbers are measured against the frame top, as the board's are, so the frame
/// ignores the safe area.
struct TitheExitGateFrame<Column: View, Actions: View>: View {
    let contentTop: CGFloat
    let gap: CGFloat
    @ViewBuilder let column: () -> Column
    @ViewBuilder let actions: () -> Actions

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheDark.ground.ignoresSafeArea()
            VStack(spacing: 0) {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: gap, content: column)
                        .padding(.top, contentTop)
                        .padding(.horizontal, TitheExitGateMetrics.gutter)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollBounceBehavior(.basedOnSize)
                VStack(spacing: gap, content: actions)
                    .padding(.top, gap)
                    .padding(.horizontal, TitheExitGateMetrics.gutter)
                    .padding(.bottom, TitheExitGateMetrics.bottom)
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }
}

/// The frame's numbers (a generic type cannot hold static stored properties).
enum TitheExitGateMetrics {
    /// `padding: … 28px`.
    static let gutter: CGFloat = 28
    static let bottom: CGFloat = 28
    /// E1: `padding:110px 28px 28px;gap:22px`.
    static let unlockTop: CGFloat = 110
    static let unlockGap: CGFloat = 22
    /// E2 and E3: `padding:130px 28px 28px;gap:24px`.
    static let gateTop: CGFloat = 130
    static let gateGap: CGFloat = 24
    /// The figure block: `gap:6px` between the figure and its label.
    static let figureLabelGap: CGFloat = 6
    /// At accessibility sizes the one-line figure scales down rather than wrap.
    static let figureMinimumScale: CGFloat = 0.5
}

/// The gates' figure and its sentence-case label (`font-weight:700;font-size:80px` or 96 on E2;
/// the label `font-size:18px;color:rgba(245,241,234,0.75)`). One VoiceOver stop.
struct TitheExitGateFigure: View {
    enum Scale { case standard, large }

    let value: String
    let label: String
    var scale: Scale = .standard
    /// E4 Philanthropy recedes: the figure at 85%, its label at 70% (the board's settled register).
    var valueInk: Color = TitheDark.ink
    var labelInk: Color = TitheDark.ink75

    var body: some View {
        VStack(alignment: .leading, spacing: TitheExitGateMetrics.figureLabelGap) {
            Text(value)
                .font(scale == .large ? TitheTypography.exitGateFigureLarge : TitheTypography.exitGateFigure)
                .tracking(scale == .large ? TitheTypography.RedesignTracking.exitGateFigureLarge
                                          : TitheTypography.RedesignTracking.exitGateFigure)
                .foregroundStyle(valueInk)
                .lineLimit(1)
                .minimumScaleFactor(TitheExitGateMetrics.figureMinimumScale)
            Text(label)
                .font(TitheTypography.bodyLarge)
                .foregroundStyle(labelInk)
                .titheLineBox(.homeFigureCaption)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - TitheSwipeDeck

/// `00-SHELL.md`'s `swipeCards` block and `Tithe Prototype.dc.html:224-258`:
/// "horizontal deck, card 230 wide, radius 24, padding 26/22,
/// `box-shadow: 0 20px 44px rgba(10,7,6,0.4)` — **this is the one sanctioned
/// shadow in the app**. Value Bold 26 / 1.16 / -0.026em tabular; line Roman 14
/// / 1.4. Selected name Bold 19 below the deck, then dots 6pt tall, radius 3,
/// active wider. Drag or tap, 200ms ease, no spring."
///
/// TYPE-RAMP NOTE: the selected name is Bold **19**; the ramp's nearest Bold
/// rung is `blockTitle` (22). Used and REPORTED.
struct TitheSwipeDeck: View {
    struct Card: Equatable {
        let name: String
        let value: String
        let line: String
        let icon: Icon

        enum Icon { case carry, resume, give }
    }

    let cards: [Card]
    @State var index: Int = 0
    /// Plan 5 (G14): reports the index a drag settles on; the fixture route leaves it unused.
    var onSettle: (Int) -> Void = { _ in }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drag: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                ForEach(Array(cards.enumerated()), id: \.offset) { position, card in
                    let relative = Double(position) - Double(index) - Double(drag) / Double(Metrics.cardStride)
                    cardView(card)
                        .frame(width: Metrics.cardWidth)
                        .scaleEffect(Metrics.scale(forRelative: relative))
                        .opacity(Metrics.opacity(forRelative: relative))
                        .offset(x: CGFloat(relative) * Metrics.cardStride)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .onChanged { drag = $0.translation.width }
                    .onEnded { value in
                        let settled = Metrics.settledIndex(from: index, drag: value.translation.width, count: cards.count)
                        withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.settleDuration), reduceMotion: reduceMotion)) {
                            drag = 0
                            index = settled
                        }
                        onSettle(settled)
                    }
            )

            Spacer().frame(height: Metrics.footerTopPadding)

            Text(cards.indices.contains(index) ? cards[index].name : (cards.first?.name ?? ""))
                .font(TitheTypography.blockTitle)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .foregroundStyle(TitheColors.creamInk)
                .titheLineBox(.blockTitle)

            Spacer().frame(height: Metrics.footerGap)

            HStack(spacing: Metrics.dotGap) {
                ForEach(cards.indices, id: \.self) { position in
                    Capsule()
                        .fill(position == index ? TitheColors.skye : TitheColors.statementInk.opacity(Metrics.inactiveDotOpacity))
                        .frame(width: position == index ? Metrics.activeDotWidth : Metrics.dotSize, height: Metrics.dotSize)
                }
            }
        }
        .padding(.top, Metrics.deckTopPadding)
        .padding(.bottom, Metrics.deckBottomPadding)
        // VoiceOver fix wave 2026-09-21 (G1): a drag cannot be performed by VoiceOver, and
        // "Continue" committed card 0 for every such member. One adjustable element; every
        // spoken word is the selected card's own drawn text.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(cards.indices.contains(index) ? cards[index].name : "")
        .accessibilityValue(cards.indices.contains(index) ? "\(cards[index].value), \(cards[index].line)" : "")
        .accessibilityAdjustableAction { direction in
            let step: Int
            switch direction {
            case .increment: step = 1
            case .decrement: step = -1
            @unknown default: return
            }
            let adjusted = Metrics.adjustedIndex(from: index, by: step, count: cards.count)
            guard adjusted != index else { return }
            withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.settleDuration), reduceMotion: reduceMotion)) {
                index = adjusted
            }
            onSettle(adjusted)
        }
    }

    private func cardView(_ card: Card) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                Circle().fill(Metrics.iconFill(for: card.icon))
                Image(systemName: Metrics.iconSymbol(for: card.icon))
                    .font(.system(size: Metrics.iconGlyphSize, weight: .regular))
                    .foregroundStyle(Metrics.iconInk(for: card.icon))
            }
            .frame(width: Metrics.iconSize, height: Metrics.iconSize)

            Spacer(minLength: 0)

            Text(card.value)
                .font(TitheTypography.priceFigure)
                .tracking(TitheTypography.RedesignTracking.priceFigure)
                .monospacedDigit()
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(.priceFigure)

            Spacer().frame(height: Metrics.cardValueToLineGap)

            Text(card.line)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheColors.statementInk.opacity(Metrics.cardLineOpacity))
                .titheLineBox(.subtitleSmall)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(.vertical, Metrics.cardVerticalPadding)
        .padding(.horizontal, Metrics.cardHorizontalPadding)
        .background(RoundedRectangle(cornerRadius: Metrics.cardRadius).fill(TitheDark.deckCard))
        // "the one sanctioned shadow in the app" — 00-SHELL's own words.
        .shadow(color: Metrics.shadowColor, radius: Metrics.shadowRadius, x: 0, y: Metrics.shadowOffsetY)
    }

    enum Metrics {
        static let cardWidth: CGFloat = 230
        /// `Tithe Prototype.dc.html:926` — `const CARD_W = 250`. Deliberately
        /// wider than the card, which is what produces the 20pt gutter between
        /// neighbouring cards.
        static let cardStride: CGFloat = 250
        static let cardRadius: CGFloat = TitheRadius.deck   // 24
        static let cardVerticalPadding: CGFloat = 26
        static let cardHorizontalPadding: CGFloat = 22
        static let cardValueToLineGap: CGFloat = 6
        static let cardLineOpacity: Double = 0.62
        static let iconSize: CGFloat = 40
        static let iconGlyphSize: CGFloat = 18
        static let shadowColor = Color(red: 10.0 / 255, green: 7.0 / 255, blue: 6.0 / 255).opacity(0.4)
        static let shadowRadius: CGFloat = 22   // CSS blur 44 -> SwiftUI radius 44/2
        static let shadowOffsetY: CGFloat = 20
        static let deckTopPadding: CGFloat = 26
        static let deckBottomPadding: CGFloat = 4
        static let footerTopPadding: CGFloat = 30
        static let footerGap: CGFloat = 18
        static let dotGap: CGFloat = 7
        static let dotSize: CGFloat = 6
        static let activeDotWidth: CGFloat = 20
        static let inactiveDotOpacity: Double = 0.24
        static let settleDuration: Double = 0.2
        /// `Tithe Prototype.dc.html:951` — `if (drag < -60) idx++ else if
        /// (drag > 60) idx--`.
        static let dragCommitDistance: CGFloat = 60

        static func scale(forRelative relative: Double) -> Double {
            max(0.82, 1 - abs(relative) * 0.16)
        }

        static func opacity(forRelative relative: Double) -> Double {
            max(0.32, 1 - abs(relative) * 0.62)
        }

        static func settledIndex(from index: Int, drag: CGFloat, count: Int) -> Int {
            guard count > 0 else { return 0 }
            if drag < -dragCommitDistance { return min(count - 1, index + 1) }
            if drag > dragCommitDistance { return max(0, index - 1) }
            return index
        }

        /// VoiceOver / Switch Control adjust: one card per step, clamped, the same
        /// range a settled drag can reach.
        static func adjustedIndex(from index: Int, by step: Int, count: Int) -> Int {
            guard count > 0 else { return 0 }
            return min(count - 1, max(0, index + step))
        }

        static func iconSymbol(for icon: Card.Icon) -> String {
            switch icon {
            case .carry: return "clock"
            case .resume: return "play.fill"
            case .give: return "heart"
            }
        }

        static func iconFill(for icon: Card.Icon) -> Color {
            switch icon {
            case .carry: return TitheColors.statementInk.opacity(0.10)
            case .resume: return TitheColors.skye.opacity(0.16)
            case .give: return TitheColors.cream.opacity(0.16)
            }
        }

        static func iconInk(for icon: Card.Icon) -> Color {
            switch icon {
            case .carry: return TitheColors.statementInk.opacity(TitheOpacity.strong)
            case .resume: return TitheColors.skye
            case .give: return TitheColors.cream
            }
        }
    }
}

// MARK: - TitheCoverPhoto

/// CSS `background-size:cover; background-position:<x%> <y%>` reproduced
/// exactly. Several session-loop photographs are positioned off-centre —
/// `whiskey-cash` at `50% 46%`, `tennis-court` at `50% 52%`,
/// `woman-lamb-ledge` at `52% 34%` (`Tithe Commit Flow.dc.html:392-396`),
/// `poolside-towel` at `50% 72%` (`:168`) — and `.scaledToFill()` alone always
/// centres, which on the Philanthropy panel is a 16-percentage-point crop
/// error, not a rounding one.
///
/// The rule CSS implements: with the image scaled to cover, the point at
/// `p%` of the IMAGE is placed at `p%` of the CONTAINER. So the top edge sits
/// at `(containerH - scaledH) * py`, which is `(containerH - scaledH) *
/// (py - 0.5)` away from centred. Intrinsic size comes from `UIImage`, so an
/// absent asset degrades to the placeholder rather than dividing by zero.
struct TitheCoverPhoto: View {
    let name: String
    var anchor: UnitPoint = .center
    var placeholder: Color = TitheDark.sessionFrame

    var body: some View {
        GeometryReader { geo in
            if let intrinsic = UIImage(named: name)?.size, intrinsic.width > 0, intrinsic.height > 0 {
                let scale = max(geo.size.width / intrinsic.width, geo.size.height / intrinsic.height)
                let scaled = CGSize(width: intrinsic.width * scale, height: intrinsic.height * scale)
                Image(name)
                    .resizable()
                    .frame(width: scaled.width, height: scaled.height)
                    .offset(
                        x: (geo.size.width - scaled.width) * (anchor.x - 0.5),
                        y: (geo.size.height - scaled.height) * (anchor.y - 0.5)
                    )
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            } else {
                placeholder
            }
        }
    }
}

// MARK: - TithePathPanel

/// S2's photographed panel (step 3, Task 6; `Session Loop Workbench.dc.html`, S2): the member's
/// photograph in a `border-radius:22px` card, the board's scrim `linear-gradient(180deg,
/// rgba(34,22,12,0) 40%, rgba(34,22,12,0.85) 100%)`, and bottom-left content (`left:20px;
/// right:20px; bottom:18px; gap:4px`): the path name Bold 26 at -0.02em, sentence case, and the
/// member's own destination Roman 15 at 80%. The current path carries the glass border
/// (`1.5px solid rgba(168,200,230,0.7)`); the others none. Replaces the Commit Flow panel (the
/// side scrim, the uppercase name, the selection dot).
struct TithePathPanel: View {
    let name: String
    let destination: String
    let photo: String
    var photoAnchor: UnitPoint = .center
    var isSelected: Bool = false
    /// Register section T addendum 55. False: the photograph dims (`TitheOpacity.heavy`, controller
    /// ruling: nothing below 55%), the caller passes P-183 as the destination line, no border.
    /// FIX ROUND 1 (I1): not a button AT ALL (`.disabled` on a plain-style button makes the system
    /// dim the whole label on top of ours), and ONLY the photograph is dimmed: the name, "Coming
    /// soon" and the scrim keep full strength.
    var isAvailable: Bool = true
    var action: () -> Void = {}

    var body: some View {
        if isAvailable {
            Button(action: action) { content }
                .buttonStyle(.plain)
                .accessibilityLabel("\(name), \(destination)")
                // U-7 (UX audit 2026-09-20): the label named the path and its destination but never
                // said which one is CURRENTLY selected. The visible micro-label the audit also floats
                // needs a new string and is out of this plan; the trait needs none.
                .accessibilityAddTraits(isSelected ? .isSelected : [])
        } else {
            content
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(name), \(destination)")
                .accessibilityRemoveTraits(.isButton)
        }
    }

    private var content: some View {
        ZStack(alignment: .bottomLeading) {
            TitheCoverPhoto(name: photo, anchor: photoAnchor)
                .opacity(isAvailable ? 1 : TitheOpacity.heavy)
            LinearGradient(
                stops: [
                    .init(color: TitheDark.ground.opacity(0), location: Metrics.scrimStart),
                    .init(color: TitheDark.ground.opacity(Metrics.scrimEnd), location: 1.0),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            VStack(alignment: .leading, spacing: Metrics.nameToDestGap) {
                Text(name)
                    .font(TitheTypography.priceFigure)
                    .tracking(Metrics.nameTracking)
                    .foregroundStyle(TitheDark.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.minimumScale)
                Text(destination)
                    .font(TitheTypography.Handoff.body)
                    .foregroundStyle(TitheDark.ink80)
                    .lineLimit(2)
            }
            .padding(.horizontal, Metrics.contentInset)
            .padding(.bottom, Metrics.contentBottom)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
        .clipShape(RoundedRectangle(cornerRadius: Metrics.radius))
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: Metrics.radius)
                    .strokeBorder(TitheColors.skye.opacity(Metrics.borderOpacity), lineWidth: Metrics.borderWidth)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: Metrics.radius))
    }

    enum Metrics {
        static let radius: CGFloat = 22
        static let scrimStart: Double = 0.40
        static let scrimEnd: Double = 0.85
        static let contentInset: CGFloat = 20
        static let contentBottom: CGFloat = 18
        static let nameToDestGap: CGFloat = 4
        /// -0.02em x 26pt.
        static let nameTracking: CGFloat = -0.02 * 26
        static let minimumScale: CGFloat = 0.7
        static let borderWidth: CGFloat = 1.5
        static let borderOpacity: Double = 0.7
    }
}

// MARK: - TitheSentenceFlow (R-H2 spike, register addendum 56)

/// A sentence laid out word by word, so one word can be a system view (`Label(applicationToken)`,
/// whose name the app never sees as text) and the sentence still wraps like text. Each subview is
/// one word carrying its own trailing space; a line breaks before a word that would pass the
/// width; a word wider than the line takes a line alone. Words share their line's bottom edge.
struct TitheSentenceFlow: Layout {
    var lineSpacing: CGFloat = 0

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let lines = Self.lines(widths: sizes.map(\.width), maxWidth: proposal.width ?? .infinity)
        let height = lines.map { $0.map { sizes[$0].height }.max() ?? 0 }.reduce(0, +)
            + lineSpacing * CGFloat(max(0, lines.count - 1))
        let width = lines.map { $0.map { sizes[$0].width }.reduce(0, +) }.max() ?? 0
        return CGSize(width: min(proposal.width ?? width, width), height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        var y = bounds.minY
        for line in Self.lines(widths: sizes.map(\.width), maxWidth: bounds.width) {
            let lineHeight = line.map { sizes[$0].height }.max() ?? 0
            var x = bounds.minX
            for index in line {
                subviews[index].place(at: CGPoint(x: x, y: y + lineHeight - sizes[index].height),
                                      anchor: .topLeading, proposal: ProposedViewSize(sizes[index]))
                x += sizes[index].width
            }
            y += lineHeight + lineSpacing
        }
    }

    /// Greedy line breaking over the words' widths: the indices on each line.
    static func lines(widths: [CGFloat], maxWidth: CGFloat) -> [[Int]] {
        var lines: [[Int]] = []
        var current: [Int] = []
        var x: CGFloat = 0
        for (index, width) in widths.enumerated() {
            if !current.isEmpty && x + width > maxWidth {
                lines.append(current)
                current = []
                x = 0
            }
            current.append(index)
            x += width
        }
        if !current.isEmpty { lines.append(current) }
        return lines
    }
}
