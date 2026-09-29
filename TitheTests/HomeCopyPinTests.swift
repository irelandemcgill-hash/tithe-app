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
    /// Copy test, Task 3 (FD-85, ruling R-C13, 2026-09-16). `obOutstanding`'s note is no longer
    /// a literal in a screen file: it NAMES `CopyBank.Obligation.refusalNotice` and takes that
    /// notice's second clause, so the file that must carry the words is CopyBank's.
    private static let copyBank = "Tithe/Utilities/CopyBank.swift"

    /// The eleven Phase 5 nodes and every member-facing string each renders.
    private static let pins: [Pin] = [
        // MARK: homeIdle
        .init(node: "homeIdle", text: "Decide where your attention goes.", source: "Commit:521", file: idle),
        .init(node: "homeIdle", text: "And what it\u{2019}s worth.", source: "Commit:524", file: idle),
        .init(node: "homeIdle", text: "Start reclaiming", source: "Tabs:210", file: idle),
        .init(node: "homeIdle", text: "Reclaimed this month", source: "Commit:83", file: idle),
        .init(node: "homeIdle", text: "Thursday 28 August", source: "Commit:65", file: fixtures),
        .init(node: "homeIdle", text: "+8h 12m from July", source: "Commit:84", file: fixtures),

        // MARK: homeFailure
        .init(node: "homeFailure", text: "Nothing is shielded", source: "Tabs:196", file: home),
        .init(node: "homeFailure", text: "Screen Time access is off.", source: "Tabs:198", file: home),
        // Copy test, Task 3 (FD-85, 2026-09-16). `Tabs:200`'s sub line was CUT from
        // `RedesignHomeScreen` and its row is DELETED rather than left dead — the string is
        // gone from the app, so a row asserting it would fail, and a row left with a stale
        // citation would claim coverage it no longer has. The cut is re-cited as a PAIR of
        // absence assertions in `testTheTwoSanctionedDeletionsAreGoneAndTheirSurvivorsStand`,
        // in the same function as the survivors this screen keeps.
        .init(node: "homeFailure", text: "Restore access", source: "Tabs:202", file: home),

        // MARK: homeActive
        .init(node: "homeActive", text: "Your morning is protected until 11.", source: "Tabs:1367", file: fixtures),
        .init(node: "homeActive", text: "remaining", source: "Tabs:86", file: home),
        .init(node: "homeActive", text: "shielded", source: "Tabs:91", file: home),
        .init(node: "homeActive", text: "Future if ended early", source: "Tabs:95", file: home),
        .init(node: "homeActive", text: "View terms", source: "Tabs:107", file: home),
        .init(node: "homeActive", text: "End early", source: "Tabs:108", file: home),
        .init(node: "homeActive", text: "Tuesday 11 August", source: "Tabs:1367", file: fixtures),

        // MARK: homeSoon
        .init(node: "homeSoon", text: "You start reclaiming in 20 minutes.", source: "Commit:522", file: fixtures),
        .init(node: "homeSoon", text: "14 apps will be shielded until 22:00.",
              source: "template Commit:525 — '14 apps will be shielded until ' + end + ':00.'", file: fixtures),

        // MARK: homeReclaimed
        .init(node: "homeReclaimed", text: "38 minutes came back to you.", source: "Commit:523", file: fixtures),
        // D-1 (copy test, Task 3; FD-85, 2026-09-16). `Commit:526`'s "Finished at 21:22." was
        // this table's one pin on a FIXTURE literal that shipped as live copy: it stood as
        // `HomeReclaimedScreen.subLine`'s parameter default and the live route never overrode
        // it. The literal no longer exists anywhere in the app — the sentence is now the
        // template `RedesignHomeMapping.Copy.reclaimedSubFormat` over the record's real
        // `endedAt` — so the row is DELETED rather than re-pointed at a string that is gone.
        // Re-cited as absence + behaviour in
        // `testTheTwoSanctionedDeletionsAreGoneAndTheirSurvivorsStand`.
        .init(node: "homeReclaimed", text: "42h 56m", source: "Commit:520", file: fixtures),
        .init(node: "homeReclaimed", text: "moved to Future \u{2014} pending",
              source: "template Commit:531 — 'moved to ' + path + ' \u{2014} pending'", file: fixtures),

        // MARK: obOutstanding
        .init(node: "obOutstanding", text: "to Future", source: "Tabs:136", file: home),
        // Copy test, Task 3 (FD-85, ruling R-C13, 2026-09-16). This row pinned
        // "Complete the transfer you set." (`Tabs:138`) in `HomeScreen.swift` — the pill below
        // it in prose. The note now carries the fact the card omits, and it does not mint it:
        // it is the SECOND CLAUSE of the shipped `CopyBank.Obligation.refusalNotice`, named at
        // the screen rather than re-typed, so the row's provenance and its file both move to
        // CopyBank. The row is CORRECTED, not deleted; the old sentence's absence from
        // `HomeScreen.swift` is asserted in
        // `testTheTwoSanctionedDeletionsAreGoneAndTheirSurvivorsStand`.
        .init(node: "obOutstanding", text: "Reclaiming starts again once you move it.",
              source: "CopyBank:Obligation.refusalNotice clause 2 (R-C13, 2026-09-16)", file: copyBank),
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
        // Copy test, Task 3 (FD-85, rulings R-C1 and R-C14, 2026-09-16). The floor stood at 46
        // against a table of exactly 46 — zero slack, by design, because this pin exists to
        // catch a row being DELETED when it should have been CORRECTED. Task 3 deletes two rows
        // on purpose, so the number moves 46 -> 44 AND this message is rewritten to say what it
        // now guards. Moving the number without the message would leave a pin that no longer
        // names what it protects.
        XCTAssertGreaterThanOrEqual(
            Self.pins.count, 44,
            "the Home copy table shrank below the TWO deletions sanctioned on 2026-09-16 under "
            + "FD-85 (copy test, Task 3), which are the only two rows ever removed from it: "
            + "homeFailure's \"Tithe can\u{27}t shield anything without it.\" (Tabs:200 — the "
            + "third statement of one fact on a four-element screen, CUT), and homeReclaimed's "
            + "\"Finished at 21:22.\" (Commit:526 — a fixture literal that shipped as every "
            + "member\u{27}s finish time, D-1, replaced by the record\u{27}s real endedAt stamp). "
            + "Both are re-cited as absence pins in "
            + "testTheTwoSanctionedDeletionsAreGoneAndTheirSurvivorsStand. Any FURTHER row that "
            + "disappears is a deletion rather than a correction: re-cite the string where it "
            + "now lives, or record its cut with the founder\u{27}s word. Do not lower this "
            + "number again to make a red test green."
        )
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
        // Dated correction, 2026-09-16 (copy test, Task 3; FD-85, ruling R-C13). A third
        // provenance now exists: one row's words come from the shipped CopyBank rather than
        // from the prototype, because the copy test's own finding was that the prototype's
        // line restated the screen's button. The prefix is admitted here AND fenced two lines
        // below, so "CopyBank:" cannot become a way to land an uncited string.
        for pin in Self.pins where !pin.isTemplate {
            XCTAssertTrue(pin.source.hasPrefix("Tabs:") || pin.source.hasPrefix("Commit:")
                          || pin.source.hasPrefix("CopyBank:"),
                          "\(pin.node): \"\(pin.text)\" carries no prototype or CopyBank citation")
        }
        let fromCopyBank = Self.pins.filter { $0.source.hasPrefix("CopyBank:") }
        XCTAssertEqual(fromCopyBank.map(\.text), ["Reclaiming starts again once you move it."],
                       "exactly one Home row is sourced from CopyBank rather than the prototype — "
                       + "obOutstanding's note, under R-C13. Another one appearing here means a "
                       + "string reached a Home surface without a prototype citation and without "
                       + "its own ruling")
    }

    /// Copy test, Task 3 (FD-85, 2026-09-16). The three findings this task landed on the Home
    /// surface, re-cited so none of them can be undone quietly. Two were table rows that had to
    /// be DELETED (the string is gone, so an equality pin would not compile against it and a
    /// containment pin would simply fail); each becomes a PAIR of absence assertions — the
    /// constant's identifier absent from the screen's comment-stripped code, and the sentence
    /// absent — sitting beside the survivors the cut deliberately left standing, so a later edit
    /// cannot cut the survivor and leave this green. The third is a correction, pinned as the
    /// screen NAMING its CopyBank source rather than carrying the words.
    ///
    /// The scan is comment-stripped on purpose: every cut is documented at its old site in prose
    /// that quotes the cut sentence verbatim, and a raw scan would fail on the explanation of its
    /// own finding.
    ///
    /// *** NAMED MUTANTS: `t3-failure-sub` (the sentence back in `shieldFailureBlock`),
    /// `t3-transfer-note` (the note back as a literal), `t3-reclaimed-default` (the fixture
    /// literal back as the parameter default), `t3-reclaimed-callsite` (the flow's `subLine:`
    /// argument dropped). Each dies here, or in
    /// `RedesignHomeFlowPinTests.test_theReclaimedSubLineCarriesTheRecordsRealEndTime`. ***
    func testTheTwoSanctionedDeletionsAreGoneAndTheirSurvivorsStand() throws {
        let homeCode = try normalisedSource(Self.home)
        let commitCode = try normalisedSource(Self.commitFlow)
        let fixturesCode = try normalisedSource(Self.fixtures)

        // 1 · homeFailure's sub, CUT. Identifier, then sentence.
        XCTAssertFalse(homeCode.contains("failureSub"),
                       "RedesignHomeScreen.Copy.failureSub is back in HomeScreen.swift — the "
                       + "constant was cut on 2026-09-16 under FD-85, not renamed")
        XCTAssertFalse(homeCode.contains("Tithe can\u{27}t shield anything without it."),
                       "homeFailure's cut sub line is back in HomeScreen.swift")
        // …and the three elements it was the fourth statement beside, which must all survive:
        // cutting one of THEM and leaving the absence pins green would be the same defect
        // pointed the other way.
        for survivor in ["Nothing is shielded", "Screen Time\\naccess is off.", "Restore access"] {
            XCTAssertTrue(homeCode.contains(Self.normalised(survivor)),
                          "homeFailure lost \"\(survivor)\" — the cut sub was defensible only "
                          + "because these three carry the state, its cause and the act")
        }

        // 2 · homeReclaimed's fixture literal, GONE — and gone from the fixture table too, so it
        // cannot come back through the debug route and read as live copy again.
        XCTAssertFalse(commitCode.contains("Finished at 21:22."),
                       "HomeCommitFlowScreens.swift carries the fixture literal again — D-1 was "
                       + "that this default shipped 21:22 to every member")
        XCTAssertFalse(fixturesCode.contains("Finished at 21:22."),
                       "the fixture literal reappeared in ScreenFixtures.swift; the sub line is "
                       + "composed from the record's real endedAt now, on every route")
        // The behavioural half: the parameter's default renders nothing.
        XCTAssertEqual(
            HomeReclaimedScreen(
                dateLabel: "Thursday 28 August", heroLine: "38 minutes came back to you.",
                reclaimedValueLabel: "42h 56m", comparisonLabel: "", widgetValue: "", widgetLabel: ""
            ).subLine, "",
            "HomeReclaimedScreen.subLine's default must stay EMPTY: a caller that passes no sub "
            + "line has no stamp to state, and an empty sub line draws no line at all"
        )
        // No fallback may creep back in behind the empty default: an empty sub line must reach
        // the `Text` as it is, so it draws no glyph. A `subLine.isEmpty ? <anything> : subLine`
        // is how a fabricated time returns.
        XCTAssertTrue(commitCode.contains("Text(subLine)"),
                      "HomeCommitFlowLayout must draw the sub line it is given, unmodified")
        XCTAssertFalse(commitCode.contains("subLine.isEmpty ?"),
                       "a fallback appeared behind the empty sub line — no stamp means no words, "
                       + "not substitute words")
        // And the sentence survives exactly once, as the TEMPLATE the clock fills.
        XCTAssertEqual(RedesignHomeMapping.Copy.reclaimedSubFormat, "Finished at %@.",
                       "the prototype's words stay the prototype's; only the clock is the "
                       + "member's")

        // 3 · obOutstanding's note NAMES its CopyBank source rather than carrying the words.
        XCTAssertFalse(homeCode.contains("Complete the transfer you set."),
                       "the outstanding card restates its own button again (R-C13)")
        XCTAssertTrue(homeCode.contains("CopyBank.Obligation.refusalNotice"),
                      "HomeScreen.swift must NAME the CopyBank source of the outstanding note "
                      + "(R-C13) — re-typing the clause as a literal is how two statements of "
                      + "one rule drift apart")
        // R-C13's second condition, pinned as its own assertion: NAMED, not re-typed. A screen
        // that both names the notice and carries the words has satisfied the letter and lost
        // the point. (`RedesignHomeScreen.Copy` is `private`, the house pattern for every
        // redesign screen, so its value is pinned through the source the way
        // `RedesignFixPlanAPinTests` pins `Metrics`.)
        XCTAssertFalse(homeCode.contains("Reclaiming starts again once you move it."),
                       "the clause is re-typed in HomeScreen.swift instead of taken from "
                       + "CopyBank.Obligation.refusalNotice (R-C13)")
        XCTAssertTrue(CopyBank.Obligation.refusalNotice
                        .hasSuffix("Reclaiming starts again once you move it."),
                      "the note must remain a CLAUSE OF the shipped refusal notice — the screen "
                      + "takes the notice's tail, so a rewrite of the notice silently rewrites "
                      + "the card. This pin is what notices")
        // The pill it stopped restating is still there, and still says what it says.
        XCTAssertTrue(homeCode.contains("Complete transfer"),
                      "the outstanding card lost its pill — the note was only allowed to stop "
                      + "naming the button because the button is still there")
    }

    /// `obOutstanding`'s note, pinned by the VALUE the member reads.
    ///
    /// Copy test, fix round 1 (FD-85, ruling R-C15, 2026-09-16). Task 3's three pins above hold
    /// the note's SOURCE, its NAMING and the CopyBank string's SHAPE, and every one of them is a
    /// pin on the source text, because `RedesignHomeScreen.Copy` is `private`. None of them
    /// looks at what the derivation RETURNS, and the derivation is two moving parts: a separator
    /// and a clause index. Both can move without touching a word:
    ///
    ///   * `range(of: ". ")` narrowed to `range(of: ".")` still names the notice, still avoids
    ///     the literal, still passes `hasSuffix` — and hands the card " Reclaiming starts again
    ///     once you move it." with a leading space.
    ///   * a notice rewritten with an EARLIER sentence break ("Your Tithe is due. It is open.
    ///     Reclaiming starts again once you move it.") still ends in the clause, so `hasSuffix`
    ///     stays green, while the card silently starts reading "It is open. Reclaiming …".
    ///
    /// `RedesignHomeScreen.outstandingTransferNote` is the window that closes both — the one
    /// derived string in `Copy`, forwarded at internal visibility for exactly this assertion.
    ///
    /// *** NAMED MUTANT: `f1-transfer-separator` (`". "` -> `"."`). It dies on the first
    /// assertion here, and on nothing else in the suite. ***
    func testTheOutstandingNoteIsPinnedByTheValueTheMemberReads() {
        XCTAssertEqual(RedesignHomeScreen.outstandingTransferNote,
                       "Reclaiming starts again once you move it.",
                       "the outstanding card's note is not the clause it is supposed to be — the "
                       + "derivation from CopyBank.Obligation.refusalNotice moved (R-C15)")
        // Said twice, on purpose: the equality above is what the card says, and this is WHY it
        // may say it — the clause is the notice's, not a second copy of it. A notice rewritten
        // so the clause is no longer its tail fails here even if someone re-pointed the card.
        XCTAssertEqual(CopyBank.Obligation.refusalNotice,
                       "Your Tithe is due. Reclaiming starts again once you move it.",
                       "the shipped refusal notice moved — the outstanding card reads its second "
                       + "clause, so this string is now two surfaces' copy (R-C13)")
        XCTAssertTrue(CopyBank.Obligation.refusalNotice
                        .hasSuffix(RedesignHomeScreen.outstandingTransferNote),
                      "the card's note must still BE the notice's tail, not a string that merely "
                      + "matches today's words")
        // No leading or trailing whitespace: the separator mutant's signature, stated as its own
        // observation so a reader can see what the equality above is guarding against.
        XCTAssertEqual(RedesignHomeScreen.outstandingTransferNote,
                       RedesignHomeScreen.outstandingTransferNote
                        .trimmingCharacters(in: .whitespacesAndNewlines),
                       "the derived note carries edge whitespace — the separator was narrowed")
    }

    /// Home gift card, PROPOSED P-64a / P-65a / P-66a (not approved). Future's words are untouched.
    ///
    /// Plan `.planning/plans/2026-09-21-home-gift-card.md`, Task 1 (STAGED, unlanded). The plan
    /// wrote these eight assertions against `HomeScreen.Copy.…`. Two facts of the tree differ:
    /// the type is `RedesignHomeScreen`, and its `Copy` is `private` (the house pattern; see
    /// `testTheOutstandingNoteIsPinnedByTheValueTheMemberReads` above). So the four selectors
    /// are reached through the same kind of internal forwarding window R-C15 opened for
    /// `outstandingTransferNote`. Expected values are the plan's, byte for byte.
    ///
    /// *** NAMED MUTANT `m1-destination-ignores-gift` (`destinationLine` returns `toFuture`
    /// whatever `isGift` is): dies on the second assertion here. ***
    func test_homeObligationCopyIsPathAware() {
        XCTAssertEqual(RedesignHomeScreen.destinationLine(isGift: false), "to Future")
        XCTAssertEqual(RedesignHomeScreen.destinationLine(isGift: true), "to Philanthropy")
        XCTAssertEqual(RedesignHomeScreen.obligationCTA(isGift: false), "Complete transfer")
        XCTAssertEqual(RedesignHomeScreen.obligationCTA(isGift: true), CopyBank.Obligation.giveCTA)
        XCTAssertEqual(RedesignHomeScreen.blockingNote(isGift: false), "Reclaiming starts again once you move it.")
        XCTAssertEqual(RedesignHomeScreen.blockingNote(isGift: true), "Reclaiming starts again once you give it.")
        XCTAssertEqual(RedesignHomeScreen.settledLine(isGift: false), "reached Future")
        XCTAssertEqual(RedesignHomeScreen.settledLine(isGift: true), "reached Philanthropy")
    }

    // MARK: - Task 4b: the one destination resolver (step 2 rulings, addendum 36; D6)
    //
    // Her words: "Every destination string uses the account name on record ... Philanthropy uses
    // the cause name. When no account name is on record, use 'your financial future'. Never
    // hard-code 'Future' or 'your savings'." D6 (taken as recommended, addendum 37): the linked
    // account first, then the member's own name, then the fallback.
    //
    // *** NAMED MUTANTS: `4b-swap-operands` (the linked and member operands of the `??` chain
    // swapped) dies on `test_destination_linkedAccountNameWinsOverTheMembersOwnName`;
    // `4b-cause-fallback` (`.cause` returns `noAccountFallback`) dies on
    // `test_destination_aCauseRecordReadsTheCauseNameEvenWhenAnAccountIsLinked`. ***

    func test_destination_linkedAccountNameWinsOverTheMembersOwnName() {
        XCTAssertEqual(
            DestinationNaming.destination(method: .future, causeName: nil,
                                          linkedAccountName: "Chase Savings", memberName: "the house"),
            "Chase Savings",
            "D6: the linked account's name is the account name on record; the member's own name is second")
    }

    func test_destination_theMembersOwnNameWhenNothingIsLinked() {
        XCTAssertEqual(
            DestinationNaming.destination(method: .future, causeName: nil,
                                          linkedAccountName: nil, memberName: "the house"),
            "the house")
        XCTAssertEqual(
            DestinationNaming.destination(method: .future, causeName: nil,
                                          linkedAccountName: "   ", memberName: "the house"),
            "the house",
            "a blank linked name is no name: it must not win over the member's own")
    }

    func test_destination_theFallbackWhenNoNameIsOnRecord() {
        XCTAssertEqual(DestinationNaming.noAccountFallback, "your financial future")
        XCTAssertEqual(
            DestinationNaming.destination(method: .future, causeName: nil, linkedAccountName: nil, memberName: nil),
            "your financial future")
        XCTAssertEqual(
            DestinationNaming.destination(method: nil, causeName: nil, linkedAccountName: " \n ", memberName: "\t"),
            "your financial future",
            "blank names are no names; a state with no record reads the same fallback")
    }

    func test_destination_aCauseRecordReadsTheCauseNameEvenWhenAnAccountIsLinked() {
        XCTAssertEqual(
            DestinationNaming.destination(method: .cause, causeName: "American Red Cross",
                                          linkedAccountName: "Chase Savings", memberName: "the house"),
            "American Red Cross",
            "Philanthropy uses the cause name, never the account")
        XCTAssertEqual(
            DestinationNaming.destination(method: .cause, causeName: "  ",
                                          linkedAccountName: "Chase Savings", memberName: "the house"),
            "your financial future",
            "a cause record with no cause on record reads the fallback, not a bank account's name")
    }

    func test_destination_aLongAccountNameIsCappedAtTheExistingMaxLength() {
        let forty = String(repeating: "a", count: 40)
        let resolved = DestinationNaming.destination(method: .future, causeName: nil,
                                                     linkedAccountName: forty, memberName: nil)
        XCTAssertEqual(resolved.count, DestinationNaming.maxLength)
        XCTAssertEqual(resolved.count, 24)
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
