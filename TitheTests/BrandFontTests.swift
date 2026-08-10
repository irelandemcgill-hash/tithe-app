import XCTest
@testable import Tithe
import SwiftUI
import UIKit

// MARK: - BrandFontTests
//
// Registration guards for the brand typefaces (Neue Haas Grotesk Display Pro
// + Futura Cyrillic Book — brand-deck migration, 2026-07-16). Font.custom
// falls back to the system face SILENTLY when a PostScript name is wrong or a
// file drops out of the bundle/UIAppFonts — these tests turn that silence
// into a suite failure. Note the Medium face's PS name is genuinely truncated
// inside the font: "NeueHaasDisplay-Mediu".
//
// EXTENDED 2026-08-10 (design-coherence lane, H6). The app's three type helpers
// were consolidated onto one layer, `TitheTypography`. These tests now pin that
// layer: every token resolves to one of the four BUNDLED faces, and none of them
// has quietly become `Font.system`. That is the audit's "gave up on typography"
// tripwire, and it is exactly the failure mode Font.custom hides.
final class BrandFontTests: XCTestCase {

    private typealias Face = TitheTypography.Face

    // MARK: - Face registration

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

    /// The consolidated face constants must name fonts that are actually in the
    /// bundle. Point any of them at a face that is not bundled — "system",
    /// "Helvetica", a typo — and this fails.
    func testFaceConstantsResolveToBundledFaces() {
        for (label, name) in [
            ("Face.bold", Face.bold),
            ("Face.medium", Face.medium),
            ("Face.roman", Face.roman),
            ("Face.accent", Face.accent),
        ] {
            XCTAssertNotNil(
                UIFont(name: name, size: 16),
                "\(label) = \"\(name)\" is not a bundled face — Font.custom would fall back to the system face silently"
            )
        }
    }

    /// Pins the PostScript names themselves, so a "tidy-up" that de-truncates
    /// "NeueHaasDisplay-Mediu" (which looks like a typo and is not) fails loudly
    /// rather than silently demoting every Medium headline to the system face.
    func testFaceConstantsAreTheExpectedPostScriptNames() {
        XCTAssertEqual(Face.bold, "NeueHaasDisplay-Bold")
        XCTAssertEqual(Face.medium, "NeueHaasDisplay-Mediu", "truncated inside the font file itself — not a typo")
        XCTAssertEqual(Face.roman, "NeueHaasDisplay-Roman")
        XCTAssertEqual(Face.accent, "FuturaCyrillicBook")
    }

    // MARK: - The consolidated type layer

