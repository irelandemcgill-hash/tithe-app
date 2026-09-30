import SwiftUI

// MARK: - Session-loop exit chain (Phase 6)
//
// `_claude_code/screens/06-session-loop.md`. Four nodes, all rendered by
// `Tithe Prototype.dc.html`'s own `isNew` shell (their rows in that file's
// screen table read `'NEW'`, `:522-525`), so the ground truth for their
// scaffold is the shell markup at `:75-420` and for their content the node
// definitions at `:1343-1394`.
//
// THE EXIT CHAIN, and the one thing this section's hard stop is for:
//
//     shield → commitUnlock → exitPending → exitConfirm → obPending
//
// `commitUnlock` shows the reclaimed time and what consistency compounds to,
// and **no amount**. `exitPending` shows the time still yours and asks what it
// is for, and **no amount**. `exitConfirm` is the FIRST and ONLY screen in the
// chain where the amount owed appears. That ordering is the money gate: the
// cost is disclosed after the decision is made, never used to bargain before
// it. `SessionLoopPinTests` pins it as a source-level invariant across all
// three screens, not as a comment.
//
// BOUNDARY: router-only visual. Nothing here imports or calls `SessionService`,
// `SessionPhase`, `HomeStateResolver`, the exit-chain services, or any
// money-path code. The hold gesture is `TitheHoldButton`'s own local visual
// behaviour with a fixture callback; "Move it and step away" moves nothing.

// MARK: - ExitPendingScreen (`exitPending` — early exit, gate 2)

/// E2 as the board draws it (step 3, Task 9 and its fix; `Session Loop Workbench.dc.html`, E2):
/// the left-aligned column at 130 (`gap:24px`), the time left (Bold 96) over "still yours"
/// (Roman 18 at 75%), the headline "What will you spend it on?" (Medium 28 / 1.15), and at the
/// foot the glass "Keep going" over the "Hold to step away" track (cream 8%) whose fill sweeps
/// cream at 15% over the 900ms hold. No mark; red marks the shield only (Q11).
struct ExitPendingScreen: View {
    let remainingLabel: String
    var keepGoingAction: () -> Void = {}
    var stepAwayAction: () -> Void = {}

    var body: some View {
        TitheExitGateFrame(contentTop: TitheExitGateMetrics.gateTop, gap: TitheExitGateMetrics.gateGap) {
            TitheExitGateFigure(value: remainingLabel, label: Copy.figureLabel, scale: .large)
            Text(Copy.headline)
                .font(TitheTypography.headlineMedium)
                .tracking(TitheTypography.RedesignTracking.homeStatusHeadline)
                .foregroundStyle(TitheDark.ink)
                .titheLineBox(.homeStatusHeadline)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        } actions: {
            TithePillButton(Copy.keepGoing, style: .glass, action: keepGoingAction)
            TitheHoldButton(
                Copy.holdToStepAway,
                baseFill: TitheDark.quietTone,
                fillColor: TitheColors.statementInk,
                fillOpacity: Metrics.holdFillOpacity,
                labelInk: TitheDark.ink,
                height: TithePillButton.Metrics.handoffHeight,
                onComplete: stepAwayAction
            )
        }
    }

    /// `figureLabel` is sentence case as the board draws it ("still yours").
    enum Copy {
        static let figureLabel = "still yours"
        static let headline = "What will you spend it on?"
        static let keepGoing = "Keep going"
        static let holdToStepAway = "Hold to step away"
    }

    enum Metrics {
        /// Step 3, Task 9: the board's `rgba(245,241,234,0.15)`, cream at the light wash.
        static let holdFillOpacity: Double = TitheOpacity.light
    }
}

// MARK: - ExitConfirmScreen (`exitConfirm` — the money gate)

/// THE FIRST AND ONLY SCREEN IN THE EXIT CHAIN THAT SHOWS THE AMOUNT. E3 as the board draws it
/// (step 3, Task 9 and its fix; `Session Loop Workbench.dc.html`, E3 Future and Philanthropy):
/// the left-aligned column at 130, the amount (Bold 80) over "Your Tithe" (P-122), the line by
/// path (Medium 28 / 1.15), and at the foot the glass primary, "Move it and step away" or, on a
/// cause, "Give and step away" (P-126), over the quiet-tone "Go back".
struct ExitConfirmScreen: View {
    /// The verb the primary names: a transfer is moved, a gift is given.
    enum Act: Equatable { case move, give }

