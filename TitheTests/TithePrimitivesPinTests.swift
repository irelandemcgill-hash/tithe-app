import XCTest
@testable import Tithe
import SwiftUI
import UIKit

// MARK: - TithePrimitivesPinTests
//
// Phase 0 Task 3 (redesign Sept 2026) — pins the pure/value-type surface of
// every primitive in `Tithe/Components/Redesign/`: geometry constants, style
// lookup tables, hold timing, and variant tables per
// `_claude_code/03-PRIMITIVES.md`. No SwiftUI rendering; every assertion
// targets a static constant or a pure lookup function the view itself
// consumes, per house convention (no renderer dependency).
//
// Named mutants (Phase 0 plan), each verified to fail then restored
// byte-identical — see the Task 3 report for the transcript:
// - `TithePillButton.Metrics.shapeKind` capsule → roundedRect
//   (`testPillButtonIsCapsuleNeverRoundedRect`)
// - `TitheHoldButton.Metrics.holdDuration` 900ms → 500ms
//   (`testHoldButtonTimingPinsDurations`)
// - `TitheHeroFigure.Metrics.tracking(for: .figure)` dropped to 0
//   (`testHeroFigureVariantsPinFontAndTracking`)
final class TithePrimitivesPinTests: XCTestCase {

    // MARK: - Color helpers (mirrors RedesignTokenPinTests)

    private func components(_ color: Color) -> (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) {
        let ui = UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return (r, g, b, a)
    }

    private func hex(_ color: Color) -> String {
        let c = components(color)
        func byte(_ v: CGFloat) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
        return String(format: "#%02X%02X%02X", byte(c.r), byte(c.g), byte(c.b))
    }

    private func alpha(_ color: Color) -> CGFloat {
        components(color).a
    }

    // MARK: - 1 · TithePillButton

    func testPillButtonHeightAndLabelTracking() {
        XCTAssertEqual(TithePillButton.Metrics.height, 58)
        XCTAssertEqual(TithePillButton.Metrics.labelTracking, 0.34, accuracy: 0.0001)
        XCTAssertEqual(TithePillButton.Metrics.pressDuration, 0.14, accuracy: 0.0001)
    }

    /// Named mutant target: `.capsule` → `.roundedRect(cornerRadius:)`.
    func testPillButtonIsCapsuleNeverRoundedRect() {
        XCTAssertEqual(TithePillButton.Metrics.shapeKind, .capsule)
    }

    func testPillButtonFillAndInkPerStyleTable() {
        // Primary: skye fill, espressoDeep ink.
        XCTAssertEqual(hex(TithePillButton.Metrics.fill(for: .primary, enabled: true)), hex(TitheColors.skye))
        XCTAssertEqual(alpha(TithePillButton.Metrics.fill(for: .primary, enabled: true)), 1, accuracy: 0.001)
        XCTAssertEqual(hex(TithePillButton.Metrics.ink(for: .primary, enabled: true)), hex(TitheColors.espressoDeep))

        // Quiet: clear fill, creamInk @ 0.78 ink.
        XCTAssertEqual(alpha(TithePillButton.Metrics.fill(for: .quiet, enabled: true)), 0, accuracy: 0.001)
        XCTAssertEqual(alpha(TithePillButton.Metrics.ink(for: .quiet, enabled: true)), 0.78, accuracy: 0.001)

        // Outline (dark): creamInk ink, 1pt creamInk @ 0.15 border.
        XCTAssertEqual(alpha(TithePillButton.Metrics.ink(for: .outlineDark, enabled: true)), 1, accuracy: 0.001)
        XCTAssertEqual(TithePillButton.Metrics.borderWidth(for: .outlineDark), 1)
        XCTAssertEqual(TithePillButton.Metrics.borderOpacity(for: .outlineDark), 0.15, accuracy: 0.0001)

        // Outline (light): espressoDeep ink, 1pt espressoDeep @ 0.14 border.
        XCTAssertEqual(hex(TithePillButton.Metrics.ink(for: .outlineLight, enabled: true)), hex(TitheColors.espressoDeep))
        XCTAssertEqual(TithePillButton.Metrics.borderOpacity(for: .outlineLight), 0.14, accuracy: 0.0001)

        // Destructive: clear fill, rouge ink, no border.
        XCTAssertEqual(alpha(TithePillButton.Metrics.fill(for: .destructive, enabled: true)), 0, accuracy: 0.001)
        XCTAssertEqual(hex(TithePillButton.Metrics.ink(for: .destructive, enabled: true)), hex(TitheColors.rouge))
        XCTAssertEqual(TithePillButton.Metrics.borderWidth(for: .destructive), 0)
    }

