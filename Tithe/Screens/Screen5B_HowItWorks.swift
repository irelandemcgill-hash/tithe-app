import SwiftUI

// MARK: - Screen 04 — How It Works (UI 2.0 — 04_How it works)
//
// Primer before the fork: the shape of the deal, no choice yet. Paper (mist)
// ground; a combined display headline + sentence-case subhead; the three paths
// shown as SilverCards (Move / Save / Give), scrollable; pinned solid Continue.
// Order: Fitness → Savings → Philanthropy (locked). Copy: LOCKED v2 doc.
// Calm staggered opacity reveal; Reduce Motion shows all.

struct Screen5B_HowItWorks: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var visibleRows = 0

    private struct HowRow { let verb: String; let line: String }

    private let rows: [HowRow] = [
        HowRow(verb: "Move", line: "Your body doesn't negotiate with your feed."),
        HowRow(verb: "Save", line: "See it through, or fund your future either way."),
        HowRow(verb: "Give", line: "See it through, or fund something worth leaving for."),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColor.mist.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                PageHeader(surface: .light, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                AppText.displayTitle("Your attention has always had a price. Now you decide what it's worth.")
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.lg)

                Text("Choose where your attention goes if you step away. Three destinations, all yours.")
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.md)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: Space.sm) {
                        ForEach(Array(rows.enumerated()), id: \.element.verb) { index, row in
                            SilverCard(name: row.verb, subtitle: row.line, isSelected: false, action: {})
                                .appReveal(visibleRows > index)
                        }
                    }
                    .padding(.top, Space.lg)
                    .padding(.bottom, 116) // clearance for the pinned pill
                }
            }
            .padding(.horizontal, Space.xl)

            // Pinned Continue over a mist fade for legibility.
            SolidPill(title: "Continue") { state.advance() }
                .padding(.horizontal, Space.xl)
                .padding(.bottom, Space.xxl)
                .padding(.top, Space.lg)
                .background(
                    LinearGradient(colors: [AppColor.mist.opacity(0), AppColor.mist],
                                   startPoint: .top, endPoint: .bottom)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                )
        }
        .onAppear {
            if reduceMotion { visibleRows = rows.count; return }
            for index in 0..<rows.count {
                withAnimation(AppMotion.easeOut(0.5).delay(0.15 + Double(index) * AppMotion.staggerStep)) {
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
