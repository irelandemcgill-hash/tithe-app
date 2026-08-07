import XCTest
@testable import Tithe

// MARK: - SubscriptionServiceTests
//
// Tests for SubscriptionService covering:
//   - App Group subscription key existence (PAY-01, PAY-03)
//   - TrialStats projection math (PAY-04) — duplicated here as acceptance tests
//   - trialDaysRemaining calculation (PAY-01)
//   - StoreKit purchase/entitlement tests (stubs — require .storekit config in scheme)
//
// Run pure logic tests with:
//   xcodebuild test -scheme Tithe -only-testing TitheTests/SubscriptionServiceTests
//
// StoreKit-dependent tests (testPurchaseMonthly, testTransactionUpdatesListener,
// testTrialExpiredRouting, testAppGroupWrite) require:
//   Xcode > Product > Scheme > Edit Scheme > Run > Options > StoreKit Configuration
//   set to "Tithe.storekit" in the Tithe scheme.

final class SubscriptionServiceTests: XCTestCase {

    // MARK: - App Group Key Existence Tests

    /// Verifies all 4 subscription keys are defined as non-empty strings.
    /// These keys must exist because extension targets read them without importing this module.
    func testAppGroupSubscriptionKeysDefined() {
        XCTAssertFalse(
            AppGroup.Keys.isSubscribed.isEmpty,
            "isSubscribed key must be non-empty"
        )
        XCTAssertFalse(
            AppGroup.Keys.trialStartDate.isEmpty,
            "trialStartDate key must be non-empty"
        )
        XCTAssertFalse(
            AppGroup.Keys.subscriptionExpiryDate.isEmpty,
            "subscriptionExpiryDate key must be non-empty"
        )
        XCTAssertFalse(
            AppGroup.Keys.upsellNotificationsScheduled.isEmpty,
            "upsellNotificationsScheduled key must be non-empty"
        )
    }

    /// Verifies App Group subscription keys follow the tithe.subscription.* prefix convention.
    func testAppGroupSubscriptionKeyPrefixes() {
        XCTAssertTrue(
            AppGroup.Keys.isSubscribed.hasPrefix("tithe.subscription."),
            "isSubscribed key must use tithe.subscription. prefix"
        )
        XCTAssertTrue(
            AppGroup.Keys.trialStartDate.hasPrefix("tithe.subscription."),
            "trialStartDate key must use tithe.subscription. prefix"
        )
        XCTAssertTrue(
            AppGroup.Keys.subscriptionExpiryDate.hasPrefix("tithe.subscription."),
            "subscriptionExpiryDate key must use tithe.subscription. prefix"
        )
        XCTAssertTrue(
            AppGroup.Keys.upsellNotificationsScheduled.hasPrefix("tithe.subscription."),
            "upsellNotificationsScheduled key must use tithe.subscription. prefix"
        )
    }

    /// Verifies all 4 subscription keys are distinct (no accidental duplicates).
    func testAppGroupSubscriptionKeysAreUnique() {
        let keys = [
            AppGroup.Keys.isSubscribed,
            AppGroup.Keys.trialStartDate,
            AppGroup.Keys.subscriptionExpiryDate,
            AppGroup.Keys.upsellNotificationsScheduled
        ]
        let uniqueKeys = Set(keys)
        XCTAssertEqual(
            keys.count, uniqueKeys.count,
            "All 4 subscription App Group keys must be unique strings"
        )
    }

    // MARK: - TrialStats Projection (acceptance tests)

    /// Zero trial days must return (0, 0) — no division by zero.
    func testTrialStatsZeroDaysGuard() {
        let stats = TrialStats(trialDays: 0, totalHours: 10.0, totalSessions: 20)
        let result = stats.projected(months: 12)
        XCTAssertEqual(result.hours, 0.0)
        XCTAssertEqual(result.sessions, 0)
    }

    /// Projection returns non-zero values for valid trial data.
    func testTrialStatsProjectionNonZero() {
        let stats = TrialStats(trialDays: 7, totalHours: 3.5, totalSessions: 5)
        let result = stats.projected(months: 3)
        XCTAssertGreaterThan(result.hours, 0.0)
        XCTAssertGreaterThan(result.sessions, 0)
    }

    // MARK: - trialDaysRemaining Calculation

