import Foundation

/// Persists linked bank account info to the encrypted Keychain.
/// Satisfies INFRA-03: Plaid-related data must use kSecAttrAccessibleWhenUnlockedThisDeviceOnly.
///
/// Supports two accounts:
///   - **source**: the user's checking account (where money is debited on early exit)
///   - **destination**: the user's savings/investment account (where money is credited)
///
/// Migration path (first load after upgrade from single-account era):
///   1. Keyed Keychain entry exists → return it
///   2. Legacy Keychain entry exists → migrate to .source key, return it
///   3. App Group UserDefaults (prefixed key) → migrate to .source key
///   4. App Group UserDefaults (bare legacy key) → migrate to .source key
///   5. All empty → return nil
struct LinkedAccountStore {

    // MARK: - Role-Based API

    /// Saves the account to the Keychain under the specified role key.
    /// - Returns: `true` when persisted; `false` on failure (logged by KeychainService).
    @discardableResult
    func save(_ account: LinkedAccount, role: KeychainService.AccountKey) -> Bool {
        KeychainService.save(account, key: role)
    }

    /// Loads the account for the specified role from the Keychain.
    func load(role: KeychainService.AccountKey) -> LinkedAccount? {
        KeychainService.load(key: role)
    }

    /// Removes the account for the specified role.
    func clear(role: KeychainService.AccountKey) {
        KeychainService.clear(key: role)
    }

    // MARK: - Convenience

    /// The user's savings or investment account (destination for tithe credits).
    func loadDestination() -> LinkedAccount? {
        load(role: .destination)
    }

    // MARK: - Witness Consent (Slice 2)

    /// Records the backend-reported Transactions consent on the stored account.
    ///
    /// Takes a `WitnessConsentReport` — a value that exists only by decoding a
    /// backend response — never a bare Bool, so no view can flip this fact
    /// from flow completion alone (spec position 3.2). Thin load→copy→save
    /// over Keychain behavior pinned in KeychainServiceTests; the pure copy
    /// and decode semantics are pinned in LinkedAccountConsentTests.
    ///
    /// - Returns: `true` when an account existed for the role and the update
    ///   persisted; `false` when there is nothing to update or the save failed.
    @discardableResult
    func recordWitnessConsent(_ report: WitnessConsentReport,
                              role: KeychainService.AccountKey) -> Bool {
        guard let account = load(role: role) else { return false }
        return save(account.granting(witnessConsent: report.witnessConsentGranted), role: role)
    }

    // MARK: - Legacy API (backward compatibility)

    /// Saves the account to the legacy Keychain key.
    /// Used by existing code paths that haven't migrated to role-based storage.
    /// - Returns: `true` when persisted; `false` on failure (logged by KeychainService).
    @discardableResult
    func save(_ account: LinkedAccount) -> Bool {
        KeychainService.save(account)
    }

    /// Returns the stored source LinkedAccount, migrating from legacy storage if necessary.
    ///
    /// Migration priority:
    ///   1. Keyed source entry → return directly
    ///   2. Legacy Keychain entry → migrate to .source, return
    ///   3. App Group prefixed key → migrate to .source, return
    ///   4. App Group bare legacy key → migrate to .source, return
    func load() -> LinkedAccount? {
        // 1. Primary: keyed source entry
        if let account = KeychainService.load(key: .source) {
            return account
        }

        // 2. Legacy Keychain (pre-role era) → migrate to .source
        // The legacy entry is removed only after the new keyed copy reads back
        // successfully — a silent save failure here would otherwise destroy
        // the only copy of the linked account. On failure the legacy entry is
        // preserved so the next load() retries the migration.
        if let legacyAccount = KeychainService.load() {
            if KeychainService.save(legacyAccount, key: .source),
               KeychainService.load(key: .source) != nil {
                KeychainService.clear()  // Remove legacy entry — new copy verified
            } else {
                TitheLog.bank.error("LinkedAccountStore.load: legacy Keychain → .source migration did not verify — legacy entry preserved for retry")
            }
            return legacyAccount
        }

        // 3. App Group UserDefaults (prefixed key) → migrate to .source
        // Same verify-before-delete rule as step 2.
        if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.linkedAccount),
           let account = try? JSONDecoder().decode(LinkedAccount.self, from: data) {
            if KeychainService.save(account, key: .source),
               KeychainService.load(key: .source) != nil {
                AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
            } else {
                TitheLog.bank.error("LinkedAccountStore.load: App Group (prefixed) → .source migration did not verify — App Group copy preserved for retry")
            }
            return account
        }

        // 4. App Group UserDefaults (bare legacy key) → migrate to .source
        // Same verify-before-delete rule as step 2.
        let legacyKey = "linkedAccount"
        if let legacyData = AppGroup.defaults.data(forKey: legacyKey),
           let account = try? JSONDecoder().decode(LinkedAccount.self, from: legacyData) {
            if KeychainService.save(account, key: .source),
               KeychainService.load(key: .source) != nil {
                AppGroup.defaults.removeObject(forKey: legacyKey)
            } else {
                TitheLog.bank.error("LinkedAccountStore.load: App Group (bare key) → .source migration did not verify — App Group copy preserved for retry")
            }
            return account
        }

        return nil
    }

    /// Removes the source account from all storage locations (keyed, legacy, App Group).
    func clear() {
        KeychainService.clear(key: .source)
        KeychainService.clear()  // Legacy key
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
    }
}
