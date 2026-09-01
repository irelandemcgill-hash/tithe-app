import SwiftUI

// MARK: - HabitsView (habView, WORTHY_HABITS.md §5.06)
//
// worthy-habits plan Task 5. Reads `HabitsService` (Task 2's value-type
// register) via `@EnvironmentObject` instead of a live `@Query` — the view
// never touches `SchemaV3.WorthyHabit`/`ModelContext` directly. Ground and
// ink are the ADAPTIVE `TitheColors.Habits` palette (not `TitheDark`): this
// screen is pushed as a plain navigation destination, not hosted inside the
// fixed-dark `TitheOnboardingScreen` chrome the quiz screens use, and the
// node itself ships a light variant (`habViewLight`, §5.06) — the precedent
// this plan's ledger recorded after Task 1's review (progress.md: "fixed-dark
// chrome uses TitheDark tokens; adaptive surfaces use TitheColors.Habits").
//
// `habNone`/`habAll` (§5.06's "11"/"12") are NOT separate screens — the
// design source's own prototype logic (`Tithe Habits.dc.html`:790) only
// swaps the `marked` data fed into this SAME markup between zero/all/some;
// there is no habNone- or habAll-specific branch anywhere in the node. Real
// data naturally produces both edges (nothing marked yet / everything
// marked), and per §5.06 there is "no celebration state: completion is not
// celebrated over carrying" — so this file has no special-case rendering for
// either edge, matching the node exactly.
//
// Task 6 adds two MORE states, both genuinely distinct from habNone/habEmpty
// and from each other (§7: "Empty and unreadable are different states and
// must never collapse into one another"):
//   - `habEmpty` — the register itself is empty (no habits ever chosen).
//     Entered for real whenever `habitsService.activeHabits()` returns zero
//     rows AND the fetch that produced them did not fail. Distinct from
//     habNone, where habits exist but none are marked TODAY.
//   - `habUnreadable` — `activeHabits()`'s SwiftData fetch threw. Entered
//     for real (not fabricated) whenever the persistent store cannot be
//     read — the same failure category `ConsequenceStore`/`SessionStore`
//     already guard `Ledger.unreadable`/`Home`'s unreadable hero against,
//     now guarding this register too (`HabitsService.loadFailed`).
// `HabitsView.displayState` below checks unreadable FIRST, same rule
// `LedgerView.displayState`/`ScheduleMonthView.displayState` already
// enforce for their own registers — a corrupted store also decodes to zero
// rows, so a screen that only asked "is it empty" would tell a member with
// real habits on disk that they chose none.
//
// `habViewLight` (§5.06 "15") is NOT a third view branch — the node's own
// state map (`Tithe Prototype.dc.html`:1298) only swaps `ground` to
// `#FAF8F0`; every color reference in this file already goes through the
// adaptive `TitheColors.Habits.*` namespace (Task 1), so the light ground
// renders correctly with no code here at all. Verified structurally, not
// by simulator screenshot (review HIGH, Task 6 fix round 1: the comment
// here previously overclaimed a screenshot that was never taken —
// corrected): zero `TitheDark` references anywhere in this file (`grep -n
// "TitheDark\." HabitsView.swift`), plus `HabitsDesignTokenTests
// .test_inkFaintAdaptsByGround` (Task 1) already pins `TitheColors.Habits
// .inkFaint` at alpha 0.68 under `.light`. No live simulator screenshot has
// been taken (reaching this screen needs the full onboarding/sign-in
// chain, the same blocker Task 5's report recorded) — that walk lands in
// Task 11.
//
// Voice: calm, present. Never "incomplete"/"failed"/"you still owe" — the
// count states the fact and stops (§5.13 voice constraints).

struct HabitsView: View {
    @EnvironmentObject private var habitsService: HabitsService
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var showAddHabit = false
    @State private var showRetakeQuiz = false
    /// Bumped after every row tap. `HabitsService` is a pull-based register
    /// (Task 2's own design — no `@Published` cache of completions), so
    /// nothing else tells SwiftUI to re-render after a toggle mutates the
    /// store. Mutating this `@State` forces `body` to re-run and re-fetch,
    /// independent of whether `body` itself reads the value.
    @State private var completionTick = 0

    var body: some View {
        let habits = habitsService.activeHabits()

        Group {
            switch HabitsView.displayState(loadFailed: habitsService.loadFailed, habitsCount: habits.count) {
            case .unreadable:
                unreadableState
            case .empty:
                emptyState
            case .content:
                ScrollView(showsIndicators: false) {
                    habitsContent(habits: habits)
                        .padding(.horizontal, TitheSpacing.xxxl)
                        .padding(.top, 24)
                        .padding(.bottom, TitheSpacing.bottom)
                }
            }
        }
        .background(TitheColors.Habits.ground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddHabit) {
            AddHabitSheet()
        }
        .fullScreenCover(isPresented: $showRetakeQuiz) {
            ValuesQuizContainerView()
        }
    }