    /// RE-POINTED 2026-09-20, SAME DAY (U-9 CORRECTION — the coordinator's own withdrawal of
    /// the first U-9 drawing this pin used to hold, `testPillButtonDisabledStateDimsTheFillOnlyOnPrimaryAndCreamKeepsInkFull`).
    /// That drawing kept `espressoDeep` (dark) ink at full strength over a dimmed skye/cream
    /// fill — computed contrast ~2.4-2.7:1 on the real grounds, dark ink reading dark against
    /// its own medium-dark composited fill, short of the 4.5:1 the evaluator's estimate implied.
    /// Withdrawn. A disabled `.primary`/`.cream` pill now takes exactly `.gated`'s own look
    /// (`TitheDark.habitCellAlt` fill, `TitheDark.ink55` ink, both light-on-dark) — one disabled
    /// look in the app, not two. `.gated` itself and `.outlineDark` are unchanged.
    func testPillButtonDisabledPrimaryAndCreamTakeTheGatedLook() {
        let disabledPrimaryFill = TithePillButton.Metrics.fill(for: .primary, enabled: false)
        XCTAssertEqual(hex(disabledPrimaryFill), hex(TitheDark.habitCellAlt))
        XCTAssertEqual(alpha(disabledPrimaryFill), alpha(TitheDark.habitCellAlt), accuracy: 0.001)
        XCTAssertGreaterThan(alpha(disabledPrimaryFill), 0)

        let disabledCreamFill = TithePillButton.Metrics.fill(for: .cream, enabled: false)
        XCTAssertEqual(hex(disabledCreamFill), hex(TitheDark.habitCellAlt))
        XCTAssertEqual(alpha(disabledCreamFill), alpha(TitheDark.habitCellAlt), accuracy: 0.001)

        let disabledPrimaryInk = TithePillButton.Metrics.ink(for: .primary, enabled: false)
        XCTAssertEqual(hex(disabledPrimaryInk), hex(TitheDark.ink55))
        XCTAssertEqual(alpha(disabledPrimaryInk), alpha(TitheDark.ink55), accuracy: 0.001)

        let disabledCreamInk = TithePillButton.Metrics.ink(for: .cream, enabled: false)
        XCTAssertEqual(hex(disabledCreamInk), hex(TitheDark.ink55))
        XCTAssertEqual(alpha(disabledCreamInk), alpha(TitheDark.ink55), accuracy: 0.001)

        // `.gated` itself is untouched — a disabled primary/cream pill now matches it exactly,
        // rather than `.gated` being re-pointed to match them.
        XCTAssertEqual(hex(TithePillButton.Metrics.fill(for: .gated, enabled: false)), hex(disabledPrimaryFill))
        XCTAssertEqual(hex(TithePillButton.Metrics.ink(for: .gated, enabled: false)), hex(disabledPrimaryInk))

        // Enabled `.primary`/`.cream` keep their own recipe — only the DISABLED state moved.
        XCTAssertEqual(hex(TithePillButton.Metrics.fill(for: .primary, enabled: true)), hex(TitheColors.skye))
        XCTAssertEqual(alpha(TithePillButton.Metrics.fill(for: .primary, enabled: true)), 1, accuracy: 0.001)
        XCTAssertEqual(hex(TithePillButton.Metrics.ink(for: .primary, enabled: true)), hex(TitheColors.espressoDeep))
        XCTAssertEqual(alpha(TithePillButton.Metrics.ink(for: .primary, enabled: true)), 1, accuracy: 0.001)

        // Every other style has no fill to dim (`fill(for:)` returns `.clear` for all of them
        // regardless of `enabled`), so its ink keeps dimming — the only disabled signal it has.
        // Unchanged by either U-9 drawing; pinned here so the two-tier rule cannot silently
        // collapse to one.
        let disabledOutlineInk = TithePillButton.Metrics.ink(for: .outlineDark, enabled: false)
        XCTAssertEqual(alpha(disabledOutlineInk), TitheOpacity.disabled, accuracy: 0.001)
        XCTAssertGreaterThan(alpha(disabledOutlineInk), 0)
    }

    // MARK: - 2 · TitheHoldButton

    /// Named mutant target: `holdDuration` 900ms → 500ms.
    func testHoldButtonTimingPinsDurations() {
        XCTAssertEqual(TitheHoldButton.Metrics.holdDuration, 0.9, accuracy: 0.0001)
        XCTAssertEqual(TitheHoldButton.Metrics.releaseDrainDuration, 0.2, accuracy: 0.0001)
        XCTAssertEqual(TitheHoldButton.Metrics.defaultFillOpacity, 0.22, accuracy: 0.0001)
        XCTAssertEqual(TitheHoldButton.Metrics.height, 58)
    }

    func testHoldButtonStateMachineFiresCompletionExactlyOnce() {
        var state = TitheHoldButton.HoldState()
        XCTAssertFalse(state.isHolding)
        XCTAssertFalse(state.didComplete)

        state.begin()
        XCTAssertTrue(state.isHolding)

        XCTAssertTrue(state.complete(), "first completion should fire")
        XCTAssertTrue(state.didComplete)
        XCTAssertFalse(state.complete(), "second completion in the same hold must not fire again")

        state.release()
        XCTAssertFalse(state.isHolding)
    }

    func testHoldButtonEarlyReleaseNeverCompletes() {
        var state = TitheHoldButton.HoldState()
        state.begin()
        state.release()
        XCTAssertFalse(state.isHolding)
        XCTAssertFalse(state.complete(), "completing after release (without a fresh begin) must not fire")
    }

    func testHoldButtonBeginResetsCompletionFlagForANewHold() {
        var state = TitheHoldButton.HoldState()
        state.begin()
        XCTAssertTrue(state.complete())
        state.release()

        state.begin()
        XCTAssertFalse(state.didComplete, "a fresh hold must not inherit the previous hold's completion")
        XCTAssertTrue(state.complete(), "a fresh hold must be able to complete again")
    }

    // MARK: - 3 · TitheHeroFigure

    func testHeroFigureMetrics() {
        XCTAssertEqual(TitheHeroFigure.Metrics.labelGap, 10)
        XCTAssertEqual(TitheHeroFigure.Metrics.minimumScaleFactor, 0.85, accuracy: 0.0001)
        XCTAssertEqual(TitheHeroFigure.Metrics.lineHeightMultiple, 0.92, accuracy: 0.0001)
    }

    /// Named mutant target: figure-variant tracking dropped to 0.
    func testHeroFigureVariantsPinFontAndTracking() {
        XCTAssertEqual(TitheHeroFigure.Metrics.font(for: .figure), TitheTypography.heroFigure)
        XCTAssertEqual(TitheHeroFigure.Metrics.tracking(for: .figure), -3.06, accuracy: 0.0001)

        XCTAssertEqual(TitheHeroFigure.Metrics.font(for: .clock), TitheTypography.clockFigure)
        XCTAssertEqual(TitheHeroFigure.Metrics.tracking(for: .clock), -3.42, accuracy: 0.0001)

        XCTAssertEqual(TitheHeroFigure.Metrics.font(for: .amount), TitheTypography.amountFigure)
        XCTAssertEqual(TitheHeroFigure.Metrics.tracking(for: .amount), -3.96, accuracy: 0.0001)
    }

