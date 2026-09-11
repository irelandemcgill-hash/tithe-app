import XCTest
@testable import Tithe
import UIKit
import SwiftUI

// MARK: - BrandFontTests
//
// Registration guards for the brand typefaces (Neue Haas Grotesk Display Pro
// + Futura Cyrillic Book — brand-deck migration, 2026-07-16). Font.custom
// falls back to the system face SILENTLY when a PostScript name is wrong or a
// file drops out of the bundle/UIAppFonts — these tests turn that silence
// into a suite failure. Note the Medium face's PS name is genuinely truncated
// inside the font: "NeueHaasDisplay-Mediu".
final class BrandFontTests: XCTestCase {

    func testBrandFacesResolve() {
        for name in [
            "NeueHaasDisplay-Bold",
            "NeueHaasDisplay-Mediu",
            "NeueHaasDisplay-Roman",
            "FuturaCyrillicBook",
        ] {
            XCTAssertNotNil(
                UIFont(name: name, size: 16),
                "\(name) failed to resolve — check UIAppFonts + bundle membership; Font.custom silently falls back to system"
            )
        }
    }
}

// MARK: - FocusHomeAccessibilityTests
//
// Lives in this file on purpose: it is the design-system guard file that is ALREADY
// compiled into the test target, and the house rule is to extend a compiled file
// rather than churn the pbxproj for a handful of tests.
//
// These lock down the two things the Focus Home / unlock proofs changed that could
// silently regress. Colour is the dangerous one — a token can be "tidied" back
// toward the design system's published value in one keystroke and nothing will
// complain, because a contrast failure is invisible to the compiler and to every
// other test in the suite. So the ratios are asserted, not commented.
final class FocusHomeAccessibilityTests: XCTestCase {

    // MARK: WCAG 2.1 relative luminance / contrast (sRGB, 0.04045 knee)

    private func luminance(_ color: Color) -> CGFloat {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a)
        func lin(_ c: CGFloat) -> CGFloat {
            c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
    }

    private func ratio(_ fg: Color, _ bg: Color) -> CGFloat {
        let a = luminance(fg), b = luminance(bg)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    /// The measured face of the derived glass card, sampled off the rendered proof.
    /// Darker than the blue-50 ground because the veil deepens toward the bottom of
    /// the scroll, so it is the honest worst case for anything set on a card.
    private let cardFace = Color(hex: "#EDEFF3")
    private let blue50 = Color(hex: "#EEF6FD")
    private let paper = Color(hex: "#FAF8F0")
    private let espresso800 = Color(hex: "#1E1515")
    private let espresso700 = Color(hex: "#332525")

    /// The muted text tier replaced the design system's `espresso-400`, which measured
    /// 2.84:1 on the card and failed 1.4.3 while carrying the shield subtitle and the
    /// week caption. Guard the replacement on every ground it actually touches.
    func testMutedTextTierClearsAAOnEveryGroundItTouches() {
        for (name, ground) in [("glass card", cardFace), ("blue-50", blue50), ("paper", paper)] {
            let r = ratio(FocusHomePalette.textMuted, ground)
            XCTAssertGreaterThanOrEqual(
                r, 4.5,
                "muted text tier is \(String(format: "%.2f", r)):1 on \(name) — WCAG 1.4.3 needs 4.5:1"
            )
        }
    }

    /// Hierarchy must stay legible as three distinct steps. If muted is pushed dark
    /// enough to collide with secondary, the fix has flattened the design.
    func testTextTiersRemainThreeDistinctSteps() {
        let primary = ratio(FocusHomePalette.textPrimary, cardFace)
        let secondary = ratio(FocusHomePalette.textSecondary, cardFace)
        let muted = ratio(FocusHomePalette.textMuted, cardFace)
        XCTAssertGreaterThan(primary, secondary)
        XCTAssertGreaterThan(secondary, muted)
        XCTAssertGreaterThan(secondary / muted, 1.4, "secondary and muted have collapsed into one tier")
    }

    /// Non-text UI: 1.4.11 needs 3:1. These replaced `blue-400` (2.05:1) and
    /// `red-100` (1.19:1), which made the chart's two series unreadable as data.
    func testChartSeriesClearNonTextContrast() {
        for (name, color) in [("blue-500 today bar", FocusHomePalette.blue500),
                              ("red-300 redirect series", FocusHomePalette.red300)] {
            let r = ratio(color, cardFace)
            XCTAssertGreaterThanOrEqual(
                r, 3.0,
                "\(name) is \(String(format: "%.2f", r)):1 on the card — WCAG 1.4.11 needs 3:1"
            )
        }
    }

    /// The week bar's "future" state is drawn as an outlined empty slot; the STROKE
    /// is what makes it perceivable, so the stroke is what has to clear 3:1.
    func testWeekBarFutureOutlineIsPerceivable() {
        let r = ratio(FocusHomePalette.espresso500, cardFace)
        XCTAssertGreaterThanOrEqual(r, 3.0, "the 'future' outline has stopped being visible")
    }

    /// On-espresso tiers. `AppColor.cream40` measures 3.61:1 here and fails as text;
    /// these are its accessible replacements on the two dark grounds.
    func testOnEspressoTextTiersClearAA() {
        XCTAssertGreaterThanOrEqual(ratio(FocusHomePalette.creamMuted, espresso800), 4.5)
        XCTAssertGreaterThanOrEqual(ratio(FocusHomePalette.creamBody, espresso800), 4.5)
        XCTAssertGreaterThanOrEqual(ratio(FocusHomePalette.creamOnSettledMuted, espresso700), 4.5)
        XCTAssertGreaterThanOrEqual(ratio(FocusHomePalette.creamOnSettledBody, espresso700), 4.5)
    }

    // MARK: Dynamic Type binding

    /// Every proof font routes through `FocusHomeType.style(for:)`. Apple's text styles
    /// do NOT share a scaling multiplier — at AX5 `.largeTitle` grows 1.76× and
    /// `.caption2` 3.64× — so binding a size to the wrong style throws the whole ramp
    /// out of proportion. This pins the mapping to "nearest default size, ties upward"
    /// — the design's half-point sizes (12.5, 16.5) land exactly between two styles,
    /// and the larger style carries the gentler curve.
    func testTypeScaleBindsToTheNearestTextStyle() {
        let expected: [(CGFloat, Font.TextStyle)] = [
            (10.5, .caption2), (11, .caption2),
            (12, .caption), (13, .footnote),
            (15, .subheadline), (16, .callout),
            (17, .body), (18, .body),
            (20, .title3), (22, .title2), (26, .title),
            (44, .largeTitle), (64, .largeTitle), (72, .largeTitle),
            // exact ties, resolved upward:
            (12.5, .footnote), (14, .subheadline), (16.5, .body),
        ]
        for (size, style) in expected {
            XCTAssertEqual(
                FocusHomeType.style(for: size), style,
                "\(size)pt bound to the wrong Dynamic Type curve"
            )
        }
    }

    /// Nothing on these surfaces may be pinned to a fixed size — that was the
    /// pre-existing gap. Every tier must come back as a scaling font.
    func testEveryTypeTierIsDynamic() {
        XCTAssertNotEqual(FocusHomeType.display(72), Font.custom(AppFont.blackFace, size: 72))
        XCTAssertNotEqual(FocusHomeType.medium(15), Font.custom(AppFont.mediumFace, size: 15))
        XCTAssertNotEqual(FocusHomeType.body(13), Font.custom(AppFont.bodyFace, size: 13))
    }
}
