import XCTest
@testable import Tithe
import SwiftUI
import UIKit

// MARK: - RedesignTokenPinTests
//
// Phase 0 Task 2 (redesign Sept 2026) — pins EVERY token added or changed by
// `_claude_code/02-TOKENS.md` in `Tithe/Design/TitheDesignSystem.swift`:
// grounds/inks (§2), the opacity ladder (§2), typography (§3), metrics/radii/
// layout (§4), and the button motion constants (§5). A wrong face, size, hex,
// or numeric value fails here rather than being caught by drift months later.
//
// Named mutant (per the Phase 0 plan): pointing `TitheTypography.ctaLabel`'s
// face at `Face.roman` instead of `Face.bold` was verified to fail
// `testCTAAndMicroLabelTokensPinFaceSizeAndTracking` below, then restored
// byte-identical. See the Task 1+2 report for the verification transcript.
final class RedesignTokenPinTests: XCTestCase {

    private typealias Face = TitheTypography.Face

    // MARK: - Color hex pins (§2)

    private func hex(_ color: Color) -> String {
        let ui = UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        func c(_ v: CGFloat) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
        return String(format: "#%02X%02X%02X", c(r), c(g), c(b))
    }

    func testRedesignGroundAndInkColorsPinTheirHex() {
        XCTAssertEqual(hex(TitheColors.ground), "#1E1515")
        XCTAssertEqual(hex(TitheColors.groundTile), "#241A18")
        XCTAssertEqual(hex(TitheColors.scrimBase), "#140E0C")
        XCTAssertEqual(hex(TitheColors.paper), "#FAF8F0")
        XCTAssertEqual(hex(TitheColors.creamInk), "#F1F1EB")
        XCTAssertEqual(hex(TitheColors.statementInk), "#F5F1EA")
        XCTAssertEqual(hex(TitheColors.inkLightMode), "#2B1F14")
        XCTAssertEqual(hex(TitheColors.insightSlate), "#1F2A31")
        XCTAssertEqual(hex(TitheColors.pendingGold), "#E3C87E")
    }

    /// `ground` is a deliberate same-hex alias of `espressoDeep` — pinned
    /// explicitly so a future "de-duplication" pass has to make that choice
    /// consciously rather than silently.
    func testGroundIsADeliberateAliasOfEspressoDeep() {
        XCTAssertEqual(hex(TitheColors.ground), hex(TitheColors.espressoDeep))
    }

    // MARK: - Opacity ladder pins (§2)

    func testRedesignOpacityLadderPinsItsValues() {
        XCTAssertEqual(TitheOpacity.soft, 0.66)
        XCTAssertEqual(TitheOpacity.faint, 0.58)
        XCTAssertEqual(TitheOpacity.statementSub, 0.76)
        XCTAssertEqual(TitheOpacity.hairline, 0.14)
        XCTAssertEqual(TitheOpacity.hairlineStrong, 0.30)
        XCTAssertEqual(TitheOpacity.cellFill, 0.06)
        XCTAssertEqual(TitheOpacity.softLight, 0.70)
        XCTAssertEqual(TitheOpacity.faintLight, 0.68)
    }

    /// The pre-redesign `faint` (0.2) survives under a new name so its one
    /// call site (`HabitsView.swift`) keeps rendering unchanged. Pinned
    /// separately from the redesign `faint` (0.58) above so the two can never
    /// silently collapse back into one value.
    func testFaintPreRedesignPreservesThePreRedesignValue() {
        XCTAssertEqual(TitheOpacity.faintPreRedesign, 0.2)
        XCTAssertNotEqual(TitheOpacity.faintPreRedesign, TitheOpacity.faint)
    }

    func testRedesignButtonOpacityPins() {
        XCTAssertEqual(TitheOpacity.quietButtonInk, 0.78)
        XCTAssertEqual(TitheOpacity.outlineBorderPaper, 0.14)
        // Outline (on dark) border reuses the existing `light` token (0.15) —
        // 02-TOKENS §5 names no new token for that row.
        XCTAssertEqual(TitheOpacity.light, 0.15)
    }

    // MARK: - Typography pins (§3) — face, size, relativeTo

    private func assertToken(
        _ font: Font, face expectedFace: String, size expectedSize: CGFloat,
        style expectedStyle: Font.TextStyle, file: StaticString = #filePath, line: UInt = #line
    ) {
        let expected = Font.custom(expectedFace, size: expectedSize, relativeTo: expectedStyle)
        XCTAssertEqual(font, expected, file: file, line: line)
        XCTAssertNotNil(UIFont(name: expectedFace, size: expectedSize), "unbundled face: \(expectedFace)", file: file, line: line)
    }

    func testHeroAndDisplayFigureTokensPinFaceAndSize() {
        assertToken(TitheTypography.amountFigure, face: Face.bold, size: 88, style: .largeTitle)
        assertToken(TitheTypography.clockFigure, face: Face.bold, size: 76, style: .largeTitle)
        assertToken(TitheTypography.heroFigure, face: Face.bold, size: 68, style: .largeTitle)
        assertToken(TitheTypography.displayHeadline, face: Face.bold, size: 44, style: .title)
        assertToken(TitheTypography.statementHeadline, face: Face.bold, size: 38, style: .title)
        assertToken(TitheTypography.headlineBold, face: Face.bold, size: 34, style: .title)
        assertToken(TitheTypography.blockTitle, face: Face.bold, size: 22, style: .title3)
    }

