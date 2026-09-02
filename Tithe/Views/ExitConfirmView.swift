import SwiftUI

// MARK: - ExitConfirmView (exitConfirm — core-loop rebuild Task 10,
// spec §4.7, gate 3 / the money gate of the exit chain)
//
// Shown when `SessionService.phase == .earlyExitConfirm` — reached only
// after `EarlyExitDecisionView`'s `HoldToConfirm` fires on a MONEY path
// (`confirmEarlyExit()` routes wellbeing to `.fitnessExitDecision` instead,
// before `.earlyExitConfirm` is ever set — unchanged this task, re-asserted
// in `SessionServiceTests`). Body fully replaced (file reused): the prior
// cream-ground "14 Exit confirm" (fixed/scrolling amount reveal, oxblood
// numeral, Every.org settlement copy) is gone; this is the dark money-gate
// screen the spec locks instead, and the amount is the FIRST time any
// dollar figure appears anywhere in the exit chain (commitUnlock is
// explicitly currency-free, spec §8).
//
// Nothing has moved yet. Two ways off this screen, and only these two:
//   - Filled "Move it and step away" → `TitheHaptics.moneyConfirm()` then
//     `sessionService.confirmTitheAndExit()` — the SAME point-of-no-return
//     call the prior "Confirm and step away" made, so its exact path into
//     `ConsequenceService`'s `.owed` recording (spec §8: the witness engine
//     is untouchable) is unchanged, call for call.
//   - Quiet "Go back" → `sessionService.reapplyShields()`, the same resume
//     path the prior "Go back" used.
struct ExitConfirmView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState

    var body: some View {
        ZStack {
            TitheDark.gateGround.ignoresSafeArea()
            ExitGateGrain()

            ExitGateBody {
                heroBlock
            } headline: {
                headlineText
            } controls: {
                controls
            }
        }
        .showThirds()
    }

    // Font retargeted `statement38` -> `title34Bold` (Task 18 review fix
    // round, Finding 1, 2026-09-01): verified directly against this
    // screen's own node (`node-exitConfirm.html` data-dc-tpl="79",
    // `font-weight:700;font-size:34px;letter-spacing:-0.03em`) — a real,
    // previously-unflagged weight-and-size defect (shipped 38px/regular/
    // untracked vs the node's 34px/700/-0.03em), the identical defect
    // class Task 18(a) found for sessionComplete's headline.
    private var headlineText: some View {
        Text(headline)
            .font(TitheType.title34Bold)
            .tracking(TitheType.Tracking.exitConfirmHeadline34)
            .foregroundColor(TitheDark.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 320)
    }

    // MARK: - Hero block (the amount + eyebrow, spec §4.7 / plan §3)
    //
    // This screen only ever renders a money path (see file header) — the
    // amount format matches every other money figure in this dark type
    // scale's family (`CopyBank.CommitReview.setValueMoney`,
    // `SessionSetupView.heroBigValueText`): whole dollars, no cents, since
    // the stake itself is set in whole-dollar steps (`StakeSliderModel`).
    private var heroBlock: some View {
        VStack(spacing: 12) {
            Text(amountText)
                .font(TitheType.display68)
                .tracking(TitheType.Tracking.display68)
                .monospacedDigit()
                .foregroundColor(TitheDark.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            Text(CopyBank.ExitConfirm.dueEyebrow)
                .textCase(.uppercase)
                .font(TitheType.eyebrow11)
                .tracking(TitheType.Tracking.eyebrow11)
                .foregroundColor(TitheDark.ink.opacity(0.52))
        }
        // One accessible element ("$25, your tithe is due") — same posture
        // `EarlyExitDecisionView.heroBlock`/`CommitUnlockView.heroBlock`
        // already take for their own eyebrow/value pairing.
        .accessibilityElement(children: .combine)
    }

    private var amountText: String {
        "$\(Int(onboardingState.titheAmount))"
    }

    // MARK: - Headline by path (spec §4.7 — TEMPLATE, live destination data)

    /// Enumerated exhaustively rather than `default:`-ed, same discipline
    /// `settleCopy` took in the prior implementation — a fourth method has
    /// to be given a line here instead of silently inheriting someone
    /// else's. `.wellbeing`/`.none` are unreachable (see file header): empty
    /// rather than invented, so a routing bug surfaces as a blank headline
    /// instead of a lie about where money is going.
    private var headline: String {
        switch onboardingState.selectedMethod {
        case .future:
            return CopyBank.ExitConfirm.futureHeadline(destination: onboardingState.destinationType.label)
        case .cause:
            let cause = onboardingState.selectedCharity?.name ?? "your cause"
            return CopyBank.ExitConfirm.causeHeadline(cause: cause)
        case .wellbeing, .none:
            return ""
        }
    }

    // MARK: - Controls (spec §4.7)
    //
    // The filled CTA renders sentence case (NOT `.textCase(.uppercase)`), a
    // deliberate deviation from every other filled pill in the core-loop
    // family (`CommitUnlockView.keepReclaimingCTA`, `EarlyExitDecisionView.
    // keepGoingCTA`, `ActiveSessionView.stayFocused`, all of which the v2
    // node itself renders in tracked caps) — founder-gate-2 §6 flagged this
    // exact screen's CTA as capped when the node renders "Move it and step
    // away" sentence case; verified directly against the node (fix-wave
    // micro-round, 2026-08-30). `SessionCompleteView.doneCTA` carries the
    // identical correction for the same reason. No CopyBank string changed
    // — the pin still holds "Move it and step away"; this is rendering-only.
    //
    // Font retargeted `ctaLabel15` -> `ctaLabel17` (Task 18(b), §L.1/§L.2,
    // 2026-09-01), PRIMARY pill only: the "All Flows" drop's own uniform
    // 17px/700/0.02em CTA grammar (`node-exitConfirm.html`
    // data-dc-tpl="261", "Move it and step away"). `goBackCTA` below stays
    // on `ctaLabel15` — it is the quiet secondary text button, which the
    // node renders smaller and unbolded, not this primary pill's role.

    private var controls: some View {
        VStack(spacing: 10) {
            Button {
                TitheHaptics.moneyConfirm()
                sessionService.confirmTitheAndExit()
            } label: {
                Text(CopyBank.ExitConfirm.moveAndStepAwayCTA)
                    .font(TitheType.ctaLabel17)
                    .tracking(TitheType.Tracking.ctaLabel17)
                    .foregroundColor(TitheDark.inkOnBlue)
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .background(TitheDark.blue, in: Capsule())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
            .accessibilityHint("Moves \(amountText) and ends your session")

            Button {
                TitheHaptics.tap()
                sessionService.reapplyShields()
            } label: {
                Text(CopyBank.ExitConfirm.goBackCTA)
                    .font(TitheType.ctaLabel15)
                    .foregroundColor(TitheDark.ink.opacity(0.78))
                    .padding(.vertical, 14)
                    .padding(.horizontal, 20)
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
            .accessibilityHint("Resumes the session")
        }
    }
}

// MARK: - Preview

#Preview {
    ExitConfirmView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
}
