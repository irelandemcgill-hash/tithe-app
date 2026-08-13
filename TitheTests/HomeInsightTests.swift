import XCTest
@testable import Tithe

// MARK: - HomeInsightTests (UI spec §8.16, Slice B Task B4)
//
// The ONE Home insight — "Your attention is clearest before noon." — and the
// honesty bars that decide whether it exists at all. §8.16's own closing rule
// is the whole module: *"If Tithe does not have enough data for a meaningful
// conclusion: Do not render the insight module. No placeholder is required."*
// A behavioral conclusion is on §2.3's never-fabricate list BY NAME, so the
// mutant class these tests exist to kill is an insight claimed from thin
// data — three sessions wearing a month's pattern.
//
// The computation is pure (`LedgerNarrative.compute` — sessions in, `Insight?`
// out, no store reads), so every case here runs on plain value fixtures with
// a fixed injected `now`, the LedgerNarrativeTests idiom.
final class HomeInsightTests: XCTestCase {

    // MARK: - Date fixtures (June 2026 — mid-month, no boundary edges)

    private func date(_ year: Int, _ month: Int, _ day: Int,
                      hour: Int = 12, minute: Int = 0) -> Date {
        var comps = DateComponents()
        comps.year = year; comps.month = month; comps.day = day
        comps.hour = hour; comps.minute = minute
        return Calendar.current.date(from: comps)!
    }

    /// June 15, 2026 — the injected "now".
    private var now: Date { date(2026, 6, 15) }

    // MARK: - Fixture helpers

    private func makeSession(
        endedAt: Date,
        durationSeconds: Int,
        outcome: SessionOutcome = .completed
    ) -> FocusSession {
        FocusSession(
            id: UUID(),
            startedAt: endedAt.addingTimeInterval(-Double(durationSeconds)),
            endedAt: endedAt,
            durationSeconds: durationSeconds,
            targetDurationSeconds: durationSeconds,
            selectedAppNames: ["Instagram"],
            outcome: outcome
        )
    }

    /// A month of sessions with a controlled morning/afternoon split.
    /// Morning sessions END at 11:00 (the whole interval sits before noon);
    /// afternoon sessions END at 17:00 having STARTED at 14:00 or later (the
    /// whole interval sits after). Distinct June days, so the fixture is a
    /// real month, not one stacked afternoon.
    private func monthOfSessions(
        beforeNoonSeconds: Int, afterNoonSeconds: Int, count: Int
    ) -> [FocusSession] {
        var sessions: [FocusSession] = []
        let afternoonCount = afterNoonSeconds > 0 ? max(1, count / 3) : 0
        let morningCount = count - afternoonCount

        if morningCount > 0 {
            // The first session absorbs the division remainder, so the
            // fixture's total is EXACTLY beforeNoonSeconds.
            let base = beforeNoonSeconds / morningCount
            let remainder = beforeNoonSeconds % morningCount
            for index in 0..<morningCount {
                sessions.append(makeSession(
                    endedAt: date(2026, 6, 2 + index, hour: 11),
                    durationSeconds: base + (index == 0 ? remainder : 0)
                ))
            }
        }
        if afternoonCount > 0 {
            let base = afterNoonSeconds / afternoonCount
            let remainder = afterNoonSeconds % afternoonCount
            for index in 0..<afternoonCount {
                sessions.append(makeSession(
                    endedAt: date(2026, 6, 2 + index, hour: 17),
                    durationSeconds: base + (index == 0 ? remainder : 0)
                ))
            }
        }
        return sessions
    }

    private func insight(
        for sessions: [FocusSession],
        period: LedgerNarrative.Period = .month
    ) -> LedgerNarrative.Insight? {
        LedgerNarrative.compute(
            period: period, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        ).insight
    }

    // MARK: - (a) The meaningful-split rule (the plan's own seed test)

    /// ≥10 sessions this month AND ≥60% of reclaimed seconds before noon →
    /// the before-noon insight with the real figure. Below either bar → nil.
    func testBeforeNoonInsightRequiresAMeaningfulSplit() {
        // 12 sessions, 9h of 12h before noon (75%) — both bars cleared.
        let heavy = monthOfSessions(beforeNoonSeconds: 9 * 3600,
                                    afterNoonSeconds: 3 * 3600, count: 12)
        let rendered = insight(for: heavy)
        XCTAssertEqual(rendered?.headline,
                       "Your attention is clearest before noon.",
                       "both honesty bars cleared → the §8.16 insight, verbatim")
        XCTAssertEqual(rendered?.detail,
                       "9h reclaimed before noon this month.",
                       "the sub-line carries the COMPUTED before-noon figure — a fabricated constant dies here (§2.3)")

        // 2 sessions, 15 minutes. 100% before noon — and still no conclusion:
        // two sessions are not a pattern.
        let thin = monthOfSessions(beforeNoonSeconds: 900,
                                   afterNoonSeconds: 0, count: 2)
        XCTAssertNil(insight(for: thin),
                     "no meaningful conclusion → NO module, no placeholder (§8.16)")
    }

