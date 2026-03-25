import Foundation
import Security

// MARK: - KeychainService

/// Provides Keychain CRUD for LinkedAccount, using kSecAttrAccessibleWhenUnlockedThisDeviceOnly.
/// All methods are static — no state, no allocation overhead.
struct KeychainService {

    // MARK: - Private Constants

    private static let service = "com.takeyourtithe.tithe"
    private static let account = "linkedAccount"

    // MARK: - Shared Query

    /// Base Keychain query dictionary shared across save/load/clear.
    private static var baseQuery: [CFString: Any] {
        [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
        ]
    }

    // MARK: - Save

    /// Encodes `account` as JSON and writes it to the Keychain.
    /// Uses a delete-before-add (upsert) pattern to avoid errSecDuplicateItem.
    static func save(_ account: LinkedAccount) {
        guard let data = try? JSONEncoder().encode(account) else { return }

        // Delete any existing entry first (upsert semantics)
        SecItemDelete(baseQuery as CFDictionary)

        var addQuery = baseQuery
        addQuery[kSecValueData] = data
        addQuery[kSecAttrAccessible] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly

        SecItemAdd(addQuery as CFDictionary, nil)
    }

    // MARK: - Load

    /// Returns the stored LinkedAccount, or nil if none exists or decoding fails.
    static func load() -> LinkedAccount? {
        var fetchQuery = baseQuery
        fetchQuery[kSecReturnData] = true
        fetchQuery[kSecMatchLimit] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(fetchQuery as CFDictionary, &result)

        guard status == errSecSuccess,
              let data = result as? Data,
              let decoded = try? JSONDecoder().decode(LinkedAccount.self, from: data) else {
            return nil
        }

        return decoded
    }

    // MARK: - Clear

    /// Removes the LinkedAccount entry from the Keychain.
    /// Safe to call even if no entry exists.
    static func clear() {
        SecItemDelete(baseQuery as CFDictionary)
    }
}