    let amountLabel: String
    let headline: String
    var act: Act = .move
    var moveAction: () -> Void = {}
    var goBackAction: () -> Void = {}

    var body: some View {
        TitheExitGateFrame(contentTop: TitheExitGateMetrics.gateTop, gap: TitheExitGateMetrics.gateGap) {
            TitheExitGateFigure(value: amountLabel, label: Copy.figureLabel)
            Text(headline)
                .font(TitheTypography.headlineMedium)
                .tracking(TitheTypography.RedesignTracking.homeStatusHeadline)
                .foregroundStyle(TitheDark.ink)
                .titheLineBox(.homeStatusHeadline)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        } actions: {
            // Ruling A-3's de-duplication: `RedesignExitChain.confirm`'s own `moveAction` already
            // plays `TitheHaptics.moneyConfirm()` on this tap, so the pill opts out of its own.
            TithePillButton(Copy.primaryLabel(for: act), style: .glass, haptic: .none, action: moveAction)
            TithePillButton(Copy.secondaryCTA, style: .quietTone, action: goBackAction)
        }
    }

    enum Copy {
        /// P-122 (FINAL, addendum 47).
        static let figureLabel = "Your Tithe"
        static let primaryCTA = "Move it and step away"
        /// P-126 (FINAL, addendum 47): the Philanthropy verb.
        static let givePrimaryCTA = "Give and step away"
        static let secondaryCTA = "Go back"

        static func primaryLabel(for act: Act) -> String {
            switch act {
            case .move: return primaryCTA
            case .give: return givePrimaryCTA
            }
        }
    }
}

// MARK: - SessionCompleteScreen (`sessionComplete` — reclaimed in full)

/// `Tithe Prototype.dc.html:1368-1375`: statement, photo `tennis-court`,
/// `gap: '30px'`, `back: false`. Headline is the RECLAIMED DURATION — the
/// section's own acceptance line ("leads with the reclaimed duration, not with
/// 'nothing is due'"), which is structural here: the headline parameter is the
/// duration and the reassurance is the sub, in that order, in one VStack.
struct SessionCompleteScreen: View {
    let durationLabel: String
    var doneAction: () -> Void = {}

    var body: some View {
        ZStack {
            TitheStatementScreen(photo: Metrics.photoAsset) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(Copy.headline(duration: durationLabel))
                        .font(TitheTypography.statementHeadline)
                        .tracking(TitheTypography.RedesignTracking.statementHeadline)
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.statementHeadline)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer().frame(height: Metrics.headGap)

                    Text(Copy.sub)
                        .font(TitheTypography.subLarge)
                        .tracking(TitheTypography.RedesignTracking.subLarge)
                        .foregroundStyle(TitheColors.statementInk.opacity(TitheOpacity.statementSub))
                        .titheLineBox(.subLargeStatement)
                        .frame(maxWidth: TitheSubMeasure.statement.points, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer().frame(height: Metrics.gap)

                    TithePillButton(Copy.cta, action: doneAction)
                }
            }
            TitheSessionChrome(showBack: false)
        }
    }

    enum Copy {
        /// `this.fmt(s.durationMin) + ' reclaimed.'` — the duration first.
        static func headline(duration: String) -> String { "\(duration) reclaimed." }
        static let sub = "Finished on its own. Nothing is due."
        static let cta = "Done"
    }

    enum Metrics {
        /// `assets/img/tennis-court.png`, already registered for this screen.
        static let photoAsset = "sessionCompleteGround-default"
        /// Statement head block gap.
        static let headGap: CGFloat = 16
        /// The node's own `gap: '30px'`.
        static let gap: CGFloat = 30
        /// 00-SHELL sub measure, statement: 30ch of the Roman 19 sub face.
        // REMOVED 2026-09-03 (Phase 7 Task 0b): the local `subMeasure`
        // constant is superseded by `TitheSubMeasure`, which carries all
        // THREE of `Tithe Prototype.dc.html:869`'s branches (30/28/33ch) in
        // one place instead of the statement branch being re-transcribed per
        // screen. Same number, one source; the call site names the branch it
        // derived.
    }
}

// MARK: - FitnessExitScreen (`fitnessExit` — the Fitness settle decision)

