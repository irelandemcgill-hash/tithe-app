import SwiftUI

// MARK: - CelebrationScreen
//
// Redesign Phase 4 (`_claude_code/screens/04-convergence.md`: `celebration`). Router-only, the
// final screen of the Convergence section: `paywall` → `startingSchedule` → `celebration` →
// `homeIdle`. Statement screen, `back: false` (`Tithe Prototype.dc.html:1279` — literal, not
// inferred), no chrome back button; still shows the shared Tithe mark per `00-SHELL.md`'s
// Chrome table (present on every screen, independent of `back`).
//
// GROUND TRUTH: `Tithe Prototype.dc.html:1279` (`case 'celebration'`), read directly.
//
// PHOTO — `assets/img/woman-lamb-ledge.png`, the SAME source asset `SignInScreen` uses
// (`signInGround-default.imageset`, confirmed identical 1206×798 via `sips`). Registered here
// as a SEPARATE imageset, `celebrationGround-default`, rather than reusing `signInGround-
// default` by name, so each screen's own asset reference stays self-describing.
//
// PAN/ZOOM — checked `.image-slots.state.json` (the same sidecar `signin-crop-diagnosis.md`
// used to derive `signIn`'s own pan formula) for this screen's own slot. `celebration`'s photo
// is set via the generic `photo:` prop, not a hand-authored `<image-slot id="...">` tag, so its
// runtime id follows the shared onboarding template's own pattern
// (`Tithe Prototype.dc.html:79`: `id="onb-{{ node }}"` → `onb-celebration`). NO entry exists
// for `onb-celebration` in the state file (only `signin-bleed`, `signIn`'s own bespoke id, has
// one) — this photo was never panned or zoomed in the design tool, so the runtime default
// applies: `fit=cover`, `s=1`, `x=0`, `y=0` — i.e. plain centered cover-fit, with NO custom
// offset. That is exactly `TitheStatementScreen`'s own default (`photoAlignment: .center`,
// unset), confirmed against `reference/celebration.png` by direct inspection (the woman's face
// sits centered-left the same way a plain `.scaledToFill()` center-crop of this 1206×798 source
// against a 402×874 frame would land it — no visible right-pan the way `signIn`'s reference
// shows). No bespoke offset math needed or added here, unlike `SignInScreen`.
//
// SUB LINE / NO-DRAFT VARIANT — `startHour` is the hour (24h-style int, "7" for the frame's own
// "at 7") the member starts reclaiming tomorrow, meant to be read off the FIRST row of their
// `startingSchedule` draft. `04-convergence.md` does not itself write a no-draft variant for
// THIS screen — this is an interpretive decision, not a literal quote, following the section's
// own `startingSchedule` acceptance line ("'Start from nothing' produces an empty schedule
// rather than a zero-filled one") and CLAUDE.md's redesign rule 8 ("Do not fill an empty module
// with zeros or a placeholder") to their logical conclusion for this screen: `startHour == nil`
// drops the sub line entirely rather than showing a fabricated or zeroed hour. Flagged for
// founder confirmation in the phase report — the frame itself only shows the drafted-schedule
// state.
struct CelebrationScreen: View {
    var startHour: Int?
    var primaryAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {
            TitheStatementScreen(photo: "celebrationGround-default") {
                VStack(alignment: .leading, spacing: Metrics.gap) {
                    VStack(alignment: .leading, spacing: Metrics.headGap) {
                        Text(Copy.headline)
                            .font(TitheTypography.statementHeadline)
                            .tracking(TitheTypography.RedesignTracking.statementHeadline)
                            .foregroundStyle(TitheColors.statementInk)
                            .titheLineBox(.statementHeadline)
                        if let startHour {
                            Text(Copy.sub(hour: startHour))
                                .font(TitheTypography.subLarge)
                                .tracking(TitheTypography.RedesignTracking.subLarge)
                                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.statementSub))
                                .titheLineBox(.subLargeStatement)
                                // `Tithe Prototype.dc.html:869` gives the sub a measure:
                                // `subMeasure: stmt ? '30ch' : (centeredFlow ? '28ch' :
                                // '33ch')`. `case 'celebration'` sets `statement: true`.
                                .frame(maxWidth: TitheSubMeasure.statement.points, alignment: .leading)
                        }
                    }
                    TithePillButton(Copy.cta, action: primaryAction)
                }
            }
            TitheOnboardingSpineChrome(index: nil, showBack: false)
        }
    }

    private enum Copy {
        static let headline = "Your time is your own again."
        static func sub(hour: Int) -> String { "You start reclaiming tomorrow at \(hour)." }
        static let cta = "Enter Tithe"
    }

    private enum Metrics {
        static let gap: CGFloat = 30 // "Gap 30" (04-convergence.md, statement default)
        static let headGap: CGFloat = 16 // "Head block: gap 16 statement" (00-SHELL.md)
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
    }
}

#Preview("celebration — with draft") {
    CelebrationScreen(startHour: 7)
}

#Preview("celebration — no draft") {
    CelebrationScreen(startHour: nil)
}
