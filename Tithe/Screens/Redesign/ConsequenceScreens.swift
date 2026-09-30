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

// MARK: - ConsequenceCarriedScreen (E8 Carried / E8c The time passed)

/// Step 3, Task 14: E8 and E8c as the board draws them (`Session Loop Workbench.dc.html`). Covers,
/// so no back chevron and no tab bar.
///
/// `.open` is E8: the left-aligned column at 110 (`gap:18px`), the "Carried" eyebrow (Futura 12
/// caps at 85%), "The movement is open." (Bold 44), the block (`#2E1F13`, radius 22, padding
/// 20 / 22, gap 12: the delivered figure Bold 30 with "of 8,000 steps" Roman 20 at 70%, the track
/// 5pt in skye over cream 15%, the days line P-160 Roman 15 at 60%), the footnote P-159 (Roman
/// 15 / 1.35 at 75%), and the quiet-tone "Done".
///
/// `.expired` is E8c: the statement column at 150, P-139 "The time passed." (Bold 44) over P-155
/// (Roman 19 at 75%), no block and no days-remaining line, and the quiet-tone "Done".
struct ConsequenceCarriedScreen: View {

    enum State: Equatable {
        /// E8, "The movement is open.": the earn-back window is still running.
        case open
        /// E8c, "The time passed.": the time ran out with a shortfall.
        case expired
    }

    var state: State
    let delivered: String
    let target: String
    let fraction: Double
    /// The live days line ("1 day remaining", P-160); nil keeps the fixture's by state.
    var windowLabel: String? = nil
    /// E8c's P-155 sentence, composed by the mapping (`RedesignSessionLoopMapping.passedLine`).
    var passedLine: String = ""
    var doneAction: () -> Void = {}

    var body: some View {
        switch state {
        case .open: carried
        case .expired: passed
        }
    }

    private var carried: some View {
        TitheExitGateFrame(contentTop: Metrics.carriedTop, gap: Metrics.gap) {
            TitheMicroLabel(Copy.eyebrow, variant: .value, tone: .flat, ink: TitheDark.ink85)
            Text(Copy.headline(for: .open))
                .font(TitheTypography.displayHeadline)
                .tracking(TitheTypography.RedesignTracking.homeSoonHeadline)
                .foregroundStyle(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            block
            Text(Copy.footnote)
                .font(TitheTypography.Handoff.body)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.homeCellLabel)
                .fixedSize(horizontal: false, vertical: true)
        } actions: {
            TithePillButton(Copy.cta, style: .quietTone, action: doneAction)
        }
    }

