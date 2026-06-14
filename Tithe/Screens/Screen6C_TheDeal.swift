import SwiftUI

// MARK: - Screen 06 — The Deal (Dev Handoff system)
//
// Method-aware "Here's the deal." on the mist canvas: display title → terms (the
// R2-tightened copy, first line full ink, rest ink62) → the weighted close lands
// alone in display caps → ink Continue pill. Copy: LOCKED v2 doc + R2 tightening.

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

    /// The line that makes each path meaningful — lands with display weight.
    private var close: String {
        switch state.selectedMethod {
        case .future:    return "Either way, you decided."
        case .wellbeing: return "You earn your way back."
        case .cause:     return "Either way, something good happens."
        case .none:      return "Either way, you decided."
        }
    }

    var body: some View {
        ZStack {
            AppColor.mist.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                PageHeader(surface: .light, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                AppText.displayTitle("Here's the deal.")
                    .padding(.top, Space.lg)

                VStack(alignment: .leading, spacing: Space.sm) {
                    ForEach(Array(terms.enumerated()), id: \.offset) { index, line in
                        Text(line)
                            .font(AppFont.body)
                            .foregroundColor(index == 0 ? AppColor.ink : AppColor.ink62)
                            .lineSpacing(7)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, Space.lg)
                .frame(maxWidth: 330, alignment: .leading)
                .accessibilityElement(children: .combine)

                Spacer(minLength: Space.lg)

                // The close — alone, in display weight.
                AppText.displaySection(close)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, Space.md)

                SolidPill(title: "Continue") { state.advance() }
                    .padding(.bottom, Space.xxl)
            }
            .padding(.horizontal, Space.xl)
        }
    }
}

#Preview {
    Screen6C_TheDeal()
        .environmentObject(OnboardingState())
}