    // MARK: - 4 · TitheMicroLabel

    func testMicroLabelVariantsPinFontAndTracking() {
        XCTAssertEqual(TitheMicroLabel.Metrics.font(for: .label), TitheTypography.microLabel)
        XCTAssertEqual(TitheMicroLabel.Metrics.tracking(for: .label), 2.42, accuracy: 0.0001)

        XCTAssertEqual(TitheMicroLabel.Metrics.font(for: .value), TitheTypography.microValue)
        XCTAssertEqual(TitheMicroLabel.Metrics.tracking(for: .value), 1.92, accuracy: 0.0001)
    }

    func testMicroLabelTonePinsOpacity() {
        XCTAssertEqual(TitheMicroLabel.Metrics.opacity(for: .soft), 0.66, accuracy: 0.0001)
        XCTAssertEqual(TitheMicroLabel.Metrics.opacity(for: .faint), 0.58, accuracy: 0.0001)
    }

    /// 2026-09-03 primitive-fix round (`phase5-report.md` §7.2): the missing 0.70-alpha
    /// dark-ground rung — `homeFailure`'s eyebrow is `rgba(245,241,234,0.70)`
    /// (`Tithe Tabs.dc.html:196`), a real gap against the nearest existing rung, `.soft`
    /// (0.66). Named mutant target: repointing `.strongDark` to `TitheOpacity.soft` fails this.
    func testMicroLabelStrongDarkTonePinsThe070Rung() {
        XCTAssertEqual(TitheMicroLabel.Metrics.opacity(for: .strongDark), 0.70, accuracy: 0.0001)
        XCTAssertNotEqual(TitheMicroLabel.Metrics.opacity(for: .strongDark), TitheOpacity.soft, accuracy: 0.0001)
    }

    // MARK: - 5 · TitheFactCell

    func testFactCellMetrics() {
        XCTAssertEqual(TitheFactCell.Metrics.radius, 16)
        XCTAssertEqual(TitheFactCell.Metrics.paddingVertical, 16)
        XCTAssertEqual(TitheFactCell.Metrics.paddingHorizontal, 18)
        XCTAssertEqual(TitheFactCell.Metrics.gap, 16)
        XCTAssertEqual(TitheFactCell.Metrics.hairlineWidth, 1)
        XCTAssertEqual(TitheFactCell.Metrics.fillOpacity, 0.06, accuracy: 0.0001)
    }

    /// 2026-09-03 primitive-fix round (`cross-screen-diagnosis.md` Part A): the label/note
    /// column gap 2->4 (`Tithe Prototype.dc.html:357`'s literal `gap:4px`) and the measured
    /// CSS line-height boxes (label 17x1.32=22.44, note 14x1.4=19.6) applied via
    /// `.frame(minHeight:)` — see `TitheFactCell.swift`'s own dated comment for why
    /// `.lineSpacing()` (the diagnosis's originally-named lever) measured as a no-op and was
    /// replaced with this one. Named mutant target: reverting `labelNoteGap` to `2`, or either
    /// line-height constant to `0`, fails this pin (and the rendering-level source-scan pin
    /// below, which verifies the constants are actually wired into the view body).
    func testFactCellLabelNoteLeadingIsCorrected() {
        XCTAssertEqual(TitheFactCell.Metrics.labelNoteGap, 4)
        // DATED CORRECTION 2026-09-03 (line-height round): the two local
        // constants this pin used to name (`labelLineHeight` 22.44,
        // `noteLineHeight` 19.6) were hand-transcribed copies of the same two
        // line boxes 02-TOKENS §3 defines. They are removed; the boxes now come
        // from `TitheTypography.LineBox`, applied through `.titheLineBox(_:)`.
        // The pin keeps the SAME two numbers — it just asserts them against the
        // one source instead of the copy, so the value being pinned has not
        // changed, only where it lives.
        XCTAssertEqual(TitheTypography.LineBox.bodyMedium.height, 22.44, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.LineBox.subtitleSmall.height, 19.6, accuracy: 0.0001)
    }

    /// "A cell with no truthful value is not rendered. No '—', no '$0', no 'N/A'."
    func testFactCellWithNoTruthfulValueIsNotRendered() {
        XCTAssertFalse(TitheFactCell.isRendered(value: nil))
        XCTAssertFalse(TitheFactCell.isRendered(value: ""))
        XCTAssertTrue(TitheFactCell.isRendered(value: "$25"))
        XCTAssertTrue(TitheFactCell.isRendered(value: "0")) // an honest "0" IS truthful — only nil/empty are suppressed
    }

    // MARK: - 6 · TitheGroundScreen

    func testGroundScreenGroundColorMapping() {
        XCTAssertEqual(
            hex(TitheGroundScreen<EmptyView>.Metrics.groundColor(for: .dark)),
            hex(TitheColors.ground)
        )
        XCTAssertEqual(
            hex(TitheGroundScreen<EmptyView>.Metrics.groundColor(for: .immersive)),
            hex(TitheColors.espressoDeepest)
        )
        XCTAssertEqual(
            hex(TitheGroundScreen<EmptyView>.Metrics.groundColor(for: .paper)),
            hex(TitheColors.paper)
        )
        XCTAssertEqual(
            hex(TitheGroundScreen<EmptyView>.Metrics.groundColor(for: .bone)),
            hex(TitheColors.creamDark)
        )
        XCTAssertEqual(
            hex(TitheGroundScreen<EmptyView>.Metrics.groundColor(for: .insight)),
            hex(TitheColors.insightSlate)
        )
    }

