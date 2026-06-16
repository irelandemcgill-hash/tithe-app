import SwiftUI

// MARK: - Screen 1 — Welcome (UI 2.0 — 00_Welcome, pearl hero)
//
// The pearl→graphite metallic ground with the champagne monogram+wordmark lockup
// centered at top; a champagne UPPERCASE headline + sentence-case promise lower-left;
// a ghost (outline) BEGIN on the dark lower third; tracked-caps reassurance below.
// A legibility scrim darkens the lower half so champagne/cream type reads. Copy:
// LOCKED v2 doc. Staggered ease-out reveal (AppMotion); BEGIN uses the 2.0 motion
// press (AppPressStyle). Reduce Motion shows all at once.

struct Screen1_Thesis: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var headlineShown = false
    @State private var bodyShown = false
    @State private var actionShown = false

    var body: some View {
        ZStack {
            AppGradient.pearl.ignoresSafeArea()
            // Legibility scrim — darkens the lower half so champagne/cream type reads.
            LinearGradient(colors: [.clear, AppColor.ink.opacity(0.5)],
                           startPoint: UnitPoint(x: 0.5, y: 0.4), endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Monogram + wordmark lockup, centered at top (antique gold on light silver).
                WordmarkLockup(color: AppColor.gold, height: 72)
                    .frame(maxWidth: .infinity)
                    .padding(.top, Space.top)

                Spacer()

                VStack(alignment: .leading, spacing: Space.lg) {
                    // The fact — loud register, champagne, lower-left. Sized 40 (not the
                    // displayHero 46 token) so Archivo Black holds the mockup's 2-line break.
                    Text("YOUR ATTENTION\nHAS A PRICE.")
                        .font(.custom(AppFont.blackFace, size: 40))
                        .tracking(AppFont.Track.displayHero)
                        .foregroundColor(AppColor.champagne)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .minimumScaleFactor(0.75)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .opacity(headlineShown ? 1 : 0)

                    // The promise — quiet sentence-case counterpoint.
                    Text("For once, you get to set it.")
                        .font(AppFont.bodyLarge)
                        .foregroundColor(AppColor.cream72)
                        .opacity(bodyShown ? 1 : 0)

                    VStack(spacing: Space.sm) {
                        GhostPill(title: "Begin", surface: .dark) { state.advance() }
                            .accessibilityHidden(!actionShown)
                        // Sign-in is deferred — reassure up front (tracked caps).
                        AppText.eyebrow("No account needed yet.", color: AppColor.cream72)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .accessibilityHidden(!actionShown)
                    }
                    .padding(.top, Space.md)
                    .opacity(actionShown ? 1 : 0)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
        }
        .onAppear {
            if reduceMotion {
                headlineShown = true; bodyShown = true; actionShown = true
                return
            }
            // Strong ease-out (AppMotion) — entrances start fast. Dramatic delays
            // kept (Welcome is a rare, first-impression beat where delight is allowed).
            withAnimation(AppMotion.easeOut(0.5).delay(0.2)) { headlineShown = true }
            withAnimation(AppMotion.easeOut(0.5).delay(0.7)) { bodyShown = true }
            withAnimation(AppMotion.easeOut(0.5).delay(1.1)) { actionShown = true }
        }
    }
}

#Preview {
    Screen1_Thesis()
        .environmentObject(OnboardingState())
}
