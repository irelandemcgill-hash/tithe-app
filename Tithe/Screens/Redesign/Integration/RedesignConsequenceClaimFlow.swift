import SwiftUI
import Combine

// MARK: - RedesignConsequenceClaimFlow
//
// Step 3, Tasks 10 and 11 (her rulings Q13, Q14, Q25; register section T addendum 45). The seam
// between the two redesign consequence screens that ACT (E4 Future's claim, E5's gift) and the
// shipped money path. It reaches the rail through ONE call, the same entry point the B4 sheet uses
// (`RedesignFulfillFlow.claim`): `settlementService.settle(record:userId:)`. No gated file is
// edited; the record is READ from the store the way Home reads it.
//
// B3 fix round (controller rulings, 2026-09-30):
// - E4 routes its result as B4 does. A failed check stays with P-98; a withdrawn match stays with
//   Home's withdrawn notice (the record is outstanding again, so the claim stays valid); every
//   other result closes the cover AND is handed to Home through `Relay`, where
//   `HomeView.applyObligationResult` (the path B4's results reach) states it: `.needsRelink`
//   becomes H2's link instruction with its working "Link" CTA, `.pendingWitness` gives H6 its
//   capability line and Ruling C's "Confirm on my word" route.
// - E5's "Give now" only records the gift and closes the cover. `TitheApp` starts it from the
//   cover's `onDismiss` (`startPendingGift`), so the donation cover is asked to present only
//   after this one is gone; a `.failed` result reaches Home's notice through `Relay`.
//
// U7 (her ruling 2): offline, E4 draws P-153 and no claim; nothing is queued.
struct RedesignConsequenceClaimFlow: View {
    enum Kind: Equatable { case futureClaim, giftIncomplete }

    let kind: Kind
    let amountLabel: String
    let destinationLabel: String
    /// Closes the cover and returns Home (the shipped acknowledgement, passed in by the chain).
    let finish: () -> Void

    @EnvironmentObject private var settlementService: SettlementService
    @EnvironmentObject private var authService: AuthService
    @ObservedObject private var reachability = ReachabilityMonitor.shared
    @State private var working = false
    @State private var notice: String?
    @State private var isPresentingCausePicker = false

    var body: some View {
        switch kind {
        case .futureClaim:
            ConsequenceConfirmScreen(
                amountLabel: amountLabel,
                destinationLabel: destinationLabel,
                variant: .claim,
                isOnline: reachability.isOnline,
                notice: notice,
                working: working,
                claimAction: claim,
                laterAction: finish
            )
            .allowsHitTesting(!working)
        case .giftIncomplete:
            GiftIncompleteScreen(
                amountLabel: amountLabel,
                destinationLabel: destinationLabel,
                giveAction: give,
                laterAction: finish
            )
            // Hunt #18's picker, as B4 presents it: a gift with no cause set goes to the picker.
            .sheet(isPresented: $isPresentingCausePicker) {
                Screen9C_CharityPicker(settingsMode: true)
                    .titheTypeCeiling()
            }
        }
    }

    // MARK: - Pure rules (pinned without a view)

    /// The record the member is acting on: the newest one of this method that is still open.
    static func actionableRecord(records: [ConsequenceRecord], method: TitheMethod, now: Date) -> ConsequenceRecord? {
        records
            .filter { $0.method == method && ObligationPolicy.state(of: $0, now: now) == .outstanding }
            .max { $0.triggeredAt < $1.triggeredAt }
    }

    /// The newest record of a method, whatever its state (E4 Philanthropy draws a completed gift).
    static func newestRecord(records: [ConsequenceRecord], method: TitheMethod) -> ConsequenceRecord? {
        records.filter { $0.method == method }.max { $0.triggeredAt < $1.triggeredAt }
    }

    enum Route: Equatable {
        case close
        case stay(notice: String)
    }

    /// B4's routing (`RedesignFulfillFlow.keepsSheetOpen`, `HomeView.applyObligationResult`): a
    /// failed check stays with P-98; a withdrawn match stays with Home's withdrawn notice (the
    /// record is outstanding again, so the claim is still the member's to make); everything else
    /// closes and Home states it (the relay).
    static func route(after result: SettlementService.SettleResult) -> Route {
        switch result {
        case .failed: return .stay(notice: CopyBank.Obligation.checkFailedNotice)
        case .withdrawn: return .stay(notice: CopyBank.Obligation.withdrawnNotice)
        default: return .close
        }
    }

    // MARK: - The hand-off to Home and to the cover's dismissal