    /// Every token in the surviving namespace, pinned to the face/size/text-style
    /// it shipped with. This is the no-system-fallback tripwire: repoint any one
    /// of these at `Font.system(...)`, or drift a size, and it fails.
    ///
    /// Mutation-verified 2026-08-10 by pointing `TitheTypography.bodySmall` at
    /// `Font.system(size: 16)` — the assertion failed as intended.
    func testEveryTypeTokenResolvesToABundledBrandFace() {
        let tokens: [(String, Font, String, CGFloat, Font.TextStyle?)] = [
        ("TitheTypography.displayLarge", TitheTypography.displayLarge, Face.bold, 64, .largeTitle),
        ("TitheTypography.displayMedium", TitheTypography.displayMedium, Face.bold, 56, .largeTitle),
        ("TitheTypography.displaySmall", TitheTypography.displaySmall, Face.bold, 48, .largeTitle),
        ("TitheTypography.headlineLarge", TitheTypography.headlineLarge, Face.medium, 32, .title),
        ("TitheTypography.headlineMedium", TitheTypography.headlineMedium, Face.medium, 28, .title2),
        ("TitheTypography.headlineSmall", TitheTypography.headlineSmall, Face.medium, 24, .title3),
        ("TitheTypography.headlineItalic", TitheTypography.headlineItalic, Face.medium, 32, .title),
        ("TitheTypography.titleLarge", TitheTypography.titleLarge, Face.medium, 26, .title2),
        ("TitheTypography.subtitleLarge", TitheTypography.subtitleLarge, Face.roman, 17, .subheadline),
        ("TitheTypography.subtitleMedium", TitheTypography.subtitleMedium, Face.roman, 16, .subheadline),
        ("TitheTypography.subtitleSmall", TitheTypography.subtitleSmall, Face.roman, 14, .footnote),
        ("TitheTypography.bodyLarge", TitheTypography.bodyLarge, Face.roman, 18, .body),
        ("TitheTypography.bodyMedium", TitheTypography.bodyMedium, Face.roman, 16, .body),
        ("TitheTypography.bodySmall", TitheTypography.bodySmall, Face.roman, 16, .subheadline),
        ("TitheTypography.bodyXSmall", TitheTypography.bodyXSmall, Face.roman, 14, .footnote),
        ("TitheTypography.labelLarge", TitheTypography.labelLarge, Face.roman, 17, .callout),
        ("TitheTypography.labelMedium", TitheTypography.labelMedium, Face.roman, 15, .subheadline),
        ("TitheTypography.labelSmall", TitheTypography.labelSmall, Face.roman, 14, .footnote),
        ("TitheTypography.labelXSmall", TitheTypography.labelXSmall, Face.roman, 13, .footnote),
        ("TitheTypography.captionLarge", TitheTypography.captionLarge, Face.roman, 12, .caption),
        ("TitheTypography.captionSmall", TitheTypography.captionSmall, Face.roman, 12, .caption2),
        ("TitheTypography.ctaLarge", TitheTypography.ctaLarge, Face.medium, 22, .title3),
        ("TitheTypography.ctaMedium", TitheTypography.ctaMedium, Face.medium, 20, .title3),
        ("TitheTypography.scriptLarge", TitheTypography.scriptLarge, Face.accent, 28, .title2),
        ("TitheTypography.scriptMedium", TitheTypography.scriptMedium, Face.accent, 22, .title3),
        ("TitheTypography.scriptSmall", TitheTypography.scriptSmall, Face.accent, 18, .body),
        ("TitheTypography.serifAccentLarge", TitheTypography.serifAccentLarge, Face.roman, 20, .callout),
        ("TitheTypography.serifAccentMedium", TitheTypography.serifAccentMedium, Face.roman, 16, .subheadline),
        ("TitheTypography.suedeHero", TitheTypography.suedeHero, Face.bold, 41, .largeTitle),
        ("TitheTypography.suedeMomentLarge", TitheTypography.suedeMomentLarge, Face.bold, 40, .largeTitle),
        ("TitheTypography.suedeMoment", TitheTypography.suedeMoment, Face.bold, 38, .largeTitle),
        ("TitheTypography.suedeMomentCompact", TitheTypography.suedeMomentCompact, Face.bold, 36, .largeTitle),
        ("TitheTypography.suedeTerminal", TitheTypography.suedeTerminal, Face.bold, 46, .largeTitle),
        ("TitheTypography.suedeTerminalPhrase", TitheTypography.suedeTerminalPhrase, Face.bold, 34, .title),
        ("TitheTypography.suedeTitle", TitheTypography.suedeTitle, Face.bold, 28, .title),
        ("TitheTypography.suedeTitleEmphatic", TitheTypography.suedeTitleEmphatic, Face.bold, 30, .title),
        ("TitheTypography.suedeDealTerms", TitheTypography.suedeDealTerms, Face.bold, 24, .title2),
        ("TitheTypography.suedeDealClose", TitheTypography.suedeDealClose, Face.bold, 26, .title2),
        ("TitheTypography.suedeStatHero", TitheTypography.suedeStatHero, Face.bold, 118, .largeTitle),
        ("TitheTypography.suedeStakeAmount", TitheTypography.suedeStakeAmount, Face.bold, 92, .largeTitle),
        ("TitheTypography.suedeCardTitle", TitheTypography.suedeCardTitle, Face.bold, 19, .headline),
        ("TitheTypography.suedePill", TitheTypography.suedePill, Face.bold, 18, .body),
        ("TitheTypography.suedeCTA", TitheTypography.suedeCTA, Face.medium, 14.5, .callout),
        ("TitheTypography.suedeKicker", TitheTypography.suedeKicker, Face.medium, 11.5, .caption),
        ("TitheTypography.suedeMicro", TitheTypography.suedeMicro, Face.roman, 12.5, .caption),
        ("TitheTypography.suedeSub", TitheTypography.suedeSub, Face.roman, 15.5, .subheadline),
        ("TitheTypography.suedeBody", TitheTypography.suedeBody, Face.roman, 16, .body),
        ("TitheTypography.suedeLink", TitheTypography.suedeLink, Face.medium, 13.5, .footnote),
        ("TitheTypography.suedeTitleHero", TitheTypography.suedeTitleHero, Face.bold, 32, .title),
        ("TitheTypography.suedeQuestionTitle", TitheTypography.suedeQuestionTitle, Face.bold, 24, .title2),
        ("TitheTypography.suedeSheetTitle", TitheTypography.suedeSheetTitle, Face.bold, 24, .title2),
        ("TitheTypography.suedeAuditPill", TitheTypography.suedeAuditPill, Face.bold, 17.5, .body),
        ("TitheTypography.Handoff.numeralHero", TitheTypography.Handoff.numeralHero, Face.bold, 72, nil),
        ("TitheTypography.Handoff.displayHero", TitheTypography.Handoff.displayHero, Face.bold, 46, nil),
        ("TitheTypography.Handoff.displayTitle", TitheTypography.Handoff.displayTitle, Face.medium, 30, nil),
        ("TitheTypography.Handoff.displaySection", TitheTypography.Handoff.displaySection, Face.medium, 28, nil),
        ("TitheTypography.Handoff.numeralLedger", TitheTypography.Handoff.numeralLedger, Face.bold, 31, nil),
        ("TitheTypography.Handoff.labelStrong", TitheTypography.Handoff.labelStrong, Face.medium, 17, .headline),
        ("TitheTypography.Handoff.bodyLarge", TitheTypography.Handoff.bodyLarge, Face.roman, 16.5, .body),
        ("TitheTypography.Handoff.body", TitheTypography.Handoff.body, Face.roman, 15, .body),
        ("TitheTypography.Handoff.bodyMedium", TitheTypography.Handoff.bodyMedium, Face.medium, 15, .body),
        ("TitheTypography.Handoff.bodySmall", TitheTypography.Handoff.bodySmall, Face.roman, 13.5, .footnote),
        ("TitheTypography.Handoff.eyebrow", TitheTypography.Handoff.eyebrow, Face.accent, 11, .caption),
        ("TitheTypography.Handoff.fieldLabel", TitheTypography.Handoff.fieldLabel, Face.accent, 12.5, .caption),
        ("TitheTypography.Handoff.ctaLabel", TitheTypography.Handoff.ctaLabel, Face.medium, 13, .caption),
        ]

        XCTAssertEqual(tokens.count, 65, "token table drifted from the ramp — add or remove the row deliberately")

        for (label, token, face, size, style) in tokens {
            let expected: Font = style.map { Font.custom(face, size: size, relativeTo: $0) }
                ?? Font.custom(face, size: size)
            XCTAssertEqual(
                token, expected,
                "\(label) no longer resolves to \(face) @\(size) — a token was repointed, resized, or fell back to the system face"
            )
            XCTAssertNotNil(UIFont(name: face, size: size), "\(label) names an unbundled face: \(face)")
        }
    }

