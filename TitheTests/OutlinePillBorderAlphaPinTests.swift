import XCTest
@testable import Tithe
import SwiftUI
import UIKit

// MARK: - OutlinePillBorderAlphaPinTests
//
// Redesign Phase 10, Task 0(b). `02-TOKENS.md §5` gives the outline-on-dark
// pill ONE border: "1pt `creamInk` @ 0.15". The prototypes draw FIVE different
// alphas on that same shape, and Phase 9b found the first of them the hard way
// — an "Add a habit" pill that was invisible on the paper ground because the
// style's 0.15 was not the markup's 0.30.
//
// This class holds the census, so the next tidy-up cannot regularise the
// numbers back to one:
//
//   0.15  Tithe Tabs.dc.html:1023 ({{ hairline }})  four degraded tab states
//   0.30  Tithe Habits.dc.html:166 / :288 ({{ rail }})
//   0.28  the same pair on the paper ground
//   0.40  Tithe Tabs.dc.html:190  obVerified "Done"  (hsSettled)
//   0.40  Tithe Tabs.dc.html:218  homeUnreadable "Try again"
//   0.55  Tithe Manifesto.dc.html:128  manifesto beats 1-4 "Continue"
//   0.62  Tithe Sign In.dc.html:102  signIn "Create an account" (bespoke pill)
//
// Only the first is 02-TOKENS §5's own number. That gap is REPORTED in the
// phase report, never resolved in the doc.
//
// Two kinds of pin here, deliberately: value pins on the primitive's pure
// lookup (`TithePillButton.Metrics`), and comment-stripped source scans on the
// call sites, because the per-node values live on `private enum Metrics` and a
// screen that stopped PASSING its override would still compile.
final class OutlinePillBorderAlphaPinTests: XCTestCase {

