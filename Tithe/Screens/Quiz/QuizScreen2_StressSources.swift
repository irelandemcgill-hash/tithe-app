import SwiftUI

// MARK: - Quiz Screen 2 — Stress Sources
// Multi-select from 7 StressSource options. At least 1 required — not gated
// the same way as Q1 (WORTHY_HABITS.md §5.10: "Questions 2 and 3 are not
// gated" past their own minimum; Q2's own minimum is nonzero, unchanged).
// Pattern: Screen5_Intent pill pattern. Voice: direct, no clinical language.

struct QuizScreen2_StressSources: View {
    @ObservedObject var viewModel: QuizViewModel
    var onContinue: () -> Void

    var body: some View {
        TitheOnboardingScreen {
            // Progress
            quizProgress(step: 2, of: 4)

            Spacer().frame(height: 60)

            // Headline (habQuizWeighs §5.03, verbatim)
            Text(CopyBank.HabitsQuiz.weighsHeadline)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)

            Spacer().frame(height: 8)

            // Subtitle (habQuizWeighs §5.03, verbatim)
            Text(CopyBank.HabitsQuiz.weighsSub)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.half))

            Spacer().frame(height: 32)

            // Stress pills
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(StressSource.allCases) { source in
                        TitheSelectionPill(
                            isSelected: viewModel.selectedStressSources.contains(source),
                            action: {
                                if viewModel.selectedStressSources.contains(source) {
                                    viewModel.selectedStressSources.remove(source)
                                } else {
                                    viewModel.selectedStressSources.insert(source)
                                }
                            }
                        ) {
                            Text(source.displayLabel)
                                .font(TitheTypography.bodySmall)
                        }
                    }
                }
                .padding(.horizontal, 32)
            }

            Spacer()

            // CTA
            TitheContinueButton(title: "Continue") {
                onContinue()
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
            .opacity(viewModel.canProceedFromStressSources ? 1.0 : 0.3)
            .disabled(!viewModel.canProceedFromStressSources)
            .animation(TitheAnimation.default, value: viewModel.canProceedFromStressSources)
        }
        .navigationBarBackButtonHidden(false)
    }
}
