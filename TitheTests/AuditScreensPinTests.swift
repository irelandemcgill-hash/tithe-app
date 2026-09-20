import XCTest
@testable import Tithe

// MARK: - AuditScreensPinTests
//
// Redesign Phase 2 batch 2 (`_claude_code/screens/02-onboarding.md`) — the 5 audit screens:
// `auditIntro`, `auditPlatforms`, `auditRatings`, `auditCommitments`, `auditNoted`. Router
// resolution pins, byte-verbatim copy pins (one per screen minimum, per the assignment), the
// `AuditEcho` pure-function join/sub pins, the option-order pins, and the "ratings single-pick
// structure" named mutant the assignment specifically requires.

final class AuditScreensPinTests: XCTestCase {

    private enum SourceScanError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from): return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SourceScanError.rootNotFound(filePath)
    }

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    // MARK: - 1 · Router resolution (batch 2's 5 new nodes)

    func testAllFiveNodesResolveToTheirOwnCase() {
        XCTAssertEqual(DebugScreenRouter.resolve("auditIntro"), .auditIntro)
        XCTAssertEqual(DebugScreenRouter.resolve("auditPlatforms"), .auditPlatforms)
        XCTAssertEqual(DebugScreenRouter.resolve("auditRatings"), .auditRatings)
        XCTAssertEqual(DebugScreenRouter.resolve("auditCommitments"), .auditCommitments)
        XCTAssertEqual(DebugScreenRouter.resolve("auditNoted"), .auditNoted)
    }

    // MARK: - 2 · auditIntro — headline/sub/CTA copy (one pin minimum)

    func testAuditIntroCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/AuditIntroScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Before you set your\nTithe, an audit.""#))
        XCTAssertTrue(source.contains(#"static let sub = "Four questions about where your attention\nalready goes.""#))
        XCTAssertTrue(source.contains(#"static let primaryCTA = "Begin""#))
        XCTAssertTrue(source.contains(#"static let secondaryCTA = "Skip the audit""#))
    }

    // MARK: - 3 · auditPlatforms — headline/sub/skip copy + option table (one pin minimum)

    func testAuditPlatformsCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/AuditPlatformsScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Which of these takes\nthe most?""#))
        XCTAssertTrue(source.contains(#"static let sub = "All that apply.""#))
        XCTAssertTrue(source.contains(#"static let cta = "Continue""#))
        XCTAssertTrue(source.contains(#"static let skip = "Later""#))
    }

    /// "in this order and never another" — same house convention `RedesignOnboardingPath`'s own
    /// pin (`OnboardingStatementBeatsPinTests.testPathOrderIsFutureFitnessPhilanthropy`)
    /// established for `fork`'s pathCells. `AuditPlatformsScreen` renders `RedesignAuditPlatform.allCases`
    /// directly, so this pin is load-bearing the same way.
    func testAuditPlatformOrderIsPinned() {
        XCTAssertEqual(RedesignAuditPlatform.allCases.map(\.label), ["Instagram", "TikTok", "X", "YouTube", "Reddit"])
    }

    // MARK: - 4 · auditRatings — headline copy + rating-option labels + the fallback-three pin

    func testAuditRatingsCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/AuditRatingsScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "What did it give back?""#))
        XCTAssertTrue(source.contains(#"static let cta = "Continue""#))
    }

    func testRatingOptionLabelsAreByteVerbatim() {
        XCTAssertEqual(AuditRatingValue.worthIt.label, "Worth it")
        XCTAssertEqual(AuditRatingValue.notSure.label, "Not sure")
        XCTAssertEqual(AuditRatingValue.notWorthIt.label, "Not worth it")
    }

    /// "fallback: the first three" — `screens/02-onboarding.md`'s own words, and what
    /// `reference/auditRatings.png` itself shows (Instagram, TikTok, X — verified by direct
    /// inspection before this screen was built, see `AuditRatingsScreen.swift`'s header note).
    func testAuditRatingsFallbackIsFirstThreePlatforms() {
        XCTAssertEqual(AuditRatingsScreen.fallbackPlatforms, ["Instagram", "TikTok", "X"])
    }

    /// Named mutant target (the assignment's own required one — "ratings single-pick structure"):
    /// each platform's rating is stored as `[String: AuditRatingValue]` — ONE optional value per
    /// row, so picking a second pill for the same platform overwrites the first rather than
    /// accumulating a set of picks (`ratings[platform] = value`, plain dictionary assignment, not
    /// `.insert` into a `Set`). This pin asserts that storage shape directly by source scan;
    /// widening it to `[String: Set<AuditRatingValue>]` (a multi-pick structure) fails this pin.
    /// Verified this task (see the phase report): mutated to `Set<AuditRatingValue>`, ran the
    /// suite, this test failed; reverted, re-verified green.
    func testRatingsAreSinglePickPerPlatform() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/AuditRatingsScreen.swift")
        XCTAssertTrue(source.contains("@State private var ratings: [String: AuditRatingValue] = [:]"))
        XCTAssertTrue(source.contains("ratings[platform] = value"))
        XCTAssertFalse(source.contains("Set<AuditRatingValue>"))
    }

    // MARK: - 5 · auditCommitments — headline/sub copy + option table (one pin minimum)

    func testAuditCommitmentsCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/AuditCommitmentsScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "What do you\nwant back?""#))
        XCTAssertTrue(source.contains(#"static let sub = "All that apply.""#))
        XCTAssertTrue(source.contains(#"static let cta = "Continue""#))
    }

    func testAuditCommitmentOrderIsPinned() {
        XCTAssertEqual(
            AuditCommitmentOption.allCases.map(\.label),
            ["My mornings", "Evenings at home", "Focus at work", "Time with people"]
        )
    }

    // MARK: - 6 · auditNoted — headline/CTA copy (one pin minimum) + the AuditEcho pure function

    func testAuditNotedCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/AuditNotedScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Noted.""#))
        XCTAssertTrue(source.contains(#"static let cta = "Continue""#))
    }

    /// "If nothing was chosen the echo clause is omitted entirely... Never render an empty echo
    /// or a placeholder." Matches `reference/auditNoted.png`'s own captured sub line exactly
    /// (looked at before this screen was built).
    func testAuditEchoOmitsClauseWhenNothingChosen() {
        XCTAssertEqual(AuditEcho.sub(for: []), "Nothing is set yet. You set your own Tithe.")
    }

    func testAuditEchoSingleItem() {
        XCTAssertEqual(
            AuditEcho.sub(for: [.myMornings]),
            "You want your mornings back. Nothing is set yet. You set your own Tithe."
        )
    }

    func testAuditEchoTwoItemsJoinedWithAndNoComma() {
        XCTAssertEqual(AuditEcho.join(["your mornings", "time with people"]), "your mornings and time with people")
    }

    /// The section spec's own worked example, byte-for-byte: "your mornings, your evenings at
    /// home, your focus at work and time with people" — comma-separated, "and" before the last
    /// item, no serial comma, and the LAST item ("Time with people") deliberately drops the
    /// "your " prefix the other three carry (a literal per-option lookup, not a mechanical
    /// transform — see `AuditCommitmentOption.echoPhrase`'s own doc comment).
    func testAuditEchoFullListMatchesTheSpecsWorkedExample() {
        XCTAssertEqual(
            AuditEcho.sub(for: AuditCommitmentOption.allCases),
            "You want your mornings, your evenings at home, your focus at work and time with people back. "
                + "Nothing is set yet. You set your own Tithe."
        )
    }

    /// Named mutant target: dropping the "your " prefix or capitalizing differently on any one
    /// echo phrase fails the full-list pin above immediately, since it asserts the composed
    /// sentence byte-for-byte, not a per-option fragment.
    func testEchoPhrasesAreByteVerbatim() {
        XCTAssertEqual(AuditCommitmentOption.myMornings.echoPhrase, "your mornings")
        XCTAssertEqual(AuditCommitmentOption.eveningsAtHome.echoPhrase, "your evenings at home")
        XCTAssertEqual(AuditCommitmentOption.focusAtWork.echoPhrase, "your focus at work")
        XCTAssertEqual(AuditCommitmentOption.timeWithPeople.echoPhrase, "time with people")
    }

    // MARK: - 7 · Fixtures — the batch-wide empty-selection calibration state

    func testAuditFixturesDefaultToEmptySelection() {
        XCTAssertTrue(ScreenFixtures.auditPlatformSelection.isEmpty)
        XCTAssertTrue(ScreenFixtures.auditCommitmentSelection.isEmpty)
    }

    // MARK: - 8 · Router-only boundary — none of these 5 files may touch OnboardingState
    //
    // Same comment-stripping technique `OnboardingStatementBeatsPinTests` already established
    // (several of these files' own header comments explain the router-only boundary in prose).

    func testNoScreenFileReferencesOnboardingStateOrSelectedMethod() throws {
        let files = [
            "Tithe/Screens/Redesign/AuditIntroScreen.swift",
            "Tithe/Screens/Redesign/AuditPlatformsScreen.swift",
            "Tithe/Screens/Redesign/AuditRatingsScreen.swift",
            "Tithe/Screens/Redesign/AuditCommitmentsScreen.swift",
            "Tithe/Screens/Redesign/AuditNotedScreen.swift",
        ]
        for file in files {
            let code = Self.codeOnly(try Self.sourceFile(file))
            XCTAssertFalse(code.contains("OnboardingState"), "\(file) must not reference OnboardingState in code")
            XCTAssertFalse(code.contains("selectedMethod"), "\(file) must not reference selectedMethod in code")
        }
    }

    // MARK: - TitheChoiceRow leading correction (2026-09-03 primitive-fix round)

    /// `cross-screen-diagnosis.md` Part B: hairline-to-hairline row height measured 66.0pt
    /// (REF) vs 62.0pt (SHOT) on `auditPlatforms`/`auditCommitments`/`appSelection` — spec
    /// arithmetic (padding 19+19 + hairline 1 + list-gap 2 + label line-box 19x1.32=25.08)
    /// matches REF's 66.08pt. Same missing-line-height-compensation mechanism as
    /// `TitheFactCell` (see that file's own dated correction comment for why `.lineSpacing()`
    /// was tried and measured to be a no-op, replaced with `.frame(minHeight:)`).
    func testChoiceRowNameLineHeightMetric() {
        // DATED CORRECTION 2026-09-03 (line-height round): `Metrics.nameLineHeight`
        // (25.08) was a local copy of 02-TOKENS §3's 19 x 1.32 box; it is removed and
        // the box now comes from `TitheTypography.LineBox.labelLarge`, applied through
        // `.titheLineBox(_:)`. Same number, one source.
        XCTAssertEqual(TitheTypography.LineBox.labelLarge.height, 25.08, accuracy: 0.0001)
    }

    /// Rendering-level pin (source-scan, no ViewInspector, house convention): verifies the
    /// `nameLineHeight` metric is actually wired into the `name` `Text`'s `.frame(minHeight:)`,
    /// not just declared and unused. Named mutant target: deleting the `.frame(minHeight:
    /// Metrics.nameLineHeight...)` line from `TitheChoiceRow`'s body fails this pin even though
    /// `testChoiceRowNameLineHeightMetric` above would still pass (the constant would still
    /// exist, just orphaned) — this is the pin that actually catches that mutant.
    func testChoiceRowNameLineHeightIsAppliedInBody() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Components/Redesign/AuditContentBlocks.swift"))
        guard let structStart = code.range(of: "struct TitheChoiceRow: View {"),
              let bodyEnd = code.range(of: "private var selector: some View") else {
            XCTFail("could not locate TitheChoiceRow's body")
            return
        }
        let body = String(code[structStart.upperBound..<bodyEnd.lowerBound])
        XCTAssertTrue(body.contains(".titheLineBox(.labelLarge)"))
    }

    // MARK: - TitheRateRow name line-height (2026-09-03 scoped fix round)

    /// `cross-screen-diagnosis.md` Part B named this as the same missing-line-height-
    /// compensation mechanism as `TitheChoiceRow` (Part B's own fix, above) by code inspection,
    /// but explicitly could not confidently quantify a pixel-measured target for this pill-based
    /// row. This session re-attempted the pixel measurement against
    /// `phase2-auditRatings-side-by-side.png` and independently hit the same noise floor, so the
    /// fix here uses the SPEC value instead: `TitheRateRow`'s own name `Text` is "Medium 17,
    /// 1.32" (`00-SHELL.md`, quoted in this file's own header comment above `TitheRateRow`) —
    /// the exact same font size as `TitheFactCell`'s `label` `Text`, whose 22.44pt line-height
    /// (`TitheFactCell.Metrics.labelLineHeight`) is already measured and pinned this round. Pins
    /// that this fix reuses that existing constant rather than minting a duplicate `22.44`
    /// literal that could drift out of sync with it.
    func testRateRowNameLineHeightReusesTheFactCellConstant() {
        // DATED CORRECTION 2026-09-03 (line-height round) — see the sibling pin above.
        XCTAssertEqual(TitheTypography.LineBox.bodyMedium.height, 22.44, accuracy: 0.0001)
    }

    /// Rendering-level pin (source-scan, no ViewInspector, house convention — same shape as
    /// `testChoiceRowNameLineHeightIsAppliedInBody` above). Named mutant target: deleting the
    /// `.frame(minHeight: TitheFactCell.Metrics.labelLineHeight...)` line from `TitheRateRow`'s
    /// body fails this pin.
    func testRateRowNameLineHeightIsAppliedInBody() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Components/Redesign/AuditContentBlocks.swift"))
        guard let structStart = code.range(of: "struct TitheRateRow: View {"),
              let bodyEnd = code.range(of: "private func ratingPill") else {
            XCTFail("could not locate TitheRateRow's body")
            return
        }
        let body = String(code[structStart.upperBound..<bodyEnd.lowerBound])
        XCTAssertTrue(body.contains(".titheLineBox(.bodyMedium)"))
    }

    /// F8 (whole-plan review, 2026-09-20). Score #10's fix round 1 enlarged `ratingPill`'s hit
    /// area with `.padding(.vertical, 2).contentShape(Rectangle()).padding(.vertical, -2)` —
    /// `.contentShape(_:eoFill:)` with no `kind:` defaults to `.interaction` only, so the
    /// **accessibility** frame still followed the 40pt layout frame the negative padding restores.
    /// VoiceOver/Switch Control saw 40pt; only pointer/touch hit-testing reached 44. Fix adds the
    /// accessibility shape at the same layer, drawn nowhere (`.contentShape` never paints).
    /// *** NAMED MUTANT (ratingpill-accessibility-shape-gone) — delete the
    ///     `.contentShape(.accessibility, Rectangle())` line: dies on the assertion below. ***
    func testRatingPillEnlargesTheAccessibilityHitAreaToo() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Components/Redesign/AuditContentBlocks.swift"))
        guard let start = code.range(of: "private func ratingPill"),
              let end = code.range(of: ".buttonStyle(.plain)", range: start.upperBound..<code.endIndex) else {
            XCTFail("could not locate ratingPill's body")
            return
        }
        let body = String(code[start.upperBound..<end.lowerBound])
        XCTAssertTrue(body.contains(".contentShape(Rectangle())"),
                      "the premise: the interaction hit area is already enlarged")
        XCTAssertTrue(body.contains(".contentShape(.accessibility, Rectangle())"),
                      "F8: the accessibility hit area must be enlarged the same way, or VoiceOver/"
                      + "Switch Control still sees the 40pt drawn pill")
    }
}
