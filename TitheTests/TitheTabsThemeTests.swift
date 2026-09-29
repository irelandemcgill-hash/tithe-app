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
// Why pin all 29 roles (26 adaptive + 3 photo-override) when only a handful
// have call sites today: the bridge exists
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
    /// (paper) #1E1515 / rgba(30,21,21,α) with alphas preserved; the espresso column moved to the handoff palette on 2026-09-27 (register T addendum 27). Those rows are the ones
    /// whose light value reads #1E1515 — see
    /// `testR8CanonicalAnchorReplacedTheCompsWarmEspresso`.
    private var rolePins: [(theme: String, swift: String, color: Color, light: String, dark: String)] {
        [
            ("ground",       "ground",            TitheTabsTheme.ground,            "#FAF8F0 @1.00", "#22160C @1.00"),
            ("cardBg",       "cardFill",          TitheTabsTheme.cardFill,          "#F1F1EB @1.00", "#2E1F13 @1.00"),
            ("tabBarBg",     "tabBarFill",        TitheTabsTheme.tabBarFill,        "#FAF8F0 @0.92", "#22160C @0.92"),
            ("ink",          "ink",               TitheTabsTheme.ink,               "#1E1515 @1.00", "#F5F1EA @1.00"),
            ("inkSoft",      "inkSoft",           TitheTabsTheme.inkSoft,           "#1E1515 @0.78", "#F5F1EA @0.80"),
            ("inkFaint",     "inkFaint",          TitheTabsTheme.inkFaint,          "#1E1515 @0.68", "#F5F1EA @0.70"),
            ("inkFaintest",  "inkFaintest",       TitheTabsTheme.inkFaintest,       "#1E1515 @0.62", "#F5F1EA @0.64"),
            // handoff tab bar (Playbook 46, README 80); supersedes R10a/R10b for launch by the founder's D1 ruling, 2026-09-29
            ("tabIdle",      "tabIdle",           TitheTabsTheme.tabIdle,           "#1E1515 @0.55", "#F5F1EA @0.55"),
            ("(D1)",         "tabSelected",       TitheTabsTheme.tabSelected,       "#1E1515 @1.00", "#F5F1EA @1.00"),
            ("hairline",     "hairline",          TitheTabsTheme.hairline,          "#1E1515 @0.14", "#F5F1EA @0.00"),
            ("gridLine",     "gridLine",          TitheTabsTheme.gridLine,          "#1E1515 @0.09", "#F5F1EA @0.10"),
            ("trackBg",      "trackFill",         TitheTabsTheme.trackFill,         "#1E1515 @0.10", "#F5F1EA @0.14"),
            ("segTrack",     "segTrack",          TitheTabsTheme.segTrack,          "#1E1515 @0.06", "#F5F1EA @0.08"),
            ("selCol",       "selectionColumn",   TitheTabsTheme.selectionColumn,   "#1E1515 @0.04", "#F5F1EA @0.05"),
            ("homeBarBg",    "homeIndicatorFill", TitheTabsTheme.homeIndicatorFill, "#1E1515 @0.28", "#F5F1EA @0.36"),
            ("skelBg",       "skeletonFill",      TitheTabsTheme.skeletonFill,      "#EAE4D6 @1.00", "#F5F1EA @0.10"),
            ("skelImg mid",  "skeletonSheen",     TitheTabsTheme.skeletonSheen,     "#FAF8F0 @0.85", "#F5F1EA @0.16"),
            ("futureBg",     "futureFill",        TitheTabsTheme.futureFill,        "#FFF6D0 @1.00", "#FFF6D0 @0.14"),
            ("futureInk",    "futureInk",         TitheTabsTheme.futureInk,         "#1E1515 @1.00", "#FFF6D0 @1.00"),
            ("futureKicker", "futureKicker",      TitheTabsTheme.futureKicker,      "#1E1515 @0.50", "#FFF6D0 @0.60"),
            ("shieldBg",     "shieldFill",        TitheTabsTheme.shieldFill,        "#A8C8E6 @1.00", "#A8C8E6 @1.00"),
            ("shieldRail",   "shieldRail",        TitheTabsTheme.shieldRail,        "#6F9BC4 @1.00", "#A8C8E6 @1.00"),
            ("shieldText",   "shieldText",        TitheTabsTheme.shieldText,        "#3F6C99 @1.00", "#A8C8E6 @1.00"),
            ("shieldInk",    "shieldInk",         TitheTabsTheme.shieldInk,         "#1E1515 @1.00", "#1E1515 @1.00"),
            ("plainBg",      "plainFill",         TitheTabsTheme.plainFill,         "#1E1515 @0.10", "#F5F1EA @0.14"),
            ("plainRail",    "plainRail",         TitheTabsTheme.plainRail,         "#1E1515 @0.24", "#F5F1EA @0.30"),
        ]
    }

    /// The three tab-bar-over-photograph overrides. THEME applies these in BOTH
    /// modes (the photo, not the appearance, is what they answer to), so they are
    /// pinned as non-adaptive on purpose — if one ever starts adapting, that is a
    /// design change and this fails.
    private var photoOverridePins: [(name: String, color: Color, value: String)] {
        [
            ("tabBarFillOverPhoto", TitheTabsTheme.tabBarFillOverPhoto, "#22160C @0.86"),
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

    /// Mutation-verified: shifting `tabIdle`'s espresso alpha 0.55 -> 0.56 fails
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
        XCTAssertEqual(resolved(TitheTabsTheme.ground, .dark), "#22160C @1.00",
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
            ("tabIdle",     TitheTabsTheme.tabIdle,     "#1E1515 @0.55"),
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

    /// The glyph mapping, pinned by name and ORDER. D2 (founder ruling, 2026-09-29,
    /// register T addendum 36): "Apple symbols at light weight, with the eye for
    /// Clarity." Clarity was "waveform" under the earlier ruling.
    func testTabSymbolMappingIsTheOnePinnedByD2() {
        XCTAssertEqual(
            TitheTabsTheme.TabBar.allSymbols,
            ["house", "calendar", "eye", "person.2", "slider.horizontal.3"],
            "the tab symbol mapping changed — see D2 in the step 2 plan"
        )
        XCTAssertEqual(TitheTabsTheme.TabBar.symbolWeight, .light,
                       "D2: Apple symbols at LIGHT weight (Lucide's 1.5px stroke, nearest)")
        XCTAssertEqual(TitheTabsTheme.TabBar.symbolPointSize, 24)
    }

    /// README 80: the tab bar is 92 tall. UIKit owns the live height; the number is
    /// the handoff's, held here so a later custom bar reads one source.
    func testTabBarHeightIsTheHandoffs92() {
        XCTAssertEqual(TitheTabsTheme.TabBar.height, 92)
    }

    // MARK: - Tab label type

    /// The handoff tab label is Futura 11, tracked 0.12em, drawn in caps in the
    /// board. `UIFont(name:)` returns nil for an unbundled face, which would drop
    /// the label to the system face in the bar; this asserts the face arrives.
    func testTabLabelFontIsBundledFuturaAtEleven() throws {
        let font = try XCTUnwrap(TitheTabsTheme.TabBar.labelFont,
                                 "the tab label fell back to the system face")
        XCTAssertEqual(font.fontName, TitheTypography.Face.accent,
                       "the tab label must use the Futura face the eyebrows use")
        XCTAssertEqual(font.fontName, "FuturaCyrillicBook")
        XCTAssertEqual(font.pointSize, 11, "handoff: Futura 11")
        XCTAssertEqual(TitheTabsTheme.TabBar.labelSize, 11)
        XCTAssertEqual(TitheTabsTheme.TabBar.labelKern, 0.12 * 11, accuracy: 0.0001,
                       "handoff: 0.12em tracking at 11pt")
    }

    // MARK: - The assembled bar

    /// What `makeTabBarAppearance()` actually produces, in both modes: bar tint,
    /// top hairline (drawn at zero), idle and selected item colour (icon AND label
    /// share it), label face and tracking. handoff tab bar (Playbook 46, README 80);
    /// supersedes R10a/R10b for launch by the founder's D1 ruling, 2026-09-29.
    ///
    /// Mutation-verified: shifting `tabIdle`'s espresso alpha 0.55 -> 0.56 fails
    /// the idle icon and idle label rows here.
    func testTabBarAppearanceCarriesTheHandoffTreatment() throws {
        let appearance = TitheTabsTheme.makeTabBarAppearance()

        for (style, label, bar, hair, idle, ink) in [
            (UIUserInterfaceStyle.light, "paper",
             "#FAF8F0 @0.92", "#1E1515 @0.14", "#1E1515 @0.55", "#1E1515 @1.00"),
            (UIUserInterfaceStyle.dark, "espresso",
             "#22160C @0.92", "#F5F1EA @0.00", "#F5F1EA @0.55", "#F5F1EA @1.00"),
        ] {
            XCTAssertEqual(resolved(try XCTUnwrap(appearance.backgroundColor), style), bar,
                           "\(label): bar tint")
            XCTAssertEqual(resolved(try XCTUnwrap(appearance.shadowColor), style), hair,
                           "\(label): the top hairline")

            let item = appearance.stackedLayoutAppearance
            XCTAssertEqual(resolved(try XCTUnwrap(item.normal.iconColor), style), idle,
                           "\(label): idle icon")
            XCTAssertEqual(resolved(try XCTUnwrap(item.selected.iconColor), style), ink,
                           "\(label): selected icon")

            // D1: every label is shown. The idle label is the idle role, the
            // selected label is full ink. Neither is clear.
            let normalColor = item.normal.titleTextAttributes[.foregroundColor] as? UIColor
            let selectedColor = item.selected.titleTextAttributes[.foregroundColor] as? UIColor
            XCTAssertEqual(resolved(try XCTUnwrap(normalColor), style), idle, "\(label): idle label")
            XCTAssertEqual(resolved(try XCTUnwrap(selectedColor), style), ink, "\(label): selected label")
        }

        // Face and tracking are mode-independent.
        for (name, attributes) in [
            ("normal", appearance.stackedLayoutAppearance.normal.titleTextAttributes),
            ("selected", appearance.stackedLayoutAppearance.selected.titleTextAttributes),
        ] {
            XCTAssertEqual((attributes[.font] as? UIFont)?.fontName, "FuturaCyrillicBook",
                           "\(name) label lost the Futura face")
            XCTAssertEqual((attributes[.font] as? UIFont)?.pointSize, 11, "\(name) label size")
            let kern = attributes[.kern] as? CGFloat
            XCTAssertEqual(Double(kern ?? -1), 0.12 * 11, accuracy: 0.0001,
                           "\(name) label lost the handoff's 0.12em tracking")
        }

        // D1: no raised tile behind the selected item.
        XCTAssertNil(appearance.selectionIndicatorImage,
                     "D1: the selected tab has no tile (R10a is superseded)")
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
            XCTAssertEqual(resolved(try XCTUnwrap(item.normal.iconColor), .light), "#1E1515 @0.55",
                           "\(name) layout was left on the system's idle colour")
            XCTAssertEqual(resolved(try XCTUnwrap(item.selected.iconColor), .light), "#1E1515 @1.00",
                           "\(name) layout was left on the system's active colour")
            XCTAssertEqual(resolved(try XCTUnwrap(item.normal.iconColor), .dark), "#F5F1EA @0.55",
                           "\(name) layout lost the espresso idle colour")
            XCTAssertEqual(resolved(try XCTUnwrap(item.selected.iconColor), .dark), "#F5F1EA @1.00",
                           "\(name) layout lost the espresso selected colour")
        }
    }

    // MARK: - D1: every label shown

    /// D1 (founder ruling, 2026-09-29): "the handoff's bar replaces R10a and R10b.
    /// All five labels show; the selected one is full cream, the others dimmed,
    /// with no raised tile." Every layout carries a visible idle label: 55% ink,
    /// the same role as the idle icon, never clear.
    ///
    /// Mutation-verified: setting the idle title colour back to `.clear` (the R10b
    /// construction) fails every idle row here.
    func testEveryLabelIsShownAndOnlyTheSelectedOneIsFullInk() throws {
        let appearance = TitheTabsTheme.makeTabBarAppearance()
        for (name, item) in [
            ("stacked", appearance.stackedLayoutAppearance),
            ("inline", appearance.inlineLayoutAppearance),
            ("compactInline", appearance.compactInlineLayoutAppearance),
        ] {
            let idle = try XCTUnwrap(item.normal.titleTextAttributes[.foregroundColor] as? UIColor,
                                     "\(name): idle title has no color")
            let active = try XCTUnwrap(item.selected.titleTextAttributes[.foregroundColor] as? UIColor,
                                       "\(name): selected title lost its color")
            XCTAssertEqual(resolved(idle, .dark), "#F5F1EA @0.55",
                           "\(name): the idle label is dimmed cream, not hidden (D1)")
            XCTAssertEqual(resolved(idle, .light), "#1E1515 @0.55", "\(name): paper idle label")
            XCTAssertEqual(resolved(active, .dark), "#F5F1EA @1.00",
                           "\(name): the selected label is full cream (D1)")
            XCTAssertEqual(resolved(active, .light), "#1E1515 @1.00", "\(name): paper selected label")
        }
    }

    /// The SwiftUI half of D1: every `.tabItem` title goes through
    /// `TabBar.title(_:isSelected:)`, and it yields the title on EVERY tab. This is
    /// the half that carries the ruling on iOS 26's glass bar.
    ///
    /// Mutation-verified: restoring the R10b body (`isSelected ? title : ""`)
    /// fails the idle row here.
    func testTabTitleHelperRendersTheTitleOnEveryTab() {
        XCTAssertEqual(TitheTabsTheme.TabBar.title("Home", isSelected: true), "Home")
        XCTAssertEqual(TitheTabsTheme.TabBar.title("Home", isSelected: false), "Home",
                       "D1: an idle tab keeps its label")
    }
}
