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

    /// Extract first name from Firebase displayName.
    /// Falls back gracefully if name is unavailable.
    private var firstName: String? {
        guard let fullName = authService.currentUser?.displayName,
              !fullName.isEmpty else { return nil }
        let first = fullName.components(separatedBy: " ").first ?? fullName
        return first.isEmpty ? nil : first
    }

    private var headlineText: String {
        if let name = firstName {
            return "Your attention has\na home now, \(name)."
        }
        return "Your attention has\na home now."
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
                Text(headlineText)
                    .font(TitheTypography.headlineMedium)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .opacity(headlineVisible ? 1 : 0)

                Spacer().frame(height: 20)

                // Subtext
                Text("Every session starts here.\nEvery redirect goes somewhere worthy.")
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .opacity(subtextVisible ? 1 : 0)

                Spacer()

                // CTA
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    state.completeOnboarding()
                } label: {
                    Text("Lock in")
                        .font(TitheTypography.bodyMedium)
                        .tracking(1.5)
                        .textCase(.uppercase)
                        .foregroundColor(TitheColors.espressoDeep)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(TitheColors.interactive)
                        .cornerRadius(TitheRadius.none)
                }
                .accessibilityLabel("Lock in")
                .accessibilityHint("Completes onboarding and opens the Tithe dashboard")
                .opacity(ctaVisible ? 1 : 0)
                // Lock-in button is the irreversible commitment that finishes
                // onboarding — must not be activatable by VoiceOver before the
                // user has heard the surrounding context.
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
