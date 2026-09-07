import XCTest
@testable import Tithe
import SwiftUI

// MARK: - BackGlyphPinTests
//
// The H-2 pin (whole-branch review, 2026-09-07).
//
// `TitheOnboardingSpineChrome` drew `Image(systemName: "chevron.left")` — a
// bare chevron — on all 23 spine screens, where the ground truth
// (`Tithe Prototype.dc.html:97`, and six more occurrences across the corpus)
// draws the Lucide `arrow-left` `M19 12H5M11 18l-6-6 6-6` at 20x20 in a
// 24-viewBox, stroke 1.7, round cap and join. `TitheSessionChrome` had the
// same defect one step less visibly: its own comment correctly said the
// markup draws a full arrow, and it drew that arrow with SF `arrow.left`,
// whose metrics are not the markup's.
//
// MEASURED, on the references and on the build, in points:
//
//   reference back glyph ink box            13.00 x 11.00
//   build, spine, SF chevron.left @20        9.67 x 17.00   (42.9 pt^2 ink)
//   build, session, SF arrow.left @20       18.00 x 14.67   (59.2 pt^2 ink)
//   build, both, after this fix             13.00 x 11.33   (36.2 pt^2 ink)
//
// The residual 0.33pt of height is the 3x capture of a 1.4167pt round-capped
// stroke against a 2x reference; the width matches to the hundredth.
//
// Named mutants (each verified to fail, then restored byte-identical):
// - `TitheArrowGlyph.Left`'s shaft segment deleted (the chevron `M15 18l-6-6 6-6`
//   form) → `testLeftArrowIsTheLucideArrowNotAChevron` dies.
// - `strokeWidthInViewBox` 1.7 → 1.5 → `testStrokeStyleResolvesTheSvgWidthIntoTheGlyphBox` dies.
// - `TitheBackGlyph` restored to `Image(systemName: "chevron.left")` in
//   `OnboardingContentBlocks` → `testNeitherBackChromeDrawsAnSFSymbolForItsBackControl` dies.
// - `backGlyphSize` 20 → 24 in either chrome → `testBothChromesDrawTheGlyphAtTheSourcesOwnTwentyPoint` dies.
final class BackGlyphPinTests: XCTestCase {

    private static let box = CGRect(x: 0, y: 0, width: 24, height: 24)

    // MARK: - 1 · The path is the arrow, not the chevron

    /// The whole point of H-2. A chevron's ink box in the 24-viewBox is 6 units
    /// wide (`M15 18l-6-6 6-6` spans x 9…15); the Lucide arrow's is 14
    /// (x 5…19), because it has a shaft. Nothing about "it looks like a back
    /// button" distinguishes them — the width does.
    func testLeftArrowIsTheLucideArrowNotAChevron() {
        let rect = TitheArrowGlyph.Left().path(in: Self.box).boundingRect

        XCTAssertEqual(rect.minX, 5, accuracy: 0.001, "the arrow's shaft must start at x=5 in the 24-viewBox")
        XCTAssertEqual(rect.maxX, 19, accuracy: 0.001,
                       "the arrow's shaft must reach x=19 — a bounding box narrower than this is a CHEVRON, which is the H-2 defect")
        XCTAssertEqual(rect.width, 14, accuracy: 0.001)
        XCTAssertEqual(rect.minY, 6, accuracy: 0.001)
        XCTAssertEqual(rect.maxY, 18, accuracy: 0.001)
        XCTAssertEqual(rect.height, 12, accuracy: 0.001)
    }

