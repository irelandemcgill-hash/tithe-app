import SwiftUI

// MARK: - Screen 1 — Welcome (Dev Handoff Part 1, §3.1 — first cover moment)
//
// A solid BLUE field ("your world", the start of the temperature arc). Wordmark
// at top via PageHeader; type lower-left; one low action. Display voice (Archivo
// Black, UPPERCASE) carries the fact; quiet sentence-case body carries the
// promise — the system's loud/quiet contrast. Copy: LOCKED v2 doc.
// Calm opacity reveal (no spring, Hard Rule #6); Reduce Motion shows all at once.

struct Screen1_Thesis: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var headlineShown = false
    @State private var bodyShown = false
    @State private var actionShown = false

    var body: some View {
        ZStack {
            AppColor.blue.ignoresSafeArea()

            VStack(spacing: 0) {
                PageHeader(surface: .light)
                    .padding(.top, Space.top)

                Spacer()

                VStack(alignment: .leading, spacing: Space.lg) {
                    // The fact — loud register, lower-left.
                    AppText.displayHero("Your attention has a price.")
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .minimumScaleFactor(0.75)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .opacity(headlineShown ? 1 : 0)

                    // The promise — quiet sentence-case counterpoint.
                    Text("For once, you get to set it.")
                        .font(AppFont.bodyLarge)
                        .foregroundColor(AppColor.ink62)
                        .opacity(bodyShown ? 1 : 0)

                    VStack(spacing: Space.sm) {
                        SolidPill(title: "Begin") { state.advance() }
                            .accessibilityHidden(!actionShown)
                        // Sign-in is deferred — reassure up front.
                        Text("No account needed yet.")
                            .font(AppFont.bodySmall)
                            .foregroundColor(AppColor.ink40)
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
            withAnimation(.easeInOut(duration: 0.5).delay(0.2)) { headlineShown = true }
            withAnimation(.easeInOut(duration: 0.5).delay(0.7)) { bodyShown = true }
            withAnimation(.easeInOut(duration: 0.5).delay(1.1)) { actionShown = true }
        }
    }
}

#Preview {
    Screen1_Thesis()
        .environmentObject(OnboardingState())
}
