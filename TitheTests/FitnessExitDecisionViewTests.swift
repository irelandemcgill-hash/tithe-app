import XCTest
import Combine
@testable import Tithe

// MARK: - FitnessExitDecisionViewTests
//
// Tabs & Surfaces Task 6 (spec J.1): the DECISION state's two option cards
// rebuilt as `TitheSwipeDeck`, the comp's swipeable 2-card deck grammar
// (`Tithe Prototype.dc.html`'s `hasSwipeCards`). This file pins the three
// things the plan calls out explicitly:
//
//   1. The deck's card ORDER — `.carryForward` first, `.earnBack` /
//      "Keep reclaiming" second — matching the comp's `fitnessExit` node's
//      `swipeCards` array verbatim (a deliberate SWAP from the pre-deck
//      screen, which listed `.earnBack` first).
//   2. The "Keep reclaiming" LABEL — the reservation
//      `CopyBank.FitnessExit.goBackLabel`'s 2026-08-31 comment named, now
//      claimed by `CopyBank.FitnessExit.keepReclaimingCardLabel`.
//   3. The MECHANIC behind card 2 — selecting "Keep reclaiming" must route
//      to the EXISTING `.earnBack` path (`SessionService.chooseFitnessEarnBack`,
//      which starts `FitnessConsequenceService`'s goal polling), not to the
//      escape hatch (`reapplyShields`) or a session-resume no-op. This is
//      the plan's own flagged judgment call (Decision-model mapping) —
//      wired here as `.earnBack`, confirmed at gate-walk per the plan text.
@MainActor
final class FitnessExitDecisionViewTests: XCTestCase {

    // MARK: - 1 & 2. Deck order + label pin (mutation target: swap the cards)

    /// `FitnessExitDecisionView.deckCards` is the exact array `optionCards`
    /// hands to `TitheSwipeDeck` — reading it directly (rather than trying to
    /// inspect the rendered view, which this codebase has no tooling for)
    /// still observes a real swap: `optionCards` has no card-building logic
    /// of its own left to diverge from this property.
    ///
    /// MUTANT: swap the two `TitheSwipeDeckCard` entries in `deckCards` (or
    /// swap their `id:` values) — either kills this test.
    func testDeckCardOrderMatchesTheComp() {
        let view = FitnessExitDecisionView()
        let cards = view.deckCards

        XCTAssertEqual(cards.count, 2, "the comp's fitnessExit node shows exactly two swipeCards")

        XCTAssertEqual(cards[0].id, 0)
        XCTAssertEqual(cards[0].title, "Carry the gap forward",
                       "card 0 must be the carry-forward option — the comp's swipeCards[0].name is 'Carry it forward', and this screen keeps its own pre-existing, more specific title")

        XCTAssertEqual(cards[1].id, 1)
        XCTAssertEqual(cards[1].title, CopyBank.FitnessExit.keepReclaimingCardLabel,
                       "card 1 claims the reservation CopyBank.FitnessExit.goBackLabel's 2026-08-31 comment named")
        XCTAssertEqual(CopyBank.FitnessExit.keepReclaimingCardLabel, "Keep reclaiming",
                       "the exact string the comp's swipeCards[1].name uses, verbatim")
    }

    /// `.charity` is gone from the deck (and from the enum — see
    /// `FitnessConsequenceTests`-adjacent cleanup note in
    /// `FitnessExitDecisionView.swift`'s `FitnessExitOption` doc comment).
    /// Nothing in `deckCards` can ever produce a third card; this is the
    /// cleanup half of Task 6 stated as an executable assertion rather than
    /// only a code-reading claim.
    func testDeckHasExactlyTwoCardsNeverThree() {
        let view = FitnessExitDecisionView()
        XCTAssertEqual(view.deckCards.map(\.title), ["Carry the gap forward", "Keep reclaiming"],
                       "no charity card — .charity was never reachable through this screen even before its case was removed (optionCards never built one), and removing the case cannot have added a path to it")
    }

    // MARK: - 3. Mutation-verify: card 2 must route to the earn-back mechanic,
    // not the escape hatch

