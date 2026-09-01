import XCTest
@testable import Tithe

// MARK: - TitheSwipeDeckTests
//
// The shared swipe-deck component (Tabs & Surfaces Task 6) built for
// `FitnessExitDecisionView`'s DECISION state and designed for `obDebtSettle`
// (Task 4) to consume as-is. This file pins the one piece of interaction
// logic that is pure enough to test without hosting a view: the drag-settle
// threshold from the comp's `swipeUp` handler
// (`Tithe Prototype.dc.html`) — drag past 60pt moves one card, short of that
// snaps back.
final class TitheSwipeDeckTests: XCTestCase {

    // MARK: - Threshold pin (comp's swipeUp: `if (drag < -60) ... else if (drag > 60) ...`)

    func testDragPastNegativeThresholdAdvancesToTheNextCard() {
        XCTAssertEqual(
            TitheSwipeDeck.settledIndex(current: 0, dragWidth: -61, cardCount: 2, threshold: 60),
            1, "a leftward drag past the threshold advances toward the next card"
        )
    }

    func testDragPastPositiveThresholdReturnsToThePreviousCard() {
        XCTAssertEqual(
            TitheSwipeDeck.settledIndex(current: 1, dragWidth: 61, cardCount: 2, threshold: 60),
            0, "a rightward drag past the threshold returns to the previous card"
        )
    }

    /// The exact comp value (60), not merely "some positive number" — a
    /// mutant that widened or narrowed the threshold would still pass a test
    /// written only in terms of "past" and "short of".
    func testDragExactlyAtTheThresholdDoesNotSettle() {
        XCTAssertEqual(
            TitheSwipeDeck.settledIndex(current: 0, dragWidth: -60, cardCount: 2, threshold: 60),
            0, "the comp's own comparison is strict (`drag < -60`), so exactly -60 must NOT cross it"
        )
        XCTAssertEqual(
            TitheSwipeDeck.settledIndex(current: 1, dragWidth: 60, cardCount: 2, threshold: 60),
            1, "symmetric case: exactly +60 must NOT cross it either"
        )
    }

    func testAShortDragSnapsBackToTheSameCard() {
        XCTAssertEqual(
            TitheSwipeDeck.settledIndex(current: 0, dragWidth: -12, cardCount: 2, threshold: 60),
            0, "a drag short of the threshold is a no-op — the card the member was on stays selected"
        )
    }

    // MARK: - Bounds: a 2-card deck cannot advance past either end

    func testCannotAdvancePastTheLastCard() {
        XCTAssertEqual(
            TitheSwipeDeck.settledIndex(current: 1, dragWidth: -200, cardCount: 2, threshold: 60),
            1, "already on the last card — a further leftward drag has nowhere to go"
        )
    }

    func testCannotRetreatBeforeTheFirstCard() {
        XCTAssertEqual(
            TitheSwipeDeck.settledIndex(current: 0, dragWidth: 200, cardCount: 2, threshold: 60),
            0, "already on the first card — a further rightward drag has nowhere to go"
        )
    }

    // MARK: - §L.1 correction: accessibility label composition
    //
    // 2026-09-01. `cardView` no longer prints `card.title` as a visible
    // child (matching the All-Flows authority node's own card markup —
    // icon + big value + one caption line, name shown only via the
    // selected-name caption below the deck). That would silently drop the
    // title from VoiceOver's auto-combined accessibility content the
    // moment the `Text` stopped being a visible child, so `cardView`
    // switched to an explicit, hand-composed `.accessibilityLabel` via
    // this pure function instead of `.accessibilityElement(children:
    // .combine)`. Pinned here so a future edit that reintroduces `.combine`
    // (silently losing the title again) has a test to break.

    func testAccessibilityLabelStatesTitleFirstThenValueThenCaption() {
        let card = TitheSwipeDeckCard(id: 0, icon: "clock", title: "Carry it forward", value: "1,500 steps", subtitle: "Two days to deliver the movement.")
        XCTAssertEqual(
            TitheSwipeDeck.accessibilityLabel(for: card),
            "Carry it forward. 1,500 steps. Two days to deliver the movement."
        )
    }

    func testAccessibilityLabelOmitsTheValueSegmentWhenThereIsNoValue() {
        let card = TitheSwipeDeckCard(id: 0, icon: "clock", title: "A card", subtitle: "A caption.")
        XCTAssertEqual(
            TitheSwipeDeck.accessibilityLabel(for: card),
            "A card. A caption.",
            "no value means no dangling '. .' in the composed label"
        )
    }

    // MARK: - Tabs & Surfaces Task 4: per-card icon tint (default backward
    // compatibility)
    //
    // `TitheSwipeDeckCard` gained two optional fields (`iconColor`/
    // `iconChipBackground`, both nil by default) so obDebtSettle can adopt
    // the authority node's FIXED per-card icon chip while fitnessExit's
    // existing construction — which never passes them — is unaffected.
    // This pins the default itself: a construction that omits the new
    // parameters must produce `nil` for both, which is what makes
    // `cardView`'s fallback to the pre-existing selection-driven tinting
    // still fire for fitnessExit's two cards.

    func testCardsConstructedWithoutTheNewParametersDefaultToNilTint() {
        let card = TitheSwipeDeckCard(id: 0, icon: "clock", title: "Carry it forward", value: "1,500 steps", subtitle: "Two days to deliver the movement.")
        XCTAssertNil(card.iconColor, "fitnessExit's existing construction must still default to the selection-driven tint")
        XCTAssertNil(card.iconChipBackground)
    }

    func testCardsCanOverrideTheTintIndependentlyOfSelection() {
        let card = TitheSwipeDeckCard(
            id: 1, icon: "heart.fill", title: "Give instead", value: "$25",
            subtitle: "Settled now, to a cause of your choosing.",
            iconColor: TitheColors.cream, iconChipBackground: TitheColors.cream.opacity(0.16)
        )
        XCTAssertEqual(card.iconColor, TitheColors.cream)
        XCTAssertEqual(card.iconChipBackground, TitheColors.cream.opacity(0.16))
    }
}
