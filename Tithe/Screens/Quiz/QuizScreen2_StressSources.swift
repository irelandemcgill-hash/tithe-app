import SwiftUI

// MARK: - Quiz Screen 2 — Stress Sources
// Multi-select from 7 StressSource options. At least 1 required.
// Pattern: Screen5_Intent pill pattern. Voice: direct, no clinical language.

struct QuizScreen2_StressSources: View {
    @ObservedObject var viewModel: QuizViewModel
    var onContinue: () -> Void

    @State private var contentVisible = false

    var body: some View {
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress
                quizProgress(step: 2, of: 4)

                Spacer().frame(height: 60)

                // Headline
                Text("Where does the weight land?")
                    .font(TitheTypography.headlineMedium)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)

                Spacer().frame(height: 8)

                // Subtitle
                Text("Select all that apply.")
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.cream.opacity(0.5))

                Spacer().frame(height: 32)

                // Stress pills
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach(StressSource.allCases) { source in
                            stressPill(source)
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
                .animation(.easeInOut(duration: 0.2), value: viewModel.canProceedFromStressSources)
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

    // MARK: - Stress Pill

    private func stressPill(_ source: StressSource) -> some View {
        let isSelected = viewModel.selectedStressSources.contains(source)

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if isSelected {
                viewModel.selectedStressSources.remove(source)
            } else {
                viewModel.selectedStressSources.insert(source)
            }
        } label: {
            Text(source.displayLabel)
                .font(TitheTypography.bodySmall)
                .foregroundColor(isSelected ? TitheColors.onboardingDark : TitheColors.cream.opacity(0.7))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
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
