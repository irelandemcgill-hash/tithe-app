import SwiftUI
import SwiftData

// MARK: - Dashboard Habit Card
// Shows today's habit progress on the Dashboard. Tapping navigates to HabitsView.
// Voice: quiet acknowledgment. "3 of 5 complete" — no celebration, no pressure.

struct DashboardHabitCard: View {
    @Query(filter: #Predicate<SchemaV3.WorthyHabit> { $0.isActive == true })
    private var activeHabits: [SchemaV3.WorthyHabit]

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        if !activeHabits.isEmpty {
            NavigationLink(destination: HabitsView()) {
                cardContent
            }
        }
    }

    private var cardContent: some View {
        let completed = activeHabits.filter(\.isCompletedToday).count
        let total = activeHabits.count
        let progress: CGFloat = total > 0 ? CGFloat(completed) / CGFloat(total) : 0

        return HStack(spacing: 16) {
            // Progress ring
            ZStack {
                Circle()
                    .stroke(TitheColors.divider, lineWidth: 2.5)
                    .frame(width: 40, height: 40)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(TitheColors.chartreuse, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .frame(width: 40, height: 40)
                    .rotationEffect(.degrees(-90))

                Text("\(completed)")
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.primaryText)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Worthy Habits")
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.primaryText)

                Text(habitSublabel(completed: completed, total: total))
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(TitheColors.secondaryText.opacity(0.5))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    colorScheme == .dark
                        ? TitheColors.forest.opacity(0.25)
                        : TitheColors.surface.opacity(0.5)
                )
                .shadow(
                    color: Color.black.opacity(colorScheme == .dark ? 0.15 : 0.03),
                    radius: 8,
                    x: 0,
                    y: 4
                )
        )
        .animation(.easeInOut(duration: 0.3), value: completed)
    }

    private func habitSublabel(completed: Int, total: Int) -> String {
        if completed == 0 { return "\(total) habits today" }
        if completed == total { return "All done for today." }
        return "\(completed) of \(total) complete"
    }
}
