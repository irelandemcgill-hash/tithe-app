import XCTest
@testable import Tithe
import SwiftUI
import UIKit

// MARK: - LedgerViewTests
//
// Tests for LedgerView grouping logic and label extensions.
// Uses fixed date fixtures to ensure deterministic ordering assertions.

final class LedgerViewTests: XCTestCase {

    // MARK: - Date Fixtures

    /// March 20, 2026 at 10:00 AM
    private let day1Morning: Date = {
        var comps = DateComponents()
        comps.year = 2026; comps.month = 3; comps.day = 20; comps.hour = 10
        return Calendar.current.date(from: comps)!
    }()

    /// March 20, 2026 at 3:00 PM (same day as morning, later time)
    private let day1Afternoon: Date = {
        var comps = DateComponents()
        comps.year = 2026; comps.month = 3; comps.day = 20; comps.hour = 15
        return Calendar.current.date(from: comps)!
    }()

    /// March 21, 2026 at 9:00 AM (newer day)
    private let day2Morning: Date = {
        var comps = DateComponents()
        comps.year = 2026; comps.month = 3; comps.day = 21; comps.hour = 9
        return Calendar.current.date(from: comps)!
    }()

    // MARK: - Helpers

    private func makeRecord(
        triggeredAt: Date,
        method: TitheMethod = .future,
        outcome: ConsequenceOutcome = .completed
    ) -> ConsequenceRecord {
        ConsequenceRecord(
            id: UUID(),
            triggeredAt: triggeredAt,
            method: method,
            amountOrGoal: 5.0,
            goalType: nil,
            outcome: outcome
        )
    }

    // MARK: - Grouping Tests

    func testGroupByDateReturnsTwoGroupsForRecordsAcrossTwoDays() {
        let records = [
            makeRecord(triggeredAt: day1Morning),
            makeRecord(triggeredAt: day1Afternoon),
            makeRecord(triggeredAt: day2Morning)
        ]

        let groups = LedgerView.groupByDate(records)

        XCTAssertEqual(groups.count, 2, "Three records across 2 days should produce 2 groups")
    }

    func testGroupByDateReturnsEmptyForEmptyInput() {
        let groups = LedgerView.groupByDate([])
        XCTAssertTrue(groups.isEmpty, "Empty input should produce empty groups")
    }

    func testGroupByDateSortsGroupsNewestDayFirst() {
        let records = [
            makeRecord(triggeredAt: day1Morning),  // older day
            makeRecord(triggeredAt: day2Morning)   // newer day
        ]

        let groups = LedgerView.groupByDate(records)

        XCTAssertEqual(groups.count, 2)
        // First group should contain the newer day (day2)
        let firstGroupRecords = groups[0].1
        XCTAssertTrue(
            Calendar.current.isDate(firstGroupRecords[0].triggeredAt, inSameDayAs: day2Morning),
            "Newest day should appear first"
        )
    }

    func testGroupByDateSortsRecordsWithinGroupNewestFirst() {
        // Both records are on the same day, afternoon is later
        let records = [
            makeRecord(triggeredAt: day1Morning),    // earlier same day
            makeRecord(triggeredAt: day1Afternoon)   // later same day
        ]

        let groups = LedgerView.groupByDate(records)

        XCTAssertEqual(groups.count, 1, "Same-day records should be in one group")
        let groupRecords = groups[0].1
        XCTAssertEqual(groupRecords.count, 2)
        // First record in group should be the afternoon one (newer)
        XCTAssertEqual(
            groupRecords[0].triggeredAt,
            day1Afternoon,
            "Newer record (afternoon) should appear first within group"
        )
    }

    // MARK: - TitheMethod.ledgerLabel

    func testTitheMethodLedgerLabels() {
        XCTAssertEqual(TitheMethod.future.ledgerLabel, "Savings")
        XCTAssertEqual(TitheMethod.cause.ledgerLabel, "Charity")
        XCTAssertEqual(TitheMethod.wellbeing.ledgerLabel, "Fitness")
    }

    // MARK: - ConsequenceOutcome.ledgerLabel
    //
    // The MONEY half of the vocabulary. Since R2 a `.wellbeing` row does not route
    // through this extension — `LedgerView.outcomeLabel` is the entry point, and the
    // tests below cover it.

    func testConsequenceOutcomeLedgerLabels() {
        XCTAssertEqual(ConsequenceOutcome.completed.ledgerLabel, "Completed")
        XCTAssertEqual(ConsequenceOutcome.owed.ledgerLabel, "Outstanding")   // design law 2026-08-28: "owed" banned
        XCTAssertEqual(ConsequenceOutcome.pending.ledgerLabel, "In progress")
        XCTAssertEqual(ConsequenceOutcome.expired.ledgerLabel, "Expired")
    }

    // MARK: - R2 — Fitness rows are Carried, never Owed-in-red

    /// Founder ruling R2 (2026-08-09). A movement obligation inside its earn-back
    /// window is not an overdue bill, and the ledger was rendering it with the money
    /// vocabulary and the destructive red together.
    ///
    /// All three outstanding-ish outcomes collapse to one word because on a fitness
    /// row they mean one thing — a gap is carrying. `.pending` comes from
    /// `chooseFitnessDebt`, which mints a `FitnessDebt`; `.expired` comes from
    /// `handleExpired`, which ALSO mints one, so "Expired" named the window's end
    /// while the obligation it created was still live.
    func testFitnessRowsUseTheCarriedVocabularyForEveryOutstandingOutcome() {
        for outcome in [ConsequenceOutcome.owed, .pending, .expired] {
            XCTAssertEqual(
                LedgerView.outcomeLabel(method: .wellbeing, outcome: outcome, isSettled: false),
                "Carried",
                "\(outcome) on a fitness row is a gap inside its window — it is not owed, not in progress, and not expired"
            )
        }
    }

    /// The ruling's hard edge, stated as an invariant over the whole input space
    /// rather than as three examples: **nothing a fitness row can be resolves to the
    /// destructive tone.** This is the assertion that fails if a future outcome case
    /// is added and falls through to the money branch.
    func testNoFitnessRowEverResolvesToTheDestructiveTone() {
        for outcome in ConsequenceOutcome.allCases {
            for isSettled in [true, false] {
                XCTAssertNotEqual(
                    LedgerView.outcomeTone(method: .wellbeing, outcome: outcome, isSettled: isSettled),
                    .owed,
                    "destructive red on a fitness row says 'overdue bill' about a commitment the earn-back window resolves (\(outcome), settled: \(isSettled))"
                )
            }
        }
    }

    /// The tone the outstanding states DO get. Without this, mapping every fitness
    /// row to `.neutral` would satisfy the invariant above and quietly delete the
    /// distinction the ruling asked for.
    func testFitnessOutstandingOutcomesResolveToTheCarriedTone() {
        for outcome in [ConsequenceOutcome.owed, .pending, .expired] {
            XCTAssertEqual(
                LedgerView.outcomeTone(method: .wellbeing, outcome: outcome, isSettled: false),
                .carried,
                "\(outcome) is a live commitment — present, in its own token, neither receded nor alarming"
            )
        }
        XCTAssertEqual(
            LedgerView.outcomeTone(method: .wellbeing, outcome: .completed, isSettled: false),
            .completed,
            "R2 is about the outstanding case; a met fitness goal keeps the completed reading"
        )
    }

