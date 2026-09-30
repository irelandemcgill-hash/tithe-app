import SwiftUI

// MARK: - Commit Flow session screens (Phase 6)
//
// `_claude_code/screens/06-session-loop.md`. Four nodes whose ground truth is
// `Tithe Commit Flow.dc.html`, reached through `Tithe Prototype.dc.html`'s own
// `isCommit` branch (`:56`) with `commitScreen` set by the map at `:823-827`:
//
//   commitPaths   -> 'paths'   (`Tithe Commit Flow.dc.html:140-164`)
//   commitReview  -> 'review'  (`:166-198`)
//   shield        -> 'shield'  (`:200-234`)
//   sessionActive -> 'shield'  ** THE SAME SCREEN ** — see the divergence note
//   commitUnlock  -> 'unlock'  (`:236-268`)
//
// DIVERGENCE, REPORTED, NOT RESOLVED HERE (`07-DECISIONS.md` §1 — markup wins,
// the divergence is reported for reconciliation in the prototype source):
// `06-session-loop.md`'s §`sessionActive` describes a shell screen with a
// `clock` block, tracked-caps elapsed headline ("38 MINUTES IN."), an OUTLINE
// "STEP AWAY" pill and a "View terms" secondary. The prototype's own node table
// (`Tithe Prototype.dc.html:517`) instead routes `sessionActive` to
// `Tithe Commit Flow` with `commitScreen: 'shield'` — the identical panel
// `shield` renders. `reference/sessionActive.png` and `reference/shield.png`
// confirm it: the two are the same picture. The prose's `clock`-block
// definition still EXISTS in the file (`:1320-1341`) but is dead — `isCommit`
// wins over `isNew` for that node. Built here as the markup shows.
//
// SECOND DIVERGENCE, REPORTED: `06-session-loop.md`'s Section acceptance says
// "the shield CTA is 272pt wide — the one exception". That 272 is
// `Tithe Shield.dc.html:73`'s own shield phase. The node `shield` renders the
// COMMIT FLOW panel, whose CTA is `width:100%` inside a 32pt gutter
// (`Tithe Commit Flow.dc.html:228`) = 338pt, and `reference/shield.png`
// measures the pill at ~337pt. `TitheLayout.shieldCTAWidth` (272) is therefore
// NOT used by any Phase 6 node; it stays in the token table for the standalone
// Shield component. Reported, not silently reconciled either way.
//
// BOUNDARY: router-only visual, no engine, no money path.

// MARK: - CommitPathsScreen (`commitPaths`)

/// `Tithe Commit Flow.dc.html:140-164`. Full-bleed three-panel chooser on
/// `#100B0A`, grain 150pt / multiply / 0.20, a 56pt lead-in, a header row
/// (34pt back button pulled 9pt left, micro label "Where it redirects"), then
/// three equal-height photographic panels in the fixed order
/// FUTURE - FITNESS - PHILANTHROPY.
struct CommitPathsScreen: View {
    let selected: RedesignOnboardingPath
    /// F-12: the member's OWN destinations, keyed by path, from the live mount
    /// (`RedesignSetupFlow.swift`). nil — the debug router's fixture route and
    /// the preview — keeps the node's own `pathData` lines, so the `commitPaths`
    /// capture is byte-unchanged.
    var destinations: [RedesignOnboardingPath: String]? = nil
    var backAction: () -> Void = {}
    var pickAction: (RedesignOnboardingPath) -> Void = { _ in }

    /// The kill-switch seam (founder ruling 2026-09-19). This ONE screen is both redesign
    /// doors onto the paths — the setup flow's `.paths` step (`RedesignSetupFlow.swift`) and
    /// the terms screen's path pill (`SessionSetupView.swift`, inside its
    /// `#if REDESIGN_ENABLED` arm) — so the filter belongs here rather than at either mount.
    /// OBSERVED for the same reason `ForkScreen` observes it: in Release the seed is `false`
    /// until the once-per-launch fetch returns.
    @ObservedObject private var launchConfig = LaunchConfigService.shared

    /// A panel's second line: the member's own destination where the live mount
    /// named one, else the node literal.
    func destination(for path: RedesignOnboardingPath) -> String {
        destinations?[path] ?? Copy.destination(for: path)
    }

