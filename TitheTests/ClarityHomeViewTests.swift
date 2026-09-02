import XCTest
@testable import Tithe

// MARK: - ClarityHomeViewTests
//
// Task 13 (Clarity, K.1). Covers:
//   - `ClarityHomeView.displayState` — the loading/unreadable/empty/ready
//     gate, including the honest-threshold question the plan's Screen
//     Interrogation asks explicitly: is a member with exactly one real
//     session "empty"? (No — `.ready` at `sessionCount == 1`, matching the
//     node's own "Your first session starts the record." copy, singular.)
//   - The pure chart/history/audit functions the screen renders through.
//   - The reserved-seam source-scan pin (K.1): the four protocol names in
//     `ClarityRecord.swift` exist, and are NOT referenced anywhere under
//     `Tithe/Screens/` — reserved, not silently half-wired.
final class ClarityHomeViewTests: XCTestCase {

    // MARK: - Fixtures

    private func session(
        daysAgo: Int, hour: Int = 9, durationMinutes: Int = 30,
        outcome: SessionOutcome = .completed, calendar: Calendar = .current, now: Date = Date()
    ) -> FocusSession {
        let day = calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: now))!
        let start = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day)!
        let end = start.addingTimeInterval(Double(durationMinutes) * 60)
        return FocusSession(
            id: UUID(), startedAt: start, endedAt: end,
            durationSeconds: durationMinutes * 60, targetDurationSeconds: durationMinutes * 60,
            selectedAppNames: [], outcome: outcome
        )
    }

    // MARK: - Display State

    func testLoadingGatesEverythingRegardlessOfData() {
        let state = ClarityHomeView.displayState(hasLoaded: false, isUnreadable: true, sessionCount: 5)
        XCTAssertEqual(state, .loading)
    }

    func testUnreadableOutranksEmpty() {
        // A corrupt store decodes to zero sessions — the exact ambiguity
        // LedgerView.displayState's own doc calls out. Unreadable must win.
        let state = ClarityHomeView.displayState(hasLoaded: true, isUnreadable: true, sessionCount: 0)
        XCTAssertEqual(state, .unreadable)
    }

    func testZeroSessionsIsEmpty() {
        let state = ClarityHomeView.displayState(hasLoaded: true, isUnreadable: false, sessionCount: 0)
        XCTAssertEqual(state, .empty)
    }

    /// The honest-threshold question: a single real session already "starts
    /// the record" per the node's own singular copy — NOT gated behind a
    /// week, or any invented count. This is the mutant: widening the empty
    /// guard from `sessionCount == 0` to `sessionCount <= 1` must fail this.
    func testASingleSessionIsReadyNotEmpty() {
        let state = ClarityHomeView.displayState(hasLoaded: true, isUnreadable: false, sessionCount: 1)
        XCTAssertEqual(state, .ready)
    }

    func testManySessionsIsReady() {
        let state = ClarityHomeView.displayState(hasLoaded: true, isUnreadable: false, sessionCount: 40)
        XCTAssertEqual(state, .ready)
    }

    // MARK: - Daily Bars

    func testDailyBarsReturnsSevenDaysOldestFirst() {
        let calendar = Calendar(identifier: .gregorian)
        let now = calendar.date(from: DateComponents(year: 2026, month: 8, day: 28))! // Friday
        let bars = ClarityHomeView.dailyBars(sessions: [], endingOn: now, calendar: calendar)
        XCTAssertEqual(bars.count, 7)
        // Aug 22, 2026 is a Saturday (verified via Calendar/DateComponents,
        // not assumed) through Aug 28, a Friday: Sat Sun Mon Tue Wed Thu Fri.
        XCTAssertEqual(bars.map(\.weekdayLetter), ["S", "S", "M", "T", "W", "T", "F"],
                       "Sat 22 -> Fri 28, oldest first")
    }

    func testDailyBarsSumsCompletedAndEarlyExitButNotInterrupted() {
        let calendar = Calendar(identifier: .gregorian)
        let now = calendar.date(from: DateComponents(year: 2026, month: 8, day: 28, hour: 20))!
        let sessions = [
            session(daysAgo: 0, hour: 9, durationMinutes: 30, outcome: .completed, calendar: calendar, now: now),
            session(daysAgo: 0, hour: 14, durationMinutes: 10, outcome: .earlyExit, calendar: calendar, now: now),
            session(daysAgo: 0, hour: 18, durationMinutes: 99, outcome: .interrupted, calendar: calendar, now: now),
        ]
        let bars = ClarityHomeView.dailyBars(sessions: sessions, endingOn: now, calendar: calendar)
        XCTAssertEqual(bars.last?.minutes, 40, "today's bar: 30 + 10, interrupted excluded")
    }

    func testDailyBarsExcludesSessionsOutsideTheSevenDayWindow() {
        let calendar = Calendar(identifier: .gregorian)
        let now = calendar.date(from: DateComponents(year: 2026, month: 8, day: 28, hour: 20))!
        let sessions = [session(daysAgo: 10, durationMinutes: 60, calendar: calendar, now: now)]
        let bars = ClarityHomeView.dailyBars(sessions: sessions, endingOn: now, calendar: calendar)
        XCTAssertEqual(bars.reduce(0) { $0 + $1.minutes }, 0)
    }

    // MARK: - Days With Sessions

    func testDaysWithSessionsCountsOnlyTheContainingMonth() {
        let calendar = Calendar(identifier: .gregorian)
        let now = calendar.date(from: DateComponents(year: 2026, month: 8, day: 15))!
        let inMonth = session(daysAgo: 5, calendar: calendar, now: now)
        let lastMonth = calendar.date(from: DateComponents(year: 2026, month: 7, day: 20, hour: 9))!
        let outOfMonth = FocusSession(
            id: UUID(), startedAt: lastMonth, endedAt: lastMonth.addingTimeInterval(1800),
            durationSeconds: 1800, targetDurationSeconds: 1800, selectedAppNames: [], outcome: .completed
        )
        let days = ClarityHomeView.daysWithSessions(sessions: [inMonth, outOfMonth], containing: now, calendar: calendar)
        XCTAssertEqual(days, [10], "Aug 15 minus 5 days = Aug 10; July session excluded")
    }

    // MARK: - Recent History Rows

    func testRecentHistoryRowsSortsNewestFirstAndCaps() {
        let now = Date()
        let calendar = Calendar.current
        let oldest = session(daysAgo: 5, calendar: calendar, now: now)
        let middle = session(daysAgo: 2, calendar: calendar, now: now)
        let newest = session(daysAgo: 0, calendar: calendar, now: now)
        let rows = ClarityHomeView.recentHistoryRows(sessions: [oldest, newest, middle], limit: 2)
        XCTAssertEqual(rows.map(\.id), [newest.id, middle.id])
    }

    // MARK: - Most Vulnerable Platform

    func testMostVulnerablePlatformIsHighestAverageRating() {
        let ratings = [
            "Instagram": [3, 3, 2, 3], // avg 2.75
            "Reddit": [0, 1, 0, 1],    // avg 0.5
        ]
        XCTAssertEqual(ClarityHomeView.mostVulnerablePlatform(ratings: ratings), "Instagram")
    }

    func testMostVulnerablePlatformExcludesUnansweredStatements() {
        let ratings = ["TikTok": [-1, -1, 3, -1]] // only one answered statement, value 3
        XCTAssertEqual(ClarityHomeView.mostVulnerablePlatform(ratings: ratings), "TikTok")
    }

    func testMostVulnerablePlatformIsNilWhenNothingAnswered() {
        let ratings = ["X": [-1, -1, -1, -1]]
        XCTAssertNil(ClarityHomeView.mostVulnerablePlatform(ratings: ratings))
    }

    func testMostVulnerablePlatformTieBreaksAlphabeticallyForDeterminism() {
        let ratings = ["YouTube": [2, 2], "Instagram": [2, 2]]
        XCTAssertEqual(ClarityHomeView.mostVulnerablePlatform(ratings: ratings), "YouTube",
                       "equal averages: the later-alphabetical name wins, deterministically")
    }

    // MARK: - Outcome Label

    func testOutcomeLabelsMatchTheClarityRegister() {
        XCTAssertEqual(ClarityHomeView.outcomeLabel(.completed), "Reclaimed")
        XCTAssertEqual(ClarityHomeView.outcomeLabel(.earlyExit), "Redirected")
        XCTAssertEqual(ClarityHomeView.outcomeLabel(.interrupted), "Interrupted")
    }

    // MARK: - Reserved Seam Source-Scan Pin (K.1)

    /// The four protocol names must exist in `ClarityRecord.swift` (the
    /// seam is really there) and must NOT appear anywhere under
    /// `Tithe/Screens/` (the seam is really reserved — v1 does not
    /// half-wire it into UI). Reads the working tree from `#filePath`, the
    /// same idiom `MiddleDotBanTests` uses for the same honest reason: this
    /// verifies the checkout, which is what Xcode and the ship-check gate
    /// both build from.
    func testReservedSeamProtocolsExistAndAreUnwired() throws {
        let root = try Self.repositoryRoot()
        let recordFile = root.appendingPathComponent("Tithe/Models/ClarityRecord.swift")
        let source = try String(contentsOf: recordFile, encoding: .utf8)

        let protocolNames = ["PatternObservation", "GoalLinkage", "ChangeDecision", "ActionPlan"]
        for name in protocolNames {
            XCTAssertTrue(source.contains("protocol \(name)"),
                          "ClarityRecord.swift must declare the reserved protocol \(name)")
        }

        let screensRoot = root.appendingPathComponent("Tithe/Screens")
        guard let walker = FileManager.default.enumerator(at: screensRoot, includingPropertiesForKeys: nil) else {
            XCTFail("could not enumerate Tithe/Screens")
            return
        }
        for case let url as URL in walker where url.pathExtension == "swift" {
            let screenSource = try String(contentsOf: url, encoding: .utf8)
            for name in protocolNames {
                XCTAssertFalse(screenSource.contains(name),
                               "\(name) is a RESERVED seam (K.1) — found referenced in \(url.lastPathComponent), " +
                               "which means it was wired into UI ahead of the plan's stated v1 scope")
            }
        }
    }

    // MARK: - Repository root (mirrors MiddleDotBanTests' idiom)

    private enum PinError: Error { case rootNotFound }

    private static func repositoryRoot(from filePath: String = #filePath) throws -> URL {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return directory
            }
            directory = directory.deletingLastPathComponent()
        }
        throw PinError.rootNotFound
    }
}
