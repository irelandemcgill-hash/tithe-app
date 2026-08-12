import SwiftUI

// MARK: - Screen 1 — Welcome (UI 2.0 — 00_Welcome, pearl hero)
//
// The pearl→graphite metallic ground with the champagne monogram+wordmark lockup
// centered at top; a champagne UPPERCASE headline + sentence-case promise lower-left;
// a ghost (outline) BEGIN on the dark lower third; tracked-caps reassurance below.
// The ground is the `welcomeBackdrop` imagery slot (founder ruling R9), rendered
// through `EditorialImageView`; its backdrop scrim holds the measured AA floor at
// every height, so the champagne/cream type reads over ANY rotated photograph.
// Copy: LOCKED v2 doc. Staggered ease-out reveal (AppMotion); BEGIN uses the 2.0
// motion press (AppPressStyle). Reduce Motion shows all at once.

struct Screen1_Thesis: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var headlineShown = false
    @State private var bodyShown = false
    @State private var actionShown = false

    var body: some View {
        ZStack {
            // Statement ground (designer boards — statements are dark), now the
            // `welcomeBackdrop` imagery slot (founder ruling R9) rendered through
            // the one sanctioned component: full-bleed fill, focal 0.50/0.40,
            // backdrop scrim whose every stop holds the AA floor — this surface
            // lays copy low AND its lockup high, so no band is exempt. The slot
            // resolves fresh remote -> last cached -> bundled, which makes this
            // the surface a founder console rotation reaches without a release.
            // Before the mount the ground was `AppGradient.slate` (flat
            // #271B1B); the bundled default composites to flat #1E1515, so the
            // ground DARKENED by (9,6,6) — a deliberate R8 alignment, since
            // #271B1B is exactly the unenumerated near-espresso R8's spirit
            // retires (contrast for the cream type only improves). Until real
            // art lands the surface is that solid espresso (see
            // FOUNDER-ASSETS-PENDING.md in the imageset). AuditFlowView still
            // uses AppGradient.slate — the two dark statement screens sit on
            // different espressos until that follow-up lands.
            EditorialImageView(slot: .welcomeBackdrop)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Monogram + wordmark lockup, centered at top (cream on espresso).
                WordmarkLockup(color: AppColor.cream, height: 72)
                    .frame(maxWidth: .infinity)
                    .padding(.top, Space.top)

                Spacer()

                VStack(alignment: .leading, spacing: Space.lg) {
                    // The fact — loud register, champagne, lower-left. Sized 40 (not the
                    // displayHero 46 token) so Archivo Black holds the mockup's 2-line break.
                    Text("YOUR ATTENTION\nHAS A PRICE.")
                        .font(.custom(AppFont.blackFace, size: 40))
                        .tracking(AppFont.Track.displayHero)
                        .foregroundColor(AppColor.cream)      // cream on espresso ground
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .minimumScaleFactor(0.75)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .appReveal(headlineShown)

                    // The promise — quiet sentence-case counterpoint. Vertical
                    // fixedSize so height compression at accessibility sizes
                    // wraps the line instead of truncating it ("For once, you
                    // g…" at AX5 — 2026-07-08 sweep, F5).
                    Text("For once, you get to set it.")
                        .font(AppFont.bodyLarge)
                        .foregroundColor(AppColor.cream72)
                        .fixedSize(horizontal: false, vertical: true)
                        .appReveal(bodyShown)

                    VStack(spacing: Space.sm) {
                        GhostPill(title: "Begin", surface: .dark) { state.advance() }
                            .accessibilityHidden(!actionShown)
                        // Sign-in is deferred — reassure up front (tracked caps).
                        // Same F5 wrap-not-truncate treatment as the promise line.
                        AppText.eyebrow("No account needed yet.", color: AppColor.cream40)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .accessibilityHidden(!actionShown)
                    }
                    .padding(.top, Space.md)
                    .appReveal(actionShown)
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