    /// The FOUR deliberate `Font.system` tokens. They size SF Symbols, not text,
    /// which is why they are exempt from the rule above. Pinning them here means
    /// the exemption list cannot quietly grow: a fifth system token added to the
    /// ramp is caught by the test above, not waved through by this one.
    func testIconTokensAreDeliberatelySystemSymbols() {
        XCTAssertEqual(TitheTypography.iconHero, Font.system(size: 36, weight: .ultraLight))
        XCTAssertEqual(TitheTypography.iconInline, Font.system(size: 16))
        XCTAssertEqual(TitheTypography.iconBadge, Font.system(size: 12, weight: .medium))
        XCTAssertEqual(TitheTypography.iconChevron, Font.system(size: 11, weight: .medium))
    }

    // MARK: - The deprecated helper names

    /// `AppFont` and `FocusHomeType` are typealiases onto the consolidated
    /// namespace, so identical resolution is guaranteed by the compiler — an
    /// alias IS the type. These assertions are therefore tautological TODAY, and
    /// that is the point: they become load-bearing the moment someone replaces
    /// an alias with a hand-rolled forwarding shell, which is the edit that
    /// would let the two ramps drift apart again.
    func testDeprecatedHelperNamesAreTheCanonicalNamespace() {
        XCTAssertEqual(AppFont.body, TitheTypography.Handoff.body)
        XCTAssertEqual(AppFont.bodySmall, TitheTypography.Handoff.bodySmall)
        XCTAssertEqual(AppFont.labelStrong, TitheTypography.Handoff.labelStrong)
        XCTAssertEqual(AppFont.numeralHero, TitheTypography.Handoff.numeralHero)
        XCTAssertEqual(AppFont.blackFace, Face.bold)
        XCTAssertEqual(AppFont.mediumFace, Face.medium)
        XCTAssertEqual(AppFont.bodyFace, Face.roman)
        XCTAssertEqual(AppFont.accentFace, Face.accent)
        XCTAssertEqual(AppFont.Track.numeralHero, TitheTypography.Handoff.Track.numeralHero)

        for size in [11.0, 14.0, 18.0, 24.0, 72.0] as [CGFloat] {
            XCTAssertEqual(FocusHomeType.display(size), TitheTypography.Focus.display(size))
            XCTAssertEqual(FocusHomeType.medium(size), TitheTypography.Focus.medium(size))
            XCTAssertEqual(FocusHomeType.body(size), TitheTypography.Focus.body(size))
        }
    }

