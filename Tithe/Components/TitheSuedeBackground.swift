import SwiftUI

// MARK: - TitheSuedeBackground
//
// The "suede" textured ground from the 2026-06 design reference — a solid blue
// ground under four atmosphere layers (cloud mottle, nap grain, directional
// sheen, vignette). The web canvas built these from live SVG turbulence; here
// the two noise layers are pre-rendered seamless tiles in the asset catalog
// (SuedeCloud 760pt, SuedeGrain 220pt) so the cost is two tiled image draws,
// not per-frame generation.
//
// Accessibility: when Reduce Transparency is on, the texture collapses to the
// flat ground color — the atmosphere is decorative, never load-bearing.
//
// Spec: .planning/audit-intake/DESIGN-REFERENCE-SPEC.md §A3.
struct TitheSuedeBackground: View {
    /// Ground color. Acts 1–2 use `TitheColors.suedePowder`; Act 3 shifts to
    /// `TitheColors.suedeWash`.
    var ground: Color = TitheColors.suedePowder

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        ZStack {
            ground

            if !reduceTransparency {
                // Cloud mottle — large, soft tonal variation.
                Image("SuedeCloud")
                    .resizable(resizingMode: .tile)
                    .blendMode(.softLight)
                    .opacity(0.94)

                // Nap grain — fine suede texture.
                Image("SuedeGrain")
                    .resizable(resizingMode: .tile)
                    .blendMode(.softLight)
                    .opacity(0.44)

                // Directional sheen — light falls from the upper left.
                LinearGradient(
                    stops: [
                        .init(color: Color.white.opacity(0.6), location: 0),
                        .init(color: Color.white.opacity(0), location: 0.44),
                        .init(color: TitheColors.suedeSheenShadow.opacity(0.32), location: 1),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .blendMode(.softLight)
                .opacity(0.8)

                // Vignette — grounds the lower edge.
                RadialGradient(
                    stops: [
                        .init(color: Color.clear, location: 0.54),
                        .init(color: TitheColors.suedeVignette.opacity(0.55), location: 1),
                    ],
                    center: UnitPoint(x: 0.5, y: 0.06),
                    startRadius: 0,
                    endRadius: 900
                )
                .blendMode(.multiply)
                .opacity(0.58)
            }
        }
        .compositingGroup()
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

// MARK: - SuedePressStyle
//
// The design's CTA pressed state (audit D4): fill darkened ~12%, scale .985,
// settled inset shadow. The darken is an overlay clipped to the button shape
// (which is why the corner radius is a parameter).
struct SuedePressStyle: ButtonStyle {
    var cornerRadius: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.black.opacity(configuration.isPressed ? 0.12 : 0))
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(TitheAnimation.quick, value: configuration.isPressed)
    }
}

// MARK: - TitheSuedeCTA
//
// The suede-system CTA. Two geometry generations (design §A4): `rect` for Act 1
// and photo screens (h58 r14), `pill` for everything from the list screens on
// (minH54 r27). Kinds map to the design's fill/label pairs. Label renders
// tracked uppercase per the spec.
struct TitheSuedeCTA: View {
    enum Shape { case rect, pill }
    enum Kind {
        case cream    // low-stakes forward motion
        case denim    // list-screen Continue
        case red      // consequence-adjacent moments
        case bone     // the stake screen
        case espresso // Welcome

        var fill: Color {
            switch self {
            case .cream: return TitheColors.cream
            case .denim: return TitheColors.denim
            case .red: return TitheColors.rouge
            case .bone: return TitheColors.suedeBone
            case .espresso: return TitheColors.espressoDeep
            }
        }
        var label: Color {
            switch self {
            case .cream, .bone: return TitheColors.espressoDeep
            case .denim, .red, .espresso: return TitheColors.suedeBone
            }
        }
    }

