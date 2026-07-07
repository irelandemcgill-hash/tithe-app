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

// MARK: - V2 Foundation Schema (Firestore mirrors — schema only, no UI in V1)

/// Community-wide aggregate counters. Lives at `/community/aggregate`.
///
/// Incremented SERVER-SIDE ONLY by a Cloud Function (transactional and
/// idempotent per session event) — never computed or written client-side.
/// The client only ever reads this document.
///
/// Firestore document shape:
///   { activeUsersNow: Int, totalRedirectedAllTime: Double, totalSessionsCompleted: Int,
///     redirectBreakdown: { savings: Int, charity: Int, fitness: Int },
///     causeBreakdown: { <causeID>: Int, ... } }
struct CommunityAggregate: Codable, Equatable {
    var activeUsersNow: Int
    var totalRedirectedAllTime: Double
    var totalSessionsCompleted: Int
    var redirectBreakdown: RedirectBreakdown
    var causeBreakdown: [String: Int]
}

/// Per-method redirect counts nested inside `CommunityAggregate.redirectBreakdown`.
struct RedirectBreakdown: Codable, Equatable {
    var savings: Int
    var charity: Int
    var fitness: Int
}

/// A member's live focus presence. Lives at `users/{uid}/presence/current`.
///
/// Written by the main app on session start/end (CommunityService.writePresence),
/// and ONLY when the local SchemaV4.UserProfile has `communityOptIn == true` —
/// the privacy hard rule. Visibility to other members is gated by
/// `profileVisibility`; in V1 the document is owner-only readable (backend
/// rules) and, because opt-in defaults to false, never written for anyone.
struct FocusPresence: Codable, Equatable {
    var isActiveSession: Bool
    var sessionStartedAt: Date?
    var sessionSource: String
    var redirectMethod: String
    var tier: String
}

/// A two-person focus pact. Lives at `/pacts/{pactId}`.
///
/// V2 foundation stub — schema only. No UI, no notifications, and no client
/// writes until V2 ships the pact flow.
struct Pact: Codable, Equatable {

    /// Lifecycle of a pact. Raw values are frozen — they are the Firestore
    /// `status` field, shared with the backend rules.
    enum PactStatus: String, Codable {
        case pending
        case active
        case complete
    }

    var initiatorUID: String
    var recipientUID: String
    var sessionTarget: Int
    var startDate: Date
    var endDate: Date
    var initiatorProgress: Int
    var recipientProgress: Int
    var status: PactStatus
}

/// A curated cause for community redirect surfaces (V2), bridged 1:1 from the
/// onboarding `Charity.curated` list so both surfaces always agree on names,
/// categories, and Every.org slugs. `causeID` is the slug.
///
/// `impactStatement` is user-facing copy for the Attention Ledger charity
/// impact line: one short declarative sentence in the brand voice.
struct CuratedCause: Identifiable, Codable, Equatable {
    let causeID: String
    let name: String
    let category: String
    let everyOrgSlug: String
    let impactStatement: String
    var featuredAt: Date?

    var id: String { causeID }

    /// The five launch causes — same entries as `Charity.curated`, asserted
    /// in CommunityModelsTests so the two lists cannot drift.
    static let curated: [CuratedCause] = [
        CuratedCause(
            causeID: "doctors-without-borders",
            name: "Doctors Without Borders",
            category: "Healthcare",
            everyOrgSlug: "doctors-without-borders",
            impactStatement: "Your focus sends care where it is needed most.",
            featuredAt: nil
        ),
        CuratedCause(
            causeID: "khan-academy",
            name: "Khan Academy",
            category: "Education",
            everyOrgSlug: "khan-academy",
            impactStatement: "Your attention opens a free classroom for someone.",
            featuredAt: nil
        ),
        CuratedCause(
            causeID: "the-nature-conservancy",
            name: "The Nature Conservancy",
            category: "Environment",
            everyOrgSlug: "the-nature-conservancy",
            impactStatement: "Your focus protects land and water.",
            featuredAt: nil
        ),
        CuratedCause(
            causeID: "feeding-america",
            name: "Feeding America",
            category: "Hunger Relief",
            everyOrgSlug: "feeding-america",
            impactStatement: "Your attention becomes meals.",
            featuredAt: nil
        ),
        CuratedCause(
            causeID: "st-jude-childrens-research-hospital",
            name: "St. Jude Children's",
            category: "Medical Research",
            everyOrgSlug: "st-jude-childrens-research-hospital",
            impactStatement: "Your focus funds research that saves children.",
            featuredAt: nil
        ),
    ]

    /// Category lookup by Every.org slug — used by the Attention Ledger's
    /// charity impact line to describe where a redirect went.
    static func category(forSlug slug: String) -> String? {
        curated.first(where: { $0.everyOrgSlug == slug })?.category
    }
}
