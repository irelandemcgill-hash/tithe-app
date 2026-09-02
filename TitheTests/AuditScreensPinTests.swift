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
}
