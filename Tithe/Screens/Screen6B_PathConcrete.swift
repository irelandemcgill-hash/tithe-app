import SwiftUI

// MARK: - Screen 05.5 — Your Path, Made Concrete (mockup: dusk-espresso COVER)
//
// The commitment register: a dusk-espresso cover (matches The Deal), blue display
// headline, cream body, cream-ghost CTA. Method-aware. Lower-anchored composition.
// Spec: mockup AltPath055 (espresso gradient 168°, headline T.blue 32, body cream@.9).
// Copy: LOCKED v2 doc + R2 tightening (kept over the mockup's longer copy).
//
// FLOW NOTE: mockup CTAs ("Connect account" / "Connect Health") assume connection
// happens here; our locked flow connects later, so this advances with "Continue".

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
            CommitmentCover()

            VStack(alignment: .leading, spacing: 0) {
                PageHeader(surface: .dark, showsWordmark: false, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                Spacer()

                Text(headline.uppercased())
                    .font(.custom(AppFont.blackFace, size: 32))
                    .tracking(-0.64) // −0.02em × 32
                    .foregroundColor(AppColor.blue)
                    .lineSpacing(1)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 300, alignment: .leading)
                    .minimumScaleFactor(0.8)

                VStack(alignment: .leading, spacing: Space.sm) {
                    ForEach(bodyLines, id: \.self) { line in
                        Text(line)
                            .font(AppFont.bodyLarge)
                            .foregroundColor(AppColor.cream.opacity(0.9))
                            .lineSpacing(6)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 32)
                .frame(maxWidth: 330, alignment: .leading)
                .accessibilityElement(children: .combine)

                Spacer()

                GhostPill(title: "Continue", surface: .dark) { state.advance() }
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
        }
    }
}

#Preview {
    Screen6B_PathConcrete()
        .environmentObject(OnboardingState())
}
