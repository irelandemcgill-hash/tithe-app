import XCTest
@testable import Tithe

// MARK: - HomeCopyPinTests
//
// The H-4 pin (whole-branch review, 2026-09-07).
//
// Of the 99 node ids, 89 appeared in at least one assertion. The ten that did
// not were ALL of Phase 5 except `homeIdle`. Phase 5 is not untested — it
// carries 37 pins — but every one of them is a state-machine, geometry or
// token pin. Every other phase's floor commit lists "byte-verbatim copy pins
// per screen"; `c0d64a0` does not, and there was no copy assertion for any
// Home state. So someone could rewrite `homeFailure`'s headline or
// `obPending`'s sub-line and nothing would fail — and the only other tripwire,
// the pixel diff, is not a reliable signal here: five of these eleven screens
// are over gate, and H-2 measured that a plainly wrong GLYPH moved the diff by
// 0.01pp. This is the founder-gated section and the one that carries the state
// machine.
//
// Every string below was extracted from the prototype corpus in this session
// and carries its own citation. `Tabs` is `Tithe Tabs.dc.html`, `Commit` is
// `Tithe Commit Flow.dc.html`.
//
// TWO THINGS ABOUT THE COMPARISON, both deliberate:
//
// 1. Embedded `\n` is normalised to a space before comparing. Several of these
//    strings carry a line break that pins the reference's own measured wrap
//    (`heroLine`, `failureHeadline`, `obPendingHeadline`) — a LAYOUT decision
//    recorded in the copy, not a copy change. The prototype has no break
//    there, so a byte-for-byte compare would fail on a difference that is not
//    a copy difference. `\u{...}` escapes are resolved for the same reason:
//    the curly apostrophe in "And what it’s worth." is written `\u{2019}` in
//    Swift and `’` in the prototype's own JS.
// 2. The scan runs over `codeOnly(...)` output, so a string that survives only
//    in a comment does not satisfy its pin.
//
// THREE STRINGS ARE TEMPLATE-DERIVED and are marked as such (dated correction,
// 2026-09-07, LOW-4: this header said FOUR while the table and
// `testTemplateDerivedStringsAreLabelledAsTemplates` both say three; the tests
// were right): the prototype
// builds them at runtime rather than carrying them as literals, exactly the
// class the review's own copy audit identified and cleared. Their citations
// point at the template, not at a literal.
//
// Named mutant: alter ONE character of any pinned string in its own source
// file — `testEveryHomeStateCarriesItsPrototypeCopyByteVerbatim` dies naming
// the node and the string.
final class HomeCopyPinTests: XCTestCase {

    private struct Pin {
        let node: String
        /// The member-facing text, as the prototype has it.
        let text: String
        /// `.dc.html` citation, or the template that builds it.
        let source: String
        /// The Swift file that must carry it.
        let file: String
        var isTemplate: Bool { source.hasPrefix("template ") }
    }

    private static let idle = "Tithe/Screens/Redesign/HomeIdleScreen.swift"
    private static let home = "Tithe/Screens/Redesign/HomeScreen.swift"
    private static let commitFlow = "Tithe/Screens/Redesign/HomeCommitFlowScreens.swift"
    private static let obPending = "Tithe/Screens/Redesign/ObPendingScreen.swift"
    private static let fixtures = "Tithe/Debug/ScreenFixtures.swift"

