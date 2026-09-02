import SwiftUI

// MARK: - TitheStatementScreen
//
// Redesign primitive #7 (`_claude_code/03-PRIMITIVES.md` §7). Full-bleed
// photograph + bottom-anchored statement. Photography is a named
// asset-catalog slot supplied later by the founder; until an asset with that
// name exists in the catalog, render the placeholder ground per the doc's
// own instruction ("until then render the placeholder ground").
//
// Scrim DIVERGENCE (reported, not resolved): 03-PRIMITIVES §7 describes the
// scrim as a single linear stop, `espressoDeep` 0.0 → 0.72 over the bottom
// 58% of the frame. `screens/00-SHELL.md`'s layer stack (cited by Task 3's
// brief as this primitive's spec for layers) instead gives a three-stop
// gradient over the FULL frame using `scrimBase`:
// `rgba(20,14,12,0.95) 0% / rgba(20,14,12,0.66) 44% / rgba(20,14,12,0.34) 100%`
// (bottom-up). Per the brief's explicit scoping of 00-SHELL as this
// primitive's spec, the three-stop `scrimBase` recipe below is what ships;
// the simpler 03-PRIMITIVES recipe was NOT used. Flagged for founder
// reconciliation.
struct TitheStatementScreen<Content: View>: View {

    enum Scrim {
        case bottomUp
    }

    var photo: String?
    var scrim: Scrim = .bottomUp
    var gutter: TitheGroundScreen<EmptyView>.Gutter = .standard
    @ViewBuilder var content: () -> Content

    init(
        photo: String?,
        scrim: Scrim = .bottomUp,
        gutter: TitheGroundScreen<EmptyView>.Gutter = .standard,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.photo = photo
        self.scrim = scrim
        self.gutter = gutter
        self.content = content
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            photoLayer
            scrimLayer
            GrainLayer(opacity: Metrics.grainOpacity)
                .allowsHitTesting(false)

            VStack(alignment: .leading, spacing: 0) {
                content()
            }
            .padding(.horizontal, TitheGroundScreen<EmptyView>.Metrics.gutterValue(for: gutter))
            .padding(.bottom, TitheSpacing.contentBottom)
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var photoLayer: some View {
        // "402×874 crop; the photo is `.scaledToFill()` and center-cropped
        // unless the screen row names a different anchor." Placeholder ground
        // until the named asset exists in the catalog.
        if let photo, UIImage(named: photo) != nil {
            Image(photo)
                .resizable()
                .scaledToFill()
                .clipped()
        } else {
            TitheColors.ground
        }
    }

    private var scrimLayer: some View {
        LinearGradient(
            stops: Metrics.scrimStops,
            startPoint: .bottom,
            endPoint: .top
        )
    }

    // MARK: - Metrics
    //
    // `static var` (not `let`) throughout — Swift disallows static STORED
    // properties on a type nested inside a generic type
    // (`TitheStatementScreen<Content>`); computed properties have no such
    // restriction.
    enum Metrics {
        static var grainOpacity: Double { 0.055 } // statement screens are dark

        /// `00-SHELL.md` scrim recipe — `scrimBase` rgba(20,14,12,·) at
        /// 0% / 44% / 100%, bottom-up.
        static var scrimStops: [Gradient.Stop] {
            [
                .init(color: TitheColors.scrimBase.opacity(0.95), location: 0.0),
                .init(color: TitheColors.scrimBase.opacity(0.66), location: 0.44),
                .init(color: TitheColors.scrimBase.opacity(0.34), location: 1.0),
            ]
        }
    }
}

#Preview("Placeholder photo") {
    TitheStatementScreen(photo: "OnboardingFork") {
        VStack(alignment: .leading, spacing: 16) {
            Text("Where should it go?")
                .font(TitheTypography.statementHeadline)
                .tracking(TitheTypography.RedesignTracking.statementHeadline)
                .foregroundStyle(TitheColors.statementInk)
            TithePillButton("Continue") {}
        }
    }
}
