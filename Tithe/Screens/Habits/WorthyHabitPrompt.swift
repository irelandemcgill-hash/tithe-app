import SwiftUI
import SwiftData

// MARK: - Worthy Habit Prompt
// "Do something worthy" prompt shown on SessionCompleteView.
// Suggests 2-3 habits relevant to the current moment.
// Voice: calm invitation, not obligation. "You have time. Here's something worthy."

struct WorthyHabitPrompt: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<SchemaV3.WorthyHabit> { $0.isActive == true })
    private var activeHabits: [SchemaV3.WorthyHabit]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var completedIDs: Set<UUID> = []

    var body: some View {
        let suggestions = suggestedHabits
        if !suggestions.isEmpty {
            VStack(spacing: 16) {
                Text("Do something worthy.")
                    .font(TitheTypography.subtitleLarge)
                    .foregroundColor(TitheColors.immersiveText.opacity(TitheOpacity.strong))

                VStack(spacing: 8) {
                    ForEach(suggestions) { habit in
                        habitSuggestionRow(habit)
                    }
                }
            }
            .padding(.horizontal, 8)
            .transition(.opacity)
        }
    }

    // MARK: - Suggestions

    /// Returns up to 3 uncompleted habits, prioritizing variety across categories.
    private var suggestedHabits: [SchemaV3.WorthyHabit] {
        let uncompleted = activeHabits.filter { !$0.isCompletedToday && !completedIDs.contains($0.id) }
        guard !uncompleted.isEmpty else { return [] }

        // Pick 1 per category, up to 3
        var picked: [SchemaV3.WorthyHabit] = []
        var seenCategories: Set<String> = []

        for habit in uncompleted {
            if !seenCategories.contains(habit.categoryRawValue) {
                picked.append(habit)
                seenCategories.insert(habit.categoryRawValue)
                if picked.count >= 3 { break }
            }
        }

        // If fewer than 2, fill from remaining
        if picked.count < 2 {
            for habit in uncompleted where !picked.contains(where: { $0.id == habit.id }) {
                picked.append(habit)
                if picked.count >= 3 { break }
            }
        }

        return picked
    }

    // MARK: - Suggestion Row

    private func habitSuggestionRow(_ habit: SchemaV3.WorthyHabit) -> some View {
        let justCompleted = completedIDs.contains(habit.id)

        return Button {
            guard !justCompleted else { return }
            TitheHaptics.tap()
            let completion = SchemaV3.HabitCompletion()
            completion.habit = habit
            modelContext.insert(completion)
            do {
                try modelContext.save()
                withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                    completedIDs.insert(habit.id)
                }
            } catch {
                modelContext.delete(completion)
                TitheLog.general.error("Habit completion save failed: \(error.localizedDescription)")
            }
        } label: {
            HStack(spacing: 14) {
                Image(systemName: habit.category.systemImage)
                    .font(.system(size: 14, weight: .light))
                    .foregroundColor(justCompleted ? TitheColors.interactive : TitheColors.immersiveSubtle)
                    .frame(width: 20)

                Text(habit.name)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(justCompleted ? TitheColors.immersiveSubtle : TitheColors.immersiveText)
                    .strikethrough(justCompleted, color: TitheColors.immersiveSubtle.opacity(TitheOpacity.half))
                    .frame(maxWidth: .infinity, alignment: .leading)

                if justCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(TitheColors.interactive)
                } else {
                    Circle()
                        .strokeBorder(TitheColors.immersiveSubtle.opacity(TitheOpacity.medium), lineWidth: 1)
                        .frame(width: 20, height: 20)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(TitheColors.immersiveSurface)
            )
        }
        .disabled(justCompleted)
    }
}
