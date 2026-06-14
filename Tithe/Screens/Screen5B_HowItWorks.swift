import SwiftUI

// MARK: - Screen 04 — How It Works (Dev Handoff system)
//
// Primer before the fork: the shape of the deal, no choice yet. Mist canvas.
// Loud display title + quiet sentence-case counterpoint, then three editorial
// rows (verb in display caps + line in body), hairline-separated — type-forward,
// no decorative icons. Order: Fitness → Savings → Philanthropy (locked).
// Copy: LOCKED v2 doc. Calm staggered opacity reveal; Reduce Motion shows all.

struct Screen5B_HowItWorks: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var visibleRows = 0

    private struct HowRow {
        let verb: String
        let line: String
    }

    private let rows: [HowRow] = [
        HowRow(verb: "Move", line: "Your body doesn't negotiate with your feed."),
        HowRow(verb: "Save", line: "See it through, or fund your future either way."),
        HowRow(verb: "Give", line: "See it through, or fund something worth leaving for."),
    ]

    var body: some View {
        ZStack {
            AppColor.mist.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                PageHeader(surface: .light, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                // Loud fact, then quiet counterpoint (founder R1 break).
                VStack(alignment: .leading, spacing: Space.sm) {
                    AppText.displayTitle("Your attention has always had a price.")
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Now you decide what it's worth.")
                        .font(AppFont.bodyLarge)
                        .foregroundColor(AppColor.ink62)
                }
                .padding(.top, Space.lg)

                Text("Set a session. Choose where your attention goes if you step away. Three destinations, all yours.")
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.md)

                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(rows.enumerated()), id: \.element.verb) { index, row in
                        VStack(alignment: .leading, spacing: 0) {
                            if index != 0 {
                                Rectangle().fill(AppColor.hair).frame(height: 1)
                            }
                            VStack(alignment: .leading, spacing: Space.xxs) {
                                AppText.displaySection(row.verb)
                                Text(row.line)
                                    .font(AppFont.body)
                                    .foregroundColor(AppColor.ink62)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(.vertical, Space.md)
                        }
                        .opacity(visibleRows > index ? 1 : 0)
                    }
                }
                .padding(.top, Space.lg)
                .accessibilityElement(children: .combine)

                Spacer(minLength: Space.md)

                SolidPill(title: "Continue") { state.advance() }
                    .padding(.bottom, Space.xxl)
            }
            .padding(.horizontal, Space.xl)
        }
        .onAppear {
            if reduceMotion { visibleRows = rows.count; return }
            for index in 0..<rows.count {
                withAnimation(.easeInOut(duration: 0.5).delay(0.15 + Double(index) * 0.14)) {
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
