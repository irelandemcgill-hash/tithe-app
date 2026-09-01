import XCTest
@testable import Tithe

// MARK: - OnboardingRedesignCopyTests
//
// Pin home for the Onboarding Redesign slice's copy fixes (Task 1: theDeal
// headline — "the recorded miss"). Screen6C_YourTithe.swift shipped "Here's
// the deal." as a raw literal, never routed through CopyBank. feedback.md's
// locked vocabulary model (Aug 28, LOCKED section) and spec §3 ("Locked
// copy adoption") both settle on "Your Tithe." as the review-screen
// headline — the member-facing value noun capitalized per design-law.md's
// canonical vocabulary rule ("Tithe" always capitalized when it names the
// value, not the time period).

// MARK: - Task 1: theDeal headline

final class YourTitheHeadlineCopyTests: XCTestCase {

    /// Verbatim pin — spec §3's locked string, quoted exactly.
    func testHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.YourTithe.headline, "Your Tithe.")
    }

    /// Capitalization check — design-law.md's canonical vocabulary rule:
    /// the member-facing "Tithe" is always capitalized when it names the
    /// value (as opposed to a generic lowercase use). The pre-redesign
    /// headline never used the word at all; this guards the new one from
    /// landing as the uncapitalized "tithe." the way two other onboarding
    /// surfaces briefly did (spec §3, "Future rail").
    func testHeadlineCapitalizesTheValueNoun() {
        XCTAssertTrue(
            CopyBank.YourTithe.headline.contains("Tithe"),
            "the value noun must appear, capitalized"
        )
        XCTAssertFalse(
            CopyBank.YourTithe.headline.contains(" tithe"),
            "a lowercase 'tithe' mid-string is the capitalization violation this pin exists to catch"
        )
    }

    /// The banned-vocabulary sweep (design-law.md: failure, winning/losing,
    /// punishment, fines, streaks, discipline, guilt, "owed"). A single
    /// two-word headline is a light sweep, but the mechanism is shared with
    /// every future addition to this file — see `OnboardingRedesignCopySupport`.
    func testHeadlineNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [CopyBank.YourTithe.headline],
            surface: "CopyBank.YourTithe"
        )
    }

    /// The mutant this test exists to kill: Screen6C_YourTithe.swift reverted
    /// to the raw "Here's the deal." literal instead of reading
    /// CopyBank.YourTithe.headline. A pin on the CopyBank string alone cannot
    /// catch that regression — the string would simply go unused — so this
    /// reads the source the way the compiler does (LinkFailureCopyTests'
    /// posture) and asserts the call site actually uses the CopyBank symbol.
    func testScreen6CUsesTheCopyBankHeadline() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6C_YourTithe.swift")
        XCTAssertTrue(
            source.contains("CopyBank.YourTithe.headline"),
            "Screen6C_YourTithe.swift's headline Text must read CopyBank.YourTithe.headline, not a raw literal"
        )
        XCTAssertFalse(
            source.contains("Here's the deal"),
            "the recorded-miss literal (\"Here's the deal.\") must not remain in Screen6C_YourTithe.swift"
        )
    }
}

// MARK: - Task 4: thesis / problem / tagline statement trio

/// Pins for the three screens rebuilt on `StatementScreen` (Task 4, spec
/// §3/§4). Verbatim copy pins + banned-vocabulary sweeps, same shape as
/// `YourTitheHeadlineCopyTests` above, plus source-scan pins confirming each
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
    /// restated by `YourTitheHeadlineCopyTests` above): the member-facing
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
/// `CopyBank.YourTithe.cells(for:)`), tested directly for all three
/// `TitheMethod` cases — no render pass needed. Same dual posture as
/// `StatementTrioCopyTests`: verbatim pins + banned-vocab sweeps +
/// source-scan pins confirming each screen actually renders through the
/// scaffold/CopyBank symbols.
final class HowItWorksPathConcreteYourTitheCopyTests: XCTestCase {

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

    // MARK: Your Tithe

    /// Task 1's headline pin, restated here only as a cross-check that this
    /// task did not disturb it (the CopyBank block itself is untouched —
    /// this task only ADDS `extension CopyBank.YourTithe`).
    func testYourTitheHeadlineStillReadsTask1sPinUnchanged() {
        XCTAssertEqual(CopyBank.YourTithe.headline, "Your Tithe.")
    }

    func testYourTitheCTAIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.YourTithe.cta, "Continue")
    }

    /// Font retarget pin (Task 18(b), §L.1/§L.2, 2026-09-01): a primary
    /// filled pill, verified against `node-theDeal.html`
    /// (`data-dc-tpl="261"`, `font-weight:700;font-size:17px;
    /// letter-spacing:0.02em`). Source-scan, same posture as
    /// `testScreen6CUsesTheCopyBankHeadline` above — the mutant this
    /// guards is reverting the CTA's font back to `ctaLabel15`.
    func testYourTitheCTAUsesCtaLabel17() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6C_YourTithe.swift")
        XCTAssertTrue(
            source.contains(".font(TitheType.ctaLabel17)"),
            "Screen6C_YourTithe's continue CTA must render through ctaLabel17 (Task 18(b))"
        )
        XCTAssertTrue(
            source.contains(".tracking(TitheType.Tracking.ctaLabel17)"),
            "Screen6C_YourTithe's continue CTA must carry the ctaLabel17 tracking modifier"
        )
    }

    /// The fact-cell triplet, method-aware, verified directly against the
    /// pure function for all three real paths. Node verbatim
    /// (`Tithe Prototype.dc.html`, case 'theDeal').
    func testYourTitheCellsAreMethodAwareForAllThreePaths() {
        XCTAssertEqual(CopyBank.YourTithe.cells(for: .future), [
            CopyBank.YourTithe.FactCellCopy(eyebrow: "You set the value", value: "$25"),
            CopyBank.YourTithe.FactCellCopy(eyebrow: "You move it", value: "Only if you end early"),
            CopyBank.YourTithe.FactCellCopy(eyebrow: "Tithe verifies", value: "And never touches your money"),
        ])
        XCTAssertEqual(CopyBank.YourTithe.cells(for: .wellbeing), [
            CopyBank.YourTithe.FactCellCopy(eyebrow: "You name the movement", value: "Before you start reclaiming"),
            CopyBank.YourTithe.FactCellCopy(eyebrow: "It is carried", value: "If you step away early"),
            CopyBank.YourTithe.FactCellCopy(eyebrow: "You deliver it", value: "On your own word"),
        ])
        XCTAssertEqual(CopyBank.YourTithe.cells(for: .cause), [
            CopyBank.YourTithe.FactCellCopy(eyebrow: "You set the value", value: "$25"),
            CopyBank.YourTithe.FactCellCopy(eyebrow: "You give it yourself", value: "Only if you end early"),
            CopyBank.YourTithe.FactCellCopy(eyebrow: "Tithe verifies", value: "And never touches your money"),
        ])
    }

    /// Every path's cell array is exactly three long — the "triplet" the
    /// brief and spec both name explicitly.
    func testYourTitheAlwaysReturnsExactlyThreeCells() {
        for method in TitheMethod.allCases {
            XCTAssertEqual(CopyBank.YourTithe.cells(for: method).count, 3,
                            "\(method) must return exactly three fact cells")
        }
    }

    /// Defensive-only branch, same rationale as
    /// `testPathConcreteSubFallsBackSafelyWhenMethodIsNil`.
    func testYourTitheCellsFallBackSafelyWhenMethodIsNil() {
        XCTAssertEqual(CopyBank.YourTithe.cells(for: nil), CopyBank.YourTithe.cells(for: .future))
    }

    func testYourTitheCopyNeverUsesBannedVocabulary() {
        let allCellText = TitheMethod.allCases.flatMap { method in
            CopyBank.YourTithe.cells(for: method).flatMap { [$0.eyebrow, $0.value] }
        }
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [CopyBank.YourTithe.headline, CopyBank.YourTithe.cta] + allCellText,
            surface: "CopyBank.YourTithe"
        )
    }

    /// The mutant this guards: Screen6C_YourTithe.swift reverting to the
    /// shipped hand-rolled `terms`/`close` switches instead of the
    /// method-aware fact-cell function, or dropping the FactCell reuse for
    /// a bespoke row treatment (the brief's explicit instruction: "reuse
    /// that cell treatment").
    func testScreen6CReusesFactCellForTheCommitReviewGrammar() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6C_YourTithe.swift")
        XCTAssertTrue(
            source.contains("StatementHeadline(CopyBank.YourTithe.headline)"),
            "Screen6C_YourTithe.swift's headline must still read CopyBank.YourTithe.headline (Task 1's pin) through StatementHeadline"
        )
        XCTAssertTrue(
            source.contains("CopyBank.YourTithe.cells(for: state.selectedMethod)"),
            "Screen6C_YourTithe.swift's fact cells must be method-aware, reading CopyBank.YourTithe.cells(for:)"
        )
        XCTAssertTrue(
            source.contains("FactCell(eyebrow:"),
            "Screen6C_YourTithe.swift must reuse the commitReview precedent's FactCell component, not a bespoke row"
        )
        XCTAssertTrue(
            source.contains("TitheDark.ink.opacity(0.09)"),
            "Screen6C_YourTithe.swift must reuse the commitReview precedent's card background treatment"
        )
        XCTAssertTrue(
            source.contains("CopyBank.YourTithe.cta"),
            "Screen6C_YourTithe.swift's CTA must read CopyBank.YourTithe.cta"
        )
        XCTAssertTrue(
            source.contains("StatementScreen(slot: .theDealBackdrop)"),
            "Screen6C_YourTithe.swift must compose through the shared StatementScreen scaffold, mounting theDealBackdrop"
        )
        XCTAssertFalse(
            source.contains("Here's the deal"),
            "the recorded-miss literal must not regress back into Screen6C_YourTithe.swift"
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
            "Tithe/Screens/Screen6C_YourTithe.swift",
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
            "Tithe/Screens/Screen6C_YourTithe.swift",
        ] {
            let source = try OnboardingRedesignCopySupport.sourceFile(path)
            XCTAssertTrue(
                source.contains("state.goBack()"),
                "\(path) must keep its back-navigation call"
            )
        }
    }
}

