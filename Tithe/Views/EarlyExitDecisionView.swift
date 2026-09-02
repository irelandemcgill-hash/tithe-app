import SwiftUI

// MARK: - EarlyExitDecisionView (exitPending — core-loop rebuild Task 10,
// spec §4.6, gate 2 of the three-gate exit chain)
//
// Shown when `SessionService.phase == .earlyExitPending` — reached from
// `ActiveSessionView`'s "End now" (via `CommitUnlockView`, gate 1) or the
// dial's own earlier "Step away" path. Body fully replaced this task (file
// reused, per the plan's own framing) — the prior cream-ground "13 Exit
// warning" (SlideToAct + oxblood consequence phrase) is gone; this is the
// dark exit-chain screen the spec locks instead.
//
// Two ways off this screen, and only these two — no back gesture, no third
// control:
//   - Filled "Keep going" → `sessionService.reapplyShields()`, resuming the
//     session exactly as the prior implementation's "Keep going" did.
//   - `HoldToConfirm` ("Hold to step away", 900ms) → fires
//     `sessionService.confirmEarlyExit()` — the SAME call the prior
//     SlideToAct's `onStepAway` made, so the routing it owns is untouched:
//     wellbeing → `.fitnessExitDecision`, everything else → the money gate,
//     `.earlyExitConfirm` (`ExitConfirmView`, spec §4.7). Neither branch is
//     reimplemented here — `SessionService` still decides it.
struct EarlyExitDecisionView: View {

    @EnvironmentObject var sessionService: SessionService

    /// The hold gate's duration — spec §4.6 locks this at 900ms (the
    /// WRITTEN spec; the prototype's own ~1,350ms is drift, per the plan's
    /// §3 controller ruling). Named and exposed (rather than an inline
    /// `0.9` at the call site) so `CoreLoopCopyTests` can source-scan this
    /// exact declaration as its view-config pin — the mutant this task's
    /// brief calls out (900ms → 300ms) changes THIS literal, so the pin
    /// dies the moment the wiring drifts from the spec's own number.
    static let holdToStepAwayDuration: Double = 0.9

    var body: some View {
        ZStack {
            TitheDark.gateGround.ignoresSafeArea()
            ExitGateGrain()

            ExitGateBody {
                heroBlock
            } headline: {
                headlineText
            } controls: {
                controls
            }
        }
        .showThirds()
    }

    // Font retargeted `statement38` -> `title34Bold` (Task 18 review fix
    // round, Finding 1, 2026-09-01): verified directly against this
    // screen's own node (`node-exitPending.html` data-dc-tpl="79",
    // `font-weight:700;font-size:34px;letter-spacing:-0.03em`) — a real,
    // previously-unflagged weight-and-size defect (shipped 38px/regular/
    // untracked vs the node's 34px/700/-0.03em), the identical defect
    // class Task 18(a) found for sessionComplete's headline.
    private var headlineText: some View {
        Text(CopyBank.ExitPending.headline)
            .font(TitheType.title34Bold)
            .tracking(TitheType.Tracking.exitPendingHeadline34)
            .foregroundColor(TitheDark.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 320)
    }

