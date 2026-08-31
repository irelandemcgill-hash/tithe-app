import SwiftUI

// MARK: - Screen 06 — The Deal (mockup: espresso commitment cover)
//
// The commitment moment: a dusk-espresso cover (matches 05.5), blue display
// headline, cream terms, blue weighted close, cream-ghost CTA. Lower-anchored.
// Spec: mockup TheDeal (espresso 168°, headline T.blue 40, terms cream@.9 15.5,
// close T.blue Medium 18). Copy: LOCKED v2 doc + R2 tightening.

struct Screen6C_TheDeal: View {
    @EnvironmentObject var state: OnboardingState

    private var terms: [String] {
        switch state.selectedMethod {
        case .future:
            return [
                "First, you make a commitment.",
                "You choose which apps go quiet, for how long, and what stepping away costs you.",
                "That amount moves into the account you'll connect.",
                "If you see it through, nothing moves.",
            ]
        case .wellbeing:
            return [
                "First, you make a commitment.",
                "You choose which apps go quiet, and for how long.",
                "The only way back in is the fitness goals you've set.",
                "Your wearable tracks the progress.",
            ]
        case .cause:
            return [
                "First, you make a commitment.",
                "You choose which apps go quiet, for how long, and what stepping away gives to your cause.",
                "If you see it through, nothing moves.",
            ]
        case .none:
            return [
                "First, you make a commitment.",
                "You choose which apps go quiet and how long they stay that way.",
                "If you see it through, nothing moves.",
            ]
        }
    }

    /// The line that makes each path meaningful — lands with weight, in blue.
    private var close: String {
        switch state.selectedMethod {
        case .future:    return "Either way, you decided."
        // 2026-07-06 founder ruling: "earn your way back" retired with the
        // exchange-rate frame; this also restores the siblings' "Either way,"
        // parallelism (see CopyBank.Redesign.UnlockFlow annotation).
        case .wellbeing: return "Either way, you return to yourself."
        case .cause:     return "Either way, something good happens."
        case .none:      return "Either way, you decided."
        }
    }

    var body: some View {
        ZStack {
            CommitmentCover()

            VStack(alignment: .leading, spacing: 0) {
                PageHeader(surface: .dark, showsWordmark: false, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                Spacer()

                Text(CopyBank.TheDeal.headline.uppercased())
                    .font(.custom(AppFont.blackFace, size: 40))
                    .tracking(-0.8) // −0.02em × 40
                    .foregroundColor(AppColor.blue)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: Space.sm) {
                    ForEach(Array(terms.enumerated()), id: \.offset) { _, line in
                        Text(line)
                            .font(AppFont.body)
                            .foregroundColor(AppColor.cream.opacity(0.9))
                            .lineSpacing(6)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 26)
                .frame(maxWidth: 330, alignment: .leading)
                .accessibilityElement(children: .combine)

                Text(close)
                    .font(AppFont.labelStrong)
                    .foregroundColor(AppColor.blue)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 30)

                Spacer()

                GhostPill(title: "Continue", surface: .dark) { state.advance() }
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
        }
    }
}

#Preview {
    Screen6C_TheDeal()
        .environmentObject(OnboardingState())
}