// MARK: - Task 6: the fork (cells over photograph, OB-3)

/// Pins for the fork's rebuild (spec §2 OB-3 / §3): three selection cells
/// composited over `forkBackdrop`, replacing the shipped SilverCard feed.
/// Same dual posture as the earlier task classes in this file: verbatim
/// copy pins + a banned-vocab sweep + source-scan pins confirming
/// `Screen6_Redirect` actually renders through the CopyBank/statement-
/// component symbols this task specifies, not a raw literal or a
/// regression back to the retired `SilverCard`/`AppColor.mist` chrome.
final class ForkCopyTests: XCTestCase {

    // MARK: Verbatim copy

    func testForkHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Fork.headline, "What do you value?")
    }

    func testForkSubIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Fork.sub, "This sets where your Tithe goes. You can change it later.")
    }

    func testForkCTAIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Fork.cta, "Continue")
    }

    /// Verbatim per method — the fitness line is also the Aug 30 audit's
    /// own routed string (I.3, `.planning/SPEC-DELTA-REGISTER-2026-08-11.md`).
    func testForkCellLinesArePinnedVerbatimPerMethod() {
        XCTAssertEqual(CopyBank.Fork.line(for: .future),
                       "Your Tithe invests into your own financial future.")
        XCTAssertEqual(CopyBank.Fork.line(for: .wellbeing),
                       "Your Tithe is repaid in movement.")
        XCTAssertEqual(CopyBank.Fork.line(for: .cause),
                       "Your Tithe goes to a worthy cause.")
    }

    func testForkCopyNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [CopyBank.Fork.headline, CopyBank.Fork.sub, CopyBank.Fork.cta]
                + TitheMethod.allCases.map(CopyBank.Fork.line(for:)),
            surface: "CopyBank.Fork"
        )
    }

    // MARK: Cell order (this task's named mutant)

    /// THE ORDER PIN. R3: Future -> Fitness -> Philanthropy. A literal
    /// array, not a derivation from `TitheMethod.allCases` — `Screen6_
    /// Redirect.cells` is hand-ordered on purpose (see that file's own
    /// comment) so a two-entry swap in that literal is a real, catchable
    /// mutant: this test dies, `RedirectOrderTests.
    /// testOnboardingPathCardsFollowTheRuling` (retargeted, same task) also
    /// dies, and no other test in the suite would catch it on its own.
    func testForkCellsAreInFutureFitnessPhilanthropyOrder() {
        XCTAssertEqual(
            Screen6_Redirect.cells.map(\.method),
            [.future, .wellbeing, .cause],
            "R3: Future -> Fitness -> Philanthropy — a swap here is this task's named mutant"
        )
    }

    /// The DATA half of content correctness: each cell's `line` derives
    /// from `CopyBank.Fork.line(for:)` for its OWN method, not a copy-paste
    /// off a neighboring cell (a swap-adjacent mutant the order pin above
    /// would not itself catch, since it only reads `\.method`).
    func testScreen6RedirectCellsCarryTheRightLineForTheirOwnMethod() {
        for cell in Screen6_Redirect.cells {
            XCTAssertEqual(cell.line, CopyBank.Fork.line(for: cell.method),
                           "the \(cell.method) cell must carry ITS OWN locked line")
        }
    }

    // MARK: Source-scan (grammar + wiring)

    /// OB-3: cells over the photograph, mounted DIRECTLY through
    /// `EditorialImageView` — not the shared `StatementScreen` scaffold
    /// (that scaffold's own file-header refusal names this exact screen).
    func testScreen6RedirectMountsForkBackdropDirectlyNotThroughStatementScreen() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6_Redirect.swift")
        XCTAssertTrue(
            source.contains("EditorialImageView(slot: .forkBackdrop)"),
            "Screen6_Redirect.swift must mount forkBackdrop through EditorialImageView directly"
        )
        XCTAssertFalse(
            source.contains("StatementScreen(slot:"),
            "the fork does NOT go through the StatementScreen scaffold (OB-3, StatementScreen.swift's own refusal)"
        )
    }

    /// The headline/sub pair still renders through the shared statement
    /// components — the node's own `stmt` derivation puts this node in
    /// that family for exactly those two lines (see Screen6_Redirect.swift's
    /// file header for the derivation).
    func testScreen6RedirectRendersHeadlineAndSubThroughStatementComponents() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6_Redirect.swift")
        XCTAssertTrue(source.contains("StatementHeadline(CopyBank.Fork.headline)"))
        XCTAssertTrue(source.contains("StatementSub(CopyBank.Fork.sub)"))
    }

    /// selectedMethod WRITE PATH, unchanged: a cell tap writes
    /// `state.selectedMethod` directly, same as the shipped SilverCard feed
    /// did — no parallel state store, no intermediate transform.
    func testScreen6RedirectCellTapWritesSelectedMethodDirectly() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6_Redirect.swift")
        XCTAssertTrue(
            source.contains("state.selectedMethod = cell.method"),
            "a cell tap must write state.selectedMethod directly — the same write path the shipped screen used"
        )
        XCTAssertTrue(
            source.contains("TitheHaptics.selection()"),
            "cell selection must keep the shipped haptic"
        )
    }

    /// Continue stays gated on a chosen path and calls the same
    /// `state.advance()` the shipped screen's SolidPill called — never an
    /// unconditional advance.
    func testScreen6RedirectContinueCTAGatesOnSelectedMethodAndCallsAdvance() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6_Redirect.swift")
        XCTAssertTrue(
            source.contains("isEnabled: state.selectedMethod != nil"),
            "Continue must stay disabled until a path is chosen — same gate the shipped SolidPill held"
        )
        XCTAssertTrue(
            source.contains("state.advance()"),
            "Continue must call state.advance() — routing is unchanged by this task"
        )
    }

    func testScreen6RedirectBackButtonCallsGoBack() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6_Redirect.swift")
        XCTAssertTrue(
            source.contains("state.goBack()"),
            "Screen6_Redirect.swift must keep its back-navigation call"
        )
    }

    /// The savings kill-switch filter (`launchConfig.savingsEnabled`) is
    /// existing product behavior this rebuild must carry forward, not drop
    /// silently — the shipped screen's `cards` computed property held the
    /// same filter.
    func testScreen6RedirectPreservesTheSavingsKillSwitchFilter() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6_Redirect.swift")
        XCTAssertTrue(
            source.contains("launchConfig.savingsEnabled"),
            "the Future cell must stay gated on the savings launch flag, same as the shipped screen"
        )
    }

    // MARK: AX5 reachability (source-scan, StatementScreen convention)
    //
    // The fork does NOT inherit StatementScreen's own AX5 ScrollView
    // fallback for free (it does not go through that scaffold) — and it
    // carries MORE content above its CTA than any StatementScreen consumer
    // (a sub line plus three cells), so it is MORE exposed to the
    // 2026-07-06 QA finding's clipping bug, not less. Same posture as
    // `StatementScreenTests.testStatementScreenBranchesOnAccessibility
    // SizeIntoAScrollView`.

    func testScreen6RedirectBranchesOnAccessibilitySizeIntoAScrollView() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6_Redirect.swift")
        XCTAssertTrue(
            source.contains("dynamicTypeSize.isAccessibilitySize"),
            "Screen6_Redirect must branch on dynamicTypeSize.isAccessibilitySize (AX5 reachability fallback)"
        )
        XCTAssertTrue(
            source.contains("private var accessibilityLayout: some View {") &&
            source.range(of: "private var accessibilityLayout: some View \\{[^}]*ScrollView", options: .regularExpression) != nil,
            "Screen6_Redirect's accessibility branch must wrap content in a ScrollView so the CTA and all three cells stay reachable at AX5"
        )
    }

    /// The three cells and the CTA must reach the AX5 branch too — a
    /// screen that read `contentColumn`/`continueCTA` only in the standard
    /// layout (and duplicated a stale copy in the accessibility one) would
    /// silently drift the two branches apart.
    func testScreen6RedirectAccessibilityLayoutReusesTheSameContentAndCTA() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen6_Redirect.swift")
        guard let range = source.range(
            of: "(?s)private var accessibilityLayout: some View \\{.*",
            options: [.regularExpression]
        ) else {
            XCTFail("Screen6_Redirect must declare an accessibilityLayout")
            return
        }
        XCTAssertTrue(source[range].contains("contentColumn"), "the accessibility layout must reuse contentColumn, not a duplicated copy")
        XCTAssertTrue(source[range].contains("continueCTA"), "the accessibility layout must reuse continueCTA, not a duplicated copy")
    }
}

