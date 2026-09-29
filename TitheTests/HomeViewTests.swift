import XCTest
@testable import Tithe

private func obligationFixtureRecord() -> ConsequenceRecord {
    ConsequenceRecord(id: UUID(), triggeredAt: Date(timeIntervalSince1970: 1_800_000_000),
                      method: .future, amountOrGoal: 25, goalType: nil, outcome: .owed)
}

// MARK: - HomeViewTests — the B3 wiring's pure seams (Slice B Task B3)
//
// HomeView's body is SwiftUI and review-only per the house convention; what
// IS assertable is every pure function the body renders through, and those
// carry the task's three mandatory mutants:
//
//   (a) the view renders a state the resolver didn't answer — `heroKind(for:)`
//       is the 1:1 state→component mapping; one arm answering a different
//       component dies on the table below.
//   (b) an obligation input fabricated from any live signal —
//       `makeInputs` is the ONE place live state becomes `HomeInputs`, and
//       the grid below holds the three transfer fields to the gate's
//       constants across every combination of the OTHER live signals, so a
//       mutant that wires any real bool into a transfer field has a row
//       where that bool is true.
//   (c) the standard module rendered with a nil standard through the full
//       wiring — `metricModel(from:)` passes `monthlyStandard` through
//       untouched, and the composed pin below runs narrative → metric model →
//       `HomeMetricCard.standardDisplay` end to end.
final class HomeViewTests: XCTestCase {

    // MARK: Fixtures

    private let calendar = Calendar.current

    /// Tuesday 2026-06-09, 09:00 local — a fixed, weekday-known anchor.
    /// (09:00, not earlier: tomorrow-morning fixtures must land INSIDE the
    /// 24-hour relevance window — Wednesday 08:00 is 23h from here.)
    private var tuesdayMorning: Date {
        calendar.date(from: DateComponents(year: 2026, month: 6, day: 9, hour: 9))!
    }

