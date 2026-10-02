import SwiftUI

// MARK: - Onboarding content blocks
//
// Redesign Phase 2 (Onboarding statement beats — `_claude_code/screens/02-onboarding.md`).
// `00-SHELL.md` names `pathCells`, `dealCells` and `steps` as content-block GRAMMARS shared by
// every screen row that needs them — not among the 9 named primitives Task 3 built
// (`03-PRIMITIVES.md`). Same status as `GateQuietTextButton` (Phase 1): screen-local views for a
// 00-SHELL grammar that has no primitive of its own yet, flagged here as promotion candidates
// for a design-system-owner decision, not a bypass of an existing primitive's contract. Shared
// across `ForkScreen`/`TheDealScreen`/`HowItWorksScreen` (three call sites) rather than
// duplicated three times, per the coding-style DRY rule.

// MARK: - RedesignOnboardingPath
//
// The `fork` screen's own outcome (`screens/02-onboarding.md`: "Writes `path` — every later
// screen derives its consequence line and units from it"). A plain, non-DEBUG value type (not a
// `ScreenFixtures` member) because `ForkScreen`/`PathConcreteScreen`/`TheDealScreen` are real
// production-shippable views (same "must compile in Release" reasoning `HomeIdleScreen`'s own
// header comment gives for its own data parameters) — `ScreenFixtures` (DEBUG-only) supplies a
// default VALUE of this type, not the type itself. Deliberately NOT the shipped onboarding
// flow's own path/method state (this phase's router-only constraint: zero changes to
// `OnboardingState` or `selectedMethod` persistence) — a local, decoupled fixture type only
// these three router-only screens read.
enum RedesignOnboardingPath: String, CaseIterable {
    /// Order is load-bearing: `screens/02-onboarding.md`'s `fork` row: "in this order and never
    /// another" — Future, Fitness, Philanthropy.
    case future, fitness, philanthropy

    var name: String {
        switch self {
        case .future: return "Future"
        case .fitness: return "Fitness"
        case .philanthropy: return "Philanthropy"
        }
    }

    var line: String {
        switch self {
        case .future: return "Your Tithe invests into your own financial future."
        case .fitness: return "Your Tithe is repaid in movement."
        case .philanthropy: return "Your Tithe goes to a worthy cause."
        }
    }
}

// MARK: - TitheOnboardingSpineChrome
//
// `00-SHELL.md`'s Chrome table (Tithe mark, Back, Onboarding progress) — no primitive of its own
// yet (same status as `GateQuietTextButton`/`TithePathCell` above: a 00-SHELL grammar, not one
// of Task 3's 9 named primitives). BUG FOUND iteration 1 of this phase's own loop (measured,
// not assumed): every one of the 7 `TitheStatementScreen`-based screens this phase built
// (`thesis`/`problem`/`tagline`/`howItWorks`/`fork`/`pathConcrete`/`theDeal`) shipped with ZERO
// chrome — `TitheStatementScreen` composes only the photo/scrim/grain/content layers, per its
// own body; nothing in this phase's screens added the mark/back/progress row on top of it,
// unlike `GateScreenTimeScreen` (Phase 1), which manually overlaid its own `Monogram` call.
// `fork`'s own iteration-1 diff (12.53%) visibly showed the reference's mark+back+progress row
// entirely absent from the simulator capture — the single largest, clearest bug this phase's
// loop caught. Fixed by extracting the shared row here and overlaying it on all 7 screens
// (`manifesto` is exempt — its own bespoke chrome already includes a back button and its own
// Skip-to-beat-5, and 00-SHELL's acceptance checklist explicitly excludes `manifesto`/`signIn`/
// `permissions` from the 16-step progress bar).
struct TitheOnboardingSpineChrome: View {
    /// 0-based position in the 16-step spine (`manifesto`=0 … `appSelection`=15). Progress
    /// width is `(index+1)/16`. `nil` hides the progress track entirely — the doc comment
    /// here anticipated this exact need before any call site used it (Phase 2's own 7
    /// chrome-bearing screens all had a spine index); Phase 3 (`_claude_code/screens/
    /// 03-branches.md`) is the first batch whose screens are NOT on the 16-step spine at all
    /// (`ONBOARD_SPINE` in `Tithe Prototype.dc.html` does not list any of `amountFuture`/
    /// `linkChoose`/`linkChecking`/`fitGoal`/`fitTarget`/`amountCause`/`charityPicker` —
    /// confirmed by reading the array, not assumed), so `showProgress` evaluates false for all
    /// of them there. Widened from `Int` to `Int?` here rather than adding a second chrome
    /// type, matching `03-PRIMITIVES.md`'s own "add the parameter" guidance already used for
    /// `tileSize`/`blendMode` above and `skip` below. Every pre-existing call site still
    /// compiles unchanged (Swift wraps a bare `Int` literal into the `Int?` parameter).
    let index: Int?
    var showBack: Bool = true
    var backAction: () -> Void = {}
    /// `00-SHELL.md`'s Chrome table Skip row ("right 16, top 64, height 48, padding 0 12,
    /// label 17pt inkFaint, trailing arrow 17pt"). Added Phase 2 batch 2
    /// (`auditPlatforms`' own "Later" chrome skip, `screens/02-onboarding.md`) — every one of
    /// batch 1's 7 call sites passed no skip, so `nil` (the default) preserves their behavior
    /// byte-for-byte; "add the parameter" per 03-PRIMITIVES' own guidance for a primitive's
    /// missing field, not a new type.
    var skip: Skip? = nil

