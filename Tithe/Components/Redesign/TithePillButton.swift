import SwiftUI

// MARK: - TithePillButton
//
// Redesign primitive #1 (`_claude_code/03-PRIMITIVES.md` §1, fill/ink table
// `02-TOKENS.md` §5). The one CTA shape in the redesign — every button is a
// Capsule, 58pt tall, sentence-case label. Disabled buttons stay VISIBLE and
// DEAD (several screens rely on an inert CTA before a choice is made) — never
// hide a disabled CTA.
struct TithePillButton: View {

    /// The five button styles the fill/ink table (`02-TOKENS.md` §5) names,
    /// plus one the table does not:
    ///
    /// `cream` — a `statementInk` (`#F5F1EA`) fill with `espressoDeep`
    /// (`#1E1515`) ink. `02-TOKENS.md` §5 lists only skye/clear fills, but
    /// `SetTermsADark.dc.html:388-389` computes the terms builder's CTA as
    /// `btnBg = bgIsDark ? '#F5F1EA' : '#1E1515'` with `btnFg` its contrast —
    /// so on the dark terms ground the pill is CREAM, not skye, and
    /// `reference/sessionSetup.png` / `reference/sessionSetupDark.png` both
    /// show it. Added Phase 6 as an "add the parameter" case (a sixth row on
    /// the fill/ink table), REPORTED as a token-table gap rather than resolved
    /// in the doc. Every other geometry stays identical.
    /// Phase 9 adds one more row the §5 table does not carry:
    ///
    /// `gated` — the INERT primary. `Tithe Habits.dc.html:499-501` computes a
    /// blocked quiz CTA as `ctaBg: t.cellBgAlt` (ink @ 0.10) with
    /// `ctaInk: t.inkQuiet` (ink @ 0.55) and `cursor:default`, and `:494-496`
    /// / `:483-485` compute the same pair for `habCustom`'s empty field and
    /// `habHold`'s outstanding count. Kept as its own style (never collapsed into `.primary`)
    /// because a `.gated` pill's own action is a no-op by construction and it keeps
    /// 03-PRIMITIVES §1's rule that a dead CTA stays visible and never hides — a disabled
    /// `.primary`/`.cream` still carries a real `action` a member could tap once re-enabled.
    ///
    /// DATED CORRECTION (2026-09-20, U-9 correction): this used to say the primitive's own
    /// `enabled: false` path draws "a DIFFERENT treatment" (a dimmed skye/cream fill and ink) —
    /// true when written, no longer true. A withdrawn first U-9 fix (dim the fill, keep the ink
    /// full) computed to ~2.4-2.7:1, short of AA; `fill(for:enabled:)`/`ink(for:enabled:)` below
    /// now give a disabled `.primary`/`.cream` EXACTLY `.gated`'s own fill and ink — one disabled
    /// look in the app, not two. REPORTED as a §5 table gap either way.
    enum Style {
        case primary, quiet, outlineDark, outlineLight, destructive, cream, gated
        /// Phase 9b — the Worthy Habits outline pill ("Add a habit" `:166`,
        /// "Try again" `:287`). `outlineDark`'s border is `TitheOpacity.light`
        /// (0.15, the hairline rung); these two draw `border:1px solid
        /// {{ rail }}`, which `Tithe Habits.dc.html:393` resolves to ink @
        /// **0.30**. Its own case rather than a re-pointed `outlineDark`, so
        /// no screen outside this section moves.
        case outlineHabits
        /// The same pill on the paper ground — `THEME.paper`'s `ink`
        /// (`#2B1F14`, NOT `espressoDeep`, which is what `outlineLight`
        /// carries) over `rail` at 0.28.
        case outlineHabitsPaper
        /// Handoff surface grammar 1 (`Playbook.md`): "Glass blue … the member acts. Primary
        /// pills". `TitheDark.glassFill` under a 1.5pt `glassStroke`, cream label, 56pt tall
        /// (README: "Pill height 56px"). Disabled keeps the glass and drops the label to 55%
        /// (board G2e: "disabled at 55% until the register says ok"). Added 2026-09-28 for the
        /// email sheet; step 2 reuses it.
        case glass
        /// Handoff surface grammar 3: "Quiet tone (cream 8%, no stroke): step away", and the
        /// quiet pills beneath a glass one (G2 "Sign in with email").
        case quietTone
    }

