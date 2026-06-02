import SwiftUI

// MARK: - Quiz Screen 3 — Pace
// Single-select: gentle / moderate / ambitious.
// Pattern: Screen11_FitnessConfig pill pattern. Voice: calm, permissive.

struct QuizScreen3_Pace: View {
    @ObservedObject var viewModel: QuizViewModel
    var onContinue: () -> Void

    var body: some View {
        TitheOnboardingScreen {
            // Progress
            quizProgress(step: 3, of: 4)

            Spacer().frame(height: 100)

            // Headline
            Text("What pace feels right?")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)

            Spacer().frame(height: 8)

            // Subtitle
            Text("You can always change this.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.half))

            Spacer().frame(height: 48)

            // Pace options
            VStack(spacing: 16) {
                ForEach(PacePreference.allCases) { pace in
                    TitheSelectionPill(
                        isSelected: viewModel.pacePreference == pace,
                        action: { viewModel.pacePreference = pace }
                    ) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(pace.displayLabel)
                                .font(TitheTypography.bodyMedium)
                            Text(pace.subtitle)
                                .font(TitheTypography.captionLarge)
                                .opacity(TitheOpacity.strong)
                        }
                    }
                }
            }
            .padding(.horizontal, 32)

            Spacer()

            // CTA
            TitheContinueButton(title: "Continue") {
                onContinue()
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
        }
        .navigationBarBackButtonHidden(false)
    }
}
