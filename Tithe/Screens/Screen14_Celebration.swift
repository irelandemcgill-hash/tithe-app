import SwiftUI

// MARK: - Screen 14 — Celebration
// "Your attention has a home now, [Name]."
// Personalized with first name from Sign in with Apple.
// CTA: "Lock In" — completes onboarding, routes to dashboard.
// No progress bar. No back button on this screen would be odd,
// but the container allows it; the user can go back if needed.

struct Screen14_Celebration: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var authService: AuthService
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var markVisible = false
    @State private var headlineVisible = false
    @State private var subtextVisible = false
    @State private var ctaVisible = false

    /// Method-aware stake summary shown on the Ready screen (spec Screen 11).
    /// Names the concrete consequence the user just configured. The cause /
    /// account label falls back gracefully until the destination is linked.
    private var summaryText: String {
        let amount = Int(state.titheAmount)
        switch state.selectedMethod {
        case .future:
            return "Step away from your commitment: $\(amount) moves to your \(state.destinationType.label)."
        case .cause:
            let cause = state.selectedCharity?.name ?? "the cause you chose"
            return "Step away from your commitment: $\(amount) goes to \(cause)."
        case .wellbeing:
            return "Step away from your commitment: hit your fitness goals to get back in."
        case .none:
            return "Step away from your commitment, and your tithe moves where you chose."
        }
    }

    var body: some View {
        ZStack {
            TitheColors.espressoDeep.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Small mark
                TitheLogo(size: 28, color: TitheColors.cream.opacity(TitheOpacity.half))
                    .opacity(markVisible ? 1 : 0)
                    .accessibilityHidden(true)

                Spacer().frame(height: 48)

                // Headline
                Text("Welcome.")
                    .font(TitheTypography.headlineMedium)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .opacity(headlineVisible ? 1 : 0)

                Spacer().frame(height: 20)

                // Subtext — the promise
                Text("Your attention should always go somewhere worthy. Now it will.")
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .opacity(subtextVisible ? 1 : 0)
                    .padding(.horizontal, 36)

                Spacer().frame(height: 16)

                // Method-aware stake summary (spec Screen 11)
                Text(summaryText)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.interactive)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .opacity(subtextVisible ? 1 : 0)
                    .padding(.horizontal, 32)

                Spacer()

                // Body — final line before the CTA
                Text("Everything is set. Take your Tithe.")
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                    .multilineTextAlignment(.center)
                    .opacity(ctaVisible ? 1 : 0)
                    .accessibilityHidden(!ctaVisible)

                Spacer().frame(height: 16)

                // CTA
                Button {
                    TitheHaptics.action()
                    state.completeOnboarding()
                } label: {
                    Text("Begin")
                        .font(TitheTypography.bodyMedium)
                        .tracking(1.5)
                        .textCase(.uppercase)
                        .foregroundColor(TitheColors.espressoDeep)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(TitheColors.interactive)
                        .cornerRadius(TitheRadius.none)
                }
                .accessibilityLabel("Begin")
                .accessibilityHint("Completes onboarding and opens the Tithe dashboard")
                .opacity(ctaVisible ? 1 : 0)
                // Final commitment that finishes onboarding. Must not be
                // activatable by VoiceOver before the user has heard context.
                .accessibilityHidden(!ctaVisible)
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
            }
        }
        .onAppear {
            if reduceMotion {
                markVisible = true
                headlineVisible = true
                subtextVisible = true
                ctaVisible = true
                return
            }
            // Staggered fade-in sequence
            withAnimation(TitheAnimation.entrance.delay(0.3)) {
                markVisible = true
            }
            withAnimation(TitheAnimation.entrance.delay(0.9)) {
                headlineVisible = true
            }
            withAnimation(TitheAnimation.entrance.delay(1.5)) {
                subtextVisible = true
            }
            withAnimation(TitheAnimation.entrance.delay(2.2)) {
                ctaVisible = true
            }
        }
    }
}

#Preview {
    Screen14_Celebration()
        .environmentObject(OnboardingState())
        .environmentObject(AuthService())
}
