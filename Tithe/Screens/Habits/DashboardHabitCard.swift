import SwiftUI
import SwiftData

// MARK: - Dashboard Habit Card (clarHabits / clarHabitsUnset)
//
// worthy-habits plan Task 9. Near-total content rebuild of what was
// previously a `@Query<SchemaV3.WorthyHabit>` + direct-`ModelContext` card
// pre-dating `HabitsService` (Task 2). This file now reads through
// `HabitsService` exactly like every other Habits screen (`HabitsView.swift`
// header note) — attestation reads only (`activeHabits()`,
// `isCompletedToday(_:)`), one attestation write (`toggleCompletionToday(_:)`
// on row tap), zero measurement. `HabitsService` is injected as
// `@EnvironmentObject` at `TitheApp.swift:589`, already in scope wherever
// this card mounts.
//
// Mount point `AuditHistoryView.swift:194` is UNTOUCHED — that surface is
// TABS-SURFACES-owned; this task only rebuilds the card's own interior.
//
// CHROME — corrected 2026-09-02 (fix round 1, task-9-review.md §B). The
// first pass here read the plan's Step 3 ("20px padding, 20px radius,
// `TitheColors.surface` fill... unchanged card chrome") as a transcription
// slip and kept the PRE-EXISTING Swift chrome instead
// (`moduleCardFill`/`moduleCardBorder` at `TitheRadius.card` = 16) — that
// was a genuine mis-call, not a defensible reading. The plan's numbers are
// an exact transcription of the node (`Tithe Tabs.dc.html:560`:
// `padding:20px; border-radius:20px; background:{{cardBg}}`, `hairline`
// border), and the "design/code wins over plan transcription" precedent
// this ledger cites elsewhere (Tasks 1/3/5) is about the NODE overruling
// the plan — not old Swift code (sized for the discarded progress-ring
// design this task's own content rebuild replaces) overruling it. Applying
// that precedent to let old code win was backwards; the review caught it.
//
// Corrected chrome, hex-verified against the node (not just the review's
// named candidate — see below): `TitheRadius.lg` (= 20,
// `TitheDesignSystem.swift:1372`) for the radius; fill/border from the
// node's `cardBg`/`hairline` (`Tithe Tabs.dc.html:1009,1021`: `cardBg`
// `#F1F1EB` light / `#241A18` dark; `hairline` `rgba(43,31,20,0.14)` light
// / `rgba(245,241,234,0.15)` dark).
//
// One further correction to the review's own recommendation, made
// honestly rather than complied with blindly: the review names
// `TitheColors.surface` as the fill token, but `TitheColors.surface`
// (`TitheDesignSystem.swift:110-116`) is `#F1F1EB` light / **`#2D2824`**
// dark — the light value matches the node's `cardBg` exactly, the dark
// value does not (`#2D2824` ≠ `#241A18`). The token that matches the
// node's `cardBg` exactly in BOTH grounds is `TitheColors.Habits.sheetBg`
// (`TitheDesignSystem.swift:1770-1776`: `#241A18` dark / `#F1F1EB` light),
// used here instead — which also keeps this file's already-established
// "every other token routes through `TitheColors.Habits`" consistency
// (Task 1's "no second design system" ruling, already applied to every
// interior token below). The border uses `TitheColors.Habits.hair`
// (ink @ 0.15 dark / 0.14 light — ink itself is `#F5F1EA`/`#2B1F14`,
// matching the node's hairline rgb values exactly), same reasoning.
// Pinned by `DashboardHabitCardTests.test_cardChromeMatchesNode` (source
// scan; mutant: reverting the radius to `TitheRadius.card` kills the pin).
//
// Node: `Tithe Tabs.dc.html`:560-589 (the actual rendered card — lives in
// the TABS-owned Clarity-tab file, not `Tithe Habits.dc.html`, since this
// card is the Clarity shell's own dashboard module) + WORTHY_HABITS.md
// §5.01. Interior tokens route through the adaptive `TitheColors.Habits`
// namespace (Task 1's ruling: "no second design system") — `ink`/
// `inkFaint`/`inkFaintest`/`rail`/`accent`/`accentInk` map 1:1 onto the
// node's own `ink`/`inkFaint`/`inkFaintest`/`plainRail`/accent vocabulary.
// The node's link color `inkSoft` (ink @ 0.80/0.78) has no equivalent token
// in `TitheColors.Habits` (only `inkFaint` at 0.70/0.68 exists) — `inkFaint`
// is used for the two quiet links below rather than inventing a new token,
// same "reuse what exists" discipline.
//
// `clarHabitsUnset` gate: `activeHabits.isEmpty && !hasCompletedQuiz`
// (WORTHY_HABITS.md §5.01's empty-variant clause, node line 565's
// `habitsUnset` flag). A genuinely separate edge the plan's own 3-line gate
// description doesn't spell out — habits ever chosen, quiz taken, but the
// register is now empty again (every habit later removed) — falls to
// NEITHER documented variant (`clarHabits`/`clarHabitsUnset` are the only
// two the node defines for Phase 1); this file follows the pre-existing
// convention already established by this exact file before the rebuild
// (`if !activeHabits.isEmpty { cardContent }`) and the design law README.md
// states plainly ("Empty modules disappear"): the card renders nothing in
// that one edge case rather than fabricate a third undocumented variant.
//
// `clarHabitsBound` (§5.01's third variant, footnote swap only) is
// Phase-2 gated (R-H1 + Task 12b, `HabitsService.isBound()` always `false`
// today) — no branch for it here; the seam is this file's own structure
// (`footnote` computed once, ready to swap on `habitsService.isBound()`
// once Task 16 wires it, per the controller's Ruling on T9↔T16 in the
// ledger).
//
// Unreadable boundary (Task 9's own addition, tracing Task 6's
// `HabitsView.displayState` pattern): `HabitsService.loadFailed` is checked
// FIRST, ahead of the unset gate — see `RenderState`/`renderState` below.
// No dedicated `habUnreadable` visual exists for this card in the node, so
// the safe behavior is to render nothing rather than either lie that the
// member never engaged or show data that could not actually be read.

