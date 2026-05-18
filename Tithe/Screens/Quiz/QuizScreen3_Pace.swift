import SwiftUI

// MARK: - Quiz Screen 3 — Pace
// Single-select: gentle / moderate / ambitious.
// Pattern: Screen11_FitnessConfig pill pattern. Voice: calm, permissive.

struct QuizScreen3_Pace: View {
    @ObservedObject var viewModel: QuizViewModel
    var onContinue: () -> Void

    @State private var contentVisible = false

    var body: some View {
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            VStack(spacing: 0) {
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
                    .foregroundColor(TitheColors.cream.opacity(0.5))

                Spacer().frame(height: 48)

                // Pace options
                VStack(spacing: 16) {
                    ForEach(PacePreference.allCases) { pace in
                        pacePill(pace)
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
            .opacity(contentVisible ? 1 : 0)
        }
        .navigationBarBackButtonHidden(false)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                contentVisible = true
            }
        }
    }

    // MARK: - Pace Pill

    private func pacePill(_ pace: PacePreference) -> some View {
        let isSelected = viewModel.pacePreference == pace

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            viewModel.pacePreference = pace
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(pace.displayLabel)
                    .font(TitheTypography.bodyMedium)
                Text(pace.subtitle)
                    .font(TitheTypography.captionLarge)
                    .opacity(0.7)
            }
            .foregroundColor(isSelected ? TitheColors.onboardingDark : TitheColors.cream.opacity(0.7))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(isSelected ? TitheColors.chartreuse : .clear)
            .overlay(
                RoundedRectangle(cornerRadius: 0)
                    .strokeBorder(
                        isSelected ? TitheColors.chartreuse : TitheColors.cream.opacity(0.25),
                        lineWidth: 1
                    )
            )
        }
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}
