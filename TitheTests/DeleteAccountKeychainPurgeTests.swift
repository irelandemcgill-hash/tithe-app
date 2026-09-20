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

// MARK: - SignInUIDTransitionTests

/// FD-130(a), fix round 1, 2026-09-20 (controller-directed rework, not yet founder-ruled). The
/// obligation ledger is device-only (`backend/functions/index.js:187`; `ConsequenceStore`, key
/// `"tithe.consequence.records"`) — purging on sign-OUT (the earlier design on this branch) let
/// the SAME member erase an outstanding obligation by signing out and back in. The actual defect
/// — a DIFFERENT member signing in on this device inheriting the previous member's local state —
/// is caught here instead, by comparing the newly-established uid against the last one this
/// device saw (`AppGroup.Keys.lastSignedInUID`).
final class SignInUIDTransitionTests: XCTestCase {

    // MARK: - Pure decision function

    /// *** NAMED MUTANT (absent-purges) — change the nil branch to `return .purgeThenStore`:
    ///     dies here. ***
    func test_absentPreviousUID_storesOnlyNoPurge() {
        XCTAssertEqual(AuthService.signInUIDOutcome(previousUID: nil, newUID: "member-a"), .storeOnly)
    }

    /// *** NAMED MUTANT (same-purges) — change the ternary to always `.purgeThenStore`: dies
    ///     here. ***
    func test_samePreviousUID_doesNothing() {
        XCTAssertEqual(AuthService.signInUIDOutcome(previousUID: "member-a", newUID: "member-a"), .doNothing)
    }

    func test_differentPreviousUID_purgesThenStores() {
        XCTAssertEqual(AuthService.signInUIDOutcome(previousUID: "member-a", newUID: "member-b"), .purgeThenStore)
    }

    // MARK: - Applied seam, injected UserDefaults (no Firebase call)

    private func freshDefaults() -> UserDefaults {
        let name = "tithe.tests.signinuid.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    /// The SAME member relaunching (or re-authenticating) must not lose their own ledger.
    func test_sameUIDSignIn_seededLedgerSurvives() {
        let defaults = freshDefaults()
        defaults.set(Data("member A's obligation".utf8), forKey: "tithe.consequence.records")
        defaults.set("member-a", forKey: AppGroup.Keys.lastSignedInUID)

        let outcome = AuthService.handleSignInUIDChange(newUID: "member-a", defaults: defaults)

        XCTAssertEqual(outcome, .doNothing)
        XCTAssertNotNil(defaults.data(forKey: "tithe.consequence.records"),
                        "the SAME member signing in again must not lose their own ledger")
    }

    /// THE pin of the actual defect: a DIFFERENT member signing in on this device must not
    /// inherit the previous member's local ledger.
    /// *** NAMED MUTANT (different-skips-purge) — delete the `AppGroupPurge.everything(in:)` +
    ///     `purgeLocalBankData()` lines from the `.purgeThenStore` case: dies here. ***
    func test_differentUIDSignIn_seededLedgerIsGone() {
        let defaults = freshDefaults()
        defaults.set(Data("member A's obligation".utf8), forKey: "tithe.consequence.records")
        defaults.set("member-a", forKey: AppGroup.Keys.lastSignedInUID)

        let outcome = AuthService.handleSignInUIDChange(newUID: "member-b", defaults: defaults)

        XCTAssertEqual(outcome, .purgeThenStore)
        XCTAssertNil(defaults.data(forKey: "tithe.consequence.records"),
                     "a DIFFERENT member signing in must not inherit the previous member's local ledger")
        XCTAssertEqual(defaults.string(forKey: AppGroup.Keys.lastSignedInUID), "member-b")
    }

    /// An upgrade from a build that never stored a uid (or a fresh install) must not wipe a
    /// real member's own ledger just because there is nothing to compare against yet.
    func test_absentPreviousUID_appliedSeam_storesWithoutPurging() {
        let defaults = freshDefaults()
        defaults.set(Data("member A's obligation".utf8), forKey: "tithe.consequence.records")
        // no lastSignedInUID seeded

        let outcome = AuthService.handleSignInUIDChange(newUID: "member-a", defaults: defaults)

        XCTAssertEqual(outcome, .storeOnly)
        XCTAssertNotNil(defaults.data(forKey: "tithe.consequence.records"),
                        "an upgrade from a build that never stored a uid must not wipe a real member's ledger")
        XCTAssertEqual(defaults.string(forKey: AppGroup.Keys.lastSignedInUID), "member-a")
    }
}
