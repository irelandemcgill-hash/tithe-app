import XCTest
@testable import Tithe

/// The commitment (Slice 4, S4-2): the member's promise, not Tithe's permission.
/// Founder ruling 2026-08-23: one template, destination-aware — the member reads
/// exactly the account they chose; the positive frame lives in the verb
/// ("put … into", building something, not relocating money). Both variants
/// pinned verbatim; counsel sees both. Mutant that must die: any wording in
/// which Tithe is the one who moves the money.
final class CommitmentCopyTests: XCTestCase {

    func testTheSavingsStatementIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Commitment.statement(amount: 25, destination: "savings"),
            "When I end a session early, I put $25 from my checking into my savings within 7 days. Tithe looks for the transfer. It never makes it.")
    }

    func testTheInvestmentsStatementIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Commitment.statement(amount: 25, destination: "investments"),
            "When I end a session early, I put $25 from my checking into my investments within 7 days. Tithe looks for the transfer. It never makes it.")
    }

    func testTheWindowInTheCopyIsTheRulesWindow() {
        // The number in the sentence is the number in the code.
        XCTAssertTrue(CopyBank.Commitment.statement(amount: 25, destination: "savings")
            .contains("within \(WitnessRule.windowDays) days"))
    }

    func testTheMemberIsTheAgentNeverTithe() {
        for destination in ["savings", "investments"] {
            let s = CopyBank.Commitment.statement(amount: 25, destination: destination).lowercased()
            XCTAssertFalse(s.contains("authorize"), destination)
            XCTAssertFalse(s.contains("debit"), destination)
            XCTAssertFalse(s.contains("tithe to transfer"), destination)
            XCTAssertFalse(s.contains("tithe moves"), destination)
            XCTAssertTrue(s.hasPrefix("when i end a session early, i put"), destination)
            XCTAssertTrue(s.hasSuffix("tithe looks for the transfer. it never makes it."), destination)
        }
    }

    func testTheMovesLineUsesTheSameVerbAsTheCommitment() {
        XCTAssertEqual(CopyBank.Commitment.moves(amount: 10, destination: "investments"),
                       "When focus breaks, you put $10 from checking into investments.")
    }
}
