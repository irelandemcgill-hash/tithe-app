import SwiftUI

// MARK: - Screen 10 — HealthKit Priming
// Conditional: shown if fitness selected.
// Branded priming for HealthKit read authorization.
// Follows the priming screen template. Denial advances gracefully.

struct Screen10_HealthKitPriming: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var healthKitService: HealthKitService

    @State private var showWhatModal = false

    var body: some View {
        TitheOnboardingScreen {
            Spacer().frame(height: 140)

            // Small mark
            TitheLogo(size: 24, color: TitheColors.cream.opacity(TitheOpacity.disabled))
                .accessibilityHidden(true)

            Spacer().frame(height: 40)

            // Headline
            Text("The bridge between your feed and your fitness.")
                .font(TitheTypography.titleLarge)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)

            Spacer().frame(height: 24)

            // Body — minimal per v2 spec (privacy detail lives in the sheet)
            Text("Tithe connects to your health data to verify that you've hit your fitness goals.")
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
                    Task {
                        await healthKitService.requestAuthorization()
                        state.advance()
                    }
                } label: {
                    Text("Connect Health")
                        .font(TitheTypography.bodyMedium)
                        .tracking(1.5)
                        .textCase(.uppercase)
                        .foregroundColor(TitheColors.espressoDeep)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(TitheColors.interactive)
                        .cornerRadius(TitheRadius.none)
                }
                .accessibilityHint("Requests permission to read your fitness data during sessions")

                // Link
                Button(action: { showWhatModal = true }) {
                    Text("What Tithe reads")
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.interactive.opacity(TitheOpacity.intense))
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
        .sheet(isPresented: $showWhatModal) {
            TitheInfoSheet(
                title: "What Tithe reads",
                bullets: [
                    "Step count during active sessions.",
                    "Active calories during active sessions.",
                    "Exercise minutes during active sessions.",
                    "Nothing else. No heart rate, no sleep, no location."
                ]
            )
        }
    }
}

#Preview {
    Screen10_HealthKitPriming()
        .environmentObject(OnboardingState())
        .environmentObject(HealthKitService())
}