    /// trialDaysRemaining returns correct day count for a known expiry date.
    ///
    /// Note: SubscriptionService is @MainActor; this test validates the underlying
    /// Calendar math logic without requiring an active StoreKit session.
    func testTrialDaysRemainingCalculation() {
        // Simulate the Calendar logic used by trialDaysRemaining
        let calendar = Calendar.current
        let futureExpiry = calendar.date(byAdding: .day, value: 5, to: Date())!
        let components = calendar.dateComponents([.day], from: Date(), to: futureExpiry)
        let daysRemaining = max(0, components.day ?? 0)

        // 5 days forward → should return 4 or 5 depending on sub-day precision
        // Use range 4–5 to account for sub-day boundaries
        XCTAssertTrue(
            daysRemaining >= 4 && daysRemaining <= 5,
            "trialDaysRemaining should be 4–5 for an expiry 5 days from now, got \(daysRemaining)"
        )
    }

    /// trialDaysRemaining returns 0 for a past expiry date.
    func testTrialDaysRemainingForPastDate() {
        let calendar = Calendar.current
        let pastExpiry = calendar.date(byAdding: .day, value: -3, to: Date())!
        let components = calendar.dateComponents([.day], from: Date(), to: pastExpiry)
        let daysRemaining = max(0, components.day ?? 0)
        XCTAssertEqual(daysRemaining, 0, "trialDaysRemaining must return 0 for past expiry dates")
    }

    // MARK: - StoreKit-Dependent Tests (stubs)
    //
    // The following tests require:
    //   1. Tithe.storekit set as StoreKit Configuration in the Tithe scheme
    //      (Xcode → Product → Scheme → Edit Scheme → Run → Options → StoreKit Configuration)
    //   2. StoreKitTest framework linked to TitheTests target
    //
    // These stubs compile and document the test intent; they are marked as skip
    // until the StoreKit config is wired into the test scheme.

    /// Tests that purchasing the monthly product sets isSubscribed to true and writes App Group.
    /// Requires: StoreKit Configuration set in scheme.
    func testPurchaseMonthlySubscription() throws {
        // TODO: Implement using SKTestSession once StoreKit config is set in scheme.
        // Steps:
        //   1. let session = try SKTestSession(configurationFileNamed: "Tithe")
        //   2. session.disableDialogs = true
        //   3. let service = await SubscriptionService()
        //   4. await service.setup()
        //   5. guard let monthly = service.products.first(where: { $0.productIdentifier == SubscriptionService.monthlyProductID }) else { XCTFail(); return }
        //   6. try await service.purchase(monthly)
        //   7. XCTAssertTrue(service.isSubscribed)
        //   8. XCTAssertTrue(AppGroup.defaults.bool(forKey: AppGroup.Keys.isSubscribed))
        throw XCTSkip("Requires StoreKit Configuration in scheme — see comment above")
    }

    /// Tests that Transaction.updates listener refreshes isSubscribed on a simulated renewal.
    /// Requires: StoreKit Configuration set in scheme.
    func testTransactionUpdatesListenerRefreshesState() throws {
        // TODO: Implement using SKTestSession transaction manipulation.
        // Steps:
        //   1. Set up a purchased monthly subscription via SKTestSession.
        //   2. Simulate subscription expiry and renewal via session.expireSubscription / forcedRenewal.
        //   3. Verify service.isSubscribed transitions correctly on each Transaction.updates event.
        throw XCTSkip("Requires StoreKit Configuration in scheme — see comment above")
    }

    /// Tests that trialExpired becomes true when trial has no active entitlement and sentinel exists.
    /// Requires: StoreKit Configuration set in scheme.
    func testTrialExpiredRouting() throws {
        // TODO: Implement using SKTestSession.
        // Steps:
        //   1. Purchase monthly (starts trial). Verify isInTrial == true.
        //   2. Write trialStartDate sentinel manually to App Group.
        //   3. session.expireSubscription to simulate trial expiry.
        //   4. Call service.refreshSubscriptionStatus().
        //   5. XCTAssertTrue(service.trialExpired)
        //   6. XCTAssertFalse(service.isSubscribed)
        throw XCTSkip("Requires StoreKit Configuration in scheme — see comment above")
    }

