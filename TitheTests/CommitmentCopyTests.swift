import XCTest
@testable import Tithe

/// The commitment (Slice 4, S4-2): the member's promise, not Tithe's permission.
/// Pinned verbatim; the founder's final wording replaces both string and pin
/// in one commit. Mutant that must die: any wording in which Tithe is the
/// one who moves the money.
final class CommitmentCopyTests: XCTestCase {

    func testTheStatementIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Commitment.statement(amount: 25),
            "When I end a session early, I move $25 from my checking to my savings within 7 days. Tithe looks for the transfer. It never makes it.")
    }

    func testTheWindowInTheCopyIsTheRulesWindow() {
        // The number in the sentence is the number in the code.
        XCTAssertTrue(CopyBank.Commitment.statement(amount: 25).contains("within \(WitnessRule.windowDays) days"))
    }

    func testTheMemberIsTheAgentNeverTithe() {
        let s = CopyBank.Commitment.statement(amount: 25).lowercased()
        XCTAssertFalse(s.contains("authorize"))
        XCTAssertFalse(s.contains("debit"))
        XCTAssertFalse(s.contains("tithe to transfer"))
        XCTAssertTrue(s.hasPrefix("when i end a session early, i move"))
    }

    func testTheMovesLineNamesTheMemberAsMover() {
        XCTAssertEqual(CopyBank.Commitment.moves(amount: 10, destination: "savings"),
                       "When focus breaks, you move $10 from checking to savings.")
    }
}
