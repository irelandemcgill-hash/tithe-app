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
        // UI spec §12: the terminal leads with the duration itself — "2h
        // reclaimed" — rather than with "Complete." over a sentence restating it.
        // The spec offers "Complete." + "2h reclaimed" as an alternative and asks
        // for whichever avoids duplicated meaning; two lines that both announce
        // the same completion is the duplication, so the figure takes the
        // headline and the sentence beneath it goes (see `detailText`).
        case .completed:
            return Self.completedHeadline(seconds: sessionService.lastSessionDurationSeconds)
        // "Goal" was fitness-app vocabulary and stays out. The reason recorded here
        // used to be "Tithe doesn't have goals; it has debts and their resolution" —
        // SUPERSEDED by spec §4.1/§4.6 (2026-08-07/09). Tithe has redirections and
        // the gap that carries when one is not met; "debt" is the money framing the
        // fitness path was borrowing. "Cleared." survives the correction unchanged —
        // it names what happened to the obligation, final and factual.
        case .fitnessConsequenceCompleted: return "Cleared."
        // The gap carries. One word. No scolding, no narration of failure.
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
        // No detail line: the headline IS the figure now. The closing line of the
        // screen stays the script pool ("That time is yours.", "On the record.",
        // "Noted." …), which is where that register already lived and where it
        // still reads right — a fixed subline repeating one of the five would
        // print the same sentence twice on one screen.
        case .completed:
            return nil
        // Was "the deficit is closed." — accounting-of-shortfall vocabulary for a
        // redirection that completed. A member who met their goal inside the
        // earn-back window did not close a shortfall; movement went where they
        // committed it. §4.6: acknowledge the act, no ledger language for it.
        case .fitnessConsequenceCompleted:
            return "The movement landed. Nothing carries forward."
        // Was "the window closed. the debt extends." — partial progress stated as
        // failure, which §4.6 forbids outright. What the member DID deliver is
        // stated first, then what carries. Figures come from the debt that
        // `handleExpired` has already persisted.
        case .fitnessConsequenceExpired:
            return Self.expiredDetail(debt: FitnessDebtManager.loadStoredDebt())
        default:
            return Self.partialDetail(
                seconds: sessionService.lastSessionDurationSeconds,
                targetMinutes: sessionService.durationMinutes
            )
        }
    }

    // MARK: - Completed Headline (static for testability)

    /// The `.completed` headline — UI spec §12's "**2h reclaimed**".
    ///
    /// Static for the same reason `expiredDetail` below is: `heroWordText` is a
    /// private computed property on a `View` and nothing can reach it from a test.
    ///
    /// It REPLACES "Complete." plus "N minutes of focus earned back.". Two things
    /// went with that pair. "Earned back" is the register §12 retires — the time
    /// was reclaimed, which is the app's own word for it and the one every other
    /// surface uses. And the spoken minute count is gone in favour of the house
    /// duration format ("2h 30m" / "45m"), so the terminal figure and the hero
    /// figure are formatted by the same function rather than by two conventions
    /// that once disagreed at 60 minutes.
    static func completedHeadline(seconds: Int) -> String {
        "\(LedgerNarrative.formatDuration(seconds: seconds)) reclaimed"
    }

    // MARK: - Partial Detail (static for testability)

    /// The early-exit / tithe-due detail line, in §12's reclaimed register.
    ///
    /// Was "\(seconds / 60) of \(durationMinutes) minutes" — a bare fraction with
    /// no verb, in raw minutes, which at 95 minutes of a 120-minute window read
    /// "95 of 120 minutes" while every other surface in the app called the same
    /// stretch "1h 35m". The shape is §12's own worked form for a partial
    /// ("7,000 of 10,000 steps delivered."), and the noun is the one delta A4
    /// settles: time inside a valid session is reclaimed whether or not the
    /// session ran to its end.
    ///
    /// This changes only the WORDS. Which seconds count as reclaimed is task #40's
    /// question and is decided elsewhere; this line renders whatever the session
    /// service already handed it.
    static func partialDetail(seconds: Int, targetMinutes: Int) -> String {
        let elapsed = LedgerNarrative.formatDuration(seconds: seconds)
        let target = LedgerNarrative.formatDuration(seconds: targetMinutes * 60)
        return "\(elapsed) of \(target) reclaimed."
    }

    // MARK: - Expired Detail (static for testability)

    /// The `.fitnessConsequenceExpired` detail line — spec §4.6's *"partial progress
    /// is stated as delivered value, not as failure."*
    ///
    /// This screen has no App Group figures to read: `handleExpired` calls
    /// `CompoundFitnessGoal.clearKeys` on its way out. What it does leave is the
    /// `FitnessDebt` it just minted, which carries the target and the progress at the
    /// break — so the delivered figure and the carried figure come from the same
    /// record, and cannot disagree with the dashboard line reading the same debt.
    ///
    /// The carried clause reuses `FitnessExitDecisionView.carriedGapPhrase`, the same
    /// zero-skipping rule the decision screen uses. A member who met one metric of a
    /// compound goal is not asked to carry "0 steps" here either.
    ///
    /// A nil debt should not happen on this path — `handleExpired` persists before the
    /// phase changes — but a decode failure or a cleared App Group would produce one,
    /// and inventing figures for that case is worse than stating the mechanic.
    static func expiredDetail(debt: FitnessDebt?) -> String {
        guard let debt else { return "The window closed. The gap carries forward." }

        let unit = FitnessExitDecisionView.unitLabel(for: debt.goalType.rawValue)
        let secondaryUnit = debt.secondaryGoalType.map {
            FitnessExitDecisionView.unitLabel(for: $0.rawValue)
        }

        let delivered = FitnessExitDecisionView.progressPhrase(
            current: debt.completedProgress,
            target: debt.originalGoal,
            unit: unit,
            secondaryCurrent: debt.secondaryCompletedProgress,
            secondaryTarget: debt.secondaryOriginalGoal,
            secondaryUnit: secondaryUnit
        )

        guard let carried = FitnessExitDecisionView.carriedGapPhrase(
            primaryGap: debt.carriedDailyGap,
            primaryUnit: unit,
            secondaryGap: debt.secondaryCarriedDailyGap,
            secondaryUnit: secondaryUnit
        ) else {
            return "\(delivered) delivered. Nothing carries forward."
        }

        return "\(delivered) delivered. \(carried) a day carries for the next \(FitnessDebt.carryForwardDays) days."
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
        case .wellbeing:
            // Was "Your fitness goal is logged." — the two money paths named a
            // DESTINATION and the fitness path named a filing cabinet. §4.4's
            // reflective register and the onboarding sublabel it ports
            // (CopyBank…redirectSublabel(.wellbeing)) both say where it goes.
            return "Your movement goes into the body you're building."
        case .cause:
            return "Your \(amount) goes to charity."
        }
    }

    // MARK: - Reveal Sequence

    /// Stages the two-phase reveal: hero word at 0.8s, then content at 2.2s.
    /// Fires one arrival cue on the `wordRevealed` transition — the same cue for
    /// every terminal. See `arrivalCue(for:)`.
    private func runRevealSequence() {
        // Reduce Motion: collapse to instant show. Fire the haptic + audio
        // immediately since the moment of arrival IS this render.
        if reduceMotion {
            wordRevealed = true
            contentRevealed = true
            playArrivalCue()
            return
        }

        withAnimation(.easeOut(duration: 0.8)) {
            wordRevealed = true
        }
        playArrivalCue()

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            guard isVisible else { return }
            withAnimation(.easeOut(duration: 0.7)) {
                contentRevealed = true
            }
        }
    }

    // MARK: - Ceremony Parity (spec §4.6)

    /// What the moment of arrival sounds and feels like.
    ///
    /// Named as a value rather than played inline so the POLICY — which terminals get
    /// a cue, and which cue — can be asserted without a device.
    enum ArrivalCue: Equatable {
        /// The app noticed. Soft haptic, quiet definitive tone. Every terminal.
        case acknowledgment
        /// Fanfare — the success haptic and the completion chime, which is what the
        /// two "good" terminals fired before this change.
        ///
        /// Nothing returns it today. It is kept because the change below is flagged
        /// for a founder veto: restoring the old behaviour is `return .celebration`
        /// for those two phases, and the test that pins the ruling only means
        /// something if there is another answer it could have given.
        case celebration
    }

    /// **BEHAVIOUR CHANGE — flagged for a deliberate look (surface-lane, 2026-08-09).**
    ///
    /// This screen used to fire a success haptic + the completion chime for
    /// `.completed` and `.fitnessConsequenceCompleted` only. "Carried." and "Your
    /// tithe is due." arrived in total silence, on the stated reasoning that "these
    /// are debts being marked, not achievements being acknowledged."
    ///
    /// Spec §4.6 is that the app notices the act and never congratulates. A cue that
    /// fires only on the two good endings is congratulation — and its ABSENCE on the
    /// other two is a judgement passed by omission, which is the same law read from
    /// the other side. So the cue is now uniform, and uniform in the quiet direction:
    /// every terminal gets one subtle acknowledgment, and no terminal gets fanfare.
    ///
    /// The tone changes for the two terminals that already had one. `playSessionComplete`
    /// (system 1025, the "New Mail"-style chime) is gone from this screen;
    /// `playConsequenceAcknowledged` (system 1033, "Tock" — documented in `AudioService`
    /// as "acknowledges that a real transfer or donation just landed; does not
    /// celebrate it") is what plays instead. Levelling UP — giving a carried gap the
    /// completion chime — would have congratulated a member for a gap, which is worse
    /// than the asymmetry it replaced.
    ///
    /// Kept in its own commit so it can be reverted alone if the walk disagrees.
    ///
    /// TWO WAYS TO UNDO IT, and they are not equivalent:
    ///   • RECOMMENDED — `return .celebration` for `.completed` and
    ///     `.fitnessConsequenceCompleted`. One line, and the suite stays at its
    ///     current count. `testEveryTerminalGetsTheSameArrivalCue` goes red, which is
    ///     the test doing its job: it is asking whether the exception is intended.
    ///   • FULL `git revert` of the ceremony commit — this also removes that test, so
    ///     the same commit must lower `MIN_IOS_TESTS` in `scripts/ship-check.sh` by 1
    ///     or the gate fails the floor check on a count that dropped for a legitimate
    ///     reason.
    static func arrivalCue(for phase: SessionPhase) -> ArrivalCue {
        // Deliberately not a switch. Every terminal this screen renders is treated
        // identically, and a switch would be an invitation to add the exception back
        // one case at a time — which is how the previous asymmetry accumulated.
        _ = phase
        return .acknowledgment
    }

    private func playArrivalCue() {
        switch Self.arrivalCue(for: sessionService.phase) {
        case .acknowledgment:
            TitheHaptics.tap()
            AudioService.shared.playConsequenceAcknowledged()
        case .celebration:
            TitheHaptics.success()
            AudioService.shared.playSessionComplete()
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
