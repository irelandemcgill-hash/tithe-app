import SwiftUI

// MARK: - Screen 2 — Problem (design 02/02.5 — two tap-gated beats over photo)
// Beat A: the indictment, lower-anchored. Beat B: the stat + the turn.
// Ground: full-bleed photography over nightBase (PLACEHOLDER photo — flag F6;
// swap = replace the ProblemPhoto imageset). Text in blueWash per the design.
// Copy: LOCKED v2 doc — body line 1 split across Beat A; stat 205 + headline/
// sub as numeral + caption on Beat B; body line 2 is the turn.
// Stat source citation still to confirm pre-launch (flag F3).

struct Screen2_Problem: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Beat { case indictment, stat }
    @State private var beat: Beat = .indictment

    // Staggered reveal state (per beat)
    @State private var line1Visible = false
    @State private var line2Visible = false
    @State private var line3Visible = false
    @State private var buttonVisible = false

    var body: some View {
        ZStack {
            TithePhotoBackdrop(photo: "ProblemPhoto", base: TitheColors.nightBase, flatScrim: 0.5)

            // Vertical scrim — darkens foot for text + CTA legibility.
            LinearGradient(
                stops: [
                    .init(color: TitheColors.nightBase.opacity(0.12), location: 0),
                    .init(color: .clear, location: 0.30),
                    .init(color: .clear, location: 0.42),
                    .init(color: TitheColors.nightBase.opacity(0.4), location: 0.74),
                    .init(color: TitheColors.nightBase.opacity(0.62), location: 1),
                ],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            .accessibilityHidden(true)

            VStack(spacing: 0) {
                Spacer().frame(height: 64)

                // Brand mark — icon, skye, centered (canvas instance).
                Image("TitheIcon")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(TitheColors.skye)
                    .frame(height: 24)
                    .accessibilityHidden(true)

                Spacer()

                Group {
                    if beat == .indictment {
                        indictmentBeat
                    } else {
                        statBeat
                    }
                }
                .transition(.opacity)

                Spacer().frame(height: 26)

                TitheGlassCTA(title: "Continue") {
                    if beat == .indictment {
                        withAnimation(TitheAnimation.motion(.easeInOut(duration: 0.65), reduceMotion: reduceMotion)) {
                            beat = .stat
                        }
                        runReveals()
                    } else {
                        state.advance()
                    }
                }
                .opacity(buttonVisible ? 1 : 0)
                // Invisible buttons stay out of the accessibility tree.
                .accessibilityHidden(!buttonVisible)

                Spacer().frame(height: 48)
            }
            .padding(.horizontal, 30)
        }
        .onAppear { runReveals() }
    }

    // MARK: Beat A — the indictment (locked body line 1, split)

    private var indictmentBeat: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Every app on your phone was designed by someone")
                .font(Font.custom("Figtree-SemiBold", size: 33, relativeTo: .title))
                .tracking(-0.7)
                .foregroundColor(TitheColors.suedeWash)
                .lineSpacing(5)
                .opacity(line1Visible ? 1 : 0)
                .offset(y: line1Visible ? 0 : 16)

            Text("who knows exactly what your attention is worth.")
                .font(Font.custom("Figtree-SemiBold", size: 33, relativeTo: .title))
                .tracking(-0.7)
                .foregroundColor(TitheColors.suedeWash.opacity(0.62))
                .lineSpacing(5)
                .opacity(line2Visible ? 1 : 0)
                .offset(y: line2Visible ? 0 : 16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Beat B — the stat + the turn, auto-played (founder R1)
    // No tap between sub-beats: "205 / times a day." → "times you won't get
    // back." → pause → the turn (two lines, no divider) → CTA. One screen,
    // motion carries the rhythm. Reduce Motion shows everything at once.

    private var statBeat: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                Text("205")
                    .font(TitheTypography.suedeStatHero)
                    .tracking(-5.3)
                    .monospacedDigit()
                    .foregroundColor(TitheColors.suedeWash)

                Text("times a day.")
                    .font(Font.custom("Figtree-Bold", size: 23, relativeTo: .title2))
                    .tracking(-0.2)
                    .foregroundColor(TitheColors.suedeWash.opacity(0.5))
                    .padding(.top, 10)
            }
            .opacity(line1Visible ? 1 : 0)
            .offset(y: line1Visible ? 0 : 16)

            Text("times you won't get back.")
                .font(Font.custom("Figtree-Bold", size: 23, relativeTo: .title2))
                .tracking(-0.2)
                .foregroundColor(TitheColors.suedeWash)
                .padding(.top, 4)
                .opacity(line2Visible ? 1 : 0)
                .offset(y: line2Visible ? 0 : 16)

            // The turn — lands after the pause. No divider (founder R1).
            VStack(alignment: .leading, spacing: 8) {
                Text("The world profits from your attention every day.")
                    .foregroundColor(TitheColors.suedeWash.opacity(0.7))
                Text("This is the hour that profits you.")
                    .foregroundColor(TitheColors.suedeWash)
            }
            .font(Font.custom("Figtree-SemiBold", size: 18.5, relativeTo: .body))
            .lineSpacing(7)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 30)
            .opacity(line3Visible ? 1 : 0)
            .offset(y: line3Visible ? 0 : 16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Reveals

    private func runReveals() {
        line1Visible = false
        line2Visible = false
        line3Visible = false
        buttonVisible = false

        if reduceMotion {
            line1Visible = true
            line2Visible = true
            line3Visible = true
            buttonVisible = true
            return
        }
        if beat == .indictment {
            withAnimation(TitheAnimation.suedeEnter(0.9).delay(0.35)) { line1Visible = true }
            withAnimation(TitheAnimation.suedeEnter(0.9).delay(0.9)) { line2Visible = true }
            line3Visible = true // unused on this beat
            withAnimation(TitheAnimation.suedeEnter(0.8).delay(1.7)) { buttonVisible = true }
        } else {
            // The auto-played stat rhythm: stat → echo → PAUSE → the turn.
            withAnimation(TitheAnimation.suedeEnter(0.9).delay(0.35)) { line1Visible = true }
            withAnimation(TitheAnimation.suedeEnter(0.9).delay(1.3)) { line2Visible = true }
            withAnimation(TitheAnimation.suedeEnter(1.0).delay(2.8)) { line3Visible = true }
            withAnimation(TitheAnimation.suedeEnter(0.8).delay(3.6)) { buttonVisible = true }
        }
    }
}

#Preview {
    Screen2_Problem()
        .environmentObject(OnboardingState())
}