    var body: some View {
        ZStack {
            TitheDark.sessionFrame.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer().frame(height: Metrics.topInset)

                HStack(spacing: Metrics.headerGap) {
                    Button(action: backAction) {
                        // Glyph-metrics round, 2026-09-07 — SF `chevron.left`
                        // replaced by the ported Lucide `chevron-left`.
                        // `Tithe Commit Flow.dc.html:146`: `width="20" height="20"
                        // viewBox="0 0 24 24" stroke-width="1.6"` round cap/join,
                        // `d="M15 18l-6-6 6-6"`, in the `width:34px;height:34px;
                        // margin-left:-9px` button at `:145`, `color:
                        // rgba(245,241,234,0.82)`.
                        TitheChevronBackGlyph(
                            size: Metrics.backGlyphSize,
                            strokeWidthInViewBox: Metrics.backGlyphStrokeWidth,
                            ink: TitheColors.statementInk.opacity(Metrics.backInkOpacity)
                        )
                        .frame(width: Metrics.backTapTarget, height: Metrics.backTapTarget)
                        // D14 / B-23 (UX audit 2026-09-20): 34pt drawn frame doubled as the tap
                        // target. The house's net-zero idiom (`AuditContentBlocks.ratingPill`):
                        // padding grows the frame BEFORE `contentShape` captures it, then an
                        // equal negative padding shrinks it back for layout — 34 + 2*5 = 44 of
                        // tap/VoiceOver area, glyph unmoved.
                        .padding(5)
                        .contentShape(Rectangle())
                        .contentShape(.accessibility, Rectangle())
                        .padding(-5)
                    }
                    .padding(.leading, Metrics.backPull)
                    .accessibilityLabel("Back")

                    TitheMicroLabel(
                        Copy.eyebrow,
                        tone: .flat,
                        ink: TitheColors.statementInk.opacity(Metrics.eyebrowOpacity)
                    )
                    Spacer(minLength: 0)
                }
                .padding(.top, Metrics.headerTopPadding)
                .padding(.horizontal, Metrics.headerGutter)
                .padding(.bottom, Metrics.headerBottomPadding)

                // Kill-switch list, not `allCases`. With savings dark the chooser draws two
                // equal panels (they divide the same height between them) and, for a member
                // whose stored method IS Future, nothing is marked current — their stored
                // method stands untouched, they simply cannot newly choose it here. That is
                // the shipped Settings switcher's own posture (`Screen6_Redirect.swift:279`).
                ForEach(RedesignPathMapping.offeredPaths(savingsEnabled: launchConfig.savingsEnabled), id: \.self) { path in
                    TithePathPanel(
                        name: path.name,
                        destination: destination(for: path),
                        photo: Metrics.photoAsset(for: path),
                        photoAnchor: Metrics.photoAnchor(for: path),
                        isSelected: path == selected,
                        action: { pickAction(path) }
                    )
                    .frame(maxHeight: .infinity)
                }
            }
            .ignoresSafeArea()

            GrainLayer(opacity: Metrics.grainOpacity, tileSize: Metrics.grainTile, blendMode: .multiply)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
        .preferredColorScheme(.dark)
    }

    /// Destinations are `Tithe Commit Flow.dc.html:392-396`'s own `pathData`
    /// — NOT `SetTermsADark.dc.html:321-325`'s different set ("Chase savings
    /// 4021" / "Apple Health" / "Red Cross"), which is that component's own
    /// table. `reference/commitPaths.png` confirms this one.
    enum Copy {
        static let eyebrow = "Where it redirects"

        static func destination(for path: RedesignOnboardingPath) -> String {
            switch path {
            case .future: return "Vanguard brokerage"
            case .fitness: return "10,000 steps"
            case .philanthropy: return "Direct Relief"
            }
        }
    }

    enum Metrics {
        static let topInset: CGFloat = 56
        static let headerGutter: CGFloat = 24
        static let headerTopPadding: CGFloat = 6
        static let headerBottomPadding: CGFloat = 18
        static let headerGap: CGFloat = 8
        static let backTapTarget: CGFloat = 34
        static let backGlyphSize: CGFloat = 20
        /// `Tithe Commit Flow.dc.html:146` — `stroke-width="1.6"`.
        static let backGlyphStrokeWidth: CGFloat = 1.6
        /// The source's own `margin-left:-9px` on the back button.
        static let backPull: CGFloat = -9
        static let backInkOpacity: Double = 0.82
        static let eyebrowOpacity: Double = 0.62
        static let grainTile: CGFloat = 150
        static let grainOpacity: Double = 0.20

