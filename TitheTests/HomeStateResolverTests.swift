import XCTest
@testable import Tithe

/// SEAM: every input that can be true at once → exactly one Home layout.
/// Spec §8.21 fixes the precedence; the comp's `homeState` enum names the
/// ten layouts. A resolver bug here is a member seeing the wrong screen —
/// the reflective heart showing reflection during a shield failure.
final class HomeStateResolverTests: XCTestCase {

    func testPrecedenceHoldsForEveryPairwiseConflict() {
        // Rows: (inputs, expected state). Build inputs where BOTH candidates
        // are true; assert the higher-precedence one wins.
        let rows: [(HomeInputs, HomeState, String)] = [
            (.init(shieldFailure: true, pendingTransferAction: true), .shieldFailure,
             "critical failure outranks an outstanding action"),
            (.init(pendingTransferAction: true, sessionActive: true), .outstandingAction,
             "a member action outranks the active session display"),
            (.init(sessionActive: true, startingSoonMinutes: 5), .active,
             "active outranks starting-soon"),
            (.init(startingSoonMinutes: 5, justReclaimed: true), .startingSoon,
             "starting-soon outranks the just-reclaimed state"),
            (.init(justReclaimed: true, transferPending: true), .reclaimed,
             "just-reclaimed outranks transfer-verification"),
            (.init(transferPending: true, transferSettled: true), .transferPending,
             "awaiting verification outranks the settled celebration"),
            (.init(transferPending: true, upcomingSession: .stub), .transferPending,
             "verification outranks the upcoming-session card"),
            (.init(transferSettled: true, upcomingSession: .stub), .transferSettled,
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

    func testUnreadableOutranksEmptyWhenBothHold() {
        // §8.19: a record we can't read must never impersonate a legitimate
        // empty account — when both hold, "can't read" wins. (The empty↔
        // unreadable confusion is audit history; this row is its tripwire.)
        XCTAssertEqual(HomeStateResolver.resolve(.init(ledgerUnreadable: true, noHistory: true)), .unreadable,
                       "an unreadable record is not an empty record")
    }

    func testCarriedStandingIsOrthogonalToTheState() {
        // fitnessStanding (none/carried/settled) is a SECTION, not a page
        // state — carried renders high on the page in any non-critical state.
        let r = HomeStateResolver.resolve(.init(fitnessStanding: .carried))
        XCTAssertEqual(r, .idle, "standing does not change the page state")
    }

    func testEngineGatedTransferStatesAreUnreachableFromProductionInputsToday() {
        // The self-transfer engine (§8.8–§8.10's real data) is not built.
        // Production wiring reads the three transfer inputs ONLY through
        // TransferEngineGate — constants, false. This pins that: flip a gate
        // constant and this test fails, which is the tripwire that the engine
        // landed (or that someone faked its output). Absence, not fabrication.
        XCTAssertFalse(TransferEngineGate.pendingTransferAction,
                       "outstanding-action input is a false constant until the engine lands")
        XCTAssertFalse(TransferEngineGate.transferPending,
                       "transfer-pending input is a false constant until the engine lands")
        XCTAssertFalse(TransferEngineGate.transferSettled,
                       "transfer-settled input is a false constant until the engine lands")
        let production = HomeInputs(
            pendingTransferAction: TransferEngineGate.pendingTransferAction,
            transferPending: TransferEngineGate.transferPending,
            transferSettled: TransferEngineGate.transferSettled
        )
        XCTAssertEqual(HomeStateResolver.resolve(production), .idle,
                       "with every other input at rest, gated inputs must not surface a transfer state")
    }
}
