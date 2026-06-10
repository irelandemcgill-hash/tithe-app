import SwiftUI

// MARK: - Screen 9 — Amount
// Conditional: shown if savings or charity selected.
// Slider $1-$100, default $10, haptic tick at $5 intervals.
// Register-holding copy replaces utility framing.

struct Screen9_Amount: View {
    @EnvironmentObject var state: OnboardingState

    @State private var sliderValue: Double = 10
    @State private var lastTickValue: Int = 10

    var body: some View {
        TitheOnboardingScreen {
            Spacer().frame(height: 120)

            // Headline
            Text("Set your tithe.")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)

            Spacer().frame(height: 16)

            // Body — names the moment of setting the value (v2 copy)
            Text("Your attention has always had a price. This is the first time you're setting the value.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(.horizontal, 32)

            Spacer().frame(height: 48)

            // Amount display
            Text("$\(Int(sliderValue))")
                .font(TitheTypography.displayMedium)
                .foregroundColor(TitheColors.cream)
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(TitheAnimation.quick, value: Int(sliderValue))
                .accessibilityHidden(true)

            Spacer().frame(height: 32)

            // Slider
            VStack(spacing: 12) {
                Slider(value: $sliderValue, in: 1...100, step: 1)
                    .tint(TitheColors.interactive)
                    .padding(.horizontal, 40)
                    .accessibilityLabel("Tithe amount")
                    .accessibilityValue("$\(Int(sliderValue))")
                    .accessibilityHint("Drag to set your redirect amount between 1 and 100 dollars")
                    .onChange(of: sliderValue) { _, newValue in
                        let rounded = Int(newValue)
                        // Haptic at $5 intervals
                        if rounded % 5 == 0 && rounded != lastTickValue {
                            TitheHaptics.tap()
                            lastTickValue = rounded
                        }
                    }

                // Range labels
                HStack {
                    Text("$1")
                        .font(TitheTypography.labelXSmall)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.disabled))
                    Spacer()
                    Text("$100")
                        .font(TitheTypography.labelXSmall)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.disabled))
                }
                .padding(.horizontal, 44)
                .accessibilityHidden(true)
            }

            Spacer().frame(height: 16)

            // Helper — understated (designer: small, grey, italic)
            Text("Enough to sting. Not enough to break you.")
                .font(TitheTypography.captionLarge)
                .italic()
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.muted))
                .multilineTextAlignment(.center)

            Spacer().frame(height: 8)

            // Default note — adjustable before any commitment (v2 copy)
            Text("This is your default. You can adjust it before any commitment.")
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.muted))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()

            TitheContinueButton(title: "Continue") {
                state.titheAmount = sliderValue
                state.advance()
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
        .onAppear {
            sliderValue = state.titheAmount
        }
    }
}

#Preview {
    Screen9_Amount()
        .environmentObject(OnboardingState())
}
