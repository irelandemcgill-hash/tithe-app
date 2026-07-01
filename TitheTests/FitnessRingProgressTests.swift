import XCTest
@testable import Tithe

final class FitnessRingProgressTests: XCTestCase {

    // MARK: - Primary-only

    func testFractionAtZeroProgress() {
        let ring = FitnessRingProgress(currentPrimary: 0, targetPrimary: 5000)
        XCTAssertEqual(ring.primaryFraction, 0)
        XCTAssertFalse(ring.isFullyMet)
    }

    func testFractionAtHalfway() {
        let ring = FitnessRingProgress(currentPrimary: 2500, targetPrimary: 5000)
        XCTAssertEqual(ring.primaryFraction, 0.5, accuracy: 0.001)
    }

    func testFractionClampsAtOneWhenOverTarget() {
        let ring = FitnessRingProgress(currentPrimary: 7000, targetPrimary: 5000)
        XCTAssertEqual(ring.primaryFraction, 1.0)
        XCTAssertTrue(ring.isFullyMet)
    }

    func testFractionClampsAtZeroForNegativeProgress() {
        // Shouldn't happen with real HealthKit data, but the ring must never
        // render a negative fill even from a malformed input.
        let ring = FitnessRingProgress(currentPrimary: -10, targetPrimary: 5000)
        XCTAssertEqual(ring.primaryFraction, 0)
    }

    func testZeroTargetIsVacuouslyMet() {
        // Matches HealthKitService.hasFulfilledFitnessGoal's `current >= target`
        // semantics: a 0 target is trivially satisfied by any progress >= 0.
        let ring = FitnessRingProgress(currentPrimary: 0, targetPrimary: 0)
        XCTAssertEqual(ring.primaryFraction, 1.0)
        XCTAssertTrue(ring.isFullyMet)
    }

    func testNoSecondaryFractionWhenNotConfigured() {
        let ring = FitnessRingProgress(currentPrimary: 100, targetPrimary: 200)
        XCTAssertNil(ring.secondaryFraction)
    }

    // MARK: - Compound (primary + secondary)

    func testIsFullyMetRequiresBothMetrics() {
        let onlyPrimaryMet = FitnessRingProgress(
            currentPrimary: 5000, targetPrimary: 5000,
            currentSecondary: 10, targetSecondary: 30
        )
        XCTAssertEqual(onlyPrimaryMet.primaryFraction, 1.0)
        XCTAssertFalse(onlyPrimaryMet.isFullyMet, "Compound goal must not read as met until both metrics clear")

        let bothMet = FitnessRingProgress(
            currentPrimary: 5000, targetPrimary: 5000,
            currentSecondary: 35, targetSecondary: 30
        )
        XCTAssertTrue(bothMet.isFullyMet)
    }

    func testSecondaryFractionComputesIndependently() {
        let ring = FitnessRingProgress(
            currentPrimary: 1000, targetPrimary: 5000,
            currentSecondary: 15, targetSecondary: 30
        )
        XCTAssertEqual(ring.primaryFraction, 0.2, accuracy: 0.001)
        XCTAssertEqual(ring.secondaryFraction ?? -1, 0.5, accuracy: 0.001)
    }

    // MARK: - Building from FitnessConsequenceService

    @MainActor
    func testBuildsFromServiceSingleGoal() async {
        let healthKit = MockHealthKitService()
        healthKit.stepsToday = 2500
        let service = FitnessConsequenceService(
            healthKitService: healthKit,
            consequenceStore: ConsequenceStore(defaults: UserDefaults(suiteName: "test.ring.\(UUID())")!),
            defaults: UserDefaults(suiteName: "test.ring.appgroup.\(UUID())")!
        )
        service.startGoalPolling(
            goal: CompoundFitnessGoal(primary: FitnessGoal(type: .steps, target: 5000)),
            scheduledEnd: Date().addingTimeInterval(3600),
            method: .wellbeing
        )
        await service.simulatePollTick()

        let ring = FitnessRingProgress(service: service)
        XCTAssertEqual(ring.primaryFraction, 0.5, accuracy: 0.001)
        XCTAssertNil(ring.secondaryFraction, "No secondary metric configured — must not fabricate one")
    }

    @MainActor
    func testBuildsFromServiceCompoundGoal() async {
        let healthKit = MockHealthKitService()
        healthKit.stepsToday = 1000
        healthKit.exerciseMinutesToday = 15
        healthKit.fulfillAfterRefreshCount = Int.max
        let service = FitnessConsequenceService(
            healthKitService: healthKit,
            consequenceStore: ConsequenceStore(defaults: UserDefaults(suiteName: "test.ring.compound.\(UUID())")!),
            defaults: UserDefaults(suiteName: "test.ring.compound.appgroup.\(UUID())")!
        )
        service.startGoalPolling(
            goal: CompoundFitnessGoal(
                primary: FitnessGoal(type: .steps, target: 5000),
                secondary: FitnessGoal(type: .exerciseMinutes, target: 30)
            ),
            scheduledEnd: Date().addingTimeInterval(3600),
            method: .wellbeing
        )
        await service.simulatePollTick()

        let ring = FitnessRingProgress(service: service)
        XCTAssertEqual(ring.primaryFraction, 0.2, accuracy: 0.001)
        XCTAssertEqual(ring.secondaryFraction ?? -1, 0.5, accuracy: 0.001)
    }
}
