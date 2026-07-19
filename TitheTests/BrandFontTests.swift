import XCTest
@testable import Tithe
import UIKit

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
