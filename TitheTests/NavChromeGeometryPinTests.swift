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

    // MARK: - 2 · `manifesto`'s chrome (`Tithe Manifesto.dc.html:48`, `:52`, `:121`)

    private static let manifesto = "Tithe/Screens/Redesign/ManifestoScreen.swift"

    /// `:48` is `left:14px;top:88px;width:48px;height:48px` and `:52` is
    /// `right:14px;top:88px;height:48px` — one row, one origin. The build
    /// carried 64, out of `02-onboarding.md`'s own row, which gives the back
    /// control and Skip TWO different origins and neither of them the node's.
    /// The node wins (`07-DECISIONS.md` §1).
    func testManifestoChromeSitsAtTheSourcesOwnEightyEightPointTop() throws {
        let source = try code(Self.manifesto)
        XCTAssertTrue(source.contains("static let chromeTop: CGFloat = 88"),
                      "`Tithe Manifesto.dc.html:48`/`:52` both say `top:88px`. 64 is "
                      + "`02-onboarding.md`'s number, and the node outranks the section doc.")
        XCTAssertFalse(source.contains("static let chromeTop: CGFloat = 64"),
                       "the 64 the nav-geometry round removed is back")
    }

    /// The horizontal half of the same two lines: `left:14px` / `right:14px`.
    func testManifestoChromeUsesTheSourcesOwnFourteenPointGutter() throws {
        let source = try code(Self.manifesto)
        XCTAssertTrue(source.contains("static let chromeHorizontal: CGFloat = 14"),
                      "`Tithe Manifesto.dc.html:48` is `left:14px` and `:52` is `right:14px`")
        XCTAssertFalse(source.contains("static let chromeHorizontal: CGFloat = 16"),
                       "the 16 the nav-geometry round removed is back")
    }

    /// `:121` — `prevOpacity: i === 0 ? 0 : 0.72`. The reference PNG captures
    /// beat 0 and carries NO ink in the control's region (measured at
    /// luminance 60 over `x 25..52, y 100..126`: none, in the reference and in
    /// the fixed build alike); the build drew an 11.00pt chevron there.
    ///
    /// Pinned through the type, not by scanning for a literal — a behaviour pin
    /// outranks a text scan — with a scan for the CALL SITE so the function
    /// cannot be left correct and orphaned.
    func testManifestoHidesItsBackControlOnTheFirstBeatOnly() throws {
        XCTAssertEqual(ManifestoScreen.backInkOpacity(atBeat: 0), 0, accuracy: 0.0001,
                       "`Tithe Manifesto.dc.html:121` is `prevOpacity: i === 0 ? 0 : 0.72` — the "
                       + "control is invisible on the first beat, which is the beat "
                       + "`reference/manifesto.png` captures")
        for beat in 1..<ManifestoScreen.beatCount {
            XCTAssertEqual(ManifestoScreen.backInkOpacity(atBeat: beat), 0.72, accuracy: 0.0001,
                           "`:121`'s non-first value is 0.72; beat \(beat) is not the first")
        }
        XCTAssertGreaterThan(ManifestoScreen.beatCount, 1,
                             "a one-beat manifesto would make the rule above vacuous")
        let source = try code(Self.manifesto)
        XCTAssertTrue(source.contains("Self.backInkOpacity(atBeat: beatIndex)"),
                      "the chrome row no longer asks `backInkOpacity(atBeat:)` for its ink — the "
                      + "beat-0 rule is correct and unused")
    }

    // MARK: - 3 · The four commit/shield back controls — the defect that was NOT one

    // `glyph-a11y-round-report.md` §4 item 7 recorded that these four chevrons
    // "sit 2pt above their reference positions" and called it a `backTop`
    // question. Measured this round, at luminance 120, build 3x vs raw
    // reference 2x:
    //
    //   node            markup top + half-box   build centre   raw ref centre   x (build = ref)
    //   shieldConfirm   118 + 21 = 139          139.00         141.00           41.00
    //   commitPaths     56 + 6 + 17 =  79        79.00          81.00           32.00
    //   commitReview     66 + 21 =  87           87.00          89.00           37.00
    //   commitUnlock     66 + 21 =  87           87.00          89.00           37.00
    //
    // The build is its markup's, exactly, on all four and in BOTH axes. The 2pt
    // is §0's reference-frame offset — a 1pt lip plus the frame's own 1px
    // border — which every top-anchored element on every reference carries
    // equally (the shieldConfirm wordmark: ref ink 134.00..147.00, build
    // 132.00..145.00, markup `Tithe Shield.dc.html:113` `height:132px`). Note
    // the horizontal column: reference and build agree to the hundredth, which
    // a real `backTop` defect would not explain and the frame offset does — the
    // raster carries no horizontal lip.
    //
    // So these constants are NOT changed. They are pinned instead, because the
    // failure mode this round actually found is a future round "fixing" the
    // phantom 2pt by nudging them off their own source lines.

    /// `Tithe Shield.dc.html:109` — `left:20px;top:118px;width:42px;height:42px`.
    func testShieldConfirmBackControlSitsAtItsMarkupsOwnOneEighteen() throws {
        let source = try code("Tithe/Screens/Redesign/ShieldPhaseScreens.swift")
        for (constant, cite) in [
            ("static let backTop: CGFloat = 118", "`:109` `top:118px`"),
            ("static let backLeading: CGFloat = 20", "`:109` `left:20px`"),
            ("static let backTapTarget: CGFloat = 42", "`:109` `width:42px;height:42px`"),
        ] {
            XCTAssertTrue(source.contains(constant),
                          "ShieldPhaseScreens no longer carries `\(constant)` — \(cite). The build's "
                          + "chevron ink centre measures (41.00, 139.00), which IS 118 + 21; the "
                          + "reference's 141.00 is the reference frame's own 2pt offset, not a defect.")
        }
    }

    /// `Tithe Commit Flow.dc.html:143`/`:144`/`:145` (in-flow, `commitPaths`) and
    /// `:171`/`:239` (absolute, `commitReview`/`commitUnlock`).
    func testTheThreeCommitFlowBackControlsSitAtTheirMarkupsOwnTops() throws {
        let source = try code("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift")
        for (constant, cite) in [
            ("static let topInset: CGFloat = 56", "`:143` `height:56px;flex:none`"),
            ("static let headerTopPadding: CGFloat = 6", "`:144` `padding:6px 24px 18px`"),
            ("static let backTapTarget: CGFloat = 34", "`:145` `width:34px;height:34px`"),
            ("static let backPull: CGFloat = -9", "`:145` `margin-left:-9px`"),
            ("static let backLeading: CGFloat = 16", "`:171`/`:239` `left:16px`"),
        ] {
            XCTAssertTrue(source.contains(constant),
                          "CommitFlowSessionScreens no longer carries `\(constant)` — \(cite)")
        }
        let absoluteTops = source.components(separatedBy: "static let backTop: CGFloat = 66").count - 1
        // 2026-09-30 (step 3, Task 9 fix): E1 (`commitUnlock`) is laid out as the handoff board
        // draws it, its back control at `left:22px;top:52px` (`Session Loop Workbench.dc.html`,
        // E1); only `commitReview` keeps the Commit Flow's `top:66px`.
        XCTAssertTrue(source.contains("static let backTop: CGFloat = 52"), "E1's back sits at the board's top:52px")
        XCTAssertTrue(source.contains("static let backLeading: CGFloat = 22"), "E1's back sits at the board's left:22px")
        XCTAssertEqual(absoluteTops, 1,
                       "`Tithe Commit Flow.dc.html:171` and `:239` are both `top:66px`, and this file "
                       + "declares \(absoluteTops) `backTop = 66` rather than 2. The builds' chevron "
                       + "ink centres measure 87.00 on both, which IS 66 + 21; the reference's 89.00 is "
                       + "the reference frame's own 2pt offset.")
    }
}
