import SwiftUI

// MARK: - Screen 06 — The Deal (v2, suede)
// Method-aware "Here's the deal." rendered as the design's display treatment:
// kicker → terms (Figtree SemiBold 24, first line full ink, rest softened) →
// the close line lands alone with weight at the bottom (design §B 06).
// Ground: suede WASH — the ground shift opens Act 3.
// Copy: LOCKED v2 doc, split at sentence bounds. CTA "Continue" per the doc's
// CTA register (design's "I'm in" was placeholder; resolved 2026-06-10).

struct Screen6C_TheDeal: View {
    @EnvironmentObject var state: OnboardingState

    private var terms: [String] {
        switch state.selectedMethod {
        case .future:
            return [
                "Before you begin, you make a commitment.",
                "You choose which apps go quiet, how long they stay that way, and how much stepping away will cost you.",
                "That amount moves directly into the financial account you've connected.",
                "If you see it through, nothing moves.",
            ]
        case .wellbeing:
            return [
                "Before you begin, you make a commitment.",
                "You choose which apps go quiet and how long they stay that way.",
                "The only way back in is through the fitness goals you've already set for yourself.",
                "Your wearable tracks the progress.",
            ]
        case .cause:
            return [
                "Before you begin, you make a commitment.",
                "You choose which apps go quiet, how long they stay that way, and how much stepping away will give to the cause you've chosen.",
                "If you see it through, nothing moves.",
            ]
        case .none:
            return [
                "Before you begin, you make a commitment.",
                "You choose which apps go quiet and how long they stay that way.",
                "If you see it through, nothing moves.",
            ]
        }
    }

    /// The line that makes each path meaningful — lands with visual weight.
    private var close: String {
        switch state.selectedMethod {
        case .future:    return "Either way, you decided."
        case .wellbeing: return "Tithe holds the line."
        case .cause:     return "Either way, something good happens."
        case .none:      return "Either way, you decided."
        }
    }

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedeWash)

            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 96)

                // Kicker row
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: TitheRadius.md)
                            .fill(TitheColors.skye.opacity(0.34))
                            .frame(width: 44, height: 44)
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 19, weight: .medium))
                            .foregroundColor(TitheColors.rouge)
                    }
                    Text("The deal")
                        .font(TitheTypography.suedeKicker)
                        .tracking(3.2)
                        .textCase(.uppercase)
                        .foregroundColor(TitheColors.ink45)
                }
                .accessibilityElement(children: .combine)

                // Terms — display treatment; first line carries full ink.
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(Array(terms.enumerated()), id: \.offset) { index, line in
                        Text(line)
                            .font(TitheTypography.suedeDealTerms)
                            .tracking(-0.3)
                            .foregroundColor(
                                index == 0
                                    ? TitheColors.espressoDeep
                                    : TitheColors.espressoDeep.opacity(0.78)
                            )
                            .lineSpacing(7)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 24)
                .accessibilityElement(children: .combine)

                Spacer(minLength: 12)

                // The close — alone, weighted.
                Text(close)
                    .font(TitheTypography.suedeDealClose)
                    .tracking(-0.6)
                    .foregroundColor(TitheColors.espressoDeep)
                    .padding(.bottom, 22)

                TitheSuedeCTA(title: "Continue", kind: .red) {
                    state.advance()
                }
                .padding(.bottom, 38)
            }
            .padding(.horizontal, 22)
        }
    }
}

#Preview {
    Screen6C_TheDeal()
        .environmentObject(OnboardingState())
}
