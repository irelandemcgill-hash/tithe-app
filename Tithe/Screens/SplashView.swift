import SwiftUI

// MARK: - SplashView (flow board "Tithe Splash", espresso instance)
//
// The in-app splash: mounted from the first frame while the boot gates resolve
// (store load, onboarding read, Keychain auth restore), then handed off with a
// crossfade (a cut under Reduce Motion). Comp: "Tithe Splash.dc.html" on the
// founder's flow board (2026-08-12 intake, register section D).
//
// Divergences from the comp, each deliberate and documented at its site:
//
//  - LOCKUP COLOR — the standalone comp's OWN prop defaults are cream
//    #EDE7D3 mark + white #FFFFFF wordmark (its x-dc instance carries no
//    attributes, so anyone reading "Tithe Splash.dc.html" alone sees
//    cream/white). The blue ships on the authority of the BOARD file,
//    "Tithe Flow.dc.html", whose 01 Splash cell imports the comp as
//    `<dc-import name="Tithe Splash" ... mark-color="#A8C8E6"
//    wordmark-color="#A8C8E6" mode="espresso">` — both tints overridden to
//    baby blue. Reversal to the comp's own defaults is TWO edits
//    (`SplashPalette.markTint` to cream, `SplashPalette.wordmarkTint` to
//    white) if the founder rules the other way.
//
//  - D1 (register) — the comp defines `subheadingLine1/2` copy props ("The
//    world profits from your attention." / "It is time you did too.") but its
//    markup renders NO subheading. Built without one; if the founder rules the
//    subheading in, it mounts below the wordmark in this file's lockup stack.
//
//  - GRAIN — the comp tiles a procedural SVG (feTurbulence fractal noise,
//    180px tile) at two scales: 190px at 0.20 and 70px at 0.08, both
//    mix-blend-mode: overlay. SwiftUI has no live turbulence filter, so the
//    construction is reproduced with the bundled seamless `SuedeGrain` tile
//    (220pt, the app's existing nap-grain noise — TitheSuedeBackground
//    precedent) at the comp's exact two tile sizes, opacities, and blend mode.
//    Same layering, different noise source. Under Reduce Transparency the
//    grain collapses to the flat ground (house precedent).
//
// The mark and wordmark are the app's OFFICIAL SVG assets (`Monogram`
// LOGO-08, `Wordmark` LOGO-03) — never redrawn. Both ship on a 1080x1080
// canvas with the glyph centered, while the comp crops to the glyph bounds
// (mark 504x310 at 104pt wide, wordmark 597x75 at 212pt wide), so
// `CroppedBrandAsset` renders the full canvas scaled to put the GLYPH at the
// comp's width and clips to the glyph's own box. The centered-canvas fact is
// what makes a centered clip exact.

// MARK: - SplashIndicatorRule (the 800ms rule — D2/C7)

/// The comp's progress-indicator behavior as a pure function of elapsed time,
/// extracted so the promise is testable: a fast launch shows NOTHING — the
/// indicator exists only once the wait has outlived 800ms, fills over 2.6s,
/// and leaves once full. Mirrors the comp's DCLogic exactly:
/// `showProgress: e > 800 && pct < 100; pct = clamp((e - 800) / 2600)`.
///
/// `elapsed` is measured FROM SPLASH MOUNT, not from process start: dyld, the
/// Firebase configure, and the synchronous ModelContainer load all run before
/// the first frame and are not counted. That is deliberate and matches the
/// comp (its DCLogic clock starts at componentDidMount): the window being
/// timed is the member-VISIBLE async wait after first paint — the stretch
/// where a stuck screen needs explaining — not total launch cost, which the
/// static launch screen already covers.
///
/// Pinned by SplashViewTests (mutation-verified: dropping the 800ms gate turns
/// the indicator on instantly and fails the fast-launch test by name).
enum SplashIndicatorRule {
    /// Visible wait below which the member sees no indicator at all (D2:
    /// "fast launch shows nothing" — an indicator on a 300ms wait is
    /// decoration).
    static let revealDelay: TimeInterval = 0.8
    /// Time the track takes to fill once revealed (comp: 2600ms).
    static let fillDuration: TimeInterval = 2.6

    struct Verdict: Equatable {
        let showIndicator: Bool
        /// 0...1, clamped. Meaningful only while `showIndicator` is true, but
        /// always clamped so a caller reading it early or late gets sane math.
        let progress: Double
    }

    static func evaluate(elapsed: TimeInterval) -> Verdict {
        let fraction = min(1.0, max(0.0, (elapsed - revealDelay) / fillDuration))
        return Verdict(
            showIndicator: elapsed > revealDelay && fraction < 1.0,
            progress: fraction
        )
    }
}