// MARK: - Task 7: audit restyle + the WANTS question (spec §2 items
// 2/(carried), §3, §4 item 2)

/// Same dual posture as every earlier task class in this file: verbatim
/// copy pins + a banned-vocab sweep + source-scan pins confirming
/// `AuditFlowView` actually renders through `CopyBank.Audit`/`AuditContent.
/// wants`/the TitheDark components this task specifies, not a raw literal
/// or a regression back to the retired `AppColor`/`AppFont` chrome.
final class AuditFlowCopyTests: XCTestCase {

    // MARK: Verbatim copy

    func testAuditIntroHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Audit.introHeadline, "Before you set your Tithe, an audit.")
    }

    func testAuditIntroSubIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Audit.introSub, "Four questions about where your attention already goes.")
    }

    func testAuditIntroCTAIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Audit.introCTA, "Begin")
    }

    /// Controller ruling from Task 7's review (task-8-brief.md STEP 0):
    /// `CopyBank.Audit.introSkip` was previously covered only by the
    /// banned-vocab sweep below (`testAuditCopyNeverUsesBannedVocabulary`),
    /// never by an exact-match assertion of its own — a rename or a
    /// reword could pass that sweep silently. This pins the string itself.
    func testAuditIntroSkipIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Audit.introSkip, "Skip the audit")
    }

    func testAuditPlatformsHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Audit.platformsHeadline, "Which of these takes the most?")
    }

    func testAuditPlatformsSubIsPinnedVerbatimAllThatApply() {
        XCTAssertEqual(CopyBank.Audit.platformsSub, "All that apply.")
    }

    /// The RATE_OPTS ruling's visible half — the headline adopts the
    /// node's locked copy even though the ratings ENGINE stays unchanged
    /// (`CopyBank.Audit`'s own doc comment carries the full ruling).
    func testAuditRatingsHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Audit.ratingsHeadline, "What did it give back?")
    }

    func testAuditWantsHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Audit.wantsHeadline, "What do you want back?")
    }

    func testAuditWantsSubIsPinnedVerbatimAllThatApply() {
        XCTAssertEqual(CopyBank.Audit.wantsSub, "All that apply.")
    }

    func testAuditNotedHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Audit.notedHeadline, "Noted.")
    }

    func testAuditNotedNeutralSubIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Audit.notedNeutralSub, "Nothing is set yet. You set your own Tithe.")
    }

    func testAuditCopyNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [
                CopyBank.Audit.introHeadline, CopyBank.Audit.introSub, CopyBank.Audit.introCTA,
                CopyBank.Audit.introSkip, CopyBank.Audit.platformsHeadline, CopyBank.Audit.platformsSub,
                CopyBank.Audit.ratingsHeadline, CopyBank.Audit.verdictWorthIt, CopyBank.Audit.verdictNotSure,
                CopyBank.Audit.verdictNotWorthIt, CopyBank.Audit.wantsHeadline, CopyBank.Audit.wantsSub,
                CopyBank.Audit.notedHeadline, CopyBank.Audit.notedNeutralSub, CopyBank.Audit.cta,
                CopyBank.Audit.skip,
            ] + AuditContent.wants,
            surface: "CopyBank.Audit"
        )
    }

    // MARK: Task 13 — ratings capsule labels (register K.5)

    /// Node verbatim (`Tithe Prototype.dc.html`'s RATE_OPTS constant,
    /// entry `['worth','Worth it']`).
    func testAuditVerdictWorthItLabelIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Audit.verdictWorthIt, "Worth it")
    }

    /// Node verbatim (RATE_OPTS entry `['unsure','Not sure']`).
    func testAuditVerdictNotSureLabelIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Audit.verdictNotSure, "Not sure")
    }

    /// Node verbatim (RATE_OPTS entry `['no','Not worth it']`).
    func testAuditVerdictNotWorthItLabelIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Audit.verdictNotWorthIt, "Not worth it")
    }

    // MARK: WANTS data (persistence-key pin — same discipline
    // AuditResultStoreTests holds for platforms/commitments)

    func testAuditContentWantsListIsPinnedVerbatimInOrder() {
        XCTAssertEqual(
            AuditContent.wants,
            ["My mornings", "Evenings at home", "Focus at work", "Time with people"],
            "AuditResult.wants is keyed by these exact display strings, in this exact order — a rename or reorder orphans a saved audit's wants"
        )
    }

    func testWantsEchoPhraseMapCoversEveryWant() {
        for want in AuditContent.wants {
            XCTAssertNotNil(AuditContent.wantsEchoPhrase[want], "every want must have an echo phrase, or notedEchoLine silently falls back to the raw label")
        }
    }

    func testWantsEchoPhraseMapIsPinnedVerbatim() {
        XCTAssertEqual(AuditContent.wantsEchoPhrase, [
            "My mornings": "your mornings",
            "Evenings at home": "your evenings at home",
            "Focus at work": "your focus at work",
            "Time with people": "time with people",
        ])
    }

    // MARK: Source-scan (grammar + wiring)

    func testAuditFlowViewWantsStepUsesCopyBankHeadlineAndSub() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/AuditFlowView.swift")
        XCTAssertTrue(source.contains("StatementHeadline(CopyBank.Audit.wantsHeadline)"))
        XCTAssertTrue(source.contains("StatementSub(CopyBank.Audit.wantsSub)"))
    }

    /// The WANTS answer is persisted in CANONICAL order (`orderedWants`),
    /// never the raw `Set` — a `Set<String>` has no stable order, so saving
    /// it directly would make `notedEchoLine`'s sentence non-deterministic
    /// across runs for the exact same selection.
    func testAuditFlowViewSavesWantsInCanonicalOrder() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/AuditFlowView.swift")
        XCTAssertTrue(
            source.contains("wants: orderedWants"),
            "AuditResult must be saved with orderedWants (canonical order), not the raw selectedWants Set"
        )
    }

    /// The commitments field is saved EMPTY going forward — this step no
    /// longer collects that answer (spec §4 item 2's replacement, not an
    /// addition alongside it).
    func testAuditFlowViewSavesCommitmentsEmptyGoingForward() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/AuditFlowView.swift")
        XCTAssertTrue(
            source.contains("commitments: [],"),
            "the WANTS step's save call must write commitments EMPTY (the field is frozen for legacy history, not newly collected)"
        )
        XCTAssertFalse(
            source.contains("commitments: commitments,"),
            "the old local `commitments` Set/checklist must not be saved any longer — the step collects wants now"
        )
    }

    func testAuditFlowViewNotedStepMountsAuditNotedBackdropThroughStatementScreen() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/AuditFlowView.swift")
        XCTAssertTrue(
            source.contains("StatementScreen(slot: .auditNotedBackdrop)"),
            "notedStep must mount auditNotedBackdrop through the shared StatementScreen scaffold"
        )
    }

    func testAuditFlowViewNotedStepRendersTheEchoLineThroughTheBuilder() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/AuditFlowView.swift")
        XCTAssertTrue(
            source.contains("StatementSub(Self.notedEchoLine(for: orderedWants))"),
            "notedStep's sub line must come from the pure echo-builder, not an inline literal"
        )
    }

    /// The retake wiring: restoring a saved audit must restore `wants`,
    /// the same way it already restores `ratings`/`selectedPlatforms` — the
    /// "retake flow follows the same question change" (spec §4 item 2).
    func testAuditFlowViewRestoresWantsFromTheSavedResult() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/AuditFlowView.swift")
        XCTAssertTrue(
            source.contains("selectedWants = Set(saved.wants)"),
            "restoreIfNeeded() must hydrate selectedWants from the saved audit's wants"
        )
    }

    /// Every restyled step must be off the retired AppColor/AppFont/AppText
    /// chrome (Task 4's migration precedent) — a source-level guard against
    /// a stray light-token creeping back in.
    func testAuditFlowViewCarriesNoLegacyLightTokens() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/AuditFlowView.swift")
        // AuditMistGround's own preserved definition (still used by OTHER
        // screens) legitimately references AppColor internally — scope the
        // sweep to code OUTSIDE that one declaration by checking for the
        // specific legacy call patterns the steps used to use, not a blunt
        // "contains AppColor anywhere in the file" (which would also flag
        // AuditMistGround's own body).
        XCTAssertFalse(source.contains("AppText.displayTitle"))
        XCTAssertFalse(source.contains("AppGradient.slate"))
        XCTAssertFalse(source.contains("GhostPill("))
        XCTAssertFalse(source.contains("SolidPill("))
    }

    // MARK: Task 13 — ratings step to the node's single-pick UI (register K.5)

    func testAuditFlowViewRatingsStepUsesCopyBankHeadline() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/AuditFlowView.swift")
        XCTAssertTrue(source.contains("StatementHeadline(CopyBank.Audit.ratingsHeadline)"))
    }

    /// Structure pin: the ratings step is ONE screen listing every selected
    /// platform, not a per-platform pager. Kills the shipped `ratingIndex`-
    /// driven "N of M" / "Next platform" navigation entirely (the literal
    /// strings/identifiers that pager was built from) and requires the
    /// node's own capsule component wired into a `ForEach` over
    /// `orderedSelected` — ALL selected platforms on one screen, not one
    /// platform at a time.
    func testAuditFlowViewRatingsStepIsOneScreenAllPlatformsNotAPager() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/AuditFlowView.swift")
        XCTAssertFalse(source.contains("ratingIndex"), "the per-platform pager's navigation index must be gone entirely")
        XCTAssertFalse(source.contains("\"Next platform\""), "the pager's own CTA label must not remain")
        XCTAssertTrue(
            source.contains("ForEach(orderedSelected, id: \\.name) { platform in"),
            "the ratings step must iterate every selected platform on one screen"
        )
        XCTAssertTrue(
            source.contains("AuditVerdictCapsules("),
            "each platform row must render the node's single-pick capsule component"
        )
    }

    /// Screen Interrogation resolution — partial verdicts: the node's own
    /// `auditRatings` case carries no disabled/gated CTA state anywhere in
    /// its render function, the same posture the WANTS step already holds.
    /// Resolved the same way: Continue is never gated on how many
    /// platforms carry a verdict. Scoped to the `ratingsStep` declaration
    /// alone (not the whole file) so this cannot pass by accident from
    /// `platformsStep`'s own, legitimately gated, `isEnabled:` CTA.
    func testAuditFlowViewRatingsStepCTAIsNeverGatedOnVerdictCompleteness() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/AuditFlowView.swift")
        guard let stepRange = source.range(of: "private var ratingsStep: some View {"),
              let nextMarkRange = source.range(of: "// MARK: A4", range: stepRange.upperBound..<source.endIndex) else {
            XCTFail("could not locate the ratingsStep declaration to scope this check")
            return
        }
        let ratingsStepSource = source[stepRange.upperBound..<nextMarkRange.lowerBound]
        XCTAssertTrue(
            ratingsStepSource.contains("StatementContinueCTA(title: CopyBank.Audit.cta) { go(.commitments) }"),
            "ratingsStep's CTA must be a plain, always-enabled Continue"
        )
        XCTAssertFalse(
            ratingsStepSource.contains("isEnabled"),
            "ratingsStep's CTA must not gate on verdict completeness — partial verdicts are allowed through"
        )
        XCTAssertTrue(
            ratingsStepSource.contains("auditSkipLink(CopyBank.Audit.skip, action: onSkip)"),
            "the skip path must remain available on the ratings step"
        )
    }

    /// THE NAMED MUTANT: "verdict write dropped -> dies." Pins the actual
    /// save-site argument, not just the pure `normalizedVerdicts` helper
    /// (covered separately in `AuditResultStoreTests`) — an edit that
    /// dropped `platformVerdicts:` from this call (or reverted it to an
    /// empty literal) would still compile and still pass every other test
    /// in this file, but fails this exact assertion.
    func testAuditFlowViewSavesVerdictsAtTheWantsStepSaveCall() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/AuditFlowView.swift")
        XCTAssertTrue(
            source.contains("platformVerdicts: Self.normalizedVerdicts(platformVerdicts, selectedPlatforms: selectedPlatforms),"),
            "AuditResult must be saved with the normalized platformVerdicts dictionary"
        )
    }

    /// Retake hydration: restoring a saved audit must restore
    /// `platformVerdicts`, the same way it already restores `wants`/
    /// `ratings`/`selectedPlatforms`.
    func testAuditFlowViewRestoresPlatformVerdictsFromTheSavedResult() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/AuditFlowView.swift")
        XCTAssertTrue(
            source.contains("platformVerdicts = saved.platformVerdicts"),
            "restoreIfNeeded() must hydrate platformVerdicts from the saved audit"
        )
    }
}

