import XCTest
@testable import Tithe
import SwiftUI
import UIKit

// MARK: - TitheTabsThemeTests
//
// Characterization pins for the web→Swift token bridge (Slice A) and for the
// tab shell it feeds.
//
// These encode WHAT SHIPPED against the founder's comp ("Tithe Tabs.dc.html"),
// role by role, in both modes. They are not correctness assertions: the comp is
// the authority, and when the founder moves a value these expectations move WITH
// it, deliberately, in the same commit as the token. The point is that a colour
// change is a red test and a choice, never a silent surprise nobody reviews.
// Same contract as the colour pins in `BrandFontTests`.
//
// Why pin all 28 roles (25 adaptive + 3 photo-override) when only four have
// call sites today: the bridge exists
// so Slices B–F consume the comp's palette instead of starting new token
// systems. A role with no call site is exactly the one that can drift unnoticed.
final class TitheTabsThemeTests: XCTestCase {

    // MARK: - Helpers

    /// Same shape as `BrandFontTests.resolved` on purpose — one readable format
    /// for every colour pin in the suite.
    private func resolved(_ color: Color, _ style: UIUserInterfaceStyle) -> String {
        resolved(UIColor(color), style)
    }

    private func resolved(_ color: UIColor, _ style: UIUserInterfaceStyle) -> String {
        let ui = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        func c(_ v: CGFloat) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
        return String(format: "#%02X%02X%02X @%.2f", c(r), c(g), c(b), min(max(a, 0), 1))
    }

    /// THEME role -> (paper/light, espresso/dark) resolved RGBA.
    ///
    /// Read this table against the `THEME` literal in the comp. The left column
    /// names THEME's own key so the two can be diffed by eye.
    ///
    /// Every row is a verbatim transcription EXCEPT where ruling R8 applies:
    /// THEME's #2B1F14 / rgba(43,31,20,α) family is pinned here as the canonical
    /// #1E1515 / rgba(30,21,21,α) with alphas preserved. Those rows are the ones
    /// whose light value reads #1E1515 — see
    /// `testR8CanonicalAnchorReplacedTheCompsWarmEspresso`.
    private var rolePins: [(theme: String, swift: String, color: Color, light: String, dark: String)] {
        [
            ("ground",       "ground",            TitheTabsTheme.ground,            "#FAF8F0 @1.00", "#1E1515 @1.00"),
            ("cardBg",       "cardFill",          TitheTabsTheme.cardFill,          "#F1F1EB @1.00", "#F1F1EB @0.07"),
            ("tabBarBg",     "tabBarFill",        TitheTabsTheme.tabBarFill,        "#FAF8F0 @0.92", "#1E1514 @0.92"),
            ("ink",          "ink",               TitheTabsTheme.ink,               "#1E1515 @1.00", "#F1F1EB @1.00"),
            ("inkSoft",      "inkSoft",           TitheTabsTheme.inkSoft,           "#1E1515 @0.78", "#F1F1EB @0.80"),
            ("inkFaint",     "inkFaint",          TitheTabsTheme.inkFaint,          "#1E1515 @0.68", "#F1F1EB @0.70"),
            ("inkFaintest",  "inkFaintest",       TitheTabsTheme.inkFaintest,       "#1E1515 @0.62", "#F1F1EB @0.64"),
            ("tabIdle",      "tabIdle",           TitheTabsTheme.tabIdle,           "#1E1515 @0.66", "#F1F1EB @0.68"),
            ("hairline",     "hairline",          TitheTabsTheme.hairline,          "#1E1515 @0.14", "#F1F1EB @0.16"),
            ("gridLine",     "gridLine",          TitheTabsTheme.gridLine,          "#1E1515 @0.09", "#F1F1EB @0.10"),
            ("trackBg",      "trackFill",         TitheTabsTheme.trackFill,         "#1E1515 @0.10", "#F1F1EB @0.14"),
            ("segTrack",     "segTrack",          TitheTabsTheme.segTrack,          "#1E1515 @0.06", "#F1F1EB @0.08"),
            ("selCol",       "selectionColumn",   TitheTabsTheme.selectionColumn,   "#1E1515 @0.04", "#F1F1EB @0.05"),
            ("homeBarBg",    "homeIndicatorFill", TitheTabsTheme.homeIndicatorFill, "#1E1515 @0.28", "#F1F1EB @0.36"),
            ("skelBg",       "skeletonFill",      TitheTabsTheme.skeletonFill,      "#EAE4D6 @1.00", "#F1F1EB @0.10"),
            ("skelImg mid",  "skeletonSheen",     TitheTabsTheme.skeletonSheen,     "#FAF8F0 @0.85", "#F1F1EB @0.16"),
            ("futureBg",     "futureFill",        TitheTabsTheme.futureFill,        "#FFF6D0 @1.00", "#FFF6D0 @0.14"),
            ("futureInk",    "futureInk",         TitheTabsTheme.futureInk,         "#1E1515 @1.00", "#FFF6D0 @1.00"),
            ("futureKicker", "futureKicker",      TitheTabsTheme.futureKicker,      "#1E1515 @0.50", "#FFF6D0 @0.60"),
            ("shieldBg",     "shieldFill",        TitheTabsTheme.shieldFill,        "#A8C8E6 @1.00", "#A8C8E6 @1.00"),
            ("shieldRail",   "shieldRail",        TitheTabsTheme.shieldRail,        "#6F9BC4 @1.00", "#A8C8E6 @1.00"),
            ("shieldText",   "shieldText",        TitheTabsTheme.shieldText,        "#3F6C99 @1.00", "#A8C8E6 @1.00"),
            ("shieldInk",    "shieldInk",         TitheTabsTheme.shieldInk,         "#1E1515 @1.00", "#1E1515 @1.00"),
            ("plainBg",      "plainFill",         TitheTabsTheme.plainFill,         "#1E1515 @0.10", "#F1F1EB @0.14"),
            ("plainRail",    "plainRail",         TitheTabsTheme.plainRail,         "#1E1515 @0.24", "#F1F1EB @0.30"),
        ]
    }