// MARK: - SplashHandoff (when the splash yields to the root decision)

/// Whether the boot gates have resolved far enough for TitheApp's root `Group`
/// to render its real first surface. Pure, so the gate logic is table-testable
/// away from Firebase and SwiftData:
///  - Gate 0 (`.ephemeral` store) is decided synchronously in `init()` — ready.
///  - Gate 1 (onboarding incomplete) reads UserDefaults synchronously — ready.
///  - Past onboarding, Gate 2's `authService.currentUser` is nil BOTH before
///    the Keychain restore and when genuinely signed out, so the splash must
///    hold until the first auth-state callback has fired or a signed-in member
///    would flash the sign-in screen on every cold launch.
///  - That hold is BOUNDED. Firebase promises the initial callback, but an
///    unbounded wait on it would be the app's only fail-CLOSED gate (house
///    precedent: Gate 3's `hasResolvedEntitlements` fails open). If the
///    restore has not answered within `authRestoreCeiling` of splash mount,
///    `authWaitExpired` releases the gate anyway: the root renders Gate 2's
///    sign-in — exactly what a genuinely signed-out member gets — instead of
///    a splash that can never leave.
enum SplashHandoff {
    /// How long past splash mount the auth-restore wait may hold the gate.
    /// Generous against a real restore (the callback typically answers in
    /// milliseconds); small against a member staring at a stuck logo.
    ///
    /// DERIVED, not a second literal: the ceiling must be at least
    /// `revealDelay + fillDuration` (3.4s) or the indicator is always cut
    /// mid-fill and the rule's leave-when-full branch becomes production-
    /// unreachable — the watchdog fires only after the bar has been allowed
    /// to complete as the comp designs.
    static let authRestoreCeiling: TimeInterval =
        SplashIndicatorRule.revealDelay + SplashIndicatorRule.fillDuration

    static func isReady(
        storeIsEphemeral: Bool,
        onboardingComplete: Bool,
        authRestored: Bool,
        authWaitExpired: Bool
    ) -> Bool {
        if storeIsEphemeral { return true }
        if !onboardingComplete { return true }
        return authRestored || authWaitExpired
    }
}

// MARK: - Palette

/// Splash-only color roles. The splash is ALWAYS espresso (the board instance)
/// regardless of appearance mode, so these are fixed values, not adaptive
/// roles — which is why they come from `TitheColors`' fixed constants rather
/// than `TitheTabsTheme`'s trait-adaptive ones.
private enum SplashPalette {
    /// #1E1515 — the canonical espresso ground (R8 anchor; the comp's espresso
    /// ground is already 1E1515, so no recolor happened here).
    static let ground = TitheColors.espressoDeep

    /// #A8C8E6 baby blue on #1E1515 — 10.2:1, AAA. BOARD value: the flow
    /// board's dc-import sets `mark-color="#A8C8E6"`; the standalone comp's
    /// own default is cream #EDE7D3 (see file header). Reversal point 1 of 2.
    static let markTint = TitheColors.skye

    /// #A8C8E6, same board authority (`wordmark-color="#A8C8E6"`); the
    /// standalone comp's own default is white #FFFFFF. Kept a separate role
    /// from `markTint` because the comp tints the two glyphs independently —
    /// one shared constant made "one-line reversal" a false claim. Reversal
    /// point 2 of 2.
    static let wordmarkTint = TitheColors.skye

    /// The bloom wash: skye at 16%, fading to clear. Decorative atmosphere,
    /// never carries content — no contrast requirement applies.
    static let bloom = TitheColors.skye.opacity(0.16)

    /// The comp's progress cream #EDE7D3 (rgba(237,231,211,...)). Not an
    /// existing token — TitheColors.cream is #FFF6D0 — so it is named here and
    /// nowhere else.
    static let indicatorCream = Color(hex: "EDE7D3")

    /// Track at 16% composites to #3F3733 on the ground, 1.55:1 — below the
    /// 3:1 UI minimum, accepted deliberately: the track is the empty state and
    /// the FILL carries the value (same documented exception as
    /// TitheSuedeChrome.progressTrack).
    static let trackAlpha = 0.16
    /// Fill at 70% composites to #AFA89A on the ground, 7.5:1 — clears 3:1
    /// non-text with room.
    static let fillAlpha = 0.70
}

// MARK: - Metrics

/// Comp geometry, transcribed. The comp canvas is 402x874; everything here is
/// either size-fixed (the lockup) or edge-anchored (the bloom, the track), so
/// nothing needs proportional scaling across devices.
private enum SplashMetrics {
    // Lockup (comp: mark 104pt wide over wordmark 212pt wide, 30pt gap,
    // centered in the full canvas).
    static let markWidth: CGFloat = 104
    static let wordmarkWidth: CGFloat = 212
    static let lockupGap: CGFloat = 30
    /// Comp: wordmark svg carries opacity 0.96.
    static let wordmarkOpacity = 0.96

