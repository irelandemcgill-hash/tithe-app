import SwiftUI

// MARK: - RedesignConsequenceClaimFlow
//
// Step 3, Tasks 10 and 11 (her rulings Q13, Q14, Q25; register section T addendum 45). The seam
// between the two redesign consequence screens that ACT (E4 Future's claim, E5's gift) and the
// shipped money path. It reaches the rail through ONE call, the same entry point the B4 sheet uses
// (`RedesignFulfillFlow.claim`): `settlementService.settle(record:userId:)`. No gated file is
// edited; the record is READ from the store the way Home reads it, at tap time.
//
// Results are routed as B4 routes them: a failed check stays on E4 and says P-98 there; a claim
// with no destination account stays and says the link instruction (Home's own words for
// `.needsRelink`); every other result closes the cover and Home renders the record's truth
// (pending is H6, settled is H7). E5 closes the cover FIRST and then opens the gift, so the
// donation cover (hosted on its own background node in `TitheApp`) is never asked to present over
// this one.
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
                working: working,
                giveAction: give,
                laterAction: finish
            )
            // Hunt #18's picker, as B4 presents it: a gift with no cause set goes to the picker.
            .sheet(isPresented: $isPresentingCausePicker) {
                Screen9C_CharityPicker(settingsMode: true)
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

    enum Route: Equatable {
        case close
        case stay(notice: String)
    }

    /// B4's routing (`RedesignFulfillFlow.keepsSheetOpen` and `HomeView.applyObligationResult`):
    /// a failed check stays with P-98; no destination account stays with the link instruction;
    /// everything else closes and Home states the record.
    static func route(after result: SettlementService.SettleResult) -> Route {
        switch result {
        case .failed: return .stay(notice: CopyBank.Obligation.checkFailedNotice)
        case .needsRelink: return .stay(notice: CopyBank.Obligation.linkInstruction)
        default: return .close
        }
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
            case .stay(let words): notice = words
            case .close: finish()
            }
        }
    }

    /// "Give now": the gift the B4 sheet opens, after this cover has closed.
    private func give() {
        guard !working else { return }
        if RedesignFulfillFlow.needsCauseBeforeGiving(method: .cause,
                                                       hasSelectedCharity: DonationStore().loadSelectedCharity() != nil) {
            isPresentingCausePicker = true
            return
        }
        guard let record = Self.actionableRecord(records: ConsequenceStore().loadAll(), method: .cause, now: Date()) else {
            finish()
            return
        }
        working = true
        finish()
        let service = settlementService
        let userId = authService.currentUser?.uid ?? ""
        Task { @MainActor in
            _ = await Self.settle(record, service: service, userId: userId)
        }
    }

    /// The ONE call into the rail, the B4 sheet's own entry point. The service and the user id are
    /// captured at tap time, so a cover that closes first (E5) never reads its environment late.
    private static func settle(_ record: ConsequenceRecord, service: SettlementService,
                               userId: String) async -> SettlementService.SettleResult {
        await service.settle(record: record, userId: userId)
    }
}
