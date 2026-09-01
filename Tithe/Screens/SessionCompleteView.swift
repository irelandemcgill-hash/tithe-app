import SwiftUI

// MARK: - SessionCompleteView (sessionComplete — core-loop rebuild Task 11,
// spec §4.8 "Reclaimed in full")
//
// Outcome screen shown after a session ends — natural completion OR any of
// the other three terminal phases (`SessionPhase.isTerminal`: `.completed`,
// `.earlyExit`, `.fitnessConsequenceCompleted`, `.fitnessConsequenceExpired`).
// Presented via fullScreenCover from `HomeView` (unchanged this task).
//
// BODY FULLY REPLACED (file reused, per the brief's own framing) — the prior
// centered immersive-dark two-phase reveal (hero word at t=0.8s, detail/
// script/Return at t=2.2s) is gone. This is the full-bleed editorial-
// statement screen spec §4.8 locks instead: `sessionCompleteGround`'s photo
// (Task 5's slot, mounted here) behind a bottom-up scrim, `SuedeGrain` at
// 0.055 (the same mechanism `ExitGateGrain` gave the exit gates, Task 10),
// and a LEFT-ALIGNED headline/sub pair whose top edge anchors at
// `Thirds.lower` — explicitly EXEMPT from the centered "decision" layout
// `ExitGateBody` gives commitUnlock/exitPending/exitConfirm (spec §4.8: "left-
// aligned, exempt from decision layout").
//
// SERVICE WIRING KEPT, unchanged: the CTA's dismiss path
// (`sessionService.returnToIdle()`), the `.fitnessConsequenceExpired` detail
// branch (`expiredDetail`, reading `FitnessDebtManager.loadStoredDebt()`),
// and every other terminal's obligation handoff (`detailText`/
// `earlyExitMessage`) — only `.completed`'s headline and sub are spec-locked
// to NEW verbatim copy (§4.8); the other three terminals keep their existing,
// already-reviewed lines (`Cleared.` / `Carried.` / `Your tithe\nis due.`).
//
// Completion is STATED, never celebrated (§8) — no confetti, no exclamation,
// no celebratory motion. The prior two-stage 0.8s/2.2s reveal existed to
// stage a much larger content set (hero word, detail, script, Worthy Habits,
// Return); this screen's much smaller content (headline+sub, one CTA) gets
// one quiet fade instead, through `TitheAnimation.motion` (respects Reduce
// Motion by construction). `arrivalCue(for:)`/`playArrivalCue()` — the single
// uniform acknowledgment haptic+tone every terminal gets, per the Ceremony
// Parity ruling below — are UNCHANGED.
//
// Vocabulary completion (spec §5, same task): `expiredDetail`'s no-debt
// fallback moves from "The window closed. The gap carries forward." to
// `CopyBank.SessionComplete.expiredFallback` ("The time closed. The gap
// carries forward.") — the second-to-last member-facing "window" string in
// the app (the last is the Screen Time permission line, `CopyBank
// .ScreenTimeFailure.cancelledHeadline`, fixed in the same commit).

