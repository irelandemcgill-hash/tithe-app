import SwiftUI

// MARK: - SessionCompleteView
// Outcome screen shown after session ends (natural completion or early exit).
// Uses immersive dark palette — always dark regardless of system color scheme.
// Presented via fullScreenCover from DashboardView (Plan 03).

struct SessionCompleteView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.immersiveBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                outcomeContent
                Spacer().frame(height: 32)
                WorthyHabitPrompt()
                Spacer()
                returnButton
                    .padding(.bottom, TitheSpacing.safeBottom)
            }
            .padding(.horizontal, TitheSpacing.xxxl)
        }
    }

    // MARK: - Outcome Content

    @ViewBuilder
    private var outcomeContent: some View {
        if sessionService.phase == .completed {
            completionContent
        } else {
            earlyExitContent
        }
    }

    // MARK: - Natural Completion

    private var completionContent: some View {
        VStack(spacing: 24) {
            Text("Complete")
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.immersiveText)
                .multilineTextAlignment(.center)

            Text("You focused for \(sessionService.lastSessionDurationSeconds / 60) minutes")
                .font(TitheTypography.bodyLarge)
                .foregroundColor(TitheColors.immersiveSubtle)
                .multilineTextAlignment(.center)

            Text(CopyBank.randomComplete())
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)
        }
        .onAppear {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }

    // MARK: - Early Exit

    private var earlyExitContent: some View {
        VStack(spacing: 24) {
            Text("Your tithe is due")
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.immersiveText)
                .multilineTextAlignment(.center)

            Text("You focused for \(sessionService.lastSessionDurationSeconds / 60) of \(sessionService.durationMinutes) minutes")
                .font(TitheTypography.bodyLarge)
                .foregroundColor(TitheColors.immersiveSubtle)
                .multilineTextAlignment(.center)

            Text(earlyExitMessage)
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)
        }
    }

    private var earlyExitMessage: String {
        let amount = String(format: "$%.0f", onboardingState.titheAmount)
        guard let method = onboardingState.selectedMethod else {
            return "You still showed up. That matters."
        }
        switch method {
        case .future:
            return "You still showed up. Your \(amount) goes to \(onboardingState.destinationType.label)."
        case .cause:
            return "You still showed up. Your \(amount) goes to charity."
        case .wellbeing:
            return "You still showed up. The work still counts."
        }
    }

    // MARK: - Return Button

    private var returnButton: some View {
        Button(action: {
            sessionService.returnToIdle()
        }) {
            Text("Return")
                .font(TitheTypography.ctaLarge)
                .foregroundColor(TitheColors.accentForeground)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(TitheColors.accent)
                .cornerRadius(TitheSpacing.radiusMd)
        }
        .buttonStyle(TithePrimaryButtonStyle())
    }
}

// MARK: - Preview

#Preview {
    SessionCompleteView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
        .preferredColorScheme(.dark)
}