    /// A result for Home to state on its own surface, and the gift E5 asked for. In memory only;
    /// nothing here is persisted or sent.
    ///
    /// DATED CORRECTION 2026-09-30 (B3 fix re-review): this was a `@Published` property that Home
    /// re-read inside `.onReceive`. `@Published` emits in `willSet`, before the value is stored, so
    /// the re-read saw nil and the real value sat undelivered until a later, unrelated report. A
    /// `PassthroughSubject` delivers the value itself and stores nothing, so nothing can surface
    /// late. Home receives through `titheReceivesConsequenceResults` (below).
    @MainActor
    final class Relay {
        static let shared = Relay()

        /// Home receives each result as it is reported and applies it through
        /// `applyObligationResult`.
        let results = PassthroughSubject<SettlementService.SettleResult, Never>()
        /// The gift E5's "Give now" recorded; `startPendingGift` takes it once the cover is gone.
        private(set) var pendingGift: ConsequenceRecord?

        func report(_ result: SettlementService.SettleResult) { results.send(result) }

        func requestGift(_ record: ConsequenceRecord) { pendingGift = record }

        func takePendingGift() -> ConsequenceRecord? {
            defer { pendingGift = nil }
            return pendingGift
        }

        /// A new consequence cover starts clean: a gift queued by an earlier presentation that
        /// never reached its `onDismiss` can never start on a later, unrelated dismissal.
        func clearPendingGift() { pendingGift = nil }
    }

    /// Whether a queued gift is still the member's to give when the cover is gone: the same record,
    /// still open in the store (a stale or already-settled gift is dropped, not started).
    static func giftStillOpen(_ gift: ConsequenceRecord, records: [ConsequenceRecord], now: Date) -> Bool {
        actionableRecord(records: records, method: .cause, now: now)?.id == gift.id
    }

    // MARK: - Actions

    /// "I've made the transfer": the member's claim, never a settlement (Ruling H). Latched while
    /// the check runs.
    private func claim() {
        guard !working, reachability.isOnline else { return }
        guard let record = Self.actionableRecord(records: ConsequenceStore().loadAll(), method: .future, now: Date()) else {
            finish()   // nothing open to claim; Home states whatever the store holds
            return
        }
        working = true
        notice = nil
        let service = settlementService
        let userId = authService.currentUser?.uid ?? ""
        Task { @MainActor in
            let result = await Self.settle(record, service: service, userId: userId)
            working = false
            switch Self.route(after: result) {
            case .stay(let words):
                notice = words
            case .close:
                Relay.shared.report(result)
                finish()
            }
        }
    }

    /// "Give now": records the gift and closes the cover. The gift itself starts in the cover's
    /// `onDismiss` (`startPendingGift`), never while this cover is still up.
    private func give() {
        if RedesignFulfillFlow.needsCauseBeforeGiving(method: .cause,
                                                       hasSelectedCharity: DonationStore().loadSelectedCharity() != nil) {
            isPresentingCausePicker = true
            return
        }
        if let record = Self.actionableRecord(records: ConsequenceStore().loadAll(), method: .cause, now: Date()) {
            Relay.shared.requestGift(record)
        }
        finish()
    }

    /// Called from the consequence cover's `onDismiss` in `TitheApp`: the cover is gone, so the
    /// donation cover can present. A failed open reaches Home's notice through the relay.
    @MainActor
    static func startPendingGift(service: SettlementService, userId: String) {
        guard let record = Relay.shared.takePendingGift(),
              giftStillOpen(record, records: ConsequenceStore().loadAll(), now: Date()) else { return }
        Task { @MainActor in
            let result = await settle(record, service: service, userId: userId)
            if case .failed = result { Relay.shared.report(result) }
        }
    }

    /// The ONE call into the rail, the B4 sheet's own entry point.
    private static func settle(_ record: ConsequenceRecord, service: SettlementService,
                               userId: String) async -> SettlementService.SettleResult {
        await service.settle(record: record, userId: userId)
    }

    // MARK: - The records the screens draw

    /// Read once, when the cover mounts: E4 and E5 draw the record's own amount, not the member's
    /// current Tithe amount (B3 fix round, minor).
    final class RecordsHolder: ObservableObject {
        let records: [ConsequenceRecord]
        init(records: [ConsequenceRecord] = ConsequenceStore().loadAll()) { self.records = records }
    }
}

// MARK: - Home's receiver

/// The one way a view receives the relay's results: the DELIVERED value, applied once.
struct ConsequenceResultReceiver: ViewModifier {
    let apply: (SettlementService.SettleResult) -> Void

    func body(content: Content) -> some View {
        content.onReceive(RedesignConsequenceClaimFlow.Relay.shared.results) { result in
            apply(result)
        }
    }
}

extension View {
    /// `HomeView` applies each result E4 or E5 reports through `applyObligationResult`.
    func titheReceivesConsequenceResults(_ apply: @escaping (SettlementService.SettleResult) -> Void) -> some View {
        modifier(ConsequenceResultReceiver(apply: apply))
    }
}
