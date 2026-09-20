import SwiftUI

// MARK: - ManifestoScreen
//
// Redesign Phase 2 (`_claude_code/screens/02-onboarding.md`, `manifesto` row — "own screen",
// same status as `splash`/`signIn`/`permissions`: bespoke, not the shared `TitheStatementScreen`
// shell). Router-only this phase — see `ThesisScreen.swift`'s header note for the boundary.
//
// GROUND TRUTH: `Tithe Prototype.dc.html` node `manifesto` — five beats, one photo each,
// advanced by the CTA. `reference/manifesto.png` captures beat 1 (the entry state). Photography:
// `Tithe/Assets.xcassets/manifestoRedesignBeat{1-5}-default.imagesets` — NEW imagesets, verbatim
// copies of the prototype's own per-beat photos (see each imageset's `SOURCE.md`). Deliberately
// NOT the shipped `manifestoBeat{1-5}-default` imagesets, which are live production assets
// referenced by `ManifestoView.swift`/`ImagerySlot.swift` (the founder's own interim-art
// decision, task #46) — overwriting those would change shipped visual content, forbidden by
// this phase's router-only constraint.
//
// COPY MARKUP NOTE: the spec's beat strings use `|` (line break, 14pt gap) and `||` (stanza
// break, 32pt gap) as prose shorthand for vertical layout, not literal characters the member
// ever sees. `Copy.beats` below represents each beat as its already-split lines (still
// byte-verbatim per line) rather than parsing those markers at runtime — the pin tests assert
// the rendered `Text` content, which is the same requirement either way.
struct ManifestoScreen: View {
    var onComplete: () -> Void

    @State private var beatIndex: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Test/preview seam only. Defaulted, so the one production call site
    /// (`RedesignOnboardingContainerView.swift:56`) is unchanged.
    init(onComplete: @escaping () -> Void = {}, initialBeat: Int = 0) {
        self.onComplete = onComplete
        _beatIndex = State(initialValue: initialBeat)
    }

    var body: some View {
        ZStack {
            photoLayer
            scrimLayer
            GrainLayer(opacity: Metrics.grainOpacity, tileSize: Metrics.grainTileSize)
                .allowsHitTesting(false)

            wordmark

            textBlock
                .id(beatIndex) // forces the fade+rise transition on beat change

            VStack(spacing: 0) {
                chromeRow
                Spacer(minLength: 0)
                ctaBlock
                dots
                    .padding(.bottom, Metrics.dotsBottomPadding)
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        .animation(reduceMotion ? nil : .easeOut(duration: Metrics.crossfadeDuration), value: beatIndex)
    }

    // MARK: - Photo cross-fade

    // BUG FIX (iteration 1 → 2, measured 60.75% → see phase report): `Image.scaledToFill()`
    // inside an unconstrained `ZStack` sizes to the source image's own natural (multi-thousand-
    // pixel) dimensions rather than the screen — with no `GeometryReader` binding the frame,
    // the whole screen's layout ballooned to that size, showing one small zoomed-in crop and
    // pushing the text/chrome/CTA far outside the visible viewport. Fixed by binding to the
    // container's actual size before scaling, matching `TitheStatementScreen`'s own
    // `photoLayer` technique exactly (see that file's `GeometryReader` + `.frame(width:height:
    // alignment:)` + `.clipped()` pattern).
    private var photoLayer: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(Array(Copy.beats.enumerated()), id: \.offset) { index, beat in
                    Image(beat.photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .opacity(index == beatIndex ? 1 : 0)
                }
            }
            .clipped()
        }
    }

    private var scrimLayer: some View {
        ZStack {
            TitheColors.ground.opacity(Metrics.scrimOpacity)
            LinearGradient(
                colors: [Metrics.liftTop, Metrics.liftBottom],
                startPoint: .bottom,
                endPoint: .top
            )
            .frame(height: Metrics.liftHeight)
            .frame(maxHeight: .infinity, alignment: .top)
            .offset(y: Metrics.liftTop_Y)
        }
        .allowsHitTesting(false)
    }

