import XCTest
@testable import Tithe
import SwiftUI
import UIKit

// MARK: - TabBarDynamicTypePinTests
//
// The H-3(i) pin (whole-branch review, 2026-09-07).
//
// Both `TitheTabBar` label sites carried a bare `.fixedSize()`, which makes a
// `Text` ignore the width it is offered. At Dynamic Type XL the five labels
// grew past their 78pt slots and collided. MEASURED on the simulator from a
// signed build, ink extents per slot at XL, in points, BEFORE the fix:
//
//     Home       6..84     19.33..82.67
//     Schedule  84..162    86.67..161.67
//     Clarity  162..240   162.00..239.67     <- touches Schedule and Community
//     Community 240..318  240.00..317.67     <- touches Clarity and Settings
//     Settings 318..396   318.00..392.00
//
// and at AX5 the bar's ink ran 0.00..401.67 — off both frame edges. AFTER the
// fix, at XL: 23.00..64.67 / 85.33..158.00 / 171.33..228.00 / 241.00..314.67 /
// 321.00..390.00 — every label strictly inside its own slot, smallest gap
// 6.33pt, nothing outside the bar's own 6…396 padding box. Same at AX5, and
// the same on the `.standard` style. The full table is in
// `.planning/redesign/fix-round-report.md` §H-3.
//
// What makes the finding awkward is the measurement that came FIRST, on the
// references themselves. Label ink at the default size against a 78pt slot:
//
//     style          Community ink        slot 240..318
//     .commitFlow    234.50..317.00  82.50pt   OVERFLOWS its slot by 5.5
//     .standard      240.00..315.50  76.00pt   fits, with 2pt to spare
//
// (`reference/homeIdle.png` and `reference/schedNormal.png` at 2x; the build
// reproduces both to a third of a point.) So on the `.commitFlow` bar the
// obvious fix — `lineLimit(1)` plus a `minimumScaleFactor` against the slot —
// would have shrunk `Community` at the DEFAULT size and moved the 402pt
// rendering. The fix therefore makes `fixedSize` CONDITIONAL on the size
// category: at or below `.large` the modifier is byte-for-byte what it was,
// so the default rendering is unchanged by construction rather than by a
// measurement that happened to come out even.
//
// WHAT THIS FILE DOES NOT DO, said plainly. Three rasterising harnesses were
// built here and all three were rejected as VACUOUS, each for a measured
// reason: an off-window `drawHierarchy` renders a partial tree (it reported a
// 17.5pt "Community label" — it was reading the glyph row); `ImageRenderer`
// ignores `.environment(\.dynamicTypeSize,)` for font scaling, so the pin
// passed with the fix REVERTED; and a windowed `drawHierarchy` with
// `traitOverrides.preferredContentSizeCategory` returned the same 93.5pt for
// every size category asked of it. A pin that passes with its own fix removed
// is worse than no pin, so none of them shipped. What is pinned here is the
// MECHANISM — the conditional, its ceiling, its ramp, and the measured
// geometry the choice rests on. The RENDERING is verified on the simulator by
// the capture loop, which is the division of labour the rest of this program
// already uses.
//
// Named mutants (each verified to fail, then restored byte-identical):
// - `labelFixedSizeCeiling` `.large` → `.accessibility5` →
//   `testLabelScalingConstantsAreTheMeasuredOnes` dies.
// - `labelMinimumScaleFactor` 0.6 → 1.0 →
//   `testLabelScalingConstantsAreTheMeasuredOnes` dies on the ramp assertion.
// - a bare `.fixedSize()` restored at either label site →
//   `testNeitherLabelSiteCarriesAnUnconditionalFixedSize` dies.
// - `.lineLimit(1)` removed from a label site →
//   `testBothLabelSitesCarryTheSingleLineAndScaleModifiers` dies.
final class TabBarDynamicTypePinTests: XCTestCase {

    /// The design frame the references are captured at.
    private static let frameWidth: CGFloat = 402
    private static let slotCount = 5

    private var slotWidth: CGFloat {
        (Self.frameWidth - 2 * TitheTabBar.Metrics.paddingHorizontal) / CGFloat(Self.slotCount)
    }