    func testGroundScreenIsDarkPerGround() {
        XCTAssertTrue(TitheGroundScreen<EmptyView>.Metrics.isDark(.dark))
        XCTAssertTrue(TitheGroundScreen<EmptyView>.Metrics.isDark(.immersive))
        XCTAssertTrue(TitheGroundScreen<EmptyView>.Metrics.isDark(.insight))
        XCTAssertFalse(TitheGroundScreen<EmptyView>.Metrics.isDark(.paper))
        XCTAssertFalse(TitheGroundScreen<EmptyView>.Metrics.isDark(.bone))
    }

    func testGroundScreenContentTopInsets() {
        XCTAssertEqual(TitheGroundScreen<EmptyView>.Metrics.topInset(for: .standard), 124)
        XCTAssertEqual(TitheGroundScreen<EmptyView>.Metrics.topInset(for: .centered), 142)
        XCTAssertEqual(TitheGroundScreen<EmptyView>.Metrics.topInset(for: .low), 583)
    }

    func testGroundScreenGutterValues() {
        XCTAssertEqual(TitheGroundScreen<EmptyView>.Metrics.gutterValue(for: .standard), 34)
        XCTAssertEqual(TitheGroundScreen<EmptyView>.Metrics.gutterValue(for: .dense), 24)
    }

    func testGroundScreenGrainOpacityAndTileSize() {
        XCTAssertEqual(TitheGroundScreen<EmptyView>.Metrics.grainOpacity(for: .dark), 0.055, accuracy: 0.0001)
        XCTAssertEqual(TitheGroundScreen<EmptyView>.Metrics.grainOpacity(for: .paper), 0.035, accuracy: 0.0001)
        XCTAssertEqual(TitheGroundScreen<EmptyView>.Metrics.grainTileSize, 160)
    }

    // MARK: - 7 · TitheStatementScreen

    func testStatementScreenScrimStops() {
        let stops = TitheStatementScreen<EmptyView>.Metrics.scrimStops
        XCTAssertEqual(stops.count, 3)
        XCTAssertEqual(stops[0].location, 0.0, accuracy: 0.0001)
        XCTAssertEqual(alpha(stops[0].color), 0.95, accuracy: 0.001)
        XCTAssertEqual(stops[1].location, 0.44, accuracy: 0.0001)
        XCTAssertEqual(alpha(stops[1].color), 0.66, accuracy: 0.001)
        XCTAssertEqual(stops[2].location, 1.0, accuracy: 0.0001)
        XCTAssertEqual(alpha(stops[2].color), 0.34, accuracy: 0.001)
    }

    func testStatementScreenGrainOpacity() {
        XCTAssertEqual(TitheStatementScreen<EmptyView>.Metrics.grainOpacity, 0.055, accuracy: 0.0001)
    }

    // MARK: - 8 · TitheDecisionScreen

    func testDecisionScreenCTAGap() {
        XCTAssertEqual(TitheDecisionScreen.Metrics.ctaGap, 12)
    }

    func testDecisionScreenPrimaryConfigDefaultsEnabled() {
        let config = TitheDecisionScreen.PrimaryConfig("Keep going", .primary)
        XCTAssertEqual(config.title, "Keep going")
        XCTAssertEqual(config.style, .primary)
        XCTAssertTrue(config.enabled)
    }

    func testDecisionScreenSecondaryHoldCaseCarriesItsTitle() {
        let secondary = TitheDecisionScreen.Secondary.hold("Hold to step away")
        guard case .hold(let title) = secondary else {
            return XCTFail("expected .hold case")
        }
        XCTAssertEqual(title, "Hold to step away")
    }

    // MARK: - 9 · TitheTermsSheet

    func testTermsSheetMetrics() {
        XCTAssertEqual(TitheTermsSheet.Metrics.cornerRadius, 22)
        XCTAssertEqual(TitheTermsSheet.Metrics.dimOpacity, 0.62, accuracy: 0.0001)
        XCTAssertEqual(TitheTermsSheet.Metrics.iconSize, 42)
        XCTAssertEqual(TitheTermsSheet.Metrics.iconOpacity, 0.92, accuracy: 0.0001)
    }

    // MARK: - TitheTabBar `.standard` style (2026-09-03 primitive-fix round)
    //
    // `phase5-report.md` §7.1: `TitheTabBar` rendered only the `.commitFlow` style (correct
    // for `homeIdle`/`homeSoon`/`homeReclaimed`); the other 8 standard-variant Home states'
    // own reference PNGs show a different style entirely — height 86 (not 80), translucent
    // `rgba(24,17,14,0.86)` ground (not solid), sentence-case 12pt labels (not uppercase
    // Futura 11pt), inactive ink 0.70 (not 0.4) — measured from `Tithe Tabs.dc.html`'s own
    // `isHome` tab bar block (lines 783-801, 1265-1276), not 05-home.md's stale Act III prose
    // (which repeats the `.commitFlow` numbers). `HomeScreensPinTests.
    // testHomeScreenNowRendersTheStandardTabBar` (source-scan) pins that `RedesignHomeScreen`
    // actually calls this new style — code inspection this session found it previously called
    // NO `TitheTabBar` at all, not "wrong style."

    func testTabBarStyleGeometryDiffersFromCommitFlow() {
        XCTAssertEqual(TitheTabBar.Metrics.height(for: .commitFlow), 80)
        XCTAssertEqual(TitheTabBar.Metrics.height(for: .standard), 86)
        XCTAssertEqual(TitheTabBar.Metrics.paddingTop(for: .commitFlow), 13)
        XCTAssertEqual(TitheTabBar.Metrics.paddingTop(for: .standard), 10)
        XCTAssertEqual(TitheTabBar.Metrics.iconLabelGap(for: .commitFlow), 6)
        XCTAssertEqual(TitheTabBar.Metrics.iconLabelGap(for: .standard), 5)
    }