        /// Already-registered slots, from an earlier drop of the same three
        /// rasters (`whiskey-cash` 1538x1023, `tennis-court` 1024x1536,
        /// `woman-lamb-ledge` 1206x798 — dimensions verified against the
        /// handoff's own files, not assumed from the names).
        static func photoAsset(for path: RedesignOnboardingPath) -> String {
            switch path {
            case .future: return "commitPathFuture-default"
            case .fitness: return "commitPathFitness-default"
            case .philanthropy: return "commitPathPhilanthropy-default"
            }
        }

        /// `Tithe Commit Flow.dc.html:393-395`'s own `background-position`
        /// values. Philanthropy's `34%` is 16 percentage points off centre —
        /// a real crop, not a rounding difference.
        static func photoAnchor(for path: RedesignOnboardingPath) -> UnitPoint {
            switch path {
            case .future: return UnitPoint(x: 0.50, y: 0.46)
            case .fitness: return UnitPoint(x: 0.50, y: 0.52)
            case .philanthropy: return UnitPoint(x: 0.52, y: 0.34)
            }
        }
    }
}

// MARK: - CommitReviewScreen (`commitReview`): S3

/// S3 Review (step 3, Task 5; `design_handoff_tithe_launch/screenshots/session/S3 Review.png` and
/// the S3 frame of `boards/Session Loop Workbench.dc.html`). Replaces the Commit Flow panel
/// (centred uppercase headline, rows, the masked photograph, the grain).
///
/// The board: a flat ground, no photograph; the back chevron at `left:22px;top:52px` (40pt, the
/// glyph 22 at 80%); a column with `padding:110px 28px 28px; gap:20px`: the headline, sentence
/// case and left-aligned (Bold 48, -0.03em; P-158 "%@. Reclaim them." with the length from
/// `fmtDur`), a 2x2 of cells (`grid 1fr 1fr; gap:12px`, `#2E1F13`, `border-radius:18px;
/// padding:18px; gap:6px`: the key Roman 14 at 60%, a figure Bold 30 or a text value Bold 22 at
/// -0.02em), the Shielded cell with the 3px red edge, the note (Roman 17 at 75%), flexible space,
/// and the glass "Slide to commit".
///
/// Q5: when the engine refuses the start, the cover stays up and one line (P-124, PROPOSED)
/// sits above the slider; the slider stays enabled.
///
/// The slide is the point: `TitheSlideToCommit` has no tap path at all.
struct CommitReviewScreen: View {
    let cells: [TermsCell]
    /// P-158, composed by `RedesignSessionLoopMapping.reviewHeadline` ("2h 30m. Reclaim them.").
    let headline: String
    /// Q5's refusal line; nil draws nothing.
    var refusalNotice: String? = nil
    var backAction: () -> Void = {}
    var commitAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheDark.ground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: Metrics.contentTop)

                Text(headline)
                    .font(TitheTypography.sessionReviewHeadline)
                    .tracking(TitheTypography.RedesignTracking.sessionReviewHeadline)
                    .foregroundStyle(TitheDark.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)

                Spacer().frame(height: Metrics.columnGap)

                VStack(spacing: Metrics.cellGap) {
                    ForEach(Array(Self.rows(of: cells).enumerated()), id: \.offset) { _, row in
                        HStack(alignment: .top, spacing: Metrics.cellGap) {
                            ForEach(row) { cell in reviewCell(cell) }
                            if row.count == 1 { Color.clear.frame(maxWidth: .infinity) }
                        }
                        // The board's grid stretches each row's cells to the taller one.
                        .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Spacer().frame(height: Metrics.columnGap)

                Text(Copy.note)
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.bodyMedium)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: Metrics.columnGap)

                if let refusalNotice {
                    Text(refusalNotice)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheDark.ink75)
                        .titheLineBox(.subtitleSmall)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, Metrics.noticeToSlide)
                }

                TitheSlideToCommit(style: .glass, onCompleted: commitAction)

                Spacer().frame(height: Metrics.contentBottom)
            }
            .padding(.horizontal, Metrics.gutter)
            // H-3 residual (polish round, 2026-09-07): at AX5 the note and the slide control were
            // pushed onto the frame's bottom edge; a no-op at every standard size.
            .titheAccessibilitySizeFallback()
            .ignoresSafeArea()

            backButton
        }
        .preferredColorScheme(.dark)
    }

    /// The cells two to a row, in order (the board's `grid-template-columns:1fr 1fr`).
    static func rows(of cells: [TermsCell]) -> [[TermsCell]] {
        stride(from: 0, to: cells.count, by: 2).map { Array(cells[$0..<min($0 + 2, cells.count)]) }
    }

    private func reviewCell(_ cell: TermsCell) -> some View {
        VStack(alignment: .leading, spacing: Metrics.cellLineGap) {
            Text(cell.key)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheDark.ink60)
                .titheLineBox(.subtitleSmall)
            if cell.isFigure {
                Text(cell.value)
                    .font(TitheTypography.homeTitleHeadline)
                    .tracking(TitheTypography.RedesignTracking.homeCellFigure)
                    .foregroundStyle(TitheDark.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.figureMinimumScale)
            } else {
                Text(cell.value)
                    .font(TitheTypography.blockTitle)
                    .tracking(TitheTypography.RedesignTracking.blockTitle)
                    .foregroundStyle(TitheDark.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(Metrics.cellPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: Metrics.cellRadius).fill(TitheDark.tile))
        .overlay(alignment: .leading) {
            if cell.marksShield { HomeShieldEdge() }
        }
        .clipShape(RoundedRectangle(cornerRadius: Metrics.cellRadius))
        .accessibilityElement(children: .combine)
    }

    private var backButton: some View {
        Button(action: backAction) {
            TitheChevronBackGlyph(
                size: Metrics.backGlyphSize,
                strokeWidthInViewBox: Metrics.backGlyphStrokeWidth,
                ink: TitheDark.ink80
            )
            .frame(width: Metrics.backTapTarget, height: Metrics.backTapTarget)
            // D14 / B-23 (UX audit 2026-09-20): the drawn frame grows to a 44pt tap target by
            // the net-zero idiom (see CommitPathsScreen's back button, above): 40 + 2*2 = 44.
            .padding(2)
            .contentShape(Rectangle())
            .contentShape(.accessibility, Rectangle())
            .padding(-2)
        }
        .padding(.leading, Metrics.backLeading)
        .padding(.top, Metrics.backTop)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .ignoresSafeArea()
        .accessibilityLabel("Back")
    }

    enum Copy {
        static let note = "Nothing moves unless you end early."
    }

    enum Metrics {
        /// `padding:110px 28px 28px`.
        static let contentTop: CGFloat = 110
        static let gutter: CGFloat = 28
        static let contentBottom: CGFloat = 28
        /// The column's `gap:20px`.
        static let columnGap: CGFloat = 20
        /// `grid gap:12px`; each cell `border-radius:18px;padding:18px;gap:6px`.
        static let cellGap: CGFloat = 12
        static let cellRadius: CGFloat = 18
        static let cellPadding: CGFloat = 18
        static let cellLineGap: CGFloat = 6
        static let figureMinimumScale: CGFloat = 0.5
        /// Q5's line sits one small gap above the slider.
        static let noticeToSlide: CGFloat = 12
        /// The back control: `left:22px;top:52px;width:40px;height:40px`, the glyph 22 at
        /// `stroke-width:1.5`.
        static let backLeading: CGFloat = 22
        static let backTop: CGFloat = 52
        static let backTapTarget: CGFloat = 40
        static let backGlyphSize: CGFloat = 22
        static let backGlyphStrokeWidth: CGFloat = 1.5
    }
}

