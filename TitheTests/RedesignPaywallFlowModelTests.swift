import XCTest
@testable import Tithe

/// Part 2 plan 3, Task 1 (G1, G2, G3, G6; ruling C1). `RedesignPaywallFlowModel` drives the
/// paywall node over a `PaywallBridge`: entry mirrors the shipped `.task` (already entitled
/// advances on a forward arrival only), a purchase advances exactly once however many success
/// signals fire, pending and failed show a message, cancelled stays, a second tap while one is in
/// flight is ignored, and an outcome that lands after `back()` is discarded rather than applied.
@MainActor
final class RedesignPaywallFlowModelTests: XCTestCase {

    private struct StubBridge: PaywallBridge {
        var entry: PaywallEntry = .ready(productsAvailable: true)
        var purchaseOutcome: PaywallPurchaseOutcome = .subscribed
        var restoreOutcome: PaywallRestoreOutcome = .notEntitled
        func prepare(forwardArrival: Bool) async -> PaywallEntry { entry }
        func purchase(_ plan: RedesignPlan) async -> PaywallPurchaseOutcome { purchaseOutcome }
        func restore() async -> PaywallRestoreOutcome { restoreOutcome }
    }

    /// A bridge whose `purchase` suspends until the test resumes it — the same `AsyncStream`
    /// gate `RedesignLinkFlowModelTests` uses to land a call mid-flight.
    private struct GatedBridge: PaywallBridge {
        let stream: AsyncStream<PaywallPurchaseOutcome>
        func prepare(forwardArrival: Bool) async -> PaywallEntry { .ready(productsAvailable: true) }
        func purchase(_ plan: RedesignPlan) async -> PaywallPurchaseOutcome {
            for await outcome in stream { return outcome }
            return .cancelled
        }
        func restore() async -> PaywallRestoreOutcome { .notEntitled }
    }

    private final class Recorder {
        var advances = 0
        var backs = 0
    }

    private func makeModel(bridge: PaywallBridge, forwardArrival: Bool = true, recorder: Recorder) -> RedesignPaywallFlowModel {
        RedesignPaywallFlowModel(bridge: bridge, forwardArrival: forwardArrival,
                                 onAdvance: { recorder.advances += 1 }, onBack: { recorder.backs += 1 })
    }

    // MARK: - entry