    private func source() throws -> String {
        RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Components/Redesign/TitheTabBar.swift"))
    }

    // MARK: - 1 · The measured geometry the fix rests on

    /// If the slot arithmetic ever changes, the reasoning above stops applying
    /// and this file's numbers go stale. Pinned so that cannot happen silently.
    func testTheSlotArithmeticThisFixRestsOnIsUnchanged() {
        XCTAssertEqual(TitheTabBar.Metrics.paddingHorizontal, 6,
                       "`Tithe Tabs.dc.html:783` — the bar's own `padding:10px 6px 0`")
        XCTAssertEqual(slotWidth, 78, accuracy: 0.001,
                       "five `flex:1` buttons across 402 - 2 x 6")
        XCTAssertGreaterThan(Self.measuredCommitFlowCommunityInk, slotWidth,
                             "the reference's own Community label overflows its slot — which is why a "
                             + "minimumScaleFactor against the slot cannot be applied at the default size")
        XCTAssertLessThan(Self.measuredStandardCommunityInk, slotWidth,
                          "the .standard style's Community label fits — the two styles differ here and "
                          + "a fix aimed at one must not be justified by the other's measurement")
    }

    /// `reference/homeIdle.png`, 2x, band y 823…842pt.
    private static let measuredCommitFlowCommunityInk: CGFloat = 82.50
    /// `reference/schedNormal.png`, same band.
    private static let measuredStandardCommunityInk: CGFloat = 76.00

    // MARK: - 2 · The constants

    func testLabelScalingConstantsAreTheMeasuredOnes() {
        XCTAssertEqual(TitheTabBar.Metrics.labelFixedSizeCeiling, .large,
                       "the ceiling must be the DEFAULT size — at or below it the rendering is byte-unchanged, "
                       + "above it the label accepts its slot")
        XCTAssertEqual(TitheTabBar.Metrics.labelMinimumScaleFactor, 0.6, accuracy: 0.0001)
        // One step up needs 78/92.8 = 0.84 for Community; the ramp must reach it.
        XCTAssertLessThanOrEqual(TitheTabBar.Metrics.labelMinimumScaleFactor, 0.84,
                                 "the scale ramp cannot reach the 0.84 that one step up requires")
        XCTAssertGreaterThan(TitheTabBar.Metrics.labelMinimumScaleFactor, 0,
                             "a zero ramp would let the label shrink without bound")
    }

    // MARK: - 3 · Both label sites actually carry the mechanism

    /// The defect was an UNCONDITIONAL `.fixedSize()`. Neither site may carry
    /// one again — including the two-argument form with a literal `true`,
    /// which is the same thing spelled differently.
    func testNeitherLabelSiteCarriesAnUnconditionalFixedSize() throws {
        let code = try source()
        XCTAssertFalse(code.contains(".fixedSize()"),
                       "a bare .fixedSize() is back on a tab label — at XL the labels grow past their slots and collide")
        XCTAssertFalse(code.contains("fixedSize(horizontal: true"),
                       "an unconditional horizontal fixedSize is the same defect spelled differently")
        XCTAssertEqual(
            code.components(separatedBy: "fixedSize(horizontal: dynamicTypeSize <= Metrics.labelFixedSizeCeiling").count - 1,
            2,
            "both label sites (.commitFlow and .standard) must carry the conditional fixedSize")
    }

    func testBothLabelSitesCarryTheSingleLineAndScaleModifiers() throws {
        let code = try source()
        XCTAssertEqual(code.components(separatedBy: ".lineLimit(1)").count - 1, 2,
                       "both tab labels must be single-line — without it XL wraps instead of scaling")
        XCTAssertEqual(code.components(separatedBy: ".minimumScaleFactor(Metrics.labelMinimumScaleFactor)").count - 1, 2,
                       "both tab labels must take the shared scale ramp, not a local literal")
        XCTAssertTrue(code.contains("@Environment(\\.dynamicTypeSize) private var dynamicTypeSize"),
                      "the bar must read the size category the conditional depends on")
    }
}