    // Official SVG asset canvases: both LOGO-08 and LOGO-03 are 1080-square
    // with the glyph centered. Glyph content boxes from the comp's crops.
    static let assetCanvasSide: CGFloat = 1080
    static let markContentSize = CGSize(width: 504, height: 310)
    static let wordmarkContentSize = CGSize(width: 597, height: 75)

    // Entrance (comp: tithe-rise — translateY(14px) + fade, 620ms,
    // cubic-bezier(.2,.7,.3,1)).
    static let riseDistance: CGFloat = 14
    static let riseDuration: TimeInterval = 0.62

    // Progress track (comp: 100x2, radius 2, centered, 56 from screen bottom;
    // fill width transitions 220ms linear; DCLogic ticks every 120ms).
    static let trackWidth: CGFloat = 100
    static let trackHeight: CGFloat = 2
    static let trackBottomInset: CGFloat = 56
    static let fillTransition: TimeInterval = 0.22
    static let tickInterval: TimeInterval = 0.12

    // Grain (comp: one tile drawn at 190px at 0.20 and at 70px at 0.08, both
    // overlay blend). 220 is the SuedeGrain tile's native point size.
    static let grainTileNative: CGFloat = 220
    static let grainCoarse: (tile: CGFloat, opacity: Double) = (190, 0.20)
    static let grainFine: (tile: CGFloat, opacity: Double) = (70, 0.08)

    // Bloom. Comp: a box at left -60, top -120, sized (canvas width + 120) x
    // 560, holding radial-gradient(60% 55% at 50% 45%, skye 16% -> clear). So
    // the ellipse's center sits at screen-x center, y = -120 + 0.45 * 560,
    // with rx = 60% of the box width and ry = 55% of the box height. Rendered
    // here as an exact-size gradient frame (2rx x 2ry, alpha reaching zero AT
    // the frame edge) — sizing the frame to the ellipse instead of the comp's
    // box is what avoids a visible clip seam on the near-black ground.
    static let bloomBoxOverhangX: CGFloat = 60
    static let bloomCenterY: CGFloat = -120 + 0.45 * 560
    static let bloomRadiusXFactor: CGFloat = 0.6
    static let bloomRadiusY: CGFloat = 0.55 * 560
}

// MARK: - View

