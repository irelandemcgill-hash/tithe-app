import Foundation

// MARK: - Linked Bank Account

struct LinkedAccount: Codable, Equatable {
    let institutionName: String
    let accountName: String
    let accountMask: String // Last 4 digits
    let accountType: String // e.g. "checking", "savings"

    /// Display string for completion views: "Chase Checking ••••4289".
    /// The mask glyph is the bullet, not the middle dot: UI spec §8.2 bans the
    /// middle-dot symbol anywhere in Tithe UI.
    var displayName: String {
        let type = accountType.capitalized
        return "\(institutionName) \(type) ••••\(accountMask)"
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
