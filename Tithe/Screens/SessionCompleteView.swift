import SwiftUI

// MARK: - SessionCompleteView
// Outcome screen shown after session ends (natural completion or early exit).
// Uses immersive dark palette — always dark regardless of system color scheme.
// Design alignment with dashboard research:
// • Restraint (Equinox) — calm acknowledgment, not celebration
// • Intentional Friction (Hinge) — no confetti, no badges, just a quiet fact
// • Display typography (RomeluVomelu) — consistent hero text across all screens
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
                    // Don't expose Return to dashboard until the completion
                    // copy has settled in. VoiceOver users otherwise dismiss
                    // before hearing what the session yielded.
                    .accessibilityHidden(!appeared)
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
        switch sessionService.phase {
        case .completed:
            completionContent
        case .fitnessConsequenceCompleted:
            fitnessCompletedContent
        case .fitnessConsequenceExpired:
            fitnessExpiredContent
        default:
            // Standard early-exit terminal state, plus any defensive
            // catch-all for unexpected phases reaching this view.
            earlyExitContent
        }
    }

    // MARK: - Natural Completion

    private var completionContent: some View {
        VStack(spacing: 20) {
            Text("Complete.")
                .font(TitheTypography.displaySmall)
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
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }

    // MARK: - Early Exit

    private var earlyExitContent: some View {
        VStack(spacing: 20) {
            Text("Your tithe\nis due.")
                .font(TitheTypography.displaySmall)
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

    // MARK: - Fitness Terminal States
    // Reached when the user broke a wellbeing session, chose to carry the
    // deficit forward, and either met (.fitnessConsequenceCompleted) or
    // expired (.fitnessConsequenceExpired) the elevated daily goal.

    /// User met the elevated fitness goal that paid back the broken session.
    /// Tone: redemption acknowledged, not celebration. The debt was real;
    /// the effort that closed it was the consequence.
    private var fitnessCompletedContent: some View {
        VStack(spacing: 20) {
            Text("Goal met.")
                .font(TitheTypography.displaySmall)
                .foregroundColor(TitheColors.immersiveText)
                .multilineTextAlignment(.center)

            Text("Earned back through effort.")
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
                .padding(.top, 4)
        }
        .onAppear {
            // Light haptic mirrors the natural-completion screen — quiet
            // acknowledgment that an effort closed a real debt.
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }

    /// User did not meet the elevated fitness goal within the window.
    /// Tone: factual, no scolding. The deficit carries forward as the next
    /// FitnessDebt extends; SessionService and FitnessDebtManager own the
    /// data — this view only states what happened.
    private var fitnessExpiredContent: some View {
        VStack(spacing: 20) {
            Text("Time expired.")
                .font(TitheTypography.displaySmall)
                .foregroundColor(TitheColors.immersiveText)
                .multilineTextAlignment(.center)

            Text("The deficit carries forward.")
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
                .padding(.top, 4)
        }
    }

    private var earlyExitMessage: String {
        let amount = String(format: "$%.0f", onboardingState.titheAmount)
        guard let method = onboardingState.selectedMethod else {
            return "Your tithe is noted."
        }
        switch method {
        case .future:
            return "Your \(amount) goes to \(onboardingState.destinationType.label)."
        case .cause:
            return "Your \(amount) goes to charity."
        case .wellbeing:
            return "Your fitness goal is logged."
        }
    }

    // MARK: - Return Button
    // Matches dashboard "Begin" — full width, serif, same height and radius.

    private var returnButton: some View {
        Button(action: {
            sessionService.returnToIdle()
        }) {
            Text("Return")
                .font(TitheTypography.ctaMedium)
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
