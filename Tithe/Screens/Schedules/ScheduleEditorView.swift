import SwiftUI
import FamilyControls

struct ScheduleEditorView: View {

    // MARK: - Amount clamping: load and input are NOT the same
    //
    // LOAD IS NOT CONSENT. Opening an existing schedule — even to change only
    // its start time — must not silently rewrite a stake the member chose
    // under an older policy. So the two paths clamp differently, and they are
    // separate functions so neither can quietly acquire the other's behavior:
    //
    //   prefill (load)  → CAP ONLY. Never raises toward the floor.
    //   typed (input)   → the full TitheAmountPolicy.clamp, both bounds.
    //
    // The distinction is structural, not a flag: the typed path lives in the
    // field's own binding, so an assignment to `redirectAmount` from prefill
    // cannot trip it. An `.onChange(of: redirectAmount)` CANNOT express this
    // — it fires for load and input alike, which is exactly the bug this
    // replaced (F2a review, Critical).

    /// Prefill clamp — the CAP only, deliberately.
    ///
    /// Raising the floor $1 → $10 (F2a) would otherwise rewrite stored member
    /// data on load: a $5 stake, typeable on any prior build, would become $10
    /// the next time the member saved ANY edit. Worse, `FocusSchedule.init`
    /// defaults `redirectAmount = 0` and both `HomeView` and
    /// `StartingScheduleFlowView` use `> 0` as the "has a stake" sentinel, so
    /// a no-stake schedule would acquire a $10 stake and start rendering it.
    ///
    /// A stored 0 stays 0. A stored 5 stays 5 until the member changes the
    /// amount themselves. Only an over-cap value is brought down, because that
    /// one cannot be honored.
    static func clampPrefilledAmount(_ amount: Double) -> Double {
        min(TitheAmountPolicy.cap, amount)
    }

    /// Input clamp — both bounds, because the member is choosing right now.
    ///
    /// History worth keeping: this was a hardcoded `min(max(v, 1), 100)`, a
    /// second cap literal that did NOT track `TitheAmountPolicy`. Raising the
    /// policy cap to $200 would have left this one field silently truncating
    /// at $100, and its $1 floor sat below the $10 product floor. Keep this
    /// delegating to the policy; do not reintroduce a literal.
    static func clampTypedAmount(_ amount: Double) -> Double {
        TitheAmountPolicy.clamp(amount)
    }

    /// What a typed edit should store, or `nil` when the write is not an edit at all.
    ///
    /// LOAD IS NOT CONSENT, one layer down. `TextField(value:format:)` keeps its own
    /// text state and can re-commit the parsed value when editing ends even though
    /// the member typed nothing. Routing that through `clampTypedAmount` would apply
    /// the floor to a stored sub-floor stake on nothing more than a tap in and a tap
    /// away. Whether SwiftUI actually does this is version-dependent and this screen
    /// has no UI-test harness to pin it — so the write is made idempotent instead,
    /// and the question stops mattering.
    static func amountAfterTypedEdit(incoming: Double, current: Double) -> Double? {
        guard incoming != current else { return nil }
        return clampTypedAmount(incoming)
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

    /// The amount field's binding. Reads state as-is; clamps on the way IN,
    /// which is the only moment the member is actually choosing a figure.
    private var typedAmount: Binding<Double> {
        Binding(
            get: { redirectAmount },
            set: { incoming in
                guard let edited = Self.amountAfterTypedEdit(incoming: incoming,
                                                             current: redirectAmount) else { return }
                redirectAmount = edited
            }
        )
    }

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
                        // Clamped in the BINDING, not in an .onChange on the
                        // state — so only what the member types here is
                        // clamped to both bounds. Prefill assigns straight to
                        // `redirectAmount` and never passes through this.
                        TextField("Amount", value: typedAmount, format: .currency(code: "USD"))
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(TitheColors.primaryText)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                            .frame(width: 100)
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
        // Cap only — see clampPrefilledAmount. Load is not consent.
        redirectAmount = Self.clampPrefilledAmount(schedule.redirectAmount)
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
