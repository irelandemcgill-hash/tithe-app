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
    /// Hunt #18 (2026-09-20). The cause picker that already ships (`SettingsView.swift:1005-1006`),
    /// presented in place of a rail call that cannot succeed. Not a money surface: choosing a
    /// cause writes the member's own setting and nothing else.
    @State private var isPresentingCausePicker = false

    var body: some View {
        let linkState = RedesignObligationMapping.fulfillLinkState(hasDestination: settlementService.hasLinkedDestination)
        let amount = LedgerNarrative.formatDollars(record.amountOrGoal)
        // Fix round 2 (F5a): resolve the two row VALUES once, with fallback, before handing them
        // to `fulfillRows` — a linked state must never render an empty "From"/"Into" just because
        // one Keychain role is missing while `hasLinkedDestination` (a different fact) says true.
        let memberDestinationName = OnboardingStore().loadDestinationName()
        let destinationFallback = memberDestinationName ?? onboardingState.destinationType.label.capitalized
        // Step 2 controller ruling (on D6): one label for the Into row AND the headline's
        // destination, read once here.
        let linkedDestinationLabel = RedesignObligationMapping.destinationLabel(for: LinkedAccountStore().loadDestination())
        let values = RedesignObligationMapping.fulfillRowValues(
            source: LinkedAccountStore().load().map {
                RedesignObligationMapping.accountLabel(institution: $0.institutionName, type: $0.accountType)
            },
            destination: linkedDestinationLabel,
            destinationFallback: destinationFallback
        )
        // Step 2 (rulings addendum 36, B4; D6). The headline's destination is the ONE resolver's,
        // over the record's own method and the same three names Home reads, read-only.
        let transferDestination = DestinationNaming.destination(
            method: record.method,
            causeName: onboardingState.selectedCharity?.name,
            linkedAccountName: linkedDestinationLabel,
            memberName: memberDestinationName
        )
        // Hunt #20 (2026-09-20). One resolver answers all five member-facing values, so the gift's
        // words and the transfer's words cannot drift apart across this call. `.future` and
        // `.wellbeing` take the arm that reproduces exactly what was passed here before.
        let copy = RedesignObligationMapping.fulfillCopy(
            method: record.method,
            amount: Int(record.amountOrGoal),
            // The member's own set cause, with the shipped Home's own fallback noun
            // (`HomeView.obligationNote`: `onboardingState.selectedCharity?.name ?? "your cause"`).
            destination: onboardingState.selectedCharity?.name ?? "your cause",
            linkState: linkState,
            rows: RedesignObligationMapping.fulfillRows(
                linkState: linkState,
                amount: amount,
                source: values.from
            ),
            transferDestination: transferDestination
        )
        FulfillScreen(
            linkState: linkState,
            amount: amount,
            rows: copy.rows,
            transferAction: claim,
            attestAction: attest,
            attestVisible: attestVisible,
            // Obligation plan 6 final-review fix (item 3): the shipped `FulfillSheet`'s own
            // VoiceOver string for this exact wait (`Tithe/Screens/LedgerView.swift:740`,
            // `.accessibilityLabel(isWorking ? "Checking for your transfer" : ctaLabel)`) — not
            // new copy. A sighted member still reads "I've made the transfer" at 0.5 opacity
            // (`.disabled(working)` below draws it inert); this only changes what VoiceOver says.
            workingLabel: working ? "Checking for your transfer" : nil,
            headlineOverride: copy.headline,
            subVisible: copy.sub != nil,
            footnoteVisible: copy.footnote != nil,
            ctaOverride: copy.cta,
            // U-12 (UX audit group 3, PROPOSAL). Future path only — a gift has no deadline in
            // code (FD-129(c)) and Fitness never reaches this screen at all
            // (`ObligationPolicy.state`, `.wellbeing` is always `.notAnObligation`).
            windowLabel: record.method == .future
                ? RedesignObligationMapping.daysLeftToMoveLabel(now: Date(), windowCloses: ObligationPolicy.windowCloses(for: record))
                : nil,
            destination: transferDestination
        )
        .disabled(working)
        .opacity(working ? 0.5 : 1)
        // Hunt #18 (2026-09-20). The picker the shipped Settings row already presents, reached
        // here because this is where the member asked to give and the cause is missing.
        .sheet(isPresented: $isPresentingCausePicker) {
            Screen9C_CharityPicker(settingsMode: true)
        }
        // Step 2, Task 8b: B4 is a SHEET now (`HomeView`, `.sheet(isPresented: $isPresentingFulfill)`),
        // not a push, so the push chrome (`titheRedesignPush()`: hide the shell's bar and the nav
        // bar for the life of a push) is not applied. A sheet covers the bar itself, and has no
        // navigation bar; the grabber is the way back. `dismiss()` in `claim()`/`attest()` below
        // dismisses the sheet, exactly as it popped the push.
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
        // Hunt #1, the mapping half (2026-09-20): the record's METHOD is the first door. FD-123(b)
        // was ruled for the Future path, and on a PHILANTHROPY obligation this control would let
        // one tap close a gift no charity received. The policy still allows the word
        // (`ObligationPolicy.attest` takes no method — a digest-pinned file, so the guard there is
        // Proposal 2, the founder's to convert); what this hides is the control a finger reaches.
        return RedesignObligationMapping.attestVisible(
            method: record.method,
            capability: settlementService.lastWitnessCapability,
            windowHasPassed: ObligationPolicy.windowHasPassed(for: record, now: Date()))
    }

    /// Hunt #18 (2026-09-20). A Philanthropy member with no cause set who taps to give reached
    /// `SettlementService.settle`, whose charity arm cannot open a donation flow without one and
    /// returns `.failed("Could not open donation flow")` (`SettlementService.swift:358-370`) —
    /// which Home renders as "Couldn't check just now.", a witness sentence about a check that
    /// never ran, with no route to the picker. Pure, and answered BEFORE the rail: the fact is
    /// known here, one layer earlier, so no money-path file is reached and none is edited.
    static func needsCauseBeforeGiving(method: TitheMethod, hasSelectedCharity: Bool) -> Bool {
        method == .cause && !hasSelectedCharity
    }

    /// "I've made the transfer" — the member's claim, never a settlement (Ruling H). Latched
    /// against a double-tap while the witness check is in flight, the same discipline
    /// `HomeView.obligationPrimaryAction` already keeps.
    private func claim() {
        guard !working else { return }
        // Hunt #18: the cause first, then the rail. `DonationStore` is the same stored fact
        // `SettlementService`'s charity arm reads through `donationService.selectedCharity`
        // (loaded from it at init, written alongside it by the picker,
        // `Screen6_Redirect.swift:213-214`) — read at TAP time, so returning from the picker and
        // tapping again goes through.
        if Self.needsCauseBeforeGiving(method: record.method,
                                       hasSelectedCharity: DonationStore().loadSelectedCharity() != nil) {
            TitheHaptics.action()
            isPresentingCausePicker = true
            return
        }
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
