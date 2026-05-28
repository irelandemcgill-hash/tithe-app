import SwiftUI

// MARK: - ActiveSessionView
// Immersive timer — the screen users stare at for 25+ minutes.
// Design principles carried from dashboard research:
// • One Emotional Anchor (Oura) — the countdown IS the entire screen
// • Restraint = Confidence (Equinox) — nothing competes with the timer
// • Content-First Canvas (Instagram) — deepest dark, zero chrome
// • Intentional Friction (Hinge) — exit button is quiet gravity, not a CTA
//
// "Take My Tithe" at the bottom triggers the in-app early exit flow (Gate 2).
// Shield extensions are informational only — all exit logic lives here.
// Presented via fullScreenCover with .interactiveDismissDisabled() from DashboardView.

struct ActiveSessionView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState

    // MARK: - Local State

    @State private var quoteIndex: Int = 0
    @State private var showTitheConfirm: Bool = false
    @State private var appeared = false

    private let quoteTimer = Timer.publish(every: 45, on: .main, in: .common).autoconnect()

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.immersiveBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Session context — what you committed to
                sessionContext
                    .opacity(appeared ? 1 : 0)

                Spacer().frame(height: 32)

                // The timer — hero element, nothing else matters
                timeDisplay
                    .opacity(appeared ? 1 : 0)

                Spacer().frame(height: 12)

                // Subtle progress bar
                progressBar
                    .opacity(appeared ? 1 : 0)

                Spacer().frame(height: 48)

                // Rotating quote in script font
                rotatingQuote
                    .opacity(appeared ? 1 : 0)

                Spacer()

                // Exit — quiet, understated, always available
                takeTitheButton
                    .opacity(appeared ? 1 : 0)
                    // The early-exit button triggers a real financial or fitness
                    // consequence. Block VoiceOver activation until the user has
                    // heard the session context (block screen quote, duration,
                    // and selected method) that has just faded in.
                    .accessibilityHidden(!appeared)

                Spacer().frame(height: TitheSpacing.safeBottom)
            }
            .padding(.horizontal, TitheSpacing.xxxl)
        }
        .onAppear {
            quoteIndex = Int.random(in: 0..<CopyBank.blockScreenGreetings.count)
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                appeared = true
            }
        }
        .onReceive(quoteTimer) { _ in
            withAnimation(.easeInOut(duration: 0.8)) {
                quoteIndex = (quoteIndex + 1) % CopyBank.blockScreenGreetings.count
            }
        }
    }

    // MARK: - Session Context

    private var sessionContext: some View {
        Text("\(sessionService.durationMinutes) min session")
            .font(TitheTypography.captionLarge)
            .foregroundColor(TitheColors.immersiveSubtle)
            .textCase(.uppercase)
            .tracking(1.5)
    }

    // MARK: - Time Display
    // RomeluVomelu display — consistent hero numbers across all screens.
    // Monospaced digit keeps the layout stable as numbers change.

    private var timeDisplay: some View {
        Text(sessionService.remainingFormatted)
            .font(TitheTypography.displayLarge)
            .foregroundColor(TitheColors.immersiveText)
            .monospacedDigit()
            .multilineTextAlignment(.center)
            .contentTransition(.numericText())
            .accessibilityLabel("Time remaining")
            .accessibilityValue(sessionService.remainingFormatted)
            .accessibilityAddTraits(.updatesFrequently)
    }

    // MARK: - Progress Bar
    // Oura-style: thin, understated, gives spatial awareness without demanding attention.

    private var progressBar: some View {
        let total = Double(sessionService.durationMinutes * 60)
        let remaining = Double(max(0, sessionService.remainingSeconds))
        let progress = total > 0 ? (total - remaining) / total : 0

        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Track
                Capsule()
                    .fill(TitheColors.immersiveText.opacity(TitheOpacity.subtle))
                    .frame(height: 2)

                // Fill
                Capsule()
                    .fill(TitheColors.skye.opacity(0.4))
                    .frame(width: geo.size.width * progress, height: 2)
                    .animation(.linear(duration: 1), value: progress)
            }
        }
        .frame(height: 2)
        .padding(.horizontal, 40)
        .accessibilityHidden(true)
    }

    // MARK: - Rotating Quote
    // Script font matches the dashboard quote section — cohesive across the app.

    private var rotatingQuote: some View {
        Text(CopyBank.blockScreenGreetings[quoteIndex])
            .font(TitheTypography.scriptMedium)
            .foregroundColor(TitheColors.immersiveSubtle)
            .multilineTextAlignment(.center)
            .frame(maxWidth: 280)
            .id(quoteIndex)
            .transition(.opacity)
            .accessibilityHidden(true)
    }

    // MARK: - Take My Tithe Button
    // Intentional Friction (Hinge): this is quiet gravity, not a call to action.
    // No color, no weight, no border. Just text. You have to want it.

    private var takeTitheButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            sessionService.requestEarlyExit()
        } label: {
            Text("Take My Tithe")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.immersiveSubtle)
                // Visual restraint stays — quiet gravity, not a CTA. But the
                // tappable region meets HIG 44×44pt so motor-impaired users
                // and large fingers do not miss the only exit from a session.
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Take My Tithe")
        .accessibilityHint("Ends the session early and triggers your consequence")
    }
}

// MARK: - Preview

#Preview {
    ActiveSessionView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
        .preferredColorScheme(.dark)
}