    /// The three tab-bar-over-photograph overrides. THEME applies these in BOTH
    /// modes (the photo, not the appearance, is what they answer to), so they are
    /// pinned as non-adaptive on purpose — if one ever starts adapting, that is a
    /// design change and this fails.
    private var photoOverridePins: [(name: String, color: Color, value: String)] {
        [
            ("tabBarFillOverPhoto", TitheTabsTheme.tabBarFillOverPhoto, "#18110E @0.86"),
            ("tabInkOverPhoto",     TitheTabsTheme.tabInkOverPhoto,     "#F5F1EA @1.00"),
            ("tabIdleOverPhoto",    TitheTabsTheme.tabIdleOverPhoto,    "#F5F1EA @0.70"),
        ]
    }

    // MARK: - Colour roles

    /// Mutation-verified: shifting `ground`'s paper value #FAF8F0 -> #FAF8F1
    /// fails here with the exact hex diff.
    func testThemeRolesResolveInPaperMode() {
        for (theme, swift, color, light, _) in rolePins {
            XCTAssertEqual(
                resolved(color, .light), light,
                "\(swift) (THEME.paper.\(theme)) light-mode value drifted from the comp"
            )
        }
    }

    /// Mutation-verified: shifting `tabIdle`'s espresso alpha 0.68 -> 0.69 fails
    /// here with the exact alpha diff.
    func testThemeRolesResolveInEspressoMode() {
        for (theme, swift, color, _, dark) in rolePins {
            XCTAssertEqual(
                resolved(color, .dark), dark,
                "\(swift) (THEME.espresso.\(theme)) dark-mode value drifted from the comp"
            )
        }
    }

    func testPhotoOverrideRolesAreIdenticalInBothModes() {
        for (name, color, value) in photoOverridePins {
            XCTAssertEqual(resolved(color, .light), value, "\(name) drifted in light mode")
            XCTAssertEqual(resolved(color, .dark), value,
                           "\(name) is adapting — THEME applies it to BOTH modes")
        }
    }

