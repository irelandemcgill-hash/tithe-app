import SwiftUI

// MARK: - Session-loop consequence states (Phase 6)
//
// `_claude_code/screens/06-session-loop.md`. Four nodes, all on
// `Tithe Prototype.dc.html`'s own `isNew` shell (`:526-529` list them as
// `'NEW'`); node definitions at `:1396-1427`.
//
// VOICE: the record states what happened and never judges the member for it.
// E8c states what was delivered as a fact (P-155, "1,100 of 1,500 steps
// delivered. It stays on the record.") — no red, no exclamation, no re-prompt.
// E8b recedes: no celebration, no green. (DATED CORRECTION 2026-09-30: this
// quoted the retired shortfall footnote.)
//
// BOUNDARY: no screen here touches consequence execution, `ConsequenceService`
// or any money-path code; every action is a closure the Integration layer
// supplies (`RedesignTerminalFlow`, `RedesignExitChain`, and for E4 and E5
// `RedesignConsequenceClaimFlow`, the one seam that reaches the rail).

// MARK: - ConsequenceCarriedScreen (E8 Carried / E8c The time passed)

/// Step 3, Task 14: E8 and E8c as the board draws them (`Session Loop Workbench.dc.html`). Covers,
/// so no back chevron and no tab bar.
///
/// `.open` is E8: the left-aligned column at 110 (`gap:18px`), the "Carried" eyebrow (Futura 12
/// caps at 85%), "The movement is open." (Bold 44), the block (`#2E1F13`, radius 22, padding
/// 20 / 22, gap 12: per goal still short, the delivered figure Bold 30 with "of 8,000" Roman 20
/// at 70%, "steps delivered" Roman 15 at 75% (as H11 Carried) and the 5pt track in skye over
/// cream 15%; then the days line P-160 Roman 15 at 60%), the footnote P-159 (Roman 15 / 1.35 at
/// 75%), and the quiet-tone "Done". A compound goal draws one row per goal still short (B2 fix
/// round, controller ruling), never a met one.
///
/// `.expired` is E8c. DATED CORRECTION 2026-10-01 (her handoff): the delivered figure over its
/// caption, a 6pt bar, P-139, P-155's second sentence and P-177, then the quiet-tone "Done"; see passed.
struct ConsequenceCarriedScreen: View {

    enum State: Equatable {
        /// E8, "The movement is open.": the earn-back window is still running.
        case open
        /// E8c, "The time passed.": the time ran out with a shortfall.
        case expired
    }

    /// One goal's row in E8's block (`RedesignSessionLoopMapping.carriedRows`).
    struct Row: Equatable, Hashable {
        /// "3,200".
        let delivered: String
        /// The target figure, bare ("8,000"): the unit is on the delivered line beneath.
        let target: String
        /// "steps delivered", as H11 Carried builds it (the unit and
        /// `CopyBank.Home.deliveredCaption`, composed by the mapping).
        let deliveredLabel: String
        let fraction: Double
    }

    var state: State
    /// E8's rows, one per goal still short. Empty on E8c, which draws no block.
    var rows: [Row] = []
    /// The live days line ("1 day remaining", P-160); nil keeps the fixture's by state.
    var windowLabel: String? = nil
    var doneAction: () -> Void = {}

