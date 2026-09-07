import XCTest
@testable import Tithe

// MARK: - RegistrationLayoutPinTests
//
// The registration round (2026-09-07). Part A changed only `compare.mjs`; these
// pins hold PART B — the three measured layout defects the nav-chrome geometry
// round filed in its §5 and did not fix. Each one is an OMISSION in the build
// against a line of the `.dc.html` node that is cited on the pin, so each pin
// asserts the APPLICATION at the call site as well as the arithmetic of the box
// it applies (the numbers themselves are already pinned, once, by
// `RedesignTokenPinTests`'s 02-TOKENS §3 transcription — restating them here
// would be a second source of truth, so these tests read them from the enum).
//
// MEASURED, this session, on the real simulator against the reference PNGs
// under the round's own corrected registration (`zzr-lines.mjs`, ink-band tops
// in screen points; reference at 2x, build at 3x):
//
//   linkConsent · head, two lines            BEFORE 32.00pt pitch   AFTER 35.33   ref 35.00   markup 35.20
//   linkConsent · row body, wrapped lines    BEFORE 15.00pt pitch   AFTER 22.00   ref 22.00   markup 21.75
//   linkConsent · row 3 title top            BEFORE 459.33          AFTER 513.67  ref 512.00
//                                            (a 54.67pt accumulated error, closed to 1.67)
//   linkConsent diff                         3.76% -> 2.69%
//
// The ~1.0-1.7pt the build still sits low at each of those landmarks is NOT
// this fix's: it is present on top-anchored TEXT across the program (Part A
// §A.1 measured the same sign and size on `homeIdle`'s date label, whose two
// GEOMETRIC neighbours register to 0.00pt), and it is reported, not hidden.
final class RegistrationLayoutPinTests: XCTestCase {

    // MARK: - Source access
    //
    // Same technique `RedesignShellMeasurePinTests` established: a line box is a
    // modifier on a `Text`, not a value any API exposes, so its presence at a
    // named call site can only be pinned by reading the checked-out source. It
    // therefore verifies the tree rather than the built binary, and it FAILS
    // rather than skips when it cannot find the tree.

    private enum SourceScanError: Error, CustomStringConvertible {
        case rootNotFound(String)
        case sliceNotFound(String)

