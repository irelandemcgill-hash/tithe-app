import SwiftUI

// MARK: - Screen 6 — Choose Your Path  (v2 "What Do You Value?", suede)
// The method choice. Sets selectedMethod and makes all later copy method-aware.
// Radio option cards per design §B 05 (face cards, icon chip, radio control,
// skye selected state). Selection does NOT auto-advance.
// Ground: suede powder. Copy: LOCKED v2 doc.
//
// Path labels (Future / Fitness / Philanthropy) are DISPLAY-ONLY — persisted
// `TitheMethod` rawValues are unchanged; stored data and money routing are safe.

struct Screen6_Redirect: View {
    @EnvironmentObject var state: OnboardingState

    private struct PathCard {
        let method: TitheMethod
        let title: String
        let description: String
    }

    // Order (founder, 2026-06-10): Fitness → Savings/Future → Philanthropy on
    // every surface that lists the three paths.
    private let cards: [PathCard] = [
        PathCard(
            method: .wellbeing,
            title: "Fitness",
            description: "Your attention protects your health goals. Every distraction becomes a reason to move."
        ),
        PathCard(
            method: .future,
            title: "Future",
            description: "Your attention funds your financial future. Every distraction becomes a deposit."
        ),
        PathCard(
            method: .cause,
            title: "Philanthropy",
            description: "Your attention funds something beyond yourself. Every distraction becomes a contribution."
        ),
    ]

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedePowder)

            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 96)

                // Framing question — carries visual weight (locked title).
                Text("What Do You Value?")
                    .font(TitheTypography.suedeTitle)
                    .tracking(-0.7)
                    .foregroundColor(TitheColors.espressoDeep)

                Text("Everyone's answer is different. Choose the one that feels like yours.")
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
                    .lineSpacing(5)
                    .padding(.top, 9)
                    .fixedSize(horizontal: false, vertical: true)

                // Founder R2: uniform card heights (descriptions wrap unevenly);
                // on selection the chosen icon turns rouge and the other cards
                // recede — visible, but clearly not chosen.
                VStack(spacing: 10) {
                    ForEach(cards, id: \.method) { card in
                        SuedeRadioCard(
                            title: card.title,
                            subtitle: card.description,
                            icon: card.method.iconName,
                            selectedIconColor: TitheColors.rouge,
                            minContentHeight: 64,
                            isSelected: state.selectedMethod == card.method,
                            action: { state.selectedMethod = card.method }
                        )
                        .opacity(
                            state.selectedMethod == nil || state.selectedMethod == card.method
                                ? 1 : 0.45
                        )
                    }
                }
                .animation(TitheAnimation.default, value: state.selectedMethod)
                .padding(.top, 20)

                Spacer(minLength: 12)

                TitheSuedeCTA(
                    title: "Continue",
                    kind: .denim,
                    isEnabled: state.selectedMethod != nil
                ) {
                    state.advance()
                }
                .animation(TitheAnimation.default, value: state.selectedMethod)
                .accessibilityHint(state.selectedMethod == nil ? "Choose a path first" : "Proceeds to the next step")
                .padding(.bottom, 38)
            }
            .padding(.horizontal, 22)
        }
    }

}

#Preview {
    Screen6_Redirect()
        .environmentObject(OnboardingState())
}
