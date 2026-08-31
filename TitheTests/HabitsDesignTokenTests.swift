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
}
