import Foundation

// MARK: - CommunityStats

/// Aggregated stats for the Tithe community, sourced from Firestore `stats/global`.
///
/// Firestore document shape:
///   { totalHoursFocused: Int, totalRedirected: Double, activeMemberCount: Int, liveMemberCount: Int, updatedAt: Timestamp }
struct CommunityStats: Equatable {
    var totalHoursFocused: Int = 0
    var totalRedirected: Double = 0
    var activeStreaksCount: Int = 0    // maps to `activeMemberCount` in Firestore
    var liveMemberCount: Int = 0

    static let empty = CommunityStats()

    /// Init from a Firestore document data dictionary.
    init(from data: [String: Any]) {
        totalHoursFocused = data["totalHoursFocused"] as? Int ?? 0
        totalRedirected   = data["totalRedirected"] as? Double ?? 0
        activeStreaksCount = data["activeMemberCount"] as? Int ?? 0
        liveMemberCount   = data["liveMemberCount"] as? Int ?? 0
    }

    /// Default init — all zeros (used for `.empty` and initial state).
    init() {}
}

// MARK: - FriendStatus

/// A friend's current session status, sourced from a Firestore listener on
/// `users/{friendUid}` (isInSession field) and `users/{uid}/connections/{friendUid}`.
struct FriendStatus: Identifiable, Equatable {
    let id: String          // friendUid
    let displayName: String
    var isInSession: Bool
    let connectedAt: Date

    /// Direct-value init for use in tests and in-memory sorting operations.
    init(id: String, displayName: String, isInSession: Bool, connectedAt: Date) {
        self.id = id
        self.displayName = displayName
        self.isInSession = isInSession
        self.connectedAt = connectedAt
    }
}
