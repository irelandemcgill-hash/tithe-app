import SwiftUI

// MARK: - Session-loop consequence states (Phase 6)
//
// `_claude_code/screens/06-session-loop.md`. Four nodes, all on
// `Tithe Prototype.dc.html`'s own `isNew` shell (`:526-529` list them as
// `'NEW'`); node definitions at `:1396-1427`.
//
// VOICE: the record states what happened and never judges the member for it.
// `conseqExpired`'s footnote reports the shortfall as a fact ("400 steps was
// not delivered. It stays on the record.") — no red, no exclamation, no
// re-prompt. `conseqCompleted` recedes: no celebration, no green.
//
// BOUNDARY: router-only visual. Nothing here touches consequence execution,
// `ConsequenceService`, or any money-path code — the "Done" CTAs take a
// fixture callback.

// MARK: - ConsequenceCarriedScreen (`conseqActive` / `conseqExpired`)

/// One surface, two states — `Tithe Prototype.dc.html:1396-1419` differ only in
/// headline, the `carried` block's window line, and the footnote. Built as a
/// single view driven by state, per `06-SCREEN-INDEX.md`'s own "build the base
/// surface once and drive the variant from state — do not fork the view."
///
/// Both are in the shell's `centeredFlow` list (`:748`), so the head is
/// centred; both set `gutter: '24px'`; both keep the shell's default back
/// button (`showBack = d.back !== false`, and neither sets `back`).
struct ConsequenceCarriedScreen: View {

    enum State: Equatable {
        /// "The movement is open." — the window is still running.
        case open
        /// "The two days passed." — the window closed with a shortfall.
        case expired
    }

    var state: State
    let delivered: String
    let target: String
    let fraction: Double
    let shortfall: String
    /// Plan 5 (G15): the live window line ("1 day remaining"); nil keeps the node's literal by state.
    var windowLabel: String? = nil
    var doneAction: () -> Void = {}
    var backAction: () -> Void = {}

