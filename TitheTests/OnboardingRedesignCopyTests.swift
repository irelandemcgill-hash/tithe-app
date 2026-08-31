import XCTest
@testable import Tithe

// MARK: - OnboardingRedesignCopyTests
//
// Pin home for the Onboarding Redesign slice's copy fixes (Task 1: theDeal
// headline — "the recorded miss"). Screen6C_TheDeal.swift shipped "Here's
// the deal." as a raw literal, never routed through CopyBank. feedback.md's
// locked vocabulary model (Aug 28, LOCKED section) and spec §3 ("Locked
// copy adoption") both settle on "Your Tithe." as the review-screen
// headline — the member-facing value noun capitalized per design-law.md's
// canonical vocabulary rule ("Tithe" always capitalized when it names the
// value, not the time period).

// MARK: - Task 1: theDeal headline

final class TheDealHeadlineCopyTests: XCTestCase {

    /// Verbatim pin — spec §3's locked string, quoted exactly.
    func testHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.TheDeal.headline, "Your Tithe.")
    }

    /// Capitalization check — design-law.md's canonical vocabulary rule:
    /// the member-facing "Tithe" is always capitalized when it names the
    /// value (as opposed to a generic lowercase use). The pre-redesign
    /// headline never used the word at all; this guards the new one from
    /// landing as the uncapitalized "tithe." the way two other onboarding
    /// surfaces briefly did (spec §3, "Future rail").
    func testHeadlineCapitalizesTheValueNoun() {
        XCTAssertTrue(
            CopyBank.TheDeal.headline.contains("Tithe"),
            "the value noun must appear, capitalized"
        )
        XCTAssertFalse(
            CopyBank.TheDeal.headline.contains(" tithe"),
            "a lowercase 'tithe' mid-string is the capitalization violation this pin exists to catch"
        )
    }

    /// The banned-vocabulary sweep (design-law.md: failure, winning/losing,
    /// punishment, fines, streaks, discipline, guilt, "owed"). A single
    /// two-word headline is a light sweep, but the mechanism is shared with
    /// every future addition to this file — see `OnboardingRedesignCopySupport`.
    func testHeadlineNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [CopyBank.TheDeal.headline],
            surface: "CopyBank.TheDeal"
        )
    }

    /// The mutant this test exists to kill: Screen6C_TheDeal.swift reverted
    /// to the raw "Here's the deal." literal instead of reading
    /// CopyBank.TheDeal.headline. A pin on the CopyBank string alone cannot
    /// catch that regression — the string would simply go unused — so this
    /// reads the source the way the compiler does (LinkFailureCopyTests'
    /// posture) and asserts the call site actually uses the CopyBank symbol.
    func testScreen6CUsesTheCopyBankHeadline() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6C_TheDeal.swift")
        XCTAssertTrue(
            source.contains("CopyBank.TheDeal.headline"),
            "Screen6C_TheDeal.swift's headline Text must read CopyBank.TheDeal.headline, not a raw literal"
        )
        XCTAssertFalse(
            source.contains("Here's the deal"),
            "the recorded-miss literal (\"Here's the deal.\") must not remain in Screen6C_TheDeal.swift"
        )
    }
}

// MARK: - Task 4: thesis / problem / tagline statement trio

/// Pins for the three screens rebuilt on `StatementScreen` (Task 4, spec
/// §3/§4). Verbatim copy pins + banned-vocabulary sweeps, same shape as
/// `TheDealHeadlineCopyTests` above, plus source-scan pins confirming each
/// screen actually renders through `StatementScreen`/`StatementHeadline`/
/// `StatementSub` and the `CopyBank` symbols (not a raw literal or the old
/// GhostPill/AppText chrome) — the same "reads the source the way the
/// compiler does" posture `testScreen6CUsesTheCopyBankHeadline` holds.
final class StatementTrioCopyTests: XCTestCase {

    // MARK: Thesis

