import SwiftUI

// MARK: - RedesignHabitsScreen (Phase 9a — nine of the twenty-two nodes)
//
// Ground truth `Tithe Habits.dc.html`, one component whose `screen` prop
// switches surfaces; `Tithe Prototype.dc.html:799-806` is the node -> prop map
// this enum transcribes:
//
//   habQuizValues / habQuizUnanswered -> 'quiz values'  (the latter with
//                                        `selection: 'none'`, `:806`)
//   habQuizWeighs -> 'quiz weighs' · habQuizPace -> 'quiz pace'
//   habProposal   -> 'proposal'
//   habView / habNone / habAll -> 'habits'  (`marked` some / none / all,
//                                            `:802`)
//   habAdd    -> 'add library' · habCustom -> 'custom'
//
// The section's three laws (`screens/09-worthy-habits.md`) are structural here,
// not decorative:
//
//   1. ATTESTED, NEVER VERIFIED. The only sentence under the habit list is
//      "Marked on your word. Never verified." and no count on these screens
//      feeds a reclaimed-time or redirect figure.
//   2. NO STREAKS, BADGES, CELEBRATION OR NAGGING. `habNone` ("0 of 5") and
//      `habView` ("2 of 5") are the SAME screen with a different count and
//      different circles — no colour changes, no prompt appears, and a marked
//      row RECEDES (`:148`, ink 0.62) rather than lighting up. There is no red
//      anywhere in this file.
//   3. BINDING CHANGES ONLY WHEN THE SHIELD LIFTS — nothing in this half
//      offers to change an amount, a path, an app list, or a schedule.
//
// BOUNDARY: router-only visual. Every value is a `HabitsFixture` constant read
// off the markup's own tables; nothing reads `HabitsService`, the
// recommendation engine, or a persisted habit. Taps are local closures with
// fixture defaults.
struct RedesignHabitsScreen: View {

    /// `:436-449`'s own screen discriminators, plus the two props that make a
    /// node a distinct picture (`marked`, `selection`).
    enum Screen: Equatable {
        case quizValues(selection: Selection)
        case quizWeighs
        case quizPace
        case proposal
        case habits(marked: Marked)
        case addLibrary
        case custom
        // --- Phase 9b (`:442-448`) ---
        /// `habBind` — `screen === 'bind'` (`:442`).
        case bind
        /// `habHold` / `habHoldClear` — `screen === 'hold'` (`:443`) with
        /// `marked` `none` / `all` (`Tithe Prototype.dc.html:802`). One case,
        /// because the two nodes differ ONLY in the done map: the count, the
        /// line and whether the CTA is live are all derived from it.
        case hold(marked: Marked)
        /// `habLifted` — `screen === 'lifted'` (`:444`).
        case lifted
        /// `habEmpty` — `screen === 'empty'` (`:447`).
        case empty
        /// `habUnreadable` — `screen === 'unreadable'` (`:448`). A SEPARATE
        /// case from `.empty` and a separate screen, never a shared "no
        /// content" state: `WORTHY_HABITS.md §7` is explicit that the two
        /// "must never collapse into one another".
        case unreadable
        /// R-10 (FD-57, copy P-16) — the cue chooser. NOT one of the
        /// twenty-two: FD-57 was approved on 2026-09-15, after the drop, so
        /// there is no node and no reference PNG for it. It is drawn from
        /// this file's own primitives and carries P-16's strings and nothing
        /// else; no fixture route reaches it, so no capture can move.
        case cue
    }

    /// `:429` — `THEME[p.mode === 'paper' ? 'paper' : 'espresso']`. A PROP on
    /// the component, not a screen: `habViewLight` is `screen: 'habits'` with
    /// `mode: 'paper'` (`Tithe Prototype.dc.html:800-801`), which is why it is
    /// a state of `habView` rather than a fork of it.
    enum Mode: Equatable {
        case espresso, paper
        var theme: HabitsTheme { self == .paper ? .paper : .espresso }
    }

    /// `:457` — `selection === 'none'` forces every chip off, which is the only
    /// difference between `habQuizValues` and `habQuizUnanswered`.
    enum Selection { case some, none }

    /// `:451-454` — `marked` picks the done map: `some` is the component's own
    /// initial `{walk, write}`, `none` is empty, `all` is every habit.
    enum Marked { case some, none, all }

    let screen: Screen

    /// `:429` / `Tithe Prototype.dc.html:801`.
    var mode: Mode = .espresso
    /// `:455` / `:464` — `bound && screen === 'habits'`. The prop is the
    /// component's, not the screen's, which is why `habViewBound` is
    /// `screen: 'habits'` with `bound: true` and not its own case.
    var bound: Bool = false

    /// U-8 (2026-09-20 UX heuristic audit, evaluator A finding 2, controller-verified): whether
    /// the binding SCHEMA is live at all (`HabitsService.isBindingAvailable`, mirrors the
    /// fetch-guard `isBindingSchemaLive`). Defaulted `true` so every existing call site — every
    /// fixture/reference node in `DebugScreenRouter`, and every pin below — renders byte-
    /// identically; only `RedesignHabitsFlow`'s live route passes the real (currently `false`)
    /// value. Distinct from `bound`, which is the member's OWN preference: the entry point this
    /// gates is reachable only when the feature could ever be turned on.
    var isBindingAvailable: Bool = true

    /// Plan 8 Task 0 (ruling H1). nil → the screen's own fixture for this node,
    /// byte-identical. The screen never reaches for `HabitsFixture` to draw a
    /// list again: every arm reads `resolved`, and the fixture is what
    /// `RedesignHabitsContent.fixture(for:)` hands back when nothing else does.
    var content: RedesignHabitsContent? = nil

    var backAction: () -> Void = {}
    var primaryAction: () -> Void = {}
    var addAction: () -> Void = {}
    var retakeAction: () -> Void = {}
    var bindAction: () -> Void = {}
    var customAction: () -> Void = {}
    /// `:466` — `goEndNow`, which `Tithe Prototype.dc.html:805` routes to
    /// `exitConfirm`: the ORDINARY early-exit chain, never a new penalty.
    var endNowAction: () -> Void = {}

    // The argument-carrying closures Task 1's pushed flow supplies. Every one
    // is a no-op by default, so the router's fixture route is inert exactly as
    // it was.
    /// A quiz chip, by index. Which quiz is the screen's own business (`screen`
    /// says), so one closure serves both steps.
    var toggleChip: (Int) -> Void = { _ in }
    var selectPace: (Int) -> Void = { _ in }
    var swap: (Int) -> Void = { _ in }
    /// A habit row, by row id.
    var markHabit: (String) -> Void = { _ in }
    /// A library row, by row label — the library's rows are labels, not ids
    /// (`HabitsFixture.library`), and `addedLibraryLabels` is keyed the same way.
    var toggleLibrary: (String) -> Void = { _ in }
    var customTextChanged: (String) -> Void = { _ in }
    var selectCustomCategory: (Int) -> Void = { _ in }

    // R-10 (FD-57) — the four routes to a cue, and the cue screen's own two. Every one is a
    // no-op by default, and the two DRAWN affordances are gated on `content.offersCue`, so
    // the fixture route is inert and unchanged.
    /// A habit's cue, by row id — the habits view's long press.
    var cueHabit: (String) -> Void = { _ in }
    /// A proposal's cue, by index — the "When?" beside Swap.
    var cueProposal: (Int) -> Void = { _ in }
    /// The custom habit's cue, before it exists — the "When?" above `habCustom`'s CTA.
    var cueCustom: () -> Void = {}
    var selectCue: (Int) -> Void = { _ in }
    var cueOwnWordsChanged: (String) -> Void = { _ in }
    /// R-9 (FD-63) — the rest day, drawn only when `content.showsRestDayControl`.
    var toggleRestDay: () -> Void = {}

    // MARK: - Fix plan A Task 4b, Step 0 · the editing buffers
    //
    // The two free-text fields are bound to a LOCAL mirror rather than straight to the
    // content, and the mirror is what the cap is applied to. Why the cap could not stay where
    // it was: SwiftUI pushes a value into a `TextField`'s editing buffer only when the BOUND
    // value CHANGES, and past the cap a capped bound value is CONSTANT — so the sixty-first
    // character was drawn for ever while the save discarded it (measured at
    // `fix-wave-logs/habcustom-fixed.png`: 71 rendered, 60 stored). Truncating the buffer
    // itself is the only place the field can be told, and the buffer is here.
    //
    // Both start empty, which is what every fixture carries, and both are seeded from the
    // resolved content on appear — so a cue chooser opened on a cue already on file opens
    // with that cue in the field, and the fixture route draws exactly the empty field it drew
    // before.
    @State private var customFieldText = ""
    @State private var cueFieldText = ""

    private var theme: HabitsTheme { mode.theme }

    /// Ruling H1 — the one place the fixture default is spent.
    private var resolved: RedesignHabitsContent {
        content ?? RedesignHabitsContent.fixture(for: screen)
    }

    var body: some View {
        ZStack {
            TitheHabitsShell(theme: theme, quizProgress: quizProgress,
                             scrolls: Self.scrolls(for: screen, isLive: isLive), backAction: backAction) {
                switch screen {
                case .quizValues:
                    // The selection is baked into the content by
                    // `RedesignHabitsContent.fixture(for:)`, so the arm reads
                    // the content rather than the enum — which is what makes a
                    // LIVE selection reach the same chips and the same gate.
                    quiz(
                        step: Copy.stepOne, headline: Copy.valuesHeadline, sub: Copy.valuesSub,
                        chips: resolved.categories,
                        selected: resolved.selectedCategories,
                        gated: valuesGated,
                        footnote: valuesGated ? Copy.gatedFootnote : nil
                    )
                case .quizWeighs:
                    quiz(
                        step: Copy.stepTwo, headline: Copy.weighsHeadline, sub: Copy.weighsSub,
                        chips: resolved.weighs,
                        selected: resolved.selectedWeighs,
                        gated: false,
                        footnote: nil
                    )
                case .quizPace:
                    pace
                case .proposal:
                    proposal
                case .habits:
                    habitsColumn
                case .bind:
                    bindColumn
                case .hold(let marked):
                    holdColumn(marked: marked)
                case .lifted:
                    liftedColumn
                case .empty:
                    emptyColumn
                case .unreadable:
                    unreadableColumn
                case .addLibrary:
                    // `:449` — `showHabits = screen === 'habits' || isAdd`, so
                    // the habits column stays mounted UNDER the sheet.
                    habitsColumn
                case .custom:
                    custom
                case .cue:
                    cueColumn
                }
            }

            if screen == .addLibrary {
                // `:304` — `position:absolute;inset:0`, over the chrome too.
                theme.scrimBase.opacity(theme.scrimAlpha)
                    .ignoresSafeArea()
                library
            }
        }
    }

    /// `:503` — `quizPct: isValues ? '33%' : isWeighs ? '66%' : '100%'`, and
    /// the rail is drawn only when `isQuiz` (`:44`).
    ///
    /// Static and pure, like `isGated` / `footnote` below, so the router's
    /// per-node fixture is pinnable without rendering (`OtherTabsPinTests`'
    /// `showsRules` / `weekEvents` precedent).
    static func quizProgress(for screen: Screen) -> CGFloat? {
        switch screen {
        case .quizValues: return 0.33
        case .quizWeighs: return 0.66
        case .quizPace: return 1.00
        default: return nil
        }
    }

