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
                        .init(color: Color(hex: "141E2D").opacity(0.32), location: 1),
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
                        .init(color: Color(hex: "2C3C52").opacity(0.55), location: 1),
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

#Preview("Powder (Acts 1–2)") {
    TitheSuedeBackground(ground: TitheColors.suedePowder)
}

#Preview("Wash (Act 3)") {
    TitheSuedeBackground(ground: TitheColors.suedeWash)
}
