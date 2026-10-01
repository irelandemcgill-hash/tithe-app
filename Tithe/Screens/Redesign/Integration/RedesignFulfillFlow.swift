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

    @State private var working: Bool = {
        #if DEBUG
        // Capture aid (DEBUG only): `-titheSeedSheetChecking` opens the seeded sheet mid-check,
        // so the checking state can be looked at; a real check returns too fast to capture.
        return ObligationSeed.startsChecking(arguments: ProcessInfo.processInfo.arguments)
        #else
        return false
        #endif
    }()
    /// Fix round 1 (controller ruling A): the refused state. Her B4 rule: "a failed check shows
    /// the P-98 notice inside the sheet". Raised by `claim()` or `attest()` on `.failed`, lowered only by the
    /// next attempt; closing the sheet discards it with the view. Shown once, then retired.
    @State private var checkFailed: Bool = {
        #if DEBUG
        // Capture aid (DEBUG only): `-titheSeedSheetRefused` opens the seeded sheet already
        // refused, since a simulator cannot make a real check fail on demand.
        return ObligationSeed.startsRefused(arguments: ProcessInfo.processInfo.arguments)
        #else
        return false
        #endif
    }()
    /// Hunt #18 (2026-09-20). The cause picker that already ships (`SettingsView.swift:1005-1006`),
    /// presented in place of a rail call that cannot succeed. Not a money surface: choosing a
    /// cause writes the member's own setting and nothing else.
    @State private var isPresentingCausePicker = false
    /// Step 3, Task 15 (Q20): the not-linked sheet's "Link the account" opens the onboarding link
    /// flow (the live bridge the onboarding container uses) in a sheet over this one.
    @State private var isPresentingLink = false
    @EnvironmentObject var bankService: BankConnectionService

    /// The stored names the sheet draws, read from the Keychain and the onboarding store.
    struct StoredNames: Equatable {
        /// Step 2 controller ruling (on D6): the linked destination's label, for the headline's
        /// destination through the resolver.
        var linkedDestinationLabel: String?
        var memberDestinationName: String?
        /// The linked source's plain label ("Chase Checking"), or nil when none is on record.
        var sourceLabel: String?

        static func read() -> StoredNames {
            StoredNames(
                linkedDestinationLabel: RedesignObligationMapping.destinationLabel(for: LinkedAccountStore().loadDestination()),
                memberDestinationName: OnboardingStore().loadDestinationName(),
                sourceLabel: LinkedAccountStore().load().map {
                    RedesignObligationMapping.accountLabel(institution: $0.institutionName, type: $0.accountType)
                }
            )
        }
    }

    /// Holds the names read once. A `@StateObject`, because its initial value is an autoclosure
    /// SwiftUI runs once per sheet identity; a `@State` initial value would be re-evaluated (the
    /// Keychain read again, then discarded) every time `HomeView` rebuilds the sheet's content.
    final class StoredNamesHolder: ObservableObject {
        @Published private(set) var names: StoredNames
        init(names: StoredNames = StoredNames.read()) { self.names = names }

        /// B4 review (2026-09-30): after the link sheet closes the names on record have changed (a
        /// destination was just linked), so the sheet reads them again, once, there; otherwise its
        /// headline and From row keep the generic pre-link names.
        func reload(_ read: () -> StoredNames = StoredNames.read) { names = read() }
    }

    /// Final review fix (2026-09-29), restructured in the re-review: the stores are read ONCE,
    /// when the sheet is created, the way `HomeView` caches its own two names in `refresh()`, and
    /// never in `body` (which re-evaluates on every state change, the check's included). Never
    /// optional, so the sheet can never draw blank: an earlier version read them in `.onAppear`
    /// on an empty `Group`, which need not fire.
    @StateObject private var storedNames = StoredNamesHolder()

    var body: some View {
        sheet(storedNames.names)
    }

    private func sheet(_ names: StoredNames) -> some View {
        let linkState = RedesignObligationMapping.fulfillLinkState(hasDestination: settlementService.hasLinkedDestination)
        let amount = LedgerNarrative.formatDollars(record.amountOrGoal)
        let memberDestinationName = names.memberDestinationName
        let linkedDestinationLabel = names.linkedDestinationLabel
        // Fix round 2 (F5a), narrowed in step 2 fix round 1: the From row never renders empty
        // while `hasLinkedDestination` (a different fact) says linked. The Into row is gone (her
        // sheet draws Amount and From), so only the source is resolved.
        let source = RedesignObligationMapping.fulfillSourceLabel(names.sourceLabel)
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
                source: source
            ),
            transferDestination: transferDestination
        )
        return FulfillScreen(
            linkState: linkState,
            amount: amount,
            rows: copy.rows,
            transferAction: claim,
            attestAction: attest,
            attestVisible: attestVisible,
            // Obligation plan 6 final-review fix (item 3): the shipped `FulfillSheet`'s own
            // VoiceOver string for this exact wait (`Tithe/Screens/LedgerView.swift:740`,
            // `.accessibilityLabel(isWorking ? "Checking for your transfer" : ctaLabel)`) — not
            // new copy. Fix round 1 (review finding 8): the sighted pill takes the glass pill's own
            // disabled treatment (`working`), and nothing else on the sheet dims.
            workingLabel: working ? "Checking for your transfer" : nil,
            working: working,
            // Ruling A: P-98 above the pill after a failed check, until the next attempt.
            notice: checkFailed ? CopyBank.Obligation.checkFailedNotice : nil,
            headlineOverride: copy.headline,
            subVisible: copy.sub != nil,
            footnoteVisible: copy.footnote != nil,
            footnoteOverride: copy.footnote,
            ctaOverride: copy.cta,
            // U-12 (UX audit group 3, PROPOSAL). Future path only — a gift has no deadline in
            // code (FD-129(c)) and Fitness never reaches this screen at all
            // (`ObligationPolicy.state`, `.wellbeing` is always `.notAnObligation`).
            windowLabel: record.method == .future
                ? RedesignObligationMapping.daysLeftToMoveLabel(now: Date(), windowCloses: ObligationPolicy.windowCloses(for: record))
                : nil,
            destination: transferDestination
        )
        // Fix round 2: `allowsHitTesting`, not `.disabled`. An inherited `.disabled` may dim
        // `TitheQuietLink` (a `.plain` button) under the 55% floor; the link and the rest of the
        // sheet keep their ink and simply take no taps while the check runs. The pill keeps its own
        // `enabled: !working` treatment, and `claim()`/`attest()` still guard on `working`.
        .allowsHitTesting(!working)
        // Fix round 1 (review finding 4): no swipe-down while the check is in flight. Here rather
        // than on HomeView's `.sheet`: `working` is this view's state, and the modifier governs the
        // sheet that presents it.
        .interactiveDismissDisabled(working)
        // Hunt #18 (2026-09-20). The picker the shipped Settings row already presents, reached
        // here because this is where the member asked to give and the cause is missing.
        .sheet(isPresented: $isPresentingCausePicker) {
            Screen9C_CharityPicker(settingsMode: true)
                .titheTypeCeiling()
        }
        // Step 3, Task 15 (Q20). Closing the link sheet re-renders this one, which re-reads the
        // link state (`settlementService.hasLinkedDestination`), so a completed link turns the
        // sheet into the linked B4.
        .sheet(isPresented: $isPresentingLink, onDismiss: { storedNames.reload() }) {
            B4LinkSheet(bankService: bankService, state: onboardingState) { isPresentingLink = false }
                .titheTypeCeiling()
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
        // Step 3, Task 15 (Q20): nothing linked, the primary is "Link the account" and opens the
        // link flow; a claim here would only come back `.needsRelink`.
        if Self.opensLink(method: record.method,
                          linkState: RedesignObligationMapping.fulfillLinkState(hasDestination: settlementService.hasLinkedDestination)) {
            TitheHaptics.action()
            isPresentingLink = true
            return
        }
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
        checkFailed = false
        TitheHaptics.action()
        Task { @MainActor in
            let result = await settlementService.settle(record: record, userId: authService.currentUser?.uid ?? "")
            working = false
            // Fix round 1 (controller ruling A): a failed check stays in the sheet and says P-98
            // there; every other result closes the sheet and reports, as before.
            if Self.keepsSheetOpen(after: result) {
                onResult(result)
                checkFailed = true
            } else {
                dismiss()
                onResult(result)
            }
        }
    }

    /// Step 3, Task 15 (Q20): a Future sheet with no destination linked links first.
    static func opensLink(method: TitheMethod, linkState: FulfillScreen.LinkState) -> Bool {
        method == .future && linkState == .notLinked
    }

    /// Ruling A, pure: only a failed check keeps B4 open (settled goes to H7, pending to H6, and
    /// every other result is Home's to state, unchanged).
    static func keepsSheetOpen(after result: SettlementService.SettleResult) -> Bool {
        if case .failed = result { return true }
        return false
    }

    /// "Confirm on my word" — Ruling C, only where the witness cannot structurally operate
    /// (`attestVisible` already gates whether this control renders at all).
    ///
    /// Final review fix (2026-09-29): `attestWithLiveCapability` can return `.failed`
    /// (`SettlementService.swift:278-280`), and Home's `applySheetResult` sends every `.failed` to
    /// `refresh()` alone, trusting the sheet to have said P-98. So the word takes the same branch as
    /// the claim: a failed check stays in the sheet with P-98; every other result closes it and
    /// reports. Only the dismissal (and the notice it implies) changed; the rail call did not.
    private func attest() {
        guard !working else { return }
        working = true
        checkFailed = false
        TitheHaptics.action()
        Task { @MainActor in
            let result = await settlementService.attestWithLiveCapability(record: record, userId: authService.currentUser?.uid ?? "")
            working = false
            if Self.keepsSheetOpen(after: result) {
                onResult(result)
                checkFailed = true
            } else {
                dismiss()
                onResult(result)
            }
        }
    }
}

