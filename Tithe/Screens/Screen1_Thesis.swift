import SwiftUI

// MARK: - Screen 1 — Welcome (design reference 01, artboard instance)
// First contact, suede retheme: flat wash ground, rouge wordmark + headline,
// warm-charcoal turn line, espresso CTA with bone label.
// Layout/values from the designer's coded canvas (F_Welcome with the artboard
// overrides: bg suedeWash, ink rouge, subInk espressoWarm, btn espressoDeep).
// Copy: LOCKED v2 doc (identical strings on canvas + doc).
// Spec: .planning/audit-intake/DESIGN-REFERENCE-SPEC.md
// Staggered reveal: wordmark → headline → subtext → CTA. Reduce Motion skips it.

struct Screen1_Thesis: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var markVisible = false
    @State private var headlineVisible = false
    @State private var subtextVisible = false
    @State private var ctaVisible = false

    var body: some View {
        ZStack {
            // Welcome is deliberately FLAT (no suede texture) — the held brand
            // instant; texture begins at the list screens.
            TitheColors.suedeWash.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer().frame(height: 74)

                // Wordmark — real brand asset, rouge tint, design h≈37 (23 × 1.6).
                Image("TitheLogo")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(TitheColors.rouge)
                    .frame(height: 37)
                    .opacity(markVisible ? 1 : 0)
                    .accessibilityLabel("Tithe")

                // Hero couplet — the fact, then the lighter promise.
                VStack(spacing: 20) {
                    Text("Your attention has a price.")
                        .font(TitheTypography.suedeHero)
                        .tracking(-1.3)
                        .foregroundColor(TitheColors.rouge)
                        .multilineTextAlignment(.center)
                        .opacity(headlineVisible ? 1 : 0)

                    Text("For once, you get to set it.")
                        .font(Font.custom("Figtree-Medium", size: 19.5, relativeTo: .body))
                        .foregroundColor(TitheColors.espressoWarm)
                        .multilineTextAlignment(.center)
                        .opacity(subtextVisible ? 1 : 0)
                }
                .frame(maxHeight: .infinity)

                // CTA — design generation 1: rect h58 r14, tracked uppercase label.
                // (Extracted into a shared suede CTA component during the full reskin.)
                Button {
                    TitheHaptics.action()
                    state.advance()
                } label: {
                    Text("Begin")
                        .font(TitheTypography.suedeCTA)
                        .tracking(2.3)
                        .textCase(.uppercase)
                        .foregroundColor(TitheColors.bone)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 58)
                        .background(TitheColors.espressoDeep)
                        .cornerRadius(TitheRadius.ctaRect)
                        .shadow(color: TitheColors.espressoDeep.opacity(0.14), radius: 2, x: 0, y: 1)
                }
                .buttonStyle(SuedePressStyle(cornerRadius: TitheRadius.ctaRect))
                .opacity(ctaVisible ? 1 : 0)
                // Exclude from the accessibility tree until visually present —
                // otherwise VoiceOver can advance before the content is heard.
                .accessibilityHidden(!ctaVisible)

                // Micro — sign-in is deferred; reassure up front.
                // WCAG: the design's rouge@50% read 2.14:1; espressoWarm (the
                // subline ink) reads 10.6:1 and keeps the warm register.
                Text("No account needed yet.")
                    .font(TitheTypography.suedeMicro)
                    .foregroundColor(TitheColors.espressoWarm)
                    .multilineTextAlignment(.center)
                    .padding(.top, 10)
                    .opacity(ctaVisible ? 1 : 0)
                    .accessibilityHidden(!ctaVisible)

                Spacer().frame(height: 12)
            }
            .padding(.horizontal, 30)
        }
        .onAppear {
            // Reduce Motion: show everything at once — the CTA must not be
            // gated behind a fade chain for users who can't sit through it.
            if reduceMotion {
                markVisible = true
                headlineVisible = true
                subtextVisible = true
                ctaVisible = true
                return
            }
            withAnimation(TitheAnimation.suedeEnter(1.0).delay(0.3)) {
                markVisible = true
            }
            withAnimation(TitheAnimation.suedeEnter(1.0).delay(1.0)) {
                headlineVisible = true
            }
            withAnimation(TitheAnimation.suedeEnter(0.8).delay(1.8)) {
                subtextVisible = true
            }
            withAnimation(TitheAnimation.suedeEnter(0.8).delay(2.6)) {
                ctaVisible = true
            }
        }
    }
}

#Preview {
    Screen1_Thesis()
        .environmentObject(OnboardingState())
}
