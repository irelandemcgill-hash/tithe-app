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

// MARK: - CommitPathsScreen (`commitPaths`): S2

/// S2 Where it redirects (step 3, Task 6; `screenshots/session/S2 Where it redirects.png` and the
/// S2 frame of `boards/Session Loop Workbench.dc.html`). Replaces the Commit Flow chooser (the
/// full-bleed side-scrimmed bands, the grain).
///
/// The board: a flat ground; the back chevron at `left:22px;top:52px` (40pt); a column with
/// `padding:104px 28px 28px; gap:16px`: the eyebrow "Where it redirects" (Futura 12, 0.16em,
/// uppercase, 85%), then three photographed panels (`gap:12px`, equal heights) in the fixed order
/// Future, Fitness, Philanthropy, each naming the member's own destination (P-121 on Fitness).
///
/// Q4: reached only from S1's destination line; a tap selects and returns (the mounts decide
/// where "returns" is: `SessionSetupView`'s pill closes its cover, `RedesignSetupFlow` steps back).
struct CommitPathsScreen: View {
    let selected: RedesignOnboardingPath
    /// F-12: the member's OWN destinations, keyed by path, from the live mount
    /// (`RedesignSetupFlow.swift`). nil keeps the node's own `pathData` lines.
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
        ZStack(alignment: .topLeading) {
            TitheDark.ground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: Metrics.columnGap) {
                Text(Copy.eyebrow)
                    .font(TitheTypography.microValue)
                    .tracking(TitheTypography.RedesignTracking.microValue)
                    .textCase(.uppercase)
                    .foregroundStyle(TitheDark.ink85)
                    .titheLineBox(.microValue)
                    .accessibilityAddTraits(.isHeader)

                VStack(spacing: Metrics.panelGap) {
                    // Kill-switch list, not `allCases`. With savings dark the chooser draws two
                    // equal panels and, for a member whose stored method IS Future, nothing is
                    // marked current (the shipped Settings switcher's posture,
                    // `Screen6_Redirect.swift:279`). The onboarding fork filters by the same rule.
                    ForEach(RedesignPathMapping.offeredPaths(savingsEnabled: launchConfig.savingsEnabled), id: \.self) { path in
                        // Register section T addendum 55: Philanthropy is drawn as "Coming soon", is
                        // never current and never picked.
                        let option = RedesignPathMapping.optionState(path, availableLine: destination(for: path), selected: selected)
                        TithePathPanel(
                            name: path.name,
                            destination: option.line,
                            photo: Metrics.photoAsset(for: path),
                            isSelected: option.isSelected,
                            isAvailable: option.isAvailable,
                            action: { if option.isAvailable { pickAction(path) } }
                        )
                        .frame(maxHeight: .infinity)
                    }
                }
            }
            .padding(.top, Metrics.contentTop)
            .padding(.horizontal, Metrics.gutter)
            .padding(.bottom, Metrics.contentBottom)
            .ignoresSafeArea()

            Button(action: backAction) {
                TitheChevronBackGlyph(
                    size: Metrics.backGlyphSize,
                    strokeWidthInViewBox: Metrics.backGlyphStrokeWidth,
                    ink: TitheDark.ink80
                )
                .frame(width: Metrics.backTapTarget, height: Metrics.backTapTarget)
                // D14 / B-23 (UX audit 2026-09-20): the net-zero idiom
                // (`AuditContentBlocks.ratingPill`): 40 + 2*2 = 44 of tap and VoiceOver area.
                .padding(2)
                .contentShape(Rectangle())
                .contentShape(.accessibility, Rectangle())
                .padding(-2)
            }
            .padding(.leading, Metrics.backLeading)
            .padding(.top, Metrics.backTop)
            .ignoresSafeArea()
            .accessibilityLabel("Back")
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
        /// `padding:104px 28px 28px; gap:16px`; the panels' `gap:12px`.
        static let contentTop: CGFloat = 104
        static let gutter: CGFloat = 28
        static let contentBottom: CGFloat = 28
        static let columnGap: CGFloat = 16
        static let panelGap: CGFloat = 12
        /// The back control: `left:22px;top:52px;width:40px;height:40px`, the glyph 22.
        static let backLeading: CGFloat = 22
        static let backTop: CGFloat = 52
        static let backTapTarget: CGFloat = 40
        static let backGlyphSize: CGFloat = 22
        static let backGlyphStrokeWidth: CGFloat = 1.5