    func testThesisHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Thesis.headline, "Your attention has a price.")
    }

    func testThesisCTAIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Thesis.cta, "Continue")
    }

    func testThesisCopyNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [CopyBank.Thesis.headline, CopyBank.Thesis.cta],
            surface: "CopyBank.Thesis"
        )
    }

    /// The mutant this guards: Screen1_Thesis.swift reverting to the
    /// shipped raw literals ("YOUR ATTENTION\nHAS A PRICE.", the dropped
    /// sub/eyebrow, or the "Begin" CTA) instead of the CopyBank symbols.
    func testScreen1UsesTheCopyBankThesisStrings() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen1_Thesis.swift")
        XCTAssertTrue(
            source.contains("StatementHeadline(CopyBank.Thesis.headline)"),
            "Screen1_Thesis.swift's headline must read CopyBank.Thesis.headline through StatementHeadline"
        )
        XCTAssertTrue(
            source.contains("CopyBank.Thesis.cta"),
            "Screen1_Thesis.swift's CTA must read CopyBank.Thesis.cta"
        )
        XCTAssertFalse(
            source.contains("YOUR ATTENTION") || source.contains("For once, you get to set it") ||
            source.contains("No account needed yet"),
            "the dropped shipped sub/eyebrow literals must not remain in Screen1_Thesis.swift"
        )
        XCTAssertTrue(
            source.contains("StatementScreen(slot: .welcomeBackdrop)"),
            "Screen1_Thesis.swift must compose through the shared StatementScreen scaffold, mounting welcomeBackdrop"
        )
    }

    // MARK: Problem

    func testProblemHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(
            CopyBank.Problem.headline,
            "Every app was designed by someone who profits when you stay."
        )
    }

    /// The screen's NEW sub line (spec §3: "problem gains its sub line") —
    /// this is the string the named mutant (dropping the sub) is meant to
    /// kill this test over.
    func testProblemSubIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Problem.sub, "They set the price. You have been paying it.")
    }

    func testProblemCTAIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Problem.cta, "Continue")
    }

    func testProblemCopyNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [CopyBank.Problem.headline, CopyBank.Problem.sub, CopyBank.Problem.cta],
            surface: "CopyBank.Problem"
        )
    }

    /// The mutant this guards (task's named mutant): Screen2_Problem.swift
    /// dropping its `StatementSub(CopyBank.Problem.sub)` line — this pin
    /// must die if the sub stops rendering.
    func testScreen2RendersBothTheHeadlineAndTheSubThroughCopyBank() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen2_Problem.swift")
        XCTAssertTrue(
            source.contains("StatementHeadline(CopyBank.Problem.headline)"),
            "Screen2_Problem.swift's headline must read CopyBank.Problem.headline through StatementHeadline"
        )
        XCTAssertTrue(
            source.contains("StatementSub(CopyBank.Problem.sub)"),
            "Screen2_Problem.swift must render CopyBank.Problem.sub through StatementSub — the screen's new sub line"
        )
        XCTAssertTrue(
            source.contains("CopyBank.Problem.cta"),
            "Screen2_Problem.swift's CTA must read CopyBank.Problem.cta"
        )
        XCTAssertFalse(
            source.contains("designed by someone\", color:") ||
            source.contains("who knows exactly what your attention is worth"),
            "the shipped two-headline-line literals must not remain in Screen2_Problem.swift"
        )
        XCTAssertTrue(
            source.contains("StatementScreen(slot: .problemBackdrop)"),
            "Screen2_Problem.swift must compose through the shared StatementScreen scaffold, mounting problemBackdrop"
        )
    }

    // MARK: Tagline

    func testTaglineHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Tagline.headline, "With Tithe, you get to set the price.")
    }

    func testTaglineCTAIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Tagline.cta, "Continue")
    }

    /// The capitalization law (design-law.md's canonical vocabulary rule,
    /// restated by `TheDealHeadlineCopyTests` above): the member-facing
    /// "Tithe" is always capitalized when it names the value.
    func testTaglineCapitalizesTheValueNoun() {
        XCTAssertTrue(CopyBank.Tagline.headline.contains("Tithe"))
        XCTAssertFalse(CopyBank.Tagline.headline.contains(" tithe"))
    }

    func testTaglineCopyNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [CopyBank.Tagline.headline, CopyBank.Tagline.cta],
            surface: "CopyBank.Tagline"
        )
    }

    /// The mutant this guards: Screen4_Tagline.swift reverting to the raw
    /// `AppText.displayTitle("With Tithe, you get to set the price.", ...)`
    /// literal instead of the CopyBank symbol, or losing the StatementScreen
    /// scaffold entirely.
    func testScreen4UsesTheCopyBankTaglineStrings() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen4_Tagline.swift")
        XCTAssertTrue(
            source.contains("StatementHeadline(CopyBank.Tagline.headline)"),
            "Screen4_Tagline.swift's headline must read CopyBank.Tagline.headline through StatementHeadline"
        )
        XCTAssertTrue(
            source.contains("CopyBank.Tagline.cta"),
            "Screen4_Tagline.swift's CTA must read CopyBank.Tagline.cta"
        )
        XCTAssertTrue(
            source.contains("StatementScreen(slot: .taglineBackdrop)"),
            "Screen4_Tagline.swift must compose through the shared StatementScreen scaffold, mounting taglineBackdrop"
        )
    }

    // MARK: Routing wiring kept (Screen Interrogation — advance/back untouched)

    /// The brief's own constraint: "routing/advance wiring kept." A source
    /// scan rather than a UI test (no renderer needed) — confirms the
    /// rebuilt bodies still call the SAME OnboardingState methods the
    /// shipped bodies called, not a new/parallel navigation path.
    func testAllThreeScreensStillCallStateAdvanceOnTheirCTA() throws {
        for path in [
            "Tithe/Screens/Screen1_Thesis.swift",
            "Tithe/Screens/Screen2_Problem.swift",
            "Tithe/Screens/Screen4_Tagline.swift",
        ] {
            let source = try OnboardingRedesignCopySupport.sourceFile(path)
            XCTAssertTrue(
                source.contains("state.advance()"),
                "\(path) must still call state.advance() — routing is unchanged by this task"
            )
        }
    }

    /// problem/tagline keep back navigation (`OnboardingScreen.showsBackButton`
    /// is true for both); thesis has none (`showsBackButton` false, and the
    /// node's own `back: false` agrees) — this pin distinguishes the two.
    func testProblemAndTaglineKeepBackNavigationButThesisHasNone() throws {
        let thesis = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen1_Thesis.swift")
        XCTAssertFalse(
            thesis.contains("state.goBack()"),
            "Screen1_Thesis is the onboarding entry screen — it must not call state.goBack()"
        )

        for path in ["Tithe/Screens/Screen2_Problem.swift", "Tithe/Screens/Screen4_Tagline.swift"] {
            let source = try OnboardingRedesignCopySupport.sourceFile(path)
            XCTAssertTrue(
                source.contains("state.goBack()"),
                "\(path) must keep its back-navigation call"
            )
        }
    }
}

