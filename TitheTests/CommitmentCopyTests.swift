import XCTest
@testable import Tithe

/// The commitment (Slice 4, S4-2): the member's promise, not Tithe's permission.
/// Founder ruling 2026-08-23: one template, destination-aware — the member reads
/// exactly the account they chose; the positive frame lives in the verb
/// ("put … into", building something, not relocating money). Both variants
/// pinned verbatim; counsel sees both. Mutant that must die: any wording in
/// which Tithe is the one who moves the money.
final class CommitmentCopyTests: XCTestCase {

    func testTheStatementIsPinnedVerbatim() {
        // Prototype-locked (design handoff 2026-08-28): universal — no amount,
        // no destination, no deadline in the pledge; the 7-day fact lives on
        // the lapsed surface.
        XCTAssertEqual(CopyBank.Commitment.statement(amount: 25, destination: "savings"),
            "I will move the money myself when a Tithe is due.")
        XCTAssertEqual(CopyBank.Commitment.statement(amount: 10, destination: "investments"),
            "I will move the money myself when a Tithe is due.")
    }

    func testTheWatchLineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Commitment.watchLine,
            "Tithe watches for the transfer and records it when it arrives. It cannot move money on your behalf.")
    }

    func testTheMemberIsTheAgentNeverTithe() {
        let s = CopyBank.Commitment.statement(amount: 25, destination: "savings").lowercased()
        for banned in ["authorize", "debit", "tithe moves", "owed", "window"] {
            XCTAssertFalse(s.contains(banned), banned)
        }
        XCTAssertTrue(s.hasPrefix("i will move the money myself"))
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
                       "Link the account you put it into, so Tithe can see it arrive.")
        XCTAssertEqual(CopyBank.Obligation.lapsedLine, "The 7 days passed. The transfer hasn\u{2019}t moved.")
        // obLapsed full-screen escalation sub-line (Tabs & Surfaces Task 8,
        // node-obLapsed.html dc-tpl 81, verbatim — newly authored this
        // task, see `lapsedSub`'s own doc comment for the plan-correction).
        XCTAssertEqual(CopyBank.Obligation.lapsedSub,
                       "It stays open until you move it. Reclaiming cannot start again until it does.")
        XCTAssertEqual(CopyBank.Obligation.withdrawnNotice, "Your bank reversed the transfer. It stays open until you move it.")
        XCTAssertEqual(CopyBank.Obligation.checkFailedNotice, "Couldn\u{2019}t check just now.")
        XCTAssertEqual(CopyBank.Obligation.watchingLine, "Tithe is watching for it.")
        XCTAssertEqual(CopyBank.Obligation.refusalNotice, "Your Tithe is due. Reclaiming starts again once you move it.")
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
        // Banned vocabulary (design law, 2026-08-28) never returns.
        for line in [CopyBank.Obligation.lapsedLine, CopyBank.Obligation.withdrawnNotice,
                     CopyBank.Obligation.refusalNotice, CopyBank.Obligation.watchingLine] {
            XCTAssertFalse(line.lowercased().contains("owed"), line)
            XCTAssertFalse(line.lowercased().contains("window"), line)
        }

    }

    func testCapabilityLinesNeverBlameTheMember() {
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.notConsented), "Tithe isn\u{2019}t allowed to look yet.")
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.refreshUnsupported), "Your bank doesn\u{2019}t let Tithe look right away.")
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.noDestination), "No account to watch.")
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.itemDisconnected), "Your bank disconnected.")
        XCTAssertEqual(CopyBank.Obligation.capabilityLine(.available), "")
    }

    func testTheBreakMomentIsHonest() {
        // Prototype exitConfirm (locked): "Into your savings, moved by you.
        // Carried until you deliver it."
        XCTAssertEqual(CopyBank.Obligation.breakMomentLine(destination: "savings"),
                       "Into your savings, moved by you. Carried until you deliver it.")
        let s = CopyBank.Obligation.breakMomentLine(destination: "savings").lowercased()
        XCTAssertFalse(s.contains("settles"))
        XCTAssertFalse(s.contains("business days"))
        XCTAssertFalse(s.contains("tithe puts"))
    }
}
