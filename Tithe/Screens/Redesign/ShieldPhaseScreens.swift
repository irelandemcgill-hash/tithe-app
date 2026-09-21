import SwiftUI

// MARK: - Shield phases (Phase 6)
//
// `_claude_code/screens/06-session-loop.md`. Two nodes whose ground truth is
// `Tithe Shield.dc.html`, reached through `Tithe Prototype.dc.html`'s own
// `isShield` branch (`:53`) with `start-phase` set by `shieldPhase` (`:828`):
//
//   shieldConfirm -> phase 'confirm' (`Tithe Shield.dc.html:103-130`)
//   shieldEnded   -> phase 'ended'   (`:84-101`)
//
// Both sit on the espresso backdrop (`backdrop` defaults to `'espresso'`,
// `:189`), so the radial ground applies and the photographic variant does not.
// `shieldConfirm` additionally draws `poolside-towel` into the bottom 360 with
// its own mask and a second darkening gradient (`:106-107`).
//
// DIVERGENCES, REPORTED (`07-DECISIONS.md` §1 — markup wins):
//
//  1. `06-session-loop.md` §`shieldConfirm` says the consequence line is drawn
//     from a per-path bank and gives "Your $25 Tithe goes toward your future."
//     as the Future example. The prototype passes no `lineVariant`, so the
//     component takes `LINES.Future[0]` (`Tithe Shield.dc.html:139`) — "The
//     value of this time now goes somewhere it compounds." — which is what
//     `reference/shieldConfirm.png` shows. The spec's example is entry [1] of
//     the same bank, not the shipped line.
//  2. §`shieldConfirm` gives the knob hex as `#241A18`; the markup (`:126`)
//     says `#241A16`. One digit.
//  3. §`shieldEnded` describes only headline + value + destination. The markup
//     and the reference both also carry a note line ("Shields are down. The
//     transfer shows on Home once it is pending.") and a quiet "Back to
//     shield" affordance. Built as the markup shows.
//
// BOUNDARY: router-only visual. `TitheKnobConfirm` is a local drag gesture
// with a fixture callback; nothing here settles, transfers, or ends a session.

// NOTE ON THE WORDMARK: both phases draw
// `assets/logo/tithe-wordmark-white.svg` at `height:13px` with `opacity:0.92`
// (`Tithe Shield.dc.html:56`, `:88`, `:113`). That is 13pt of INK, not 13pt of
// frame — the SVG's viewBox is `241 502 597 75`, tight to the glyphs. This repo
// already has the type that does that arithmetic: `TitheWordmark`
// (`SignInScreen.swift:473`), whose `height` parameter is the ink height and
// which sizes its own canvas from the same viewBox. Reused rather than
// duplicated a third time, matching that type's own doc comment.
//
// COLOUR DIVERGENCE, REPORTED: the markup's asset is pure `#FFFFFF` at 0.92.
// The redesign palette has no pure-white token and deliberately never has;
// `statementInk` (`#F5F1EA`) is the nearest and is used here rather than
// minting a white for a 10-unit-per-channel difference.

// MARK: - ShieldConfirmScreen (`shieldConfirm`)

/// `Tithe Shield.dc.html:103-130`. Radial ground, the bottom-360 photo, a back
/// button at left 20 / top 118, then a centred column: 132pt -> wordmark ->
/// flex 0.85 -> headline Bold 30 uppercase (max 320) -> 13pt -> the
/// consequence line 17pt at 0.86 (max 288) -> flex 1.35 -> the 300x56 cream
/// knob pill -> 12pt -> "Stay in session" -> 40pt.
struct ShieldConfirmScreen: View {
    let consequenceLine: String
    var takeAction: () -> Void = {}
    var stayAction: () -> Void = {}
    var backAction: () -> Void = {}

    var body: some View {
        ZStack {
            TitheRadialGround().ignoresSafeArea()
            bottomPhoto
            GrainLayer(opacity: Metrics.grainOpacity, tileSize: Metrics.grainTile, blendMode: .multiply)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer().frame(height: Metrics.wordmarkTop)
                TitheWordmark(height: Metrics.wordmarkInkHeight)
                    .foregroundStyle(TitheColors.statementInk)
                    .opacity(Metrics.wordmarkOpacity)

                // The source's two flexible gaps are `flex:0.85` (`:118`) and
                // `flex:1.35` (`:122`) — a weighted split, not an even one.
                // See `FlexibleGap`.
                FlexibleGap(weight: Metrics.upperFlex)

                Text(Copy.headline)
                    .font(TitheTypography.homeTitleHeadline)   // Bold 30 — exact
                    .tracking(TitheTypography.RedesignTracking.homeTitleHeadline)
                    .textCase(.uppercase)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.homeTitleHeadline)
                    .frame(maxWidth: Metrics.headlineMeasure)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer().frame(height: Metrics.headlineToLine)

                Text(consequenceLine)
                    .font(TitheTypography.bodyMedium)   // Roman 17 — exact
                    .multilineTextAlignment(.center)
                    .foregroundStyle(TitheColors.statementInk.opacity(Metrics.lineOpacity))
                    .titheLineBox(.bodyMedium)
                    .frame(maxWidth: Metrics.lineMeasure)
                    .fixedSize(horizontal: false, vertical: true)

                FlexibleGap(weight: Metrics.lowerFlex)

                TitheKnobConfirm(label: Copy.confirmLabel, onCompleted: takeAction)

                Spacer().frame(height: Metrics.knobToQuiet)

                TitheQuietLink(Copy.quietCTA, font: TitheTypography.homeDateLabel, action: stayAction)

                Spacer().frame(height: Metrics.contentBottom)
            }
            .padding(.horizontal, Metrics.gutter)
            .ignoresSafeArea()

