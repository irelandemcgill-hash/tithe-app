import Foundation

/// Persists linked bank account info to the App Group shared container.
/// Accessible from both the main app and extensions.
struct LinkedAccountStore {

    // MARK: - Save

    func save(_ account: LinkedAccount) {
        guard let data = try? JSONEncoder().encode(account) else { return }
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.linkedAccount)
    }

    // MARK: - Load

    func load() -> LinkedAccount? {
        // Belt-and-suspenders migration: if data is under the new prefixed key, use it.
        // Otherwise check the legacy bare key "linkedAccount", migrate, and remove the old entry.
        if let data = AppGroup.defaults.data(forKey: AppGroup.Keys.linkedAccount) {
            return try? JSONDecoder().decode(LinkedAccount.self, from: data)
        }

        let legacyKey = "linkedAccount"
        if let legacyData = AppGroup.defaults.data(forKey: legacyKey),
           let account = try? JSONDecoder().decode(LinkedAccount.self, from: legacyData) {
            // Migrate to new key
            AppGroup.defaults.set(legacyData, forKey: AppGroup.Keys.linkedAccount)
            AppGroup.defaults.removeObject(forKey: legacyKey)
            return account
        }

        return nil
    }

    // MARK: - Clear

    func clear() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.linkedAccount)
    }
}
