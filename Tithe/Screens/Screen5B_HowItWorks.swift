import SwiftUI

// MARK: - Screen 04 — How It Works (v2)
// Primer before the fork: the shape of the deal, no choice yet. Three explainer
// pills (non-interactive). Copy from the v2 Onboarding Copy Handoff.
//
// COPY FLAGS (the v2 doc's strings conflict with the v2 doc's own retired-terms
// rules — confirm final wording with tithe-cmo):
//   - Body: doc says "if you leave early"; "leave early" is retired -> using "step away".
//   - Pills: doc says "stay focused"; "focus" is retired -> using "see it through".

struct Screen5B_HowItWorks: View {
    @EnvironmentObject var state: OnboardingState

    private let pills: [String] = [
        "Save \u{2192} see it through, or fund your future either way",
        "Give \u{2192} see it through, or fund something worth leaving for",
        "Move \u{2192} your body doesn't negotiate with your feed",
    ]

    var body: some View {
        TitheOnboardingScreen {
            Spacer().frame(height: 100)

            Text("Your attention has always had a price. Now you decide what it's worth.")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .padding(.horizontal, 32)

            Spacer().frame(height: 16)

            Text("Set a session. Choose where your attention goes if you step away. Three destinations, all yours.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 32)

            Spacer().frame(height: 32)

            // Explainer pills — introduce the three destinations, not selectable.
            VStack(spacing: 12) {
                ForEach(pills, id: \.self) { pill in
                    Text(pill)
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.cream)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, TitheSpacing.lg)
                        .padding(.vertical, TitheSpacing.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: TitheRadius.md)
                                .strokeBorder(TitheColors.cream.opacity(TitheOpacity.light), lineWidth: 1)
                        )
                }
            }
            .padding(.horizontal, 32)
            .accessibilityElement(children: .combine)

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
    Screen5B_HowItWorks()
        .environmentObject(OnboardingState())
}