    /// RULING R8 (2026-08-12, commit b8b3e19): #1E1515 is the canonical espresso
    /// anchor, and the comp's warmer #2B1F14 family maps onto it with alphas
    /// preserved. This is the one place the bridge deliberately does NOT
    /// transcribe THEME literally, so it is pinned from both directions: the
    /// bridge's espresso ground must EQUAL the shipped `espressoDeep`, and
    /// THEME's warm anchor must be absent from the roles it touched.
    ///
    /// A future agent handed the comp again, and re-transcribing it faithfully,
    /// fails here and is sent to read R8 rather than silently reverting it.
    func testR8CanonicalAnchorReplacedTheCompsWarmEspresso() {
        XCTAssertEqual(resolved(TitheTabsTheme.ground, .dark), "#1E1515 @1.00",
                       "the comp's espresso ground carries R8's anchor, not THEME's #2B1F14")
        XCTAssertEqual(
            resolved(TitheTabsTheme.ground, .dark),
            resolved(TitheColors.espressoDeep, .dark),
            "R8 made these one value — a divergence here means the ruling was reverted"
        )

        // The paper-mode ink half of the same ruling, and its derivatives: every
        // one of these was rgba(43,31,20,α) in THEME and is rgba(30,21,21,α) now,
        // alphas untouched.
        for (name, color, expected) in [
            ("ink",         TitheTabsTheme.ink,         "#1E1515 @1.00"),
            ("tabIdle",     TitheTabsTheme.tabIdle,     "#1E1515 @0.66"),
            ("hairline",    TitheTabsTheme.hairline,    "#1E1515 @0.14"),
            ("inkFaintest", TitheTabsTheme.inkFaintest, "#1E1515 @0.62"),
        ] {
            XCTAssertEqual(resolved(color, .light), expected,
                           "\(name) drifted back toward THEME's warm anchor")
        }
    }

    // MARK: - Tab symbols

    /// SF Symbol names are strings, and a wrong one renders an EMPTY tab rather
    /// than throwing. This is the tripwire for that.
    func testEveryTabSymbolResolvesToARealSFSymbol() {
        for name in TitheTabsTheme.TabBar.allSymbols {
            XCTAssertNotNil(
                UIImage(systemName: name),
                "\"\(name)\" is not an SF Symbol on this OS — the tab would render blank"
            )
        }
    }

    /// The glyph mapping itself, pinned by name and ORDER. Two of these changed
    /// from what shipped (Clarity was "sparkles", Settings was
    /// "person.crop.circle") and both went to the founder: Clarity is
    /// "waveform" by FOUNDER RULING from a rendered comparison ("chart.bar"
    /// was the review-era stand-in), Settings was confirmed as
    /// "slider.horizontal.3". A further change should be a deliberate edit here.
    func testTabSymbolMappingIsTheOnePinnedForFounderReview() {
        XCTAssertEqual(
            TitheTabsTheme.TabBar.allSymbols,
            ["house", "calendar", "waveform", "person.2", "slider.horizontal.3"],
            "the comp→SF Symbol mapping changed — see the table in TitheTabsTheme.TabBar"
        )
    }

    // MARK: - Tab label type

    /// The comp's tab label is Neue Haas weight 500 @ 12px. `UITabBarAppearance`
    /// takes a UIFont, and `UIFont(name:)` returns nil for an unbundled face —
    /// which would silently drop the label to the system face in the bar. This
    /// asserts the brand face actually arrives.
    func testTabLabelUIFontIsTheBundledMediumFaceAtTheCompSize() throws {
        let font = try XCTUnwrap(TitheTabsTheme.tabLabelUIFont,
                                 "the tab label fell back to the system face")
        XCTAssertEqual(font.fontName, "NeueHaasDisplay-Mediu",
                       "truncated inside the font file itself — not a typo")
        XCTAssertEqual(font.pointSize, 12, "the comp's font-size:12px")
    }

