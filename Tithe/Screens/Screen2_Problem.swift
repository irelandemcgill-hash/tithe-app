import SwiftUI

// MARK: - Screen 2 — Problem (UI 2.0 — 01_Problem, the lone red field)
//
// The one full-bleed campaign-RED gradient in the whole app (never appears in the
// running app). Cream wordmark; a single two-tone indictment in loud Black caps
// (cream → cream72); one ghost CTA. The 2.0 set collapses this to ONE screen
// (the old "205" stat beat is retired). Copy: LOCKED v2 doc.
// Staggered ease-out reveal (AppMotion, fade + subtle rise); Reduce Motion shows all at once.

struct Screen2_Problem: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var line1Visible = false
    @State private var line2Visible = false
    @State private var actionVisible = false

    var body: some View {
        ZStack {
            AppGradient.campaignRed.ignoresSafeArea()

            VStack(spacing: 0) {
                PageHeader(surface: .dark, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                Spacer()

                VStack(alignment: .leading, spacing: Space.sm) {
                    AppText.displaySection("Every app on your phone was designed by someone", color: AppColor.cream)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .appReveal(line1Visible)

                    AppText.displaySection("who knows exactly what your attention is worth.", color: AppColor.cream72)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .appReveal(line2Visible)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)

                Spacer().frame(height: Space.lg)

                GhostPill(title: "Continue", surface: .dark) { state.advance() }
                    .appReveal(actionVisible)
                    .accessibilityHidden(!actionVisible)
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
        }
        .onAppear {
            if reduceMotion {
                line1Visible = true; line2Visible = true; actionVisible = true
                return
            }
            withAnimation(AppMotion.easeOut(0.5).delay(0.35)) { line1Visible = true }
            withAnimation(AppMotion.easeOut(0.5).delay(0.9)) { line2Visible = true }
            withAnimation(AppMotion.easeOut(0.5).delay(1.6)) { actionVisible = true }
        }
    }
}

#Preview {
    Screen2_Problem()
        .environmentObject(OnboardingState())
}
