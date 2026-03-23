import SwiftUI

// MARK: - Complete Screen Colors (matches ActiveSessionView palette)

private enum CompleteScreenColors {
    static let background = Color(hex: "0D1A14")
    static let surface    = Color(hex: "142419")
    static let text       = DashboardColors.warmWhite
    static let subtle     = DashboardColors.sage.opacity(0.6)
}

// MARK: - SessionCompleteView
// Outcome screen shown after session ends (natural completion or early exit).
// Uses same dark palette as ActiveSessionView.
// Presented via fullScreenCover from DashboardView (Plan 03).

struct SessionCompleteView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState

    // MARK: - Body

    var body: some View {
        ZStack {
            CompleteScreenColors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                outcomeContent
                Spacer()
                returnButton
                    .padding(.bottom, 48)
            }
            .padding(.horizontal, 32)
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
                .font(.custom("CormorantGaramond-SemiBold", size: 32))
                .foregroundColor(CompleteScreenColors.text)
                .multilineTextAlignment(.center)

            Text("You focused for \(sessionService.lastSessionDurationSeconds / 60) minutes")
                .font(.custom("Inter-Regular", size: 18))
                .foregroundColor(CompleteScreenColors.subtle)
                .multilineTextAlignment(.center)

            Text(CopyBank.randomComplete())
                .font(.custom("Inter-Regular", size: 16))
                .foregroundColor(CompleteScreenColors.subtle)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)
        }
    }

    // MARK: - Early Exit

    private var earlyExitContent: some View {
        VStack(spacing: 24) {
            Text("Your tithe is due")
                .font(.custom("CormorantGaramond-SemiBold", size: 28))
                .foregroundColor(CompleteScreenColors.text)
                .multilineTextAlignment(.center)

            Text("You focused for \(sessionService.lastSessionDurationSeconds / 60) of \(sessionService.durationMinutes) minutes")
                .font(.custom("Inter-Regular", size: 18))
                .foregroundColor(CompleteScreenColors.subtle)
                .multilineTextAlignment(.center)

            Text(earlyExitMessage)
                .font(.custom("Inter-Regular", size: 16))
                .foregroundColor(CompleteScreenColors.subtle)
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
            return "You still showed up. Your \(amount) goes to savings."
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
                .font(.custom("CormorantGaramond-SemiBold", size: 22))
                .foregroundColor(DashboardColors.warmWhite)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(DashboardColors.courtGreen)
                .cornerRadius(12)
        }
    }
}

// MARK: - Preview

#Preview {
    SessionCompleteView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
        .preferredColorScheme(.dark)
}
