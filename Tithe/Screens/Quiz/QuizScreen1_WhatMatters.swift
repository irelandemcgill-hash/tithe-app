import SwiftUI

// MARK: - Quiz Screen 1 — What Matters
// Multi-select from 7 HabitCategory options. 2-4 selections required.
// Pattern: Screen5_Intent pill pattern. Voice: introspective, not configurational.

struct QuizScreen1_WhatMatters: View {
    @ObservedObject var viewModel: QuizViewModel
    var onContinue: () -> Void

    var body: some View {
        TitheOnboardingScreen {
            // Progress
            quizProgress(step: 1, of: 4)

            Spacer().frame(height: 60)

            // Headline
            Text("What matters to you?")
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
                .lineSpacing(6)

            Spacer().frame(height: 8)

            // Subtitle
            Text("Choose 2 to 4.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.half))

            Spacer().frame(height: 32)

            // Category pills
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    let atLimit = viewModel.selectedCategories.count >= 4
                    ForEach(HabitCategory.allCases, id: \.self) { category in
                        let isSelected = viewModel.selectedCategories.contains(category)
                        TitheSelectionPill(
                            isSelected: isSelected,
                            isDisabled: !isSelected && atLimit,
                            action: {
                                if isSelected {
                                    viewModel.selectedCategories.remove(category)
                                } else if !atLimit {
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