    /// `:499-501` — the CTA is INERT when the values quiz has nothing chosen
    /// (`:457`) and when the custom field is empty (`:494-497`, and `:486`
    /// starts it empty). Nowhere else.
    /// **Task 2 fix round 1 (C1).** The four arms whose LIVE content can exceed the frame, and
    /// only those. Static and pure, like `isGated` and `footnote` beside it, so the rule is
    /// pinnable without rendering.
    ///
    ///   · `.habits` — five rows plus P-18's tenure hero already clipped the rest-day control;
    ///     six put "Retake the values quiz" off the screen, seven took the CTA with it.
    ///   · `.addLibrary` — the same column, mounted UNDER the sheet (`:449`), so it must resolve
    ///     the same way in both arms or the backdrop shifts.
    ///   · `.proposal` — the Ambitious pace proposes SIX rows, and FD-57's "When?" wraps two of
    ///     them to a second line.
    ///   · `.custom` — FD-57's cue row is one more block on a column that was already full.
    ///   · `.cue` — ADDED 2026-09-15 (fix plan A Task 4b). It was filed below as a fixed
    ///     column, and that was wrong in exactly one state: choosing "In my own words" mounts
    ///     a 22pt field and its rail UNDER five option rows, and a field the keyboard is up
    ///     for is a field that must be reachable. Live-gated like the two above it, and no
    ///     fixture route reaches `.cue` at all (it is not one of the twenty-two), so no
    ///     capture can move either way.
    ///
    /// The quiz steps, `.bind`, `.hold`, `.lifted`, `.empty` and `.unreadable` all carry a
    /// fixed number of blocks that cannot grow with a member's practice, so they keep the
    /// fixed column exactly as it was.
    /// Measured, twice, and the reason the two groups are not treated alike:
    ///
    ///   · `.habits` / `.addLibrary` — the FIXTURE column already overflows its region and
    ///     relies on the spacer shrink to fit (this is the column the reference was captured
    ///     from). Taking it out of the scroll host changes how it is proposed and moves all six
    ///     of those captures by ~5%, so the host is unconditional here — and with it they are
    ///     byte-identical (`cmp-fix1c.log`).
    ///   · `.proposal` / `.custom` — the fixture column FITS (five proposals, no cue row), so
    ///     only live content can overflow it. Unconditional scrolling left `habProposal` 343 px
    ///     (0.011%) off its reference in pure glyph antialiasing, so these two take the host
    ///     only when a container supplies the content.
    static func scrolls(for screen: Screen, isLive: Bool) -> Bool {
        switch screen {
        case .habits, .addLibrary: return true
        case .proposal, .custom, .cue: return isLive
        default: return false
        }
    }

    static func isGated(_ screen: Screen) -> Bool {
        switch screen {
        case .quizValues(let selection): return selection == .none
        case .custom: return true
        default: return false
        }
    }

    /// `:511-512` — a footnote appears under the CTA on exactly two screens:
    /// the blocked quiz says how to unblock it, and the proposal says the
    /// choice is reversible. Neither scolds, and the blocked one is the ONLY
    /// thing that state adds.
    static func footnote(for screen: Screen) -> String? {
        switch screen {
        case .quizValues(let selection): return selection == .none ? Copy.gatedFootnote : nil
        case .proposal: return Copy.proposalFootnote
        default: return nil
        }
    }

    private var quizProgress: CGFloat? { Self.quizProgress(for: screen) }

    /// `Self.isGated(_:)` states the rule off the NODE, which is what the pins
    /// assert; this states the same rule off the CONTENT, which is what the
    /// screen draws. On every fixture the two agree by construction — the
    /// fixture for `quizValues(.none)` carries no selection — and on live
    /// content only this one can be right.
    private var valuesGated: Bool {
        RedesignHabitsMapping.valuesGated(selected: resolved.selectedCategories)
    }

    /// **Task 2 fix round 1.** Whether a CONTAINER supplied this screen's content — i.e. whether
    /// a real practice is being drawn rather than the node's own fixture. The plan's own lever,
    /// the one Task 1 used for every drawn addition: a fixture route that reaches no scroll
    /// container is a fixture route whose twenty-two captures cannot move.
    ///
    /// Measured, and the reason this gate exists rather than scrolling unconditionally: with
    /// the scroll containers always on, twenty of the twenty-two nodes came back byte-identical
    /// and two did not — `habProposal` by 343 px (0.011%) and `habAdd` by 620 px (0.020%),
    /// spread as single-pixel glyph-edge differences across the rows with NO layout shift.
    /// Text rasterises marginally differently inside a scroll container. That is a real
    /// difference against a founder-approved reference, and the fixture route has nothing to
    /// scroll anyway: the overflow this fixes only exists once a member's own practice is on
    /// screen.
    private var isLive: Bool { content != nil }

    /// **FD-81 (R-4b-3, R-4b-6).** Whether the habits view's head block draws FIXED rungs
    /// instead of the flex ones. True on exactly the arm the hero is drawn on — a practice with
    /// at least one day behind it — because that is the arm whose rhythm the founder was
    /// looking at, and `tenureLabel` is empty on every fixture and on day zero, so both leave
    /// the column exactly as it was.
    private var usesFixedHeadRoom: Bool { !resolved.tenureLabel.isEmpty }

    // MARK: - The quiz (`:52-100`)