    let title: String
    var kind: Kind = .denim
    var shape: Shape = .pill
    var isEnabled: Bool = true
    /// Shows a spinner in place of the label and disables the button — for
    /// async CTAs (Plaid link, purchase). Exists so screens never hand-roll
    /// a loading CTA (the hand-rolls drifted and dropped the action haptic).
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button {
            TitheHaptics.action()
            action()
        } label: {
            ZStack {
                Text(title)
                    .font(TitheTypography.suedeCTA)
                    .tracking(2.3)
                    .textCase(.uppercase)
                    .foregroundColor(isEnabled ? kind.label : TitheColors.espressoDeep.opacity(0.34))
                    .opacity(isLoading ? 0 : 1)

                if isLoading {
                    ProgressView()
                        .tint(kind.label)
                }
            }
            .frame(maxWidth: .infinity)
            // minHeight (not fixed height) so large Dynamic Type never clips.
            .frame(minHeight: shape == .rect ? 58 : 54)
            .background(isEnabled ? kind.fill : TitheColors.suedeFace.opacity(0.34))
            .cornerRadius(shape == .rect ? TitheRadius.ctaRect : TitheRadius.ctaPill)
            .shadow(
                color: isEnabled ? TitheColors.espressoDeep.opacity(0.14) : .clear,
                radius: 2, x: 0, y: 1
            )
        }
        .buttonStyle(SuedePressStyle(cornerRadius: shape == .rect ? TitheRadius.ctaRect : TitheRadius.ctaPill))
        .disabled(!isEnabled || isLoading)
    }
}

// MARK: - TithePhotoBackdrop
//
// Full-bleed photo ground for the photo screens (Problem, tagline, Sign-in):
// base color under a fill-cropped image and a flat scrim; screens layer their
// own gradient scrims on top (each differs per the design).
// PHOTOGRAPHY IS PLACEHOLDER (the designer's atmospheric stand-ins) — real
// licensed photos swap in by replacing the imageset only (flag F6).
struct TithePhotoBackdrop: View {
    let photo: String
    var base: Color = TitheColors.nightBase
    var flatScrim: Double = 0.45

    var body: some View {
        ZStack {
            base
            GeometryReader { geo in
                Image(photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            }
            base.opacity(flatScrim)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

// MARK: - TitheGlassCTA
//
// The photo-screen CTA: frosted glass rect (design §A4 glass kind) — material
// blur + faint bone fill + hairline border, tracked uppercase bone label.
struct TitheGlassCTA: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button {
            TitheHaptics.action()
            action()
        } label: {
            Text(title)
                .font(TitheTypography.suedeCTA)
                .tracking(2.3)
                .textCase(.uppercase)
                .foregroundColor(TitheColors.suedeBone)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 58)
                .background(
                    RoundedRectangle(cornerRadius: TitheRadius.ctaRect)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: TitheRadius.ctaRect)
                                .fill(TitheColors.suedeBone.opacity(0.08))
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: TitheRadius.ctaRect)
                        .strokeBorder(TitheColors.suedeBone.opacity(0.28), lineWidth: 1)
                )
        }
        .buttonStyle(SuedePressStyle(cornerRadius: TitheRadius.ctaRect))
    }
}

// MARK: - Suede header (back + progress) colors
//
// On suede grounds the chrome is ink-on-light: chevron at half ink, slim bar
// with an inkLine track and an espresso fill (design §A4). The onboarding
// container reads these for screens whose `usesSuedeChrome` is true.
enum TitheSuedeChrome {
    static let back = TitheColors.espressoDeep.opacity(0.5)
    /// Documented contrast exception: the empty track reads ~1.6:1 against the
    /// ground (below the 3:1 UI minimum), accepted because the ink FILL — which
    /// carries the actual progress value — passes at ~12:1. Bumped from the
    /// design's 0.14 for visibility.
    static let progressTrack = TitheColors.espressoDeep.opacity(0.22)
    static let progressFill = TitheColors.espressoDeep
}

#Preview("Powder (Acts 1–2)") {
    TitheSuedeBackground(ground: TitheColors.suedePowder)
}

#Preview("Wash (Act 3)") {
    TitheSuedeBackground(ground: TitheColors.suedeWash)
}

#Preview("CTA kinds") {
    ZStack {
        TitheSuedeBackground()
        VStack(spacing: 14) {
            TitheSuedeCTA(title: "Begin", kind: .espresso, shape: .rect) {}
            TitheSuedeCTA(title: "Continue", kind: .denim) {}
            TitheSuedeCTA(title: "Continue", kind: .red) {}
            TitheSuedeCTA(title: "Name them", kind: .cream) {}
            TitheSuedeCTA(title: "Continue", kind: .denim, isEnabled: false) {}
        }
        .padding(.horizontal, 22)
    }
}