// MARK: - ShieldScreen (`shield` AND `sessionActive`): S5

/// S5 Shield (step 3, Task 3; `design_handoff_tithe_launch/screenshots/session/S5 Shield.png` and
/// the S5 frame of `boards/Session Loop Workbench.dc.html`). Replaces the Commit Flow panel (the
/// dial, the monogram, "Redirecting to Future" and "Stay focused"; the board: ""Stay focused"
/// removed: it changed nothing").
///
/// The board, top to bottom: the member's photograph in a `height:430px` slot under the board's
/// gradient (`HomeBoardPhoto`, the same four stops); a column with `margin-top:-56px;
/// padding:0 28px 28px; gap:22px`: the time-of-day eyebrow (Futura 12, 0.16em, uppercase, 85%),
/// the time left with "left to reclaim" 4pt under it, two cells (`grid 1fr 1fr; gap:12px`,
/// `#2E1F13`, `border-radius:18px; padding:18px; gap:6px`: the key Roman 14 at 60%, the value
/// Bold 30 at -0.02em, the line Roman 15 at 75%), flexible space, and the quiet "End early".
///
/// Her rulings over the board: the time left is a DURATION, "1h 27m", never the board's "1:27"
/// (addendum 36; drawn at the board's Bold 112, controller ruling 2026-09-30); the stake cell
/// names the member's destination through the resolver, never "your savings"; the 3px red edge
/// marks the shielded cell only (the shield and its schedule). An empty value is an absent cell
/// (no zero-value cells). A Fitness member's stake is the goal in its units, with no line.
///
/// No tab bar: this is a cover. Stepping aside to Home is a swipe down (Q6): the container
/// (`RedesignShieldFlow`) supplies what stepping aside does; this screen decides when a drag is
/// one. A1 review (Important, 2026-09-30): the drag counts only if it BEGAN with the column at
/// its top. On a short phone (iPhone SE, 667pt) the column scrolls at default text, and a plain
/// scroll back up must never close the cover mid-read. The column's top is read through a
/// preference in the screen's own coordinate space (`onScrollGeometryChange` is iOS 18 only).
struct ShieldScreen: View {
    /// The stake cell's value ("$40", "8,000 steps") and its destination line ("to Chase
    /// Savings"); nil `destinationLine` draws no line (the Fitness goal has no destination).
    struct Stake: Equatable {
        let value: String
        let destinationLine: String?
    }

