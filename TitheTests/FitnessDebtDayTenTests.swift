import XCTest
@testable import Tithe

/// Task 1 (Tabs & Surfaces): `FitnessDebt.alertThresholdDays` and
/// `isPastAlertThreshold(now:)` — the single source of truth every other
/// Day-10 seam (`HomeView.fitnessStanding`, `standingCards`, `alertStanding`)
/// derives from. Never a local literal "10" anywhere else.
final class FitnessDebtDayTenTests: XCTestCase {

    private func debt(startedDaysAgo days: Double, from now: Date) -> FitnessDebt {
        FitnessDebt(
            goalType: .steps,
            originalGoal: 8_000,
            completedProgress: 3_000,
            startDate: now.addingTimeInterval(-days * 86_400),
            weeklyBreakCount: 1
        )
    }

    /// Named mutant target (Step 3, Mutant B): hardcoding `alertThresholdDays
    /// = 2` flips this to `true` and dies here.
    func testNineDaysCarried_isNotPastTheAlertThreshold() {
        let now = Date()
        let d = debt(startedDaysAgo: 9, from: now)
        XCTAssertFalse(d.isPastAlertThreshold(now: now),
                       "9 days carried has not reached the Day-10 escalation")
    }

    func testExactlyTenDaysCarried_isPastTheAlertThreshold() {
        let now = Date()
        let d = debt(startedDaysAgo: 10, from: now)
        XCTAssertTrue(d.isPastAlertThreshold(now: now),
                      "exactly 10 days carried IS the escalation, not one short of it")
    }

    func testTenDaysAndAnHourCarried_isPastTheAlertThreshold() {
        let now = Date()
        let d = FitnessDebt(
            goalType: .steps, originalGoal: 8_000, completedProgress: 3_000,
            startDate: now.addingTimeInterval(-(10 * 86_400 + 3_600)),
            weeklyBreakCount: 1
        )
        XCTAssertTrue(d.isPastAlertThreshold(now: now),
                      "past the threshold stays past it, not just at the boundary")
    }

    /// `alertThresholdDays` itself is the single source of truth — pinned so a
    /// silent change to the constant is visible here, not just inferred from
    /// the boundary tests above.
    func testAlertThresholdDaysIsTen() {
        XCTAssertEqual(FitnessDebt.alertThresholdDays, 10)
    }
}
