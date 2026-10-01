import XCTest
@testable import Tithe
import SwiftUI

// MARK: - AccessibilitySizeFallbackPinTests
//
// The H-3-residual pin (polish round, 2026-09-07).
//
// The fix round measured three redesign screens clipping at AX5 and handed
// them on: `fulfill` (5,359px of ink in the 836..874pt bottom inset, "Confirm
// on my word" cut off), `habHold` (12,920px, both actions below the frame) and
// `commitReview`. All three now carry `TitheAccessibilitySizeFallback`, the
// house pattern from `ExitGateBody` (`Tithe/Views/EarlyExitDecisionView.swift`,
// written after a 2026-07-06 QA finding on the money screen).
//
// WHAT WAS MEASURED, on a signed build on `tithe-redesign-p10-sim`, before and
// after, at three sizes each (18 shots):
//
//   ink in the 836..874pt bottom inset      L        XL       AX5 before   AX5 after
//   fulfill                                 0        0         5,359         0
//   habHold                                 0        0        12,920         0
//   commitReview (the photograph, by design) 11,383  8,905      2,112       2,112
//
//   pixel delta before -> after             L        XL        AX5
//   fulfill                                 0.0000%  0.0000%  16.4344%
//   habHold                                 0.0000%  0.0000%  28.4524%
//   commitReview                            0.0000%  0.0000%   0.0000%
//
// L and XL are byte-identical, which is the point: the modifier returns its
// content untouched below `isAccessibilitySize`, so the default rendering is
// unchanged BY CONSTRUCTION and the 0.0000% is a confirmation rather than the
// argument. `commitReview` is 0.0000% at AX5 too — its content already fits,
// so `minHeight: geo.size.height` reproduces the identical layout; the
// modifier is a guard there, not a fix, and `commitReview`'s real AX5 residual
// (the note sitting on the unscrimmed photograph) is a scrim decision this
// round did not take. Recorded in the polish-round report, not hidden here.
//
// Reachability was verified by driving the simulator, not inferred from the
// inset count: at AX5, scrolling `fulfill` brings "Confirm on my word" fully
// into the frame and scrolling `habHold` brings both "Lift the shield" and
// "End now instead" into it (`polish-ax5-reachability-fulfill-habHold.png`).
// `TitheSlideToCommit`'s `DragGesture` was confirmed still live inside the AX5
// `ScrollView` on `commitReview` — the knob tracked 36.0 -> 60.0 -> 61.3pt
// across a slow ten-sample drag while the progress fill grew 85.7 -> 150.3pt,
// so the vertical scroll view does not steal the horizontal drag.
//
// Named mutants (each verified to fail, then restored byte-identical):
// - `Gate.usesFallback` widened to `size >= .xLarge`
//     -> `testTheGateIsAccessibilitySizesOnly…` dies.
// - `.scrollBounceBehavior(.basedOnSize)` deleted from the modifier
//     -> `testTheFallbackIsTheHousePattern` dies.
// - `.titheAccessibilitySizeFallback()` added to a fourth screen
//     -> `testTheFallbackSitesAreExactlyTheThreeMeasuredScreens` dies.
// - `.titheAccessibilitySizeFallback()` removed from `HabitsScreens.swift`
//     -> `testTheThreeMeasuredScreensCarryTheFallback` dies (run alone: it
//        blinds the site rule above).
final class AccessibilitySizeFallbackPinTests: XCTestCase {

    /// The three screens the fix round MEASURED, and the only three that may
    /// carry the modifier. Adding a fourth is a design decision with its own
    /// before/after capture, not a sprinkle.
    private static let fallbackSites: Set<String> = [
        "Tithe/Screens/Redesign/ObligationScreens.swift",        // fulfill
        "Tithe/Screens/Redesign/HabitsScreens.swift",            // habHold
        "Tithe/Screens/Redesign/CommitFlowSessionScreens.swift", // commitReview
    ]

    private static let modifierFile = "Tithe/Components/Redesign/TitheAccessibilitySizeFallback.swift"

    private static let sweptDirectories = [
        "Tithe/Screens/Redesign",
        "Tithe/Components/Redesign",
    ]

    private func sweep() throws -> [(path: String, code: String)] {
        var root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        while !FileManager.default.fileExists(atPath: root.appendingPathComponent("Tithe.xcodeproj").path) {
            let parent = root.deletingLastPathComponent()
            guard parent.path != root.path else {
                XCTFail("could not locate Tithe.xcodeproj — the sweep would scan nothing")
                return []
            }
            root = parent
        }
        var out: [(String, String)] = []
        for directory in Self.sweptDirectories {
            let url = root.appendingPathComponent(directory)
            let names = try FileManager.default.contentsOfDirectory(atPath: url.path)
                .filter { $0.hasSuffix(".swift") }
                .sorted()
            for name in names {
                let source = try String(contentsOf: url.appendingPathComponent(name), encoding: .utf8)
                out.append(("\(directory)/\(name)", RedesignSourceScan.codeOnly(source)))
            }
        }
        return out
    }

    // MARK: - 1 · The gate

