import SwiftUI
import SwiftData

// MARK: - Dashboard Habit Card
// Inline habit rows with checkboxes — replaces progress ring card.
// Matches the research-informed dashboard: restraint, inline completion,
// quiet acknowledgment. "2 of 5 today" — no celebration, no pressure.
// Tapping a row marks it complete. "See all habits" navigates to HabitsView.

struct DashboardHabitCard: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<SchemaV3.WorthyHabit> { $0.isActive == true })
    private var activeHabits: [SchemaV3.WorthyHabit]

    @State private var completedIDs: Set<UUID> = []
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if !activeHabits.isEmpty {
            cardContent
        }
    }

    // MARK: - Card Content

    private var cardContent: some View {
        let completed = activeHabits.filter { $0.isCompletedToday || completedIDs.contains($0.id) }.count
        let total = activeHabits.count

        return VStack(alignment: .leading, spacing: 0) {
            // Header
            cardHeader(completed: completed, total: total)

            // Habit rows (show up to 3)
            habitRows

            // See all link
            seeAllLink
        }
        .padding(20)
        .background(cardBackground)
    }

    // MARK: - Header

    private func cardHeader(completed: Int, total: Int) -> some View {
        HStack {
            Text("Worthy Habits")
                .font(TitheTypography.ctaMedium)
                .foregroundColor(TitheColors.primaryText)

            Spacer()

            Text(habitCountLabel(completed: completed, total: total))
                .font(TitheTypography.bodySmall)
                .foregroundColor(
                    colorScheme == .dark
                        ? TitheColors.skye.opacity(TitheOpacity.strong)
                        : TitheColors.rouge
                )
        }
        .padding(.bottom, 14)
    }

    private func habitCountLabel(completed: Int, total: Int) -> String {
        if completed == total { return "All done today." }
        return "\(completed) of \(total) today"
    }

    // MARK: - Habit Rows

    private var habitRows: some View {
        let visibleHabits = Array(activeHabits.prefix(3))

        return ForEach(visibleHabits) { habit in
            habitRow(habit)
        }
    }

    private func habitRow(_ habit: SchemaV3.WorthyHabit) -> some View {
        let isDone = habit.isCompletedToday || completedIDs.contains(habit.id)

        return Button {
            guard !isDone else { return }
            TitheHaptics.tap()
            let completion = SchemaV3.HabitCompletion()
            completion.habit = habit
            modelContext.insert(completion)
            do {
                try modelContext.save()
                // Optimistic UI only after the save actually landed — a
                // failed save previously still showed the habit as done.
                withAnimation(TitheAnimation.motion(TitheAnimation.subtle, reduceMotion: reduceMotion)) {
                    completedIDs.insert(habit.id)
                }
            } catch {
                modelContext.delete(completion)
                TitheLog.general.error("Habit completion save failed: \(error.localizedDescription)")
            }
        } label: {
            habitRowContent(habit, isDone: isDone)
        }
        .disabled(isDone)
        .buttonStyle(.plain)
        .accessibilityLabel(habit.name)
        .accessibilityValue(isDone ? "Completed" : "Not completed")
        .accessibilityAddTraits(isDone ? .isSelected : [])
        .accessibilityHint(isDone ? "" : "Double tap to mark complete")
    }

    private func habitRowContent(_ habit: SchemaV3.WorthyHabit, isDone: Bool) -> some View {
        HStack(spacing: 12) {
            // Checkbox
            checkbox(isDone: isDone)

            // Habit info
            VStack(alignment: .leading, spacing: 2) {
                Text(habit.name)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(
                        isDone
                            ? TitheColors.secondaryText
                            : TitheColors.primaryText
                    )
                    .strikethrough(isDone, color: TitheColors.secondaryText.opacity(TitheOpacity.half))

                HStack(spacing: 4) {
                    Circle()
                        .fill(categoryColor(habit.category))
                        .frame(width: 5, height: 5)

                    Text(categoryShortName(habit.category))
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText.opacity(isDone ? 0.4 : 0.6))
                }
            }

            Spacer()
        }
        .padding(.vertical, 10)
        .opacity(isDone ? 0.4 : 1)
        .overlay(alignment: .bottom) {
            // Separator between rows (not on last)
            if habit.id != activeHabits.prefix(3).last?.id {
                Rectangle()
                    .fill(
                        colorScheme == .dark
                            ? Color.white.opacity(TitheOpacity.subtle)
                            : Color.black.opacity(TitheOpacity.subtle)
                    )
                    .frame(height: 1)
            }
        }
    }

    // MARK: - Checkbox

    private func checkbox(isDone: Bool) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: TitheRadius.xs)
                .strokeBorder(
                    isDone
                        ? Color.clear
                        : (colorScheme == .dark
                            ? TitheColors.skye.opacity(TitheOpacity.faint)
                            : Color.black.opacity(TitheOpacity.light)),
                    lineWidth: 1.5
                )
                .frame(width: 20, height: 20)

            if isDone {
                RoundedRectangle(cornerRadius: TitheRadius.xs)
                    .fill(colorScheme == .dark ? TitheColors.skye : TitheColors.rouge)
                    .frame(width: 20, height: 20)
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(
                                colorScheme == .dark
                                    ? TitheColors.espressoDeep
                                    : .white
                            )
                    )
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .frame(width: TitheLayout.minTapTarget, height: TitheLayout.minTapTarget)
        .contentShape(Rectangle())
        .animation(TitheAnimation.motion(TitheAnimation.default, reduceMotion: reduceMotion), value: isDone)
        .accessibilityHidden(true)
    }

    // MARK: - See All Link

    private var seeAllLink: some View {
        NavigationLink(destination: HabitsView()) {
            Text("See all habits")
                .font(TitheTypography.bodySmall)
                .foregroundColor(
                    colorScheme == .dark
                        ? TitheColors.skye.opacity(TitheOpacity.heavy)
                        : TitheColors.rouge
                )
                .frame(maxWidth: .infinity)
                .padding(.top, 14)
        }
    }

    // MARK: - Card Background

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(
                colorScheme == .dark
                    ? TitheColors.espressoMid
                    : Color.white.opacity(0.55)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(
                        colorScheme == .dark
                            ? TitheColors.skye.opacity(0.04)
                            : Color.black.opacity(TitheOpacity.subtle),
                        lineWidth: 1
                    )
            )
    }

    // MARK: - Helpers

    private func categoryColor(_ category: HabitCategory) -> Color {
        switch category {
        case .healthAndMovement:      return TitheColors.skyeMid
        case .socialAndConnection:    return TitheColors.skye
        case .learningAndGrowth:      return TitheColors.parchment
        case .lifeAdmin:              return TitheColors.stone
        case .creativeExpression:     return TitheColors.rouge
        case .financialWellness:      return TitheColors.skyeDeep
        case .spiritualAndReflective: return TitheColors.rougeDark
        }
    }

    private func categoryShortName(_ category: HabitCategory) -> String {
        switch category {
        case .healthAndMovement:     return "Health"
        case .socialAndConnection:   return "Social"
        case .learningAndGrowth:     return "Learning"
        case .lifeAdmin:             return "Admin"
        case .creativeExpression:    return "Creative"
        case .financialWellness:     return "Finance"
        case .spiritualAndReflective: return "Spiritual"
        }
    }
}
