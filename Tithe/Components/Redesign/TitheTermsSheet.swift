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

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
        // M-1 (whole-branch review, 2026-09-07): this was
        // `.animation(TitheAnimation.standard, value:)`, and
        // `TitheAnimation.standard` is a plain `Animation`, not the
        // reduce-motion-aware helper — so the sheet animated regardless of the
        // setting. This is a `View` EXTENSION, which cannot read the
        // environment directly, hence the modifier below rather than a bare
        // `@Environment` (the shape SwiftUI requires, not ceremony).
        .modifier(TermsSheetPresentationAnimation(value: isPresented.wrappedValue))
    }
}

/// Applies the sheet's presentation animation through
/// `TitheAnimation.motion(_:reduceMotion:)`, which returns `nil` under Reduce
/// Motion — and `.animation(nil, value:)` is SwiftUI's own "do not animate".
private struct TermsSheetPresentationAnimation<Value: Equatable>: ViewModifier {
    let value: Value
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.animation(
            TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion),
            value: value
        )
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
