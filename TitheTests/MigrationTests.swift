import XCTest
@testable import Tithe

final class MigrationTests: XCTestCase {

    // MARK: - Keys used by the old OnboardingState.Keys enum (bare, no prefix)

    private let legacyIsOnboardingCompleteKey = "isOnboardingComplete"
    private let legacySelectedMethodKey = "selectedMethod"
    private let legacyTitheAmountKey = "titheAmount"
    private let legacyStepsBenchmarkKey = "stepsBenchmark"
    private let legacyCaloriesBenchmarkKey = "caloriesBenchmark"
    private let legacyLinkedAccountKey = "linkedAccount"
    private let legacyLastDonationKey = "lastDonation"
    private let legacySelectedCharityKey = "selectedCharity"

    // MARK: - Setup / Teardown

    override func setUp() {
        super.setUp()
        cleanAll()
        KeychainService.clear()
        KeychainService.clear(key: .source)
        KeychainService.clear(key: .destination)
    }

    override func tearDown() {
        cleanAll()
        KeychainService.clear()
        KeychainService.clear(key: .source)
        KeychainService.clear(key: .destination)
        super.tearDown()
    }

    private func cleanAll() {
        // Clean UserDefaults.standard legacy keys
        UserDefaults.standard.removeObject(forKey: legacyIsOnboardingCompleteKey)
        UserDefaults.standard.removeObject(forKey: legacySelectedMethodKey)
        UserDefaults.standard.removeObject(forKey: legacyTitheAmountKey)
        UserDefaults.standard.removeObject(forKey: legacyStepsBenchmarkKey)
        UserDefaults.standard.removeObject(forKey: legacyCaloriesBenchmarkKey)
        UserDefaults.standard.removeObject(forKey: legacySelectedCharityKey)
        UserDefaults.standard.removeObject(forKey: AppGroup.Keys.didMigrateToAppGroup)

        // Clean App Group new keys
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.isOnboardingComplete)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.titheAmount)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.stepsBenchmark)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.caloriesBenchmark)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedCharity)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.lastDonation)

        // Clean App Group legacy bare keys
        AppGroup.defaults.removeObject(forKey: legacyLinkedAccountKey)
        AppGroup.defaults.removeObject(forKey: legacyLastDonationKey)
        AppGroup.defaults.removeObject(forKey: legacySelectedCharityKey)
    }

    // MARK: - OnboardingState Migration Tests

    func test_migration_copiesIsOnboardingCompleteToAppGroup() {
        UserDefaults.standard.set(true, forKey: legacyIsOnboardingCompleteKey)

        OnboardingState.migrateLegacyDataIfNeeded()

        XCTAssertTrue(AppGroup.defaults.bool(forKey: AppGroup.Keys.isOnboardingComplete))
    }

    func test_migration_copiesSelectedMethodToAppGroup() {
        UserDefaults.standard.set(TitheMethod.cause.rawValue, forKey: legacySelectedMethodKey)

        OnboardingState.migrateLegacyDataIfNeeded()

        let raw = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod)
        XCTAssertEqual(raw, TitheMethod.cause.rawValue)
    }

    func test_migration_copiesTitheAmountToAppGroup() {
        UserDefaults.standard.set(12.5, forKey: legacyTitheAmountKey)

        OnboardingState.migrateLegacyDataIfNeeded()

        let amount = AppGroup.defaults.double(forKey: AppGroup.Keys.titheAmount)
        XCTAssertEqual(amount, 12.5, accuracy: 0.001)
    }

    func test_migration_copiesStepsBenchmarkToAppGroup() {
        UserDefaults.standard.set(10000, forKey: legacyStepsBenchmarkKey)

        OnboardingState.migrateLegacyDataIfNeeded()

        XCTAssertEqual(AppGroup.defaults.integer(forKey: AppGroup.Keys.stepsBenchmark), 10000)
    }

    func test_migration_copiesCaloriesBenchmarkToAppGroup() {
        UserDefaults.standard.set(500, forKey: legacyCaloriesBenchmarkKey)

        OnboardingState.migrateLegacyDataIfNeeded()

        XCTAssertEqual(AppGroup.defaults.integer(forKey: AppGroup.Keys.caloriesBenchmark), 500)
    }

    func test_migration_copiesSelectedCharityToAppGroup() throws {
        let charity = Charity(name: "Test Charity", category: "Other", everyOrgSlug: "test-charity")
        let charityData = try JSONEncoder().encode(charity)
        UserDefaults.standard.set(charityData, forKey: legacySelectedCharityKey)

        OnboardingState.migrateLegacyDataIfNeeded()

        let migratedData = AppGroup.defaults.data(forKey: AppGroup.Keys.selectedCharity)
        XCTAssertNotNil(migratedData)
        let decoded = try XCTUnwrap(migratedData.flatMap { try? JSONDecoder().decode(Charity.self, from: $0) })
        XCTAssertEqual(decoded.name, charity.name)
    }

    func test_migration_setsSentinel() {
        OnboardingState.migrateLegacyDataIfNeeded()

        XCTAssertTrue(UserDefaults.standard.bool(forKey: AppGroup.Keys.didMigrateToAppGroup))
    }

    func test_migration_isIdempotent_sentinelPreventsRerun() {
        // Set up legacy data
        UserDefaults.standard.set(true, forKey: legacyIsOnboardingCompleteKey)

        // Run migration once
        OnboardingState.migrateLegacyDataIfNeeded()
        XCTAssertTrue(AppGroup.defaults.bool(forKey: AppGroup.Keys.isOnboardingComplete))

        // Simulate changed legacy value — second migration should NOT overwrite App Group value
        AppGroup.defaults.set(false, forKey: AppGroup.Keys.isOnboardingComplete)
        UserDefaults.standard.set(false, forKey: legacyIsOnboardingCompleteKey)

        // Run migration again — sentinel should prevent it
        OnboardingState.migrateLegacyDataIfNeeded()

        // App Group value should remain unchanged (false, as set above)
        XCTAssertFalse(AppGroup.defaults.bool(forKey: AppGroup.Keys.isOnboardingComplete),
                       "Second migration run should be a no-op — sentinel must prevent re-execution")
    }

    func test_migration_doesNotWriteDefaultsForAbsentFields() {
        // Do NOT set any legacy values in UserDefaults.standard
        OnboardingState.migrateLegacyDataIfNeeded()

        // titheAmount should not exist in App Group (nil, not 0.0)
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.titheAmount),
                     "Migration should not write 0.0 for absent titheAmount")
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.stepsBenchmark),
                     "Migration should not write 0 for absent stepsBenchmark")
        XCTAssertNil(AppGroup.defaults.object(forKey: AppGroup.Keys.caloriesBenchmark),
                     "Migration should not write 0 for absent caloriesBenchmark")
    }

    // MARK: - LinkedAccountStore Key Migration Tests

    func test_linkedAccountStore_migratesFromLegacyKey() throws {
        let account = LinkedAccount(
            institutionName: "Test Bank",
            accountName: "Checking",
            accountMask: "1234",
            accountType: "checking"
        )
        let accountData = try JSONEncoder().encode(account)
        // Write under the OLD bare key directly into App Group
        AppGroup.defaults.set(accountData, forKey: legacyLinkedAccountKey)

        let store = LinkedAccountStore()
        let loaded = store.load()

        XCTAssertNotNil(loaded)
        XCTAssertEqual(loaded?.institutionName, account.institutionName)

        // Old key should be removed after migration
        XCTAssertNil(AppGroup.defaults.object(forKey: legacyLinkedAccountKey),
                     "Legacy key should be removed after LinkedAccountStore migration")
        // Account should now be in Keychain .source key (migrated from App Group legacy key)
        XCTAssertNotNil(KeychainService.load(key: .source), "Account must be in Keychain after migration")
    }

    func test_linkedAccountStore_prefersNewKeyOverLegacy() throws {
        let newAccount = LinkedAccount(
            institutionName: "New Bank",
            accountName: "Savings",
            accountMask: "5678",
            accountType: "savings"
        )
        let oldAccount = LinkedAccount(
            institutionName: "Old Bank",
            accountName: "Checking",
            accountMask: "1234",
            accountType: "checking"
        )

        // Write new account under prefixed key, old under legacy
        AppGroup.defaults.set(try JSONEncoder().encode(newAccount), forKey: AppGroup.Keys.linkedAccount)
        AppGroup.defaults.set(try JSONEncoder().encode(oldAccount), forKey: legacyLinkedAccountKey)

        let store = LinkedAccountStore()
        let loaded = store.load()

        XCTAssertEqual(loaded?.institutionName, "New Bank", "Should prefer new prefixed key over legacy")
    }

    // MARK: - DonationStore Key Migration Tests

    func test_donationStore_migratesLastDonationFromLegacyKey() throws {
        let result = DonationResult(
            charityName: "Test Charity",
            charitySlug: "test-charity",
            amount: 10.0,
            timestamp: Date()
        )
        let resultData = try JSONEncoder().encode(result)
        AppGroup.defaults.set(resultData, forKey: legacyLastDonationKey)

        let store = DonationStore()
        let loaded = store.loadLastDonation()

        XCTAssertNotNil(loaded)
        XCTAssertEqual(loaded?.charityName, result.charityName)
        XCTAssertNil(AppGroup.defaults.object(forKey: legacyLastDonationKey),
                     "Legacy key should be removed after DonationStore migration")
    }

    func test_donationStore_migratesSelectedCharityFromLegacyKey() throws {
        let charity = Charity(name: "Test Charity", category: "Other", everyOrgSlug: "test-charity")
        let charityData = try JSONEncoder().encode(charity)
        AppGroup.defaults.set(charityData, forKey: legacySelectedCharityKey)

        let store = DonationStore()
        let loaded = store.loadSelectedCharity()

        XCTAssertNotNil(loaded)
        XCTAssertEqual(loaded?.name, charity.name)
        XCTAssertNil(AppGroup.defaults.object(forKey: legacySelectedCharityKey),
                     "Legacy key should be removed after DonationStore migration")
    }
}
