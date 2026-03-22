import XCTest
@testable import Tithe

final class AppGroupTests: XCTestCase {

    // MARK: - Setup / Teardown

    override func tearDown() {
        super.tearDown()
        // Clean up all App Group keys used in tests
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.isOnboardingComplete)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.titheAmount)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.stepsBenchmark)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.caloriesBenchmark)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.lastDonation)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedCharity)
    }

    // MARK: - Suite Name

    func test_suiteName_matchesEntitlement() {
        XCTAssertEqual(AppGroup.suiteName, "group.com.takeyourtithe.tithe")
    }

    // MARK: - defaults

    func test_defaults_returnsNonNilInstance() {
        // AppGroup.defaults force-unwraps — if it returns, it is non-nil
        let defaults = AppGroup.defaults
        XCTAssertNotNil(defaults)
    }

    func test_defaults_canReadAndWrite() {
        let testKey = "tithe.test.canReadWrite"
        AppGroup.defaults.set("hello", forKey: testKey)
        XCTAssertEqual(AppGroup.defaults.string(forKey: testKey), "hello")
        AppGroup.defaults.removeObject(forKey: testKey)
    }

    // MARK: - Keys prefix pattern

    func test_keys_isOnboardingComplete_hasPrefix() {
        XCTAssert(AppGroup.Keys.isOnboardingComplete.hasPrefix("tithe."))
    }

    func test_keys_selectedMethod_hasPrefix() {
        XCTAssert(AppGroup.Keys.selectedMethod.hasPrefix("tithe."))
    }

    func test_keys_titheAmount_hasPrefix() {
        XCTAssert(AppGroup.Keys.titheAmount.hasPrefix("tithe."))
    }

    func test_keys_stepsBenchmark_hasPrefix() {
        XCTAssert(AppGroup.Keys.stepsBenchmark.hasPrefix("tithe."))
    }

    func test_keys_caloriesBenchmark_hasPrefix() {
        XCTAssert(AppGroup.Keys.caloriesBenchmark.hasPrefix("tithe."))
    }

    func test_keys_linkedAccount_hasPrefix() {
        XCTAssert(AppGroup.Keys.linkedAccount.hasPrefix("tithe."))
    }

    func test_keys_lastDonation_hasPrefix() {
        XCTAssert(AppGroup.Keys.lastDonation.hasPrefix("tithe."))
    }

    func test_keys_selectedCharity_hasPrefix() {
        XCTAssert(AppGroup.Keys.selectedCharity.hasPrefix("tithe."))
    }

    func test_keys_didMigrateToAppGroup_hasPrefix() {
        XCTAssert(AppGroup.Keys.didMigrateToAppGroup.hasPrefix("tithe."))
    }

    // MARK: - Keys uniqueness

    func test_keys_allUnique() {
        let allKeys = [
            AppGroup.Keys.isOnboardingComplete,
            AppGroup.Keys.selectedMethod,
            AppGroup.Keys.titheAmount,
            AppGroup.Keys.stepsBenchmark,
            AppGroup.Keys.caloriesBenchmark,
            AppGroup.Keys.linkedAccount,
            AppGroup.Keys.lastDonation,
            AppGroup.Keys.selectedCharity,
            AppGroup.Keys.didMigrateToAppGroup,
        ]
        XCTAssertEqual(allKeys.count, Set(allKeys).count, "All key constants must be unique")
    }
}