    /// The eyebrow: a schedule label, else the time of day (P-2, `RedesignSessionLoopMapping`).
    let sessionName: String
    /// "1h 27m", rounded up to the minute by the container (`RedesignShieldFlow.dialLabel`).
    let timeLeft: String
    /// "14 apps"; nil draws no cell.
    var shieldedLabel: String? = nil
    var stake: Stake? = nil
    var photoAssetName: String? = Metrics.photoAsset
    var endEarlyAction: () -> Void = {}
    /// Q6: what a swipe down does (the container's `dismiss()`); nil draws no gesture.
    var stepAsideAction: (() -> Void)? = nil

    /// The column's top in `Metrics.space`: 0 unscrolled, negative once scrolled, positive while
    /// pulled down past the top.
    @State private var columnTop: CGFloat = 0
    /// Whether the drag in progress began with the column at its top; nil between drags.
    @State private var dragBeganAtTop: Bool?

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheDark.ground.ignoresSafeArea()

            HomeBoardPhoto(assetName: photoAssetName, height: Metrics.photoHeight)
                .frame(maxHeight: .infinity, alignment: .top)
                .allowsHitTesting(false)

            // At 100% text the column fits and does not scroll (the container's swipe down reads
            // the whole screen); at an accessibility size the scrolling copy keeps "End early"
            // reachable.
            ViewThatFits(in: .vertical) {
                column
                ScrollView(.vertical, showsIndicators: false) { column }
                    .scrollBounceBehavior(.basedOnSize)
            }
        }
        .coordinateSpace(name: Metrics.space)
        .onPreferenceChange(ShieldColumnTopKey.self) { columnTop = $0 }
        .simultaneousGesture(stepAsideGesture, including: stepAsideAction == nil ? .none : .all)
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }

    /// Q6's swipe. `minimumDistance: 0` so the first change arrives at touch-down, before the
    /// scroll view has moved, which is where "began at its top" is read.
    private var stepAsideGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { _ in
                if dragBeganAtTop == nil { dragBeganAtTop = Self.isAtTop(columnTop: columnTop) }
            }
            .onEnded { value in
                let beganAtTop = dragBeganAtTop ?? false
                dragBeganAtTop = nil
                if Self.stepsAside(translation: value.translation, beganAtTop: beganAtTop) { stepAsideAction?() }
            }
    }

    /// At its top: unscrolled, or pulled down past the top (within a point of rounding).
    static func isAtTop(columnTop: CGFloat) -> Bool {
        columnTop >= -Metrics.topTolerance
    }

    /// A swipe down: it began at the top, travelled `stepAsideDistance` down, and more down than
    /// sideways. A short drag, an upward one, a sideways one, or one that began mid-column (a
    /// scroll back up) does nothing.
    static func stepsAside(translation: CGSize, beganAtTop: Bool) -> Bool {
        beganAtTop && translation.height >= Metrics.stepAsideDistance && abs(translation.width) < translation.height
    }

    private var column: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer().frame(height: Metrics.contentTop)

            Text(sessionName)
                .font(TitheTypography.microValue)
                .tracking(TitheTypography.RedesignTracking.microValue)
                .textCase(.uppercase)
                .foregroundStyle(TitheDark.ink85)
                .titheLineBox(.microValue)
                .accessibilityAddTraits(.isHeader)

            Spacer().frame(height: Metrics.columnGap)

            VStack(alignment: .leading, spacing: 0) {
                Text(timeLeft)
                    .font(TitheTypography.shieldTimeLeftFigure)
                    .tracking(TitheTypography.RedesignTracking.shieldTimeLeftFigure)
                    .foregroundStyle(TitheDark.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.figureMinimumScale)
                Spacer().frame(height: Metrics.figureToCaption)
                Text(Copy.timeLeftCaption)
                    .font(TitheTypography.bodyLarge)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.homeFigureCaption)
            }
            .accessibilityElement(children: .combine)

            if shieldedLabel != nil || stake != nil {
                Spacer().frame(height: Metrics.columnGap)
                HStack(alignment: .top, spacing: Metrics.cellGap) {
                    if let shieldedLabel {
                        cell(key: Copy.shieldedKey, value: shieldedLabel, line: nil, marksShield: true)
                    }
                    if let stake {
                        cell(key: Copy.ifEndedEarlyKey, value: stake.value, line: stake.destinationLine, marksShield: false)
                    }
                }
                // The board's grid stretches both cells to the taller one.
                .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: Metrics.columnGap)

            HomeQuietLink(title: Copy.endEarly, action: endEarlyAction)
                .frame(maxWidth: .infinity)

            Spacer().frame(height: Metrics.contentBottom)
        }
        .padding(.horizontal, Metrics.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background {
            GeometryReader { proxy in
                Color.clear.preference(key: ShieldColumnTopKey.self, value: proxy.frame(in: .named(Metrics.space)).minY)
            }
        }
    }

    /// One of the two cells. Only the shielded cell carries the red edge (her red-edge rule).
    private func cell(key: String, value: String, line: String?, marksShield: Bool) -> some View {
        VStack(alignment: .leading, spacing: Metrics.cellLineGap) {
            Text(key)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheDark.ink60)
                .titheLineBox(.subtitleSmall)
                .fixedSize(horizontal: false, vertical: true)
            Text(value)
                .font(TitheTypography.homeTitleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeCellFigure)
                .foregroundStyle(TitheDark.ink)
                .lineLimit(1)
                .minimumScaleFactor(Metrics.figureMinimumScale)
            if let line {
                Text(line)
                    .font(TitheTypography.Handoff.body)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.homeCellLabel)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(Metrics.cellPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: Metrics.cellRadius).fill(TitheDark.tile))
        .overlay(alignment: .leading) {
            if marksShield { HomeShieldEdge() }
        }
        .clipShape(RoundedRectangle(cornerRadius: Metrics.cellRadius))
        .accessibilityElement(children: .combine)
    }

    enum Copy {
        /// The shield's existing caption, the words of `CopyBank.Shield.dialSubtitle` and H3's
        /// `remainingLabel` (this router-only file may not name the bank).
        static let timeLeftCaption = "left to reclaim"
        /// The board's S5 key; the same word as the review's `reviewKeyShielded`.
        static let shieldedKey = "Shielded"
        /// P-125 (step 3, FINAL, register addendum 47).
        static let ifEndedEarlyKey = "If ended early"
        /// P-79 (FINAL, addendum 32): the shield's secondary, replacing "Unlock options". Named from
        /// H3's link, which reads the same words and takes the same route.
        static var endEarly: String { RedesignHomeScreen.endEarlyTitle }
        /// The P-97 form, "to %@" (addendum 36), filled by `DestinationNaming.destination`.
        static func destinationLine(_ destination: String) -> String {
            RedesignHomeScreen.destinationLine(destination)
        }
    }

    enum Metrics {
        /// `user-map.json` slot s5, imported by `scripts/import-handoff-photos.py`.
        static let photoAsset = "sessionPhoto-s5"
        /// `position:relative;height:430px`.
        static let photoHeight: CGFloat = 430
        /// The column's `margin-top:-56px`.
        static let contentTop: CGFloat = photoHeight - 56
        /// `padding:0 28px 28px`.
        static let gutter: CGFloat = 28
        static let contentBottom: CGFloat = 28
        /// The column's `gap:22px`.
        static let columnGap: CGFloat = 22
        /// The figure group's `gap:4px`.
        static let figureToCaption: CGFloat = 4
        /// `grid-template-columns:1fr 1fr;gap:12px`; each cell `border-radius:18px;padding:18px;gap:6px`.
        static let cellGap: CGFloat = 12
        static let cellRadius: CGFloat = 18
        static let cellPadding: CGFloat = 18
        static let cellLineGap: CGFloat = 6
        /// A figure may shrink to half before it would wrap (Home's `heroMinimumScale` rule).
        static let figureMinimumScale: CGFloat = 0.5
        /// Q6: how far down a swipe travels before the cover steps aside.
        static let stepAsideDistance: CGFloat = 96
        /// A point of rounding in the column's measured top.
        static let topTolerance: CGFloat = 1
        /// The screen's own coordinate space, where the column's top is measured.
        static let space = "ShieldScreen.space"
    }
}

