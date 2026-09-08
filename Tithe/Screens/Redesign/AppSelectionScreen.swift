import SwiftUI

// MARK: - AppSelectionScreen
//
// Redesign Phase 2 batch 3 (`_claude_code/screens/02-onboarding.md`, `appSelection` row).
// Uses the shared shell (NOT an "own screen" — spine index 15, the LAST step, gets the
// 16-step progress bar per `00-SHELL.md`'s own acceptance note excluding only
// `manifesto`/`signIn`/`permissions`).
//
// GROUND TRUTH: `Tithe Prototype.dc.html`'s `case 'appSelection'` (line ~1152): `gutter: '24px',
// gap: '20px', headline: 'What gets shielded.', sub: 'These apps close while you reclaim.',
// choices: choiceList(APPS, 'apps', false), footnote: s.apps.length + ' selected', cta:
// 'Continue'`. `APPS` / the `s.apps` default-selection list read directly from that file
// (see `Copy.options`/`Copy.defaultSelection` below).
//
// BOUNDARY (per this batch's dispatch: the FamilyActivityPicker interaction is shipped
// behavior; the visual screen renders the frame's chrome; the picker itself is not
// replaceable): the app's REAL app-selection surface is
// `Tithe/Screens/Screen8_AppSelection.swift`, which presents the iOS system
// `FamilyActivityPicker` via `.familyActivityPicker(isPresented:selection:)`
// (`Screen8_AppSelection.swift:35`), the real enforcement surface a custom grid cannot
// block (that file's own header comment, `Screen8_AppSelection.swift:7-8`). THIS screen does
// NOT open that picker and does NOT touch `FamilyActivitySelection`/`FamilyControls` at all.
//
// 2026-09-08 FD-19: two states; the fixed list is gone; the real picker is presented by
// `RedesignAppSelectionFlow`. `appSelection`'s prototype node became two states in the
// designer's prototype (Task 1 of this plan): a pre-pick "choose" state (headline, extended
// sub, footnote, one "Choose apps" pill) and a post-pick "set" state (headline, sub, two
// record cells — "Apps" / "Categories" — footnote "N selected", "Continue" pill, quiet "Edit
// selection"). This screen renders both from an explicit `AppSelectionScreenState` input; it
// is pure — no `@State`, no fixed eight-app list, no checkable list. The real
// `FamilyActivityPicker` interaction (Task 3 of this plan) drives the state from outside.
//
// 2026-09-08 FINAL-REVIEW WAVE (ruling P8, C1): the two states are NOT one shell rendered
// twice with a different footnote formula — `Tithe Prototype.dc.html:766`'s own `stmt`
// derivation (`!!d.statement || (dark && !hasBlock && !!d.headline)`) computes TRUE for
// `.choose` (no `choices`/`rows`/any of `:756`'s nine `hasBlock` blocks) and FALSE for `.set`
// (its two `rows` make `hasBlock` true) — despite both cases sharing the same `gutter`/`gap`
// keys and neither setting `statement` explicitly. `:868-873` gates FOUR things on that one
// derived flag, not the three this comment used to list: `headGap` (16 stmt / 11 not),
// `subLead` → `.titheLineBox(.subLargeStatement)` (1.5) vs `.subLarge` (1.45), `subMeasure`
// (`.statement` 30ch vs `.standard` 33ch), and — `:127-132`'s `isStatement`/`isTitle`
// branch, gated on the SAME `stmt` flag — the headline itself: 38pt `statementHeadline` /
// `TitheColors.statementInk` for `.choose`, the existing 34pt `headlineBold` / `creamInk` for
// `.set`. This last one was NOT named in the review finding (C1 named only headGap/subLead/
// subMeasure), but a row-band pixel measurement of `reference/appSelection.png` vs
// `reference/appSelectionSet.png` — same literal headline string, "What gets shielded.", in
// both — found the choose-state glyph ink-band 33pt tall against the set-state's 29pt (both
// measured at the reference's own 2x scale), a ~14% size difference that tracks 38pt/34pt
// almost exactly and cannot be explained by `headGap`/`subLead`/`subMeasure` (none of which
// touch the headline). Included here under "apply exactly what the prototype computes for
// each state" (final-review wave brief) rather than left as a second, unreported divergence
// from the same root cause. Sub COLOR (`subInk: stmt ? 0.76 : inkSoft`) is left as `.soft`
// (0.66) for both states, matching the two existing shipped statement screens that also
// leave it there (`ProblemScreen.swift`, `GateScreenTimeScreen.swift`) rather than the one
// that took the 0.76 branch (`ObLapsedScreen`) — an existing, pre-dating inconsistency this
// finding did not flag and this wave does not resolve.
//
// The footnote-to-CTA clearance is ALSO state-dependent, and for a different reason: the CTA
// block below the footnote is one pill only in `.choose` (58pt) but pill + 8pt gap + a 44pt
// quiet "Edit selection" button in `.set` (110pt) — `Metrics.footnoteToCTA` used to be one
// constant (130, sized for `.set`'s taller block) applied to both, which measured ~50pt too
// much clearance in `.choose` and ~22pt too little in `.set` against the reference (landmark
// measurement: footnote-text-bottom to pill-top, both nodes, both PNGs, row-band pixel scan —
// see the final-fix-wave report for the full before/after table). `Metrics.footnoteToCTA(for:)`
// below carries the two measured values instead.
enum AppSelectionScreenState: Equatable {
    case choose
    case set(apps: Int, categories: Int)
}

