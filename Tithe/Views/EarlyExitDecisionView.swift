import SwiftUI

// MARK: - EarlyExitDecisionView (Gate 2)
// Full-screen decision screen shown when SessionService.phase == .earlyExitPending.
// The user tapped "Take My Tithe" on the shield — now they must confirm via 7-second hold
// or choose "Stay Focused" to re-apply shields and continue the session.

struct EarlyExitDecisionView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService

    // MARK: - Local State

    @State private var holdProgress: Double = 0.0

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.immersiveBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Header
                Text("Are you sure?")
                    .font(TitheTypography.headlineLarge)
                    .foregroundColor(TitheColors.immersiveText)
                    .multilineTextAlignment(.center)

                Spacer().frame(height: 24)

                // Consequence preview
                Text(consequenceMessage)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.immersiveSubtle)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 280)

                // Strike warning (if applicable)
                if focusAuthService.strikeCount > 0 {
                    Spacer().frame(height: 12)
                    Text("You've used \(focusAuthService.strikeCount) of 3 chances.")
                        .font(TitheTypography.labelSmall)
                        .foregroundColor(TitheColors.cognac)
                        .multilineTextAlignment(.center)
                }

                Spacer().frame(height: 48)

                // Hold-to-confirm area ("Pay My Tithe")
                holdToConfirmArea

                Spacer().frame(height: 32)

                // Stay Focused button
                stayFocusedButton

                Spacer()
            }
            .padding(.horizontal, TitheSpacing.xxxl)
        }
    }

    // MARK: - Consequence Message

    private var consequenceMessage: String {
        guard let method = onboardingState.selectedMethod else {
            return "Leaving early ends your session."
        }
        let amount = String(format: "$%.0f", onboardingState.titheAmount)
        switch method {
        case .future:
            return "\(amount) moves to your savings."
        case .cause:
            return "\(amount) goes to charity."
        case .wellbeing:
            return "Your apps unlock only when your body does the work."
        }
    }

    // MARK: - Hold to Confirm

    private var holdToConfirmArea: some View {
        VStack(spacing: 20) {
            Text("Hold to confirm your exit")
                .font(TitheTypography.labelSmall)
                .foregroundColor(TitheColors.immersiveSubtle)

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(TitheColors.immersiveSurface)
                    .frame(height: 8)

                RoundedRectangle(cornerRadius: 4)
                    .fill(TitheColors.holdProgress)
                    .frame(width: holdProgress * 240, height: 8)
                    .animation(.linear(duration: 0.1), value: holdProgress)
            }
            .frame(width: 240)

            holdButton
        }
    }

    private var holdButton: some View {
        Text("Pay My Tithe")
            .font(TitheTypography.labelMedium)
            .foregroundColor(TitheColors.immersiveText)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(TitheColors.immersiveSurface)
            .cornerRadius(TitheSpacing.radiusMd)
            .onLongPressGesture(
                minimumDuration: 7,
                pressing: { isPressing in
                    if isPressing {
                        withAnimation(.linear(duration: 7)) {
                            holdProgress = 1.0
                        }
                    } else {
                        withAnimation(.easeOut(duration: 0.3)) {
                            holdProgress = 0.0
                        }
                    }
                },
                perform: {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    sessionService.confirmEarlyExit()
                    UINotificationFeedbackGenerator().notificationOccurred(.warning)
                }
            )
    }

    // MARK: - Stay Focused Button

    private var stayFocusedButton: some View {
        Button(action: {
            sessionService.reapplyShields()
        }) {
            Text("Stay Focused")
                .font(TitheTypography.labelMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
        }
    }
}

// MARK: - Preview

#Preview {
    EarlyExitDecisionView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
        .environmentObject(FocusAuthorizationService())
        .preferredColorScheme(.dark)
}