/// The S5 column's top in `ShieldScreen.Metrics.space` (the A1 review's swipe fix).
private struct ShieldColumnTopKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

// MARK: - CommitUnlockScreen (`commitUnlock`)

/// `Tithe Commit Flow.dc.html:236-268`. Radial ground with the lighter
/// `#2E2220` top stop, content top 150, bottom 44, gutter 32, centred, with
/// 88pt of lead-in above the figure.
///
/// **NO AMOUNT APPEARS ON THIS SCREEN.** The cost is shown on the next one,
/// after the decision. That is the second link in the exit chain and it is
/// pinned as a source-level invariant, not left to review.
struct CommitUnlockScreen: View {
    let reclaimedLabel: String
    let monthLabel: String
    let yearLabel: String
    var keepAction: () -> Void = {}
    var endNowAction: () -> Void = {}
    var backAction: () -> Void = {}

    var body: some View {
        ZStack {
            TitheRadialGround(topStop: TitheDark.radialTopUnlock).ignoresSafeArea()
            GrainLayer(opacity: Metrics.grainOpacity, tileSize: Metrics.grainTile, blendMode: .multiply)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer().frame(height: Metrics.contentTop + Metrics.figureLeadIn)

                VStack(spacing: Metrics.figureGap) {
                    Text(reclaimedLabel)
                        .font(TitheTypography.heroFigure)
                        .tracking(TitheTypography.RedesignTracking.heroFigure)
                        .monospacedDigit()
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.heroFigure)
                    TitheMicroLabel(
                        Copy.figureLabel,
                        tone: .flat,
                        ink: TitheColors.statementInk.opacity(Metrics.figureLabelOpacity)
                    )
                }

                Spacer().frame(height: Metrics.figureToHeadline)

                Text(Copy.headline)
                    .font(TitheTypography.priceFigure)   // Bold 26 for a 27pt role — REPORTED
                    .tracking(TitheTypography.RedesignTracking.priceFigure)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.priceFigure)
                    .frame(maxWidth: Metrics.headlineMeasure)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer().frame(height: Metrics.headlineToTiles)