    func testRemainingTableRowTokensPinFaceAndSize() {
        assertToken(TitheTypography.priceFigure, face: Face.bold, size: 26, style: .title)
        assertToken(TitheTypography.cellFigure, face: Face.medium, size: 24, style: .title2)
        assertToken(TitheTypography.stepBody, face: Face.medium, size: 20, style: .title3)
    }

    func testSubLargeTokenPinsFaceAndSize() {
        assertToken(TitheTypography.subLarge, face: Face.roman, size: 19, style: .body)
    }

    /// The named mutant target. Flip `Face.bold` to `Face.roman` here and this
    /// fails; restore byte-identical and it passes again.
    func testCTAAndMicroLabelTokensPinFaceSizeAndTracking() {
        assertToken(TitheTypography.ctaLabel, face: Face.bold, size: 17, style: .body)
        assertToken(TitheTypography.microLabel, face: Face.accent, size: 11, style: .caption)
        assertToken(TitheTypography.microValue, face: Face.accent, size: 12, style: .caption)

        XCTAssertEqual(TitheTypography.RedesignTracking.ctaLabel, 0.34, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.microLabel, 2.42, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.microValue, 1.92, accuracy: 0.0001)
    }

    func testRedesignTrackingValuesPinSizeTimesEm() {
        XCTAssertEqual(TitheTypography.RedesignTracking.amountFigure, -3.96, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.clockFigure, -3.42, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.heroFigure, -3.06, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.displayHeadline, -1.672, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.statementHeadline, -1.444, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.headlineBold, -1.02, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.priceFigure, -0.676, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.cellFigure, -0.624, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.blockTitle, -0.44, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.stepBody, -0.40, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.RedesignTracking.subLarge, -0.285, accuracy: 0.0001)
    }

    /// Reused rows the table wins on (02-TOKENS §3, redesign token-conflict
    /// resolution policy — value change dated 2026-09-02). See the doc
    /// comments at each declaration in `TitheDesignSystem.swift` for the
    /// known blast radius against pre-redesign call sites.
    func testUpdatedSharedTokensPinTheirNewTableValues() {
        assertToken(TitheTypography.labelLarge, face: Face.medium, size: 19, style: .callout)
        assertToken(TitheTypography.labelMedium, face: Face.medium, size: 18, style: .subheadline)
        assertToken(TitheTypography.bodyMedium, face: Face.roman, size: 17, style: .body)
    }

    /// Rows reused as-is because their current value already matched the
    /// table — verified 2026-09-02, no change.
    func testUnchangedReusedTokensStillMatchTheTable() {
        assertToken(TitheTypography.bodySmall, face: Face.roman, size: 16, style: .subheadline)
        assertToken(TitheTypography.subtitleSmall, face: Face.roman, size: 14, style: .footnote)
    }

    // MARK: - Metrics / radii / layout pins (§4)

    func testRedesignSpacingPinsItsValues() {
        XCTAssertEqual(TitheSpacing.gutter, 34)
        XCTAssertEqual(TitheSpacing.gutterDense, 24)
        XCTAssertEqual(TitheSpacing.contentBottom, 38)
        // Stack gaps the table reuses as-is — verified 2026-09-02.
        XCTAssertEqual(TitheSpacing.sm, 8)
        XCTAssertEqual(TitheSpacing.lg, 16)
        XCTAssertEqual(TitheSpacing.xxxl, 32)
    }

    func testRedesignRadiusPinsItsValues() {
        XCTAssertEqual(TitheRadius.block, 18)
        XCTAssertEqual(TitheRadius.cardLarge, 22)
        XCTAssertEqual(TitheRadius.deck, 24)
        // Reused as-is — verified 2026-09-02, already matched the table.
        XCTAssertEqual(TitheRadius.card, 16)
        XCTAssertEqual(TitheRadius.circle, 9999)
    }

    func testRedesignLayoutPinsItsValues() {
        XCTAssertEqual(TitheLayout.ctaHeight, 58)
        XCTAssertEqual(TitheLayout.stepperHeight, 52)
        XCTAssertEqual(TitheLayout.pillHeight, 40)
        XCTAssertEqual(TitheLayout.contentTopDefault, 124)
        XCTAssertEqual(TitheLayout.contentTopCentered, 142)
        XCTAssertEqual(TitheLayout.contentTopLow, 583)
        XCTAssertEqual(TitheLayout.shieldCTAWidth, 272)
        // Reused as-is — verified 2026-09-02, already matched the table.
        XCTAssertEqual(TitheLayout.minTapTarget, 44)
    }

    // MARK: - Button motion pins (§5)

    func testRedesignButtonMotionPinsItsValues() {
        XCTAssertEqual(TitheButtonMotion.pressBrightness, 0.96)
        XCTAssertEqual(TitheButtonMotion.pressSettle, 1)
    }

    // MARK: - TitheType freeze (register §M)

    /// `TitheType` is frozen, not deleted — this proves it still resolves
    /// (old screens keep referencing it) rather than proving it is unused.
    /// Behavior-preservation only; no value in this enum changed.
    func testFrozenTitheTypeStillResolvesToHelveticaNeue() {
        XCTAssertEqual(TitheType.Face.regular, "HelveticaNeue")
    }
}
