import SwiftUI

// MARK: - Screen 4 — Tagline (Dev Handoff Part 1, §3.1 — tagline over photo)
//
// A photographic cover with the locked tagline in the display voice, lower-left,
// cream over a bottom legibility scrim. Wordmark top (icon continuity through the
// photo sequence). PHOTOGRAPHY IS PLACEHOLDER (IntentPhoto imageset — flag F6).
// Copy: LOCKED v2 doc. Calm opacity reveal; Reduce Motion shows all at once.

struct Screen4_Tagline: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var textShown = false
    @State private var actionShown = false

    var body: some View {
        ZStack {
            // Full-bleed photo over a blueDeep fallback (no suede texture).
            TithePhotoBackdrop(photo: "IntentPhoto", base: AppColor.blueDeep, flatScrim: 0.2)

            // Bottom legibility scrim for the lower-left cream type.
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

                AppText.displayTitle("For those who know what their attention is worth.", color: AppColor.cream)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .minimumScaleFactor(0.8)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .opacity(textShown ? 1 : 0)

                Spacer().frame(height: Space.lg)

                GhostPill(title: "Continue", surface: .dark) {
                    state.advance()
                }
                .opacity(actionShown ? 1 : 0)
                .accessibilityHidden(!actionShown)
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
        }
        .onAppear {
            if reduceMotion { textShown = true; actionShown = true; return }
            withAnimation(.easeInOut(duration: 0.6).delay(0.4)) { textShown = true }
            withAnimation(.easeInOut(duration: 0.5).delay(1.4)) { actionShown = true }
        }
    }
}

#Preview {
    Screen4_Tagline()
        .environmentObject(OnboardingState())
}
