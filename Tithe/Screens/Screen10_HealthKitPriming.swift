import SwiftUI

// MARK: - Screen 10 — HealthKit Priming
// Conditional: shown if fitness selected.
// Branded priming for HealthKit read authorization.
// Follows the priming screen template. Denial advances gracefully.

struct Screen10_HealthKitPriming: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var healthKitService: HealthKitService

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
                Text("Your body keeps\nits own record.")
                    .font(TitheTypography.titleLarge)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)

                Spacer().frame(height: 24)

                // Body (em-dash-free per brand rules)
                Text("Tithe reads only what it needs. The metric you chose, during the hours you chose. Nothing is stored off your device. Nothing is shared.")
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
                            await healthKitService.requestAuthorization()
                            state.advance()
                        }
                    } label: {
                        Text("Connect Apple Health")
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
                        Text("What Tithe reads")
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
            whatTitheReadsModal
        }
    }

    // MARK: - What Tithe Reads Modal

    private var whatTitheReadsModal: some View {
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer().frame(height: 40)

                Text("What Tithe reads")
                    .font(TitheTypography.headlineSmall)
                    .foregroundColor(TitheColors.cream)

                VStack(alignment: .leading, spacing: 16) {
                    modalBullet("Step count during active sessions.")
                    modalBullet("Active calories during active sessions.")
                    modalBullet("Exercise minutes during active sessions.")
                    modalBullet("Nothing else. No heart rate, no sleep, no location.")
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
    Screen10_HealthKitPriming()
        .environmentObject(OnboardingState())
        .environmentObject(HealthKitService())
}
