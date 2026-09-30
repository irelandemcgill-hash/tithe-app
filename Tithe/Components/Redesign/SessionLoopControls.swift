import SwiftUI

// MARK: - Session-loop controls (Phase 6)
//
// `_claude_code/screens/06-session-loop.md`. Four controls this section needs
// that no existing primitive covers, built here rather than hand-rolled inside
// a screen, per `03-PRIMITIVES.md`'s own rule ("Do not hand-roll a button, a
// cell, or a sheet") and this phase's dispatch ("If a needed primitive is
// missing... build it in `Tithe/Components/Redesign/` from the spec and report
// it as a new primitive"):
//
//   1. `TitheRadialGround`   — the section's own immersive radial ground.
//   2. `TitheSessionChrome`  — the NEW-shell chrome row (mark / arrow-back /
//                              home indicator). NOT the same as
//                              `TitheOnboardingSpineChrome`: that one draws a
//                              chevron and a 16-step progress track; the
//                              session shell draws a full arrow and no track.
//   3. `TitheShieldDial`     — 296pt, 60 ticks.
//   4. `TitheSlideToCommit`  — the deliberate money gesture. A TAP DOES
//                              NOTHING; only a drag past 72% commits.
//   5. `TitheKnobConfirm`    — `shieldConfirm`'s cream drag-knob pill.
//
// EVERY gesture here is LOCAL VISUAL BEHAVIOUR with a fixture callback. None
// of them touches `SessionService`, `SessionPhase`, `HomeStateResolver`, the
// exit-chain services, or any money-path code — this phase is router-only
// visual, exactly like Phases 1-5.

// MARK: - TitheRadialGround

/// `radial-gradient(130% 90% at 50% 0%, <top> 0%, #1A1211 56%, #0E0908 100%)`
/// — `Tithe Commit Flow.dc.html:167` (`review`), `:201` (`shield`), `:237`
/// (`unlock`, whose top stop is the lighter `#2E2220`).
///
/// CSS's `130% 90%` is an ELLIPSE (independent horizontal and vertical radii),
/// which SwiftUI's circular `RadialGradient` cannot express. `EllipticalGradient`
/// inscribes its ellipse in its own frame, so the gradient is drawn into a box
/// of `2 x rx` by `2 x ry` centred on the CSS origin (50% 0% — the top edge's
/// midpoint) and clipped back to the screen. That reproduces the geometry
/// exactly rather than approximating it with a circle.
struct TitheRadialGround: View {
    var topStop: Color = TitheDark.radialTopEspresso

    var body: some View {
        GeometryReader { geo in
            let rx = geo.size.width * Metrics.radiusXFraction
            let ry = geo.size.height * Metrics.radiusYFraction
            EllipticalGradient(
                stops: [
                    .init(color: topStop, location: 0.0),
                    .init(color: TitheDark.radialMid, location: Metrics.midStop),
                    .init(color: TitheDark.radialBase, location: 1.0),
                ],
                center: .center,
                startRadiusFraction: 0,
                endRadiusFraction: 0.5
            )
            .frame(width: rx * 2, height: ry * 2)
            // CSS origin `at 50% 0%`: the gradient's centre sits on the frame's
            // top edge, horizontally centred.
            .position(x: geo.size.width / 2, y: 0)
        }
        .background(TitheDark.radialBase)
        .clipped()
    }

    enum Metrics {
        /// The `130%` horizontal radius.
        static let radiusXFraction: CGFloat = 1.30
        /// The `90%` vertical radius.
        static let radiusYFraction: CGFloat = 0.90
        /// The `#1A1211 56%` middle stop.
        static let midStop: CGFloat = 0.56
    }
}

// MARK: - TitheSessionChrome

