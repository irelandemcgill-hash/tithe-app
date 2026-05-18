import SwiftUI

// MARK: - Quiz Screen 1 — What Matters
// Multi-select from 7 HabitCategory options. 2-4 selections required.
// Pattern: Screen5_Intent pill pattern. Voice: introspective, not configurational.

struct QuizScreen1_WhatMatters: View {
    @ObservedObject var viewModel: QuizViewModel
    var onContinue: () -> Void

    @State private var contentVisible = false

    var body: some View {
        ZStack {
            TitheColors.onboardingDark.ignoresSafeArea()

            VStack(spacing: 0) {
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
                    .foregroundColor(TitheColors.cream.opacity(0.5))

                Spacer().frame(height: 32)

                // Category pills
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach(HabitCategory.allCases, id: \.self) { category in
                            categoryPill(category)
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
                .animation(.easeInOut(duration: 0.2), value: viewModel.canProceedFromWhatMatters)
            }
            .opacity(contentVisible ? 1 : 0)
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                contentVisible = true
            }
        }
    }

    // MARK: - Category Pill

    private func categoryPill(_ category: HabitCategory) -> some View {
        let isSelected = viewModel.selectedCategories.contains(category)
        let atLimit = viewModel.selectedCategories.count >= 4

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if isSelected {
                viewModel.selectedCategories.remove(category)
            } else if !atLimit {
                viewModel.selectedCategories.insert(category)
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: category.systemImage)
                    .font(.system(size: 16))
                Text(category.displayName)
                    .font(TitheTypography.bodySmall)
            }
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
        .opacity(!isSelected && atLimit ? 0.4 : 1.0)
        .disabled(!isSelected && atLimit)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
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
                .fill(TitheColors.chartreuse)
                .frame(width: geo.size.width * CGFloat(step) / CGFloat(total), height: 2)
                .animation(.easeInOut(duration: 0.3), value: step)
        }
    }
    .frame(height: 2)
    .padding(.horizontal, 32)
    .padding(.top, 16)
}
