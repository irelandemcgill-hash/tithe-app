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

// MARK: - SessionCompleteScreen (`sessionComplete` — reclaimed in full): S6

/// S6 Reclaimed (step 3, Task 4; `design_handoff_tithe_launch/screenshots/session/S6
/// Reclaimed.png` and the S6 frame of `boards/Session Loop Workbench.dc.html`). Reached only by an
/// hour that ran out on its own (Q17). The headline is still the RECLAIMED DURATION and the
/// reassurance is the sub, in that order (the section's acceptance line).
///
/// The board: the member's photograph in a `height:480px` slot under the board's gradient
/// (`HomeBoardPhoto`); a column with `margin-top:-56px; padding:0 28px 28px`: the cream Tithe mark
/// (`tithe-icon-cream.svg`, 44 x 28 at 0.9; the board: "completion is where identity belongs"),
/// 24pt, the headline (Bold 52, -0.03em), 24pt, the sub (Roman 19 at 75%), flexible space, and a
/// quiet-tone "Done" (`rgba(245,241,234,0.08)`, 56pt; "completion is a state, not a victory").
/// It replaces the statement template, its tennis-court ground and the session chrome's mark.
struct SessionCompleteScreen: View {
    let durationLabel: String
    var photoAssetName: String? = Metrics.photoAsset
    var doneAction: () -> Void = {}

