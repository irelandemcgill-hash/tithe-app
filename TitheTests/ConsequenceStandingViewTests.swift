import XCTest
@testable import Tithe

// MARK: - ConsequenceStandingViewTests (Tabs & Surfaces Task 7, §L.1)
//
// The conseqActive/conseqCompleted/conseqExpired trio's tap-routing +
// CopyBank templates. `HomeView.standingDestination(for:debt:now:)` is the
// seam under test — pure, no render pass required, mirroring the house
// convention `HomeStateResolverTests`/`ObligationSurfaceTests` already hold.

final class ConsequenceStandingViewTests: XCTestCase {

    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func debt(
        startOffset: TimeInterval,
        originalGoal: Double = 10_000, completedProgress: Double = 7_000
    ) -> FitnessDebt {
        FitnessDebt(
            goalType: .steps, originalGoal: originalGoal, completedProgress: completedProgress,
            startDate: start.addingTimeInterval(startOffset), weeklyBreakCount: 1
        )
    }

    // MARK: - Routing: open window → conseqActive

    func testAnOpenWindowRoutesToActive() {
        let d = debt(startOffset: 0) // window open at `start`
        let standing: HomeStanding = .carried(progressText: "1,100 of 1,500 steps", fraction: 0.7333, window: "2 days remaining")

        let content = HomeView.standingDestination(for: standing, debt: d, now: start)

        guard case let .active(value, ofCaption, fraction, window) = content.kind else {
            return XCTFail("an open window must route to .active, not .expired or .completed")
        }
        XCTAssertEqual(value, "1,100")
        XCTAssertEqual(ofCaption, "of 1,500 steps")
        XCTAssertEqual(fraction, 0.7333, accuracy: 0.0001)
        XCTAssertEqual(window, "2 days remaining")
    }

    // MARK: - Routing: window closed, before Day 10 → conseqExpired

    /// The window closes at `start + carryForwardDays` (2 days). One second
    /// past that, before Day 10, must route to `.expired` — the state the
    /// summary card's own arithmetic cannot yet express (see
    /// `HomeView.standingDestination`'s own WIRING-FLAG doc comment).
    ///
    /// The footnote's undelivered figure is THIS card's own dailyGap minus
    /// delivered ("1,500 of 1,100" → 400) — the exact pair the progress
    /// figures already show, parsed straight from `progressText`, not the
    /// debt's whole break-time deficit (3,000) — a different question.
    func testAClosedWindowBeforeDayTenRoutesToExpired() {
        let d = debt(startOffset: -Double(FitnessDebt.carryForwardDays) * 86_400 - 1)
        let now = start
        let standing: HomeStanding = .carried(progressText: "1,100 of 1,500 steps", fraction: 0.7333, window: "1 day remaining")

        let content = HomeView.standingDestination(for: standing, debt: d, now: now)

        guard case let .expired(value, ofCaption, fraction, footnote) = content.kind else {
            return XCTFail("a closed window before Day 10 must route to .expired")
        }
        XCTAssertEqual(value, "1,100")
        XCTAssertEqual(ofCaption, "of 1,500 steps")
        XCTAssertEqual(fraction, 0.7333, accuracy: 0.0001)
        XCTAssertEqual(footnote, "400 steps was not delivered. It stays on the record.",
                       "matches node-conseqExpired.html's own worked example exactly")
    }

    /// Past Day 10, the alert card takes over — `standingDestination` is
    /// never called for that card (it routes through `isPresentingDebtSettle`
    /// instead), but pin the boundary anyway: a debt AT the escalation
    /// threshold must not also claim the `.expired` destination.
    func testAtDayTenTheExpiredBranchStandsDown() {
        let d = debt(startOffset: -Double(FitnessDebt.alertThresholdDays) * 86_400)
        let standing: HomeStanding = .carried(progressText: "1,100 of 1,500 steps", fraction: 0.7333, window: "1 day remaining")

        let content = HomeView.standingDestination(for: standing, debt: d, now: start)

        guard case .active = content.kind else {
            return XCTFail("past Day 10 this branch stands down — the alert card owns that territory, not conseqExpired")
        }
    }

    // MARK: - Routing: settled → conseqCompleted

    func testASettledCardRoutesToCompleted() {
        let standing: HomeStanding = .settled(line: "1,500 steps delivered.")
        let content = HomeView.standingDestination(for: standing, debt: nil, now: start)

        guard case let .completed(headline) = content.kind else {
            return XCTFail("a settled card must route to .completed")
        }
        XCTAssertEqual(headline, "1,500 steps delivered.")
    }

    // MARK: - A compound debt's secondary-metric card names its own unit

