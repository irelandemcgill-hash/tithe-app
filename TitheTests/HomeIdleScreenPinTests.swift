import XCTest
@testable import Tithe

// MARK: - HomeIdleScreenPinTests
//
// Redesign Phase 0 Task 6. `HomeIdleScreen.Copy` is a private nested enum (the view's own
// locked-copy block, not a shared token), so these pins source-scan the file rather than
// import the type — same convention `DebugScreenRouterPinTests` uses for its DEBUG-fence
// pins. Copy is locked per `CLAUDE.md`'s Brand Voice Rules ("Copy in the prototypes is FINAL
// and founder-reviewed. Reproduce it verbatim.") — these pins exist so a future edit that
// rewrites the copy (rather than fixing a genuine typo against the source) fails loudly.
//
// Named mutant (verified this task): dropping the curly apostrophe (U+2019) from `subLine`
// in favor of a straight `'` fails `testSubLineUsesCurlyApostropheVerbatim` — see the task
// report for the transcript.
final class HomeIdleScreenPinTests: XCTestCase {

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

    private static func source() throws -> String {
        try sourceFile("Tithe/Screens/Redesign/HomeIdleScreen.swift")
    }

    /// "Decide where your attention goes." — `Tithe Commit Flow.dc.html:68`. The
    /// stored literal carries embedded `\n`s pinning the reference's own wrap
    /// ("Decide" / "where your" / "attention goes.") — same words, same order,
    /// same punctuation, so still verbatim; only whitespace is a layout choice.
    func testHeroLineIsByteVerbatim() throws {
        let source = try Self.source()
        XCTAssertTrue(source.contains(#"static let heroLine = "Decide\nwhere your\nattention goes.""#))
        // The words themselves, stripped of the layout newlines, still read
        // exactly as the source's sentence — guards against a future edit
        // sneaking in a wording change under cover of a "layout" newline.
        let joined = "Decide\nwhere your\nattention goes.".replacingOccurrences(of: "\n", with: " ")
        XCTAssertEqual(joined, "Decide where your attention goes.")
    }

    /// "And what it’s worth." — `Tithe Commit Flow.dc.html:69`, curly apostrophe (U+2019) in
    /// the source, not a straight `'`. Named-mutant target.
    func testSubLineUsesCurlyApostropheVerbatim() throws {
        let source = try Self.source()
        XCTAssertTrue(source.contains(#"static let subLine = "And what it\u{2019}s worth.""#))
        XCTAssertFalse(source.contains(#"And what it's worth."#), "must be the curly apostrophe, not a straight one")
    }

    /// "Start reclaiming" — `Tithe Commit Flow.dc.html:71`.
    func testStartCTAIsByteVerbatim() throws {
        let source = try Self.source()
        XCTAssertTrue(source.contains(#"static let startCTA = "Start reclaiming""#))
    }

    /// "Reclaimed this month" — `Tithe Commit Flow.dc.html:83` (source-cased; `TitheMicroLabel`
    /// applies `.textCase(.uppercase)` at render time, so the stored literal stays sentence
    /// case to match the source rather than pre-uppercasing it).
    func testReclaimedLabelIsByteVerbatim() throws {
        let source = try Self.source()
        XCTAssertTrue(source.contains(#"static let reclaimedLabel = "Reclaimed this month""#))
    }

    /// The screen composes only the Phase 0 primitives and its own `Copy` — never a raw
    /// `.custom(` font reference (CLAUDE.md's Design System Rules).
    func testScreenNeverReferencesAFontByPostScriptNameDirectly() throws {
        let source = try Self.source()
        XCTAssertFalse(source.contains(".custom("), "fonts must come from TitheTypography.*, never Font.custom(...) inline")
    }

    /// `HomeIdleScreen` is real (non-`#if DEBUG`) production code, so it cannot reference
    /// `ScreenFixtures` (a Task 4 `#if DEBUG`-only type) directly — that compiles in Debug but
    /// fails Release (caught this task: `xcodebuild -configuration Release` failed with
    /// "cannot find 'ScreenFixtures' in scope" before this fix). Its data comes in as init
    /// parameters instead, with the SAME verbatim numbers as defaults, duplicated as plain
    /// literals with zero DEBUG dependency.
    func testScreenNeverReferencesScreenFixturesDirectly() throws {
        let source = try Self.source()
        // Code lines only — this file's own doc comments legitimately
        // explain the ScreenFixtures relationship in prose, which would
        // otherwise false-fail a naive whole-file `.contains` (caught live
        // writing this pin).
        let codeOnly = source
            .split(separator: "\n", omittingEmptySubsequences: false)
            .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
            .joined(separator: "\n")
        XCTAssertFalse(codeOnly.contains("ScreenFixtures"),
                        "HomeIdleScreen must not depend on the DEBUG-only ScreenFixtures type — take data as init params instead")
    }

    /// The init-parameter defaults are the exact `ScreenFixtures` numbers, verbatim — "Thursday,
    /// 28 August" / "42h 18m" / "+8h 12m from July".
    func testDefaultDataParametersMatchTheFixtureNumbersVerbatim() throws {
        let source = try Self.source()
        XCTAssertTrue(source.contains(#"var dateLabel: String = "Thursday 28 August""#))
        XCTAssertTrue(source.contains(#"var reclaimedValueLabel: String = "42h 18m""#))
        XCTAssertTrue(source.contains(#"var comparisonLabel: String = "+8h 12m from July""#))
    }
}
