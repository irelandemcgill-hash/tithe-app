import SwiftUI

// MARK: - Screen 6 — Redirect Destination
// System language introduced. The user chooses where their attention redirects.
// Cards replace pills. Each card carries register-holding copy.
// Selection does NOT auto-advance. User must tap Continue. Intentional friction.
// No icons. Typographic labels only.

struct Screen6_Redirect: View {
    @EnvironmentObject var state: OnboardingState

    @State private var contentVisible = false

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
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            VStack(spacing: 0) {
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
                    .foregroundColor(TitheColors.cream.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Spacer().frame(height: 32)

                // Cards
                VStack(spacing: 16) {
                    ForEach(cards, id: \.method) { card in
                        redirectCard(card)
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
            }
            .opacity(contentVisible ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                contentVisible = true
            }
        }
    }

    // MARK: - Redirect Card

    private func redirectCard(_ card: RedirectCard) -> some View {
        let isSelected = state.selectedMethod == card.method

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            state.selectedMethod = card.method
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                // Title
                Text(card.title)
                    .font(TitheTypography.ctaMedium)
                    .foregroundColor(TitheColors.cream)

                // Subtitle
                Text(card.subtitle)
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.cream.opacity(0.6))
                    .lineSpacing(3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .background(TitheColors.onboardingDark)
            .overlay(
                RoundedRectangle(cornerRadius: 0)
                    .strokeBorder(
                        isSelected ? TitheColors.chartreuse : TitheColors.cream.opacity(0.15),
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
            .overlay(alignment: .topTrailing) {
                // Chartreuse indicator dot
                if isSelected {
                    Circle()
                        .fill(TitheColors.chartreuse)
                        .frame(width: 8, height: 8)
                        .padding(12)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

#Preview {
    Screen6_Redirect()
        .environmentObject(OnboardingState())
}