    // MARK: - Hero block (time left + eyebrow, spec §4.6 / plan §3)
    //
    // "Time left" reads live off `sessionService.remainingSeconds` —
    // `@Published`, already ticking for the active session this screen sits
    // on top of (the same source the prior implementation's "X minutes
    // left." used) — through the SAME `TitheType.fmtDur` formatter
    // `CommitUnlockView`'s own elapsed figure renders through, so "2h 7m" /
    // "45m" reads identically to every other duration figure in this dark
    // type scale.
    private var heroBlock: some View {
        VStack(spacing: 12) {
            Text(TitheType.fmtDur(max(0, sessionService.remainingSeconds)))
                .font(TitheType.display68)
                .tracking(TitheType.Tracking.display68)
                .monospacedDigit()
                .foregroundColor(TitheDark.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            Text(CopyBank.ExitPending.stillYoursEyebrow)
                .textCase(.uppercase)
                .font(TitheType.eyebrow11)
                .tracking(TitheType.Tracking.eyebrow11)
                .foregroundColor(TitheDark.ink.opacity(0.52))
        }
        // One accessible element ("2h 7m, still yours") — same posture
        // `CommitUnlockView.heroBlock` already takes for its own eyebrow/
        // value pairing.
        .accessibilityElement(children: .combine)
    }

    // MARK: - Controls (spec §4.6)
    //
    // The filled "Keep going" CTA renders sentence case (NOT
    // `.textCase(.uppercase)`) — Task 17 §L.1(d), 2026-09-01: the one CTA
    // in the exit-chain family the 2026-08-30 sentence-case fix-wave missed
    // (`ExitConfirmView.swift`'s own doc comment on its `controls` names
    // that wave; this view carried no equivalent comment, confirming the
    // miss). Matches `ExitConfirmView.controls`'s primary button exactly:
    // no `.textCase(.uppercase)`, no `.tracking(TitheType.Tracking.
    // ctaLabel15)` (that uppercase-tracking value, specifically — see
    // `ctaLabel17` below), `minHeight: 58` (was 60). No `CopyBank` string
    // changed — `CopyBank.ExitPending.keepGoingCTA` ("Keep going") was
    // already correct; this is rendering-only, same class of fix as
    // `ExitConfirmView`'s own.
    //
    // Font retargeted `ctaLabel15` -> `ctaLabel17` (Task 18(b), §L.1/§L.2,
    // 2026-09-01): a primary filled pill, the node's own 17px/700/0.02em
    // CTA grammar (`node-exitPending.html` data-dc-tpl="253", "Keep
    // going").

    private var controls: some View {
        VStack(spacing: 10) {
            Button {
                TitheHaptics.tap()
                sessionService.reapplyShields()
            } label: {
                Text(CopyBank.ExitPending.keepGoingCTA)
                    .font(TitheType.ctaLabel17)
                    .tracking(TitheType.Tracking.ctaLabel17)
                    .foregroundColor(TitheDark.inkOnBlue)
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .background(TitheDark.blue, in: Capsule())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
            .accessibilityHint("Resumes the session")

            HoldToConfirm(
                label: CopyBank.ExitPending.holdToStepAwayLabel,
                duration: Self.holdToStepAwayDuration
            ) {
                // No extra haptic call here — `HoldToConfirm.fire()` already
                // plays `.holdComplete` (the dedicated "hold gesture reached
                // its threshold" event, spec §5) the instant it calls this
                // closure. Stacking `.gateCross` on top would blur the two
                // deliberately distinct events the haptic vocabulary sets up.
                sessionService.confirmEarlyExit()
            }
            .accessibilityHint("Ends your session early")
        }
    }
}

// MARK: - Preview

#Preview {
    EarlyExitDecisionView()
        .environmentObject(SessionService())
}

// MARK: - Shared exit-gate plumbing (spec §4.6/§4.7, §3 — Task 10)
//
// `ExitPending` and `ExitConfirm` are the same visual family (flat
// `#1E1515`, identical grain treatment, identical "figure/eyebrow block
// pinned to the upper thirds line" geometry) — the two structs below are
// defined once here and consumed by BOTH `EarlyExitDecisionView.swift` (this
// file) and `ExitConfirmView.swift`, rather than duplicated, since every
// value they carry is the one spec §4.6/§4.7 states for both screens
// identically. Kept in this file (not a new file) — Task 10 touches exactly
// these two views plus CopyBank; splitting a third shared file out is more
// ceremony than two small internal types warrant (YAGNI).

/// Grain overlay for the exit chain's money/time gates — spec §4.6/§4.7:
/// "grain 0.055 soft-light". Same seamless `SuedeGrain` tile the splash/
/// permissions/manifesto surfaces already use (`ManifestoView.grain`,
/// `PermissionsSequenceView.grain`), reused rather than re-authored — only
/// the opacity/blend mode are THIS pair's own spec'd values. The 180pt tile
/// size is a judgment call (no comp node ships for these two screens to
/// measure against — see the file's own header), matching
/// `ManifestoView`'s own choice for the same asset.
struct ExitGateGrain: View {
    private static let tile: CGFloat = 180
    private static let tileNative: CGFloat = 220
    private static let opacity: Double = 0.055

