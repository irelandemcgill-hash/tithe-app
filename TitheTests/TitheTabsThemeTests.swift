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
// Why pin all 31 roles (28 adaptive + 3 photo-override) when only a handful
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
            ("tabIdle",      "tabIdle",           TitheTabsTheme.tabIdle,           "#1E1515 @0.66", "#F5F1EA @0.68"),
            // The three R10a rows have no THEME key: they are RULING values
            // (R10a, 2026-08-12), reusing shieldInk/shieldText's pairing and
            // cardBg's espresso wash — see the R10a section in the bridge.
            ("(R10a)",       "tabActive",         TitheTabsTheme.tabActive,         "#1E1515 @1.00", "#A8C8E6 @1.00"),
            ("(R10a)",       "tabActiveTileFill", TitheTabsTheme.tabActiveTileFill, "#A8C8E6 @1.00", "#2E1F13 @1.00"),
            ("(R10a)",       "tabActiveTileStroke", TitheTabsTheme.tabActiveTileStroke, "#1E1515 @1.00", "#A8C8E6 @1.00"),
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
    /// value or an R10a ruling value: bar tint, top hairline, idle vs active
    /// item colour (`tabActive` since R10a — blue in espresso, brown in paper),
    /// label face and the comp's 0.06em kern.
    ///
    /// Mutation-verified: shifting `tabActive`'s espresso value #A8C8E6 →
    /// #A8C9E6 fails the espresso active-icon and active-label rows here.
    func testTabBarAppearanceCarriesTheCompTreatment() throws {
        let appearance = TitheTabsTheme.makeTabBarAppearance()

        for (style, label, bar, hair, idle, ink) in [
            (UIUserInterfaceStyle.light, "paper",
             "#FAF8F0 @0.92", "#1E1515 @0.14", "#1E1515 @0.66", "#1E1515 @1.00"),
            (UIUserInterfaceStyle.dark, "espresso",
             "#22160C @0.92", "#F5F1EA @0.00", "#F5F1EA @0.68", "#A8C8E6 @1.00"),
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

            // R10b: the idle label is CLEAR (icon-only idle tabs), the active
            // label reads in tabActive. See testIdleTitlesAreHiddenPerR10b for
            // the dedicated pin; this keeps the assembled-bar picture complete.
            let normalColor = item.normal.titleTextAttributes[.foregroundColor] as? UIColor
            let selectedColor = item.selected.titleTextAttributes[.foregroundColor] as? UIColor
            XCTAssertEqual(resolved(try XCTUnwrap(normalColor), style), "#000000 @0.00",
                           "\(label): idle label must be hidden (R10b)")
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
    /// Espresso is asserted too because that is the mode where R10a's
    /// `tabActive` DIFFERS from the ink it replaced — light alone would pass
    /// with either role.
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
            XCTAssertEqual(resolved(try XCTUnwrap(item.normal.iconColor), .dark), "#F5F1EA @0.68",
                           "\(name) layout lost the espresso idle colour")
            XCTAssertEqual(resolved(try XCTUnwrap(item.selected.iconColor), .dark), "#A8C8E6 @1.00",
                           "\(name) layout lost R10a's espresso active blue")
        }
    }

    // MARK: - R10b: labels on the active tab only

    /// RULING R10b (2026-08-12, option C): idle tabs are ICON-ONLY; the title
    /// renders on the active tab alone. The mechanism is a CLEAR idle title
    /// color — the title keeps its frame (icon position, tap target and the
    /// VoiceOver label stay those of a titled tab) and only the pixels go.
    /// Pinned across all three layouts so an iPad/landscape bar cannot
    /// resurrect idle titles, and in both modes because clear-in-one-mode is
    /// exactly the kind of half-ruling a dynamic color could smuggle in.
    ///
    /// Mutation-verified: setting the idle title color back to `tabIdle` (the
    /// pre-R10b construction) fails every idle row here.
    func testIdleTitlesAreHiddenAndActiveTitlesVisiblePerR10b() throws {
        let appearance = TitheTabsTheme.makeTabBarAppearance()
        for (name, item) in [
            ("stacked", appearance.stackedLayoutAppearance),
            ("inline", appearance.inlineLayoutAppearance),
            ("compactInline", appearance.compactInlineLayoutAppearance),
        ] {
            let idle = try XCTUnwrap(
                item.normal.titleTextAttributes[.foregroundColor] as? UIColor,
                "\(name): idle title has no color at all — R10b hides it with CLEAR, not by removal"
            )
            let active = try XCTUnwrap(
                item.selected.titleTextAttributes[.foregroundColor] as? UIColor,
                "\(name): active title lost its color"
            )
            for style in [UIUserInterfaceStyle.light, .dark] {
                XCTAssertEqual(resolved(idle, style), "#000000 @0.00",
                               "\(name): idle title must be invisible in both modes (R10b)")
            }
            XCTAssertEqual(resolved(active, .light), "#1E1515 @1.00",
                           "\(name): paper active title is tabActive's brown")
            XCTAssertEqual(resolved(active, .dark), "#A8C8E6 @1.00",
                           "\(name): espresso active title is tabActive's blue")

            // The hidden title still carries the brand face at the comp size —
            // that is what keeps the idle item's LAYOUT identical to a titled
            // tab's, which is the reason clear was chosen over removal.
            XCTAssertEqual((item.normal.titleTextAttributes[.font] as? UIFont)?.pointSize, 12,
                           "\(name): the clear idle title lost its metrics — idle layout will shift")
        }
    }

    /// The SwiftUI half of R10b: every `.tabItem` title goes through
    /// `TabBar.title(_:isSelected:)`, and it must yield the title on the
    /// active tab and NOTHING on an idle one. This is the half that carries
    /// the ruling on iOS 26, where the glass bar ignores the appearance's
    /// clear idle-title color (see the iOS 26 register in the bridge).
    ///
    /// Mutation-verified: making the helper return the title regardless of
    /// selection fails the idle row here.
    func testTabTitleHelperRendersTheTitleOnTheActiveTabOnly() {
        XCTAssertEqual(TitheTabsTheme.TabBar.title("Home", isSelected: true), "Home",
                       "the ACTIVE tab keeps its title (option C, R10b)")
        XCTAssertEqual(TitheTabsTheme.TabBar.title("Home", isSelected: false), "",
                       "an idle tab is icon-only (R10b) — its title must be EMPTY, not merely styled")
    }

    /// The bridge's doc says the espresso tile fill is `cardFill`'s espresso
    /// construction "EXACTLY" — this is what makes that word true in the
    /// suite rather than only in prose (review M1). If the founder ever moves
    /// one, this fails and forces the decision the R10a note promises: does
    /// the tile follow the cards, or diverge deliberately?
    func testTileFillEspressoIsExactlyCardFillEspresso() {
        XCTAssertEqual(
            resolved(TitheTabsTheme.tabActiveTileFill, .dark),
            resolved(TitheTabsTheme.cardFill, .dark),
            "R10a defines the espresso tile fill AS cardFill's espresso wash — they diverged"
        )
    }

    // MARK: - The R10a tile (selection indicator)

    /// Reads ONE pixel of `image` after flattening it over `background` — the
    /// same composite-before-measuring method the bridge's contrast figures use
    /// (TitheTabsTheme.swift, CONTRAST FIGURES note). `point` is in points,
    /// top-left origin.
    private func flattenedPixel(
        of image: UIImage, over background: UIColor, at point: CGPoint
    ) throws -> (r: Int, g: Int, b: Int) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = image.scale
        format.opaque = true
        let flattened = UIGraphicsImageRenderer(size: image.size, format: format).image { ctx in
            background.setFill()
            ctx.fill(CGRect(origin: .zero, size: image.size))
            image.draw(at: .zero)
        }
        let cg = try XCTUnwrap(flattened.cgImage)
        var pixel = [UInt8](repeating: 0, count: 4)
        let context = try XCTUnwrap(CGContext(
            data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        let px = Int(point.x * image.scale)
        let py = Int(point.y * image.scale)
        context.draw(cg, in: CGRect(
            x: -px, y: -(cg.height - 1 - py), width: cg.width, height: cg.height
        ))
        return (Int(pixel[0]), Int(pixel[1]), Int(pixel[2]))
    }

    /// The appearance actually CARRIES the tile, as a trait-adaptive image at
    /// the declared geometry, in original rendering mode (template mode would
    /// let `selectionIndicatorTintColor` flatten the two-colour construction).
    func testAppearanceCarriesTheTraitAdaptiveTile() throws {
        let appearance = TitheTabsTheme.makeTabBarAppearance()
        let image = try XCTUnwrap(appearance.selectionIndicatorImage,
                                  "R10a's tile is missing from the appearance")
        XCTAssertEqual(image.renderingMode, .alwaysOriginal,
                       "a template tile would be re-tinted to a single colour by UIKit")
        XCTAssertEqual(image.size, CGSize(width: 64, height: 34),
                       "tile raster size drifted from TabBar.tileSize")

        let asset = try XCTUnwrap(image.imageAsset,
                                  "no image asset — the tile cannot adapt between modes")
        let light = asset.image(with: tileTraits(.light))
        let dark = asset.image(with: tileTraits(.dark))
        XCTAssertNotEqual(light.pngData(), dark.pngData(),
                          "the two mode variants render identically — registration failed")
        XCTAssertEqual(light.scale, 3,
                       "variant lost its raster scale — resolve traits must include displayScale")
        XCTAssertEqual(dark.scale, 3,
                       "dark variant lost its raster scale (review M2 — only light was pinned before)")

        // Review M2: the 2× variants must be REGISTERED in their own right —
        // 2× iPhones still ship, and a 2× device handed only 3× rasters gets
        // whatever nearest-match resolution decides. Deleting the 2 from
        // `makeSelectionIndicatorImage`'s scales loop must die here.
        for style in [UIUserInterfaceStyle.light, .dark] {
            let variant = asset.image(with: tileTraits(style, scale: 2))
            XCTAssertEqual(variant.scale, 2,
                           "\(style == .light ? "light" : "dark") 2× tile variant is not registered")
            XCTAssertEqual(variant.size, CGSize(width: 64, height: 34),
                           "\(style == .light ? "light" : "dark") 2× tile variant drifted from TabBar.tileSize")
        }
    }

    /// Trait collections for resolving tile variants. `displayScale` is NOT
    /// optional here: `UIImageAsset` normalizes a variant resolved through a
    /// scale-free trait collection to scale 1, turning the 64×34pt tile into a
    /// 192×102pt one (this suite caught exactly that in review).
    private func tileTraits(_ style: UIUserInterfaceStyle, scale: CGFloat = 3) -> UITraitCollection {
        UITraitCollection(traitsFrom: [
            UITraitCollection(userInterfaceStyle: style),
            UITraitCollection(displayScale: scale),
        ])
    }

    /// The tile's pixels, sampled through the appearance object itself and
    /// flattened over the bar composite each mode's tile actually sits on
    /// (paper bar → #FAF8F0 exactly; espresso bar → #1E1514). Center pixel is
    /// the FILL, top-center edge pixel is the 1.5pt STROKE band.
    ///
    /// R10a expectations: paper = #A8C8E6 fill / #1E1515 stroke; espresso =
    /// 7% bone wash compositing to ≈#2D2423 on the bar / #A8C8E6 stroke.
    ///
    /// Opaque samples (both strokes, the paper fill) assert EXACTLY — a
    /// one-unit role mutation must die here, and an opaque pixel drawn then
    /// flattened has nothing to round. Only the espresso FILL gets ±1 per
    /// channel, because its 7% alpha goes through CoreGraphics' 8-bit blend
    /// twice (tile raster, then the flatten) and the rounding is the blend's,
    /// not the role's.
    ///
    /// Mutation-verified: shifting `tabActiveTileFill`'s espresso alpha
    /// 0.07 → 0.08 fails the espresso fill row; shifting
    /// `tabActiveTileStroke`'s paper value #1E1515 → #1E1516 fails the paper
    /// stroke row (that mutant is what forced the exact/±1 split — under a
    /// blanket ±1 it survived this test and only the role pin caught it).
    func testTileFillAndStrokeCarryTheRulingInBothModes() throws {
        let appearance = TitheTabsTheme.makeTabBarAppearance()
        let asset = try XCTUnwrap(appearance.selectionIndicatorImage?.imageAsset)

        let center = CGPoint(x: 32, y: 17)
        let strokeBand = CGPoint(x: 32, y: 0.5)

        for (style, label, bar, fill, stroke, fillTolerance) in [
            (UIUserInterfaceStyle.light, "paper",
             (r: 0xFA, g: 0xF8, b: 0xF0), (r: 0xA8, g: 0xC8, b: 0xE6), (r: 0x1E, g: 0x15, b: 0x15),
             0.0),
            (UIUserInterfaceStyle.dark, "espresso",
             (r: 0x22, g: 0x16, b: 0x0C), (r: 0x2E, g: 0x1F, b: 0x13), (r: 0xA8, g: 0xC8, b: 0xE6),   // handoff ground and solid surface tile, 2026-09-27
             1.0),
        ] {
            let tile = asset.image(with: tileTraits(style))
            let barColor = UIColor(red: CGFloat(bar.r) / 255, green: CGFloat(bar.g) / 255,
                                   blue: CGFloat(bar.b) / 255, alpha: 1)

            let sampledFill = try flattenedPixel(of: tile, over: barColor, at: center)
            let sampledStroke = try flattenedPixel(of: tile, over: barColor, at: strokeBand)

            for (channel, got, want, tolerance) in [
                ("fill.r", sampledFill.r, fill.r, fillTolerance),
                ("fill.g", sampledFill.g, fill.g, fillTolerance),
                ("fill.b", sampledFill.b, fill.b, fillTolerance),
                ("stroke.r", sampledStroke.r, stroke.r, 0.0),
                ("stroke.g", sampledStroke.g, stroke.g, 0.0),
                ("stroke.b", sampledStroke.b, stroke.b, 0.0),
            ] {
                XCTAssertEqual(Double(got), Double(want), accuracy: tolerance,
                               "\(label) tile \(channel) drifted from R10a")
            }
        }
    }
}
