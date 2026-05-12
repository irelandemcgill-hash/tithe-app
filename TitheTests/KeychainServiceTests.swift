import XCTest
@testable import Tithe

final class KeychainServiceTests: XCTestCase {

    // MARK: - Setup

    override func setUp() {
        super.setUp()
        // Ensure a clean Keychain state before every test (legacy + keyed entries)
        KeychainService.clear()
        KeychainService.clear(key: .source)
        KeychainService.clear(key: .destination)
    }

    override func tearDown() {
        KeychainService.clear()
        KeychainService.clear(key: .source)
        KeychainService.clear(key: .destination)
        super.tearDown()
    }

    // MARK: - Fixtures

    private let testAccount = LinkedAccount(
        institutionName: "Chase",
        accountName: "Total Checking",
        accountMask: "4289",
        accountType: "checking"
    )

    private let updatedAccount = LinkedAccount(
        institutionName: "Wells Fargo",
        accountName: "Everyday Checking",
        accountMask: "9876",
        accountType: "checking"
    )

    // MARK: - Tests

    /// save then load returns identical LinkedAccount
    func test_saveLoad_returnsIdenticalAccount() {
        KeychainService.save(testAccount)
        let loaded = KeychainService.load()
        XCTAssertEqual(loaded, testAccount, "Loaded account must match saved account")
    }

    /// load when nothing saved returns nil
    func test_load_whenNothingSaved_returnsNil() {
        let loaded = KeychainService.load()
        XCTAssertNil(loaded, "load() must return nil when nothing has been saved")
    }

    /// save twice (upsert/overwrite) returns the second value, not the first
    func test_saveOverwrite_returnsSecondValue() {
        KeychainService.save(testAccount)
        KeychainService.save(updatedAccount)
        let loaded = KeychainService.load()
        XCTAssertEqual(loaded, updatedAccount, "Second save must overwrite the first")
        XCTAssertNotEqual(loaded, testAccount, "First value must not be returned after overwrite")
    }

    /// clear then load returns nil
    func test_clearThenLoad_returnsNil() {
        KeychainService.save(testAccount)
        KeychainService.clear()
        let loaded = KeychainService.load()
        XCTAssertNil(loaded, "load() must return nil after clear()")
    }

    /// save then clear then save new value returns new value (full cycle)
    func test_fullCycle_saveClearSaveNew_returnsNewValue() {
        KeychainService.save(testAccount)
        KeychainService.clear()
        KeychainService.save(updatedAccount)
        let loaded = KeychainService.load()
        XCTAssertEqual(loaded, updatedAccount, "After full cycle, new value must be returned")
    }
}