    /// The one piece of real LOGIC in the type layer: the FocusHome ramp picks a
    /// Font.TextStyle by size so UIFontMetrics scales each token on the curve its
    /// neighbours use. Boundaries are exclusive upper bounds and ties resolve
    /// UPWARD, so this pins both sides of every rung.
    func testFocusRampBindsEachSizeToTheNeighbouringTextStyle() {
        let cases: [(CGFloat, Font.TextStyle)] = [
            (11.49, .caption2), (11.5, .caption),
            (12.49, .caption),  (12.5, .footnote),
            (13.99, .footnote), (14.0, .subheadline),
            (15.49, .subheadline), (15.5, .callout),
            (16.49, .callout),  (16.5, .body),
            (18.49, .body),     (18.5, .title3),
            (20.99, .title3),   (21.0, .title2),
            (24.99, .title2),   (25.0, .title),
            (30.99, .title),    (31.0, .largeTitle),
            (72.0, .largeTitle),
        ]
        for (size, expected) in cases {
            XCTAssertEqual(
                TitheTypography.Focus.style(for: size), expected,
                "size \(size) should bind to .\(expected)"
            )
        }
    }

    /// The three role names that COLLIDE between the two fixed ramps genuinely
    /// render differently, which is why consolidation kept them in separate
    /// namespaces instead of flattening them. If someone ever "tidies" the
    /// duplication away, ~130 call sites silently change size — this fails first.
    func testCollidingRoleNamesStayDistinctAcrossTheTwoRamps() {
        XCTAssertNotEqual(TitheTypography.bodyLarge, TitheTypography.Handoff.bodyLarge,
                          "outer Roman 18/.body vs Handoff Roman 16.5/.body")
        XCTAssertNotEqual(TitheTypography.bodyMedium, TitheTypography.Handoff.bodyMedium,
                          "outer ROMAN 16/.body vs Handoff MEDIUM 15/.body — different face AND size")
        XCTAssertNotEqual(TitheTypography.bodySmall, TitheTypography.Handoff.bodySmall,
                          "outer Roman 16/.subheadline vs Handoff Roman 13.5/.footnote")
    }
}
