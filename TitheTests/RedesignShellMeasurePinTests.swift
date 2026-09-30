import XCTest
@testable import Tithe

// MARK: - RedesignShellMeasurePinTests
//
// Phase 7 Task 0 (b)/(c)/(d) — the three follow-ups `lineheight-round-report.md`
// left open:
//
//   (b) `Tithe Prototype.dc.html:869` gives EVERY shell sub a `max-width`
//       (`subMeasure: stmt ? '30ch' : (centeredFlow ? '28ch' : '33ch')`) and
//       several screens applied none. `TitheSubMeasure` now carries all three
//       branches; these pins hold the numbers and hold every call site to
//       having one.
//   (c) The report's premise — "conseqActive/conseqExpired share one view but
//       have OPPOSITE statement flags, so their subs want two different line
//       boxes" — does not survive a read of the markup: `:1396-1419` gives
//       NEITHER node a `sub` at all, and neither sets `statement`. Nothing to
//       drive. What the read DID find is that `conseqCompleted` — which the
//       shell derives as a statement screen — was rendering its sub at the
//       non-statement 1.45 box while the rest of that same view already
//       treated it as a statement. Pinned below.
//   (d) Three roles had no line box because 02-TOKENS §3 has no row for them.
//       §3 still has none (reported); each now takes its line-height from the
//       markup declaration cited on its enum case. `RedesignTokenPinTests`'s
//       §3 transcription holds the NUMBERS; the pin here holds the
//       APPLICATION, which is where the value is.
//
// Named mutants (Phase 7 plan), each run and seen to fail, then restored
// byte-identical — see the Phase 7 report for the transcript:
//   * `TitheSubMeasure.centered.characters` 28 -> 30
//   * delete the `TitheSubMeasure` frame from `ProblemScreen.swift`'s sub
//   * `TitheTabBar`'s `.titheLineBox(.tabLabel)` deleted
//   * `ConsequenceCompletedScreen`'s sub box `.subLargeStatement` -> `.subLarge`
final class RedesignShellMeasurePinTests: XCTestCase {

    // MARK: - Source access

    private enum SourceScanError: Error, CustomStringConvertible {
        case rootNotFound(String)

