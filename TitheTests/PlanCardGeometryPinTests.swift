import XCTest
@testable import Tithe
import SwiftUI

// MARK: - PlanCardGeometryPinTests
//
// The H-5 measured fix (whole-branch review, 2026-09-07). `paywall` was 3.59%
// with no surviving attribution. The band histogram put 32.3% of its diff in
// the 175-262pt band, and a cream-run scan at x=44pt in the gate's own
// geometry found two separate defects there, both with a markup value and a
// source line:
//
//   1. The plan card was 100.0pt tall against the reference's 89.5.
//      `TithePlanCard.Metrics.nameToNoteGap` stood at 18 — a measured nudge
//      from iterations 1-3, when the build's card came out 76pt because the
//      type had no line boxes. The 2026-09-03 line-height round superseded
//      every such nudge; `PaywallScreen`'s own `Metrics` block had its removed
//      then, with a comment saying so. This one was missed because it lives in
//      `ConvergenceContentBlocks.swift`, not the screen file. The markup's own
//      value is `gap:5px` (`Tithe Prototype.dc.html:342`), and the markup's
//      arithmetic — padding 20+20, border 1+1, left column
//      `18 x 1.32 + 5 + 14 x 1.4 = 48.36` — gives 90.36pt, which is the
//      reference's 89.5 to within measurement.
//
//   2. The whole plans block sat 9pt high: the card's top edge measured 219.0
//      against the reference's 228.0, while the headline's two lines aligned
//      to -0.5pt. `Tithe Prototype.dc.html:339` gives the plans wrapper its
//      own `margin-top:8px` ON TOP OF the row gap, and it was absent.
//
// Measured, in the gate's own geometry, cream-run scan at x=44pt:
//
//     reference          228.0..317.5   height 89.5
//     build, before      219.5..319.5   height 100.0
//     build, gap fixed   219.5..306.5   height  87.0   diff 3.59 -> 4.62
//     build, both fixed  227.5..314.5   height  87.0   diff 3.59 -> 2.74
//
// The middle row is worth keeping in view: correcting the gap ALONE made the
// screen measure WORSE, because the over-tall card had been accidentally
// aligning its BOTTOM edge with the reference. Only with the missing
// `margin-top` restored does the geometry and the number agree. Same class as
// Phase 10 Task 0(b)'s "correcting a token can cost pixels".
//
// Named mutants (each verified to fail, then restored byte-identical):
// - `nameToNoteGap` 5 -> 18 -> `testPlanCardInnerColumnGapIsTheMarkupsOwnFive` dies.
// - `plansMarginTop` 8 -> 0 -> `testPlansBlockCarriesTheMarkupsOwnMarginTop` dies.
final class PlanCardGeometryPinTests: XCTestCase {

    /// `Tithe Prototype.dc.html:342` — `gap:5px` on the card's inner column.
    /// The 18 that stood here was a superseded pre-line-box nudge.
    func testPlanCardInnerColumnGapIsTheMarkupsOwnFive() {
        XCTAssertEqual(TithePlanCard.Metrics.nameToNoteGap, 5,
                       "the plan card's inner column gap is the markup's own 5px — an 18 here is the "
                       + "pre-line-box nudge, and it makes the card 10.5pt too tall")
    }

    /// `Tithe Prototype.dc.html:339` — `margin-top:8px` on the plans wrapper,
    /// which the row gap does not include.
    func testPlansBlockCarriesTheMarkupsOwnMarginTop() {
        XCTAssertEqual(PaywallScreenMetricsProbe.plansMarginTop, 8,
                       "without the wrapper's own margin-top the whole plans block sits 9pt high")
    }

    /// The card's height follows from the markup's own arithmetic, so a change
    /// to any of the four values that feed it is caught here rather than only
    /// in a pixel diff.
    func testPlanCardHeightFollowsTheMarkupsOwnArithmetic() {
        let padding = TithePlanCard.Metrics.padding
        let border = TithePlanCard.Metrics.borderWidth
        let nameBox = TitheTypography.LineBox.labelMedium.height
        let noteBox = TitheTypography.LineBox.subtitleSmall.height
        let priceBox = TitheTypography.LineBox.priceFigure.height

        let column = nameBox + TithePlanCard.Metrics.nameToNoteGap + noteBox
        XCTAssertGreaterThan(column, priceBox, "the left column, not the price, sets the card's height")

        let height = padding * 2 + border * 2 + column
        XCTAssertEqual(height, 90.36, accuracy: 0.5,
                       "the plan card no longer computes to the markup's own 90.36pt "
                       + "(reference/paywall.png measures 89.5)")
    }
}

/// `PaywallScreen.Metrics` is `private`, so the constant is read through the
/// screen's own source rather than by reaching into it. Kept beside the pin so
/// the indirection is visible rather than hidden in a helper file.
private enum PaywallScreenMetricsProbe {
    static var plansMarginTop: CGFloat {
        let code = (try? RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/PaywallScreen.swift")) ?? ""
        let stripped = RedesignSourceScan.codeOnly(code)
        guard let range = stripped.range(of: "static let plansMarginTop: CGFloat = ") else { return .nan }
        let tail = stripped[range.upperBound...].prefix { $0.isNumber || $0 == "." }
        return CGFloat(Double(tail) ?? .nan)
    }
}
