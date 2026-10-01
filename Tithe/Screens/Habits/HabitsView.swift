import SwiftUI
import SwiftData

// MARK: - HabitsView
// Full habits management screen. 2-column category grid at top,
// expandable into per-habit completion view. Quiet progress tracking.
// Voice: calm, present. "Your habits." Not "Great progress!"

struct HabitsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<SchemaV3.WorthyHabit> { $0.isActive == true },
           sort: \SchemaV3.WorthyHabit.categoryRawValue)
    private var activeHabits: [SchemaV3.WorthyHabit]

    @State private var expandedCategory: HabitCategory?
    @State private var showAddHabit = false
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                if activeHabits.isEmpty {
                    emptyState
                } else {
                    Spacer().frame(height: 12)

                    // Today's progress summary
                    todaySummary

                    Spacer().frame(height: 28)

                    // Category grid — 2 columns
                    categoryGrid

                    Spacer().frame(height: 24)

                    // Add habit button
                    addHabitButton

                    Spacer().frame(height: 40)
                }
            }
            .padding(.horizontal, TitheSpacing.xxl)
        }
        .background(TitheColors.background.ignoresSafeArea())
        .navigationTitle("Worthy Habits")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddHabit) {
            AddHabitSheet()
                .titheTypeCeiling()
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: TitheSpacing.xl) {
            Spacer().frame(height: 60)

            Image(systemName: "leaf")
                .font(TitheTypography.iconHero)
                .foregroundColor(TitheColors.secondaryText.opacity(TitheOpacity.half))

            Text("Your habits live here.")
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)

            Text("Small, repeatable actions that compound.\nAdd a few to start tracking.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Button {
                showAddHabit = true
            } label: {
                Text("Add your first habit")
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.accentForeground)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(TitheColors.accent)
                    )
            }
            .buttonStyle(.plain)
            .padding(.top, TitheSpacing.sm)

            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Today Summary

    private var todaySummary: some View {
        let completed = activeHabits.filter(\.isCompletedToday).count
        let total = activeHabits.count

        return VStack(spacing: TitheSpacing.sm) {
            Text("\(completed) of \(total)")
                .font(TitheTypography.displaySmall)
                .foregroundColor(TitheColors.primaryText)

            Text(summaryLabel(completed: completed, total: total))
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, TitheSpacing.xl)
    }

    private func summaryLabel(completed: Int, total: Int) -> String {
        if total == 0 { return "Your habits live here." }
        if completed == 0 { return "Nothing yet today." }
        if completed == total { return "All done for today." }
        return "completed today."
    }

    // MARK: - Category Grid

    private var categoryGrid: some View {
        let grouped = Dictionary(grouping: activeHabits, by: \.category)
        let categories = grouped.keys.sorted { $0.rawValue < $1.rawValue }

        return VStack(spacing: TitheSpacing.md) {
            // 2-column layout
            let rows = stride(from: 0, to: categories.count, by: 2).map { i in
                Array(categories[i..<min(i + 2, categories.count)])
            }
            ForEach(rows, id: \.self) { row in
                HStack(spacing: TitheSpacing.md) {
                    ForEach(row, id: \.self) { category in
                        categoryCard(category, habits: grouped[category] ?? [])
                    }
                    // Fill remaining space if odd count
                    if row.count == 1 {
                        Color.clear.frame(maxWidth: .infinity)
                    }
                }
            }

            // Expanded detail (below the grid)
            if let expanded = expandedCategory, let habits = grouped[expanded] {
                categoryDetail(expanded, habits: habits)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion), value: expandedCategory)
    }

    // MARK: - Category Card

    private func categoryCard(_ category: HabitCategory, habits: [SchemaV3.WorthyHabit]) -> some View {
        let completedCount = habits.filter(\.isCompletedToday).count
        let isExpanded = expandedCategory == category

        return Button {
            TitheHaptics.tap()
            withAnimation(TitheAnimation.motion(.default, reduceMotion: reduceMotion)) {
                expandedCategory = isExpanded ? nil : category
            }
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: category.systemImage)
                        .font(.system(size: 16, weight: .light))
                        .foregroundColor(isExpanded ? TitheColors.accentForeground : TitheColors.interactive)

                    Spacer()

                    Text("\(completedCount)/\(habits.count)")
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(isExpanded ? TitheColors.accentForeground.opacity(TitheOpacity.strong) : TitheColors.secondaryText)
                }

                Text(category.displayName)
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(isExpanded ? TitheColors.accentForeground : TitheColors.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                // Mini progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 1)
                            // 2026-09-02: TitheOpacity.faint was repointed to the redesign's
                            // ink-opacity ladder (0.58, 02-TOKENS §2); this site keeps its
                            // pre-redesign rendering via .faintPreRedesign (0.2, unchanged).
                            .fill(isExpanded ? TitheColors.accentForeground.opacity(TitheOpacity.faintPreRedesign) : TitheColors.divider)
                            .frame(height: 2)
                        RoundedRectangle(cornerRadius: 1)
                            .fill(isExpanded ? TitheColors.accentForeground : TitheColors.interactive)
                            .frame(width: habits.isEmpty ? 0 : geo.size.width * CGFloat(completedCount) / CGFloat(habits.count), height: 2)
                    }
                }
                .frame(height: 2)
            }
            .padding(TitheSpacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isExpanded ? TitheColors.accent : (colorScheme == .dark ? TitheColors.surface.opacity(0.25) : TitheColors.surface.opacity(TitheOpacity.half)))
            )
        }
        // Combine the visual elements so VoiceOver hears one element instead
        // of icon-then-ratio-then-name in sequence. Value carries the dynamic
        // expanded/collapsed state so the user knows whether double-tapping
        // expands or collapses; hint mirrors the action that will happen.
        .accessibilityElement(children: .combine)
        .accessibilityLabel(category.displayName)
        .accessibilityValue(isExpanded
            ? "Expanded. \(completedCount) of \(habits.count) done."
            : "Collapsed. \(completedCount) of \(habits.count) done.")
        .accessibilityHint(isExpanded ? "Double tap to collapse" : "Double tap to expand habits")
    }

    // MARK: - Category Detail (expanded)

    private func categoryDetail(_ category: HabitCategory, habits: [SchemaV3.WorthyHabit]) -> some View {
        VStack(spacing: 0) {
            ForEach(habits) { habit in
                habitRow(habit)
                if habit.id != habits.last?.id {
                    Divider()
                        .background(TitheColors.divider)
                        .padding(.horizontal, TitheSpacing.lg)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(colorScheme == .dark ? TitheColors.surface.opacity(TitheOpacity.light) : TitheColors.surface.opacity(TitheOpacity.medium))
        )
    }

    // MARK: - Habit Row

    private func habitRow(_ habit: SchemaV3.WorthyHabit) -> some View {
        let completed = habit.isCompletedToday

        return Button {
            TitheHaptics.tap()
            if !completed {
                let completion = SchemaV3.HabitCompletion()
                completion.habit = habit
                modelContext.insert(completion)
                do {
                    try modelContext.save()
                } catch {
                    // Don't leave the failed insert lingering in the shared
                    // context (audit lesson: a later unrelated save would
                    // silently commit it).
                    modelContext.delete(completion)
                    TitheLog.general.error("Habit completion save failed: \(error.localizedDescription)")
                }
            }
        } label: {
            HStack(spacing: 14) {
                // Completion indicator — 28pt visual, 44pt touch target (HIG)
                ZStack {
                    Circle()
                        .strokeBorder(completed ? TitheColors.interactive : TitheColors.secondaryText.opacity(TitheOpacity.medium), lineWidth: 1.5)
                        .frame(width: 28, height: 28)

                    if completed {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(TitheColors.interactive)
                    }
                }
                .frame(width: 44, height: 44)
                .contentShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(completed ? TitheColors.secondaryText : TitheColors.primaryText)
                        .strikethrough(completed, color: TitheColors.secondaryText.opacity(TitheOpacity.half))

                    // Quiet progress
                    if habit.daysActive > 0 {
                        Text("\(habit.daysActive) days active")
                            .font(TitheTypography.captionLarge)
                            .foregroundColor(TitheColors.secondaryText.opacity(TitheOpacity.strong))
                    }
                }

                Spacer()
            }
            .padding(.horizontal, TitheSpacing.lg)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .disabled(completed)
        .accessibilityLabel(habit.name)
        .accessibilityValue(completed ? "Completed" : "Not completed")
        .accessibilityAddTraits(completed ? .isSelected : [])
        .accessibilityHint(completed ? "" : "Double tap to mark complete")
        .animation(TitheAnimation.motion(TitheAnimation.default, reduceMotion: reduceMotion), value: completed)
    }

    // MARK: - Add Habit Button

    private var addHabitButton: some View {
        Button {
            showAddHabit = true
        } label: {
            HStack(spacing: TitheSpacing.sm) {
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .medium))
                Text("Add habit")
                    .font(TitheTypography.labelMedium)
            }
            .foregroundColor(TitheColors.secondaryText)
            .padding(.horizontal, TitheSpacing.xl)
            .padding(.vertical, TitheSpacing.md)
            .overlay(
                RoundedRectangle(cornerRadius: TitheSpacing.radiusPill)
                    .strokeBorder(TitheColors.divider, lineWidth: 1)
            )
        }
    }
}
