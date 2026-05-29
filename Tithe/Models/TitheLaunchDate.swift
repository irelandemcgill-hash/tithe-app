import Foundation

// MARK: - TitheLaunchDate
//
// Single source of truth for the public launch cutoff. Used by the
// founding-member acknowledgment to identify users who arrived during
// the pre-launch (TestFlight + curated invitation) window.
//
// **The contract:** any Firebase Auth account whose `metadata.creationDate`
// is strictly before `publicLaunch` is a founding member by definition.
// Apple's TestFlight invitation flow is the gatekeeper for who can become
// one — there is no manual list, no Firestore cohort, no server-side
// enforcement. If you can get into TestFlight before public launch, you
// are early. The product acknowledges that once, in a single quiet line.
//
// **When to update:** flip `publicLaunch` to the actual public App Store
// launch date the moment the build going to the public Store is uploaded.
// Anyone who creates an account on or after that date will not be
// acknowledged. The founding cohort closes naturally.

enum TitheLaunchDate {

    /// The wall-clock instant after which a new Firebase Auth account is
    /// no longer considered a founding member.
    ///
    /// Currently set to a far-future date so that the entire TestFlight
    /// cohort qualifies. Update this immediately before submitting the
    /// public Store build — typically the morning the build is uploaded
    /// to App Store Connect for public review.
    ///
    /// The implementation uses `ISO 8601` parsing to make the date literal
    /// readable at a glance. If parsing fails (it won't, the string is a
    /// constant), the fallback is distant-future so behavior stays
    /// permissive rather than accidentally locking out the cohort.
    static let publicLaunch: Date = {
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: "2030-01-01T00:00:00Z") ?? Date.distantFuture
    }()

    /// True when the given Firebase Auth account creation date is strictly
    /// before the public launch cutoff. `nil` creation date returns `false`
    /// (defensive — only sign in if Firebase gives us a real timestamp).
    static func isFoundingMember(accountCreatedAt: Date?) -> Bool {
        guard let createdAt = accountCreatedAt else { return false }
        return createdAt < publicLaunch
    }
}

// MARK: - Founding member persistence keys

enum FoundingMemberKeys {

    /// `UserDefaults.standard` key for whether the user has dismissed the
    /// founding-member acknowledgment. Stored in standard defaults (not the
    /// App Group) because this is a one-time UI gate; extensions do not
    /// need to read it. Honor-system; no server-side enforcement.
    static let hasSeenAcknowledgment = "tithe.foundingMember.hasSeenAcknowledgment"
}
