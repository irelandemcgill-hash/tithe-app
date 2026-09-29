#if DEBUG
import Foundation

/// Obligation plan (2026-09-13), Task 2 (ruling R-a/R-b n/a here; the seed itself touches no
/// money-path file). `-titheSeedObligation <node>` writes the REAL records (and, for the linked
/// fulfill node, the real Keychain-backed accounts) the named node needs, through the SAME public
/// entry points the app itself writes through (`ConsequenceStore.append`, `LinkedAccountStore
/// .save(_:role:)`) — never a display fake. Home's live resolver then renders the node because the
/// facts are real, the same "seed the store, not the screen" discipline `TITHE_OBLIGATION_STATE`
/// (`OnboardingState.swift`) already established; this is its launch-ARGUMENT sibling, parsed the
/// same way `HomeSeed.node(arguments:)` parses `-titheSeedHome`.
///
/// `obDebtSettle` seeds NOTHING itself: the debt comes from the existing `-titheSeedHomeDebtDays`
/// launch argument (`HomeSeed.debtDays`, read in `HomeView.refresh()`), passed alongside this one
/// by the capture script. This node's only job is to tell `HomeView` to present the destination
/// once the debt is in place — see `HomeView.refresh()`'s DEBUG block.
enum ObligationSeed {
    /// `clearAccounts` (fix round 2, F5b) is a clearing-only pseudo-node: it seeds no record, only
    /// wipes both Keychain roles — see `apply(to:node:)`'s unconditional clear, which runs for
    /// every node including this one. Drives the capture script's own end-of-run cleanup via
    /// `-titheSeedObligation clearAccounts`.
    ///
    /// Step 2, Task 8b: `fulfillLapsed` is H2b's sheet: the lapsed record with both accounts
    /// linked, and B4 opened from it, so "Confirm on my word" draws by the LIVE rule (the seven
    /// days have passed) rather than by `forcesAttestVisible`.
    static let nodes: [String] = ["fulfillLinked", "fulfillNotLinked", "fulfillLapsed", "ledger", "obDebtSettle", "obLapsed", "clearAccounts"]

    /// Pure parser: the node named after `-titheSeedObligation`, or nil when absent or
    /// unrecognized — `HomeSeed.node(arguments:)`'s own "no crash on a bad seed" discipline.
    /// Step 2 fix round 1 (review finding 5): the fulfill seeds open B4 once per launch. Without
    /// this, every `HomeView.refresh()` (a result, a scene change) opened the sheet again.
    static var hasOpenedFulfill = false

    /// Step 2 fix round 1: `-titheSeedSheetRefused` draws B4's refused state (P-98 above the pill)
    /// for a capture. Reads nothing, writes nothing.
    static func startsRefused(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedSheetRefused")
    }

    /// Step 2 fix round 2: `-titheSeedSheetChecking` draws B4 mid-check (the pill in its working
    /// treatment). Reads nothing, writes nothing.
    static func startsChecking(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedSheetChecking")
    }

    static func node(arguments: [String]) -> String? {
        guard let name = arguments.value(after: "-titheSeedObligation"), nodes.contains(name) else { return nil }
        return name
    }

    /// Fix round 1 (F4). The fixture route's `FulfillScreen` default (`attestVisible: Bool =
    /// true`) always draws "Confirm on my word"; the live rule
    /// (`RedesignObligationMapping.attestVisible`) correctly hides it once no witness capability
    /// has been checked yet — which an offline capture can never produce — so the two fulfill
    /// seeds could never `cmp` byte-identical against their fixture on that one control. True for
    /// exactly those two nodes; the live rule stands for every other seed, including no seed.
    static func forcesAttestVisible(arguments: [String]) -> Bool {
        switch node(arguments: arguments) {
        case "fulfillLinked", "fulfillNotLinked": return true
        default: return false
        }
    }

    /// Applied once from `OnboardingState`'s DEBUG init, mirroring `TITHE_OBLIGATION_STATE`'s own
    /// call site. `state` is threaded through only to set `selectedCharity` for the `ledger`
    /// node's cause row — never read for anything money-path shaped.
    static func apply(to state: OnboardingState, node: String) {
        let store = ConsequenceStore()
        let now = Date()
        // Fix round 2 (F5b): the Keychain survives `simctl uninstall`, so a stale linked account
        // from an EARLIER seeding (most often `fulfillLinked`'s own pair) leaked into a later
        // seed's render — measured on the live route: a `fulfillNotLinked`-shaped record rendered
        // LINKED with a real "From" and an empty "Into" because only the source role survived.
        // Clear both roles before any node-specific write, unconditionally, so a seeded launch
        // never inherits a leftover account — including for `obDebtSettle`/`obLapsed`/`ledger`/
        // `clearAccounts`, which save no account of their own and previously left whatever the
        // Keychain already held untouched.
        LinkedAccountStore().clear(role: .source)
        LinkedAccountStore().clear(role: .destination)
        // Step 2, Task 8b (measured): `LinkedAccountStore.load()` falls back to the pre-role legacy
        // Keychain entry and migrates it to `.source`, so a legacy entry left on the simulator
        // turned `fulfillNotLinked` into a half-linked sheet (a From row, no destination). The
        // store's own full clear takes the legacy key and its App Group mirror too.
        LinkedAccountStore().clear()
        switch node {
        case "fulfillLinked":
            store.append(outstandingRecord(now: now))
            saveLinkedPair()
        case "fulfillNotLinked":
            store.append(outstandingRecord(now: now))
        case "fulfillLapsed":
            store.append(lapsedRecord(now: now))
            saveLinkedPair()
        case "ledger":
            // The ledger's cause row ("$10 to American Red Cross") names a cause — the member's
            // own set one, the same field `LedgerInputs.charityName` reads. Not a curated charity
            // (`Charity.curated`'s five are a different five), so it is set directly here.
            state.selectedCharity = Charity(name: "American Red Cross", category: "Disaster Relief", everyOrgSlug: "american-red-cross")
            for record in ledgerFixtureRecords(now: now) { store.append(record) }
        case "obDebtSettle":
            break   // `-titheSeedHomeDebtDays` supplies the debt; see the type doc above.
        case "obLapsed":
            store.append(lapsedRecord(now: now))
        case "clearAccounts":
            break   // the unconditional clear above is this node's entire job.
        default:
            break
        }
    }

