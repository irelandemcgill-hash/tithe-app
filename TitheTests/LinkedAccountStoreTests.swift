import XCTest
@testable import Tithe

final class LinkedAccountStoreTests: XCTestCase {

    // MARK: - Setup

    private var store: LinkedAccountStore!

    override func setUp() {
        super.setUp()
        store = LinkedAccountStore()

        // Ensure clean state: clear all Keychain keys (legacy + keyed) and App Group UserDefaults
        KeychainService.clear()
        KeychainService.clear(key: .source)
        KeychainService.clear(key: .destination)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
    }

    override func tearDown() {
        KeychainService.clear()
        KeychainService.clear(key: .source)
        KeychainService.clear(key: .destination)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
        store = nil
        super.tearDown()
    }

    // MARK: - Fixtures

    private let testAccount = LinkedAccount(
        institutionName: "Chase",
        accountName: "Total Checking",
        accountMask: "4289",
        accountType: "checking"
    )

    private let migratedAccount = LinkedAccount(
        institutionName: "Bank of America",
        accountName: "Advantage Checking",
        accountMask: "5555",
        accountType: "checking"
    )

    // MARK: - Tests

    /// save() stores via KeychainService — KeychainService.load() returns match
    func test_save_storesViaKeychain() {
        store.save(testAccount)
        let keychainLoaded = KeychainService.load()
        XCTAssertEqual(keychainLoaded, testAccount, "save() must store account in Keychain")
    }

    /// load() returns value from Keychain when present
    func test_load_returnsValueFromKeychain() {
        store.save(testAccount)
        let loaded = store.load()
        XCTAssertEqual(loaded, testAccount, "load() must return account from Keychain")
    }

    /// load() migrates from App Group UserDefaults when Keychain is empty
    /// — returns correct value, AND Keychain now has it, AND App Group key is deleted
    func test_load_migratesFromAppGroupWhenKeychainEmpty() {
        // Write JSON directly to App Group UserDefaults (simulating pre-migration state)
        guard let data = try? JSONEncoder().encode(migratedAccount) else {
            XCTFail("Failed to encode migratedAccount fixture")
            return
        }
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.linkedAccount)

        // Call load() — should trigger migration
        let loaded = store.load()

        // 1. Returns the correct account
        XCTAssertEqual(loaded, migratedAccount, "load() must return the migrated account")

        // 2. Account is now in Keychain (migrated to .source key)
        let keychainLoaded = KeychainService.load(key: .source)
        XCTAssertNotNil(keychainLoaded, "Keychain must contain the account after migration")
        XCTAssertEqual(keychainLoaded, migratedAccount, "Keychain must contain the migrated account")

        // 3. App Group key is deleted
        let appGroupData = AppGroup.defaults.data(forKey: AppGroup.Keys.linkedAccount)
        XCTAssertNil(appGroupData, "App Group entry must be deleted after migration")
    }

    /// load() returns nil when both Keychain and App Group are empty
    func test_load_returnsNilWhenBothEmpty() {
        let loaded = store.load()
        XCTAssertNil(loaded, "load() must return nil when both Keychain and App Group are empty")
    }

    /// clear() removes from Keychain — load() returns nil after clear()
    func test_clear_removesFromKeychain() {
        store.save(testAccount)
        store.clear()
        let loaded = store.load()
        XCTAssertNil(loaded, "load() must return nil after clear()")
    }

    // MARK: - M8 (founder conversion, register section T addendum 45)

    /// `SettlementService.hasLinkedDestination` reads the DESTINATION account, the one the
    /// witness matches credits into (ENG-3 C-1). It read the source account, so "not linked" on
    /// B4 and `settleSavings`' pre-flight tested the wrong account. Against the real Keychain.
    ///
    /// *** NAMED MUTANT `m8-source`: the default `hasLinkedAccount` back to `LinkedAccountStore().load()`; dies. ***
    @MainActor
    func test_hasLinkedDestinationReadsTheDestinationAccountNotTheSource() {
        AppGroup.defaults.removeObject(forKey: "linkedAccount")   // the bare legacy key `load()` migrates
        XCTAssertFalse(SettlementService().hasLinkedDestination, "nothing linked reads not linked")

        XCTAssertTrue(store.save(migratedAccount, role: .destination))
        XCTAssertTrue(SettlementService().hasLinkedDestination, "a destination alone is linked")

        store.clear(role: .destination)
        XCTAssertTrue(store.save(testAccount, role: .source))
        XCTAssertFalse(SettlementService().hasLinkedDestination, "a source alone is not a destination")
    }
}
