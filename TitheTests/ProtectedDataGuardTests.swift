import XCTest
@testable import Tithe

final class ProtectedDataGuardTests: XCTestCase {

    var onboardingStore: OnboardingStore!
    var linkedAccountStore: LinkedAccountStore!
    var donationStore: DonationStore!

    // MARK: - Setup / Teardown

    override func setUp() {
        super.setUp()
        onboardingStore = OnboardingStore()
        linkedAccountStore = LinkedAccountStore()
        donationStore = DonationStore()

        // Clear all App Group state before each test
        clearAllAppGroupKeys()
        // Clear Keychain so LinkedAccountStore does not pick up stale data (legacy + keyed)
        KeychainService.clear()
        KeychainService.clear(key: .source)
        KeychainService.clear(key: .destination)
        // Also clear migration sentinel so tests don't trigger migration
        UserDefaults.standard.removeObject(forKey: AppGroup.Keys.didMigrateToAppGroup)
        // Set sentinel so migration doesn't overwrite our test data
        UserDefaults.standard.set(true, forKey: AppGroup.Keys.didMigrateToAppGroup)
    }

    override func tearDown() {
        clearAllAppGroupKeys()
        KeychainService.clear()
        KeychainService.clear(key: .source)
        KeychainService.clear(key: .destination)
        UserDefaults.standard.removeObject(forKey: AppGroup.Keys.didMigrateToAppGroup)
        onboardingStore = nil
        linkedAccountStore = nil
        donationStore = nil
        super.tearDown()
    }

