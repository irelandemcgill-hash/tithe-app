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

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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

                Spacer().frame(height: 40)

                // The timer — hero element, wrapped in a faint progress ring.
                // The ring subsumes the old horizontal bar: one emotional
                // anchor, one progress signal. On-brand austere version of the
                // Stoic / Tiimo countdown dial.
                timerRing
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
            withAnimation(TitheAnimation.motion(.easeOut(duration: 0.8).delay(0.2), reduceMotion: reduceMotion)) {
                appeared = true
            }
        }
        .onReceive(quoteTimer) { _ in
            withAnimation(TitheAnimation.motion(.easeInOut(duration: 0.8), reduceMotion: reduceMotion)) {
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
    // Inter SemiBold display — consistent hero numbers across all screens.
    // Monospaced digit keeps the layout stable as numbers change.

    private var timeDisplay: some View {
        Text(sessionService.remainingFormatted)
            .font(TitheTypography.displayLarge)
            .foregroundColor(TitheColors.immersiveText)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .multilineTextAlignment(.center)
            .contentTransition(.numericText())
            .accessibilityLabel("Time remaining")
            .accessibilityValue(sessionService.remainingFormatted)
            .accessibilityAddTraits(.updatesFrequently)
    }

    // MARK: - Timer Ring
    // Oura/Stoic-style countdown dial: a faint full circle (track) with a thin
    // progress arc that fills clockwise from the top. Gives spatial awareness
    // without demanding attention; the countdown sits at the center as the sole
    // anchor. Replaces the old horizontal bar so there is one progress signal.

    private var timerRing: some View {
        let total = Double(sessionService.durationMinutes * 60)
        let remaining = Double(max(0, sessionService.remainingSeconds))
        let progress = total > 0 ? (total - remaining) / total : 0
        let lineWidth: CGFloat = 3

        return ZStack {
            // Track — barely-there full ring
            Circle()
                .stroke(
                    TitheColors.immersiveText.opacity(TitheOpacity.subtle),
                    lineWidth: lineWidth
                )

            // Progress — fills clockwise from 12 o'clock
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    TitheColors.skye.opacity(TitheOpacity.disabled),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(
                    TitheAnimation.motion(.linear(duration: 1), reduceMotion: reduceMotion),
                    value: progress
                )

            // The countdown — hero, centered within the ring
            timeDisplay
                .padding(36)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 300)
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
