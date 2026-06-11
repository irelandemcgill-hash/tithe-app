import SwiftUI

// MARK: - Screen 05.5 — Your Path, Made Concrete (v2, suede)
// Method-aware. Kicker row (icon chip + "YOUR PATH · {LABEL}") → emphatic
// headline → body as one sentence per line (design §B 05.5).
// Ground: suede powder. Copy: LOCKED v2 doc, split per the design's line breaks.
//
// FLOW NOTE: the doc/design CTAs ("Connect account" / "Connect Health") assume
// connection happens here; Tithe's locked flow connects later in dedicated
// compliance screens, so this screen advances with "Continue" (flagged in the
// reconciliation doc for CMO).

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
                "The moment you choose to step away, that amount moves directly into your financial account, whether that's savings, investments, or both.",
                "The apps still get your attention.",
                "But now, so do you.",
            ]
        case .wellbeing:
            return [
                "When you set a Tithe, you're making a commitment to yourself first.",
                "The apps that fuel your excuses go quiet until you hit your goals.",
                "The feed is yours again once you show up for yourself.",
                "Your goals don't compete with your screen time anymore. They come before it.",
            ]
        case .cause:
            return [
                "When you set a Tithe, you decide in advance what your distraction is worth.",
                "The moment you choose to step away, that amount goes directly to a cause you believe in.",
                "Every contribution is real, receipted, and yours to direct.",
            ]
        case .none:
            return ["Your attention goes somewhere worthy the moment you choose to step away."]
        }
    }

    private var icon: String {
        state.selectedMethod?.iconName ?? "building.columns.fill"
    }

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedePowder)

            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 96)

                // Path marker — plain label, no tracked caps, no separator dot
                // (founder R2: the kicker treatment read as synthetic).
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: TitheRadius.md)
                            .fill(TitheColors.skye.opacity(0.34))
                            .frame(width: 44, height: 44)
                        Image(systemName: icon)
                            .font(.system(size: 19, weight: .medium))
                            .foregroundColor(TitheColors.rouge)
                    }
                    Text(pathLabel)
                        .font(Font.custom("Figtree-SemiBold", size: 15, relativeTo: .subheadline))
                        .foregroundColor(TitheColors.ink70)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Your path: \(pathLabel)")

                Text(headline)
                    .font(TitheTypography.suedeTitleEmphatic)
                    .tracking(-0.8)
                    .foregroundColor(TitheColors.espressoDeep)
                    .lineSpacing(2)
                    .padding(.top, 22)
                    .fixedSize(horizontal: false, vertical: true)

                // Body — calmer reading (founder R2: hard to read). Copy is the
                // LOCKED doc verbatim; if it still reads wordy on device, that's
                // a copy-doc revision call (flagged).
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(bodyLines, id: \.self) { line in
                        Text(line)
                            .font(TitheTypography.suedeBody)
                            .foregroundColor(TitheColors.ink70)
                            .lineSpacing(8)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 18)
                .frame(maxWidth: 330, alignment: .leading)
                .accessibilityElement(children: .combine)

                Spacer(minLength: 12)

                TitheSuedeCTA(title: "Continue", kind: .red) {
                    state.advance()
                }
                .padding(.bottom, 38)
            }
            .padding(.horizontal, 22)
        }
    }
}

#Preview {
    Screen6B_PathConcrete()
        .environmentObject(OnboardingState())
}