    /// The shape scales linearly out of its 24-unit space, the way every
    /// `TitheTabGlyph` shape does, so one shape serves the corpus's 20pt
    /// (`Tithe Prototype.dc.html:97`) and 21pt (`Tithe Tabs.dc.html:809`) draws.
    func testTheGlyphScalesOutOfItsTwentyFourUnitSpace() {
        for size in [20.0, 21.0, 48.0] as [CGFloat] {
            let rect = TitheArrowGlyph.Left()
                .path(in: CGRect(x: 0, y: 0, width: size, height: size))
                .boundingRect
            XCTAssertEqual(rect.width, 14 * size / 24, accuracy: 0.001, "width at \(size)pt")
            XCTAssertEqual(rect.height, 12 * size / 24, accuracy: 0.001, "height at \(size)pt")
            XCTAssertEqual(rect.minX, 5 * size / 24, accuracy: 0.001, "minX at \(size)pt")
        }
    }

    // MARK: - 2 · The stroke

    /// `stroke-width="1.7"` is in USER-SPACE units, so it resolves through the
    /// viewBox transform: 1.7 x 20/24 = 1.41667pt in a 20pt box. Pinning the
    /// resolved number, not the literal, is the difference between porting the
    /// SVG and copying a number out of it.
    func testStrokeStyleResolvesTheSvgWidthIntoTheGlyphBox() {
        let twenty = TitheArrowGlyph.strokeStyle(forGlyphSize: 20)
        XCTAssertEqual(twenty.lineWidth, 1.7 * 20 / 24, accuracy: 0.0001)
        XCTAssertEqual(twenty.lineCap, .round, "stroke-linecap=\"round\"")
        XCTAssertEqual(twenty.lineJoin, .round, "stroke-linejoin=\"round\"")

        // And it is genuinely a function of the box, not a constant.
        XCTAssertEqual(TitheArrowGlyph.strokeStyle(forGlyphSize: 21).lineWidth, 1.7 * 21 / 24, accuracy: 0.0001)
        XCTAssertNotEqual(twenty.lineWidth, TitheArrowGlyph.strokeStyle(forGlyphSize: 21).lineWidth)
    }

    func testViewBoxAndStrokeConstantsAreTheSourcesOwn() {
        XCTAssertEqual(TitheArrowGlyph.Metrics.viewBox, 24)
        XCTAssertEqual(TitheArrowGlyph.Metrics.strokeWidthInViewBox, 1.7, accuracy: 0.0001)
    }

    // MARK: - 3 · Both back chromes actually use it

    /// The defect was a per-call-site choice of symbol, so the pin is a scan
    /// over both chrome files: neither may reach for an SF symbol for its back
    /// control, and both must draw `TitheBackGlyph`.
    func testNeitherBackChromeDrawsAnSFSymbolForItsBackControl() throws {
        for path in [
            "Tithe/Components/Redesign/OnboardingContentBlocks.swift",
            "Tithe/Components/Redesign/SessionLoopControls.swift",
        ] {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
            XCTAssertFalse(code.contains("chevron.left"),
                           "\(path) draws an SF chevron for a back control — the H-2 defect")
            XCTAssertFalse(code.contains("\"arrow.left\""),
                           "\(path) draws an SF arrow substitute for a back control — the H-2 defect at its second site")
            XCTAssertTrue(code.contains("TitheBackGlyph("),
                          "\(path) no longer draws the ported back glyph")
        }
    }

    /// Both chromes draw the glyph at the source's own `width="20"`, inside the
    /// source's own 48pt tap circle.
    func testBothChromesDrawTheGlyphAtTheSourcesOwnTwentyPoint() {
        XCTAssertEqual(TitheOnboardingSpineChrome.Metrics.backGlyphSize, 20)
        XCTAssertEqual(TitheSessionChrome.Metrics.backGlyphSize, 20)
        XCTAssertEqual(TitheOnboardingSpineChrome.Metrics.backTapTarget, 48)
        XCTAssertEqual(TitheSessionChrome.Metrics.backTapTarget, 48)
        XCTAssertGreaterThanOrEqual(TitheOnboardingSpineChrome.Metrics.backTapTarget, 44,
                                    "05-VISUAL-VERIFICATION §5: tap targets >= 44")
        XCTAssertGreaterThanOrEqual(TitheSessionChrome.Metrics.backTapTarget, 44)
    }
}