struct AppSelectionScreen: View {
    var state: AppSelectionScreenState = .choose
    var primaryAction: () -> Void = {}
    var secondaryAction: () -> Void = {}
    var backAction: () -> Void = {}

    static func footnote(for state: AppSelectionScreenState) -> String {
        switch state {
        case .choose: return Copy.chooseFootnote
        case .set(let apps, _): return "\(apps) selected"
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(ground: .dark, contentTop: .standard, gutter: .dense, justify: .top) {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    head
                    if case .set(let apps, let categories) = state {
                        VStack(spacing: Metrics.rowGap) {
                            summaryRow(label: Copy.appsLabel, note: Copy.appsNote, value: "\(apps)")
                            summaryRow(label: Copy.categoriesLabel, note: Copy.categoriesNote, value: "\(categories)")
                        }
                    }
                    Spacer(minLength: 0)
                    Text(Self.footnote(for: state))
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                        .titheLineBox(.subtitleSmall)
                        .padding(.bottom, Metrics.footnoteToCTA(for: state))
                }
            }
            TitheOnboardingSpineChrome(index: 15, backAction: backAction)
            bottomCTA
        }
    }

    private var bottomCTA: some View {
        VStack(spacing: Metrics.ctaGap) {
            TithePillButton(state == .choose ? Copy.chooseCTA : Copy.continueCTA, action: primaryAction)
            if state != .choose {
                GateQuietTextButton(title: Copy.editCTA, action: secondaryAction)
            }
        }
        .padding(.horizontal, TitheGroundScreen<EmptyView>.Metrics.gutterValue(for: .dense))
        .padding(.bottom, TitheSpacing.contentBottom)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
    }

    @ViewBuilder
    private var head: some View {
        // `stmt` (`Tithe Prototype.dc.html:766`) is derived, not chosen — see the type-level
        // 2026-09-08 FINAL-REVIEW WAVE note. `.choose` has no `hasBlock` content (no rows), so
        // it takes the statement branch; `.set`'s two record-cell rows make it non-statement.
        let isStatement = state == .choose
        VStack(alignment: .leading, spacing: isStatement ? Metrics.headGapStatement : Metrics.headGap) {
            Group {
                if isStatement {
                    Text(Copy.headline)
                        .font(TitheTypography.statementHeadline)
                        .tracking(TitheTypography.RedesignTracking.statementHeadline)
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.statementHeadline)
                } else {
                    Text(Copy.headline)
                        .font(TitheTypography.headlineBold)
                        .tracking(TitheTypography.RedesignTracking.headlineBold)
                        .foregroundStyle(TitheColors.creamInk)
                        .titheLineBox(.headlineBold)
                }
            }
            Text(state == .choose ? Copy.chooseSub : Copy.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                .titheLineBox(isStatement ? .subLargeStatement : .subLarge)
                .frame(maxWidth: (isStatement ? TitheSubMeasure.statement : TitheSubMeasure.standard).points, alignment: .leading)
        }
    }

    /// `Tithe Prototype.dc.html` rows grammar (:355-370), same tokens `LinkCheckingScreen`'s
    /// own `InertRow` uses: 16pt vertical / 18pt horizontal padding, `TitheRadius.card` (16)
    /// radius, `TitheOpacity.cellFill` (0.06) fill, `bodyMedium` (Roman 17) label,
    /// `subtitleSmall` faint note. The trailing value is `TitheMicroLabel`'s `.value` variant —
    /// Futura 12pt tracked 0.16em, the primitive's OWN doc comment names it "record-cell
    /// trailing values only" — exactly this row's job, not the `.label` variant (11pt/0.22em).
    private func summaryRow(label: String, note: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(TitheTypography.bodyMedium)
                    .foregroundStyle(TitheColors.creamInk)
                    .titheLineBox(.bodyMedium)
                Text(note)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                    .titheLineBox(.subtitleSmall)
            }
            Spacer(minLength: 0)
            TitheMicroLabel(value, variant: .value, tone: .flat, ink: TitheColors.skye)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 18)
        .background(RoundedRectangle(cornerRadius: TitheRadius.card).fill(TitheColors.creamInk.opacity(TitheOpacity.cellFill)))
    }

    private enum Copy {
        static let headline = "What gets shielded."
        static let sub = "These apps close while you reclaim."
        static let chooseSub = sub + " " + "You choose them from your own phone, in the next step."
        static let chooseFootnote = "Apple shows the list. Tithe only ever sees a count."
        static let chooseCTA = "Choose apps"
        static let continueCTA = "Continue"
        static let editCTA = "Edit selection"
        static let appsLabel = "Apps"
        static let appsNote = "Chosen one by one in the picker."
        static let categoriesLabel = "Categories"
        static let categoriesNote = "Every app in the category, including ones you install later."
    }

    enum Metrics {
        static let gap: CGFloat = 20
        /// `headGap: stmt ? '16px' : '11px'` (`Tithe Prototype.dc.html:870`). `.set` (this
        /// value) is not a statement screen — its rows make `hasBlock` true.
        static let headGap: CGFloat = 11
        /// `.choose` IS a statement screen (no rows) — see the type-level FINAL-REVIEW WAVE
        /// note.
        static let headGapStatement: CGFloat = 16
        static let rowGap: CGFloat = 9
        static let ctaGap: CGFloat = 8

        /// State-dependent clearance from the footnote's own rendered bottom to the CTA
        /// block's top (2026-09-08 final-review wave, ruling P8/C1). Landmark-measured
        /// (row-band pixel scan, footnote-text-bottom to pill-top) against BOTH reference
        /// PNGs at their native 2x scale and converged against the installed build at 3x —
        /// see the final-fix-wave report for the full before/after table. Each value equals
        /// this state's own CTA content height (pill only for `.choose`; pill + `ctaGap` +
        /// the 44pt quiet button for `.set`) plus `ctaPad` (`Tithe Prototype.dc.html:873`:
        /// `stmt ? '0px' : '20px'`), THEN nudged by the measured residual the bottomCTA
        /// overlay's own safe-area/contentBottom framing leaves (the same class of
        /// bundled-render-vs-reference nudge `GateScreenTimeScreen.Metrics.headGap`'s own
        /// note documents) — not a value transcribed from the formula alone.
        static func footnoteToCTA(for state: AppSelectionScreenState) -> CGFloat {
            switch state {
            case .choose: return 79 // pill 58 + ctaPad 0, nudged +21 to the measured reference gap (~24.5pt)
            case .set: return 152   // pill 58 + ctaGap 8 + quiet 44 + ctaPad 20 = 130, nudged +22 to the measured reference gap (~47.5pt)
            }
        }
    }
}

#Preview("appSelection choose") {
    AppSelectionScreen(state: .choose)
}

#Preview("appSelection set") {
    AppSelectionScreen(state: .set(apps: 4, categories: 1))
}
