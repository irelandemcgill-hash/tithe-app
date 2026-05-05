import SwiftUI

// MARK: - Screen 7 — Family Controls Priming
// Branded priming for the Family Controls system permission.
// Follows the priming screen template: dark olive, serif headline, body copy,
// chartreuse CTA that fires the system dialog, small link for detail modal.
// If denied, shows a recovery screen with Open Settings CTA.
// No progress bar. No auto-advance — waits for permission result.

struct Screen7_FamilyControlsPriming: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService

    @State private var showWhyModal = false
    @State private var showDeniedRecovery = false
    @State private var contentVisible = false
    @State private var permissionRequested = false

    var body: some View {
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            if showDeniedRecovery {
                deniedRecoveryView
            } else {
                primingView
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                contentVisible = true
            }
        }
        .sheet(isPresented: $showWhyModal) {
            whyModal
        }
    }

    // MARK: - Priming View

    private var primingView: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 140)

            // Small mark
            TitheLogo(size: 24, color: TitheColors.cream.opacity(0.4))

            Spacer().frame(height: 40)

            // Headline
            Text("Tithe needs your permission\nto hold the door.")
                .font(TitheTypography.titleLarge)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)

            Spacer().frame(height: 24)

            // Body
            Text("Apple requires your consent before any app can block other apps. This permission is what makes Tithe possible. Nothing is sent anywhere. No data leaves your device.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(0.7))
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(.horizontal, 40)

            Spacer()

            VStack(spacing: 16) {
                // CTA
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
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
                    Text("Grant access")
                        .font(TitheTypography.bodyMedium)
                        .tracking(1.5)
                        .textCase(.uppercase)
                        .foregroundColor(TitheColors.onboardingDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(TitheColors.chartreuse)
                        .cornerRadius(0)
                }

                // Link
                Button(action: { showWhyModal = true }) {
                    Text("Why this matters")
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.chartreuse.opacity(0.8))
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
        .opacity(contentVisible ? 1 : 0)
    }

    // MARK: - Denied Recovery

    private var deniedRecoveryView: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("Tithe needs this permission\nto work.")
                .font(TitheTypography.titleLarge)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)

            Spacer().frame(height: 20)

            Text("You can grant it in Settings\nwhenever you're ready.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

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
                        .foregroundColor(TitheColors.onboardingDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(TitheColors.cream)
                        .cornerRadius(0)
                }

                Button {
                    // Retry from priming
                    showDeniedRecovery = false
                } label: {
                    Text("Try again")
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.cream.opacity(0.6))
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
    }

    // MARK: - Why Modal

    private var whyModal: some View {
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer().frame(height: 40)

                Text("Why this matters")
                    .font(TitheTypography.headlineSmall)
                    .foregroundColor(TitheColors.cream)

                VStack(alignment: .leading, spacing: 16) {
                    modalBullet("Tithe uses Apple's Screen Time framework to block apps during your focus sessions.")
                    modalBullet("This permission stays on your device. It is never shared with Tithe or any third party.")
                    modalBullet("You can revoke it anytime in Settings.")
                }
                .padding(.horizontal, 32)

                Spacer()

                Button(action: { showWhyModal = false }) {
                    Text("Close")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.cream.opacity(0.6))
                }
                .padding(.bottom, 40)
            }
        }
        .presentationDetents([.medium])
    }

    private func modalBullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(TitheColors.chartreuse)
                .frame(width: 6, height: 6)
                .padding(.top, 7)

            Text(text)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(0.8))
                .lineSpacing(4)
        }
    }
}

#Preview {
    Screen7_FamilyControlsPriming()
        .environmentObject(OnboardingState())
        .environmentObject(FocusAuthorizationService())
}
