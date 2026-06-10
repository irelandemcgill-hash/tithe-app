import SwiftUI

// MARK: - Screen 7 — Family Controls Priming
// Branded priming for the Family Controls system permission.
// Follows the priming screen template: espresso background, serif headline, body copy,
// interactive CTA that fires the system dialog, small link for detail modal.
// If denied, shows a recovery screen with Open Settings CTA.
// No progress bar. No auto-advance — waits for permission result.

struct Screen7_FamilyControlsPriming: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService

    @State private var showWhyModal = false
    @State private var showDeniedRecovery = false
    @State private var permissionRequested = false

    var body: some View {
        ZStack {
            TitheColors.espressoDeep.ignoresSafeArea()

            if showDeniedRecovery {
                deniedRecoveryView
            } else {
                primingView
                    .titheFadeIn()
            }
        }
        .sheet(isPresented: $showWhyModal) {
            TitheInfoSheet(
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

    // MARK: - Priming View

    private var primingView: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 140)

            // Small mark
            TitheLogo(size: 24, color: TitheColors.cream.opacity(TitheOpacity.disabled))
                .accessibilityHidden(true)

            Spacer().frame(height: 40)

            // Headline
            Text("One quick step.")
                .font(TitheTypography.titleLarge)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)

            Spacer().frame(height: 24)

            // Body
            Text("Tithe needs access to Screen Time to keep your chosen apps quiet during your commitment. Tap Allow on the next screen.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.strong))
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(.horizontal, 40)

            Spacer()

            VStack(spacing: 16) {
                // CTA
                Button {
                    TitheHaptics.action()
                    permissionRequested = true
                    Task {
                        await focusAuthService.requestAuthorization()
                        if focusAuthService.isAuthorized {
                            state.advance()
                        } else {
                            showDeniedRecovery = true
                        }
                    }
                } label: {
                    Text("Continue")
                        .font(TitheTypography.bodyMedium)
                        .tracking(1.5)
                        .textCase(.uppercase)
                        .foregroundColor(TitheColors.espressoDeep)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(TitheColors.interactive)
                        .cornerRadius(TitheRadius.none)
                }

                // Link
                Button(action: { showWhyModal = true }) {
                    Text("Why this matters")
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.interactive.opacity(TitheOpacity.intense))
                }

                // Escape hatch — subtle, low-prominence
                Button {
                    state.advance()
                } label: {
                    Text("Not now")
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.muted))
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
    }

    // MARK: - Denied Recovery

    private var deniedRecoveryView: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("No access, no commitment.")
                .font(TitheTypography.titleLarge)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)

            Spacer().frame(height: 20)

            Text("Tithe needs Screen Time permission to run. Without it, the app can't do what you came here for. It takes about 20 seconds to enable in Settings.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 40)

            Spacer().frame(height: 20)

            // Path directions — designer: essential, do not remove
            Text("Settings \u{2192} Screen Time \u{2192} Tithe \u{2192} Allow")
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.muted))
                .multilineTextAlignment(.center)

            Spacer()

            VStack(spacing: 16) {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Text("Open Settings")
                        .font(TitheTypography.bodyMedium)
                        .tracking(1.5)
                        .textCase(.uppercase)
                        .foregroundColor(TitheColors.espressoDeep)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(TitheColors.cream)
                        .cornerRadius(TitheRadius.none)
                }

                Button {
                    // Retry from priming
                    showDeniedRecovery = false
                } label: {
                    Text("Try again")
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.heavy))
                }

                // Escape hatch — continue without blocking
                Button {
                    state.advance()
                } label: {
                    Text("Continue without blocking")
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.muted))
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
    }

}

#Preview {
    Screen7_FamilyControlsPriming()
        .environmentObject(OnboardingState())
        .environmentObject(FocusAuthorizationService())
}
