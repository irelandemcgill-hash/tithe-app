import XCTest
@testable import Tithe

final class PatternsEngineTests: XCTestCase {

    // MARK: - Helpers

    /// Builds a session starting at a specific hour on a given base date
    /// (defaults to now), so tests can place sessions into a known
    /// time-of-day bucket without depending on the actual current time.
    private func makeSession(hour: Int, outcome: SessionOutcome, daysFromNow: Int = 0) -> FocusSession {
        let base = Calendar.current.date(byAdding: .day, value: daysFromNow, to: Date()) ?? Date()
        let started = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: base) ?? base
        return FocusSession(
            id: UUID(),
            startedAt: started,
            endedAt: started.addingTimeInterval(1800),
            durationSeconds: 1800,
            targetDurationSeconds: 1800,
            selectedAppNames: ["Instagram"],
            outcome: outcome
        )
    }

    // MARK: - Empty state (7-day gate)

    func testHasAWeekOfHistoryIsFalseWithNoSessions() {
        let engine = PatternsEngine(sessions: [])
        XCTAssertFalse(engine.hasAWeekOfHistory())
    }

    func testHasAWeekOfHistoryIsFalseWhenEarliestSessionIsRecent() {
        let engine = PatternsEngine(sessions: [makeSession(hour: 9, outcome: .completed, daysFromNow: -2)])
        XCTAssertFalse(engine.hasAWeekOfHistory())
    }

    func testHasAWeekOfHistoryIsTrueWhenEarliestSessionIsAWeekOld() {
        let engine = PatternsEngine(sessions: [makeSession(hour: 9, outcome: .completed, daysFromNow: -8)])
        XCTAssertTrue(engine.hasAWeekOfHistory())
    }

    // MARK: - Card 1: time of day

    func testMostFrequentRedirectTimingIsNilWithNoEarlyExits() {
        let engine = PatternsEngine(sessions: [makeSession(hour: 9, outcome: .completed)])
        XCTAssertNil(engine.mostFrequentRedirectTiming)
    }

    func testMostFrequentRedirectTimingPicksBucketWithMostEarlyExits() {
        let sessions = [
            makeSession(hour: 15, outcome: .earlyExit), // workday
            makeSession(hour: 16, outcome: .earlyExit), // workday
            makeSession(hour: 8, outcome: .earlyExit),  // morning
        ]
        let engine = PatternsEngine(sessions: sessions)
        XCTAssertEqual(engine.mostFrequentRedirectTiming, .workday)
    }

    func testStrongestTimingPicksBucketWithMostCompletions() {
        let sessions = [
            makeSession(hour: 8, outcome: .completed),
            makeSession(hour: 9, outcome: .completed),
            makeSession(hour: 19, outcome: .completed), // evening
        ]
        let engine = PatternsEngine(sessions: sessions)
        XCTAssertEqual(engine.strongestTiming, .morning)
    }

    func testLateNightHoursClassifyCorrectlyAcrossMidnight() {
        // 23:00 and 2:00 should both fall in .lateNight (the wrap-around case).
        let sessions = [
            makeSession(hour: 23, outcome: .completed),
            makeSession(hour: 2, outcome: .completed),
        ]
        let engine = PatternsEngine(sessions: sessions)
        XCTAssertEqual(engine.strongestTiming, .lateNight)
    }

    func testTimingPatternCopyIsNilWithoutBothHalves() {
        // Only completions, no early exits — "moves" half is unavailable.
        let engine = PatternsEngine(sessions: [makeSession(hour: 9, outcome: .completed)])
        XCTAssertNil(engine.timingPatternCopy)
    }

    func testTimingPatternCopyCombinesBothHalves() {
        let sessions = [
            makeSession(hour: 15, outcome: .earlyExit), // workday -> "afternoons"
            makeSession(hour: 8, outcome: .completed),  // morning -> "mornings"
        ]
        let engine = PatternsEngine(sessions: sessions)
        XCTAssertEqual(
            engine.timingPatternCopy,
            "Your attention tends to move in the afternoons. Your mornings are your strongest hours."
        )
    }

    // MARK: - Card 3: day of week

    func testMostReliableWeekdayIsNilWithNoCompletedSessions() {
        let engine = PatternsEngine(sessions: [makeSession(hour: 9, outcome: .earlyExit)])
        XCTAssertNil(engine.mostReliableWeekday)
    }

    func testMostReliableWeekdayPicksDayWithMostCompletions() {
        // Two sessions today, one three days ago — today's weekday should win
        // regardless of which actual weekday "today" is when the test runs.
        let today = Calendar.current.component(.weekday, from: Date())
        let sessions = [
            makeSession(hour: 9, outcome: .completed, daysFromNow: 0),
            makeSession(hour: 10, outcome: .completed, daysFromNow: 0),
            makeSession(hour: 9, outcome: .completed, daysFromNow: -3),
        ]
        let engine = PatternsEngine(sessions: sessions)
        XCTAssertEqual(engine.mostReliableWeekday, today)
    }

    func testWeekdayPatternCopyUsesLocaleWeekdayName() {
        let sessions = [makeSession(hour: 9, outcome: .completed)]
        let engine = PatternsEngine(sessions: sessions)
        let expectedName = Calendar.current.standaloneWeekdaySymbols[
            Calendar.current.component(.weekday, from: Date()) - 1
        ]
        XCTAssertEqual(engine.weekdayPatternCopy(), "\(expectedName)s are your most focused day.")
    }

    // MARK: - Card 2: trigger apps (#96)

    func testLedgerRanksByCountThenName() {
        let ledger = ShieldAttemptLedger(
            counts: ["t1": 5, "t2": 9, "t3": 5],
            names: ["t1": "Instagram", "t2": "TikTok", "t3": "Candy Crush"]
        )
        XCTAssertEqual(ledger.rankedTriggers.map(\.name), ["TikTok", "Candy Crush", "Instagram"])
        XCTAssertEqual(ledger.rankedTriggers.map(\.count), [9, 5, 5])
    }

    func testLedgerExcludesUnnamedTokens() {
        let ledger = ShieldAttemptLedger(
            counts: ["named": 3, "unnamed": 99],
            names: ["named": "Instagram"]
        )
        XCTAssertEqual(ledger.rankedTriggers.count, 1)
        XCTAssertEqual(ledger.rankedTriggers.first?.name, "Instagram")
    }

    func testLedgerMergesTokensSharingADisplayName() {
        // Re-selecting an app in the picker can mint a fresh token for the
        // same app — the ledger must present one entry, summed.
        let ledger = ShieldAttemptLedger(
            counts: ["old": 4, "new": 3],
            names: ["old": "Instagram", "new": "Instagram"]
        )
        XCTAssertEqual(ledger.rankedTriggers.count, 1)
        XCTAssertEqual(ledger.rankedTriggers.first?.count, 7)
    }

    func testTriggerAppsCopyIsNilBelowMinimumAttempts() {
        let engine = PatternsEngine(sessions: [])
        let quiet = ShieldAttemptLedger(
            counts: ["t1": PatternsEngine.triggerAppMinimumAttempts - 1],
            names: ["t1": "Instagram"]
        )
        XCTAssertNil(engine.triggerAppsCopy(ledger: quiet))
    }

    func testTriggerAppsCopyNamesTheTopApp() {
        let engine = PatternsEngine(sessions: [])
        let ledger = ShieldAttemptLedger(
            counts: ["t1": PatternsEngine.triggerAppMinimumAttempts, "t2": 1],
            names: ["t1": "Instagram", "t2": "TikTok"]
        )
        XCTAssertEqual(
            engine.triggerAppsCopy(ledger: ledger),
            "Instagram is where your attention goes mid-session."
        )
    }

    // MARK: - Predictive friction v1 (staged)

    /// Deterministic session builder: 2026-06-01 is a Monday, so
    /// day offsets map to fixed weekdays regardless of when tests run.
    private func makeRiskSession(dayOfJune2026: Int, hour: Int, outcome: SessionOutcome) -> FocusSession {
        var components = DateComponents()
        components.year = 2026
        components.month = 6
        components.day = dayOfJune2026
        components.hour = hour
        let started = Calendar.current.date(from: components)!
        return FocusSession(
            id: UUID(),
            startedAt: started,
            endedAt: started.addingTimeInterval(1800),
            durationSeconds: 1800,
            targetDurationSeconds: 1800,
            selectedAppNames: ["Instagram"],
            outcome: outcome
        )
    }

    private func juneDate(day: Int, hour: Int) -> Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 6
        components.day = day
        components.hour = hour
        return Calendar.current.date(from: components)!
    }

    func testBreakRiskIsNilBelowMinimumHistory() {
        let sessions = (0..<(PatternsEngine.riskMinimumSessions - 1)).map { _ in
            makeRiskSession(dayOfJune2026: 1, hour: 9, outcome: .completed)
        }
        let engine = PatternsEngine(sessions: sessions)
        XCTAssertNil(engine.breakRisk(for: juneDate(day: 8, hour: 9)))
    }

    func testBreakRiskIsNilWithThinContext() {
        // Plenty of total history, but only 2 sessions in the queried
        // context (Monday mornings) — below the context minimum.
        var sessions = (0..<12).map { _ in
            makeRiskSession(dayOfJune2026: 3, hour: 20, outcome: .completed) // Wednesday nights
        }
        sessions += (0..<2).map { _ in
            makeRiskSession(dayOfJune2026: 1, hour: 9, outcome: .earlyExit)  // Monday mornings ×2
        }
        let engine = PatternsEngine(sessions: sessions)
        XCTAssertNil(engine.breakRisk(for: juneDate(day: 8, hour: 9)))
    }

    func testBreakRiskElevatedWhereExitsDominate() {
        // Monday mornings: 5 of 6 early exits → smoothed 6/8 = 0.75.
        var sessions = (0..<5).map { _ in
            makeRiskSession(dayOfJune2026: 1, hour: 9, outcome: .earlyExit)
        }
        sessions.append(makeRiskSession(dayOfJune2026: 8, hour: 9, outcome: .completed))
        sessions += (0..<6).map { _ in
            makeRiskSession(dayOfJune2026: 3, hour: 20, outcome: .completed)
        }
        let engine = PatternsEngine(sessions: sessions)
        XCTAssertEqual(engine.breakRisk(for: juneDate(day: 15, hour: 9)), .elevated)
    }

    func testBreakRiskLowWhereCompletionsDominate() {
        // Monday mornings: 0 of 8 early exits → smoothed 1/10 = 0.1.
        var sessions = (0..<8).map { _ in
            makeRiskSession(dayOfJune2026: 1, hour: 9, outcome: .completed)
        }
        sessions += (0..<4).map { _ in
            makeRiskSession(dayOfJune2026: 3, hour: 20, outcome: .earlyExit)
        }
        let engine = PatternsEngine(sessions: sessions)
        XCTAssertEqual(engine.breakRisk(for: juneDate(day: 15, hour: 9)), .low)
    }

    func testRiskiestContextFindsTheDominantExitPocket() {
        // Wednesday late-night pocket breaks constantly; Monday mornings hold.
        var sessions = (0..<8).map { _ in
            makeRiskSession(dayOfJune2026: 1, hour: 9, outcome: .completed)   // Mondays, morning
        }
        sessions += (0..<4).map { _ in
            makeRiskSession(dayOfJune2026: 3, hour: 23, outcome: .earlyExit)  // Wednesdays, late night
        }
        let engine = PatternsEngine(sessions: sessions)
        let context = engine.riskiestContext()
        XCTAssertEqual(context?.weekday, 4)          // Wednesday
        XCTAssertEqual(context?.timing, .lateNight)
        XCTAssertEqual(context?.risk, .elevated)
    }

    // MARK: - Pre-session framing (the one line friction v1 may speak)

    func testPreSessionLineSpeaksOnlyAtElevated() {
        XCTAssertEqual(
            PatternsEngine.preSessionLine(for: .elevated),
            CopyBank.PredictiveFriction.elevatedRiskLine
        )
    }

    func testPreSessionLineStaysSilentBelowElevated() {
        XCTAssertNil(PatternsEngine.preSessionLine(for: .low))
        XCTAssertNil(PatternsEngine.preSessionLine(for: .moderate))
    }

    func testPreSessionLineStaysSilentWithoutHistory() {
        // nil risk = the engine's not-enough-history answer; the surface
        // inherits the silence.
        XCTAssertNil(PatternsEngine.preSessionLine(for: nil))
    }
}
