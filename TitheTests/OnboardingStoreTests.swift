import XCTest
@testable import Tithe

final class OnboardingStoreTests: XCTestCase {

    var store: OnboardingStore!

    // MARK: - Setup / Teardown

    override func setUp() {
        super.setUp()
        store = OnboardingStore()
        store.clear()
    }

    override func tearDown() {
        store.clear()
        store = nil
        super.tearDown()
    }

    // MARK: - isOnboardingComplete

    func test_saveLoad_isOnboardingComplete_true() {
        store.saveIsOnboardingComplete(true)
        XCTAssertTrue(store.loadIsOnboardingComplete())
    }

    func test_saveLoad_isOnboardingComplete_false() {
        store.saveIsOnboardingComplete(true)
        store.saveIsOnboardingComplete(false)
        XCTAssertFalse(store.loadIsOnboardingComplete())
    }

    func test_loadIsOnboardingComplete_emptyStore_returnsFalse() {
        XCTAssertFalse(store.loadIsOnboardingComplete())
    }

    // MARK: - selectedMethod

    func test_saveLoad_selectedMethod_future() {
        store.saveSelectedMethod(.future)
        XCTAssertEqual(store.loadSelectedMethod(), .future)
    }

    func test_saveLoad_selectedMethod_cause() {
        store.saveSelectedMethod(.cause)
        XCTAssertEqual(store.loadSelectedMethod(), .cause)
    }

    func test_saveLoad_selectedMethod_wellbeing() {
        store.saveSelectedMethod(.wellbeing)
        XCTAssertEqual(store.loadSelectedMethod(), .wellbeing)
    }

    func test_loadSelectedMethod_emptyStore_returnsNil() {
        XCTAssertNil(store.loadSelectedMethod())
    }

    func test_saveSelectedMethod_nil_removesValue() {
        store.saveSelectedMethod(.future)
        store.saveSelectedMethod(nil)
        XCTAssertNil(store.loadSelectedMethod())
    }

    // MARK: - titheAmount

    func test_saveLoad_titheAmount() {
        store.saveTitheAmount(10.0)
        XCTAssertEqual(store.loadTitheAmount(), 10.0)
    }

    func test_saveLoad_titheAmount_fractional() {
        // Above TitheAmountPolicy.floor so the round-trip isn't clamped —
        // sub-floor clamping has its own test in ProtectedDataGuardTests.
        store.saveTitheAmount(17.5)
        XCTAssertEqual(store.loadTitheAmount() ?? 0.0, 17.5, accuracy: 0.001)
    }

    func test_loadTitheAmount_emptyStore_returnsNil() {
        XCTAssertNil(store.loadTitheAmount())
    }

    // MARK: - stepsBenchmark

    func test_saveLoad_stepsBenchmark() {
        store.saveStepsBenchmark(8000)
        XCTAssertEqual(store.loadStepsBenchmark(), 8000)
    }

    func test_loadStepsBenchmark_emptyStore_returnsNil() {
        XCTAssertNil(store.loadStepsBenchmark())
    }

    // FitnessGoalPolicy (founder ruling 2026-07-20): 8,000–30,000 steps,
    // 30–180 active minutes, clamped both directions like TitheAmountPolicy.

    func test_stepsBenchmark_clampsLegacyBelowFloor() {
        store.saveStepsBenchmark(2000)
        XCTAssertEqual(store.loadStepsBenchmark(), FitnessGoalPolicy.stepsFloor)
    }

    func test_stepsBenchmark_clampsAboveCap() {
        store.saveStepsBenchmark(45_000)
        XCTAssertEqual(store.loadStepsBenchmark(), FitnessGoalPolicy.stepsCap)
    }

    func test_activeMinutesBenchmark_clampsIntoPolicyRange() {
        store.saveActiveMinutesBenchmark(10)
        XCTAssertEqual(store.loadActiveMinutesBenchmark(), FitnessGoalPolicy.minutesFloor)
        store.saveActiveMinutesBenchmark(300)
        XCTAssertEqual(store.loadActiveMinutesBenchmark(), FitnessGoalPolicy.minutesCap)
    }

    // MARK: - caloriesBenchmark

    func test_saveLoad_caloriesBenchmark() {
        store.saveCaloriesBenchmark(300)
        XCTAssertEqual(store.loadCaloriesBenchmark(), 300)
    }