    var body: some View {
        GeometryReader { geo in
            let scale = Self.tile / Self.tileNative
            Image("SuedeGrain")
                .resizable(resizingMode: .tile)
                .frame(width: geo.size.width / scale, height: geo.size.height / scale)
                .scaleEffect(scale, anchor: .topLeading)
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                .clipped()
        }
        .opacity(Self.opacity)
        .blendMode(.softLight)
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The exit chain's shared vertical anchor — plan §3's "Thirds win over
/// drift" controller ruling: exitPending/exitConfirm position their hero
/// figure block so its OWN midpoint lands on `Thirds.upper`, expressed as a
/// fraction of the screen's own measured height (never a hardcoded pixel —
/// spec §8's refusal), so the line holds proportionally across device
/// sizes rather than reproducing one device's absolute offset.
///
/// `heroHalfHeight` is the spec's own arithmetic, restated: §3 places
/// content at "contentTop 245" specifically so the hero's midpoint sits on
/// the 291pt thirds line on the 874pt reference frame — `291 - 245 = 46`,
/// the half-block offset needed to turn "top of content" into "midpoint of
/// the block starting there." This is that same 46pt offset, applied
/// against the live screen height instead of the fixed reference frame.
enum ExitGateLayout {
    static let heroHalfHeight: CGFloat = 46

    /// The spacer height to place before the hero block so its midpoint
    /// lands on `Thirds.upper` of `screenHeight`. Clamped to never go
    /// negative (a screen shorter than the reference frame — an unusually
    /// compact device or an AX-collapsed layout — simply pins the hero to
    /// the top rather than pushing it off-screen).
    static func topGap(screenHeight: CGFloat) -> CGFloat {
        max(0, screenHeight * Thirds.upper - heroHalfHeight)
    }
}

/// Shared exit-gate body scaffold — the thirds-positioned figure layout at
/// standard Dynamic Type sizes; a scrolling fallback at ACCESSIBILITY sizes
/// so the figure, headline, and BOTH actions stay reachable even when
/// Dynamic Type pushes their combined height past the viewport.
///
/// Restores the guarantee the pre-rebuild `ExitConfirmView`'s own AX5
/// `ScrollView` carried (2026-07-06 QA finding: "at AX5 the fixed layout
/// clipped BOTH actions off-screen — a member at the largest type size
/// could neither confirm nor decline on the money screen") — a fixed
/// `VStack` of `Spacer`s (this task's own first pass at both screens) is
/// EXACTLY the shape that produced that bug: at AX sizes the hero figure,
/// headline, and controls all grow well past a `GeometryReader`'s measured
/// height, and a plain `VStack` neither scrolls nor shrinks to compensate —
/// it clips silently. Shared here (rather than reimplemented per screen)
/// since both exit gates need the identical fallback.
///
/// `minHeight: geo.size.height` on the accessibility branch mirrors the old
/// view's own comment: it pins the content to the viewport when it
/// happens to fit, and simply lets it scroll past when it doesn't —
/// `scrollBounceBehavior(.basedOnSize)` keeps a short AX layout from
/// bouncing like a much longer one would.
struct ExitGateBody<Hero: View, Headline: View, Controls: View>: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let hero: Hero
    let headline: Headline
    let controls: Controls

    init(@ViewBuilder hero: () -> Hero, @ViewBuilder headline: () -> Headline, @ViewBuilder controls: () -> Controls) {
        self.hero = hero()
        self.headline = headline()
        self.controls = controls()
    }

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            accessibilityLayout
        } else {
            standardLayout
        }
    }

    // MARK: - Standard layout (thirds-positioned, spec §4.6/§4.7 / plan §3)

    private var standardLayout: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                Spacer().frame(height: ExitGateLayout.topGap(screenHeight: geo.size.height))

                hero

                Spacer().frame(height: 44)

                headline

                Spacer() // the spring — pushes the controls to the bottom

                controls
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 32)
        .padding(.bottom, 34)
    }

    // MARK: - Accessibility-size fallback (AX5 reachability)

    private var accessibilityLayout: some View {
        GeometryReader { geo in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    hero

                    Spacer().frame(height: 32)

                    headline

                    Spacer().frame(height: 32)

                    controls
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: geo.size.height)
                .padding(.horizontal, 32)
                .padding(.vertical, 34)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}