    private func time(_ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2000, month: 1, day: 1,
                                           hour: hour, minute: minute))!
    }

    private func slot(
        dayOfWeek: Int,
        start: Date,
        end: Date,
        enabled: Bool = true,
        appCount: Int? = nil,
        method: String? = nil,
        amount: Double = 0
    ) -> HomeScheduleSlot {
        HomeScheduleSlot(
            dayOfWeek: dayOfWeek, startTime: start, endTime: end,
            isEnabled: enabled, appCount: appCount,
            redirectMethod: method, redirectAmount: amount
        )
    }

    private func session(endedAt: Date, seconds: Int) -> FocusSession {
        FocusSession(
            id: UUID(),
            startedAt: endedAt.addingTimeInterval(-Double(seconds)),
            endedAt: endedAt,
            durationSeconds: seconds,
            targetDurationSeconds: seconds,
            selectedAppNames: ["Instagram"],
            outcome: .completed
        )
    }

    // MARK: - (a) The 1:1 state → hero mapping

    /// Every resolver answer maps to exactly its own hero kind. Named mutant:
    /// one arm of `heroKind(for:)` hardcoded to a different component (e.g.
    /// `.shieldFailure → .idle`) — its row dies here. The reverse direction
    /// (two states sharing a kind) dies on the uniqueness assertion.
    func testHeroKindMapsEveryResolverStateOneToOne() {
        let rows: [(HomeState, HomeHeroKind, String)] = [
            (.shieldFailure, .repair, "§8.21 rank 1 → the Repair hero (§8.22)"),
            (.outstandingAction, .outstanding, "§8.8 → the outstanding-obligation hero"),
            (.active, .active, "§8.5 → the active-session hero"),
            (.startingSoon, .startingSoon, "§8.4 imminence → the countdown hero"),
            (.reclaimed, .reclaimed, "§8.21 rank 5 → the just-reclaimed hero"),
            (.transferPending, .pending, "§8.9 → the Status hero"),
            (.transferSettled, .settled, "§8.10 → the receding settled hero"),
            (.upcoming, .upcoming, "§8.4 → default entry + Act III context"),
            (.idle, .idle, "§8.3 → the default entry"),
            (.empty, .empty, "§8.18 → the empty hero"),
            (.unreadable, .unreadable, "§8.19 → the unreadable hero"),
        ]
        for (state, expected, why) in rows {
            XCTAssertEqual(HomeView.heroKind(for: state), expected,
                           "Home rendered a component the resolver did not answer: \(why)")
        }
        let kinds = rows.map { HomeView.heroKind(for: $0.0) }
        XCTAssertEqual(Set(kinds).count, rows.count,
                       "two resolver states collapsed onto one hero — the mapping must stay 1:1")
    }

    /// §8.18/§8.19: empty and unreadable are the only states with no record
    /// section; every operational state keeps it (§8.19's inline-trouble
    /// rule). Named mutant: `showsRecord` answering true for `.unreadable`
    /// (the record impersonating a legitimate ledger) dies here.
    func testRecordSectionIsAbsentExactlyForEmptyAndUnreadable() {
        let hidden: [HomeState] = [.empty, .unreadable]
        let shown: [HomeState] = [.shieldFailure, .outstandingAction, .active,
                                  .startingSoon, .reclaimed, .transferPending,
                                  .transferSettled, .upcoming, .idle]
        for state in hidden {
            XCTAssertFalse(HomeView.showsRecord(for: state),
                           "\(state): no record modules — one line, one action, nothing zero-filled (§8.18/§8.19)")
        }
        for state in shown {
            XCTAssertTrue(HomeView.showsRecord(for: state),
                          "\(state): operational states keep the record (§8.19: the trouble shows inline, the page does not vanish)")
        }
    }

    /// §8.18: the one-line count under the empty hero renders for `.empty`
    /// and NO other state. Named mutant: the `showsEmptyCountLine` arm
    /// widened to `.idle` (a count line fabricated for an account with
    /// history) dies on the idle row here.
    func testEmptyCountLineRendersExactlyForEmpty() {
        let all: [HomeState] = [.shieldFailure, .outstandingAction, .active,
                                .startingSoon, .reclaimed, .transferPending,
                                .transferSettled, .upcoming, .idle,
                                .empty, .unreadable]
        for state in all {
            XCTAssertEqual(HomeView.showsEmptyCountLine(for: state), state == .empty,
                           "\(state): the empty count line belongs to .empty alone — one line, one action (§8.18)")
        }
    }

    /// §8.4: the Act III contextual upcoming card renders for `.active` and
    /// `.upcoming` — the two states with a next window worth contextualizing
    /// — and no other. Named mutants: `.startingSoon` added (its imminence
    /// already owns the hero; a duplicate context card below it dies on that
    /// row), or `.upcoming` dropped (the default entry loses its §8.4
    /// context) — each dies here.
    func testUpcomingContextRendersExactlyForActiveAndUpcoming() {
        let all: [HomeState] = [.shieldFailure, .outstandingAction, .active,
                                .startingSoon, .reclaimed, .transferPending,
                                .transferSettled, .upcoming, .idle,
                                .empty, .unreadable]
        let shown: [HomeState] = [.active, .upcoming]
        for state in all {
            XCTAssertEqual(HomeView.showsUpcomingContext(for: state), shown.contains(state),
                           "\(state): the upcoming context card is the .active/.upcoming gate and nothing wider (§8.4)")
        }
    }

    // MARK: - (b) Engine-gated inputs come from the gate and NOWHERE else

    /// Slice 5 rewires B1's ruling: `makeInputs` carries the obligation
    /// surface through VERBATIM (default `.none`), and no other live signal
    /// (shield, phase, debt, unreadable, history) may fabricate a transfer
    /// state. The grid varies every other signal; a mutant wiring any of
    /// them into the obligation field hits a row where it is true and dies.
    func testObligationInputIsAPurePassthroughAcrossEveryLiveSignal() {
        let upcoming = HomeUpcomingSession(
            start: tuesdayMorning.addingTimeInterval(30 * 60),
            end: tuesdayMorning.addingTimeInterval(3 * 3_600),
            appCount: 14, stake: "$25"
        )
        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 10_000, completedProgress: 7_000,
            startDate: tuesdayMorning.addingTimeInterval(-3_600), weeklyBreakCount: 1
        )
        let phases: [SessionPhase] = [.idle, .active(scheduledEnd: tuesdayMorning),
                                      .completed, .earlyExitPending]
        for authorized in [true, false] {
            for phase in phases {
                for hasUpcoming in [true, false] {
                    for hasDebt in [true, false] {
                        for unreadable in [true, false] {
                            for emptyHistory in [true, false] {
                                let inputs = HomeView.makeInputs(
                                    isShieldAuthorized: authorized,
                                    phase: phase,
                                    upcoming: hasUpcoming ? upcoming : nil,
                                    debt: hasDebt ? debt : nil,
                                    ledgerUnreadable: unreadable,
                                    reclaimedIsEmpty: emptyHistory,
                                    now: tuesdayMorning
                                )
                                XCTAssertEqual(inputs.obligation, .none,
                                               "the transfer input is the obligation surface passed through — no live signal may fabricate one")
                            }
                        }
                    }
                }
            }
        }
        // And through this layer: with every operational signal at rest and
        // no obligation, Home is the default entry — and a passed surface
        // arrives verbatim.
        let atRest = HomeView.makeInputs(
            isShieldAuthorized: true, phase: .idle, upcoming: nil, debt: nil,
            ledgerUnreadable: false, reclaimedIsEmpty: false, now: tuesdayMorning
        )
        XCTAssertEqual(HomeStateResolver.resolve(atRest), .idle,
                       "no obligation, everything at rest → default entry")
        let surfaced = HomeView.makeInputs(
            isShieldAuthorized: true, phase: .idle, upcoming: nil, debt: nil,
            ledgerUnreadable: false, reclaimedIsEmpty: false,
            obligation: .outstanding(obligationFixtureRecord(), othersCount: 0),
            now: tuesdayMorning
        )
        XCTAssertEqual(HomeStateResolver.resolve(surfaced), .outstandingAction,
                       "the surface passes through and drives §8.8")
    }

    /// The rest of the source map, held to its documented sources: the state
    /// answered for each live condition is the one §8.21 assigns it.
    func testInputSourceMapDrivesTheDocumentedStates() {
        func state(
            authorized: Bool = true, phase: SessionPhase = .idle,
            upcoming: HomeUpcomingSession? = nil, debt: FitnessDebt? = nil,
            unreadable: Bool = false, empty: Bool = false
        ) -> HomeState {
            HomeStateResolver.resolve(HomeView.makeInputs(
                isShieldAuthorized: authorized, phase: phase, upcoming: upcoming,
                debt: debt, ledgerUnreadable: unreadable, reclaimedIsEmpty: empty,
                now: tuesdayMorning
            ))
        }
        XCTAssertEqual(state(authorized: false), .shieldFailure,
                       "shieldFailure ← !isAuthorized")
        XCTAssertEqual(state(phase: .active(scheduledEnd: tuesdayMorning)), .active,
                       "sessionActive ← phase.isRunningFocusSession")
        XCTAssertEqual(state(phase: .fitnessConsequenceActive(scheduledEnd: tuesdayMorning)), .idle,
                       "a fitness consequence is NOT a running focus session (audit P0-3) — isActive would say active here")
        XCTAssertEqual(state(phase: .completed), .reclaimed,
                       "justReclaimed ← phase == .completed")
        let imminent = HomeUpcomingSession(
            start: tuesdayMorning.addingTimeInterval(10 * 60),
            end: tuesdayMorning.addingTimeInterval(3 * 3_600), appCount: nil, stake: nil)
        XCTAssertEqual(state(upcoming: imminent), .startingSoon,
                       "startingSoonMinutes ← minutesToImminent(upcoming)")
        let later = HomeUpcomingSession(
            start: tuesdayMorning.addingTimeInterval(5 * 3_600),
            end: tuesdayMorning.addingTimeInterval(8 * 3_600), appCount: nil, stake: nil)
        XCTAssertEqual(state(upcoming: later), .upcoming,
                       "a non-imminent upcoming session is context, not a countdown")
        XCTAssertEqual(state(unreadable: true), .unreadable, "ledgerUnreadable ← store.isUnreadable")
        XCTAssertEqual(state(empty: true), .empty, "noHistory ← reclaimed.isEmpty")
        // Standing is a SECTION, not a page state (§8.7).
        let debt = FitnessDebt(goalType: .steps, originalGoal: 10_000,
                               completedProgress: 7_000,
                               startDate: tuesdayMorning.addingTimeInterval(-3_600),
                               weeklyBreakCount: 1)
        XCTAssertEqual(state(debt: debt), .idle, "a carried debt never displaces the page state")
        let inputs = HomeView.makeInputs(
            isShieldAuthorized: true, phase: .idle, upcoming: nil, debt: debt,
            ledgerUnreadable: false, reclaimedIsEmpty: false, now: tuesdayMorning)
        XCTAssertEqual(inputs.fitnessStanding, .carried, "an open window carries")
        // CORRECTED 2026-08-31 (Tabs & Surfaces Task 1): this used to assert
        // `.none` here — "a closed window is no standing, the card must not
        // outlive the obligation." That was the pre-Task-1 design, where
        // `expireStaleFitnessDebtIfNeeded` deleted the debt at `endDate`. Task
        // 1 stops that deletion on purpose: the debt now stays `.carried`
        // past its 2-day earn-back window, all the way to the Day-10
        // escalation (`FitnessDebt.alertThresholdDays`), where it becomes
        // `.alert` instead of disappearing. A debt past `endDate` but before
        // day 10 is still a standing.
        let pastEndDateBeforeDayTen = HomeView.makeInputs(
            isShieldAuthorized: true, phase: .idle, upcoming: nil, debt: debt,
            ledgerUnreadable: false, reclaimedIsEmpty: false,
            now: debt.endDate.addingTimeInterval(60))
        XCTAssertEqual(pastEndDateBeforeDayTen.fitnessStanding, .carried,
                       "the 2-day window closing no longer clears the standing — it carries until Day 10")
        let pastDayTen = HomeView.makeInputs(
            isShieldAuthorized: true, phase: .idle, upcoming: nil, debt: debt,
            ledgerUnreadable: false, reclaimedIsEmpty: false,
            now: debt.startDate.addingTimeInterval(Double(FitnessDebt.alertThresholdDays) * 86_400 + 60))
        XCTAssertEqual(pastDayTen.fitnessStanding, .alert,
                       "past the Day-10 threshold, the standing escalates rather than vanishing")
    }

    /// Review Minor 4c: the boundary above only checks `.alert` at
    /// `alertThresholdDays + 60s`; nothing at the Home layer pinned the
    /// day-6 `.carried` side of the same boundary. Dates built with
    /// `Calendar.current.date(byAdding:)`, matching the calendar-day
    /// arithmetic `isPastAlertThreshold` itself uses (not a fixed-interval
    /// subtraction, which the review flagged as DST-sensitive elsewhere).
    func testFitnessStandingIsCarriedAtDaySixAndAlertAtDaySeven() {
        let start = tuesdayMorning
        let debt = FitnessDebt(goalType: .steps, originalGoal: 10_000,
                               completedProgress: 7_000,
                               startDate: start,
                               weeklyBreakCount: 1)

        let daySix = Calendar.current.date(byAdding: .day, value: 6, to: start)!
        let atDaySix = HomeView.makeInputs(
            isShieldAuthorized: true, phase: .idle, upcoming: nil, debt: debt,
            ledgerUnreadable: false, reclaimedIsEmpty: false, now: daySix)
        XCTAssertEqual(atDaySix.fitnessStanding, .carried,
                       "day 6 has not reached the day-7 alert threshold")

        let daySeven = Calendar.current.date(byAdding: .day, value: 7, to: start)!
        let atDaySeven = HomeView.makeInputs(
            isShieldAuthorized: true, phase: .idle, upcoming: nil, debt: debt,
            ledgerUnreadable: false, reclaimedIsEmpty: false, now: daySeven)
        XCTAssertEqual(atDaySeven.fitnessStanding, .alert,
                       "exactly day 7 IS the alert threshold")
    }

    // MARK: - (c) The standard module through the full wiring

    /// Nil standard in → nil module out, END TO END: narrative → metric model
    /// → `HomeMetricCard.standardDisplay`. Named mutant: `metricModel`
    /// substituting any fabricated standard for nil (the dead 60-hour class)
    /// dies on the first assertion.
    func testMetricModelNeverFabricatesAStandardThroughTheFullWiring() {
        let now = tuesdayMorning
        let noStandard = LedgerNarrative.compute(
            period: .month,
            sessions: [session(endedAt: now.addingTimeInterval(-3_600), seconds: 42 * 3_600)],
            records: [], selectedCharity: nil,
            monthlyStandardHours: nil, now: now
        )
        let model = HomeView.metricModel(from: noStandard)
        XCTAssertNotNil(model, "history exists — the metric renders")
        XCTAssertNil(model?.standard,
                     "§8.13/R7: no member-set standard → NO module, not a default, not a placeholder")
        XCTAssertNil(HomeMetricCard.standardDisplay(for: model?.standard ?? nil),
                     "and the component's own gate agrees at the end of the pipe")

        // Control: a real member-set standard passes through untouched.
        let withStandard = LedgerNarrative.compute(
            period: .month,
            sessions: [session(endedAt: now.addingTimeInterval(-3_600), seconds: 42 * 3_600)],
            records: [], selectedCharity: nil,
            monthlyStandardHours: 60, now: now
        )
        let standardModel = HomeView.metricModel(from: withStandard)
        XCTAssertEqual(standardModel?.standard, withStandard.monthlyStandard,
                       "the wiring passes the narrative's own standard through, never a copy with edits")
        XCTAssertEqual(
            HomeMetricCard.standardDisplay(for: standardModel?.standard ?? nil)?.figureLine,
            "42 / 60 hours"
        )

        // No history at all → no metric model (§8.18: no wall of zeros), and
        // the anchor reads the exact-seconds field (the moved hero seam).
        XCTAssertNil(HomeView.metricModel(from: nil))
        let empty = LedgerNarrative.compute(
            period: .month, sessions: [], records: [], selectedCharity: nil, now: now)
        XCTAssertNil(HomeView.metricModel(from: empty),
                     "an empty account renders the empty state, not a zeroed metric card")
        XCTAssertEqual(HomeView.metricAnchorText(withStandard), "42h",
                       "the anchor renders focusSeconds through formatDuration")
    }

    // MARK: - Destinations from the lifetime accounting (§8.14)

    /// Only used paths render; movement stays in its native unit; money cards
    /// carry the timeframe their figures are true over. Named mutant:
    /// `destinations` emitting a card for a zero-dollar path dies here.
    func testDestinationsRenderOnlyUsedPathsInNativeUnits() {
        let all = HomeView.destinations(from: LedgerNarrative.Reclaimed(
            dollarsToFuture: 225, dollarsToCauses: 90,
            movement: [.init(goalType: .steps, amount: 8_000)],
            focusSeconds: 3_600
        ))
        XCTAssertEqual(all.map(\.method), [.future, .wellbeing, .cause])
        XCTAssertEqual(all.map(\.value), ["$225", "8,000", "$90"])
        XCTAssertEqual(all.map(\.unit), [
            CopyBank.Home.destinationTimeframe, "steps", CopyBank.Home.destinationTimeframe,
        ], "money names its window; movement names its unit — never dollars (§8.14)")

        let futureOnly = HomeView.destinations(from: LedgerNarrative.Reclaimed(
            dollarsToFuture: 25, dollarsToCauses: 0, movement: [], focusSeconds: 0
        ))
        XCTAssertEqual(futureOnly.map(\.method), [.future],
                       "an unused path is ABSENT — a zero card invents a currency the member never chose (§8.14/§8.2)")

        XCTAssertTrue(HomeView.destinations(from: LedgerNarrative.Reclaimed(
            dollarsToFuture: 0, dollarsToCauses: 0, movement: [], focusSeconds: 3_600
        )).isEmpty, "focus time alone is not a redirect path — no cards, section disappears")
    }

    // MARK: - Upcoming-session resolution (§8.4)

    /// The nearest enabled occurrence wins; disabled slots never surface; a
    /// session outside the relevance window is the Schedule tab's business;
    /// imminence flips at the named threshold. Named mutant: `nextUpcoming`
    /// ignoring `isEnabled` dies on the disabled row.
    func testUpcomingResolutionFindsTheNearestEnabledRelevantOccurrence() {
        let now = tuesdayMorning   // Tuesday, 09:00
        let tuesday = calendar.component(.weekday, from: now)
        let wednesday = tuesday % 7 + 1

        // A DISABLED slot that would win on time (today 10:00, one hour out)
        // must lose to the enabled one tomorrow at 08:00 (23h out — inside
        // the relevance window). The isEnabled mutant makes today win → the
        // weekday row dies.
        let disabledToday = slot(dayOfWeek: tuesday, start: time(10), end: time(12), enabled: false)
        let enabledTomorrow = slot(dayOfWeek: wednesday, start: time(8), end: time(11),
                                   appCount: 14, method: TitheMethod.future.rawValue, amount: 25)
        let next = HomeView.nextUpcoming(slots: [disabledToday, enabledTomorrow], now: now)
        XCTAssertNotNil(next)
        XCTAssertEqual(next.map { self.calendar.component(.weekday, from: $0.start) }, wednesday,
                       "a disabled schedule never surfaces on Home — the enabled one wins")
        XCTAssertEqual(next?.stake, "$25", "a Future money slot carries its stake")
        XCTAssertEqual(next?.appCount, 14)

        // A non-Future redirect carries NO stake — the caption names Future.
        let fitnessSlot = slot(dayOfWeek: tuesday, start: time(10), end: time(11),
                               method: TitheMethod.wellbeing.rawValue, amount: 2_000)
        XCTAssertNil(HomeView.nextUpcoming(slots: [fitnessSlot], now: now)?.stake,
                     "a fitness goal is not a dollar stake — no tile over a false caption (§2.3)")

        // Today's 10:00 slot beats tomorrow's when both are enabled…
        let today = slot(dayOfWeek: tuesday, start: time(10), end: time(12))
        XCTAssertEqual(
            HomeView.nextUpcoming(slots: [enabledTomorrow, today], now: now)
                .map { self.calendar.component(.weekday, from: $0.start) },
            tuesday, "the NEAREST occurrence wins"
        )
        // …but a slot whose start already passed today resolves to next week
        // and falls outside the 24h relevance window.
        let passed = slot(dayOfWeek: tuesday, start: time(6), end: time(7))
        XCTAssertNil(HomeView.nextUpcoming(slots: [passed], now: now),
                     "an already-begun slot is next week's business, and next week is not 'relevant' (§8.4)")
        XCTAssertNil(HomeView.nextUpcoming(slots: [], now: now), "no schedules → no context")

        // Imminence threshold: 60 minutes out is imminent, 61 is not.
        func upcoming(inMinutes minutes: Int) -> HomeUpcomingSession {
            HomeUpcomingSession(start: now.addingTimeInterval(Double(minutes) * 60),
                                end: now.addingTimeInterval(4 * 3_600),
                                appCount: nil, stake: nil)
        }
        XCTAssertEqual(HomeView.minutesToImminent(upcoming(inMinutes: 60), now: now), 60)
        XCTAssertNil(HomeView.minutesToImminent(upcoming(inMinutes: 61), now: now),
                     "beyond the threshold the session is context, not a countdown")
        XCTAssertNil(HomeView.minutesToImminent(nil, now: now))

        // Relative-day words: bank strings for today/tomorrow, the calendar's
        // weekday name beyond.
        XCTAssertEqual(HomeView.upcomingWhenLine(for: now.addingTimeInterval(3_600), now: now),
                       CopyBank.Home.upcomingToday)
        XCTAssertEqual(HomeView.upcomingWhenLine(for: now.addingTimeInterval(24 * 3_600), now: now),
                       CopyBank.Home.upcomingTomorrow)
        XCTAssertEqual(HomeView.upcomingWhenLine(for: now.addingTimeInterval(48 * 3_600), now: now),
                       now.addingTimeInterval(48 * 3_600).formatted(.dateTime.weekday(.wide)))
    }

    // MARK: - Carried standing (§8.7, ruling R2)

    /// Cards state delivered-against-owed from the debt's own arithmetic; a
    /// compound debt carries BOTH metrics (the dashboard line's audited
    /// understatement, not repeated); a debt past the Day-10 alert threshold
    /// or a zero gap cards nothing. Named mutant (Task 1, Mutant C):
    /// `standingCards`'s guard reverted to `now < debt.endDate` dies on the
    /// "day 5" row below — a debt past its 2-day window but before Day 10
    /// would stop rendering its carried card.
    func testStandingCardsAreHonestAboutTheDebtWindow() {
        let start = tuesdayMorning.addingTimeInterval(-3_600)
        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 10_000, completedProgress: 7_000,
            secondaryGoalType: .exerciseMinutes,
            secondaryOriginalGoal: 30, secondaryCompletedProgress: 10,
            startDate: start, weeklyBreakCount: 1
        )

        let cards = HomeView.standingCards(
            debt: debt, deliveredPrimary: 1_100, deliveredSecondary: 5, now: tuesdayMorning
        )
        XCTAssertEqual(cards.count, 2, "a compound debt carries both metrics — showing one understates by half")
        guard case let .carried(progressText, fraction, window) = cards[0] else {
            return XCTFail("the open window renders the carried form, not settled")
        }
        // 3,000-step gap over 2 days → 1,500/day; unit through movementPhrase.
        XCTAssertEqual(progressText, "1,100 of 1,500 steps")
        XCTAssertEqual(fraction, 1_100.0 / 1_500.0, accuracy: 0.000_1,
                       "the bar is delivered ÷ owed — the figures the member can check")
        XCTAssertEqual(window, "2 days remaining")
        guard case let .carried(secondaryText, _, _) = cards[1] else {
            return XCTFail("the secondary metric renders its own card")
        }
        XCTAssertEqual(secondaryText, "5 of 10 min")

        // CORRECTED 2026-08-31 (Tabs & Surfaces Task 1): this used to assert
        // an empty result right after `endDate` — "the standing must not
        // outlive the obligation." Task 1 removes the delete-on-`endDate`
        // behavior on purpose, so the card now survives the 2-day window and
        // keeps rendering through Day 5, Day 9, right up to (not including)
        // the Day-10 escalation, where `.alert` takes over instead.
        XCTAssertFalse(HomeView.standingCards(
            debt: debt, deliveredPrimary: 0, deliveredSecondary: 0,
            now: debt.endDate.addingTimeInterval(1)
        ).isEmpty, "the 2-day window closing no longer clears the card — it carries toward Day 10")
        XCTAssertFalse(HomeView.standingCards(
            debt: debt, deliveredPrimary: 0, deliveredSecondary: 0,
            now: debt.startDate.addingTimeInterval(5 * 86_400)
        ).isEmpty, "day 5 — past the 2-day window, before Day 10 — still carries its card")
        XCTAssertTrue(HomeView.standingCards(
            debt: debt, deliveredPrimary: 0, deliveredSecondary: 0,
            now: debt.startDate.addingTimeInterval(Double(FitnessDebt.alertThresholdDays) * 86_400)
        ).isEmpty, "at the Day-10 threshold the detailed card yields to the alert card instead")
        XCTAssertTrue(HomeView.standingCards(
            debt: nil, deliveredPrimary: 0, deliveredSecondary: 0, now: tuesdayMorning
        ).isEmpty)

        // Nothing-owed debt (broke at the goal): no gap, no card.
        let clean = FitnessDebt(goalType: .steps, originalGoal: 10_000,
                                completedProgress: 10_000,
                                startDate: start, weeklyBreakCount: 1)
        XCTAssertTrue(HomeView.standingCards(
            debt: clean, deliveredPrimary: 0, deliveredSecondary: 0, now: tuesdayMorning
        ).isEmpty, "a zero gap is nothing owed — no card manufactured for symmetry (§8.2)")
    }

    /// The Day-10 alert card's own arithmetic (Task 1): one card, the primary
    /// metric's whole remaining gap (not the daily carried figure `.carried`
    /// shows), and `daysCarried` counts UP from `startDate` with no ceiling —
    /// unlike `standingCards`' `daysLeft`, which counts down and caps at
    /// `FitnessDebt.carryForwardDays`.
    func testAlertStandingStatesTheWholeGapAndDaysCarriedGrowsUnbounded() {
        let start = tuesdayMorning.addingTimeInterval(
            -Double(FitnessDebt.alertThresholdDays) * 86_400 - 5 * 3_600
        )
        let debt = FitnessDebt(
            goalType: .steps, originalGoal: 10_000, completedProgress: 7_000,
            startDate: start, weeklyBreakCount: 1
        )
        guard case let .alert(remainingText, window) = HomeView.alertStanding(debt: debt) else {
            return XCTFail("alertStanding always renders the .alert case")
        }
        XCTAssertEqual(remainingText, "3,000 steps",
                       "states the whole remaining gap, not the per-day carried figure")
        // `alertStanding` reads the live clock (matches the plan's own
        // interface — `daysCarried(debt, now: Date())`, not an injected
        // `now`), so this asserts the GRAMMAR rather than pinning a count
        // that would race a second, independent `Date()` call.
        XCTAssertTrue(window.hasPrefix("carried "), "comp grammar: \"carried N days\"")
        XCTAssertTrue(window.hasSuffix(" day") || window.hasSuffix(" days"))

        XCTAssertEqual(HomeView.daysCarried(debt, now: start.addingTimeInterval(15 * 86_400)), 15,
                       "day count keeps climbing well past carryForwardDays and past alertThresholdDays")
    }

    // MARK: - Unsettled standing line (Ruling A, §8.6)

    /// Locked CMO copy, moved with its rules: silence when nothing is open;
    /// the amount alone for one session; the across-count for several; the
    /// unreadable sentence when the ledger cannot be read — never a clean
    /// zero over records that will not decode. Named mutant: the unreadable
    /// branch answering the amount line dies on the last row.
    func testUnsettledLineMovesWithItsRules() {
        XCTAssertNil(HomeView.unsettledLine(total: 0, count: 0, unreadable: false),
                     "§8.6: nothing outstanding → silence, no reassurance widget")
        XCTAssertEqual(HomeView.unsettledLine(total: 30, count: 1, unreadable: false),
                       "$30 unsettled")
        XCTAssertEqual(HomeView.unsettledLine(total: 30, count: 3, unreadable: false),
                       "$30 unsettled across 3 sessions")
        XCTAssertEqual(HomeView.unsettledLine(total: 0, count: 0, unreadable: true),
                       CopyBank.Ledger.unreadable,
                       "an unreadable ledger states THAT — '$0 unsettled' over undecodable records is the lie §8.6 names")
        XCTAssertEqual(HomeView.unsettledLine(total: 30, count: 1, unreadable: true),
                       CopyBank.Ledger.unreadable,
                       "unreadable outranks any amount the stale reads produced")
    }

    // MARK: - Step 2, Task 10: H6's "Done" dismisses

    private static let witnessT0 = Date(timeIntervalSince1970: 1_800_000_000)
    private static let day: TimeInterval = 86_400

    private func witnessRecord(claimedAt: Date? = nil, settledAt: Date? = nil,
                               witnessedTransactionID: String? = nil, triggeredAt: Date = witnessT0) -> ConsequenceRecord {
        ConsequenceRecord(id: UUID(), triggeredAt: triggeredAt, method: .future, amountOrGoal: 40, goalType: nil,
                          outcome: .owed, settledAt: settledAt, claimedAt: claimedAt,
                          witnessedTransactionID: witnessedTransactionID)
    }

    /// Her H6 ruling: ""Done" dismisses the screen (today it opens the ledger)." The board's note:
    /// "Done should dismiss, not push the ledger." A pending record the member dismissed no longer
    /// surfaces, so Home shows whatever lies beneath it; the record itself is untouched, and the
    /// dismissal hides only its PENDING state: once it settles, H7 shows as before.
    ///
    /// *** NAMED MUTANT `10-pending-filter-dropped`: `visibleSurface` ignores `isPendingDismissed`;
    /// the dismissed row and the second-record row die. ***
    func test_aDismissedPendingRecordNoLongerSurfaces() {
        let now = Self.witnessT0.addingTimeInterval(Self.day)
        let pending = witnessRecord(claimedAt: Self.witnessT0.addingTimeInterval(3_600))
        let never: (UUID) -> Bool = { _ in false }
        let notDismissed: (ConsequenceRecord) -> Bool = { _ in false }

        guard case .pending(let shown) = HomeView.visibleSurface(records: [pending], now: now,
                                                                  isPendingDismissed: notDismissed, isRecedeDismissed: never)
        else { return XCTFail("an undismissed pending record is H6") }
        XCTAssertEqual(shown.id, pending.id)

        XCTAssertEqual(HomeView.visibleSurface(records: [pending], now: now,
                                               isPendingDismissed: { $0.id == pending.id }, isRecedeDismissed: never),
                       .none, "Done dismisses H6: Home returns to the state beneath")

        // A second pending record is the state beneath the first.
        let second = witnessRecord(claimedAt: Self.witnessT0.addingTimeInterval(7_200),
                                   triggeredAt: Self.witnessT0.addingTimeInterval(60))
        guard case .pending(let next) = HomeView.visibleSurface(records: [pending, second], now: now,
                                                                 isPendingDismissed: { $0.id == pending.id },
                                                                 isRecedeDismissed: never)
        else { return XCTFail("the next pending record surfaces") }
        XCTAssertEqual(next.id, second.id)
    }

    /// The dismissal is of the PENDING state only: the same record, once matched, recedes as H7.
    /// *** NAMED MUTANT `10-pending-filter-any-state`: filter a dismissed id in every state; dies. ***
    func test_aDismissedPendingRecordStillShowsSettledOnceMatched() {
        let now = Self.witnessT0.addingTimeInterval(2 * Self.day)
        let matched = witnessRecord(claimedAt: Self.witnessT0, settledAt: now.addingTimeInterval(-3_600),
                                    witnessedTransactionID: "txn")
        guard case .settledRecede(let r, let attested) = HomeView.visibleSurface(
            records: [matched], now: now, isPendingDismissed: { _ in true }, isRecedeDismissed: { _ in false })
        else { return XCTFail("a matched record recedes as H7 even after H6 was dismissed") }
        XCTAssertEqual(r.id, matched.id)
        XCTAssertFalse(attested)
        XCTAssertEqual(HomeView.visibleSurface(records: [matched], now: now,
                                               isPendingDismissed: { _ in false }, isRecedeDismissed: { _ in true }),
                       .none, "H7's own Done still dismisses the settled card")
    }

    /// Fix round 1 (review finding 1). "Done" dismisses the CLAIM, not the record:
    /// `ObligationPolicy.withdraw` sets `claimedAt` back to nil and keeps the id
    /// (`ObligationPolicy.swift:160-163`), so claim, H6, Done, withdraw (H2), claim again must show
    /// H6 again. The dismissal is stored under `pendingDismissedKey(for:)` and read back the way
    /// `HomeView.obligationSurface` reads it.
    ///
    /// *** NAMED MUTANT `10r1-key-on-id`: `pendingDismissedKey(for:)` drops the claim stamp; the
    /// second-claim assertion dies. ***
    func test_aSecondClaimOnTheSameRecordShowsH6Again() {
        let firstClaim = Self.witnessT0.addingTimeInterval(3_600)
        let claimed = witnessRecord(claimedAt: firstClaim)
        var stored: Set<String> = [HomeView.pendingDismissedKey(for: claimed)]   // Done on the first claim
        let dismissed: (ConsequenceRecord) -> Bool = { stored.contains(HomeView.pendingDismissedKey(for: $0)) }
        let never: (UUID) -> Bool = { _ in false }
        let now = Self.witnessT0.addingTimeInterval(Self.day)

        XCTAssertEqual(HomeView.visibleSurface(records: [claimed], now: now, isPendingDismissed: dismissed,
                                               isRecedeDismissed: never), .none, "the first claim's H6 was dismissed")

        // Withdrawn: the same id, no claim. It gates again (H2), untouched by the dismissal.
        let withdrawn = ObligationPolicy.withdraw(claimed)
        XCTAssertEqual(withdrawn.id, claimed.id)
        XCTAssertNil(withdrawn.claimedAt)
        guard case .outstanding = HomeView.visibleSurface(records: [withdrawn], now: now, isPendingDismissed: dismissed,
                                                          isRecedeDismissed: never)
        else { return XCTFail("a withdrawn record is H2 again") }

        // Claimed again, inside the window: a new claim, so H6 shows.
        let reclaimed = ConsequenceRecord(id: claimed.id, triggeredAt: claimed.triggeredAt, method: .future,
                                          amountOrGoal: 40, goalType: nil, outcome: .owed,
                                          claimedAt: now.addingTimeInterval(-600))
        guard case .pending(let shown) = HomeView.visibleSurface(records: [reclaimed], now: now,
                                                                  isPendingDismissed: dismissed, isRecedeDismissed: never)
        else { return XCTFail("a second claim on the same record shows H6 again") }
        XCTAssertEqual(shown.id, claimed.id)

        // And Done on the second claim dismisses that claim.
        stored.insert(HomeView.pendingDismissedKey(for: reclaimed))
        XCTAssertEqual(HomeView.visibleSurface(records: [reclaimed], now: now, isPendingDismissed: dismissed,
                                               isRecedeDismissed: never), .none)
    }

    /// H6's "Done" is wired to the dismissal and to nothing on the money path: it does not open the
    /// ledger, and it never reaches a settlement call. Source scan of `HomeView`'s own closure.
    /// *** NAMED MUTANT `10-done-opens-ledger`: restore `pendingDone: { showLedgerFromLine = true }`; dies. ***
    func test_h6DoneDismissesAndTouchesNoMoney() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Home/HomeView.swift"))
        XCTAssertTrue(code.contains("pendingDone: { if case .pending(let record) = surface { dismissPending(record) } }"),
                      "H6's Done dismisses the pending record's screen")
        XCTAssertFalse(code.contains("pendingDone: { showLedgerFromLine = true }"), "Done no longer opens the ledger")
        guard let start = code.range(of: "private func dismissPending("),
              let end = code.range(of: "\n    }", options: .regularExpression, range: start.upperBound..<code.endIndex)
        else { return XCTFail("dismissPending is missing") }
        let body = String(code[start.lowerBound..<end.upperBound])
        for forbidden in ["settlementService", "consequenceService", "ConsequenceStore", "attest", "settle("] {
            XCTAssertFalse(body.contains(forbidden), "dismissPending must not reach the money path (\(forbidden))")
        }
    }
}
