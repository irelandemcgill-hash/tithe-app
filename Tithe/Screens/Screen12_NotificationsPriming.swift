import SwiftUI

// MARK: - Screen 12 — Notifications Priming
// Branded priming for push notifications.
// Follows the priming screen template.
// Denial advances to paywall without retry prompt.

struct Screen12_NotificationsPriming: View {
    @EnvironmentObject var state: OnboardingState

    @State private var showWhatModal = false
    @State private var contentVisible = false

    var body: some View {
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer().frame(height: 140)

                // Small mark
                TitheLogo(size: 24, color: TitheColors.cream.opacity(0.4))

                Spacer().frame(height: 40)

                // Headline
                Text("Tithe speaks quietly, and\nonly when it matters.")
                    .font(TitheTypography.titleLarge)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)

                Spacer().frame(height: 24)

                // Body
                Text("A note when a session starts. A note when it ends. A line when your attention redirects somewhere worthy. Nothing more.")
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
                        Task {
                            await NotificationService.shared.requestAuthorization()
                            state.advance()
                        }
                    } label: {
                        Text("Allow notifications")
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
                    Button(action: { showWhatModal = true }) {
                        Text("What Tithe sends")
                            .font(TitheTypography.bodyXSmall)
                            .foregroundColor(TitheColors.chartreuse.opacity(0.8))
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
            }
            .opacity(contentVisible ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                contentVisible = true
            }
        }
        .sheet(isPresented: $showWhatModal) {
            whatTitheSendsModal
        }
    }

    // MARK: - What Tithe Sends Modal

    private var whatTitheSendsModal: some View {
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer().frame(height: 40)

                Text("What Tithe sends")
                    .font(TitheTypography.headlineSmall)
                    .foregroundColor(TitheColors.cream)

                VStack(alignment: .leading, spacing: 16) {
                    modalBullet("Session start and end confirmations.")
                    modalBullet("Redirect confirmations when your attention goes somewhere worthy.")
                    modalBullet("Streak milestones when you hit them.")
                    modalBullet("One trial reminder before your trial ends. That is all.")
                }
                .padding(.horizontal, 32)

                Spacer()

                Button(action: { showWhatModal = false }) {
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
    Screen12_NotificationsPriming()
        .environmentObject(OnboardingState())
}
