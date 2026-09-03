import SwiftUI

// MARK: - TitheDecisionScreen
//
// Redesign primitive #8 (`_claude_code/03-PRIMITIVES.md` §8). The
// centered-thirds grammar used by every commit / exit / consequence screen.
// Upper third figure + label, one centered sentence at `.soft` (never two),
// cells, then CTAs bottom-anchored with 12pt between primary and secondary.
// Nothing else on the screen.
struct TitheDecisionScreen: View {

    struct PrimaryConfig {
        let title: String
        let style: TithePillButton.Style
        var enabled: Bool

        init(_ title: String, _ style: TithePillButton.Style, enabled: Bool = true) {
            self.title = title
            self.style = style
            self.enabled = enabled
        }
    }

    /// A pill (any style) or a hold-to-confirm gesture for the secondary CTA.
    enum Secondary {
        case pill(PrimaryConfig)
        /// `secondary: .hold("Hold to step away")` — the enum case IS the
        /// factory; no separate static member needed for that call-site shape.
        case hold(String)
    }

    let figure: String
    let label: String
    var figureVariant: TitheHeroFigure.Variant = .figure
    let sentence: String
    var cells: [TitheFactCell.Config] = []
    let primary: PrimaryConfig
    var secondary: Secondary?
    var primaryAction: () -> Void = {}
    var secondaryAction: () -> Void = {}

    var body: some View {
        TitheGroundScreen(ground: .dark, contentTop: .centered) {
            VStack(spacing: TitheSpacing.xxxl) {
                TitheHeroFigure(figure, label: label, variant: figureVariant)

                Text(sentence)
                    .font(TitheTypography.subLarge)
                    .tracking(TitheTypography.RedesignTracking.subLarge)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                    .titheLineBox(.subLarge)

                if !cells.isEmpty {
                    VStack(spacing: TitheFactCell.Metrics.gap) {
                        ForEach(Array(cells.enumerated()), id: \.offset) { _, cellConfig in
                            TitheFactCell(cellConfig)
                        }
                    }
                }

                Spacer(minLength: 0)

                ctaStack
            }
        }
    }

    @ViewBuilder
    private var ctaStack: some View {
        VStack(spacing: Metrics.ctaGap) {
            TithePillButton(primary.title, style: primary.style, enabled: primary.enabled, action: primaryAction)
            if let secondary {
                switch secondary {
                case .pill(let config):
                    TithePillButton(config.title, style: config.style, enabled: config.enabled, action: secondaryAction)
                case .hold(let title):
                    TitheHoldButton(title, onComplete: secondaryAction)
                }
            }
        }
    }

    // MARK: - Metrics
    enum Metrics {
        /// "12pt between primary and secondary."
        static let ctaGap: CGFloat = 12
    }
}

#Preview("Dark") {
    TitheDecisionScreen(
        figure: "2h 7m",
        label: "STILL YOURS",
        sentence: "You can keep the time you have left.",
        cells: [.init("Amount", "$25"), .init("Into", "Future")],
        primary: .init("Keep going", .primary),
        secondary: .hold("Hold to step away")
    )
}
