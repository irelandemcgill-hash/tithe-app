import SwiftUI

// MARK: - ActiveSessionView
// Dark immersive timer screen with subtle exit option.
// "Take My Tithe" at the bottom triggers the in-app early exit flow (Gate 2).
// Shield extensions are informational only — all exit logic lives here.
// Presented via fullScreenCover with .interactiveDismissDisabled() from DashboardView.

struct ActiveSessionView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState

    // MARK: - Local State

    @State private var quoteIndex: Int = 0
    @State private var showTitheConfirm: Bool = false

    private let quoteTimer = Timer.publish(every: 45, on: .main, in: .common).autoconnect()

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.immersiveBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                timeDisplay
                Spacer().frame(height: 40)
                rotatingQuote
                Spacer()
                takeTitheButton
                Spacer().frame(height: TitheSpacing.safeBottom)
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
    }

    // MARK: - Time Display

    private var timeDisplay: some View {
        Text(sessionService.remainingFormatted)
            .font(TitheTypography.displayLarge)
            .foregroundColor(TitheColors.immersiveText)
            .monospacedDigit()
            .multilineTextAlignment(.center)
    }

    // MARK: - Rotating Quote

    private var rotatingQuote: some View {
        Text(CopyBank.blockScreenGreetings[quoteIndex])
            .font(TitheTypography.bodyMedium)
            .foregroundColor(TitheColors.immersiveSubtle)
            .multilineTextAlignment(.center)
            .frame(maxWidth: 280)
            .id(quoteIndex)
            .transition(.opacity)
    }

    // MARK: - Take My Tithe Button

    private var takeTitheButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            sessionService.requestEarlyExit()
        } label: {
            Text("Take My Tithe")
                .font(TitheTypography.labelSmall)
                .foregroundColor(TitheColors.immersiveSubtle)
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