    /// 2026-09-03 fix6 geometry round. `Tithe Tabs.dc.html:789/793/797/801` draws the four
    /// `.standard` tab glyphs as `<svg width="23" height="23">` and `:785` draws the Home
    /// mask in a `width:28px;height:23px` box — 23pt tall in every case. `iconSize` was a
    /// single style-agnostic `18` (a documented SF-Symbol visual-weight nudge that stopped
    /// applying to `.standard` once `fix5` replaced those symbols with `TitheTabGlyph`'s
    /// point-for-point path ports). Measured on `reference/homeActive.png` vs
    /// `build/shots/homeActive.png`: glyph-ink-top to label-ink-top was 27.50pt in the
    /// reference and 22.30pt in the build — the 5.20pt this 23 - 18 closes. `.commitFlow`
    /// must STAY at 18: its icons are still SF Symbol substitutes and its three screens
    /// (`homeIdle`/`homeSoon`/`homeReclaimed`) are already at or near threshold with them.
    /// Named mutant target: collapsing `iconSize(for:)` back to one shared value — in either
    /// direction — fails this.
    func testTabBarStandardIconBoxMatchesTheSourceSvgSizeAndCommitFlowKeepsItsNudge() {
        XCTAssertEqual(TitheTabBar.Metrics.iconSize(for: .standard), 23)
        XCTAssertEqual(TitheTabBar.Metrics.iconSize(for: .commitFlow), 18)
        XCTAssertNotEqual(
            TitheTabBar.Metrics.iconSize(for: .standard),
            TitheTabBar.Metrics.iconSize(for: .commitFlow),
            "the two styles draw different icon sets at different scales and must not share one box"
        )
    }

    /// 2026-09-03 fix6 geometry round. Every `.standard` tab `<button>` in
    /// `Tithe Tabs.dc.html:784-801` carries `padding:6px 0 0`, on top of the bar's own
    /// `padding:10px 6px 0` (`:783`) — the build applied only the bar padding, so every
    /// glyph and label sat 6pt high. `.commitFlow`'s buttons
    /// (`Tithe Commit Flow.dc.html:125-133`) carry no such padding and must stay at 0.
    /// Named mutant target: returning 0 for `.standard` (the pre-fix behaviour) fails this.
    func testTabBarStandardItemsCarryTheSourcesOwnPerButtonTopPadding() {
        XCTAssertEqual(TitheTabBar.Metrics.itemPaddingTop(for: .standard), 6)
        XCTAssertEqual(TitheTabBar.Metrics.itemPaddingTop(for: .commitFlow), 0)
    }

    /// `Tithe Tabs.dc.html:1207`'s `idle` var when `onHome` — `rgba(245,241,234,0.70)`, NOT
    /// the `.commitFlow` style's own 0.4 (`TitheOpacity.disabled`). Named mutant target:
    /// setting `standardInactiveOpacity` to `TitheOpacity.disabled` (the `.commitFlow` value)
    /// fails this.
    ///
    /// 2026-09-03 (Phase 8): `standardInactiveOpacity` became surface-keyed
    /// when the nine Schedule / Clarity / Community nodes needed the OTHER
    /// branch of the same source ternary (`t.tabIdle`, 0.66, `:1022`). Both
    /// branches are pinned here, and the Home one is unchanged at 0.70.
    func testTabBarStandardInactiveOpacityIsNotTheCommitFlowValue() {
        XCTAssertEqual(TitheTabBar.Metrics.standardInactiveOpacity(for: .home), 0.70, accuracy: 0.0001)
        XCTAssertEqual(TitheTabBar.Metrics.standardInactiveOpacity(for: .tab), 0.66, accuracy: 0.0001)
        XCTAssertNotEqual(TitheTabBar.Metrics.standardInactiveOpacity(for: .home), TitheOpacity.disabled, accuracy: 0.0001)
    }

    /// `rgba(34,22,12,0.86)` since 2026-09-27 (was `rgba(24,17,14,0.86)`) — `TitheDark.tabBarStandard` (a base hex) at this call-site alpha.
    func testTabBarStandardBackgroundOpacityAndToken() {
        XCTAssertEqual(TitheTabBar.Metrics.standardBackgroundOpacity(for: .home), 0.86, accuracy: 0.0001)
        XCTAssertEqual(hex(TitheDark.tabBarStandard), "#22160C")   // handoff ground, 2026-09-27
    }

    /// 0.16em x 12pt — measured from `Tithe Tabs.dc.html`'s own tab label span
    /// (`letter-spacing:0.16em`), NOT the pre-redesign `TitheTypography.Tracking.tabLabel`
    /// (0.06em, a different, stale value against this prototype per that token's own comment).
    func testTabBarStandardLabelTrackingIsMeasuredNotThePreRedesignValue() {
        XCTAssertEqual(TitheTabBar.Metrics.standardLabelTracking, 1.92, accuracy: 0.0001)
    }

    // MARK: - TitheTabBar `.standard` backdrop blur (scoped fix, 2026-09-03)
    //
    // `Tithe Tabs.dc.html:783`'s `isHome` tab bar carries `backdrop-filter:blur(14px)`
    // UNDER its translucent fill; `.standard` previously rendered the tint alone (the gap
    // named in `scoreboard-after-primitives.md`'s "Concerns" §1). No ViewInspector in this
    // project (see `HomeScreensPinTests`'s own header comment), so this is the same
    // comment-stripped source-scan technique used there, pinning `TitheTabBar.swift`'s
    // `background` computed property directly. Named mutant: deleting the
    // `Rectangle().fill(.ultraThinMaterial)` line (reverting to the tint-only fill) fails
    // this test.

