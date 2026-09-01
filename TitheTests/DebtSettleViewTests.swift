import XCTest
@testable import Tithe

// MARK: - DebtSettleViewTests
//
// Tabs & Surfaces Task 4 (obDebtSettle — the Day-10 destination). Pins:
//   1. The deck's two cards — order, titles, values, captions, icons, and
//      the node's per-card fixed icon tint — against the All-Flows
//      authority node (`node-obDebtSettle.html`).
//   2. "Carry it forward" performs NO mutation on the persisted debt (the
//      plan's own RED->GREEN Step 1 requirement).
//   3. "Give instead" routes to the interim honest notice — never a real
//      settlement, since Task 5 (the J.1 charity re-route diff) is
//      FOUNDER-APPROVAL-GATED and unimplemented.
@MainActor
final class DebtSettleViewTests: XCTestCase {

    private func makeDebt(startDaysAgo: Int = 10) -> FitnessDebt {
        FitnessDebt(
            goalType: .steps,
            originalGoal: 10_000,
            completedProgress: 7_000,
            startDate: Calendar.current.date(byAdding: .day, value: -startDaysAgo, to: Date()) ?? Date(),
            weeklyBreakCount: 0
        )
    }

    // MARK: - Deck card composition (mutation target: swap/alter either card)

    /// `DebtSettleView.deckCards(giveInsteadValue:)` is the exact array
    /// `optionCards` hands to `TitheSwipeDeck` — reading it directly
    /// (rather than trying to inspect the rendered view, which this
    /// codebase has no tooling for) still observes a real swap. Called on
    /// a bare `DebtSettleView(debt:)` with no environment injected — this
    /// only works because `deckCards` never reads `onboardingState`
    /// itself (see its own doc comment, same rationale
    /// `FitnessExitDecisionView.deckCards` documents for `earnBackValue`).
    ///
    /// MUTANT: swap the two `TitheSwipeDeckCard` entries (or their `id:`
    /// values) — dies.
    func testDeckCardOrderMatchesTheComp() {
        let view = DebtSettleView(debt: makeDebt())
        let cards = view.deckCards(giveInsteadValue: "$25")

        XCTAssertEqual(cards.count, 2, "the node's obDebtSettle deck shows exactly two swipeCards")

        XCTAssertEqual(cards[0].id, 0)
        XCTAssertEqual(cards[0].title, "Carry it forward")
        XCTAssertEqual(cards[0].icon, "clock")
        XCTAssertEqual(
            cards[0].value, "1,500 steps",
            "FitnessDebt's own worked example: 10K goal broken at 7K -> 1,500/day carried, the SAME figure fitnessExit's card 0 shows"
        )
        XCTAssertEqual(cards[0].subtitle, "Stays open. No deadline changes.")

        XCTAssertEqual(cards[1].id, 1)
        XCTAssertEqual(cards[1].title, "Give instead")
        XCTAssertEqual(cards[1].icon, "heart.fill")
        XCTAssertEqual(cards[1].value, "$25", "the giveInsteadValue parameter must land on card 1, unmodified")
        XCTAssertEqual(cards[1].subtitle, "Settled now, to a cause of your choosing.")
    }

    /// The per-card icon tint the authority node adds on top of
    /// `TitheSwipeDeck`'s otherwise AS-IS shape (Task 6 review: card shape
    /// confirmed byte-identical) — FIXED per card, independent of
    /// selection, unlike fitnessExit's two cards, which both use the
    /// selection-driven default (`iconColor`/`iconChipBackground` nil).
    /// MUTANT: drop either override (falls back to the selection-driven
    /// default) — dies.
    func testDeckCardsCarryTheNodesFixedPerCardIconTint() {
        let view = DebtSettleView(debt: makeDebt())
        let cards = view.deckCards(giveInsteadValue: "$25")

        XCTAssertEqual(cards[0].iconColor, TitheColors.flowCream.opacity(0.7),
                       "card 0: a neutral clock chip, matching node-obDebtSettle.html dc-tpl 151")
        XCTAssertEqual(cards[0].iconChipBackground, TitheColors.flowCream.opacity(0.1))

        XCTAssertEqual(cards[1].iconColor, TitheColors.cream,
                       "card 1: a cream heart chip, matching node-obDebtSettle.html dc-tpl 157")
        XCTAssertEqual(cards[1].iconChipBackground, TitheColors.cream.opacity(0.16))
    }

