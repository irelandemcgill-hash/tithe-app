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

                VStack(spacing: 10) {
                    ForEach(cards, id: \.method) { card in
                        pathCard(card)
                    }
                }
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

    @ViewBuilder
    private func pathCard(_ card: PathCard) -> some View {
        let isSelected = state.selectedMethod == card.method

        Button {
            TitheHaptics.selection()
            state.selectedMethod = card.method
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11)
                        .fill(TitheColors.skye.opacity(0.34))
                        .frame(width: 40, height: 40)
                    Image(systemName: card.method.iconName)
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(TitheColors.espressoDeep)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(card.title)
                        .font(TitheTypography.suedeCardTitle)
                        .foregroundColor(TitheColors.espressoDeep)
                    Text(card.description)
                        .font(Font.custom("Inter18pt-Regular", size: 13.8, relativeTo: .footnote))
                        .foregroundColor(TitheColors.ink70)
                        .lineSpacing(4)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)

                // Radio indicator (unselected stroke must hit 3:1 — inkControl)
                ZStack {
                    Circle()
                        .strokeBorder(
                            isSelected ? TitheColors.espressoDeep : TitheColors.inkControl,
                            lineWidth: 1.5
                        )
                        .background(Circle().fill(isSelected ? TitheColors.espressoDeep : .clear))
                        .frame(width: 21, height: 21)
                    if isSelected {
                        Circle()
                            .fill(TitheColors.cream)
                            .frame(width: 7, height: 7)
                    }
                }
            }
            .padding(.vertical, 15)
            .padding(.horizontal, 16)
            .background(isSelected ? TitheColors.skye : TitheColors.suedeFace.opacity(0.62))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(
                        isSelected ? TitheColors.espressoDeep.opacity(0.55) : TitheColors.inkLine,
                        lineWidth: 1.5
                    )
            )
            .cornerRadius(16)
            .shadow(
                color: isSelected ? TitheColors.espressoDeep.opacity(0.12) : .clear,
                radius: 3, x: 0, y: 1
            )
        }
        .buttonStyle(.plain)
        .animation(TitheAnimation.default, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Double tap to choose this path")
    }
}

#Preview {
    Screen6_Redirect()
        .environmentObject(OnboardingState())
}
