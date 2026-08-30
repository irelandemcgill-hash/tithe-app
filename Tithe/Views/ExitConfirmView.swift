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
            Color(hex: "1E1515").ignoresSafeArea()
            ExitGateGrain()

            GeometryReader { geo in
                VStack(spacing: 0) {
                    Spacer().frame(height: ExitGateLayout.topGap(screenHeight: geo.size.height))

                    heroBlock

                    Spacer().frame(height: 44)

                    Text(headline)
                        .font(TitheType.statement38)
                        .foregroundColor(TitheDark.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: 320)

                    Spacer() // the spring — pushes the controls to the bottom

                    controls
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 34)
        }
        .showThirds()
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

    private var controls: some View {
        VStack(spacing: 10) {
            Button {
                TitheHaptics.moneyConfirm()
                sessionService.confirmTitheAndExit()
            } label: {
                Text(CopyBank.ExitConfirm.moveAndStepAwayCTA)
                    .font(TitheType.ctaLabel15)
                    .tracking(TitheType.Tracking.ctaLabel15)
                    .textCase(.uppercase)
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