    let title: String
    var style: Style = .primary
    var enabled: Bool = true
    /// `nil` = full width. `TitheLayout.shieldCTAWidth` (272) for the Shield
    /// panel's sanctioned exception — never hardcode 272 at the call site.
    var width: CGFloat? = nil
    /// PER-NODE BORDER ALPHA (Phase 10 Task 0(b)).
    ///
    /// `02-TOKENS.md §5` gives one number for the outline-on-dark pill: "1pt
    /// `creamInk` @ 0.15". **The markup is not one number.** A census of every
    /// `border-radius:999px` pill carrying a `border:1px solid` across the ten
    /// live `.dc.html` sources finds FIVE distinct alphas on the same nominal
    /// style:
    ///
    /// | Source | Node | Border |
    /// |---|---|---|
    /// | `Tithe Tabs.dc.html:1023` (`hairline`) | the four degraded tab states | 0.15 |
    /// | `Tithe Tabs.dc.html:190` | `obVerified` "Done" | **0.40** |
    /// | `Tithe Tabs.dc.html:218` | `homeUnreadable` "Try again" | **0.40** |
    /// | `Tithe Manifesto.dc.html:128` | manifesto beats 1-4 "Continue" | **0.55** |
    /// | `Tithe Sign In.dc.html:102` | `signIn` "Create an account" | 0.62 |
    /// | `Tithe Habits.dc.html:166` / `:288` (`rail`) | "Add a habit" / "Try again" | 0.30 |
    ///
    /// Only 0.15 is the token table's. Phase 9b fixed the Habits pair by
    /// minting two styles, because those also change the INK; where only the
    /// alpha differs, a style per node would be six styles for one number, so
    /// this is a parameter instead. `nil` means "use the style's own table
    /// value" — the default stays 02-TOKENS §5 and no unlisted call site moves.
    ///
    /// REPORTED, NOT RESOLVED: the §5 gap itself. The table names one alpha
    /// where the prototypes draw five.
    var borderAlpha: Double? = nil

