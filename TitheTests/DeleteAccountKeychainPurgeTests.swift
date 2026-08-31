import XCTest
@testable import Tithe

/// Pins the deletion path's local bank-data cleanup.
///
/// Finding 2026-08-16 (FINDING-2026-08-16-keychain-survives-deletion.md):
/// `AuthService.deleteAccount()` cleared only the LEGACY Keychain key, but
/// linked accounts live under role keys (.source / .destination) — and the
/// store's own migration actively moves legacy entries to .source, after
/// which the legacy-only clear removes nothing. Bank institution, account
/// name, mask, and type survived Delete Account, contradicting task #42's
/// "nothing left behind" promise and the App Store 5.1.1(v) claim.
///
/// These tests pin the seam `AuthService.purgeLocalBankData()` — the local
/// cleanup `deleteAccount()` runs after the server call succeeds.
final class DeleteAccountKeychainPurgeTests: XCTestCase {

    // MARK: - Setup

    override func setUp() {
        super.setUp()
        // Clean slate: legacy + both role keys + App Group copy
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
        super.tearDown()
    }

    // MARK: - Fixtures

    private let sourceAccount = LinkedAccount(
        institutionName: "Chase",
        accountName: "Total Checking",
        accountMask: "4289",
        accountType: "checking"
    )

    private let destinationAccount = LinkedAccount(
        institutionName: "Ally",
        accountName: "Online Savings",
        accountMask: "7710",
        accountType: "savings"
    )

    // MARK: - Tests

    /// THE pin of the finding: accounts saved under BOTH role keys are gone
    /// after the deletion path's local cleanup. The legacy-only clear this
    /// replaces left both standing.
    func test_purgeLocalBankData_clearsBothRoleKeys() {
        let store = LinkedAccountStore()
        store.save(sourceAccount, role: .source)
        store.save(destinationAccount, role: .destination)

        AuthService.purgeLocalBankData()

        XCTAssertNil(store.load(role: .source),
                     "source account must not survive Delete Account")
        XCTAssertNil(store.load(role: .destination),
                     "destination account must not survive Delete Account")
    }

    /// The legacy entry (pre-role installs that never triggered migration)
    /// is still cleared — the fix widens the sweep, it must not narrow it.
    func test_purgeLocalBankData_stillClearsLegacyEntry() {
        KeychainService.save(sourceAccount)

        AuthService.purgeLocalBankData()

        XCTAssertNil(KeychainService.load(),
                     "legacy Keychain entry must not survive Delete Account")
    }

    /// The App Group UserDefaults copy (migration source, step 3 of
    /// LinkedAccountStore.load()) is cleared too — LinkedAccountStore.clear()
    /// owns that key, and the deletion path now goes through it.
    func test_purgeLocalBankData_clearsAppGroupCopy() {
        guard let data = try? JSONEncoder().encode(sourceAccount) else {
            XCTFail("Failed to encode fixture")
            return
        }
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.linkedAccount)

        AuthService.purgeLocalBankData()

        XCTAssertNil(AppGroup.defaults.data(forKey: AppGroup.Keys.linkedAccount),
                     "App Group copy of the linked account must not survive Delete Account")
    }

    /// Purging with nothing stored is harmless — the deletion path must not
    /// depend on what happens to be present.
    func test_purgeLocalBankData_isHarmlessWhenNothingStored() {
        AuthService.purgeLocalBankData()

        XCTAssertNil(LinkedAccountStore().load(role: .source))
        XCTAssertNil(LinkedAccountStore().load(role: .destination))
        XCTAssertNil(KeychainService.load())
    }
}
