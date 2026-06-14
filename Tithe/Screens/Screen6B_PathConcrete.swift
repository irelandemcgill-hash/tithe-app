import SwiftUI

// MARK: - Screen 05.5 — Your Path, Made Concrete (Dev Handoff system)
//
// Method-aware moment on the mist canvas: eyebrow path label → display title
// headline → body lines (the R2-tightened copy) → ink Continue pill. Type-forward
// (no icon chip). Copy: LOCKED v2 doc + R2 tightening.
//
// FLOW NOTE: the doc/design CTAs ("Connect account" / "Connect Health") assume
// connection happens here; Tithe's locked flow connects later in dedicated
// compliance screens, so this screen advances with "Continue".

struct Screen6B_PathConcrete: View {
    @EnvironmentObject var state: OnboardingState

    private var pathLabel: String {
        switch state.selectedMethod {
        case .future: return "Future"
        case .cause: return "Philanthropy"
        case .wellbeing: return "Fitness"
        case .none: return "Yours"
        }
    }

    private var headline: String {
        switch state.selectedMethod {
        case .future:    return "You've always paid to scroll. Now scrolling pays you."
        case .wellbeing: return "Your goals unlock your feed."
        case .cause:     return "Your attention has always funded someone. Now you choose who."
        case .none:      return "Your attention, made concrete."
        }
    }

    private var bodyLines: [String] {
        switch state.selectedMethod {
        case .future:
            return [
                "Set an amount before each session.",
                "Step away early and that amount moves into your own savings or investments.",
                "The apps still get your attention.",
                "But now, so do you.",
            ]
        case .wellbeing:
            return [
                "A Tithe is a commitment to yourself first.",
                "The apps that fuel your excuses go quiet until you hit your goals.",
                "The feed is yours again once you show up.",
                "Your goals don't compete with your screen time. They come first.",
            ]
        case .cause:
            return [
                "You decide in advance what your distraction is worth.",
                "Step away early and that amount goes to a cause you believe in.",
                "Real, receipted, and yours to redirect.",
            ]
        case .none:
            return ["Your attention goes somewhere worthy the moment you choose to step away."]
        }
    }

    var body: some View {
        ZStack {
            AppColor.mist.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                PageHeader(surface: .light, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                VStack(alignment: .leading, spacing: Space.md) {
                    AppText.eyebrow(pathLabel)
                    AppText.displayTitle(headline)
                        .fixedSize(horizontal: false, vertical: true)
                        .minimumScaleFactor(0.8)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                }
                .padding(.top, Space.lg)

                VStack(alignment: .leading, spacing: Space.sm) {
                    ForEach(bodyLines, id: \.self) { line in
                        Text(line)
                            .font(AppFont.body)
                            .foregroundColor(AppColor.ink62)
                            .lineSpacing(6)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, Space.lg)
                .frame(maxWidth: 330, alignment: .leading)
                .accessibilityElement(children: .combine)

                Spacer(minLength: Space.md)

                SolidPill(title: "Continue") { state.advance() }
                    .padding(.bottom, Space.xxl)
            }
            .padding(.horizontal, Space.xl)
        }
    }
}

#Preview {
    Screen6B_PathConcrete()
        .environmentObject(OnboardingState())
}
