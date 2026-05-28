import SwiftUI

// MARK: - Screen 4 — Tagline
// Philosophy beat two. Threshold crossed.
// The locked welcome-screen tagline from the decision log,
// repositioned as its own beat after auth.
// No progress bar. Back button available.

struct Screen4_Tagline: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var headlineVisible = false
    @State private var ctaVisible = false

    var body: some View {
        ZStack {
            TitheColors.espressoDeep.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                Text("For those who know what\ntheir attention is worth.")
                    .font(TitheTypography.headlineMedium)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .opacity(headlineVisible ? 1 : 0)

                Spacer()

                TitheContinueButton(title: "Continue") {
                    state.advance()
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(ctaVisible ? 1 : 0)
                // Hide from VoiceOver during the fade-in delay.
                .accessibilityHidden(!ctaVisible)
            }
        }
        .onAppear {
            if reduceMotion {
                headlineVisible = true
                ctaVisible = true
                return
            }
            withAnimation(.easeOut(duration: 1.0).delay(0.4)) {
                headlineVisible = true
            }
            withAnimation(TitheAnimation.entrance.delay(1.2)) {
                ctaVisible = true
            }
        }
    }
}

#Preview {
    Screen4_Tagline()
        .environmentObject(OnboardingState())
}