    struct Skip {
        let label: String
        let action: () -> Void
    }

    var body: some View {
        ZStack {
            // A11y-corpus round, 2026-09-07: was `.accessibilityHidden(true)`.
            // `Tithe Prototype.dc.html:91` draws this mark as
            // `<div role="img" aria-label="Tithe">` — a named content image, not
            // a decorative one. See `TitheMarkAccessibility`.
            Monogram(color: TitheColors.skye.opacity(Metrics.markOpacity), height: Metrics.markHeight)
                .padding(.top, Metrics.markTop)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .titheMarkAccessibility()

            if showBack {
                // H-2 (whole-branch review, 2026-09-07). This drew
                // `Image(systemName: "chevron.left")` — a bare chevron — where
                // `Tithe Prototype.dc.html:97` draws the Lucide `arrow-left`
                // `M19 12H5M11 18l-6-6 6-6` at 20×20 in a 24-viewBox, stroke
                // 1.7 round. Ported point-for-point in `TitheArrowGlyph.swift`,
                // the same treatment `da178e1` already gave the four tab
                // glyphs. This chrome is used by 23 screens, so the symbol was
                // wrong on all 23.
                Button(action: backAction) {
                    TitheBackGlyph(size: Metrics.backGlyphSize, ink: TitheColors.creamInk)
                        .frame(width: Metrics.backTapTarget, height: Metrics.backTapTarget)
                }
                .padding(.leading, Metrics.backLeading)
                .padding(.top, Metrics.backTop)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .accessibilityLabel("Back")
            }

            if let skip {
                Button(action: skip.action) {
                    HStack(spacing: Metrics.skipArrowGap) {
                        Text(skip.label)
                            .font(TitheTypography.bodyMedium) // Roman 17pt — 00-SHELL's Skip label rung
                            .titheLineBox(.bodyMedium)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 15, weight: .regular))
                    }
                    .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                    .frame(height: Metrics.backTapTarget)
                    .padding(.horizontal, Metrics.skipHorizontalPadding)
                }
                .padding(.trailing, Metrics.backLeading)
                .padding(.top, Metrics.backTop)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .accessibilityLabel(skip.label)
            }

            if let index {
                GeometryReader { geo in
                    let trackWidth = geo.size.width - Metrics.progressGutter * 2
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(TitheColors.creamInk.opacity(TitheOpacity.hairline))
                            .frame(height: Metrics.progressHeight)
                        Capsule()
                            .fill(TitheColors.skye)
                            .frame(width: trackWidth * CGFloat(index + 1) / 16, height: Metrics.progressHeight)
                    }
                    .frame(width: trackWidth)
                    .padding(.leading, Metrics.progressGutter)
                    .padding(.top, Metrics.progressTop)
                }
            }
        }
        .allowsHitTesting(true)
        // BUG FIX (iteration 2 → 3, measured on `fork`'s diff image — the chrome row rendered
        // as a clean duplicate roughly one status-bar-height (~59pt) below the reference's own
        // position). SAME bug class Phase 1's `GateScreenTimeScreen` report already documented
        // for its own `Monogram` overlay: `.frame(maxWidth:.infinity, maxHeight:.infinity,
        // alignment:)` without `.ignoresSafeArea()` proposes this view's own SAFE-AREA-INSET
        // size, not the true screen size, so every `.padding(.top:)` value above lands that much
        // further down than intended. `.ignoresSafeArea()` here (once, covering all three
        // children) fixes it for every one of this phase's 7 call sites at the source.
        .ignoresSafeArea()
    }

    enum Metrics {
        static let markTop: CGFloat = 70
        static let markHeight: CGFloat = 26
        static let markOpacity: Double = 0.92
        static let backTapTarget: CGFloat = 48
        /// `Tithe Prototype.dc.html:97`'s own `width="20" height="20"`.
        static let backGlyphSize: CGFloat = 20
        static let backLeading: CGFloat = 16
        static let backTop: CGFloat = 64
        static let progressGutter: CGFloat = 34
        static let progressTop: CGFloat = 108
        static let progressHeight: CGFloat = 2
        // Skip row — "right 16, top 64, height 48, padding 0 12."
        static let skipHorizontalPadding: CGFloat = 12
        static let skipArrowGap: CGFloat = 4
    }
}

