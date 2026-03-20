import Foundation

/// Persists linked bank account info to the App Group shared container.
/// Accessible from both the main app and extensions.
struct LinkedAccountStore {

    private static let suiteName = "group.com.takeyourtithe.tithe"
    private static let key = "linkedAccount"

    private var defaults: UserDefaults? {
        UserDefaults(suiteName: Self.suiteName)
    }

    func save(_ account: LinkedAccount) {
        guard let data = try? JSONEncoder().encode(account) else { return }
        defaults?.set(data, forKey: Self.key)
    }

    func load() -> LinkedAccount? {
        guard let data = defaults?.data(forKey: Self.key),
              let account = try? JSONDecoder().decode(LinkedAccount.self, from: data)
        else { return nil }
        return account
    }

    func clear() {
        defaults?.removeObject(forKey: Self.key)
    }
}