// MARK: - Task 10: fitness rail single-unit model (OB-2)

/// `Screen11_FitnessConfig`'s two internally-navigated steps (fitGoal →
/// fitTarget, controller ruling R-T10-2 — one `OnboardingScreen` case, no
/// routing-spine change). Copy pins + source-scans, same shape as every
/// other task in this file.
final class FitnessConfigCopyTests: XCTestCase {

    func testGoalHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.FitnessConfig.goalHeadline, "How do you want it measured?")
    }

    func testTargetHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.FitnessConfig.targetHeadline, "How much?")
    }

    /// Task 17 §L.1(b), 2026-09-01 — `node-fitTarget.html`'s sub, verbatim.
    func testTargetSubIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.FitnessConfig.targetSub, "This is what is carried if you step away early.")
    }

    func testFitnessConfigCopyNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [
                CopyBank.FitnessConfig.goalHeadline,
                CopyBank.FitnessConfig.goalSub,
                CopyBank.FitnessConfig.targetHeadline,
                CopyBank.FitnessConfig.targetSub,
                CopyBank.FitnessConfig.changeableNote,
            ],
            surface: "CopyBank.FitnessConfig"
        )
    }

    /// design-law's 2026-08-28 vocabulary migration additionally banned
    /// "window" member-facing (ship-check.sh's own dated note) — a word
    /// this screen's copy is especially likely to reach for ("your goal
    /// window", "the target window") given its neighbor
    /// `FitnessExitDecisionView`/`SessionService.chooseFitnessEarnBack`
    /// both speak of an earn-back "window" internally. `OnboardingRedesign
    /// CopySupport.bannedWords` does not carry this word (scoped to this
    /// file's OWN pre-existing sweep, task-10-report.md flags widening it
    /// as out of scope), so this pin checks it directly rather than
    /// silently relying on a list that does not include it.
    func testFitnessConfigCopyNeverSaysWindow() {
        let strings = [
            CopyBank.FitnessConfig.goalHeadline,
            CopyBank.FitnessConfig.goalSub,
            CopyBank.FitnessConfig.targetHeadline,
            CopyBank.FitnessConfig.targetSub,
            CopyBank.FitnessConfig.changeableNote,
        ]
        for string in strings {
            XCTAssertFalse(
                string.lowercased().contains("window"),
                "CopyBank.FitnessConfig must not say \"window\" — banned member-facing per design-law's 2026-08-28 vocabulary migration"
            )
        }
    }

    /// The mutant this guards: `Screen11_FitnessConfig.swift` reverting to
    /// raw literals instead of the `CopyBank.FitnessConfig` symbols, or
    /// losing either step of the split.
    func testScreen11UsesTheCopyBankFitnessConfigStrings() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen11_FitnessConfig.swift")
        XCTAssertTrue(source.contains("CopyBank.FitnessConfig.goalHeadline"))
        XCTAssertTrue(source.contains("CopyBank.FitnessConfig.goalSub"))
        XCTAssertTrue(source.contains("CopyBank.FitnessConfig.targetHeadline"))
        XCTAssertTrue(source.contains("CopyBank.FitnessConfig.targetSub"))
        XCTAssertTrue(source.contains("CopyBank.FitnessConfig.changeableNote"))
        XCTAssertFalse(
            source.contains("Let your body unlock"),
            "the retired compound-model headline literal must not remain"
        )
        XCTAssertFalse(
            source.contains("Add active minutes"),
            "the retired compound-secondary toggle copy must not remain"
        )
    }

    /// Task 17 §L.1(b) named mutant, 2026-09-01: `targetSub` and
    /// `changeableNote` state two DIFFERENT facts (the consequence amount
    /// vs. the target being editable later) and must both render as their
    /// own `Text(...)` call — collapsing them into one string (or one call)
    /// silently drops a fact the screen states nowhere else. Source-scan
    /// for two SEPARATE `Text(CopyBank.FitnessConfig.*)` call sites, plus
    /// the node-matching order: `targetSub` before the dial
    /// (`MetricDial(value: $target`), `changeableNote` after it.
    func testFitTargetRendersBothTargetSubAndChangeableNoteAsSeparateTextCalls() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen11_FitnessConfig.swift")
        XCTAssertTrue(
            source.contains("Text(CopyBank.FitnessConfig.targetSub)"),
            "targetSub must render through its own Text(...) call, not be folded into another string"
        )
        XCTAssertTrue(
            source.contains("Text(CopyBank.FitnessConfig.changeableNote)"),
            "changeableNote must still render through its own Text(...) call — a real, distinct fact targetSub does not cover"
        )
        guard let targetSubRange = source.range(of: "Text(CopyBank.FitnessConfig.targetSub)"),
              let dialRange = source.range(of: "MetricDial(value: $target"),
              let changeableNoteRange = source.range(of: "Text(CopyBank.FitnessConfig.changeableNote)") else {
            XCTFail("expected all three anchors (targetSub, the dial, changeableNote) to be present")
            return
        }
        XCTAssertTrue(
            targetSubRange.lowerBound < dialRange.lowerBound,
            "targetSub must render BEFORE the dial (node layout position, data-dc-tpl=\"71\" block)"
        )
        XCTAssertTrue(
            dialRange.lowerBound < changeableNoteRange.lowerBound,
            "changeableNote must still render AFTER the dial, where it already shipped"
        )
    }

    /// R-T10-2, the architectural ruling itself, verified at the source
    /// level: `OnboardingScreen` must gain NO new case for this split, and
    /// `Screen11_FitnessConfig` must manage its own two-step navigation
    /// rather than routing through `OnboardingState`.
    func testScreen11ManagesItsOwnTwoStepNavigation_noNewOnboardingScreenCase() throws {
        let screen11 = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen11_FitnessConfig.swift")
        XCTAssertTrue(
            screen11.contains("enum Step"),
            "the fitGoal/fitTarget split must be an internal step enum, not new OnboardingScreen cases"
        )
        XCTAssertTrue(screen11.contains("case fitGoal"))
        XCTAssertTrue(screen11.contains("case fitTarget"))

        let onboardingState = try OnboardingRedesignCopySupport.sourceFile("Tithe/OnboardingState.swift")
        XCTAssertFalse(
            onboardingState.contains("case fitGoal") || onboardingState.contains("case fitTarget"),
            "R-T10-2: OnboardingScreen must gain no new case for the fitness split — ResequenceRoutingTests' literal spine arrays must stay untouched"
        )
    }

    /// Writes go through the ONE single-unit write path — never a direct
    /// `saveStepsBenchmark`/`saveActiveMinutesEnabled(true)` call that
    /// could reintroduce the retired compound model at the write site.
    func testScreen11WritesOnlyThroughTheSingleUnitSavePath() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen11_FitnessConfig.swift")
        XCTAssertTrue(
            source.contains("saveSingleUnitFitnessGoal(type:"),
            "Screen11 must write through OnboardingStore.saveSingleUnitFitnessGoal, the one path that always retires the compound secondary"
        )
        XCTAssertFalse(
            source.contains("saveActiveMinutesEnabled(true)"),
            "Screen11 must never directly arm the retired compound secondary"
        )
    }
}

