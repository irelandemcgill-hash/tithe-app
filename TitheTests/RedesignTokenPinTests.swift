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

    // MARK: - Line-box pins (§3, the "Line" column)

    /// `02-TOKENS.md` §3's table, transcribed VERBATIM — role name, size, and
    /// the Line column, in the table's own top-to-bottom order — plus the five
    /// roles §3 does not enumerate, each carrying the prototype declaration it
    /// was read off. The table lives here, in the test, so the pin is a
    /// transcription of the spec and not a restatement of the implementation.
    ///
    /// §3's "Sub / supporting sentence" row reads `1.45 (1.5 statement)`, i.e.
    /// ONE role with two line boxes — both rows below.
    private static let lineBoxTable: [(box: TitheTypography.LineBox, size: CGFloat, line: CGFloat)] = [
        // --- 02-TOKENS §3 ---
        (.amountFigure,       88, 0.92),   // Amount hero ($25, 1,500)
        (.clockFigure,        76, 0.92),   // Clock hero (remaining time)
        (.heroFigure,         68, 0.92),   // Figure / carried hero
        (.dealMoneyValue,     54, 1.22),   // Deal money value
        (.displayHeadline,    44, 1.02),   // Display headline
        (.statementHeadline,  38, 1.02),   // Statement headline
        (.headlineBold,       34, 1.10),   // Title headline
        (.priceFigure,        26, 1.16),   // Card price / deck value
        (.cellFigure,         24, 1.16),   // Clock cell value
        (.blockTitle,         22, 1.24),   // Block / path title
        (.stepBody,           20, 1.24),   // Step text, deal sentence (20-21)
        (.subLarge,           19, 1.45),   // Sub / supporting sentence
        (.subLargeStatement,  19, 1.50),   // ...the same row's "(1.5 statement)"
        (.labelLarge,         19, 1.32),   // Choice name, settle title
        (.labelMedium,        18, 1.32),   // Terms value
        (.bodyMedium,         17, 1.32),   // Record cell label
        (.bodySmall,          16, 1.45),   // Secondary CTA, choice line
        (.subtitleSmall,      14, 1.40),   // Footnote, caption, note, pill label
        (.microLabel,         11, 1.20),   // Micro label — eyebrow
        (.microValue,         12, 1.20),   // Micro label — record cell value
        (.ctaLabel,           17, 1.20),   // CTA label
        // --- read off the markup by later phases; not in §3's table ---
        (.homeCommitHero,     42, 1.02),   // Tithe Commit Flow.dc.html
        (.recordFigure,       54, 0.92),   // Tithe Commit Flow.dc.html
        (.homeDateLabel,      14, 1.40),   // Tithe Commit Flow.dc.html
        (.homeTitleHeadline,  30, 1.10),   // Tithe Tabs.dc.html
        (.homeIdleHeadline,   40, 1.02),   // Tithe Tabs.dc.html
        // --- Phase 7 Task 0d: the three roles `lineheight-round-report.md`
        // §Concerns 8 reported as §3 TABLE GAPS. Still gaps — the line-height
        // below is transcribed from the markup declaration cited, not from §3,
        // and each enum case carries the same citation. ---
        (.bodyMedium15,       15, 1.45),   // Tithe Tabs.dc.html:236
        (.tabLabel,           12, 1.20),   // Tithe Tabs.dc.html:786
        (.dealSentence,       21, 1.22),   // Tithe Prototype.dc.html:321 + :1064
    ]

    /// One assertion per role: the line box IS `size × line-height` from the
    /// table above, and the size/line-height the enum reports are the table's.
    func testEveryLineBoxEqualsItsSizeTimesTheTableLineHeight() {
        for row in Self.lineBoxTable {
            XCTAssertEqual(row.box.size, row.size, accuracy: 0.0001,
                           "\(row.box.rawValue) size")
            XCTAssertEqual(row.box.lineHeight, row.line, accuracy: 0.0001,
                           "\(row.box.rawValue) line-height")
            XCTAssertEqual(row.box.height, row.size * row.line, accuracy: 0.0001,
                           "\(row.box.rawValue) line box")
        }
    }

    /// The table must cover the enum exactly — a role added without a table row
    /// (or a row for a role that no longer exists) fails here rather than
    /// silently escaping the pin above. Same adjacency guard the token registry
    /// uses, and the same honest residual: it proves coverage, not correctness
    /// of a value nobody transcribed.
    /// (Written this way deliberately: an earlier draft compared `rawValue`
    /// SETS on both sides, which made the assertion self-referential — a
    /// renamed raw value moved both sides together and the mutant survived.
    /// Comparing the cases themselves, and asserting the row count, is what
    /// actually catches a case added without a table row.)
    func testLineBoxTableCoversExactlyTheLineBoxEnum() {
        let listed = Set(Self.lineBoxTable.map(\.box))
        for box in TitheTypography.LineBox.allCases {
            XCTAssertTrue(listed.contains(box),
                          "LineBox.\(box.rawValue) has no row in the 02-TOKENS §3 transcription")
        }
        XCTAssertEqual(Self.lineBoxTable.count, TitheTypography.LineBox.allCases.count,
                       "table rows and enum cases must be 1:1 — no duplicates, no orphans")
    }

    /// The 0.92 roles are the sign flip — their box is SHORTER than CoreText's
    /// ≈1.0em, which is why they cannot be fixed with leading and get a fixed
    /// frame instead. Pinned by name so a future edit cannot quietly move a
    /// role across the boundary.
    func testOnlyTheHeroFiguresCarryACompressedLineBox() {
        let compressed = TitheTypography.LineBox.allCases.filter(\.isCompressed).map(\.rawValue)
        XCTAssertEqual(Set(compressed),
                       ["amountFigure", "clockFigure", "heroFigure", "recordFigure"])
        for box in TitheTypography.LineBox.allCases where box.isCompressed {
            XCTAssertEqual(box.extraLeading, 0, "\(box.rawValue) must add no leading")
        }
    }

    // MARK: - Line-box rendering pin (hosted-view layout)

    /// Measures a real `Text` through `UIHostingController`, the same way the
    /// tab-shell accessibility suite hosts the real shell.
    private func measuredHeight<V: View>(_ view: V, width: CGFloat) -> CGFloat {
        let host = UIHostingController(rootView: view)
        host.view.backgroundColor = .clear
        return host.sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude)).height
    }

    /// THE rendering pin. A two-line statement headline must occupy exactly
    /// `2 × 38 × 1.02 = 77.52pt`.
    ///
    /// The baseline assertion in the same test is the empirical proof of the
    /// mechanism this whole treatment exists for: the SAME two lines WITHOUT
    /// the modifier measure ≈ `2 × 38` (CoreText's ≈1.0em box), i.e. the
    /// prototype's leading is simply absent. If that ever stops being true the
    /// treatment is fixing a problem that no longer exists, and this test says
    /// so instead of silently over-padding.
    func testTwoLineStatementHeadlineOccupiesTheProtoypesLineBox() {
        let expected = 2 * TitheTypography.LineBox.statementHeadline.height // 77.52
        XCTAssertEqual(expected, 77.52, accuracy: 0.0001)

        let plain = Text("Alpha\nBravo")
            .font(TitheTypography.statementHeadline)
            .tracking(TitheTypography.RedesignTracking.statementHeadline)
        let boxed = Text("Alpha\nBravo")
            .font(TitheTypography.statementHeadline)
            .tracking(TitheTypography.RedesignTracking.statementHeadline)
            .titheLineBox(.statementHeadline)

        let plainHeight = measuredHeight(plain, width: 360)
        let boxedHeight = measuredHeight(boxed, width: 360)

        // CoreText's own box: two lines at ≈1.0em, i.e. ≈76pt, NOT 77.52.
        XCTAssertEqual(plainHeight, 2 * 38, accuracy: 2.0,
                       "CoreText's unstyled two-line box should still be ≈2×38pt")
        XCTAssertEqual(boxedHeight, expected, accuracy: 0.5,
                       "two-line statement headline must occupy 2 × 38 × 1.02 pt")
        XCTAssertGreaterThan(boxedHeight, plainHeight,
                             ".lineSpacing must actually apply to multi-line Text")
    }

    /// Soft-wrapped (not hard-broken) multi-line text gets the same box — the
    /// case the screens actually hit. Width is chosen so the string wraps; the
    /// line count is asserted through the unstyled baseline rather than assumed.
    func testSoftWrappedTwoLineSubLargeOccupiesTheProtoypesLineBox() {
        let string = "This supporting sentence is long enough to wrap onto a second line."
        let width: CGFloat = 320
        let plain = Text(string).font(TitheTypography.subLarge).lineLimit(2)
        let boxed = Text(string).font(TitheTypography.subLarge).lineLimit(2)
            .titheLineBox(.subLarge)

        XCTAssertEqual(measuredHeight(plain, width: width), 2 * 19, accuracy: 2.0,
                       "baseline must be exactly two CoreText lines for this pin to mean anything")
        XCTAssertEqual(measuredHeight(boxed, width: width),
                       2 * TitheTypography.LineBox.subLarge.height, accuracy: 0.5)
    }

    /// The compressed side: a 0.92 hero figure must occupy `68 × 0.92 =
    /// 62.56pt`, SHORTER than the ≈68pt CoreText gives it. This is the sign
    /// flip `phase6-report.md` §6.3 measured on `commitUnlock`.
    func testHeroFigureOccupiesTheCompressedLineBox() {
        let figure = Text("42h 18m")
            .font(TitheTypography.heroFigure)
            .monospacedDigit()
        let plainHeight = measuredHeight(figure, width: 360)
        let boxedHeight = measuredHeight(figure.titheLineBox(.heroFigure), width: 360)

        XCTAssertEqual(boxedHeight, 68 * 0.92, accuracy: 0.5)
        XCTAssertLessThan(boxedHeight, plainHeight,
                          "the 0.92 box must be SHORTER than CoreText's own")
    }
}
