import SwiftUI

// MARK: - Screen 9 — Amount
// Conditional: shown if savings or charity selected.
// Slider $1-$100, default $10, haptic tick at $5 intervals.
// Register-holding copy replaces utility framing.

struct Screen9_Amount: View {
    @EnvironmentObject var state: OnboardingState

    @State private var sliderValue: Double = 10
    @State private var contentVisible = false
    @State private var lastTickValue: Int = 10

    var body: some View {
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer().frame(height: 120)

                // Headline
                Text("Make it count.")
                    .font(TitheTypography.headlineMedium)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)

                Spacer().frame(height: 16)

                // Subtext (em-dash-free per brand rules)
                Text("The amount that would sting to lose.\nNot so much it breaks you.\nEnough that it matters.")
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.cream.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)

                Spacer().frame(height: 48)

                // Amount display
                Text("$\(Int(sliderValue))")
                    .font(TitheTypography.displaySmall)
                    .foregroundColor(TitheColors.cream)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.15), value: Int(sliderValue))

                Spacer().frame(height: 32)

                // Slider
                VStack(spacing: 12) {
                    Slider(value: $sliderValue, in: 1...100, step: 1)
                        .tint(TitheColors.chartreuse)
                        .padding(.horizontal, 40)
                        .onChange(of: sliderValue) { _, newValue in
                            let rounded = Int(newValue)
                            // Haptic at $5 intervals
                            if rounded % 5 == 0 && rounded != lastTickValue {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                lastTickValue = rounded
                            }
                        }

                    // Range labels
                    HStack {
                        Text("$1")
                            .font(TitheTypography.labelXSmall)
                            .foregroundColor(TitheColors.cream.opacity(0.4))
                        Spacer()
                        Text("$100")
                            .font(TitheTypography.labelXSmall)
                            .foregroundColor(TitheColors.cream.opacity(0.4))
                    }
                    .padding(.horizontal, 44)
                }

                Spacer().frame(height: 16)

                // Changeable note
                Text("Changeable in Settings")
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.cream.opacity(0.35))

                Spacer()

                TitheContinueButton(title: "Continue") {
                    state.titheAmount = sliderValue
                    state.advance()
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
            }
            .opacity(contentVisible ? 1 : 0)
        }
        .onAppear {
            sliderValue = state.titheAmount
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                contentVisible = true
            }
        }
    }
}

#Preview {
    Screen9_Amount()
        .environmentObject(OnboardingState())
}
