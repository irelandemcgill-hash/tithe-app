import SwiftUI

// MARK: - SessionCompleteView
// Outcome screen shown after session ends (natural completion or early exit).
// Uses immersive dark palette — always dark regardless of system color scheme.
// Design alignment with dashboard research:
// • Restraint (Equinox) — calm acknowledgment, not celebration
// • Intentional Friction (Hinge) — no confetti, no badges, just a quiet fact
// • Serif typography (Oura) — consistent hero text across all screens
// Presented via fullScreenCover from DashboardView (Plan 03).

struct SessionCompleteView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState

    @State private var appeared = false

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.immersiveBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                outcomeContent
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 12)
                Spacer().frame(height: 32)
                WorthyHabitPrompt()
                    .opacity(appeared ? 1 : 0)
                Spacer()
                returnButton
                    .opacity(appeared ? 1 : 0)
                    .padding(.bottom, TitheSpacing.safeBottom)
            }
            .padding(.horizontal, TitheSpacing.xxxl)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                appeared = true
            }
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
        VStack(spacing: 20) {
            Text("Complete.")
                .font(.custom("Cormorant Garamond", size: 44).weight(.light))
                .foregroundColor(TitheColors.immersiveText)
                .multilineTextAlignment(.center)

            Text("\(sessionService.lastSessionDurationSeconds / 60) minutes of focus earned back.")
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
                .multilineTextAlignment(.center)

            Text(CopyBank.randomComplete())
                .font(TitheTypography.scriptMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
                .padding(.top, 4)
        }
        .onAppear {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }

    // MARK: - Early Exit

    private var earlyExitContent: some View {
        VStack(spacing: 20) {
            Text("Your tithe\nis due.")
                .font(.custom("Cormorant Garamond", size: 44).weight(.light))
                .foregroundColor(TitheColors.immersiveText)
                .multilineTextAlignment(.center)

            Text("\(sessionService.lastSessionDurationSeconds / 60) of \(sessionService.durationMinutes) minutes")
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
                .multilineTextAlignment(.center)

            Text(earlyExitMessage)
                .font(TitheTypography.scriptMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
                .padding(.top, 4)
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
    // Matches dashboard "Begin" — full width, serif, same height and radius.

    private var returnButton: some View {
        Button(action: {
            sessionService.returnToIdle()
        }) {
            Text("Return")
                .font(.custom("Cormorant Garamond", size: 20).weight(.regular))
                .foregroundColor(TitheColors.accentForeground)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(TitheColors.accent)
                .cornerRadius(14)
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