                HStack(spacing: Metrics.tileGap) {
                    TitheStatTile(value: monthLabel, label: Copy.monthLabel)
                    TitheStatTile(value: yearLabel, label: Copy.yearLabel)
                }

                Spacer().frame(height: Metrics.tilesToLine)

                Text(Copy.consistencyLine(year: yearLabel))
                    .font(TitheTypography.bodySmall)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(TitheColors.statementInk.opacity(Metrics.lineOpacity))
                    .titheLineBox(.bodySmall)
                    .frame(maxWidth: Metrics.lineMeasure)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)

                TithePillButton(Copy.primaryCTA, action: keepAction)

                Spacer().frame(height: Metrics.ctaGap)

                // Fix plan A Task 2 (ruling R-A). `RedesignExitChain` plays its own `gateCross()`
                // into this closure (`:32`), so the link defers rather than buzzing twice — the
                // pill's own `.none` shape, and the call-graph pin names this site if either half
                // ever moves.
                TitheQuietLink(Copy.secondaryCTA, font: TitheTypography.homeDateLabel,
                               haptic: .none, action: endNowAction)

                Spacer().frame(height: Metrics.contentBottom)
            }
            .padding(.horizontal, Metrics.gutter)
            .ignoresSafeArea()

            Button(action: backAction) {
                // Glyph-metrics round, 2026-09-07 — SF `chevron.left` replaced by
                // the ported Lucide `chevron-left`. `Tithe Commit Flow.dc.html:240`:
                // `width="20" height="20" viewBox="0 0 24 24" stroke-width="1.6"`
                // round cap/join, `d="M15 18l-6-6 6-6"`, in the `left:16px;top:66px;
                // width:42px;height:42px` button at `:239`, `color:rgba(245,241,234,0.82)`.
                TitheChevronBackGlyph(
                    size: Metrics.backGlyphSize,
                    strokeWidthInViewBox: Metrics.backGlyphStrokeWidth,
                    ink: TitheColors.statementInk.opacity(Metrics.backInkOpacity)
                )
                .frame(width: Metrics.backTapTarget, height: Metrics.backTapTarget)
                // D14 / B-23 (UX audit 2026-09-20): 42pt drawn frame doubled as the tap
                // target. Net-zero idiom (see CommitPathsScreen's back button, above):
                // 42 + 2*1 = 44.
                .padding(1)
                .contentShape(Rectangle())
                .contentShape(.accessibility, Rectangle())
                .padding(-1)
            }
            .padding(.leading, Metrics.backLeading)
            .padding(.top, Metrics.backTop)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .ignoresSafeArea()
            .accessibilityLabel("Back")
        }
        .preferredColorScheme(.dark)
    }

    enum Copy {
        static let figureLabel = "Reclaimed so far"
        /// Embedded break at the reference's own measured wrap point. The
        /// source (`Tithe Commit Flow.dc.html:247`) sets `text-wrap:balance`
        /// with `max-width:300px` at Bold 27, where Chromium breaks
        /// "This is what keeping / it up looks like."; SwiftUI wraps greedily
        /// and, at the ramp's nearest Bold rung (26pt), fits one more word,
        /// giving "This is what keeping it up / looks like." — measured on
        /// iteration 1's own capture, not predicted. Same embedded-break
        /// mechanism as `AuditIntroScreen.Copy.headline`
        /// (`batch1-residual-diagnosis.md` Part 2's precedent). The break is a
        /// LAYOUT instruction, not a copy change: the words and their order
        /// are byte-identical to the prototype.
        static let headline = "This is what keeping\nit up looks like."
        static let monthLabel = "A month of this"
        static let yearLabel = "A year of this"
        static let primaryCTA = "Keep reclaiming"
        static let secondaryCTA = "End now"

        /// `Tithe Commit Flow.dc.html:583` — the line is built from the same
        /// year figure the right-hand tile shows, so the two can never drift.
        static func consistencyLine(year: String) -> String {
            "\(year) a year is a language begun, an instrument learnt, a body retrained. One evening a week does that."
        }
    }

    enum Metrics {
        static let contentTop: CGFloat = 150
        static let figureLeadIn: CGFloat = 88
        static let figureGap: CGFloat = 12
        static let figureLabelOpacity: Double = 0.52
        static let figureToHeadline: CGFloat = 44
        static let headlineMeasure: CGFloat = 300
        static let headlineToTiles: CGFloat = 26
        static let tileGap: CGFloat = 8
        static let tilesToLine: CGFloat = 16
        static let lineMeasure: CGFloat = 290
        static let lineSpacing: CGFloat = 5
        static let lineOpacity: Double = 0.66
        static let ctaGap: CGFloat = 10
        static let contentBottom: CGFloat = 44
        static let gutter: CGFloat = 32
        static let backLeading: CGFloat = 16
        static let backTop: CGFloat = 66
        static let backTapTarget: CGFloat = 42
        static let backGlyphSize: CGFloat = 20
        /// `Tithe Commit Flow.dc.html:240` — `stroke-width="1.6"`.
        static let backGlyphStrokeWidth: CGFloat = 1.6
        static let backInkOpacity: Double = 0.82
        static let grainTile: CGFloat = 150
        static let grainOpacity: Double = 0.20
    }
}

// `#Preview` is NOT implicitly DEBUG-only — it expands in Release too, so a preview
// that names the `#if DEBUG` `ScreenFixtures` breaks the Release build exactly the way
// a property default did. The previews stay fixture-driven; the fence is what keeps
// them out of Release (integration plan Part 1, Task 1).
#if DEBUG
#Preview("commitPaths") { CommitPathsScreen(selected: ScreenFixtures.redesignPath) }
#Preview("commitReview") { CommitReviewScreen(cells: ScreenFixtures.commitReviewCells, headline: ScreenFixtures.commitReviewHeadline) }
#Preview("shield") {
    ShieldScreen(sessionName: ScreenFixtures.shieldSessionName,
                 timeLeft: ScreenFixtures.shieldClockLabel,
                 shieldedLabel: ScreenFixtures.shieldShieldedLabel,
                 stake: ScreenFixtures.shieldStake)
}
#Preview("commitUnlock") {
    CommitUnlockScreen(reclaimedLabel: ScreenFixtures.commitUnlockReclaimedLabel,
                       monthLabel: ScreenFixtures.commitUnlockMonthLabel,
                       yearLabel: ScreenFixtures.commitUnlockYearLabel)
}
#endif
