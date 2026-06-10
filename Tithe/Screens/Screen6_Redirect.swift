import SwiftUI

// MARK: - Screen 6 — Choose Your Path  (v2 "What Do You Value?")
// The method choice. Sets selectedMethod and makes all later copy method-aware.
// Selectable cards; selection does NOT auto-advance (intentional friction).
// Copy from the v2 Onboarding Copy Handoff (Screen 05).
//
// Path labels (Future / Fitness / Philanthropy) are DISPLAY-ONLY — the persisted
// `TitheMethod` rawValues are unchanged, so stored data and money routing are safe.

struct Screen6_Redirect: View {
    @EnvironmentObject var state: OnboardingState

    private struct PathCard {
        let method: TitheMethod
        let title: String
        let description: String
    }

    private let cards: [PathCard] = [
        PathCard(
            method: .future,
            title: "Future",
            description: "Your attention funds your financial future. Every distraction becomes a deposit."
        ),
        PathCard(
            method: .wellbeing,
            title: "Fitness",
            description: "Your attention protects your health goals. Every distraction becomes a reason to move."
        ),
        PathCard(
            method: .cause,
            title: "Philanthropy",
            description: "Your attention funds something beyond yourself. Every distraction becomes a contribution."
        ),
    ]

    var body: some View {
        TitheOnboardingScreen {
            Spacer().frame(height: 100)

            // Framing question — carries visual weight.
            Text("What Do You Value?")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)

            Spacer().frame(height: 12)

            Text("Everyone's answer is different. Choose the one that feels like yours.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 32)

            Spacer().frame(height: 32)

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

                            Text(card.description)
                                .font(TitheTypography.bodyXSmall)
                                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                                .lineSpacing(3)
                        }
                    }
                }
            }
            .padding(.horizontal, 32)

            Spacer()

            TitheContinueButton(title: "Continue") {
                state.advance()
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
            .opacity(state.selectedMethod == nil ? 0.3 : 1.0)
            .disabled(state.selectedMethod == nil)
            .animation(TitheAnimation.default, value: state.selectedMethod)
            .accessibilityHint(state.selectedMethod == nil ? "Choose a path first" : "Proceeds to the next step")
        }
    }
}

#Preview {
    Screen6_Redirect()
        .environmentObject(OnboardingState())
}
