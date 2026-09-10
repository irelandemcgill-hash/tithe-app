import XCTest
@testable import Tithe

/// Part 2 plan 2, Task 5. Pins `SeededLinkAccountsBridge`'s own contract: `-titheSeedLinkOutcome
/// linked|exited` (default linked) governs `requestLink`'s return for either purpose,
/// `recordCommitment` is a no-op, and `isVerifyingDestination` is always false — the seeded
/// conformer never holds an intermediate verifying state (that belongs to the live conformer,
/// Task 6).
final class LinkAccountsSeededBridgeTests: XCTestCase {
    private let account = LinkedAccount(institutionName: "Chase", accountName: "Checking", accountMask: "4289", accountType: "checking")

    func test_linkedOutcomeReturnsTheFixtureAccountForEitherPurpose() async {
        let bridge = SeededLinkAccountsBridge(outcomeLinked: true, account: account)
        let source = await bridge.requestLink(purpose: .source)
        let destination = await bridge.requestLink(purpose: .destination)
        XCTAssertEqual(source, .linked(account))
        XCTAssertEqual(destination, .linked(account))
    }

    func test_exitedOutcomeReturnsExitedForEitherPurpose() async {
        let bridge = SeededLinkAccountsBridge(outcomeLinked: false, account: account)
        let source = await bridge.requestLink(purpose: .source)
        let destination = await bridge.requestLink(purpose: .destination)
        XCTAssertEqual(source, .exited)
        XCTAssertEqual(destination, .exited)
    }

    func test_recordCommitmentIsANoOp() async {
        let bridge = SeededLinkAccountsBridge(outcomeLinked: true, account: account)
        await bridge.recordCommitment() // must not throw, crash, or touch shipped state
    }

    func test_isVerifyingDestinationIsAlwaysFalse() {
        XCTAssertFalse(SeededLinkAccountsBridge(outcomeLinked: true, account: account).isVerifyingDestination)
        XCTAssertFalse(SeededLinkAccountsBridge(outcomeLinked: false, account: account).isVerifyingDestination)
    }

    func test_fixtureAccountMatchesScreenFixtures() {
        XCTAssertEqual(ScreenFixtures.linkedSourceAccount, account)
    }
}