    /// The figure follows the data. Two different months produce two
    /// different sub-lines — the strong form of the fabricated-constant kill:
    /// no single hardcoded string can satisfy both assertions.
    func testInsightDetailCarriesTheComputedFigureNotAConstant() {
        let nineHours = monthOfSessions(beforeNoonSeconds: 9 * 3600,
                                        afterNoonSeconds: 3 * 3600, count: 12)
        XCTAssertEqual(insight(for: nineHours)?.detail,
                       "9h reclaimed before noon this month.")

        let fourteenAndAHalf = monthOfSessions(beforeNoonSeconds: 14 * 3600 + 30 * 60,
                                               afterNoonSeconds: 2 * 3600, count: 15)
        XCTAssertEqual(insight(for: fourteenAndAHalf)?.detail,
                       "14h 30m reclaimed before noon this month.",
                       "a different month prints a different figure — the sub-line is arithmetic, not copy")
    }

    // MARK: - (b) The share's denominator is the month's WHOLE focus time

    /// share = beforeNoon ÷ (beforeNoon + afterNoon) — the same seconds the
    /// hero's monthly figure counts. Named mutant: the share computed over
    /// the wrong denominator (beforeNoon ÷ afterNoon reads 5h/4h = 125% and
    /// renders; the true share is 5h/9h ≈ 56%, under the bar) dies on the
    /// first assertion.
    func testShareIsComputedOverTheMonthsWholeFocusTime() {
        let underTheBar = monthOfSessions(beforeNoonSeconds: 5 * 3600,
                                          afterNoonSeconds: 4 * 3600, count: 12)
        XCTAssertNil(insight(for: underTheBar),
                     "5h of 9h is 56% — under the 60% bar. If this rendered, the share was computed over the wrong denominator (before ÷ after = 125%), not before ÷ (before + after).")

        // Exactly at both bars: 10 sessions, 6h of 10h = 60% precisely.
        // The bars are inclusive — "at the bar" is a meaningful conclusion.
        let exactlyAtTheBar = monthOfSessions(beforeNoonSeconds: 6 * 3600,
                                              afterNoonSeconds: 4 * 3600, count: 10)
        XCTAssertEqual(insight(for: exactlyAtTheBar)?.detail,
                       "6h reclaimed before noon this month.",
                       "60% of the month's whole focus time, 10 sessions — both bars met exactly, the insight renders")
    }

    // MARK: - (c) Ten sessions is the floor

    /// Named mutant: the session floor dropped (an insight claimed from a
    /// handful of sessions) dies here — nine sessions at a 100% before-noon
    /// share is still not enough data for a behavioral conclusion (§2.3).
    func testTenSessionsIsTheFloor() {
        let nineSessions = monthOfSessions(beforeNoonSeconds: 9 * 3600,
                                           afterNoonSeconds: 0, count: 9)
        XCTAssertNil(insight(for: nineSessions),
                     "9 sessions with a perfect share → nil. If this rendered, the 10-session floor was dropped or lowered.")
        XCTAssertNil(insight(for: []),
                     "an empty history concludes nothing — absence over fabrication (§8.16/§2.3)")
    }

    // MARK: - (d) Noon is a boundary, not a bucket

