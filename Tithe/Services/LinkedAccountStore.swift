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
    func save(_ account: LinkedAccount, role: KeychainService.AccountKey) {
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

    /// The user's checking account (source of funds for tithe debits).
    func loadSource() -> LinkedAccount? {
        load(role: .source)
    }

    /// The user's savings or investment account (destination for tithe credits).
    func loadDestination() -> LinkedAccount? {
        load(role: .destination)
    }

    /// Removes both source and destination accounts from the Keychain and App Group.
    func clearAll() {
        KeychainService.clear(key: .source)
        KeychainService.clear(key: .destination)
        // Belt-and-suspenders: also clear legacy storage
        KeychainService.clear()
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
    }

    // MARK: - Legacy API (backward compatibility)

    /// Saves the account to the legacy Keychain key.
    /// Used by existing code paths that haven't migrated to role-based storage.
    func save(_ account: LinkedAccount) {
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
        if let legacyAccount = KeychainService.load() {
            KeychainService.save(legacyAccount, key: .source)
            KeychainService.clear()  // Remove legacy entry
            return legacyAccount
        }

        // 3. App Group UserDefaults (prefixed key) → migrate to .source
        if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.linkedAccount),
           let account = try? JSONDecoder().decode(LinkedAccount.self, from: data) {
            KeychainService.save(account, key: .source)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
            return account
        }

        // 4. App Group UserDefaults (bare legacy key) → migrate to .source
        let legacyKey = "linkedAccount"
        if let legacyData = AppGroup.defaults.data(forKey: legacyKey),
           let account = try? JSONDecoder().decode(LinkedAccount.self, from: legacyData) {
            KeychainService.save(account, key: .source)
            AppGroup.defaults.removeObject(forKey: legacyKey)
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