struct SessionCompleteView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// One quiet fade for the whole content stack. Not staged in two phases
    /// (see file header) — this screen's content no longer needs it.
    @State private var contentRevealed = false

    // MARK: - Body

    var body: some View {
        ZStack {
            EditorialImageView(slot: .sessionCompleteGround)
                .ignoresSafeArea()

            ExitGateGrain()

            SessionCompleteBody {
                headlineBlock
            } controls: {
                doneButton
            }
            .opacity(contentRevealed ? 1 : 0)
            .accessibilityHidden(!contentRevealed)
        }
        .onAppear(perform: reveal)
        .showThirds()
    }

    // MARK: - Headline + sub block (spec §4.8 — left-aligned, Thirds.lower)

    private var headlineBlock: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(headlineText)
                .font(TitheType.sessionCompleteHeadline38)
                .tracking(TitheType.Tracking.sessionCompleteHeadline38)
                .foregroundColor(TitheDark.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            subBlock
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// `.completed` renders the ONE spec-locked sub line (§4.8, verbatim).
    /// Every other terminal renders its existing `detailText` (the fact —
    /// what carried, what landed) above its existing `scriptText` (the quiet
    /// reflective line — `earlyExitMessage`), italicized per the house rule
    /// that italic is the only sanctioned emphasis register. Both are the
    /// SAME computed properties the pre-rebuild body rendered; only the
    /// `.completed` case's content changed.
    @ViewBuilder
    private var subBlock: some View {
        switch sessionService.phase {
        case .completed:
            Text(CopyBank.SessionComplete.sub)
                .font(TitheType.body17)
                .foregroundColor(TitheDark.ink80)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: Self.subMeasure, alignment: .leading)
        default:
            VStack(alignment: .leading, spacing: 8) {
                if let detailText {
                    Text(detailText)
                        .font(TitheType.body17)
                        .foregroundColor(TitheDark.ink80)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let scriptText {
                    Text(scriptText)
                        .italic()
                        .font(TitheType.body17)
                        .foregroundColor(TitheDark.ink70)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: Self.subMeasure, alignment: .leading)
        }
    }

    /// ≈30ch measure at 17pt (spec §4.8) — the same fixed-point convention
    /// every other measure-constrained body line in this file family uses
    /// (`CommitReviewView`'s 280pt band caption, this screen's own prior
    /// 280pt script line).
    private static let subMeasure: CGFloat = 280

    // MARK: - Headline text (by phase)

    private var headlineText: String {
        switch sessionService.phase {
        // UI spec §12: the terminal leads with the duration itself — "2h
        // reclaimed." — spec §4.8 adds the trailing period this task locks.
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

    // MARK: - Detail line (fact — every terminal except .completed)

    private var detailText: String? {
        switch sessionService.phase {
        // No detail line: the sub IS the spec-locked line now (§4.8).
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

    // MARK: - Script line (quiet reflective line — every terminal except
    // .completed and the two fitness terminals)

    private var scriptText: String? {
        switch sessionService.phase {
        // Was `CopyBank.randomComplete()` — a rotating script line. Spec §4.8
        // fixes the natural-completion sub to ONE verbatim line instead; see
        // `subBlock`. The pool itself is retained (CopyBank's do-not-delete
        // convention), just unreferenced from this screen now.
        case .completed:
            return nil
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

    // MARK: - Completed Headline (static for testability)

    /// The `.completed` headline — spec §4.8's "{duration} reclaimed.".
    ///
    /// Static for the same reason `expiredDetail` below is: `headlineText` is
    /// a private computed property on a `View` and nothing can reach it from
    /// a test. Formats through `TitheType.fmtDur` (the dark-scale duration
    /// formatter every core-loop screen shares) rather than
    /// `LedgerNarrative.formatDuration` directly — the two are pinned
    /// identical (`CoreLoopPhaseTests`), and `fmtDur` is this screen's own
    /// interface per the task brief.
    static func completedHeadline(seconds: Int) -> String {
        CopyBank.SessionComplete.headline(duration: TitheType.fmtDur(seconds))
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
    /// `CopyBank.SessionComplete.expiredFallback` (spec §5 vocabulary completion)
    /// replaced "The window closed. The gap carries forward." here.
    static func expiredDetail(debt: FitnessDebt?) -> String {
        guard let debt else { return CopyBank.SessionComplete.expiredFallback }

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

    // MARK: - Reveal (one quiet fade — §8: stated, never celebrated)

    private func reveal() {
        withAnimation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion: reduceMotion)) {
            contentRevealed = true
        }
        playArrivalCue()
    }

    // MARK: - Ceremony Parity (spec §4.6) — UNCHANGED by this task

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

    // MARK: - Done Button (spec §4.8)
    //
    // Sentence case ("Done"), not `.textCase(.uppercase)` — the v2 node
    // renders this filled CTA sentence case, same deliberate deviation
    // `ExitConfirmView.moveAndStepAwayCTA` documents (founder-gate-2 §6,
    // verified against the node, fix-wave micro-round 2026-08-30). No
    // CopyBank string changed — rendering-only.
    //
    // Font retargeted `ctaLabel15` -> `ctaLabel17` (Task 18(b), §L.1/§L.2,
    // 2026-09-01): this is a primary filled pill, the node's own 17px/700/
    // 0.02em CTA grammar (`node-sessionComplete.html` data-dc-tpl="261").

    private var doneButton: some View {
        Button(action: {
            sessionService.returnToIdle()
        }) {
            Text(CopyBank.SessionComplete.doneCTA)
                .font(TitheType.ctaLabel17)
                .tracking(TitheType.Tracking.ctaLabel17)
                .foregroundColor(TitheDark.inkOnBlue)
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(TitheDark.blue, in: Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
        .accessibilityHint("Returns to Home")
    }
}

// MARK: - SessionCompleteBody (spec §4.8 layout scaffold — Task 11)
//
// sessionComplete's OWN scaffold, not `ExitGateBody`: the two shapes diverge
// on every axis that matters — `ExitGateBody` centers a hero figure/eyebrow
// pair at the exit chain's own upper-third anchor with TWO controls (filled +
// quiet); this screen left-aligns a headline/sub pair with its TOP edge at
// `Thirds.lower` and carries ONE control ("Done"). Forcing this into
// `ExitGateBody`'s shape would mean overriding more of it than it would
// share — the brief's own
// "reuse it if it fits... else a minimal fallback" calls this out explicitly.
// The AX5 `ScrollView` fallback below mirrors `ExitGateBody.accessibilityLayout`
// exactly (same 2026-07-06 QA finding it guards against: a fixed layout that
// neither scrolls nor shrinks silently clips content at accessibility sizes).
private struct SessionCompleteBody<Content: View, Controls: View>: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let content: Content
    let controls: Controls

    init(@ViewBuilder content: () -> Content, @ViewBuilder controls: () -> Controls) {
        self.content = content()
        self.controls = controls()
    }

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            accessibilityLayout
        } else {
            standardLayout
        }
    }

    // MARK: - Standard layout (headline's TOP edge at Thirds.lower, spec §4.8)

    private var standardLayout: some View {
        GeometryReader { geo in
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: geo.size.height * Thirds.lower)

                content

                Spacer() // the spring — pushes the CTA to the bottom

                controls
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 32)
        .padding(.bottom, 34)
    }

    // MARK: - Accessibility-size fallback (AX5 reachability)

    private var accessibilityLayout: some View {
        GeometryReader { geo in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    content

                    Spacer().frame(height: 32)

                    controls
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(minHeight: geo.size.height)
                .padding(.horizontal, 32)
                .padding(.vertical, 34)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

// MARK: - Preview

#Preview {
    SessionCompleteView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
}
