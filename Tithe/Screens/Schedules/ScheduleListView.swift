import SwiftUI
import SwiftData

struct ScheduleListView: View {

    @Query private var schedules: [SchemaV1.FocusSchedule]
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var scheduleService: ScheduleService

    @State private var showingEditor = false
    @State private var selectedSchedule: SchemaV1.FocusSchedule?

    private static let weekdaySymbols = Calendar.current.weekdaySymbols

    var body: some View {
        Group {
            if schedules.isEmpty {
                emptyState
            } else {
                scheduleList
            }
        }
        .background(TitheColors.background.ignoresSafeArea())
        .navigationTitle("My Schedules")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    selectedSchedule = nil
                    showingEditor = true
                }) {
                    Image(systemName: "plus")
                        .foregroundColor(TitheColors.accent)
                }
                .accessibilityLabel("Add schedule")
            }
        }
        .sheet(isPresented: $showingEditor) {
            NavigationStack {
                ScheduleEditorView(schedule: selectedSchedule)
                    .environmentObject(scheduleService)
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Text("No schedules yet.")
                .font(TitheTypography.bodyLarge)
                .foregroundColor(TitheColors.primaryText)
            Text("Tap + to create your first focus schedule.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Schedule List

    private var scheduleList: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(schedules) { schedule in
                    scheduleRow(schedule)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 40)
        }
    }

    private func scheduleRow(_ schedule: SchemaV1.FocusSchedule) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(dayName(for: schedule.dayOfWeek))
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.primaryText)

                Text(timeRange(start: schedule.startTime, end: schedule.endTime))
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(TitheColors.secondaryText)
            }

            Spacer()

            Toggle("Enable \(dayName(for: schedule.dayOfWeek)) schedule", isOn: Binding(
                get: { schedule.isEnabled },
                set: { newValue in
                    schedule.isEnabled = newValue
                    if newValue {
                        scheduleService.register(schedule)
                    } else {
                        scheduleService.unregister(schedule)
                    }
                }
            ))
            .tint(TitheColors.accent)
            .labelsHidden()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(TitheColors.surface)
        .cornerRadius(TitheRadius.md)
        .contentShape(Rectangle())
        .onTapGesture {
            selectedSchedule = schedule
            showingEditor = true
        }
        .contextMenu {
            Button(role: .destructive) {
                deleteSchedule(schedule)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    // MARK: - Helpers

    private func dayName(for weekday: Int) -> String {
        guard weekday >= 1, weekday <= 7 else { return "Unknown" }
        return Self.weekdaySymbols[weekday - 1]
    }

    private func timeRange(start: Date, end: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return "\(formatter.string(from: start)) – \(formatter.string(from: end))"
    }

    private func deleteSchedule(_ schedule: SchemaV1.FocusSchedule) {
        scheduleService.unregister(schedule)
        modelContext.delete(schedule)
    }
}