        /// `user-map.json` slots s2a, s2b, s2c (`scripts/import-handoff-photos.py`).
        static func photoAsset(for path: RedesignOnboardingPath) -> String {
            switch path {
            case .future: return "sessionPhoto-s2a"
            case .fitness: return "sessionPhoto-s2b"
            case .philanthropy: return "sessionPhoto-s2c"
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
/// Q5: when the engine refuses the start, the cover stays up and one line (P-124, FINAL by addendum 51)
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
                    // R1 (step 3 picture fixes, T3): a sentence line, at 16.
                    Text(refusalNotice)
                        .font(TitheTypography.bodySmall)
                        .foregroundStyle(TitheDark.ink75)
                        .titheLineBox(.bodySmall)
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
///
/// U3 (step 3, Task 18; `screenshots/universal/U3 Active offline.png`): offline, one notice line
/// at the foot of the column where the board draws it (after the flexible space), P-152 (her
/// ruling Q9 drops the board's second sentence), Roman 15 / 1.40 at 70%. "End early" stays under
/// it, the column's 22 between (controller ruling 2026-09-30: ending is always available; the
/// board's U3 frame omits it). Online the line is absent. Nothing else changes.
///
/// Step 3 picture fixes, T1 (2026-09-30, her review of the pictures, addendum 48): on the iPhone
/// SE "End early" and the stake's destination sat below the fold. The photograph now gives way on
/// a short phone (`Metrics.photoHeight(forScreenHeight:)`: 430 on the iPhone 17, 283 on the SE),
/// and the foot (the U3 notice and "End early") is pinned to the bottom in
/// `.safeAreaInset(edge: .bottom)`, outside the column's scroll fallback.
///
/// U2 (step 3, Task 19; `screenshots/universal/U2 Active Screen Time revoked.png`; P-149 to P-151
/// FINAL by addendum 47): Screen Time access is off while the hour runs. The board's own words:
/// "Same layout as S5 with the photo dropped and the terms cells replaced by the plain fact."
/// As first built (superseded below by her handoff): the eyebrow is P-149, the time left keeps counting, the two lines are P-150 (P-171 / P-172
/// PROPOSED for one app or no count) and P-151, then "Open Settings" and the quiet "End now".
/// No "End early" and no U3 line while paused (R-U2-4).
///
/// Her U2 handoff (2026-10-01, register addendum 56): no eyebrow (P-149 retired on U2); the time
/// at 96 (`exitGateFigureLarge`) over P-173 "paused"; line 1 (P-150 / P-172, 17 at 75%), the
/// instruction P-151 (19, full cream) and P-174 (17 at 75%), 8 apart; then "Open Settings" (R-H1:
/// the public URL opens Tithe's own page, so P-180 is held) and the quiet "End now". With no
/// eyebrow the time group is the header and VoiceOver's landing (R-U2-5).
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
    /// U2F, a11y (b): the same time in words for VoiceOver ("1 hour, 27 minutes",
    /// `RedesignSessionLoopMapping.spokenDuration`); nil (the fixture route) reads `timeLeft`.
    var timeLeftSpoken: String? = nil
    /// "14 apps"; nil draws no cell.
    var shieldedLabel: String? = nil
    var stake: Stake? = nil
    var photoAssetName: String? = Metrics.photoAsset
    var endEarlyAction: () -> Void = {}
    /// U3: the container's `ReachabilityMonitor.shared.isOnline`; false draws P-152.
    var isOnline: Bool = true
    /// Q6: what a swipe down does (the container's `dismiss()`); nil draws no gesture.
    var stepAsideAction: (() -> Void)? = nil
    /// U2: the paused state's open line (P-150 / P-172); nil draws S5.
    struct Pause: Equatable {
        let openLine: String
    }
    var pause: Pause? = nil
    /// U2's "Open Settings": the container opens the app's Settings page.
    var openSettingsAction: () -> Void = {}
    /// U2's "End now": the container's `SessionService.endHourAccessRevoked()` (M6).
    var endNowAction: () -> Void = {}
    /// R-H2 (spike): line 1 drawn by the container (P-175's inline name); nil draws `pause.openLine`.
    var pausedNamedLine: AnyView? = nil

    /// The column's top in `Metrics.space`: 0 unscrolled, negative once scrolled, positive while
    /// pulled down past the top.
    @State private var columnTop: CGFloat = 0
    /// Whether the drag in progress began with the column at its top; nil between drags.
    @State private var dragBeganAtTop: Bool?
    /// Where U3's notice sits (`offlineNoticeInFoot`): the foot at 100% text, the column's end at
    /// an accessibility size.
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// U2F, a11y (a): VoiceOver's place after S5 and U2 swap, the lead of whichever is drawn (S5's eyebrow, U2's time group).
    @AccessibilityFocusState private var leadFocused: Bool
    /// U2F, a11y (e): asked by the swap's animation.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // Step 3 picture fixes, T1 (her review, addendum 48): the screen reads its own height so
        // the photograph gives way on a short phone (`Metrics.photoHeight(forScreenHeight:)`).
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                TitheDark.ground.ignoresSafeArea()

                if pause == nil {
                    // U2F, a11y (e): S5 and U2 swap by the house dissolve (opacity only).
                    Group {
                        HomeBoardPhoto(assetName: photoAssetName, height: Metrics.photoHeight(forScreenHeight: proxy.size.height))
                            .frame(maxHeight: .infinity, alignment: .top)
                            .allowsHitTesting(false)

                        // At 100% text the column fits and does not scroll (the container's swipe
                        // down reads the whole screen); at an accessibility size it scrolls. The foot
                        // (U3's notice and "End early") is pinned to the bottom OUTSIDE this fallback,
                        // so ending is always on screen (addendum 48: on the SE it had fallen below
                        // the fold).
                        ViewThatFits(in: .vertical) {
                            column(contentTop: Metrics.contentTop(forScreenHeight: proxy.size.height))
                            ScrollView(.vertical, showsIndicators: false) {
                                column(contentTop: Metrics.contentTop(forScreenHeight: proxy.size.height))
                            }
                            .scrollBounceBehavior(.basedOnSize)
                        }
                        .safeAreaInset(edge: .bottom, spacing: 0) { foot }
                    }
                    .transition(.opacity)
                }

                if let pause {
                    pausedLayout(pause)
                        .transition(.opacity)
                }
            }
            .coordinateSpace(name: Metrics.space)
            .onPreferenceChange(ShieldColumnTopKey.self) { columnTop = $0 }
            // A2 fix round, item 5: with no step-aside action (the fixture route) the gesture is
            // masked to `.subviews`, which leaves the column's scroll and "End early" working.
            .simultaneousGesture(stepAsideGesture, including: stepAsideAction == nil ? .subviews : .all)
        }
        // U2F, a11y (d): VoiceOver's escape takes the swipe's step aside, registered only while S5
        // is drawn (R-U2-1: U2 has none, rather than one that does nothing).
        .modifier(OptionalEscapeAction(action: Self.escapeAction(pause: pause, stepAside: stepAsideAction)))
        // Outside the conditional modifier, so its swap is inside the same animated change. Reduce
        // Motion is asked, and the answer is the same dissolve: the swap is opacity only, and a
        // cross-fade is what Reduce Motion substitutes for movement, so there is nothing to remove.
        .animation(reduceMotion ? TitheAnimation.dissolve : TitheAnimation.dissolve, value: pause == nil)
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        // U2F, a11y (a): the swap is a screen change for VoiceOver, both ways, and a cover that
        // opens already paused says so.
        .onAppear {
            if Self.announcesOnAppear(isPaused: pause != nil) { announceSwitch() }
        }
        .onChange(of: pause != nil) { wasPaused, isPaused in
            if Self.announcesSwitch(wasPaused: wasPaused, isPaused: isPaused) { announceSwitch() }
        }
    }

    /// U2F, a11y (a): S5 to U2 and back are each announced.
    static func announcesSwitch(wasPaused: Bool, isPaused: Bool) -> Bool {
        wasPaused != isPaused
    }

    /// U2F, a11y (a): on first appear only U2 is announced; S5's arrival is the cover's own.
    static func announcesOnAppear(isPaused: Bool) -> Bool {
        isPaused
    }

    /// A screen change, then VoiceOver to the eyebrow drawn now. The focus is set on the next
    /// turn of the main queue, once the swapped-in eyebrow is in the tree.
    private func announceSwitch() {
        AccessibilityNotification.ScreenChanged().post()
        DispatchQueue.main.async { leadFocused = true }
    }

    /// U2F, a11y (d): the escape action, S5's step aside, and none while paused.
    static func escapeAction(pause: Pause?, stepAside: (() -> Void)?) -> (() -> Void)? {
        pause == nil ? stepAside : nil
    }

    /// U2F, a11y (b): the figure group's spoken label, its caption after the words.
    static func timeLeftAccessibilityLabel(spoken: String, caption: String) -> String {
        "\(spoken), \(caption)"
    }

    /// Q6's swipe. `minimumDistance: 0` so the first change arrives at touch-down, before the
    /// scroll view has moved, which is where "began at its top" is read.
    private var stepAsideGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                dragBeganAtTop = Self.beganAtTop(previous: dragBeganAtTop, translation: value.translation,
                                                 isAtTopNow: Self.isAtTop(columnTop: columnTop))
            }
            .onEnded { value in
                let beganAtTop = dragBeganAtTop ?? false
                dragBeganAtTop = nil
                if Self.stepsAside(translation: value.translation, beganAtTop: beganAtTop) { stepAsideAction?() }
            }
    }

    /// A2 fix round, item 2: whether the drag in progress began at the top. SwiftUI does not call
    /// `onEnded` for a cancelled gesture (a system pull-down, a call, the scroll view taking the
    /// pan), so a stored answer can outlive its drag; every gesture's first change arrives at
    /// touch-down with no translation (`minimumDistance: 0`), and there the top is read afresh.
    static func beganAtTop(previous: Bool?, translation: CGSize, isAtTopNow: Bool) -> Bool {
        guard let previous, translation != .zero else { return isAtTopNow }
        return previous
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

    private func column(contentTop: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer().frame(height: contentTop)

            Text(sessionName)
                .font(TitheTypography.microValue)
                .tracking(TitheTypography.RedesignTracking.microValue)
                .textCase(.uppercase)
                .foregroundStyle(TitheDark.ink85)
                .titheLineBox(.microValue)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($leadFocused)

            Spacer().frame(height: Metrics.columnGap)

            timeLeftGroup(caption: Copy.timeLeftCaption, figure: TitheTypography.shieldTimeLeftFigure,
                          tracking: TitheTypography.RedesignTracking.shieldTimeLeftFigure)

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

            // The board's `flex:1` before the foot; at least the column's gap above it.
            Spacer(minLength: Metrics.columnGap)

            // 2026-09-30 (fix-c, batch B review): at an accessibility size U3's notice ends the
            // column, so it scrolls, and the foot keeps only "End early" (on the SE at AX5 the
            // notice in the foot took about 265pt and cut "left to reclaim" mid-glyph).
            if !noticeInFoot, let notice = Self.offlineNotice(isOnline: isOnline) {
                offlineNoticeLine(notice)
                Spacer().frame(height: Metrics.columnGap)
            }
        }
        .padding(.horizontal, Metrics.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background {
            GeometryReader { proxy in
                Color.clear.preference(key: ShieldColumnTopKey.self, value: proxy.frame(in: .named(Metrics.space)).minY)
            }
        }
    }

    /// The time left and its caption: S5's "left to reclaim" at the S5 size; U2's P-173 "paused" at
    /// her 96 (`exitGateFigureLarge`, the size E2 draws its time left at).
    private func timeLeftGroup(caption: String, figure: Font, tracking: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(timeLeft)
                .font(figure)
                .tracking(tracking)
                .foregroundStyle(TitheDark.ink)
                .lineLimit(1)
                .minimumScaleFactor(Metrics.figureMinimumScale)
            Spacer().frame(height: Metrics.figureToCaption)
            Text(caption)
                .font(TitheTypography.bodyLarge)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.homeFigureCaption)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Self.timeLeftAccessibilityLabel(spoken: timeLeftSpoken ?? timeLeft, caption: caption))
    }

    /// The foot, pinned to the bottom in `.safeAreaInset(edge: .bottom)` (T1, addendum 48): U3's
    /// notice where the board draws it, then "End early" the column's 22 under it, 28 above the
    /// screen's edge (`padding:0 28px 28px`). It sits on the ground so a scrolled column (an
    /// accessibility size) passes under it rather than through its words.
    private var foot: some View {
        VStack(alignment: .leading, spacing: Metrics.columnGap) {
            // U3: the board's foot of the column, after its `flex:1`; "End early" stays under it.
            // At an accessibility size the notice ends the column instead (`noticeInFoot`).
            if noticeInFoot, let notice = Self.offlineNotice(isOnline: isOnline) {
                offlineNoticeLine(notice)
            }

            HomeQuietLink(title: Copy.endEarly, action: endEarlyAction)
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.bottom, Metrics.contentBottom)
        .background(TitheDark.ground)
    }

    /// U2: the board's frame (`Universal States Workbench.dc.html:40`, `padding:150px 28px 28px;
    /// gap:22px`). The column scrolls only if it cannot fit; the foot is pinned, so ending is
    /// always on screen.
    private func pausedLayout(_ pause: Pause) -> some View {
        ViewThatFits(in: .vertical) {
            pausedColumn(pause)
            ScrollView(.vertical, showsIndicators: false) {
                pausedColumn(pause)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { pausedFoot }
    }

    private func pausedColumn(_ pause: Pause) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer().frame(height: Metrics.pausedContentTop)
            // Her handoff: no eyebrow. The time is read first, so it is the header and VoiceOver's
            // landing after the S5/U2 switch (R-U2-5).
            timeLeftGroup(caption: Copy.pausedCaption, figure: TitheTypography.exitGateFigureLarge,
                          tracking: TitheTypography.RedesignTracking.exitGateFigureLarge)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($leadFocused)
            Spacer().frame(height: Metrics.columnGap)
            VStack(alignment: .leading, spacing: Metrics.pausedLineGap) {
                pausedOpenLineView(pause)
                pausedInstruction(Copy.pausedResumeLine)
                pausedLine(Copy.pausedEndLine)
            }
            Spacer(minLength: Metrics.columnGap)
        }
        .padding(.horizontal, Metrics.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    /// Line 1. T2 adds the inline app name (P-175) behind its switch; otherwise the string.
    @ViewBuilder
    private func pausedOpenLineView(_ pause: Pause) -> some View {
        if let pausedNamedLine {
            pausedNamedLine
        } else {
            pausedLine(pause.openLine)
        }
    }

    /// Her 17 at 75% (lines 1 and 3).
    private func pausedLine(_ text: String) -> some View {
        Text(text)
            .font(TitheTypography.bodyMedium)
            .foregroundStyle(TitheDark.ink75)
            .titheLineBox(.homeStatusBody)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Her 19 in full cream: the instruction (P-151).
    private func pausedInstruction(_ text: String) -> some View {
        Text(text)
            .font(TitheTypography.subLarge)
            .foregroundStyle(TitheDark.ink)
            .titheLineBox(.labelLarge)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// U2's foot: "Open Settings" (the glass pill) and the quiet "End now" in its 44pt row, the
    /// column's 22 apart, 28 above the edge. "End now" stays quiet: ending is always available,
    /// never pushed (the board's note).
    private var pausedFoot: some View {
        VStack(spacing: Metrics.columnGap) {
            TithePillButton(Copy.openSettings, style: .glass, action: openSettingsAction)
            HomeQuietLink(title: Copy.endNow, action: endNowAction)
                .frame(maxWidth: .infinity, minHeight: Metrics.pausedEndNowHeight)
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.bottom, Metrics.contentBottom)
        .background(TitheDark.ground)
    }

    /// U2's line 1: P-150 for two or more; P-172 for none, and for one until R-H2's go (T2).
    /// P-171 is withdrawn: her P-175 names the one app instead (addendum 56).
    static func pausedOpenLine(appCount: Int?) -> String {
        guard let appCount, appCount > 1 else { return Copy.pausedOpenNoCount }
        return String(format: Copy.pausedOpenFormat, String(appCount))
    }

    /// R-H2: whether U2 names its one app inline (P-175). Off until her phone's GO (G1 to G4 in the
    /// plan); off, one app reads P-172.
    static let namesTheOneApp = false

    static func usesNamedLine(hasSoleApp: Bool, enabled: Bool) -> Bool {
        hasSoleApp && enabled
    }

    /// The one app an hour shields: exactly one app and no category (a category is never named as
    /// an app). Generic so it is tested without Screen Time tokens, which a test cannot make.
    static func soleApp<Token: Hashable>(applications: Set<Token>, categoryCount: Int) -> Token? {
        guard applications.count == 1, categoryCount == 0 else { return nil }
        return applications.first
    }

    /// P-175's words around the name, each with its trailing space but the sentence's last.
    static func namedLineWords(format: String = Copy.pausedOpenNamedFormat) -> (lead: [String], tail: [String]) {
        let halves = format.components(separatedBy: "%@")
        let words: (String) -> [String] = { $0.split(separator: " ").map(String.init) }
        let lead = words(halves.first ?? "").map { $0 + " " }
        let tailWords = words(halves.count > 1 ? halves[1] : "")
        let tail = tailWords.enumerated().map { $0.offset == tailWords.count - 1 ? $0.element : $0.element + " " }
        return (lead, tail)
    }

    /// U3: P-152 offline, nothing online.
    static func offlineNotice(isOnline: Bool) -> String? {
        isOnline ? nil : Copy.offlineNotice
    }

    /// U3's place (2026-09-30, fix-c): the pinned foot at every size but an accessibility one,
    /// where the notice ends the scrolling column and the foot keeps only "End early".
    static func offlineNoticeInFoot(isAccessibilitySize: Bool) -> Bool {
        !isAccessibilitySize
    }

    private var noticeInFoot: Bool {
        Self.offlineNoticeInFoot(isAccessibilitySize: dynamicTypeSize.isAccessibilitySize)
    }

    /// U3's line, wherever it sits. R1 (T4, 2026-09-30): the notice at 16 (the board's Roman 15).
    private func offlineNoticeLine(_ notice: String) -> some View {
        Text(notice)
            .font(TitheTypography.bodySmall)
            .foregroundStyle(TitheDark.ink70)
            .titheLineBox(.bodySmall)
            .fixedSize(horizontal: false, vertical: true)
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
                // R1 (T4, 2026-09-30): the stake's destination at 16 (the board's Roman 15).
                Text(line)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.bodySmall)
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
        /// P-152 (step 3, FINAL): U3, offline while an hour runs. Q9 drops the board's "Your
        /// record updates when you're back." (true only of the Community presence write).
        static let offlineNotice = "No connection. The shield holds on this phone."
        /// P-79 (FINAL, addendum 32): the shield's secondary, replacing "Unlock options". Named from
        /// H3's link, which reads the same words and takes the same route.
        static var endEarly: String { RedesignHomeScreen.endEarlyTitle }
        /// The P-97 form, "to %@" (addendum 36), filled by `DestinationNaming.destination`.
        static func destinationLine(_ destination: String) -> String {
            RedesignHomeScreen.destinationLine(destination)
        }
        /// P-173 (FINAL, her handoff, addendum 57; register addendum 56): U2's caption under the time, every form.
        static let pausedCaption = "paused"
        /// P-150 (FINAL, addendum 47), filled with the shielded app count (two or more).
        static let pausedOpenFormat = "Screen Time access was turned off, so the %@ apps are open."
        /// P-172 (named by her handoff as the count-unknown form; O-1): no count, and one app until R-H2's go.
        static let pausedOpenNoCount = "Screen Time access was turned off, so your apps are open."
        /// P-175 (her words, addendum 56; HELD, behind `namesTheOneApp`, the founder's on-device go/no-go):
        /// one app, named. The name is a system view, never text.
        static let pausedOpenNamedFormat = "Screen Time access was turned off, so %@ is open."
        /// P-174 (FINAL, her handoff, addendum 57; register addendum 56): U2's third line, every form.
        static let pausedEndLine = "If you end now, nothing moves."
        /// P-151 (FINAL, addendum 47).
        static let pausedResumeLine = "Turn access back on and the shield resumes."
        /// FINAL (copy register: `GateScreenTimeScreen.Copy.primaryCTA`, private to that file).
        static let openSettings = "Open Settings"
        /// FINAL (copy register: `CommitUnlockScreen.Copy.secondaryCTA`).
        static var endNow: String { CommitUnlockScreen.Copy.secondaryCTA }
    }

    enum Metrics {
        /// `user-map.json` slot s5, imported by `scripts/import-handoff-photos.py`.
        static let photoAsset = "sessionPhoto-s5"
        /// `position:relative;height:430px`: the board's slot, and the most the photograph takes.
        static let photoHeight: CGFloat = 430
        /// T1 (her review, addendum 48): the least the photograph takes on a very short screen.
        static let photoMinimumHeight: CGFloat = 220
        /// T1: what the rest of the screen needs under the photograph at 100% text (the figure,
        /// the cells and the foot). 874 - 384 = 490 leaves the iPhone 17 at the board's 430.
        static let belowPhoto: CGFloat = 384
        /// The column's `margin-top:-56px`.
        static let photoOverlap: CGFloat = 56

        /// T1: the photograph gives way on a short phone, so "End early" and the stake's
        /// destination stay above the fold: 430 on the iPhone 17 (874), 283 on the SE (667),
        /// never under 220.
        static func photoHeight(forScreenHeight height: CGFloat) -> CGFloat {
            min(photoHeight, max(photoMinimumHeight, height - belowPhoto))
        }

        /// The column's top, 56 above the photograph's foot.
        static func contentTop(forScreenHeight height: CGFloat) -> CGFloat {
            photoHeight(forScreenHeight: height) - photoOverlap
        }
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
        /// U2: the column's `padding-top:150px` (no photograph).
        static let pausedContentTop: CGFloat = 150
        /// U2: her 8 between the three lines (addendum 56; the board's 12 is retired).
        static let pausedLineGap: CGFloat = 8
        /// U2: "End now"'s `height:44px` row.
        static let pausedEndNowHeight: CGFloat = 44
    }
}

/// The S5 column's top in `ShieldScreen.Metrics.space` (the A1 review's swipe fix).
private struct ShieldColumnTopKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

/// U2F, a11y (d) (2026-10-01): VoiceOver's escape, registered only when there is an action to
/// take. A conditional modifier rather than an escape that does nothing.
private struct OptionalEscapeAction: ViewModifier {
    let action: (() -> Void)?

    func body(content: Content) -> some View {
        if let action {
            content.accessibilityAction(.escape, action)
        } else {
            content
        }
    }
}

// MARK: - CommitUnlockScreen (`commitUnlock`)

/// E1 as the board draws it (step 3, Task 9 and its fix; `Session Loop Workbench.dc.html`, E1):
/// the flat ground, a left-aligned column at 110 (`gap:22px`), the reclaimed figure (Bold 80) over
/// "reclaimed so far" (Roman 18 at 75%), the two tiles (label over value), the line quoting the
/// year tile in whole hours (P-157, Roman 17 at 75%; the tiles and the line are absent under 2
/// whole minutes (1m × 52 = 52m rounds to 0 h), picture fixes R2), and at the foot the glass "Keep reclaiming"
/// over the quiet-tone "End now". No headline (Q10). The back chevron sits at the board's
/// `left:22px;top:52px`, 40pt box, glyph 22 at stroke 1.5, cream at 80%.
///
/// **NO AMOUNT APPEARS ON THIS SCREEN.** The cost is shown on the next one,
/// after the decision. That is the second link in the exit chain and it is
/// pinned as a source-level invariant, not left to review.
struct CommitUnlockScreen: View {
    let reclaimedLabel: String
    /// The two tiles. nil under 2 whole minutes (1m × 52 = 52m rounds to 0 h; picture fixes R2):
    /// no tile is drawn at zero.
    let monthLabel: String?
    let yearLabel: String?
    /// The year tile in whole hours ("28"), `RedesignSessionLoopMapping.unlockLabels`'s; nil with
    /// the tiles, and then the P-157 line is not drawn.
    let yearHoursLabel: String?
    var keepAction: () -> Void = {}
    var endNowAction: () -> Void = {}
    var backAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheExitGateFrame(contentTop: TitheExitGateMetrics.unlockTop, gap: TitheExitGateMetrics.unlockGap) {
                TitheExitGateFigure(value: reclaimedLabel, label: Copy.figureLabel)

                if let monthLabel, let yearLabel {
                    HStack(alignment: .top, spacing: Metrics.tileGap) {
                        TitheStatTile(value: monthLabel, label: Copy.monthLabel)
                        TitheStatTile(value: yearLabel, label: Copy.yearLabel)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }

                if let yearHoursLabel {
                    Text(Copy.consistencyLine(hours: yearHoursLabel))
                        .font(TitheTypography.bodyMedium)
                        .foregroundStyle(TitheDark.ink75)
                        .titheLineBox(.homeStatusBody)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } actions: {
                TithePillButton(Copy.primaryCTA, style: .glass, action: keepAction)
                // Fix plan A Task 2 (ruling R-A). `RedesignExitChain` plays its own `gateCross()`
                // into this closure, so the pill defers rather than buzzing twice. Step 3, Task 9
                // fix: the board draws "End now" as the quiet-tone pill, not a text link.
                TithePillButton(Copy.secondaryCTA, style: .quietTone, haptic: .none, action: endNowAction)
            }

            Button(action: backAction) {
                TitheChevronBackGlyph(
                    size: Metrics.backGlyphSize,
                    strokeWidthInViewBox: Metrics.backGlyphStrokeWidth,
                    ink: TitheDark.ink80
                )
                .frame(width: Metrics.backTapTarget, height: Metrics.backTapTarget)
                // 40pt drawn box, 44pt target: 40 + 2*2 = 44, the net-zero idiom the other back
                // buttons in this file use.
                .padding(2)
                .contentShape(Rectangle())
                .contentShape(.accessibility, Rectangle())
                .padding(-2)
            }
            .padding(.leading, Metrics.backLeading)
            .padding(.top, Metrics.backTop)
            .ignoresSafeArea()
            .accessibilityLabel("Back")
        }
    }

    enum Copy {
        /// Sentence case as the board draws it (step 3, Task 9 fix); the retired micro label
        /// uppercased it, so no member has read the capital.
        static let figureLabel = "reclaimed so far"
        static let monthLabel = "A month of this"
        static let yearLabel = "A year of this"
        static let primaryCTA = "Keep reclaiming"
        static let secondaryCTA = "End now"

        /// P-157 (FINAL, addendum 47). Built from the same year figure the
        /// right-hand tile shows, in whole hours, so the two can never drift.
        static let consistencyLineFormat = "%@ hours a year is a language begun, an instrument learnt, a body retrained. One evening a week does that."

        static func consistencyLine(hours: String) -> String {
            String(format: consistencyLineFormat, hours)
        }
    }

    enum Metrics {
        /// `grid-template-columns:1fr 1fr;gap:12px`.
        static let tileGap: CGFloat = 12
        /// `left:22px;top:52px;width:40px;height:40px`, the glyph `width="22" height="22"
        /// stroke-width="1.5"` at `rgba(245,241,234,0.8)`.
        static let backLeading: CGFloat = 22
        static let backTop: CGFloat = 52
        static let backTapTarget: CGFloat = 40
        static let backGlyphSize: CGFloat = 22
        static let backGlyphStrokeWidth: CGFloat = 1.5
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
                       yearLabel: ScreenFixtures.commitUnlockYearLabel,
                       yearHoursLabel: ScreenFixtures.commitUnlockYearHoursLabel)
}
#endif
