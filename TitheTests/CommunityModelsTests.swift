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
}
