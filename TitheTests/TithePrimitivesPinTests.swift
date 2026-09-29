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
        // Pinned here so the two-tier rule cannot silently collapse to one.
        //
        // Step 2, Task 10 fix round 1 (controller ruling, DATED CORRECTION 2026-09-29): the dim
        // rises from `TitheOpacity.disabled` (0.40) to the 0.55 rung, "nothing below 55%".
        // *** NAMED MUTANT `10-outline-disabled-40`: back to `TitheOpacity.disabled`; dies. ***
        for style in [TithePillButton.Style.outlineDark, .outlineLight, .outlineHabits, .outlineHabitsPaper,
                      .quiet, .destructive] {
            let disabledInk = TithePillButton.Metrics.ink(for: style, enabled: false)
            XCTAssertEqual(alpha(disabledInk), TitheDark.inkQuietAlpha, accuracy: 0.001, "\(style) disabled")
        }
    }

    /// Step 2, Task 10 (carried from Task 8, round 2). "Nothing may sit below 55%." A disabled
    /// glass pill's label is drawn at the 55% rung by `Metrics.ink(for: .glass, enabled: false)`;
    /// SwiftUI's `.plain` button style dimmed a disabled label AGAIN on top (27.8% measured on
    /// G2e's Continue on the simulator; 54.9% after the fix). Rendered, not read: the brightest label pixel of a disabled glass pill over
    /// black must be cream at 0.55 over the glass fill (skye at 0.20 over black), red channel
    /// 0.55 x 245 + 0.45 x (0.20 x 168) = 149.9.
    ///
    /// *** NAMED MUTANT `10-pill-plain-style`: put `.buttonStyle(.plain)` back; dies. ***
    @MainActor
    func testADisabledGlassPillLabelHoldsTheFiftyFiveFloor() throws {
        func brightestRed(enabled: Bool) throws -> Double {
            let view = TithePillButton("Continue", style: .glass, enabled: enabled) {}
                .frame(width: 300)
                .background(Color.black)
                .environment(\.colorScheme, .dark)
            let renderer = ImageRenderer(content: view)
            renderer.scale = 3
            let cg = try XCTUnwrap(renderer.cgImage)
            let width = cg.width, height = cg.height
            var pixels = [UInt8](repeating: 0, count: width * height * 4)
            let context = try XCTUnwrap(CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8,
                                                  bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
            var best = 0.0
            // The label sits in the pill's middle third; the 1.5pt skye stroke is outside it.
            for y in (height / 3)..<(2 * height / 3) {
                for x in (width / 4)..<(3 * width / 4) {
                    best = max(best, Double(pixels[(y * width + x) * 4]))
                }
            }
            return best
        }
        let enabled = try brightestRed(enabled: true)
        XCTAssertEqual(enabled, 245, accuracy: 4, "the enabled label is full cream")
        let disabled = try brightestRed(enabled: false)
        XCTAssertEqual(disabled, 149.9, accuracy: 5, "a disabled glass pill's label sits exactly at the 55% rung")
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

    // MARK: - TitheTabBar `.standard` style: the handoff bar (D1 and D2, 2026-09-29)
    //
    // The founder's rulings (register T addendum 36): "the handoff's bar replaces R10a and R10b.
    // All five labels show; the selected one is full cream, the others dimmed, with no raised
    // tile." and "Apple symbols at light weight, with the eye for Clarity." `.standard` used to be
    // the prototype's Home bar (86 tall, 12pt sentence-case labels at 70%, hand-drawn glyphs,
    // blur, hairline); these pins hold the handoff values that replaced it.
    // handoff tab bar (Playbook 46, README 80); supersedes R10a/R10b for launch by the founder's D1 ruling, 2026-09-29

    private func tabBarCode() throws -> String {
        Self.primitivesCodeOnly(try Self.primitivesSourceFile("Tithe/Components/Redesign/TitheTabBar.swift"))
    }

    func testTabBarStyleGeometryDiffersFromCommitFlow() {
        XCTAssertEqual(TitheTabBar.Metrics.height(for: .commitFlow), 80)
        XCTAssertEqual(TitheTabBar.Metrics.height(for: .standard), 92, "README 80: tab bar 92 tall")
        XCTAssertEqual(TitheTabBar.Metrics.paddingTop(for: .commitFlow), 13)
        XCTAssertEqual(TitheTabBar.Metrics.paddingTop(for: .standard), 12, "README 80: 12 top padding")
        XCTAssertEqual(TitheTabBar.Metrics.iconLabelGap, 6)
        XCTAssertEqual(TitheTabBar.Metrics.shellBarHeight, 58,
                       "the live bar is the 92 frame less the 34pt home-indicator area")
        XCTAssertGreaterThanOrEqual(TitheTabBar.Metrics.minimumTouchTarget, 44)
    }

    /// D2: 24pt SF Symbols at light weight; `.commitFlow` keeps its 18 nudge.
    /// Named mutant: 24 -> 23, or `.light` -> `.regular`.
    func testTabBarStandardIconsAreTwentyFourPointLightSymbols() throws {
        XCTAssertEqual(TitheTabBar.Metrics.iconSize(for: .standard), 24)
        XCTAssertEqual(TitheTabBar.Metrics.iconSize(for: .commitFlow), 18)
        XCTAssertEqual(TitheTabBar.Metrics.standardIconWeight, .light)
        let code = try tabBarCode()
        guard let start = code.range(of: "case .standard:\n            Image(systemName: tab.systemImage)") else {
            return XCTFail("`.standard`'s icon must be an SF Symbol (`Image(systemName: tab.systemImage)`)")
        }
        let branch = code[start.lowerBound...].prefix(400)
        XCTAssertTrue(branch.contains("Metrics.standardIconWeight"))
        XCTAssertFalse(code.contains("TitheTabGlyph"), "the hand-drawn prototype glyphs are out of the handoff bar")
        XCTAssertFalse(code.contains("TitheIcon"), "the Tithe-mask Home icon is out of the handoff bar (D2: `house`)")
    }

    /// Selected: full cream (`TitheDark.ink`). Idle: 55% (`TitheDark.ink55`, "nothing below 55%").
    /// Named mutant: idle -> `TitheDark.ink70` or selected -> `ink80`.
    func testTabBarSelectedIsFullCreamAndIdleIsFiftyFivePercent() throws {
        XCTAssertEqual(TitheTabBar.Metrics.standardInactiveOpacity, 0.55, accuracy: 0.0001)
        XCTAssertEqual(hex(TitheDark.ink), "#F5F1EA")
        XCTAssertTrue(try tabBarCode().contains("isActive ? TitheDark.ink : TitheDark.ink55"),
                      "one ink rule for icon AND label: selected full cream, the rest 55%")
    }

    /// The label is Futura 11 tracked 0.12em. Named mutant: 0.12 -> 0.16, or the Medium face.
    func testTabBarStandardLabelIsFuturaElevenTrackedTwelveHundredths() {
        XCTAssertEqual(TitheTabBar.Metrics.standardLabelTracking, 0.12 * 11, accuracy: 0.0001)
        XCTAssertEqual(TitheTabBar.Metrics.standardLabelFont,
                       Font.custom(TitheTypography.Face.accent, size: 11, relativeTo: .caption))
        XCTAssertEqual(TitheTypography.Face.accent, "FuturaCyrillicBook")
        XCTAssertNotNil(UIFont(name: TitheTypography.Face.accent, size: 11), "the Futura face must be bundled")
    }

    /// Ruling B (2026-09-29): labels render uppercase, as the board draws them. The string stays
    /// "Home" (VoiceOver reads it); the display is `.textCase(.uppercase)` on the `.standard` label.
    /// Named mutant: deleting `.textCase(.uppercase)` from the `.standard` label.
    func testTabBarStandardLabelAppliesUppercaseTextCaseAndKeepsTheStringAsIs() throws {
        let code = try tabBarCode()
        guard let labelStart = code.range(of: "private func label(for tab: Tab, isActive: Bool) -> some View {"),
              let standardCase = code.range(of: "case .standard:", range: labelStart.upperBound..<code.endIndex),
              let labelEnd = code.range(of: "enum Metrics {") else {
            return XCTFail("could not locate the `.standard` label")
        }
        let standardLabel = code[standardCase.upperBound..<labelEnd.lowerBound]
        XCTAssertTrue(standardLabel.contains("Text(tab.label)"))
        XCTAssertTrue(standardLabel.contains(".textCase(.uppercase)"),
                      "the handoff draws the labels in caps")
        XCTAssertEqual(TitheTabBar.Tab.home.label, "Home", "the string is not uppercased, VoiceOver reads it")
        XCTAssertEqual(TitheTabBar.Tab.home.accessibilityLabel, "Home")
    }

    /// No tile, no selection pill, no hairline, no shadow, no blur: the handoff bar is a flat solid ground.
    /// Named mutant: adding a `.shadow(` or a hairline overlay back.
    func testTabBarHasNoTileHairlineShadowOrBlur() throws {
        let code = try tabBarCode()
        for banned in ["hairline", ".shadow(", "Material", "selectionIndicator", "RoundedRectangle(cornerRadius: Metrics.tile"] {
            XCTAssertFalse(code.contains(banned), "the handoff tab bar has no \(banned)")
        }
        XCTAssertTrue(code.contains(".fill(TitheDark.ground)"), "a solid ground")
    }

    // MARK: - Source-scan helpers (comment-stripped, `HomeScreensPinTests`' technique)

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
