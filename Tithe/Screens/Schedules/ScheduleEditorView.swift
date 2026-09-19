import SwiftUI
import FamilyControls

struct ScheduleEditorView: View {

    let schedule: SchemaV4.FocusSchedule?

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var scheduleService: ScheduleService

    @State private var dayOfWeek: Int = 2
    @State private var startTime: Date = Calendar.current.date(from: DateComponents(hour: 9, minute: 0)) ?? Date()
    @State private var endTime: Date = Calendar.current.date(from: DateComponents(hour: 10, minute: 0)) ?? Date()
    @State private var activitySelection = FamilyActivitySelection()
    @State private var showingActivityPicker = false
    @State private var showTimeError = false

    private var isEditing: Bool { schedule != nil }
    private static let weekdaySymbols = Calendar.current.weekdaySymbols

    var body: some View {
        ScrollView {
            VStack(spacing: TitheSpacing.xxl) {
                daySection
                timeSection
                appSection
                saveButton
            }
            .padding(.horizontal, TitheSpacing.xxl)
            .padding(.top, TitheSpacing.md)
            .padding(.bottom, TitheSpacing.bottom)
        }
        .background(TitheColors.background.ignoresSafeArea())
        .navigationTitle(isEditing ? "Edit Schedule" : "New Schedule")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") { dismiss() }
                    .foregroundColor(TitheColors.secondaryText)
            }
        }
        .familyActivityPicker(
            isPresented: $showingActivityPicker,
            selection: $activitySelection
        )
        .onAppear { prefillIfEditing() }
    }

    // MARK: - Day Section

    private var daySection: some View {
        sectionGroup(title: "DAY") {
            Picker("Day of week", selection: $dayOfWeek) {
                ForEach(1...7, id: \.self) { weekday in
                    Text(Self.weekdaySymbols[weekday - 1]).tag(weekday)
                }
            }
            .pickerStyle(.menu)
            .tint(TitheColors.accent)
            .padding(.horizontal, TitheSpacing.lg)
            .padding(.vertical, 14)
        }
    }

    // MARK: - Time Section

    private var timeSection: some View {
        sectionGroup(title: "TIME") {
            VStack(spacing: 0) {
                DatePicker("Start", selection: $startTime, displayedComponents: .hourAndMinute)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.primaryText)
                    .tint(TitheColors.accent)
                    .padding(.horizontal, TitheSpacing.lg)
                    .padding(.vertical, 10)

                Divider().background(TitheColors.divider).padding(.horizontal, TitheSpacing.lg)

                DatePicker("End", selection: $endTime, displayedComponents: .hourAndMinute)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.primaryText)
                    .tint(TitheColors.accent)
                    .padding(.horizontal, TitheSpacing.lg)
                    .padding(.vertical, 10)

                if showTimeError {
                    Text("End time must be after start time.")
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.destructive)
                        .padding(.horizontal, TitheSpacing.lg)
                        .padding(.bottom, 10)
                }
            }
        }
    }

    // MARK: - App Section

    private var appSection: some View {
        let count = activitySelection.applicationTokens.count + activitySelection.categoryTokens.count
        return sectionGroup(title: "APPS") {
            Button(action: { showingActivityPicker = true }) {
                HStack {
                    Text("Choose Apps")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.primaryText)
                    Spacer()
                    Text("\(count) selected")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.secondaryText)
                    Image(systemName: "chevron.right")
                        .font(TitheTypography.iconBadge)
                        .foregroundColor(TitheColors.secondaryText)
                }
                .padding(.horizontal, TitheSpacing.lg)
                .padding(.vertical, 14)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Save

    private var saveButton: some View {
        Button(action: save) {
            Text(isEditing ? "Save Changes" : "Create Schedule")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.accentForeground)
                .frame(maxWidth: .infinity)
                .padding(.vertical, TitheSpacing.lg)
                .background(TitheColors.accent)
                .cornerRadius(TitheRadius.md)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Actions

    // D-B2, ruled 2026-09-19 (founder: "D-B2 yes"; register §T addendum 4). This editor sets a
    // block's DAY, TIME and APPS and nothing else. It used to carry a Method picker and an amount
    // field; since FD-119 a scheduled block is adopted as a real session on the member's STANDING
    // terms (`ScheduleService.ingest`, which reads neither), so those controls stated a per-block
    // price that nothing charged — and their lowercase vocabulary never even matched the one
    // reader (`HomeView` compares against `TitheMethod.future.rawValue`, "Your Future").
    // `SchemaV4.FocusSchedule` keeps both stored fields: an edited row's values are left exactly
    // as the member last set them, and a new row gets the model's own nil/0 defaults, which every
    // display site already reads as "no stake".
    private func save() {
        let cal = Calendar.current
        let startComps = cal.dateComponents([.hour, .minute], from: startTime)
        let endComps = cal.dateComponents([.hour, .minute], from: endTime)
        let startMinutes = (startComps.hour ?? 0) * 60 + (startComps.minute ?? 0)
        let endMinutes = (endComps.hour ?? 0) * 60 + (endComps.minute ?? 0)

        guard endMinutes > startMinutes else {
            showTimeError = true
            return
        }
        showTimeError = false

        let appData = try? JSONEncoder().encode(activitySelection)

        if let existing = schedule {
            existing.dayOfWeek = dayOfWeek
            existing.startTime = startTime
            existing.endTime = endTime
            existing.appSelectionData = appData
            scheduleService.register(existing)
        } else {
            let newSchedule = SchemaV4.FocusSchedule(
                dayOfWeek: dayOfWeek,
                startTime: startTime,
                endTime: endTime
            )
            newSchedule.appSelectionData = appData
            modelContext.insert(newSchedule)
            scheduleService.register(newSchedule)
        }

        dismiss()
    }

    private func prefillIfEditing() {
        guard let schedule else { return }
        dayOfWeek = schedule.dayOfWeek
        startTime = schedule.startTime
        endTime = schedule.endTime
        if let data = schedule.appSelectionData,
           let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
            activitySelection = selection
        }
    }

    // MARK: - Reusable

    private func sectionGroup<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: TitheSpacing.md) {
            Text(title)
                .font(TitheTypography.captionLarge)
                .foregroundColor(TitheColors.secondaryText)
                .tracking(1.0)

            content()
                .background(TitheColors.surface)
                .cornerRadius(TitheRadius.md)
        }
    }
}
