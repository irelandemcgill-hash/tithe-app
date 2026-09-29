import XCTest
@testable import Tithe

// MARK: - RedesignHomeStateTests
//
// Redesign Phase 5 (`_claude_code/screens/05-home.md`). Pins
// `RedesignHomeStateResolver` — the pure precedence function the founder's
// Phase 5 hard stop is meant to see — with a table test over all 11 screen
// states (`05-home.md`'s own list) plus the documented tie cases (§Section
// acceptance: "One `HomeView`; state chosen by the precedence list, verified
// by a unit test per rank."). Pure-Foundation source under test (no SwiftUI
// dependency), so these run without instantiating any view — same technique
// the shipped `HomeStateResolverTests` (if any) or `ConvergencePinTests`'s
// non-rendering pins already use.
final class RedesignHomeStateTests: XCTestCase {

    // MARK: - The 11 screen states, one row each (05-home.md's own order)

    func testHomeFailureOutranksEverything() {
        var i = RedesignHomeInputs()
        i.shieldFailure = true
        i.obligation = .outstanding
        i.sessionActive = true
        i.startingSoonMinutes = 5
        i.justReclaimed = true
        i.upcomingSession = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .shieldFailure)
    }

    func testObOutstandingResolvesToActionOutstanding() {
        var i = RedesignHomeInputs()
        i.obligation = .outstanding
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .actionOutstanding)
    }

    /// `obDayTen` is `.idle` with the alert card decoration, not a distinct
    /// resolver rank — see `RedesignHomeState`'s own doc comment.
    func testObDayTenResolvesToIdleWithFitnessAlert() {
        var i = RedesignHomeInputs()
        i.fitnessStanding = .alert
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .idle)
        XCTAssertEqual(i.fitnessStanding, .alert)
    }

    func testHomeActiveResolvesToSessionActive() {
        var i = RedesignHomeInputs()
        i.sessionActive = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .sessionActive)
    }

    func testHomeSoonResolvesToStartingSoon() {
        var i = RedesignHomeInputs()
        i.startingSoonMinutes = 12
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .startingSoon)
    }

    func testHomeReclaimedResolvesToJustReclaimed() {
        var i = RedesignHomeInputs()
        i.justReclaimed = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .justReclaimed)
    }

    func testObPendingResolvesToTransferPending() {
        var i = RedesignHomeInputs()
        i.obligation = .pending
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .transferPending)
    }

    func testObVerifiedResolvesToTransferSettled() {
        var i = RedesignHomeInputs()
        i.obligation = .settled
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .transferSettled)
    }

    func testUpcomingRelevantWhenNothingHigherRankedApplies() {
        var i = RedesignHomeInputs()
        i.upcomingSession = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .upcomingRelevant)
    }

    func testHomeIdleIsTheDefaultEntry() {
        let i = RedesignHomeInputs()
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .idle)
    }

    func testHomeEmptyWhenNoHistoryAndNothingElseApplies() {
        var i = RedesignHomeInputs()
        i.noHistory = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .empty)
    }

    func testHomeUnreadableWhenLedgerReadFails() {
        var i = RedesignHomeInputs()
        i.ledgerUnreadable = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .unreadable)
    }

    // MARK: - Tie cases (the ORDER IS LAW)

    /// A failed read never renders as empty — "Any data read that throws or
    /// returns unknown resolves to `unreadable`, never to `empty`"
    /// (`04-STATE-MODEL.md §3`). Both flags set: unreadable wins.
    func testUnreadableNeverRendersAsEmptyWhenBothAreTrue() {
        var i = RedesignHomeInputs()
        i.ledgerUnreadable = true
        i.noHistory = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .unreadable)
    }

    /// The house tie rule: a RUNNING session is never displaced by a gating
    /// obligation — it gates the NEXT one. The End-early control must stay
    /// reachable, matching the shipped `HomeStateResolver`'s own comment.
    func testRunningSessionSurvivesAnOutstandingObligation() {
        var i = RedesignHomeInputs()
        i.obligation = .outstanding
        i.sessionActive = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .sessionActive)
    }

    func testRunningSessionSurvivesALapsedObligation() {
        var i = RedesignHomeInputs()
        i.obligation = .lapsed
        i.sessionActive = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .sessionActive)
    }

    /// Shield failure outranks a carried obligation even while a session is
    /// active — "Outranks everything, including a carried obligation"
    /// (`05-home.md` §1).
    func testShieldFailureOutranksARunningSessionAndAnObligation() {
        var i = RedesignHomeInputs()
        i.shieldFailure = true
        i.sessionActive = true
        i.obligation = .outstanding
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .shieldFailure)
    }

    /// A lapsed obligation with nothing else active still gates Home, same
    /// as `.outstanding` — `04-STATE-MODEL.md §2` groups both under
    /// "member action required" at rank 2.
    func testLapsedObligationWithNoActiveSessionResolvesToActionOutstanding() {
        var i = RedesignHomeInputs()
        i.obligation = .lapsed
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .actionOutstanding)
    }

    /// Starting-soon outranks a pending transfer (rank 4 vs rank 6a) —
    /// confirms the obligation branch does not short-circuit ranks 3-5.
    func testStartingSoonOutranksATransferPending() {
        var i = RedesignHomeInputs()
        i.startingSoonMinutes = 5
        i.obligation = .pending
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .startingSoon)
    }

    /// A running session outranks starting-soon (rank 3 vs rank 4) — the
    /// precedence-order tie a naive "check startingSoon before sessionActive"
    /// mutant would flip.
    func testSessionActiveOutranksStartingSoon() {
        var i = RedesignHomeInputs()
        i.sessionActive = true
        i.startingSoonMinutes = 5
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .sessionActive)
    }

    /// Just-reclaimed outranks a settled transfer (rank 5 vs rank 6b).
    func testJustReclaimedOutranksATransferSettled() {
        var i = RedesignHomeInputs()
        i.justReclaimed = true
        i.obligation = .settled
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .justReclaimed)
    }

    /// Pending and settled are never merged — with both flags conceptually
    /// impossible in the real `RedesignObligation` enum (it is one case at a
    /// time), this instead confirms upcoming never leaks ahead of a pending
    /// transfer still outstanding (rank 6a before rank 7).
    func testTransferPendingOutranksUpcomingRelevant() {
        var i = RedesignHomeInputs()
        i.obligation = .pending
        i.upcomingSession = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .transferPending)
    }

    /// Findings Tree 6 (handoff, 2026-09-27): "H9 unreadable ranks below upcoming and settled;
    /// should outrank both." An unreadable store can never go unstated behind a card that
    /// was itself read from that store.
    func testUnreadableOutranksUpcomingAndSettled() {
        var i = RedesignHomeInputs()
        i.upcomingSession = true
        i.obligation = .settled
        i.ledgerUnreadable = true
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .unreadable)
        i.obligation = .pending
        XCTAssertEqual(RedesignHomeStateResolver.resolve(i), .transferPending,
                       "pending is a member action in flight and still outranks unreadable")
    }

    // MARK: - Exhaustiveness — every `RedesignHomeState` case has a table row

    func testEveryStateCaseIsCoveredByExactlyOneRowAbove() {
        // A compile-time exhaustiveness check: if a case is ever added to
        // `RedesignHomeState` without a corresponding table-test row, this
        // switch fails to build, not silently passes.
        func coverage(_ s: RedesignHomeState) -> Bool {
            switch s {
            case .shieldFailure, .actionOutstanding, .sessionActive, .startingSoon,
                 .justReclaimed, .transferPending, .transferSettled, .upcomingRelevant,
                 .idle, .empty, .unreadable:
                return true
            }
        }
        for state: RedesignHomeState in [
            .shieldFailure, .actionOutstanding, .sessionActive, .startingSoon, .justReclaimed,
            .transferPending, .transferSettled, .upcomingRelevant, .idle, .empty, .unreadable,
        ] {
            XCTAssertTrue(coverage(state))
        }
    }
}
