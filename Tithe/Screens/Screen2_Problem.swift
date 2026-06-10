import SwiftUI

struct Screen2_Problem: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var line1Visible = false
    @State private var line2Visible = false
    @State private var line3Visible = false
    @State private var line4Visible = false
    @State private var buttonVisible = false

    var body: some View {
        ZStack {
            TitheColors.espressoDeep.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(alignment: .leading, spacing: 24) {
                    // Headline — the count
                    Text("205 times a day.")
                        .font(TitheTypography.headlineLarge)
                        .foregroundColor(TitheColors.cream)
                        .lineSpacing(4)
                        .opacity(line1Visible ? 1 : 0)
                        .offset(y: line1Visible ? 0 : 16)

                    // Subheadline — the echo
                    Text("205 times you won't get back.")
                        .font(TitheTypography.headlineSmall)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.strong))
                        .lineSpacing(4)
                        .opacity(line2Visible ? 1 : 0)
                        .offset(y: line2Visible ? 0 : 16)

                    // Body line 1 — the indictment
                    Text("Every app on your phone was designed by someone who knows exactly what your attention is worth.")
                        .font(TitheTypography.bodyMedium)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                        .lineSpacing(4)
                        .opacity(line3Visible ? 1 : 0)
                        .offset(y: line3Visible ? 0 : 16)
                        .padding(.top, TitheSpacing.sm)

                    // Body line 2 — the turn
                    Text("The world profits from your attention every day. This is the hour that profits you.")
                        .font(TitheTypography.bodyMedium)
                        .foregroundColor(TitheColors.interactive)
                        .lineSpacing(4)
                        .opacity(line4Visible ? 1 : 0)
                        .offset(y: line4Visible ? 0 : 16)
                }
                .padding(.horizontal, 36)
                .accessibilityElement(children: .combine)

                Spacer()

                TitheContinueButton(title: "Continue") {
                    state.advance()
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(buttonVisible ? 1 : 0)
                // VoiceOver excludes invisible buttons — prevents premature
                // advance during the multi-second staggered entrance.
                .accessibilityHidden(!buttonVisible)
            }
        }
        .onAppear {
            // Reduce Motion: skip the 4.2-second staggered reveal entirely.
            // The offset(y:) animation is the vestibular trigger; the delay
            // is just a barrier for users who need to read at their own pace.
            if reduceMotion {
                line1Visible = true
                line2Visible = true
                line3Visible = true
                line4Visible = true
                buttonVisible = true
                return
            }
            withAnimation(.easeOut(duration: 0.9).delay(0.4)) {
                line1Visible = true
            }
            withAnimation(.easeOut(duration: 0.9).delay(1.3)) {
                line2Visible = true
            }
            withAnimation(.easeOut(duration: 0.9).delay(2.4)) {
                line3Visible = true
            }
            withAnimation(.easeOut(duration: 0.9).delay(3.4)) {
                line4Visible = true
            }
            withAnimation(TitheAnimation.entrance.delay(4.4)) {
                buttonVisible = true
            }
        }
    }
}

#Preview {
    Screen2_Problem()
        .environmentObject(OnboardingState())
}
