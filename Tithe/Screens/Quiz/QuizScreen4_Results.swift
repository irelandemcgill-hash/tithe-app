import SwiftUI

// MARK: - Quiz Screen 4 — Results
// Shows recommended habits. User can toggle individual habits before confirming.
// Voice: calm, assured. "Your habits." Not "Great choices!"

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

                // Headline
                Text("Your habits.")
                    .font(TitheTypography.headlineMedium)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)

                Spacer().frame(height: 8)

                // Subtitle
                Text("Based on what you told us. Add more anytime.")
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.cream.opacity(TitheOpacity.half))

                Spacer().frame(height: 32)

                // Habit list
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach(viewModel.recommendedHabits) { habit in
                            habitRow(habit)
                        }
                    }
                    .padding(.horizontal, 32)
                }

                Spacer()

                // CTA
                TitheContinueButton(title: "Start") {
                    onConfirm()
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
                .opacity(viewModel.confirmedHabits.isEmpty ? 0.3 : 1.0)
                .disabled(viewModel.confirmedHabits.isEmpty)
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

    // MARK: - Habit Row

    private func habitRow(_ habit: CuratedHabit) -> some View {
        let isIncluded = !viewModel.deselectedHabitIDs.contains(habit.id)

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if isIncluded {
                viewModel.deselectedHabitIDs.insert(habit.id)
            } else {
                viewModel.deselectedHabitIDs.remove(habit.id)
            }
        } label: {
            HStack(spacing: 14) {
                Image(systemName: habit.category.systemImage)
                    .font(.system(size: 14))
                    .foregroundColor(isIncluded ? TitheColors.espressoDeep : TitheColors.cream.opacity(TitheOpacity.disabled))
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(TitheTypography.bodySmall)
                    if let desc = habit.description {
                        Text(desc)
                            .font(TitheTypography.captionLarge)
                            .opacity(TitheOpacity.heavy)
                    }
                }
                .foregroundColor(isIncluded ? TitheColors.espressoDeep : TitheColors.cream.opacity(TitheOpacity.half))

                Spacer()

                Image(systemName: isIncluded ? "checkmark" : "")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(TitheColors.espressoDeep)
                    .frame(width: 20)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(isIncluded ? TitheColors.interactive : .clear)
            .overlay(
                RoundedRectangle(cornerRadius: TitheRadius.none)
                    .strokeBorder(
                        isIncluded ? TitheColors.interactive : TitheColors.cream.opacity(0.25),
                        lineWidth: 1
                    )
            )
        }
        .accessibilityLabel(habit.name)
        .accessibilityValue(isIncluded ? "Included" : "Excluded")
        .accessibilityHint("Double tap to \(isIncluded ? "exclude" : "include") this habit")
        .animation(TitheAnimation.motion(TitheAnimation.quick, reduceMotion: reduceMotion), value: isIncluded)
    }
}
