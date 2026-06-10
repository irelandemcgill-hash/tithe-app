import SwiftUI

// MARK: - Screen 1 — Thesis
// Philosophy beat one. Worldview declared.
// Skye blue background — the brand's signature first impression.
// Monogram mark centered at ~40% from top.
// Slow fade-in: mark → headline → subtext → CTA.
// No progress bar. No back button. CTA: "Begin" (ceremonial, used only here).

struct Screen1_Thesis: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var markVisible = false
    @State private var headlineVisible = false
    @State private var subtextVisible = false
    @State private var ctaVisible = false

    var body: some View {
        ZStack {
            TitheColors.skyeMid.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                    .frame(maxHeight: .infinity)

                // Monogram mark (using TitheLogo as placeholder until monogram is designed)
                TitheLogo(size: 40, color: TitheColors.warmWhite)
                    .opacity(markVisible ? 1 : 0)
                    .accessibilityLabel("Tithe")

                Spacer().frame(height: 48)

                // Headline
                Text("Your attention has a price.")
                    .font(TitheTypography.headlineMedium)
                    .foregroundColor(TitheColors.rouge)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .opacity(headlineVisible ? 1 : 0)

                Spacer().frame(height: 20)

                // Subtext
                Text("For once, you get to set it.")
                    .font(TitheTypography.subtitleLarge)
                    .foregroundColor(TitheColors.warmWhite)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .opacity(subtextVisible ? 1 : 0)

                Spacer()
                    .frame(maxHeight: .infinity)

                // Microcopy — sign-in is deferred; reassure up front (v2 copy)
                Text("No account needed yet.")
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.warmWhite.opacity(TitheOpacity.heavy))
                    .opacity(ctaVisible ? 1 : 0)
                    .accessibilityHidden(!ctaVisible)

                Spacer().frame(height: 16)

                // CTA
                TitheContinueButton(title: "Begin") {
                    state.advance()
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(ctaVisible ? 1 : 0)
                // Exclude from the accessibility tree until visually present.
                // Otherwise VoiceOver activates the button during the fade-in
                // delay and the user advances the screen before the content
                // they're meant to read has appeared.
                .accessibilityHidden(!ctaVisible)
            }
        }
        .onAppear {
            // Reduce Motion: skip the 2.6-second staggered reveal and show
            // everything at once. The CTA is otherwise unreachable for users
            // with vestibular sensitivity who cannot sit through the fade
            // chain. Content is identical; only the entrance timing changes.
            if reduceMotion {
                markVisible = true
                headlineVisible = true
                subtextVisible = true
                ctaVisible = true
                return
            }
            withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
                markVisible = true
            }
            withAnimation(.easeOut(duration: 1.0).delay(1.0)) {
                headlineVisible = true
            }
            withAnimation(.easeOut(duration: 0.8).delay(1.8)) {
                subtextVisible = true
            }
            withAnimation(TitheAnimation.entrance.delay(2.6)) {
                ctaVisible = true
            }
        }
    }
}

#Preview {
    Screen1_Thesis()
        .environmentObject(OnboardingState())
}