    private var block: some View {
        VStack(alignment: .leading, spacing: Metrics.blockGap) {
            (Text(delivered)
                .font(TitheTypography.homeTitleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeCellFigure)
                .foregroundColor(TitheDark.ink)
             + Text(" " + Copy.ofLine(target: target))
                .font(TitheTypography.homeStatementBody)
                .foregroundColor(TitheDark.ink70))
                .fixedSize(horizontal: false, vertical: true)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(TitheDark.ink.opacity(TitheOpacity.light))
                    Capsule().fill(TitheColors.skye)
                        .frame(width: geo.size.width * min(1, max(0, fraction)))
                }
            }
            .frame(height: Metrics.trackHeight)
            .accessibilityHidden(true)
            Text(windowLabel ?? Copy.windowLine(for: .open))
                .font(TitheTypography.Handoff.body)
                .foregroundStyle(TitheDark.ink60)
                .titheLineBox(.homeCellLabel)
        }
        .padding(.vertical, Metrics.blockVerticalPadding)
        .padding(.horizontal, Metrics.blockHorizontalPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Metrics.blockRadius).fill(TitheDark.tile))
        .accessibilityElement(children: .combine)
    }

    private var passed: some View {
        TitheExitGateFrame(contentTop: Metrics.statementTop, gap: Metrics.gap) {
            Text(Copy.headline(for: .expired))
                .font(TitheTypography.displayHeadline)
                .tracking(TitheTypography.RedesignTracking.homeSoonHeadline)
                .foregroundStyle(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(passedLine)
                .font(TitheTypography.subLarge)
                .foregroundStyle(TitheDark.ink75)
                // The board's 19 / 1.35 line, full column width (no shell measure): the 19pt
                // box at 1.32, the nearest rung (`labelLarge`; Neue Haas lays every face at 1.0 em).
                .titheLineBox(.labelLarge)
                .fixedSize(horizontal: false, vertical: true)
        } actions: {
            TithePillButton(Copy.cta, style: .quietTone, action: doneAction)
        }
    }

    enum Copy {
        static let eyebrow = "Carried"
        static let cta = "Done"

        /// `.open` FINAL; `.expired` P-139 (FINAL, addendum 47), replacing "The two days passed."
        static func headline(for state: State) -> String {
            switch state {
            case .open: return "The movement is open."
            case .expired: return "The time passed."
            }
        }

        static func ofLine(target: String) -> String { "of \(target)" }

        /// P-160 (FINAL) "%d days remaining" by the mapping's `windowLine`; these are the fixture's.
        static func windowLine(for state: State) -> String {
            switch state {
            case .open: return "2 days remaining"
            case .expired: return "Closed"
            }
        }

        /// P-159 (FINAL, addendum 47).
        static let footnote = "Tithe reads this from Apple Health. Nothing is settled until the target is reached."
        /// P-155 (FINAL): E8c's line, replacing "N steps were not delivered."
        static let passedFormat = "%@ of %@ steps delivered. It stays on the record."
    }

    enum Metrics {
        /// E8: `padding:110px 28px 28px;gap:18px`; E8c: `padding:150px …`.
        static let carriedTop: CGFloat = 110
        static let statementTop: CGFloat = 150
        static let gap: CGFloat = 18
        /// The block: `border-radius:22px;padding:20px 22px;gap:12px`, the track `height:5px`.
        static let blockRadius: CGFloat = 22
        static let blockVerticalPadding: CGFloat = 20
        static let blockHorizontalPadding: CGFloat = 22
        static let blockGap: CGFloat = 12
        static let trackHeight: CGFloat = 5
    }
}

// MARK: - ConsequenceCompletedScreen (E8b Settled)

/// Step 3, Task 14: E8b as the board draws it: the statement column at 150 (`gap:18px`), "8,000
/// steps delivered." (Bold 44, receding to 85%), "Settled. Nothing is carried." (Roman 19 at 75%),
/// the quiet-tone "Done". A cover, so no back chevron. With no figure on record (an exit with no
/// goal, or one whose reason the flow cannot read) the settled line stands alone, in the
/// headline's place: nothing claims a delivery that is not on record.
struct ConsequenceCompletedScreen: View {
    /// The delivered figure ("8,000 steps"), or nil when none is on record.
    let target: String?
    var doneAction: () -> Void = {}