    func test_loadCaloriesBenchmark_emptyStore_returnsNil() {
        XCTAssertNil(store.loadCaloriesBenchmark())
    }

    // MARK: - clear

    func test_clear_removesAllValues() {
        store.saveIsOnboardingComplete(true)
        store.saveSelectedMethod(.future)
        store.saveTitheAmount(10.0)
        store.saveStepsBenchmark(8000)
        store.saveCaloriesBenchmark(300)

        store.clear()

        XCTAssertFalse(store.loadIsOnboardingComplete())
        XCTAssertNil(store.loadSelectedMethod())
        XCTAssertNil(store.loadTitheAmount())
        XCTAssertNil(store.loadStepsBenchmark())
        XCTAssertNil(store.loadCaloriesBenchmark())
    }

    // MARK: - destinationName (C2, staged)

    func test_saveLoad_destinationName_roundTripsSanitized() {
        store.saveDestinationName("  the   house  ")
        XCTAssertEqual(store.loadDestinationName(), "the house")
    }

    func test_saveDestinationName_emptyOrWhitespace_clears() {
        store.saveDestinationName("the house")
        store.saveDestinationName("   ")
        XCTAssertNil(store.loadDestinationName())
    }

    func test_saveDestinationName_nil_clears() {
        store.saveDestinationName("the house")
        store.saveDestinationName(nil)
        XCTAssertNil(store.loadDestinationName())
    }

    func test_clear_removesDestinationName() {
        store.saveDestinationName("the house")
        store.clear()
        XCTAssertNil(store.loadDestinationName())
    }

    func test_destinationNaming_capsAtMaxLength() {
        let long = String(repeating: "a", count: 60)
        XCTAssertEqual(DestinationNaming.sanitize(long)?.count, DestinationNaming.maxLength)
    }

    func test_destinationNaming_consequenceLine_usesCustomName() {
        XCTAssertEqual(
            DestinationNaming.consequenceLine(amount: 5, fallbackLabel: "savings", customName: "the house"),
            "$5 to the house if you break early"
        )
    }

    func test_destinationNaming_consequenceLine_fallsBackToShippedWording() {
        XCTAssertEqual(
            DestinationNaming.consequenceLine(amount: 5, fallbackLabel: "savings", customName: nil),
            "$5 to savings if you break early"
        )
    }
}

// MARK: - Charity-Picker Routing (build 23 — appended here, no new test file,
// matching the no-new-project-entries build-night rule)

@MainActor
final class CharityPickerRoutingTests: XCTestCase {

    /// The .cause flow inserts charityPicker between amount and notifications.
    /// Frozen-rawValue rule: the case is tail-appended, so FLOW position comes
    /// from nextScreen/previousScreen — which is exactly what these lock down.
    func testCauseFlow_amountToCharityPickerToNotifications_andBack() {
        let state = OnboardingState()
        state.selectedMethod = .cause
        state.currentScreen = .amount

        state.advance()
        XCTAssertEqual(state.currentScreen, .charityPicker,
                       ".cause: amount must route to the charity picker")
        state.advance()
        XCTAssertEqual(state.currentScreen, .notifications)

        state.goBack()
        XCTAssertEqual(state.currentScreen, .charityPicker,
                       "Back from notifications on .cause returns to the picker")
        state.goBack()
        XCTAssertEqual(state.currentScreen, .amount)
    }

    /// Savings regression: .future still routes amount → linkAccounts,
    /// untouched by the picker insertion.
    func testFutureFlow_amountStillRoutesToLinkAccounts() {
        let state = OnboardingState()
        state.selectedMethod = .future
        state.currentScreen = .amount

        state.advance()
        XCTAssertEqual(state.currentScreen, .linkAccounts)
    }

    /// The tail-appended case must still get mid-flow chrome: progress bar
    /// (its rawValue falls outside the howItWorks…notifications range, so it is
    /// included explicitly), back button, and self-chromed app styling.
    func testCharityPickerChromeMembership() {
        XCTAssertTrue(OnboardingScreen.charityPicker.showsProgressBar)
        XCTAssertTrue(OnboardingScreen.charityPicker.showsBackButton)
        XCTAssertTrue(OnboardingScreen.charityPicker.usesAppChrome)
    }
}