/// The `isNew` shell's chrome, `Tithe Prototype.dc.html:90-97` and `:414`:
/// the Tithe mark (42x26 mask, `markInk` = `#A8C8E6` on dark, top 70, opacity
/// 0.92), an optional back button (left 16, top 64, 48x48 tap circle) and the
/// home indicator (left 131, bottom 9, 140x5, radius 3, cream at 0.5).
///
/// The back glyph is `M19 12H5M11 18l-6-6 6-6` — a full ARROW. Confirmed
/// against `reference/conseqActive.png`, which shows an arrow.
///
/// 2026-09-07 DATED CORRECTION (H-2). This paragraph used to continue "…not
/// the chevron `TitheOnboardingSpineChrome` draws (`M15 18l-6-6 6-6`)", and
/// gave that as the reason this is a second chrome type. **That was wrong.**
/// The spine chrome drew a chevron because it drew `Image(systemName:
/// "chevron.left")` — the H-2 defect — not because its markup asks for one:
/// `Tithe Prototype.dc.html:97` is a SINGLE `showBack` block, rendered by both
/// this shell and the spine, and it draws the arrow. Both now draw the same
/// ported `TitheBackGlyph`. The two chrome types remain separate for the
/// reasons that survive — the spine adds a 16-step progress track, this shell
/// adds the home indicator — not because of the glyph.
struct TitheSessionChrome: View {
    var showBack: Bool = true
    var backAction: () -> Void = {}
    var showHomeIndicator: Bool = true