struct SplashView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    /// When this view instance first existed — the boot clock the indicator
    /// rule reads. State so it survives re-render without restarting.
    @State private var mountedAt = Date()
    @State private var hasRisen = false

    var body: some View {
        ZStack {
            SplashPalette.ground
                .ignoresSafeArea()

            bloom

            if !reduceTransparency {
                grainLayer(SplashMetrics.grainCoarse)
                grainLayer(SplashMetrics.grainFine)
            }

            lockup

            indicator
        }
        // The comp composes on the full 402x874 canvas — the lockup centers on
        // the SCREEN, not the safe area (13pt lower), and the track's 56pt
        // inset is from the physical bottom edge.
        .ignoresSafeArea()
        // The splash is an opaque cover, but the root Group beneath it is
        // MOUNTED (that is the overlay design) — without the modal trait,
        // VoiceOver could swipe into the covered surface while nothing of it
        // is visible.
        .accessibilityAddTraits(.isModal)
        .onAppear {
            guard !reduceMotion else {
                // Comp's prefers-reduced-motion block: no animation, shown.
                hasRisen = true
                return
            }
            withAnimation(
                .timingCurve(0.2, 0.7, 0.3, 1.0, duration: SplashMetrics.riseDuration)
            ) {
                hasRisen = true
            }
        }
    }

    // MARK: Layers

    /// Faint baby-blue radial wash over the top of the ground.
    private var bloom: some View {
        GeometryReader { geo in
            let boxWidth = geo.size.width + 2 * SplashMetrics.bloomBoxOverhangX
            let radiusX = SplashMetrics.bloomRadiusXFactor * boxWidth
            // A circle of point-radius rx squashed to ry — RadialGradient's
            // endRadius is in points, so the fade verifiably reaches zero
            // alpha at the ellipse edge instead of being clipped by a frame
            // (a clipped fade reads as a hard seam on the near-black ground).
            RadialGradient(
                colors: [SplashPalette.bloom, SplashPalette.bloom.opacity(0)],
                center: .center,
                startRadius: 0,
                endRadius: radiusX
            )
            .frame(width: 2 * radiusX, height: 2 * radiusX)
            .scaleEffect(x: 1, y: SplashMetrics.bloomRadiusY / radiusX)
            .position(x: geo.size.width / 2, y: SplashMetrics.bloomCenterY)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// One grain pass: the seamless tile drawn at a comp tile size, overlay
    /// blended (see the GRAIN divergence note up top).
    private func grainLayer(_ pass: (tile: CGFloat, opacity: Double)) -> some View {
        GeometryReader { geo in
            let scale = pass.tile / SplashMetrics.grainTileNative
            // Tile at native size over an oversized frame, then shrink to the
            // comp's tile size. The outer frame's .topLeading alignment pins
            // the oversized child's origin to the screen origin so the scaled
            // result covers the screen exactly (a centered frame would shift
            // the coverage and leave bare edges).
            Image("SuedeGrain")
                .resizable(resizingMode: .tile)
                .frame(width: geo.size.width / scale, height: geo.size.height / scale)
                .scaleEffect(scale, anchor: .topLeading)
                .frame(
                    width: geo.size.width,
                    height: geo.size.height,
                    alignment: .topLeading
                )
                .clipped()
        }
        .opacity(pass.opacity)
        .blendMode(.overlay)
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Mark over wordmark, comp geometry, board-instance tint, rise entrance.
    private var lockup: some View {
        VStack(spacing: SplashMetrics.lockupGap) {
            // Tinted per asset, not on the stack: the comp's mark-color and
            // wordmark-color are independent props (see file header).
            CroppedBrandAsset(
                name: "Monogram",
                contentSize: SplashMetrics.markContentSize,
                targetWidth: SplashMetrics.markWidth
            )
            .foregroundColor(SplashPalette.markTint)
            .accessibilityHidden(true)

            CroppedBrandAsset(
                name: "Wordmark",
                contentSize: SplashMetrics.wordmarkContentSize,
                targetWidth: SplashMetrics.wordmarkWidth
            )
            .foregroundColor(SplashPalette.wordmarkTint)
            .opacity(SplashMetrics.wordmarkOpacity)
            .accessibilityLabel("Tithe")
        }
        .opacity(hasRisen ? 1 : 0)
        .offset(y: hasRisen ? 0 : SplashMetrics.riseDistance)
    }

    /// The 800ms-gated progress track, pinned to the comp's bottom inset.
    /// Ticks on the comp's 120ms cadence; every verdict comes from the pure
    /// rule so the view carries no timing policy of its own.
    private var indicator: some View {
        TimelineView(.periodic(from: mountedAt, by: SplashMetrics.tickInterval)) { context in
            let verdict = SplashIndicatorRule.evaluate(
                elapsed: context.date.timeIntervalSince(mountedAt)
            )
            VStack {
                Spacer()
                if verdict.showIndicator {
                    Capsule()
                        .fill(SplashPalette.indicatorCream.opacity(SplashPalette.trackAlpha))
                        .frame(
                            width: SplashMetrics.trackWidth,
                            height: SplashMetrics.trackHeight
                        )
                        .overlay(alignment: .leading) {
                            Capsule()
                                .fill(SplashPalette.indicatorCream.opacity(SplashPalette.fillAlpha))
                                .frame(width: SplashMetrics.trackWidth * verdict.progress)
                                .animation(
                                    .linear(duration: SplashMetrics.fillTransition),
                                    value: verdict.progress
                                )
                        }
                        // System progressbar semantics (comp: role progressbar,
                        // aria-label "Loading") — VoiceOver reads the label AND
                        // the live percent, localized for free, instead of a
                        // bare static "Loading".
                        .accessibilityRepresentation {
                            ProgressView("Loading", value: verdict.progress)
                        }
                }
            }
            .padding(.bottom, SplashMetrics.trackBottomInset)
        }
        .ignoresSafeArea()
    }
}

// MARK: - CroppedBrandAsset

/// Renders one of the official 1080-square brand SVGs so its CENTERED glyph
/// lands at an exact width, clipped to the glyph's own content box — the comp
/// crops its viewBox to the glyph and this is the equivalent without touching
/// the shipped assets. Template-rendered; tint via `.foregroundColor`.
private struct CroppedBrandAsset: View {
    let name: String
    /// The glyph's bounding box in SVG units (from the comp's viewBox crop).
    let contentSize: CGSize
    /// Rendered width of the glyph itself, in points.
    let targetWidth: CGFloat

    var body: some View {
        let scale = targetWidth / contentSize.width
        let canvas = SplashMetrics.assetCanvasSide * scale
        Image(name)
            .renderingMode(.template)
            .resizable()
            .frame(width: canvas, height: canvas)
            .frame(width: targetWidth, height: contentSize.height * scale)
            .clipped()
    }
}

#Preview {
    SplashView()
}