    func test_prepareEntitledOnForwardArrivalAdvancesOnce() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(entry: .entitled), forwardArrival: true, recorder: recorder)
        await model.prepare()
        XCTAssertEqual(recorder.advances, 1)
        await model.prepare()
        XCTAssertEqual(recorder.advances, 1, "prepare runs once; a second call must not advance again")
    }

    func test_prepareEntitledOnBackArrivalDoesNotAdvance() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(entry: .entitled), forwardArrival: false, recorder: recorder)
        await model.prepare()
        XCTAssertEqual(recorder.advances, 0, "an entitled member who navigated BACK onto the paywall stays (Screen13_Paywall.swift:98-113)")
        XCTAssertTrue(model.state.isPrepared)
    }

    func test_prepareReadySetsProductsAvailableAndEnablesThePill() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(entry: .ready(productsAvailable: true)), recorder: recorder)
        XCTAssertFalse(model.isPrimaryEnabled, "disabled until prepare returns")
        await model.prepare()
        XCTAssertTrue(model.state.productsAvailable)
        XCTAssertTrue(model.isPrimaryEnabled)
        XCTAssertEqual(recorder.advances, 0)
    }

    func test_prepareUnavailableKeepsThePillDisabledAndIgnoresTaps() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(entry: .ready(productsAvailable: false)), recorder: recorder)
        await model.prepare()
        XCTAssertFalse(model.isPrimaryEnabled, "no product, no live CTA (G4, the 2026-07-11 dead-CTA finding)")
        await model.startTrial(.annual)
        XCTAssertEqual(recorder.advances, 0)
    }

    // MARK: - purchase outcomes

    func test_subscribedAdvancesOnceEvenIfEntitlementChangeAlsoFires() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(purchaseOutcome: .subscribed), recorder: recorder)
        await model.prepare()
        await model.startTrial(.annual)
        model.entitlementChanged(true)
        XCTAssertEqual(recorder.advances, 1, "several success paths funnel through one guarded advance (Screen13_Paywall.swift:349-353)")
        XCTAssertFalse(model.state.isRequesting)
    }

    func test_pendingShowsMessageAndLaterEntitlementAdvances() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(purchaseOutcome: .pending(message: "needs approval")), recorder: recorder)
        await model.prepare()
        await model.startTrial(.monthly)
        XCTAssertEqual(model.state.alertMessage, "needs approval")
        XCTAssertEqual(recorder.advances, 0)
        XCTAssertTrue(model.isPrimaryEnabled, "pill re-enabled after the outcome returns")
        model.dismissAlert()
        XCTAssertNil(model.state.alertMessage)
        model.entitlementChanged(true)
        XCTAssertEqual(recorder.advances, 1)
    }

    func test_cancelledStaysWithPillEnabledAndNoMessage() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(purchaseOutcome: .cancelled), recorder: recorder)
        await model.prepare()
        await model.startTrial(.annual)
        XCTAssertNil(model.state.alertMessage)
        XCTAssertTrue(model.isPrimaryEnabled)
        XCTAssertEqual(recorder.advances, 0)
    }

    func test_failedShowsMessage() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(purchaseOutcome: .failed(message: "store said no")), recorder: recorder)
        await model.prepare()
        await model.startTrial(.annual)
        XCTAssertEqual(model.state.alertMessage, "store said no")
        XCTAssertEqual(recorder.advances, 0)
    }

    func test_entitlementChangeOnBackArrivalDoesNotAdvance() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(), forwardArrival: false, recorder: recorder)
        await model.prepare()
        model.entitlementChanged(true)
        XCTAssertEqual(recorder.advances, 0, "the shipped onChange guard is forward-only (Screen13_Paywall.swift:129-133)")
    }

    // MARK: - in flight

    func test_secondTapWhileRequestingIsIgnored() async {
        var continuation: AsyncStream<PaywallPurchaseOutcome>.Continuation!
        let stream = AsyncStream<PaywallPurchaseOutcome> { continuation = $0 }
        let recorder = Recorder()
        let model = makeModel(bridge: GatedBridge(stream: stream), recorder: recorder)
        await model.prepare()

        let first = Task { await model.startTrial(.annual) }
        while !model.state.isRequesting { await Task.yield() }
        XCTAssertFalse(model.isPrimaryEnabled, "pill disabled from the tap until the bridge returns")

        await model.startTrial(.monthly) // ignored: returns immediately, nothing changes
        XCTAssertTrue(model.state.isRequesting)

        continuation.yield(.subscribed)
        continuation.finish()
        await first.value
        XCTAssertEqual(recorder.advances, 1)
        XCTAssertFalse(model.state.isRequesting)
    }

    func test_staleOutcomeAfterBackIsDiscarded() async {
        var continuation: AsyncStream<PaywallPurchaseOutcome>.Continuation!
        let stream = AsyncStream<PaywallPurchaseOutcome> { continuation = $0 }
        let recorder = Recorder()
        let model = makeModel(bridge: GatedBridge(stream: stream), recorder: recorder)
        await model.prepare()

        let purchase = Task { await model.startTrial(.annual) }
        while !model.state.isRequesting { await Task.yield() }
        model.back()
        XCTAssertEqual(recorder.backs, 1)

        continuation.yield(.subscribed)
        continuation.finish()
        await purchase.value
        XCTAssertEqual(recorder.advances, 0, "an outcome that lands after the member left this node must not advance the machine from wherever they are now")
        XCTAssertNil(model.state.alertMessage)
    }

    // MARK: - restore

    func test_restoreEntitledAdvances() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(restoreOutcome: .entitled), recorder: recorder)
        await model.prepare()
        await model.restore()
        XCTAssertEqual(recorder.advances, 1)
    }

    func test_restoreNotEntitledStays() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(restoreOutcome: .notEntitled), recorder: recorder)
        await model.prepare()
        await model.restore()
        XCTAssertEqual(recorder.advances, 0)
        XCTAssertNil(model.state.alertMessage)
    }

    func test_restoreFailedShowsMessage() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(restoreOutcome: .failed(message: "sync interrupted")), recorder: recorder)
        await model.prepare()
        await model.restore()
        XCTAssertEqual(model.state.alertMessage, "sync interrupted")
        XCTAssertEqual(recorder.advances, 0)
    }

    func test_restoreBeforePrepareIsIgnored() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(restoreOutcome: .entitled), recorder: recorder)
        await model.restore()
        XCTAssertEqual(recorder.advances, 0)
    }
}
