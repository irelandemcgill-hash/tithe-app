import XCTest
@testable import Tithe

/// 2026-09-10 amendment (founder ruling 2 / 7 / 14): `FitnessDebt.alertThresholdDays`
/// (now 7) and `ceilingDays` (14), the single sources of truth every other seam
/// (`HomeView.fitnessStanding`, `standingCards`, `alertStanding`,
/// `SessionService.expireStaleFitnessDebtIfNeeded`) derives from. Never a local
/// literal anywhere else. Renamed from `FitnessDebtDayTenTests.swift` (review
/// Minor 7): the file name had stopped matching its class, and
/// `-only-testing:TitheTests/FitnessDebtDayTenTests` silently matched zero
/// tests. `git mv` plus the four pbxproj entries (PBXBuildFile, PBXFileReference,
/// group, Sources phase) keep the class and the file name in sync.
final class FitnessDebtThresholdTests: XCTestCase {

    private func debt(startedDaysAgo days: Int, from now: Date) -> FitnessDebt {
        FitnessDebt(
            goalType: .steps,
            originalGoal: 8_000,
            completedProgress: 3_000,
            startDate: Calendar.current.date(byAdding: .day, value: -days, to: now)!,
            weeklyBreakCount: 1
        )
    }

    // MARK: - Alert threshold (day 7)

    /// Named mutant target: hardcoding `alertThresholdDays = 10` flips this
    /// to `false` and dies here.
    func testSixDaysCarried_isNotPastTheAlertThreshold() {
        let now = Date()
        let d = debt(startedDaysAgo: 6, from: now)
        XCTAssertFalse(d.isPastAlertThreshold(now: now),
                       "6 days carried has not reached the day-7 escalation")
    }

    func testExactlySevenDaysCarried_isPastTheAlertThreshold() {
        let now = Date()
        let d = debt(startedDaysAgo: 7, from: now)
        XCTAssertTrue(d.isPastAlertThreshold(now: now),
                      "exactly 7 days carried IS the escalation, not one short of it")
    }

    func testSevenDaysAndAnHourCarried_isPastTheAlertThreshold() {
        let now = Date()
        let d = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: now.addingTimeInterval(-(7 * 86_400 + 3_600)),
            weeklyBreakCount: 1
        )
        XCTAssertTrue(d.isPastAlertThreshold(now: now),
                      "past the threshold stays past it, not just at the boundary")
    }

    /// `alertThresholdDays` itself is the single source of truth — pinned so a
    /// silent change to the constant is visible here, not just inferred from
    /// the boundary tests above.
    func testAlertThresholdDaysIsSeven() {
        XCTAssertEqual(FitnessDebt.alertThresholdDays, 7)
    }

    // MARK: - Ceiling (day 14)

    /// Named mutant target: hardcoding `ceilingDays = 30` flips this to
    /// `false` and dies here.
    func testThirteenDaysCarried_isNotPastTheCeiling() {
        let now = Date()
        let d = debt(startedDaysAgo: 13, from: now)
        XCTAssertFalse(d.isPastCeiling(now: now),
                       "13 days carried has not reached the day-14 ceiling")
    }

    func testExactlyFourteenDaysCarried_isPastTheCeiling() {
        let now = Date()
        let d = debt(startedDaysAgo: 14, from: now)
        XCTAssertTrue(d.isPastCeiling(now: now),
                      "exactly 14 days carried IS the ceiling, not one short of it")
    }

    func testFourteenDaysAndAnHourCarried_isPastTheCeiling() {
        let now = Date()
        let d = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: now.addingTimeInterval(-(14 * 86_400 + 3_600)),
            weeklyBreakCount: 1
        )
        XCTAssertTrue(d.isPastCeiling(now: now),
                      "past the ceiling stays past it, not just at the boundary")
    }

    func testCeilingDaysIsFourteen() {
        XCTAssertEqual(FitnessDebt.ceilingDays, 14)
    }
}
