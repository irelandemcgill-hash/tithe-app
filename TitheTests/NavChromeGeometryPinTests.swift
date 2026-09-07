import XCTest
@testable import Tithe

// MARK: - NavChromeGeometryPinTests
//
// The nav-geometry round (2026-09-07). Three defects the glyph/a11y round
// measured and did not fix, plus the one it measured WRONG. Each pin cites the
// `.dc.html` line it was read at.
//
// Constants are read out of the SOURCE rather than through the types because
// every one of these `Metrics` namespaces is `private` — the same shape
// `BackGlyphPinTests.testTheSixPortedChevronSitesDrawItAtTheirSourcesOwnMetrics`
// uses, and for the same reason. Behaviour that CAN be reached through a type
// (the manifesto's first-beat back opacity) is pinned through the type instead,
// because a behaviour pin outranks a text scan.
//
// THE MEASUREMENT THAT UNDERWRITES THESE PINS. Every one of the 99 reference
// PNGs is a Playwright `element.screenshot()` of a `[data-screen-label]` frame
// that is `box-sizing:border-box` with a `1px` border, captured with a further
// 1pt lip of page ground above it. So a markup `top:T` lands at RAW reference
// pt T+2, and `compare.mjs` (which crops the lip, not the border) still leaves
// 1pt. Confirmed three ways in the round report: the live DOM (every back
// button's border-box top is its markup top + 1), the reference's own pixel
// structure (rows 0-1 page ground, rows 2-3 frame border ink), and the fact
// that EVERY top-anchored element on those screens carries the same +2 — the
// shieldConfirm wordmark included.
final class NavChromeGeometryPinTests: XCTestCase {

    private func code(_ path: String) throws -> String {
        RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(path))
    }

    private static let linkConsent = "Tithe/Screens/Redesign/LinkConsentScreen.swift"

    // MARK: - 1 · `linkConsent`'s back/progress row (`Tithe Link Account.dc.html:28-47`)

    /// The defect: the row is the SECOND child of the frame's own flex column
    /// (`:28`), so it starts below the 62pt status row (`:30`). It carried
    /// `.padding(.top, 4)` — its own `padding:4px 24px 0` (`:39`) alone — which
    /// put the chevron's ink centre at 26.17pt, under the real status bar and
    /// the dynamic island, where the reference draws it at 89.50pt.
    func testLinkConsentChromeRowStartsBelowTheStatusRowNotAtTheFrameTop() throws {
        let source = try code(Self.linkConsent)
        XCTAssertTrue(source.contains("static let backRowTop: CGFloat = statusRowHeight + backRowPaddingTop"),
                      "`Tithe Link Account.dc.html:28-39`: the back/progress row is the frame column's "
                      + "SECOND child, so its top edge is the 62pt status row plus its own 4pt padding. "
                      + "Composing it from the two constants is what makes the row's offset and the "
                      + "content column's offset provably the same box model.")
        XCTAssertTrue(source.contains(".padding(.top, Metrics.backRowTop)"),
                      "`backAndProgressRow` no longer offsets itself by `Metrics.backRowTop` — the row "
                      + "renders under the status bar again")
        XCTAssertFalse(source.contains(".padding(.top, 4)"),
                       "a bare `.padding(.top, 4)` is back in LinkConsentScreen — that literal IS the "
                       + "defect this round closed")
    }

    /// The row's own numbers, each its markup line's.
    func testLinkConsentChromeRowIsBuiltFromItsMarkupsOwnBoxModel() throws {
        let source = try code(Self.linkConsent)
        for (constant, cite) in [
            ("static let statusRowHeight: CGFloat = 62", "`:30` — `height:62px;flex:none`"),
            ("static let backRowPaddingTop: CGFloat = 4", "`:39` — `padding:4px 24px 0`"),
            ("static let backButtonSize: CGFloat = 44", "`:40` — `width:44px;height:44px`"),
            ("static let backRowHeight: CGFloat = backRowPaddingTop + backButtonSize",
             "the whole row, which the content column below it clears"),
        ] {
            XCTAssertTrue(source.contains(constant),
                          "LinkConsentScreen no longer carries `\(constant)` — \(cite)")
        }
        XCTAssertTrue(source.contains(".padding(.top, Metrics.statusRowHeight + Metrics.backRowHeight)"),
                      "the content column no longer clears the status row plus the whole back row; "
                      + "`Tithe Link Account.dc.html:49` puts the head immediately after both")
        XCTAssertFalse(source.contains(".frame(width: 44, height: 44)"),
                       "the back button's tap target is a bare literal again; `:40`'s 44 belongs in "
                       + "`Metrics.backButtonSize` so the row's offset arithmetic and the tap target "
                       + "cannot drift apart")
    }
}
