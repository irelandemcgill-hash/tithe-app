import XCTest
@testable import Tithe

final class AuditResultStoreTests: XCTestCase {

    func testAResultRoundTripsEveryPieceOfMemberInput() throws {
        // Ratings arrays match AuditContent.statements.count (4), and the
        // fourth slot is left at -1 — the documented "unset" sentinel
        // AuditFlowView writes for a statement the member never rated. A
        // fixture that used a different length or never hit -1 would
        // round-trip without proving the actual shape the flow persists.
        let result = AuditResult(
            selectedPlatforms: ["Instagram", "TikTok"],
            ratings: ["Instagram": [2, 0, 1, -1], "TikTok": [1, 1, 2, 3]],
            commitments: ["Turn off their notifications"],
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

    // MARK: - AuditResultStore (Task 2)

    func testAnEmptyStoreReturnsNilNotAnEmptyAudit() {
        let store = AuditResultStore(defaults: Self.freshDefaults())
        XCTAssertNil(store.load(),
                     "no saved audit is nil — never an empty result the UI would render as saved")
    }

    func testSavedResultLoadsBackIdentically() {
        let defaults = Self.freshDefaults()
        let store = AuditResultStore(defaults: defaults)
        let result = AuditResult(selectedPlatforms: ["Reddit"], ratings: ["Reddit": [0, 2, -1, -1]],
                                 commitments: ["Evenings"], completedAt: Date(timeIntervalSince1970: 1))
        store.save(result)
        XCTAssertEqual(store.load(), result)
    }

    func testClearRemovesTheAudit() {
        let defaults = Self.freshDefaults()
        let store = AuditResultStore(defaults: defaults)
        store.save(AuditResult(selectedPlatforms: ["X"], ratings: [:], commitments: [], completedAt: Date()))
        store.clear()
        XCTAssertNil(store.load(), "clear() is the deletion path — a survivor here is member data left standing")
    }

    // MARK: - Persistence key freeze (Task 2, Step 6a)

    /// `AuditResult.selectedPlatforms` and `.commitments` are keyed by these
    /// exact display strings — `AuditContent.platforms[].name` and
    /// `AuditContent.commitments[].title` — because `AuditFlowView` writes
    /// the member's choices into the store as the same strings it renders.
    /// A copy rename here (softening a commitment, adding "(Twitter)" to a
    /// platform) is invisible everywhere else: `selectedPlatforms.contains`
    /// and `commitments.contains` just return false for the old value, the
    /// filtered checklist silently drops the member's saved choice, and
    /// `AuditFlowView`'s closing screen still says the audit is saved. No
    /// error, no migration, no log line — a renamed copy string quietly
    /// orphans a member's saved answers. This test exists so that rename
    /// breaks the build instead of a member's data.
    func testPersistenceKeysAreFrozenToTheDisplayStringsMemberDataIsKeyedBy() {
        XCTAssertEqual(
            AuditContent.platforms.map(\.name),
            ["Instagram", "TikTok", "YouTube", "X", "Reddit"],
            "AuditResult.selectedPlatforms is keyed by these exact platform names — a rename orphans saved audits"
        )
        XCTAssertEqual(
            AuditContent.commitments.map(\.title),
            [
                "Turn off their notifications",
                "Move them off the home screen",
                "Grayscale during a session",
                "Log out after each session",
            ],
            "AuditResult.commitments is keyed by these exact commitment titles — a rename orphans saved audits"
        )
    }

    // MARK: - Helpers

    private static func freshDefaults() -> UserDefaults {
        let suite = UserDefaults(suiteName: "audit.tests.\(UUID().uuidString)")!
        return suite
    }
}