    private enum PrimitivesSourceScanError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from): return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    private static func primitivesSourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while !FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
            let parent = directory.deletingLastPathComponent()
            guard parent.path != directory.path else { throw PrimitivesSourceScanError.rootNotFound(filePath) }
            directory = parent
        }
        return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
    }

    /// Mirrors `HomeScreensPinTests.codeOnly` exactly — strips `//` and `/* */` comments so
    /// a scan for `.ultraThinMaterial` never false-positives on this very doc comment quoting it.
    private static func primitivesCodeOnly(_ source: String) -> String {
        var result = ""
        var inBlockComment = false
        for line in source.split(separator: "\n", omittingEmptySubsequences: false) {
            if inBlockComment {
                if let range = line.range(of: "*/") {
                    result += line[range.upperBound...] + "\n"
                    inBlockComment = false
                }
                continue
            }
            var working = String(line)
            if let blockStart = working.range(of: "/*") {
                if let blockEnd = working.range(of: "*/", range: blockStart.upperBound..<working.endIndex) {
                    working.removeSubrange(blockStart.lowerBound..<blockEnd.upperBound)
                } else {
                    working = String(working[working.startIndex..<blockStart.lowerBound])
                    inBlockComment = true
                }
            }
            if let commentRange = working.range(of: "//") {
                working = String(working[working.startIndex..<commentRange.lowerBound])
            }
            result += working + "\n"
        }
        return result
    }

    func testTabBarStandardBackgroundCarriesBlurUnlessReduceTransparency() throws {
        let raw = try Self.primitivesSourceFile("Tithe/Components/Redesign/TitheTabBar.swift")
        let source = Self.primitivesCodeOnly(raw)
        guard let bgStart = source.range(of: "private var background: some View {"),
              let bgEnd = source.range(of: "private func tabItem(") else {
            XCTFail("could not locate TitheTabBar's `background` computed property")
            return
        }
        let backgroundBody = source[bgStart.upperBound..<bgEnd.lowerBound]
        XCTAssertTrue(
            backgroundBody.contains(".ultraThinMaterial"),
            "`.standard`'s background must layer a blur material under its translucent tint"
        )
        XCTAssertTrue(
            backgroundBody.contains("reduceTransparency"),
            "`.standard`'s blur must fall back to an opaque fill when Reduce Transparency is on"
        )
    }

    // MARK: - TitheTabBar `.standard` custom glyphs (scoped fix, 2026-09-03)
    //
    // `Tithe Tabs.dc.html:789-801` — the `.standard` style's own ground truth — draws
    // Schedule/Clarity/Community/Settings as hand-authored 23×23 stroke SVGs, not SF
    // Symbols; `TitheTabGlyph.swift` ports each path, `TitheTabBar.standardGlyph(for:)`
    // maps each of the four tabs to its shape. Source-scan (no ViewInspector in this
    // project, same technique the blur test above uses) rather than a rendering pin.
    // Two independently-scoped checks so two mutant classes both fail this: (1) mis-wiring
    // one case in `standardGlyph(for:)`'s lookup table (e.g. `.schedule` remapped to
    // `TitheTabGlyph.Clarity()`) and (2) reverting the `.standard` dispatch branch in
    // `icon(for:isActive:)` itself back to `Image(systemName: tab.systemImage)`. The second
    // check is scoped to ONLY the `.standard` branch (not the whole function) because
    // `icon(for:isActive:)`'s `.commitFlow` fallback legitimately renders
    // `Image(systemName: tab.systemImage)` — that branch is out of this fix's scope and
    // must stay untouched. Named mutant (class 1, actually run): `.schedule` remapped to
    // `TitheTabGlyph.Clarity()` — confirmed dead, then restored byte-identical (see the
    // fix's own report).

    func testTabBarStandardTabsUseCustomGlyphShapesNotSystemSymbols() throws {
        let raw = try Self.primitivesSourceFile("Tithe/Components/Redesign/TitheTabBar.swift")
        let source = Self.primitivesCodeOnly(raw)

        // Check 1: the `.standard` dispatch branch of `icon(for:isActive:)` calls
        // `standardGlyph(for:)` and never falls back to an SF Symbol.
        guard let standardBranchStart = source.range(of: "} else if style == .standard {"),
              let standardBranchEnd = source.range(
                of: "} else {", range: standardBranchStart.upperBound..<source.endIndex
              ) else {
            XCTFail("could not locate TitheTabBar's `icon(for:isActive:)` `.standard` branch")
            return
        }
        let standardBranch = source[standardBranchStart.upperBound..<standardBranchEnd.lowerBound]
        XCTAssertTrue(
            standardBranch.contains("standardGlyph(for: tab)"),
            "`.standard`'s icon dispatch must call `standardGlyph(for:)`"
        )
        XCTAssertFalse(
            standardBranch.contains("systemImage"),
            "`.standard`'s icon dispatch must never fall back to an SF Symbol for the four non-Home tabs"
        )

        // Check 2: `standardGlyph(for:)`'s own lookup table maps each tab to its correct shape.
        guard let tableStart = source.range(of: "private func standardGlyph(for tab: Tab) -> AnyShape {"),
              let tableEnd = source.range(of: "private func label(for tab: Tab, isActive: Bool) -> some View {") else {
            XCTFail("could not locate TitheTabBar's `standardGlyph(for:)` function")
            return
        }
        let table = source[tableStart.upperBound..<tableEnd.lowerBound]
        let expectations: [(tab: String, shape: String)] = [
            (".schedule", "TitheTabGlyph.Schedule()"),
            (".clarity", "TitheTabGlyph.Clarity()"),
            (".community", "TitheTabGlyph.Community()"),
            (".settings", "TitheTabGlyph.Settings()"),
        ]
        for (tab, shape) in expectations {
            XCTAssertTrue(
                table.contains("case \(tab): AnyShape(\(shape))"),
                "`.standard`'s \(tab) tab must render \(shape), not an SF Symbol substitute"
            )
        }
    }

    // MARK: - Style equality sanity (guards the mutant-target Equatable conformance)

    func testShapeKindEquatableDistinguishesCapsuleFromRoundedRect() {
        XCTAssertNotEqual(
            TithePillButton.Metrics.ShapeKind.capsule,
            TithePillButton.Metrics.ShapeKind.roundedRect(cornerRadius: 16)
        )
    }

    // MARK: - U-10 (UX audit group 3, PROPOSAL 2026-09-20, drawn/staged, not converted)
    //
    // "Slow looks the same as broken." `TithePillButton` gains `isWorking`: the fill stays at
    // full strength (never the `enabled: false` dim), the label becomes the same `ProgressView`
    // treatment `SignInScreen`'s Apple button already uses, taps are blocked, and the
    // accessibility VALUE reads P-61 "Working" (VoiceOver only; nothing new is drawn as text).

    /// `isWorking` defaults `false`, so every existing call site (every fixture, every reference
    /// capture) is unaffected unless it opts in.
    func testPillButtonIsWorkingDefaultsToFalse() {
        let pill = TithePillButton("Start the trial") {}
        XCTAssertFalse(pill.isWorking)
        let working = TithePillButton("Start the trial", isWorking: true) {}
        XCTAssertTrue(working.isWorking)
    }

    /// Named mutant: revert either `enabled: isWorking ? true : enabled` occurrence back to plain
    /// `enabled` — dies on the corresponding assertion, because a working pill built with
    /// `enabled: false` (the actual call-site shape: disabled AND working are not mutually
    /// exclusive at the type level) would then dim instead of staying at full strength.
    func testPillButtonWorkingStateKeepsFullStrengthFillAndSwapsTheLabelForAProgressView() throws {
        let source = Self.primitivesCodeOnly(try Self.primitivesSourceFile("Tithe/Components/Redesign/TithePillButton.swift"))
        guard let bodyStart = source.range(of: "var body: some View {"),
              let bodyEnd = source.range(of: "private func setPressed(") else {
            return XCTFail("could not isolate TithePillButton.body")
        }
        let body = String(source[bodyStart.upperBound..<bodyEnd.lowerBound])

        XCTAssertTrue(body.contains("if isWorking {"), "the working branch swaps the content, not just dims it")
        XCTAssertTrue(body.contains("ProgressView()"), "the same primitive SignInScreen's Apple button already uses")
        XCTAssertTrue(body.contains("CircularProgressViewStyle(tint: Metrics.ink(for: style, enabled: true))"),
                      "tint from the style's own full-strength ink — no new token")
        XCTAssertTrue(body.contains(".foregroundStyle(Metrics.ink(for: style, enabled: isWorking ? true : enabled))"),
                      "the fill/ink stay full strength while working, never the disabled dim")
        XCTAssertTrue(body.contains(".background(Metrics.fill(for: style, enabled: isWorking ? true : enabled))"),
                      "the fill/ink stay full strength while working, never the disabled dim")

        // CORRECTED 2026-09-20 (fix round 1, reviewer). This used to assert
        // `.disabled(!enabled || isWorking)` — which is exactly the bug: handing the button to
        // SwiftUI's own disabled rendering while working draws it DIMMED, and the fill/ink
        // overrides asserted above cannot reach past that. `.disabled` must now reflect `enabled`
        // ALONE (checked directly, through `codeOnly`, not merely "some `.disabled(` exists");
        // inertness while working moves to the two guards asserted below instead.
        XCTAssertTrue(body.contains(".disabled(!enabled)"),
                      "the rendering-level disabled state reflects enabled alone — a working pill must never look dimmed")
        guard let disabledRange = body.range(of: ".disabled(") else {
            return XCTFail("could not find the .disabled( modifier")
        }
        let disabledCall = String(body[disabledRange.lowerBound...].prefix(30))
        XCTAssertFalse(disabledCall.contains("isWorking"),
                       "isWorking must not route through SwiftUI's own disabled rendering — found in \(disabledCall)")

        XCTAssertTrue(body.contains(".accessibilityValue(isWorking ? Copy.working : \"\")"),
                      "VoiceOver only — the sighted label never gains new text")

        // Inertness while working is now carried ENTIRELY by these two guards, not by `.disabled`.
        XCTAssertTrue(body.contains("guard enabled, !isWorking else { return }"),
                      "the press-visual gesture stays inert while working")
        guard let tapStart = source.range(of: "private func handleTap()") else {
            return XCTFail("could not find handleTap()")
        }
        let tapBody = String(source[tapStart.lowerBound...].prefix(600))
        XCTAssertTrue(tapBody.contains("guard enabled, !isWorking else { return }"),
                      "handleTap() must refuse to fire action() while working — the only thing blocking a real activation now that .disabled does not")

        XCTAssertTrue(body.contains(".accessibilityAddTraits(isWorking ? .updatesFrequently : [])"),
                      "a working pill's value changes on its own — VoiceOver should not re-announce every tick")
    }

    /// P-61, PROPOSED — not final, not in the copy register.
    func testPillButtonWorkingAccessibilityValueIsTheProposedString() throws {
        let source = Self.primitivesCodeOnly(try Self.primitivesSourceFile("Tithe/Components/Redesign/TithePillButton.swift"))
        XCTAssertTrue(source.contains("static let working = \"Working\""))
    }

    /// Wiring: each of the four call sites U-10 names passes its own in-flight flag through to
    /// the pill's `isWorking`.
    func testFourCallSitesWireTheirInFlightFlagToIsWorking() throws {
        let paywallScreen = Self.primitivesCodeOnly(try Self.primitivesSourceFile("Tithe/Screens/Redesign/PaywallScreen.swift"))
        XCTAssertTrue(paywallScreen.contains("isWorking: isPurchasing"), "the paywall purchase pill")

        let linkFlow = Self.primitivesCodeOnly(try Self.primitivesSourceFile("Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift"))
        XCTAssertEqual(linkFlow.components(separatedBy: "isWorking: model.state.isRequesting").count - 1, 3,
                       "the three link-flow requests: checking, consent, complete")

        let paywallModel = Self.primitivesCodeOnly(try Self.primitivesSourceFile("Tithe/Screens/Redesign/Integration/RedesignPaywallFlowModel.swift"))
        XCTAssertTrue(paywallModel.contains("state.isPurchasing = true"))
        XCTAssertTrue(paywallModel.contains("state.isPurchasing = false"))
    }

    /// U-10 fix round 1 (reviewer). Wiring `isWorking` alone is not enough: `TithePillButton`
    /// only stays full-strength while working if `enabled` is ALSO true at the same call — passing
    /// `enabled: false` alongside `isWorking: true` (the exact shape every one of these three call
    /// sites had, folding "a request is in flight" into BOTH `isPrimaryEnabled` and `isWorking`)
    /// still dims the pill (`.disabled(!enabled)`). Caught by recapturing `linkChecking-working`
    /// and looking, not by any pin — this is the pin that would have caught it.
    ///
    /// Named mutant: revert any one of the three `isPrimaryEnabled: true` literals in
    /// `RedesignLinkFlow.swift` back to `isPrimaryEnabled: !model.state.isRequesting` — dies on
    /// the count assertion (3 → 2).
    func testTheThreeLinkFlowRequestsPassIsPrimaryEnabledTrueNotTiedToIsRequesting() throws {
        let linkFlow = Self.primitivesCodeOnly(try Self.primitivesSourceFile("Tithe/Screens/Redesign/Integration/RedesignLinkFlow.swift"))
        // Only `.choose` (out of this item's scope) may still read `isPrimaryEnabled: !model.state.isRequesting`.
        XCTAssertEqual(linkFlow.components(separatedBy: "isPrimaryEnabled: !model.state.isRequesting").count - 1, 1,
                       "exactly .choose keeps the old coupling; the three requests must not")
        XCTAssertEqual(linkFlow.components(separatedBy: "isPrimaryEnabled: true").count - 1, 3,
                       "checking, consent, complete each pass a bare true — isWorking owns the in-flight signal now")

        // The matching DEBUG capture aid (`linkChecking`) carries the identical fix. Two
        // `case .linkChecking:`/`case .linkConsent:` pairs exist in this file (the id→node
        // mapping switch, then the render switch) — isolate from the RENDER call
        // (`LinkCheckingScreen(`, which appears once) so the search cannot land on the wrong one.
        let router = Self.primitivesCodeOnly(try Self.primitivesSourceFile("Tithe/Debug/DebugScreenRouter.swift"))
        guard let checkingCall = router.range(of: "LinkCheckingScreen(") else {
            return XCTFail("could not find the linkChecking render call")
        }
        guard let caseEnd = router.range(of: "case .linkConsent:", range: checkingCall.upperBound..<router.endIndex) else {
            return XCTFail("could not isolate the linkChecking fixture route's end")
        }
        let linkCheckingCase = String(router[checkingCall.lowerBound..<caseEnd.lowerBound])
        XCTAssertTrue(linkCheckingCase.contains("isPrimaryEnabled: true"),
                      "the linkChecking fixture route must not tie isPrimaryEnabled to the same requesting flag as isWorking")
    }

    /// U-10 fix round 1 (reviewer). `RedesignPaywallFlowModel.isPrimaryEnabled` must stay `true`
    /// through the purchase's own in-flight window (so the pill looks enabled while `isWorking`
    /// draws the spinner), while the model's own re-entry guard — a DIRECT second call into
    /// `startTrial`, bypassing the pill — must still be refused. The two are deliberately
    /// different properties now; `RedesignPaywallFlowModelTests.test_secondTapWhileRequestingIsIgnored`
    /// exercises the behavior live (async, with a gated bridge); this pin fixes the source shape
    /// so a future edit cannot quietly re-merge them.
    ///
    /// Named mutant: change `startTrial`'s guard from `canStartPurchase` back to `isPrimaryEnabled`
    /// — dies on `test_secondTapWhileRequestingIsIgnored`'s `recorder.advances == 1` assertion
    /// (both calls would proceed, since `isPrimaryEnabled` is now true throughout the purchase).
    func testPaywallPrimaryEnabledAndStartTrialsReentryGuardAreSeparateProperties() throws {
        let source = Self.primitivesCodeOnly(try Self.primitivesSourceFile("Tithe/Screens/Redesign/Integration/RedesignPaywallFlowModel.swift"))
        XCTAssertTrue(source.contains("(!state.isRequesting || state.isPurchasing)"),
                      "isPrimaryEnabled excludes only the purchase's own in-flight window")
        XCTAssertTrue(source.contains("private var canStartPurchase: Bool"))
        XCTAssertTrue(source.contains("guard canStartPurchase else { return }"),
                      "startTrial's own reentry guard is the strict one, independent of the view-facing property")
        XCTAssertFalse(source.contains("guard isPrimaryEnabled else { return }"),
                       "isPrimaryEnabled itself must no longer gate startTrial's reentry")
    }

    /// The DEBUG-only capture aids that let the founder look at `paywall` and `linkChecking` in
    /// the working state without a real StoreKit or Plaid call. Both default to the pre-existing,
    /// off state, so neither fixture capture is affected unless the flag is passed.
    func testPaywallAndLinkCheckingCaptureAidsDefaultToNotWorking() throws {
        XCTAssertFalse(ScreenFixtures.paywallPurchasing(from: []))
        XCTAssertTrue(ScreenFixtures.paywallPurchasing(from: ["-titheSeedPaywallPurchasing"]))

        let router = Self.primitivesCodeOnly(try Self.primitivesSourceFile("Tithe/Debug/DebugScreenRouter.swift"))
        XCTAssertTrue(router.contains("isPurchasing: ScreenFixtures.paywallPurchasing(from: paywallArgs)"))
        XCTAssertTrue(router.contains("isWorking: ProcessInfo.processInfo.arguments.value(after: \"-titheSeedLinkChecking\") == \"requesting\""))
    }
}
