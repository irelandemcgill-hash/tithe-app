import SwiftUI
import Foundation

// MARK: - StartingScheduleFlowView
//
// Phase 1 of the Starting Schedule feature (spec: .planning/features/
// starting-schedule.md). Runs the 3-question intake, builds a draft via the pure
// StartingScheduleBuilder, reveals it with the locked CMO copy, and — only on the
// user's "make it mine" — writes editable FocusSchedule rows through ScheduleService
// (the same write path as the manual editor).
//
// Framing (locked CMO rulings): a "considered starting point" built from DECLARED
// answers, never measured usage. Static — no escalation. The user owns it from the
// first moment and edits freely in the Schedules UI afterward.
//
// Two contexts:
//   - Settings re-run (light app theme): onDark = false.
//   - End-of-onboarding final beat (espresso theme): onDark = true, onFinish advances
//     the onboarding flow.
//
// Intake question/option wording is a CMO involvement point — those strings live in
// CopyBank.StartingSchedule and are PLACEHOLDERS. The reveal copy IS locked.

struct StartingScheduleFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var scheduleService: ScheduleService
    @EnvironmentObject private var state: OnboardingState
    @EnvironmentObject private var auditService: AuditService

    /// Espresso theme for the onboarding context; light app theme for Settings.
    var onDark: Bool = false

    /// Optional hook so a host can react when the flow finishes — whether the user
    /// accepted or dismissed. Onboarding passes `state.advance`. Defaults to no-op.
    var onFinish: () -> Void = {}

    private enum Step { case intake, reveal }
    @State private var step: Step = .intake

    @State private var timing: AttentionTiming?
    @State private var amount: FocusAmount?
    @State private var days: DayChoice?
    @State private var draft: [StartingScheduleBlock] = []

    var body: some View {
        ZStack {
            bgColor.ignoresSafeArea()
            switch step {
            case .intake: intakeView
            case .reveal: revealView
            }
        }
        .animation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion), value: step)
    }

    // MARK: - Theme

    private var bgColor: Color { onDark ? TitheColors.espressoDeep : TitheColors.background }
    private var titleColor: Color { onDark ? TitheColors.cream : TitheColors.primaryText }
    private var secondaryColor: Color { onDark ? TitheColors.cream.opacity(TitheOpacity.heavy) : TitheColors.secondaryText }
    private var surfaceColor: Color { onDark ? TitheColors.espresso : TitheColors.surface }

    // MARK: - Intake

    private var intakeView: some View {
        VStack(spacing: 0) {
            flowHeader(title: CopyBank.StartingSchedule.intakeTitle,
                       subtitle: CopyBank.StartingSchedule.intakeSubtitle)

            ScrollView {
                VStack(alignment: .leading, spacing: TitheSpacing.xxl) {
                    questionGroup(CopyBank.StartingSchedule.timingQuestion) {
                        ForEach(AttentionTiming.allCases) { option in
                            optionRow(CopyBank.StartingSchedule.timingLabel(option),
                                      isSelected: timing == option) {
                                TitheHaptics.selection()
                                timing = option
                            }
                        }
                    }
                    questionGroup(CopyBank.StartingSchedule.amountQuestion) {
                        ForEach(FocusAmount.allCases) { option in
                            optionRow(CopyBank.StartingSchedule.amountLabel(option),
                                      isSelected: amount == option) {
                                TitheHaptics.selection()
                                amount = option
                            }
                        }
                    }
                    questionGroup(CopyBank.StartingSchedule.daysQuestion) {
                        ForEach(DayChoice.allCases) { option in
                            optionRow(CopyBank.StartingSchedule.daysLabel(option),
                                      isSelected: days == option) {
                                TitheHaptics.selection()
                                days = option
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, TitheSpacing.lg)
            }

            flowFooter {
                TitheContinueButton(title: CopyBank.StartingSchedule.intakeContinue) {
                    buildDraft()
                }
                .disabled(!intakeComplete)
                .opacity(intakeComplete ? 1 : TitheOpacity.disabled)

                dismissLink(CopyBank.StartingSchedule.notNow)
            }
        }
    }

    private var intakeComplete: Bool {
        timing != nil && amount != nil && days != nil
    }

    // MARK: - Reveal

    private var revealView: some View {
        VStack(spacing: 0) {
            flowHeader(title: CopyBank.StartingSchedule.revealHeadline,
                       subtitle: CopyBank.StartingSchedule.revealSupporting)

            ScrollView {
                VStack(spacing: TitheSpacing.md) {
                    if draft.isEmpty {
                        Text(CopyBank.StartingSchedule.revealEmpty)
                            .font(TitheTypography.bodySmall)
                            .foregroundColor(secondaryColor)
                            .multilineTextAlignment(.center)
                            .padding(.top, TitheSpacing.xl)
                    } else {
                        ForEach(draft) { block in
                            blockRow(block)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, TitheSpacing.lg)
            }

            flowFooter {
                TitheContinueButton(title: CopyBank.StartingSchedule.revealAccept) {
                    acceptAll()
                }
                .disabled(draft.isEmpty)
                .opacity(draft.isEmpty ? TitheOpacity.disabled : 1)

                dismissLink(CopyBank.StartingSchedule.notNow)
            }
        }
    }

    // MARK: - Build / Accept

    private func buildDraft() {
        guard let timing, let amount, let days else { return }
        let signal = AuditSignal(
            selectedPlatformCount: auditService.selectedPlatforms.count,
            titheMethod: state.selectedMethod?.rawValue,
            titheAmount: state.titheAmount,
            // The exact app set to block — reused as-is. May be nil if the user
            // reaches the builder before selecting apps; the resulting blocks are
            // still fully editable (apps added later) in the Schedules UI.
            appSelectionData: AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData)
        )
        let answers = IntakeAnswers(timing: timing, amount: amount, days: days.coverage)
        draft = StartingScheduleBuilder.build(answers: answers, signal: signal)
        withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
            step = .reveal
        }
    }

    /// Writes the accepted draft as editable FocusSchedule rows and registers each
    /// for DeviceActivity monitoring — the same path as the manual editor. Nothing
    /// is written until this moment; everything stays editable afterward.
    private func acceptAll() {
        let cal = Calendar.current
        for block in draft {
            guard let start = cal.date(from: DateComponents(hour: block.startHour, minute: block.startMinute)) else { continue }
            let end = start.addingTimeInterval(TimeInterval(block.durationMinutes * 60))
            let schedule = SchemaV1.FocusSchedule(dayOfWeek: block.dayOfWeek, startTime: start, endTime: end)
            schedule.redirectMethod = block.redirectMethod
            schedule.redirectAmount = block.redirectAmount
            schedule.appSelectionData = block.appSelectionData
            modelContext.insert(schedule)
            scheduleService.register(schedule)
        }
        TitheHaptics.commit()
        finish()
    }

    private func finish() {
        onFinish()
        dismiss()
    }

    // MARK: - Components

    private func flowHeader(title: String, subtitle: String) -> some View {
        VStack(spacing: TitheSpacing.md) {
            Text(title)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(titleColor)
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(TitheTypography.bodySmall)
                .foregroundColor(secondaryColor)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 24)
        .padding(.top, TitheSpacing.xxxl)
        .padding(.bottom, TitheSpacing.lg)
    }

    private func questionGroup<Content: View>(_ question: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: TitheSpacing.md) {
            Text(question)
                .font(TitheTypography.bodyLarge)
                .foregroundColor(titleColor)
                .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: TitheSpacing.sm) {
                content()
            }
        }
    }

    private func optionRow(_ label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(titleColor)
                Spacer()
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 18))
                    .foregroundColor(isSelected ? TitheColors.accent : secondaryColor)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .background(surfaceColor)
            .overlay(
                RoundedRectangle(cornerRadius: TitheRadius.md)
                    .stroke(isSelected ? TitheColors.accent : Color.clear, lineWidth: 1)
            )
            .cornerRadius(TitheRadius.md)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private func blockRow(_ block: StartingScheduleBlock) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(dayName(block.dayOfWeek))
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(titleColor)
                Text(timeRange(block))
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(secondaryColor)
            }
            Spacer()
            if let consequence = consequenceLabel(block) {
                Text(consequence)
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(secondaryColor)
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .background(surfaceColor)
        .cornerRadius(TitheRadius.md)
    }

    private func flowFooter<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: TitheSpacing.md) {
            content()
        }
        .padding(.horizontal, 24)
        .padding(.top, TitheSpacing.md)
        .padding(.bottom, TitheSpacing.xxl)
    }

    private func dismissLink(_ label: String) -> some View {
        Button(action: finish) {
            Text(label)
                .font(TitheTypography.captionLarge)
                .foregroundColor(secondaryColor)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Formatting

    private func dayName(_ weekday: Int) -> String {
        let symbols = Calendar.current.weekdaySymbols // [Sunday … Saturday]
        guard (1...7).contains(weekday) else { return "" }
        return symbols[weekday - 1] + "s" // "Mondays"
    }

    private func timeRange(_ block: StartingScheduleBlock) -> String {
        let cal = Calendar.current
        guard let start = cal.date(from: DateComponents(hour: block.startHour, minute: block.startMinute)) else { return "" }
        let end = start.addingTimeInterval(TimeInterval(block.durationMinutes * 60))
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return "\(formatter.string(from: start)) – \(formatter.string(from: end))"
    }

    private func consequenceLabel(_ block: StartingScheduleBlock) -> String? {
        if block.redirectMethod == "wellbeing" { return "a workout" }
        return block.redirectAmount > 0 ? "$\(Int(block.redirectAmount))" : nil
    }
}
