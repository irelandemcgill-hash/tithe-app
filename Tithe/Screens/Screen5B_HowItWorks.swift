import SwiftUI

// MARK: - Screen 04 — How It Works (v2, suede)
// Primer before the fork: the shape of the deal, no choice yet.
// Founder feedback R1 (2026-06-11):
//   - heading breaks after the first sentence (explicit two-line composition)
//   - the three rows are EDITORIAL, not cards — the card chrome read as
//     buttons that don't tap; chrome removed (icon chip + text only)
//   - icons rouge; rows stagger in (suedeEnter)
// Ground: suede powder. Copy: LOCKED v2 doc (retired-terms corrections applied).

struct Screen5B_HowItWorks: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var visibleRows = 0

    private struct HowRow {
        let verb: String
        let line: String
        let icon: String
    }

    // Locked pill copy, split verb / line at the arrow for the row layout.
    // Order (founder, 2026-06-10): Fitness → Savings → Philanthropy on every
    // surface that lists the three paths.
    private let rows: [HowRow] = [
        HowRow(verb: "Move", line: "Your body doesn't negotiate with your feed.", icon: "figure.run"),
        HowRow(verb: "Save", line: "See it through, or fund your future either way.", icon: "building.columns.fill"),
        HowRow(verb: "Give", line: "See it through, or fund something worth leaving for.", icon: "heart.fill"),
    ]

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedePowder)

            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 96)

                // Heading — deliberate break after the first sentence (founder R1).
                Text("Your attention has always had a price.\nNow you decide what it's worth.")
                    .font(TitheTypography.suedeTitle)
                    .tracking(-0.7)
                    .foregroundColor(TitheColors.espressoDeep)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Set a session. Choose where your attention goes if you step away. Three destinations, all yours.")
                    .font(TitheTypography.suedeSub)
                    .foregroundColor(TitheColors.ink70)
                    .lineSpacing(5)
                    .padding(.top, 9)
                    .fixedSize(horizontal: false, vertical: true)

                // Editorial rows — informative, deliberately NOT card-like
                // (no face, no border: nothing that affords a tap).
                VStack(alignment: .leading, spacing: 22) {
                    ForEach(Array(rows.enumerated()), id: \.element.verb) { index, row in
                        HStack(alignment: .top, spacing: 14) {
                            Image(systemName: row.icon)
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(TitheColors.rouge)
                                .frame(width: 28, alignment: .center)
                                .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(row.verb)
                                    .font(TitheTypography.suedeCardTitle)
                                    .foregroundColor(TitheColors.espressoDeep)
                                Text(row.line)
                                    .font(TitheTypography.suedeSub)
                                    .foregroundColor(TitheColors.ink70)
                                    .lineSpacing(4)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .opacity(visibleRows > index ? 1 : 0)
                        .offset(y: visibleRows > index ? 0 : 13)
                    }
                }
                .padding(.top, 26)
                .accessibilityElement(children: .combine)

                Spacer(minLength: 12)

                TitheSuedeCTA(title: "Continue", kind: .denim) {
                    state.advance()
                }
                .padding(.bottom, 38)
            }
            .padding(.horizontal, 22)
        }
        .onAppear {
            if reduceMotion {
                visibleRows = rows.count
                return
            }
            for index in 0..<rows.count {
                withAnimation(TitheAnimation.suedeEnter(0.55).delay(0.1 + Double(index) * 0.12)) {
                    visibleRows = index + 1
                }
            }
        }
    }
}

#Preview {
    Screen5B_HowItWorks()
        .environmentObject(OnboardingState())
}
