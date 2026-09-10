import SwiftUI

/// Part 2 plan 2, Task 2 (G3, G4, ruling B1: "one amount screen, two headlines"). Thin flow
/// over a pure screen, same shape as `RedesignAppSelectionFlow`: picks `AmountFutureScreen` or
/// `AmountCauseScreen` by `RedesignOnboardingPath`, seeds the shown value from the caller's
/// `initialValue`, and forwards Continue/Back straight through so the container decides what to
/// do with the chosen amount (`state.titheAmount = value; state.advance()`) and with Back
/// (`state.goBack()`) — this view owns no onboarding state of its own.
///
/// Ruling S1 (progress ledger, settled against plan 1b's Q2): `init`-only — no
/// `@EnvironmentObject`.
struct RedesignAmountFlow: View {
    let path: RedesignOnboardingPath
    let initialValue: Double
    let onContinue: (Double) -> Void
    let onBack: () -> Void

    init(
        path: RedesignOnboardingPath,
        initialValue: Double,
        onContinue: @escaping (Double) -> Void,
        onBack: @escaping () -> Void
    ) {
        self.path = path
        self.initialValue = initialValue
        self.onContinue = onContinue
        self.onBack = onBack
    }

    var body: some View {
        switch Self.screen(for: path) {
        case .future:
            AmountFutureScreen(initialValue: initialValue, primaryAction: onContinue, backAction: onBack)
        case .cause:
            AmountCauseScreen(initialValue: initialValue, primaryAction: onContinue, backAction: onBack)
        }
    }

    // MARK: pure

    enum AmountScreenKind { case future, cause }

    /// `.future` -> `.future`, `.philanthropy` -> `.cause`. `.fitness` never reaches `.amount`:
    /// `OnboardingState.nextScreen`'s `.appSelection` branch routes `selectedMethod == .wellbeing`
    /// to `.fitnessConfig` instead, so the container never constructs `RedesignAmountFlow` with
    /// `path == .fitness` in practice. Mapped here to `.future` anyway so the switch stays total
    /// rather than partial or a forced default — `RedesignAmountFlowTests` pins both halves of
    /// this: the mapping itself (`test_pathPicksScreen`) and that the container's own routing
    /// never asks for it (`test_fitnessNeverReachesTheAmountNode`).
    static func screen(for path: RedesignOnboardingPath) -> AmountScreenKind {
        switch path {
        case .future: return .future
        case .fitness: return .future // unreachable in practice — see doc comment above
        case .philanthropy: return .cause
        }
    }
}