    // MARK: - Wordmark

    /// `Tithe Manifesto.dc.html:46` —
    /// `<img src="assets/logo/tithe-wordmark-white.svg" alt="Tithe"
    ///  style="position:absolute;left:155px;top:106px;width:92px;height:11.56px;opacity:0.9"/>`
    ///
    /// Registration round, 2026-09-07 — the build drew NO wordmark at all, where
    /// the reference carries its ink at screen x 155.00..247.00, y 106.00..117.56.
    /// `left:155` with `width:92` centres on 201, which is the frame's own centre,
    /// so this is a centred overlay rather than a left-offset one.
    ///
    /// `TitheWordmark`'s `height` parameter is the INK height and the type derives
    /// its width from the asset's own `viewBox="241 502 597 75"` — 11.56 x 597/75 =
    /// **92.02**, which is `:46`'s 92 to a hundredth. Nothing is hand-drawn and no
    /// new asset is needed; this is the same type `SignInScreen`,
    /// `PermissionsScreen` and both Shield phases already draw, and
    /// `TitheMarkAccessibility.swift:19` already names THIS markup line as one of
    /// its sites (the a11y round listed it; the drawing was the part missing).
    ///
    /// INK. The source asset is pure `#FFFFFF`. `ShieldPhaseScreens` renders the
    /// same asset in `statementInk` and reports that as a divergence, because the
    /// Shield screens carry no pure white anywhere else. This screen does — its
    /// own headline is `Color.white` from `:55`'s `color:#FFFFFF` — so the source's
    /// own white is used here rather than importing the Shield's approximation.
    private var wordmark: some View {
        TitheWordmark(height: Metrics.wordmarkInkHeight)
            .foregroundStyle(Color.white)
            .opacity(Metrics.wordmarkOpacity)
            .padding(.top, Metrics.wordmarkTop)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .allowsHitTesting(false)
    }

    // MARK: - Text block — "box left 35, top 84, 332×600, centered both axes"