// MARK: - TithePathCell ("pathCells" — fork's Future/Fitness/Philanthropy tiles)

/// `00-SHELL.md`'s `pathCells` row. Selected: `#F1F1EB` fill, `#1E1515` name/line. Unselected:
/// `groundTile` (`#241A18`) at 0.92, `statementInk` name, cream line at a NEW opacity (0.72 —
/// not in the central `TitheOpacity` ladder; closest named rungs are `.soft` 0.66 and
/// `.softLight` 0.70, neither matches the measured spec value, so the literal ships here rather
/// than picking the nearest existing token — same class of gap Task 6/Phase 1 flagged for their
/// own new constants).
struct TithePathCell: View {
    let name: String
    let line: String
    let isSelected: Bool
    /// Register section T addendum 55. False draws the "Coming soon" variant: the name dimmed to
    /// `TitheOpacity.heavy` (controller ruling: nothing below 55%), the line as passed (P-183) at
    /// its authored ink, never selected. FIX ROUND 1 (I1): not a button AT ALL. `.disabled` on a
    /// plain-style button makes the system dim the whole label on top of ours, so an unavailable
    /// cell is a combined, labelled, non-button element and the only dim is the name's.
    var isAvailable: Bool = true
    let action: () -> Void

    var body: some View {
        if isAvailable {
            // Fix plan A, Task 1 (A2, ruling A-3). `selection` is `TitheHaptics.Feel.selection` —
            // "moving between options in a set", a `UISelectionFeedbackGenerator` tick. Picking a
            // path is the first real choice in onboarding and it was silent (ecosystem pass 1,
            // `S1-onboarding.md` F2). It lands in the primitive, not in `ForkScreen`, so every
            // future list of path cells is acknowledged without remembering to wire it.
            Button(action: { TitheHaptics.selection(); action() }) { content }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        } else {
            // Register section T addendum 55 + fix round 1 (I1): not a button (no haptic, no
            // selection, no system dim); VoiceOver reads "<name>, Coming soon" as plain text.
            content
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(name), \(line)")
                .accessibilityRemoveTraits(.isButton)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 6) {
            // `Tithe Prototype.dc.html:300/305`: the cell is `gap:6px`. Was 4 — a
            // measured nudge from the same family as `padding`, reverted with it
            // 2026-09-03 now that `.titheLineBox(_:)` supplies the line boxes.
            Text(name)
                .font(TitheTypography.blockTitle)
                .tracking(TitheTypography.RedesignTracking.blockTitle)
                .foregroundStyle((isSelected ? TitheColors.espressoDeep : TitheColors.statementInk)
                    .opacity(isAvailable ? 1 : TitheOpacity.heavy))
                .titheLineBox(.blockTitle)
            Text(line)
                .font(isSelected ? TitheTypography.subtitleSmall : TitheTypography.bodySmall)
                .foregroundStyle(lineColor)
                // The two branches are two different §3 rungs, exactly as the
                // markup has them: selected `font-size:14px;line-height:1.4`
                // (`:301`), unselected `font-size:16px;line-height:1.45`
                // (`:307`). The font ternary above already splits them; the box
                // has to split with it.
                .titheLineBox(isSelected ? .subtitleSmall : .bodySmall)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Metrics.padding)
        .background(fill)
        .clipShape(RoundedRectangle(cornerRadius: Metrics.radius))
    }