    /// A session spanning noon contributes its seconds to BOTH sides,
    /// split at the boundary. Kills the whole-session classifiers in both
    /// directions: classify-by-end reads 09:00–13:00 as 0% before noon
    /// (no insight, no figure); classify-by-start reads it as 100% (a 48h
    /// figure). Only the true split prints 36h.
    func testSessionsSpanningNoonSplitAtTheBoundary() {
        // Twelve 09:00–13:00 sessions: 3h before + 1h after each → 75%.
        let spanning = (0..<12).map { index in
            makeSession(endedAt: date(2026, 6, 2 + index, hour: 13),
                        durationSeconds: 4 * 3600)
        }
        XCTAssertEqual(insight(for: spanning)?.detail,
                       "36h reclaimed before noon this month.",
                       "12 sessions × 3h before noon = 36h — the split happens at the boundary, not per whole session")

        // Ten 11:00–13:00 sessions: exactly half before noon → 50%, under
        // the bar. A whole-session classifier lands 0% or 100% and gets the
        // verdict wrong in one of these two tests.
        let halfAndHalf = (0..<10).map { index in
            makeSession(endedAt: date(2026, 6, 2 + index, hour: 13),
                        durationSeconds: 2 * 3600)
        }
        XCTAssertNil(insight(for: halfAndHalf),
                     "50% before noon is not 'clearest before noon' — under the 60% bar")
    }

    // MARK: - (e) Only this month's real sessions count

    /// The insight counts the SAME sessions the hero's monthly figure counts:
    /// this calendar month, `.completed`/`.earlyExit` only, and only under
    /// the monthly period — a weekly or quarterly window must not print a
    /// sentence that says "this month".
    func testInsightCountsOnlyThisMonthsRealSessions() {
        // 12 heavy sessions, but 3 are `.interrupted` — 9 counted → nil.
        var mostlyInterrupted = monthOfSessions(beforeNoonSeconds: 9 * 3600,
                                                afterNoonSeconds: 0, count: 9)
        for index in 0..<3 {
            mostlyInterrupted.append(makeSession(
                endedAt: date(2026, 6, 20 + index, hour: 11),
                durationSeconds: 3600, outcome: .interrupted
            ))
        }
        XCTAssertNil(insight(for: mostlyInterrupted),
                     "interrupted sessions are system artifacts, not attention directed — 9 counted sessions is under the floor")

        // A heavy MAY under a June `now` → nil. Last month's pattern is not
        // this month's sentence.
        let calendar = Calendar.current
        let lastMonth = monthOfSessions(beforeNoonSeconds: 9 * 3600,
                                        afterNoonSeconds: 3 * 3600, count: 12)
            .map { session in
                FocusSession(
                    id: session.id,
                    startedAt: calendar.date(byAdding: .month, value: -1, to: session.startedAt)!,
                    endedAt: calendar.date(byAdding: .month, value: -1, to: session.endedAt)!,
                    durationSeconds: session.durationSeconds,
                    targetDurationSeconds: session.targetDurationSeconds,
                    selectedAppNames: session.selectedAppNames,
                    outcome: session.outcome
                )
            }
        XCTAssertNil(insight(for: lastMonth),
                     "sessions outside the month window contribute nothing (§8.16: 'this month' must mean this month)")

        // The detail sentence hardcodes "this month", so the computation is
        // month-period-only — the monthlyStandard's own gate, same rationale.
        let heavy = monthOfSessions(beforeNoonSeconds: 9 * 3600,
                                    afterNoonSeconds: 3 * 3600, count: 12)
        XCTAssertNil(insight(for: heavy, period: .week),
                     "a weekly window must not print a monthly sentence")
        XCTAssertNil(insight(for: heavy, period: .quarter),
                     "a quarterly window must not print a monthly sentence")
    }

    // MARK: - (f) The mount gate: no insight on a record-less page

    /// §8.18/§8.19: `.empty` and `.unreadable` render no record modules, and
    /// the insight is a record-derived conclusion — an insight over an empty
    /// or unreadable ledger is a fabricated behavioral conclusion (§2.3).
    /// Named mutant: the insight mounted in `.empty`/`.unreadable` dies on
    /// the equality below. The gate is pinned EQUAL to `showsRecord` in both
    /// directions, so it can neither widen (mutant) nor silently narrow.
    func testInsightNeverRendersOnARecordlessState() {
        let allStates: [HomeState] = [
            .shieldFailure, .outstandingAction, .active, .startingSoon,
            .reclaimed, .transferPending, .transferSettled, .upcoming,
            .idle, .empty, .unreadable,
        ]
        for state in allStates {
            XCTAssertEqual(
                HomeView.showsInsight(for: state),
                HomeView.showsRecord(for: state),
                "\(state): the insight mounts exactly where the record does — B4 widens nothing (§8.18/§8.19)"
            )
        }
        XCTAssertFalse(HomeView.showsInsight(for: .empty),
                       "no history → no conclusion about the history")
        XCTAssertFalse(HomeView.showsInsight(for: .unreadable),
                       "an unreadable ledger supports no conclusion — absence, not confidence")
    }
}
