import XCTest
@testable import Tithe

// MARK: - RedirectOrderTests
//
// Founder ruling R3 (.planning/DECISIONS-2026-08-09-surface-lane.md):
//
//     **Future → Fitness → Philanthropy governs EVERY surface** — reflective, choice,
//     onboarding, prose, pickers.
//
// The ruling had already been made once (build-23 walk, 2026-08-03) for the Settings
// method switcher, and the onboarding card list went on running Fitness-first under a
// comment annotating that order "(locked)". That is the failure this file exists to
// stop repeating: the order was recorded in four hand-maintained arrays and a
// paragraph of prose, with nothing holding them to each other.
//
// So the ruling now lives in ONE place — `TitheMethod`'s declaration order, which
// `allCases` inherits — and every surface that carries a list derives from it or is
// asserted against it here.
//
// WHAT THIS FILE CANNOT REACH. Prose is prose: `Screen3_SignIn`'s "Future, Fitness, or
// Philanthropy" is a string literal inside a view body with no seam, and is verified
// by reading it. Nothing here renders a screen, so "the cards appear in this order on
// a device" is also review's job; what is pinned is the DATA the screens iterate.
final class RedirectOrderTests: XCTestCase {

    // MARK: - The ruling, in one place

    /// The single source. Reordering these cases is what changes every derived
    /// surface below, and this is the assertion that says which order is correct.
    ///
    /// Safe to reorder, and checked rather than assumed: `TitheMethod`'s raw values
    /// are explicit strings, so persisted `selectedMethod` and `redirectMethod` values
    /// are indifferent to declaration order, and nothing in the app reads `allCases`
    /// by index.
    func testTitheMethodDeclarationOrderIsTheRuling() {
        XCTAssertEqual(TitheMethod.allCases, [.future, .wellbeing, .cause],
                       "R3: Future → Fitness → Philanthropy. Every list below derives from this one, so this is the assertion that fails first if the ruling is reversed by accident")
    }

    // MARK: - Onboarding

    /// The card list that was Fitness-first under a "(locked)" annotation while the
    /// Settings switcher one file down already ran Future-first.
    func testOnboardingPathCardsFollowTheRuling() {
        XCTAssertEqual(Screen6_Redirect.allCards.map(\.method), TitheMethod.allCases,
                       "the onboarding fork is the first place a member meets the three paths; it disagreeing with Settings is what the ruling was restated to end")
    }

    /// The card list's LABELS are the founder display labels, not the enum's raw
    /// values ("Your Future" / "Your Wellbeing" / "A Worthy Cause"). Asserted because
    /// the order test alone would pass against a list that had drifted into a fourth
    /// vocabulary.
    func testOnboardingPathCardTitlesUseTheFounderLabels() {
        for card in Screen6_Redirect.allCards {
            XCTAssertEqual(card.title,
                           CopyBank.Redesign.Onboarding.redirectLabel(for: card.method),
                           "the card for \(card.method) must use the founder label bank, not a locally-invented name")
        }
    }

    /// The primer before the fork. Each row IS a path, which is why `HowRow` carries
    /// the method — a test over the verbs alone would only be comparing one hardcoded
    /// list to another.
    func testHowItWorksRowsFollowTheRuling() {
        XCTAssertEqual(Screen5B_HowItWorks.rows.map(\.method), TitheMethod.allCases,
                       "the primer and the fork it leads into must present the paths in the same order; this screen ran Fitness-first")
    }

    // MARK: - Settings

    /// Already correct at ruling time — kept so it stays that way, and so the
    /// derivation from `allCases` is load-bearing rather than coincidental.
    func testSettingsMethodSwitcherFollowsTheRuling() {
        XCTAssertEqual(MethodSwitcherSheet.methods, TitheMethod.allCases)
    }

    // MARK: - Schedules

    /// The picker that carried a THIRD vocabulary ("Savings / Charity / Fitness") in
    /// its own order. Both halves are asserted: a fix that reordered the segments
    /// while leaving "Savings" in place would still send a member who chose "Future"
    /// in onboarding looking for a word that is not there.
    func testScheduleEditorRedirectPickerFollowsTheRulingAndTheFounderLabels() {
        XCTAssertEqual(ScheduleEditorView.redirectOptions.map(\.label),
                       TitheMethod.allCases.map { CopyBank.Redesign.Onboarding.redirectLabel(for: $0) },
                       "one label vocabulary, in the ruling's order")
    }

    /// The half of that picker the ruling must NOT change. `redirectMethod` on a
    /// persisted `FocusSchedule` stores the lowercase case name, and
    /// `ScheduleEditorView` branches on the literal "wellbeing" to decide whether to
    /// show the amount field. Deriving the tag from `TitheMethod.rawValue` would write
    /// "Your Future" into every schedule a member edits and silently orphan the ones
    /// already stored.
    func testScheduleEditorPickerTagsStayThePersistedCaseNames() {
        XCTAssertEqual(ScheduleEditorView.redirectOptions.map(\.tag),
                       ["future", "wellbeing", "cause"],
                       "these strings are persisted schedule data, not display text — reordering the enum may reorder them, but nothing may rename them")
    }
}