// MARK: - B4LinkSheet (step 3, Task 15)

/// The onboarding link flow, reused as it stands (`RedesignOnboardingContainerView
/// .liveLinkAccountsFlow`): the same `RedesignLinkFlow` over a `LinkAccountsLiveBridge`, the same
/// restore-from-facts first step and the same `setLinked` writes. Only the ends differ: finishing
/// or backing out closes the sheet instead of advancing onboarding. No gated file is changed; the
/// bridge calls `BankConnectionService` exactly as onboarding does.
struct B4LinkSheet: View {
    @StateObject private var bridge: LinkAccountsLiveBridge
    @ObservedObject private var state: OnboardingState
    private let close: () -> Void

    @MainActor
    init(bankService: BankConnectionService, state: OnboardingState, close: @escaping () -> Void) {
        _bridge = StateObject(wrappedValue: LinkAccountsLiveBridge(bankService: bankService, state: state))
        self.state = state
        self.close = close
    }

    var body: some View {
        RedesignLinkFlow(
            bridge: bridge,
            liveBridge: bridge,
            initial: LinkFlowState(
                step: RedesignLinkFlowModel.initialStep(sourceLinked: state.linkedAccount != nil,
                                                        destinationLinked: state.linkedDestinationAccount != nil),
                destination: RedesignLinkMapping.destination(for: state.destinationType),
                sourceAccount: state.linkedAccount,
                destinationAccount: state.linkedDestinationAccount,
                isRequesting: false
            ),
            saveDestination: { type in state.destinationType = type },
            setLinked: { purpose, account in
                if purpose == .source { state.linkedAccount = account } else { state.linkedDestinationAccount = account }
            },
            onComplete: close,
            onBack: close
        )
    }
}
