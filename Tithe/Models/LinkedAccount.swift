import Foundation

// MARK: - Linked Bank Account

struct LinkedAccount: Codable, Equatable {
    let institutionName: String
    let accountName: String
    let accountMask: String // Last 4 digits
    let accountType: String // e.g. "checking", "savings"

    /// Whether the member granted the Transactions consent that lets the
    /// witness observe this account (witness Slice 2, spec position 3.2).
    ///
    /// Mirrors a fact the BACKEND reports about the Plaid Item — never set
    /// optimistically from UI flow completion. Accounts stored before this
    /// field existed decode as `false`, which is the truth: none of those
    /// members granted anything. Flip it only via `granting(witnessConsent:)`
    /// from a `WitnessConsentReport`.
    let witnessConsentGranted: Bool

    init(institutionName: String, accountName: String, accountMask: String,
         accountType: String, witnessConsentGranted: Bool = false) {
        self.institutionName = institutionName
        self.accountName = accountName
        self.accountMask = accountMask
        self.accountType = accountType
        self.witnessConsentGranted = witnessConsentGranted
    }

    /// Immutable copy with the consent fact updated — the only sanctioned way
    /// to change it, and only ever from a backend-sourced report.
    func granting(witnessConsent: Bool) -> LinkedAccount {
        LinkedAccount(institutionName: institutionName, accountName: accountName,
                      accountMask: accountMask, accountType: accountType,
                      witnessConsentGranted: witnessConsent)
    }

    /// Display string for completion views: "Chase Checking ••••4289".
    /// The mask glyph is the bullet, not the middle dot: UI spec §8.2 bans the
    /// middle-dot symbol anywhere in Tithe UI.
    var displayName: String {
        let type = accountType.capitalized
        return "\(institutionName) \(type) ••••\(accountMask)"
    }
}

extension LinkedAccount {
    private enum CodingKeys: String, CodingKey {
        case institutionName, accountName, accountMask, accountType, witnessConsentGranted
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            institutionName: try container.decode(String.self, forKey: .institutionName),
            accountName: try container.decode(String.self, forKey: .accountName),
            accountMask: try container.decode(String.self, forKey: .accountMask),
            accountType: try container.decode(String.self, forKey: .accountType),
            // Absent key = stored before the field existed = not granted. True.
            witnessConsentGranted: try container.decodeIfPresent(Bool.self, forKey: .witnessConsentGranted) ?? false
        )
    }
}

// MARK: - The Backend's Consent Report

/// What the backend reports the Plaid Item actually granted.
///
/// The recording API takes this type — a value that exists only by decoding
/// a backend response — never a bare Bool a view could invent (spec position
/// 3.2). A backend that reports nothing has granted nothing.
struct WitnessConsentReport: Codable, Equatable {
    let witnessConsentGranted: Bool

    private enum CodingKeys: String, CodingKey { case witnessConsentGranted }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        witnessConsentGranted = try container.decodeIfPresent(Bool.self, forKey: .witnessConsentGranted) ?? false
    }
}

// MARK: - Plaid Link Flow State

enum PlaidLinkState: Equatable {
    case idle
    case loading
    case ready(String) // link token received, ready to present Plaid UI
    case success(LinkedAccount)
    case error(PlaidLinkError)
}

// MARK: - Errors (brand voice — elegant, not technical)

enum PlaidLinkError: Equatable, LocalizedError {
    case tokenFetchFailed
    case userExited
    case linkError(String)

    var errorDescription: String? {
        switch self {
        case .tokenFetchFailed:
            return "We couldn't reach your bank at the moment."
        case .userExited:
            return nil // User chose to leave — no error to display
        case .linkError:
            return "Something went wrong connecting your account."
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .tokenFetchFailed:
            return "Please try again in a moment."
        case .userExited:
            return nil
        case .linkError:
            return "Please try again, or choose a different bank."
        }
    }
}
