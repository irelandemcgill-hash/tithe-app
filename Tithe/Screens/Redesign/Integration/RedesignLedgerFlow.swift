import SwiftUI

// MARK: - RedesignLedgerFlow
//
// Obligation plan (2026-09-13), Task 2. The seam between the redesign `LedgerScreen`
// (`ObligationScreens.swift`) and the shipped ledger data. Reads `ConsequenceStore
// .loadAllWithStatus()` on appear — the same single-decode read `LedgerView` itself uses — and
// maps through `RedesignObligationMapping.ledgerRows`, never through `ObligationSurface` (the
// ledger shows EVERYTHING regardless of which one record is the gating surface; only Home is
// surface-scoped).
//
// §8.19's unreadable rule holds here too: an undecodable blob must never render as a clean, empty
// ledger. `showsShippedView` keeps the shipped `LedgerView` for exactly that one case — its own
// unreadable copy is the one this node has no redesign equivalent for yet — and renders the
// redesign `LedgerScreen` otherwise, including a genuinely empty ledger (zero rows is a fact about
// the account, not an unreadable one).
//
// Obligation plan 6 final-review fix, item 6 (ruling O6's case, "now fixed"). Reading the store in
// `.onAppear` meant the FIRST FRAME always rendered an empty `LedgerScreen` — zero rows, not yet
// `unreadable` — even when the underlying blob was in fact unreadable, because `unreadable`'s own
// `@State` default (`false`) painted before `.onAppear` ran. `showsShippedView(isUnreadable: false,
// rowCount: 0)` is indistinguishable from a genuinely empty ledger, which is exactly the merge
// Do-Not #9 forbids. Reading once in `init` (`_rows`/`_unreadable` via `State(initialValue:)`)
// removes the empty first frame entirely — the very first render already knows which of the three
// states (rows, empty, unreadable) it is in.
//
// `onboardingState` (`destinationName`/`charityName`'s source) is an environment object and is not
// available inside `init`, so the two values are resolved at the call site instead, where
// `HomeView` already holds `onboardingState` directly (`HomeView.swift:101`), and passed in as
// plain parameters — the same shape `RedesignFulfillFlow` already takes its member-facing values
// in through (`amount`, `record`), not through its own environment reads inside `init`.
struct RedesignLedgerFlow: View {
    @Environment(\.dismiss) private var dismiss

    private let rows: [RedesignLedgerRow]
    private let unreadable: Bool

    init(destinationName: String, charityName: String?) {
        let status = ConsequenceStore().loadAllWithStatus()
        unreadable = status.isUnreadable
        rows = RedesignObligationMapping.ledgerRows(.init(
            records: status.records,
            now: Date(),
            destinationName: destinationName,
            charityName: charityName
        ))
    }

    var body: some View {
        Group {
            if Self.showsShippedView(isUnreadable: unreadable, rowCount: rows.count) {
                // The shipped view keeps the shipped chrome untouched — it has no back chevron of
                // its own and relies entirely on the system nav bar's, which a blanket
                // `.toolbar(.hidden, for: .navigationBar)` over this whole `Group` would strand.
                LedgerView()
            } else {
                // Same shared chrome as `RedesignFulfillFlow`/`RedesignDebtSettleFlow`
                // (`RedesignPushChrome.swift`) — a full push, same frame as the fixture route, so
                // the shipped tab bar and the system nav bar (behind this screen's OWN
                // `TitheSessionChrome` back chevron) are both hidden explicitly. Scoped to this
                // branch only — see the shipped branch's own comment above for why: it sits on the
                // inner `LedgerScreen`, not the enclosing `Group`, since the shipped `LedgerView`
                // branch needs the system nav bar left alone.
                // Fix plan A Task 2 (row A8): the shipped empty string, supplied here because the
                // screen file is router-only visual and may not name `CopyBank` itself.
                LedgerScreen(rows: rows, doneAction: { dismiss() }, backAction: { dismiss() },
                             emptyLine: CopyBank.Ledger.empty)
                    .titheRedesignPush()
            }
        }
    }

    /// *** NAMED MUTANT — flipping the body to `rowCount == 0` dies here. *** Pure so the
    /// unreadable-vs-empty branch is assertable without a render pass.
    static func showsShippedView(isUnreadable: Bool, rowCount: Int) -> Bool {
        isUnreadable
    }
}
