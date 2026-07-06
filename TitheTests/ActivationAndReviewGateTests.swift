import XCTest
@testable import Tithe

/// Pure seams for tonight's growth instrumentation: the write-once milestone
/// guard and the review-prompt gate table. Both are observational systems —
/// the invariant under test is that they can never fire twice or fire near a
/// money moment.
final class ActivationAndReviewGateTests: XCTestCase {

    private var scratch: UserDefaults!
    private let suite = "test.activation.scratch"

    override func setUp() {
        super.setUp()
        scratch = UserDefaults(suiteName: suite)
        scratch.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        scratch.removePersistentDomain(forName: suite)
        scratch = nil
        super.tearDown()
    }

    // MARK: - ActivationMilestones (write-once)

    func test_milestone_firesOnce_thenNeverAgain() {
        XCTAssertFalse(ActivationMilestones.hasFired(.firstSessionRecorded, defaults: scratch))
        ActivationMilestones.record(.firstSessionRecorded, defaults: scratch)
        XCTAssertTrue(ActivationMilestones.hasFired(.firstSessionRecorded, defaults: scratch))

        let first = scratch.object(forKey: ActivationMilestones.Milestone.firstSessionRecorded.rawValue) as? Date
        ActivationMilestones.record(.firstSessionRecorded, defaults: scratch)
        let second = scratch.object(forKey: ActivationMilestones.Milestone.firstSessionRecorded.rawValue) as? Date
        XCTAssertEqual(first, second, "second record must be a no-op")
    }

    func test_milestones_areIndependent() {
        ActivationMilestones.record(.onboardingCompleted, defaults: scratch)
        XCTAssertTrue(ActivationMilestones.hasFired(.onboardingCompleted, defaults: scratch))
        XCTAssertFalse(ActivationMilestones.hasFired(.firstSessionCompleted, defaults: scratch))
    }

    // MARK: - ReviewPromptGate.shouldPrompt (decision table)

    func test_gate_requiresThreeCompletedSessions() {
        XCTAssertFalse(ReviewPromptGate.shouldPrompt(
            completedSessions: 2, lastConsequenceAt: nil,
            currentVersion: "2.0", defaults: scratch
        ))
        XCTAssertTrue(ReviewPromptGate.shouldPrompt(
            completedSessions: 3, lastConsequenceAt: nil,
            currentVersion: "2.0", defaults: scratch
        ))
    }

    func test_gate_staysSilentWithin72HoursOfAConsequence() {
        let now = Date()
        XCTAssertFalse(ReviewPromptGate.shouldPrompt(
            completedSessions: 10,
            lastConsequenceAt: now.addingTimeInterval(-71 * 60 * 60),
            currentVersion: "2.0", now: now, defaults: scratch
        ), "a member 71h past a fired consequence is never asked")
        XCTAssertTrue(ReviewPromptGate.shouldPrompt(
            completedSessions: 10,
            lastConsequenceAt: now.addingTimeInterval(-73 * 60 * 60),
            currentVersion: "2.0", now: now, defaults: scratch
        ))
    }

    func test_gate_oncePerVersion() {
        scratch.set("2.0", forKey: "reviewPrompt.lastPromptedVersion")
        XCTAssertFalse(ReviewPromptGate.shouldPrompt(
            completedSessions: 10, lastConsequenceAt: nil,
            currentVersion: "2.0", defaults: scratch
        ))
        XCTAssertTrue(ReviewPromptGate.shouldPrompt(
            completedSessions: 10, lastConsequenceAt: nil,
            currentVersion: "2.1", defaults: scratch
        ), "a new version may ask again")
    }
}
