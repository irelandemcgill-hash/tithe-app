import SwiftUI
import FamilyControls

struct ScheduleEditorView: View {

    /// The editor's free-typed amount field clamps through the SAME policy as
    /// every other amount surface. Named and static so it is directly
    /// testable — the `.onChange` closure that calls it is not.
    ///
    /// History worth keeping: this was a hardcoded `min(max(v, 1), 100)`, a
    /// second cap literal that did NOT track `TitheAmountPolicy`. Raising the
    /// policy cap to $200 (F2a) would have left this one field silently
    /// truncating at $100, and its $1 floor sat below the $10 product floor.
    /// Keep this delegating to the policy; do not reintroduce a literal.
    static func clampRedirectAmount(_ amount: Double) -> Double {
        TitheAmountPolicy.clamp(amount)
    }

    let schedule: SchemaV4.FocusSchedule?

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var scheduleService: ScheduleService

    @State private var dayOfWeek: Int = 2
    @State private var startTime: Date = Calendar.current.date(from: DateComponents(hour: 9, minute: 0)) ?? Date()
    @State private var endTime: Date = Calendar.current.date(from: DateComponents(hour: 10, minute: 0)) ?? Date()
    @State private var redirectMethod: String = "future"
    @State private var redirectAmount: Double = 10.0
    @State private var activitySelection = FamilyActivitySelection()
    @State private var showingActivityPicker = false
    @State private var showTimeError = false

    private var isEditing: Bool { schedule != nil }
    private static let weekdaySymbols = Calendar.current.weekdaySymbols

    // MARK: - Redirect Picker Options

    /// The redirect segmented control, derived rather than hand-written.
    ///
    /// It carried a THIRD label vocabulary — "Savings / Charity / Fitness" — while
    /// onboarding said "Future / Fitness / Philanthropy" and the ledger said
    /// "Savings / Charity / Fitness" for its own (destination-aware) reason. A member
    /// who chose "Future" in onboarding came here and looked for it. The labels now
    /// come from `CopyBank.Redesign.Onboarding.redirectLabel(for:)`, the founder label
    /// bank, and the order from `TitheMethod.allCases`, whose declaration order is
    /// founder ruling R3 (2026-08-09).
    ///
    /// The `tag` is the LOWERCASE CASE NAME, not the `TitheMethod` rawValue: "future"
    /// / "wellbeing" / "cause". That is what THIS EDITOR has always written into
    /// `SchemaV4.FocusSchedule.redirectMethod`, and what `redirectMethod !=
    /// "wellbeing"` below still reads. Deriving the tag from the enum would silently
    /// rewrite the method of every schedule a member edits, so it stays an explicit
    /// mapping.
    ///
    /// SCOPED TO THIS EDITOR DELIBERATELY, because the field is not written in one
    /// vocabulary. `StartingScheduleFlowView.buildDraft` puts
    /// `state.selectedMethod?.rawValue` into `AuditSignal.titheMethod`, and
    /// `StartingScheduleBuilder` copies that straight into `redirectMethod` — so a
    /// schedule created by the starting-schedule flow holds "Your Wellbeing", not
    /// "wellbeing", and this picker cannot match it. That mismatch predates R3, is
    /// NOT touched here, and is filed as its own task in another lane. This mapping
    /// only promises to keep writing what the editor already wrote.
    static let redirectOptions: [(label: String, tag: String)] = TitheMethod.allCases.map { method in
        let tag: String
        switch method {
        case .future:    tag = "future"
        case .wellbeing: tag = "wellbeing"
        case .cause:     tag = "cause"
        }
        return (label: CopyBank.Redesign.Onboarding.redirectLabel(for: method), tag: tag)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: TitheSpacing.xxl) {
                daySection
                timeSection
                appSection
                redirectSection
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

    // MARK: - Redirect Section

    private var redirectSection: some View {
        sectionGroup(title: "REDIRECT") {
            VStack(spacing: 0) {
                Picker("Method", selection: $redirectMethod) {
                    ForEach(Self.redirectOptions, id: \.tag) { option in
                        Text(option.label).tag(option.tag)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, TitheSpacing.lg)
                .padding(.vertical, TitheSpacing.md)

                if redirectMethod != "wellbeing" {
                    Divider().background(TitheColors.divider).padding(.horizontal, TitheSpacing.lg)

                    HStack {
                        Text("Amount")
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.primaryText)
                        Spacer()
                        TextField("Amount", value: $redirectAmount, format: .currency(code: "USD"))
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.primaryText)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                            .frame(width: 100)
                            .onChange(of: redirectAmount) { _, newValue in
                                let clamped = Self.clampRedirectAmount(newValue)
                                if clamped != newValue { redirectAmount = clamped }
                            }
                    }
                    .padding(.horizontal, TitheSpacing.lg)
                    .padding(.vertical, TitheSpacing.md)
                }
            }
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
            existing.redirectMethod = redirectMethod
            existing.redirectAmount = redirectAmount
            existing.appSelectionData = appData
            scheduleService.register(existing)
        } else {
            let newSchedule = SchemaV4.FocusSchedule(
                dayOfWeek: dayOfWeek,
                startTime: startTime,
                endTime: endTime
            )
            newSchedule.redirectMethod = redirectMethod
            newSchedule.redirectAmount = redirectAmount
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
        redirectMethod = schedule.redirectMethod ?? "future"
        redirectAmount = schedule.redirectAmount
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
