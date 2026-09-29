import XCTest
@testable import Tithe

private func obligationRecord(settledAt: Date? = nil, claimedAt: Date? = nil,
                              witnessedTransactionID: String? = nil,
                              attestedAt: Date? = nil) -> ConsequenceRecord {
    ConsequenceRecord(id: UUID(), triggeredAt: Date(timeIntervalSince1970: 1_800_000_000),
                      method: .future, amountOrGoal: 25, goalType: nil, outcome: .owed,
                      settledAt: settledAt, claimedAt: claimedAt,
                      witnessedTransactionID: witnessedTransactionID, attestedAt: attestedAt)
}

/// SEAM: every input that can be true at once → exactly one Home layout.
/// Spec §8.21 fixes the precedence; the comp's `homeState` enum names the
/// ten layouts. A resolver bug here is a member seeing the wrong screen —
/// the reflective heart showing reflection during a shield failure.
final class HomeStateResolverTests: XCTestCase {

    func testPrecedenceHoldsForEveryPairwiseConflict() {
        // Rows: (inputs, expected state). Build inputs where BOTH candidates
        // are true; assert the higher-precedence one wins.
        let outstanding = ObligationSurface.outstanding(obligationRecord(), othersCount: 0)
        let lapsed = ObligationSurface.lapsed(obligationRecord(), othersCount: 0)
        let pending = ObligationSurface.pending(obligationRecord(claimedAt: Date()))
        let recede = ObligationSurface.settledRecede(obligationRecord(settledAt: Date()), attested: false)
        let rows: [(HomeInputs, HomeState, String)] = [
            (.init(shieldFailure: true, obligation: outstanding), .shieldFailure,
             "critical failure outranks an outstanding action"),
            (.init(obligation: outstanding, sessionActive: true), .active,
             "Slice 5: a gating obligation never displaces the RUNNING session — it gates the NEXT one; the End-early control must survive"),
            (.init(obligation: lapsed, sessionActive: true), .active,
             "a window closing mid-session (foreground maintenance) must not eat the active cover"),
            (.init(obligation: outstanding, startingSoonMinutes: 5), .outstandingAction,
             "a member action outranks starting-soon"),
            (.init(sessionActive: true, startingSoonMinutes: 5), .active,
             "active outranks starting-soon"),
            (.init(startingSoonMinutes: 5, justReclaimed: true), .startingSoon,
             "starting-soon outranks the just-reclaimed state"),
            (.init(obligation: pending, justReclaimed: true), .reclaimed,
             "just-reclaimed outranks transfer-verification"),
            (.init(obligation: pending, upcomingSession: .stub), .transferPending,
             "verification outranks the upcoming-session card"),
            (.init(obligation: recede, upcomingSession: .stub), .transferSettled,
             "a newly settled transfer outranks the upcoming-session card"),
            (.init(upcomingSession: .stub), .upcoming,
             "an upcoming session outranks the default entry"),
            (.init(), .idle, "nothing true → default session entry"),
        ]
        for (inputs, expected, why) in rows {
            XCTAssertEqual(HomeStateResolver.resolve(inputs), expected, why)
        }
    }

    func testUnreadableAndEmptyAreStatesOfTheRecordNotThePage() {
        // §8.19/§8.18: unreadable/empty govern the RECORD section, not the
        // whole page — an active session still renders during an unreadable
        // ledger. Resolver returns them only when no operational state holds.
        XCTAssertEqual(HomeStateResolver.resolve(.init(ledgerUnreadable: true)), .unreadable)
        XCTAssertEqual(HomeStateResolver.resolve(.init(noHistory: true)), .empty)
        XCTAssertEqual(HomeStateResolver.resolve(.init(sessionActive: true, ledgerUnreadable: true)), .active,
                       "operational state outranks record trouble; the record section shows the trouble inline")
    }

    /// Findings H9: an unreadable record outranks the settled and upcoming cards read from
    /// that same store; a pending transfer (member action in flight) still outranks it.
    func testUnreadableOutranksUpcomingAndSettled() {
        let recede = ObligationSurface.settledRecede(obligationRecord(settledAt: Date()), attested: true)
        XCTAssertEqual(HomeStateResolver.resolve(.init(obligation: recede, upcomingSession: .stub, ledgerUnreadable: true)),
                       .unreadable)
        XCTAssertEqual(HomeStateResolver.resolve(.init(upcomingSession: .stub, ledgerUnreadable: true)), .unreadable)
        XCTAssertEqual(HomeStateResolver.resolve(.init(obligation: .pending(obligationRecord(claimedAt: Date())),
                                                       ledgerUnreadable: true)),
                       .transferPending, "pending still outranks unreadable")
    }

    func testUnreadableOutranksEmptyWhenBothHold() {
        // §8.19: a record we can't read must never impersonate a legitimate
        // empty account — when both hold, "can't read" wins. (The empty↔
        // unreadable confusion is audit history; this row is its tripwire.)
        XCTAssertEqual(HomeStateResolver.resolve(.init(ledgerUnreadable: true, noHistory: true)), .unreadable,
                       "an unreadable record is not an empty record")
    }

    func testCarriedStandingIsOrthogonalToTheState() {
        // fitnessStanding (none/carried/settled/alert) is a SECTION, not a
        // page state — carried renders high on the page in any non-critical
        // state.
        let r = HomeStateResolver.resolve(.init(fitnessStanding: .carried))
        XCTAssertEqual(r, .idle, "standing does not change the page state")
    }

    /// Task 1: the Day-10 escalation (`.alert`) is still just a section, same
    /// as `.carried` above — the resolver ignores `fitnessStanding` entirely
    /// regardless of which non-`.none` case it holds.
    func testAlertStandingIsAlsoOrthogonalToTheState() {
        let r = HomeStateResolver.resolve(.init(fitnessStanding: .alert))
        XCTAssertEqual(r, .idle, "the Day-10 escalation does not change the page state either")
    }

    func testTheSurfaceDrivesTheTransferStates() {
        // The tripwire fired: the engine landed (Slice 4) and TransferEngineGate
        // is gone. The three transfer states now come from ObligationSurface
        // and nowhere else.
        XCTAssertEqual(HomeStateResolver.resolve(.init(obligation: .outstanding(obligationRecord(), othersCount: 0))),
                       .outstandingAction)
        XCTAssertEqual(HomeStateResolver.resolve(.init(obligation: .lapsed(obligationRecord(), othersCount: 0))),
                       .outstandingAction, "lapsed renders the outstanding card — plain fact, same card (S5-4)")
        XCTAssertEqual(HomeStateResolver.resolve(.init(obligation: .pending(obligationRecord(claimedAt: Date())))),
                       .transferPending)
        XCTAssertEqual(HomeStateResolver.resolve(.init(obligation: .settledRecede(obligationRecord(settledAt: Date()), attested: true))),
                       .transferSettled)
        XCTAssertEqual(HomeStateResolver.resolve(.init(obligation: .none)), .idle)
    }
}