    /// Control. R2 changed the FITNESS vocabulary and nothing else — a money row that
    /// owes dollars still says "Outstanding" (the label vocabulary is untouched here;
    /// the Aug 30 audit's color neutralization is pinned separately below —
    /// `.owed` keeps its CASE name as the "outstanding money obligation" role, it is
    /// only the ROLE's rendered color that stopped being destructive red).
    ///
    /// `.pending` ("In progress") is a live, in-flight money row — the audit lock's
    /// "Pending in baby blue" — so its TONE splits out of `.neutral` into its own
    /// `.pending` case (Aug 30 audit).
    func testMoneyRowsKeepTheOwedVocabularyAndTone() {
        for method in [TitheMethod.future, .cause] {
            XCTAssertEqual(LedgerView.outcomeLabel(method: method, outcome: .owed, isSettled: false), "Outstanding")
            XCTAssertEqual(LedgerView.outcomeTone(method: method, outcome: .owed, isSettled: false), .owed)
            XCTAssertEqual(LedgerView.outcomeLabel(method: method, outcome: .pending, isSettled: false), "In progress")
            XCTAssertEqual(
                LedgerView.outcomeTone(method: method, outcome: .pending, isSettled: false), .pending,
                "Aug 30 audit: 'In progress' is the watching state — it gets its own baby-blue tone, not the plain neutral"
            )
            XCTAssertEqual(LedgerView.outcomeLabel(method: method, outcome: .expired, isSettled: false), "Expired")
            XCTAssertEqual(
                LedgerView.outcomeTone(method: method, outcome: .expired, isSettled: false), .neutral,
                "expired is a closed window, not a watching state — it stays on the plain neutral/cream tone"
            )
        }
    }

    // MARK: - OutcomeTone.color — status neutralization (Aug 30 audit)
    //
    // Audit lock (2026-08-30): "status colors neutralized — Pending in baby blue,
    // everything else cream (no green-success/amber)". The tests above pin the
    // ROLE (the case name) each outcome resolves to; these pin the underlying
    // COLOR each role renders, because a role rename alone cannot catch a color
    // regression inside an unchanged case (e.g. `.owed`, which keeps its name and
    // silently changes what it renders).
    //
    // `TitheColors.*` are computed vars that build a fresh `Color(UIColor{…})` on
    // every access (see the `OutcomeTone` doc comment in LedgerView.swift), so two
    // reads of the same token are not `==` — resolved RGBA (the `BrandFontTests`
    // idiom) is the only reliable comparison.

    private func resolved(_ color: Color, _ style: UIUserInterfaceStyle) -> String {
        let ui = UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        func c(_ v: CGFloat) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
        return String(format: "#%02X%02X%02X @%.2f", c(r), c(g), c(b), min(max(a, 0), 1))
    }

    /// tone -> (light, dark) resolved RGBA. `.pending` is the one role that keeps a
    /// color identity (skye, the audit's "baby blue") — every other role renders on
    /// the cream/ink-faint ladder, which is `TitheColors.settled` / `.carried` /
    /// `.secondaryText` — never `.success` (green/skye accent) and never
    /// `.destructive` (rouge).
    private var toneColorPins: [(LedgerView.OutcomeTone, Color, String, String)] {
        [
            (.pending,   TitheColors.skye,          "#A8C8E6 @1.00", "#A8C8E6 @1.00"),
            (.settled,   TitheColors.settled,       "#8C7E68 @1.00", "#D8D0C4 @0.55"),
            (.carried,   TitheColors.carried,       "#786A54 @1.00", "#D8D0C4 @0.75"),
            (.completed, TitheColors.secondaryText, "#4A4744 @1.00", "#8E8B87 @1.00"),
            (.neutral,   TitheColors.secondaryText, "#4A4744 @1.00", "#8E8B87 @1.00"),
            (.owed,      TitheColors.secondaryText, "#4A4744 @1.00", "#8E8B87 @1.00"),
        ]
    }

    func testOutcomeToneColorsAreNeutralizedPerTheAug30Audit() {
        for (tone, expected, light, dark) in toneColorPins {
            XCTAssertEqual(resolved(tone.color, .light), light, "\(tone) light")
            XCTAssertEqual(resolved(tone.color, .dark), dark, "\(tone) dark")
            // `expected` documents which named token backs each role, resolved the
            // same way, so the pin fails at the SOURCE token if `OutcomeTone.color`
            // and this table's literal hexes ever drift apart independently.
            XCTAssertEqual(resolved(tone.color, .light), resolved(expected, .light), "\(tone) light matches its named token")
            XCTAssertEqual(resolved(tone.color, .dark), resolved(expected, .dark), "\(tone) dark matches its named token")
        }
    }

    /// The audit's hard edge, named directly: NOTHING in `OutcomeTone` may resolve
    /// to `.destructive` (rouge) — not even `.owed`, which is the row this ruling
    /// exists for.
    func testNoOutcomeToneEverResolvesToDestructive() {
        for tone: LedgerView.OutcomeTone in [.settled, .carried, .completed, .neutral, .owed, .pending] {
            for style: UIUserInterfaceStyle in [.light, .dark] {
                XCTAssertNotEqual(
                    resolved(tone.color, style), resolved(TitheColors.destructive, style),
                    "\(tone) must not render the destructive rouge (\(style))"
                )
            }
        }
    }

    /// The cream-ladder roles (everything except the deliberately-still-colored
    /// `.pending`) must not route through `.success` — the green/skye "celebration"
    /// role the audit banned. `.pending` is excluded: it is intentionally
    /// `TitheColors.skye` (the audit's "baby blue"), which happens to equal
    /// `.success`'s DARK-mode value by coincidence (`.success` composites skye in
    /// dark, skyeDeep in light) — that overlap is not a route through the success
    /// semantic, so it is not what this pin is guarding against.
    func testCreamLadderTonesNeverResolveToSuccess() {
        for tone: LedgerView.OutcomeTone in [.settled, .carried, .completed, .neutral, .owed] {
            for style: UIUserInterfaceStyle in [.light, .dark] {
                XCTAssertNotEqual(
                    resolved(tone.color, style), resolved(TitheColors.success, style),
                    "\(tone) must not render the success role (\(style))"
                )
            }
        }
    }

    /// Settlement still wins over everything, for every method — the locked lowercase
    /// `settled` copy and the receding token are untouched by R2.
    func testSettlementStillWinsOverTheMethodVocabulary() {
        for method in TitheMethod.allCases {
            XCTAssertEqual(LedgerView.outcomeLabel(method: method, outcome: .completed, isSettled: true), "settled")
            XCTAssertEqual(LedgerView.outcomeTone(method: method, outcome: .completed, isSettled: true), .settled)
        }
    }

    // MARK: - Fitness Goal Row Text

    func testGoalDescriptionNamesEachGoalTypeWithItsOwnUnit() {
        XCTAssertEqual(LedgerView.goalDescription(for: .steps, amount: 8000), "8,000 steps")
        XCTAssertEqual(LedgerView.goalDescription(for: .activeCalories, amount: 500), "500 cal")
        XCTAssertEqual(LedgerView.goalDescription(for: .exerciseMinutes, amount: 30), "30 min")
        XCTAssertEqual(LedgerView.goalDescription(for: .specificWorkout, amount: 2), "2 workouts")
        XCTAssertEqual(LedgerView.goalDescription(for: nil, amount: 5), "5 goal")
    }

    /// Every unit groups its digits, so four-figure goals cannot render
    /// "1200 min" in a list beside "1,200 steps".
    func testGoalDescriptionGroupsDigitsForEveryGoalType() {
        let allTypes: [FitnessGoalType?] = [.steps, .activeCalories, .exerciseMinutes,
                                            .specificWorkout, nil]
        for goalType in allTypes {
            let text = LedgerView.goalDescription(for: goalType, amount: 1200)
            XCTAssertTrue(text.hasPrefix(1200.formatted()),
                          "\(String(describing: goalType)) rendered ungrouped: \(text)")
        }
    }
}

// MARK: - LedgerNarrativeTests
//
// LedgerNarrative.compute is a pure function — every input including `now`
// is injected — so these tests run over plain value fixtures with fixed
// dates. No ModelContainer is needed; the SwiftData path is a thin fetch
// wrapper over the same pure core.

final class LedgerNarrativeTests: XCTestCase {

