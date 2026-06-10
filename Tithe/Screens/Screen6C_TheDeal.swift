import SwiftUI

// MARK: - Screen 06 — The Deal (v2)
// Method-aware "Here's the deal." The mechanic, made felt, before any ask.
// Copy from the v2 Onboarding Copy Handoff.
//
// COPY FLAG: the Future body says "the financial account you've connected" — in
// Tithe's locked flow the account is connected LATER (Sign in -> KYC + Link), so
// the tense runs ahead of the flow. Kept close to the locked doc; confirm with
// tithe-cmo (e.g. "the financial account you connect").

struct Screen6C_TheDeal: View {
    @EnvironmentObject var state: OnboardingState

    private var bodyText: String {
        switch state.selectedMethod {
        case .future:
            return "Before you begin, you make a commitment. You choose which apps go quiet, how long they stay that way, and how much stepping away will cost you. That amount moves directly into the financial account you've connected. If you see it through, nothing moves. Either way, you decided."
        case .wellbeing:
            return "Before you begin, you make a commitment. You choose which apps go quiet and how long they stay that way. The only way back in is through the fitness goals you've already set for yourself. Your wearable tracks the progress. Tithe holds the line."
        case .cause:
            return "Before you begin, you make a commitment. You choose which apps go quiet, how long they stay that way, and how much stepping away will give to the cause you've chosen. If you see it through, nothing moves. Either way, something good happens."
        case .none:
            return "Before you begin, you make a commitment. You choose which apps go quiet and how long they stay that way. If you see it through, nothing moves. Either way, you decided."
        }
    }

    var body: some View {
        TitheOnboardingScreen {
            Spacer()

            Text("Here's the deal.")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)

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
    Screen6C_TheDeal()
        .environmentObject(OnboardingState())
}