    /// The fixture's linked pair, "Chase Checking" into "Chase Savings" (her v2 sheet's own names).
    private static func saveLinkedPair() {
        LinkedAccountStore().save(
            LinkedAccount(institutionName: "Chase", accountName: "Checking", accountMask: "4021", accountType: "checking"),
            role: .source
        )
        LinkedAccountStore().save(
            LinkedAccount(institutionName: "Chase", accountName: "Savings", accountMask: "7734", accountType: "savings"),
            role: .destination
        )
    }

    // MARK: - Records

    /// One outstanding $25 Future obligation, triggered an hour ago — the `fulfill` node's own
    /// figure (`ScreenFixtures.futureAmountLabel`, "$25").
    private static func outstandingRecord(now: Date) -> ConsequenceRecord {
        ConsequenceRecord(
            id: UUID(), triggeredAt: now.addingTimeInterval(-3_600), method: .future,
            amountOrGoal: 25, goalType: nil, outcome: .owed
        )
    }

    /// A window closed ten days ago with nothing seen — well past `WitnessRule.windowDays` (7)
    /// and `ObligationPolicy.witnessLaunchDate` (2026-08-23), so it reads `.lapsed` from any
    /// capture date on or after this branch's own 2026-09-13 cut.
    private static func lapsedRecord(now: Date) -> ConsequenceRecord {
        let triggeredAt = now.addingTimeInterval(-10 * 86_400)
        return ConsequenceRecord(
            id: UUID(), triggeredAt: triggeredAt, method: .future, amountOrGoal: 25, goalType: nil,
            outcome: .owed, claimedAt: triggeredAt
        )
    }

    /// The five records `RedesignObligationMappingTests
    /// .test_ledgerRowsReproduceTheFiveFixtureRowsInTheShippedOrder` already pins, reproduced
    /// against REAL dates so the seeded ledger capture is byte-identical to the static fixture
    /// route: fixed 2026-08-02/09/14/18 calendar dates (their states never depend on "now" — see
    /// each case below) plus one live "now minus two hours" record for the pending row, which
    /// DOES depend on "now" and is why this is a func, not a stored constant.
    private static func ledgerFixtureRecords(now: Date) -> [ConsequenceRecord] {
        let calendar = Calendar(identifier: .gregorian)
        func aug(_ day: Int) -> Date {
            calendar.date(from: DateComponents(
                timeZone: TimeZone(identifier: "America/New_York"), year: 2026, month: 8, day: day, hour: 12
            ))!
        }
        let pendingAt = now.addingTimeInterval(-2 * 3_600)
        return [
            // Lapsed: claimed, never settled, window (7 days) long closed by any real capture date.
            ConsequenceRecord(id: UUID(), triggeredAt: aug(2), method: .future, amountOrGoal: 25, goalType: nil,
                              outcome: .owed, claimedAt: aug(2)),
            // On your word: attested where the witness could not operate (Ruling C).
            ConsequenceRecord(id: UUID(), triggeredAt: aug(9), method: .cause, amountOrGoal: 10, goalType: nil,
                              outcome: .completed, settledAt: aug(9), attestedAt: aug(9)),
            // Settled: a fitness obligation never owes money — `settledAt` alone is what reads it
            // "Settled" for a `.wellbeing` record (`RedesignObligationMapping.ledgerStatus`).
            ConsequenceRecord(id: UUID(), triggeredAt: aug(14), method: .wellbeing, amountOrGoal: 1_500,
                              goalType: .steps, outcome: .completed, settledAt: aug(14)),
            // Verified: a witnessed settlement, no attestation.
            ConsequenceRecord(id: UUID(), triggeredAt: aug(18), method: .future, amountOrGoal: 25, goalType: nil,
                              outcome: .completed, settledAt: aug(18), claimedAt: aug(18)),
            // Pending: claimed two hours ago, window still open — "Opened 2 hours ago".
            ConsequenceRecord(id: UUID(), triggeredAt: pendingAt, method: .future, amountOrGoal: 25, goalType: nil,
                              outcome: .owed, claimedAt: pendingAt),
        ]
    }
}
#endif
