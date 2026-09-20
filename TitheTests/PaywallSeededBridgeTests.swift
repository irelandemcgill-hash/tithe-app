import XCTest
import CryptoKit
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

    // MARK: - hunt #9 (2026-09-20)

    /// Hunt #9, the truth half. A price the app does not have is not stated. The footnote draws
    /// only when a live product backed it.
    ///
    /// Fix round 2 (2026-09-20, review finding 8): reads through `RedesignSourceScan.codeOnly`
    /// now, not the raw source — a raw `.contains` scan is satisfiable by a COMMENT naming these
    /// same tokens (this file's own header prose already does, to explain the guard), which would
    /// let the pin stay green through a real reversion as long as a comment kept the words around.
    /// *** NAMED MUTANT (paywall-footnote-always) — drop the `footnoteVisible` guard from
    ///     `footnote`: dies here. *** DATED CORRECTION (FD-129(a), 2026-09-20): the guard was
    ///     `guard productsAvailable else { return nil }` until this fix widened it to
    ///     `footnoteVisible`, which ALSO requires the SELECTED plan's own product to have
    ///     loaded — `productsAvailable` alone stays `true` in the one-of-two-products case
    ///     (the App Store returning only one subscription), where it would let the footnote
    ///     quote `plan.fallbackPrice` for a plan with no live product behind it.
    ///     `footnoteVisible`'s own behaviour is pinned in `PaywallTermsLinksTests`.
    func test_thePaywallStatesNoPriceItDoesNotHave() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/PaywallScreen.swift"))
        XCTAssertTrue(code.contains("private var footnote: String?"), "the footnote is optional now")
        XCTAssertTrue(code.contains("guard Self.footnoteVisible(productsAvailable: productsAvailable, selection: selection, visiblePlans: visiblePlans) else { return nil }"),
                      "no live product for the selected plan, no price claim")
        XCTAssertTrue(code.contains("Copy.storeUnreachable"), "the condition is named")
        XCTAssertTrue(code.contains("Copy.retry"), "and a way back is offered")
    }

    /// F12 (whole-plan review, 2026-09-20). `.onAppear` alone announces the store-unreachable
    /// notice once; a retry that fails again leaves the same notice on screen with no
    /// re-announcement, silent to VoiceOver the second time. `.onChange(of: isRetrying)`
    /// re-announces once the retry attempt completes and the notice is still on screen.
    /// *** NAMED MUTANT (paywall-retry-silent) — delete the `.onChange(of: isRetrying)` block:
    ///     dies here. ***
    func test_theStoreUnreachableNoticeReannouncesAfterARetry() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/PaywallScreen.swift"))
        guard let appear = code.range(of: ".onAppear { TitheAccessibility.announce(Copy.storeUnreachable) }") else {
            return XCTFail("the notice's onAppear announcement is missing")
        }
        let after = String(code[appear.upperBound...].prefix(400))
        XCTAssertTrue(after.contains(".onChange(of: isRetrying)"),
                      "a retry that fails again must re-announce, not rely on onAppear alone")
        XCTAssertTrue(after.contains("TitheAccessibility.announce(Copy.storeUnreachable)"),
                      "the re-announcement must name the same store-unreachable notice")
    }

    /// The retry must not add a symbol to the money rail. `SubscriptionService` is untouched.
    /// *** NAMED MUTANT (paywall-new-service-method) — add any new method to SubscriptionService and
    ///     call it: dies on the digest assertion. ***
    func test_theRetryAddsNoSymbolToTheSubscriptionService() throws {
        let service = try RedesignSourceScan.sourceFile("Tithe/Services/SubscriptionService.swift")
        let digest = SHA256.hash(data: Data(service.utf8)).map { String(format: "%02x", $0) }.joined()
        XCTAssertEqual(digest, "6c73616fffe0705bde2d4b79d60e1d9a461fb8799bd90fa28c00fde36adff33f",
                       "SubscriptionService.swift changed; the paywall retry may only READ it")
        let bridge = try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/PaywallLiveBridge.swift")
        XCTAssertTrue(bridge.contains("await service.setup()"), "the retry uses the method that already exists")
    }

    // MARK: - hunt #9 fix round 1 (2026-09-20; ruling T3-1)

    /// The controller's screenshot review of `paywall-unreachable.png` found the plan cards still
    /// drawing "$79.99"/"$9.99" from the fallback constants, merely dimmed. Ruling T3-1: a dimmed
    /// price is still a stated price — with no product the cards are not drawn at all (house rule:
    /// empty modules disappear, `CLAUDE.md` Do-NOT 8), superseding the plan's own state matrix
    /// ("cards dimmed").
    /// *** NAMED MUTANT (cards-drawn-without-products) — move `TithePlansBlock(` outside the
    ///     `if productsAvailable {` guard (or delete the guard): dies on the ordering assertion
    ///     below. ***
    func test_thePaywallDrawsNoPlanCardsWithoutAProduct() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/PaywallScreen.swift"))
        XCTAssertFalse(code.contains(".opacity(productsAvailable ? 1 : TitheOpacity.heavy)"),
                       "dimming the cards is superseded by T3-1 — they must not draw at all")
        guard let guardRange = code.range(of: "if productsAvailable {"),
              let cardsRange = code.range(of: "TithePlansBlock(") else {
            XCTFail("expected both the productsAvailable guard and the plans block in the source")
            return
        }
        XCTAssertTrue(guardRange.lowerBound < cardsRange.lowerBound,
                      "the plan cards must be drawn inside the productsAvailable guard, not before it")
        // Fix round 3 (2026-09-20, review). The retry control's own internal horizontal padding
        // insets its LABEL from its tap target's leading edge — without this compensation the
        // label renders to the right of the notice text above it even though the two views share
        // a bounding-box leading edge (`TitheQuietTextButton` is unchanged; only this call site
        // compensates for its own padding, by name, not a magic number).
        XCTAssertTrue(code.contains(".padding(.leading, -TitheQuietTextButton.Metrics.horizontalPadding)"),
                      "the retry label must be shifted left by exactly the button's own inset, named, not a magic number")
    }

    /// Fix round 1: the DEBUG single-screen fixture route never wired `isPrimaryEnabled` at all
    /// (`PaywallScreen`'s own default is `true`), which is what let "Start the trial" render at
    /// full brightness in the unreachable capture. One rule, `productsAvailable && !isRetrying`,
    /// carried inside `paywallStoreState` itself so the CTA can never drift from the cards again.
    /// *** NAMED MUTANT (cta-enabled-without-products) — return `true` for `isPrimaryEnabled`
    ///     regardless of `productsAvailable`: dies on the second/third assertions below. ***
    func test_paywallStoreStateKeepsTheCTAConsistentWithProducts() {
        XCTAssertEqual(ScreenFixtures.paywallStoreState(from: []).isPrimaryEnabled, true)
        XCTAssertEqual(ScreenFixtures.paywallStoreState(from: ["-titheSeedPaywallStore", "unavailable"]).isPrimaryEnabled, false)
        XCTAssertEqual(ScreenFixtures.paywallStoreState(from: ["-titheSeedPaywallStore", "retrying"]).isPrimaryEnabled, false)
    }

    /// The router call site itself must pass the fixture's `isPrimaryEnabled`, not silently rely
    /// on `PaywallScreen`'s own default — that silent reliance is the exact regression.
    func test_theRouterWiresIsPrimaryEnabledFromTheFixture() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Debug/DebugScreenRouter.swift"))
        XCTAssertTrue(code.contains("isPrimaryEnabled: store.isPrimaryEnabled"),
                      "the paywall fixture route must wire isPrimaryEnabled explicitly")
    }

    // MARK: - hunt #9 fix round 2 (2026-09-20)

    /// Review finding 4: `paywall-retrying.png` showed "Restore purchases" bright while the real
    /// flow dims it — the fixture route never carried `isRestoreEnabled` at all. Restore is
    /// disabled only while retrying (NOT while merely unavailable — a returning subscriber needs
    /// it most exactly then, matching `RedesignPaywallFlowModel.isRestoreEnabled`).
    /// *** NAMED MUTANT (restore-enabled-while-retrying) — return `true` for `isRestoreEnabled`
    ///     regardless of `isRetrying`: dies on the third assertion below. ***
    func test_paywallStoreStateKeepsRestoreDisabledOnlyWhileRetrying() {
        XCTAssertEqual(ScreenFixtures.paywallStoreState(from: []).isRestoreEnabled, true)
        XCTAssertEqual(ScreenFixtures.paywallStoreState(from: ["-titheSeedPaywallStore", "unavailable"]).isRestoreEnabled, true)
        XCTAssertEqual(ScreenFixtures.paywallStoreState(from: ["-titheSeedPaywallStore", "retrying"]).isRestoreEnabled, false)
    }

    /// The router call site itself must pass the fixture's `isRestoreEnabled`, not silently rely
    /// on `PaywallScreen`'s own default.
    func test_theRouterWiresIsRestoreEnabledFromTheFixture() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Debug/DebugScreenRouter.swift"))
        XCTAssertTrue(code.contains("isRestoreEnabled: store.isRestoreEnabled"),
                      "the paywall fixture route must wire isRestoreEnabled explicitly")
    }
}
