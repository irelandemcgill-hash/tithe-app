import XCTest
import SwiftData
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

    // MARK: - Fix round 2, I2: handleAuthStateChange (nil-safe, pure decision)

    private func freshDefaults() -> UserDefaults {
        let name = "tithe.tests.signinuid.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    /// I2's exact pin: a listener fire with no user (a sign-out, or any other nil-user fire)
    /// leaves the stored key unchanged and purges nothing — checked directly against the
    /// extracted decision, not by driving a real Firebase auth state change.
    /// *** NAMED MUTANT (nil-uid-still-decides) — drop the `guard let uid else { return nil }`
    ///     and fall through to `signInUIDOutcome` with a force-unwrap or empty string: dies here
    ///     (either a crash or a wrong non-nil outcome). ***
    func test_handleAuthStateChange_nilUID_leavesKeyUnchangedAndPurgesNothing() {
        let defaults = freshDefaults()
        defaults.set(Data("member A's obligation".utf8), forKey: "tithe.consequence.records")
        defaults.set("member-a", forKey: AppGroup.Keys.lastSignedInUID)

        let outcome = AuthService.handleAuthStateChange(uid: nil, defaults: defaults)

        XCTAssertNil(outcome)
        XCTAssertEqual(defaults.string(forKey: AppGroup.Keys.lastSignedInUID), "member-a",
                       "a nil-user listener fire must not change the stored uid")
        XCTAssertNotNil(defaults.data(forKey: "tithe.consequence.records"),
                        "a nil-user listener fire must not purge anything")
    }

    func test_handleAuthStateChange_nonNilUID_matchesThePureDecision() {
        let defaults = freshDefaults()
        defaults.set("member-a", forKey: AppGroup.Keys.lastSignedInUID)

        XCTAssertEqual(AuthService.handleAuthStateChange(uid: "member-b", defaults: defaults), .purgeThenStore)
        XCTAssertEqual(AuthService.handleAuthStateChange(uid: "member-a", defaults: defaults), .doNothing)
    }

    // MARK: - Fix round 2, I2: source pins on the production wiring

    /// The listener must call `applySignInUIDChange(uid:)` — not carry its own inline `if let`
    /// logic that a future edit could quietly narrow or delete.
    /// *** NAMED MUTANT (listener-hook-deleted) — delete the
    ///     `if let uid = user?.uid { self?.applySignInUIDChange(uid: uid) }` line from the
    ///     listener: dies here. ***
    func test_theListenerCallsApplySignInUIDChange() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/AuthService.swift"))
        guard let signature = code.range(of: "addStateDidChangeListener { [weak self] _, user in") else {
            return XCTFail("could not locate the auth-state listener")
        }
        guard let bodyEnd = code.range(of: "\n        }", range: signature.upperBound..<code.endIndex) else {
            return XCTFail("could not locate the end of the listener closure")
        }
        let body = code[signature.upperBound..<bodyEnd.lowerBound]
        XCTAssertTrue(body.contains("self?.applySignInUIDChange(uid: uid)"),
                      "the listener must delegate to applySignInUIDChange, not inline its own decision")
    }

    /// `applySignInUIDChange` must itself route through `handleAuthStateChange` — the function
    /// I2's nil-safety pin above actually tests.
    /// *** NAMED MUTANT (orchestrator-bypasses-decision) — replace the `guard let outcome =
    ///     Self.handleAuthStateChange(...)` line with a direct call to `signInUIDOutcome`
    ///     (skipping the nil-safe wrapper): dies here. ***
    func test_applySignInUIDChangeCallsHandleAuthStateChange() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/AuthService.swift"))
        guard let signature = code.range(of: "func applySignInUIDChange(uid: String, defaults: UserDefaults = AppGroup.defaults) {") else {
            return XCTFail("could not locate applySignInUIDChange")
        }
        guard let bodyEnd = code.range(of: "\n    }", range: signature.upperBound..<code.endIndex) else {
            return XCTFail("could not locate the end of applySignInUIDChange")
        }
        let body = code[signature.upperBound..<bodyEnd.lowerBound]
        XCTAssertTrue(body.contains("Self.handleAuthStateChange(uid: uid, defaults: defaults)"),
                      "applySignInUIDChange must decide through handleAuthStateChange")
    }

    // MARK: - Fix round 2, C1: applySignInUIDChange's non-purging outcomes (injectable suite —
    // safe, since neither path touches OnboardingState.reset(), which is hardwired to the real
    // App Group suite)

    @MainActor
    func test_applySignInUIDChange_storeOnly_writesTheUIDAndPurgesNothing() {
        let defaults = freshDefaults()
        defaults.set(Data("member A's obligation".utf8), forKey: "tithe.consequence.records")
        let auth = AuthService()

        auth.applySignInUIDChange(uid: "member-a", defaults: defaults)

        XCTAssertEqual(defaults.string(forKey: AppGroup.Keys.lastSignedInUID), "member-a")
        XCTAssertNotNil(defaults.data(forKey: "tithe.consequence.records"))
    }

    @MainActor
    func test_applySignInUIDChange_sameUID_doesNothing() {
        let defaults = freshDefaults()
        defaults.set("member-a", forKey: AppGroup.Keys.lastSignedInUID)
        defaults.set(Data("member A's obligation".utf8), forKey: "tithe.consequence.records")
        let auth = AuthService()
        var memberChangedFired = false
        auth.onMemberChanged = { memberChangedFired = true }

        auth.applySignInUIDChange(uid: "member-a", defaults: defaults)

        XCTAssertFalse(memberChangedFired, "the same member signing in again must not trigger a purge")
        XCTAssertNotNil(defaults.data(forKey: "tithe.consequence.records"))
    }

    // MARK: - Fix round 2, C1: the live-object bug — a raw sweep is NOT enough

    /// THE regression pin for C1 (review: "the purge wipes disk, not memory"). Builds a REAL
    /// `OnboardingState` (necessarily against the real `AppGroup.defaults` — neither
    /// `OnboardingStore` nor `OnboardingState.reset()` accept an injected suite; this matches
    /// `AppGroupPurgeTests.testResetLeavesNoTitheKeyBehind`'s own precedent), seeds member A's
    /// identity onto its LIVE `@Published` properties (which persists them to disk via each
    /// property's own `didSet`), binds `onMemberChanged` to `reset()` exactly as
    /// `TitheApp.init()` does, then drives a different-member sign-in through
    /// `applySignInUIDChange`. Asserts BOTH the live object's in-memory properties AND disk are
    /// cleared — the in-memory assertion is what a raw sweep alone could never satisfy, since a
    /// sweep never touches a live `OnboardingState` instance.
    /// *** NAMED MUTANT (raw-sweep-not-reset) — replace `onMemberChanged?()` in
    ///     `applySignInUIDChange`'s `.purgeThenStore` case with
    ///     `AppGroupPurge.everything(in: defaults)`: dies here (the in-memory assertions fail;
    ///     the disk assertions would still incidentally pass, which is exactly the bug — disk
    ///     was never the problem). ***
    @MainActor
    func test_memberChange_resetsTheLiveOnboardingStateInMemoryAndOnDisk() {
        // Clean slate on the REAL suite this test necessarily shares with reset().
        OnboardingState().reset()
        defer { OnboardingState().reset() }

        let onboarding = OnboardingState()
        onboarding.isOnboardingComplete = true
        onboarding.selectedMethod = .future
        onboarding.linkedAccount = LinkedAccount(institutionName: "Chase", accountName: "Total Checking",
                                                  accountMask: "4289", accountType: "checking")
        AppGroup.defaults.set("member-a", forKey: AppGroup.Keys.lastSignedInUID)

        let auth = AuthService()
        auth.onMemberChanged = { [onboarding] in onboarding.reset() }

        auth.applySignInUIDChange(uid: "member-b")

        // In memory — the assertion a raw sweep can never satisfy.
        XCTAssertFalse(onboarding.isOnboardingComplete,
                       "member B must not be routed past onboarding on member A's in-memory flag")
        XCTAssertNil(onboarding.linkedAccount, "member B must not see member A's bank line in memory")
        XCTAssertNil(onboarding.selectedMethod)

        // On disk.
        XCTAssertFalse(OnboardingStore().loadIsOnboardingComplete())
        XCTAssertNil(LinkedAccountStore().load())
        XCTAssertEqual(AppGroup.defaults.string(forKey: AppGroup.Keys.lastSignedInUID), "member-b",
                       "the new uid is written only after reset()'s sweep runs")

        // A later, unrelated assignment does not resurrect anything of member A's — reset()
        // already zeroed the property, so re-observing it after further activity still reads
        // the reset value, on the live object AND on disk.
        onboarding.caloriesBenchmark = 300
        XCTAssertFalse(onboarding.isOnboardingComplete)
        XCTAssertFalse(OnboardingStore().loadIsOnboardingComplete())
    }

    // MARK: - Fix round 2, I2: purgeStaleLocalUserProfile, in-memory ModelContainer
    // (helper pattern from HabitsServiceTests.test_bindingAccessorsAreSafeAgainstARealContainerShapedSchemaV4Context)

    /// *** NAMED MUTANT (keeps-nothing) — change the filter to `$0.firebaseUID == newUID` negated
    ///     incorrectly, or delete the row loop: dies here (either member-a survives, or member-b
    ///     is deleted too). ***
    @MainActor
    func test_memberChange_deletesTheStaleUserProfileRowButKeepsTheNewOne() throws {
        let schema = Schema(versionedSchema: SchemaV4.self)
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)

        let staleProfile = SchemaV4.UserProfile(firebaseUID: "member-a", displayName: "A", email: "a@example.com")
        let keptProfile = SchemaV4.UserProfile(firebaseUID: "member-b", displayName: "B", email: "b@example.com")
        context.insert(staleProfile)
        context.insert(keptProfile)
        try context.save()

        let auth = AuthService()
        auth.configure(modelContext: context)
        let defaults = freshDefaults()
        defaults.set("member-a", forKey: AppGroup.Keys.lastSignedInUID)

        auth.applySignInUIDChange(uid: "member-b", defaults: defaults)

        let remaining = try context.fetch(FetchDescriptor<SchemaV4.UserProfile>())
        XCTAssertEqual(remaining.map(\.firebaseUID), ["member-b"],
                       "member A's stale UserProfile row must not survive a member change, and member B's own row must")
    }
}
