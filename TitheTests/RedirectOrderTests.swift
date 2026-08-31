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

    /// RETARGETED (Onboarding Redesign Task 6, OB-3): the fork's shipped
    /// SilverCard feed (`Screen6_Redirect.allCards`/`PathCard`) is gone —
    /// replaced by three selection cells composited over the photograph
    /// (`Screen6_Redirect.cells`/`PathCell`). This is that same order pin,
    /// carried forward onto the new model — never deleted, per this file's
    /// own never-delete-a-pin discipline. `cells` is hand-ordered (not
    /// derived from `TitheMethod.allCases`), so THIS is the assertion a
    /// two-entry swap in that literal actually fails — see
    /// `OnboardingRedesignCopyTests.ForkCopyTests` for the same order pin
    /// re-stated as this task's own named mutant target.
    func testOnboardingPathCardsFollowTheRuling() {
        XCTAssertEqual(Screen6_Redirect.cells.map(\.method), TitheMethod.allCases,
                       "the onboarding fork is the first place a member meets the three paths; it disagreeing with Settings is what the ruling was restated to end")
    }

    /// The cell list's NAMES are the founder display labels, not the enum's raw
    /// values ("Your Future" / "Your Wellbeing" / "A Worthy Cause"). Asserted because
    /// the order test alone would pass against a list that had drifted into a fourth
    /// vocabulary.
    func testOnboardingPathCardTitlesUseTheFounderLabels() {
        for cell in Screen6_Redirect.cells {
            XCTAssertEqual(cell.name,
                           CopyBank.Redesign.Onboarding.redirectLabel(for: cell.method),
                           "the cell for \(cell.method) must use the founder label bank, not a locally-invented name")
        }
    }

    /// RETARGETED (Onboarding Redesign Task 5, spec §3/§4/§7): the primer no
    /// longer carries per-path rows at all. `Screen5B_HowItWorks.rows`/
    /// `HowRow` (the SilverCard list this test used to hold to the R3
    /// order) are gone — replaced by three path-agnostic numbered steps
    /// (`CopyBank.HowItWorks`), the content-model correction the recon doc
    /// flagged ("shipped names paths before the fork"). With no per-method
    /// list left on this screen, R3 no longer governs it; what this test
    /// pins instead is that fact — the primer names no method at all
    /// (spec §7 refusal: "no screen teaches path names before the fork").
    /// Fuller coverage (word-boundary sweep across headline/steps/CTA, plus
    /// a source-scan for the retired SilverCard/verb literals) lives in
    /// `HowItWorksPathConcreteYourTitheCopyTests.testHowItWorksNeverNamesAPath`
    /// / `.testScreen5BStaysPathAgnosticInSource`
    /// (`OnboardingRedesignCopyTests.swift`, this same task); this restates
    /// the DATA-level half of it in this file's own house style, so the
    /// "everything that carries a method list is order-correct" audit trail
    /// R3 established still accounts for this surface rather than silently
    /// dropping it.
    func testHowItWorksNoLongerCarriesAPerPathList() {
        let methodLabels = Set(TitheMethod.allCases.map(\.rawValue))
        let surfaceText = [
            CopyBank.HowItWorks.headline, CopyBank.HowItWorks.step1,
            CopyBank.HowItWorks.step2, CopyBank.HowItWorks.step3,
        ]
        for text in surfaceText {
            for label in methodLabels {
                XCTAssertFalse(
                    text.contains(label),
                    "the primer must not name a method (\"\(label)\") — Task 5 made it path-agnostic, ahead of the fork"
                )
            }
        }
    }

    // MARK: - Settings

    /// TAUTOLOGICAL TODAY, AND KEPT ANYWAY — stated plainly rather than dressed up.
    ///
    /// `MethodSwitcherSheet.methods` IS `TitheMethod.allCases`, so this asserts
    /// X == X and passes against any enum order, including a reversed one. It pins
    /// nothing about the ruling; `testTitheMethodDeclarationOrderIsTheRuling` does
    /// that.
    ///
    /// What it does pin is the DERIVATION. This list was a hand-written literal until
    /// R3, and the failure mode it guards is someone re-hardcoding it — at which
    /// point this test starts being able to fail, which is the whole point of leaving
    /// it here.
    func testSettingsMethodSwitcherDerivesItsOrderRatherThanRestatingIt() {
        XCTAssertEqual(MethodSwitcherSheet.methods, TitheMethod.allCases)
    }

    // MARK: - Schedules

    /// TAUTOLOGICAL TODAY, for the same reason as the switcher test above, and kept
    /// for the same reason: both sides of this comparison are built by mapping
    /// `redirectLabel` over `allCases`, so it passes against any enum order and
    /// cannot fail while the derivation holds.
    ///
    /// What it guards is the picker going back to hand-written segments. It carried a
    /// THIRD vocabulary ("Savings / Charity / Fitness") in its own order until R3, and
    /// a reviewer restoring literals — reordered but still saying "Savings" — is the
    /// regression that would make this test go red. The ORDER claim is
    /// `testTitheMethodDeclarationOrderIsTheRuling`'s; the LABEL claim is only as
    /// strong as `redirectLabel` itself, which is founder-owned copy.
    func testScheduleEditorRedirectPickerDerivesItsLabelsFromTheFounderBank() {
        XCTAssertEqual(ScheduleEditorView.redirectOptions.map(\.label),
                       TitheMethod.allCases.map { CopyBank.Redesign.Onboarding.redirectLabel(for: $0) },
                       "one label vocabulary, in the ruling's order")
    }

    /// The half of that picker the ruling must NOT rename. A schedule the EDITOR
    /// wrote stores the lowercase case name in `redirectMethod`, and
    /// `ScheduleEditorView` branches on the literal "wellbeing" to decide whether to
    /// show the amount field. Deriving the tag from `TitheMethod.rawValue` would write
    /// "Your Future" into every schedule a member edits and silently orphan the ones
    /// already stored.
    ///
    /// Unlike the two tests above this one is NOT tautological — the expectation is a
    /// literal, so it pins both the spellings and their order, and it fails against a
    /// reversed enum. That is deliberate: reordering the segments is a visible product
    /// change that should be made on purpose, and this is the test that makes someone
    /// look at the persisted strings while they do it.
    func testScheduleEditorPickerTagsStayThePersistedCaseNames() {
        XCTAssertEqual(ScheduleEditorView.redirectOptions.map(\.tag),
                       ["future", "wellbeing", "cause"],
                       "these strings are persisted schedule data, not display text — nothing may rename them, and reordering them is a change to be made deliberately rather than inherited")
    }
}
