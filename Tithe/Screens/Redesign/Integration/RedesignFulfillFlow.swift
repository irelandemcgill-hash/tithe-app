import SwiftUI

// MARK: - RedesignFulfillFlow
//
// Obligation plan (2026-09-13), Task 2. The seam between the redesign `FulfillScreen`
// (`ObligationScreens.swift`, router-only visual — no service, no money symbol) and the shipped
// money path. `claim()` and `attest()` reach the rail through the SAME two entry points
// `HomeView.obligationPrimaryAction`/`obligationAttest` already call — `settlementService.settle
// (record:userId:)` and `settlementService.attestWithLiveCapability(record:userId:)` — this view
// adds no new symbol to the rail (pinned, `RedesignObligationFlowPinTests
// .test_theClaimAndTheAttestMakeExactlyTheShippedCalls`). `onResult` hands the outcome back to
// `HomeView.applyObligationResult`, unchanged — the store re-resolve, the notice, `refresh()` all
// stay exactly where they were.
//
// Controller ruling R-b: the shipped `LinkedAccount.displayName` carries a masked "•••4289"
// suffix; the node draws the plain "Chase Checking" pair, so the row source/destination strings
// go through `RedesignObligationMapping.accountLabel(institution:type:)` rather than
// `displayName`.
struct RedesignFulfillFlow: View {
    @EnvironmentObject var settlementService: SettlementService
    @EnvironmentObject var authService: AuthService
    /// Fix round 2 (F5a): the destination-name fallback source when `.linked` is true but
    /// `LinkedAccountStore().loadDestination()` is nil (a stale/partial Keychain state).
    @EnvironmentObject var onboardingState: OnboardingState
    @Environment(\.dismiss) private var dismiss

    let record: ConsequenceRecord
    let onResult: (SettlementService.SettleResult) -> Void

    @State private var working = false

    var body: some View {
        let linkState = RedesignObligationMapping.fulfillLinkState(hasDestination: settlementService.hasLinkedDestination)
        let amount = LedgerNarrative.formatDollars(record.amountOrGoal)
        // Fix round 2 (F5a): resolve the two row VALUES once, with fallback, before handing them
        // to `fulfillRows` — a linked state must never render an empty "From"/"Into" just because
        // one Keychain role is missing while `hasLinkedDestination` (a different fact) says true.
        let destinationFallback = OnboardingStore().loadDestinationName() ?? onboardingState.destinationType.label.capitalized
        let values = RedesignObligationMapping.fulfillRowValues(
            source: LinkedAccountStore().load().map {
                RedesignObligationMapping.accountLabel(institution: $0.institutionName, type: $0.accountType)
            },
            destination: LinkedAccountStore().loadDestination().map {
                RedesignObligationMapping.accountLabel(institution: $0.institutionName, type: $0.accountType)
            },
            destinationFallback: destinationFallback
        )
        FulfillScreen(
            linkState: linkState,
            amount: amount,
            rows: RedesignObligationMapping.fulfillRows(
                linkState: linkState,
                amount: amount,
                source: values.from,
                destination: values.into
            ),
            transferAction: claim,
            attestAction: attest,
            backAction: { dismiss() },
            attestVisible: attestVisible,
            // Obligation plan 6 final-review fix (item 3): the shipped `FulfillSheet`'s own
            // VoiceOver string for this exact wait (`Tithe/Screens/LedgerView.swift:740`,
            // `.accessibilityLabel(isWorking ? "Checking for your transfer" : ctaLabel)`) — not
            // new copy. A sighted member still reads "I've made the transfer" at 0.5 opacity
            // (`.disabled(working)` below draws it inert); this only changes what VoiceOver says.
            workingLabel: working ? "Checking for your transfer" : nil
        )
        .disabled(working)
        .opacity(working ? 0.5 : 1)
        // Plan 7 Task 0: the shared chrome `RedesignLedgerFlow`/`RedesignDebtSettleFlow` also
        // apply — see `RedesignPushChrome.swift` for the iOS 26 floating-tab-bar and
        // double-back-button reasoning this replaces.
        .titheRedesignPush()
    }

    /// The live rule (Ruling C via `RedesignObligationMapping.attestVisible`), overridden true
    /// only for the two seeded fulfill nodes (fix round 1, F4) — an offline capture can never
    /// produce a real witness capability, so the live rule would always hide "Confirm on my word"
    /// there and the seeded capture could never match its fixture (whose own default is `true`).
    /// The live rule stands for every other case, seeded or not.
    private var attestVisible: Bool {
        #if DEBUG
        if ObligationSeed.forcesAttestVisible(arguments: ProcessInfo.processInfo.arguments) { return true }
        #endif
        // FD-123(b), PROPOSED 2026-09-19: past the obligation's own window no
        // transfer can be witnessed, so the word is the only route left and the
        // policy allows it (`ObligationPolicy.attest`). Read at render time from
        // the record's own `triggeredAt`; no clock of this view's own.
        return RedesignObligationMapping.attestVisible(
            capability: settlementService.lastWitnessCapability,
            windowHasPassed: ObligationPolicy.windowHasPassed(for: record, now: Date()))
    }

    /// "I've made the transfer" — the member's claim, never a settlement (Ruling H). Latched
    /// against a double-tap while the witness check is in flight, the same discipline
    /// `HomeView.obligationPrimaryAction` already keeps.
    private func claim() {
        guard !working else { return }
        working = true
        TitheHaptics.action()
        Task { @MainActor in
            let result = await settlementService.settle(record: record, userId: authService.currentUser?.uid ?? "")
            working = false
            dismiss()
            onResult(result)
        }
    }

    /// "Confirm on my word" — Ruling C, only where the witness cannot structurally operate
    /// (`attestVisible` already gates whether this control renders at all).
    private func attest() {
        guard !working else { return }
        working = true
        TitheHaptics.action()
        Task { @MainActor in
            let result = await settlementService.attestWithLiveCapability(record: record, userId: authService.currentUser?.uid ?? "")
            working = false
            dismiss()
            onResult(result)
        }
    }
}
