import XCTest
@testable import Tithe
import SwiftUI
import UIKit
import CoreText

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

    /// Test-only, Task A1: the resolved alpha component. `CoreLoopDesignTokenTests.swift`
    /// carries an equivalent `Color.alphaComponent` but it is `private` to that file, so this
    /// class gets its own copy rather than a shared production helper (brief's fallback rule).
    private func alpha(_ color: Color) -> Double {
        let ui = UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return Double(a)
    }

    func testRedesignGroundAndInkColorsPinTheirHex() {
        XCTAssertEqual(hex(TitheColors.ground), "#22160C", "handoff ground, 2026-09-27, addendum 27 (was #1E1515, ruling 2026-09-18)")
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

    /// The named mutant target. Flip `Face.medium` to `Face.roman` here and this
    /// fails; restore byte-identical and it passes again.
    /// CORRECTED 2026-09-29 (step 2, Task 12): the pill label is Medium 17, the launch handoff's
    /// "Pill label: 17px Medium" (`design_handoff_tithe_launch/README.md:66`); it was Bold 17.
    func testCTAAndMicroLabelTokensPinFaceSizeAndTracking() {
        assertToken(TitheTypography.ctaLabel, face: Face.medium, size: 17, style: .body)
        XCTAssertEqual(TitheTypography.LineBox.ctaLabel.face, Face.medium, "the line box names the token's face")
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
        (.homeStatementBody,  20, 1.35),   // Home Workbench.dc.html:56 (step 2, H1)
        // Step 2, Task 9: the board's `line-height:normal` rows, 1.20 em on Neue Haas (hhea
        // 818 + 182 + line gap 200). `Home Workbench.dc.html`, H3 / H4 / H5.
        (.homeProtectedLine,  22, 1.20),   // H3 P-100
        (.homeFigureCaption,  18, 1.20),   // H3 "left to reclaim"
        (.homeRecordLabel,    17, 1.20),   // the record card's word
        (.homeLink,           16, 1.20),   // H3 / H4 quiet links
        (.homeCellLabel,      15, 1.20),   // H3 cell line, the record card's P-108
        // Step 2, Task 10: H6 and H7 (`Home Workbench.dc.html`).
        (.homeStatusHeadline, 28, 1.15),   // H6 P-104
        (.homeStatusBody,     17, 1.40),   // H6 P-105
        (.homeStatusCellLabel, 14, 1.20),  // H6 "Attested" / "Verified"
        (.homeStatusCellValue, 18, 1.20),  // H6 cell values
        (.homeSettledLine,    22, 1.20),   // H7 P-106 / P-115
        // Step 3, Task 18: U3 (`Universal States Workbench.dc.html`, U3 Active offline).
        (.shieldNotice,       15, 1.40),   // S5's P-152
        // --- Phase 7 Task 0d: the three roles `lineheight-round-report.md`
        // §Concerns 8 reported as §3 TABLE GAPS. Still gaps — the line-height
        // below is transcribed from the markup declaration cited, not from §3,
        // and each enum case carries the same citation. ---
        (.bodyMedium15,       15, 1.45),   // Tithe Tabs.dc.html:236
        (.tabLabel,           12, 1.20),   // Tithe Tabs.dc.html:786
        (.dealSentence,       21, 1.22),   // Tithe Prototype.dc.html:321 + :1064
        // --- Phase 8: four more §3 TABLE GAPS, each read off the markup and
        // cited on its own enum case. `tabEyebrow` is the important one: it is
        // numerically identical to `microLabel` and is a SEPARATE role because
        // it is Neue Haas Medium where `microLabel` is Futura — a face
        // difference the reference shows in the picture. ---
        (.tabEyebrow,         11, 1.20),   // Tithe Tabs.dc.html:402 (+10 sites)
        (.takeoverHeadline,   32, 1.10),   // Tithe Tabs.dc.html:340, :437
        (.dayLetter,          14, 1.20),   // Tithe Tabs.dc.html:376
        (.statTile,           28, 1.16),   // Tithe Tabs.dc.html:545, :684
        // --- Phase 9a: one more §3 TABLE GAP. `caption13` is 13/1.40, and §3's
        // smallest body rung is `subtitleSmall` at 14/1.40 — sharing it would
        // make the habit-row tenure column and the library Add/Added pill 1.4pt
        // too tall, so the rung is cited off the markup rather than rounded up.
        // (Added 2026-09-07: `4367d5f` introduced the enum case without its row
        // and left this pin RED on the committed tree. The pin did its job; the
        // table is what was missing.) ---
        (.caption13,          13, 1.40),   // Tithe Habits.dc.html:149, :326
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

    /// A compressed role is one whose prototype box is SHORTER than its FACE's
    /// own natural line — the sign flip that cannot be fixed with leading and
    /// gets a fixed frame instead. Pinned by name so a future edit cannot
    /// quietly move a role across the boundary.
    ///
    /// ⚠️ 2026-09-03 CORRECTION (Phase 8 Task 0a). This set used to be the four
    /// 0.92 hero figures alone, because the boundary was written as
    /// `lineHeight < 1` on the premise that every face lays a line at 1.0 em.
    /// FuturaCyrillicBook lays one at **1.282 em**, so the two Futura micro
    /// rungs are 1.20 boxes under a 1.282 natural line and belong here too —
    /// they were being padded UP from an already-too-tall box. Both now appear
    /// in this set, and that is the fix, not a regression.
    func testOnlyTheHeroFiguresAndTheFuturaMicroRungsCarryACompressedLineBox() {
        let compressed = TitheTypography.LineBox.allCases.filter(\.isCompressed).map(\.rawValue)
        XCTAssertEqual(Set(compressed),
                       ["amountFigure", "clockFigure", "heroFigure", "recordFigure",
                        "microLabel", "microValue"])
        for box in TitheTypography.LineBox.allCases where box.isCompressed {
            XCTAssertEqual(box.extraLeading, 0, "\(box.rawValue) must add no leading")
        }
        // `tabLabel` is numerically 12/1.20 exactly like `microValue` and must
        // NOT be compressed: it is Neue Haas Medium, whose natural line is
        // 1.000 em, so its 14.4pt box is TALLER than its 12pt natural line.
        // This is the assertion that proves the two cases are not redundant.
        XCTAssertFalse(TitheTypography.LineBox.tabLabel.isCompressed,
                       "tabLabel is Neue Haas, not Futura — same numbers, opposite sign")
        XCTAssertTrue(TitheTypography.LineBox.microValue.isCompressed,
                      "microValue is Futura at the same 12/1.20 and IS compressed")
    }

    /// Every `LineBox` role names the same face its `Font` token passes to
    /// `Font.custom`. Without this, a role could silently take the wrong natural
    /// em — the exact defect Task 0a fixed — and no rendering test would say so
    /// unless it happened to cover that role.
    func testEveryLineBoxNamesOneOfTheFourShippedFaces() {
        let shipped = Set([TitheTypography.Face.bold, TitheTypography.Face.medium,
                           TitheTypography.Face.roman, TitheTypography.Face.accent])
        for box in TitheTypography.LineBox.allCases {
            XCTAssertTrue(shipped.contains(box.face),
                          "\(box.rawValue) names an unshipped face \(box.face)")
        }
        // The Futura set, pinned by name: 03-PRIMITIVES §4 says the micro labels
        // are the only Futura text in the app.
        let futura = TitheTypography.LineBox.allCases
            .filter { $0.face == TitheTypography.Face.accent }
            .map(\.rawValue)
        XCTAssertEqual(Set(futura), ["microLabel", "microValue"])
    }

    /// THE measurement pin behind Task 0a: the `naturalEm` table is re-measured
    /// at runtime with CoreText against the FACES THE APP ACTUALLY LOADS, so a
    /// font-file swap (or a `Font.custom` name that silently falls back) fails
    /// loudly instead of quietly re-padding every label in the app.
    ///
    /// `CTFontCreateWithName` substitutes a fallback face without erroring, so
    /// the test asserts the PostScript name it got back before trusting its
    /// metrics — a fallback would otherwise "pass" with the wrong numbers.
    func testFaceNaturalEmTableMatchesTheShippedFontFiles() {
        // ascent + descent, measured off Tithe/Fonts/*.ttf at 1000 upm.
        let expected: [(face: String, em: CGFloat)] = [
            (TitheTypography.Face.bold, 1.000),    // 0.818 + 0.182
            (TitheTypography.Face.medium, 1.000),  // 0.818 + 0.182
            (TitheTypography.Face.roman, 1.000),   // 0.818 + 0.182
            (TitheTypography.Face.accent, 1.282)   // 0.982 + 0.300
        ]
        for row in expected {
            let font = CTFontCreateWithName(row.face as CFString, 1000, nil)
            let actualName = CTFontCopyPostScriptName(font) as String
            XCTAssertEqual(actualName, row.face,
                           "CoreText substituted a fallback for \(row.face); its metrics are not this face's")
            let measured = (CTFontGetAscent(font) + CTFontGetDescent(font)) / 1000
            XCTAssertEqual(measured, row.em, accuracy: 0.002,
                           "\(row.face) ascent+descent moved — the line box for every role on it is now wrong")
            XCTAssertEqual(TitheTypography.LineBox.naturalEm(forFace: row.face), row.em,
                           accuracy: 0.0001,
                           "the shipped table disagrees with CoreText for \(row.face)")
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

    // MARK: - Task 0b — the `stmt` derivation, settled

    /// Two prior rounds wrote opposite answers for `fork`'s statement flag, and
    /// the same disagreement reached `fitnessExit`'s `ctaPad`. This pin settles
    /// it by TRANSCRIBING the shell's own derivation and running each node's
    /// declared key set through it, so neither reading can be re-asserted from
    /// memory and a screen cannot drift back to the other branch in silence.
    ///
    /// `Tithe Prototype.dc.html:763-764`, verbatim (the line-height round cited
    /// `:754`; the 2026-09-03 fd14 edit shifted the file by nine lines):
    ///
    ///     const hasBlock = !!(d.choices || d.rateRows || d.amount || d.plans || d.rows || d.carried || d.clock || d.hold || d.figure);
    ///     const stmt = !!d.statement || (dark && !hasBlock && !!d.headline);
    ///
    /// `dark` is the hardcoded `true` of `:746` ("dark-first policy (Aug 27):
    /// the former light list is retired"), so it is `true` for every node.
    func testForkAndFitnessExitDeriveTheStatementFlagFromTheShellsOwnRule() {
        /// `:763`'s nine keys, in the source's own order.
        let hasBlockKeys: Set<String> = ["choices", "rateRows", "amount", "plans",
                                         "rows", "carried", "clock", "hold", "figure"]
        /// `:764`, transcribed. `dark` is `true` for every node (`:746`).
        func derivesStatement(keys: Set<String>) -> Bool {
            let hasBlock = !keys.isDisjoint(with: hasBlockKeys)
            return keys.contains("statement") || (!hasBlock && keys.contains("headline"))
        }

        // `case 'fork'` (`Tithe Prototype.dc.html:1033-1046`) — every key it declares.
        let forkKeys: Set<String> = ["ground", "gap", "low", "photo", "headline",
                                     "sub", "pathCells", "contentTop", "cta"]
        // `case 'fitnessExit'` (`:1377-1394`) — every key its return declares.
        let fitnessExitKeys: Set<String> = ["ground", "back", "gap", "headline",
                                            "swipeCards", "cta", "primary"]

        XCTAssertFalse(forkKeys.contains("statement"),
                       "fork sets NO statement key — which is exactly why the derivation matters")
        XCTAssertFalse(fitnessExitKeys.contains("statement"),
                       "fitnessExit sets NO statement key either")
        XCTAssertTrue(hasBlockKeys.isDisjoint(with: ["pathCells", "swipeCards"]),
                      "neither pathCells nor swipeCards is one of :763's nine hasBlock keys")

        XCTAssertTrue(derivesStatement(keys: forkKeys), "fork DERIVES stmt = true")
        XCTAssertTrue(derivesStatement(keys: fitnessExitKeys), "fitnessExit DERIVES stmt = true")

        // A control, so the transcription is shown to be capable of returning
        // false: `conseqActive` (`:1396-1409`) carries `carried`, which IS in
        // the list, and `phase7-report.md` §5(c) measured it deriving false.
        let conseqActiveKeys: Set<String> = ["gutter", "eyebrow", "headline",
                                             "carried", "footnote", "cta"]
        XCTAssertFalse(derivesStatement(keys: conseqActiveKeys),
                       "conseqActive carries `carried`, so it derives stmt = false")

        // And the wiring: the four `stmt` branches at `:868-873` resolved onto
        // the two screens.
        XCTAssertEqual(ForkScreen.Metrics.headGap, 16,
                       "headGap: stmt ? '16px' : '11px' (:870) — fork derives the statement branch")
        // RETIRED 2026-09-30 (step 3, M1): `fitnessExit` is the handoff board's E6 now
        // (`Session Loop Workbench.dc.html`), not the prototype node, so its CTA block no longer
        // reads `ctaPad`. The derivation above still holds for the prototype's own keys.
        XCTAssertEqual(TitheTypography.LineBox.subLargeStatement.lineHeight, 1.50,
                       "subLead: stmt ? '1.5' : '1.45' (:868) — fork's sub now takes the statement box")
        XCTAssertEqual(TitheSubMeasure.statement.characters, 30,
                       "subMeasure: stmt ? '30ch' : … (:869)")
    }

    // MARK: - Task 0a — the two faces, rendered, at the two rungs that carry the
    // correction. These are the pins the Phase 8 charter names.

    /// `UIHostingController.sizeThatFits` reports a PIXEL-ALIGNED height: the
    /// laid-out box rounded UP to the device's pixel grid, 1/3 pt at the @3x
    /// iPhone 16 Pro this suite runs on. So a box of exactly 13.20pt is reported
    /// as 13.3333 (39.6px -> 40px) and one of 38.76pt as 39.0 (116.28px -> 117px).
    ///
    /// MEASURED, not assumed: 13.3333 and 39.0 are what this suite returned on
    /// the first run of the two pins below, and the pre-existing 77.52 / 62.56
    /// rendering pins sit on the same rule (232.56 -> 233px; 187.68 -> 188px),
    /// which is why they were written with ±0.5 of slack. Modelling the grid
    /// here lets the two pins below hold the ±0.1 the Phase 8 charter asks for
    /// instead of absorbing a third of a point of unexplained tolerance.
    ///
    /// The scale is the pinned destination's (iPhone 16 Pro, @3x). Each pin
    /// re-establishes it in the same run rather than trusting this constant: an
    /// unstyled 38pt Neue Haas line is 114px exactly, so it comes back as a
    /// clean 38.0 on a @3x grid and would not on any other.
    private func pixelAligned(_ points: CGFloat, scale: CGFloat = 3) -> CGFloat {
        (points * scale).rounded(.up) / scale
    }

    /// The FUTURA rung. A rendered `microLabel` must occupy exactly
    /// `11 × 1.20 = 13.20pt` — the prototype's box.
    ///
    /// Before Task 0a it measured ≈16.30pt: Futura's own line is 1.282 em
    /// (14.10pt at 11), and the treatment then ADDED (13.2 − 11) = 2.20pt of
    /// half-leading on top of it, because it assumed the natural line was 11pt.
    /// The unstyled baseline in this test is the empirical half of the finding:
    /// it must come out ≈14.1pt, NOT 11pt, or the premise this correction rests
    /// on has changed and the test says so rather than the app drifting.
    func testFuturaMicroLabelOccupiesElevenTimesOneTwentyNotTheNaturalFuturaLine() {
        let label = Text("RECLAIMED THIS MONTH")
            .font(TitheTypography.microLabel)
            .tracking(TitheTypography.RedesignTracking.microLabel)
            .textCase(.uppercase)
        let plainHeight = measuredHeight(label, width: 360)
        let boxedHeight = measuredHeight(label.titheLineBox(.microLabel), width: 360)

        XCTAssertEqual(TitheTypography.LineBox.microLabel.height, 13.2, accuracy: 0.1,
                       "the prototype's box for the 11pt micro label is 11 x 1.20 = 13.20pt")
        XCTAssertEqual(plainHeight, pixelAligned(11 * 1.282), accuracy: 0.1,
                       "FuturaCyrillicBook's natural line is 1.282 em, not 1.0 — the whole point of Task 0a")
        XCTAssertEqual(boxedHeight, pixelAligned(13.2), accuracy: 0.1,
                       "the 11pt micro label must occupy the prototype's 11 x 1.20 = 13.20pt box")
        XCTAssertLessThan(boxedHeight, plainHeight,
                          "on Futura the 1.20 box is SHORTER than the face's own line")
        // The defect this task fixed rendered at 14.10 + 2.20 = 16.30pt. Named
        // here so the pin's discriminating power is on the record.
        XCTAssertLessThan(boxedHeight, 15.0,
                          "a box at or above 15pt means the pre-Task-0a over-padding is back")
    }

    /// The NEUE HAAS rung, unchanged by Task 0a and pinned in the same test pass
    /// so the correction is shown NOT to have moved it: a rendered single-line
    /// `statementHeadline` occupies `38 × 1.02 = 38.76pt`.
    func testNeueHaasStatementHeadlineStillOccupiesThirtyEightTimesOneOhTwo() {
        let head = Text("Nothing is lost.")
            .font(TitheTypography.statementHeadline)
            .tracking(TitheTypography.RedesignTracking.statementHeadline)
        let plainHeight = measuredHeight(head, width: 360)
        let boxedHeight = measuredHeight(head.titheLineBox(.statementHeadline), width: 360)

        XCTAssertEqual(TitheTypography.LineBox.statementHeadline.height, 38.76, accuracy: 0.1,
                       "the prototype's box for the 38pt statement headline is 38 x 1.02 = 38.76pt")
        // 38 x 3 = 114px exactly, so this one is unaffected by the pixel grid —
        // which is also what re-establishes the @3x scale `pixelAligned` assumes.
        XCTAssertEqual(plainHeight, 38, accuracy: 0.1,
                       "Neue Haas's natural line is 1.000 em — the premise that DID hold")
        XCTAssertEqual(boxedHeight, pixelAligned(38.76), accuracy: 0.1,
                       "the 38pt statement headline must occupy 38 x 1.02 = 38.76pt")
        XCTAssertGreaterThan(boxedHeight, plainHeight,
                             "on Neue Haas the 1.02 box is TALLER than the face's own line")
    }

    // MARK: - Token migration Task A1 pins (02-TOKENS.md §3, §5 — 2026-09-18)
    //
    // `hexString`/`alphaComponent` per the task brief do not exist as accessible helpers —
    // `CoreLoopDesignTokenTests.swift`'s equivalents are `private` to that file — so these
    // pins use this class's own `hex`/`alpha` helpers instead (brief's documented fallback).

    func testCanonicalPrimitivesPinTheRuledHexes() {
        XCTAssertEqual(hex(TitheColors.butter), "#FFF6D0")
        XCTAssertEqual(hex(TitheColors.bone), "#F1F1EB", "founder ruling 2026-09-18: bone = #F1F1EB")
        XCTAssertEqual(hex(TitheColors.suedeBone), "#F4F2EC", "the pre-ruling bone, kept for the shipped suede CTAs until Phase D")
        XCTAssertEqual(hex(TitheColors.espressoTile), "#241A18")
        XCTAssertEqual(hex(TitheColors.espressoInk), "#2B1F14")
    }

    func testSemanticColoursResolveToTheirPrimitives() {
        XCTAssertEqual(hex(TitheColors.backgroundPrimary), "#22160C", "handoff ground, 2026-09-27, addendum 27 (was #1E1515, ruling 2026-09-18)")
        XCTAssertEqual(hex(TitheColors.backgroundImmersive), "#22160C", "one ground everywhere (handoff, 2026-09-27, addendum 27; was #151210); no call sites outside the design system")
        XCTAssertEqual(hex(TitheColors.backgroundPaper), "#FAF8F0")
        XCTAssertEqual(hex(TitheColors.backgroundUtility), "#F1F1EB")
        XCTAssertEqual(hex(TitheColors.surfaceSubtleDark), "#241A18")
        XCTAssertEqual(hex(TitheColors.actionPrimaryFill), "#A8C8E6")
        XCTAssertEqual(hex(TitheColors.actionPrimaryInk), "#22160C", "follows espressoDeep, the handoff ground (2026-09-27; was #1E1515); no call sites outside the design system, redesign pills use TitheDark.inkOnBlue #1E1515")
        for c in [TitheColors.actionCritical, TitheColors.stateCritical, TitheColors.financialAccent] {
            XCTAssertEqual(hex(c), "#D32929")
        }
        for c in [TitheColors.stateCarriedSurface, TitheColors.stateSettlementSurface] {
            XCTAssertEqual(hex(c), "#FFF6D0")
        }
    }

    func testTextTiersPinTheAsymmetricLadder() {
        let dark: [(Color, Double)] = [(TitheColors.textPrimaryOnDark, 1.00), (TitheColors.textSecondaryOnDark, 0.66),
                                       (TitheColors.textTertiaryOnDark, 0.58), (TitheColors.textStatementSubOnDark, 0.76)]
        for (c, a) in dark { XCTAssertEqual(hex(c), "#F1F1EB"); XCTAssertEqual(alpha(c), a, accuracy: 0.001) }
        let light: [(Color, Double)] = [(TitheColors.textPrimaryOnLight, 1.00), (TitheColors.textSecondaryOnLight, 0.70),
                                        (TitheColors.textTertiaryOnLight, 0.68)]
        for (c, a) in light { XCTAssertEqual(hex(c), "#2B1F14"); XCTAssertEqual(alpha(c), a, accuracy: 0.001) }
    }

    func testOldColourNamesAreSameValuedAliases() {
        XCTAssertEqual(hex(TitheColors.cream), hex(TitheColors.butter))
        XCTAssertEqual(hex(TitheColors.creamDark), hex(TitheColors.bone))
        XCTAssertEqual(hex(TitheColors.creamInk), hex(TitheColors.bone))
        XCTAssertEqual(hex(TitheColors.groundTile), hex(TitheColors.espressoTile))
        XCTAssertEqual(hex(TitheColors.inkLightMode), hex(TitheColors.espressoInk))
        XCTAssertEqual(hex(TitheColors.ground), hex(TitheColors.espressoDeep))
    }

    func testRadiusPrimitivesAndComponentAliases() {
        XCTAssertEqual(TitheRadius.radius16, 16); XCTAssertEqual(TitheRadius.radius18, 18)
        XCTAssertEqual(TitheRadius.radius22, 22); XCTAssertEqual(TitheRadius.radius24, 24)
        XCTAssertEqual(TitheRadius.recordCell, TitheRadius.radius16); XCTAssertEqual(TitheRadius.choiceBlock, TitheRadius.radius18)
        XCTAssertEqual(TitheRadius.planCard, TitheRadius.radius22);   XCTAssertEqual(TitheRadius.exitDeck, TitheRadius.radius24)
        XCTAssertEqual(TitheRadius.card, TitheRadius.recordCell);     XCTAssertEqual(TitheRadius.block, TitheRadius.choiceBlock)
        XCTAssertEqual(TitheRadius.cardLarge, TitheRadius.planCard);  XCTAssertEqual(TitheRadius.deck, TitheRadius.exitDeck)
        XCTAssertEqual(TitheLayout.hairlineWidth, 1)
    }
}
