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

// MARK: - SignOutLocalPurgeTests

/// FD-130(a), staged 2026-09-20 (not yet founder-ruled). `AuthService.signOut()`
/// used to be `try Auth.auth().signOut()` and nothing else — a second member
/// signing in on the same device inherited the first member's local ledger
/// (`ConsequenceStore.swift:14`, `"tithe.consequence.records"`), so
/// `ObligationPolicy.gatesNextSession` could block *their* first session on
/// someone else's obligation. This pins the seam `AuthService
/// .purgeLocalDataOnSignOut(in:)` — the same local purge Delete Account runs
/// (`AppGroupPurge.everything()` + `purgeLocalBankData()`) — with an injected
/// UserDefaults suite for the App-Group half, so no Firebase call is needed
/// (mirrors `AppGroupPurgeTests` and `DeleteAccountKeychainPurgeTests` above).
final class SignOutLocalPurgeTests: XCTestCase {

    private func freshDefaults() -> UserDefaults {
        let name = "tithe.tests.signout.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    override func setUp() {
        super.setUp()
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

    /// THE pin: a seeded App-Group key (standing in for the local ledger,
    /// `ConsequenceStore`'s own key literal) is gone after the sign-out purge
    /// seam runs.
    /// *** NAMED MUTANT (signout-purge-skips-app-group) — delete the
    ///     `AppGroupPurge.everything(in: defaults)` line from
    ///     `purgeLocalDataOnSignOut`: dies here. ***
    func test_purgeLocalDataOnSignOut_clearsTheSeededLedgerKey() {
        let defaults = freshDefaults()
        defaults.set(Data("member A's obligation".utf8), forKey: "tithe.consequence.records")

        AuthService.purgeLocalDataOnSignOut(in: defaults)

        XCTAssertNil(defaults.data(forKey: "tithe.consequence.records"),
                     "a second member signing in on this device must not inherit the first member's local ledger")
    }

    /// The linked bank account (Keychain + its App Group copy) also does not
    /// survive sign-out — same local-bank purge Delete Account runs.
    /// *** NAMED MUTANT (signout-purge-skips-bank-data) — delete the
    ///     `purgeLocalBankData()` line from `purgeLocalDataOnSignOut`: dies
    ///     here. ***
    func test_purgeLocalDataOnSignOut_clearsLocalBankData() {
        let account = LinkedAccount(institutionName: "Chase", accountName: "Total Checking",
                                     accountMask: "4289", accountType: "checking")
        LinkedAccountStore().save(account, role: .source)

        AuthService.purgeLocalDataOnSignOut(in: freshDefaults())

        XCTAssertNil(LinkedAccountStore().load(role: .source),
                     "the first member's bank link must not survive sign-out on a shared device")
    }

    /// Purging with nothing stored is harmless — sign-out must not depend on
    /// what happens to be present.
    func test_purgeLocalDataOnSignOut_isHarmlessWhenNothingStored() {
        AuthService.purgeLocalDataOnSignOut(in: freshDefaults())

        XCTAssertNil(LinkedAccountStore().load(role: .source))
        XCTAssertNil(LinkedAccountStore().load(role: .destination))
    }
}
