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

/// Slice 5: the surface register (spec §5). Pinned verbatim; the window
/// number always comes from WitnessRule. Mutant that must die: any line in
/// which Tithe is the mover.
final class ObligationCopyTests: XCTestCase {
    func testInstructionsArePinned() {
        XCTAssertEqual(CopyBank.Obligation.putInstruction(amount: 25, destination: "savings"),
                       "Put $25 from checking into your savings.")
        XCTAssertEqual(CopyBank.Obligation.giveInstruction(amount: 25, cause: "Direct Relief"),
                       "Give $25 to Direct Relief within 7 days.")
        XCTAssertEqual(CopyBank.Obligation.linkInstruction,
                       "Link the account you put it into so Tithe can look.")
        XCTAssertEqual(CopyBank.Obligation.lapsedLine, "The 7 days passed. The transfer is still owed.")
        XCTAssertEqual(CopyBank.Obligation.withdrawnNotice, "Your bank reversed the transfer. It\u{2019}s still owed.")
        XCTAssertEqual(CopyBank.Obligation.checkFailedNotice, "Couldn\u{2019}t check just now.")
        XCTAssertEqual(CopyBank.Obligation.watchingLine, "Watching for your transfer.")
        XCTAssertEqual(CopyBank.Obligation.refusalNotice, "Settle what you owe first.")
        XCTAssertEqual(CopyBank.Obligation.claimCTA, "I\u{2019}ve made the transfer")
        XCTAssertEqual(CopyBank.Obligation.linkCTA, "Link account")
        XCTAssertEqual(CopyBank.Obligation.giveCTA, "Give now")
        XCTAssertEqual(CopyBank.Obligation.attestCTA, "Confirm on my word")
        XCTAssertEqual(CopyBank.Obligation.attestedCaption, "on your word")
        XCTAssertEqual(CopyBank.Obligation.reachedCaption(destination: "investments"), "reached investments")
        XCTAssertEqual(CopyBank.Obligation.andMore(1), "and 1 more")
    }

    func testWindowTracksTheRule() {
        XCTAssertTrue(CopyBank.Obligation.giveInstruction(amount: 1, cause: "x")
            .contains("within \(WitnessRule.windowDays) days"))
        XCTAssertTrue(CopyBank.Obligation.lapsedLine.hasPrefix("The \(WitnessRule.windowDays) days"))
        XCTAssertTrue(CopyBank.Obligation.breakMomentLine(destination: "savings")
            .contains("within \(WitnessRule.windowDays) days"))
    }

    func testCapabilityLinesNeverBlameTheMember() {
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.notConsented), "Tithe isn\u{2019}t allowed to look yet.")
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.refreshUnsupported), "Your bank doesn\u{2019}t let Tithe look right away.")
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.noDestination), "No account to watch.")
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.itemDisconnected), "Your bank disconnected.")
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.available), "")
    }

    func testTheBreakMomentIsHonest() {
        XCTAssertEqual(CopyBank.Obligation.breakMomentLine(destination: "savings"),
                       "You put it into your savings within 7 days. Tithe looks for the transfer.")
        let s = CopyBank.Obligation.breakMomentLine(destination: "savings").lowercased()
        XCTAssertFalse(s.contains("settles"))
        XCTAssertFalse(s.contains("business days"))
        XCTAssertFalse(s.contains("tithe puts"))
    }
}