// MARK: - Task 11: startingSchedule reveal (OB-1) + celebration statement (OB-4)

/// Pins for Task 11's two surfaces: `StartingScheduleFlowView`'s reveal step
/// re-skinned to the node's grammar (OB-1's three-way reveal-copy note,
/// resolved in `CopyBank.swift`'s `StartingSchedule.revealHeadline` doc
/// comment — see that comment for the full reconciliation), and
/// `Screen14_Celebration` rebuilt on the shared `StatementScreen` scaffold
/// (spec §4 item 1) with its dynamic reclaim-hour line (OB-1) and the
/// brand-reserved "Take your Tithe." line removed (OB-4).
final class StartingScheduleRevealAndCelebrationCopyTests: XCTestCase {

    // MARK: StartingSchedule reveal — node-grammar copy

    func testRevealHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.StartingSchedule.revealHeadline, "Your schedule.")
    }

    func testRevealSupportingIsPinnedVerbatim() {
        XCTAssertEqual(
            CopyBank.StartingSchedule.revealSupporting,
            "A draft, based on what you told us. Change anything now or later."
        )
    }

    func testRevealCTAsArePinnedVerbatimPerTheNode() {
        XCTAssertEqual(CopyBank.StartingSchedule.revealAccept, "Looks right")
        XCTAssertEqual(CopyBank.StartingSchedule.revealSecondary, "Start from nothing")
    }

    /// The retired CMO-lock strings (reading 2 from the three-way note) must
    /// not linger as the live constants — the resolution moved the LITERAL
    /// values to the node's wording (reading 1); the underlying framing
    /// rules survive in the CopyBank/StartingSchedule.swift doc comments,
    /// not as executable copy.
    func testRevealNoLongerCarriesTheRetiredCMOLockStrings() {
        XCTAssertNotEqual(CopyBank.StartingSchedule.revealHeadline, "a place to start.")
        XCTAssertNotEqual(CopyBank.StartingSchedule.revealAccept, "Make it mine")
    }

    func testRevealCopyNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [
                CopyBank.StartingSchedule.revealHeadline,
                CopyBank.StartingSchedule.revealSupporting,
                CopyBank.StartingSchedule.revealAccept,
                CopyBank.StartingSchedule.revealSecondary,
            ],
            surface: "CopyBank.StartingSchedule (reveal)"
        )
    }

    /// The intake step's own dismiss link ("Not now") is untouched by this
    /// task — only the REVEAL step's secondary CTA changes. Guards against
    /// a future edit collapsing the two back onto one shared constant.
    func testIntakeDismissStaysNotNowSeparateFromTheRevealSecondary() {
        XCTAssertEqual(CopyBank.StartingSchedule.notNow, "Not now")
        XCTAssertNotEqual(CopyBank.StartingSchedule.notNow, CopyBank.StartingSchedule.revealSecondary)
    }

    /// The mutant this guards: `StartingScheduleFlowView.swift` reverting to
    /// the old CMO-locked literals, sharing `notNow` between both footers
    /// again, or losing the earliest-hour handoff into `OnboardingState`.
    func testStartingScheduleFlowViewUsesTheResolvedRevealCopyAndSetsTheHourHandoff() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Schedules/StartingScheduleFlowView.swift")
        XCTAssertTrue(source.contains("CopyBank.StartingSchedule.revealHeadline"))
        XCTAssertTrue(source.contains("CopyBank.StartingSchedule.revealSupporting"))
        XCTAssertTrue(source.contains("CopyBank.StartingSchedule.revealAccept"))
        XCTAssertTrue(
            source.contains("dismissLink(CopyBank.StartingSchedule.revealSecondary)"),
            "the reveal step's secondary CTA must read 'Start from nothing', not the intake step's 'Not now'"
        )
        XCTAssertFalse(source.contains("a place to start."), "the retired CMO-lock headline literal must not remain")
        XCTAssertFalse(source.contains("Make it mine"), "the retired CMO-lock CTA literal must not remain")
        XCTAssertTrue(
            source.contains("state.startingScheduleEarliestHour = StartingScheduleBuilder.earliestStartHour(in: draft)"),
            "acceptAll() must hand the accepted draft's earliest hour off to OnboardingState for celebration to read"
        )
    }

    /// The handoff field itself defaults to `nil` on a fresh `OnboardingState`
    /// — the no-draft/never-visited-the-reveal-yet state, which must also
    /// resolve through `reclaimLine` to "no sub line," not a crash or a
    /// stale value carried from a prior run.
    func testOnboardingStateStartingScheduleEarliestHourDefaultsToNil() {
        XCTAssertNil(OnboardingState().startingScheduleEarliestHour)
    }

    // MARK: Celebration — dynamic reclaim line (pure function)

    func testCelebrationHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Celebration.headline, "Your time is your own again.")
    }

    func testCelebrationCTAIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.Celebration.cta, "Enter Tithe")
    }

    /// No-draft fallback (Task 11 brief: "no-draft fallback" — the member
    /// chose "Start from nothing" at the reveal, so `OnboardingState
    /// .startingScheduleEarliestHour` stayed `nil`). Resolved against the
    /// node/spec: the line DROPS entirely rather than showing a fabricated
    /// time — `nil` in, `nil` out, so the call site never renders `StatementSub`.
    func testReclaimLineIsNilWithNoDraft() {
        XCTAssertNil(CopyBank.Celebration.reclaimLine(startHour24: nil))
    }

    /// The node's own illustrative example (`Tithe Prototype.dc.html`,
    /// case 'celebration': "You start reclaiming tomorrow at 7.").
    func testReclaimLineMatchesTheNodesOwnSevenAMExample() {
        XCTAssertEqual(
            CopyBank.Celebration.reclaimLine(startHour24: 7),
            "You start reclaiming tomorrow at 7."
        )
    }

    /// 12-hour formatting across the boundary hours: midnight and noon both
    /// read "12", the afternoon hours drop back below 12, no AM/PM suffix
    /// (the node's own literal carries none).
    func testReclaimLineFormatsEveryHourAsABareTwelveHourNumber() {
        XCTAssertEqual(CopyBank.Celebration.reclaimLine(startHour24: 0), "You start reclaiming tomorrow at 12.")
        XCTAssertEqual(CopyBank.Celebration.reclaimLine(startHour24: 8), "You start reclaiming tomorrow at 8.")
        XCTAssertEqual(CopyBank.Celebration.reclaimLine(startHour24: 12), "You start reclaiming tomorrow at 12.")
        XCTAssertEqual(CopyBank.Celebration.reclaimLine(startHour24: 13), "You start reclaiming tomorrow at 1.")
        XCTAssertEqual(CopyBank.Celebration.reclaimLine(startHour24: 18), "You start reclaiming tomorrow at 6.")
        XCTAssertEqual(CopyBank.Celebration.reclaimLine(startHour24: 23), "You start reclaiming tomorrow at 11.")
    }

    func testCelebrationCopyNeverUsesBannedVocabulary() {
        let reclaimLines = [0, 7, 12, 18].compactMap { CopyBank.Celebration.reclaimLine(startHour24: $0) }
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [CopyBank.Celebration.headline, CopyBank.Celebration.cta] + reclaimLines,
            surface: "CopyBank.Celebration"
        )
    }

    // MARK: Celebration — screen source (StatementScreen scaffold, OB-4 line removal)

    /// The mutant this guards: `Screen14_Celebration.swift` reverting to the
    /// shipped sky-ground "Welcome."/stake-summary/"Take your Tithe."/
    /// "Begin" layout, or losing the `StatementScreen` scaffold / the
    /// `celebrationBackdrop` slot / the `completeOnboarding()` hand-off.
    func testScreen14UsesTheStatementScaffoldAndTheResolvedCopy() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen14_Celebration.swift")
        XCTAssertTrue(
            source.contains("StatementScreen(slot: .celebrationBackdrop)"),
            "Screen14_Celebration must compose through the shared StatementScreen scaffold, mounting celebrationBackdrop"
        )
        XCTAssertTrue(source.contains("StatementChrome"), "celebration is a statement node — same chrome family as its seven siblings")
        XCTAssertTrue(source.contains("CopyBank.Celebration.headline"))
        XCTAssertTrue(source.contains("CopyBank.Celebration.cta"))
        XCTAssertTrue(
            source.contains("CopyBank.Celebration.reclaimLine(startHour24: state.startingScheduleEarliestHour)"),
            "the dynamic sub must read the OnboardingState hand-off through the pure reclaimLine function"
        )
        XCTAssertTrue(
            source.contains("state.completeOnboarding()"),
            "the CTA must still complete onboarding — routing unchanged (spec §7)"
        )
    }

    /// OB-4: the brand-reserved line and the shipped "Welcome."/"Begin"
    /// literals must not remain anywhere in the retargeted screen.
    func testScreen14NoLongerCarriesTheBrandReservedOrRetiredLiterals() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen14_Celebration.swift")
        XCTAssertFalse(source.contains("Take your Tithe"), "the brand-reserved phrase (feedback.md:171, OB-4) must not remain")
        XCTAssertFalse(source.contains("\"Welcome.\""), "the shipped sky-ground headline literal must not remain")
        XCTAssertFalse(source.contains("\"Begin\""), "the shipped CTA literal must not remain")
    }

    /// Controller ruling, Task 11's review, STEP 0 (Task 13 brief): the
    /// no-draft path is pinned at the PURE-FUNCTION level
    /// (`testReclaimLineIsNilWithNoDraft`) but nothing previously pinned
    /// the CALL SITE — a future edit could add an `else { StatementSub(...
    /// ) }` branch supplying a fabricated fallback line when `reclaimLine`
    /// is `nil`, and no existing test would catch it (the pure-function
    /// pin only proves the function returns `nil`; it says nothing about
    /// what the view does with that `nil`). This test closes that gap by
    /// brace-matching the `if let reclaimLine = ...` block at
    /// `Screen14_Celebration.swift:53` to its own closing brace and
    /// asserting the very next token is not `else` — the call site must
    /// render NOTHING, never a substitute string, when there is no draft.
    func testScreen14ReclaimLineCallSiteHasNoElseFallbackWhenNil() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen14_Celebration.swift")
        let needle = "if let reclaimLine = CopyBank.Celebration.reclaimLine(startHour24: state.startingScheduleEarliestHour) {"
        guard let ifRange = source.range(of: needle) else {
            XCTFail("reclaimLine call site not found verbatim — this pin has nothing to guard")
            return
        }

        // Brace-count from the `{` this needle already ends on to its
        // matching `}`, so the check survives reformatting inside the
        // block without being fooled by an unrelated `{`/`}` pair
        // elsewhere in the file.
        let openBraceIndex = source.index(before: ifRange.upperBound)
        var depth = 0
        var scanIndex = openBraceIndex
        var closeIndex: String.Index?
        while scanIndex < source.endIndex {
            let ch = source[scanIndex]
            if ch == "{" { depth += 1 }
            if ch == "}" {
                depth -= 1
                if depth == 0 { closeIndex = scanIndex; break }
            }
            scanIndex = source.index(after: scanIndex)
        }
        guard let closeIndex else {
            XCTFail("could not find the matching closing brace for the reclaimLine if-let block")
            return
        }

        let afterClose = source[source.index(after: closeIndex)...].drop(while: { $0.isWhitespace })
        XCTAssertFalse(
            afterClose.hasPrefix("else"),
            "the reclaimLine if-let must render nothing when nil — an `else` branch here would " +
            "add a fabricated fallback line the no-draft path must never show"
        )
    }
}

