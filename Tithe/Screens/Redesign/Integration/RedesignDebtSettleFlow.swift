import SwiftUI

// MARK: - RedesignDebtSettleFlow
//
// Obligation plan (2026-09-13), Task 2. The seam between the redesign `ObDebtSettleScreen`
// (`ObligationScreens.swift`) and the member's own carried-debt facts. FD-6 (whether "Give
// instead" may route a Future Tithe to a cause) is founder-gated and NOT answered here: both
// choices only `dismiss()` — this view calls no `FitnessDebtManager` mutator and no
// `DonationService` (pinned, `RedesignObligationFlowPinTests
// .test_theDebtSettleFlowWritesNothingOnEitherChoice`). The deck's selection lives in
// `ObDebtSettleScreen`'s own local `@State`; nothing here even learns which card is showing until
// "Continue" is tapped, and then it only closes the sheet.
struct RedesignDebtSettleFlow: View {
    @Environment(\.dismiss) private var dismiss

    let debt: FitnessDebt

    var body: some View {
        let values = RedesignObligationMapping.debtValues(
            debt: debt,
            titheAmount: OnboardingStore().loadTitheAmount() ?? TitheAmountPolicy.floor
        )
        ObDebtSettleScreen(
            carryValue: values.carry,
            giveValue: values.give,
            eyebrow: RedesignObligationMapping.carriedEyebrow(days: HomeView.daysCarried(debt, now: Date())),
            continueAction: { _ in dismiss() },
            backAction: { dismiss() }
        )
        // Same iOS 26 floating-tab-bar and double-back-button fix as `RedesignFulfillFlow`/
        // `RedesignLedgerFlow`.
        .toolbar(.hidden, for: .tabBar)
        .toolbar(.hidden, for: .navigationBar)
    }
}
