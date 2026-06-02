import SwiftUI

// MARK: - EarlyExitDecisionView (Gate 2)
// Full-screen decision screen shown when SessionService.phase == .earlyExitPending.
// The user tapped "Take My Tithe" in ActiveSessionView — now they must slide to confirm
// or choose "Stay Focused" to re-apply shields and continue the session.

struct EarlyExitDecisionView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var focusAuthService: FocusAuthorizationService

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - Local State

    @State private var slideOffset: CGFloat = 0
    @State private var slideCompleted: Bool = false

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.immersiveBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Header
                Text("This ends your session.")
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
                    Text("Exit \(focusAuthService.strikeCount) of 3 this session.")
                        .font(TitheTypography.labelSmall)
                        .foregroundColor(TitheColors.destructive)
                        .multilineTextAlignment(.center)
                }

                Spacer().frame(height: 48)

                // Slide-to-confirm ("Pay My Tithe")
                slideToConfirmTrack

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
            return "Two options forward."
        }
    }

    // MARK: - Slide to Confirm

    private let trackHeight: CGFloat = 60
    private let thumbSize: CGFloat = 52
    private let trackPadding: CGFloat = 4

    private var slideToConfirmTrack: some View {
        VStack(spacing: 20) {
            Text("Slide to confirm your exit")
                .font(TitheTypography.labelSmall)
                .foregroundColor(TitheColors.immersiveSubtle)

            GeometryReader { geometry in
                let trackWidth = geometry.size.width
                let maxOffset = trackWidth - thumbSize - (trackPadding * 2)
                let progress = maxOffset > 0 ? min(slideOffset / maxOffset, 1.0) : 0

                ZStack(alignment: .leading) {
                    // Track background
                    RoundedRectangle(cornerRadius: trackHeight / 2)
                        .fill(TitheColors.immersiveSurface)

                    // Progress fill
                    RoundedRectangle(cornerRadius: trackHeight / 2)
                        .fill(TitheColors.holdProgress.opacity(0.12))
                        .frame(width: slideOffset + thumbSize + (trackPadding * 2))

                    // Label — fades as thumb slides
                    Text("Pay My Tithe")
                        .font(TitheTypography.labelMedium)
                        .foregroundColor(TitheColors.immersiveSubtle)
                        .frame(maxWidth: .infinity)
                        .opacity(max(0, 1.0 - progress * 1.8))

                    // Draggable thumb
                    Circle()
                        .fill(TitheColors.holdProgress)
                        .frame(width: thumbSize, height: thumbSize)
                        .overlay(
                            Image(systemName: "chevron.right")
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(TitheColors.immersiveBackground)
                        )
                        .offset(x: trackPadding + slideOffset)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    guard !slideCompleted else { return }
                                    slideOffset = max(0, min(value.translation.width, maxOffset))
                                }
                                .onEnded { _ in
                                    guard !slideCompleted else { return }
                                    if slideOffset >= maxOffset * 0.85 {
                                        // Threshold reached — confirm exit
                                        slideCompleted = true
                                        withAnimation(TitheAnimation.motion(.spring(response: 0.3, dampingFraction: 0.8), reduceMotion: reduceMotion)) {
                                            slideOffset = maxOffset
                                        }
                                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                                        sessionService.confirmEarlyExit()
                                        UINotificationFeedbackGenerator().notificationOccurred(.warning)
                                    } else {
                                        // Snap back
                                        withAnimation(TitheAnimation.motion(.spring(response: 0.4, dampingFraction: 0.7), reduceMotion: reduceMotion)) {
                                            slideOffset = 0
                                        }
                                    }
                                }
                        )
                }
            }
            .frame(height: trackHeight)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Pay My Tithe")
            .accessibilityHint("Double tap to confirm early exit")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction {
                guard !slideCompleted else { return }
                slideCompleted = true
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                sessionService.confirmEarlyExit()
            }
        }
    }

    // MARK: - Stay Focused Button

    private var stayFocusedButton: some View {
        Button(action: {
            sessionService.reapplyShields()
        }) {
            Text("Continue session")
                .font(TitheTypography.labelMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
                // Continue is the safety escape from the consequence flow.
                // Motor accessibility demands a 44×44pt tappable region even
                // though the visual treatment remains text-only.
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Continue session")
        .accessibilityHint("Returns to your focus session without triggering a consequence")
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
