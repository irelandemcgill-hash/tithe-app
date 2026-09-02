import SwiftUI

// MARK: - GateScreenTimeScreen
//
// Redesign Phase 1 (`_claude_code/screens/01-cold-start.md`, `gateScreenTime` row). Shared-shell
// STATE screen (not an alert): where Home resolves when Family Controls authorization is missing
// or revoked (`HomeState.shieldFailure`). This file builds the VISUAL screen only, reachable via
// the DEBUG router (`-titheScreen gateScreenTime`) — see the BOUNDARY note below for why
// production `HomeView` is not repointed to it in this task.
//
// GROUND TRUTH: `Flow - Cold Start.dc.html` imports `Tithe Prototype` node `gateScreenTime` →
// `Tithe Prototype.dc.html`'s `def(node)` switch, `case 'gateScreenTime'` (ground `#1E1515`,
// `back: false`, headline/sub/cta/secondaryLabel — all copy strings below are byte-verbatim from
// that case). `reference/gateScreenTime.png` is the captured target; every geometry value below
// was measured directly against it (pixelmatch row-scan, not eyeballed) — see the report for the
// measurement transcript.
//
// STRUCTURAL DIVERGENCE (reported, not resolved) — `00-SHELL.md`'s generic content-region rule
// gives non-statement screens `contentTop: 124` with the CTA block pushed down by its own
// `margin-top: auto`. A row-by-row pixel scan of `reference/gateScreenTime.png` puts the
// headline's own top at measured y≈522pt (2x-scaled source measured at row 1044px → 522pt),
// nowhere near 124 (default) or 583 ("low") — the whole Head+CTA group reads as ONE unit packed
// against the content region's bottom edge, not a top-pinned Head with only the CTA auto-pushed.
// Built here as `TitheGroundScreen(justify: .bottom)` (an existing `TitheGroundScreen.Justify`
// case, not a new one) with Head and the CTA stack as ordinary VStack siblings — matches the
// measured behavior; 00-SHELL's generic top-pin/auto-margin description does not cover this
// screen's actual layout.
struct GateScreenTimeScreen: View {
    var primaryAction: () -> Void = {}
    var secondaryAction: () -> Void = {}

