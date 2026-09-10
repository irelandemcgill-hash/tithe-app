import XCTest
@testable import Tithe

/// `FitnessDebtManager` under the 2026-09-10 amendment (founder ruling
/// 2 / 7 / 14, Reading A): the merge rule in `saveDebt`, the close/history
/// pair (`closeDebt`, `clearDebt`, `loadHistory`), and the `latestBreakDate`
/// decode fallback. Each test uses an isolated `UserDefaults(suiteName:)`:
/// every method under test here takes `defaults:`, so nothing touches the
/// real App Group.
final class FitnessDebtManagerTests: XCTestCase {

    private var defaults: UserDefaults!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "FitnessDebtManagerTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    private func debt(
        originalGoal: Double = 8_000,
        completedProgress: Double = 3_000,
        startDate: Date,
        latestBreakDate: Date? = nil
    ) -> FitnessDebt {
        FitnessDebt(
            goalType: .steps,
            originalGoal: originalGoal,
            completedProgress: completedProgress,
            startDate: startDate,
            weeklyBreakCount: 1,
            latestBreakDate: latestBreakDate ?? startDate
        )
    }

    // MARK: - earnBackEndDate / isActive from the break instant (R11, 2026-09-10)

    /// Named mutant target (l): `earnBackWindow = 72 * 3600` (instead of
    /// `48 * 3600`) still passes the "true one second after" half but fails
    /// the exact-equality assertion below — pinned to the second, not to a
    /// looser "sometime after" check, so a wrong window length is caught here.
    func testDesignatedInit_earnBackEndDate_isExactly48HoursAfterLatestBreakDate() {
        let breakInstant = Date()
        let d = debt(startDate: breakInstant, latestBreakDate: breakInstant)
        XCTAssertEqual(d.earnBackEndDate, breakInstant.addingTimeInterval(48 * 3600),
                       "earnBackEndDate is exactly 48 hours after latestBreakDate, to the second")
    }

    /// `isActive` is true starting at the break INSTANT, not at the midnight
    /// `startDate` holds — the R10 asymmetry this amendment resolves.
    func testDesignatedInit_isActive_trueOneSecondAfterLatestBreakDate() {
        let breakInstant = Date().addingTimeInterval(-1) // so "one second after" is in the past, not the future
        let d = debt(startDate: breakInstant, latestBreakDate: breakInstant)
        XCTAssertTrue(d.isActive, "one second after latestBreakDate, the debt is active")
    }

    /// `isActive` is false once the 48-hour window has fully elapsed.
    func testDesignatedInit_isActive_falseAtLatestBreakDatePlus48Hours() {
        let breakInstant = Date().addingTimeInterval(-48 * 3600)
        let d = debt(startDate: breakInstant, latestBreakDate: breakInstant)
        XCTAssertFalse(d.isActive, "at exactly latestBreakDate + 48h, the window has closed")
    }

    // MARK: - saveDebt merge rule (R5, R6, R7)

    /// Named mutant target: resetting `startDate` on merge (i.e. letting the
    /// second break's `startDate` win) dies on the `startDate` assertion.
    /// R1's "never moved by a later break" is the whole point of this test.
    func testSecondBreak_largerGap_keepsNewFiguresAndOriginalStartDateAndReopensWindow() {
        let now = Date()
        let originalStart = now.addingTimeInterval(-6 * 86_400)
        let firstBreak = debt(originalGoal: 8_000, completedProgress: 5_000, startDate: originalStart)
        FitnessDebtManager.saveDebt(firstBreak, defaults: defaults)

        // Second break, day 6: a larger gap (8,000 - 1,000 = 7,000 vs the
        // first break's 3,000).
        let secondBreakDate = now
        let secondBreak = debt(
            originalGoal: 8_000, completedProgress: 1_000,
            startDate: secondBreakDate, latestBreakDate: secondBreakDate
        )
        FitnessDebtManager.saveDebt(secondBreak, defaults: defaults)

        let merged = FitnessDebtManager.loadStoredDebt(defaults: defaults)
        XCTAssertEqual(merged?.completedProgress, 1_000, "the new, larger figures win")
        XCTAssertEqual(merged?.originalGoal, 8_000)
        XCTAssertEqual(merged?.startDate, originalStart, "the ORIGINAL startDate never moves")
        XCTAssertEqual(merged?.latestBreakDate, secondBreakDate, "latestBreakDate moves to the new break's instant")
        // R11: the window is an exact 48-hour TimeInterval from the break instant,
        // not a calendar-day add — pinned against addingTimeInterval, not
        // Calendar.date(byAdding:), so this stays exact across a DST boundary too.
        XCTAssertEqual(
            merged?.earnBackEndDate,
            secondBreakDate.addingTimeInterval(FitnessDebt.earnBackWindow),
            "earnBackEndDate is exactly 48 hours after the SECOND break"
        )
    }

    /// A smaller second break keeps the old figures and only moves
    /// `latestBreakDate`: the stored obligation stays the larger one, but
    /// the earn-back window still reopens on the new break (Reading A).
    func testSecondBreak_smallerGap_keepsOldFiguresButMovesLatestBreakDate() {
        let now = Date()
        let originalStart = now.addingTimeInterval(-6 * 86_400)
        let firstBreak = debt(originalGoal: 8_000, completedProgress: 1_000, startDate: originalStart)
        FitnessDebtManager.saveDebt(firstBreak, defaults: defaults)

        // Second break, day 6: a smaller gap (8,000 - 7,500 = 500 vs the
        // first break's 7,000).
        let secondBreakDate = now
        let secondBreak = debt(
            originalGoal: 8_000, completedProgress: 7_500,
            startDate: secondBreakDate, latestBreakDate: secondBreakDate
        )
        FitnessDebtManager.saveDebt(secondBreak, defaults: defaults)

        let merged = FitnessDebtManager.loadStoredDebt(defaults: defaults)
        XCTAssertEqual(merged?.completedProgress, 1_000, "the OLD, larger figures win")
        XCTAssertEqual(merged?.originalGoal, 8_000)
        XCTAssertEqual(merged?.startDate, originalStart, "startDate is unchanged either way")
        XCTAssertEqual(merged?.latestBreakDate, secondBreakDate,
                       "latestBreakDate still moves to the new break, even though its figures lost")
    }

    /// Spec §7: "day 7 still arrives on schedule" after a day-6 second break.
    /// `startDate` never moving (asserted above) implies this, but this
    /// pins the actual consumer: `isPastAlertThreshold` at the original
    /// schedule's day 7 is true even though the earn-back window just
    /// reopened on the second break (review Minor 4b).
    func testSecondBreak_dayCount_isPastAlertThresholdOnOriginalSchedule() {
        let now = Date()
        let originalStart = now.addingTimeInterval(-6 * 86_400)
        let firstBreak = debt(originalGoal: 8_000, completedProgress: 5_000, startDate: originalStart)
        FitnessDebtManager.saveDebt(firstBreak, defaults: defaults)

        let secondBreakDate = now
        let secondBreak = debt(
            originalGoal: 8_000, completedProgress: 1_000,
            startDate: secondBreakDate, latestBreakDate: secondBreakDate
        )
        FitnessDebtManager.saveDebt(secondBreak, defaults: defaults)

        let merged = FitnessDebtManager.loadStoredDebt(defaults: defaults)
        let daySeven = Calendar.current.date(byAdding: .day, value: 7, to: originalStart)!
        XCTAssertTrue(merged?.isPastAlertThreshold(now: daySeven) ?? false,
                      "day 7 from the ORIGINAL startDate is still the alert threshold, second break or not")
    }

    /// No stored debt: the new debt persists as is.
    func testSaveDebt_noExistingDebt_persistsAsIs() {
        let now = Date()
        let first = debt(startDate: now)
        FitnessDebtManager.saveDebt(first, defaults: defaults)

        let stored = FitnessDebtManager.loadStoredDebt(defaults: defaults)
        XCTAssertEqual(stored, first)
    }

    // MARK: - Decoding: latestBreakDate falls back to startDate

    /// A debt encoded before `latestBreakDate` existed decodes it as
    /// `startDate`: the persisted-debt compatibility the custom
    /// `init(from:)` exists for.
    func testDecodingWithoutLatestBreakDate_fallsBackToStartDate() throws {
        let start = Date().addingTimeInterval(-3 * 86_400)
        // Hand-built JSON with no "latestBreakDate" key, matching the shape
        // persisted before this amendment.
        let json = """
        {
            "goalType": "steps",
            "originalGoal": 8000,
            "completedProgress": 3000,
            "startDate": \(start.timeIntervalSinceReferenceDate),
            "weeklyBreakCount": 1
        }
        """
        let decoded = try JSONDecoder().decode(FitnessDebt.self, from: Data(json.utf8))
        XCTAssertEqual(decoded.latestBreakDate, decoded.startDate,
                       "a debt with no latestBreakDate key falls back to startDate")
    }

    // MARK: - closeDebt / clearDebt (R9)

    func testCloseDebt_settled_writesSettledHistoryEntryAndClearsKey() {
        let d = debt(startDate: Date())
        FitnessDebtManager.saveDebt(d, defaults: defaults)

        FitnessDebtManager.closeDebt(outcome: .settled, defaults: defaults)

        XCTAssertNil(FitnessDebtManager.loadStoredDebt(defaults: defaults), "the active key is cleared")
        let history = FitnessDebtManager.loadHistory(defaults: defaults)
        XCTAssertEqual(history.count, 1)
        XCTAssertEqual(history.first?.outcome, .settled)
        XCTAssertEqual(history.first?.debt, d)
    }

    func testClearDebt_isEquivalentToSettledClose() {
        let d = debt(startDate: Date())
        FitnessDebtManager.saveDebt(d, defaults: defaults)

        FitnessDebtManager.clearDebt(defaults: defaults)

        XCTAssertNil(FitnessDebtManager.loadStoredDebt(defaults: defaults))
        let history = FitnessDebtManager.loadHistory(defaults: defaults)
        XCTAssertEqual(history.count, 1)
        XCTAssertEqual(history.first?.outcome, .settled, "clearDebt is a thin wrapper over closeDebt(outcome: .settled)")
    }

    func testCloseDebt_lapsed_writesLapsedHistoryEntry() {
        let d = debt(startDate: Date().addingTimeInterval(-14 * 86_400))
        FitnessDebtManager.saveDebt(d, defaults: defaults)

        FitnessDebtManager.closeDebt(outcome: .lapsed, defaults: defaults)

        let history = FitnessDebtManager.loadHistory(defaults: defaults)
        XCTAssertEqual(history.count, 1)
        XCTAssertEqual(history.first?.outcome, .lapsed)
    }

    /// Closing with no active debt is a no-op: nothing to append, nothing
    /// to clear.
    func testCloseDebt_noActiveDebt_writesNothing() {
        FitnessDebtManager.closeDebt(outcome: .lapsed, defaults: defaults)
        XCTAssertTrue(FitnessDebtManager.loadHistory(defaults: defaults).isEmpty)
    }

    func testLoadHistory_empty_returnsEmptyArray() {
        XCTAssertEqual(FitnessDebtManager.loadHistory(defaults: defaults), [])
    }
}