    /// The UIKit font and its SwiftUI twin must stay the same face at the same
    /// size — they are two renderings of ONE role, and nothing but this test
    /// stops them drifting.
    func testTabLabelUIFontAndSwiftUITokenAgree() {
        XCTAssertEqual(TitheTabsTheme.TabBar.labelSize, 12)
        XCTAssertEqual(TitheTabsTheme.tabLabelUIFont?.pointSize, TitheTabsTheme.TabBar.labelSize)
        XCTAssertEqual(
            TitheTypography.tabLabel,
            Font.custom(TitheTypography.Face.medium,
                        size: TitheTabsTheme.TabBar.labelSize,
                        relativeTo: .caption),
            "the SwiftUI tabLabel token no longer matches the face/size the bar renders"
        )
        XCTAssertEqual(TitheTypography.Tracking.tabLabel, TitheTabsTheme.TabBar.labelKern,
                       "0.06em × 12px = 0.72pt — the SwiftUI and UIKit tracking must agree")
    }

    // MARK: - The assembled bar

    /// What `makeTabBarAppearance()` actually produces, in both modes. This is
    /// the only place the bridge meets UIKit, and every value here is a comp
    /// value: bar tint, top hairline, idle vs active item colour, label face and
    /// the comp's 0.06em kern.
    func testTabBarAppearanceCarriesTheCompTreatment() throws {
        let appearance = TitheTabsTheme.makeTabBarAppearance()

        for (style, label, bar, hair, idle, ink) in [
            (UIUserInterfaceStyle.light, "paper",
             "#FAF8F0 @0.92", "#1E1515 @0.14", "#1E1515 @0.66", "#1E1515 @1.00"),
            (UIUserInterfaceStyle.dark, "espresso",
             "#1E1514 @0.92", "#F1F1EB @0.16", "#F1F1EB @0.68", "#F1F1EB @1.00"),
        ] {
            XCTAssertEqual(resolved(try XCTUnwrap(appearance.backgroundColor), style), bar,
                           "\(label): bar tint")
            XCTAssertEqual(resolved(try XCTUnwrap(appearance.shadowColor), style), hair,
                           "\(label): the top hairline — the bar's ONLY separation from content")

            let item = appearance.stackedLayoutAppearance
            XCTAssertEqual(resolved(try XCTUnwrap(item.normal.iconColor), style), idle,
                           "\(label): idle icon")
            XCTAssertEqual(resolved(try XCTUnwrap(item.selected.iconColor), style), ink,
                           "\(label): active icon")

            let normalColor = item.normal.titleTextAttributes[.foregroundColor] as? UIColor
            let selectedColor = item.selected.titleTextAttributes[.foregroundColor] as? UIColor
            XCTAssertEqual(resolved(try XCTUnwrap(normalColor), style), idle, "\(label): idle label")
            XCTAssertEqual(resolved(try XCTUnwrap(selectedColor), style), ink, "\(label): active label")
        }

        // Face and tracking are mode-independent.
        for (name, attributes) in [
            ("normal", appearance.stackedLayoutAppearance.normal.titleTextAttributes),
            ("selected", appearance.stackedLayoutAppearance.selected.titleTextAttributes),
        ] {
            XCTAssertEqual((attributes[.font] as? UIFont)?.fontName, "NeueHaasDisplay-Mediu",
                           "\(name) label lost the brand face")
            XCTAssertEqual((attributes[.font] as? UIFont)?.pointSize, 12, "\(name) label size")
            XCTAssertEqual(attributes[.kern] as? CGFloat, 0.72,
                           "\(name) label lost the comp's 0.06em tracking")
        }
    }

    /// The three layout appearances are configured together so the bar does not
    /// change identity on iPad/landscape, where UIKit switches to the inline
    /// layouts. Easy to forget; invisible on an iPhone-only test pass.
    func testAllThreeLayoutAppearancesAreConfigured() throws {
        let appearance = TitheTabsTheme.makeTabBarAppearance()
        for (name, item) in [
            ("stacked", appearance.stackedLayoutAppearance),
            ("inline", appearance.inlineLayoutAppearance),
            ("compactInline", appearance.compactInlineLayoutAppearance),
        ] {
            XCTAssertEqual(resolved(try XCTUnwrap(item.normal.iconColor), .light), "#1E1515 @0.66",
                           "\(name) layout was left on the system's idle colour")
            XCTAssertEqual(resolved(try XCTUnwrap(item.selected.iconColor), .light), "#1E1515 @1.00",
                           "\(name) layout was left on the system's active colour")
        }
    }
}