            Button(action: backAction) {
                // Glyph-metrics round, 2026-09-07 — SF `chevron.left` replaced
                // by the ported Lucide `chevron-left`. `Tithe Shield.dc.html:110`:
                // `width="20" height="20" viewBox="0 0 24 24" stroke-width="1.6"`
                // round cap/join, `d="M15 18l-6-6 6-6"`, inside the
                // `left:20px;top:118px;width:42px;height:42px` button at `:109`
                // whose `color` is `rgba(245,241,234,0.82)`.
                TitheChevronBackGlyph(
                    size: Metrics.backGlyphSize,
                    strokeWidthInViewBox: Metrics.backGlyphStrokeWidth,
                    ink: TitheColors.statementInk.opacity(Metrics.backInkOpacity)
                )
                .frame(width: Metrics.backTapTarget, height: Metrics.backTapTarget)
                // D14 / B-23 (UX audit 2026-09-20): 42pt drawn frame doubled as the tap
                // target. Net-zero idiom (`AuditContentBlocks.ratingPill`; see
                // `CommitFlowSessionScreens.swift`'s back buttons for the same fix):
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

    private var bottomPhoto: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            ZStack {
                TitheCoverPhoto(name: Metrics.photoAsset, anchor: Metrics.photoAnchor)
                    .frame(height: Metrics.photoHeight)
                    .mask(
                        LinearGradient(
                            stops: [
                                .init(color: .black, location: 0.0),
                                .init(color: .black, location: 0.46),
                                .init(color: .clear, location: 1.0),
                            ],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                LinearGradient(
                    stops: [
                        .init(color: TitheDark.sessionFrame.opacity(0.72), location: 0.0),
                        .init(color: TitheDark.sessionFrame.opacity(0.44), location: 0.55),
                        .init(color: TitheDark.sessionFrame.opacity(0.0), location: 1.0),
                    ],
                    startPoint: .bottom,
                    endPoint: .top
                )
            }
            .frame(height: Metrics.photoHeight)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    enum Copy {
        static let headline = "Two hours. Reclaim them."
        static let confirmLabel = "Take My Tithe"
        static let quietCTA = "Stay in session"
    }

    enum Metrics {
        /// `assets/img/poolside-towel.png` — the same photograph
        /// `commitReview` masks in, reused rather than shipping a second
        /// identical raster under a second name.
        static let photoAsset = "commitReviewGround-default"
        static let photoHeight: CGFloat = 360
        /// `background-position:50% 72%` (`Tithe Shield.dc.html:106`).
        static let photoAnchor = UnitPoint(x: 0.50, y: 0.72)
        static let gutter: CGFloat = 32
        static let wordmarkTop: CGFloat = 132
        /// `height:13px` of INK on the wordmark SVG.
        static let wordmarkInkHeight: CGFloat = 13
        static let wordmarkOpacity: Double = 0.92
        static let upperFlex: CGFloat = 0.85
        static let lowerFlex: CGFloat = 1.35
        static let headlineMeasure: CGFloat = 320
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
        static let headlineToLine: CGFloat = 13
        static let lineMeasure: CGFloat = 288
        static let lineSpacing: CGFloat = 3
        static let lineOpacity: Double = 0.86
        static let knobToQuiet: CGFloat = 12
        static let contentBottom: CGFloat = 40
        static let backLeading: CGFloat = 20
        static let backTop: CGFloat = 118
        static let backTapTarget: CGFloat = 42
        static let backGlyphSize: CGFloat = 20
        /// `Tithe Shield.dc.html:110` — `stroke-width="1.6"`.
        static let backGlyphStrokeWidth: CGFloat = 1.6
        static let backInkOpacity: Double = 0.82
        static let grainTile: CGFloat = 150
        static let grainOpacity: Double = 0.22
    }
}

// MARK: - ShieldEndedScreen (`shieldEnded`)

/// `Tithe Shield.dc.html:84-101`. No back button. Centred column: 132pt ->
/// wordmark -> flex 1 -> headline Bold 34 (max 300) -> 34pt -> value Bold 52
/// tabular over a 16pt destination at 0.76 (gap 5) -> 22pt -> note 16pt at
/// 0.62 (max 270) -> flex 1 -> "Back to shield" -> 44pt.
///
/// Stated, not scolded: no red, no exclamation, no celebration.
struct ShieldEndedScreen: View {
    let value: String
    let destination: String
    var backToShieldAction: () -> Void = {}

    var body: some View {
        ZStack {
            TitheRadialGround().ignoresSafeArea()
            GrainLayer(opacity: Metrics.grainOpacity, tileSize: Metrics.grainTile, blendMode: .multiply)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer().frame(height: Metrics.wordmarkTop)
                TitheWordmark(height: Metrics.wordmarkInkHeight)
                    .foregroundStyle(TitheColors.statementInk)
                    .opacity(Metrics.wordmarkOpacity)

                FlexibleGap(weight: 1)

                Text(Copy.headline)
                    .font(TitheTypography.headlineBold)   // Bold 34 — exact
                    .tracking(TitheTypography.RedesignTracking.headlineBold)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.headlineBold)
                    .frame(maxWidth: Metrics.headlineMeasure)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer().frame(height: Metrics.headlineToValue)

                VStack(spacing: Metrics.valueGap) {
                    Text(value)
                        .font(TitheTypography.recordFigure)   // Bold 54 for a 52pt role — REPORTED
                        .tracking(TitheTypography.RedesignTracking.recordFigure)
                        .monospacedDigit()
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.recordFigure)
                    Text(destination)
                        .font(TitheTypography.bodySmall)
                        .foregroundStyle(TitheColors.statementInk.opacity(Metrics.destinationOpacity))
                        .titheLineBox(.bodySmall)
                }

                Spacer().frame(height: Metrics.valueToNote)

                Text(Copy.note)
                    .font(TitheTypography.bodySmall)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(TitheColors.statementInk.opacity(Metrics.noteOpacity))
                    .titheLineBox(.bodySmall)
                    .frame(maxWidth: Metrics.noteMeasure)
                    .fixedSize(horizontal: false, vertical: true)

                FlexibleGap(weight: 1)

                TitheQuietLink(Copy.quietCTA, font: TitheTypography.homeDateLabel, action: backToShieldAction)

                Spacer().frame(height: Metrics.contentBottom)
            }
            .padding(.horizontal, Metrics.gutter)
            .ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
    }

    enum Copy {
        static let headline = "Ended early."
        static let note = "Shields are down. The transfer shows on Home once it is pending."
        static let quietCTA = "Back to shield"
    }

    enum Metrics {
        static let gutter: CGFloat = 32
        static let wordmarkTop: CGFloat = 132
        /// `height:13px` of INK on the wordmark SVG.
        static let wordmarkInkHeight: CGFloat = 13
        static let wordmarkOpacity: Double = 0.92
        static let headlineMeasure: CGFloat = 300
        static let headlineToValue: CGFloat = 34
        static let valueGap: CGFloat = 5
        static let destinationOpacity: Double = 0.76
        static let valueToNote: CGFloat = 22
        static let noteMeasure: CGFloat = 270
        static let noteOpacity: Double = 0.62
        static let contentBottom: CGFloat = 44
        static let grainTile: CGFloat = 150
        static let grainOpacity: Double = 0.22
    }
}

// MARK: - FlexibleGap

/// A weighted flexible gap — CSS `flex: <weight>` on an empty spacer div.
///
/// SwiftUI's `Spacer` carries no weight, so two of them always split the free
/// space 50/50; `Tithe Shield.dc.html:118`/`:122` need 0.85 : 1.35, and
/// `layoutPriority` expresses precedence, not a ratio. The one mechanism
/// SwiftUI does honour is COUNT: N equal-priority `Spacer`s in a stack take N
/// equal shares. So the weight is scaled to an integer share count — 0.85 and
/// 1.35 are both exact multiples of 0.05, so at `resolution` 20 they become
/// 17 : 27, the exact ratio, with no rounding error.
struct FlexibleGap: View {
    let weight: CGFloat

    var body: some View {
        ForEach(0..<Metrics.shares(for: weight), id: \.self) { _ in
            Spacer(minLength: 0)
        }
    }

    enum Metrics {
        /// 0.85 and 1.35 are both exact multiples of 0.05.
        static let resolution: CGFloat = 20

        static func shares(for weight: CGFloat) -> Int {
            max(1, Int((weight * resolution).rounded()))
        }
    }
}

// `#Preview` is NOT implicitly DEBUG-only — it expands in Release too, so a preview
// that names the `#if DEBUG` `ScreenFixtures` breaks the Release build exactly the way
// a property default did. The previews stay fixture-driven; the fence is what keeps
// them out of Release (integration plan Part 1, Task 1).
#if DEBUG
#Preview("shieldConfirm") { ShieldConfirmScreen(consequenceLine: ScreenFixtures.shieldConfirmLine) }
#Preview("shieldEnded") {
    ShieldEndedScreen(value: ScreenFixtures.futureAmountLabel,
                      destination: ScreenFixtures.shieldEndedDestination)
}
#endif