    /// Fix plan A, Task 1 (gap-audit row A2, ruling A-3). The acknowledgement law, ratified as
    /// FD-67 (`research/2026-09-15-loved-products/law-amendments.md` §2): every act is
    /// acknowledged at once and quietly. Ecosystem pass 1 (`S1-onboarding.md` F2, independently
    /// verified) found ZERO `TitheHaptics` sites across the 23 redesign onboarding screens
    /// against the shipped route's own (`Screen6_Redirect.swift:87,196,330,351,481,514`,
    /// `Screen9_Amount.swift:92`), so the fix lands HERE rather than at ~66 call sites: this is
    /// the one CTA shape in the redesign, so covering it covers every CTA once.
    ///
    /// `.action` is `TitheHaptics.Feel.action` — "a primary action / advancing the flow", a
    /// `.medium` impact. It marks the act; it never celebrates it (no `.success` rung here).
    ///
    /// `.none` is the OPT-OUT, for the call sites whose own closure already plays a haptic on the
    /// same tap. A default of `.action` means a NEW screen is acknowledged by construction; a
    /// caller has to say otherwise.
    ///
    /// CORRECTED 2026-09-16 (whole-plan fix wave, ruling W-4). This named "the three call sites"
    /// and listed Task 1's three. Ruling R-Y added three more the same day (the `startReclaiming`
    /// pills, whose closure is `HomeView.beginSetupFlow`, which plays `TitheHaptics.action()`),
    /// and the count has been wrong since. Enumerated rather than counted in prose, so the next
    /// addition has a list to join — EIGHT pill sites, by `grep -rn 'haptic: .none' Tithe/`
    /// (DATED CORRECTION 2026-09-30, step 3 merge: the setup branch's S5 dropped `ShieldScreen`'s
    /// "Stay focused" pill, `RedesignHomeScreen.startReclaiming` draws three pills since step 2
    /// Task 11, and the exits branch's E1 "End now" joined, step 3 Task 9; was SEVEN):
    ///
    /// | site | the closure's own haptic |
    /// |---|---|
    /// | `ExitConfirmScreen.moveAction` (`SessionExitScreens.swift`) | `RedesignExitChain.confirm`'s `moneyConfirm()` |
    /// | `FulfillScreen.transferAction` (`ObligationScreens.swift`) | `RedesignFulfillFlow.claim`'s `action()` |
    /// | `StartingScheduleScreen.primaryAction` | the onboarding container's `ScheduleWriter` `commit()` |
    /// | `RedesignHomeScreen.startReclaiming` ×3 (`HomeScreen.swift`, the idle, empty and upcoming blocks) | `HomeView.beginSetupFlow`'s `action()` |
    /// | `HomeIdleScreen.startReclaiming` | the same closure, one hop through `RedesignHomeActions` |
    /// | `CommitUnlockScreen.endNowAction` (step 3, Task 9 fix: E1's quiet-tone pill, was a quiet link) | `RedesignExitChain.unlock`'s `gateCross()` |
    ///
    /// The count is pinned, not just written down:
    /// `RedesignFixPlanAPinTests.testNoIntegrationHapticReachesAPillWithoutOptingOut` resolves
    /// the suppliers by call graph and asserts eight opted-out pill sites (five resolved
    /// consumers, one of them drawing three pills, plus the two-hop `ScheduleWriter` one it names
    /// by hand).
    ///
    /// `TitheQuietLink` carries the SAME `haptic: .none` shape (ruling R-A) and has one opt-out
    /// of its own, `FulfillScreen.attestAction` (E1's `endNowAction` moved to the pill table on
    /// 2026-09-30, step 3 Task 9 fix). It is the link's, not the pill's; named here because a
    /// `grep` is how the next reader will count.
    enum Haptic { case action, none }
    var haptic: Haptic = .action

    /// U-10 (UX audit group 3, PROPOSAL 2026-09-20). "Slow looks the same as broken": every
    /// StoreKit and bank wait rendered only as a disabled pill, with the same look a dead CTA
    /// gets. `true` keeps the fill at FULL strength (never the `enabled: false` dim — the whole
    /// point is that "working" reads differently from "gated"), swaps the label for the same
    /// `ProgressView` treatment `SignInScreen`'s Apple button already uses, and blocks taps.
    /// Defaulted `false` so every existing call site is byte-identical.
    var isWorking: Bool = false

    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPressed = false

    init(
        _ title: String,
        style: Style = .primary,
        enabled: Bool = true,
        width: CGFloat? = nil,
        borderAlpha: Double? = nil,
        haptic: Haptic = .action,
        isWorking: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.enabled = enabled
        self.width = width
        self.borderAlpha = borderAlpha
        self.haptic = haptic
        self.isWorking = isWorking
        self.action = action
    }