    private var textBlock: some View {
        VStack(spacing: 0) {
            ForEach(Array(Copy.beats[beatIndex].segments.enumerated()), id: \.offset) { i, segment in
                Text(segment.text)
                    .font(Metrics.font(for: segment.weight))
                    .tracking(Metrics.tracking)
                    .lineSpacing(Metrics.lineSpacing)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.white)
                    .padding(.top, i == 0 ? 0 : segment.gapBefore)
            }
        }
        .padding(.top, Metrics.textPaddingTop)
        .padding(.horizontal, Metrics.textPaddingHorizontal)
        .padding(.bottom, Metrics.textPaddingBottom)
        .frame(width: Metrics.textBoxWidth, height: Metrics.textBoxHeight, alignment: .center)
        .offset(x: Metrics.textBoxLeft - (402 - Metrics.textBoxWidth) / 2, y: Metrics.textBoxTop - (874 - Metrics.textBoxHeight) / 2)
        .transition(
            reduceMotion
                ? .opacity
                : .opacity.combined(with: .offset(y: Metrics.entryRise))
        )
    }

    // MARK: - Chrome — back button, Skip (jumps to beat 5, not out of the manifesto)

    private var chromeRow: some View {
        HStack {
            Button(action: { if beatIndex > 0 { beatIndex -= 1 } }) {
                // Glyph-metrics round, 2026-09-07. This drew SF
                // `Image(systemName: "chevron.left")` at 20pt in `Color.white`.
                // `Tithe Manifesto.dc.html:49` draws the Lucide `chevron-left`
                // at nineteen, stroke 1.6, round cap and join, inside the
                // `left:14px;top:88px;width:48px;height:48px` button at `:48`
                // whose own `color` is `#EDE7D3` — so the shape, the size, the
                // stroke and the ink are all the source's, read there:
                //
                //   <svg width="19" height="19" viewBox="0 0 24 24" fill="none"
                //        stroke="currentColor" stroke-width="1.6"
                //        stroke-linecap="round" stroke-linejoin="round">
                //     <path d="m15 18-6-6 6-6"/></svg>
                //
                // Nav-geometry round, 2026-09-07 — both of the defects that
                // paragraph reported are now FIXED, to the same two lines.
                //
                //  * POSITION. `Metrics.chromeTop`/`chromeHorizontal` were
                //    64/16, from `02-onboarding.md`'s own row ("back 48x48 at
                //    left16/top64"). `:48` says `left:14px;top:88px` and `:52`
                //    says `right:14px;top:88px` for Skip — one row, one pair of
                //    numbers. The node wins over the section doc
                //    (`07-DECISIONS.md` §1). Measured: Skip's ink centre moved
                //    88.50pt -> 112.50pt against the reference's 113.50pt.
                //  * VISIBILITY. `:121` is `prevOpacity: i === 0 ? 0 : 0.72`
                //    and `:48` is `disabled="{{ atStart }}"`; the control is
                //    drawn on every beat and INVISIBLE on the first. The build
                //    drew it at 0.72 on every beat, so `reference/manifesto.png`
                //    (beat 0) carries no ink in that region while the build
                //    carried an 11pt chevron. `Self.backInkOpacity(atBeat:)`
                //    is the source's own ternary; the ACTION was already
                //    beat-guarded (`if beatIndex > 0`), so `disabled` needed
                //    nothing.
                TitheChevronBackGlyph(
                    size: Metrics.backGlyphSize,
                    strokeWidthInViewBox: Metrics.backGlyphStrokeWidth,
                    ink: TitheColors.flowCreamDark.opacity(Self.backInkOpacity(atBeat: beatIndex))
                )
                .frame(width: Metrics.backTapTarget, height: Metrics.backTapTarget)
            }
            // A11y-corpus round, 2026-09-07: this read "Back". Every other back
            // control in the corpus is `aria-label="Back"`; this one is not —
            // `Tithe Manifesto.dc.html:48` says `aria-label="Previous"`, because
            // it steps between beats rather than leaving the screen.
            .accessibilityLabel(A11y.previousLabel)
            // FD-124 minor, 2026-09-20. `:326-327` draws this control at opacity 0 on the first
            // beat and `:157` makes its action a no-op there, so it was a button VoiceOver
            // announced and nobody could see or use. Hidden rather than `.disabled(…)`: a dimmed
            // announcement is still an announcement of something that is not on screen.
            // Pixel-identical — the ink was already zero.
            .accessibilityHidden(beatIndex == 0)

            Spacer()

            Button(action: { beatIndex = Copy.beats.count - 1 }) {
                Text(Copy.skip)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheColors.flowCreamDark.opacity(Metrics.skipOpacity))
                    .titheLineBox(.bodySmall)
                    .frame(height: Metrics.skipHeight)
                    .padding(.horizontal, Metrics.skipHorizontalPadding)
            }
        }
        .padding(.top, Metrics.chromeTop)
        .padding(.horizontal, Metrics.chromeHorizontal)
    }

    // MARK: - CTA block — beats 1-4 outline "Continue"; beat 5 filled "Set the terms"
    //
    // COLOR DIVERGENCE, HALF-RESOLVED — read this whole note before changing it.
    // `Tithe Manifesto.dc.html:128` computes the non-final beat's border as
    // `'1px solid rgba(237,231,211,0.55)'` with `#EDE7D3` ink. `TithePillButton.Style
    // .outlineDark` carries `creamInk` (`#F1F1EB`) at `TitheOpacity.light` (**0.15**).
    //
    // The ALPHA half is now correct: Phase 10 Task 0(b) added `borderAlpha:`, and the value
    // below is `:128`'s own. The alpha was the dominant term — 0.15 against 0.55 is nearly
    // four times the stroke ink.
    //
    // The COLOR half is still a divergence and is still REPORTED, not resolved: this pill's
    // border ink is `#F1F1EB` where the markup says `#EDE7D3`, a difference of
    // (4, 10, 24)/255 on a 1pt stroke. Fixing it means a `borderColor:` parameter or a
    // `flowCreamDark` outline style, and neither is worth minting for a delta this size until
    // a measured diff asks for it.
    private var ctaBlock: some View {
        TithePillButton(
            isLastBeat ? Copy.finalCTA : Copy.continueCTA,
            style: isLastBeat ? .primary : .outlineDark,
            borderAlpha: isLastBeat ? nil : Metrics.beatOutlineBorderAlpha,
            action: advance
        )
        .padding(.horizontal, Metrics.ctaHorizontalPadding)
        .padding(.top, Metrics.ctaGap)
    }

    private var isLastBeat: Bool { beatIndex == Copy.beats.count - 1 }

    private func advance() {
        if isLastBeat {
            onComplete()
        } else {
            beatIndex += 1
        }
    }

    // MARK: - Dots — active 22pt wide, inactive 5pt, tappable

    // Registration round, 2026-09-07 — the row had no BUTTONS, only bars.
    // `Tithe Manifesto.dc.html:69` wraps every dot in a
    // `width:44px;height:44px` button with the `height:5px` bar (`:70`)
    // centred in it, and `:67` gives the row `gap:0`. The build drew the bars
    // alone at a 6pt gap, which was wrong on BOTH axes and on the tap target:
    //
    //   * vertically the 44pt row is what holds the bar 19.5pt clear of the
    //     bottom block's `padding-bottom:40` (`:65`), so the bars sat 20.00pt
    //     low (build 829.00..834.00 against a reference 809.00..814.00) and,
    //     because the CTA sits one `gap:24` above the ROW, the CTA sat ~39pt
    //     low with it;
    //   * horizontally 5 x 44 at gap 0 makes a 220pt row whose dot centres are
    //     44pt apart — measured on the reference at 113.00 / 157.50 / 201.50 /
    //     245.50 / 289.50 — where 22 + 4x5 + 4x6 made a 66pt row with the
    //     first dot's centre at 179.00;
    //   * and the tap target WAS the bar: 5pt tall, and 5pt wide on four of the
    //     five dots. `:69`'s 44 x 44 is the WCAG 2.5.8 target as well as the
    //     layout, so the frame carries `contentShape` and the gesture moves
    //     onto it.
    private var dots: some View {
        HStack(spacing: Metrics.dotRowGap) {
            ForEach(Copy.beats.indices, id: \.self) { i in
                Capsule()
                    .fill(Color.white.opacity(i == beatIndex ? 1 : Metrics.dotInactiveOpacity))
                    .frame(width: i == beatIndex ? Metrics.dotActiveWidth : Metrics.dotInactiveWidth, height: Metrics.dotHeight)
                    .frame(width: Metrics.dotTapTarget, height: Metrics.dotTapTarget)
                    .contentShape(Rectangle())
                    .onTapGesture { beatIndex = i }
            }
        }
        .padding(.top, Metrics.ctaGap)
        // A11y-corpus round, 2026-09-07. `Tithe Manifesto.dc.html:67` gives this
        // row `role="tablist" aria-label="Progress"`, and each dot inside it
        // `aria-label="{{ d.label }}"` (`:69`), where `d.label` is
        // `'Beat ' + (n + 1) + ' of ' + BEATS.length` (`:131`). The row was
        // grouped and labelled with the CURRENT beat, which lost the container's
        // own name. Both strings are now the source's, byte for byte: the
        // container's `aria-label` is the LABEL, the current dot's is the VALUE
        // — the idiomatic split for a grouped indicator, and the one that keeps
        // the announcement stable as the beat changes.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(A11y.progressLabel)
        .accessibilityValue(A11y.beatLabel(beatIndex, of: Copy.beats.count))
        .accessibilityAddTraits(.isTabBar)
    }

    /// The strings this screen's own markup gives its accessibility semantics,
    /// kept in one place so `ManifestoAccessibilityPinTests` can read them
    /// rather than duplicating the literals.
    enum A11y {
        /// `Tithe Manifesto.dc.html:67` — `aria-label="Progress"` on the
        /// `role="tablist"` row.
        static let progressLabel = "Progress"
        /// `Tithe Manifesto.dc.html:48` — the back control's own
        /// `aria-label="Previous"`. It is NOT "Back": this screen steps between
        /// beats, and the source names it accordingly.
        static let previousLabel = "Previous"
        /// `Tithe Manifesto.dc.html:131` — `label: 'Beat ' + (n + 1) + ' of ' +
        /// BEATS.length`, reproduced verbatim.
        static func beatLabel(_ index: Int, of count: Int) -> String {
            "Beat \(index + 1) of \(count)"
        }
    }

    /// The back control's ink opacity for a beat — `Tithe Manifesto.dc.html:121`'s
    /// own ternary, `prevOpacity: i === 0 ? 0 : 0.72`, reproduced rather than
    /// paraphrased. Exposed (rather than inlined) so the pin asserts the
    /// BEHAVIOUR through the type instead of scanning for a literal; `Metrics`
    /// is `private`, deliberately.
    static func backInkOpacity(atBeat beat: Int) -> Double {
        beat == 0 ? Metrics.backHiddenOpacity : Metrics.backInkOpacity
    }

    /// `BEATS.length` — the copy table's own count, exposed so the pin reads it
    /// rather than hard-coding a number that a copy edit would silently break.
    /// `Copy` is `private`, deliberately (it is member-facing copy); this is the
    /// one derived fact the accessibility layer needs.
    static var beatCount: Int { Copy.beats.count }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'manifesto'`)

    private enum Copy {
        static let skip = "Skip"
        static let continueCTA = "Continue"
        static let finalCTA = "Set the terms"

        enum Weight { case bold700, medium500, roman400 }
        struct Segment { let text: String; let weight: Weight; let gapBefore: CGFloat }
        struct Beat { let photo: String; let segments: [Segment] }

        static let beats: [Beat] = [
            // Beat 1 — bold throughout, 3 lines (was 1 un-split string).
            //
            // WRAP FIX (2026-09-02, batch1-residual-diagnosis.md Part 2): this was the one beat
            // (of 5) still holding its headline as a single un-split string, relying on `Text`'s
            // greedy wrap — reference reads "For those who know / what their attention / is
            // worth." (3 lines); the greedy wrap instead floated "is" up a line. Same
            // text-wrap:pretty-vs-greedy divergence as `problem`'s headline.
            //
            // MEASURED (2026-09-02, this fix round): first tried splitting into 3 `Segment`s at
            // the beat 2-5 "authored line break" gap (14pt, `gapBefore`) — that gap is meant for
            // `|`-marked AUTHORED stanza breaks, not a width-driven wrap, and row-scanning the
            // result against the reference showed it measurably TALLER (rendered span ~240px vs
            // reference's ~194px in the 1750px grid — "is worth." was clipped by the head/upper
            // band boundary where the reference leaves clear margin), because 3 separate `Text`
            // views stack `gapBefore` on top of each view's own natural leading, unlike wrapped
            // lines inside ONE `Text`, where `.lineSpacing()` sets the leading directly. Reverted
            // to a single `Segment` with an embedded `\n` — same technique as `HomeIdleScreen`'s
            // `heroLine` and `ProblemScreen`'s headline (this same fix round) — so the existing
            // `.lineSpacing(Metrics.lineSpacing)` on `textBlock`'s `Text` governs the gap, same as
            // it would for a natural wrap. Same words, same order, same punctuation either way.
            Beat(photo: "manifestoRedesignBeat1-default", segments: [
                .init(text: "For those who know\nwhat their attention\nis worth.", weight: .bold700, gapBefore: 0),
            ]),
            // Beat 2 — one stanza, two lines, 14pt gap.
            Beat(photo: "manifestoRedesignBeat2-default", segments: [
                .init(text: "The apps on your phone were not built for you.", weight: .medium500, gapBefore: 0),
                .init(text: "They were built on you.", weight: .roman400, gapBefore: 14),
            ]),
            // Beat 3 — stanza 1 (one line), stanza 2 (two lines, 14pt gap), 32pt between stanzas.
            Beat(photo: "manifestoRedesignBeat3-default", segments: [
                .init(text: "Your attention was never free.", weight: .medium500, gapBefore: 0),
                .init(text: "It has always created value.", weight: .roman400, gapBefore: 32),
                .init(text: "Just rarely for you.", weight: .roman400, gapBefore: 14),
            ]),
            // Beat 4 — three stanzas, one line each, 32pt gaps.
            Beat(photo: "manifestoRedesignBeat4-default", segments: [
                .init(text: "Tithe changes that.", weight: .medium500, gapBefore: 0),
                .init(text: "You name the price.", weight: .roman400, gapBefore: 32),
                .init(text: "You decide where the value goes.", weight: .roman400, gapBefore: 32),
            ]),
            // Beat 5 — one stanza, three lines, 14pt gaps.
            Beat(photo: "manifestoRedesignBeat5-default", segments: [
                .init(text: "Your future.", weight: .medium500, gapBefore: 0),
                .init(text: "Your fitness.", weight: .roman400, gapBefore: 14),
                .init(text: "A cause you believe in.", weight: .roman400, gapBefore: 14),
            ]),
        ]
    }

    // MARK: - Metrics — verbatim `screens/02-onboarding.md` `manifesto` row values.
    private enum Metrics {
        // Text block: "box at left 35, top 84, 332 × 600 ... padding 24/10/10. Column width 312."
        static let textBoxLeft: CGFloat = 35
        static let textBoxTop: CGFloat = 84
        static let textBoxWidth: CGFloat = 332
        static let textBoxHeight: CGFloat = 600
        static let textPaddingTop: CGFloat = 24
        static let textPaddingHorizontal: CGFloat = 10
        static let textPaddingBottom: CGFloat = 10

        // Type: "Bold/Medium 34, line 1.10, tracking −0.03em, #FFFFFF, centered."
        static let tracking: CGFloat = -1.02 // 34 × -0.03
        static let lineSpacing: CGFloat = 3  // 34pt/1.10 — bundled-font leading nudge, initial value

        static func font(for weight: Copy.Weight) -> Font {
            switch weight {
            case .bold700: return Font.custom(TitheTypography.Face.bold, size: 34, relativeTo: .title)
            case .medium500: return Font.custom(TitheTypography.Face.medium, size: 34, relativeTo: .title)
            case .roman400: return Font.custom(TitheTypography.Face.roman, size: 34, relativeTo: .title)
            }
        }

        // Scrim: "0.46 opacity" flat, plus a bottom lift gradient "top 703, height 171:
        // linear-gradient(0deg, rgba(36,41,43,0.55), rgba(24,33,36,0))."
        static let scrimOpacity: Double = 0.46
        static let liftTop_Y: CGFloat = 703
        static let liftHeight: CGFloat = 171
        static let liftTop = Color(red: 36 / 255, green: 41 / 255, blue: 43 / 255).opacity(0.55)
        static let liftBottom = Color(red: 24 / 255, green: 33 / 255, blue: 36 / 255).opacity(0)

        // Grain: "180pt, overlay, 0.14." (overlay blend not separately modeled — GrainLayer's
        // own soft-light blend is reused; a divergence if a true `.overlay` blend mode measures
        // differently, reported in the phase report rather than silently assumed identical.)
        static let grainTileSize: CGFloat = 180
        static let grainOpacity: Double = 0.14

        // Chrome. `02-onboarding.md`'s own row reads "back 48x48 at left16/top64;
        // Skip at right14/top88" — TWO different origins for one row, and neither
        // pair is the node's. `Tithe Manifesto.dc.html:48` puts the back button at
        // `left:14px;top:88px;width:48px;height:48px` and `:52` puts Skip at
        // `right:14px;top:88px;height:48px;padding:0 14px`: one row, one origin.
        // The node wins (`07-DECISIONS.md` §1). Corrected in the nav-geometry
        // round, 2026-09-07 — these were 64 and 16.
        static let chromeTop: CGFloat = 88
        static let chromeHorizontal: CGFloat = 14
        static let backTapTarget: CGFloat = 48
        /// `Tithe Manifesto.dc.html:49` — `width="19" height="19"`,
        /// `stroke-width="1.6"`; `:48` — `color:#EDE7D3`, `:121` —
        /// `prevOpacity: i === 0 ? 0 : 0.72` (the non-first-beat value).
        static let backGlyphSize: CGFloat = 19
        static let backGlyphStrokeWidth: CGFloat = 1.6
        static let backInkOpacity: Double = 0.72
        /// `Tithe Manifesto.dc.html:121` — `prevOpacity`'s first-beat value.
        static let backHiddenOpacity: Double = 0
        static let skipHeight: CGFloat = 48
        static let skipHorizontalPadding: CGFloat = 14
        static let skipOpacity: Double = 0.72

        // CTA block: "padding 0 35 40, gap 24."
        static let ctaHorizontalPadding: CGFloat = 35
        static let ctaBottomPadding: CGFloat = 40
        static let ctaGap: CGFloat = 24
        /// `Tithe Manifesto.dc.html:128` — `ctaBorder: last ? '0' : '1px solid
        /// rgba(237,231,211,0.55)'`. `02-TOKENS.md §5`'s outline-on-dark row says
        /// 0.15; this node says 0.55, and the node wins (`07-DECISIONS.md §1`).
        static let beatOutlineBorderAlpha: Double = 0.55
        static let dotsBottomPadding: CGFloat = 40

        // Dots: "active 22 × wide at opacity 1, inactive 5pt at 0.34."
        static let dotActiveWidth: CGFloat = 22
        static let dotInactiveWidth: CGFloat = 5
        static let dotHeight: CGFloat = 5
        static let dotInactiveOpacity: Double = 0.34
        /// `Tithe Manifesto.dc.html:69` — every dot is a `width:44px;height:44px`
        /// button with the bar centred in it. That 44 is the row's HEIGHT and its
        /// per-dot PITCH, and it is the WCAG 2.5.8 tap target; the build had none
        /// of the three. Replaces a `dotGap: 6` that the source does not have.
        static let dotTapTarget: CGFloat = 44
        /// `Tithe Manifesto.dc.html:67` — the `role="tablist"` row is
        /// `display:flex;flex-direction:row;gap:0`. The spacing between BARS comes
        /// from the 44pt buttons, not from a row gap.
        static let dotRowGap: CGFloat = 0
        /// `Tithe Manifesto.dc.html:46` — the wordmark img,
        /// `left:155px;top:106px;width:92px;height:11.56px;opacity:0.9`. 11.56 is
        /// the INK height; `TitheWordmark` derives the 92.02pt width from the
        /// asset's own viewBox.
        static let wordmarkTop: CGFloat = 106
        static let wordmarkInkHeight: CGFloat = 11.56
        static let wordmarkOpacity: Double = 0.9

        // Entry: "fade + 10pt rise, 440ms." Scrim/photo: "transition 320ms ease."
        //
        // ANIMATION-TIMING DIVERGENCE (reported, not resolved): the spec gives the photo
        // cross-fade and the text entry two DIFFERENT durations (320ms / 440ms). This screen
        // drives both off the single `beatIndex`-keyed `.animation()` at the ZStack level
        // (`crossfadeDuration` below), so both currently animate at 320ms — a simplification,
        // not a byte-accurate reproduction of the two-duration spec. Splitting them would need
        // a second, independently-timed animation scope around just `textBlock`; not attempted
        // this phase (static reference PNGs cannot distinguish the two durations from a single
        // frame capture, so the pixel diff cannot catch this gap — flagged here instead).
        static let entryRise: CGFloat = 10
        static let crossfadeDuration: Double = 0.32
    }
}

#Preview("manifesto") {
    ManifestoScreen()
}
