import SwiftUI

// MARK: - RedesignConsequenceClaimFlow
//
// Step 3, Task 10 (her rulings Q13, Q25; register section T addendum 45). The seam between the
// redesign consequence screen that ACTS (E4 Future's claim) and the
// shipped money path. It reaches the rail through ONE call, the same entry point the B4 sheet uses
// (`RedesignFulfillFlow.claim`): `settlementService.settle(record:userId:)`. No gated file is
// edited; the record is READ from the store the way Home reads it, at tap time.
//
// Results are routed as B4 routes them: a failed check stays on E4 and says P-98 there; a claim
// with no destination account stays and says the link instruction (Home's own words for
// `.needsRelink`); every other result closes the cover and Home renders the record's truth
// (pending is H6, settled is H7).
//
// U7 (her ruling 2): offline, E4 draws P-153 and no claim; nothing is queued.
struct RedesignConsequenceClaimFlow: View {
    enum Kind: Equatable { case futureClaim }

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

    /// The ONE call into the rail, the B4 sheet's own entry point. The service and the user id are
    /// captured at tap time.
    private static func settle(_ record: ConsequenceRecord, service: SettlementService,
                               userId: String) async -> SettlementService.SettleResult {
        await service.settle(record: record, userId: userId)
    }
}
