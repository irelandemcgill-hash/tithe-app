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

    // Retired 2026-10-09: the opening's 44pt dot buttons, zero row gap and wordmark were the
    // prototype node's. Her board (register §T addenda 30, 67, 68) draws 6pt indicator dots 8pt
    // apart and no wordmark; pinned in `OnboardingStatementBeatsPinTests` (the opening's layout)
    // and `testTheOldOpeningIsGone`.

}
