import SwiftUI

// MARK: - Screen 7 — Permission Priming (design 07, suede moment screen)
// Branded priming for the Family Controls system permission. Left-aligned
// moment layout (design §B 07): big headline, roomy body, red CTA.
// Ground: suede wash. Copy: LOCKED v2 doc ("One quick step.").
// KEPT vs the design's minimalism (compliance-first ruling): the "Why this
// matters" sheet (3-strike disclosure) and the "Not now" escape hatch.
// If denied, shows the recovery screen (07b) — never a dead end.

struct Screen7_FamilyControlsPriming: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var showWhyModal = false
    @State private var showDeniedRecovery = false
    @State private var permissionRequested = false

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedeWash)

            if showDeniedRecovery {
                deniedRecoveryView
                    .transition(.opacity)
            } else {
                primingView
                    .transition(.opacity)
            }
        }
        .sheet(isPresented: $showWhyModal) {
            SuedeInfoSheet(
                title: "Why this matters",
                bullets: [
                    "Tithe uses Apple's Screen Time framework to block apps during your focus sessions.",
                    "Your blocked-app selections stay on your device. Tithe never sees them, and they are never shared with any third party.",
                    "Revoking this permission during an active session counts as a strike. After three strikes, your Tithe membership is revoked.",
                    "You can revoke it anytime in Settings."
                ]
            )
        }
    }

    // MARK: - Priming (07)

    private var primingView: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()

            Text("One quick step.")
                .font(TitheTypography.suedeMoment)
                .tracking(-1.1)
                .foregroundColor(TitheColors.espressoDeep)
                .lineSpacing(2)

            Text("Tithe needs access to Screen Time to keep your chosen apps quiet during your commitment. Tap Allow on the next screen.")
                .font(TitheTypography.suedeBody)
                .foregroundColor(TitheColors.ink70)
                .lineSpacing(8)
                .padding(.top, 22)
                .frame(maxWidth: 320, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()

            VStack(spacing: 14) {
                TitheSuedeCTA(title: "Continue", kind: .red) {
                    permissionRequested = true
                    Task {
                        await focusAuthService.requestAuthorization()
                        if focusAuthService.isAuthorized {
                            state.advance()
                        } else {
                            withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
                                showDeniedRecovery = true
                            }
                        }
                    }
                }

                Button(action: { showWhyModal = true }) {
                    Text("Why this matters")
                        .font(TitheTypography.suedeLink)
                        .foregroundColor(TitheColors.ink45)
                        .frame(minHeight: 44)
                }

                // Escape hatch — subtle, low-prominence.
                Button {
                    state.advance()
                } label: {
                    Text("Not now")
                        .font(TitheTypography.suedeMicro)
                        .foregroundColor(TitheColors.ink45)
                        .frame(minHeight: 44)
                }
            }
            .padding(.bottom, 38)
        }
        .padding(.horizontal, 22)
    }

    // MARK: - Denied Recovery (07b)

    private var deniedRecoveryView: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()

            Text("No access, no commitment.")
                .font(TitheTypography.suedeMoment)
                .tracking(-1.1)
                .foregroundColor(TitheColors.espressoDeep)
                .lineSpacing(2)
                .frame(maxWidth: 300, alignment: .leading)

            Text("Tithe needs Screen Time permission to run. Without it, the app can't do what you came here for. It takes about 20 seconds to enable in Settings.")
                .font(TitheTypography.suedeBody)
                .foregroundColor(TitheColors.ink70)
                .lineSpacing(8)
                .padding(.top, 22)
                .frame(maxWidth: 320, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            // Path directions — designer note: essential, do not remove.
            Text("Settings \u{2192} Screen Time \u{2192} Tithe \u{2192} Allow")
                .font(TitheTypography.suedeMicro)
                .foregroundColor(TitheColors.ink45)
                .padding(.top, 20)

            Spacer()

            VStack(spacing: 14) {
                TitheSuedeCTA(title: "Open Settings", kind: .red) {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }

                Button {
                    withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
                        showDeniedRecovery = false
                    }
                } label: {
                    Text("Try again")
                        .font(TitheTypography.suedeLink)
                        .foregroundColor(TitheColors.ink45)
                        .frame(minHeight: 44)
                }

                // Escape hatch — continue without blocking.
                Button {
                    state.advance()
                } label: {
                    Text("Continue without blocking")
                        .font(TitheTypography.suedeMicro)
                        .foregroundColor(TitheColors.ink45)
                        .frame(minHeight: 44)
                }
            }
            .padding(.bottom, 38)
        }
        .padding(.horizontal, 22)
    }
}

#Preview {
    Screen7_FamilyControlsPriming()
        .environmentObject(OnboardingState())
        .environmentObject(FocusAuthorizationService())
}
