import SwiftUI

// MARK: - Screen 04 — How It Works (v2, suede)
// Primer before the fork: the shape of the deal, no choice yet. Three
// informational cards (design §B 04 — face cards, verb + line, no control).
// Ground: suede powder. Copy: LOCKED v2 doc (retired-terms corrections applied
// and flagged in the reconciliation doc — "step away", "see it through").

struct Screen5B_HowItWorks: View {
    @EnvironmentObject var state: OnboardingState

    private struct HowCard {
        let verb: String
        let line: String
        let icon: String
    }

    // Locked pill copy, split verb / line at the arrow for the card layout.
    // Order (founder, 2026-06-10): Fitness → Savings → Philanthropy on every
    // surface that lists the three paths.
    private let cards: [HowCard] = [
        HowCard(verb: "Move", line: "Your body doesn't negotiate with your feed.", icon: "figure.run"),
        HowCard(verb: "Save", line: "See it through, or fund your future either way.", icon: "building.columns.fill"),
        HowCard(verb: "Give", line: "See it through, or fund something worth leaving for.", icon: "heart.fill"),
    ]

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedePowder)

            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 96)

                Text("Your attention has always had a price. Now you decide what it's worth.")
                    .font(TitheTypography.suedeTitle)
                    .tracking(-0.7)
                    .foregroundColor(TitheColors.espressoDeep)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Set a session. Choose where your attention goes if you step away. Three destinations, all yours.")
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
                    .lineSpacing(5)
                    .padding(.top, 9)
                    .fixedSize(horizontal: false, vertical: true)

                // Informational cards — choices come on the next screen.
                VStack(spacing: 10) {
                    ForEach(cards, id: \.verb) { card in
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: TitheRadius.md)
                                    .fill(TitheColors.skye.opacity(0.34))
                                    .frame(width: 42, height: 42)
                                Image(systemName: card.icon)
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(TitheColors.espressoDeep)
                            }
                            VStack(alignment: .leading, spacing: 5) {
                                Text(card.verb)
                                    .font(TitheTypography.suedeCardTitle)
                                    .foregroundColor(TitheColors.espressoDeep)
                                Text(card.line)
                                    .font(Font.custom("Inter18pt-Regular", size: 13.8, relativeTo: .footnote))
                                    .foregroundColor(TitheColors.ink70)
                                    .lineSpacing(4)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(16)
                        .background(TitheColors.suedeFace.opacity(0.62))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(TitheColors.inkLine, lineWidth: 1.5)
                        )
                        .cornerRadius(16)
                    }
                }
                .padding(.top, 20)
                .accessibilityElement(children: .combine)

                Spacer(minLength: 12)

                TitheSuedeCTA(title: "Continue", kind: .denim) {
                    state.advance()
                }
                .padding(.bottom, 38)
            }
            .padding(.horizontal, 22)
        }
    }
}

#Preview {
    Screen5B_HowItWorks()
        .environmentObject(OnboardingState())
}
