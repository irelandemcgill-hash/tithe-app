import SwiftUI

// MARK: - Screen 4 — Tagline (design 03 "Intent" — tagline alone over photo)
// The locked tagline stands completely alone — no brand name, no support copy.
// Ground: full-bleed photography over slateBase with a radial scrim
// (PLACEHOLDER photo — flag F6; swap = replace the IntentPhoto imageset).
// Copy: LOCKED v2 doc, split across two beats per the design.

struct Screen4_Tagline: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var leadVisible = false
    @State private var tailVisible = false
    @State private var ctaVisible = false

    var body: some View {
        ZStack {
            TithePhotoBackdrop(photo: "IntentPhoto", base: TitheColors.slateBase, flatScrim: 0.3)

            // Radial scrim — darkens centre for the tagline, lifts at edges.
            RadialGradient(
                stops: [
                    .init(color: TitheColors.slateBase.opacity(0.18), location: 0),
                    .init(color: .clear, location: 0.55),
                    .init(color: TitheColors.slateBase.opacity(0.34), location: 1),
                ],
                center: .center, startRadius: 0, endRadius: 520
            )
            .ignoresSafeArea()
            .accessibilityHidden(true)

            VStack(spacing: 0) {
                Spacer().frame(height: 64)

                // Brand mark — icon continuity through the photo sequence
                // (founder R1: "we lost the icon"). Mirrors Problem's placement.
                Image("TitheIcon")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(TitheColors.bone)
                    .frame(height: 24)
                    .opacity(leadVisible ? 1 : 0)
                    .accessibilityHidden(true)

                Spacer()

                VStack(spacing: 2) {
                    Text("For those who know")
                        .opacity(leadVisible ? 1 : 0)
                    Text("what their attention is worth.")
                        .opacity(tailVisible ? 1 : 0)
                }
                .font(Font.custom("Figtree-Bold", size: 37, relativeTo: .largeTitle))
                .tracking(-0.8)
                .foregroundColor(TitheColors.bone)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 32)
                .accessibilityElement(children: .combine)

                Spacer()

                TitheGlassCTA(title: "Continue") {
                    state.advance()
                }
                .opacity(ctaVisible ? 1 : 0)
                .accessibilityHidden(!ctaVisible)
                .padding(.horizontal, 30)
                .padding(.bottom, 48)
            }
        }
        .onAppear {
            if reduceMotion {
                leadVisible = true
                tailVisible = true
                ctaVisible = true
                return
            }
            withAnimation(TitheAnimation.suedeEnter(0.95).delay(0.5)) { leadVisible = true }
            withAnimation(TitheAnimation.suedeEnter(0.95).delay(1.25)) { tailVisible = true }
            withAnimation(TitheAnimation.suedeEnter(0.8).delay(2.2)) { ctaVisible = true }
        }
    }
}

#Preview {
    Screen4_Tagline()
        .environmentObject(OnboardingState())
}
