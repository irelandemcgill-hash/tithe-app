import SwiftUI

// MARK: - Screen 12 — Notifications Priming (suede moment screen)
// Branded priming for push notifications. Denial advances without retry.
// Design: moment-screen template; denim CTA (optional permission — the system
// reserves red for money/commitment weight). Fixed suede tokens only.

struct Screen12_NotificationsPriming: View {
    @EnvironmentObject var state: OnboardingState

    @State private var showWhatModal = false

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedeWash)

            VStack(alignment: .leading, spacing: 0) {
                Spacer()

                Text("Tithe speaks quietly, and only when it matters.")
                    .font(TitheTypography.suedeMomentCompact)
                    .tracking(-1.1)
                    .foregroundColor(TitheColors.espressoDeep)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text("A note when a session starts. A note when it ends. A line when your attention redirects somewhere worthy. Nothing more.")
                    .font(Font.custom("Inter18pt-Regular", size: 16, relativeTo: .body))
                    .foregroundColor(TitheColors.ink70)
                    .lineSpacing(8)
                    .padding(.top, 22)
                    .frame(maxWidth: 320, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                VStack(spacing: 14) {
                    TitheSuedeCTA(title: "Allow notifications", kind: .denim) {
                        Task {
                            await NotificationService.shared.requestAuthorization()
                            state.advance()
                        }
                    }
                    .accessibilityHint("Requests permission to send session and redirect notifications")

                    Button(action: { showWhatModal = true }) {
                        Text("What Tithe sends")
                            .font(Font.custom("Inter18pt-Medium", size: 13.5, relativeTo: .footnote))
                            .foregroundColor(TitheColors.ink45)
                            .frame(minHeight: 44)
                    }
                }
                .padding(.bottom, 38)
            }
            .padding(.horizontal, 22)
        }
        .sheet(isPresented: $showWhatModal) {
            SuedeInfoSheet(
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