    /// Each card's `progressText` is already per-metric — the primary card
    /// reads "1,100 of 1,500 steps", the secondary reads "5 of 10 min" — so
    /// parsing straight from the card's own string (rather than looking up
    /// `debt.goalType`/`debt.secondaryGoalType`) automatically keeps the two
    /// cards from ever borrowing each other's unit.
    func testASecondaryMetricExpiredFootnoteNamesItsOwnUnit() {
        let closedWindow = start.addingTimeInterval(0)
        let d = FitnessDebt(
            goalType: .steps, originalGoal: 10_000, completedProgress: 7_000,
            secondaryGoalType: .exerciseMinutes,
            secondaryOriginalGoal: 30, secondaryCompletedProgress: 10,
            startDate: closedWindow.addingTimeInterval(-Double(FitnessDebt.carryForwardDays) * 86_400 - 1),
            weeklyBreakCount: 1
        )
        let secondaryStanding: HomeStanding = .carried(progressText: "5 of 10 min", fraction: 0.5, window: "1 day remaining")

        let content = HomeView.standingDestination(for: secondaryStanding, debt: d, now: closedWindow)

        guard case let .expired(value, ofCaption, _, footnote) = content.kind else {
            return XCTFail("expected the secondary metric card to also route to .expired")
        }
        XCTAssertEqual(value, "5")
        XCTAssertEqual(ofCaption, "of 10 min")
        XCTAssertEqual(footnote, "5 min was not delivered. It stays on the record.",
                       "the secondary card must name its OWN gap/unit (min), never the primary's (steps)")
    }

    // MARK: - Named mutant: state selection (a wrong-state pin, per the plan)

    /// If the active/expired branch in `standingDestination` were swapped
    /// (mutant: invert the `now >= debt.endDate` comparison), an open
    /// window would render "Closed" and a closed one would render "N days
    /// remaining" — the wrong copy for the wrong state. These two
    /// assertions, read together, die under that mutation: each debt must
    /// route to ITS OWN state, never the other's.
    func testActiveAndExpiredRoutingIsNeverSwapped() {
        let open = debt(startOffset: 0)
        let closed = debt(startOffset: -Double(FitnessDebt.carryForwardDays) * 86_400 - 1)
        let standing: HomeStanding = .carried(progressText: "1,100 of 1,500 steps", fraction: 0.73, window: "irrelevant — the destination screen owns its own window text")

        let activeContent = HomeView.standingDestination(for: standing, debt: open, now: start)
        let expiredContent = HomeView.standingDestination(for: standing, debt: closed, now: start)

        guard case .active = activeContent.kind else { return XCTFail("open window must be .active") }
        guard case .expired = expiredContent.kind else { return XCTFail("closed window must be .expired") }
    }

    // MARK: - CopyBank templates, pinned

    func testConseqStandingCopyIsVerbatim() {
        XCTAssertEqual(CopyBank.ConseqStanding.carriedEyebrow, "Carried")
        XCTAssertEqual(CopyBank.ConseqStanding.activeHeadline, "The movement is open.")
        XCTAssertEqual(CopyBank.ConseqStanding.expiredHeadline, "The two days passed.")
        XCTAssertEqual(CopyBank.ConseqStanding.expiredWindowClosed, "Closed")
        XCTAssertEqual(CopyBank.ConseqStanding.completedSub, "Settled. Nothing is carried.")
        XCTAssertEqual(CopyBank.ConseqStanding.doneCTA, "Done")
        XCTAssertEqual(
            CopyBank.ConseqStanding.activeFootnote,
            "Tithe reads this from Apple Health. Nothing is settled until the target is reached."
        )
    }

    func testExpiredFootnoteTemplateMatchesTheNodesWorkedExample() {
        // node-conseqExpired.html's own worked example — a 1,500-goal broken
        // at 1,100 leaves 400 undelivered.
        XCTAssertEqual(
            CopyBank.ConseqStanding.expiredFootnote(amount: "400", unit: "steps"),
            "400 steps was not delivered. It stays on the record."
        )
    }

    func testCompletedHeadlineTemplateMatchesTheNodesDefaults() {
        XCTAssertEqual(
            CopyBank.ConseqStanding.completedHeadline(amount: "1,500", unit: "steps"),
            "1,500 steps delivered."
        )
    }

    // MARK: - Headline tracking (fix round, review MEDIUM-1)

    /// `node-conseqActive.html`/`node-conseqExpired.html` dc-tpl 79 both
    /// carry `letter-spacing:-0.03em` on their 34pt bold headline
    /// (byte-identical style strings) — this ONE token backs both states.
    func testTitle34BoldTrackingMatchesBothNodes() {
        XCTAssertEqual(TitheType.Tracking.title34Bold, -0.03 * 34, accuracy: 0.0001)
    }
}