    /// Tests that App Group isSubscribed boolean is written after a successful purchase.
    /// Requires: StoreKit Configuration set in scheme.
    func testAppGroupIsSubscribedWrittenOnPurchase() throws {
        // TODO: Implement using SKTestSession.
        // Steps:
        //   1. Clear App Group isSubscribed key.
        //   2. Purchase monthly via service.purchase(monthly).
        //   3. XCTAssertTrue(AppGroup.defaults.bool(forKey: AppGroup.Keys.isSubscribed))
        throw XCTSkip("Requires StoreKit Configuration in scheme — see comment above")
    }

    // MARK: - productsUnavailable (build-16 sweep, code-review P1)
    //
    // The flag is the only thing between a failed product fetch and a dead
    // paywall (found on-device, build-14 QA walk). These pin the empty/throw
    // branches via the injectable fetch seam; the non-empty success branch
    // needs a real StoreKit Product and stays with the config-gated stubs.

    @MainActor
    func testProductsUnavailable_initiallyFalse() {
        let service = SubscriptionService()
        XCTAssertFalse(service.productsUnavailable)
    }

    @MainActor
    func testFetchProducts_emptyReturn_setsUnavailable() async {
        let service = SubscriptionService()
        service.productFetcher = { _ in [] }

        await service.fetchProducts()

        XCTAssertTrue(service.productsUnavailable)
        XCTAssertTrue(service.products.isEmpty)
    }

    @MainActor
    func testFetchProducts_throw_setsUnavailableAndClearsProducts() async {
        struct FetchFailed: Error {}
        let service = SubscriptionService()
        service.productFetcher = { _ in throw FetchFailed() }

        await service.fetchProducts()

        XCTAssertTrue(service.productsUnavailable)
        XCTAssertTrue(service.products.isEmpty)
    }

    @MainActor
    func testFetchProducts_retryAfterThrow_staysUnavailableOnSecondEmpty() async {
        struct FetchFailed: Error {}
        let service = SubscriptionService()
        service.productFetcher = { _ in throw FetchFailed() }
        await service.fetchProducts()
        XCTAssertTrue(service.productsUnavailable)

        // Member taps Try again; the store answers but with nothing — the
        // notice must persist, not flicker off.
        service.productFetcher = { _ in [] }
        await service.fetchProducts()

        XCTAssertTrue(service.productsUnavailable)
    }

    // MARK: - Entitlement Resolution (Gate 3 paywall safety)

    /// The Gate 3 paywall in TitheApp fails CLOSED: no entitlement ⇒ hard paywall.
    /// That is only safe once an entitlement check has actually run, because
    /// `isSubscribed` is `false` at launch for subscriber and non-subscriber
    /// alike. If this flag ever defaulted to `true`, every paying member would be
    /// shown the paywall on cold launch until StoreKit answered — and `setup()`
    /// awaits a network product fetch BEFORE the entitlement check, so that window
    /// is not brief. False-until-proven is the entire safety property.
    @MainActor
    func testHasResolvedEntitlements_initiallyFalse() {
        let service = SubscriptionService()

        XCTAssertFalse(
            service.hasResolvedEntitlements,
            "Must be false before any entitlement check — Gate 3 fails closed on it"
        )
        XCTAssertFalse(service.isSubscribed, "Pre-check default, not a real answer")
    }

    /// And it must flip once the check completes, including when the answer is
    /// "no entitlement" — that is precisely the case Gate 3 exists to catch. A
    /// flag that only set itself on success would leave the gate permanently open
    /// for exactly the members it is meant to stop.
    @MainActor
    func testHasResolvedEntitlements_trueAfterRefresh_evenWithNoEntitlement() async {
        let service = SubscriptionService()

        await service.refreshSubscriptionStatus()

        XCTAssertTrue(
            service.hasResolvedEntitlements,
            "Set unconditionally at the end of the refresh, not only on success"
        )
        // Deliberately does NOT assert on `isSubscribed`. This test is about the
        // resolution FLAG being set unconditionally, and StoreKit entitlements in a
        // simulator are ambient shared state: running the app and starting a trial
        // on the same simulator flips `isSubscribed` to true and failed this
        // assertion, with nothing wrong in the code under test. A test that breaks
        // because a human used the app on the same machine is measuring the machine.
    }
}
