import Foundation

/// Persists linked bank account info to the encrypted Keychain.
/// Satisfies INFRA-03: Plaid-related data must use kSecAttrAccessibleWhenUnlockedThisDeviceOnly.
///
/// Migration path (first load after upgrade):
///   1. Keychain has data → return it (already migrated)
///   2. App Group UserDefaults has data under prefixed key → migrate to Keychain, delete from defaults
///   3. App Group UserDefaults has data under legacy bare key "linkedAccount" → migrate to Keychain, delete legacy
///   4. Both empty → return nil
struct LinkedAccountStore {

    // MARK: - Save

    /// Saves the account to the Keychain via KeychainService.
    func save(_ account: LinkedAccount) {
        KeychainService.save(account)
    }

    // MARK: - Load

    /// Returns the stored LinkedAccount, migrating from App Group UserDefaults if necessary.
    func load() -> LinkedAccount? {
        // 1. Primary source: Keychain
        if let account = KeychainService.load() {
            return account
        }

        // 2. Migration fallback: App Group UserDefaults (prefixed key)
        if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.linkedAccount),
           let account = try? JSONDecoder().decode(LinkedAccount.self, from: data) {
            // Migrate to Keychain and remove from App Group
            KeychainService.save(account)
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
            return account
        }

        // 3. Belt-and-suspenders: legacy bare key migration (pre-AppGroup.Keys era)
        let legacyKey = "linkedAccount"
        if let legacyData = AppGroup.defaults.data(forKey: legacyKey),
           let account = try? JSONDecoder().decode(LinkedAccount.self, from: legacyData) {
            // Migrate to Keychain and remove legacy key
            KeychainService.save(account)
            AppGroup.defaults.removeObject(forKey: legacyKey)
            return account
        }

        return nil
    }

    // MARK: - Clear

    /// Removes the account from both Keychain and App Group (belt-and-suspenders cleanup).
    func clear() {
        KeychainService.clear()
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
    }
}