    private func quiz(step: String, headline: String, sub: String,
                      chips: [String], selected: Set<Int>, gated: Bool,
                      footnote: String?) -> some View {
        HabitsFlexColumn {
            HabitsEyebrowRow(eyebrow: Copy.quizEyebrow, trailing: step)
            HabitsFlexSpacer(HabitsMetrics.quizEyebrowGap)
            HabitsHeadline(text: headline)
            HabitsFlexSpacer(HabitsMetrics.headGap)
            HabitsSub(text: sub, measure: HabitsMetrics.subMeasure30)
            HabitsFlexSpacer(HabitsMetrics.quizBlockGap)
            HabitsFlowLayout(spacing: HabitsMetrics.chipGap) {
                ForEach(Array(chips.enumerated()), id: \.offset) { index, label in
                    HabitsChip(label: label, selected: selected.contains(index),
                               action: { toggleChip(index) })
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Color.clear.habitsFlexRole(.auto)
            HabitsCTABlock(
                label: Copy.continueCta,
                gated: gated,
                // `:511-512` — the footnote is present when the CTA is
                // blocked, and it is the ONLY thing that appears; no colour
                // change, no error styling, nothing scolds.
                footnote: footnote,
                action: primaryAction
            )
        }
    }

    // MARK: - Pace (`:84-100`)

    private var pace: some View {
        HabitsFlexColumn {
            HabitsEyebrowRow(eyebrow: Copy.quizEyebrow, trailing: Copy.stepThree)
            HabitsFlexSpacer(HabitsMetrics.quizEyebrowGap)
            HabitsHeadline(text: Copy.paceHeadline)
            // COPY TEST, 2026-09-16 (FD-85's test, `habits.md` row `paceSub`). The sub was
            // "How much practice you want to hold." — a definition of "pace" standing above
            // three rows that define it in the member's own terms ("Gentle / A few small
            // things. / 4 habits", …, `HabitsContentBlocks.swift:55-57`). Cut. The
            // headline-to-sub rung (`HabitsMetrics.headGap`) went with it rather than
            // stacking on the block rung below: two rungs with nothing between them are one
            // rung (the plan's Gap Audit item 1).
            HabitsFlexSpacer(HabitsMetrics.quizBlockGap)
            VStack(spacing: HabitsMetrics.paceGap) {
                ForEach(Array(resolved.paces.enumerated()), id: \.offset) { index, row in
                    let selected = index == resolved.selectedPace
                    Button(action: { selectPace(index) }) {
                        paceRow(row, selected: selected)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            Color.clear.habitsFlexRole(.auto)
            HabitsCTABlock(label: Copy.continueCta, action: primaryAction)
        }
    }

    /// `:91-97`. Selected: accent fill, `#1E1515` name, `rgba(30,21,21,0.72)`
    /// sub AND count (`:522` gives both the same `subFg`).
    private func paceRow(_ row: RedesignPaceContent, selected: Bool) -> some View {
        HStack(spacing: HabitsMetrics.paceRowGap) {
            VStack(alignment: .leading, spacing: HabitsMetrics.paceTextGap) {
                Text(row.name)
                    .font(HabitsMetrics.boldTitle17)
                    .tracking(HabitsMetrics.boldTitle17Tracking)
                    .foregroundStyle(selected ? theme.inkOnAccent : theme.ink)
                    .titheLineBox(.bodyMedium)
                Text(row.sub)
                    .font(HabitsMetrics.mediumBody15)
                    .foregroundStyle(selected ? Metrics.inkOnAccentSub : theme.inkFaintest)
                    .titheLineBox(.bodyMedium15)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(row.count)
                .font(TitheTypography.subtitleSmall)
                .monospacedDigit()
                .foregroundStyle(selected ? Metrics.inkOnAccentSub : theme.inkFaintest)
                .titheLineBox(.subtitleSmall)
        }
        .padding(.vertical, HabitsMetrics.pacePadV)
        .padding(.horizontal, HabitsMetrics.pacePadH)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: HabitsMetrics.paceRadius)
                .fill(selected ? theme.accent : theme.cellBg)
        )
    }

    // MARK: - Proposal (`:102-120`)

    private var proposal: some View {
        HabitsFlexColumn {
            HabitsEyebrowRow(eyebrow: Copy.proposalEyebrow)
            HabitsFlexSpacer(HabitsMetrics.eyebrowGap)
            HabitsHeadline(text: resolved.proposalHeadline)
            // COPY TEST, 2026-09-16 (`habits.md` row `proposalSub`). The sub was "Keep what
            // fits. Swap what doesn't." — a caption of the two controls already on the
            // screen: every row carries "Swap" (`proposalRow`) and the CTA reads "Keep
            // these" (`Copy.proposalCta`). Cut. `Copy.proposalFootnote` ("Yours to change
            // any time.") carries the one thing the controls do not say and stays. The
            // headline-to-sub rung went with the sub (Gap Audit item 1).
            HabitsFlexSpacer(HabitsMetrics.proposalBlockGap)
            VStack(spacing: HabitsMetrics.cellGap) {
                ForEach(Array(resolved.proposals.enumerated()), id: \.offset) { index, row in
                    proposalRow(row, index: index)
                }
            }
            Color.clear.habitsFlexRole(.auto)
            HabitsCTABlock(label: Copy.proposalCta, footnote: Self.footnote(for: .proposal),
                           action: primaryAction)
        }
    }

    /// `:111-117`. The category is a Futura 11 / 0.22em micro label at
    /// `inkQuiet` (`:113`).
    ///
    /// DIVERGENCE (reported, markup followed): `WORTHY_HABITS.md` §4's type
    /// scale calls this a "Sub-eyebrow (category…)" at Futura **10.5 / 0.16em**
    /// and §5.05 repeats "category sub-eyebrow". `:113` draws the same 11 /
    /// 0.22em rung as every other eyebrow in the file.
    private func proposalRow(_ row: RedesignProposalContent, index: Int) -> some View {
        HStack(spacing: HabitsMetrics.cellRowGap) {
            VStack(alignment: .leading, spacing: HabitsMetrics.proposalTextGap) {
                TitheMicroLabel(row.category, tone: .surfaceQuiet, ink: theme.ink)
                Text(row.label)
                    .font(HabitsMetrics.mediumBody16)
                    .foregroundStyle(theme.ink)
                    .titheLineBox(.bodySmall)
                    .fixedSize(horizontal: false, vertical: true)
                // Fix plan A Task 4b, Step 1(c). A cue the member has already chosen for this
                // proposal is DRAWN on the row, in `HabitsHabitRow`'s own cue treatment
                // (`HabitsMetrics.romanCue135`, `theme.inkQuiet`) — so the habit reads the
                // same here as it will on the habits view once "Keep these" puts it on file.
                // Until then the cue lives only in the flow's `proposalCues`, and a member who
                // set one had no way to see they had. Empty draws nothing (Do-NOT #8), and
                // every proposal the fixture route carries is empty.
                if !row.cue.isEmpty {
                    Text(row.cue)
                        .font(HabitsMetrics.romanCue135)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(theme.inkQuiet)
                        .titheLineBox(.caption13)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // R-10 (P-16): the cue's own affordance, in the same quiet treatment as Swap and
            // beside it. Drawn ONLY on live content (`offersCue`), so `habProposal` is
            // byte-identical.
            if resolved.offersCue {
                Button(action: { cueProposal(index) }) {
                    Text(Copy.cuePrompt)
                        .font(HabitsMetrics.mediumCaption14)
                        .foregroundStyle(theme.inkFaintest)
                        .titheLineBox(.subtitleSmall)
                        .padding(.vertical, HabitsMetrics.swapPadV)
                }
                .buttonStyle(.plain)
            }
            Button(action: { swap(index) }) {
                Text(Copy.swap)
                    .font(HabitsMetrics.mediumCaption14)
                    .foregroundStyle(theme.inkFaintest)
                    .titheLineBox(.subtitleSmall)
                    .padding(.vertical, HabitsMetrics.swapPadV)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, HabitsMetrics.proposalRowPadV)
        .padding(.horizontal, HabitsMetrics.proposalRowPadH)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: HabitsMetrics.cellRadius)
                .fill(theme.cellBg)
        )
    }

    // MARK: - The habits view (`:122-169`)

    private var habitsColumn: some View {
        let rows = resolved.habits
        return HabitsFlexColumn {
            HabitsHeadline(text: Copy.habitsTitle,
                           box: .homeTitleHeadline,
                           font: TitheTypography.homeTitleHeadline,
                           tracking: TitheTypography.RedesignTracking.homeTitleHeadline)
            // FD-81 (R-4b-3, R-4b-6). The head block's two gaps are the SAME gap in two
            // regimes, never both at once: on the live hero arm each flex rung goes to zero
            // and a fixed rung the overflow cannot take stands in its place; on every other
            // route (the fixture's twenty-two included) the flex rungs are exactly what they
            // were. Replacement, not addition — a fixed 26 stacked on a flex 26 read 52 pt on a
            // SHORT live column that never overflows, which is R-4b-6's finding.
            // COPY TEST, 2026-09-16 — **FD-85 (a)**. `:125`'s sub ("Small, repeatable
            // actions that compound.") was CUT: a definition, read by a member who has just
            // chosen five. It stood between FD-81's two head-block rungs, so cutting it left
            // them adjacent with nothing to separate, which is the plan's Gap Audit item 1.
            // MEASURED, not assumed (`scratchpad/lane-tools/inkbands.mjs`, live seeded
            // `habView`, content column x 32-370):
            //
            //   BASE (`104df91`)          headline -> 23.00 -> sub -> 34.33 -> hero
            //   cut, both rungs left      headline -> 36.33 -------------> hero
            //   cut, rungs collapsed      headline -> 36.33 -------------> hero  (live arm
            //                             unchanged: both flex rungs are 0 under
            //                             `usesFixedHeadRoom`, and the room is
            //                             `heroBreathAbove`, drawn inside `countRow`)
            //   fixture arm, both left    headline -> 28.33 -> count
            //   fixture arm, collapsed    headline -> 22.67 -> count
            //
            // So ONE rung survives, and it is the head-to-count rung (`habitsCountGap`, 26)
            // — the same number `Metrics.heroBreathAbove` draws on the live arm, so both
            // arms now read one rung of the same size. `Metrics.habitsHeadGap` and
            // `Metrics.headlineBreath` were the headline-to-SUB rung in its two regimes;
            // both are deleted with the sub rather than left for a later reader to reach for
            // (R-4b-8's rule, the same one that retired `tenureHeroGap`).
            HabitsFlexSpacer(usesFixedHeadRoom ? 0 : Metrics.habitsCountGap)
            countRow(rows: rows)
            // `:131-140` — the bound status cell sits BETWEEN the count and
            // the list, where the invitation sits below it. The two are
            // mutually exclusive (`:464-465`: `isBound` and `notBound` are
            // both `&& screen === 'habits'`), so a bound view never offers
            // the invitation and an unbound one never claims the terms.
            if Self.showsStatusCell(bound: bound) {
                HabitsFlexSpacer(Metrics.countToStatusGap)
                statusCell
            }
            HabitsFlexSpacer(Metrics.countToListGap)
            VStack(spacing: HabitsMetrics.cellGap) {
                ForEach(rows) { row in
                    HabitsHabitRow(label: row.label, cue: row.cue, days: row.tenure,
                                   marked: row.marked,
                                   // A row with no tenure behind it draws no
                                   // tenure column (P-15, Do-NOT #8) — never a
                                   // "0 days" placeholder.
                                   showsTenure: !row.tenure.isEmpty,
                                   action: { markHabit(row.id) },
                                   // R-10: nil on the fixture route, so the row is
                                   // exactly the row it was.
                                   cueAction: resolved.offersCue ? { cueHabit(row.id) } : nil)
                }
            }
            // U-8: the pure `showsInviteRow(bound:)` rule is unchanged (still pinned below) —
            // `isBindingAvailable` is a SECOND gate, ANDed on here at the render site only, so a
            // member never sees the entry point to a switch that cannot do anything yet.
            if Self.showsInviteRow(bound: bound) && isBindingAvailable {
                HabitsFlexSpacer(Metrics.listToInviteGap)
                HabitsBorderedRow(title: Copy.inviteTitle, line: Copy.inviteLine, action: bindAction)
            }
            HabitsFlexSpacer(Metrics.inviteToFootnoteGap)
            Text(Copy.habitsFootnote)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(theme.inkQuiet)
                .titheLineBox(.subtitleSmall)
                .frame(maxWidth: .infinity, alignment: .leading)
            Color.clear.habitsFlexRole(.auto)
            // `:165-168` — `margin-top:auto;gap:6;padding-top:20`. The padding
            // is NOT a flex item and does not shrink with the spacers.
            VStack(spacing: Metrics.bottomStackGap) {
                // `:166` — `border:1px solid {{ rail }}`, i.e. ink @ 0.30 on
                // espresso and 0.28 on paper. `.outlineDark`'s border is
                // `TitheOpacity.light` (0.15) and its ink is always CREAM,
                // which on the paper ground rendered this pill invisible;
                // `theme.outlinePill` is the ground's own rung.
                TithePillButton(Copy.addHabit, style: theme.outlinePill, action: addAction)
                Button(action: retakeAction) {
                    Text(Copy.retake)
                        .font(HabitsMetrics.mediumBody15)
                        .foregroundStyle(theme.inkFaintest)
                        .titheLineBox(.bodyMedium15)
                        .frame(maxWidth: .infinity, minHeight: Metrics.quietButtonHeight)
                }
                .buttonStyle(.plain)
                // R-9 (FD-63, P-18). RECORDED DIVERGENCE: `Tithe Habits.dc.html` has no drawn
                // slot for a rest day — FD-63 was approved 2026-09-15, after the drop — so the
                // ruling's fallback applies and it sits as a quiet control in the same rung as
                // "Retake the values quiz". Drawn only on live content, so every capture of
                // this screen is unchanged. It states the day, never repairs a miss: the
                // member chooses it, and midnight ends it on its own.
                if resolved.showsRestDayControl {
                    Button(action: toggleRestDay) {
                        Text(Copy.restDayTitle)
                            .font(HabitsMetrics.mediumBody15)
                            .foregroundStyle(theme.inkFaintest)
                            .titheLineBox(.bodyMedium15)
                            .frame(maxWidth: .infinity, minHeight: Metrics.quietButtonHeight)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Copy.restDayTitle)
                    .accessibilityValue(resolved.isRestDay ? Copy.restDayLine : "")
                    .accessibilityAddTraits(resolved.isRestDay ? .isSelected : [])
                }
            }
            .padding(.top, HabitsMetrics.ctaBlockTop)
        }
    }

    /// `:127-130` — baseline-aligned, gap 10, the figure Bold 40 / 1.02 /
    /// −0.038em and tabular.
    ///
    /// The second law lives here: `habNone` reads "0 of 5" in exactly this
    /// treatment, and `habAll` reads "5 of 5" in exactly this treatment. The
    /// count states the fact and stops.
    ///
    /// FD-62 / **P-18, founder-FINAL** — when the content carries a tenure label
    /// the FIGURE treatment goes to the practice's own tenure ("<N> days
    /// practised") and the day's count becomes the caption beneath it
    /// ("<marked> of <total> today"). The label is absent (empty) until the
    /// practice has at least one day behind it, so a member on day one sees
    /// exactly the count row below and never a "0 days practised" hero.
    ///
    /// The caption is `RedesignClarityMapping.habitsCount(total:unmarkedToday:)`
    /// — the SAME producer the Clarity card's header already uses, so the two
    /// surfaces cannot word the same fact two ways. Reached for because it is a
    /// pure mapping function over plain values; this screen still names no
    /// service.
    @ViewBuilder
    private func countRow(rows: [RedesignHabitRowContent]) -> some View {
        let marked = rows.filter(\.marked).count
        let line = RedesignHabitsResolver.countLine(isRestDay: resolved.isRestDay,
                                                    marked: marked, total: rows.count)
        let count = line ?? ""
        if line == nil {
            // R-9 (FD-63, P-18): on a rest day the day's count is not computed and not shown.
            // The line states that and stops; it does not apologise for it and it does not
            // stand in as a zero (Do-NOT #8). The tenure hero, when there is one, stays — the
            // tally is unaffected by a rest day.
            VStack(alignment: .leading, spacing: 0) {
                if !resolved.tenureLabel.isEmpty { tenureHero }
                Text(Copy.restDayLine)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(theme.inkFaintest)
                    .titheLineBox(.subtitleSmall)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else if resolved.tenureLabel.isEmpty {
            HStack(alignment: .firstTextBaseline, spacing: Metrics.countGap) {
                Text(count)
                    .font(TitheTypography.homeIdleHeadline)
                    .tracking(TitheTypography.RedesignTracking.homeIdleHeadline)
                    .monospacedDigit()
                    .foregroundStyle(theme.ink)
                    .titheLineBox(.homeIdleHeadline)
                Text(Copy.markedToday)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(theme.inkFaintest)
                    .titheLineBox(.subtitleSmall)
            }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                tenureHero
                Text(RedesignClarityMapping.habitsCount(total: rows.count,
                                                        unmarkedToday: rows.count - marked))
                    .font(TitheTypography.subtitleSmall)
                    .monospacedDigit()
                    .foregroundStyle(theme.inkFaintest)
                    .titheLineBox(.subtitleSmall)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// **FD-81 (founder feedback, 2026-09-15).** "the spacing between the top 3 lines of text
    /// on these screens is quite cramped - ensure you incorporate a bit of breathing room for
    /// optimal user experience."
    ///
    /// The tenure figure with the room around it, LIVE ONLY: `tenureLabel` is empty on every
    /// fixture (`RedesignHabitsContent.fixture`), so no capture of the twenty-two can reach
    /// this and the `tenureLabel.isEmpty` branch above is untouched.
    ///
    /// MEASURED, and the reason the two gaps are drawn here rather than added as
    /// `HabitsFlexSpacer`s in `habitsColumn`. On a live practice this column OVERFLOWS its
    /// region, and `HabitsFlexColumn.resolvedHeights` takes negative free space back from the
    /// spacers first — on the seeded `habView` capture
    /// (`hab-walk-a1-hero-spacing-before.png`) all five of them resolve to ZERO, which is
    /// exactly the crampedness FD-81 names: the ink gaps read 11.00 / 8.33 / 14.33 pt and
    /// every one of them is line-box leading alone. Another spacer would resolve to zero
    /// beside them. `countRow` is a `.content` item, so what is drawn INSIDE it never shrinks
    /// — which is what makes this room real.
    ///
    /// ⚠️ CORRECTED 2026-09-15 (fix round 1, R-4b-6). Round 0 ADDED these two gaps and left the
    /// flex rung above `countRow` alone, which is right only while the column overflows: on a
    /// SHORT live column the flex 26 keeps its full size and the fixed 26 stacks on it for 52
    /// pt. `habitsColumn` now zeroes the flex rungs on this arm (`usesFixedHeadRoom`), so the
    /// fixed rung REPLACES the flex one in both regimes and the sub-to-hero gap reads one rung
    /// on every live column.
    ///
    /// Both values are the screen's own rungs, not new numbers: `heroBreathAbove` is
    /// `Metrics.habitsCountGap`, the gap this screen declares above the count and cannot
    /// keep, restored where it cannot be taken back (it was the SUB-to-count gap until the
    /// copy test cut the sub on 2026-09-16 — FD-85 (a); it is the head-to-count gap now, and
    /// the flex rung it replaces is the only one left in the head block);
    /// `heroBreathBelow` is `HabitsMetrics.headGap`,
    /// the file's headline-to-sub rung and the nearest one above the 10 it replaces. Below
    /// stays smaller than above on purpose: the count line is the hero's CAPTION and belongs
    /// to it, and three evenly spaced lines would read as three separate facts.
    @ViewBuilder
    private var tenureHero: some View {
        Color.clear.frame(height: Metrics.heroBreathAbove)
        Text(resolved.tenureLabel)
            .font(TitheTypography.homeIdleHeadline)
            .tracking(TitheTypography.RedesignTracking.homeIdleHeadline)
            .monospacedDigit()
            .foregroundStyle(theme.ink)
            .titheLineBox(.homeIdleHeadline)
        Color.clear.frame(height: Metrics.heroBreathBelow)
    }

    static func doneSet(_ marked: Marked) -> Set<String> {
        switch marked {
        case .some: return HabitsFixture.markedHabits
        case .none: return []
        case .all: return Set(HabitsFixture.habits.map(\.id))
        }
    }


    // =====================================================================
    // MARK: - Phase 9b · the bound status cell (`:131-140`)
    // =====================================================================

    /// `:464-465` — `isBound` and `notBound` are BOTH `&& screen === 'habits'`,
    /// so exactly one of the status cell and the invitation is ever on screen
    /// and neither appears anywhere else. Pure and static so the exclusivity is
    /// pinnable without rendering either.
    static func showsStatusCell(bound: Bool) -> Bool { bound }
    static func showsInviteRow(bound: Bool) -> Bool { !bound }

    /// `:133-139`. `cellBgAlt` (not `cellBg`) — the one place in the file that
    /// uses the alternate fill for a row, which is how a bound view reads as
    /// settled rather than tappable.
    private var statusCell: some View {
        HStack(spacing: Metrics.statusRowGap) {
            VStack(alignment: .leading, spacing: Metrics.statusTextGap) {
                Text(Copy.statusTitle)
                    .font(HabitsMetrics.mediumBody15)
                    .foregroundStyle(theme.ink)
                    .titheLineBox(.bodyMedium15)
                Text(Copy.statusLine)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(theme.inkFaintest)
                    .titheLineBox(.subtitleSmall)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: bindAction) {
                Text(Copy.statusChange)
                    .font(HabitsMetrics.mediumCaption14)
                    .foregroundStyle(theme.inkFaintest)
                    .titheLineBox(.subtitleSmall)
                    .padding(.vertical, Metrics.changePadV)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, Metrics.statusPadV)
        .padding(.horizontal, Metrics.statusPadH)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: HabitsMetrics.cellRadius)
                .fill(theme.cellBgAlt)
        )
    }

    // =====================================================================
    // MARK: - Phase 9b · habBind (`:171-202`)
    // =====================================================================

    /// `:455` — the toggle reads the component's own `bound` prop, and
    /// `Tithe Prototype.dc.html:803` sets it only on `habViewBound`, so the
    /// opt-in screen itself renders in the OFF state. That is deliberate: the
    /// member arrives at the opt-in with habits not yet in the terms, and
    /// `WORTHY_HABITS.md §7` makes `habitsBound` "default false".
    private var bindColumn: some View {
        HabitsFlexColumn {
            HabitsEyebrowRow(eyebrow: Copy.bindEyebrow)
            HabitsFlexSpacer(HabitsMetrics.eyebrowGap)
            HabitsHeadline(text: Copy.bindHeadline)
            HabitsFlexSpacer(HabitsMetrics.headGap)
            HabitsSub(text: Copy.bindSub, measure: HabitsMetrics.subMeasure32)
            HabitsFlexSpacer(Metrics.bindToggleGap)
            bindToggleRow
            HabitsFlexSpacer(Metrics.bindToggleGap)
            // `:187` — this eyebrow is `inkQuiet`, where every other eyebrow in
            // the file is `inkFaintest`. The markup's own difference.
            TitheMicroLabel(Copy.bindHowItReads, tone: .surfaceQuiet, ink: theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            HabitsFlexSpacer(Metrics.bindFactsGap)
            VStack(spacing: Metrics.bindFactRowGap) {
                ForEach(Copy.bindFacts, id: \.key) { fact in
                    bindFactRow(fact)
                }
            }
            Color.clear.habitsFlexRole(.auto)
            // COPY TEST, 2026-09-16 (`habits.md` row `bindFootnote`, a DEDUPE). The footnote
            // was "You can end a session early at any time. The terms you\nset still apply."
            // — the same sentence as `Copy.bindFacts[2]` ("If you end now → The terms you
            // set apply, the same as any early exit."), which the member reads about 60pt
            // above it on this one scroll. The fact row is the more precise of the two and
            // is the one that survives; the footnote is gone, and `ctaFootnoteTop` with it,
            // because a rung with nothing below it is not a rung (Gap Audit item 1).
            TithePillButton(Copy.bindCta, action: primaryAction)
                .padding(.top, HabitsMetrics.ctaBlockTop)
        }
    }

    /// `:177-185`. The switch is a 52 x 32 track with a 3pt inset and a 26pt
    /// knob; OFF is `cellBgAlt` track with a `rail` knob, left-justified.
    private var bindToggleRow: some View {
        HStack(spacing: Metrics.bindToggleRowGap) {
            VStack(alignment: .leading, spacing: Metrics.bindToggleTextGap) {
                Text(Copy.bindToggleTitle)
                    .font(HabitsMetrics.boldTitle17)
                    .tracking(HabitsMetrics.boldTitle17Tracking)
                    .foregroundStyle(theme.ink)
                    .titheLineBox(.bodyMedium)
                // `:180` sets no `font-weight`, so this line is the root
                // Roman where the title above it is Bold.
                Text(Copy.bindStateLabel(bound: bound))
                    .font(HabitsMetrics.romanBody15)
                    .foregroundStyle(theme.inkFaintest)
                    .titheLineBox(.bodyMedium15)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            bindSwitch
        }
        .padding(.vertical, Metrics.bindTogglePadV)
        .padding(.horizontal, Metrics.bindTogglePadH)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Metrics.bindToggleRadius)
                .fill(theme.cellBg)
        )
    }

    private var bindSwitch: some View {
        Capsule()
            .fill(bound ? theme.accent : theme.cellBgAlt)
            .frame(width: Metrics.switchWidth, height: Metrics.switchHeight)
            .overlay(alignment: bound ? .trailing : .leading) {
                Circle()
                    .fill(bound ? theme.inkOnAccent : theme.rail)
                    .frame(width: Metrics.switchKnob, height: Metrics.switchKnob)
                    .padding(Metrics.switchInset)
            }
            .accessibilityHidden(true)
    }

    /// `:190-195` — a 118pt key column at `inkFaintest` 14, and a Medium 15
    /// value that wraps.
    private func bindFactRow(_ fact: Copy.Fact) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Metrics.bindFactGap) {
            Text(fact.key)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(theme.inkFaintest)
                .titheLineBox(.subtitleSmall)
                .frame(width: Metrics.bindFactKeyWidth, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            Text(fact.value)
                .font(HabitsMetrics.mediumBody15)
                .foregroundStyle(theme.ink)
                .titheLineBox(.bodyMedium15)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // =====================================================================
    // MARK: - Phase 9b · habHold / habHoldClear (`:204-229`)
    // =====================================================================

    /// `:459-460` — `holdLeft = HABITS.length - doneCount`, and every other
    /// value on the screen is a function of it. Pure and static, so the whole
    /// hold state is pinnable without a view tree.
    static func holdOutstanding(_ marked: Marked) -> Int {
        HabitsFixture.habits.count - doneSet(marked).count
    }
    /// `:487` — the caption is singular at exactly one. Taken as an Int as
    /// well as a `Marked`, because none of the three `Marked` cases produces
    /// exactly one outstanding habit and the singular branch would otherwise
    /// be unreachable from a test — an unpinned branch is an unbuilt one.
    static func holdCaption(outstanding: Int) -> String {
        outstanding == 1 ? Copy.holdCaptionOne : Copy.holdCaptionMany
    }
    static func holdCaption(_ marked: Marked) -> String {
        holdCaption(outstanding: holdOutstanding(marked))
    }
    /// `:488`.
    static func holdLine(_ marked: Marked) -> String {
        holdOutstanding(marked) == 0 ? Copy.holdLineClear : Copy.holdLineOutstanding
    }
    /// `:463` / `:489-491` — the CTA is inert until the count reaches zero, and
    /// it is the SAME inert style the blocked quiz uses.
    static func holdCtaIsGated(_ marked: Marked) -> Bool { holdOutstanding(marked) > 0 }
    /// FD-5 (`07-DECISIONS.md §5`) — the bound is stated once, and only while
    /// the shield is actually holding. At zero outstanding the line beside it
    /// already says the shield can lift, so a ceiling sentence there would
    /// contradict it.
    static func showsHoldCeilingLine(_ marked: Marked) -> Bool { holdOutstanding(marked) > 0 }

    private func holdColumn(marked: Marked) -> some View {
        let rows = resolved.habits
        return HabitsFlexColumn {
            HabitsEyebrowRow(eyebrow: Copy.holdEyebrow)
            HabitsFlexSpacer(Metrics.holdEyebrowGap)
            TitheHeroFigure("\(Self.holdOutstanding(marked))", ink: theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            HabitsFlexSpacer(Metrics.holdFigureGap)
            HabitsSub(text: Self.holdCaption(marked), measure: .infinity)
            if Self.showsHoldCeilingLine(marked) {
                // FD-5, `07-DECISIONS.md §5`.
                //
                // ⚠️ CORRECTED 2026-09-15 (plan 8 Task 0, CONF-20 / CONF-21).
                // This comment said the line was "NOT in `Tithe Habits.dc.html`
                // and NOT in `reference/habHold.png`". It is in BOTH.
                // `Tithe Habits.dc.html:212` carries it verbatim inside the
                // `holdHasCeiling` conditional, with the same 10pt spacer above
                // it that `Metrics.holdCeilingGap` carries; and
                // `reference/habHold.png` draws it directly beneath "habits
                // left to mark", where this build draws it — MEASURED, by
                // opening the PNG and by ink extents (the run occupies the same
                // rows in both images to within 1 device px). The markup, the
                // reference and the build all agree, and the divergence
                // `phase9b-report.md` §Divergences recorded is not one.
                HabitsFlexSpacer(Metrics.holdCeilingGap)
                Text(Copy.holdCeilingLine)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(theme.inkQuiet)
                    .titheLineBox(.subtitleSmall)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HabitsFlexSpacer(Metrics.holdCaptionGap)
            Text(Self.holdLine(marked))
                .font(TitheTypography.priceFigure)
                .tracking(TitheTypography.RedesignTracking.priceFigure)
                .foregroundStyle(theme.ink)
                .titheLineBox(.priceFigure)
                .frame(maxWidth: Metrics.holdLineMeasure, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            HabitsFlexSpacer(Metrics.holdLineGap)
            VStack(spacing: HabitsMetrics.cellGap) {
                ForEach(rows) { row in
                    // `:214-220` — the hold list carries NO tenure column.
                    HabitsHabitRow(label: row.label, cue: row.cue, days: row.tenure,
                                   marked: row.marked, showsTenure: false,
                                   action: { markHabit(row.id) })
                }
            }
            HabitsFlexSpacer(Metrics.holdFootnoteGap)
            Text(Copy.holdFootnote)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(theme.inkQuiet)
                .titheLineBox(.subtitleSmall)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            Color.clear.habitsFlexRole(.auto)
            VStack(spacing: 0) {
                TithePillButton(
                    Copy.holdCta,
                    style: Self.holdCtaIsGated(marked) ? .gated : .primary,
                    enabled: !Self.holdCtaIsGated(marked),
                    action: primaryAction
                )
                // `:227` — always available, and it runs the ORDINARY early
                // exit. Ending this way is not a failure and costs nothing
                // beyond the terms the member already set.
                Button(action: endNowAction) {
                    Text(Copy.endNow)
                        .font(HabitsMetrics.mediumBody15)
                        .foregroundStyle(theme.inkFaintest)
                        .titheLineBox(.bodyMedium15)
                        .frame(maxWidth: .infinity, minHeight: Metrics.quietButtonHeight)
                }
                .buttonStyle(.plain)
            }
            .padding(.top, HabitsMetrics.ctaBlockTop)
        }
        // H-3 residual (polish round, 2026-09-07). At AX5 the five habit rows
        // pushed the primary CTA and "End now" entirely below the frame
        // (12,920px measured in the 836..874pt bottom inset). See
        // `TitheAccessibilitySizeFallback` — a no-op at every standard size, so
        // the reference rendering is unchanged by construction. Applied to the
        // HOLD column only: it is the only Habits state the fix round measured
        // as clipping, and `HabitsFlexColumn`'s shrink rule already absorbs the
        // others.
        .titheAccessibilitySizeFallback()
    }

    // =====================================================================
    // MARK: - Phase 9b · habLifted / habEmpty / habUnreadable (`:231-290`)
    // =====================================================================
    //
    // All three are the same shape: `flex:1; justify-content:flex-end;
    // padding-bottom:10px` inside the content column, i.e. a block pinned to
    // the bottom of the region with a 10pt tail. The `auto` item is the
    // `justify-content:flex-end`, and the tail is a CONTENT block so it does
    // not shrink with the spacers above it.

    /// `:231-243`. The gain is the hero; the habits are the supporting line.
    /// Nothing here celebrates — no confetti, no green, no "well done".
    private var liftedColumn: some View {
        HabitsFlexColumn {
            Color.clear.habitsFlexRole(.auto)
            TitheHeroFigure(Copy.liftedFigure, ink: theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            HabitsFlexSpacer(Metrics.holdFigureGap)
            HabitsSub(text: Copy.liftedCaption, measure: .infinity)
            HabitsFlexSpacer(Metrics.holdCaptionGap)
            Text(Copy.liftedHeadline)
                .font(TitheTypography.priceFigure)
                .tracking(TitheTypography.RedesignTracking.priceFigure)
                .foregroundStyle(theme.ink)
                .titheLineBox(.priceFigure)
                .frame(maxWidth: Metrics.holdLineMeasure, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            HabitsFlexSpacer(HabitsMetrics.headGap)
            HabitsSub(text: Copy.liftedSub, measure: HabitsMetrics.subMeasure30)
            HabitsFlexSpacer(Metrics.tailCtaGap)
            TithePillButton(Copy.liftedCta, action: primaryAction)
            Color.clear.frame(height: Metrics.bottomAnchorPad)
        }
    }

    /// `:271-280`. NOT the same screen as `.unreadable`: different headline,
    /// different sub, different actions. `WORTHY_HABITS.md §7` — "Empty and
    /// unreadable are different states and must never collapse into one
    /// another." There is no permission-denied state here and none is invented.
    private var emptyColumn: some View {
        HabitsFlexColumn {
            Color.clear.habitsFlexRole(.auto)
            Text(Copy.emptyHeadline)
                .font(TitheTypography.takeoverHeadline)
                .tracking(TitheTypography.RedesignTracking.takeoverHeadline)
                .foregroundStyle(theme.ink)
                .titheLineBox(.takeoverHeadline)
                .frame(maxWidth: Metrics.emptyHeadMeasure, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            HabitsFlexSpacer(HabitsMetrics.headGap)
            HabitsSub(text: Copy.emptySub, measure: HabitsMetrics.subMeasure30)
            HabitsFlexSpacer(Metrics.tailCtaGap)
            VStack(spacing: Metrics.bottomStackGap) {
                TithePillButton(Copy.emptyCta, action: retakeAction)
                Button(action: addAction) {
                    Text(Copy.emptyQuiet)
                        .font(HabitsMetrics.mediumBody15)
                        .foregroundStyle(theme.inkFaintest)
                        .titheLineBox(.bodyMedium15)
                        .frame(maxWidth: .infinity, minHeight: Metrics.quietButtonHeight)
                }
                .buttonStyle(.plain)
            }
            Color.clear.frame(height: Metrics.bottomAnchorPad)
        }
    }

    /// `:282-290`. One outline pill and nothing else — no retry count, no
    /// error code, no red.
    private var unreadableColumn: some View {
        HabitsFlexColumn {
            Color.clear.habitsFlexRole(.auto)
            Text(Copy.unreadableHeadline)
                .font(TitheTypography.homeTitleHeadline)
                .tracking(TitheTypography.RedesignTracking.homeTitleHeadline)
                .foregroundStyle(theme.ink)
                .titheLineBox(.homeTitleHeadline)
                .frame(maxWidth: Metrics.unreadableHeadMeasure, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            HabitsFlexSpacer(HabitsMetrics.headGap)
            HabitsSub(text: Copy.unreadableSub, measure: HabitsMetrics.subMeasure30)
            HabitsFlexSpacer(Metrics.tailCtaGap)
            TithePillButton(Copy.unreadableCta, style: theme.outlinePill, action: primaryAction)
            Color.clear.frame(height: Metrics.bottomAnchorPad)
        }
    }

    // MARK: - The library sheet (`:303-336`)

    private var library: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            VStack(spacing: 0) {
                // `:306` — a 36 x 4 grab handle in `rail`, 12pt from the top.
                Capsule()
                    .fill(theme.rail)
                    .frame(width: Metrics.handleWidth, height: Metrics.handleHeight)
                    .padding(.top, Metrics.handleTop)

                // `:307-311` — `padding:18px 26px 0`.
                VStack(alignment: .leading, spacing: 0) {
                    Text(Copy.libraryTitle)
                        .font(TitheTypography.blockTitle)
                        .tracking(TitheTypography.RedesignTracking.blockTitle)
                        .foregroundStyle(theme.ink)
                        .titheLineBox(.blockTitle)
                    Spacer().frame(height: Metrics.libraryHeaderGap)
                    Text(Copy.librarySub)
                        .font(HabitsMetrics.mediumBody15)
                        .foregroundStyle(theme.inkFaintest)
                        .titheLineBox(.bodyMedium15)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, Metrics.libraryHeaderTop)
                .padding(.horizontal, Metrics.libraryGutter)

                // `:312` — `flex:1;overflow:auto;padding:20px 26px 8px;gap:26`.
                //
                // The `flex:1` half is carried by a zero-minimum `Color.clear`
                // with the list as its top-aligned OVERLAY, not by putting
                // `.frame(maxHeight: .infinity)` on the list itself. The list's
                // own minimum height is its content — 22 rows in seven groups,
                // far taller than the 74%-of-frame sheet — and a VStack cannot
                // shrink a child below its minimum. The first build did exactly
                // that and the list simply overflowed the sheet, pushing the
                // pinned "Done" pill off the bottom of the screen entirely
                // (habAdd 8.83% against a reference that shows the pill).
                // `Color.clear` has a minimum of 0 and a maximum of infinity, so
                // the VStack hands it precisely the space the header and the
                // pinned footer leave — which is what `flex:1` means — and
                // and the SCROLL half is the `overflow:auto` the source actually
                // writes.
                //
                // **Task 2 fix round 1 (I1).** `.clipped()` stood in for
                // `overflow:auto` and delivered only the `hidden` half of it:
                // the sheet drew Health & Movement's four rows and the first
                // group header and then stopped, so 18 of the library's 22
                // habits could not be reached — and since removal is this
                // sheet's own Added control, a habit outside that one group
                // could not be removed either. The region is the same
                // zero-minimum `Color.clear` and "Done" is still pinned below
                // it; the list inside it now scrolls, which is what `:312`
                // says. The content at offset 0 is the same pixels, so
                // `habAdd` is byte-identical — proved by `cmp`, not asserted.
                Color.clear
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .overlay(alignment: .top) {
                        if isLive {
                            ScrollView(.vertical) { libraryList }
                                .scrollIndicators(.hidden)
                        } else {
                            libraryList
                        }
                    }
                    .clipped()

                // `:332-334` — `padding:14px 26px 30px`. Still pinned BELOW the scrolling
                // region, which is what `flex:1` on the list means.
                TithePillButton(Copy.done, action: primaryAction)
                    .padding(.top, Metrics.libraryFooterTop)
                    .padding(.horizontal, Metrics.libraryGutter)
                    .padding(.bottom, Metrics.libraryFooterBottom)
            }
            .frame(maxWidth: .infinity)
            .frame(height: Metrics.sheetHeight, alignment: .top)
            .background(
                UnevenRoundedRectangle(
                    topLeadingRadius: Metrics.sheetRadius,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: Metrics.sheetRadius
                )
                .fill(theme.sheet)
            )
        }
        .ignoresSafeArea()
    }

    /// `:320-330` — a group heading with an 8pt bottom pad over rows of
    /// `padding:10px 0`.
    /// The sheet's list, lifted out so the live arm can put it in a scroll view and the fixture
    /// arm can draw exactly the view it drew before. Its own padding is unchanged, so the
    /// content at scroll offset 0 is the same pixels either way.
    private var libraryList: some View {
        VStack(alignment: .leading, spacing: Metrics.libraryGroupGap) {
            HabitsBorderedRow(title: Copy.writeYourOwn, line: Copy.writeYourOwnLine,
                              padV: Metrics.libraryEntryPadV,
                              padH: Metrics.libraryEntryPadH,
                              action: customAction)
            ForEach(Array(resolved.library.enumerated()), id: \.offset) { _, group in
                libraryGroup(group)
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .padding(.top, Metrics.libraryScrollTop)
        .padding(.horizontal, Metrics.libraryGutter)
        .padding(.bottom, Metrics.libraryScrollBottom)
    }

    private func libraryGroup(_ group: RedesignLibraryGroupContent) -> some View {
        VStack(alignment: .leading, spacing: Metrics.libraryRowGap) {
            TitheMicroLabel(group.name, tone: .surfaceQuiet, ink: theme.ink)
                .padding(.bottom, Metrics.libraryHeadingPad)
            ForEach(group.rows, id: \.self) { label in
                let added = resolved.addedLibraryLabels.contains(label)
                Button(action: { toggleLibrary(label) }) {
                    HStack(spacing: HabitsMetrics.cellRowGap) {
                        Text(label)
                            .font(HabitsMetrics.mediumBody15)
                            .foregroundStyle(added ? theme.inkFaintest : theme.ink)
                            .titheLineBox(.bodyMedium15)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(added ? Copy.added : Copy.add)
                            .font(HabitsMetrics.mediumCaption13)
                            .foregroundStyle(added ? theme.inkFaintest : theme.ink)
                            .titheLineBox(.caption13)
                            .padding(.vertical, Metrics.libraryPillPadV)
                            .padding(.horizontal, Metrics.libraryPillPadH)
                            // `:326` is the one element in this file with a border
                            // and NO `box-sizing:border-box` (`:550` gives it
                            // `1px solid transparent` when added and `1px solid
                            // rail` when not, so BOTH states carry it). Under the
                            // CSS default content-box that border ADDS 2pt to the
                            // pill, and a SwiftUI `.strokeBorder` overlay does not
                            // — so this `.padding(1)` is the border's own box.
                            //
                            // MEASURED, because 1pt per row accumulates: the
                            // reference's library pill pitch is 60 / 60 / 61pt and
                            // the build's was 58.3 / 58.3 / 58.0, drifting ~7pt by
                            // the fourth row and visibly doubling every row in the
                            // diff. 34.2 (pill) + 2 (border) + 20 (row padding)
                            // + 4 (group gap) = 60.2.
                            .padding(1)
                            .background(
                                Capsule().fill(added ? theme.cellBgAlt : Color.clear)
                            )
                            .overlay(
                                Capsule().strokeBorder(added ? Color.clear : theme.rail,
                                                       lineWidth: 1)
                            )
                    }
                    .padding(.vertical, Metrics.libraryRowPadV)
                }
                .buttonStyle(.plain)
                // The row is the habit; whether it is already in the member's
                // practice is its VALUE, which is what the drawn pill says.
                .accessibilityLabel(label)
                .accessibilityValue(added ? Copy.added : Copy.add)
            }
        }
    }

    // MARK: - Write your own (`:245-269`)

    private var custom: some View {
        HabitsFlexColumn {
            // COPY TEST, 2026-09-16 (`habits.md` row `customEyebrow`). The eyebrow was "Your
            // own words" — the headline beneath it ("Write your own.") said the same fact,
            // smaller. Every other eyebrow in this file names something its headline does
            // not ("The values quiz" over a question, "From your answers" over "Five habits,
            // proposed.", "Optional" over "Put your habits in the terms."). Cut, and the
            // eyebrow-to-headline rung (`HabitsMetrics.eyebrowGap`) with it: the column now
            // opens on the headline (Gap Audit item 1).
            HabitsHeadline(text: Copy.customHeadline)
            HabitsFlexSpacer(HabitsMetrics.headGap)
            HabitsSub(text: Copy.customSub, measure: HabitsMetrics.subMeasure32)
            HabitsFlexSpacer(Metrics.customFieldGap)
            // `:252` — no box, a 1pt `rail` bottom border, `padding:14px 0`.
            // The field is EMPTY on this node (`:486`, `customText: ''`), so
            // what renders is the placeholder.
            //
            // THE PLACEHOLDER IS STILL THE SAME `Text`, with the same font, the
            // same tracking, the same box and the same frame — so `habCustom`'s
            // capture is unchanged by construction rather than by matching a
            // `TextField`'s prompt styling to it. The live field is an OVERLAY
            // on it: an overlay is sized by its host, so it cannot move the
            // column, and an empty unfocused `TextField` draws nothing. The
            // placeholder fades out the moment there is text to show instead.
            VStack(alignment: .leading, spacing: 0) {
                Text(Copy.customPlaceholder)
                    .font(HabitsMetrics.mediumField22)
                    .tracking(TitheTypography.RedesignTracking.blockTitle)
                    .foregroundStyle(theme.fieldPlaceholder)
                    .titheLineBox(.blockTitle)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, Metrics.fieldPadV)
                    .opacity(resolved.customText.isEmpty ? 1 : 0)
                    .accessibilityHidden(true)
                    .overlay {
                        TextField("", text: $customFieldText)
                            .font(HabitsMetrics.mediumField22)
                            .tracking(TitheTypography.RedesignTracking.blockTitle)
                            .foregroundStyle(theme.ink)
                            .tint(theme.accent)
                            .titheLineBox(.blockTitle)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityLabel(Copy.customHeadline)
                            .onAppear { customFieldText = resolved.customText }
                            .onChange(of: customFieldText) { _, typed in
                                // `RedesignHabitsMapping.customCapped` and not a second
                                // `prefix`: the cap has ONE rule, and the write
                                // (`RedesignHabitsWrites.addCustom`) already reads it.
                                let capped = RedesignHabitsMapping.customCapped(typed)
                                if capped != typed { customFieldText = capped }
                                customTextChanged(capped)
                            }
                    }
                Rectangle()
                    .fill(theme.rail)
                    .frame(height: 1)
            }
            HabitsFlexSpacer(Metrics.fieldToNoteGap)
            HStack(alignment: .top, spacing: Metrics.customNoteGap) {
                Text(Copy.customNote)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(theme.inkQuiet)
                    .titheLineBox(.subtitleSmall)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Text(resolved.customRemaining)
                    .font(TitheTypography.subtitleSmall)
                    .monospacedDigit()
                    .foregroundStyle(theme.inkQuiet)
                    .titheLineBox(.subtitleSmall)
                    .fixedSize()
            }
            HabitsFlexSpacer(Metrics.noteToCategoriesGap)
            TitheMicroLabel(Copy.whereItBelongs, tone: .surfaceQuiet, ink: theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            HabitsFlexSpacer(HabitsMetrics.eyebrowGap)
            HabitsFlowLayout(spacing: HabitsMetrics.customChipGap) {
                ForEach(Array(resolved.categories.enumerated()), id: \.offset) { index, label in
                    // `:489` — `customCatChosen` defaults to `'health'`, the
                    // first category, which the fixture's own `customCategory`
                    // carries.
                    HabitsChip(label: label, selected: index == resolved.customCategory,
                               compact: true, action: { selectCustomCategory(index) })
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // R-10 (P-16): the cue chooser sits above the CTA, so a habit a member writes can
            // carry its cue from the moment it is added. Drawn only on live content, so
            // `habCustom` is byte-identical.
            if resolved.offersCue {
                HabitsFlexSpacer(Metrics.noteToCategoriesGap)
                Button(action: cueCustom) {
                    HStack(spacing: HabitsMetrics.cellRowGap) {
                        Text(Copy.cuePrompt)
                            .font(HabitsMetrics.mediumBody15)
                            .foregroundStyle(theme.ink)
                            .titheLineBox(.bodyMedium15)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(resolved.cueChosen)
                            .font(HabitsMetrics.mediumCaption14)
                            .foregroundStyle(theme.inkFaintest)
                            .titheLineBox(.subtitleSmall)
                    }
                    .padding(.vertical, HabitsMetrics.habitRowPadV)
                    .padding(.horizontal, HabitsMetrics.habitRowPadH)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: HabitsMetrics.cellRadius)
                            .fill(theme.cellBg)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Copy.cuePrompt)
                .accessibilityValue(resolved.cueChosen)
            }
            Color.clear.habitsFlexRole(.auto)
            // `:494-497` — inert until the field has non-whitespace content,
            // which on this node it never does. `Self.isGated(.custom)` states
            // the same rule off the NODE and is what the pins assert; the
            // content is what the screen draws, and on the fixture the two
            // agree by construction.
            HabitsCTABlock(label: Copy.customCta, gated: resolved.customGated, action: primaryAction)
        }
    }

    // =====================================================================
    // MARK: - R-10 · the cue chooser (FD-57, copy P-16)
    // =====================================================================

    /// NOT one of the twenty-two nodes: FD-57 landed on 2026-09-15, after the
    /// design drop, so there is no markup and no reference PNG to transcribe.
    /// It is therefore built from THIS file's own primitives — the pace row's
    /// chooser shape (`paceRow`) and the custom field's own underline — and it
    /// carries P-16's strings and NOTHING ELSE. No eyebrow, no sub, no
    /// explanatory sentence was minted: a member-facing string is a founder
    /// decision, and P-16 gives the affordance ("When?") and the five options,
    /// which is exactly what is drawn. REPORTED as a copy gap.
    private var cueColumn: some View {
        HabitsFlexColumn {
            HabitsHeadline(text: Copy.cuePrompt)
            HabitsFlexSpacer(HabitsMetrics.quizBlockGap)
            VStack(spacing: HabitsMetrics.paceGap) {
                ForEach(Array(Copy.cueOptions.enumerated()), id: \.offset) { index, label in
                    let selected = index == resolved.cueSelected
                    Button(action: { selectCue(index) }) {
                        cueRow(label, selected: selected)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            if resolved.cueSelected == Copy.cueOwnWordsIndex {
                HabitsFlexSpacer(Metrics.customFieldGap)
                // The custom field's own treatment, with NO placeholder: there is
                // no founder string for one, and an invented prompt would be new
                // member-facing copy. Capped at the same sixty characters, by the
                // container (C-2).
                VStack(alignment: .leading, spacing: 0) {
                    TextField("", text: $cueFieldText)
                        .font(HabitsMetrics.mediumField22)
                        .tracking(TitheTypography.RedesignTracking.blockTitle)
                        .foregroundStyle(theme.ink)
                        .tint(theme.accent)
                        .titheLineBox(.blockTitle)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, Metrics.fieldPadV)
                        .accessibilityLabel(Copy.cueOptions[Copy.cueOwnWordsIndex])
                        .onAppear { cueFieldText = resolved.cueOwnWords }
                        .onChange(of: cueFieldText) { _, typed in
                            let capped = RedesignHabitsMapping.customCapped(typed)
                            if capped != typed { cueFieldText = capped }
                            cueOwnWordsChanged(capped)
                        }
                    Rectangle()
                        .fill(theme.rail)
                        .frame(height: 1)
                }
            }
            Color.clear.habitsFlexRole(.auto)
            HabitsCTABlock(label: Copy.continueCta, gated: Self.cueGated(resolved),
                           action: primaryAction)
        }
    }

    /// `paceRow`'s own chooser treatment, without the sub and the count — one
    /// label, selected or not. Hand-rolled nowhere: the fill, the radius and the
    /// two ink rungs are the pace row's.
    private func cueRow(_ label: String, selected: Bool) -> some View {
        Text(label)
            .font(HabitsMetrics.mediumBody16)
            .foregroundStyle(selected ? theme.inkOnAccent : theme.ink)
            .titheLineBox(.bodySmall)
            .padding(.vertical, HabitsMetrics.pacePadV)
            .padding(.horizontal, HabitsMetrics.pacePadH)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: HabitsMetrics.paceRadius)
                    .fill(selected ? theme.accent : theme.cellBg)
            )
    }

    /// Nothing chosen is inert, and "In my own words" with an empty field is
    /// inert — `RedesignHabitsMapping.customGated`'s own rule, reused rather
    /// than restated, so the two free-text fields in this file gate the same way.
    /// Pure and static so the rule is pinnable without rendering.
    static func cueGated(_ content: RedesignHabitsContent) -> Bool {
        guard let selected = content.cueSelected else { return true }
        guard selected == Copy.cueOwnWordsIndex else { return false }
        return RedesignHabitsMapping.customGated(content.cueOwnWords)
    }

    // MARK: - Copy (verbatim — `Tithe Habits.dc.html`)
    //
    // Checked against the banned list (failure, punishment, fine, streak,
    // discipline, guilt, owed) and against "window": none appears. No em dash,
    // no exclamation, no emoji. Nothing celebrates and nothing scolds.

    enum Copy {
        /// `:54`.
        static let quizEyebrow = "The values quiz"
        /// `:502`.
        static let stepOne = "1 of 3"
        static let stepTwo = "2 of 3"
        static let stepThree = "3 of 3"

        /// `:61`, `:63`.
        static let valuesHeadline = "What matters to you."
        static let valuesSub = "Choose any. Your habits are drawn from these."
        /// `:73`, `:75`.
        static let weighsHeadline = "What weighs on you."
        static let weighsSub = "Name it plainly. It shapes what's proposed."
        /// `:85`. `:87`'s sub was CUT 2026-09-16 (copy test / FD-85) — see `pace`.
        static let paceHeadline = "Your pace."

        /// `:510`.
        static let continueCta = "Continue"
        /// `:512` — the blocked-quiz footnote.
        static let gatedFootnote = "Choose at least one to continue."

        /// `:103`, `:105`, `:510`, `:512`. `:107`'s sub was CUT 2026-09-16 (copy test /
        /// FD-85) — see `proposal`.
        static let proposalEyebrow = "From your answers"
        static let proposalHeadline = "Five habits, proposed."
        static let proposalCta = "Keep these"
        static let proposalFootnote = "Yours to change any time."
        /// `:116`.
        static let swap = "Swap"

        /// `:123`, `:129`, `:164`, `:166`, `:167`. `:125`'s sub was CUT 2026-09-16 under
        /// **FD-85 (a)**, the founder's own ruling: a definition, read by a member who has
        /// just chosen five. See `habitsColumn`.
        static let habitsTitle = "Your habits live here."
        static let markedToday = "marked today"
        static let habitsFootnote = "Marked on your word. Never verified."
        static let addHabit = "Add a habit"
        static let retake = "Retake the values quiz"
        /// **P-16, founder-FINAL 2026-09-15** (`.planning/FOUNDER-OPEN-DECISIONS.md`, the
        /// P-16 row) — the cue affordance and its five options, verbatim. Not in
        /// `Tithe Habits.dc.html`: FD-57 was approved after the drop.
        static let cuePrompt = "When?"
        static let cueOptions = ["After coffee", "After lunch", "After the session ends",
                                 "Before bed", "In my own words"]
        /// The one option that opens a field instead of being the answer. Derived from the
        /// list rather than hardcoded as `4`, so reordering P-16 cannot silently point it at
        /// the wrong row.
        static let cueOwnWordsIndex = cueOptions.count - 1

        /// **P-18, founder-FINAL 2026-09-15** (FD-63) — the rest day's own two strings.
        static let restDayTitle = "Rest day"
        static let restDayLine = "Today is not counted."

        /// `:157-158`.
        static let inviteTitle = "Put them in the terms"
        static let inviteLine = "Optional. The shield holds until they're marked."

        /// `:308`, `:310`, `:315`, `:316`, `:333`, `:326`.
        static let libraryTitle = "The library"
        /// TRUNCATED 2026-09-16 (copy test / FD-85). Was "22 habits, written small on
        /// purpose." The count is scope a member cannot infer from a sheet that scrolls and
        /// it stays; "written small on purpose" explained smallness to a member already
        /// reading twenty-two visibly small habits ("Read ten pages", "Clear one surface",
        /// `HabitsContentBlocks.swift:113,117`) and is gone. No word is minted here — the
        /// surviving clause and its own terminal stop are what the string already carried.
        static let librarySub = "22 habits."
        static let writeYourOwn = "Write your own"
        /// KEPT UNCHANGED 2026-09-16 (copy test / FD-85, `habits.md` "KEEP (marginal)").
        /// Graded and kept, not overlooked: by the letter of the test it is the case for the
        /// control rather than the control, but it is the one line that tells a member a
        /// habit may be worded arbitrarily, and it sits at the top of a list that would
        /// otherwise read as closed.
        static let writeYourOwnLine = "Nothing here says it the way you would."
        static let done = "Done"
        static let add = "Add"
        static let added = "Added"

        /// `:248`, `:250`, `:252`, `:255`, `:488`, `:259`, `:267`. `:246`'s eyebrow ("Your
        /// own words") was CUT 2026-09-16 (copy test / FD-85) — see `custom`.
        static let customHeadline = "Write your own."
        /// TRUNCATED 2026-09-16 (copy test / FD-85). Was "Small enough to do today. Worded
        /// however you'd say it." Clause 1 is a real constraint a member cannot infer and
        /// stays; clause 2 was the third statement of "your own words" on one screen, after
        /// the eyebrow (now cut) and the headline. No word is minted — clause 1 is the
        /// string's own first sentence, stop included.
        static let customSub = "Small enough to do today."
        static let customPlaceholder = "Take a 10-minute walk"
        static let customNote = "Tithe can hold this, but never check it."
        /// `:488` — `(60 - text.length) + ' left'` with an empty field.
        static let customRemaining = "60 left"
        static let whereItBelongs = "Where it belongs"
        static let customCta = "Add to your habits"

        /// `:252`'s `maxLength="{{ 60 }}"` on the input, and `:488`'s
        /// `(60 - text.length) + ' left'` counter — the field's own maximum,
        /// stated so the acceptance line ("`habCustom` accepts 60 characters")
        /// is pinned on a value rather than on prose. (Corrected here: the
        /// first draft of this comment cited `:216`, which is the habit row's
        /// 28pt mark circle and carries no character limit.)
        static let customCharacterLimit = 60

        // =================================================================
        // Phase 9b — every string below is byte-identical to the markup it
        // cites, and the one exception says so in its own comment.
        // =================================================================

        /// `:135` / `:136` / `:138` — the bound status cell.
        static let statusTitle = "In the terms"
        static let statusLine = "The shield holds past the time until all five are marked."
        static let statusChange = "Change"

        /// `:172-176` — `habBind`.
        static let bindEyebrow = "Optional"
        static let bindHeadline = "Put your habits in the terms."
        static let bindSub =
            "The shield holds past the time until you've marked them. Your Tithe stays exactly as you set it."
        /// `:179` / `:180` / `:468`.
        static let bindToggleTitle = "Habits in the terms"
        static let bindStateOn = "On. Five habits, every session."
        static let bindStateOff = "Off. Your Tithe holds the terms alone."
        static func bindStateLabel(bound: Bool) -> String { bound ? bindStateOn : bindStateOff }
        /// `:187`.
        static let bindHowItReads = "How it reads"
        /// `:473` — the CTA follows the switch, which on this node is OFF.
        static let bindCtaOn = "Keep it on"
        static let bindCtaOff = "Leave it off"
        static let bindCta = bindCtaOff
        /// `:200`'s footnote was CUT 2026-09-16 (copy test / FD-85) as a DEDUPE against
        /// `bindFacts[2]` on this same screen — see `bindColumn`. It read "You can end a
        /// session early at any time. The terms you\nset still apply."

        struct Fact: Identifiable {
            let key: String
            let value: String
            var id: String { key }
        }

        /// `:474-479`, in the markup's own order.
        ///
        /// TWO EMBEDDED BREAKS, at the reference's OWN measured wrap points —
        /// the precedent `problem` set and Phase 8 repeated. `:194`'s value
        /// column is `text-wrap:pretty` inside a 206pt measure and `:192`'s key
        /// column is a fixed 118pt; the build's set width is a little narrower
        /// than the browser's, so "you" and "ends" both came up onto the line
        /// above. The words are unchanged and the pin asserts them BOTH ways:
        /// with the break removed (the sentence) and with it in place (the
        /// literal).
        static let bindFacts: [Fact] = [
            .init(key: "During a session", value: "Nothing changes. The apps\nyou chose stay shielded."),
            .init(key: "When the time\nends", value: "The shield holds until you've marked all five."),
            .init(key: "If you end now", value: "The terms you set apply, the same as any early exit."),
            .init(key: "What Tithe sees", value: "Only that you marked them. It never checks the act."),
        ]

        /// `:205` — rendered uppercase by the micro-label rung, which is what
        /// `07-DECISIONS.md §5`'s "eyebrow **SHIELD HOLDING**" names.
        static let holdEyebrow = "Shield holding"
        /// `:487`.
        static let holdCaptionMany = "habits left to mark"
        static let holdCaptionOne = "habit left to mark"
        /// `:488`.
        static let holdLineOutstanding = "The time is done. Your habits are still in the terms."
        static let holdLineClear = "All five marked. The shield can lift."
        /// **FD-5** (`_claude_code/07-DECISIONS.md §5`, "Copy, final") — the
        /// ruling that bounded the hold at ten minutes and said the bound is
        /// "stated once beneath" the figure and its caption.
        ///
        /// ⚠️ CORRECTED 2026-09-15 (plan 8 Task 0, CONF-20 / CONF-21). This
        /// comment claimed the string was "the one Phase 9b string that is NOT
        /// in `Tithe Habits.dc.html`" and that the markup and
        /// `reference/habHold.png` "both predate the ruling". Neither half is
        /// true today. `Tithe Habits.dc.html:212` carries the sentence verbatim
        /// inside the `holdHasCeiling` conditional, and `reference/habHold.png`
        /// DRAWS it, beneath "habits left to mark", exactly where this build
        /// draws it. There is no divergence to report here: the markup, the
        /// reference and the build agree, and `habHold`'s residual diff is
        /// glyph-level and is attributed in the plan 8 Task 0 report §5.
        static let holdCeilingLine = "The shield lifts in 10 minutes either way."
        /// `:224`.
        static let holdFootnote = "Marked on your word. Tithe never checks."
        /// `:226` / `:227`.
        static let holdCta = "Lift the shield"
        static let endNow = "End now instead"

        /// `:233-239` — `habLifted`.
        static let liftedFigure = "2h 30m"
        static let liftedCaption = "reclaimed"
        static let liftedHeadline = "The shield lifts."
        static let liftedSub = "Five habits marked, on your word. Nothing redirected."
        static let liftedCta = "Done"

        /// `:273-278` — `habEmpty`.
        static let emptyHeadline = "Nothing chosen yet."
        static let emptySub = "The values quiz proposes a few. You keep what fits."
        static let emptyCta = "Take the values quiz"
        static let emptyQuiet = "Choose from the library instead"

        /// `:284-288` — `habUnreadable`. A DIFFERENT screen from `habEmpty`,
        /// and the strings are what make it different.
        static let unreadableHeadline = "We can't read your habits right now."
        static let unreadableSub = "Nothing is lost. It just can't be shown yet."
        static let unreadableCta = "Try again"
    }

    // MARK: - Metrics not already shared in `HabitsMetrics`

    enum Metrics {
        /// `:126`, `:141`, `:154`, `:163`. Since the copy test cut `:125`'s sub
        /// (2026-09-16, FD-85 (a)) this is the habits head block's ONE rung, from the
        /// headline straight to the count — see `habitsColumn` for the measurement.
        ///
        /// ⚠️ `:124`'s `habitsHeadGap` (10, the title's own head gap) was deleted here the
        /// same day: it was the headline-to-SUB rung and the sub is gone. A rung nothing
        /// draws is a rung that will be drawn by mistake (R-4b-8, the rule that retired
        /// `tenureHeroGap`).
        static let habitsCountGap: CGFloat = 26
        static let countToListGap: CGFloat = 20
        static let listToInviteGap: CGFloat = 16
        static let inviteToFootnoteGap: CGFloat = 14
        /// `:127` — the count row's own gap.
        static let countGap: CGFloat = 10
        // FD-81's three fixed rungs. Each REPLACES the flex rung of the same name on the
        // live hero arm (`usesFixedHeadRoom`) and is drawn where `HabitsFlexColumn`'s overflow
        // arithmetic cannot take it back — inside a `.content` item. None of them is a new
        // number: each is a rung this screen or this file already declares.
        //
        // R-2 (FD-62)'s `tenureHeroGap` (10, the file's figure-to-caption rung) was removed
        // here on 2026-09-15 (fix plan A Task 4b, fix round 1, R-4b-8): `heroBreathBelow`
        // replaced it in both hero branches and nothing drew it any more.

        // **FD-81 (R-4b-3)**'s `headlineBreath` (= `HabitsMetrics.headGap`) was the room
        // between the habits headline and its SUB-line, on the live arm. Deleted 2026-09-16
        // with the sub the copy test cut (FD-85 (a)): the rung had nothing left to separate,
        // and the live arm's head room is `heroBreathAbove` below. Same rule as
        // `tenureHeroGap` and `habitsHeadGap`.

        /// **FD-81** — the room above the tenure hero, drawn inside `countRow` so the column's
        /// overflow cannot take it back (see `tenureHero`). The screen's OWN sub-to-count rung.
        static let heroBreathAbove: CGFloat = habitsCountGap
        /// **FD-81** — the room below it, before the count caption. The file's headline-to-sub
        /// rung (`HabitsMetrics.headGap`), and deliberately the smaller of the two: the count
        /// is the hero's caption.
        static let heroBreathBelow: CGFloat = HabitsMetrics.headGap
        /// `:165` — the bottom stack's `gap:6`.
        static let bottomStackGap: CGFloat = 6
        /// `:167` — the quiet "Retake" button's `height:48px`.
        /// `screens/09-worthy-habits.md` §2 keeps quiet secondaries at 44
        /// elsewhere; this file's own button IS 48 and the reference shows it.
        static let quietButtonHeight: CGFloat = 48
        /// `:522` — `subFg` on a selected pace row, `rgba(30,21,21,0.72)`.
        /// Named off `TitheDark.inkOnBlue` rather than the theme because
        /// `HabitsTheme` documents this rung as identical on both grounds.
        static let inkOnAccentSub = TitheDark.inkOnBlue.opacity(0.72)

        // Library sheet (`:305-334`)
        /// `:305` — `max-height:74%` of the 874pt frame.
        static let sheetHeight: CGFloat = 874 * 0.74
        static let sheetRadius: CGFloat = 28
        static let handleWidth: CGFloat = 36
        static let handleHeight: CGFloat = 4
        static let handleTop: CGFloat = 12
        static let libraryGutter: CGFloat = 26
        static let libraryHeaderTop: CGFloat = 18
        static let libraryHeaderGap: CGFloat = 6
        static let libraryScrollTop: CGFloat = 20
        static let libraryScrollBottom: CGFloat = 8
        static let libraryGroupGap: CGFloat = 26
        static let libraryRowGap: CGFloat = 4
        static let libraryHeadingPad: CGFloat = 8
        static let libraryRowPadV: CGFloat = 10
        static let libraryPillPadV: CGFloat = 8
        static let libraryPillPadH: CGFloat = 16
        static let libraryEntryPadV: CGFloat = 16
        static let libraryEntryPadH: CGFloat = 18
        static let libraryFooterTop: CGFloat = 14
        static let libraryFooterBottom: CGFloat = 30

        // Write your own (`:251-260`)
        static let customFieldGap: CGFloat = 30
        static let fieldPadV: CGFloat = 14
        static let fieldToNoteGap: CGFloat = 10
        static let customNoteGap: CGFloat = 16
        static let noteToCategoriesGap: CGFloat = 34

        // ----- Phase 9b -----

        /// `:132` — the gap above the bound status cell.
        static let countToStatusGap: CGFloat = 18
        /// `:133`.
        static let statusPadV: CGFloat = 16
        static let statusPadH: CGFloat = 18
        static let statusTextGap: CGFloat = 4
        static let statusRowGap: CGFloat = 14
        /// `:138` — the "Change" button's own `padding:8px 0`.
        static let changePadV: CGFloat = 8

        /// `:177` / `:186` — 30 above the toggle and 30 below it.
        static let bindToggleGap: CGFloat = 30
        static let bindToggleRadius: CGFloat = 18
        static let bindTogglePadV: CGFloat = 18
        static let bindTogglePadH: CGFloat = 20
        static let bindToggleRowGap: CGFloat = 16
        static let bindToggleTextGap: CGFloat = 4
        /// `:182-184` — 52 x 32 track, 3pt inset, 26pt knob.
        static let switchWidth: CGFloat = 52
        static let switchHeight: CGFloat = 32
        static let switchInset: CGFloat = 3
        static let switchKnob: CGFloat = 26
        /// `:188` / `:189` / `:191`.
        static let bindFactsGap: CGFloat = 16
        static let bindFactRowGap: CGFloat = 14
        static let bindFactGap: CGFloat = 14
        static let bindFactKeyWidth: CGFloat = 118

        /// `:206` / `:208` / `:210` / `:212`.
        static let holdEyebrowGap: CGFloat = 20
        static let holdFigureGap: CGFloat = 10
        static let holdCaptionGap: CGFloat = 24
        static let holdLineGap: CGFloat = 26
        /// `:223` — the gap between the hold list and its footnote.
        static let holdFootnoteGap: CGFloat = 14
        /// FD-5's line sits under the caption; the gap matches the figure's own
        /// 10pt rung rather than inventing a new one.
        static let holdCeilingGap: CGFloat = 10
        /// `:212` / `:236` — `max-width:22ch` on the hold and lifted lines,
        /// resolved from the shipped Bold face at its own 26pt.
        static var holdLineMeasure: CGFloat {
            TitheMeasure.ch(22, face: TitheTypography.Face.bold, size: 26)
        }

        /// `:238` / `:276` / `:286` — the 28pt gap above the tail CTA on all
        /// three bottom-anchored screens.
        static let tailCtaGap: CGFloat = 28
        /// `:232` / `:272` / `:283` — `padding-bottom:10px` on the anchored
        /// block. A CONTENT block, not a spacer: CSS padding does not shrink.
        static let bottomAnchorPad: CGFloat = 10
        /// `:273` — `max-width:14ch` at Bold 32.
        static var emptyHeadMeasure: CGFloat {
            TitheMeasure.ch(14, face: TitheTypography.Face.bold, size: 32)
        }
        /// `:284` — `max-width:20ch` at Bold 30.
        static var unreadableHeadMeasure: CGFloat {
            TitheMeasure.ch(20, face: TitheTypography.Face.bold, size: 30)
        }
    }
}

#Preview("habQuizValues") { RedesignHabitsScreen(screen: .quizValues(selection: .some)) }
#Preview("habQuizUnanswered") { RedesignHabitsScreen(screen: .quizValues(selection: .none)) }
#Preview("habQuizWeighs") { RedesignHabitsScreen(screen: .quizWeighs) }
#Preview("habQuizPace") { RedesignHabitsScreen(screen: .quizPace) }
#Preview("habProposal") { RedesignHabitsScreen(screen: .proposal) }
#Preview("habView") { RedesignHabitsScreen(screen: .habits(marked: .some)) }
#Preview("habNone") { RedesignHabitsScreen(screen: .habits(marked: .none)) }
#Preview("habAdd") { RedesignHabitsScreen(screen: .addLibrary) }
#Preview("habCustom") { RedesignHabitsScreen(screen: .custom) }