    // MARK: - Date Fixtures (June 2026 — Q2, mid-month, no boundary edges)

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) -> Date {
        var comps = DateComponents()
        comps.year = year; comps.month = month; comps.day = day; comps.hour = hour
        return Calendar.current.date(from: comps)!
    }

    /// June 15, 2026 — the injected "now" for month-period tests.
    private var now: Date { date(2026, 6, 15) }

    // MARK: - Fixture Helpers

    private func makeSession(
        endedAt: Date,
        durationSeconds: Int,
        outcome: SessionOutcome = .completed,
        fitnessStart: Double? = nil,
        fitnessUnlock: Double? = nil
    ) -> FocusSession {
        FocusSession(
            id: UUID(),
            startedAt: endedAt.addingTimeInterval(-Double(durationSeconds)),
            endedAt: endedAt,
            durationSeconds: durationSeconds,
            targetDurationSeconds: durationSeconds,
            selectedAppNames: ["Instagram"],
            outcome: outcome,
            fitnessAtRedirectStart: fitnessStart,
            fitnessAtUnlock: fitnessUnlock
        )
    }

    /// `goalType` defaults to `.steps` for wellbeing records (the onboarding
    /// default) and nil otherwise; pass it explicitly to exercise the other
    /// fitness metrics, including an unstamped wellbeing record.
    private func makeRecord(
        triggeredAt: Date,
        method: TitheMethod,
        amount: Double,
        outcome: ConsequenceOutcome = .completed,
        goalType: FitnessGoalType? = nil
    ) -> ConsequenceRecord {
        ConsequenceRecord(
            id: UUID(),
            triggeredAt: triggeredAt,
            method: method,
            amountOrGoal: amount,
            goalType: goalType ?? (method == .wellbeing ? .steps : nil),
            outcome: outcome
        )
    }

    private let knownCharity = Charity(
        name: "Doctors Without Borders",
        category: "Healthcare",
        everyOrgSlug: "doctors-without-borders"
    )

    // MARK: - Period Windowing

    func testComputeExcludesSessionsAndRecordsOutsidePeriodWindow() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 3600),
            makeSession(endedAt: date(2026, 5, 20), durationSeconds: 7200),  // prior month
        ]
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 5), method: .future, amount: 5),
            makeRecord(triggeredAt: date(2026, 5, 5), method: .future, amount: 9),  // prior month
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: records,
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.periodLabel, "This month")
        XCTAssertEqual(narrative.focusHours, 1.0, accuracy: 0.001)
        XCTAssertEqual(narrative.redirectCount, 1)
        XCTAssertEqual(narrative.totalAmountRedirected, 5)
    }

    // MARK: - Focus Hours

    func testFocusHoursCountsCompletedAndEarlyExitOnly() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 3600, outcome: .completed),
            makeSession(endedAt: date(2026, 6, 11), durationSeconds: 1800, outcome: .earlyExit),
            makeSession(endedAt: date(2026, 6, 12), durationSeconds: 3600, outcome: .interrupted),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.focusHours, 1.5, accuracy: 0.001)
    }

    // MARK: - Redirected Money Counting Rule

    func testRedirectedMoneyCountsOnlyCompletedOutcomes() {
        // Rule: only .completed executes. .owed / .pending / .expired are
        // not money that moved. Fitness completions count as redirects but
        // never as dollars (amountOrGoal is a goal value, not money).
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 1), method: .future, amount: 5, outcome: .completed),
            makeRecord(triggeredAt: date(2026, 6, 2), method: .future, amount: 10, outcome: .owed),
            makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 5, outcome: .pending),
            makeRecord(triggeredAt: date(2026, 6, 4), method: .cause, amount: 5, outcome: .expired),
            makeRecord(triggeredAt: date(2026, 6, 5), method: .wellbeing, amount: 5000, outcome: .completed),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.redirectCount, 2)
        XCTAssertEqual(narrative.totalAmountRedirected, 5)
    }

    // MARK: - Charity Impact Line

    func testCharityLineWithKnownSlugNamesCategory() {
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 5),
            makeRecord(triggeredAt: date(2026, 6, 9), method: .cause, amount: 5),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: knownCharity, now: now
        )

        XCTAssertEqual(
            narrative.charityImpactLine,
            "You redirected 2 sessions to Doctors Without Borders this month. That is $10 toward healthcare."
        )
    }

    func testCharityLineWithUnknownSlugUsesGenericEnding() {
        let localCharity = Charity(name: "River Fund", category: "Local", everyOrgSlug: "river-fund")
        let records = [makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 5)]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: localCharity, now: now
        )

        XCTAssertEqual(
            narrative.charityImpactLine,
            "You redirected 1 session to River Fund this month. That is $5 toward work that matters."
        )
    }

    func testCharityLineNilWithoutCharityRedirectsOrSelectedCharity() {
        let savingsOnly = [makeRecord(triggeredAt: date(2026, 6, 3), method: .future, amount: 5)]
        let charityRecords = [makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 5)]

        let noCharityRedirects = LedgerNarrative.compute(
            period: .month, sessions: [], records: savingsOnly,
            selectedCharity: knownCharity, now: now
        )
        let noSelectedCharity = LedgerNarrative.compute(
            period: .month, sessions: [], records: charityRecords,
            selectedCharity: nil, now: now
        )

        XCTAssertNil(noCharityRedirects.charityImpactLine)
        XCTAssertNil(noSelectedCharity.charityImpactLine)
    }

    // MARK: - Fitness Impact Line

    func testFitnessLineWithPreviousPeriodBaselineComputesPercent() {
        let sessions = [
            // Current month: delta 750
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 1000, fitnessUnlock: 1750),
            // Previous month baseline: delta 500
            makeSession(endedAt: date(2026, 5, 10), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 2000, fitnessUnlock: 2500),
        ]
        // The record is what names the unit — "steps" is read off its goal type,
        // not assumed from the number.
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 10), method: .wellbeing, amount: 8000,
                       goalType: .steps),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: records,
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(
            narrative.fitnessImpactLine,
            "Your redirects added 750 steps this month. That is 50% more than last month."
        )
    }

    func testFitnessLineWithoutBaselineOmitsComparisonSentence() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 1000, fitnessUnlock: 1750),
        ]
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 10), method: .wellbeing, amount: 8000,
                       goalType: .steps),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: records,
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.fitnessImpactLine, "Your redirects added 750 steps this month.")
        XCTAssertFalse(narrative.fitnessImpactLine?.contains("more than") ?? true)
    }

    // MARK: - Fitness Metric Noun (spec §3 Family 3)

    /// A member whose goal is logged workouts must not be told "steps". The noun
    /// is read off the period's newest wellbeing record, and matches the noun
    /// every other fitness surface uses for the same goal type.
    func testFitnessLineNamesWorkoutsForASpecificWorkoutGoal() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 0, fitnessUnlock: 3),
        ]
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 10), method: .wellbeing, amount: 3,
                       goalType: .specificWorkout),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: records,
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.fitnessImpactLine,
                       "Your redirects added 3 workouts this month.")
    }

    func testFitnessLineNamesEachConfiguredMetric() {
        let cases: [(FitnessGoalType, String)] = [
            (.steps, "Your redirects added 750 steps this month."),
            (.activeCalories, "Your redirects added 750 calories this month."),
            (.exerciseMinutes, "Your redirects added 750 active minutes this month."),
            (.specificWorkout, "Your redirects added 750 workouts this month."),
        ]
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 1000, fitnessUnlock: 1750),
        ]

        for (goalType, expected) in cases {
            let narrative = LedgerNarrative.compute(
                period: .month,
                sessions: sessions,
                records: [makeRecord(triggeredAt: date(2026, 6, 10), method: .wellbeing,
                                     amount: 8000, goalType: goalType)],
                selectedCharity: nil, now: now
            )
            XCTAssertEqual(narrative.fitnessImpactLine, expected,
                           "\(goalType) must be named with its own unit")
        }
    }

    /// When no wellbeing record in the period carries a goal type, the delta's
    /// unit is unknown. The sentence must not print a guessed unit as fact.
    func testFitnessLineUsesUnitNeutralPhraseWhenGoalTypeIsUnknown() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 1000, fitnessUnlock: 1750),
        ]
        // A wellbeing redirect that ran with no configured goal — the only writer
        // that produces a nil goal type (ConsequenceService, `fitnessGoal?.primary.type`).
        let unstamped = ConsequenceRecord(
            id: UUID(),
            triggeredAt: date(2026, 6, 10),
            method: .wellbeing,
            amountOrGoal: 0,
            goalType: nil,
            outcome: .completed
        )

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [unstamped],
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.fitnessImpactLine,
                       "Your redirects added 750 toward your fitness goal this month.")
        XCTAssertFalse(narrative.fitnessImpactLine?.contains("steps") ?? true,
                       "an unknown unit must never be printed as steps")
    }

    func testFitnessLineNilWithoutPositiveDeltas() {
        let sessions = [
            // Missing unlock stamp — window expired unmet, no delta.
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 1000, fitnessUnlock: nil),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertNil(narrative.fitnessImpactLine)
    }

    // MARK: - Savings Projection Line

    func testSavingsProjectionMultipliesQuarterTotalByFour() {
        // now = June 15 → Q2 (April–June). The April record sits outside
        // the displayed month but inside the quarter that sets the pace.
        let records = [
            makeRecord(triggeredAt: date(2026, 4, 10), method: .future, amount: 5),
            makeRecord(triggeredAt: date(2026, 6, 1), method: .future, amount: 5),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(
            narrative.savingsProjectionLine,
            "At this pace, your attention redirects $40 to savings this year."
        )
    }

    func testSavingsProjectionContainsNoAdviceLanguage() {
        let records = [makeRecord(triggeredAt: date(2026, 6, 1), method: .future, amount: 5)]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: nil, now: now
        )

        let line = narrative.savingsProjectionLine?.lowercased() ?? ""
        XCTAssertFalse(line.isEmpty)
        for banned in ["return", "invest", "grow", "earn"] {
            XCTAssertFalse(line.contains(banned), "Savings copy must not contain \"\(banned)\"")
        }
    }

    func testSavingsProjectionNilWithoutSavingsRedirectsInPeriod() {
        let records = [makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 5)]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: knownCharity, now: now
        )

        XCTAssertNil(narrative.savingsProjectionLine)
    }

    // MARK: - Empty State

    func testEmptyInputsProduceZerosAndNilLines() {
        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.periodLabel, "This month")
        XCTAssertEqual(narrative.focusHours, 0)
        XCTAssertEqual(narrative.redirectCount, 0)
        XCTAssertEqual(narrative.totalAmountRedirected, 0)
        XCTAssertNil(narrative.charityImpactLine)
        XCTAssertNil(narrative.fitnessImpactLine)
        XCTAssertNil(narrative.savingsProjectionLine)
    }

    // MARK: - Brand Rules

    func testNoProducedLineContainsAnEmDash() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 3600),
            makeSession(endedAt: date(2026, 6, 11), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 1000, fitnessUnlock: 1750),
            makeSession(endedAt: date(2026, 5, 10), durationSeconds: 1800, outcome: .earlyExit,
                        fitnessStart: 2000, fitnessUnlock: 2500),
        ]
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 1), method: .future, amount: 5),
            makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 5),
            makeRecord(triggeredAt: date(2026, 6, 5), method: .wellbeing, amount: 5000),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: records,
            selectedCharity: knownCharity, now: now
        )
        let recap = LedgerNarrative.weeklyRecap(
            sessions: sessions, records: records, now: date(2026, 6, 10)
        )

        let allLines = [
            narrative.periodLabel,
            narrative.charityImpactLine,
            narrative.fitnessImpactLine,
            narrative.savingsProjectionLine,
            recap,
        ].compactMap { $0 }

        XCTAssertFalse(allLines.isEmpty)
        for line in allLines {
            XCTAssertFalse(line.contains("\u{2014}"), "Em dash found in: \(line)")
            XCTAssertFalse(line.contains("!"), "Exclamation found in: \(line)")
        }
    }

    // MARK: - Weekly Recap

    func testWeeklyRecapReadsAsWitnessParagraph() {
        // Sessions and records on the same day as `now` are always inside
        // the surrounding week regardless of the locale's first weekday.
        let recapNow = date(2026, 6, 10)
        let sessions = [
            makeSession(endedAt: recapNow, durationSeconds: 3600, outcome: .completed),
            makeSession(endedAt: recapNow, durationSeconds: 1800, outcome: .earlyExit),
        ]
        // "Happened" counts triggered records regardless of outcome — a
        // pending redirect still happened; only the money numbers hold the
        // stricter executed rule.
        let records = [
            makeRecord(triggeredAt: recapNow, method: .future, amount: 5, outcome: .completed),
            makeRecord(triggeredAt: recapNow, method: .cause, amount: 5, outcome: .pending),
        ]

        let recap = LedgerNarrative.weeklyRecap(sessions: sessions, records: records, now: recapNow)

        XCTAssertEqual(
            recap,
            "You focused for 1h 30m across 2 sessions this week. 2 redirects happened. They went to savings and charity. Next week is unwritten."
        )
    }

    func testWeeklyRecapNilWhenNothingHappened() {
        XCTAssertNil(LedgerNarrative.weeklyRecap(sessions: [], records: [], now: now))
    }

    // MARK: - Three-Peer Order (founder ruling, build-23 walk 2026-08-03)

    /// Future, then Fitness, then Philanthropy — the one order a member meets the
    /// three paths in, everywhere. Asserted on the rendered sentence, not on the
    /// array that builds it, because the sentence is what the member reads.
    func testWeeklyRecapNamesMethodsInFounderFixedOrder() {
        let recapNow = date(2026, 6, 10)
        let sessions = [makeSession(endedAt: recapNow, durationSeconds: 3600)]
        // Deliberately supplied charity-first so a passing assertion cannot come
        // from the input order leaking through.
        let records = [
            makeRecord(triggeredAt: recapNow, method: .cause, amount: 5),
            makeRecord(triggeredAt: recapNow, method: .wellbeing, amount: 8000),
            makeRecord(triggeredAt: recapNow, method: .future, amount: 5),
        ]

        let recap = LedgerNarrative.weeklyRecap(sessions: sessions, records: records, now: recapNow)

        XCTAssertEqual(
            recap,
            "You focused for 1h across 1 session this week. 3 redirects happened. They went to savings, fitness, and charity. Next week is unwritten."
        )
    }

    /// The two-method join must follow the same order — "savings and fitness",
    /// never "fitness and savings".
    func testWeeklyRecapTwoMethodJoinFollowsTheSameOrder() {
        let recapNow = date(2026, 6, 10)
        let sessions = [makeSession(endedAt: recapNow, durationSeconds: 3600)]
        let records = [
            makeRecord(triggeredAt: recapNow, method: .wellbeing, amount: 8000),
            makeRecord(triggeredAt: recapNow, method: .future, amount: 5),
        ]

        let recap = LedgerNarrative.weeklyRecap(sessions: sessions, records: records, now: recapNow)

        XCTAssertTrue(recap?.contains("They went to savings and fitness.") ?? false,
                      "expected savings before fitness, got: \(recap ?? "nil")")
    }

    // MARK: - Unified Reclaimed Line (spec §4.5, founder ruling R4)
    //
    // The hero card this feeds has shipped a fabricated number twice: a
    // hardcoded "42", then a LIFETIME focus total printed under the label "this
    // month" and claimed a second time as "+N vs last month". These tests exist
    // to make each of those specific lies fail, not to cover the type.

    /// The lifetime figures include records the DISPLAYED WINDOW excludes.
    /// Swapping `reclaimedTotals`' inputs to the windowed collections — the
    /// mutation that produced the shipped defect — must fail here.
    func testReclaimedIsLifetimeWhileTheMoneyFigureStaysWindowed() {
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 5), method: .future, amount: 25),
            makeRecord(triggeredAt: date(2026, 1, 5), method: .future, amount: 200),  // far outside
            makeRecord(triggeredAt: date(2026, 3, 5), method: .cause, amount: 90),    // far outside
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.totalAmountRedirected, 25, "the windowed figure is June only")
        XCTAssertEqual(narrative.reclaimed.dollarsToFuture, 225, "lifetime future = 25 + 200")
        XCTAssertEqual(narrative.reclaimed.dollarsToCauses, 90, "lifetime causes ignores the window")
    }

    /// The lifetime focus figure and the monthly anchor are DIFFERENT numbers
    /// computed over different windows. The shipped card read one and labelled
    /// it the other.
    func testReclaimedFocusSecondsAreLifetimeAndFocusHoursAreMonthly() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 3_600),
            makeSession(endedAt: date(2026, 2, 10), durationSeconds: 27_000),  // far outside
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.focusHours, 1.0, accuracy: 0.001, "monthly anchor")
        // Asserted against the exact integer, NOT `Int(focusHours * 3600)` —
        // that expression is the lossy round trip the hero used to render, so
        // reproducing it here would let the test pass against both the bug and
        // the fix.
        XCTAssertEqual(narrative.focusSeconds, 3_600, "monthly anchor, exact")
        XCTAssertEqual(narrative.reclaimed.focusSeconds, 30_600, "lifetime, both sessions")
        XCTAssertNotEqual(narrative.focusSeconds, narrative.reclaimed.focusSeconds)
    }

    /// The hero renders `focusSeconds` through `formatDuration`. Routing that
    /// through `focusHours` costs a second on most whole-minute totals —
    /// `Double(3900)/3600 * 3600` truncates to 3,899 — so a member who held
    /// exactly 65 minutes read "1h 4m". 3,900 / 7,380 / 15,600 all round-trip
    /// short; roughly one whole-minute total in twenty does.
    func testWholeMinuteFocusTotalsSurviveTheModelWithoutLosingASecond() {
        for (seconds, expected) in [(3_900, "1h 5m"), (7_380, "2h 3m"), (15_600, "4h 20m")] {
            let narrative = LedgerNarrative.compute(
                period: .month,
                sessions: [makeSession(endedAt: date(2026, 6, 10), durationSeconds: seconds)],
                records: [], selectedCharity: nil, now: now
            )

            XCTAssertEqual(narrative.focusSeconds, seconds,
                           "the exact figure compute summed must survive to the view")
            XCTAssertEqual(
                Int(narrative.focusHours * 3600), seconds - 1,
                "precondition: the hours round trip really does land a second short here"
            )
            // Asserted through the VIEW's accessor, not the formatter. The
            // defect is which field the hero reads, so routing it back through
            // `focusHours` has to fail right here. (The seam moved with the
            // dashboard's retirement — Slice B Task B3: the Home metric card's
            // anchor is `HomeView.metricAnchorText`, same body, same pin.)
            XCTAssertEqual(HomeView.metricAnchorText(narrative), expected,
                           "the hero rendered a minute short of the figure it was given")
        }
    }

    /// MANDATORY mutant: a `.wellbeing` record stores a fitness GOAL in
    /// `amountOrGoal`. If the method filter on either dollar figure is dropped,
    /// an 8,000-step goal is rendered as $8,000. This is the "$10,000 unsettled"
    /// defect one layer up, and it must never pass.
    func testAWellbeingRecordNeverMovesADollarFigure() {
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 5), method: .wellbeing, amount: 8_000, goalType: .steps),
            makeRecord(triggeredAt: date(2026, 4, 5), method: .wellbeing, amount: 10_000, goalType: .steps),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.reclaimed.dollarsToFuture, 0,
                       "a step goal is not money to the member's future")
        XCTAssertEqual(narrative.reclaimed.dollarsToCauses, 0,
                       "a step goal is not money to a cause")
        XCTAssertEqual(narrative.reclaimed.movement,
                       [LedgerNarrative.Reclaimed.Movement(goalType: .steps, amount: 18_000)])

        for segment in narrative.reclaimed.segments {
            XCTAssertFalse(segment.contains("$"),
                           "a fitness-only history rendered a dollar sign: \(segment)")
        }
    }

    /// Movement is never combined into one figure. 8,000 steps plus 30 minutes
    /// is 8,030 of nothing, so each metric keeps its own line and its own unit.
    func testMovementKeepsEachMetricInItsOwnUnitAndNeverSumsAcrossThem() {
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 5), method: .wellbeing, amount: 8_000, goalType: .steps),
            makeRecord(triggeredAt: date(2026, 6, 6), method: .wellbeing, amount: 30, goalType: .exerciseMinutes),
            makeRecord(triggeredAt: date(2026, 5, 6), method: .wellbeing, amount: 30, goalType: .exerciseMinutes),
        ]

        let reclaimed = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: nil, now: now
        ).reclaimed

        XCTAssertEqual(reclaimed.movement, [
            .init(goalType: .steps, amount: 8_000),
            .init(goalType: .exerciseMinutes, amount: 60),
        ])
        XCTAssertEqual(reclaimed.segments, ["8,000 steps", "60 min"])
        XCTAssertFalse(reclaimed.segments.contains("8,060"),
                       "steps and minutes were summed into a unit that does not exist")
    }

    /// Only money that MOVED counts, matching the windowed rule above.
    func testReclaimedCountsOnlyExecutedRecords() {
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 1), method: .future, amount: 25, outcome: .completed),
            makeRecord(triggeredAt: date(2026, 6, 2), method: .future, amount: 999, outcome: .owed),
            makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 999, outcome: .pending),
            makeRecord(triggeredAt: date(2026, 6, 4), method: .cause, amount: 999, outcome: .expired),
            makeRecord(triggeredAt: date(2026, 6, 5), method: .wellbeing, amount: 999,
                       outcome: .owed, goalType: .steps),
        ]

        let reclaimed = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: nil, now: now
        ).reclaimed

        XCTAssertEqual(reclaimed.dollarsToFuture, 25)
        XCTAssertEqual(reclaimed.dollarsToCauses, 0)
        XCTAssertTrue(reclaimed.movement.isEmpty)
    }

    /// Founder-fixed three-peer order (R3), with the focus figure last per
    /// §4.5's own enumeration. Inputs are supplied in the WRONG order so a pass
    /// cannot come from input order leaking through.
    func testReclaimedSegmentsHoldTheFutureFitnessPhilanthropyOrder() {
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 3), method: .cause, amount: 90),
            makeRecord(triggeredAt: date(2026, 6, 4), method: .wellbeing, amount: 8_000, goalType: .steps),
            makeRecord(triggeredAt: date(2026, 6, 5), method: .future, amount: 225),
        ]
        let sessions = [makeSession(endedAt: date(2026, 6, 10), durationSeconds: 5_400)]

        let reclaimed = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: records,
            selectedCharity: nil, now: now
        ).reclaimed

        XCTAssertEqual(reclaimed.segments,
                       ["$225 to your future", "8,000 steps", "$90 to causes", "1h 30m held"])
    }

    /// A member on the savings path has not given $0 to causes; they have not
    /// chosen causes. Zero segments are omitted rather than invented.
    func testReclaimedOmitsCurrenciesTheMemberNeverUsed() {
        let records = [makeRecord(triggeredAt: date(2026, 6, 5), method: .future, amount: 25)]

        let reclaimed = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: nil, now: now
        ).reclaimed

        XCTAssertEqual(reclaimed.segments, ["$25 to your future"])
        XCTAssertFalse(reclaimed.isEmpty)
    }

    func testReclaimedIsEmptyWithNoHistoryAtAll() {
        let reclaimed = LedgerNarrative.compute(
            period: .month, sessions: [], records: [],
            selectedCharity: nil, now: now
        ).reclaimed

        XCTAssertTrue(reclaimed.isEmpty)
        XCTAssertTrue(reclaimed.segments.isEmpty)
    }

    // MARK: - Focus Delta (the chip)
    //
    // R4: a delta chip ONLY when two real windows both exist. The retired chip
    // showed a lifetime total as a month-over-month gain against a month that
    // was never measured.

    func testDeltaIsNilWhenThePreviousWindowHasNoSessions() {
        let sessions = [makeSession(endedAt: date(2026, 6, 10), durationSeconds: 3_600)]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertNil(narrative.focusSecondsDelta, "a first month has nothing to compare against")
        XCTAssertNil(narrative.focusDeltaLine, "no comparison, no chip")
    }

    func testDeltaIsNilWhenTheCurrentWindowHasNoSessions() {
        let sessions = [makeSession(endedAt: date(2026, 5, 10), durationSeconds: 3_600)]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertNil(narrative.focusSecondsDelta)
        XCTAssertNil(narrative.focusDeltaLine)
    }

    /// A window whose only sessions were `.interrupted` contributes no focus
    /// time. Comparing against that zero would present the current figure as
    /// growth — the exact shape of the retired chip.
    func testDeltaIsNilWhenThePreviousWindowHoldsOnlyInterruptedSessions() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 3_600, outcome: .completed),
            makeSession(endedAt: date(2026, 5, 10), durationSeconds: 3_600, outcome: .interrupted),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertNil(narrative.focusSecondsDelta)
        XCTAssertNil(narrative.focusDeltaLine)
    }

    func testDeltaStatesTheDifferenceWhenBothWindowsAreReal() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 9_000),  // 2h 30m
            makeSession(endedAt: date(2026, 5, 10), durationSeconds: 3_600),  // 1h
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.focusSecondsDelta, 5_400)
        XCTAssertEqual(narrative.focusDeltaLine, "+1h 30m from May",
                       "UI spec §8.11: the upward form is signed and reads 'from [Month]'")
    }

    /// A quieter month is stated, not softened and not hidden. §4.6 forbids
    /// judging the member; it does not license only reporting good news.
    func testDeltaStatesALossPlainly() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 3_600),
            makeSession(endedAt: date(2026, 5, 10), durationSeconds: 9_000),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.focusSecondsDelta, -5_400)
        XCTAssertEqual(narrative.focusDeltaLine, "1h 30m less than May",
                       "§8.11 spells the downward form out and never signs it — a bare '-1h 30m' reads as a deficit, and there is no red downward state")
    }

    /// "+0m from May" is a comparison that says nothing.
    func testDeltaUnderAMinuteReadsAsSame() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 3_630),
            makeSession(endedAt: date(2026, 5, 10), durationSeconds: 3_600),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.focusDeltaLine, "Same as May")
    }

    /// The delta follows the displayed period, never a hardcoded "month".
    func testDeltaNamesThePreviousWindowOfTheDisplayedPeriod() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 9_000),
            makeSession(endedAt: date(2026, 3, 10), durationSeconds: 3_600),  // Q1
        ]

        let narrative = LedgerNarrative.compute(
            period: .quarter, sessions: sessions, records: [],
            selectedCharity: nil, now: now
        )

        XCTAssertEqual(narrative.focusDeltaLine, "+1h 30m from Q1",
                       "the spec's examples are monthly; a quarter has no month name, so the parallel is the name a quarter does have")
    }

    /// NEW COVERAGE (§8.11 moved the chip from a relative word to a NAME).
    ///
    /// The name has to come from the window the delta was computed over. Deriving
    /// it from `now` instead passes every month-of-June fixture above and then
    /// prints "from January" in January — the same class of defect as the lifetime
    /// total once printed under a monthly label.
    ///
    /// December 2025 is the fixture on purpose: it is the one previous month that
    /// a naive "current month minus one" cannot produce, so an implementation that
    /// subtracts instead of reading the window goes red here and nowhere else.
    func testDeltaNamesTheMonthItComparedAgainstAcrossAYearBoundary() {
        let sessions = [
            makeSession(endedAt: date(2026, 1, 10), durationSeconds: 9_000),
            makeSession(endedAt: date(2025, 12, 10), durationSeconds: 3_600),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: date(2026, 1, 15)
        )

        XCTAssertEqual(narrative.focusDeltaLine, "+1h 30m from December")
    }

    /// The month is read, not hardcoded: the same shape of comparison in a
    /// different month names a different month. Without this, a constant "May"
    /// satisfies every monthly assertion in this file.
    func testDeltaMonthNameTracksTheFixture() {
        let sessions = [
            makeSession(endedAt: date(2026, 9, 10), durationSeconds: 9_000),
            makeSession(endedAt: date(2026, 8, 10), durationSeconds: 3_600),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, now: date(2026, 9, 15)
        )

        XCTAssertEqual(narrative.focusDeltaLine, "+1h 30m from August")
    }

    /// Weeks have no name, in this product or in English, so `.week` keeps the
    /// relative word. Pinned so the gap is a recorded decision rather than an
    /// oversight someone later "fixes" by inventing "the week of August 3".
    func testWeeklyDeltaKeepsTheRelativeWordBecauseAWeekHasNoName() {
        // Exactly seven days apart, so the two sessions land in adjacent week
        // windows whatever `firstWeekday` the running calendar uses.
        let sessions = [
            makeSession(endedAt: date(2026, 6, 16), durationSeconds: 9_000),
            makeSession(endedAt: date(2026, 6, 9), durationSeconds: 3_600),
        ]

        let narrative = LedgerNarrative.compute(
            period: .week, sessions: sessions, records: [],
            selectedCharity: nil, now: date(2026, 6, 16)
        )

        XCTAssertEqual(narrative.focusDeltaLine, "+1h 30m from last week")
    }

    // MARK: - Movement Phrase (task #36c — one unit switch, two call sites)

    func testMovementPhraseAndLedgerRowsNameTheSameUnitsIdentically() {
        for goalType in FitnessGoalType.allCases.map({ Optional($0) }) + [nil] {
            XCTAssertEqual(
                LedgerNarrative.movementPhrase(goalType: goalType, amount: 1_200),
                LedgerView.goalDescription(for: goalType, amount: 1_200),
                "the ledger row and the reclaimed line disagree about \(String(describing: goalType))"
            )
        }
    }

    // MARK: - Monthly Standard (UI spec §8.13, founder ruling R7)
    //
    // NEW COVERAGE. The module this computes for is the one the app once
    // FABRICATED: a Home progress bar against a "60-hour standard" that no
    // setting, no onboarding step, and no member ever chose, deleted in the
    // reclaimed-hero rebuild. Everything below exists to keep the rebuilt
    // version honest, and the first test is the one that matters — a mutant
    // that returns a module for a nil standard is that bug reborn.

    /// THE MUTATION GUARD. §8.13: *"Do not render a monthly standard unless
    /// the product actually stores a real member-defined standard."* Nil in,
    /// nil out, with a month full of real focus time to make the temptation
    /// concrete — a mutant that substitutes any figure (a policy floor, a
    /// rounded average of the member's own hours, the comp's 60) puts a bar on
    /// Home that nobody set, and fails here.
    func testMonthlyStandardIsNilWhenTheMemberHasNotSetOne() {
        let sessions = [makeSession(endedAt: date(2026, 6, 10), durationSeconds: 152_280)]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, monthlyStandardHours: nil, now: now
        )

        XCTAssertNil(narrative.monthlyStandard,
                     "no member-set standard means no module — absence over false completeness (§2.3)")
        XCTAssertEqual(narrative.focusSeconds, 152_280,
                       "the hero figure is unaffected: the standard's absence hides the module, not the month")
    }

    /// The parameter DEFAULTS to nil, so a call site that forgets to inject the
    /// member's standard gets the module's absence rather than a stand-in.
    /// Absence is the safe failure here; a fabricated bar is the unsafe one.
    func testMonthlyStandardDefaultsToAbsentWhenNotInjectedAtAll() {
        let narrative = LedgerNarrative.compute(
            period: .month,
            sessions: [makeSession(endedAt: date(2026, 6, 10), durationSeconds: 36_000)],
            records: [], selectedCharity: nil, now: now
        )

        XCTAssertNil(narrative.monthlyStandard)
    }

    /// §8.13's own worked example, on a member who has held 42h 18m against a
    /// 60-hour bar: the figure line, the progress, and the remainder.
    func testMonthlyStandardRendersTheSpecWorkedExample() {
        let sessions = [makeSession(endedAt: date(2026, 6, 10), durationSeconds: 152_280)] // 42h 18m

        let standard = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, monthlyStandardHours: 60, now: now
        ).monthlyStandard

        XCTAssertEqual(standard?.figureLine, "42 / 60 hours")
        XCTAssertEqual(standard?.remainderLine, "18h remaining")
        XCTAssertEqual(standard?.reclaimedHours, 42)
        XCTAssertEqual(standard?.standardHours, 60)
        XCTAssertEqual(standard?.progress ?? 0, 0.705, accuracy: 0.001)
        XCTAssertEqual(standard?.isMet, false)
    }

    /// Reclaimed hours TRUNCATE, in both figures, and the remainder is the
    /// difference of the two rendered numbers — so a member who subtracts them
    /// gets what the app printed.
    ///
    /// 59h 59m is the pin that matters: rounding up would read "60 / 60 hours"
    /// and "Standard met" for a member one minute short, which credits time
    /// they have not held. §2.3 in the direction that actually costs something.
    func testMonthlyStandardTruncatesRatherThanRoundingUp() {
        let sessions = [makeSession(endedAt: date(2026, 6, 10), durationSeconds: 215_940)] // 59h 59m

        let standard = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, monthlyStandardHours: 60, now: now
        ).monthlyStandard

        XCTAssertEqual(standard?.figureLine, "59 / 60 hours")
        XCTAssertEqual(standard?.remainderLine, "1h remaining",
                       "one minute short is one hour short on a whole-hour dial, never 'met'")
        XCTAssertEqual(standard?.isMet, false)
    }

    /// Exactly at the bar. Stated, not celebrated (§2.2 — the app notices, it
    /// does not cheer), and never "0h remaining", which is a remainder line
    /// that says nothing.
    func testMonthlyStandardExactlyMet() {
        let sessions = [makeSession(endedAt: date(2026, 6, 10), durationSeconds: 216_000)] // 60h

        let standard = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, monthlyStandardHours: 60, now: now
        ).monthlyStandard

        XCTAssertEqual(standard?.figureLine, "60 / 60 hours")
        XCTAssertEqual(standard?.remainderLine, "Standard met")
        XCTAssertEqual(standard?.progress ?? 0, 1.0, accuracy: 0.0001)
        XCTAssertEqual(standard?.displayProgress ?? 0, 1.0, accuracy: 0.0001)
        XCTAssertEqual(standard?.isMet, true)
    }

    /// Past the bar. The over case must be REPRESENTABLE — a member who beat
    /// their own standard sees the truth of it — so `progress` is uncapped and
    /// only `displayProgress` clamps, because a bar cannot draw past its end.
    /// Collapsing the two would delete the excess before any surface could say
    /// it, and the module would go quiet exactly when the month was biggest.
    func testMonthlyStandardOverIsRepresentableAndAcknowledgedNotCheered() {
        let sessions = [makeSession(endedAt: date(2026, 6, 10), durationSeconds: 241_200)] // 67h

        let standard = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, monthlyStandardHours: 60, now: now
        ).monthlyStandard

        XCTAssertEqual(standard?.figureLine, "67 / 60 hours")
        XCTAssertEqual(standard?.remainderLine, "7h past your standard")
        XCTAssertEqual(standard?.progress ?? 0, 1.1166, accuracy: 0.001,
                       "the true fraction survives; only the drawing clamps")
        XCTAssertEqual(standard?.displayProgress ?? 0, 1.0, accuracy: 0.0001)
        XCTAssertEqual(standard?.isMet, true)
    }

    /// A monthly bar held against a week's or a quarter's focus is a false
    /// comparison — the same defect class as the lifetime total once printed
    /// under a monthly label. The module belongs to the month or to nothing.
    func testMonthlyStandardIsNilForEveryPeriodExceptMonth() {
        let sessions = [makeSession(endedAt: date(2026, 6, 15, hour: 10), durationSeconds: 36_000)]

        for period in [LedgerNarrative.Period.week, .quarter] {
            let narrative = LedgerNarrative.compute(
                period: period, sessions: sessions, records: [],
                selectedCharity: nil, monthlyStandardHours: 60, now: now
            )
            XCTAssertNil(narrative.monthlyStandard,
                         "a monthly standard must not be measured against \(period)")
        }

        XCTAssertNotNil(
            LedgerNarrative.compute(
                period: .month, sessions: sessions, records: [],
                selectedCharity: nil, monthlyStandardHours: 60, now: now
            ).monthlyStandard,
            "control: the month case still renders"
        )
    }

    /// The module reads the SAME canonical monthly figure as the hero (R7), so
    /// the two can never disagree about how long the member held this month.
    func testMonthlyStandardReadsTheSameMonthlyFigureAsTheHero() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 3), durationSeconds: 9_000, outcome: .completed),
            makeSession(endedAt: date(2026, 6, 9), durationSeconds: 5_400, outcome: .earlyExit),
            makeSession(endedAt: date(2026, 6, 12), durationSeconds: 7_200, outcome: .interrupted),
            makeSession(endedAt: date(2026, 5, 12), durationSeconds: 36_000, outcome: .completed),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: [],
            selectedCharity: nil, monthlyStandardHours: 60, now: now
        )

        XCTAssertEqual(narrative.monthlyStandard?.reclaimedHours,
                       narrative.focusSeconds / 3_600,
                       "the module and the hero must count the same seconds")
        XCTAssertEqual(narrative.monthlyStandard?.figureLine, "4 / 60 hours")
    }

    /// The floor is one hour, so "0 / 1 hour" is a state a member can reach.
    /// A hardcoded plural would ship the app's one ungrammatical figure line.
    func testMonthlyStandardUsesTheSingularHourNounAtTheFloor() {
        let standard = LedgerNarrative.MonthlyStandard.make(standardHours: 1, focusSeconds: 0)

        XCTAssertEqual(standard?.figureLine, "0 / 1 hour")
        XCTAssertEqual(standard?.remainderLine, "1h remaining")
    }

    /// A zero or negative standard can never reach the surface: the store
    /// clamps it to the floor, and the constructor refuses it outright. Both
    /// belts matter — at zero the progress fraction is undefined and every
    /// member is permanently at 100% of a bar nobody set.
    func testMonthlyStandardRefusesAZeroOrNegativeBar() {
        XCTAssertNil(LedgerNarrative.MonthlyStandard.make(standardHours: 0, focusSeconds: 36_000))
        XCTAssertNil(LedgerNarrative.MonthlyStandard.make(standardHours: -60, focusSeconds: 36_000))
        XCTAssertNil(LedgerNarrative.MonthlyStandard.make(standardHours: 0.4, focusSeconds: 36_000),
                     "a bar that ROUNDS to zero is a zero bar — guarding the raw Double misses it")
    }

    /// The other end of the belt. `make` is documented as the guard that holds
    /// if a future caller bypasses the store's clamp, so an out-of-band bar
    /// must render against `MonthlyStandardPolicy`'s cap, never the raw
    /// figure: without the clamp, 10,000 in reads "10 / 10000 hours" and a
    /// remainder no member can move — the cap's own rationale, one layer up.
    /// Mutation: remove the band clamp in `make` and this fails on the raw
    /// 10,000 in all four assertions.
    func testMonthlyStandardClampsAnOutOfBandBarToThePolicyCap() {
        let standard = LedgerNarrative.MonthlyStandard.make(
            standardHours: 10_000, focusSeconds: 36_000 // 10h held
        )

        XCTAssertEqual(standard?.standardHours, 300,
                       "10,000 in renders against the 300-hour cap, not 10,000")
        XCTAssertEqual(standard?.figureLine, "10 / 300 hours")
        XCTAssertEqual(standard?.remainderLine, "290h remaining")
        XCTAssertEqual(standard?.progress ?? 0, 36_000 / (300.0 * 3_600), accuracy: 0.0001,
                       "the fraction divides by the clamped bar, not the raw one")
    }

    /// Register sweep across all three remainder forms plus the figure line.
    /// A standard is the member's OWN bar, so the app has no standing to grade
    /// it: §3's avoid-list rules out failure, winning, losing, streaks,
    /// discipline scores and guilt, and §2.2 rules out the cheering that a
    /// goal-progress module normally reaches for.
    func testMonthlyStandardCopyCarriesNoJudgementCelebrationOrStreakVocabulary() {
        let lines = [36_000, 216_000, 241_200].compactMap {
            LedgerNarrative.MonthlyStandard.make(standardHours: 60, focusSeconds: $0)
        }.flatMap { [$0.figureLine, $0.remainderLine] }
            + [CopyBank.MonthlyStandard.rowLabel,
               CopyBank.MonthlyStandard.rowValueUnset,
               CopyBank.MonthlyStandard.editorTitle,
               CopyBank.MonthlyStandard.editorBody,
               CopyBank.MonthlyStandard.editorRemove,
               CopyBank.MonthlyStandard.removeConfirmTitle,
               CopyBank.MonthlyStandard.removeConfirmBody]

        XCTAssertEqual(lines.count, 13)
        for line in lines {
            XCTAssertFalse(line.contains("\u{2014}"), "Em dash found in: \(line)")
            XCTAssertFalse(line.contains("!"), "Exclamation found in: \(line)")
            XCTAssertFalse(line.contains("\u{00B7}"), "Middle dot found in: \(line)")
            for banned in ["streak", "discipline", "failed", "failure", "missed", "behind",
                           "on track", "goal", "keep it up", "congrat", "great", "nice",
                           "you only", "should"] {
                XCTAssertFalse(line.localizedCaseInsensitiveContains(banned),
                               "avoid-list vocabulary '\(banned)' found in: \(line)")
            }
        }
    }

    // MARK: - Brand Rules (reclaimed surface)

    func testReclaimedAndDeltaCopyCarryNoCelebrationOrPunctuationViolations() {
        let sessions = [
            makeSession(endedAt: date(2026, 6, 10), durationSeconds: 9_000),
            makeSession(endedAt: date(2026, 5, 10), durationSeconds: 3_600),
        ]
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 3), method: .future, amount: 225),
            makeRecord(triggeredAt: date(2026, 6, 4), method: .cause, amount: 90),
            makeRecord(triggeredAt: date(2026, 6, 5), method: .wellbeing, amount: 8_000, goalType: .steps),
        ]

        let narrative = LedgerNarrative.compute(
            period: .month, sessions: sessions, records: records,
            selectedCharity: nil, now: now
        )
        let lines = narrative.reclaimed.segments + [narrative.focusDeltaLine].compactMap { $0 }
            + [CopyBank.Reclaimed.allTimeKicker, CopyBank.Reclaimed.emptyLine]

        XCTAssertFalse(lines.isEmpty)
        for line in lines {
            XCTAssertFalse(line.contains("\u{2014}"), "Em dash found in: \(line)")
            XCTAssertFalse(line.contains("!"), "Exclamation found in: \(line)")
            // UI spec §8.2 / §21, hard rule: no middle-dot anywhere in Tithe UI.
            XCTAssertFalse(line.contains("\u{00B7}"), "Middle dot found in: \(line)")
            for banned in ["Great", "Nice", "Amazing", "Congrat", "Keep it up", "streak"] {
                XCTAssertFalse(line.localizedCaseInsensitiveContains(banned),
                               "celebration vocabulary '\(banned)' found in: \(line)")
            }
        }
    }

    /// NEW COVERAGE (§8.2 hard rule).
    ///
    /// The reclaimed block used to join its segments with " · ". The join is a
    /// single constant, so restoring the middle dot is a one-character edit that
    /// no rendering test in the suite would notice — which is exactly the shape of
    /// defect a pin exists for. Asserted on the JOINED string rather than on the
    /// constant alone: the segments are what reaches the member, and a segment
    /// that grew its own separator would pass a constant-only check.
    func testReclaimedSegmentsStackRatherThanJoinOnAMiddleDot() {
        let records = [
            makeRecord(triggeredAt: date(2026, 6, 3), method: .future, amount: 225),
            makeRecord(triggeredAt: date(2026, 6, 4), method: .cause, amount: 90),
        ]

        let reclaimed = LedgerNarrative.compute(
            period: .month, sessions: [], records: records,
            selectedCharity: nil, now: now
        ).reclaimed

        let rendered = reclaimed.segments.joined(separator: LedgerNarrative.Copy.reclaimedSeparator)

        XCTAssertEqual(rendered, "$225 to your future\n$90 to causes")
        XCTAssertFalse(rendered.contains("\u{00B7}"))
    }
}

