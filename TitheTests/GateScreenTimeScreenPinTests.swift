import XCTest
@testable import Tithe

// MARK: - GateScreenTimeScreenPinTests
//
// Redesign Phase 1 (`_claude_code/screens/01-cold-start.md`, `gateScreenTime` row). Copy is
// locked per CLAUDE.md's Brand Voice Rules ("Copy in the prototypes is FINAL and founder-
// reviewed. Reproduce it verbatim.") — sourced from `Tithe Prototype.dc.html`'s
// `case 'gateScreenTime'`. Source-scans the file rather than importing the type, matching
// `HomeIdleScreenPinTests`' convention (the `Copy`/`Metrics` enums are private).
//
// Named mutant (verified this task): dropping the trailing period from `headline` fails
// `testHeadlineIsByteVerbatim`; changing "Not now" to "Not Now" fails
// `testSecondaryCTAIsByteVerbatim` — see the Phase 1 report for the transcript.
//
// `testHeadlineUsesTheStatementRung` pins the fix-round correction documented in
// `.superpowers/sdd/2026-09-02-redesign-phase0/gate-width-diagnosis.md`: this screen's
// prototype data (`Tithe Prototype.dc.html`'s `case 'gateScreenTime'`) sets neither
// `display` nor `statement`, but `Tithe Prototype.dc.html`'s shared headline block defaults to
// its `isStatement` branch (line 128, 38px Bold/-0.038em) for a plain state screen like this
// one — `TitheTypography.statementHeadline`/`RedesignTracking.statementHeadline`, NOT
// `.headlineBold`/`RedesignTracking.headlineBold` (34pt/-0.03em, the template's unrelated
// `isTitle` default-fallback rung), which the screen called before the fix. Named mutant
// (verified this task): swapping back to `.headlineBold`/`RedesignTracking.headlineBold` fails
// this pin — reverted, re-verified green.
final class GateScreenTimeScreenPinTests: XCTestCase {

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
        try sourceFile("Tithe/Screens/Redesign/GateScreenTimeScreen.swift")
    }

    /// "Screen Time access was turned off." — `Tithe Prototype.dc.html`'s `case 'gateScreenTime'`.
    func testHeadlineIsByteVerbatim() throws {
        let source = try Self.source()
        XCTAssertTrue(source.contains(#"static let headline = "Screen Time access was turned off.""#))
    }

    /// "Tithe needs Screen Time access to shield your time. Nothing is shielded until it is
    /// back on." — same source case. The retired line "Without it, nothing holds" (spec's own
    /// copy note) must never appear here.
    func testSubIsByteVerbatimAndNeverCarriesTheRetiredLine() throws {
        let source = try Self.source()
        XCTAssertTrue(source.contains(
            #"static let sub = "Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on.""#
        ))
        XCTAssertFalse(source.contains("Without it, nothing holds"),
                        "the retired line must never reappear (01-cold-start.md's own copy note)")
    }

    func testPrimaryCTAIsByteVerbatim() throws {
        let source = try Self.source()
        XCTAssertTrue(source.contains(#"static let primaryCTA = "Open Settings""#))
    }

    /// Named-mutant target: "Not Now" (title case) must fail this pin.
    func testSecondaryCTAIsByteVerbatim() throws {
        let source = try Self.source()
        XCTAssertTrue(source.contains(#"static let secondaryCTA = "Not now""#))
        XCTAssertFalse(source.contains(#""Not Now""#))
    }

    /// The headline is rendered at the "statement" type-ramp rung (38pt Bold, -0.038em tracking),
    /// not the unrelated "title" rung (34pt, -0.03em) — see the type-level doc comment and this
    /// class's own header note for the diagnosis. Scoped to the `head` computed property (code,
    /// not the header-comment prose, which legitimately mentions `headlineBold` while explaining
    /// the fix) so a mutant that reintroduces the old call site is actually caught.
    func testHeadlineUsesTheStatementRung() throws {
        let source = try Self.source()
        guard let headStart = source.range(of: "private var head: some View {") else {
            XCTFail("expected `private var head: some View {` in GateScreenTimeScreen.swift")
            return
        }
        guard let headEnd = source.range(of: "\n    }", range: headStart.upperBound..<source.endIndex) else {
            XCTFail("expected the `head` property's closing brace")
            return
        }
        let headBody = source[headStart.upperBound..<headEnd.lowerBound]
        XCTAssertTrue(headBody.contains("TitheTypography.statementHeadline"),
                       "the headline must use the statement rung (38pt Bold) per the width diagnosis")
        XCTAssertTrue(headBody.contains("TitheTypography.RedesignTracking.statementHeadline"))
        XCTAssertFalse(headBody.contains("TitheTypography.headlineBold"),
                        "named-mutant target: reverting to the title rung (34pt) must fail this pin")
        XCTAssertFalse(headBody.contains("TitheTypography.RedesignTracking.headlineBold"))
    }

    /// No eyebrow anywhere in this file — "the screen states the condition, so an eyebrow would
    /// repeat it" (01-cold-start.md).
    func testScreenNeverRendersAnEyebrow() throws {
        let source = try Self.source()
        XCTAssertFalse(source.contains("TitheMicroLabel"),
                        "gateScreenTime has no eyebrow — TitheMicroLabel must not appear")
    }

    /// The screen composes only the Phase 0 primitives and its own `Copy` — never a raw
    /// `.custom(` font reference (CLAUDE.md's Design System Rules).
    func testScreenNeverReferencesAFontByPostScriptNameDirectly() throws {
        let source = try Self.source()
        XCTAssertFalse(source.contains(".custom("), "fonts must come from TitheTypography.*, never Font.custom(...) inline")
    }

    /// This screen is router-only this task (see its own BOUNDARY doc comment) — it must not
    /// reference `HomeView`, `focusAuthService`, or any authorization/revocation type, which
    /// would signal an undocumented attempt to wire production behavior from this file.
    func testScreenDoesNotReferenceProductionAuthorizationTypes() throws {
        let source = try Self.source()
        let codeOnly = source
            .split(separator: "\n", omittingEmptySubsequences: false)
            .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
            .joined(separator: "\n")
        XCTAssertFalse(codeOnly.contains("FocusAuthorizationService"))
        XCTAssertFalse(codeOnly.contains("HomeView"))
        XCTAssertFalse(codeOnly.contains("HomeRepairHero"))
    }
}
