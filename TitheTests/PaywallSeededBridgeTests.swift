import XCTest
@testable import Tithe

/// Part 2 plan 3, Task 1. Pins `SeededPaywallBridge`'s own contract: `prepare` returns the seeded
/// entry for either arrival direction, `purchase` returns the seeded outcome for either plan, and
/// `restore` reports entitled only when the seeded entry is `.entitled`.
final class PaywallSeededBridgeTests: XCTestCase {

    func test_prepareReturnsTheSeededEntryForEitherArrival() async {
        let bridge = SeededPaywallBridge(entry: .ready(productsAvailable: false), purchaseOutcome: .subscribed)
        let forward = await bridge.prepare(forwardArrival: true)
        let back = await bridge.prepare(forwardArrival: false)
        XCTAssertEqual(forward, .ready(productsAvailable: false))
        XCTAssertEqual(back, .ready(productsAvailable: false))
    }

    func test_purchaseReturnsTheSeededOutcomeForEitherPlan() async {
        let bridge = SeededPaywallBridge(entry: .ready(productsAvailable: true), purchaseOutcome: .pending(message: "m"))
        let annual = await bridge.purchase(.annual)
        let monthly = await bridge.purchase(.monthly)
        XCTAssertEqual(annual, .pending(message: "m"))
        XCTAssertEqual(monthly, .pending(message: "m"))
    }

    func test_restoreFollowsTheSeededEntry() async {
        let entitled = await SeededPaywallBridge(entry: .entitled, purchaseOutcome: .subscribed).restore()
        let ready = await SeededPaywallBridge(entry: .ready(productsAvailable: true), purchaseOutcome: .subscribed).restore()
        XCTAssertEqual(entitled, .entitled)
        XCTAssertEqual(ready, .notEntitled)
    }

    func test_pendingFixtureIsTheShippedApprovalStringVerbatim() {
        // `Screen13_Paywall.swift:346` — the seeded pending capture shows the copy a member reads.
        XCTAssertEqual(ScreenFixtures.paywallPendingMessage,
                       "Your purchase needs approval before it can finish. You'll continue automatically once it's confirmed. No need to buy again.")
    }
}
