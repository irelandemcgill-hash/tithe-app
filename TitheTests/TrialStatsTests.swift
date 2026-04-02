import XCTest
@testable import Tithe

// MARK: - TrialStatsTests
//
// Tests the TrialStats.projected(months:) extrapolation math.
// All tests are pure logic — no StoreKit config required.
//
// Run with:
//   xcodebuild test -scheme Tithe -only-testing TitheTests/TrialStatsTests

final class TrialStatsTests: XCTestCase {

    // MARK: - Edge Case: Zero Trial Days

    /// Division-by-zero guard: projected stats must return (0, 0) when trialDays is 0.
    func testTrialStatsProjectionZeroDays() {
        let stats = TrialStats(trialDays: 0, totalHours: 5.0, totalSessions: 10)
        let result = stats.projected(months: 3)
        XCTAssertEqual(result.hours, 0.0, accuracy: 0.001, "Zero trial days must return 0 projected hours")
        XCTAssertEqual(result.sessions, 0, "Zero trial days must return 0 projected sessions")
    }

    // MARK: - 3-Month Projection

    /// 12 trial days, 6 hours, 8 sessions → projected(months: 3)
    ///
    /// Expected:
    ///   dailyHours   = 6.0 / 12   = 0.5 hr/day
    ///   dailySessions = 8.0 / 12  ≈ 0.6667 sessions/day
    ///   days(3mo)    = 3 × 30.44  = 91.32 days
    ///   hours        = 0.5 × 91.32 = 45.66 hr
    ///   sessions     = Int(0.6667 × 91.32) = Int(60.88) = 60
    func testTrialStatsProjection3Months() {
        let stats = TrialStats(trialDays: 12, totalHours: 6.0, totalSessions: 8)
        let result = stats.projected(months: 3)
        XCTAssertEqual(result.hours, 45.66, accuracy: 0.1, "3-month projection hours should be ~45.66")
        XCTAssertEqual(result.sessions, 60, "3-month projection sessions should be 60")
    }

    // MARK: - 6-Month Projection

    /// 12 trial days, 6 hours, 8 sessions → projected(months: 6)
    ///
    /// Expected:
    ///   days(6mo)    = 6 × 30.44  = 182.64 days
    ///   hours        = 0.5 × 182.64 = 91.32 hr
    ///   sessions     = Int(0.6667 × 182.64) = Int(121.76) = 121
    func testTrialStatsProjection6Months() {
        let stats = TrialStats(trialDays: 12, totalHours: 6.0, totalSessions: 8)
        let result = stats.projected(months: 6)
        XCTAssertEqual(result.hours, 91.32, accuracy: 0.1, "6-month projection hours should be ~91.32")
        XCTAssertEqual(result.sessions, 121, "6-month projection sessions should be 121")
    }

    // MARK: - 12-Month Projection

    /// 14 trial days, 7 hours, 10 sessions → projected(months: 12)
    ///
    /// Expected:
    ///   dailyHours    = 7.0 / 14   = 0.5 hr/day
    ///   dailySessions = 10.0 / 14  ≈ 0.7143 sessions/day
    ///   days(12mo)    = 12 × 30.44 = 365.28 days
    ///   hours         = 0.5 × 365.28 = 182.64 hr
    ///   sessions      = Int(0.7143 × 365.28) = Int(260.91) = 260
    func testTrialStatsProjection12Months() {
        let stats = TrialStats(trialDays: 14, totalHours: 7.0, totalSessions: 10)
        let result = stats.projected(months: 12)
        XCTAssertEqual(result.hours, 182.64, accuracy: 0.5, "12-month projection hours should be ~182.64")
        XCTAssertEqual(result.sessions, 260, "12-month projection sessions should be 260")
    }

    // MARK: - 9-Month Projection (additional coverage)

    /// 12 trial days, 6 hours, 8 sessions → projected(months: 9)
    ///
    /// Expected:
    ///   days(9mo)    = 9 × 30.44  = 273.96 days
    ///   hours        = 0.5 × 273.96 = 136.98 hr
    ///   sessions     = Int(0.6667 × 273.96) = Int(182.64) = 182
    func testTrialStatsProjection9Months() {
        let stats = TrialStats(trialDays: 12, totalHours: 6.0, totalSessions: 8)
        let result = stats.projected(months: 9)
        XCTAssertEqual(result.hours, 136.98, accuracy: 0.5, "9-month projection hours should be ~136.98")
        XCTAssertEqual(result.sessions, 182, "9-month projection sessions should be 182")
    }

    // MARK: - Single Day Trial

    /// Edge case: 1 trial day
    func testTrialStatsProjection1DayTrial() {
        let stats = TrialStats(trialDays: 1, totalHours: 2.0, totalSessions: 1)
        let result = stats.projected(months: 1)
        // days(1mo) = 30.44
        // hours = 2.0 * 30.44 = 60.88
        // sessions = Int(1.0 * 30.44) = 30
        XCTAssertEqual(result.hours, 60.88, accuracy: 0.1, "1-day trial, 1-month projection should be ~60.88 hours")
        XCTAssertEqual(result.sessions, 30, "1-day trial, 1-month projection should be 30 sessions")
    }
}