// MARK: - Task 5: howItWorks / pathConcrete / theDeal (content-model corrections)

/// Pins for the three screens corrected onto the node's own content model
/// (Task 5, spec §3/§4): howItWorks drops the shipped Save/Move/Give path
/// cards for path-agnostic numbered steps, pathConcrete/theDeal gain
/// method-aware pure-function copy (`CopyBank.PathConcrete.sub(for:)` /
/// `CopyBank.TheDeal.cells(for:)`), tested directly for all three
/// `TitheMethod` cases — no render pass needed. Same dual posture as
/// `StatementTrioCopyTests`: verbatim pins + banned-vocab sweeps +
/// source-scan pins confirming each screen actually renders through the
/// scaffold/CopyBank symbols.
final class HowItWorksPathConcreteTheDealCopyTests: XCTestCase {

    // MARK: How It Works

    func testHowItWorksHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.HowItWorks.headline, "How it works.")
    }

    /// Verbatim, in order — the node's own three steps
    /// (`Tithe Prototype.dc.html`, case 'howItWorks').
    func testHowItWorksStepsArePinnedVerbatimInOrder() {
        XCTAssertEqual(
            CopyBank.HowItWorks.step1,
            "You choose the time you want back, and which apps it shields."
        )
        XCTAssertEqual(CopyBank.HowItWorks.step2, "Step away early and your Tithe moves.")
        XCTAssertEqual(
            CopyBank.HowItWorks.step3,
            "It goes where you decided, not back to the feed."
        )
    }

    func testHowItWorksCTAIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.HowItWorks.cta, "Continue")
    }

    func testHowItWorksCopyNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [CopyBank.HowItWorks.headline, CopyBank.HowItWorks.step1,
                 CopyBank.HowItWorks.step2, CopyBank.HowItWorks.step3, CopyBank.HowItWorks.cta],
            surface: "CopyBank.HowItWorks"
        )
    }

    /// CRITICAL PIN (the task's named mutant): howItWorks stays
    /// PATH-AGNOSTIC — it runs before the fork (`.redirect`), which is the
    /// screen that first teaches the member their three destinations (spec
    /// §7 refusal: "no screen teaches path names before the fork"). A
    /// word-boundary sweep, not a bare substring check, so step2's own
    /// legitimate "...your Tithe moves." does not false-positive against
    /// the banned "Move" token.
    func testHowItWorksNeverNamesAPath() {
        let surfaceText = [
            CopyBank.HowItWorks.headline, CopyBank.HowItWorks.step1,
            CopyBank.HowItWorks.step2, CopyBank.HowItWorks.step3, CopyBank.HowItWorks.cta,
        ]
        let bannedPathTokens: Set<String> = ["Save", "Move", "Give", "Future", "Fitness", "Philanthropy"]
        for text in surfaceText {
            let words = text.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }
            for word in words {
                XCTAssertFalse(
                    bannedPathTokens.contains(word),
                    "howItWorks must stay path-agnostic — \"\(word)\" names a path before the fork (in \"\(text)\")"
                )
            }
        }
        for phrase in TitheMethod.allCases.map(\.rawValue) {
            for text in surfaceText {
                XCTAssertFalse(
                    text.contains(phrase),
                    "howItWorks must not name a method (\"\(phrase)\") before the fork"
                )
            }
        }
    }

    /// The mutant this guards, read the way the compiler does: howItWorks
    /// re-adds the shipped SilverCard path rows (verb "Save"/"Move"/"Give")
    /// or reads `state.selectedMethod` — either would render a path name
    /// before the fork, which the CopyBank-level sweep above cannot catch
    /// on its own (the strings would simply go unused).
    func testScreen5BStaysPathAgnosticInSource() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen5B_HowItWorks.swift")
        for banned in ["SilverCard", "\"Save\"", "\"Move\"", "\"Give\"", "TitheMethod", "selectedMethod"] {
            XCTAssertFalse(
                source.contains(banned),
                "Screen5B_HowItWorks.swift must stay path-agnostic before the fork — found \"\(banned)\""
            )
        }
    }

    func testScreen5BUsesTheCopyBankHowItWorksStrings() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen5B_HowItWorks.swift")
        XCTAssertTrue(
            source.contains("StatementHeadline(CopyBank.HowItWorks.headline)"),
            "Screen5B_HowItWorks.swift's headline must read CopyBank.HowItWorks.headline through StatementHeadline"
        )
        for step in ["CopyBank.HowItWorks.step1", "CopyBank.HowItWorks.step2", "CopyBank.HowItWorks.step3"] {
            XCTAssertTrue(source.contains(step), "Screen5B_HowItWorks.swift must render \(step)")
        }
        XCTAssertTrue(
            source.contains("StatementStepsList"),
            "Screen5B_HowItWorks.swift must render its steps through StatementStepsList"
        )
        XCTAssertTrue(
            source.contains("CopyBank.HowItWorks.cta"),
            "Screen5B_HowItWorks.swift's CTA must read CopyBank.HowItWorks.cta"
        )
        XCTAssertTrue(
            source.contains("StatementScreen(slot: .howItWorksBackdrop)"),
            "Screen5B_HowItWorks.swift must compose through the shared StatementScreen scaffold, mounting howItWorksBackdrop"
        )
    }

    // MARK: Path Concrete

    func testPathConcreteHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.PathConcrete.headline, "Nothing is lost.")
    }

    func testPathConcreteCTAIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.PathConcrete.cta, "Continue")
    }

    /// Method-awareness, verified directly against the pure function for
    /// all three real paths — no render pass, no ViewInspector needed. Node
    /// verbatim (`Tithe Prototype.dc.html`, case 'pathConcrete').
    func testPathConcreteSubIsMethodAwareForAllThreePaths() {
        XCTAssertEqual(
            CopyBank.PathConcrete.sub(for: .future),
            "Twenty-five dollars leaves the feed and lands in your savings."
        )
        XCTAssertEqual(
            CopyBank.PathConcrete.sub(for: .wellbeing),
            "Step away early and the time is repaid in movement."
        )
        XCTAssertEqual(
            CopyBank.PathConcrete.sub(for: .cause),
            "Twenty-five dollars goes to the cause you name."
        )
    }

    /// Defensive-only branch (see `CopyBank.swift`'s doc comment on
    /// `PathConcrete.sub(for:)`): the fork's Continue CTA is disabled until
    /// a method is chosen, so this is never reachable in the shipped flow —
    /// still pinned so it fails loudly rather than crashing or going blank
    /// if that guarantee ever breaks.
    func testPathConcreteSubFallsBackSafelyWhenMethodIsNil() {
        XCTAssertEqual(CopyBank.PathConcrete.sub(for: nil), CopyBank.PathConcrete.sub(for: .future))
    }

    func testPathConcreteCopyNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [
                CopyBank.PathConcrete.headline, CopyBank.PathConcrete.cta,
                CopyBank.PathConcrete.sub(for: .future),
                CopyBank.PathConcrete.sub(for: .wellbeing),
                CopyBank.PathConcrete.sub(for: .cause),
            ],
            surface: "CopyBank.PathConcrete"
        )
    }

    /// The mutant this guards: Screen6B_PathConcrete.swift reverting to the
    /// shipped hand-rolled `headline`/`bodyLines` switches instead of the
    /// CopyBank pure function, or losing the StatementScreen scaffold.
    func testScreen6BUsesTheCopyBankPathConcreteStrings() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6B_PathConcrete.swift")
        XCTAssertTrue(
            source.contains("StatementHeadline(CopyBank.PathConcrete.headline)"),
            "Screen6B_PathConcrete.swift's headline must read CopyBank.PathConcrete.headline through StatementHeadline"
        )
        XCTAssertTrue(
            source.contains("StatementSub(CopyBank.PathConcrete.sub(for: state.selectedMethod))"),
            "Screen6B_PathConcrete.swift's sub must be method-aware, reading CopyBank.PathConcrete.sub(for:) through StatementSub"
        )
        XCTAssertTrue(
            source.contains("CopyBank.PathConcrete.cta"),
            "Screen6B_PathConcrete.swift's CTA must read CopyBank.PathConcrete.cta"
        )
        XCTAssertTrue(
            source.contains("StatementScreen(slot: .pathConcreteBackdrop)"),
            "Screen6B_PathConcrete.swift must compose through the shared StatementScreen scaffold, mounting pathConcreteBackdrop"
        )
    }

    // MARK: The Deal

    /// Task 1's headline pin, restated here only as a cross-check that this
    /// task did not disturb it (the CopyBank block itself is untouched —
    /// this task only ADDS `extension CopyBank.TheDeal`).
    func testTheDealHeadlineStillReadsTask1sPinUnchanged() {
        XCTAssertEqual(CopyBank.TheDeal.headline, "Your Tithe.")
    }

    func testTheDealCTAIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.TheDeal.cta, "Continue")
    }

    /// The fact-cell triplet, method-aware, verified directly against the
    /// pure function for all three real paths. Node verbatim
    /// (`Tithe Prototype.dc.html`, case 'theDeal').
    func testTheDealCellsAreMethodAwareForAllThreePaths() {
        XCTAssertEqual(CopyBank.TheDeal.cells(for: .future), [
            CopyBank.TheDeal.FactCellCopy(eyebrow: "You set the value", value: "$25"),
            CopyBank.TheDeal.FactCellCopy(eyebrow: "You move it", value: "Only if you end early"),
            CopyBank.TheDeal.FactCellCopy(eyebrow: "Tithe verifies", value: "And never touches your money"),
        ])
        XCTAssertEqual(CopyBank.TheDeal.cells(for: .wellbeing), [
            CopyBank.TheDeal.FactCellCopy(eyebrow: "You name the movement", value: "Before you start reclaiming"),
            CopyBank.TheDeal.FactCellCopy(eyebrow: "It is carried", value: "If you step away early"),
            CopyBank.TheDeal.FactCellCopy(eyebrow: "You deliver it", value: "On your own word"),
        ])
        XCTAssertEqual(CopyBank.TheDeal.cells(for: .cause), [
            CopyBank.TheDeal.FactCellCopy(eyebrow: "You set the value", value: "$25"),
            CopyBank.TheDeal.FactCellCopy(eyebrow: "You give it yourself", value: "Only if you end early"),
            CopyBank.TheDeal.FactCellCopy(eyebrow: "Tithe verifies", value: "And never touches your money"),
        ])
    }

    /// Every path's cell array is exactly three long — the "triplet" the
    /// brief and spec both name explicitly.
    func testTheDealAlwaysReturnsExactlyThreeCells() {
        for method in TitheMethod.allCases {
            XCTAssertEqual(CopyBank.TheDeal.cells(for: method).count, 3,
                            "\(method) must return exactly three fact cells")
        }
    }

    /// Defensive-only branch, same rationale as
    /// `testPathConcreteSubFallsBackSafelyWhenMethodIsNil`.
    func testTheDealCellsFallBackSafelyWhenMethodIsNil() {
        XCTAssertEqual(CopyBank.TheDeal.cells(for: nil), CopyBank.TheDeal.cells(for: .future))
    }

    func testTheDealCopyNeverUsesBannedVocabulary() {
        let allCellText = TitheMethod.allCases.flatMap { method in
            CopyBank.TheDeal.cells(for: method).flatMap { [$0.eyebrow, $0.value] }
        }
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [CopyBank.TheDeal.headline, CopyBank.TheDeal.cta] + allCellText,
            surface: "CopyBank.TheDeal"
        )
    }

    /// The mutant this guards: Screen6C_TheDeal.swift reverting to the
    /// shipped hand-rolled `terms`/`close` switches instead of the
    /// method-aware fact-cell function, or dropping the FactCell reuse for
    /// a bespoke row treatment (the brief's explicit instruction: "reuse
    /// that cell treatment").
    func testScreen6CReusesFactCellForTheCommitReviewGrammar() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6C_TheDeal.swift")
        XCTAssertTrue(
            source.contains("StatementHeadline(CopyBank.TheDeal.headline)"),
            "Screen6C_TheDeal.swift's headline must still read CopyBank.TheDeal.headline (Task 1's pin) through StatementHeadline"
        )
        XCTAssertTrue(
            source.contains("CopyBank.TheDeal.cells(for: state.selectedMethod)"),
            "Screen6C_TheDeal.swift's fact cells must be method-aware, reading CopyBank.TheDeal.cells(for:)"
        )
        XCTAssertTrue(
            source.contains("FactCell(eyebrow:"),
            "Screen6C_TheDeal.swift must reuse the commitReview precedent's FactCell component, not a bespoke row"
        )
        XCTAssertTrue(
            source.contains("TitheDark.ink.opacity(0.09)"),
            "Screen6C_TheDeal.swift must reuse the commitReview precedent's card background treatment"
        )
        XCTAssertTrue(
            source.contains("CopyBank.TheDeal.cta"),
            "Screen6C_TheDeal.swift's CTA must read CopyBank.TheDeal.cta"
        )
        XCTAssertTrue(
            source.contains("StatementScreen(slot: .theDealBackdrop)"),
            "Screen6C_TheDeal.swift must compose through the shared StatementScreen scaffold, mounting theDealBackdrop"
        )
        XCTAssertFalse(
            source.contains("Here's the deal"),
            "the recorded-miss literal must not regress back into Screen6C_TheDeal.swift"
        )
    }

    // MARK: Routing wiring kept (Screen Interrogation — advance/back untouched)

    /// The brief's own constraint: "routing/advance wiring kept." Same
    /// posture as `StatementTrioCopyTests.testAllThreeScreensStillCall
    /// StateAdvanceOnTheirCTA`.
    func testAllThreeScreensStillCallStateAdvanceOnTheirCTA() throws {
        for path in [
            "Tithe/Screens/Screen5B_HowItWorks.swift",
            "Tithe/Screens/Screen6B_PathConcrete.swift",
            "Tithe/Screens/Screen6C_TheDeal.swift",
        ] {
            let source = try OnboardingRedesignCopySupport.sourceFile(path)
            XCTAssertTrue(
                source.contains("state.advance()"),
                "\(path) must still call state.advance() — routing is unchanged by this task"
            )
        }
    }

    /// All three screens keep back navigation
    /// (`OnboardingScreen.showsBackButton` is true for all three — unlike
    /// `.thesis`, none of them is the entry screen or the audit).
    func testAllThreeScreensKeepBackNavigation() throws {
        for path in [
            "Tithe/Screens/Screen5B_HowItWorks.swift",
            "Tithe/Screens/Screen6B_PathConcrete.swift",
            "Tithe/Screens/Screen6C_TheDeal.swift",
        ] {
            let source = try OnboardingRedesignCopySupport.sourceFile(path)
            XCTAssertTrue(
                source.contains("state.goBack()"),
                "\(path) must keep its back-navigation call"
            )
        }
    }
}

