import SwiftUI

// MARK: - Screen 05.5 — Your Path, Made Concrete (v2)
// Method-aware. One of three, matched to the choice at Screen 6 (Choose your path).
// Copy from the v2 Onboarding Copy Handoff.
//
// FLOW NOTE: the v2 doc's 05.5 CTAs were "Connect account" / "Connect Health" (it
// assumed connection happened here). Tithe's locked flow defers connection to its
// dedicated, compliance-correct screens later (Sign in -> KYC + Link for Future;
// HealthKit priming for Fitness), so this screen is voice-only and advances with
// "Continue". (Confirmed via /ui-ux-pro-max placement decisions, 2026-06-09.)

struct Screen6B_PathConcrete: View {
    @EnvironmentObject var state: OnboardingState

    private var headline: String {
        switch state.selectedMethod {
        case .future:    return "You've always paid to scroll. Now scrolling pays you."
        case .wellbeing: return "Your goals unlock your feed."
        case .cause:     return "Your attention has always funded someone. Now you choose who."
        case .none:      return "Your attention, made concrete."
        }
    }

    private var bodyText: String {
        switch state.selectedMethod {
        case .future:
            return "Set an amount before each session. The moment you choose to step away, that amount moves directly into your financial account, whether that's savings, investments, or both. The apps still get your attention. But now, so do you."
        case .wellbeing:
            return "When you set a Tithe, you're making a commitment to yourself first. The apps that fuel your excuses go quiet until you hit your goals. The feed is yours again once you show up for yourself. Your goals don't compete with your screen time anymore. They come before it."
        case .cause:
            return "When you set a Tithe, you decide in advance what your distraction is worth. The moment you choose to step away, that amount goes directly to a cause you believe in. Every contribution is real, receipted, and yours to direct."
        case .none:
            return "Your attention goes somewhere worthy the moment you choose to step away."
        }
    }

    var body: some View {
        TitheOnboardingScreen {
            Spacer()

            Text(headline)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .padding(.horizontal, 32)

            Spacer().frame(height: 24)

            Text(bodyText)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(.horizontal, 32)

            Spacer()

            TitheContinueButton(title: "Continue") {
                state.advance()
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
    }
}

#Preview {
    Screen6B_PathConcrete()
        .environmentObject(OnboardingState())
}
