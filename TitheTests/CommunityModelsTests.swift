import XCTest
@testable import Tithe

final class CommunityModelsTests: XCTestCase {

    // COMM-01: Stats parsing from Firestore data
    func testCommunityStatsParsingFromDictionary() throws {
        let mockData: [String: Any] = [
            "totalHoursFocused": 42,
            "totalRedirected": 150.0,
            "activeMemberCount": 7,
            "liveMemberCount": 3
        ]
        let stats = CommunityStats(from: mockData)
        XCTAssertEqual(stats.totalHoursFocused, 42)
        XCTAssertEqual(stats.totalRedirected, 150.0)
        XCTAssertEqual(stats.activeStreaksCount, 7)
        XCTAssertEqual(stats.liveMemberCount, 3)
    }

    func testCommunityStatsEmptyDictionaryReturnsDefaults() throws {
        let stats = CommunityStats(from: [:])
        XCTAssertEqual(stats.totalHoursFocused, 0)
        XCTAssertEqual(stats.totalRedirected, 0.0)
        XCTAssertEqual(stats.activeStreaksCount, 0)
        XCTAssertEqual(stats.liveMemberCount, 0)
    }

    // COMM-02: FriendStatus parsing
    func testFriendStatusCreationFromValues() throws {
        let connectedAt = Date(timeIntervalSince1970: 1_700_000_000)
        let friend = FriendStatus(
            id: "uid-alice",
            displayName: "Alice",
            isInSession: true,
            connectedAt: connectedAt
        )
        XCTAssertEqual(friend.id, "uid-alice")
        XCTAssertEqual(friend.displayName, "Alice")
        XCTAssertTrue(friend.isInSession)
        XCTAssertEqual(friend.connectedAt, connectedAt)
    }

    func testFriendStatusEquatable() throws {
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let a = FriendStatus(id: "uid-1", displayName: "Bob", isInSession: false, connectedAt: date)
        let b = FriendStatus(id: "uid-1", displayName: "Bob", isInSession: false, connectedAt: date)
        let c = FriendStatus(id: "uid-2", displayName: "Carol", isInSession: true, connectedAt: date)
        XCTAssertEqual(a, b)
        XCTAssertNotEqual(a, c)
    }

    func testCommunityStatsEmptyStaticProperty() throws {
        let stats = CommunityStats.empty
        XCTAssertEqual(stats.totalHoursFocused, 0)
        XCTAssertEqual(stats.totalRedirected, 0.0)
        XCTAssertEqual(stats.activeStreaksCount, 0)
        XCTAssertEqual(stats.liveMemberCount, 0)
    }

    // MARK: - V2 Foundation Schema

    /// CuratedCause.curated must bridge Charity.curated 1:1 — same names,
    /// categories, and slugs, with causeID == slug — so the onboarding list
    /// and the community redirect list can never drift apart.
    func testCuratedCauseBridgesCharityCurated() throws {
        XCTAssertEqual(CuratedCause.curated.count, 5)
        XCTAssertEqual(CuratedCause.curated.count, Charity.curated.count)

        for (cause, charity) in zip(CuratedCause.curated, Charity.curated) {
            XCTAssertEqual(cause.name, charity.name)
            XCTAssertEqual(cause.category, charity.category)
            XCTAssertEqual(cause.everyOrgSlug, charity.everyOrgSlug)
            XCTAssertEqual(cause.causeID, charity.everyOrgSlug, "causeID must be the Every.org slug")
        }
    }

    /// Impact statements are user-facing (Attention Ledger impact line):
    /// non-empty, one sentence, and never an em dash (brand rule).
    func testCuratedCauseImpactStatementsFollowBrandVoice() throws {
        for cause in CuratedCause.curated {
            XCTAssertFalse(cause.impactStatement.isEmpty, "\(cause.name) needs an impact statement")
            XCTAssertFalse(cause.impactStatement.contains("\u{2014}"), "\(cause.name) impact statement contains an em dash")
            XCTAssertTrue(cause.impactStatement.hasSuffix("."), "\(cause.name) impact statement should be a declarative sentence")
        }
    }

    func testCuratedCauseCategoryForSlug() throws {
        XCTAssertEqual(CuratedCause.category(forSlug: "feeding-america"), "Hunger Relief")
        XCTAssertEqual(CuratedCause.category(forSlug: "khan-academy"), "Education")
        XCTAssertNil(CuratedCause.category(forSlug: "not-a-real-slug"))
    }

    func testCommunityAggregateCodableRoundTrip() throws {
        let aggregate = CommunityAggregate(
            activeUsersNow: 12,
            totalRedirectedAllTime: 1234.56,
            totalSessionsCompleted: 890,
            redirectBreakdown: RedirectBreakdown(savings: 400, charity: 300, fitness: 190),
            causeBreakdown: ["feeding-america": 120, "khan-academy": 80]
        )

        let data = try JSONEncoder().encode(aggregate)
        let decoded = try JSONDecoder().decode(CommunityAggregate.self, from: data)

        XCTAssertEqual(decoded, aggregate)
        XCTAssertEqual(decoded.redirectBreakdown.savings, 400)
        XCTAssertEqual(decoded.causeBreakdown["feeding-america"], 120)
    }

    func testPactCodableRoundTrip() throws {
        let pact = Pact(
            initiatorUID: "uid-initiator",
            recipientUID: "uid-recipient",
            sessionTarget: 10,
            startDate: Date(timeIntervalSince1970: 1_700_000_000),
            endDate: Date(timeIntervalSince1970: 1_700_604_800),
            initiatorProgress: 3,
            recipientProgress: 5,
            status: .active
        )

        let data = try JSONEncoder().encode(pact)
        let decoded = try JSONDecoder().decode(Pact.self, from: data)

        XCTAssertEqual(decoded, pact)
        XCTAssertEqual(decoded.status, .active)
        // Raw values are frozen — shared with the backend rules.
        XCTAssertEqual(Pact.PactStatus.pending.rawValue, "pending")
        XCTAssertEqual(Pact.PactStatus.active.rawValue, "active")
        XCTAssertEqual(Pact.PactStatus.complete.rawValue, "complete")
    }

    func testFocusPresenceCodableRoundTrip() throws {
        let presence = FocusPresence(
            isActiveSession: true,
            sessionStartedAt: Date(timeIntervalSince1970: 1_700_000_000),
            sessionSource: "adHoc",
            redirectMethod: "cause",
            tier: "member"
        )

        let data = try JSONEncoder().encode(presence)
        let decoded = try JSONDecoder().decode(FocusPresence.self, from: data)

        XCTAssertEqual(decoded, presence)

        // nil sessionStartedAt (session ended) survives the round trip too.
        let ended = FocusPresence(
            isActiveSession: false,
            sessionStartedAt: nil,
            sessionSource: "adHoc",
            redirectMethod: "cause",
            tier: "member"
        )
        let endedData = try JSONEncoder().encode(ended)
        let endedDecoded = try JSONDecoder().decode(FocusPresence.self, from: endedData)
        XCTAssertNil(endedDecoded.sessionStartedAt)
    }
}