    // MARK: - Display State (static for testability)
    //
    // Same shape as `LedgerView.displayState`/`ScheduleMonthView.displayState`
    // — "unreadable outranks empty" is a rule, not a rendering detail, and a
    // branch that collapsed the two would drop nothing a compiler catches.
    // Mutant: collapsing this to `habitsCount == 0 ? .empty : .content`
    // (dropping the `loadFailed` check) is caught by
    // `HabitsViewTests.test_unreadableOutranksEmpty`.
    enum DisplayState: Equatable {
        case unreadable
        case empty
        case content
    }

    static func displayState(loadFailed: Bool, habitsCount: Int) -> DisplayState {
        if loadFailed { return .unreadable }
        return habitsCount == 0 ? .empty : .content
    }

    // MARK: - habView content (§5.06)

    private func habitsContent(habits: [HabitRecord]) -> some View {
        let total = habits.count
        let marked = total - habitsService.unmarkedTodayCount()

        return VStack(alignment: .leading, spacing: 0) {
            Text(CopyBank.HabitsView.title)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.Habits.ink)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: 10)

            Text(CopyBank.HabitsView.sub)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.Habits.inkFaint)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: 26)

            countBlock(marked: marked, total: total)

            Spacer().frame(height: 20)

            VStack(spacing: 10) {
                ForEach(habits) { habit in
                    habitRow(habit)
                }
            }

            if !habitsService.isBound() {
                Spacer().frame(height: 16)
                invitationRow
            }

            Spacer().frame(height: 14)

            Text(CopyBank.HabitsView.footnote)
                .font(TitheTypography.labelXSmall)
                .foregroundColor(TitheColors.Habits.inkQuiet)

            Spacer().frame(height: 20)

            bottomCTAs
        }
    }

    // MARK: - Count block (§5.06: "2 of 5" / "marked today", baseline-aligned)

    private func countBlock(marked: Int, total: Int) -> some View {
        HStack(alignment: .lastTextBaseline, spacing: 10) {
            Text(Self.todayCountText(marked: marked, total: total))
                .font(TitheTypography.displaySmall)
                .foregroundColor(TitheColors.Habits.ink)
                .monospacedDigit()

            Text(CopyBank.HabitsView.markedTodayCaption)
                .font(TitheTypography.bodyXSmall)
                .foregroundColor(TitheColors.Habits.inkFaintest)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(marked) of \(total) \(CopyBank.HabitsView.markedTodayCaption)")
    }

    /// "N of Total" figure text — a pure static func (not inlined into
    /// `countBlock`) so it can be pinned directly without a SwiftUI host,
    /// same convention as `QuizScreen4.swap`. Mutant: swapping `marked`/
    /// `total` or inverting the subtraction that produces `marked` in
    /// `habitsContent` flips habNone's/habAll's count block — caught by
    /// `HabitsViewTests.test_countBlockReadsZeroOfFiveForHabNone` /
    /// `.test_countBlockReadsFiveOfFiveForHabAll`.
    static func todayCountText(marked: Int, total: Int) -> String {
        "\(marked) of \(total)"
    }

    // MARK: - Habit row (§5.06: 28px circle, label, right-aligned tenure)

    private func habitRow(_ habit: HabitRecord) -> some View {
        let done = habitsService.isCompletedToday(habit.id)
        let days = habitsService.daysActive(habitId: habit.id)

        return Button {
            TitheHaptics.tap()
            withAnimation(TitheAnimation.motion(TitheAnimation.default, reduceMotion: reduceMotion)) {
                habitsService.toggleCompletionToday(habit.id)
                completionTick += 1
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(done ? TitheColors.Habits.accent : Color.clear)
                    Circle()
                        .strokeBorder(TitheColors.Habits.rail, lineWidth: done ? 0 : 1.5)

                    if done {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(TitheColors.Habits.accentInk)
                    }
                }
                .frame(width: 28, height: 28)

                Text(habit.name)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(done ? TitheColors.Habits.inkFaintest : TitheColors.Habits.ink)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(Self.tenureText(days: days))
                    .font(TitheTypography.labelXSmall)
                    .foregroundColor(TitheColors.Habits.inkQuiet)
                    .monospacedDigit()
            }
            .padding(.horizontal, TitheSpacing.lg)
            .padding(.vertical, 15)
            .background(TitheColors.Habits.cellBg)
            .clipShape(RoundedRectangle(cornerRadius: TitheRadius.card))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(habit.name)
        .accessibilityValue(done ? "Marked" : "Not marked")
        .accessibilityHint(done ? "Double tap to unmark" : "Double tap to mark")
    }

    /// "12 days" / "1 day" — pure, directly testable (see `todayCountText`'s
    /// header note for why these render helpers are pulled out as static
    /// funcs).
    static func tenureText(days: Int) -> String {
        days == 1 ? "1 day" : "\(days) days"
    }

    // MARK: - Invitation row, not-bound state (§5.06)
    //
    // `HabitsService.isBound()` always returns `false` in Phase 1 (the
    // `isBindingSchemaLive` guard — HabitsService.swift), so this row always
    // renders. It is deliberately INERT — no `Button`/`NavigationLink`, no
    // tap gesture — because `habBind` does not exist yet.
    // TODO(Phase 2, gated on R-H1): wrap in `NavigationLink(destination:
    // HabBindView())` once Task 14 ships `habBind`. Do not route this to a
    // placeholder screen in the meantime (worthy-habits plan Task 5).
    //
    // Border token: `hair` (design authority, `Tithe Habits.dc.html`:155 —
    // `border:1px solid {{ hair }}`), not the plan's own `rail` transcription
    // — dated correction, same "design authority over plan transcription"
    // precedent Task 1/3 already established for this feature.
    private var invitationRow: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(CopyBank.HabitsView.invitationTitle)
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.Habits.ink)

                Text(CopyBank.HabitsView.invitationSub)
                    .font(TitheTypography.labelXSmall)
                    .foregroundColor(TitheColors.Habits.inkQuiet)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(TitheColors.Habits.inkFaintest)
        }
        .padding(.horizontal, TitheSpacing.xl)
        .padding(.vertical, 15)
        .overlay(
            RoundedRectangle(cornerRadius: TitheRadius.card)
                .strokeBorder(TitheColors.Habits.hair, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }

    // MARK: - Bottom CTAs (§5.06)

    private var bottomCTAs: some View {
        VStack(spacing: 6) {
            Button {
                showAddHabit = true
            } label: {
                Text(CopyBank.HabitsView.addHabitCTA)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.Habits.ink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .overlay(
                        Capsule()
                            .strokeBorder(TitheColors.Habits.rail, lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)

            Button {
                showRetakeQuiz = true
            } label: {
                Text(CopyBank.HabitsView.retakeQuizCTA)
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.Habits.inkFaintest)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Empty State (habEmpty, §5.06/§7; node `Tithe Habits.dc.html`:271-280)
    //
    // Entered for real whenever `habitsService.activeHabits()` returns zero
    // rows without a fetch failure — genuinely nothing chosen, distinct from
    // habNone (habits exist, none marked today; see this file's header
    // note). Bottom-anchored per the node (`justify-content:flex-end`, no
    // icon): content sits at the foot of the column, above where the
    // populated register's CTAs would be. Primary CTA opens the quiz
    // (`doRetake`, same destination `retakeQuizCTA` already uses); secondary
    // opens the library sheet directly (`openAdd`) — the node's own
    // escape hatch for a member who does not want to answer the quiz.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()

            Text(CopyBank.HabitsView.emptyHeadline)
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.Habits.ink)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: 12)

            Text(CopyBank.HabitsView.emptySub)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.Habits.inkFaint)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: 28)

            Button {
                showRetakeQuiz = true
            } label: {
                Text(CopyBank.HabitsView.emptyCTA)
                    .font(TitheTypography.labelLarge)
                    .foregroundColor(TitheColors.Habits.accentInk)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Capsule().fill(TitheColors.Habits.accent))
            }
            .buttonStyle(.plain)

            Button {
                showAddHabit = true
            } label: {
                Text(CopyBank.HabitsView.emptySecondary)
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.Habits.inkFaintest)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
            }
            .buttonStyle(.plain)
            .padding(.top, 6)
        }
        .padding(.horizontal, TitheSpacing.xxxl)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    // MARK: - Unreadable State (habUnreadable, §7; node `Tithe Habits.dc.html`:282-290)
    //
    // Entered for real whenever `HabitsService.activeHabits()`'s underlying
    // SwiftData fetch throws (`HabitsService.swift`'s do/catch), setting
    // `loadFailed`. `displayState` above checks this BEFORE `habitsCount`,
    // so a corrupted store that also decodes to zero rows renders this
    // state, not habEmpty — the two must never collapse (§7).
    //
    // "Try again" is an outline pill (1px `rail`), not the filled accent CTA
    // habEmpty uses — a retry, not an invitation. It forces a fresh
    // `activeHabits()` read by bumping `completionTick`, the same
    // re-render-forcing mechanism the row-toggle path already relies on
    // (`HabitsService` is pull-based with no separate reload entry point).
    private var unreadableState: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()

            Text(CopyBank.HabitsView.unreadableHeadline)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.Habits.ink)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: 12)

            Text(CopyBank.HabitsView.unreadableSub)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.Habits.inkFaint)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: 28)

            Button {
                completionTick += 1
            } label: {
                Text(CopyBank.HabitsView.unreadableRetryCTA)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.Habits.ink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .overlay(
                        Capsule().strokeBorder(TitheColors.Habits.rail, lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityHint("Tries reading your habits again")
        }
        .padding(.horizontal, TitheSpacing.xxxl)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}
