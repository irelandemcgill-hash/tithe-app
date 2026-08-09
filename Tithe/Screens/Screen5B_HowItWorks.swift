import SwiftUI

// MARK: - Screen 04 — How It Works (UI 2.0 — 04_How it works)
//
// Primer before the fork: the shape of the deal, no choice yet. Paper (mist)
// ground; a combined display headline + sentence-case subhead; the three paths
// shown as SilverCards (Save / Move / Give), scrollable; pinned solid Continue.
// Order: Future → Fitness → Philanthropy — founder ruling R3 (2026-08-09), which
// governs EVERY surface. The "(locked)" Fitness-first annotation this comment used
// to carry is stale and loses; the rows now derive their order from
// TitheMethod.allCases. Copy: LOCKED v2 doc.
// Calm staggered opacity reveal; Reduce Motion shows all.

struct Screen5B_HowItWorks: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var visibleRows = 0

    /// Each row IS a path, so it carries the method it stands for — the field is what
    /// lets the order be checked against the ruling instead of against a copy of
    /// itself.
    struct HowRow { let method: TitheMethod; let verb: String; let line: String }

    /// Founder ruling R3 (2026-08-09): Future → Fitness → Philanthropy.
    static let rows: [HowRow] = [
        HowRow(method: .future, verb: "Save", line: "See it through, or fund your future either way."),
        HowRow(method: .wellbeing, verb: "Move", line: "Your body doesn't negotiate with your feed."),
        HowRow(method: .cause, verb: "Give", line: "See it through, or fund something worth leaving for."),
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

                Text("Choose where it goes if you step away. Three destinations, all yours.")
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.md)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: Space.sm) {
                        ForEach(Array(Self.rows.enumerated()), id: \.element.verb) { index, row in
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
            if reduceMotion { visibleRows = Self.rows.count; return }
            for index in 0..<Self.rows.count {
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