    var body: some View {
        ZStack {
            TitheGroundScreen(
                ground: .dark,
                contentTop: .centered,
                gutter: .dense,
                justify: .fill
            ) {
                VStack(spacing: 0) {
                    VStack(spacing: Metrics.headGap) {
                        TitheMicroLabel(Copy.eyebrow, tone: .faint)
                        Text(Copy.headline(for: state))
                            .font(TitheTypography.headlineBold)
                            .tracking(TitheTypography.RedesignTracking.headlineBold)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(TitheColors.creamInk)
                            .titheLineBox(.headlineBold)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity)

                    Spacer().frame(height: Metrics.gap)

                    TitheCarriedBlock(
                        value: delivered,
                        ofLine: Copy.ofLine(target: target),
                        fraction: fraction,
                        windowLine: windowLabel ?? Copy.windowLine(for: state)
                    )

                    // BOTH the footnote and the CTA block carry
                    // `margin-top:auto` in the shell (`:408`, `:412`). CSS
                    // splits the free space EQUALLY between two auto margins;
                    // two SwiftUI `Spacer`s do the same, which is why the
                    // footnote floats rather than sitting on the CTA.
                    Spacer(minLength: Metrics.gap)

                    Text(Copy.footnote(for: state, shortfall: shortfall))
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                        .titheLineBox(.subtitleSmall)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer(minLength: Metrics.gap)

                    TithePillButton(Copy.cta, action: doneAction)
                        .padding(.top, Metrics.ctaBlockTopPadding)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            TitheSessionChrome(backAction: backAction)
        }
    }

    /// Byte-identical to `:1396-1419`.
    enum Copy {
        static let eyebrow = "Carried"
        static let cta = "Done"

        static func headline(for state: State) -> String {
            switch state {
            case .open: return "The movement is open."
            case .expired: return "The two days passed."
            }
        }

        static func ofLine(target: String) -> String { "of \(target)" }

        static func windowLine(for state: State) -> String {
            switch state {
            case .open: return "2 days remaining"
            case .expired: return "Closed"
            }
        }

        static func footnote(for state: State, shortfall: String) -> String {
            switch state {
            case .open:
                return "Tithe reads this from Apple Health. Nothing is settled until the target is reached."
            case .expired:
                // The record states what happened. It does not judge the
                // member for it: a plain past-tense fact, no red, no
                // exclamation, no re-prompt.
                return "\(shortfall) was not delivered. It stays on the record."
            }
        }
    }

    enum Metrics {
        /// Shell head gap, non-statement.
        static let headGap: CGFloat = 11
        /// Shell content gap, non-statement default.
        static let gap: CGFloat = 28
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
        static let ctaBlockTopPadding: CGFloat = 20
    }
}

// MARK: - ConsequenceCompletedScreen (`conseqCompleted`)

/// `Tithe Prototype.dc.html:1405-1410`: `gutter: '24px'`, `low: true`
/// (content top 583), `gap: '34px'`. It carries no content block, so the
/// shell's own derived `stmt` flag is true (`:754`) — statement headline at 38,
/// bottom-anchored, CTA flush under it with no padding-top. Settled recedes.
struct ConsequenceCompletedScreen: View {
    let target: String
    var doneAction: () -> Void = {}
    var backAction: () -> Void = {}

    var body: some View {
        ZStack {
            TitheGroundScreen(
                ground: .dark,
                contentTop: .low,
                gutter: .dense,
                justify: .bottom
            ) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(Copy.headline(target: target))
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
                        // 2026-09-03 DATED CORRECTION (Phase 7 Task 0c). Was
                        // `.subLarge` (1.45). `conseqCompleted` carries no
                        // `:754` hasBlock block at all (headline + sub + CTA
                        // only), so `stmt` DERIVES to true and the sub's lead
                        // is `subLead: stmt ? '1.5' : '1.45'` = **1.50**. This
                        // file already treated the node as a statement screen
                        // everywhere else — `headGap` 16, `justify: .bottom`,
                        // and the 30ch statement measure below — so the 1.45
                        // box was the one place the screen disagreed with
                        // itself. Ground truth settles it, not consistency for
                        // its own sake.
                        .titheLineBox(.subLargeStatement)
                        .frame(maxWidth: TitheSubMeasure.statement.points, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer().frame(height: Metrics.gap)

                    TithePillButton(Copy.cta, action: doneAction)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            TitheSessionChrome(backAction: backAction)
        }
    }

    enum Copy {
        static func headline(target: String) -> String { "\(target) delivered." }
        static let sub = "Settled. Nothing is carried."
        static let cta = "Done"
    }

    enum Metrics {
        /// Statement head gap.
        static let headGap: CGFloat = 16
        /// The node's own `gap: '34px'`.
        static let gap: CGFloat = 34
        // REMOVED 2026-09-03 (Phase 7 Task 0b): the local `subMeasure`
        // constant is superseded by `TitheSubMeasure`, which carries all
        // THREE of `Tithe Prototype.dc.html:869`'s branches (30/28/33ch) in
        // one place instead of the statement branch being re-transcribed per
        // screen. Same number, one source; the call site names the branch it
        // derived.
    }
}

// MARK: - ConsequenceConfirmScreen (`conseqConfirm`)

/// `Tithe Prototype.dc.html:1421-1427`: statement, photo `bedroom-tithe`,
/// `gap: '30px'`, eyebrow "Transfer pending", headline "$25 to American Red
/// Cross.", sub "Tithe is watching for it.", CTA "Done".
///
/// The eyebrow earns its place here (`03-PRIMITIVES.md` §4: "Eyebrows only
/// when the state cannot be inferred from the screen") — nothing else on the
/// screen says the transfer has not settled yet. Statement eyebrow ink is
/// `rgba(245,241,234,0.62)` (`:860`), not `inkFaint`.
struct ConsequenceConfirmScreen: View {
    let headline: String
    /// Hunt #17 (2026-09-20). Injected, defaulted to exactly what this screen drew before, so
    /// every existing call site (the fixture route, the preview) is byte-identical. `nil` draws
    /// no eyebrow at all — the `Text` and its `Spacer` both go; nothing is re-spaced.
    var eyebrow: String? = Copy.eyebrow
    var sub: String = Copy.sub
    var doneAction: () -> Void = {}
    var backAction: () -> Void = {}

    var body: some View {
        ZStack {
            TitheStatementScreen(photo: Metrics.photoAsset) {
                VStack(alignment: .leading, spacing: 0) {
                    if let eyebrow {
                        TitheMicroLabel(
                            eyebrow,
                            tone: .flat,
                            ink: TitheColors.statementInk.opacity(Metrics.eyebrowOpacity)
                        )

                        Spacer().frame(height: Metrics.headGap)
                    }

                    Text(headline)
                        .font(TitheTypography.statementHeadline)
                        .tracking(TitheTypography.RedesignTracking.statementHeadline)
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.statementHeadline)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer().frame(height: Metrics.headGap)

                    Text(sub)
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
            TitheSessionChrome(backAction: backAction)
        }
    }

    /// Hunt #17 (2026-09-20). A Future exit ends `.owed` and the eyebrow earns its place
    /// (nothing else says the transfer has not settled). A charity exit that reaches this node is
    /// `.completed` — the gift is made, so "Transfer pending"/"Tithe is watching for it." are both
    /// false. The settled words already exist: `ConsequenceCompletedScreen.Copy.sub`, register row
    /// 149, final. No string is written; the eyebrow is simply not drawn.
    static func copy(for outcome: ConsequenceOutcome, method: TitheMethod?) -> (eyebrow: String?, sub: String) {
        if method == .cause && outcome == .completed {
            return (nil, ConsequenceCompletedScreen.Copy.sub)
        }
        return (Copy.eyebrow, Copy.sub)
    }

    enum Copy {
        static let eyebrow = "Transfer pending"
        static let sub = "Tithe is watching for it."
        static let cta = "Done"
    }

    enum Metrics {
        /// `assets/img/bedroom-tithe.png`.
        static let photoAsset = "conseqConfirmGround-default"
        static let headGap: CGFloat = 16
        static let gap: CGFloat = 30
        /// `Tithe Prototype.dc.html:860` — statement eyebrow ink.
        static let eyebrowOpacity: Double = 0.62
        // REMOVED 2026-09-03 (Phase 7 Task 0b): the local `subMeasure`
        // constant is superseded by `TitheSubMeasure`, which carries all
        // THREE of `Tithe Prototype.dc.html:869`'s branches (30/28/33ch) in
        // one place instead of the statement branch being re-transcribed per
        // screen. Same number, one source; the call site names the branch it
        // derived.
    }
}

// `#Preview` is NOT implicitly DEBUG-only — it expands in Release too, so a preview
// that names the `#if DEBUG` `ScreenFixtures` breaks the Release build exactly the way
// a property default did. The previews stay fixture-driven; the fence is what keeps
// them out of Release (integration plan Part 1, Task 1).
#if DEBUG
#Preview("conseqActive") {
    ConsequenceCarriedScreen(state: .open,
                             delivered: ScreenFixtures.carriedDeliveredLabel,
                             target: ScreenFixtures.fitnessStepTargetLabel,
                             fraction: ScreenFixtures.carriedFraction,
                             shortfall: ScreenFixtures.carriedShortfallLabel)
}
#Preview("conseqExpired") {
    ConsequenceCarriedScreen(state: .expired,
                             delivered: ScreenFixtures.carriedDeliveredLabel,
                             target: ScreenFixtures.fitnessStepTargetLabel,
                             fraction: ScreenFixtures.carriedFraction,
                             shortfall: ScreenFixtures.carriedShortfallLabel)
}
#Preview("conseqCompleted") { ConsequenceCompletedScreen(target: ScreenFixtures.fitnessStepTargetLabel) }
#Preview("conseqConfirm") { ConsequenceConfirmScreen(headline: ScreenFixtures.conseqConfirmHeadline) }
#endif