    var body: some View {
        TitheExitGateFrame(contentTop: Metrics.top, gap: Metrics.gap) {
            Text(target.map(Copy.headline(target:)) ?? Copy.sub)
                .font(TitheTypography.displayHeadline)
                .tracking(TitheTypography.RedesignTracking.homeSoonHeadline)
                .foregroundStyle(TitheDark.ink85)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if target != nil {
                Text(Copy.sub)
                    .font(TitheTypography.subLarge)
                    .foregroundStyle(TitheDark.ink75)
                    // The board's 19 / 1.35 line, full column width (no shell measure): the 19pt
                // box at 1.32, the nearest rung (`labelLarge`; Neue Haas lays every face at 1.0 em).
                .titheLineBox(.labelLarge)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } actions: {
            TithePillButton(Copy.cta, style: .quietTone, action: doneAction)
        }
    }

    enum Copy {
        static func headline(target: String) -> String { "\(target) delivered." }
        static let sub = "Settled. Nothing is carried."
        static let cta = "Done"
    }

    enum Metrics {
        /// `padding:150px 28px 28px;gap:18px`.
        static let top: CGFloat = 150
        static let gap: CGFloat = 18
    }
}

// MARK: - E9's presentation (one place, so the app and the fixture route present it alike)

extension View {
    /// E9 as a sheet: large detent, `TitheDark.tile`, radius 28 (the G2e and B4 sheet grammar).
    func titheShieldRestoreFailedSheet(isPresented: Binding<Bool>, onContinue: @escaping () -> Void) -> some View {
        sheet(isPresented: isPresented) {
            ShieldRestoreFailedSheet(continueAction: onContinue)
                .presentationDetents([.large])
                .presentationBackground(TitheDark.tile)
                .presentationCornerRadius(ShieldRestoreFailedSheet.Metrics.radius)
                .interactiveDismissDisabled()
        }
    }
}

// MARK: - ShieldRestoreFailedSheet (E9)

/// Step 3, Task 14: E9 as the board draws it, an in-app sheet in place of the system alert (her
/// ruling Q19; the alert could not be styled and said "session", "owed" and "charged"). The card
/// (`#2E1F13`, radius 28, `padding:28px 24px;gap:14px`): "The shield didn't come back." (Bold 30),
/// P-140 (Roman 16 / 1.35 at 75%), the quiet-tone "Continue" 8pt lower. `TitheApp` presents it as
/// a sheet (large detent, `TitheDark.tile`, radius 28, as G2e and B4); inside a cover that is
/// already up (Home's terminal cover on a Fitness exit) the flow draws the same card centred on
/// the ground, as the board's frame does.
struct ShieldRestoreFailedSheet: View {
    /// True inside a cover: the card sits centred on the ground.
    var onGround: Bool = false
    var continueAction: () -> Void = {}

    var body: some View {
        if onGround {
            ZStack {
                TitheDark.ground.ignoresSafeArea()
                card
                    .background(RoundedRectangle(cornerRadius: Metrics.radius).fill(TitheDark.tile))
                    .padding(.horizontal, Metrics.gutter)
            }
            .preferredColorScheme(.dark)
        } else {
            ScrollView(.vertical, showsIndicators: false) { card }
                .scrollBounceBehavior(.basedOnSize)
                .preferredColorScheme(.dark)
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: Metrics.gap) {
            Text(Copy.title)
                .font(TitheTypography.homeTitleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeTitleHeadline)
                .foregroundStyle(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(Copy.body)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.bodySmall)
                .fixedSize(horizontal: false, vertical: true)
            TithePillButton(Copy.continueCTA, style: .quietTone, action: continueAction)
                .padding(.top, Metrics.ctaTop)
        }
        .padding(.vertical, Metrics.verticalPadding)
        .padding(.horizontal, Metrics.horizontalPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    enum Copy {
        /// FINAL (`CopyBank.ShieldRestore.failedTitle`'s words).
        static let title = "The shield didn't come back."
        /// P-140 (FINAL, addendum 47): "nothing is owed" became "nothing is carried".
        static let body = "Your apps could not be shielded again, so the time ended. Nothing moved and nothing is carried. Start again whenever you like."
        /// FINAL.
        static let continueCTA = "Continue"
    }

    enum Metrics {
        static let radius: CGFloat = 28
        static let verticalPadding: CGFloat = 28
        static let horizontalPadding: CGFloat = 24
        static let gap: CGFloat = 14
        static let ctaTop: CGFloat = 8
        static let gutter: CGFloat = 28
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
                             fraction: ScreenFixtures.carriedFraction)
}
#Preview("conseqExpired") {
    ConsequenceCarriedScreen(state: .expired,
                             delivered: ScreenFixtures.carriedDeliveredLabel,
                             target: ScreenFixtures.fitnessStepTargetLabel,
                             fraction: ScreenFixtures.carriedFraction,
                             passedLine: ScreenFixtures.carriedPassedLine)
}
#Preview("conseqCompleted") { ConsequenceCompletedScreen(target: ScreenFixtures.fitnessStepTargetLabel) }
#Preview("shieldRestoreFailed") { ShieldRestoreFailedSheet(onGround: true) }
#Preview("conseqConfirm") { ConsequenceConfirmScreen(headline: ScreenFixtures.conseqConfirmHeadline) }
#endif