    /// The binding acceptance line is `05-VISUAL-VERIFICATION.md` §5's "Dynamic
    /// Type one step up does not clip". One step up from `.large` is `.xLarge`,
    /// and the DESIGNED layout has to survive it — a gate that fired there
    /// would swap the layout on the very size the checklist judges and move
    /// every XL rendering in the programme. AX5 is best-effort and is where the
    /// fallback belongs.
    func testTheGateIsAccessibilitySizesOnlySoTheBindingStepUpKeepsTheDesignedLayout() {
        for size: DynamicTypeSize in [.xSmall, .small, .medium, .large, .xLarge, .xxLarge, .xxxLarge] {
            XCTAssertFalse(TitheAccessibilitySizeFallback.Gate.usesFallback(size),
                           "\(size) is a STANDARD size — it must keep the designed layout. `.xLarge` in "
                           + "particular is the 'one step up' the acceptance checklist judges.")
        }
        for size: DynamicTypeSize in [.accessibility1, .accessibility2, .accessibility3,
                                      .accessibility4, .accessibility5] {
            XCTAssertTrue(TitheAccessibilitySizeFallback.Gate.usesFallback(size),
                          "\(size) is an accessibility size — the content must become reachable rather than clipped")
        }
    }

    // MARK: - 2 · The pattern is the house one

    /// A `ScrollView` alone is not the pattern. `ExitGateBody` carries three
    /// parts — the accessibility-size branch, `minHeight: geo.size.height` so a
    /// short AX layout still fills the viewport, and
    /// `.scrollBounceBehavior(.basedOnSize)` so it does not bounce like a long
    /// one — plus an `else` branch that returns the content UNTOUCHED, which is
    /// what makes the default rendering unchanged by construction.
    /// Founder ruling 2026-09-19, verbatim: "i want to cap text at 100%. this is way too large"
    /// (after seeing the path screen at the old 135% ceiling, FD-124(b)). The app-wide ceiling is the
    /// system default size; smaller sizes still scale down. Supersedes the 2026-07-19 `.accessibility1`
    /// ruling. VoiceOver, contrast and motion accommodations are untouched.
    /// *** NAMED MUTANT (type-ceiling-135) — put `.accessibility1` back: dies here. ***
    ///
    /// 2026-09-30 (T11, fix round D): the ceiling's one literal moved into the shared
    /// `titheTypeCeiling()` (`TitheDesignSystem.swift`), which the root and every presenter apply,
    /// because presented content does not inherit the root's cap. The root carries no literal of
    /// its own now; the presenter count is pinned in `RedesignSessionLoopFlowPinTests`.
    func testTheAppWideTextCeilingIsTheDefaultSize() throws {
        let app = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/TitheApp.swift"))
        XCTAssertFalse(app.contains("DynamicTypeSize."), "the root applies the shared ceiling, not a literal")
        XCTAssertTrue(app.contains(".titheTypeCeiling()"), "the root applies the shared ceiling")
        // Line comments only: the tokens file's prose names `Tithe/Fonts/*.ttf`, whose `/*` the
        // block-comment strip would read as a comment running to the end of the file.
        let code = try RedesignSourceScan.sourceFile("Tithe/Design/TitheDesignSystem.swift")
            .split(separator: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
            .joined(separator: "\n")
        let ceilings = code.components(separatedBy: "dynamicTypeSize(...DynamicTypeSize.").dropFirst()
            .map { String($0.prefix { $0 != ")" }) }
        XCTAssertEqual(ceilings, ["large"], "exactly one app-wide ceiling, and it is the default size")
    }

    func testTheFallbackIsTheHousePattern() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(Self.modifierFile))

        XCTAssertTrue(code.contains("Gate.usesFallback(dynamicTypeSize)"),
                      "the modifier no longer branches on the pinned gate")
        XCTAssertTrue(code.contains("ScrollView(showsIndicators: false)"),
                      "the accessibility branch must scroll — that is the whole fix")
        XCTAssertTrue(code.contains("minHeight: geo.size.height"),
                      "without the viewport floor a short AX layout collapses and the screen's own "
                      + "bottom-anchored blocks jump up — `ExitGateBody.accessibilityLayout`'s own reason")
        XCTAssertTrue(code.contains(".scrollBounceBehavior(.basedOnSize)"),
                      "a layout that happens to fit must not bounce like a much longer one")
        XCTAssertTrue(code.contains("} else {\n            content\n        }"),
                      "the standard-size branch must return the content UNTOUCHED. Anything wrapped around it "
                      + "here moves every captured node in the programme, and the 0.0000% L/XL deltas this "
                      + "round measured stop being a property of the code path.")
    }

    // MARK: - 3 · Applied where it was measured, and nowhere else

    func testTheThreeMeasuredScreensCarryTheFallback() throws {
        for path in Self.fallbackSites.sorted() {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
            XCTAssertTrue(code.contains(".titheAccessibilitySizeFallback()"),
                          "\(path) no longer carries the accessibility-size fallback — its screen was MEASURED "
                          + "clipping at AX5 (see this file's header table)")
        }
    }

    /// Two-way, the shape `testUppercaseIsConfinedToItsAllowList` uses: a
    /// fourth site fails, and so does deleting one of the three without
    /// deleting its row.
    func testTheFallbackSitesAreExactlyTheThreeMeasuredScreens() throws {
        var seen: Set<String> = []
        for file in try sweep()
        where file.path != Self.modifierFile && file.code.contains(".titheAccessibilitySizeFallback()") {
            seen.insert(file.path)
        }
        XCTAssertEqual(seen, Self.fallbackSites,
                       "the fallback's call sites no longer match the three MEASURED screens. Applying it to a "
                       + "fourth screen changes that screen's AX layout and needs its own before/after capture; "
                       + "removing it from one of these three reopens a measured clip.")
    }

    /// The sweep must actually visit the tree, or the rule above passes on an
    /// empty list. 67 files when written.
    func testTheFallbackSweepVisitsBothRedesignDirectories() throws {
        let files = try sweep()
        XCTAssertGreaterThanOrEqual(files.count, 60,
                                    "the fallback sweep visited only \(files.count) files; it visited 67 when written")
        XCTAssertTrue(files.contains { $0.path == Self.modifierFile })
    }
}