    /// The eleven Phase 5 nodes and every member-facing string each renders.
    private static let pins: [Pin] = [
        // MARK: homeIdle
        .init(node: "homeIdle", text: "Decide where your attention goes.", source: "Commit:521", file: idle),
        .init(node: "homeIdle", text: "And what it\u{2019}s worth.", source: "Commit:524", file: idle),
        .init(node: "homeIdle", text: "Start reclaiming", source: "Tabs:210", file: idle),
        .init(node: "homeIdle", text: "Reclaimed this month", source: "Commit:83", file: idle),
        .init(node: "homeIdle", text: "Thursday, Aug 28", source: "Commit:65", file: fixtures),
        .init(node: "homeIdle", text: "+8h 12m from July", source: "Commit:84", file: fixtures),

        // MARK: homeFailure
        .init(node: "homeFailure", text: "Nothing is shielded", source: "Tabs:196", file: home),
        .init(node: "homeFailure", text: "Screen Time access is off.", source: "Tabs:198", file: home),
        .init(node: "homeFailure", text: "Tithe can't shield anything without it.", source: "Tabs:200", file: home),
        .init(node: "homeFailure", text: "Restore access", source: "Tabs:202", file: home),

        // MARK: homeActive
        .init(node: "homeActive", text: "Your morning is protected until 11.", source: "Tabs:1367", file: fixtures),
        .init(node: "homeActive", text: "remaining", source: "Tabs:86", file: home),
        .init(node: "homeActive", text: "shielded", source: "Tabs:91", file: home),
        .init(node: "homeActive", text: "Future if ended early", source: "Tabs:95", file: home),
        .init(node: "homeActive", text: "View terms", source: "Tabs:107", file: home),
        .init(node: "homeActive", text: "End early", source: "Tabs:108", file: home),
        .init(node: "homeActive", text: "Tuesday, Aug 11", source: "Tabs:1367", file: fixtures),

        // MARK: homeSoon
        .init(node: "homeSoon", text: "You start reclaiming in 20 minutes.", source: "Commit:522", file: fixtures),
        .init(node: "homeSoon", text: "14 apps will be shielded until 22:00.",
              source: "template Commit:525 — '14 apps will be shielded until ' + end + ':00.'", file: fixtures),

        // MARK: homeReclaimed
        .init(node: "homeReclaimed", text: "38 minutes came back to you.", source: "Commit:523", file: fixtures),
        .init(node: "homeReclaimed", text: "Finished at 21:22.", source: "Commit:526", file: commitFlow),
        .init(node: "homeReclaimed", text: "42h 56m", source: "Commit:520", file: fixtures),
        .init(node: "homeReclaimed", text: "moved to Future \u{2014} pending",
              source: "template Commit:531 — 'moved to ' + path + ' \u{2014} pending'", file: fixtures),

        // MARK: obOutstanding
        .init(node: "obOutstanding", text: "to Future", source: "Tabs:136", file: home),
        .init(node: "obOutstanding", text: "Complete the transfer you set.", source: "Tabs:138", file: home),
        .init(node: "obOutstanding", text: "Complete transfer", source: "Tabs:140", file: home),

        // MARK: obDayTen
        // Plan 6 Task 1 (ded202c): the Day-7 card renders content.carriedWindowLabel;
        // the prototype literal is the fixture's value (ScreenFixtures.swift), the live
        // label is CopyBank.Home.carriedDaysLabel (P-5).
        .init(node: "obDayTen", text: "carried 10 days", source: "Tabs:233", file: fixtures),
        .init(node: "obDayTen", text: "Keep it open, or settle it another way", source: "Tabs:236", file: home),

        // MARK: obPending
        .init(node: "obPending", text: "Transfer pending", source: "Tabs:170", file: obPending),
        .init(node: "obPending", text: "On its way to Vanguard brokerage.",
              source: "template Commit:585 — 'On its way to ' + pd.dest + '.', dest at Commit:393", file: fixtures),
        .init(node: "obPending",
              text: "Attested from your side now. Your bank confirms within two business days, and only then does it read as verified.",
              source: "Commit:586", file: obPending),
        .init(node: "obPending", text: "Attested", source: "Tabs:1570", file: obPending),
        .init(node: "obPending", text: "Verified", source: "Tabs:1534", file: obPending),
        .init(node: "obPending", text: "Not yet", source: "Commit:289", file: obPending),
        .init(node: "obPending", text: "Today 21:22", source: "Commit:285", file: fixtures),
        .init(node: "obPending", text: "Done", source: "Tabs:121", file: obPending),

        // MARK: obVerified
        .init(node: "obVerified", text: "reached Future", source: "Tabs:186", file: home),
        .init(node: "obVerified", text: "Settled", source: "Tabs:182", file: home),
        .init(node: "obVerified", text: "Done", source: "Tabs:121", file: home),

        // MARK: homeEmpty
        .init(node: "homeEmpty", text: "Start with what your attention is worth.", source: "Tabs:208", file: home),
        .init(node: "homeEmpty", text: "Your first session starts the count.", source: "Tabs:225", file: home),

        // MARK: homeUnreadable
        .init(node: "homeUnreadable", text: "We can't read your Tithe history right now.", source: "Tabs:216", file: home),
        .init(node: "homeUnreadable", text: "Try again", source: "Tabs:218", file: home),

        // MARK: shared across the family
        .init(node: "homeIdle+homeFailure+homeEmpty", text: "Your time is still yours.", source: "Tabs:1367", file: home),
        .init(node: "homeActive", text: "reclaimed this month", source: "Tabs:270", file: home),
        .init(node: "homeActiveBound", text: "habits to mark before the shield lifts", source: "Tabs:102", file: home),
    ]

    /// The eleven the review named.
    private static let coveredNodes = [
        "homeIdle", "homeFailure", "obOutstanding", "obDayTen", "homeActive",
        "homeSoon", "homeReclaimed", "obPending", "obVerified", "homeEmpty", "homeUnreadable",
    ]

    // MARK: - Normalisation

    /// Resolves a Swift source file's copy into the member-facing text it
    /// renders: embedded line breaks become spaces (they are layout, not
    /// copy), `\u{...}` escapes become their characters, escaped quotes become
    /// quotes, and runs of whitespace collapse.
    private static func normalised(_ text: String) -> String {
        var out = text
            .replacingOccurrences(of: "\\n", with: " ")
            .replacingOccurrences(of: "\\\"", with: "\"")
        for (escape, character) in [
            ("\\u{2019}", "\u{2019}"), ("\\u{2014}", "\u{2014}"),
            ("\\u{2013}", "\u{2013}"), ("\\u{2011}", "\u{2011}"),
        ] {
            out = out.replacingOccurrences(of: escape, with: character)
        }
        return out.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    }