    var body: some View {
        ZStack {
            // A11y-corpus round, 2026-09-07: was `.accessibilityHidden(true)`.
            // `Tithe Prototype.dc.html:91` — the same shared-shell mark block the
            // session chrome renders — is `role="img" aria-label="Tithe"`.
            Monogram(color: TitheColors.skye.opacity(Metrics.markOpacity), height: Metrics.markHeight)
                .padding(.top, Metrics.markTop)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .titheMarkAccessibility()

            if showBack {
                // H-2, second site (whole-branch review, 2026-09-07). The
                // comment above was right that this chrome draws a full arrow
                // and the spine draws something else — but it drew that arrow
                // with SF `arrow.left`, whose METRICS are not the markup's.
                // Measured on `reference/conseqActive.png` against the build:
                // the reference glyph's ink box is 13.00 x 11.00 pt; the SF
                // substitute at 20pt drew 18.00 x 14.67 pt — 38% wider, 33%
                // taller, 52% more ink (59.2 pt^2 against 39.0). Now the same
                // ported path the spine uses, from the same source line
                // (`Tithe Prototype.dc.html:97`, the shared `showBack` block
                // this shell and the spine both render).
                Button(action: backAction) {
                    TitheBackGlyph(size: Metrics.backGlyphSize, ink: TitheColors.creamInk)
                        .frame(width: Metrics.backTapTarget, height: Metrics.backTapTarget)
                }
                .padding(.leading, Metrics.backLeading)
                .padding(.top, Metrics.backTop)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .accessibilityLabel("Back")
            }

            if showHomeIndicator {
                RoundedRectangle(cornerRadius: Metrics.indicatorRadius)
                    .fill(TitheColors.statementInk.opacity(TitheOpacity.half))
                    .frame(width: Metrics.indicatorWidth, height: Metrics.indicatorHeight)
                    .padding(.bottom, Metrics.indicatorBottom)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        // Same safe-area bug class every prior chrome overlay in this program
        // hit (`TitheOnboardingSpineChrome`'s own iteration-2 fix): without
        // this, every `.padding(.top:)` lands a status-bar height too low.
        .ignoresSafeArea()
    }

    enum Metrics {
        static let markTop: CGFloat = 70
        static let markHeight: CGFloat = 26
        static let markOpacity: Double = 0.92
        static let backTapTarget: CGFloat = 48
        static let backGlyphSize: CGFloat = 20
        static let backLeading: CGFloat = 16
        static let backTop: CGFloat = 64
        static let indicatorWidth: CGFloat = 140
        static let indicatorHeight: CGFloat = 5
        static let indicatorRadius: CGFloat = 3
        static let indicatorBottom: CGFloat = 9
    }
}

// MARK: - TitheShieldDial

/// `06-session-loop.md` §`shield`: "296 x 296. Sixty ticks, 1.6pt wide,
/// `transform-origin: 50% 148px`, rotated 6 degrees apart; every fifth tick
/// 13pt tall, the rest 8pt. Elapsed ticks at 0.66 alpha, remaining at 0.16."
/// Ground truth `Tithe Commit Flow.dc.html:216-220` and its own tick loop at
/// `:494-499` (`progress = 0.42`).
///
/// Each tick's box is `margin-top:-148px` from the centre with the rotation
/// origin 148pt BELOW its own top — i.e. exactly the dial centre — so a tick
/// hangs inward from the 148pt radius. Reproduced here as an offset-then-rotate
/// pair rather than a trigonometric placement, so the geometry stays readable
/// against the source.
struct TitheShieldDial<Center: View>: View {
    var progress: Double = Metrics.defaultProgress
    @ViewBuilder var center: () -> Center

    var body: some View {
        ZStack {
            ZStack {
                ForEach(0..<Metrics.tickCount, id: \.self) { index in
                    let height = Metrics.tickHeight(at: index)
                    Rectangle()
                        .fill(TitheColors.statementInk.opacity(Metrics.tickOpacity(at: index, progress: progress)))
                        .frame(width: Metrics.tickWidth, height: height)
                        // The tick's own top edge sits on the dial edge (radius
                        // 148) and it grows inward, so its CENTRE is at
                        // `radius - height/2` from the dial centre.
                        .offset(y: -(Metrics.radius - height / 2))
                        .rotationEffect(.degrees(Metrics.tickAngle(at: index)))
                }
            }
            // Decoration only (VoiceOver fix wave 2026-09-21, G2; same class as FD-86).
            .accessibilityHidden(true)
            center()
        }
        .frame(width: Metrics.size, height: Metrics.size)
    }

    // `static var` (not `let`) throughout — Swift disallows static STORED
    // properties on a type nested inside a generic type
    // (`TitheShieldDial<Center>`); the same restriction `TitheGroundScreen`
    // and `TitheStatementScreen` already document for their own `Metrics`.
    enum Metrics {
        static var size: CGFloat { TitheLayout.shieldDialSize }            // 296
        static var radius: CGFloat { TitheLayout.shieldDialSize / 2 }      // 148
        static var tickCount: Int { TitheLayout.shieldDialTickCount }      // 60
        static var tickWidth: CGFloat { 1.6 }
        static var tallTickHeight: CGFloat { 13 }
        static var shortTickHeight: CGFloat { 8 }
        /// Every fifth tick is the tall one.
        static var tallTickEvery: Int { 5 }
        static var elapsedOpacity: Double { 0.66 }
        static var remainingOpacity: Double { 0.16 }
        /// `Tithe Commit Flow.dc.html:495` — `const progress = 0.42`.
        static var defaultProgress: Double { 0.42 }

        static func tickAngle(at index: Int) -> Double { Double(index) * (360.0 / Double(tickCount)) }

        static func tickHeight(at index: Int) -> CGFloat {
            index % tallTickEvery == 0 ? tallTickHeight : shortTickHeight
        }

        static func tickOpacity(at index: Int, progress: Double) -> Double {
            (Double(index) / Double(tickCount)) < progress ? elapsedOpacity : remainingOpacity
        }
    }
}

// MARK: - TitheSlideToCommit

/// `06-session-loop.md` §`commitReview`: "58pt, radius 999, track
/// `rgba(245,241,234,0.12)`, progress fill `rgba(168,200,230,0.32)`, label
/// Futura 14 / 0.14em uppercase at 0.78 — 'Slide to commit', becoming
/// 'Release to commit' past 72%. Knob 50pt `#A8C8E6` with a `#1E1515` arrow,
/// inset 4pt." Ground truth `Tithe Commit Flow.dc.html:180-186`.
///
/// **A tap must not commit.** The control carries NO tap gesture at all —
/// only a `DragGesture`, and `onCompleted` fires only when the release
/// position is past `commitThreshold`. That is the section's own acceptance
/// line ("Commit requires the slide gesture; a tap does nothing") and it is
/// structural here, not a guard clause that could be edited away: there is no
/// tap path to guard.
struct TitheSlideToCommit: View {
    /// Step 3, Task 5: S3's board draws the glass variant (`Session Loop Workbench.dc.html`, S3:
    /// `height:64px; background:rgba(168,200,230,0.2); border:1.5px solid rgba(168,200,230,0.7)`,
    /// a 52pt cream knob at inset 6 with a ground-coloured arrow, the label Medium 17 at 80% in
    /// sentence case). `.commitFlow` is the Commit Flow node's, unchanged, and the default.
    enum Style { case commitFlow, glass }

    var idleLabel: String = Copy.idle
    var armedLabel: String = Copy.armed
    var style: Style = .commitFlow
    var onCompleted: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var fraction: Double = 0
    @State private var dragging = false

    var body: some View {
        GeometryReader { geo in
            let travel = max(0, geo.size.width - knobSize - knobInset * 2)
            ZStack(alignment: .leading) {
                track

                Capsule()
                    .fill(TitheColors.skye.opacity(Metrics.progressOpacity))
                    .frame(width: geo.size.width * fraction)

                label
                    .frame(maxWidth: .infinity, alignment: .center)
                    .allowsHitTesting(false)

                Circle()
                    .fill(style == .glass ? TitheDark.ink : TitheColors.skye)
                    .frame(width: knobSize, height: knobSize)
                    .overlay(
                        Image(systemName: "arrow.right")
                            .font(.system(size: Metrics.knobGlyphSize, weight: .regular))
                            .foregroundStyle(style == .glass ? TitheDark.ground : TitheColors.espressoDeep)
                    )
                    .padding(.leading, knobInset)
                    .offset(x: travel * fraction)
                    .allowsHitTesting(false)
            }
            .frame(height: height)
            .contentShape(Capsule())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        dragging = true
                        fraction = min(1, max(0, value.location.x / max(1, geo.size.width)))
                    }
                    .onEnded { _ in
                        dragging = false
                        let completed = fraction > Metrics.commitThreshold
                        withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.settleDuration), reduceMotion: reduceMotion)) {
                            fraction = 0
                        }
                        if completed { onCompleted() }
                    }
            )
        }
        .frame(height: height)
        // H-1 (whole-branch review, 2026-09-07). The `DragGesture` above was
        // the only interaction; VoiceOver synthesises no drag, so
        // `commitReview`'s "Slide to commit" was unreachable and the
        // `.isButton` trait promised an activation that did not exist.
        // The assistive path requires an explicit ACTION — no `TapGesture` is
        // added, so the section's own "a tap does nothing" acceptance line
        // still holds structurally for touch.
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(idleLabel)
        .accessibilityHint(TitheConfirmAccessibility.slideHint)
        .accessibilityValue(TitheConfirmAccessibility.progressValue(for: fraction) ?? "")
        .accessibilityAction { commitFromAssistiveAction() }
        .accessibilityAction(named: Text(TitheConfirmAccessibility.commitActionName)) { commitFromAssistiveAction() }
    }

    @ViewBuilder
    private var track: some View {
        switch style {
        case .commitFlow:
            Capsule().fill(TitheColors.statementInk.opacity(Metrics.trackOpacity))
        case .glass:
            Capsule().fill(TitheDark.glassFill)
                .overlay(Capsule().strokeBorder(TitheColors.skye.opacity(Metrics.glassBorderOpacity), lineWidth: Metrics.glassBorderWidth))
        }
    }

    @ViewBuilder
    private var label: some View {
        let text = fraction > Metrics.commitThreshold ? armedLabel : idleLabel
        switch style {
        case .commitFlow:
            TitheMicroLabel(text, variant: .value, tone: .flat, ink: TitheColors.statementInk.opacity(Metrics.labelOpacity))
                .tracking(Metrics.labelTracking)
        case .glass:
            Text(text)
                .font(TitheTypography.ctaLabel)
                .foregroundStyle(TitheDark.ink80)
        }
    }

    private var height: CGFloat { style == .glass ? Metrics.glassHeight : Metrics.height }
    private var knobSize: CGFloat { style == .glass ? Metrics.glassKnobSize : Metrics.knobSize }
    private var knobInset: CGFloat { style == .glass ? Metrics.glassKnobInset : Metrics.knobInset }

    /// The assistive activation path (H-1). Leaves `fraction` at rest so the
    /// control does not strand itself armed after an assistive commit.
    private func commitFromAssistiveAction() {
        fraction = 0
        dragging = false
        onCompleted()
    }

    /// Byte-identical to `Tithe Commit Flow.dc.html:576`'s own
    /// `slideLabel` ternary.
    enum Copy {
        static let idle = "Slide to commit"
        static let armed = "Release to commit"
    }

    enum Metrics {
        static let height: CGFloat = TitheLayout.ctaHeight  // 58
        static let trackOpacity: Double = 0.12
        static let progressOpacity: Double = 0.32
        static let labelOpacity: Double = 0.78
        /// 0.14em x 14pt. The label's own face is Futura 14; the ramp's
        /// nearest Futura rung is `microValue` (12pt / 0.16em), so the SIZE is
        /// approximated by that token and only the tracking is set literally
        /// here. REPORTED (phase6-report.md): the type ramp has no Futura 14
        /// rung.
        static let labelTracking: CGFloat = 0.14 * 14
        static let knobSize: CGFloat = 50
        static let knobInset: CGFloat = 4
        static let knobGlyphSize: CGFloat = 19
        /// "becoming 'Release to commit' past 72%".
        static let commitThreshold: Double = 0.72
        static let settleDuration: Double = 0.26
        /// The glass style (S3's board): `height:64px`, the knob `52px` at `left:6px;top:6px`,
        /// the border `1.5px` at 0.7.
        static let glassHeight: CGFloat = 64
        static let glassKnobSize: CGFloat = 52
        static let glassKnobInset: CGFloat = 6
        static let glassBorderWidth: CGFloat = 1.5
        static let glassBorderOpacity: Double = 0.7
    }
}

