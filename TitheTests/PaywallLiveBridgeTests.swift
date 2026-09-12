import XCTest
@testable import Tithe

/// PROPOSAL — Part 2 plan 3, Task 2. Pins `PaywallLiveBridge`'s three pure mappings against the
/// shipped rules they reproduce, without touching StoreKit.
@MainActor
final class PaywallLiveBridgeTests: XCTestCase {

    // `Screen13_Paywall.swift:98-113`: entitled advances on a forward arrival only.
    func test_entryIsEntitledOnlyOnAForwardArrival() {
        XCTAssertEqual(PaywallLiveBridge.entry(isSubscribed: true, forwardArrival: true, productsUnavailable: false, productsEmpty: false), .entitled)
        XCTAssertEqual(PaywallLiveBridge.entry(isSubscribed: true, forwardArrival: false, productsUnavailable: false, productsEmpty: false), .ready(productsAvailable: true))
    }

    // `:180-181`, `:227-231`: no selectable product, no live CTA.
    func test_entryReportsProductsUnavailableWhenTheStoreCameBackEmpty() {
        XCTAssertEqual(PaywallLiveBridge.entry(isSubscribed: false, forwardArrival: true, productsUnavailable: true, productsEmpty: true), .ready(productsAvailable: false))
        XCTAssertEqual(PaywallLiveBridge.entry(isSubscribed: false, forwardArrival: true, productsUnavailable: false, productsEmpty: true), .ready(productsAvailable: false))
        XCTAssertEqual(PaywallLiveBridge.entry(isSubscribed: false, forwardArrival: true, productsUnavailable: false, productsEmpty: false), .ready(productsAvailable: true))
    }

    // `:339-348`
    func test_purchaseOutcomeMapsCaseForCase() {
        XCTAssertEqual(PaywallLiveBridge.outcome(for: .subscribed), .subscribed)
        XCTAssertEqual(PaywallLiveBridge.outcome(for: .pending), .pending(message: PaywallLiveBridge.Copy.pendingApproval))
        XCTAssertEqual(PaywallLiveBridge.outcome(for: .cancelled), .cancelled)
    }

    func test_pendingApprovalIsTheShippedStringVerbatim() {
        XCTAssertEqual(PaywallLiveBridge.Copy.pendingApproval,
                       "Your purchase needs approval before it can finish. You'll continue automatically once it's confirmed. No need to buy again.")
        XCTAssertEqual(ScreenFixtures.paywallPendingMessage, PaywallLiveBridge.Copy.pendingApproval, "one source for the string")
    }

    // `:240-255`
    func test_restoreOutcomeMapsEntitledThenErrorThenNothing() {
        XCTAssertEqual(PaywallLiveBridge.restoreOutcome(isSubscribed: true, purchaseError: "ignored"), .entitled)
        XCTAssertEqual(PaywallLiveBridge.restoreOutcome(isSubscribed: false, purchaseError: "sync interrupted"), .failed(message: "sync interrupted"))
        XCTAssertEqual(PaywallLiveBridge.restoreOutcome(isSubscribed: false, purchaseError: nil), .notEntitled)
    }
}