struct DashboardHabitCard: View {
    @EnvironmentObject private var habitsService: HabitsService
    @Query private var quizResponses: [SchemaV3.HabitQuizResponse]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showValuesQuiz = false
    /// Bumped after every row tap — `HabitsService` is a pull-based register
    /// (no `@Published` cache of completions, same as `HabitsView`'s own
    /// `completionTick`), so nothing else tells SwiftUI to re-render after
    /// a toggle mutates the store.
    @State private var completionTick = 0

    var body: some View {
        let habits = habitsService.activeHabits()
        // `loadFailed` is a side effect of the `activeHabits()` call just
        // above (see `HabitsService.loadFailed`'s own header note) — read it
        // AFTER, same ordering `HabitsView.body` uses.
        let state = Self.renderState(
            isUnreadable: habitsService.loadFailed,
            activeHabitsCount: habits.count,
            hasCompletedQuiz: !quizResponses.isEmpty
        )

        switch state {
        case .hidden:
            EmptyView()
        case .unset:
            cardShell { unsetContent }
        case .populated:
            cardShell { populatedContent(habits: habits) }
        }
    }

    // MARK: - Card Shell (chrome per the node — see header note)

    private func cardShell<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            content()
        }
        .padding(20)
        .background(cardBackground)
        .fullScreenCover(isPresented: $showValuesQuiz) {
            ValuesQuizContainerView()
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: TitheRadius.lg)
            .fill(TitheColors.Habits.sheetBg)
            .overlay(
                RoundedRectangle(cornerRadius: TitheRadius.lg)
                    .strokeBorder(TitheColors.Habits.hair, lineWidth: 1)
            )
    }

    // MARK: - Header (shared by both variants)

    private func header(marked: Int, total: Int, isUnset: Bool) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(CopyBank.ClarHabits.title)
                .font(TitheTypography.ctaMedium)
                .foregroundColor(TitheColors.Habits.ink)

            Spacer()

            if let countText = Self.headerCountText(isUnset: isUnset, marked: marked, total: total) {
                Text(countText)
                    .font(TitheTypography.labelXSmall)
                    .foregroundColor(TitheColors.Habits.inkFaintest)
                    .monospacedDigit()
            }
        }
    }

    // MARK: - clarHabitsUnset

    private var unsetContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            header(marked: 0, total: 0, isUnset: true)

            Text(CopyBank.ClarHabits.unsetBody)
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.Habits.inkFaint)
                .frame(maxWidth: 260, alignment: .leading)
                .padding(.top, 10)

            quietLink(CopyBank.ClarHabits.unsetLink) {
                showValuesQuiz = true
            }
            .padding(.top, 14)
        }
    }

    // MARK: - clarHabits (populated)

    private func populatedContent(habits: [HabitRecord]) -> some View {
        let marked = habits.filter { habitsService.isCompletedToday($0.id) }.count

        return VStack(alignment: .leading, spacing: 0) {
            header(marked: marked, total: habits.count, isUnset: false)

            VStack(alignment: .leading, spacing: 0) {
                ForEach(habits) { habit in
                    habitRow(habit)
                }
            }
            .padding(.top, 8)

            Text(CopyBank.ClarHabits.footnote)
                .font(TitheTypography.labelXSmall)
                .foregroundColor(TitheColors.Habits.inkFaintest)
                .padding(.top, 12)

            NavigationLink(destination: HabitsView()) {
                linkLabel(CopyBank.ClarHabits.allHabitsLink)
            }
            .padding(.top, 12)
        }
    }

    private func habitRow(_ habit: HabitRecord) -> some View {
        let done = habitsService.isCompletedToday(habit.id)

        return Button {
            TitheHaptics.tap()
            withAnimation(TitheAnimation.motion(TitheAnimation.default, reduceMotion: reduceMotion)) {
                habitsService.toggleCompletionToday(habit.id)
                completionTick += 1
            }
        } label: {
            HStack(spacing: 13) {
                ZStack {
                    Circle()
                        .fill(done ? TitheColors.Habits.accent : Color.clear)
                    Circle()
                        .strokeBorder(TitheColors.Habits.rail, lineWidth: done ? 0 : 1.5)

                    if done {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(TitheColors.Habits.accentInk)
                    }
                }
                .frame(width: 26, height: 26)

                Text(habit.name)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(done ? TitheColors.Habits.inkFaintest : TitheColors.Habits.ink)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 11)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(habit.name)
        .accessibilityValue(done ? "Marked" : "Not marked")
        .accessibilityHint(done ? "Double tap to unmark" : "Double tap to mark")
    }

    // MARK: - Quiet links (§5.01: "All habits" / "Take the values quiz")

    private func quietLink(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            linkLabel(title)
        }
        .buttonStyle(.plain)
    }

    private func linkLabel(_ title: String) -> some View {
        HStack(spacing: 7) {
            Text(title)
                .font(TitheTypography.labelMedium)
                .foregroundColor(TitheColors.Habits.inkFaint)

            Image(systemName: "arrow.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(TitheColors.Habits.inkFaint)
        }
    }

    // MARK: - Pure helpers (directly testable — same discipline as
    // `HabitsView.displayState`/`todayCountText`)

    /// Same three-way shape as `HabitsView.DisplayState`, adapted for this
    /// card (no dedicated `habUnreadable` visual exists for `clarHabits` —
    /// the node defines only the populated and unset variants — so the
    /// safe, non-misleading choice when the register can't be read is to
    /// render nothing, same as this file's pre-existing "hide when nothing
    /// to show" convention, rather than either lie that the member never
    /// engaged (`.unset`) or show stale/empty rows as if they were real
    /// (`.populated`)).
    enum RenderState: Equatable {
        case hidden
        case unset
        case populated
    }

    /// Unreadable outranks everything else — same rule
    /// `HabitsView.displayState`/`LedgerView.displayState`/
    /// `ScheduleMonthView.displayState` already enforce for their own
    /// registers (§7: "Empty and unreadable are different states and must
    /// never collapse into one another"). A corrupted store also decodes to
    /// zero active habits, so checking `isUnreadable` FIRST is what stops a
    /// member with real, unreadable habits from being shown the
    /// never-engaged invitation. Mutant: dropping this check first (falling
    /// through to `isUnset` instead) renders `.unset` for an unreadable
    /// register whenever the quiz was never taken — caught by
    /// `DashboardHabitCardTests.test_unreadableOutranksUnset`.
    static func renderState(isUnreadable: Bool, activeHabitsCount: Int, hasCompletedQuiz: Bool) -> RenderState {
        if isUnreadable { return .hidden }
        if isUnset(activeHabitsCount: activeHabitsCount, hasCompletedQuiz: hasCompletedQuiz) { return .unset }
        return activeHabitsCount == 0 ? .hidden : .populated
    }

    /// `clarHabitsUnset` gate (§5.01, node line 565's `habitsUnset` flag):
    /// nothing ever chosen AND the values quiz was never completed.
    static func isUnset(activeHabitsCount: Int, hasCompletedQuiz: Bool) -> Bool {
        activeHabitsCount == 0 && !hasCompletedQuiz
    }

    /// Header count text — `nil` (rendered as no view at all, not an empty
    /// string) in the unset variant, per §5.01: "no count at all in the
    /// header (not '0', not 'Not set up')." Mutant: dropping the `isUnset`
    /// check produces "0 of 5" for a brand-new member — caught by
    /// `DashboardHabitCardTests.test_unsetHeaderNeverRendersZeroCount`.
    static func headerCountText(isUnset: Bool, marked: Int, total: Int) -> String? {
        guard !isUnset else { return nil }
        return String(format: CopyBank.ClarHabits.countFormat, marked, total)
    }
}