    private func clearAllAppGroupKeys() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.isOnboardingComplete)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.titheAmount)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.stepsBenchmark)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.caloriesBenchmark)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedCharity)
    }

    // MARK: - handleProtectedDataAvailable reloads all fields

    func test_handleProtectedDataAvailable_reloadsIsOnboardingComplete() {
        // Write initial value
        onboardingStore.saveIsOnboardingComplete(false)
        let state = OnboardingState()
        XCTAssertFalse(state.isOnboardingComplete)

        // Update App Group to a different value
        onboardingStore.saveIsOnboardingComplete(true)

        // Trigger reload
        state.handleProtectedDataAvailable()

        XCTAssertTrue(state.isOnboardingComplete)
    }

    func test_handleProtectedDataAvailable_reloadsSelectedMethod() {
        onboardingStore.saveSelectedMethod(.future)
        let state = OnboardingState()
        XCTAssertEqual(state.selectedMethod, .future)

        // Update App Group
        onboardingStore.saveSelectedMethod(.cause)

        state.handleProtectedDataAvailable()

        XCTAssertEqual(state.selectedMethod, .cause)
    }

    func test_handleProtectedDataAvailable_reloadsTitheAmount() {
        onboardingStore.saveTitheAmount(10.0)
        let state = OnboardingState()
        XCTAssertEqual(state.titheAmount, 10.0, accuracy: 0.001)

        onboardingStore.saveTitheAmount(25.0)

        state.handleProtectedDataAvailable()

        XCTAssertEqual(state.titheAmount, 25.0, accuracy: 0.001)
    }

    func test_loadTitheAmount_clampsStoredValuesBelowFloor() {
        // Decision #16 raised the floor $1 -> $10 after installs existed
        // with lower saved amounts; stored sub-floor values ride up on read.
        onboardingStore.saveTitheAmount(2.0)
        XCTAssertEqual(onboardingStore.loadTitheAmount() ?? 0, TitheAmountPolicy.floor, accuracy: 0.001)

        onboardingStore.saveTitheAmount(TitheAmountPolicy.floor)
        XCTAssertEqual(onboardingStore.loadTitheAmount() ?? 0, TitheAmountPolicy.floor, accuracy: 0.001)

        onboardingStore.saveTitheAmount(42.0)
        XCTAssertEqual(onboardingStore.loadTitheAmount() ?? 0, 42.0, accuracy: 0.001)
    }

    func test_saveTitheAmount_clampsBothDirections() {
        // Build-16 sweep (security P1): the store clamps on write as well as
        // read, so no future write path can persist an out-of-range amount.
        onboardingStore.saveTitheAmount(250.0)
        XCTAssertEqual(onboardingStore.loadTitheAmount() ?? 0, TitheAmountPolicy.cap, accuracy: 0.001)

        onboardingStore.saveTitheAmount(1.0)
        XCTAssertEqual(onboardingStore.loadTitheAmount() ?? 0, TitheAmountPolicy.floor, accuracy: 0.001)
    }

    func test_handleProtectedDataAvailable_reloadsStepsBenchmark() {
        onboardingStore.saveStepsBenchmark(9000)
        let state = OnboardingState()
        XCTAssertEqual(state.stepsBenchmark, 9000)

        onboardingStore.saveStepsBenchmark(12000)

        state.handleProtectedDataAvailable()

        XCTAssertEqual(state.stepsBenchmark, 12000)
    }

    func test_handleProtectedDataAvailable_reloadsCaloriesBenchmark() {
        onboardingStore.saveCaloriesBenchmark(350)
        let state = OnboardingState()
        XCTAssertEqual(state.caloriesBenchmark, 350)

        onboardingStore.saveCaloriesBenchmark(500)

        state.handleProtectedDataAvailable()

        XCTAssertEqual(state.caloriesBenchmark, 500)
    }

    func test_handleProtectedDataAvailable_reloadsLinkedAccount() {
        let account = LinkedAccount(
            institutionName: "Chase",
            accountName: "Checking",
            accountMask: "4289",
            accountType: "checking"
        )
        // Save to .source key (the keyed API that store.load() checks first)
        linkedAccountStore.save(account, role: .source)

        let state = OnboardingState()
        XCTAssertEqual(state.linkedAccount, account)

        let updatedAccount = LinkedAccount(
            institutionName: "Wells Fargo",
            accountName: "Savings",
            accountMask: "1234",
            accountType: "savings"
        )
        // Overwrite .source key so reload picks up the new value
        linkedAccountStore.save(updatedAccount, role: .source)

        state.handleProtectedDataAvailable()

        XCTAssertEqual(state.linkedAccount, updatedAccount)
    }

    func test_handleProtectedDataAvailable_reloadsSelectedCharity() {
        let charity = Charity(name: "Khan Academy", category: "Education", everyOrgSlug: "khan-academy")
        donationStore.saveSelectedCharity(charity)

        let state = OnboardingState()
        XCTAssertEqual(state.selectedCharity, charity)

        let updatedCharity = Charity(name: "Feeding America", category: "Hunger Relief", everyOrgSlug: "feeding-america")
        donationStore.saveSelectedCharity(updatedCharity)

        state.handleProtectedDataAvailable()

        XCTAssertEqual(state.selectedCharity, updatedCharity)
    }

    // MARK: - Edge case: empty App Group (safe defaults)

    func test_handleProtectedDataAvailable_emptyAppGroup_usesDefaults() {
        // App Group is already cleared in setUp
        let state = OnboardingState()

        state.handleProtectedDataAvailable()

        XCTAssertFalse(state.isOnboardingComplete)
        XCTAssertNil(state.selectedMethod)
        XCTAssertEqual(state.titheAmount, TitheAmountPolicy.floor, accuracy: 0.001)
        XCTAssertEqual(state.stepsBenchmark, FitnessGoalPolicy.stepsFloor)
        XCTAssertEqual(state.caloriesBenchmark, 200)
        XCTAssertNil(state.linkedAccount)
        XCTAssertNil(state.selectedCharity)
    }

    // MARK: - Edge case: partial data

    func test_handleProtectedDataAvailable_partialData_preservesDefaults() {
        // Only set some fields
        onboardingStore.saveIsOnboardingComplete(true)
        onboardingStore.saveSelectedMethod(.wellbeing)
        // titheAmount, stepsBenchmark, caloriesBenchmark, linkedAccount, selectedCharity not set

        let state = OnboardingState()

        state.handleProtectedDataAvailable()

        XCTAssertTrue(state.isOnboardingComplete)
        XCTAssertEqual(state.selectedMethod, .wellbeing)
        XCTAssertEqual(state.titheAmount, TitheAmountPolicy.floor, accuracy: 0.001)
        XCTAssertEqual(state.stepsBenchmark, FitnessGoalPolicy.stepsFloor)
        XCTAssertEqual(state.caloriesBenchmark, 200)
        XCTAssertNil(state.linkedAccount)
        XCTAssertNil(state.selectedCharity)
    }

    func test_handleProtectedDataAvailable_selectedMethod_nil_doesNotClearExistingSelection() {
        // When App Group has no selectedMethod, reload should NOT overwrite existing selection.
        // The method only sets selectedMethod if loadSelectedMethod() returns non-nil.
        onboardingStore.saveSelectedMethod(.future)
        let state = OnboardingState()
        XCTAssertEqual(state.selectedMethod, .future)

        // Remove selectedMethod from App Group
        onboardingStore.saveSelectedMethod(nil)

        state.handleProtectedDataAvailable()

        // selectedMethod should remain unchanged (nil from store → no overwrite)
        XCTAssertEqual(state.selectedMethod, .future)
    }
}
