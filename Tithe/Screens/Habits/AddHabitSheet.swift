import SwiftUI
import SwiftData

// MARK: - Add Habit Sheet
// Browse curated library by category or create a custom habit.
// Voice: clear, permissive. "Pick something that matters to you."

struct AddHabitSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Query(filter: #Predicate<SchemaV3.WorthyHabit> { $0.isActive == true })
    private var activeHabits: [SchemaV3.WorthyHabit]

    @State private var selectedTab: AddHabitTab = .library
    @State private var customName: String = ""
    @State private var customCategory: HabitCategory = .healthAndMovement

    enum AddHabitTab: String, CaseIterable {
        case library = "Library"
        case custom = "Custom"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Tab switcher
                tabPicker

                if selectedTab == .library {
                    libraryList
                } else {
                    customForm
                }
            }
            .background(TitheColors.background.ignoresSafeArea())
            .navigationTitle("Add Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(TitheTypography.labelMedium)
                        .foregroundColor(TitheColors.secondaryText)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Tab Picker

    private var tabPicker: some View {
        HStack(spacing: 0) {
            ForEach(AddHabitTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(TitheAnimation.motion(TitheAnimation.default, reduceMotion: reduceMotion)) {
                        selectedTab = tab
                    }
                } label: {
                    Text(tab.rawValue)
                        .font(TitheTypography.labelMedium)
                        .foregroundColor(selectedTab == tab ? TitheColors.primaryText : TitheColors.secondaryText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            VStack {
                                Spacer()
                                if selectedTab == tab {
                                    Rectangle()
                                        .fill(TitheColors.accent)
                                        .frame(height: 2)
                                }
                            }
                        )
                }
            }
        }
        .padding(.horizontal, TitheSpacing.xxl)
    }

    // MARK: - Library List

    private var libraryList: some View {
        let activeCuratedIDs = Set(activeHabits.compactMap(\.curatedID))

        return ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: TitheSpacing.xxl) {
                ForEach(HabitCategory.allCases, id: \.self) { category in
                    let habits = CuratedHabit.libraryByCategory[category] ?? []
                    if !habits.isEmpty {
                        VStack(alignment: .leading, spacing: TitheSpacing.sm) {
                            // Category header
                            HStack(spacing: TitheSpacing.sm) {
                                Image(systemName: category.systemImage)
                                    .font(.system(size: 13, weight: .light))
                                    .foregroundColor(TitheColors.interactive)
                                Text(category.displayName)
                                    .font(TitheTypography.captionLarge)
                                    .foregroundColor(TitheColors.secondaryText)
                                    .textCase(.uppercase)
                                    .tracking(1.0)
                            }

                            // Habits
                            ForEach(habits) { curated in
                                let alreadyAdded = activeCuratedIDs.contains(curated.id)
                                libraryRow(curated, alreadyAdded: alreadyAdded)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, TitheSpacing.xxl)
            .padding(.top, TitheSpacing.xl)
            .padding(.bottom, TitheSpacing.bottom)
        }
    }

    private func libraryRow(_ curated: CuratedHabit, alreadyAdded: Bool) -> some View {
        Button {
            guard !alreadyAdded else { return }
            TitheHaptics.tap()
            let habit = SchemaV3.WorthyHabit(from: curated)
            modelContext.insert(habit)
            do {
                try modelContext.save()
            } catch {
                modelContext.delete(habit)
                TitheLog.general.error("Habit add save failed: \(error.localizedDescription)")
            }
        } label: {
            HStack(spacing: TitheSpacing.md) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(curated.name)
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(alreadyAdded ? TitheColors.secondaryText : TitheColors.primaryText)

                    if let desc = curated.description {
                        Text(desc)
                            .font(TitheTypography.captionLarge)
                            .foregroundColor(TitheColors.secondaryText.opacity(TitheOpacity.strong))
                    }
                }

                Spacer()

                if alreadyAdded {
                    Text("Added")
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText)
                } else {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 18, weight: .light))
                        .foregroundColor(TitheColors.interactive)
                }
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .disabled(alreadyAdded)
    }

    // MARK: - Custom Form

    private var customForm: some View {
        VStack(spacing: TitheSpacing.xxl) {
            Spacer().frame(height: 20)

            // Name field
            VStack(alignment: .leading, spacing: TitheSpacing.sm) {
                Text("HABIT NAME")
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
                    .tracking(1.0)

                TextField("e.g., Read for 15 minutes", text: $customName)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.primaryText)
                    .padding(14)
                    .background(TitheColors.surface)
                    .cornerRadius(TitheRadius.md)
            }

            // Category picker
            VStack(alignment: .leading, spacing: TitheSpacing.sm) {
                Text("CATEGORY")
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
                    .tracking(1.0)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: TitheSpacing.sm) {
                        ForEach(HabitCategory.allCases, id: \.self) { category in
                            let isSelected = customCategory == category
                            Button {
                                customCategory = category
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: category.systemImage)
                                        .font(TitheTypography.iconBadge)
                                    Text(category.displayName)
                                        .font(TitheTypography.captionLarge)
                                }
                                .foregroundColor(isSelected ? TitheColors.accentForeground : TitheColors.secondaryText)
                                .padding(.horizontal, TitheSpacing.md)
                                .padding(.vertical, TitheSpacing.sm)
                                .background(
                                    RoundedRectangle(cornerRadius: TitheSpacing.radiusPill)
                                        .fill(isSelected ? TitheColors.accent : .clear)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: TitheSpacing.radiusPill)
                                                .strokeBorder(isSelected ? .clear : TitheColors.divider, lineWidth: 1)
                                        )
                                )
                            }
                        }
                    }
                }
            }

            // Save button
            Button {
                guard !customName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                TitheHaptics.action()
                let habit = SchemaV3.WorthyHabit(
                    name: customName.trimmingCharacters(in: .whitespaces),
                    categoryRawValue: customCategory.rawValue,
                    isCustom: true
                )
                modelContext.insert(habit)
                do {
                    try modelContext.save()
                    customName = ""  // clear only after the save landed
                } catch {
                    modelContext.delete(habit)
                    TitheLog.general.error("Custom habit save failed: \(error.localizedDescription)")
                }
            } label: {
                Text("Add")
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.accentForeground)
                    .padding(.horizontal, TitheSpacing.xxxl)
                    .padding(.vertical, TitheSpacing.md)
                    .background(TitheColors.accent)
                    .cornerRadius(TitheSpacing.radiusPill)
            }
            .opacity(customName.trimmingCharacters(in: .whitespaces).isEmpty ? 0.3 : 1.0)
            .disabled(customName.trimmingCharacters(in: .whitespaces).isEmpty)

            Spacer()
        }
        .padding(.horizontal, TitheSpacing.xxl)
    }
}