    var body: some View {
        // ZStack + a trailing `.ignoresSafeArea()` on the WHOLE stack — the same pattern
        // `HomeIdleScreen` uses for its own top-pinned chrome — rather than `.overlay()`
        // modifier-chaining, which measured wrong here (iteration 2: `.ignoresSafeArea()`
        // placed between `TitheGroundScreen` and `.overlay(alignment: .top)` did NOT expand
        // the overlay's anchor past the safe area — the mark still measured at y≈132pt instead
        // of the intended 70pt, a ~60pt offset matching the safe-area inset almost exactly).
        // Verified fixed in iteration 3 (see the Phase 1 report's transcript).
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, justify: .bottom) {
                VStack(alignment: .leading, spacing: Metrics.headToCTAGap) {
                    head
                    ctaStack
                }
            }
            // The shared-shell chrome's "Tithe mark, centered, top 70, 42×26" (`00-SHELL.md`'s
            // Chrome table) — HomeIdleScreen omits this (Home's own Act I intentionally
            // simplifies it, per that screen's own divergence note), but this screen's reference
            // shows it plainly. Reuses the app's existing, already-registered `Monogram`
            // asset-cropping component (`AppControls.swift`) rather than a third re-implementation
            // of the same 1080-square-canvas crop technique (`SplashView.CroppedBrandAsset` is
            // the second) — same official SVG (`Monogram` = LOGO-08.svg), never redrawn.
            //
            // COLOR DIVERGENCE (reported, not resolved): 00-SHELL's Chrome table names the mark's
            // ink as "markInk" — a token that does not exist anywhere in `02-TOKENS.md` or
            // `TitheDesignSystem.swift`. Sampling the reference PNG's most-opaque mark pixel
            // ((156,186,214), rows 144-195px) and reverse-compositing over the `#1E1515` ground
            // matches `TitheColors.skye` (#A8C8E6) at 0.92 opacity almost exactly (predicted
            // (157,186,213) vs measured (156,186,214)) — the same skye tint (and the same 0.92
            // wordmark-style opacity) `SplashView` already uses for its own lockup, per that
            // file's own "BOARD value" note. Implemented as skye/0.92, ground truth wins.
            Monogram(color: TitheColors.skye.opacity(Metrics.markOpacity), height: Metrics.markHeight)
                .padding(.top, Metrics.markTop)
                .accessibilityHidden(true)
        }
        .ignoresSafeArea()
    }

    // MARK: - Head (headline + sub; no eyebrow — "the screen states the condition")

    private var head: some View {
        VStack(alignment: .leading, spacing: Metrics.headGap) {
            Text(Copy.headline)
                .font(TitheTypography.headlineBold)
                .tracking(TitheTypography.RedesignTracking.headlineBold)
                .lineSpacing(Metrics.headlineLineSpacing)
                .multilineTextAlignment(.leading)
                .foregroundStyle(TitheColors.creamInk)
            Text(Copy.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .lineSpacing(Metrics.subLineSpacing)
                .multilineTextAlignment(.leading)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
        }
    }

    // MARK: - CTA stack (primary pill + the shared shell's own quiet text button)

    private var ctaStack: some View {
        VStack(spacing: Metrics.ctaGap) {
            TithePillButton(Copy.primaryCTA, action: primaryAction)
            GateQuietTextButton(title: Copy.secondaryCTA, action: secondaryAction)
        }
    }

    // MARK: - Copy (verbatim — `Tithe Prototype.dc.html`'s `case 'gateScreenTime'`)

    private enum Copy {
        static let headline = "Screen Time access was turned off."
        static let sub = "Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on."
        static let primaryCTA = "Open Settings"
        static let secondaryCTA = "Not now"
    }

    // MARK: - Metrics — `00-SHELL.md`'s Chrome table + Head/CTA-block geometry, nudged where the
    // reference measurement (this file's header note) diverged from the generic rule.
    private enum Metrics {
        // Chrome — Tithe mark: "centered, top 70, 42×26."
        static let markTop: CGFloat = 70
        static let markHeight: CGFloat = 26 // width derives from the asset's own 504:310 aspect (≈42pt)
        static let markOpacity: Double = 0.92

        // Head block: "gap 16 statement / gap 11 otherwise" (00-SHELL's literal spec value).
        // MEASURED DIVERGENCE (iteration 4, row-band scan of both PNGs — see the Phase 1
        // report's transcript): with headGap at the literal 11, the head→sub gap measured
        // 18.7pt against the reference's own 28.5pt — a 9.8pt shortfall that does not close via
        // line-height tuning (that's a separate, already-converged knob; see
        // headlineLineSpacing/subLineSpacing below). Nudged empirically to close the gap,
        // mirroring HomeIdleScreen's own iteration-6 precedent (Metrics.heroGap) for the same
        // class of bundled-font-vs-capture-browser leading mismatch.
        static let headGap: CGFloat = 21
        // Line-height nudges (iteration 2): the bundled fonts' own natural leading under-shoots
        // the CSS line-height multiples (34pt/1.10, 19pt/1.45) the same way Task 6 found for
        // HomeIdleScreen's headline. `.lineSpacing()` adds the measured shortfall; both
        // converged within ~1pt of the reference's own line pitch by iteration 3.
        static let headlineLineSpacing: CGFloat = 5  // target pitch ≈39.5pt vs measured 34.6pt (pre-fix)
        static let subLineSpacing: CGFloat = 10      // target pitch ≈29pt vs measured 23.3pt (pre-fix)

        // Head → CTA: see the STRUCTURAL DIVERGENCE note above — this screen's CTA is not
        // separately auto-margined; the whole Head+CTA group is one bottom-packed unit. Literal
        // spec value is 28 ("28 otherwise," 00-SHELL's content region table); measured (iteration
        // 4) sub→CTA gap shortfall of 7.7pt against the reference, nudged the same way as headGap.
        static let headToCTAGap: CGFloat = 36

        // CTA block: "gap: 8."
        static let ctaGap: CGFloat = 8
    }
}

/// The shared shell's OWN secondary-CTA grammar (`00-SHELL.md`'s CTA block: "secondary: height
/// 44, padding 0 18, transparent, Roman 16, line 1.45, ink inkSoft") — a plain text tap target,
/// not `TithePillButton` (which is always a 58pt Capsule with a fill/border, per its own primitive
/// contract). Local to this file pending a design-system-owner decision on promoting it — every
/// non-statement shared-shell screen with a "skip/not now/maybe later" secondary CTA uses this
/// same grammar, so it is a strong future-primitive candidate, but that promotion is out of this
/// task's scope.
private struct GateQuietTextButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                .frame(height: Metrics.height)
                .padding(.horizontal, Metrics.horizontalPadding)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    private enum Metrics {
        static let height: CGFloat = 44
        static let horizontalPadding: CGFloat = 18
    }
}

#Preview("gateScreenTime") {
    GateScreenTimeScreen()
}
