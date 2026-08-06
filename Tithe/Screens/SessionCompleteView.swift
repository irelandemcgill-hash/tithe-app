import SwiftUI

// MARK: - SessionCompleteView
// Outcome screen shown after session ends (natural completion or early exit).
// Uses immersive dark palette — always dark regardless of system color scheme.
// Design alignment with dashboard research:
// • Restraint (Equinox) — calm acknowledgment, not celebration
// • Intentional Friction (Hinge) — no confetti, no badges, just a quiet fact
// • Display typography (Inter SemiBold) — consistent hero text across all screens
// Presented via fullScreenCover from DashboardView (Plan 03).
//
// Phase D1 — Two-Phase Reveal (Session Completion Ritual)
// The screen used to fade everything in at once after a 0.2s delay. That
// telegraphed the outcome before the user had a moment to sit with the
// arrival. The new sequence stages it:
//
//   t = 0.0s  → ambient background only
//   t = 0.8s  → hero word fades in (audio + haptic for completion variants)
//   t = 2.2s  → detail, script, Worthy Habit, Return button fade in
//
// The intent is liturgical pacing: the moment of arrival is held alone before
// the surrounding context lands. Bypassed under Reduce Motion.

struct SessionCompleteView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Hero word visible. Fades in alone at t=0.8 to mark arrival.
    @State private var wordRevealed = false
    /// Detail/script/Worthy/Return fade in at t=2.2, after the hero word
    /// has been alone on screen long enough to register.
    @State private var contentRevealed = false
    /// Guards the deferred Task — if the view dismisses early (e.g. user
    /// rotates a fullScreenCover or sessionService phase changes), the
    /// content-reveal animation does not fire on an already-detached view.
    @State private var isVisible = true

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.immersiveBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                heroWord
                    .opacity(wordRevealed ? 1 : 0)
                    .accessibilityHidden(!wordRevealed)

                if let detail = detailText {
                    Spacer().frame(height: 20)
                    Text(detail)
                        .font(TitheTypography.bodyMedium)
                        .foregroundColor(TitheColors.immersiveSubtle)
                        .multilineTextAlignment(.center)
                        .opacity(contentRevealed ? 1 : 0)
                        .accessibilityHidden(!contentRevealed)
                }

                if let script = scriptText {
                    Spacer().frame(height: 8)
                    Text(script)
                        .font(TitheTypography.scriptMedium)
                        .foregroundColor(TitheColors.immersiveSubtle)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 280)
                        .opacity(contentRevealed ? 1 : 0)
                        .accessibilityHidden(!contentRevealed)
                }

                // Worthy Habits prompt removed from completion (founder ruling
                // 2026-07-24 via Hook-model diagnostic): a suggestion surface at
                // the completion moment is the app queuing the member's next
                // action — the mechanic the Algorithm Audit names. Completion
                // stays bare (brand law #5); the habits system lives in Clarity
                // and the dashboard card, where a member goes looking for it.
                Spacer()
                returnButton
                    .opacity(contentRevealed ? 1 : 0)
                    // Don't expose Return to dashboard until the completion
                    // copy has settled in. VoiceOver users otherwise dismiss
                    // before hearing what the session yielded.
                    .accessibilityHidden(!contentRevealed)
                    .padding(.bottom, TitheSpacing.safeBottom)
            }
            .padding(.horizontal, TitheSpacing.xxxl)
        }
        .onAppear(perform: runRevealSequence)
        .onDisappear { isVisible = false }
    }

    // MARK: - Hero Word
    // The single first-line headline. Identity of the screen — the moment
    // the user encounters when the session ends. Pulled out so it can fade
    // in independently of the surrounding detail copy.

    @ViewBuilder
    private var heroWord: some View {
        Text(heroWordText)
            .font(TitheTypography.displaySmall)
            .foregroundColor(TitheColors.immersiveText)
            .multilineTextAlignment(.center)
    }

    private var heroWordText: String {
        switch sessionService.phase {
        case .completed: return "Complete."
        // "Goal" was fitness-app vocabulary. Tithe doesn't have goals;
        // it has debts and their resolution. "Cleared." names what
        // happened to the debt — final, factual, no competing category.
        case .fitnessConsequenceCompleted: return "Cleared."
        // The debt carries. One word. No scolding, no narration of
        // failure. Reveal lands in silence (no audio, no haptic).
        case .fitnessConsequenceExpired: return "Carried."
        // .earlyExit on the WELLBEING path is the carry-forward acceptance —
        // the debt just started. "Your tithe is due." is money language and was
        // shown to fitness members here (build-23 walk, Leg 1.3). Method-aware:
        case .earlyExit where onboardingState.selectedMethod == .wellbeing:
            return "Carried."
        default: return "Your tithe\nis due."
        }
    }

    // MARK: - Detail Line

    private var detailText: String? {
        switch sessionService.phase {
        case .completed:
            return "\(sessionService.lastSessionDurationSeconds / 60) minutes of focus earned back."
        // "Earned back through effort" coached the action. The detail
        // line should describe the mechanical reality, not editorialize.
        case .fitnessConsequenceCompleted:
            return "the deficit is closed."
        // Two short declarative sentences. States what happened to time,
        // then what happened to the debt. Zero editorializing, mechanically
        // accurate to FitnessDebtManager extension behavior.
        case .fitnessConsequenceExpired:
            return "the window closed. the debt extends."
        default:
            return "\(sessionService.lastSessionDurationSeconds / 60) of \(sessionService.durationMinutes) minutes"
        }
    }

    // MARK: - Script Line (third line; only on completed / early-exit)

    private var scriptText: String? {
        switch sessionService.phase {
        case .completed:
            return CopyBank.randomComplete()
        case .fitnessConsequenceCompleted, .fitnessConsequenceExpired:
            // Fitness terminal states already say what they need to in the
            // detail line. A script flourish here would feel decorative.
            return nil
        default:
            return earlyExitMessage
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

    // MARK: - Reveal Sequence

    /// Stages the two-phase reveal: hero word at 0.8s, then content at 2.2s.
    /// Fires audio + haptic on the wordRevealed transition for celebratory
    /// variants only (.completed and .fitnessConsequenceCompleted). Tithe-due
    /// and fitness-expired arrive in silence — these are debts being marked,
    /// not achievements being acknowledged.
    private func runRevealSequence() {
        // Reduce Motion: collapse to instant show. Fire the haptic + audio
        // immediately since the moment of arrival IS this render.
        if reduceMotion {
            wordRevealed = true
            contentRevealed = true
            playArrivalCueIfNeeded()
            return
        }

        withAnimation(.easeOut(duration: 0.8)) {
            wordRevealed = true
        }
        playArrivalCueIfNeeded()

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            guard isVisible else { return }
            withAnimation(.easeOut(duration: 0.7)) {
                contentRevealed = true
            }
        }
    }

    /// Light haptic + brief audio fire at the moment the hero word arrives,
    /// but only for variants that are completions in any sense. Tithe-due
    /// and fitness-expired terminal states stay silent.
    private func playArrivalCueIfNeeded() {
        switch sessionService.phase {
        case .completed, .fitnessConsequenceCompleted:
            TitheHaptics.tap()
            AudioService.shared.playSessionComplete()
        default:
            break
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
                // Immersive pair, not the adaptive one: this screen forces a dark
                // ground, so `TitheColors.accent` resolved to espresso (#2A2025) on
                // espressoDeepest (#151210) in Light Mode — ~1.3:1, leaving the label
                // floating with no button under it on the terminal screen of every
                // session (audit P0-7).
                .foregroundColor(TitheColors.immersiveAccentForeground)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 54)  // min, not fixed: AX text sizes wrap, never clip
                .background(TitheColors.immersiveAccent)
                .cornerRadius(TitheRadius.card)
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