    var body: some View {
        Button(action: handleTap) {
            Group {
                if isWorking {
                    // SignInScreen.swift's own Apple-button treatment, reused verbatim: a
                    // CircularProgressViewStyle tinted from the style's own (full-strength) ink —
                    // no new token, system-animated so Reduce Motion is honoured for free.
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Metrics.ink(for: style, enabled: true)))
                } else {
                    Text(title)
                        .font(TitheTypography.ctaLabel)
                        .tracking(TitheTypography.RedesignTracking.ctaLabel)
                        .lineLimit(1)
                        // The CTA label's own 02-TOKENS §3 line box (17 x 1.20 =
                        // 20.4pt). It sits INSIDE the pill's fixed `Metrics.height`
                        // (58, 02-TOKENS §4), which dominates it — so this is a no-op
                        // on the pill's geometry and is here only so the label is not
                        // the one redesign `Text` in the tree without its role's box.
                        // Placement is load-bearing: applied AFTER `.frame(height:)`
                        // it would add 3.4pt of padding OUTSIDE the capsule and make
                        // every screen with a CTA 3.4pt taller. Measured that way
                        // first, this round, and moved here.
                        .titheLineBox(.ctaLabel)
                }
            }
            .frame(maxWidth: width == nil ? .infinity : nil)
            .frame(width: width, height: Metrics.height(for: style))
            .foregroundStyle(Metrics.ink(for: style, enabled: isWorking ? true : enabled))
            .background(Metrics.fill(for: style, enabled: isWorking ? true : enabled))
            .overlay(
                Metrics.shape
                    .stroke(
                        Metrics.borderColorResolved(for: style, alpha: borderAlpha),
                        lineWidth: Metrics.borderWidth(for: style)
                    )
            )
            .clipShape(Metrics.shape)
            // "Press: brightness(0.96) + 1pt downward settle, 140ms
            // ease-out." `TitheButtonMotion.pressBrightness`'s own doc
            // comment says it is "passed to SwiftUI's `.brightness()`"
            // directly — consumed literally here, not as a computed delta.
            .brightness(isPressed ? TitheButtonMotion.pressBrightness - 1 : 0)
            .offset(y: isPressed ? TitheButtonMotion.pressSettle : 0)
        }
        // Step 2, Task 10 (carried from Task 8, round 2): NOT `.plain`. `.plain` dims a disabled
        // label on its own, on top of the disabled ink this component already draws
        // (`Metrics.ink(for:enabled:)`), so a disabled glass pill's 55% label rendered at about 28%
        // (measured on G2e's Continue) and every other disabled style dimmed twice too. This style
        // draws the label exactly as the component built it; `.disabled(!enabled)` below still
        // makes the button inert. Pinned by rendering, `TithePrimitivesPinTests
        // .testADisabledGlassPillLabelHoldsTheFiftyFiveFloor`.
        .buttonStyle(UndimmedStyle())
        // CORRECTED 2026-09-20 (fix round 1, reviewer). This used to read `!enabled ||
        // isWorking`, which hands the whole button to SwiftUI's own disabled rendering while
        // working — the opposite of the brief ("the fill stays at full strength"): the ink/fill
        // overrides above cannot reach past `.disabled(true)`'s own dimming. `isWorking`'s
        // inertness is carried entirely by the two guards below (`handleTap()`'s and this
        // gesture's `guard enabled, !isWorking`) — `.disabled` now reflects `enabled` alone, so a
        // working pill renders exactly as enabled, with the spinner on top.
        .disabled(!enabled)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in guard enabled, !isWorking else { return }; setPressed(true) }
                .onEnded { _ in setPressed(false) }
        )
        // U-10. VoiceOver-only — nothing new is drawn as text (the sighted label stays whatever
        // `title` already is; only the accessibility VALUE changes while working).
        .accessibilityLabel(title)
        .accessibilityValue(isWorking ? Copy.working : "")
        // A working pill's VALUE changes on its own (nothing the member did caused it) — the
        // same trait `ProgressView` itself carries, so VoiceOver does not re-announce every tick.
        .accessibilityAddTraits(isWorking ? .updatesFrequently : [])
    }

    /// The label as drawn, with no press or disabled treatment of the system's: the pill carries
    /// its own press settle (`isPressed`) and its own disabled fill and ink.
    private struct UndimmedStyle: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
        }
    }

    /// P-61, PROPOSED — not final, not in the copy register. VoiceOver only.
    private enum Copy {
        static let working = "Working"
    }

    private func setPressed(_ pressed: Bool) {
        withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.pressDuration), reduceMotion: reduceMotion)) {
            isPressed = pressed
        }
    }

    private func handleTap() {
        // The enabled guard stays FIRST: a disabled or `.gated` pill stays visible and dead
        // (03-PRIMITIVES §1), and a dead CTA must not buzz — that would be the app answering a
        // tap it is refusing. `isWorking` joins it (U-10). CORRECTED 2026-09-20 (fix round 1):
        // `.disabled` no longer carries `isWorking` (see `body`'s own dated comment — it drew the
        // pill dimmed, which a working pill must not be), so THIS guard is now the only thing
        // that keeps a real VoiceOver or touch activation from firing `action()` while working,
        // not a backstop for a direct test call.
        guard enabled, !isWorking else { return }
        if haptic == .action { TitheHaptics.action() }
        action()
    }

    // MARK: - Metrics
    //
    // Pure, renderer-independent constants and lookup functions — pinned
    // directly by tests without instantiating the view.
    enum Metrics {
        static let height: CGFloat = TitheLayout.ctaHeight
        /// The handoff's two styles are 56 tall (README → Spacing and shape); every style that
        /// predates the handoff keeps `height` (58) until its own tree re-skins it.
        static let handoffHeight: CGFloat = 56
        static func height(for style: Style) -> CGFloat {
            switch style {
            case .glass, .quietTone: return handoffHeight
            default: return height
            }
        }
        /// 0.02em × 17pt CTA label tracking, in points.
        static let labelTracking: CGFloat = TitheTypography.RedesignTracking.ctaLabel
        static let pressDuration: Double = 0.14 // "140ms ease-out"

        /// "`Capsule()` fill." — every button is a Capsule, never a square
        /// corner. Named mutant target (Phase 0 plan): flipping this to
        /// `.roundedRect` actually changes what `body` clips/strokes to
        /// (below), so it is a live, killable mutant rather than an inert one.
        enum ShapeKind: Equatable {
            case capsule
            case roundedRect(cornerRadius: CGFloat)
        }
        static let shapeKind: ShapeKind = .capsule

        static var shape: AnyShape {
            switch shapeKind {
            case .capsule: return AnyShape(Capsule())
            case .roundedRect(let radius): return AnyShape(RoundedRectangle(cornerRadius: radius))
            }
        }

        static func fill(for style: Style, enabled: Bool) -> Color {
            let base: Color
            switch style {
            case .glass: return TitheDark.glassFill
            case .quietTone: return TitheDark.quietTone
            case .primary: base = TitheColors.skye
            case .cream: base = TitheColors.statementInk
            case .gated: return TitheDark.habitCellAlt
            case .quiet, .outlineDark, .outlineLight, .destructive,
                 .outlineHabits, .outlineHabitsPaper: base = .clear
            }
            guard style == .primary || style == .cream else { return base }
            // U-9 CORRECTION (2026-09-20, same-day coordinator redraw): the prior drawing dimmed
            // this fill to `TitheOpacity.disabled` (0.4) and kept the ink full — computed
            // contrast ~2.4-2.7:1 on the real grounds, short of AA (see `ink(for:enabled:)`
            // below). A disabled primary/cream pill now takes `.gated`'s own fill exactly — one
            // disabled look in the app, not two. `.gated` itself is untouched (still its own
            // early return, above).
            return enabled ? base : TitheDark.habitCellAlt
        }

        static func ink(for style: Style, enabled: Bool) -> Color {
            let base: Color
            let baseOpacity: Double
            switch style {
            case .glass, .quietTone:
                // Cream on glass or on the quiet tone; disabled drops to the 55% floor.
                return enabled ? TitheDark.ink : TitheDark.ink.opacity(0.55)
            case .primary, .cream:
                base = TitheColors.espressoDeep
                baseOpacity = 1
            case .quiet:
                base = TitheColors.creamInk
                baseOpacity = TitheOpacity.quietButtonInk
            case .outlineDark:
                base = TitheColors.creamInk
                baseOpacity = 1
            case .outlineLight:
                base = TitheColors.espressoDeep
                baseOpacity = 1
            case .outlineHabits:
                base = TitheDark.ink
                baseOpacity = 1
            case .outlineHabitsPaper:
                base = TitheDark.paperInk
                baseOpacity = 1
            case .destructive:
                base = TitheColors.rouge
                baseOpacity = 1
            case .gated:
                // Inert by construction — its own ink does not dim further.
                return TitheDark.ink55
            }
            // U-9 CORRECTION (2026-09-20, same-day coordinator redraw). The prior drawing here
            // (evaluator D finding 4) kept `espressoDeep` — a DARK ink — at full strength over
            // the dimmed skye/cream fill above: computed ≈2.4-2.7:1 on the real grounds (dark
            // ink read against its own medium-dark composited fill), short of the 4.5:1 the
            // evaluator's estimate implied. Withdrawn. A disabled `.primary`/`.cream` pill now
            // takes `.gated`'s own ink exactly (`TitheDark.ink55`, LIGHT-on-dark, computed
            // 4.83-5.28:1 on the three real dark grounds — see the U-9 commit for the numbers)
            // — one disabled look in the app, not two. `.gated` itself is untouched, above.
            if style == .primary || style == .cream {
                return enabled ? base.opacity(baseOpacity) : TitheDark.ink55
            }
            // Step 2, Task 10 fix round 1 (controller ruling): a disabled outline, quiet or
            // destructive label dims to the 0.55 rung, the floor ("nothing below 55%"); it was
            // `TitheOpacity.disabled` (0.40).
            let opacity = enabled ? baseOpacity : TitheDark.inkQuietAlpha
            return base.opacity(opacity)
        }

        static func borderColor(for style: Style) -> Color {
            switch style {
            case .outlineDark: return TitheColors.creamInk
            case .outlineLight: return TitheColors.espressoDeep
            case .outlineHabits: return TitheDark.ink
            case .outlineHabitsPaper: return TitheDark.paperInk
            case .glass: return TitheColors.skye
            case .primary, .quiet, .destructive, .cream, .gated, .quietTone: return .clear
            }
        }

        static func borderOpacity(for style: Style) -> Double {
            switch style {
            case .outlineDark: return TitheOpacity.light // 0.15
            case .outlineLight: return TitheOpacity.outlineBorderPaper // 0.14
            // `Tithe Habits.dc.html:393`/`:402` — `rail`, not `hair`.
            case .outlineHabits: return 0.30
            case .outlineHabitsPaper: return 0.28
            case .glass: return 0.70   // `TitheDark.glassStroke`
            case .primary, .quiet, .destructive, .cream, .gated, .quietTone: return 0
            }
        }

        static func borderWidth(for style: Style) -> CGFloat {
            switch style {
            case .outlineDark, .outlineLight, .outlineHabits, .outlineHabitsPaper: return 1
            case .glass: return TitheDark.glassStrokeWidth   // 1.5
            case .primary, .quiet, .destructive, .cream, .gated, .quietTone: return 0
            }
        }

        static func borderColorResolved(for style: Style) -> Color {
            borderColorResolved(for: style, alpha: nil)
        }

        /// `alpha` overrides the style's table value with the CALLING NODE's own
        /// markup value. It is deliberately ignored on the styles that draw no
        /// border at all: a `borderAlpha:` passed to `.primary` must not
        /// conjure a stroke onto a filled pill.
        static func borderColorResolved(for style: Style, alpha: Double?) -> Color {
            guard borderWidth(for: style) > 0 else { return borderColor(for: style) }
            return borderColor(for: style).opacity(alpha ?? borderOpacity(for: style))
        }
    }
}

#Preview("Dark") {
    VStack(spacing: 16) {
        TithePillButton("Continue", style: .primary) {}
        TithePillButton("Not now", style: .quiet) {}
        TithePillButton("Learn more", style: .outlineDark) {}
        TithePillButton("Delete", style: .destructive) {}
        TithePillButton("Disabled", style: .primary, enabled: false) {}
    }
    .padding(24)
    .background(TitheColors.ground)
}

#Preview("Light") {
    VStack(spacing: 16) {
        TithePillButton("Continue", style: .primary) {}
        TithePillButton("Learn more", style: .outlineLight) {}
    }
    .padding(24)
    .background(TitheColors.paper)
}
