import XCTest
@testable import Tithe

// MARK: - LapsedObligationViewTests (Tabs & Surfaces Task 8, obLapsed)
//
// The full-screen escalation's two pure seams — `HomeView.isLapsed(_:)`
// (what fires the cover) and `HomeView.obligationCTATitle(record:unlinked:)`
// (what the primary pill says and does) — both table-tested without a
// render pass, same house convention `ConsequenceStandingViewTests`/
// `ObligationSurfaceTests` already hold for this family.

final class LapsedObligationViewTests: XCTestCase {

    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    private func record(method: TitheMethod = .future, amount: Double = 25) -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: t0, method: method,
                          amountOrGoal: amount, goalType: nil, outcome: .owed,
                          settledAt: nil, claimedAt: nil,
                          witnessedTransactionID: nil, attestedAt: nil, lapsedAt: nil)
    }

    // MARK: - isLapsed — the ONE predicate the escalation cover keys off

    func testLapsedSurfaceIsLapsed() {
        let surface: ObligationSurface = .lapsed(record(), othersCount: 0)
        XCTAssertTrue(HomeView.isLapsed(surface))
    }

    /// Named mutant: widening `isLapsed`'s case match to
    /// `case .outstanding, .lapsed:` would make this assert fail — the
    /// escalation must NOT fire for a record that has not yet missed its
    /// window.
    func testOutstandingSurfaceIsNotLapsed() {
        let surface: ObligationSurface = .outstanding(record(), othersCount: 0)
        XCTAssertFalse(HomeView.isLapsed(surface))
    }

    func testPendingSurfaceIsNotLapsed() {
        let surface: ObligationSurface = .pending(record())
        XCTAssertFalse(HomeView.isLapsed(surface))
    }

    func testNoneSurfaceIsNotLapsed() {
        XCTAssertFalse(HomeView.isLapsed(.none))
    }

    func testSettledRecedeSurfaceIsNotLapsed() {
        let surface: ObligationSurface = .settledRecede(record(), attested: false)
        XCTAssertFalse(HomeView.isLapsed(surface))
    }

    // MARK: - obligationCTATitle — unlinked/cause-aware, shared with the
    // inline `HomeOutstandingHero` card so the two surfaces never disagree

    func testUnlinkedRecordGetsLinkCTARegardlessOfMethod() {
        XCTAssertEqual(HomeView.obligationCTATitle(record: record(method: .future), unlinked: true),
                       CopyBank.Obligation.linkCTA)
        XCTAssertEqual(HomeView.obligationCTATitle(record: record(method: .cause), unlinked: true),
                       CopyBank.Obligation.linkCTA)
    }

    func testLinkedCharityRecordGetsGiveCTA() {
        XCTAssertEqual(HomeView.obligationCTATitle(record: record(method: .cause), unlinked: false),
                       CopyBank.Obligation.giveCTA)
    }

    /// The node's own depicted case, and the CTA text the plan's Step 1
    /// locks verbatim ("I've made the transfer").
    func testLinkedSavingsRecordGetsClaimCTA() {
        XCTAssertEqual(HomeView.obligationCTATitle(record: record(method: .future), unlinked: false),
                       CopyBank.Obligation.claimCTA)
    }

    /// Named mutant: swapping the `unlinked` check to run AFTER the
    /// `.cause` check would make an unlinked charity record read "Give now"
    /// instead of "Link account" — this pins the unlinked check winning
    /// first, matching `testUnlinkedRecordGetsLinkCTARegardlessOfMethod`'s
    /// `.cause` case above.
    func testUnlinkedWinsOverCauseOrdering() {
        XCTAssertNotEqual(HomeView.obligationCTATitle(record: record(method: .cause), unlinked: true),
                          CopyBank.Obligation.giveCTA)
    }
}
