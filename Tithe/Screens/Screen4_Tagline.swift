import SwiftUI

// MARK: - Screen 4 — Tagline / Intent (UI 2.0 — 02_Intent, pearl)
//
// The locked tagline in the display voice, lower-left, champagne over the
// pearl→graphite metallic ground with a bottom legibility scrim. Wordmark top.
// Copy: LOCKED v2 doc. Ease-out reveal (AppMotion, fade + subtle rise); Reduce Motion shows all.

struct Screen4_Tagline: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var textShown = false
    @State private var actionShown = false

    var body: some View {
        ZStack {
            AppGradient.pearl.ignoresSafeArea()

            // Bottom legibility scrim for the lower-left champagne type.
            LinearGradient(
                colors: [.clear, AppColor.ink.opacity(0.55)],
                startPoint: .center, endPoint: .bottom
            )
            .ignoresSafeArea()
            .accessibilityHidden(true)

            VStack(spacing: 0) {
                PageHeader(surface: .dark, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                Spacer()

                AppText.displayTitle("For those who know what their attention is worth.", color: AppColor.champagne)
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
