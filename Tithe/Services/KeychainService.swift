import Foundation
import Security

// MARK: - KeychainService

/// Provides Keychain CRUD for LinkedAccount, using kSecAttrAccessibleWhenUnlockedThisDeviceOnly.
/// All methods are static — no state, no allocation overhead.
///
/// Supports multiple keyed accounts (e.g. source checking + destination savings) via the `key` parameter.
/// The legacy parameterless methods operate on the default "linkedAccount" key for backward compatibility.
struct KeychainService {

    // MARK: - Private Constants

    private static let service = "com.takeyourtithe.tithe"

    /// Legacy key — used by parameterless methods for backward compatibility with existing installs.
    private static let legacyKey = "linkedAccount"

    /// Keychain account keys for role-based storage.
    /// Each role gets its own Keychain entry under the same service.
    enum AccountKey: String {
        case source = "linkedAccount.source"
        case destination = "linkedAccount.destination"
    }

    // MARK: - Shared Query

    /// Base Keychain query dictionary for a given account key.
    private static func baseQuery(for key: String) -> [CFString: Any] {
        [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: key,
        ]
    }

    // MARK: - Keyed Save / Load / Clear

    /// Encodes `account` as JSON and writes it to the Keychain under the specified key.
    /// Uses a delete-before-add (upsert) pattern to avoid errSecDuplicateItem.
    static func save(_ account: LinkedAccount, key: AccountKey) {
        guard let data = try? JSONEncoder().encode(account) else {
            TitheLog.bank.error("KeychainService.save(key:): encode failed — linked account NOT persisted")
            return
        }

        let query = baseQuery(for: key.rawValue)
        SecItemDelete(query as CFDictionary)

        var addQuery = query
        addQuery[kSecValueData] = data
        addQuery[kSecAttrAccessible] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly

        SecItemAdd(addQuery as CFDictionary, nil)
    }

    /// Returns the stored LinkedAccount for the specified key, or nil if none exists.
    static func load(key: AccountKey) -> LinkedAccount? {
        var fetchQuery = baseQuery(for: key.rawValue)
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

    /// Removes the LinkedAccount entry for the specified key from the Keychain.
    /// Safe to call even if no entry exists.
    static func clear(key: AccountKey) {
        SecItemDelete(baseQuery(for: key.rawValue) as CFDictionary)
    }

    // MARK: - Legacy (parameterless) — backward compatibility

    /// Encodes `account` as JSON and writes it to the Keychain under the legacy key.
    /// Used by existing code paths; new code should prefer the keyed methods.
    static func save(_ account: LinkedAccount) {
        guard let data = try? JSONEncoder().encode(account) else {
            TitheLog.bank.error("KeychainService.save (legacy): encode failed — linked account NOT persisted")
            return
        }

        let query = baseQuery(for: legacyKey)
        SecItemDelete(query as CFDictionary)

        var addQuery = query
        addQuery[kSecValueData] = data
        addQuery[kSecAttrAccessible] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly

        SecItemAdd(addQuery as CFDictionary, nil)
    }

    /// Returns the stored LinkedAccount from the legacy key, or nil if none exists.
    static func load() -> LinkedAccount? {
        var fetchQuery = baseQuery(for: legacyKey)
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

    /// Removes the LinkedAccount entry from the legacy key.
    static func clear() {
        SecItemDelete(baseQuery(for: legacyKey) as CFDictionary)
    }
}
