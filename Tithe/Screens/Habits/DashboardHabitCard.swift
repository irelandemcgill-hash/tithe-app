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
                .font(.custom("Cormorant Garamond", size: 20).weight(.regular))
                .foregroundColor(TitheColors.primaryText)

            Spacer()

            Text(habitCountLabel(completed: completed, total: total))
                .font(TitheTypography.bodySmall)
                .foregroundColor(
                    colorScheme == .dark
                        ? TitheColors.skye.opacity(0.7)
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
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            let completion = SchemaV3.HabitCompletion()
            completion.habit = habit
            modelContext.insert(completion)
            try? modelContext.save()
            withAnimation(.easeInOut(duration: 0.3)) {
                completedIDs.insert(habit.id)
            }
        } label: {
            habitRowContent(habit, isDone: isDone)
        }
        .disabled(isDone)
        .buttonStyle(.plain)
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
                    .strikethrough(isDone, color: TitheColors.secondaryText.opacity(0.5))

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
                            ? Color.white.opacity(0.06)
                            : Color.black.opacity(0.06)
                    )
                    .frame(height: 1)
            }
        }
    }

    // MARK: - Checkbox

    private func checkbox(isDone: Bool) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(
                    isDone
                        ? Color.clear
                        : (colorScheme == .dark
                            ? TitheColors.skye.opacity(0.2)
                            : Color.black.opacity(0.15)),
                    lineWidth: 1.5
                )
                .frame(width: 20, height: 20)

            if isDone {
                RoundedRectangle(cornerRadius: 6)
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
        .animation(.easeInOut(duration: 0.2), value: isDone)
    }

    // MARK: - See All Link

    private var seeAllLink: some View {
        NavigationLink(destination: HabitsView()) {
            Text("See all habits")
                .font(TitheTypography.bodySmall)
                .foregroundColor(
                    colorScheme == .dark
                        ? TitheColors.skye.opacity(0.6)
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
                    ? Color(hex: "2D2824")
                    : Color.white.opacity(0.55)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(
                        colorScheme == .dark
                            ? TitheColors.skye.opacity(0.04)
                            : Color.black.opacity(0.06),
                        lineWidth: 1
                    )
            )
    }

    // MARK: - Helpers

    private func categoryColor(_ category: HabitCategory) -> Color {
        switch category {
        case .healthAndMovement:     return Color(hex: "4A9E50")
        case .socialAndConnection:   return Color(hex: "4A7A9E")
        case .learningAndGrowth:     return Color(hex: "B08840")
        case .lifeAdmin:             return Color(hex: "8E8B87")
        case .creativeExpression:    return Color(hex: "9E6B4A")
        case .financialWellness:     return Color(hex: "5A8E50")
        case .spiritualAndReflective: return Color(hex: "7A5CA0")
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
