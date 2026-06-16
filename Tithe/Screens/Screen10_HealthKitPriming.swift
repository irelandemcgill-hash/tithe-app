import SwiftUI

// MARK: - Screen 10 — HealthKit Priming (UI 2.0 "mist moment" screen)
// Conditional: shown if fitness selected.
// Branded priming for HealthKit read authorization. Denial advances gracefully.
// Design: UI 2.0 mist setup template — self-chromed, AppColor/AppFont/Space tokens.

struct Screen10_HealthKitPriming: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var healthKitService: HealthKitService

    var body: some View {
        ZStack {
            AuditMistGround()

            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Button { state.goBack() } label: {
                        Image(systemName: "chevron.left")
                            .imageScale(.large)
                            .foregroundColor(AppColor.ink62)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                    .accessibilityLabel("Back")
                    Spacer()
                }

                AppText.eyebrow("Fitness path · nothing is staked.")
                    .padding(.top, Space.lg)

                AppText.displayTitle("Movement unlocks your feed.")
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.sm)

                Text("Instead of a charge, your apps stay quiet until you've hit your activity goals for the day.")
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                    .frame(maxWidth: 330, alignment: .leading)

                NoteBlock(items: [
                    .init(key: "What it reads",
                          value: "Your steps and active minutes from Apple Health. Read-only."),
                    .init(key: "What it can't",
                          value: "Write anything back, or see any other health data.")
                ])
                .padding(.top, Space.lg)

                Spacer()

                SolidPill(title: "Connect Apple Health") {
                    Task {
                        await healthKitService.requestAuthorization()
                        state.advance()
                    }
                }
                .accessibilityHint("Requests permission to read your fitness data during sessions")
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.top)
            .padding(.bottom, Space.xxl)
        }
    }
}

#Preview {
    Screen10_HealthKitPriming()
        .environmentObject(OnboardingState())
        .environmentObject(HealthKitService())
}
