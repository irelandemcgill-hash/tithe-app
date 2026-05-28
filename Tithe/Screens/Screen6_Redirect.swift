import SwiftUI

// MARK: - Screen 6 — Redirect Destination
// System language introduced. The user chooses where their attention redirects.
// Cards replace pills. Each card carries register-holding copy.
// Selection does NOT auto-advance. User must tap Continue. Intentional friction.
// No icons. Typographic labels only.

struct Screen6_Redirect: View {
    @EnvironmentObject var state: OnboardingState

    private struct RedirectCard {
        let method: TitheMethod
        let title: String
        let subtitle: String
    }

    private let cards: [RedirectCard] = [
        RedirectCard(
            method: .future,
            title: "To your future self.",
            subtitle: "The money you would have spent distracted, redirected to savings."
        ),
        RedirectCard(
            method: .cause,
            title: "To someone who needs it.",
            subtitle: "The cost of your distraction, redirected to a cause you care about."
        ),
        RedirectCard(
            method: .wellbeing,
            title: "To your body.",
            subtitle: "Your focus unlocks when your body earns it."
        ),
    ]

    var body: some View {
        TitheOnboardingScreen {
            Spacer().frame(height: 100)

            // Headline
            Text("Your attention redirects.")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)

            Spacer().frame(height: 12)

            // Subtext
            Text("When focus breaks, your attention goes to\none of three worthy places. Choose where\nyours goes.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Spacer().frame(height: 32)

            // Cards
            VStack(spacing: 16) {
                ForEach(cards, id: \.method) { card in
                    TitheSelectionCard(
                        isSelected: state.selectedMethod == card.method,
                        action: { state.selectedMethod = card.method }
                    ) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(card.title)
                                .font(TitheTypography.ctaMedium)
                                .foregroundColor(TitheColors.cream)

                            Text(card.subtitle)
                                .font(TitheTypography.bodyXSmall)
                                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                                .lineSpacing(3)
                        }
                    }
                }
            }
            .padding(.horizontal, 32)

            Spacer()

            // CTA — disabled until selection
            TitheContinueButton(title: "Continue") {
                state.advance()
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
            .opacity(state.selectedMethod == nil ? 0.3 : 1.0)
            .disabled(state.selectedMethod == nil)
            .animation(.easeInOut(duration: 0.2), value: state.selectedMethod)
            .accessibilityHint(state.selectedMethod == nil ? "Select a redirect path first" : "Proceeds to the next step")
        }
    }
}

#Preview {
    Screen6_Redirect()
        .environmentObject(OnboardingState())
}