    // MARK: - Helpers (same technique as HomeScreensPinTests)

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
        while !FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
            let parent = directory.deletingLastPathComponent()
            guard parent.path != directory.path else { throw SourceScanError.rootNotFound(filePath) }
            directory = parent
        }
        return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
    }

    private static func codeOnly(_ source: String) -> String {
        var result = ""
        var inBlockComment = false
        for line in source.split(separator: "\n", omittingEmptySubsequences: false) {
            if inBlockComment {
                if let range = line.range(of: "*/") {
                    result += line[range.upperBound...] + "\n"
                    inBlockComment = false
                }
                continue
            }
            var working = String(line)
            if let blockStart = working.range(of: "/*") {
                if let blockEnd = working.range(of: "*/", range: blockStart.upperBound..<working.endIndex) {
                    working.removeSubrange(blockStart.lowerBound..<blockEnd.upperBound)
                } else {
                    working = String(working[working.startIndex..<blockStart.lowerBound])
                    inBlockComment = true
                }
            }
            if let commentRange = working.range(of: "//") {
                working = String(working[working.startIndex..<commentRange.lowerBound])
            }
            result += working + "\n"
        }
        return result
    }

    private func alpha(_ color: Color) -> CGFloat {
        let ui = UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return a
    }

    // MARK: - 1 · The parameter exists and defaults to the token table

    /// `borderAlpha: nil` must resolve to exactly what `borderOpacity(for:)`
    /// returns, on every bordered style. This is the pin that says "adding the
    /// parameter moved no unlisted call site" — every screen in Phases 0-9 that
    /// does not pass one is asserted here to be unchanged.
    func testNilBorderAlphaResolvesToTheStyleTableValueOnEveryBorderedStyle() {
        let bordered: [TithePillButton.Style] = [.outlineDark, .outlineLight, .outlineHabits, .outlineHabitsPaper]
        for style in bordered {
            XCTAssertEqual(TithePillButton.Metrics.borderWidth(for: style), 1, "\(style) should draw a 1pt border")
            let table = TithePillButton.Metrics.borderOpacity(for: style)
            XCTAssertEqual(
                alpha(TithePillButton.Metrics.borderColorResolved(for: style, alpha: nil)),
                CGFloat(table), accuracy: 0.001,
                "nil borderAlpha must fall back to the 02-TOKENS §5 table value for \(style)"
            )
            // The no-argument overload every pre-Phase-10 caller used must stay
            // identical to passing nil.
            XCTAssertEqual(
                alpha(TithePillButton.Metrics.borderColorResolved(for: style)),
                alpha(TithePillButton.Metrics.borderColorResolved(for: style, alpha: nil)),
                accuracy: 0.001
            )
        }
    }

    /// A non-nil alpha overrides the table — and only the alpha. The border ink
    /// itself is untouched, which is why the Habits pair stayed two STYLES (they
    /// change the ink too) rather than becoming two alphas.
    func testAnAlphaOverrideChangesTheAlphaAndNothingElse() {
        let resolved = TithePillButton.Metrics.borderColorResolved(for: .outlineDark, alpha: 0.40)
        XCTAssertEqual(alpha(resolved), 0.40, accuracy: 0.001)

        func rgb(_ color: Color) -> [CGFloat] {
            let ui = UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            ui.getRed(&r, green: &g, blue: &b, alpha: &a)
            return [r, g, b]
        }
        let base = rgb(TithePillButton.Metrics.borderColor(for: .outlineDark))
        let over = rgb(resolved)
        for index in 0..<3 {
            XCTAssertEqual(base[index], over[index], accuracy: 0.001, "overriding the alpha must not move the ink")
        }
    }

    /// A `borderAlpha:` handed to a style that draws NO border must not conjure
    /// a stroke onto a filled pill. Named mutant target: dropping the
    /// `borderWidth > 0` guard in `borderColorResolved(for:alpha:)`.
    func testAnAlphaOverrideCannotDrawABorderOnABorderlessStyle() {
        let borderless: [TithePillButton.Style] = [.primary, .quiet, .destructive, .cream, .gated]
        for style in borderless {
            XCTAssertEqual(TithePillButton.Metrics.borderWidth(for: style), 0)
            XCTAssertEqual(
                alpha(TithePillButton.Metrics.borderColorResolved(for: style, alpha: 0.9)),
                0, accuracy: 0.001,
                "\(style) draws no border; an alpha override must stay invisible"
            )
        }
    }

    // MARK: - 2 · The census — five alphas, one of them the token table's

    /// The table value stays 0.15 (02-TOKENS §5) and the Habits pair stays at
    /// their own `{{ rail }}` rungs. Named mutant target: pointing
    /// `.outlineDark` at 0.40 "since Home wants it" — which would silently move
    /// the four degraded tab states that are correctly 0.15.
    func testTheStyleTableStillCarriesTheTokenValuesAndTheHabitsRungs() {
        XCTAssertEqual(TithePillButton.Metrics.borderOpacity(for: .outlineDark), 0.15, accuracy: 0.0001)
        XCTAssertEqual(TithePillButton.Metrics.borderOpacity(for: .outlineLight), 0.14, accuracy: 0.0001)
        XCTAssertEqual(TithePillButton.Metrics.borderOpacity(for: .outlineHabits), 0.30, accuracy: 0.0001)
        XCTAssertEqual(TithePillButton.Metrics.borderOpacity(for: .outlineHabitsPaper), 0.28, accuracy: 0.0001)
    }

    /// `Tithe Tabs.dc.html:190` and `:218`. Both Home outline pills pass 0.40,
    /// and the constant they pass is the one the file declares — checked as
    /// source text because `RedesignHomeScreen.Metrics` is `private`.
    func testHomeOutlinePillsPassTheZeroPointFourZeroFromTabsMarkup() throws {
        let raw = try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift")
        let code = Self.codeOnly(raw)
        XCTAssertTrue(
            code.contains("static let homeOutlineBorderAlpha: Double = 0.40"),
            "Tithe Tabs.dc.html:190/:218 draw rgba(245,241,234,0.40)"
        )
        // Step 2, Task 10 (DATED CORRECTION, 2026-09-29): H7's "Done" is now the handoff board's
        // quiet tone (`Home Workbench.dc.html`, H7: `background:rgba(245,241,234,0.08)`, no stroke),
        // pinned in `HomeScreensPinTests.testTransferSettledDrawsTheBoardsH7`. The unreadable
        // "Try again" is the one Home outline pill left passing 0.40 (H9's task re-reads it).
        XCTAssertEqual(
            code.components(separatedBy: "borderAlpha: Metrics.homeOutlineBorderAlpha").count - 1, 1,
            "the unreadable 'Try again' passes it"
        )
        // Neither may quietly fall back to the bare style.
        XCTAssertFalse(code.contains("TithePillButton(Copy.doneCTA, style: .outlineDark) {}"))
        XCTAssertFalse(code.contains("TithePillButton(Copy.tryAgainCTA, style: .outlineDark) {}"))
    }

    /// `Tithe Manifesto.dc.html:128` — `last ? '0' : '1px solid
    /// rgba(237,231,211,0.55)'`. The FINAL beat is a filled primary and must
    /// keep passing `nil`; only beats 1-4 carry the override.
    func testManifestoBeatOutlinePassesZeroPointFiveFiveAndOnlyOnTheNonFinalBeats() throws {
        let raw = try Self.sourceFile("Tithe/Screens/Redesign/ManifestoScreen.swift")
        let code = Self.codeOnly(raw)
        XCTAssertTrue(code.contains("static let beatOutlineBorderAlpha: Double = 0.55"))
        XCTAssertTrue(
            code.contains("borderAlpha: isLastBeat ? nil : Metrics.beatOutlineBorderAlpha"),
            "the final beat is a filled primary — it must not carry a border alpha"
        )
    }

    /// The one family that keeps 02-TOKENS §5's own 0.15, because its markup
    /// agrees: `:353`/`:450` draw `{{ hairline }}`, `:1023` resolves it to
    /// `rgba(245,241,234,0.15)`. Pinned as an ABSENCE so a later sweep cannot
    /// "finish the job" by giving these four the 0.40 Home uses.
    func testDegradedTabStatesTakeNoOverrideBecauseTheirMarkupIsTheTokenValue() throws {
        let raw = try Self.sourceFile("Tithe/Components/Redesign/TabSurfaceBlocks.swift")
        let code = Self.codeOnly(raw)
        XCTAssertTrue(code.contains("TithePillButton(title, style: .outlineDark, action: tap)"))
        XCTAssertFalse(code.contains("borderAlpha"), "Tithe Tabs.dc.html:353/:450 draw {{ hairline }} = 0.15")
    }

    /// `signIn`'s "Create an account" is a BESPOKE pill (its border ink is
    /// `flowCreamDark` `#EDE7D3`, not `creamInk`), and it already carried its
    /// own 0.62 before this task. Pinned so a later consolidation onto
    /// `TithePillButton` does not drop the alpha on the way.
    func testSignInThresholdPillKeepsItsOwnSixtyTwoPercentBorder() throws {
        let raw = try Self.sourceFile("Tithe/Screens/Redesign/SignInScreen.swift")
        let code = Self.codeOnly(raw)
        XCTAssertTrue(code.contains("outlineBorderOpacity"))
        XCTAssertTrue(
            code.contains("Capsule().stroke(TitheColors.flowCreamDark.opacity(Metrics.outlineBorderOpacity), lineWidth: 1)")
        )
    }

    // MARK: - 3 · Boundary

    /// Task 0(b) is a border alpha and nothing else. No call site it touched may
    /// have grown an engine, a service or a money-path reference in the process.
    func testTheThreeTouchedFilesStayRouterOnlyVisual() throws {
        let files = [
            "Tithe/Components/Redesign/TithePillButton.swift",
            "Tithe/Screens/Redesign/HomeScreen.swift",
            "Tithe/Screens/Redesign/ManifestoScreen.swift",
            "Tithe/Components/Redesign/TabSurfaceBlocks.swift",
        ]
        let forbidden = ["Dwolla", "Plaid", "StoreKit", "SessionEngine", "Firestore", "SettlementService"]
        for file in files {
            let code = Self.codeOnly(try Self.sourceFile(file))
            for symbol in forbidden {
                XCTAssertFalse(code.contains(symbol), "\(file) must not reference \(symbol)")
            }
        }
    }
}
