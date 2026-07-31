import SwiftUI

// MARK: - Screen 4 — Tagline / Intent (UI 2.0 — 02_Intent, pearl)
//
// The tagline in the display voice, lower-left, champagne over the
// pearl→graphite metallic ground with a bottom legibility scrim. Wordmark top.
// Ease-out reveal (AppMotion, fade + subtle rise); Reduce Motion shows all.
//
// COPY DECISION HISTORY (2026-07-27):
//   v1 "For those who know what their attention is worth." — restated
//      Screen2_Problem:62 ("who knows exactly what your attention is worth")
//      almost verbatim; four consecutive screens ran price/worth.
//   v2 "For those who notice their attention slipping." — kept the
//      "For those who…" identity frame (previously ruled REQUIRED), resolved
//      repetition by swapping vocabulary. Shipped mid-morning.
//   v3 (current, founder ruling PM) "With Tithe, you get to set the price."
//      Founder revised: drop the identity frame entirely in favor of naming
//      Tithe directly with the pricing mechanic. Named trade-off: overlaps
//      Screen1's "For once, you get to set it." at the sentence level, but
//      earns Tithe's name onto the screen and simplifies the mechanic.
//
// Collision guard for any future revision: do NOT open with "Your attention
// has…" — Screen 5B opens "Your attention has always had a price…" at zero
// distance.

struct Screen4_Tagline: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var textShown = false
    @State private var actionShown = false

    var body: some View {
        ZStack {
            AppGradient.slate.ignoresSafeArea()  // statement ground: flat deep espresso (designer boards — statements are dark)

            VStack(spacing: 0) {
                PageHeader(surface: .dark, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                Spacer()

                AppText.displayTitle("With Tithe, you get to set the price.", color: AppColor.cream)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .minimumScaleFactor(0.8)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .appReveal(textShown)

                Spacer().frame(height: Space.lg)

                GhostPill(title: "Continue", surface: .dark) {
                    state.advance()
                }
                .appReveal(actionShown)
                .accessibilityHidden(!actionShown)
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
        }
        .onAppear {
            if reduceMotion { textShown = true; actionShown = true; return }
            withAnimation(AppMotion.easeOut(0.6).delay(0.4)) { textShown = true }
            withAnimation(AppMotion.easeOut(0.5).delay(1.4)) { actionShown = true }
        }
    }
}

#Preview {
    Screen4_Tagline()
        .environmentObject(OnboardingState())
}