/// `Tithe Prototype.dc.html:1377-1394`: `back: false`, `gap: '20px'`, headline
/// "How do you want to settle it?", and 00-SHELL's `swipeCards` deck with
/// EXACTLY TWO cards, both in native units. `fitnessExit` is in the shell's own
/// `centeredFlow` list, so the head is centred.
///
/// "Give instead" belongs to `obDebtSettle` at ten days and is deliberately
/// absent — the card list is a fixed two-element array in `Copy.cards`, so
/// adding a third is a visible, pin-catchable change rather than a quiet one.
struct FitnessExitScreen: View {
    /// Plan 5 (G14): the deck's two cards, in the deck's own order (`Copy.cards`), so the
    /// parent learns which one "Continue" applies to. The screen still names no engine type.
    enum Choice: Int, CaseIterable {
        case carryForward = 0
        case keepReclaiming = 1

        init(cardIndex: Int) { self = Choice(rawValue: cardIndex) ?? .carryForward }
    }

    let carryValue: String
    let remainingLabel: String
    var continueAction: (Choice) -> Void = { _ in }
    @State private var settledIndex = 0

    var body: some View {
        ZStack {
            TitheGroundScreen(ground: .dark, contentTop: .centered, justify: .fill) {
                VStack(spacing: 0) {
                    Text(Copy.headline)
                        .font(TitheTypography.headlineBold)
                        .tracking(TitheTypography.RedesignTracking.headlineBold)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(TitheColors.creamInk)
                        .titheLineBox(.headlineBold)
                        .frame(maxWidth: .infinity)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer().frame(height: Metrics.gap)

                    TitheSwipeDeck(cards: Copy.cards(carryValue: carryValue, remaining: remainingLabel),
                                   onSettle: { settledIndex = $0 })
                        .frame(maxHeight: .infinity)

                    Spacer().frame(height: Metrics.gap)

                    TithePillButton(Copy.cta, action: { continueAction(Choice(cardIndex: settledIndex)) })
                        .padding(.top, Metrics.ctaBlockTopPadding)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            TitheSessionChrome(showBack: false)
        }
    }

    enum Copy {
        static let headline = "How do you want to settle it?"
        static let cta = "Continue"

        /// EXACTLY TWO, in the source's own order. Native units on the carry
        /// card — never dollars for a Fitness obligation.
        static func cards(carryValue: String, remaining: String) -> [TitheSwipeDeck.Card] {
            [
                .init(
                    name: "Carry it forward",
                    value: carryValue,
                    // Embedded break at the reference's own measured wrap
                    // point: inside the 230pt card's 186pt content box the
                    // prototype breaks "Two days to deliver the / movement.",
                    // and SwiftUI's own advances break one word earlier
                    // ("Two days to deliver / the movement.") — measured on
                    // iteration 1's capture. Same mechanism and precedent as
                    // `CommitUnlockScreen.Copy.headline`; the words are
                    // byte-identical to the prototype.
                    line: "Two days to deliver the\nmovement.",
                    icon: .carry
                ),
                .init(
                    name: "Keep reclaiming",
                    value: remaining,
                    line: "Still to reclaim. Nothing is carried.",
                    icon: .resume
                ),
            ]
        }
    }

    enum Metrics {
        /// The node's own `gap: '20px'`.
        static let gap: CGFloat = 20

        /// `ctaPad: stmt ? '0px' : '20px'` (`Tithe Prototype.dc.html:873`).
        ///
        /// CORRECTED 2026-09-03 (Phase 8 Task 0b) 20 -> 0. `fitnessExit`
        /// (`:1377-1394`) declares ground, back, gap, headline, swipeCards,
        /// cta. `swipeCards` is NOT one of `:763`'s nine `hasBlock` keys
        /// (choices/rateRows/amount/plans/rows/carried/clock/hold/figure), the
        /// shell's `dark` is the hardcoded `true` of `:746`, and the node has a
        /// headline — so `:764`'s
        /// `stmt = !!d.statement || (dark && !hasBlock && !!d.headline)`
        /// DERIVES **true** and the CTA block takes no top padding. The 20 was
        /// the non-statement branch, chosen from the absent `statement` KEY
        /// rather than the derived flag; same misreading `ForkScreen`'s header
        /// note settles, and `phase7-report.md` §5 flagged for this round.
        /// `subLead`/`subMeasure`/`headGap` are inert on this node: it declares
        /// no `sub`, so the head block is a single centred headline.
        static let ctaBlockTopPadding: CGFloat = 0
    }
}

// MARK: - TitheQuietLink

/// 00-SHELL's CTA-block secondary: "height 44, padding 0 18, transparent,
/// Roman 16, line 1.45, ink inkSoft" (`Tithe Prototype.dc.html:418`). Distinct
/// from `TithePillButton.Style.quiet`, which is a 58pt Capsule carrying a Bold
/// 17 `ctaLabel` — a different shape for a different role. Declared here
/// rather than in `Components/Redesign/` because it is a shell affordance
/// (00-SHELL), not one of the nine named primitives; same status as
/// `GateQuietTextButton`/`TithePathCell`, and flagged as a promotion candidate.
struct TitheQuietLink: View {
    let title: String
    var font: Font = TitheTypography.bodySmall
    /// Fix plan A Task 2 (gap-audit row A9; ruling R-A). The acknowledgement law (FD-67) applied
    /// to the redesign's ONE quiet-affordance shape, the same way Task 1 applied it to the one
    /// CTA shape: `TitheHaptics.tap()` — "a light touch, a quiet acknowledgement" — fires here
    /// so every quiet link is covered once, and `.none` is the opt-out for the call sites whose
    /// own closure already plays a haptic on the same tap (`RedesignExitChain.gateCross`,
    /// `RedesignFulfillFlow.attest`). A default of `.tap` means a NEW quiet link is acknowledged
    /// by construction; a caller has to say otherwise, and
    /// `RedesignFixPlanAPinTests.testNoIntegrationHapticReachesAQuietLinkWithoutOptingOut` holds
    /// that as an invariant over the call graph rather than as a list of literals.
    enum Haptic { case tap, none }
    var haptic: Haptic = .tap
    var action: () -> Void

    /// D11 (UX audit 2026-09-20): no pressed feedback at all — the pill's own treatment
    /// (`TithePillButton.body`), reused verbatim.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPressed = false

    init(_ title: String, font: Font = TitheTypography.bodySmall, haptic: Haptic = .tap,
         action: @escaping () -> Void = {}) {
        self.title = title
        self.font = font
        self.haptic = haptic
        self.action = action
    }

    private func handleTap() {
        if haptic == .tap { TitheHaptics.tap() }
        action()
    }

    var body: some View {
        Button(action: handleTap) {
            label
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in setPressed(true) }
                .onEnded { _ in setPressed(false) }
        )
    }

    @ViewBuilder
    private var label: some View {
        let text = Text(title)
            .font(font)
            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
            .frame(height: Metrics.height)
            .padding(.horizontal, Metrics.horizontalPadding)
        // D11: brightness(0.96) + 1pt settle, 140ms ease-out — the pill's exact treatment.
        // Applied ONLY while pressed — see `TitheQuietTextButton.label`'s own note: a
        // `.brightness`/`.offset` modifier at a "no-op" value still forces offscreen
        // compositing in SwiftUI and measurably perturbed this text's anti-aliasing at rest.
        if isPressed {
            text
                .brightness(TitheButtonMotion.pressBrightness - 1)
                .offset(y: TitheButtonMotion.pressSettle)
        } else {
            text
        }
    }

    private func setPressed(_ pressed: Bool) {
        withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.pressDuration), reduceMotion: reduceMotion)) {
            isPressed = pressed
        }
    }

    enum Metrics {
        static let height: CGFloat = TitheLayout.minTapTarget   // 44
        static let horizontalPadding: CGFloat = 18
        static let pressDuration: Double = 0.14 // "140ms ease-out", the pill's own value
    }
}

// `#Preview` is NOT implicitly DEBUG-only — it expands in Release too, so a preview
// that names the `#if DEBUG` `ScreenFixtures` breaks the Release build exactly the way
// a property default did. The previews stay fixture-driven; the fence is what keeps
// them out of Release (integration plan Part 1, Task 1).
#if DEBUG
#Preview("exitPending") { ExitPendingScreen(remainingLabel: ScreenFixtures.sessionRemainingLabel) }
#Preview("exitConfirm") {
    ExitConfirmScreen(amountLabel: ScreenFixtures.futureAmountLabel,
                      headline: ScreenFixtures.exitConfirmHeadline)
}
#Preview("sessionComplete") { SessionCompleteScreen(durationLabel: ScreenFixtures.sessionDurationLabel) }
#Preview("fitnessExit") {
    FitnessExitScreen(carryValue: ScreenFixtures.fitnessStepTargetLabel,
                      remainingLabel: ScreenFixtures.sessionRemainingLabel)
}
#endif
