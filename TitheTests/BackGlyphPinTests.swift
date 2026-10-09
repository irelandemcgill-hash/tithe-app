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
//
// ---------------------------------------------------------------------------
// GLYPH-METRICS ROUND, 2026-09-07 — the polish round's §1 residual, closed.
//
// The polish round proved the six surviving back controls are the right FAMILY
// (their own markup draws Lucide `chevron-left`, not `arrow-left`) and left
// them drawing SF Symbols' `chevron.left`, whose metrics are not the source's.
// `PermissionsScreen`'s "Later" affordance had the same defect on the forward
// glyph (SF `arrow.right` at 15pt where the source draws Lucide `arrow-right`
// at 17 / stroke 1.7). All seven are now ported. MEASURED on the simulator
// against the reference PNGs, ink bounding box in points:
//
//   node           source        reference     build BEFORE     build AFTER
//   shieldConfirm  20 / sw 1.6   6.00 x 11.00  9.67 x 17.00     6.00 x 11.33
//   commitPaths    20 / sw 1.6   6.00 x 11.00  9.67 x 17.00     6.00 x 11.33
//   commitReview   20 / sw 1.6   6.00 x 11.00  9.67 x 17.00     6.00 x 11.33
//   commitUnlock   20 / sw 1.6   6.00 x 11.00  9.67 x 17.00     6.00 x 11.33
//   linkConsent    19 / sw 1.7   6.00 x 11.00  8.00 x 14.33     6.33 x 11.00
//   manifesto      19 / sw 1.6   (no ink*)     9.67 x 17.00     5.67 x 10.33**
//   permissions    17 / sw 1.7   (not drawn+) 13.67 x 11.00    11.00 x  9.67
//
//   *  `Tithe Manifesto.dc.html:121` sets `prevOpacity` to 0 on the first beat,
//      which is the beat the reference captures, so the reference draws nothing
//      there. REPORTED separately — this build draws the control on every beat.
//   ** measured at the same absolute ink threshold as the others; the ink is at
//      0.72 alpha, so its anti-aliased edge falls below that threshold. The
//      geometric expectation is 6.02 x 10.77.
//   +  the `permissions` node captures step 1, where neither chrome control is
//      drawn; both rows were measured by driving the screen to step 2.
//
// The residual third of a point of height on the chevrons is the 3x capture of
// a round-capped stroke read against a 2x reference — the same residual the
// H-2 rows above record.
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

    // MARK: - 1b · The two glyphs the glyph-metrics round ported (2026-09-07)

    /// The chevron is the arrow WITHOUT its shaft, and that is the whole
    /// difference. Pinned as the mirror image of
    /// `testLeftArrowIsTheLucideArrowNotAChevron`: 6 viewBox units of width
    /// against the arrow's 14. A shaft accidentally added here would make the
    /// six chevron sites draw an arrow, which is exactly the defect H-2 fixed
    /// in the other direction.
    func testChevronLeftIsTheLucideChevronAndHasNoShaft() {
        let rect = TitheArrowGlyph.ChevronLeft().path(in: Self.box).boundingRect

        XCTAssertEqual(rect.minX, 9, accuracy: 0.001,
                       "`M15 18l-6-6 6-6` turns at x=9 — a bounding box reaching x=5 has a SHAFT and is the ARROW")
        XCTAssertEqual(rect.maxX, 15, accuracy: 0.001)
        XCTAssertEqual(rect.width, 6, accuracy: 0.001,
                       "the chevron spans 6 viewBox units; the arrow spans 14")
        XCTAssertEqual(rect.minY, 6, accuracy: 0.001)
        XCTAssertEqual(rect.maxY, 18, accuracy: 0.001)
        XCTAssertEqual(rect.height, 12, accuracy: 0.001)

        // Same 0–24 scale law as `Left`, so one shape serves the corpus's 19pt
        // and 20pt draws.
        for size in [19.0, 20.0] as [CGFloat] {
            let scaled = TitheArrowGlyph.ChevronLeft()
                .path(in: CGRect(x: 0, y: 0, width: size, height: size)).boundingRect
            XCTAssertEqual(scaled.width, 6 * size / 24, accuracy: 0.001, "chevron width at \(size)pt")
            XCTAssertEqual(scaled.height, 12 * size / 24, accuracy: 0.001, "chevron height at \(size)pt")
        }
    }

    /// `M5 12h14M13 6l6 6-6 6` — the forward glyph, `Left` mirrored: it has a
    /// shaft (x 5…19) and its head points right, so its head vertices sit at
    /// the shaft's FAR end. A bounding box alone cannot tell left from right,
    /// so the head's own x is asserted too.
    func testRightArrowIsTheLucideArrowRightWithItsHeadAtTheFarEnd() {
        let rect = TitheArrowGlyph.Right().path(in: Self.box).boundingRect
        XCTAssertEqual(rect.minX, 5, accuracy: 0.001)
        XCTAssertEqual(rect.maxX, 19, accuracy: 0.001)
        XCTAssertEqual(rect.width, 14, accuracy: 0.001)
        XCTAssertEqual(rect.minY, 6, accuracy: 0.001)
        XCTAssertEqual(rect.maxY, 18, accuracy: 0.001)

        // The head: `Left`'s point is at x=5, `Right`'s at x=19. A bounding box
        // is identical for both, so the vertices themselves are read out of the
        // path — the head is the vertex the two head segments meet at.
        XCTAssertEqual(Self.vertices(of: TitheArrowGlyph.Right()),
                       [CGPoint(x: 5, y: 12), CGPoint(x: 19, y: 12),
                        CGPoint(x: 13, y: 6), CGPoint(x: 19, y: 12), CGPoint(x: 13, y: 18)],
                       "`M5 12h14M13 6l6 6-6 6` — the head's point is at x=19, the shaft's far end")
        XCTAssertEqual(Self.vertices(of: TitheArrowGlyph.Left()),
                       [CGPoint(x: 19, y: 12), CGPoint(x: 5, y: 12),
                        CGPoint(x: 11, y: 18), CGPoint(x: 5, y: 12), CGPoint(x: 11, y: 6)],
                       "`M19 12H5M11 18l-6-6 6-6` — the mirror; its head's point is at x=5")
    }

    /// Every `move`/`line` vertex of a shape drawn into the 24-unit box, in
    /// order. Both ported glyphs are pure polylines, so this is a complete
    /// description of the drawing — stronger than a bounding box, which cannot
    /// tell a left arrow from a right one.
    private static func vertices(of shape: some Shape) -> [CGPoint] {
        var points: [CGPoint] = []
        shape.path(in: box).forEach { element in
            switch element {
            case .move(let to): points.append(to)
            case .line(let to): points.append(to)
            default: XCTFail("the ported glyphs are polylines; found \(element)")
            }
        }
        return points
    }

    /// The corpus draws these glyphs at TWO stroke widths — 1.6 on the four
    /// session/statement chevrons, 1.7 on `linkConsent`, `permissions` and the
    /// spine arrow — so the width is a per-site value read at the source, not
    /// one constant. Both resolve through the viewBox transform.
    func testStrokeStyleResolvesEitherOfTheSourcesTwoWidths() {
        XCTAssertEqual(TitheArrowGlyph.Metrics.chevronStrokeWidthInViewBox, 1.6, accuracy: 0.0001,
                       "`Tithe Shield.dc.html:110` and the three Commit Flow sites draw stroke-width=\"1.6\"")

        let twentyAtSixteen = TitheArrowGlyph.strokeStyle(forGlyphSize: 20, strokeWidthInViewBox: 1.6)
        XCTAssertEqual(twentyAtSixteen.lineWidth, 1.6 * 20 / 24, accuracy: 0.0001)
        XCTAssertEqual(twentyAtSixteen.lineCap, .round)
        XCTAssertEqual(twentyAtSixteen.lineJoin, .round)

        let nineteenAtSeventeen = TitheArrowGlyph.strokeStyle(forGlyphSize: 19, strokeWidthInViewBox: 1.7)
        XCTAssertEqual(nineteenAtSeventeen.lineWidth, 1.7 * 19 / 24, accuracy: 0.0001)

        // The one-argument form is still the 1.7 default the H-2 sites use.
        XCTAssertEqual(TitheArrowGlyph.strokeStyle(forGlyphSize: 20).lineWidth,
                       TitheArrowGlyph.strokeStyle(forGlyphSize: 20, strokeWidthInViewBox: 1.7).lineWidth,
                       accuracy: 0.0001)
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

    // MARK: - 4 · The rest of the tree (polish round, 2026-09-07)

    /// Every redesign file that draws `Image(systemName: "chevron.left")`, with
    /// the markup line that authorises it. The corpus carries BOTH Lucide
    /// shapes — `arrow-left` `M19 12H5M11 18l-6-6 6-6` and `chevron-left`
    /// `M15 18l-6-6 6-6` — so "the back glyph is an arrow" is false as a
    /// blanket rule. Each row below was read at the cited line before it was
    /// allowed, not inferred from the screen's family:
    ///
    ///   ManifestoScreen            `Tithe Manifesto.dc.html:49`   `m15 18-6-6 6-6` (19x19, sw 1.6)
    ///   ShieldPhaseScreens         `Tithe Shield.dc.html:110`     `M15 18l-6-6 6-6` (20x20, sw 1.6)
    ///   CommitFlowSessionScreens   `Session Loop Workbench.dc.html` S2 commitPaths (22x22, sw 1.5)
    ///                              `Session Loop Workbench.dc.html` S3 commitReview (22x22, sw 1.5)
    ///                              `Session Loop Workbench.dc.html` E1 commitUnlock (22x22, sw 1.5)
    ///   (DATED CORRECTION 2026-09-30, step 3 merge: these three read `Tithe Commit Flow.dc.html:146`
    ///   / `:172` / `:240`, 20x20 at sw 1.6. The setup branch moved S2 and S3 to the handoff's Session
    ///   Loop board and the exits branch moved E1; each branch left one Commit Flow site standing,
    ///   so the row held until the merge. The board draws `width="22" height="22" stroke-width="1.5"`.)
    ///   LinkConsentScreen          `Tithe Link Account.dc.html:41` `M15 18l-6-6 6-6` (19x19, sw 1.7)
    ///
    /// `PermissionsScreen` is deliberately ABSENT: `Tithe Permissions.dc.html:38`
    /// draws the ARROW, and this round ported it. Re-adding a chevron there
    /// fails this pin.
    ///
    /// GLYPH-METRICS ROUND, 2026-09-07: **the allow-list is now empty, and that
    /// is the point.** The polish round allowed those four files because their
    /// markup draws the chevron FAMILY; this round ported the chevron itself
    /// (`TitheArrowGlyph.ChevronLeft` / `TitheChevronBackGlyph`) at each site's
    /// own size and stroke width, so no redesign file has any remaining reason
    /// to reach for an SF Symbol here. The rule below still runs both ways, so
    /// re-adding a site fails, and so does adding a row without a site.
    private static let chevronAllowList: Set<String> = []

    /// The two `Image(systemName: "arrow.right")` sites that survive this
    /// round, each read at its own markup line and each REPORTED rather than
    /// ported, because neither is one of the seven controls this round was
    /// scoped to and both would move nodes nobody measured here:
    ///
    ///   `OnboardingContentBlocks.swift` — the spine's Skip affordance.
    ///       `Tithe Prototype.dc.html:102` draws Lucide `arrow-right`
    ///       `M5 12h14M13 6l6 6-6 6` at 17x17, stroke 1.7. The build draws SF
    ///       `arrow.right` at `.system(size: 15)`. Same defect class, 23 spine
    ///       nodes.
    ///   `SessionLoopControls.swift` — the slide-to-commit knob.
    ///       `Tithe Commit Flow.dc.html:193` draws a DIFFERENT path,
    ///       `M5 12h13M13 6l6 6-6 6` (the shaft stops at x=13+5=18, one unit
    ///       short of the head's point) at 19x19, stroke 1.7. It is not the
    ///       same glyph as `TitheArrowGlyph.Right` and must not be ported to
    ///       it without reading that line again.
    ///
    /// Anything else that draws SF `arrow.right` under the two redesign
    /// directories fails — including a regression at any of the seven sites
    /// this round ported.
    private static let sfArrowRightAllowList: Set<String> = [
        "Tithe/Components/Redesign/OnboardingContentBlocks.swift",
        "Tithe/Components/Redesign/SessionLoopControls.swift",
    ]

    /// The six back controls the glyph-metrics round ported, with the markup
    /// line each was read at and the size / stroke width read there. Every row
    /// is asserted positively below, so the forbidding rules cannot be
    /// satisfied by deleting a control.
    private static let chevronSites: [(path: String, count: Int, size: String, stroke: String, cite: String)] = [
        ("Tithe/Screens/Redesign/ManifestoScreen.swift", 1,
         "static let backGlyphSize: CGFloat = 19",
         "static let backGlyphStrokeWidth: CGFloat = 1.6", "Onboarding Workbench 02–05 Beat (her board; addendum 68)"),
        ("Tithe/Screens/Redesign/ShieldPhaseScreens.swift", 1,
         "static let backGlyphSize: CGFloat = 20",
         "static let backGlyphStrokeWidth: CGFloat = 1.6", "Tithe Shield.dc.html:110"),
        ("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift", 3,
         "static let backGlyphSize: CGFloat = 22",
         "static let backGlyphStrokeWidth: CGFloat = 1.5", "Session Loop Workbench.dc.html S2/S3/E1"),
        ("Tithe/Screens/Redesign/LinkConsentScreen.swift", 1,
         "static let backGlyphSize: CGFloat = 19",
         "static let backGlyphStrokeWidth: CGFloat = 1.7", "Tithe Link Account.dc.html:41"),
    ]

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

    /// The sweep must actually visit the tree, or every rule below passes on an
    /// empty list. 66 files when written (45 Screens/Redesign + 21
    /// Components/Redesign).
    func testTheChevronSweepVisitsBothRedesignDirectories() throws {
        let files = try sweep()
        XCTAssertGreaterThanOrEqual(files.count, 60,
                                    "the chevron sweep visited only \(files.count) files; it visited 66 when written")
        XCTAssertTrue(files.contains { $0.path.hasSuffix("/PermissionsScreen.swift") })
        XCTAssertTrue(files.contains { $0.path.hasSuffix("/OnboardingContentBlocks.swift") })
    }

    /// H-2's residual, closed as a rule rather than as a paragraph: a
    /// `chevron.left` anywhere under `Screens/Redesign` or
    /// `Components/Redesign` must be on the cited allow-list above. The
    /// assertion runs BOTH ways, so deleting a site without deleting its row
    /// also fails — the shape `testUppercaseIsConfinedToItsAllowList` already
    /// uses.
    func testChevronLeftIsConfinedToTheCitedAllowList() throws {
        var seen: Set<String> = []
        for file in try sweep() where file.code.contains("chevron.left") {
            seen.insert(file.path)
            XCTAssertTrue(Self.chevronAllowList.contains(file.path),
                          "\(file.path) draws `Image(systemName: \"chevron.left\")`. The redesign's back glyph is "
                          + "the Lucide `arrow-left` wherever the markup draws one — that was H-2. If this node's own "
                          + "markup genuinely draws `M15 18l-6-6 6-6`, add it to `chevronAllowList` WITH the "
                          + "`.dc.html` line you read it at; otherwise draw `TitheBackGlyph`.")
        }
        XCTAssertEqual(seen, Self.chevronAllowList,
                       "the chevron allow-list no longer matches the tree — a site was removed (delete its row) "
                       + "or the sweep changed")
    }

    /// The forward glyph's half of the same rule (glyph-metrics round,
    /// 2026-09-07). `PermissionsScreen`'s "Later" affordance drew SF
    /// `arrow.right` at 15pt where `Tithe Permissions.dc.html:42` draws Lucide
    /// `arrow-right` at 17 / stroke 1.7; it now draws `TitheForwardGlyph`. The
    /// two component sites that still draw the SF symbol are allow-listed above
    /// WITH the line each was read at — and the assertion runs both ways, so
    /// porting one without deleting its row also fails.
    func testSFArrowRightIsConfinedToTheTwoCitedComponentSites() throws {
        var seen: Set<String> = []
        for file in try sweep() where file.code.contains("\"arrow.right\"") {
            seen.insert(file.path)
            XCTAssertTrue(Self.sfArrowRightAllowList.contains(file.path),
                          "\(file.path) draws `Image(systemName: \"arrow.right\")`. The corpus draws Lucide "
                          + "`arrow-right` `M5 12h14M13 6l6 6-6 6`; SF's substitute measured 13.67 x 11.00pt "
                          + "where the source wants 11.12 x 9.70. Draw `TitheForwardGlyph` at the size and "
                          + "stroke width your own `.dc.html` line gives, or add this file to "
                          + "`sfArrowRightAllowList` WITH that line.")
        }
        XCTAssertEqual(seen, Self.sfArrowRightAllowList,
                       "the SF arrow-right allow-list no longer matches the tree — a site was ported (delete "
                       + "its row) or the sweep changed")
    }

    /// The positive half: each of the six ported back controls draws
    /// `TitheChevronBackGlyph`, as many times as that file has back controls,
    /// at the size and stroke width its own markup line gives. Read out of the
    /// source rather than through the types, because four of the six `Metrics`
    /// namespaces are `private` — the shape
    /// `testPermissionsDrawsThePortedArrowAtTheSourcesOwnTwentyPoint` already
    /// uses for this same reason.
    func testTheSixPortedChevronSitesDrawItAtTheirSourcesOwnMetrics() throws {
        for site in Self.chevronSites {
            let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(site.path))
            let drawn = code.components(separatedBy: "TitheChevronBackGlyph(").count - 1
            XCTAssertEqual(drawn, site.count,
                           "\(site.path) draws the ported chevron \(drawn) time(s); \(site.cite) gives it "
                           + "\(site.count)")
            XCTAssertTrue(code.contains(site.size),
                          "\(site.path) no longer carries `\(site.size)` — \(site.cite)'s own width")
            XCTAssertTrue(code.contains(site.stroke),
                          "\(site.path) no longer carries `\(site.stroke)` — \(site.cite)'s own stroke-width")
        }
    }

    /// `PermissionsScreen`'s "Later" affordance, pinned separately for the same
    /// reason the back control is: a forbidding rule alone is satisfied by
    /// deleting the control.
    func testPermissionsLaterDrawsThePortedForwardGlyphAtSeventeen() throws {
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/PermissionsScreen.swift"))
        XCTAssertTrue(code.contains("TitheForwardGlyph("),
                      "PermissionsScreen's \"Later\" affordance no longer draws the ported forward glyph — "
                      + "`Tithe Permissions.dc.html:42` is Lucide `arrow-right`, not SF `arrow.right`")
        XCTAssertTrue(code.contains("static let laterGlyphSize: CGFloat = 17"),
                      "`Tithe Permissions.dc.html:42` draws the svg at width=\"17\"")
        XCTAssertTrue(code.contains("static let laterGlyphStrokeWidth: CGFloat = 1.7"),
                      "`Tithe Permissions.dc.html:42` draws it at stroke-width=\"1.7\"")
    }

    /// The screen whose markup DOES draw the arrow draws it. Pinned as its own
    /// assertion so the allow-list rule above (which only forbids) cannot be
    /// satisfied by deleting the back control altogether.
    func testPermissionsDrawsThePortedArrowAtTheSourcesOwnTwentyPoint() throws {
        let code = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/PermissionsScreen.swift"))
        XCTAssertTrue(code.contains("TitheBackGlyph(size: Metrics.backGlyphSize"),
                      "PermissionsScreen no longer draws the ported back glyph — `Tithe Permissions.dc.html:38` "
                      + "is the arrow `M19 12H5M11 18l-6-6 6-6`, not a chevron")
        // `PermissionsScreen.Metrics` is `private`; read the constants out of
        // the source rather than widening access for a test — the shape
        // `RedesignDesignLinterTests.testTheRevealTapTargetIsAtLeastFortyFour`
        // already established for this same file.
        XCTAssertTrue(code.contains("static let backGlyphSize: CGFloat = 20"),
                      "`Tithe Permissions.dc.html:38` draws the svg at width=\"20\"")
        XCTAssertTrue(code.contains("static let tapTarget: CGFloat = 48"),
                      "`Tithe Permissions.dc.html:37` gives the button 48x48 — and "
                      + "05-VISUAL-VERIFICATION §5 wants >= 44")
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
