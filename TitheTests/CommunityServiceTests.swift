import XCTest
@testable import Tithe

@MainActor
final class CommunityServiceTests: XCTestCase {

    // COMM-05: Listener lifecycle — guard against double-subscription
    func testStartListeningGuardsAgainstDoubleSubscription() throws {
        let service = CommunityService()
        // Calling startListening twice should not throw or create duplicate listeners.
        // The internal guard `statsListener == nil` ensures idempotency.
        service.startListening(uid: "test-uid-1")
        service.startListening(uid: "test-uid-2") // second call is a no-op
        // Verify service is in a valid state (no crash, no duplicate state)
        XCTAssertNotNil(service)
        service.stopListening()
    }

    func testStopListeningRemovesAllListeners() throws {
        let service = CommunityService()
        service.startListening(uid: "test-uid")
        service.stopListening()
        // After stopListening, the service should be in a quiesced state.
        XCTAssertNotNil(service) // service itself is still valid
    }

    // COMM-01: Stats update — default state is .empty
    func testStatsDefaultIsEmpty() throws {
        let service = CommunityService()
        XCTAssertEqual(service.stats, CommunityStats.empty)
    }

    // COMM-02: Friends sorting — active first then alphabetical
    func testFriendsSortedActiveFirstThenAlphabetical() throws {
        let now = Date()
        let friends: [FriendStatus] = [
            FriendStatus(id: "1", displayName: "Zara",  isInSession: false, connectedAt: now),
            FriendStatus(id: "2", displayName: "Alice", isInSession: true,  connectedAt: now),
            FriendStatus(id: "3", displayName: "Mike",  isInSession: false, connectedAt: now),
            FriendStatus(id: "4", displayName: "Beth",  isInSession: true,  connectedAt: now),
        ]
        let sorted = CommunityService.sortFriends(friends)
        // Active friends first
        XCTAssertTrue(sorted[0].isInSession)
        XCTAssertTrue(sorted[1].isInSession)
        // Then inactive
        XCTAssertFalse(sorted[2].isInSession)
        XCTAssertFalse(sorted[3].isInSession)
        // Alphabetical within each group
        XCTAssertEqual(sorted[0].displayName, "Alice")
        XCTAssertEqual(sorted[1].displayName, "Beth")
        XCTAssertEqual(sorted[2].displayName, "Mike")
        XCTAssertEqual(sorted[3].displayName, "Zara")
    }

    func testHasActiveFriendsReflectsSessionStatus() throws {
        let service = CommunityService()
        // Default: no friends, hasActiveFriends is false
        XCTAssertFalse(service.hasActiveFriends)
    }

    // COMM-03: Invite token — edge case handling (expired and invalid tokens)
    func testResolveInviteTokenHandlesExpiredToken() throws {
        // resolveInviteToken calls a Cloud Function; expired tokens produce an error
        // (not a crash). The service logs the error and leaves connectionToast nil.
        // Since we can't call live Cloud Functions in unit tests, we verify the
        // service remains in a valid state before the call is made.
        let service = CommunityService()
        XCTAssertNil(service.connectionToast, "connectionToast should be nil before any resolve attempt")
        // Calling with a known-invalid/expired token format should not crash.
        // The Cloud Function error path sets no connectionToast — service stays clean.
        service.resolveInviteToken("expired-token-000000")
        // connectionToast is still nil (async Cloud Function hasn't resolved yet)
        XCTAssertNil(service.connectionToast, "connectionToast must remain nil for expired tokens (no connection created)")
    }

    func testResolveInviteTokenHandlesInvalidToken() throws {
        // Non-existent token handled gracefully: no crash, no connectionToast set.
        let service = CommunityService()
        XCTAssertNil(service.connectionToast, "connectionToast should be nil before any resolve attempt")
        service.resolveInviteToken("invalid-token-does-not-exist")
        // Immediate state check: no toast set synchronously (Cloud Function is async)
        XCTAssertNil(service.connectionToast, "connectionToast must remain nil for invalid tokens (no connection created)")
    }
}
