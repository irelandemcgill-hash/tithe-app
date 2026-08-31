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
