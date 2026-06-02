import SwiftUI

// MARK: - Screen 12 — Notifications Priming
// Branded priming for push notifications.
// Follows the priming screen template.
// Denial advances to paywall without retry prompt.

struct Screen12_NotificationsPriming: View {
    @EnvironmentObject var state: OnboardingState

    @State private var showWhatModal = false

    var body: some View {
        TitheOnboardingScreen {
            Spacer().frame(height: 140)

            // Small mark
            TitheLogo(size: 24, color: TitheColors.cream.opacity(TitheOpacity.disabled))
                .accessibilityHidden(true)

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
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.strong))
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
                        .foregroundColor(TitheColors.espressoDeep)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(TitheColors.interactive)
                        .cornerRadius(TitheRadius.none)
                }
                .accessibilityHint("Requests permission to send session and redirect notifications")

                // Link
                Button(action: { showWhatModal = true }) {
                    Text("What Tithe sends")
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.interactive.opacity(TitheOpacity.intense))
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
        .sheet(isPresented: $showWhatModal) {
            TitheInfoSheet(
                title: "What Tithe sends",
                bullets: [
                    "Session start and end confirmations.",
                    "Redirect confirmations when your attention goes somewhere worthy.",
                    "A note when a pattern holds.",
                    "One trial reminder before your trial ends. That is all."
                ]
            )
        }
    }
}

#Preview {
    Screen12_NotificationsPriming()
        .environmentObject(OnboardingState())
}