        var description: String {
            switch self {
            case .rootNotFound(let from): return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    private static func repositoryRoot(from filePath: String = #filePath) throws -> URL {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return directory
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SourceScanError.rootNotFound(filePath)
    }

    private static func sourceFile(_ relativePath: String) throws -> String {
        try String(contentsOf: repositoryRoot().appendingPathComponent(relativePath), encoding: .utf8)
    }

    // MARK: - (b) 1 · the three branches carry the markup's own `ch` counts

    /// `Tithe Prototype.dc.html:869` verbatim:
    ///
    ///     subMeasure: stmt ? '30ch' : (centeredFlow ? '28ch' : '33ch')
    ///
    /// and `:133`'s own `font-size:19px` on the Roman sub face, which is what
    /// the `ch` resolves against. Pinning the resolution (not just the count)
    /// is the point: a `ch` is the "0" advance of THAT face at THAT size, and
    /// reading it off any other pair would silently produce a different measure.
    func testSubMeasureBranchesCarryTheMarkupsOwnCharacterCounts() {
        XCTAssertEqual(TitheSubMeasure.statement.characters, 30, accuracy: 0.0001)
        XCTAssertEqual(TitheSubMeasure.centered.characters, 28, accuracy: 0.0001)
        XCTAssertEqual(TitheSubMeasure.standard.characters, 33, accuracy: 0.0001)

        XCTAssertEqual(TitheSubMeasure.face, TitheTypography.Face.roman)
        XCTAssertEqual(TitheSubMeasure.size, 19, accuracy: 0.0001)

        let unit = TitheMeasure.zeroAdvance(face: TitheTypography.Face.roman, size: 19)
        XCTAssertGreaterThan(unit, 0, "a ch of 0 would collapse every sub to one word per line")
        for branch in [TitheSubMeasure.statement, .centered, .standard] {
            XCTAssertEqual(branch.points, branch.characters * unit, accuracy: 0.0001,
                           "\(branch) must resolve against the sub's own face and size")
        }
        // Ordering, so a future edit cannot swap two branches and still pass
        // the three equalities above.
        XCTAssertLessThan(TitheSubMeasure.centered.points, TitheSubMeasure.statement.points)
        XCTAssertLessThan(TitheSubMeasure.statement.points, TitheSubMeasure.standard.points)
    }

    // MARK: - (b) 2 · every shell sub in the redesign carries a measure

    /// The failure this closes is an OMISSION, so the pin is a sweep rather
    /// than a list: every `Text` in `Tithe/Screens/Redesign/` that takes a
    /// `subLarge` line box is a shell sub, and the shell gives every shell sub
    /// a `max-width`. A new screen that adds a sub without one fails here
    /// instead of quietly wrapping differently from its reference.
    func testEveryRedesignShellSubCarriesTheShellsOwnMeasure() throws {
        let directory = try Self.repositoryRoot().appendingPathComponent("Tithe/Screens/Redesign")
        let names = try FileManager.default.contentsOfDirectory(atPath: directory.path)
            .filter { $0.hasSuffix(".swift") }
            .sorted()
        XCTAssertGreaterThan(names.count, 30, "the Redesign screens directory should not be near-empty")

        var sitesChecked = 0
        for name in names {
            let lines = try String(contentsOf: directory.appendingPathComponent(name), encoding: .utf8)
                .split(separator: "\n", omittingEmptySubsequences: false)
                .map(String.init)
            for (index, line) in lines.enumerated() {
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                guard trimmed.hasPrefix(".titheLineBox(.subLarge") else { continue }
                sitesChecked += 1
                // The measure is applied on the same chain, within a few lines
                // (the intervening lines are this program's own citation
                // comments, which are required and are not slack).
                let window = lines[index..<min(index + 12, lines.count)].joined(separator: "\n")
                XCTAssertTrue(
                    window.contains("TitheSubMeasure."),
                    "\(name):\(index + 1) renders a shell sub with no `Tithe Prototype.dc.html:869` measure"
                )
            }
        }
        // 2026-09-30 (step 3, Task 14): E8b's line left the shell-sub set (the board draws it full
        // width, no shell measure), so the floor is 17.
        XCTAssertGreaterThanOrEqual(sitesChecked, 17,
                                    "the sweep found fewer sub sites than the 18 this round wired — did a screen lose its sub?")
    }

    // MARK: - (c) · the derived statement flag drives conseqCompleted's box

    /// `conseqCompleted` (`Tithe Prototype.dc.html:1405-1410`) sets no
    /// `statement` key and carries NO block from `:754`'s `hasBlock` list, so
    /// `stmt` derives to true and `subLead` is 1.50. The view already treated
    /// it as a statement everywhere else (headGap 16, bottom-anchored, 30ch);
    /// the line box was the one place it disagreed with itself.
    ///
    /// Pinned by source scan because the box is a modifier on a `Text`, not a
    /// value any pure API exposes — same technique the router and tab-bar pins
    /// already use.
    /// REWRITTEN 2026-09-30 (step 3, Task 14). E8b and E8c are drawn from the handoff board now
    /// (`Session Loop Workbench.dc.html`: `font-size:19px;line-height:1.35`), not the prototype
    /// node whose derived statement flag gave 1.50. The board draws both lines full width with no
    /// shell measure, so neither is a shell sub: each takes the 19pt box (`.labelLarge`, 1.32, the
    /// nearest rung to 1.35), and E8c grows the line the board draws (P-155).
    func testConseqCompletedSubUsesTheDerivedStatementLineBox() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/ConsequenceScreens.swift")
        guard let completed = source.range(of: "struct ConsequenceCompletedScreen"),
              let carried = source.range(of: "struct ConsequenceCarriedScreen") else {
            return XCTFail("the consequence screens were not found")
        }
        let completedBody = String(source[completed.lowerBound...].prefix(2600))
        XCTAssertTrue(completedBody.contains(".titheLineBox(.labelLarge)"), "E8b's line is the board's 19pt line, full width")
        XCTAssertFalse(completedBody.contains(".titheLineBox(.subLargeStatement)"), "the prototype's 1.50 box is retired")
        let carriedBody = String(source[carried.lowerBound..<completed.lowerBound])
        XCTAssertTrue(carriedBody.contains(".titheLineBox(.labelLarge)"), "E8c draws P-155 as the board's 19pt line, full width")
    }

    // MARK: - (d) · the three table-gap roles are applied where they were read

    /// Each role's NUMBERS are pinned by `RedesignTokenPinTests`'s §3
    /// transcription. What matters here is that the three sites that went
    /// boxless for want of a §3 row now carry the box read off their own
    /// markup declaration — the omission, not the arithmetic, was the defect.
    func testTheThreeTableGapRolesAreAppliedAtTheirCallSites() throws {
        // Step 2, Task 12 (DATED CORRECTION, 2026-09-29): the alert card's row is the handoff
        // board's H12 (`font-weight:500;font-size:17px;line-height:1.3`), `Handoff.labelStrong`;
        // the retired board's 15/1.45 row (`Tithe Tabs.dc.html:236`) is gone with its card.
        let home = try Self.sourceFile("Tithe/Screens/Redesign/HomeScreen.swift")
        XCTAssertTrue(home.contains(".font(TitheTypography.Handoff.labelStrong)"),
                      "the H12 alert card's Medium 17 row")

        let tabBar = try Self.sourceFile("Tithe/Components/Redesign/TitheTabBar.swift")
        XCTAssertTrue(tabBar.contains(".titheLineBox(.microLabel)"),
                      "the handoff tab label's Futura 11/1.20 box (D1, 2026-09-29; was the prototype's 12/1.20 `.tabLabel`)")

        let dealCell = try Self.sourceFile("Tithe/Components/Redesign/OnboardingContentBlocks.swift")
        XCTAssertTrue(dealCell.contains("case .sentence: return .dealSentence"),
                      "Tithe Prototype.dc.html:321 + :1064 — the deal sentence rung is 21/1.22, not stepBody's 20/1.24")
        XCTAssertFalse(dealCell.contains("case .sentence: return .stepBody"),
                       "the borrowed 20pt box was 0.82pt short of the markup's own 21 x 1.22")
    }
}