// MARK: - Shared test-file plumbing

/// Non-test namespace so every task landing a pin in this file (this
/// slice's designated pin home, per the plan) can share the banned-
/// vocabulary sweep and source-locating helpers without XCTest trying to
/// run them as test cases. Mirrors `LinkFailureCopySupport` — duplicated
/// rather than shared, since there is no test-utilities target in this
/// project.
enum OnboardingRedesignCopySupport {

    /// design-law.md "Vocabulary (canonical)": "Banned language: failure,
    /// winning/losing, punishment, fines, streaks, discipline, guilt,
    /// 'owed'." Case-insensitive substring match — deliberately blunt, the
    /// same posture as LinkFailureCopySupport's sweep.
    static let bannedWords = [
        "failure", "fail", "winning", "losing", "punishment", "fine", "fines",
        "streak", "discipline", "guilt", "owed",
    ]

    static func assertNoBannedVocabulary(in strings: [String], surface: String,
                                          file: StaticString = #filePath, line: UInt = #line) {
        let joined = strings.joined(separator: " \u{2029} ").lowercased()
        for word in bannedWords {
            XCTAssertFalse(
                joined.contains(word),
                "\(surface) contains the banned word \"\(word)\" — member-facing copy must not say it",
                file: file, line: line
            )
        }
    }

    private enum SweepError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from):
                return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    /// Walks up from this file to the repo root (the directory holding
    /// Tithe.xcodeproj), then reads `relativePath` from there. Same
    /// approach as `LinkFailureCopySupport.sourceFile`.
    static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SweepError.rootNotFound(filePath)
    }
}
