import SwiftUI

// MARK: - RedesignLedgerFlow
//
// Step 3, Task 16 (Q23): B7, one ledger for Home and Settings. The seam between the redesign
// `LedgerScreen` (`ObligationScreens.swift`) and the shipped ledger data: `ConsequenceStore
// .loadAllWithStatus()`, the same single-decode read `LedgerView` uses, mapped through
// `RedesignObligationMapping.ledgerRows`, never through `ObligationSurface` (the ledger shows
// EVERYTHING; only Home is surface-scoped). Every money row's destination is the ONE resolver's,
// `DestinationNaming.destination`, over the names Home reads.
//
// §8.19's unreadable rule: an undecodable blob never renders as a clean, empty ledger. It used to
// fall through to the shipped `LedgerView`; it now draws the redesign's own unreadable arm (P-146)
// with "Try again", which re-reads the store once (read-only).
//
// Read once, when the flow is created (`LedgerModel`, a `@StateObject`): the first frame already
// knows which of rows, empty or unreadable it is (the O6 fix: no empty first frame), and no store
// or Keychain read happens in a body.
struct RedesignLedgerFlow: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var onboardingState: OnboardingState
    @StateObject private var ledger = LedgerModel()

    var body: some View {
        let causeName = onboardingState.selectedCharity?.name
        let names = ledger.names
        let rows = RedesignObligationMapping.ledgerRows(.init(records: ledger.records, now: Date()) { method in
            DestinationNaming.destination(method: method, causeName: causeName,
                                          linkedAccountName: names.linkedDestinationLabel,
                                          memberName: names.memberDestinationName)
        })
        LedgerScreen(rows: rows,
                     state: Self.drawsUnreadable(isUnreadable: ledger.isUnreadable, rowCount: rows.count) ? .unreadable : .rows,
                     doneAction: { dismiss() },
                     tryAgainAction: { ledger.reload() })
            .titheRedesignPush()
    }

    /// Pure: the unreadable arm is the store's own verdict, never "no rows".
    ///
    /// *** NAMED MUTANT: flipping this to `rowCount == 0` dies. ***
    static func drawsUnreadable(isUnreadable: Bool, rowCount: Int) -> Bool {
        isUnreadable
    }

    /// The store and the stored names, read once at creation; `reload()` is "Try again".
    final class LedgerModel: ObservableObject {
        @Published private(set) var records: [ConsequenceRecord] = []
        @Published private(set) var isUnreadable = false
        let names: RedesignFulfillFlow.StoredNames

        init(names: RedesignFulfillFlow.StoredNames = .read()) {
            self.names = names
            reload()
        }

        func reload() {
            let status = ConsequenceStore().loadAllWithStatus()
            records = status.records
            isUnreadable = status.isUnreadable
        }
    }
}