    var body: some View {
        ZStack(alignment: .topLeading) {
            TitheDark.ground.ignoresSafeArea()

            HomeBoardPhoto(assetName: photoAssetName, height: Metrics.photoHeight)
                .frame(maxHeight: .infinity, alignment: .top)
                .allowsHitTesting(false)

            // At 100% text the column fits; at an accessibility size it scrolls so "Done" stays
            // reachable.
            ViewThatFits(in: .vertical) {
                column
                ScrollView(.vertical, showsIndicators: false) { column }
                    .scrollBounceBehavior(.basedOnSize)
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }

    private var column: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer().frame(height: Metrics.contentTop)

            Monogram(color: TitheDark.ink.opacity(Metrics.markOpacity), height: Metrics.markHeight)
                .titheMarkAccessibility()

            Spacer().frame(height: Metrics.headGap)

            Text(Copy.headline(duration: durationLabel))
                .font(TitheTypography.sessionReclaimedHeadline)
                .tracking(TitheTypography.RedesignTracking.sessionReclaimedHeadline)
                .foregroundStyle(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Spacer().frame(height: Metrics.headGap)

            Text(Copy.sub)
                .font(TitheTypography.subLarge)
                .tracking(TitheTypography.RedesignTracking.subLarge)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.subLargeStatement)
                // The shell's statement measure (`TitheSubMeasure`), kept from the retired
                // template: the board sets none, and P-154 is one line inside it at 100%.
                .frame(maxWidth: TitheSubMeasure.statement.points, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: Metrics.headGap)

            TithePillButton(Copy.cta, style: .quietTone, action: doneAction)

            Spacer().frame(height: Metrics.contentBottom)
        }
        .padding(.horizontal, Metrics.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    enum Copy {
        /// `this.fmt(s.durationMin) + ' reclaimed.'` — the duration first.
        static func headline(duration: String) -> String { "\(duration) reclaimed." }
        /// P-154 (step 3, FINAL, register addendum 47): replaces "Finished on its own. Nothing is due."
        static let sub = "Finished on its own. Nothing moves."
        static let cta = "Done"
    }

    enum Metrics {
        /// `user-map.json` slot s6, imported by `scripts/import-handoff-photos.py`.
        static let photoAsset = "sessionPhoto-s6"
        /// `position:relative;height:480px`.
        static let photoHeight: CGFloat = 480
        /// The column's `margin-top:-56px`.
        static let contentTop: CGFloat = photoHeight - 56
        /// `padding:0 28px 28px`.
        static let gutter: CGFloat = 28
        static let contentBottom: CGFloat = 28
        /// The head block's `gap:24px`: mark to headline, headline to sub.
        static let headGap: CGFloat = 24
        /// `width:44px;height:28px;opacity:0.9`. `Monogram` crops to the glyph's own 504 x 310 box,
        /// so 27pt tall is 44pt wide, the board's box.
        static let markHeight: CGFloat = 27
        static let markOpacity: Double = 0.9
    }
}

// MARK: - FitnessExitScreen (E6, the Fitness decision)

/// E6 as the board draws it (step 3, M1 and Task 12; `Session Loop Workbench.dc.html`, E6), for
/// every fitness break (M1, founder conversion, register section T addendum 45): the left-aligned
/// column at 110 (`gap:16px`), "Ended early." (Bold 44), the delivered line (P-132, Roman 20 at
/// 75%), two cards, "Move now" (P-133 / P-134) and "Carry it forward" (P-135, selected by
/// default, glass), and at the foot the glass CTA naming the selected card over the quiet-tone
/// "Keep reclaiming" (P-77). A discharged break (every goal met) draws the delivered line,
/// "Settled. Nothing is carried." and one glass "Continue". The screen names no engine type; the
/// parent learns which choice was made.
struct FitnessExitScreen: View {
    enum Choice: CaseIterable, Equatable { case moveNow, carryForward, keepReclaiming }
    /// The two cards, in the board's order.
    enum Card: CaseIterable, Equatable { case moveNow, carryForward }

    let deliveredLine: String
    let moveNowLine: String
    let carryLine: String
    var isDischarged: Bool = false
    var continueAction: (Choice) -> Void = { _ in }
    var dischargedAction: () -> Void = {}
    @State private var selected: Card = Metrics.defaultCard

    var body: some View {
        TitheExitGateFrame(contentTop: Metrics.contentTop, gap: Metrics.gap) {
            Text(Copy.headline)
                .font(TitheTypography.displayHeadline)
                .tracking(TitheTypography.RedesignTracking.homeSoonHeadline)
                .foregroundStyle(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            // B2 review minor: the discharged variant has no delivered line; no empty row for it.
            if !deliveredLine.isEmpty {
                Text(deliveredLine)
                    .font(TitheTypography.homeStatementBody)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.homeStatementBody)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if isDischarged {
                Text(Copy.dischargedLine)
                    .font(TitheTypography.homeStatementBody)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.homeStatementBody)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ForEach(Card.allCases, id: \.self) { card in
                    cardView(card)
                }
            }
        } actions: {
            if isDischarged {
                TithePillButton(Copy.continueCTA, style: .glass, action: dischargedAction)
            } else {
                TithePillButton(Copy.title(for: selected), style: .glass,
                                action: { continueAction(Self.choice(for: selected)) })
                TithePillButton(Copy.keepReclaiming, style: .quietTone,
                                action: { continueAction(.keepReclaiming) })
            }
        }
    }

    /// The CTA acts on the selected card.
    static func choice(for card: Card) -> Choice {
        switch card {
        case .moveNow: return .moveNow
        case .carryForward: return .carryForward
        }
    }

    private func cardView(_ card: Card) -> some View {
        let isSelected = selected == card
        return Button { selected = card } label: {
            VStack(alignment: .leading, spacing: Metrics.cardLineGap) {
                Text(Copy.title(for: card))
                    .font(TitheTypography.labelMedium)
                    .foregroundStyle(TitheDark.ink)
                    .titheLineBox(.homeStatusCellValue)
                // R1 (step 3 picture fixes, T4, 2026-09-30): the card line at 16.
                Text(card == .moveNow ? moveNowLine : carryLine)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.bodySmall)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, Metrics.cardVerticalPadding)
            .padding(.horizontal, Metrics.cardHorizontalPadding)
            .background(
                RoundedRectangle(cornerRadius: Metrics.cardRadius)
                    .fill(isSelected ? TitheDark.glassFill : TitheDark.tile)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Metrics.cardRadius)
                    .strokeBorder(isSelected ? TitheDark.glassStroke : Color.clear, lineWidth: TitheDark.glassStrokeWidth)
            )
            .contentShape(RoundedRectangle(cornerRadius: Metrics.cardRadius))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    enum Copy {
        /// FINAL (the shield's "Ended early.", `ShieldEndedScreen.Copy.headline`).
        static let headline = "Ended early."
        /// P-132 (FINAL, addendum 47).
        static let deliveredFormat = "%@ of %@ steps delivered."
        /// P-133 (FINAL).
        static let moveNow = "Move now"
        /// P-134 (FINAL).
        static let moveNowLineFormat = "Apps stay shielded until %@ steps."
        /// FINAL.
        static let carryForward = "Carry it forward"
        /// P-135 (FINAL, as revised: "%@ a day for the next %@ days.").
        static let carryLineFormat = "%@ a day for the next %@ days."
        /// P-77 (FINAL).
        static let keepReclaiming = "Keep reclaiming"
        /// FINAL (E8b's "Settled. Nothing is carried."), the discharged line.
        static let dischargedLine = "Settled. Nothing is carried."
        /// FINAL ("Continue").
        static let continueCTA = "Continue"

        static func title(for card: Card) -> String {
            switch card {
            case .moveNow: return moveNow
            case .carryForward: return carryForward
            }
        }
    }

    enum Metrics {
        /// `padding:110px 28px 28px;gap:16px`.
        static let contentTop: CGFloat = 110
        static let gap: CGFloat = 16
        /// The board draws "Carry it forward" selected.
        static let defaultCard: Card = .carryForward
        /// `border-radius:18px;padding:18px 20px;gap:6px`.
        static let cardRadius: CGFloat = 18
        static let cardVerticalPadding: CGFloat = 18
        static let cardHorizontalPadding: CGFloat = 20
        static let cardLineGap: CGFloat = 6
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
    FitnessExitScreen(deliveredLine: ScreenFixtures.fitnessExitDeliveredLine,
                      moveNowLine: ScreenFixtures.fitnessExitMoveNowLine,
                      carryLine: ScreenFixtures.fitnessExitCarryLine)
}
#endif