    private var fill: Color {
        isSelected ? TitheColors.creamDark : TitheColors.groundTile.opacity(Metrics.unselectedFillOpacity)
    }

    private var lineColor: Color {
        isSelected
            ? TitheColors.inkLightMode.opacity(Metrics.selectedLineOpacity)
            : TitheColors.creamInk.opacity(Metrics.unselectedLineOpacity)
    }

    enum Metrics {
        // MEASURED NUDGE (iteration 3 → 4, `fork`'s own diff — pixel-scanned column, see the
        // phase report): the literal spec values (padding 20, gap 9, groupTopMargin 8) left the
        // whole pathCells block measurably shorter than the reference — headline top measured
        // 109px (54.5pt) low, Future-tile bottom 55px (27.5pt) low, Philanthropy top 23px
        // (11.5pt) low, CTA top within 1px (bottom-anchored correctly) — a deficit that grows
        // going UP the bottom-anchored stack, meaning this block (and the head gap below) needed
        // MORE height, not less. Same bundled-font/leading-vs-CSS gap class Phase 0/1 already
        // established, just larger here because it compounds across 3 cells.
        static let padding: CGFloat = 20 // `Tithe Prototype.dc.html:300/305`: the pathCell div is `padding:20px`.  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value: the earlier nudge existed only to make up the line-box height the type ramp was missing, and `.titheLineBox(_:)` now supplies that at the source — keeping both double-counts it.
        static let radius: CGFloat = TitheRadius.block // 18
        // SECOND FIX (2026-09-03, cross-screen-diagnosis.md Part C·1): reverted to the literal
        // spec value (9, was 14). The `groupTopMargin` double-nudge below was reverted 14->8
        // (2026-09-02) but this sibling constant — the OTHER additive delta
        // `batch1-residual-diagnosis.md` named above the pathCells block — was left unchanged,
        // confirmed by re-reading current source. Measured (`fork`, Future-cell-top): REF
        // 452.0pt vs SHOT 440.0pt, -12.0pt, while cell height itself already matched (93.0pt vs
        // 92.0pt) — the block sat too TALL internally, not mispositioned; +5pt/gap x 2 gaps
        // (Future->Fitness, Fitness->Philanthropy) = +10pt of the excess, consistent with why the
        // groupTopMargin fix alone only bought -0.52pp (8.12%->7.60%). Fixed in the other of the
        // two named places, matching the same "fixed in ONE place, not two" reasoning.
        static let gap: CGFloat = 9 // VStack gap between cells — `Tithe Prototype.dc.html`'s literal `pathCells` spec, `gap:9px`
        // DOUBLE-NUDGE FIX (2026-09-02, batch1-residual-diagnosis.md Part 3): reverted to the
        // literal spec value (8, was 14). `ForkScreen.Metrics.gap` (30, its own measured nudge
        // from spec's 24) is the screen's single `VStack(spacing:)` before `pathCells` AND before
        // the CTA — CSS flex `gap` and a child's `margin-top` are additive in the spec (24+8=32
        // combined above the cells), but both terms were independently nudged upward here without
        // reconciling that they stack, compounding into an ~11pt overshoot (measured: the whole
        // headline+cells block sat 11-13pt higher than the reference despite the CTA still
        // bottom-anchoring correctly). Fixed in ONE place, not two: `ForkScreen.Metrics.gap`
        // already does double duty as the primary spacer above pathCells, so it doesn't need a
        // second additive top-margin stacked on top of it here.
        static let groupTopMargin: CGFloat = 8
        static let unselectedFillOpacity: Double = 0.92
        /// `rgba(43,31,20,0.66)` — matches `inkLightMode`'s own hex almost exactly.
        static let selectedLineOpacity: Double = 0.66
        /// `rgba(245,241,234,0.72)` — new value, see the type doc comment.
        static let unselectedLineOpacity: Double = 0.72
    }
}

// MARK: - TitheDealCell ("dealCells" — theDeal's key/value pairs)

