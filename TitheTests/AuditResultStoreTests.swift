import XCTest
@testable import Tithe

final class AuditResultStoreTests: XCTestCase {

    func testAResultRoundTripsEveryPieceOfMemberInput() throws {
        let result = AuditResult(
            selectedPlatforms: ["Instagram", "TikTok"],
            ratings: ["Instagram": [2, 0, 1], "TikTok": [1, 1, 2]],
            commitments: ["Mornings"],
            completedAt: Date(timeIntervalSince1970: 1_760_000_000)
        )
        let data = try JSONEncoder().encode(result)
        let back = try JSONDecoder().decode(AuditResult.self, from: data)
        XCTAssertEqual(back, result,
                       "every piece of what the member told us survives the trip — that is the whole promise")
    }

    func testAResultKnowsWhetherItHasAnythingToRestore() {
        XCTAssertFalse(AuditResult.empty.isRestorable,
                       "an empty result must not masquerade as a saved audit")
        XCTAssertTrue(AuditResult(selectedPlatforms: ["X"], ratings: [:], commitments: [],
                                  completedAt: Date()).isRestorable)
    }
}