// MARK: - TitheKnobConfirm

/// `06-session-loop.md` §`shieldConfirm`: "a 300 x 56 cream pill,
/// `linear-gradient(180deg, #FBF6E3, #EFE7CC)` with an inset highlight,
/// holding a 46pt `#241A18` knob at left 5. Dragging the knob fades the label
/// out (`1 - x/120`); release snaps back over 260ms unless complete." Ground
/// truth `Tithe Shield.dc.html:124-126` — where the knob hex is `#241A16`
/// (the spec prose writes `#241A18`; a REPORTED one-digit divergence, markup
/// wins).
///
/// Same discipline as `TitheSlideToCommit`: drag only, no tap path.
struct TitheKnobConfirm: View {
    var label: String
    var onCompleted: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offsetX: CGFloat = 0

    var body: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [TitheDark.confirmPillTop, TitheDark.confirmPillBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            Text(label)
                .font(TitheTypography.homeDateLabel)   // Medium 14 — exact
                .foregroundStyle(TitheColors.inkLightMode)
                .titheLineBox(.homeDateLabel)
                .opacity(Metrics.labelOpacity(forOffset: offsetX))
                .frame(maxWidth: .infinity, alignment: .center)
                .allowsHitTesting(false)

            Circle()
                .fill(TitheDark.confirmKnob)
                .frame(width: Metrics.knobSize, height: Metrics.knobSize)
                // R2 (staged 2026-09-21, unlanded): the control is drag-only and drew nothing
                // that said so. The same arrow, at the same size, `TitheSlideToCommit`'s knob
                // carries; inked with the light statement ink this file sets on dark grounds.
                // Decorative: the element ignores its children for VoiceOver (below).
                .overlay(
                    Image(systemName: "arrow.right")
                        .font(.system(size: Metrics.knobGlyphSize, weight: .regular))
                        .foregroundStyle(TitheColors.statementInk)
                )
                .padding(.leading, Metrics.knobInset)
                .offset(x: offsetX)
        }
        .frame(width: Metrics.width, height: Metrics.height)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    offsetX = min(Metrics.travel, max(0, value.translation.width))
                }
                .onEnded { value in
                    // R2b (staged 2026-09-21, unlanded): a touch that never travelled is a tap. A
                    // tap on a control that looks like a button used to answer with nothing, which
                    // reads as broken on the one screen where money is decided. It now shows the
                    // gesture and confirms NOTHING: the nudge stays far short of completion.
                    if Metrics.isTap(translation: value.translation) {
                        teachTheDrag()
                        return
                    }
                    let completed = offsetX > Metrics.travel - Metrics.completionSlack
                    withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.snapBackDuration), reduceMotion: reduceMotion)) {
                        offsetX = 0
                    }
                    if completed { onCompleted() }
                }
        )
        // H-1 (whole-branch review, 2026-09-07) — same defect and same fix as
        // `TitheSlideToCommit` above: drag-only, so `shieldConfirm`'s knob was
        // inert under VoiceOver.
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(label)
        .accessibilityHint(TitheConfirmAccessibility.holdHint)
        .accessibilityValue(TitheConfirmAccessibility.progressValue(for: Double(offsetX) / Double(Metrics.travel)) ?? "")
        .accessibilityAction { confirmFromAssistiveAction() }
        .accessibilityAction(named: Text(TitheConfirmAccessibility.confirmActionName)) { confirmFromAssistiveAction() }
    }

    /// The assistive activation path (H-1).
    private func confirmFromAssistiveAction() {
        offsetX = 0
        onCompleted()
    }

    /// R2b: the answer to a tap. A light haptic, and the knob eases a short way along its track
    /// and back: ease only, no spring, the control's own snap-back timing. Under Reduce Motion the
    /// haptic alone. Never calls `onCompleted`.
    private func teachTheDrag() {
        TitheHaptics.tap()
        guard !reduceMotion else { offsetX = 0; return }
        withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.teachOutDuration), reduceMotion: reduceMotion)) {
            offsetX = Metrics.teachNudge
        } completion: {
            withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.snapBackDuration), reduceMotion: reduceMotion)) {
                offsetX = 0
            }
        }
    }

    enum Metrics {
        static let width: CGFloat = 300
        static let height: CGFloat = 56
        static let knobSize: CGFloat = 46
        /// R2b: how far a tap carries the knob, how fast, and what counts as a tap.
        static let teachNudge: CGFloat = 18
        static let teachOutDuration: Double = 0.16
        static let tapSlop: CGFloat = 4

        static func isTap(translation: CGSize) -> Bool {
            abs(translation.width) < tapSlop && abs(translation.height) < tapSlop
        }

        static let knobInset: CGFloat = 5
        /// R2 (staged 2026-09-21): `TitheSlideToCommit.Metrics.knobGlyphSize`'s value, same name.
        static let knobGlyphSize: CGFloat = 19
        /// `Tithe Shield.dc.html`'s own `SLIDE_MAX`, and the `1 - x/120` label
        /// fade the spec names.
        static let travel: CGFloat = 120
        static let completionSlack: CGFloat = 18
        static let snapBackDuration: Double = 0.26

        static func labelOpacity(forOffset offset: CGFloat) -> Double {
            max(0, 1 - Double(offset) / Double(travel))
        }
    }
}

#Preview("Radial ground + dial") {
    ZStack {
        TitheRadialGround().ignoresSafeArea()
        TitheShieldDial {
            VStack(spacing: 8) {
                Text("1:12")
                    .font(TitheTypography.recordFigure)
                    .foregroundStyle(TitheColors.statementInk)
                    .titheLineBox(.recordFigure)
                Text("left to reclaim")
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheColors.statementInk.opacity(0.72))
                    .titheLineBox(.bodySmall)
            }
        }
    }
}

#Preview("Slide to commit") {
    VStack(spacing: 20) {
        TitheSlideToCommit()
        TitheKnobConfirm(label: "Take My Tithe")
    }
    .padding(32)
    .background(TitheDark.sessionFrame)
}
