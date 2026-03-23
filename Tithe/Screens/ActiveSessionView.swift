import SwiftUI

// MARK: - ActiveSessionView
// Dark immersive timer screen. No navigation controls — locked experience.
// Presented via fullScreenCover with .interactiveDismissDisabled() from DashboardView (Plan 03).

struct ActiveSessionView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState

    // MARK: - Local State

    @State private var quoteIndex: Int = 0
    @State private var showConfirmAlert: Bool = false
    @State private var showHoldButton: Bool = false
    @State private var holdProgress: Double = 0.0

    private let quoteTimer = Timer.publish(every: 45, on: .main, in: .common).autoconnect()

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.immersiveBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                timeDisplay
                Spacer().frame(height: 40)
                quoteOrHoldArea
                Spacer()
                takeYourTitheButton
                    .padding(.bottom, TitheSpacing.safeBottom)
            }
            .padding(.horizontal, TitheSpacing.xxxl)
        }
        .onAppear {
            quoteIndex = Int.random(in: 0..<CopyBank.blockScreenGreetings.count)
        }
        .onReceive(quoteTimer) { _ in
            withAnimation(.easeInOut(duration: 0.8)) {
                quoteIndex = (quoteIndex + 1) % CopyBank.blockScreenGreetings.count
            }
        }
        .alert("Take Your Tithe?", isPresented: $showConfirmAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Confirm", role: .destructive) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showHoldButton = true
                }
            }
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Time Display

    private var timeDisplay: some View {
        Text(sessionService.remainingFormatted)
            .font(TitheTypography.displayLarge)
            .foregroundColor(TitheColors.immersiveText)
            .monospacedDigit()
            .multilineTextAlignment(.center)
    }

    // MARK: - Quote or Hold Area

    @ViewBuilder
    private var quoteOrHoldArea: some View {
        if showHoldButton {
            holdToConfirmArea
        } else {
            rotatingQuote
        }
    }

    private var rotatingQuote: some View {
        Text(CopyBank.blockScreenGreetings[quoteIndex])
            .font(TitheTypography.bodyMedium)
            .foregroundColor(TitheColors.immersiveSubtle)
            .multilineTextAlignment(.center)
            .frame(maxWidth: 280)
            .id(quoteIndex)
            .transition(.opacity)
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
        .transition(.opacity.combined(with: .scale(scale: 0.95)))
    }

    private var holdButton: some View {
        Text("Hold for 7 seconds to confirm")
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

    // MARK: - Take Your Tithe Button

    private var takeYourTitheButton: some View {
        Button(action: {
            showConfirmAlert = true
        }) {
            Text("Take Your Tithe")
                .font(TitheTypography.labelSmall)
                .foregroundColor(TitheColors.immersiveSubtle)
        }
    }

    // MARK: - Alert Message

    private var alertMessage: String {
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
}

// MARK: - Preview

#Preview {
    ActiveSessionView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
        .preferredColorScheme(.dark)
}
