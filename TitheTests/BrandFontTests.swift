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
    /// The characterization table: every token pinned to the face/size/text-style
    /// it shipped with. Names match `TitheTypography.allTextTokens` exactly, and
    /// `testCharacterizationTableCoversExactlyTheRegistry` enforces that.
    static let characterizationTable: [(name: String, font: Font, face: String, size: CGFloat, style: Font.TextStyle?)] = [
        (name: "displayLarge", font: TitheTypography.displayLarge, face: Face.bold, size: 64, style: .largeTitle),
        (name: "displayMedium", font: TitheTypography.displayMedium, face: Face.bold, size: 56, style: .largeTitle),
        (name: "displaySmall", font: TitheTypography.displaySmall, face: Face.bold, size: 48, style: .largeTitle),
        (name: "headlineLarge", font: TitheTypography.headlineLarge, face: Face.medium, size: 32, style: .title),
        (name: "headlineMedium", font: TitheTypography.headlineMedium, face: Face.medium, size: 28, style: .title2),
        (name: "headlineSmall", font: TitheTypography.headlineSmall, face: Face.medium, size: 24, style: .title3),
        (name: "headlineItalic", font: TitheTypography.headlineItalic, face: Face.medium, size: 32, style: .title),
        (name: "titleLarge", font: TitheTypography.titleLarge, face: Face.medium, size: 26, style: .title2),
        (name: "subtitleLarge", font: TitheTypography.subtitleLarge, face: Face.roman, size: 17, style: .subheadline),
        (name: "subtitleMedium", font: TitheTypography.subtitleMedium, face: Face.roman, size: 16, style: .subheadline),
        (name: "subtitleSmall", font: TitheTypography.subtitleSmall, face: Face.roman, size: 14, style: .footnote),
        (name: "bodyLarge", font: TitheTypography.bodyLarge, face: Face.roman, size: 18, style: .body),
        // UPDATED 2026-09-02 (02-TOKENS §3): was Face.roman/16/.body (size
        // only). See the dated doc comment at TitheTypography.bodyMedium.
        (name: "bodyMedium", font: TitheTypography.bodyMedium, face: Face.roman, size: 17, style: .body),
        (name: "bodySmall", font: TitheTypography.bodySmall, face: Face.roman, size: 16, style: .subheadline),
        (name: "bodyXSmall", font: TitheTypography.bodyXSmall, face: Face.roman, size: 14, style: .footnote),
        // UPDATED 2026-09-02 (02-TOKENS §3, redesign token-conflict resolution
        // policy — table wins): was Face.roman/17/.callout. See the dated doc
        // comment at TitheTypography.labelLarge for the blast-radius note.
        (name: "labelLarge", font: TitheTypography.labelLarge, face: Face.medium, size: 19, style: .callout),
        // UPDATED 2026-09-02 (02-TOKENS §3): was Face.roman/15/.subheadline.
        // See the dated doc comment at TitheTypography.labelMedium.
        (name: "labelMedium", font: TitheTypography.labelMedium, face: Face.medium, size: 18, style: .subheadline),
        (name: "labelSmall", font: TitheTypography.labelSmall, face: Face.roman, size: 14, style: .footnote),
        (name: "labelXSmall", font: TitheTypography.labelXSmall, face: Face.roman, size: 13, style: .footnote),
        (name: "captionLarge", font: TitheTypography.captionLarge, face: Face.roman, size: 12, style: .caption),
        (name: "captionSmall", font: TitheTypography.captionSmall, face: Face.roman, size: 12, style: .caption2),
        (name: "ctaLarge", font: TitheTypography.ctaLarge, face: Face.medium, size: 22, style: .title3),
        (name: "ctaMedium", font: TitheTypography.ctaMedium, face: Face.medium, size: 20, style: .title3),
        (name: "scriptLarge", font: TitheTypography.scriptLarge, face: Face.accent, size: 28, style: .title2),
        (name: "scriptMedium", font: TitheTypography.scriptMedium, face: Face.accent, size: 22, style: .title3),
        (name: "scriptSmall", font: TitheTypography.scriptSmall, face: Face.accent, size: 18, style: .body),
        (name: "serifAccentLarge", font: TitheTypography.serifAccentLarge, face: Face.roman, size: 20, style: .callout),
        (name: "serifAccentMedium", font: TitheTypography.serifAccentMedium, face: Face.roman, size: 16, style: .subheadline),
        (name: "suedeHero", font: TitheTypography.suedeHero, face: Face.bold, size: 41, style: .largeTitle),
        (name: "suedeMomentLarge", font: TitheTypography.suedeMomentLarge, face: Face.bold, size: 40, style: .largeTitle),
        (name: "suedeMoment", font: TitheTypography.suedeMoment, face: Face.bold, size: 38, style: .largeTitle),
        (name: "suedeMomentCompact", font: TitheTypography.suedeMomentCompact, face: Face.bold, size: 36, style: .largeTitle),
        (name: "suedeTerminal", font: TitheTypography.suedeTerminal, face: Face.bold, size: 46, style: .largeTitle),
        (name: "suedeTerminalPhrase", font: TitheTypography.suedeTerminalPhrase, face: Face.bold, size: 34, style: .title),
        (name: "suedeTitle", font: TitheTypography.suedeTitle, face: Face.bold, size: 28, style: .title),
        (name: "suedeTitleEmphatic", font: TitheTypography.suedeTitleEmphatic, face: Face.bold, size: 30, style: .title),
        (name: "suedeDealTerms", font: TitheTypography.suedeDealTerms, face: Face.bold, size: 24, style: .title2),
        (name: "suedeDealClose", font: TitheTypography.suedeDealClose, face: Face.bold, size: 26, style: .title2),
        (name: "suedeStatHero", font: TitheTypography.suedeStatHero, face: Face.bold, size: 118, style: .largeTitle),
        (name: "suedeStakeAmount", font: TitheTypography.suedeStakeAmount, face: Face.bold, size: 92, style: .largeTitle),
        (name: "suedeCardTitle", font: TitheTypography.suedeCardTitle, face: Face.bold, size: 19, style: .headline),
        (name: "suedePill", font: TitheTypography.suedePill, face: Face.bold, size: 18, style: .body),
        (name: "suedeCTA", font: TitheTypography.suedeCTA, face: Face.medium, size: 14.5, style: .callout),
        (name: "suedeKicker", font: TitheTypography.suedeKicker, face: Face.medium, size: 11.5, style: .caption),
        (name: "suedeMicro", font: TitheTypography.suedeMicro, face: Face.roman, size: 12.5, style: .caption),
        (name: "suedeSub", font: TitheTypography.suedeSub, face: Face.roman, size: 15.5, style: .subheadline),
        (name: "suedeBody", font: TitheTypography.suedeBody, face: Face.roman, size: 16, style: .body),
        (name: "suedeLink", font: TitheTypography.suedeLink, face: Face.medium, size: 13.5, style: .footnote),
        (name: "suedeTitleHero", font: TitheTypography.suedeTitleHero, face: Face.bold, size: 32, style: .title),
        (name: "suedeQuestionTitle", font: TitheTypography.suedeQuestionTitle, face: Face.bold, size: 24, style: .title2),
        (name: "suedeSheetTitle", font: TitheTypography.suedeSheetTitle, face: Face.bold, size: 24, style: .title2),
        (name: "suedeAuditPill", font: TitheTypography.suedeAuditPill, face: Face.bold, size: 17.5, style: .body),
        (name: "tabLabel", font: TitheTypography.tabLabel, face: Face.medium, size: 12, style: .caption),
        // Flow-board comp ramp (2026-08-12 flow lanes — permissions first).
        (name: "flowHeadline", font: TitheTypography.flowHeadline, face: Face.bold, size: 34, style: .title),
        (name: "flowBody", font: TitheTypography.flowBody, face: Face.accent, size: 17, style: .body),
        (name: "flowFootnote", font: TitheTypography.flowFootnote, face: Face.accent, size: 14, style: .footnote),
        (name: "flowDenied", font: TitheTypography.flowDenied, face: Face.accent, size: 14.5, style: .footnote),
        (name: "flowSecondary", font: TitheTypography.flowSecondary, face: Face.accent, size: 16, style: .callout),
        (name: "flowStateLabel", font: TitheTypography.flowStateLabel, face: Face.medium, size: 12, style: .caption),
        (name: "flowMockDate", font: TitheTypography.flowMockDate, face: Face.roman, size: 13, style: .caption),
        (name: "flowMockTime", font: TitheTypography.flowMockTime, face: Face.medium, size: 52, style: .largeTitle),
        (name: "flowMockTitle", font: TitheTypography.flowMockTitle, face: Face.medium, size: 12.5, style: .caption),
        (name: "flowMockBody", font: TitheTypography.flowMockBody, face: Face.roman, size: 12, style: .caption),
        (name: "flowMockMeta", font: TitheTypography.flowMockMeta, face: Face.roman, size: 11, style: .caption2),
        (name: "Handoff.numeralHero", font: TitheTypography.Handoff.numeralHero, face: Face.bold, size: 72, style: nil),
        (name: "Handoff.displayHero", font: TitheTypography.Handoff.displayHero, face: Face.bold, size: 46, style: nil),
        (name: "Handoff.displayTitle", font: TitheTypography.Handoff.displayTitle, face: Face.medium, size: 30, style: nil),
        (name: "Handoff.displaySection", font: TitheTypography.Handoff.displaySection, face: Face.medium, size: 28, style: nil),
        (name: "Handoff.numeralLedger", font: TitheTypography.Handoff.numeralLedger, face: Face.bold, size: 31, style: nil),
        (name: "Handoff.labelStrong", font: TitheTypography.Handoff.labelStrong, face: Face.medium, size: 17, style: .headline),
        (name: "Handoff.bodyLarge", font: TitheTypography.Handoff.bodyLarge, face: Face.roman, size: 16.5, style: .body),
        (name: "Handoff.body", font: TitheTypography.Handoff.body, face: Face.roman, size: 15, style: .body),
        (name: "Handoff.bodyMedium", font: TitheTypography.Handoff.bodyMedium, face: Face.medium, size: 15, style: .body),
        (name: "Handoff.bodySmall", font: TitheTypography.Handoff.bodySmall, face: Face.roman, size: 13.5, style: .footnote),
        (name: "Handoff.eyebrow", font: TitheTypography.Handoff.eyebrow, face: Face.accent, size: 11, style: .caption),
        (name: "Handoff.fieldLabel", font: TitheTypography.Handoff.fieldLabel, face: Face.accent, size: 12.5, style: .caption),
        (name: "Handoff.ctaLabel", font: TitheTypography.Handoff.ctaLabel, face: Face.medium, size: 13, style: .caption),
        (name: "Handoff.thresholdAction", font: TitheTypography.Handoff.thresholdAction, face: Face.accent, size: 19, style: .body),
        (name: "Handoff.thresholdMinor", font: TitheTypography.Handoff.thresholdMinor, face: Face.accent, size: 17, style: .callout),
        // Redesign type scale (Sept 2026) — 02-TOKENS §3.
        (name: "amountFigure", font: TitheTypography.amountFigure, face: Face.bold, size: 88, style: .largeTitle),
        (name: "clockFigure", font: TitheTypography.clockFigure, face: Face.bold, size: 76, style: .largeTitle),
        (name: "heroFigure", font: TitheTypography.heroFigure, face: Face.bold, size: 68, style: .largeTitle),
        (name: "displayHeadline", font: TitheTypography.displayHeadline, face: Face.bold, size: 44, style: .title),
        (name: "statementHeadline", font: TitheTypography.statementHeadline, face: Face.bold, size: 38, style: .title),
        (name: "headlineBold", font: TitheTypography.headlineBold, face: Face.bold, size: 34, style: .title),
        (name: "blockTitle", font: TitheTypography.blockTitle, face: Face.bold, size: 22, style: .title3),
        (name: "subLarge", font: TitheTypography.subLarge, face: Face.roman, size: 19, style: .body),
        // Step 2, Task 12 (2026-09-29): Medium 17, the handoff's "Pill label: 17px Medium".
        (name: "ctaLabel", font: TitheTypography.ctaLabel, face: Face.medium, size: 17, style: .body),
        (name: "microLabel", font: TitheTypography.microLabel, face: Face.accent, size: 11, style: .caption),
        (name: "microValue", font: TitheTypography.microValue, face: Face.accent, size: 12, style: .caption),
        (name: "priceFigure", font: TitheTypography.priceFigure, face: Face.bold, size: 26, style: .title),
        (name: "cellFigure", font: TitheTypography.cellFigure, face: Face.medium, size: 24, style: .title2),
        (name: "stepBody", font: TitheTypography.stepBody, face: Face.medium, size: 20, style: .title3),
        // Home Act I/II (Sept 2026, Task 6) — read off `Tithe Commit Flow.dc.html`'s
        // `home` screen state, not 02-TOKENS §3's table (see the doc comments there).
        (name: "homeCommitHero", font: TitheTypography.homeCommitHero, face: Face.bold, size: 42, style: .title),
        (name: "recordFigure", font: TitheTypography.recordFigure, face: Face.bold, size: 54, style: .largeTitle),
        (name: "homeDateLabel", font: TitheTypography.homeDateLabel, face: Face.medium, size: 14, style: .footnote),
        // Home Phase 5 (Sept 2026) — read off `Tithe Tabs.dc.html`'s standard
        // Home states, not 02-TOKENS §3's table (see the token's own doc comment).
        (name: "homeTitleHeadline", font: TitheTypography.homeTitleHeadline, face: Face.bold, size: 30, style: .title2),
        (name: "homeIdleHeadline", font: TitheTypography.homeIdleHeadline, face: Face.bold, size: 40, style: .title),
        // Step 2, Task 7 (H1) — `design_handoff_tithe_launch/boards/Home Workbench.dc.html:56`.
        (name: "homeStatementHeadline", font: TitheTypography.homeStatementHeadline, face: Face.bold, size: 46, style: .largeTitle),
        (name: "homeStatementBody", font: TitheTypography.homeStatementBody, face: Face.roman, size: 20, style: .body),
        // Step 2, Task 8 (H2 / H2b hero) — measured on `rulings-v2/H2 Home.jpg`.
        (name: "homeHeroFigure", font: TitheTypography.homeHeroFigure, face: Face.bold, size: 64, style: .largeTitle),
        (name: "homeActiveFigure", font: TitheTypography.homeActiveFigure, face: Face.bold, size: 84, style: .largeTitle),
        (name: "homeProtectedLine", font: TitheTypography.homeProtectedLine, face: Face.medium, size: 22, style: .title3),
        // Step 2, Task 10 (H7's line) — the board's H7 markup.
        (name: "homeSettledLine", font: TitheTypography.homeSettledLine, face: Face.roman, size: 22, style: .title3),
        // Step 2, Task 12 (H11) — the board's H11 markup.
        (name: "homeRecordDisplayFigure", font: TitheTypography.homeRecordDisplayFigure, face: Face.bold, size: 52, style: .largeTitle),
        // Step 3, Task 3 (S5's time left) — the board's S5 frame, 112.
        (name: "shieldTimeLeftFigure", font: TitheTypography.shieldTimeLeftFigure, face: Face.bold, size: 112, style: .largeTitle),
        // Step 3, Task 7 (S1's stake) — the board's S1 frame, 80.
        (name: "setupStakeFigure", font: TitheTypography.setupStakeFigure, face: Face.bold, size: 80, style: .largeTitle),
        // Step 3, Task 9 fix (E1 to E3 laid out as the board draws them).
        (name: "exitGateFigure", font: TitheTypography.exitGateFigure, face: Face.bold, size: 80, style: .largeTitle),
        (name: "exitGateFigureLarge", font: TitheTypography.exitGateFigureLarge, face: Face.bold, size: 96, style: .largeTitle),
        (name: "exitGateTileValue", font: TitheTypography.exitGateTileValue, face: Face.bold, size: 24, style: .title2),
    ]

    /// The no-system-fallback tripwire. Repoint any token at `Font.system(...)`,
    /// or drift a size, and this fails.
    ///
    /// Mutation-verified 2026-08-10 twice: pointing `TitheTypography.bodySmall`
    /// at `Font.system(size: 16)` fails here on NamedProvider vs SystemProvider;
    /// and ADDING a new `Font.system` token to the ramp fails
    /// `testCharacterizationTableCoversExactlyTheRegistry` (see its note).
    func testEveryTypeTokenResolvesToABundledBrandFace() {
        for (label, token, face, size, style) in Self.characterizationTable {
            let expected: Font = style.map { Font.custom(face, size: size, relativeTo: $0) }
                ?? Font.custom(face, size: size)
            XCTAssertEqual(
                token, expected,
                "\(label) no longer resolves to \(face) @\(size) — a token was repointed, resized, or fell back to the system face"
            )
            XCTAssertNotNil(UIFont(name: face, size: size), "\(label) names an unbundled face: \(face)")
        }
    }

    /// The GROWTH guard, and the reason the design file carries a registry.
    ///
    /// The previous version of this suite compared the table's length to a
    /// hardcoded 65 — a table measured against a copy of itself. It caught
    /// DELETED rows and was blind to ramp ADDITIONS, which is the direction that
    /// actually matters: a reviewer added `Font.system(size: 10)` to the ramp and
    /// the suite stayed green. This walks `TitheTypography.allTextTokens`
    /// instead, so a newly registered token with no characterization row fails
    /// here, and if a row IS added it must name a bundled face to satisfy the
    /// test above. Either way a `Font.system` addition cannot land green.
    ///
    /// Residual, stated plainly: a token added and never registered still
    /// evades. Swift statics do not enumerate, so the registry's ADJACENCY to
    /// the declarations is the mitigation — a convention backed by a test, not
    /// a proof. See the registry note in TitheDesignSystem.swift.
    func testCharacterizationTableCoversExactlyTheRegistry() {
        let registered = Set(TitheTypography.allTextTokens.map(\.name))
        let characterized = Set(Self.characterizationTable.map(\.name))

        XCTAssertEqual(
            registered.subtracting(characterized).sorted(), [],
            "registered in allTextTokens but not characterized — add a row to characterizationTable"
        )
        XCTAssertEqual(
            characterized.subtracting(registered).sorted(), [],
            "characterized but missing from allTextTokens — register it next to its declaration"
        )
        XCTAssertEqual(registered.count, TitheTypography.allTextTokens.count, "duplicate name in the registry")
    }

    /// The exemption list, asserted BY NAME. A fifth `Font.system` token cannot
    /// be waved through: it either goes in `allTextTokens` (and fails the face
    /// assertion) or in `allIconTokens` (and fails this).
    func testIconExemptionListIsExactlyTheFourSymbolTokens() {
        XCTAssertEqual(
            TitheTypography.allIconTokens.map(\.name).sorted(),
            ["iconBadge", "iconChevron", "iconHero", "iconInline"],
            "the SF-Symbol exemption list changed — a system font in the type ramp needs a deliberate ruling, not a new entry here"
        )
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
                          "outer ROMAN 17/.body (updated 2026-09-02, 02-TOKENS §3) vs Handoff MEDIUM 15/.body — different face AND size")
        XCTAssertNotEqual(TitheTypography.bodySmall, TitheTypography.Handoff.bodySmall,
                          "outer Roman 16/.subheadline vs Handoff Roman 13.5/.footnote")
    }

    // MARK: - Colour roles (characterization pins)
    //
    // The type half of this lane earned seven tests; the visual-inertness
    // promise for the colour half was carried by none. These pin the resolved
    // RGBA of all TEN roles added by the raw-literal sweep, in BOTH modes.
    //
    // These are CHARACTERIZATION pins for the design-landing period, not
    // correctness assertions — they encode what shipped, and the founder's
    // incoming screens are expected to change some of these values. When that
    // happens, UPDATE the expectation deliberately in the same commit as the
    // token. The point is that a value change is a red test and a choice,
    // never a silent surprise nobody reviews.
    //
    // Mutation-verified 2026-08-10: shifting moduleCardFill's dark component
    // from #2D2824 to #2D2825 failed with the exact hex diff.

    private func resolved(_ color: Color, _ style: UIUserInterfaceStyle) -> String {
        let ui = UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        func c(_ v: CGFloat) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
        return String(format: "#%02X%02X%02X @%.2f", c(r), c(g), c(b), min(max(a, 0), 1))
    }

    /// name -> (light, dark) resolved RGBA.
    private var colourRolePins: [(String, Color, String, String)] {
        [
            ("statTileFill",            TitheColors.statTileFill,            "#FFFFFF @0.40", "#A8C8E6 @0.04"),
            ("statTileBorder",          TitheColors.statTileBorder,          "#000000 @0.04", "#000000 @0.00"),
            ("moduleCardFill",          TitheColors.moduleCardFill,          "#FFFFFF @0.55", "#2D2824 @1.00"),
            ("moduleCardBorder",        TitheColors.moduleCardBorder,        "#000000 @0.06", "#A8C8E6 @0.04"),
            ("peerCardFill",            TitheColors.peerCardFill,            "#FFFFFF @0.60", "#2D2824 @1.00"),
            ("peerCardBorder",          TitheColors.peerCardBorder,          "#000000 @0.04", "#A8C8E6 @0.08"),
            ("rowSeparator",            TitheColors.rowSeparator,            "#000000 @0.06", "#FFFFFF @0.06"),
            ("controlBorderUnselected", TitheColors.controlBorderUnselected, "#000000 @0.15", "#A8C8E6 @0.20"),
            ("controlCheckGlyph",       TitheColors.controlCheckGlyph,       "#FFFFFF @1.00", "#1E1515 @1.00"),
            ("scrim",                   TitheColors.scrim,                   "#000000 @0.30", "#000000 @0.30"),
        ]
    }

    func testColourRolesResolveInLightMode() {
        for (name, color, light, _) in colourRolePins {
            XCTAssertEqual(resolved(color, .light), light, "\(name) light-mode value drifted")
        }
    }

    func testColourRolesResolveInDarkMode() {
        for (name, color, _, dark) in colourRolePins {
            XCTAssertEqual(resolved(color, .dark), dark, "\(name) dark-mode value drifted")
        }
    }
}