// MARK: - Task 16: paywall to node's two-card grammar (§L.1)

/// Pins for `Screen13_Paywall`'s rebuild onto `TitheDark`/`TitheType`, the
/// node's two-card grammar (`node-paywall.html`), and the two founder-veto-
/// pending calls (CTA label, footnote non-adoption) — see this task's own
/// `CopyBank.OnboardingRedesignPaywall` header comment for the full
/// reasoning behind each. Money-path (StoreKit purchase/restore/product
/// loading) is a presentation-only re-skin here — pinned as still-present,
/// never re-implemented.
final class PaywallCopyTests: XCTestCase {

    // MARK: Copy — verbatim pins

    func testHeadlineIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.OnboardingRedesignPaywall.headline, "Fourteen days, then you decide.")
    }

    func testCardCopyIsPinnedVerbatim() {
        XCTAssertEqual(CopyBank.OnboardingRedesignPaywall.annualTitle, "Annual")
        XCTAssertEqual(CopyBank.OnboardingRedesignPaywall.annualDetail, "$6.67 a month, billed yearly")
        XCTAssertEqual(CopyBank.OnboardingRedesignPaywall.monthlyTitle, "Monthly")
        XCTAssertEqual(CopyBank.OnboardingRedesignPaywall.monthlyDetail, "Billed every month")
    }

    /// FOUNDER VETO PENDING (§L.1) — pinned to the node's build-tentatively
    /// value. A founder veto flips this single assertion (and the single
    /// `CopyBank` constant it reads) back to "begin the practice"; nothing
    /// else in this file changes.
    func testCTALabelIsPinnedVerbatimPendingFounderReview() {
        XCTAssertEqual(CopyBank.OnboardingRedesignPaywall.startTrialCTA, "Start the trial")
    }

    // MARK: Typography wave (Task 18, dated scope addition 2026-09-01)

    /// The CTA is explicitly retargeted by name in the dated scope addition
    /// ("Task 18 explicitly retargets the paywall CTA to ctaLabel17 — it
    /// rides interim ctaLabel15 today"). Verified against this screen's own
    /// node (`node-paywall.html` data-dc-tpl="261", 17px/700/0.02em).
    /// Source-scan, same posture as `testFootnoteKeepsTheDynamicCompliance
    /// StringNotTheNodesLiteral` above. Mutant: reverting the font back to
    /// `ctaLabel15` dies against this pin.
    func testPrimaryCTAUsesCtaLabel17() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen13_Paywall.swift")
        XCTAssertTrue(
            source.contains(".font(TitheType.ctaLabel17)"),
            "Screen13_Paywall's primary CTA must render through ctaLabel17 (Task 18(b), dated scope addition)"
        )
        XCTAssertTrue(
            source.contains(".tracking(TitheType.Tracking.ctaLabel17)"),
            "Screen13_Paywall's primary CTA must carry the ctaLabel17 tracking modifier"
        )
    }

    /// The display-weight gap the dated scope addition names directly:
    /// the node draws this headline at `font-weight:700` (`node-
    /// paywall.html` data-dc-tpl="79") but `title34` shipped `Face.regular`.
    /// Source-scan pin. Mutant: reverting the font back to `title34` dies
    /// against this pin.
    func testHeadlineUsesTitle34Bold() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen13_Paywall.swift")
        XCTAssertTrue(
            source.contains(".font(TitheType.title34Bold)"),
            "Screen13_Paywall's headline must render through title34Bold (Task 18(c), dated scope addition)"
        )
        XCTAssertTrue(
            source.contains(".tracking(TitheType.Tracking.paywallHeadline34)"),
            "Screen13_Paywall's headline must keep its existing paywallHeadline34 tracking unchanged"
        )
    }

    func testCopyNeverUsesBannedVocabulary() {
        OnboardingRedesignCopySupport.assertNoBannedVocabulary(
            in: [
                CopyBank.OnboardingRedesignPaywall.headline,
                CopyBank.OnboardingRedesignPaywall.annualTitle,
                CopyBank.OnboardingRedesignPaywall.annualDetail,
                CopyBank.OnboardingRedesignPaywall.monthlyTitle,
                CopyBank.OnboardingRedesignPaywall.monthlyDetail,
                CopyBank.OnboardingRedesignPaywall.startTrialCTA,
            ],
            surface: "CopyBank.OnboardingRedesignPaywall"
        )
    }

    // MARK: Footnote — KEPT verbatim as the dynamic string, not the node's literal

    /// Judgment call #2 (task brief): the node's own short footnote is
    /// deliberately NOT adopted — the shipped dynamic `finePrintText`
    /// (timing/amount/period/cancellation-path) stays, verbatim, same
    /// string/same logic. This source-scan proves both halves: the dynamic
    /// computed property is still present and doing the same string work,
    /// and the node's own literal footnote text never entered the file to
    /// silently replace it.
    func testFootnoteKeepsTheDynamicComplianceStringNotTheNodesLiteral() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen13_Paywall.swift")
        XCTAssertTrue(
            source.contains("private var finePrintText: String"),
            "the dynamic compliance fine-print computed property must still render this screen's footnote"
        )
        XCTAssertTrue(
            source.contains("moves. cancel before then in settings."),
            "finePrintText's own shipped string must be unchanged"
        )
        XCTAssertFalse(
            source.contains("Nothing is charged for fourteen days. Cancel any time before then."),
            "the node's own footnote literal must not silently replace the dynamic compliance disclosure"
        )
    }

    // MARK: No hardcoded price literals — live StoreKit pricing only

    /// Hard constraint: the node's card prices are export-tool placeholder
    /// text, never a pricing ruling. This source-scan fails if either bare
    /// literal lands in the rebuilt screen or its CopyBank block — the
    /// price must always route through `Product.displayPrice` /
    /// `SubscriptionService.fallback*Price`.
    ///
    /// Task 17 §L.1 Step 0 correction (2026-09-01): despite its name, this
    /// test previously scanned ONLY `Screen13_Paywall.swift` — the "or
    /// CopyBank" half of the doc comment above was never implemented. Now
    /// also scans `CopyBank.OnboardingRedesignPaywall`'s own source block
    /// (the enum this screen actually reads its card copy from), not the
    /// whole file: `CopyBank.swift` legitimately carries a second, UNRELATED
    /// hardcoded-price string outside that block —
    /// `CopyBank.SignIn.aboutBody` ("Fourteen days, then $9.99 a month or
    /// $79.99 a year...", `CopyBank.swift:129`), the sign-in threshold's
    /// trial-terms copy. That string is a different ruling (D10: "pricing
    /// CONFIRMED as written; must match the live StoreKit config before
    /// shipping") for a different surface, already pinned verbatim
    /// elsewhere (`SignInThresholdTests`, `LinkFailureCopyTests`) — this
    /// task does not touch it, and a whole-file scan would false-positive
    /// against it. Reported, not deleted, per the task's own instruction.
    func testNoHardcodedPriceLiteralsInScreenOrCopyBank() throws {
        let screenSource = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen13_Paywall.swift")
        XCTAssertFalse(screenSource.contains("\"$79.99\""), "no bare $79.99 literal — annual price must be live StoreKit text")
        XCTAssertFalse(screenSource.contains("\"$9.99\""), "no bare $9.99 literal — monthly price must be live StoreKit text")

        XCTAssertTrue(
            screenSource.contains("annualProduct?.displayPrice ?? SubscriptionService.fallbackAnnualPrice"),
            "the annual card must render live StoreKit pricing with the existing fallback constant"
        )
        XCTAssertTrue(
            screenSource.contains("monthlyProduct?.displayPrice ?? SubscriptionService.fallbackMonthlyPrice"),
            "the monthly card must render live StoreKit pricing with the existing fallback constant"
        )

        let copyBankSource = try OnboardingRedesignCopySupport.sourceFile("Tithe/Utilities/CopyBank.swift")
        guard let enumStart = copyBankSource.range(of: "enum OnboardingRedesignPaywall {"),
              let enumEnd = copyBankSource.range(of: "\n    }\n", range: enumStart.upperBound..<copyBankSource.endIndex) else {
            XCTFail("could not locate CopyBank.OnboardingRedesignPaywall's source block to scan")
            return
        }
        let paywallCopyBankBlock = String(copyBankSource[enumStart.lowerBound..<enumEnd.upperBound])
        XCTAssertFalse(
            paywallCopyBankBlock.contains("\"$79.99\""),
            "no bare $79.99 literal in CopyBank.OnboardingRedesignPaywall — annual price must be live StoreKit text"
        )
        XCTAssertFalse(
            paywallCopyBankBlock.contains("\"$9.99\""),
            "no bare $9.99 literal in CopyBank.OnboardingRedesignPaywall — monthly price must be live StoreKit text"
        )
    }

    // MARK: Card order — named mutant target

    /// The task brief's named mutant: swapping the two-card order
    /// (Monthly-then-Annual) must die against this pin. Reads the source
    /// the way the compiler does — the Annual `planCard(...)` call must
    /// appear before the Monthly one.
    func testCardOrderIsAnnualThenMonthly() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen13_Paywall.swift")
        guard let annualRange = source.range(of: "CopyBank.OnboardingRedesignPaywall.annualTitle"),
              let monthlyRange = source.range(of: "CopyBank.OnboardingRedesignPaywall.monthlyTitle") else {
            XCTFail("expected both plan-card title references to be present")
            return
        }
        XCTAssertTrue(
            annualRange.lowerBound < monthlyRange.lowerBound,
            "the Annual card must be built (and thus render) before the Monthly card — node order, pre-selected first"
        )
    }

    // MARK: Migration off the deprecated system

    /// This was the one remaining onboarding screen on `AppColor`/
    /// `AppFont`/`CreamPill`/`CommitmentCover` (task brief). Confirms the
    /// migration actually landed, not just that new TitheDark code was
    /// added alongside the old system.
    func testScreenNoLongerReferencesTheDeprecatedSystem() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen13_Paywall.swift")
        XCTAssertFalse(source.contains("AppColor."), "AppColor must not remain — this screen migrates onto TitheDark")
        XCTAssertFalse(source.contains("AppFont."), "AppFont must not remain — this screen migrates onto TitheType")
        XCTAssertFalse(source.contains("CreamPill"), "CreamPill must not remain — replaced by the node's own filled-pill CTA")
        XCTAssertFalse(source.contains("CommitmentCover"), "CommitmentCover must not remain — replaced by TitheDark.gateGround")
        XCTAssertTrue(source.contains("TitheDark."), "the rebuild must render through TitheDark tokens")
        XCTAssertTrue(source.contains("TitheType."), "the rebuild must render through TitheType tokens")
    }

    // MARK: Screen Interrogation — money-path presentation states preserved

    /// Purchase-in-flight, restore, no-products/offline, and AX5
    /// reachability must all still be handled after the reskin — this task
    /// is presentation-only, and the hard constraint bars touching the
    /// underlying StoreKit calls themselves.
    func testScreenStillHandlesEveryRequiredInterrogationState() throws {
        let source = try OnboardingRedesignCopySupport.sourceFile("Tithe/Screens/Screen13_Paywall.swift")
        XCTAssertTrue(source.contains("subscriptionService.purchase("), "purchase-in-flight path must call through SubscriptionService.purchase unchanged")
        XCTAssertTrue(source.contains("subscriptionService.restore()"), "restore path must call through SubscriptionService.restore unchanged")
        XCTAssertTrue(source.contains("subscriptionService.productsUnavailable"), "the no-products/offline state must still be handled")
        XCTAssertTrue(source.contains("dynamicTypeSize.isAccessibilitySize"), "AX5 reachability (card layout + scroll fallback) must still be handled")
        XCTAssertTrue(source.contains("await subscriptionService.setup()"), "product loading must still be untouched")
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
