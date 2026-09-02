import SwiftUI

// MARK: - Quiz Screen 1 — What Matters
// Multi-select from 7 HabitCategory options. Any nonzero selection proceeds
// (WORTHY_HABITS.md §5.02/§5.10 — worthy-habits plan Task 3; the shipped 2-4
// cap was a recon conflict, resolved to the design authority).
// Pattern: Screen5_Intent pill pattern. Voice: introspective, not configurational.

struct QuizScreen1_WhatMatters: View {
    @ObservedObject var viewModel: QuizViewModel
    var onContinue: () -> Void

    var body: some View {
        TitheOnboardingScreen {
            // Progress
            quizProgress(step: 1, of: 4)

            Spacer().frame(height: 60)

            // Headline (habQuizValues §5.02, verbatim). AX5 fix (Task 11 gate
            // walk finding): without fixedSize this Text truncated to "What
            // matter…" at accessibility-XXXL instead of wrapping — every
            // other headline in this flow (SessionCompleteView, HabitCustom
            // View) already carries this modifier; this one was missing it.
            Text(CopyBank.HabitsQuiz.valuesHeadline)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: 8)

            // Subtitle (habQuizValues §5.02, verbatim — "any," no cap)
            Text(CopyBank.HabitsQuiz.valuesSub)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.half))

            Spacer().frame(height: 32)

            // Category pills — no selection cap (habQuizValues §5.02).
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(HabitCategory.allCases, id: \.self) { category in
                        let isSelected = viewModel.selectedCategories.contains(category)
                        TitheSelectionPill(
                            isSelected: isSelected,
                            action: {
                                if isSelected {
                                    viewModel.selectedCategories.remove(category)
                                } else {
                                    viewModel.selectedCategories.insert(category)
                                }
                            }
                        ) {
                            HStack(spacing: 12) {
                                Image(systemName: category.systemImage)
                                    .font(TitheTypography.iconInline)
                                Text(category.displayName)
                                    .font(TitheTypography.bodySmall)
                            }
                        }
                    }
                }
                .padding(.horizontal, 32)
            }

            Spacer()

            // habQuizUnanswered (§5.10): inert-CTA footnote, only while nothing
            // is selected — the CTA's own opacity/disabled state already reads
            // `canProceedFromWhatMatters` below.
            //
            // Plan correction, 2026-08-31 (Task 3 implementation): the plan's
            // own snippet specified `TitheColors.Habits.inkQuiet` here, but
            // this screen's chrome is `TitheOnboardingScreen`, which is
            // genuinely fixed-dark (`TitheColors.espressoDeep`, not the
            // adaptive `TitheColors.Habits.ground` — see that wrapper's own
            // header comment and `TitheColors.espressoDeep`'s literal hex).
            // `TitheColors.Habits.inkQuiet` is adaptive: under system light
            // mode it resolves to dark espresso ink, which on this
            // never-changes-with-appearance dark ground would be
            // near-invisible — the exact contrast bug the adaptive namespace
            // exists to prevent, inverted by pairing it with the wrong
            // ground. `TitheDark.inkQuiet` is the token Task 1 built for
            // precisely this case (its own header: "FIXED, non-adaptive
            // palette for screens that are ESPRESSO-only"), same alpha (ink
            // @ 0.55), correct family for this screen's actual background.
            if !viewModel.canProceedFromWhatMatters {
                Text(CopyBank.HabitsQuiz.unansweredFootnote)
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheDark.inkQuiet)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
            }

            // CTA
            TitheContinueButton(title: "Continue") {
                onContinue()
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
            .opacity(viewModel.canProceedFromWhatMatters ? 1.0 : 0.3)
            .disabled(!viewModel.canProceedFromWhatMatters)
            .animation(TitheAnimation.default, value: viewModel.canProceedFromWhatMatters)
        }
        .navigationBarBackButtonHidden(true)
    }
}

// MARK: - Shared Quiz Progress Bar

func quizProgress(step: Int, of total: Int) -> some View {
    GeometryReader { geo in
        ZStack(alignment: .leading) {
            Rectangle()
                .fill(TitheColors.cream.opacity(0.1))
                .frame(height: 2)

            Rectangle()
                .fill(TitheColors.interactive)
                .frame(width: geo.size.width * CGFloat(step) / CGFloat(total), height: 2)
                .animation(TitheAnimation.subtle, value: step)
        }
    }
    .frame(height: 2)
    .padding(.horizontal, 32)
    .padding(.top, 16)
    // One VoiceOver element for the whole bar; bare Rectangles say nothing.
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("Step \(step) of \(total)")
}