/// `00-SHELL.md`'s `dealCells` row. Key: Futura 11/0.22em uppercase at a NEW opacity (0.52 — not
/// in the central ladder; closest named rungs are `.half` 0.5 and `.soft` 0.66, neither matches,
/// so the literal ships here per the same reasoning as `TithePathCell.Metrics` above). Value:
/// `statementInk`, either the money rung (Bold 54, tracking −0.035em — a DIFFERENT tracking from
/// `recordFigure`'s own 54pt/−0.045em rung; same font face+size, different tracking constant per
/// row) or the sentence rung (Medium 21, tracking −0.015em — `02-TOKENS §3`'s own documented
/// "call site needing 21pt applies its own `.custom(Face.medium, size: 21, ...)`" escape hatch,
/// since `stepBody` fixes 20pt).
struct TitheDealCell: View {
    enum ValueStyle {
        case money, sentence
    }

    let key: String
    let value: String
    let style: ValueStyle

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.keyToValueGap) {
            TitheMicroLabel(key, tone: .faint, ink: TitheColors.creamInk)
                .opacity(Metrics.keyOpacityOverride)
            Text(value)
                .font(valueFont)
                .tracking(valueTracking)
                .foregroundStyle(TitheColors.statementInk)
                .titheLineBox(valueLineBox)
                .frame(maxWidth: Metrics.maxValueWidth, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var valueFont: Font {
        switch style {
        case .money: return TitheTypography.recordFigure // Bold 54 — face+size only, tracking overridden below
        case .sentence: return Font.custom(TitheTypography.Face.medium, size: 21, relativeTo: .title2)
        }
    }

    private var valueTracking: CGFloat {
        switch style {
        case .money: return Metrics.moneyTracking
        case .sentence: return Metrics.sentenceTracking
        }
    }

    /// 2026-09-03 (line-height round). Replaces `Metrics.valueLineSpacing`,
    /// a `2` described in its own comment as a "small positive nudge over
    /// natural leading" for a `line 1.22` role — i.e. an estimate, not the box.
    ///
    /// `.money` is 02-TOKENS §3's "Deal money value | Bold | 54 | 1.22" row —
    /// the one row §3 leaves tokenless ("inline on `dealCells`"), which is why
    /// the FONT stays inline here while the LINE BOX is named.
    ///
    /// 2026-09-03 DATED CORRECTION (Phase 7 Task 0d). `.sentence` returned
    /// `.stepBody` and this comment argued the borrow was the honest option:
    /// "§3 gives the 'Step text, deal sentence | 20–21 | 1.24' role exactly
    /// ONE line box, fixed at 20 … 21 × 1.24 = 26.04, a 1.24pt shortfall …
    /// Reported rather than closed by minting a 21pt rung the table forbids."
    ///
    /// Two things were wrong with that. The arithmetic assumed 1.24; the
    /// MARKUP does not. `Tithe Prototype.dc.html:321` draws the deal cell's
    /// value div at `line-height:1.22` for BOTH rungs `vSize` can take, and
    /// `:1064` sets the sentence rung's `vSize: '21px'` — so the box is
    /// 21 × 1.22 = **25.62**, and `stepBody`'s 24.8 was 0.82pt short of the
    /// real number, not 1.24pt short of an assumed one. And §3 is a TABLE GAP
    /// here, not a prohibition: the same file already carries five rungs read
    /// straight off the markup for exactly this reason. `.dealSentence` (21 /
    /// 1.22, citation on the case) is that rung. §3 is unamended and the gap
    /// stays reported.
    ///
    /// `.money` is 02-TOKENS §3's "Deal money value | Bold | 54 | 1.22" row —
    /// the one row §3 leaves tokenless ("inline on `dealCells`"), which is why
    /// the FONT stays inline here while the LINE BOX is named. Note both rungs
    /// now resolve to the same 1.22 the markup gives them, from one
    /// declaration.
    private var valueLineBox: TitheTypography.LineBox {
        switch style {
        case .money: return .dealMoneyValue
        case .sentence: return .dealSentence
        }
    }

    enum Metrics {
        static let gap: CGFloat = 26 // `Tithe Prototype.dc.html:315`: the dealCells column is `gap:26px`.  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value: the earlier nudge existed only to make up the line-box height the type ramp was missing, and `.titheLineBox(_:)` now supplies that at the source — keeping both double-counts it.
        static let groupTopMargin: CGFloat = 8 // `Tithe Prototype.dc.html:315`: `margin-top:8px` on the same div.  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value: the earlier nudge existed only to make up the line-box height the type ramp was missing, and `.titheLineBox(_:)` now supplies that at the source — keeping both double-counts it.
        /// `Tithe Prototype.dc.html:319`: each deal cell is
        /// `display:flex;flex-direction:column;gap:8px` — the key over its value.
        ///
        /// CORRECTED 2026-09-03 (Phase 8 Task 0a) from a bare literal `6`. The
        /// 6 carried no citation and was 2pt under the markup; it survived
        /// because the Futura key above it was rendering 3.1pt TOO TALL, so the
        /// cell's total came out close by cancellation. Fixing the Futura line
        /// box (Task 0a) removed the padding and exposed the short gap:
        /// `theDeal`'s bottom-anchored column came up 9.3pt short and its
        /// headline measured 9.5pt low, converging by ≈3pt per cell down the
        /// column — the exact signature of three cells each 3.1pt shy.
        static let keyToValueGap: CGFloat = 8
        static let maxValueWidth: CGFloat = 300
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
        /// `rgba(245,241,234,0.52)` — see the type doc comment; `TitheMicroLabel`'s own `.faint`
        /// tone is 0.58, so this ships as a direct opacity override rather than a `Tone` case
        /// (the difference is a new, unnamed ladder value, not a new named tone).
        static let keyOpacityOverride: Double = 0.52 / TitheOpacity.faint // renders at the measured 0.52 net
        /// "54 × −0.035" — the dealCells money rung, distinct from `recordFigure`'s own
        /// −0.045em tracking at the same 54pt size.
        static let moneyTracking: CGFloat = -1.89
        /// "21 × −0.015"
        static let sentenceTracking: CGFloat = -0.315
    }
}

// MARK: - TitheStepsList ("steps" — howItWorks' numbered list)

/// `00-SHELL.md`'s `steps` row: VStack gap 24, margin-top 6. Number Futura 11/0.22em `skye`.
/// Text `stepBody` (Medium 20/1.24/−0.02em — 02-TOKENS §3's exact rung for this role), max
/// width 310, `statementInk`.
struct TitheStepsList: View {
    struct Step {
        let number: String
        let text: String
    }

    let steps: [Step]

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.gap) {
            ForEach(Array(steps.enumerated()), id: \.offset) { _, step in
                VStack(alignment: .leading, spacing: Metrics.numberToTextGap) {
                    // "Number Futura 11/0.22em skye" — full opacity, not the `.faint` alpha
                    // ladder; `.tabActive` is the existing `Tone` case that already resolves to
                    // `TitheOpacity.full` (1.0), reused here rather than adding a new tone.
                    TitheMicroLabel(step.number, tone: .tabActive, ink: TitheColors.skye)
                    Text(step.text)
                        .font(TitheTypography.stepBody)
                        .tracking(TitheTypography.RedesignTracking.stepBody)
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.stepBody)
                        .frame(maxWidth: Metrics.maxTextWidth, alignment: .leading)
                }
            }
        }
        .padding(.top, Metrics.groupTopMargin)
    }

    enum Metrics {
        static let gap: CGFloat = 24 // `Tithe Prototype.dc.html:139`: the steps column is `gap:24px`.  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value: the earlier nudge existed only to make up the line-box height the type ramp was missing, and `.titheLineBox(_:)` now supplies that at the source — keeping both double-counts it.
        static let groupTopMargin: CGFloat = 6 // `Tithe Prototype.dc.html:139`: `margin-top:6px` on the same div.  // REVERTED 2026-09-03 (line-height round) to the prototype's own literal value: the earlier nudge existed only to make up the line-box height the type ramp was missing, and `.titheLineBox(_:)` now supplies that at the source — keeping both double-counts it.
        static let numberToTextGap: CGFloat = 6
        static let maxTextWidth: CGFloat = 310
    }
}

#Preview("Path cells") {
    VStack(spacing: TithePathCell.Metrics.gap) {
        TithePathCell(name: "Future", line: "Your Tithe invests into your own financial future.", isSelected: true) {}
        TithePathCell(name: "Fitness", line: "Your Tithe is repaid in movement.", isSelected: false) {}
        TithePathCell(name: "Philanthropy", line: "Your Tithe goes to a worthy cause.", isSelected: false) {}
    }
    .padding(24)
    .background(TitheColors.ground)
}

#Preview("Deal cells") {
    VStack(alignment: .leading, spacing: TitheDealCell.Metrics.gap) {
        TitheDealCell(key: "You set the value", value: "$25", style: .money)
        TitheDealCell(key: "You move it", value: "Only if you end early", style: .sentence)
    }
    .padding(24)
    .background(TitheColors.ground)
}