    // MARK: - Eyebrow (N = HomeView.daysCarried, the plan's own interface note)

    func testEyebrowUsesHomeViewsDaysCarried() {
        let debt = makeDebt(startDaysAgo: 14)
        let view = DebtSettleView(debt: debt)
        XCTAssertEqual(view.daysCarried, 14)
        XCTAssertEqual(CopyBank.Home.carriedDaysLabel(view.daysCarried), "carried 14 days")
    }

    // MARK: - "Carry it forward": real, complete, no mutation

    func testCarryItForwardOptionRoutesToDismiss() {
        XCTAssertEqual(DebtSettleView.route(for: .carryForward), .dismiss)
    }

    /// The plan's own RED test: choosing "Carry it forward" must leave
    /// `FitnessDebtManager.loadStoredDebt()` unchanged. `performCarryForward`
    /// is the named seam the confirm action calls for this option — this
    /// test proves it touches nothing in the store.
    func testPerformCarryForwardDoesNotMutateTheStoredDebt() {
        let suiteName = "DebtSettleViewTests.\(#function)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let debt = makeDebt()
        FitnessDebtManager.saveDebt(debt, defaults: defaults)

        DebtSettleView.performCarryForward(defaults: defaults)

        XCTAssertEqual(FitnessDebtManager.loadStoredDebt(defaults: defaults), debt,
                       "Carry it forward must not touch the persisted debt — it stays open, no deadline change")
    }

    // MARK: - "Give instead": the interim honest notice, never a real settlement

    func testGiveInsteadOptionRoutesToTheInterimNotice() {
        XCTAssertEqual(DebtSettleView.route(for: .giveInstead), .giveInsteadNotice)
    }

    /// States exactly what is true (a feature is incomplete), makes no
    /// money-movement promise, and hands back a working alternative in the
    /// same breath — J.1's exact instruction ("no dead end").
    func testGiveInsteadInterimNoticeCopyIsHonestAndOffersAWayBack() {
        XCTAssertEqual(
            CopyBank.DebtSettle.giveInsteadInterimNotice,
            "Settling this by giving to a cause is being finalized. Carry it forward keeps it open with no deadline change."
        )
        XCTAssertTrue(CopyBank.DebtSettle.giveInsteadInterimNotice.contains("Carry it forward"),
                     "the notice must name its own way back, in the same breath, not defer it to a separate screen")
        XCTAssertEqual(CopyBank.DebtSettle.carryItForwardFromNoticeCTA, "Carry it forward")
    }

    // MARK: - Headline (comp verbatim)

    func testHeadlineMatchesTheNode() {
        XCTAssertEqual(CopyBank.DebtSettle.headline, "Choose how to settle it.")
    }

    // MARK: - Mini settle-sheet copy (comp: settleSheetOpen)

    func testMiniSheetHeadlineTemplateMatchesTheComp() {
        XCTAssertEqual(CopyBank.DebtSettle.miniSheetHeadline(remaining: "1,500 steps"), "1,500 steps is open.")
    }

    func testMiniSheetRowCopyMatchesTheComp() {
        XCTAssertEqual(CopyBank.DebtSettle.keepAccruingTitle, "Keep it accruing")
        XCTAssertEqual(CopyBank.DebtSettle.keepAccruingCaption, "Nothing changes. It stays open.")
        XCTAssertEqual(CopyBank.DebtSettle.settleAnotherWayTitle, "Settle another way")
        XCTAssertEqual(CopyBank.DebtSettle.settleAnotherWayCaption, "Choose how, settled now.")
    }
}
