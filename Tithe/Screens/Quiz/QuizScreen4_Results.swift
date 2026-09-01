import SwiftUI

// MARK: - Quiz Screen 4 — Proposal (habProposal, WORTHY_HABITS.md §5.05)
//
// Eyebrow "From your answers", headline follows the chosen pace's habit
// count. Each row carries a category sub-eyebrow, the habit label, and a
// quiet "Swap" button that cycles that row through the curated alternates
// for ITS OWN category only (`Tithe Habits.dc.html` lines 526-530's
// `propRows`/`swap`: per-row, scoped to that row's `r.alts`, no cross-row or
// cross-category awareness) — never a re-run of stress relevance or any
// other signal. This is the attestation-only invariant applied to mapping,
// not just persistence: the proposal maps ANSWERS to SUGGESTIONS and never
// measures anything, so swap only re-indexes within the answer's own
// category slice.
//
// The node has no per-row include/exclude affordance (only Swap) and its
// CTA is never gated on this screen (`Tithe Habits.dc.html` line 499-501's
// `ctaBg`/`quizBlocked` is scoped to `isValues` only — see QuizScreen3_Pace's
// header note for the same precedent). `QuizViewModel.confirmedHabits`/
// `.deselectedHabitIDs` stay in place (out of this task's file scope, and
// still exercised by `QuizViewModelTests`/`saveResults`) but this screen no
// longer drives them — `deselectedHabitIDs` simply stays empty from this
// screen's own interactions, so `confirmedHabits` continues to equal
// `recommendedHabits` for persistence.
//
// Voice: calm, assured. "habits, proposed." Not "Great choices!"

struct QuizScreen4_Results: View {
    @ObservedObject var viewModel: QuizViewModel
    var onConfirm: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var contentVisible = false

    var body: some View {
        ZStack {
            TitheColors.espressoDeep.ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress
                quizProgress(step: 4, of: 4)

                Spacer().frame(height: 60)

                // Eyebrow (habProposal §5.05, verbatim)
                Text(CopyBank.HabitsQuiz.proposalEyebrow)
                    .font(TitheTypography.captionLarge)
                    .tracking(2)
                    .textCase(.uppercase)
                    .foregroundColor(TitheDark.ink62)
                    .multilineTextAlignment(.center)
                    .accessibilityHidden(true)

                Spacer().frame(height: 14)

                // Headline — count follows the chosen pace (§5.05).
                Text(CopyBank.HabitsQuiz.proposalHeadline(count: viewModel.pacePreference.habitCount))
                    .font(TitheTypography.headlineMedium)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)

                Spacer().frame(height: 8)

                // Subtitle (habProposal §5.05, verbatim)
                Text(CopyBank.HabitsQuiz.proposalSub)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.cream.opacity(TitheOpacity.half))

                Spacer().frame(height: 32)

                // Proposal rows
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach(viewModel.recommendedHabits) { habit in
                            proposalRow(habit)
                        }
                    }
                    .padding(.horizontal, 32)
                }

                Spacer()

                // habProposal footnote (§5.05, verbatim).
                Text(CopyBank.HabitsQuiz.proposalFootnote)
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheDark.inkQuiet)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.top, 8)

                // CTA — "Keep these" (§5.05). Never gated on this node (see
                // file header); the disabled guard is a defensive no-op for
                // the unreachable zero-recommendation edge case (Q1 already
                // requires a nonzero category selection before any screen
                // downstream of it, including this one, is reachable).
                TitheContinueButton(title: CopyBank.HabitsQuiz.proposalCTA) {
                    onConfirm()
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(viewModel.recommendedHabits.isEmpty ? 0.3 : 1.0)
                .disabled(viewModel.recommendedHabits.isEmpty)
            }
            .opacity(contentVisible ? 1 : 0)
        }
        .navigationBarBackButtonHidden(false)
        .onAppear {
            withAnimation(TitheAnimation.motion(TitheAnimation.entrance.delay(0.2), reduceMotion: reduceMotion)) {
                contentVisible = true
            }
        }
    }

    // MARK: - Proposal Row

    private func proposalRow(_ habit: CuratedHabit) -> some View {
        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                Text(habit.category.displayName)
                    .font(TitheTypography.captionSmall)
                    .tracking(1.5)
                    .textCase(.uppercase)
                    .foregroundColor(TitheDark.inkQuiet)
                Text(habit.name)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheDark.ink)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                TitheHaptics.tap()
                withAnimation(TitheAnimation.motion(TitheAnimation.quick, reduceMotion: reduceMotion)) {
                    swapInPlace(habit)
                }
            } label: {
                Text(CopyBank.HabitsQuiz.swapLabel)
                    .font(TitheTypography.labelSmall)
                    .foregroundColor(TitheDark.ink62)
            }
            .accessibilityLabel("Swap \(habit.name)")
            .accessibilityHint("Double tap to propose a different \(habit.category.displayName.lowercased()) habit")
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 15)
        .background(TitheDark.cellBg)
        .clipShape(RoundedRectangle(cornerRadius: TitheRadius.card))
    }

    /// Replaces `habit` in `viewModel.recommendedHabits` with its next
    /// category-scoped alternate. Mutates in place (not a `static` pure
    /// helper) so the proposal list — and its persisted order — stays
    /// stable at the swapped index.
    private func swapInPlace(_ habit: CuratedHabit) {
        guard let idx = viewModel.recommendedHabits.firstIndex(where: { $0.id == habit.id }) else { return }
        viewModel.recommendedHabits[idx] = Self.swap(current: habit)
    }

    /// Pure re-index within `current`'s own category slice (habProposal
    /// §5.05) — internal, not `private`, so `HabitsQuizCopyTests` can pin it
    /// directly without needing a `QuizViewModel`/SwiftUI host. Mutant:
    /// dropping the `current.category` scoping (cycling the whole library
    /// instead of the row's own category) is caught by
    /// `test_swapStaysWithinCategory`.
    static func swap(current: CuratedHabit) -> CuratedHabit {
        let alternates = CuratedHabit.libraryByCategory[current.category] ?? [current]
        guard let idx = alternates.firstIndex(where: { $0.id == current.id }) else { return current }
        return alternates[(idx + 1) % alternates.count]
    }
}