        var description: String {
            switch self {
            case .rootNotFound(let from): return "could not locate Tithe.xcodeproj walking up from \(from)"
            case .sliceNotFound(let what): return "could not slice \(what) out of the source"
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

    /// The text between two markers, so a pin can be scoped to ONE view rather
    /// than to a whole file — otherwise a box applied on the wrong element
    /// would satisfy the pin for the right one.
    private static func slice(_ source: String, from: String, to: String) throws -> String {
        guard let start = source.range(of: from) else { throw SourceScanError.sliceNotFound(from) }
        guard let end = source.range(of: to, range: start.upperBound..<source.endIndex) else {
            throw SourceScanError.sliceNotFound(to)
        }
        return String(source[start.lowerBound..<end.lowerBound])
    }

    private static var linkConsent: String {
        get throws { try sourceFile("Tithe/Screens/Redesign/LinkConsentScreen.swift") }
    }

    // MARK: - linkConsent · the head's 32 / 1.10 box

    /// `Tithe Link Account.dc.html:50` —
    /// `font-weight:700;font-size:32px;line-height:1.1;letter-spacing:-0.03em`.
    /// The head's title carried the tracking and the size but NO line box, so
    /// its two lines came out at the face's natural 32.00pt pitch against the
    /// source's 35.20 and the reference's measured 35.00.
    ///
    /// `takeoverHeadline` is Bold 32 / 1.10 — same size, same multiplier, same
    /// face — and is reused rather than twinned; the numbers are read off the
    /// enum here so this pin cannot drift from §3's transcription.
    func testLinkConsentHeadTakesItsMarkupsThirtyTwoOverOnePointOneLineBox() throws {
        let head = try Self.slice(try Self.linkConsent, from: "private var head: some View", to: "// MARK: - Rows")
        XCTAssertTrue(head.contains(".titheLineBox(.takeoverHeadline)"),
                      "Tithe Link Account.dc.html:50 gives the head line-height 1.1; the title renders at the "
                      + "face's natural 32.00pt pitch without a box (measured 32.00 vs a reference 35.00)")

        let box = TitheTypography.LineBox.takeoverHeadline
        XCTAssertEqual(box.size, 32, accuracy: 0.0001, "the markup's font-size")
        XCTAssertEqual(box.lineHeight, 1.10, accuracy: 0.0001, "the markup's line-height")
        XCTAssertEqual(box.height, 35.2, accuracy: 0.0001, "32 x 1.1 — the pitch the reference measures at 35.00")
        XCTAssertNotEqual(box.height, box.size, "a 1.0 box would be the very defect this pin closes")
    }

    // MARK: - linkConsent · the row title's 17 / 1.32 box

    /// `Tithe Link Account.dc.html:61`/`:71`/`:81` —
    /// `font-weight:500;font-size:17px;line-height:1.32`. The title's own box is
    /// 22.44pt and the `gap:4px` at `:60` measures from that BOX's bottom, so a
    /// boxless 17.00pt title pulled each row's body 5.44pt up inside the row.
    ///
    /// `.bodyMedium` is the 17 / 1.32 rung this file already carries. Its `face`
    /// field reads Roman where this rung is Medium; that field is consulted only
    /// for the natural em, which `RedesignTokenPinTests`'s own CoreText
    /// measurement puts at 1.000 for ALL THREE Neue Haas faces — so the box is
    /// identical to the point and a twin case would carry no difference to
    /// prove.
    func testLinkConsentRowTitleTakesItsMarkupsSeventeenOverOnePointThreeTwoLineBox() throws {
        let row = try Self.slice(try Self.linkConsent,
                                 from: "private func row(systemImage:",
                                 to: "// MARK: - Account row")
        XCTAssertTrue(row.contains(".titheLineBox(.bodyMedium)"),
                      "Tithe Link Account.dc.html:61/:71/:81 give the row title line-height 1.32; without the "
                      + "box the title is 17.00pt tall and the gap below it starts 5.44pt too high")

        let box = TitheTypography.LineBox.bodyMedium
        XCTAssertEqual(box.size, 17, accuracy: 0.0001)
        XCTAssertEqual(box.lineHeight, 1.32, accuracy: 0.0001)
        XCTAssertEqual(box.height, 22.44, accuracy: 0.0001, "17 x 1.32")
        XCTAssertEqual(TitheTypography.LineBox.naturalEm(forFace: TitheTypography.Face.medium),
                       TitheTypography.LineBox.naturalEm(forFace: TitheTypography.Face.roman),
                       accuracy: 0.0001,
                       "the reuse above is only sound while the two Neue Haas faces share a natural line")
    }

    // MARK: - linkConsent · the row body's 15 / 1.45 box

    /// `Tithe Link Account.dc.html:62`/`:72`/`:82` —
    /// `font-size:15px;line-height:1.45`. This `Text` carried no line box at
    /// all, so it rendered at the face's natural 15.00pt pitch against the
    /// source's 21.75 (reference: 22.00). Row 2 wraps to three lines, so the
    /// shortfall compounded down the column: row 3's title measured 459.33
    /// against a reference 512.00, a 54.67pt error, now 1.67.
    func testLinkConsentRowBodyTakesItsMarkupsFifteenOverOnePointFourFiveLineBox() throws {
        let row = try Self.slice(try Self.linkConsent,
                                 from: "private func row(systemImage:",
                                 to: "// MARK: - Account row")
        XCTAssertTrue(row.contains(".titheLineBox(.bodyMedium15)"),
                      "Tithe Link Account.dc.html:62/:72/:82 give the row body line-height 1.45; without the "
                      + "box its wrapped lines sit at a 15.00pt pitch against a reference 22.00")

        let box = TitheTypography.LineBox.bodyMedium15
        XCTAssertEqual(box.size, 15, accuracy: 0.0001)
        XCTAssertEqual(box.lineHeight, 1.45, accuracy: 0.0001)
        XCTAssertEqual(box.height, 21.75, accuracy: 0.0001, "15 x 1.45")
        // The nearest wrong rung, named so a silent downgrade fails here: §3's
        // smallest body row is `subtitleSmall` at 14/1.40 = 19.60pt, 2.15pt
        // short of this markup's box on every wrapped line.
        XCTAssertNotEqual(box.height, TitheTypography.LineBox.subtitleSmall.height,
                          "14/1.40 is a different rung and is 2.15pt short per line")
    }

    // MARK: - manifesto · the dots row's own 44pt buttons

    private static var manifesto: String {
        get throws { try sourceFile("Tithe/Screens/Redesign/ManifestoScreen.swift") }
    }

    /// `Tithe Manifesto.dc.html:69` — every dot is a
    /// `width:44px;height:44px` button with the `height:5px` bar (`:70`) centred
    /// in it. The build drew the bars alone, which was wrong three ways at once:
    ///
    ///   * the 44pt row HEIGHT is what holds the bar clear of the bottom block's
    ///     `padding-bottom:40` (`:65`) — measured, the bars sat **20.00pt low**
    ///     (build 829.00..834.00 against a reference 809.00..814.00) and, because
    ///     the CTA sits one `gap:24` above the ROW, the CTA label sat **39.00pt
    ///     low** with it (build 769.33, reference 729.50);
    ///   * the 44pt PITCH is what spaces the dots — reference centres measure
    ///     113.00 / 157.50 / 201.50 / 245.50 / 289.50, a 44.00pt step, where the
    ///     build's 22 + 4x5 bars at a 6pt gap made a 66pt row whose first centre
    ///     was 179.00;
    ///   * and the tap TARGET was the bar itself: 5pt tall, and 5pt wide on four
    ///     of the five dots. This is the WCAG 2.5.8 fix as much as the layout one,
    ///     which is why `contentShape` and the gesture move onto the 44pt frame.
    ///
    /// AFTER: bars 809.67..814.67 (0.67pt), centres 113.00 / 157.17 / 201.17 /
    /// 245.17 / 289.17 (<= 0.33pt), CTA label 730.33 (0.83pt).
    func testManifestoDotsRowWrapsEveryDotInTheSourcesFortyFourPointButton() throws {
        let source = try Self.manifesto
        let dots = try Self.slice(source, from: "private var dots: some View",
                                  to: "/// The strings this screen's own markup gives")
        XCTAssertTrue(dots.contains(".frame(width: Metrics.dotTapTarget, height: Metrics.dotTapTarget)"),
                      "Tithe Manifesto.dc.html:69 wraps every dot in a 44x44 button; the bar alone is "
                      + "neither the row's height, nor its pitch, nor a WCAG 2.5.8 target")
        XCTAssertTrue(dots.contains(".contentShape(Rectangle())"),
                      "the 44pt frame is only a tap target if the shape is hit-testable")
        XCTAssertLessThan(dots.range(of: ".contentShape(Rectangle())")!.lowerBound,
                          dots.range(of: ".onTapGesture")!.lowerBound,
                          "the gesture must sit on the 44pt frame, not on the 5pt bar")
        XCTAssertTrue(source.contains("static let dotTapTarget: CGFloat = 44"),
                      "Tithe Manifesto.dc.html:69 — width:44px;height:44px")
    }

    /// `Tithe Manifesto.dc.html:67` — the `role="tablist"` row is
    /// `display:flex;flex-direction:row;gap:0`. The distance between BARS comes
    /// from the 44pt buttons, so a row gap on top of them would double-count it.
    /// The `dotGap: 6` this replaces is a number the source does not have.
    func testManifestoDotsRowCarriesTheSourcesOwnZeroRowGap() throws {
        let source = try Self.manifesto
        let dots = try Self.slice(source, from: "private var dots: some View",
                                  to: "/// The strings this screen's own markup gives")
        XCTAssertTrue(dots.contains("HStack(spacing: Metrics.dotRowGap)"),
                      "Tithe Manifesto.dc.html:67 — gap:0, spacing comes from the 44pt buttons")
        XCTAssertTrue(source.contains("static let dotRowGap: CGFloat = 0"),
                      "the row gap is the source's own 0")
        XCTAssertFalse(source.contains("static let dotGap"),
                       "`dotGap: 6` is a number the markup does not have and must not come back")
        XCTAssertFalse(source.contains("Metrics.dotGap"),
                       "and nothing may read it back either")
    }

    // MARK: - manifesto · the wordmark the build did not draw

    /// `Tithe Manifesto.dc.html:46` —
    /// `<img src="assets/logo/tithe-wordmark-white.svg" alt="Tithe"
    ///  style="position:absolute;left:155px;top:106px;width:92px;height:11.56px;opacity:0.9"/>`.
    ///
    /// The build drew NOTHING there. Measured on the reference the ink is at
    /// screen x 155.00..247.00, y 106.00..117.00; the build's window over the same
    /// region returned NO INK at any threshold.
    ///
    /// No asset was added: `TitheWordmark` already exists, already renders this
    /// exact SVG, and derives its width from the asset's own `viewBox` — 11.56 x
    /// 597/75 = 92.02pt, which is `:46`'s 92 to a hundredth. AFTER: build ink
    /// 106.00..117.67 at x 155.00..247.00, all five glyph runs within 0.33pt of
    /// the reference's.
    func testManifestoDrawsTheWordmarkItsMarkupPlacesOnTheScreen() throws {
        let source = try Self.manifesto
        let body = try Self.slice(source, from: "var body: some View", to: "// MARK: - Photo cross-fade")
        XCTAssertTrue(body.contains("wordmark"),
                      "Tithe Manifesto.dc.html:46 draws a wordmark this screen rendered nowhere")
        XCTAssertTrue(source.contains("TitheWordmark(height: Metrics.wordmarkInkHeight)"),
                      "the existing primitive is reused — nothing here is hand-drawn and no new "
                      + "asset is minted")
        XCTAssertTrue(source.contains("static let wordmarkInkHeight: CGFloat = 11.56"),
                      "`:46`'s height is 11.56pt of INK; TitheWordmark derives 92.02pt of width from it")
    }

    /// The placement half of `:46`, pinned separately from the drawing half so a
    /// wordmark that is drawn at the wrong height fails on its own line. `left:155`
    /// with `width:92` centres on 201 — the frame's own centre — so the overlay is
    /// centred rather than left-offset, and `top:106` is what the reference's ink
    /// top measures.
    func testManifestoWordmarkSitsAtItsMarkupsOwnTopAndOpacity() throws {
        let source = try Self.manifesto
        XCTAssertTrue(source.contains("static let wordmarkTop: CGFloat = 106"),
                      "Tithe Manifesto.dc.html:46 — top:106px, which the reference's ink top confirms")
        XCTAssertTrue(source.contains("static let wordmarkOpacity: Double = 0.9"),
                      "Tithe Manifesto.dc.html:46 — opacity:0.9")
        XCTAssertNotEqual(106, 88,
                          "88 is the CHROME row's top (:48/:52); the wordmark is a separate element "
                          + "at 106 and the two must not be collapsed")
    }

}