// MARK: - DashboardLedgerOrderTests (task #36b)
//
// `impactLines` was hoisted static for exactly this: the order is founder
// ruling R3, reordering it is a one-line edit, and no rendering test in the
// suite would notice. Precedent: `LedgerView.goalDescription`, `groupByDate`.
// (Moved from `DashboardView.ledgerImpactLines` to `LedgerNarrative` at the
// dashboard's retirement — Slice B Task B3; the seam and its pins survive
// the surface that first rendered it.)

final class DashboardLedgerOrderTests: XCTestCase {

    /// Built directly rather than through `compute`, so the assertion is about
    /// the ORDER the view assembles and nothing else.
    private func narrative(
        savings: String?, fitness: String?, charity: String?
    ) -> LedgerNarrative {
        LedgerNarrative(
            periodLabel: "This month",
            focusHours: 1,
            focusSeconds: 3_600,
            redirectCount: 3,
            totalAmountRedirected: 30,
            charityImpactLine: charity,
            fitnessImpactLine: fitness,
            savingsProjectionLine: savings,
            reclaimed: LedgerNarrative.Reclaimed(
                dollarsToFuture: 0, dollarsToCauses: 0, movement: [], focusSeconds: 0
            ),
            focusSecondsDelta: nil,
            focusDeltaLine: nil,
            // No member-set standard: this fixture is about impact-line ORDER,
            // and the §8.13 module is absent for a member who never set a bar.
            monthlyStandard: nil,
            // No insight either — one focus hour is under every §8.16 bar,
            // and this fixture asserts order, not conclusions.
            insight: nil
        )
    }

