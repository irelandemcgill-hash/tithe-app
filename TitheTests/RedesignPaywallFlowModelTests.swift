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
        var refreshResult: Bool = true
        func prepare(forwardArrival: Bool) async -> PaywallEntry { entry }
        func purchase(_ plan: RedesignPlan) async -> PaywallPurchaseOutcome { purchaseOutcome }
        func restore() async -> PaywallRestoreOutcome { restoreOutcome }
        func refreshProducts() async -> Bool { refreshResult }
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
        func refreshProducts() async -> Bool { true }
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

    /// CORRECTED 2026-09-20 (fix round 1, reviewer, U-10). This used to assert
    /// `XCTAssertFalse(model.isPrimaryEnabled, "pill disabled from the tap until the bridge
    /// returns")` — true of the OLD design, where `isPrimaryEnabled` doubled as both "does the
    /// pill look enabled" and "may `startTrial` start a new purchase." Those two questions are
    /// now split (see `isPrimaryEnabled`'s and `canStartPurchase`'s own dated comments):
    /// `isPrimaryEnabled` stays `true` through the purchase's own window on purpose (the pill
    /// must still LOOK enabled while working — `isPurchasing`, asserted below, carries the visual
    /// and `TithePillButton`'s own `isWorking` guard carries the tap-blocking in the live UI); the
    /// re-entry protection this test actually exercises (a SECOND, direct call into `startTrial`,
    /// bypassing the pill) is `canStartPurchase`, private — proved here indirectly, by
    /// `recorder.advances` staying at exactly 1 after both calls resolve.
    func test_secondTapWhileRequestingIsIgnored() async {
        var continuation: AsyncStream<PaywallPurchaseOutcome>.Continuation!
        let stream = AsyncStream<PaywallPurchaseOutcome> { continuation = $0 }
        let recorder = Recorder()
        let model = makeModel(bridge: GatedBridge(stream: stream), recorder: recorder)
        await model.prepare()

        let first = Task { await model.startTrial(.annual) }
        while !model.state.isRequesting { await Task.yield() }
        XCTAssertTrue(model.isPrimaryEnabled, "the pill still looks enabled through the purchase's own window (U-10)")
        XCTAssertTrue(model.isPurchasing, "the visual + tap-blocking signal is up")

        await model.startTrial(.monthly) // ignored: canStartPurchase is false, nothing changes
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

    // MARK: - retry (hunt #9)

    /// Hunt #9 (2026-09-20). With no products the screen dimmed the CTA and said nothing, and its
    /// footnote still quoted the fallback constant as if it were a live price. The retry is its own
    /// intent because `prepare()` is once-only by design (its `.entitled` arm can advance).
    /// *** NAMED MUTANT (paywall-retry-is-prepare) — make `retryProducts()` call `prepare()`: dies
    ///     on the isPrepared/hasAdvanced assertion below. ***
    func test_theRetryRefreshesProductsAndNothingElse() async {
        let bridge = SeededPaywallBridge(entry: .ready(productsAvailable: false), purchaseOutcome: .cancelled)
        let model = RedesignPaywallFlowModel(bridge: bridge, forwardArrival: true, onAdvance: {}, onBack: {})
        await model.prepare()
        XCTAssertFalse(model.state.productsAvailable)
        XCTAssertFalse(model.isPrimaryEnabled)
        XCTAssertTrue(model.isRestoreEnabled, "restore is exactly what a returning subscriber needs here")
        await model.retryProducts()
        XCTAssertTrue(model.state.isPrepared, "a retry never re-runs the entry sequence")
        XCTAssertFalse(model.state.hasAdvanced, "a retry never advances the member")
        XCTAssertFalse(model.state.isRetrying)
    }

    /// Verification note (2026-09-20): mutation-tested by hand — with `SeededPaywallBridge`'s
    /// fixed `entry`, `test_theRetryRefreshesProductsAndNothingElse` above does NOT actually
    /// distinguish `retryProducts() { await prepare() }` from the real implementation, because
    /// `prepare()`'s own `guard !state.isPrepared` makes a second call a no-op regardless of
    /// which method the retry calls — `isPrepared`/`hasAdvanced` stay exactly the same either
    /// way, so that pin's own "dies on the isPrepared/hasAdvanced assertion" claim does not hold
    /// for this scenario (confirmed red-then-green by hand; the mutant survived). This test
    /// closes that gap with a call-counting bridge, the actual tripwire for that named mutant:
    /// *** NAMED MUTANT (paywall-retry-is-prepare) — make `retryProducts()` call `bridge.prepare`
    ///     (directly or via `self.prepare()`) instead of `bridge.refreshProducts()`: dies on the
    ///     call-count assertions below. ***
    func test_theRetryCallsRefreshProductsAndNeverCallsPrepareAgain() async {
        final class CountingBridge: PaywallBridge {
            var prepareCalls = 0
            var refreshCalls = 0
            func prepare(forwardArrival: Bool) async -> PaywallEntry {
                prepareCalls += 1
                return .ready(productsAvailable: false)
            }
            func purchase(_ plan: RedesignPlan) async -> PaywallPurchaseOutcome { .cancelled }
            func restore() async -> PaywallRestoreOutcome { .notEntitled }
            func refreshProducts() async -> Bool {
                refreshCalls += 1
                return true
            }
        }
        let bridge = CountingBridge()
        let recorder = Recorder()
        let model = makeModel(bridge: bridge, recorder: recorder)
        await model.prepare()
        XCTAssertEqual(bridge.prepareCalls, 1)
        await model.retryProducts()
        XCTAssertEqual(bridge.prepareCalls, 1, "a retry must never re-run the entry sequence")
        XCTAssertEqual(bridge.refreshCalls, 1, "a retry calls refreshProducts, not prepare")
        XCTAssertTrue(model.state.productsAvailable, "the retry's own result reaches the state")
    }

    // MARK: - fix round 1 (2026-09-20; ruling T3-1)
    //
    // The controller's screenshot review of `paywall-unreachable.png` found two things wrong:
    // the plan cards still drew "$79.99"/"$9.99" (merely dimmed — a dimmed price is still a
    // stated price), and "Start the trial" rendered at full brightness as if enabled. Both trace
    // to the same root cause: "should the notice/cards show" and "is the CTA enabled" are
    // different questions over the same state, and they were not actually kept separate at every
    // call site — the DEBUG single-screen capture route (`DebugScreenRouter`'s `.paywall` case)
    // never wired `isPrimaryEnabled` at all, so it defaulted to `PaywallScreen`'s own `true`.
    // Ruling T3-1 also changes what "no products" draws: the cards are not merely dimmed, they
    // are not drawn at all (house rule: empty modules disappear).

    /// *** NAMED MUTANT (cards-drawn-without-products) — hardcode `showsPlans` to always `true`:
    ///     dies on the third assertion below. ***
    /// *** NAMED MUTANT (cta-enabled-without-products) — drop `state.productsAvailable` from
    ///     `isPrimaryEnabled`: dies on the fourth assertion below. ***
    func test_showsPlansAndCTAAreSeparateQuestionsOverTheSameState() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(entry: .ready(productsAvailable: false)), recorder: recorder)
        // Ordinary first load (not yet prepared): today's appearance is unchanged — cards drawn,
        // CTA already dimmed (via isPrepared alone). The notice must not flash here.
        XCTAssertTrue(model.showsPlans, "ordinary first load keeps drawing cards; the notice must not flash")
        XCTAssertFalse(model.isPrimaryEnabled, "the CTA stays dimmed through that same window, same as before this fix")
        await model.prepare()
        // Unavailable (prepared, no product): cards gone, CTA disabled.
        XCTAssertFalse(model.showsPlans, "no product, no cards at all (ruling T3-1) — not merely dimmed")
        XCTAssertFalse(model.isPrimaryEnabled, "no product, no live CTA")
    }

    /// A retry that still finds nothing leaves the product list exactly as unknown-bad as before
    /// it ran, so `showsPlans`/`isPrimaryEnabled` must read exactly as they do in Unavailable —
    /// the screen tells the two apart only by `isRetrying`'s effect on the notice's own label,
    /// never by bringing the cards or the CTA back before a product is actually confirmed.
    func test_showsPlansAndCTAStayHiddenWhenARetryStillFindsNoProduct() async {
        let recorder = Recorder()
        let model = makeModel(bridge: StubBridge(entry: .ready(productsAvailable: false), refreshResult: false), recorder: recorder)
        await model.prepare()
        await model.retryProducts()
        XCTAssertFalse(model.showsPlans)
        XCTAssertFalse(model.isPrimaryEnabled)
        XCTAssertFalse(model.state.isRetrying, "the in-flight flag always clears once the bridge returns")
    }

    // MARK: - fix round 2 (2026-09-20)
    //
    // Review finding 3: `restore()` guards `!isRequesting` but not `!isRetrying`, while
    // `retryProducts()` guards both — a member could start a restore that races a product-list
    // refresh (the shipped screens have no such race because they have no retry-refresh intent
    // at all). A bridge whose `refreshProducts()` suspends until the test resumes it — the same
    // `AsyncStream` gate `GatedBridge` already uses for `purchase` — lets the test land `restore()`
    // reliably while `isRetrying` is still `true`.

    /// *** NAMED MUTANT (restore-races-retry) — drop `!state.isRetrying` from `restore()`'s
    ///     guard: dies on the restore-call-count assertion below. ***
    func test_restoreDuringARetryIsANoOp() async {
        final class RestoreCountingBridge: PaywallBridge {
            let entry: PaywallEntry
            let stream: AsyncStream<Bool>
            var restoreCalls = 0
            init(entry: PaywallEntry, stream: AsyncStream<Bool>) { self.entry = entry; self.stream = stream }
            func prepare(forwardArrival: Bool) async -> PaywallEntry { entry }
            func purchase(_ plan: RedesignPlan) async -> PaywallPurchaseOutcome { .cancelled }
            func restore() async -> PaywallRestoreOutcome { restoreCalls += 1; return .entitled }
            func refreshProducts() async -> Bool {
                for await result in stream { return result }
                return false
            }
        }
        var continuation: AsyncStream<Bool>.Continuation!
        let stream = AsyncStream<Bool> { continuation = $0 }
        let bridge = RestoreCountingBridge(entry: .ready(productsAvailable: false), stream: stream)
        let recorder = Recorder()
        let model = makeModel(bridge: bridge, recorder: recorder)
        await model.prepare()

        let retry = Task { await model.retryProducts() }
        while !model.state.isRetrying { await Task.yield() }
        XCTAssertFalse(model.isRestoreEnabled, "restore must already read disabled while a retry is in flight")

        await model.restore() // must be ignored: a retry is already in flight
        XCTAssertEqual(bridge.restoreCalls, 0, "restore must never call the bridge while a retry is in flight")
        XCTAssertEqual(recorder.advances, 0)

        continuation.yield(false)
        continuation.finish()
        await retry.value
        XCTAssertFalse(model.state.isRetrying)
    }
}