    /// Selecting "Keep reclaiming" (card 1) and confirming calls
    /// `FitnessExitDecisionView.confirmAction(for: .earnBack)` — the single
    /// source of truth `confirmButton` itself calls, so this test exercises
    /// the SAME code the button fires, not a parallel assertion that could
    /// drift from it. That mapping resolves to
    /// `SessionService.chooseFitnessEarnBack()`, which starts a REAL chain:
    /// `chooseFitnessEarnBack` fires `ConsequenceService.trigger(method:
    /// .wellbeing, ...)`, whose `onTriggerFitness` closure is wired (in
    /// `TitheApp.init()`) to `FitnessConsequenceService.startGoalPolling`,
    /// which sets `fitnessState` to `.tracking`. This test wires that SAME
    /// chain directly (no mocks standing in for the fitness service) to
    /// prove the mechanic underneath still does its real job after the
    /// relabel.
    ///
    /// MUTANT (named in the plan): `confirmAction(for:)`'s `.earnBack` arm
    /// changed to return `{ $0.reapplyShields() }` instead of
    /// `{ $0.chooseFitnessEarnBack() }` — the escape hatch's own route,
    /// silently substituted for card 2's. `reapplyShields()` resumes the
    /// live session and never touches `FitnessConsequenceService` at all, so
    /// `fitnessState` would sit at `.idle` forever and this test would time
    /// out / fail. `chooseFitnessDebt()` substituted for the same arm would
    /// also fail this test (no `.tracking` transition, and `service.phase`
    /// would land on `.earlyExit` rather than `.fitnessConsequenceActive`).
    func testSelectingKeepReclaimingCard_startsRealFitnessConsequenceTracking() async throws {
        // `ConsequenceService.trigger(method: .wellbeing, ...)` appends a real
        // `ConsequenceRecord` to the REAL App Group `ConsequenceStore` (same
        // hygiene requirement `AlreadyMetGoalSeamTests` documents) — clear
        // before AND after so this test neither inherits nor leaves state for
        // its neighbours.
        ConsequenceStore().clear()
        defer { ConsequenceStore().clear() }

        // Arrange — the real wiring TitheApp assembles, constructed directly.
        let fitnessConsequence = FitnessConsequenceService(
            healthKitService: MockHealthKitService(),
            consequenceStore: ConsequenceStore()
        )
        let consequenceSvc = ConsequenceService(
            consequenceStore: ConsequenceStore(),
            onTriggerFitness: { goal, scheduledEnd in
                guard let goal else { return }
                await fitnessConsequence.startGoalPolling(goal: goal, scheduledEnd: scheduledEnd, method: .wellbeing)
            }
        )
        let shields = MockShieldEnforcement()
        let service = SessionService(
            store: MockSessionStore(),
            notificationService: MockNotificationService(),
            consequenceService: consequenceSvc,
            shieldService: shields
        )

        for key in [
            AppGroup.Keys.fitnessGoalTarget, AppGroup.Keys.fitnessGoalCurrent,
            AppGroup.Keys.fitnessGoalType, AppGroup.Keys.selectedMethod,
            AppGroup.Keys.healthReadsVerified, AppGroup.Keys.consequenceTriggeredSessionId,
        ] {
            AppGroup.defaults.removeObject(forKey: key)
        }
        AppGroup.defaults.set(TitheMethod.wellbeing.rawValue, forKey: AppGroup.Keys.selectedMethod)
        AppGroup.defaults.set(true, forKey: AppGroup.Keys.healthReadsVerified)

        service.startSessionWithoutShields(durationMinutes: 25, selectedAppNames: ["Instagram"])
        service.requestEarlyExit()
        service.confirmEarlyExit()
        XCTAssertEqual(service.phase, .fitnessExitDecision, "precondition: this test only means anything from the fitness exit decision screen")

        AppGroup.defaults.set(10_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        AppGroup.defaults.set(7_000.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        AppGroup.defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)

        let trackingExpectation = expectation(description: "fitnessState becomes .tracking")
        var cancellables = Set<AnyCancellable>()
        fitnessConsequence.$fitnessState
            .sink { state in
                if case .tracking = state { trackingExpectation.fulfill() }
            }
            .store(in: &cancellables)

        // Act — NOT a parallel call to `chooseFitnessEarnBack()`: this is the
        // literal function `confirmButton` invokes for card 1 ("Keep
        // reclaiming", `.earnBack`). A mutant that changes
        // `confirmAction(for:)`'s `.earnBack` arm to route to
        // `reapplyShields()` (or `chooseFitnessDebt()`) changes what THIS
        // line does, since there is no second switch in `confirmButton` left
        // to diverge from it.
        FitnessExitDecisionView.confirmAction(for: .earnBack)(service)

        await fulfillment(of: [trackingExpectation], timeout: 2.0)

        guard case .tracking = fitnessConsequence.fitnessState else {
            XCTFail("selecting \"Keep reclaiming\" must start real fitness-consequence tracking; got \(fitnessConsequence.fitnessState)")
            return
        }
        guard case .fitnessConsequenceActive = service.phase else {
            XCTFail("expected the earn-back window's session-side phase — distinct from .earlyExit, which reapplyShields (the escape hatch) or chooseFitnessDebt (card 0) would produce instead; got \(service.phase)")
            return
        }

        for key in [
            AppGroup.Keys.fitnessGoalTarget, AppGroup.Keys.fitnessGoalCurrent,
            AppGroup.Keys.fitnessGoalType, AppGroup.Keys.selectedMethod,
            AppGroup.Keys.healthReadsVerified, AppGroup.Keys.consequenceTriggeredSessionId,
        ] {
            AppGroup.defaults.removeObject(forKey: key)
        }
    }

    // MARK: - Escape hatch untouched

    /// The deck replaces the two option cards, not the escape route.
    /// `goBackButton` still calls `SessionService.reapplyShields()`
    /// (`FitnessExitDecisionView.swift`, unchanged in this task) and its
    /// label is still pinned by `FitnessExitDecisionCopyTests
    /// .testGoBackButtonReadsContinueSession()` — restated here only as a
    /// pointer, not a duplicate assertion, per that file's own updated
    /// 2026-09-01 comment.
    func testEscapeHatchLabelIsUnchangedByTheDeckRedesign() {
        XCTAssertEqual(CopyBank.FitnessExit.goBackLabel, "Continue session",
                       "see FitnessExitDecisionCopyTests.testGoBackButtonReadsContinueSession — the deck rebuild in this file must not touch this route or its label")
    }
}
