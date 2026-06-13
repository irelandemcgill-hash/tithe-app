import SwiftUI

// MARK: - Screen 2 — Problem (Dev Handoff Part 1, §3.1 — "the lone red field")
//
// The one full-bleed RED campaign field in the whole app (AppColor.red — never
// appears in the running app). Cream wordmark, opacity-fade sentence device.
// Two beats: Beat A the indictment (loud cream caps), Beat B the 205 stat +
// the turn (the quiet sentence-case counterpoint). Copy: LOCKED v2 doc.
// Beat A taps forward; Beat B auto-plays its rhythm. Reduce Motion shows all.

struct Screen2_Problem: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Beat { case indictment, stat }
    @State private var beat: Beat = .indictment

    @State private var line1Visible = false
    @State private var line2Visible = false
    @State private var line3Visible = false
    @State private var actionVisible = false

    var body: some View {
        ZStack {
            AppColor.red.ignoresSafeArea()

            VStack(spacing: 0) {
                PageHeader(surface: .dark, onBack: { state.goBack() })
                    .padding(.top, Space.top)

                Spacer()

                Group {
                    if beat == .indictment { indictmentBeat } else { statBeat }
                }
                .transition(.opacity)

                Spacer().frame(height: Space.lg)

                GhostPill(title: "Continue", surface: .dark) {
                    if beat == .indictment {
                        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.5)) { beat = .stat }
                        runReveals()
                    } else {
                        state.advance()
                    }
                }
                .opacity(actionVisible ? 1 : 0)
                .accessibilityHidden(!actionVisible)
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
        }
        .onAppear { runReveals() }
    }

    // MARK: Beat A — the indictment (loud cream caps, opacity-fade device)

    private var indictmentBeat: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            AppText.displaySection("Every app on your phone was designed by someone", color: AppColor.cream)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(line1Visible ? 1 : 0)

            AppText.displaySection("who knows exactly what your attention is worth.", color: AppColor.cream72)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(line2Visible ? 1 : 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Beat B — the stat + the turn, auto-played

    private var statBeat: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                AppText.displayHero("205", color: AppColor.cream)
                AppText.displaySection("times a day.", color: AppColor.cream72)
                    .padding(.top, Space.xs)
            }
            .opacity(line1Visible ? 1 : 0)

            AppText.displaySection("times you won't get back.", color: AppColor.cream)
                .padding(.top, Space.xxs)
                .opacity(line2Visible ? 1 : 0)

            // The turn — the quiet sentence-case counterpoint to the loud caps.
            VStack(alignment: .leading, spacing: Space.xs) {
                Text("The world profits from your attention every day.")
                    .foregroundColor(AppColor.cream72)
                Text("This is the hour that profits you.")
                    .foregroundColor(AppColor.cream)
            }
            .font(AppFont.bodyLarge)
            .lineSpacing(7)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, Space.lg)
            .opacity(line3Visible ? 1 : 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Reveals

    private func runReveals() {
        line1Visible = false
        line2Visible = false
        line3Visible = false
        actionVisible = false

        if reduceMotion {
            line1Visible = true; line2Visible = true; line3Visible = true; actionVisible = true
            return
        }
        if beat == .indictment {
            withAnimation(.easeInOut(duration: 0.5).delay(0.35)) { line1Visible = true }
            withAnimation(.easeInOut(duration: 0.5).delay(0.9)) { line2Visible = true }
            line3Visible = true // unused on this beat
            withAnimation(.easeInOut(duration: 0.5).delay(1.6)) { actionVisible = true }
        } else {
            // The auto-played stat rhythm: stat → echo → PAUSE → the turn.
            withAnimation(.easeInOut(duration: 0.5).delay(0.35)) { line1Visible = true }
            withAnimation(.easeInOut(duration: 0.5).delay(1.3)) { line2Visible = true }
            withAnimation(.easeInOut(duration: 0.6).delay(2.8)) { line3Visible = true }
            withAnimation(.easeInOut(duration: 0.5).delay(3.6)) { actionVisible = true }
        }
    }
}

#Preview {
    Screen2_Problem()
        .environmentObject(OnboardingState())
}