    private static var normalisedSources: [String: String] = [:]

    private func normalisedSource(_ path: String) throws -> String {
        if let cached = Self.normalisedSources[path] { return cached }
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
        let value = Self.normalised(code)
        Self.normalisedSources[path] = value
        return value
    }

    // MARK: - The pin

    /// Every string every one of the eleven Home states renders, byte-verbatim
    /// against the prototype it came from.
    func testEveryHomeStateCarriesItsPrototypeCopyByteVerbatim() throws {
        for pin in Self.pins {
            let code = try normalisedSource(pin.file)
            XCTAssertTrue(code.contains("\"\(pin.text)\"") || code.contains(pin.text),
                          "\(pin.node): the string \"\(pin.text)\" (\(pin.source)) is no longer in "
                          + "\(pin.file). Copy in the prototypes is FINAL and founder-reviewed; a "
                          + "member-facing string change is a founder decision, not an edit.")
        }
    }

    /// The eleven nodes the review named are all covered, and the table did
    /// not quietly shrink. Without this, deleting rows above would make the
    /// pin above pass by having nothing to check.
    func testTheTableCoversAllElevenHomeStatesAndDidNotShrink() {
        let nodes = Set(Self.pins.flatMap { $0.node.components(separatedBy: "+") })
        for node in Self.coveredNodes {
            XCTAssertTrue(nodes.contains(node), "no copy pin covers the Home state \(node)")
        }
        XCTAssertGreaterThanOrEqual(Self.pins.count, 46,
                                    "the Home copy table shrank — rows were deleted rather than corrected")
        // LOW-1 (fix-round re-review, 2026-09-07). This line used to be
        // `XCTAssertEqual(Set(pins.map(\.text)).count, Set(pins.map(\.text)).count)`
        // — X == X, a tautology, in the round whose M-6 fix was the removal of
        // two tautologies. The evident intent was "no duplicate rows", which
        // would FAIL as written: "Done" is pinned twice, deliberately, once for
        // `obPending` (`Tabs:121`, in `HomeCommitFlowScreens`) and once for
        // `obVerified` (the same citation, in `HomeScreen`) — the same string
        // in two different FILES, which is two independent claims. So the real
        // invariant is uniqueness of the (node, text, file) TRIPLE: a row
        // duplicated outright adds no coverage and hides a missing pin.
        let rows = Self.pins.map { "\($0.node)|\($0.text)|\($0.file)" }
        XCTAssertEqual(Set(rows).count, rows.count,
                       "the Home copy table carries a duplicated (node, text, file) row — it adds no coverage "
                       + "and usually means a row that should have named a different node was pasted")
    }

    /// The three template-derived strings are declared as such, so nobody later
    /// reads a template citation as a literal one. The review's own copy audit
    /// cleared this exact class.
    func testTemplateDerivedStringsAreLabelledAsTemplates() {
        let templates = Self.pins.filter(\.isTemplate).map(\.text).sorted()
        XCTAssertEqual(templates, [
            "14 apps will be shielded until 22:00.",
            "On its way to Vanguard brokerage.",
            "moved to Future \u{2014} pending",
        ].sorted(),
        "the set of template-derived Home strings changed — a literal that became a template, or the reverse, "
        + "is a copy-provenance change and needs its citation re-checked against the prototype")
        for pin in Self.pins where !pin.isTemplate {
            XCTAssertTrue(pin.source.hasPrefix("Tabs:") || pin.source.hasPrefix("Commit:"),
                          "\(pin.node): \"\(pin.text)\" carries no prototype citation")
        }
    }

    /// The vocabulary law, applied to the eleven states' own copy rather than
    /// to the tree at large: no banned word, no em dash, no exclamation point,
    /// and "window" retired.
    func testHomeCopyObeysTheVocabularyLaw() {
        let banned = ["failure", "punish", "streak", "discipline", "guilt", "owed", "window"]
        for pin in Self.pins {
            let lowered = pin.text.lowercased()
            for word in banned {
                XCTAssertFalse(lowered.contains(word),
                               "\(pin.node): banned word \"\(word)\" in \"\(pin.text)\"")
            }
            XCTAssertFalse(pin.text.contains("!"), "\(pin.node): exclamation point in \"\(pin.text)\"")
        }
        // The one em dash in the family is the prototype's own, inside a
        // template it builds itself — recorded rather than forbidden.
        let emDashed = Self.pins.filter { $0.text.contains("\u{2014}") }
        XCTAssertEqual(emDashed.count, 1)
        XCTAssertEqual(emDashed.first?.text, "moved to Future \u{2014} pending")
        XCTAssertTrue(emDashed.first?.isTemplate ?? false,
                      "an em dash appeared in Home copy that is NOT the prototype's own widget template")
    }
}
