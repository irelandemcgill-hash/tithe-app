import SwiftUI

// MARK: - Screen 14 — Ready / Celebration (suede terminal beat)
// "Welcome." + method-aware stake summary + "Begin" — the hand-off from
// onboarding into the core loop. Copy: LOCKED v2 doc (Screen 11 "Ready").
// Design: terminal-beat pattern on suede wash; red CTA (the commitment moment).
// Staggered reveal: mark → headline → subtext/summary → CTA. Reduce Motion skips it.

struct Screen14_Celebration: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var authService: AuthService
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var markVisible = false
    @State private var headlineVisible = false
    @State private var subtextVisible = false
    @State private var ctaVisible = false
    @State private var didFireSuccessHaptic = false

    /// Method-aware stake summary (spec Screen 11). Names the concrete
    /// consequence the user just configured; falls back gracefully until the
    /// destination is linked.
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
            TitheSuedeBackground(ground: TitheColors.suedeWash)

            VStack(spacing: 0) {
                Spacer()

                // Small mark — real wordmark, espresso tint.
                Image("TitheLogo")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(TitheColors.espressoDeep)
                    .frame(height: 22)
                    .opacity(markVisible ? 1 : 0)
                    .accessibilityHidden(true)

                Spacer().frame(height: 40)

                // Headline — terminal word.
                Text("Welcome.")
                    .font(TitheTypography.suedeTerminal)
                    .tracking(-1.4)
                    .foregroundColor(TitheColors.espressoDeep)
                    .multilineTextAlignment(.center)
                    .opacity(headlineVisible ? 1 : 0)

                Spacer().frame(height: 18)

                // Subtext — the promise.
                Text("Your attention should always go somewhere worthy. Now it will.")
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .opacity(subtextVisible ? 1 : 0)
                    .frame(maxWidth: 300)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer().frame(height: 16)

                // Method-aware stake summary (spec Screen 11).
                // rougeDark, not rouge — small text on the wash needs the
                // deep variant to clear the 4.5:1 small-text contrast rule.
                Text(summaryText)
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.rougeDark)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .opacity(subtextVisible ? 1 : 0)
                    .frame(maxWidth: 320)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                // Body — final line before the CTA.
                Text("Everything is set. Take your Tithe.")
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
                    .multilineTextAlignment(.center)
                    .opacity(ctaVisible ? 1 : 0)
                    .accessibilityHidden(!ctaVisible)

                Spacer().frame(height: 16)

                TitheSuedeCTA(title: "Begin", kind: .red) {
                    state.completeOnboarding()
                }
                .accessibilityHint("Completes onboarding and opens the Tithe dashboard")
                .opacity(ctaVisible ? 1 : 0)
                // Final commitment that finishes onboarding. Must not be
                // activatable by VoiceOver before the user has heard context.
                .accessibilityHidden(!ctaVisible)
                .padding(.bottom, 38)
            }
            .padding(.horizontal, 22)
        }
        .onAppear {
            // Terminal moment of onboarding — one success haptic, guarded so a
            // re-appearance (e.g. returning from a sheet) never repeats it.
            if !didFireSuccessHaptic {
                didFireSuccessHaptic = true
                TitheHaptics.success()
            }
            if reduceMotion {
                markVisible = true
                headlineVisible = true
                subtextVisible = true
                ctaVisible = true
                return
            }
            // Staggered reveal — the suede entrance curve.
            withAnimation(TitheAnimation.suedeEnter(0.8).delay(0.3)) {
                markVisible = true
            }
            withAnimation(TitheAnimation.suedeEnter(0.9).delay(0.9)) {
                headlineVisible = true
            }
            withAnimation(TitheAnimation.suedeEnter(0.9).delay(1.5)) {
                subtextVisible = true
            }
            withAnimation(TitheAnimation.suedeEnter(0.8).delay(2.2)) {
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
