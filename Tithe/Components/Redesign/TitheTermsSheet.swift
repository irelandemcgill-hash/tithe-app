import SwiftUI

// MARK: - TitheTermsSheet
//
// Redesign primitive #9 (`_claude_code/03-PRIMITIVES.md` §9). Bottom sheet
// over a dimmed context: Tithe icon, one sentence, three fact cells, `Done`.
// Radius 22 top corners, ground `groundTile`, context dimmed to
// `espressoDeep` 0.62. Reachable from any "View terms" affordance.
struct TitheTermsSheet: View {

    let sentence: String
    /// Typically three cells (per the doc's own usage note); not enforced as
    /// an invariant — a cell with no truthful value already renders nothing.
    var cells: [TitheFactCell.Config]
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: Metrics.stackGap) {
            TitheLogo(size: Metrics.iconSize, color: TitheColors.creamInk)
                .opacity(Metrics.iconOpacity)

            Text(sentence)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .multilineTextAlignment(.center)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                .titheLineBox(.subLarge)

            VStack(spacing: 0) {
                ForEach(Array(cells.enumerated()), id: \.offset) { _, cellConfig in
                    TitheFactCell(cellConfig)
                }
            }

            TithePillButton("Done", style: .primary, action: onDone)
        }
        .padding(.horizontal, TitheSpacing.gutter)
        .padding(.top, Metrics.topPadding)
        .padding(.bottom, TitheSpacing.contentBottom)
        .frame(maxWidth: .infinity)
        .background(TitheColors.groundTile)
        .clipShape(
            .rect(
                topLeadingRadius: Metrics.cornerRadius,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: Metrics.cornerRadius
            )
        )
    }

    // MARK: - Metrics
    enum Metrics {
        /// "Radius 22 top corners."
        static let cornerRadius: CGFloat = TitheRadius.cardLarge
        /// "context dimmed to `espressoDeep` 0.62."
        static let dimOpacity: Double = 0.62
        static let stackGap: CGFloat = TitheSpacing.xl
        static let topPadding: CGFloat = TitheSpacing.xxxl
        static let iconSize: CGFloat = 42
        static let iconOpacity: Double = 0.92
    }
}

// MARK: - Presentation helper

extension View {
    /// Presents `TitheTermsSheet` over a dimmed backdrop of this view — the
    /// "dimmed context" `03-PRIMITIVES.md` §9 describes. Reachable from any
    /// "View terms" affordance.
    func titheTermsSheet(
        isPresented: Binding<Bool>,
        sentence: String,
        cells: [TitheFactCell.Config],
        onDone: (() -> Void)? = nil
    ) -> some View {
        overlay {
            if isPresented.wrappedValue {
                ZStack(alignment: .bottom) {
                    TitheColors.espressoDeep
                        .opacity(TitheTermsSheet.Metrics.dimOpacity)
                        .ignoresSafeArea()
                        .onTapGesture { isPresented.wrappedValue = false }

                    TitheTermsSheet(sentence: sentence, cells: cells) {
                        onDone?()
                        isPresented.wrappedValue = false
                    }
                    .ignoresSafeArea(edges: .bottom)
                }
                .transition(.move(edge: .bottom))
            }
        }
        .animation(TitheAnimation.standard, value: isPresented.wrappedValue)
    }
}

#Preview("Dark") {
    TitheGroundScreen(ground: .dark) {
        Text("Screen content")
            .foregroundStyle(TitheColors.creamInk)
    }
    .titheTermsSheet(
        isPresented: .constant(true),
        sentence: "These are the terms of your Tithe.",
        cells: [.init("Amount", "$25"), .init("Into", "Future"), .init("Rate", "5%")]
    )
}
