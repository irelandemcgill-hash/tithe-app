import XCTest
@testable import Tithe
import SwiftUI
import UIKit

final class HabitsDesignTokenTests: XCTestCase {
    func test_darkExtensionAddsInkQuietRailCellRungs() {
        // TitheDark.inkQuiet == ink @ 0.55 (new rung — not one of the 4-step ladder)
        XCTAssertEqual(TitheDark.inkQuiet, TitheDark.ink.opacity(0.55))
        XCTAssertEqual(TitheDark.rail, TitheDark.ink.opacity(0.30))
        XCTAssertEqual(TitheDark.cellBg, TitheDark.ink.opacity(0.07))
        XCTAssertEqual(TitheDark.cellBgAlt, TitheDark.ink.opacity(0.10))
        XCTAssertEqual(TitheDark.cellHover, TitheDark.ink.opacity(0.08))
    }

    func test_habitsAdaptivePaletteResolvesBothGrounds() {
        let lightGround = UIColor(TitheColors.Habits.ground)
            .resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        let darkGround = UIColor(TitheColors.Habits.ground)
            .resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
        XCTAssertEqual(lightGround, UIColor(Color(hex: "FAF8F0")))   // paper
        XCTAssertEqual(darkGround, UIColor(Color(hex: "1A1211")))    // espresso
    }

    // Plan correction, 2026-08-31 (post-Task-1 controller ruling): the plan's own
    // Task 1 code declared `TitheColors.Habits.inkFaint` as `ink.opacity(0.70)`
    // unconditionally, but WORTHY_HABITS.md §4's color table specifies inkFaint
    // as ink @ 0.70 on the ESPRESSO ground and ink @ 0.68 on the PAPER ground —
    // the design authority, not the plan's transcription, is binding (register
    // K.10 spirit: doc-vs-code / doc-vs-authority conflicts resolve to the
    // authority, corrected visibly, not silently). This pin holds both grounds
    // distinctly so the two-alpha requirement can't quietly collapse back to one.
    func test_inkFaintAdaptsByGround() {
        func alpha(of color: Color, style: UIUserInterfaceStyle) -> CGFloat {
            let resolved = UIColor(color)
                .resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
            var a: CGFloat = 0
            resolved.getRed(nil, green: nil, blue: nil, alpha: &a)
            return a
        }
        XCTAssertEqual(alpha(of: TitheColors.Habits.inkFaint, style: .light), 0.68, accuracy: 0.001)
        XCTAssertEqual(alpha(of: TitheColors.Habits.inkFaint, style: .dark), 0.70, accuracy: 0.001)
    }

    // Plan correction, 2026-08-31 (Task 1 review MEDIUM finding, controller ruling
    // folded into Task 2 Step 0): the adaptive TitheColors.Habits namespace was
    // missing `cellHover` (WORTHY_HABITS.md §4: ink @ 0.08, same both grounds) —
    // a plan-inherited omission from Task 1, not a design-authority conflict like
    // inkFaint above. This pin holds it present at the correct alpha on both grounds.
    func test_habitsCellHoverIsInkAt008BothGrounds() {
        func alpha(of color: Color, style: UIUserInterfaceStyle) -> CGFloat {
            let resolved = UIColor(color)
                .resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
            var a: CGFloat = 0
            resolved.getRed(nil, green: nil, blue: nil, alpha: &a)
            return a
        }
        XCTAssertEqual(alpha(of: TitheColors.Habits.cellHover, style: .light), 0.08, accuracy: 0.001)
        XCTAssertEqual(alpha(of: TitheColors.Habits.cellHover, style: .dark), 0.08, accuracy: 0.001)
    }
}