    func testImpactLinesHoldTheFutureFitnessPhilanthropyOrder() {
        let lines = LedgerNarrative.impactLines(
            from: narrative(savings: "SAVINGS", fitness: "FITNESS", charity: "CHARITY")
        )

        XCTAssertEqual(lines, ["SAVINGS", "FITNESS", "CHARITY"],
                       "founder ruling R3: Future, then Fitness, then Philanthropy, on every surface")
    }

    /// Order survives a missing middle — Fitness dropping out must not promote
    /// Philanthropy above Future.
    func testImpactLinesKeepTheOrderWhenOneLineIsAbsent() {
        let lines = LedgerNarrative.impactLines(
            from: narrative(savings: "SAVINGS", fitness: nil, charity: "CHARITY")
        )

        XCTAssertEqual(lines, ["SAVINGS", "CHARITY"])
    }

    func testImpactLinesAreEmptyWithoutANarrative() {
        XCTAssertEqual(LedgerNarrative.impactLines(from: nil), [])
    }
}

// MARK: - LedgerDisplayStateTests (task #36d)
//
// A corrupt store decodes to zero records. A two-state screen therefore tells a
// member "your tithes will appear here" while real obligations sit on disk.
// "Can't read" and "empty" are different facts.

final class LedgerDisplayStateTests: XCTestCase {

    func testUnreadableOutranksEmpty() {
        XCTAssertEqual(
            LedgerView.displayState(isUnreadable: true, recordCount: 0),
            .unreadable,
            "a corrupt ledger decodes to zero records; rendering the empty state tells the member they owe nothing"
        )
    }

    func testUnreadableOutranksRecordsToo() {
        XCTAssertEqual(LedgerView.displayState(isUnreadable: true, recordCount: 4), .unreadable)
    }

    func testEmptyOnlyWhenTheStoreIsReadableAndActuallyEmpty() {
        XCTAssertEqual(LedgerView.displayState(isUnreadable: false, recordCount: 0), .empty)
    }

    func testRecordsWhenReadableAndPopulated() {
        XCTAssertEqual(LedgerView.displayState(isUnreadable: false, recordCount: 1), .records)
    }

    /// Both surfaces read one constant, so they cannot drift into saying
    /// different things about the same condition (spec §7).
    func testTheTwoStatesAreDistinctSentences() {
        XCTAssertNotEqual(CopyBank.Ledger.empty, CopyBank.Ledger.unreadable)
    }
}
