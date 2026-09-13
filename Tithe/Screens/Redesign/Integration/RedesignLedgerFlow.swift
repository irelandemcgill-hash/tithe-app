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
struct RedesignLedgerFlow: View {
    @EnvironmentObject var onboardingState: OnboardingState
    @Environment(\.dismiss) private var dismiss

    @State private var rows: [RedesignLedgerRow] = []
    @State private var unreadable = false

    var body: some View {
        Group {
            if Self.showsShippedView(isUnreadable: unreadable, rowCount: rows.count) {
                // The shipped view keeps the shipped chrome untouched — it has no back chevron of
                // its own and relies entirely on the system nav bar's, which a blanket
                // `.toolbar(.hidden, for: .navigationBar)` over this whole `Group` would strand.
                LedgerView()
            } else {
                // Same iOS 26 floating-tab-bar and double-back-button fix as `RedesignFulfillFlow`
                // — a full push, same frame as the fixture route, so the shipped tab bar and the
                // system nav bar (behind this screen's OWN `TitheSessionChrome` back chevron) are
                // both hidden explicitly. Scoped to this branch only — see the shipped branch's
                // own comment above for why.
                LedgerScreen(rows: rows, doneAction: { dismiss() }, backAction: { dismiss() })
                    .toolbar(.hidden, for: .tabBar)
                    .toolbar(.hidden, for: .navigationBar)
            }
        }
        .onAppear {
            let status = ConsequenceStore().loadAllWithStatus()
            unreadable = status.isUnreadable
            rows = RedesignObligationMapping.ledgerRows(.init(
                records: status.records,
                now: Date(),
                destinationName: OnboardingStore().loadDestinationName() ?? onboardingState.destinationType.label,
                charityName: onboardingState.selectedCharity?.name
            ))
        }
    }

    /// *** NAMED MUTANT — flipping the body to `rowCount == 0` dies here. *** Pure so the
    /// unreadable-vs-empty branch is assertable without a render pass.
    static func showsShippedView(isUnreadable: Bool, rowCount: Int) -> Bool {
        isUnreadable
    }
}