    /// E8c's VoiceOver lead (carried from E7's review): the hero group, or with no figure the
    /// three-line group. One binding, one lead in the tree at a time.
    private enum Lead { case hero, lines }
    @AccessibilityFocusState private var lead: Lead?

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
            // R1 (step 3 picture fixes, T4, 2026-09-30): E8's delivered, days and footnote lines
            // at 16 (the board's Roman 15).
            Text(Copy.footnote)
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.bodySmall)
                .fixedSize(horizontal: false, vertical: true)
        } actions: {
            TithePillButton(Copy.cta, style: .quietTone, action: doneAction)
        }
    }

    private var block: some View {
        VStack(alignment: .leading, spacing: Metrics.blockGap) {
            ForEach(rows, id: \.self) { row in
                (Text(row.delivered)
                    .font(TitheTypography.homeTitleHeadline)
                    .tracking(TitheTypography.RedesignTracking.homeCellFigure)
                    .foregroundColor(TitheDark.ink)
                 + Text(" " + Copy.ofLine(target: row.target))
                    .font(TitheTypography.homeStatementBody)
                    .foregroundColor(TitheDark.ink70))
                    .fixedSize(horizontal: false, vertical: true)
                Text(row.deliveredLabel)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.bodySmall)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(TitheDark.ink.opacity(TitheOpacity.light))
                        Capsule().fill(TitheColors.skye)
                            .frame(width: geo.size.width * min(1, max(0, row.fraction)))
                    }
                }
                .frame(height: Metrics.trackHeight)
                .accessibilityHidden(true)
            }
            Text(windowLabel ?? Copy.windowLine(for: .open))
                .font(TitheTypography.bodySmall)
                .foregroundStyle(TitheDark.ink60)
                .titheLineBox(.bodySmall)
        }
        .padding(.vertical, Metrics.blockVerticalPadding)
        .padding(.horizontal, Metrics.blockHorizontalPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Metrics.blockRadius).fill(TitheDark.tile))
        .accessibilityElement(children: .combine)
    }

    /// Her E8c (2026-10-01, register addendum 56): the delivered figure (Bold 96) over "of 8,000
    /// steps delivered", a 6pt bar (cream 45% on cream 15%), then her three lines (Roman 19 at 75%,
    /// 8 apart): P-139, P-155's second sentence, P-177. R-E8c-1: a further goal still short is its
    /// delivered line over its own bar (derived, for her word). No goal short draws no figure.
    private var passed: some View {
        TitheExitGateFrame(contentTop: Metrics.statementTop, gap: Metrics.gap) {
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                if index == 0 {
                    TitheExitGateFigure(value: row.delivered, label: Copy.passedCaption(row), scale: .large)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($lead, equals: .hero)
                } else {
                    Text(Copy.passedFurtherLine(row))
                        .font(TitheTypography.bodyLarge)
                        .foregroundStyle(TitheDark.ink75)
                        .titheLineBox(.homeFigureCaption)
                }
                PassedBar(fraction: row.fraction)
            }
            VStack(alignment: .leading, spacing: Metrics.passedLineGap) {
                passedSentence(Copy.headline(for: .expired))
                passedSentence(Copy.onRecordLine)
                passedSentence(Copy.appsOpenLine)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(rows.isEmpty ? .isHeader : [])
            .accessibilityFocused($lead, equals: .lines)
        } actions: {
            TithePillButton(Copy.cta, style: .quietTone, action: doneAction)
        }
        .onAppear { DispatchQueue.main.async { lead = rows.isEmpty ? .lines : .hero } }
    }

    /// Her 19 line, full column width: the 19pt box at 1.32 (`labelLarge`), as E8b's.
    private func passedSentence(_ text: String) -> some View {
        Text(text)
            .font(TitheTypography.subLarge)
            .foregroundStyle(TitheDark.ink75)
            .titheLineBox(.labelLarge)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Her 6pt bar: cream 45% on cream 15%, never red or green.
    private struct PassedBar: View {
        let fraction: Double

        var body: some View {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(TitheDark.ink.opacity(TitheOpacity.light))
                    Capsule().fill(TitheDark.passedFill)
                        .frame(width: geo.size.width * min(1, max(0, fraction)))
                }
            }
            .frame(height: Metrics.passedTrackHeight)
            .accessibilityHidden(true)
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
        /// Her E8c caption under the figure: "of 8,000 steps delivered" (E8's own pieces).
        static func passedCaption(_ row: Row) -> String { ofLine(target: row.target) + " " + row.deliveredLabel }
        /// R-E8c-1 (derived): a further goal still short, "10 of 30 min delivered".
        static func passedFurtherLine(_ row: Row) -> String { row.delivered + " " + passedCaption(row) }
        /// P-155's second sentence (FINAL), standing alone as her E8c draws it.
        static let onRecordLine = "It stays on the record."
        /// P-177 (FINAL, her handoff, addendum 57; true: `FitnessConsequenceService.handleExpired` clears the shields).
        static let appsOpenLine = "Your apps are open."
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
        /// Her E8c: 8 between the three lines, the bar 6 tall.
        static let passedLineGap: CGFloat = 8
        static let passedTrackHeight: CGFloat = 6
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

// MARK: - EarnBackScreen (E7)

/// Step 3, Task 13: E7 as the board draws it (`Session Loop Workbench.dc.html`, E7), the earn-back
/// lock, replacing the shipped `ActiveSessionView` for `.fitnessConsequenceActive`. The
/// photograph (400pt, the board's scrim: ground at 60% to clear at 28%, clear to 55%, then the
/// ground), then the column 56pt up into it (`padding:0 28px 28px;gap:22px`): the time-of-day
/// eyebrow (Futura 12 caps at 85%), what the first goal still short needs (Bold 96) over P-136
/// "steps to go" (Roman 18 at 75%), then for each goal its line (any goal after the hero) and its
/// own 6pt track right under it (red: this is the shield's schedule, which the red rule allows;
/// picture fixes T6 paired them), P-137 (Roman 17 / 1.35 at 75%), and the quiet
/// P-138 "Carry it forward instead" (Medium 16 at 66%, `TitheOpacity.soft`, centred). A cover: no chevron, no tab bar.
///
/// Her handoff (2026-10-01, addendum 56): three frames (`Frame`). Restored before the first read:
/// P-176 in the hero's place. No goal readable, or two ticks with no read: her no-goal frame.
struct EarnBackScreen: View {
    /// Her handoff (addendum 56): what E7's column draws. `.counting` is the board's E7; `.reading`
    /// is a restore before its first Health read (P-176); `.noGoal` is no goal readable, or two
    /// ticks (60 s) of reading with no read.
    enum Frame: Equatable { case counting, reading, noGoal }

    var frame: Frame = .counting
    /// The `.reading` frame's line: P-176 for a steps-only goal, P-184 otherwise
    /// (`RedesignSessionLoopMapping.readingLine(for:)`, addendum 65).
    var readingLine: String = Copy.readingSteps
    let eyebrow: String
    let figure: String?
    let figureLabel: String
    /// Each goal's line (nil for the hero) over its own track (picture fixes T6).
    var goals: [RedesignSessionLoopMapping.EarnBackGoal] = []
    /// P-137 on `.counting` and `.reading`, and on `.noGoal` when a goal is on record (the 60 s
    /// timeout); nil draws no line.
    let untilLine: String?
    /// P-182 (FINAL, addendum 65; R-H4) on `.noGoal` with no goal on record; nil draws no line.
    var endTimeLine: String? = nil
    var carryForwardAction: () -> Void = {}
    /// R-H3: the no-goal frame's quiet action, Tithe's page in Settings.
    var openSettingsAction: () -> Void = {}

    /// Fix round 1, C1: VoiceOver's place after the frame changes, the lead of whichever frame is
    /// drawn (the figure group, P-176, the no-goal headline). One binding: only one
    /// frame's lead is in the tree at a time.
    @AccessibilityFocusState private var leadFocused: Bool
    /// The counting frame's until-line when it is not the lead (a figure is): a binding nobody sets.
    @AccessibilityFocusState private var notLeadFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// C1: a frame change is a screen change, with focus moved to the new lead (no announcement:
    /// the focus move speaks the lead).
    static func movesFocus(from old: Frame, to new: Frame) -> Bool {
        old != new
    }

    var body: some View {
        // Fix round 3: the screen reads its own height so the photograph gives way on a short phone
        // (`Metrics.photoHeight(forScreenHeight:)`), as S5's does; on the SE the timeout frame's
        // "Open Settings" had fallen below the fold.
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                TitheDark.ground.ignoresSafeArea()
                VStack(spacing: 0) {
                    ZStack {
                        TitheCoverPhoto(name: Metrics.photo)
                        LinearGradient(stops: [
                            .init(color: TitheDark.ground.opacity(Metrics.scrimTop), location: 0),
                            .init(color: TitheDark.ground.opacity(0), location: 0.28),
                            .init(color: TitheDark.ground.opacity(0), location: 0.55),
                            .init(color: TitheDark.ground, location: 1),
                        ], startPoint: .top, endPoint: .bottom)
                    }
                    .frame(height: Metrics.photoHeight(forScreenHeight: proxy.size.height))
                    .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: Metrics.gap) {
                        TitheMicroLabel(eyebrow, variant: .value, tone: .flat, ink: TitheDark.ink85)
                        switch frame {
                        case .counting: countingColumn.transition(.opacity)
                        case .reading: readingColumn.transition(.opacity)
                        case .noGoal: noGoalColumn.transition(.opacity)
                        }
                    }
                    // I2: the frames dissolve; opacity only, so the cross-fade stays under Reduce Motion
                    // (the U2 swap's own form; `TitheAnimation.motion` would cut).
                    .animation(reduceMotion ? TitheAnimation.dissolve : TitheAnimation.dissolve, value: frame)
                    .padding(.horizontal, TitheExitGateMetrics.gutter)
                    .padding(.bottom, TitheExitGateMetrics.bottom)
                    .padding(.top, -Metrics.overlap)
                }
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        .onAppear {
            // Fix round 3: every frame's lead is focused when the cover opens (U2 and E8c do the same);
            // focus on the lead speaks it, so no announcement.
            DispatchQueue.main.async { leadFocused = true }
        }
        .onChange(of: frame) { old, new in
            if Self.movesFocus(from: old, to: new) {
                AccessibilityNotification.ScreenChanged().post()
                DispatchQueue.main.async { leadFocused = true }
            }
        }
    }

    /// The board's E7.
    @ViewBuilder
    private var countingColumn: some View {
        if let figure {
            TitheExitGateFigure(value: figure, label: figureLabel, scale: .large)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($leadFocused)
        }
        ForEach(Array(goals.enumerated()), id: \.offset) { _, goal in
            if let line = goal.line {
                Text(line)
                    .font(TitheTypography.bodyLarge)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.homeFigureCaption)
            }
            Track(fraction: goal.fraction)
        }
        // With every goal met there is no figure, so the lead (and VoiceOver's focus) is the until-line,
        // its header too. One until-line (one identity, so the frame does not re-mount it when the
        // figure goes); the focus binding is `leadFocused` only when it leads, `notLeadFocused` otherwise.
        untilLineView
            .accessibilityAddTraits(figure == nil ? .isHeader : [])
            .accessibilityFocused(figure == nil ? $leadFocused : $notLeadFocused)
        Spacer(minLength: 0)
        carryForwardLink
    }

    /// Her restored E7 (P-176): the words in the hero's place, no figure and no track until Health
    /// has been read once. P-137 and the carry link stay.
    @ViewBuilder
    private var readingColumn: some View {
        Text(readingLine)
            .font(TitheTypography.displayHeadline)
            .tracking(TitheTypography.RedesignTracking.homeSoonHeadline)
            .foregroundStyle(TitheDark.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .accessibilityFocused($leadFocused)
        untilLineView
        Spacer(minLength: 0)
        carryForwardLink
    }

    /// Her no-goal frame: the FINAL unreadable sub as her headline and line, P-163, P-182 (FINAL, addendum 65), and
    /// Tithe's Settings (R-H3). The carry link only when a goal is on record (the 60 s timeout while
    /// earn back is still deciding; controller ruling, fix round 1): with no goal there is no
    /// readable gap to carry.
    @ViewBuilder
    private var noGoalColumn: some View {
        // M1: two sentences for VoiceOver, not four fragments. The headline group keeps the
        // column's own gap between the headline and its line.
        VStack(alignment: .leading, spacing: Metrics.gap) {
            Text(Copy.unreadableHeadline)
                .font(TitheTypography.displayHeadline)
                .tracking(TitheTypography.RedesignTracking.homeSoonHeadline)
                .foregroundStyle(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(Copy.unreadableLine)
                .font(TitheTypography.subLarge)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.labelLarge)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityFocused($leadFocused)
        VStack(alignment: .leading, spacing: Metrics.lineGap) {
            bodyLine(Copy.healthUnreadable)
            // Fix round 3 (controller ruling): with a goal on record (the 60 s timeout) the true line is
            // P-137, which names the goal and the end; P-182 (FINAL, addendum 65) names no goal, so it
            // is drawn only when none is on record.
            if goals.isEmpty {
                if let endTimeLine { bodyLine(endTimeLine) }
            } else {
                untilLineView
            }
        }
        .accessibilityElement(children: .combine)
        Spacer(minLength: 0)
        if !goals.isEmpty { carryForwardLink }
        TitheQuietLink(Copy.settingsAction, font: TitheTypography.linkMedium16, action: openSettingsAction)
            .frame(maxWidth: .infinity)
    }

    /// P-137, drawn in one place for the counting and reading frames.
    @ViewBuilder
    private var untilLineView: some View {
        if let untilLine {
            Text(untilLine)
                .font(TitheTypography.bodyMedium)
                .foregroundStyle(TitheDark.ink75)
                .titheLineBox(.homeStatusBody)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var carryForwardLink: some View {
        TitheQuietLink(Copy.carryForwardInstead, font: TitheTypography.linkMedium16, action: carryForwardAction)
            .frame(maxWidth: .infinity)
    }

    /// Her 17 at 75% (P-163; P-182, FINAL, addendum 65).
    private func bodyLine(_ text: String) -> some View {
        Text(text)
            .font(TitheTypography.bodyMedium)
            .foregroundStyle(TitheDark.ink75)
            .titheLineBox(.homeStatusBody)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// One goal's 6pt track (red: the shield's schedule, which the red rule allows), drawn right
    /// under the goal it measures.
    private struct Track: View {
        let fraction: Double

        var body: some View {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(TitheDark.ink.opacity(TitheOpacity.light))
                    Capsule().fill(TitheDark.red)
                        .frame(width: geo.size.width * min(1, max(0, fraction)))
                }
            }
            .frame(height: Metrics.trackHeight)
            .accessibilityHidden(true)
        }
    }

    enum Copy {
        /// P-136 (FINAL, addendum 47).
        static let stepsToGo = "steps to go"
        /// P-136's own words after the unit, for the derived form ("min to go").
        static let toGoSuffix = "to go"
        /// P-137 (FINAL): "Apps stay shielded until %@ steps, or until %@."
        static let untilFormat = "Apps stay shielded until %@ steps, or until %@."
        /// P-138 (FINAL).
        static let carryForwardInstead = "Carry it forward instead"
        /// P-176 (FINAL, her handoff, addendum 57): E7 restored, before the first Health read.
        static let readingSteps = "Reading your steps."
        /// P-184, FINAL by addendum 65: the reading line when the goal is not steps alone.
        static let readingMovement = "Reading your movement."
        /// Her no-goal headline and line: the FINAL unreadable sub (Clarity's L3, the one H9 and
        /// U2F I4 reuse), split one sentence per line as her frame draws it. One source, not retyped.
        static var unreadableHeadline: String { RedesignSessionLoopMapping.sentences(of: RedesignClarityScreen.Copy.unreadableSub)[0] }
        /// Everything after the first sentence, so a one-sentence source cannot trap on `[1]` (fix round 3).
        static var unreadableLine: String {
            RedesignSessionLoopMapping.sentences(of: RedesignClarityScreen.Copy.unreadableSub).dropFirst().joined(separator: " ")
        }
        /// P-163 (FINAL, addendum 51), E9's Health title.
        static var healthUnreadable: String { ShieldRestoreFailedSheet.Copy.healthUnverifiedTitle }
        /// FINAL, addendum 65 (R-H4): P-182, the time-only form of P-137.
        static let untilTimeFormat = "Apps stay shielded until %@."
        /// P-181 (her words, addendum 56). Drawn only once her phone shows Health on Tithe's own
        /// page in Settings (R-H3); until then the FINAL "Open Settings".
        static let openHealthSettings = "Open Health settings"
        static let tithePageListsHealth = false
        static var settingsAction: String { tithePageListsHealth ? openHealthSettings : ShieldScreen.Copy.openSettings }
    }

    enum Metrics {
        static let photo = "sessionPhoto-e7"
        /// `height:400px`, the column `margin-top:-56px`, `gap:22px`, the track `height:6px`.
        static let photoHeight: CGFloat = 400
        /// Fix round 3: the photograph gives way on a short phone, so the lowest frame (the 60 s timeout:
        /// headline, two lines, P-137, the carry link and "Open Settings") stays above the fold:
        /// 400 on the iPhone 17 (874), `667 - belowPhoto` on the SE, never under 220.
        static let photoMinimumHeight: CGFloat = 220
        static let belowPhoto: CGFloat = 350
        static func photoHeight(forScreenHeight height: CGFloat) -> CGFloat {
            min(photoHeight, max(photoMinimumHeight, height - belowPhoto))
        }
        static let overlap: CGFloat = 56
        static let gap: CGFloat = 22
        static let trackHeight: CGFloat = 6
        /// Her 8 between the no-goal frame's body lines (addendum 56).
        static let lineGap: CGFloat = 8
        /// The scrim's top stop, `rgba(34,22,12,0.6)`.
        static let scrimTop: Double = 0.6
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
///
/// Step 3 picture fixes, T2 (2026-09-30, addendum 48): the same card carries E9's Health form
/// (P-163, P-164, FINAL by addendum 51) when a Fitness early exit cleared out because Apple Health could not
/// be read (`RedesignTerminalFlow.fitnessExitTerminal`); the title and the line are passed in.
struct ShieldRestoreFailedSheet: View {
    /// True inside a cover: the card sits centred on the ground.
    var onGround: Bool = false
    /// T2 (addendum 48): the Health form passes its own words; the default is the shield form.
    /// (The plan's `body:` would collide with `View.body`, so the second line is `message`.)
    var title: String = Copy.title
    var message: String = Copy.body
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
            Text(title)
                .font(TitheTypography.homeTitleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeTitleHeadline)
                .foregroundStyle(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(message)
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
        /// P-163 (FINAL, addendum 51; drafted under addendum 48): E9's Health form, the title, when
        /// the early exit cleared out because Apple Health could not be read.
        static let healthUnverifiedTitle = "Apple Health couldn't be read."
        /// P-164 (FINAL, addendum 51; drafted under addendum 48): E9's Health form, the body.
        static let healthUnverifiedBody = "Tithe could not confirm your movement, so your apps are open again. Nothing is carried."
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

// MARK: - ConsequenceConfirmScreen (E4, after an early exit)

/// Step 3, Task 10: E4 as the board draws it (`Session Loop Workbench.dc.html`, E4 Future and E4
/// Philanthropy; her rulings Q13, Q25 and addendum 45). A cover: no back chevron, no photo, no
/// eyebrow. The left-aligned column at 130 (`gap:22px`): the amount (Bold 80) over "to %@" (the
/// resolver's destination), then one line (Roman 19 / 1.35 at 75%).
///
/// `.claim` (Future) is a claim surface: P-128, the glass "I've made the transfer" and the
/// quiet-tone P-129 "Later". Offline (U7) the line is P-153 and the claim is not drawn; "Later"
/// stays. A failed check draws P-98 above the pills and the screen stays. `.given`
/// (Philanthropy): the amount receding to 85%, the label at 70%, P-162 "Given, on your word." and
/// the quiet-tone "Done". "Transfer pending" and "Tithe is watching for it." are retired here.
struct ConsequenceConfirmScreen: View {
    enum Variant: Equatable { case claim, given }

    let amountLabel: String
    let destinationLabel: String
    var variant: Variant = .claim
    var isOnline: Bool = true
    /// P-98 after a failed check (the flow passes it; nil draws nothing).
    var notice: String? = nil
    /// The claim is in flight: the pill dims (its own disabled look) and speaks the shipped
    /// "Checking for your transfer".
    var working: Bool = false
    var claimAction: () -> Void = {}
    var laterAction: () -> Void = {}

    var body: some View {
        TitheExitGateFrame(contentTop: Metrics.top, gap: Metrics.gap) {
            TitheExitGateFigure(value: amountLabel, label: destinationLabel,
                                valueInk: variant == .given ? TitheDark.ink85 : TitheDark.ink,
                                labelInk: variant == .given ? TitheDark.ink70 : TitheDark.ink75)
            Text(Copy.line(variant: variant, isOnline: isOnline))
                .font(TitheTypography.subLarge)
                .foregroundStyle(TitheDark.ink75)
                // The board's 19 / 1.35 line, full column width: the 19pt box at 1.32.
                .titheLineBox(.labelLarge)
                .fixedSize(horizontal: false, vertical: true)
        } actions: {
            if let notice {
                // R1 (T4, 2026-09-30): P-98 at 16.
                Text(notice)
                    .font(TitheTypography.bodySmall)
                    .foregroundStyle(TitheDark.ink75)
                    .titheLineBox(.bodySmall)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            switch variant {
            case .claim:
                if Self.drawsClaim(isOnline: isOnline) {
                    TithePillButton(Copy.claimCTA, style: .glass, enabled: !working, action: claimAction)
                        .accessibilityLabel(working ? Copy.workingLabel : Copy.claimCTA)
                }
                TithePillButton(Copy.later, style: .quietTone, action: laterAction)
            case .given:
                TithePillButton(Copy.done, style: .quietTone, action: laterAction)
            }
        }
    }

    /// U7 (her ruling 2): the claim is hidden while offline; nothing is queued.
    static func drawsClaim(isOnline: Bool) -> Bool { isOnline }

    enum Copy {
        /// P-128 (FINAL, addendum 47).
        static let claimLine = "Yours to move. Tithe checks once you say it's done, until seven days from now."
        /// P-153 (FINAL, "Your Tithe" form, addendum 45): U7, offline.
        static let offlineLine = "Your Tithe is set. Tithe checks for your transfer when you're back online."
        /// P-162 (FINAL, her item 4).
        static let givenLine = "Given, on your word."
        /// FINAL (B4's pill).
        static let claimCTA = "I've made the transfer"
        /// P-129 (FINAL).
        static let later = "Later"
        static let done = "Done"
        /// The shipped `FulfillSheet`'s own VoiceOver string for the same wait.
        static let workingLabel = "Checking for your transfer"

        static func line(variant: Variant, isOnline: Bool) -> String {
            switch variant {
            case .claim: return isOnline ? claimLine : offlineLine
            case .given: return givenLine
            }
        }
    }

    enum Metrics {
        /// `padding:130px 28px 28px;gap:22px`.
        static let top: CGFloat = 130
        static let gap: CGFloat = 22
    }
}

// MARK: - GiftIncompleteScreen (E5)

/// Step 3, Task 11: E5 as the board draws it (`Session Loop Workbench.dc.html`, E5), replacing the
/// shipped lowercase confirmation for a gift that did not complete: the amount over "to %@",
/// P-130 "The gift didn't complete." (Medium 28 / 1.15), P-131 (Roman 19 at 75%), the glass
/// "Give now" and the quiet-tone P-129 "Later" (the Home card holds it open).
struct GiftIncompleteScreen: View {
    let amountLabel: String
    let destinationLabel: String
    var working: Bool = false
    var giveAction: () -> Void = {}
    var laterAction: () -> Void = {}

    var body: some View {
        TitheExitGateFrame(contentTop: ConsequenceConfirmScreen.Metrics.top, gap: ConsequenceConfirmScreen.Metrics.gap) {
            TitheExitGateFigure(value: amountLabel, label: destinationLabel)
            Text(Copy.headline)
                .font(TitheTypography.headlineMedium)
                .tracking(TitheTypography.RedesignTracking.homeStatusHeadline)
                .foregroundStyle(TitheDark.ink)
                .titheLineBox(.homeStatusHeadline)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(Copy.line)
                .font(TitheTypography.subLarge)
                .foregroundStyle(TitheDark.ink75)
                // The board's 19 / 1.35 line, full column width: the 19pt box at 1.32.
                .titheLineBox(.labelLarge)
                .fixedSize(horizontal: false, vertical: true)
        } actions: {
            TithePillButton(Copy.giveCTA, style: .glass, enabled: !working, action: giveAction)
            TithePillButton(ConsequenceConfirmScreen.Copy.later, style: .quietTone, action: laterAction)
        }
    }

    enum Copy {
        /// P-130 (FINAL).
        static let headline = "The gift didn't complete."
        /// P-131 (FINAL).
        static let line = "It stays open in your record. Give when you're ready."
        /// FINAL (the B4 gift arm's "Give now").
        static let giveCTA = "Give now"
    }
}

// `#Preview` is NOT implicitly DEBUG-only — it expands in Release too, so a preview
// that names the `#if DEBUG` `ScreenFixtures` breaks the Release build exactly the way
// a property default did. The previews stay fixture-driven; the fence is what keeps
// them out of Release (integration plan Part 1, Task 1).
#if DEBUG
#Preview("conseqActive") {
    ConsequenceCarriedScreen(state: .open, rows: ScreenFixtures.carriedRows)
}
#Preview("conseqExpired") {
    ConsequenceCarriedScreen(state: .expired, rows: ScreenFixtures.carriedRows)
}
#Preview("conseqCompleted") { ConsequenceCompletedScreen(target: ScreenFixtures.fitnessStepTargetLabel) }
#Preview("shieldRestoreFailed") { ShieldRestoreFailedSheet(onGround: true) }
#Preview("conseqConfirm") {
    ConsequenceConfirmScreen(amountLabel: ScreenFixtures.futureAmountLabel, destinationLabel: ScreenFixtures.conseqConfirmDestinationLabel)
}
#endif
