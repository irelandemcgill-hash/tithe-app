import SwiftUI

// MARK: - Screen 10 — HealthKit Priming (suede moment screen)
// Conditional: shown if fitness selected.
// Branded priming for HealthKit read authorization. Denial advances gracefully.
// Design: moment-screen template (TITHE-DESIGN-SYSTEM.md) — fixed suede tokens.

struct Screen10_HealthKitPriming: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var healthKitService: HealthKitService

    @State private var showWhatModal = false

    var body: some View {
        ZStack {
            TitheSuedeBackground(ground: TitheColors.suedeWash)

            VStack(alignment: .leading, spacing: 0) {
                Spacer()

                Text("The bridge between your feed and your fitness.")
                    .font(TitheTypography.suedeMoment)
                    .tracking(-1.1)
                    .foregroundColor(TitheColors.espressoDeep)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                // Body — minimal per v2 spec (privacy detail lives in the sheet)
                Text("Tithe connects to your health data to verify that you've hit your fitness goals.")
                    .font(Font.custom("Inter18pt-Regular", size: 16, relativeTo: .body))
                    .foregroundColor(TitheColors.ink70)
                    .lineSpacing(8)
                    .padding(.top, 22)
                    .frame(maxWidth: 320, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                VStack(spacing: 14) {
                    TitheSuedeCTA(title: "Connect Health", kind: .red) {
                        Task {
                            await healthKitService.requestAuthorization()
                            state.advance()
                        }
                    }
                    .accessibilityHint("Requests permission to read your fitness data during sessions")

                    Button(action: { showWhatModal = true }) {
                        Text("What Tithe reads")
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
