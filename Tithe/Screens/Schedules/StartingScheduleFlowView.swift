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
//   - Settings re-run (adaptive app theme): onSuede = false.
//   - End-of-onboarding final beat (suede wash, fixed tokens): onSuede = true,
//     onFinish advances the onboarding flow.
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

    /// Suede theme (fixed tokens) for the onboarding context; adaptive app
    /// theme for Settings.
    var onSuede: Bool = false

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
            if onSuede {
                TitheSuedeBackground(ground: TitheColors.suedeWash)
            } else {
                TitheColors.background.ignoresSafeArea()
            }
            switch step {
            case .intake: intakeView
            case .reveal: revealView
            }
        }
        .animation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion), value: step)
    }

    // MARK: - Theme
    //
    // Suede context uses FIXED tokens (TITHE-DESIGN-SYSTEM.md hard rule);
    // Settings context keeps the adaptive app palette.

    private var titleColor: Color { onSuede ? TitheColors.espressoDeep : TitheColors.primaryText }
    private var secondaryColor: Color { onSuede ? TitheColors.ink70 : TitheColors.secondaryText }
    private var surfaceColor: Color { onSuede ? TitheColors.suedeFace.opacity(0.62) : TitheColors.surface }
    private var radioSelected: Color { onSuede ? TitheColors.espressoDeep : TitheColors.accent }
    private var radioUnselected: Color { onSuede ? TitheColors.inkControl : TitheColors.secondaryText }
    private var linkColor: Color { onSuede ? TitheColors.ink45 : TitheColors.secondaryText }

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
                                timing = option
                            }
                        }
                    }
                    questionGroup(CopyBank.StartingSchedule.amountQuestion) {
                        ForEach(FocusAmount.allCases) { option in
                            optionRow(CopyBank.StartingSchedule.amountLabel(option),
                                      isSelected: amount == option) {
                                amount = option
                            }
                        }
                    }
                    questionGroup(CopyBank.StartingSchedule.daysQuestion) {
                        ForEach(DayChoice.allCases) { option in
                            optionRow(CopyBank.StartingSchedule.daysLabel(option),
                                      isSelected: days == option) {
                                days = option
                            }
                        }
                    }
                }
                .padding(.horizontal, onSuede ? 22 : 24)
                .padding(.vertical, TitheSpacing.lg)
            }

            flowFooter {
                if onSuede {
                    TitheSuedeCTA(
                        title: CopyBank.StartingSchedule.intakeContinue,
                        kind: .denim,
                        isEnabled: intakeComplete
                    ) {
                        buildDraft()
                    }
                } else {
                    TitheContinueButton(title: CopyBank.StartingSchedule.intakeContinue) {
                        buildDraft()
                    }
                    .disabled(!intakeComplete)
                    .opacity(intakeComplete ? 1 : TitheOpacity.disabled)
                }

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
                            .font(onSuede ? TitheTypography.suedeSub : TitheTypography.bodySmall)
                            .foregroundColor(secondaryColor)
                            .multilineTextAlignment(.center)
                            .padding(.top, TitheSpacing.xl)
                    } else {
                        ForEach(draft) { block in
                            blockRow(block)
                        }
                    }
                }
                .padding(.horizontal, onSuede ? 22 : 24)
                .padding(.vertical, TitheSpacing.lg)
            }

            flowFooter {
                if onSuede {
                    TitheSuedeCTA(
                        title: CopyBank.StartingSchedule.revealAccept,
                        kind: .denim,
                        isEnabled: !draft.isEmpty
                    ) {
                        acceptAll()
                    }
                } else {
                    TitheContinueButton(title: CopyBank.StartingSchedule.revealAccept) {
                        acceptAll()
                    }
                    .disabled(draft.isEmpty)
                    .opacity(draft.isEmpty ? TitheOpacity.disabled : 1)
                }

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
        // Suede context: TitheSuedeCTA already fired .action on tap — a second
        // haptic here would double-buzz. Settings context (TitheContinueButton)
        // has no built-in haptic, so the commit feel stays.
        if !onSuede {
            TitheHaptics.commit()
        }
        finish()
    }

    private func finish() {
        onFinish()
        dismiss()
    }

    // MARK: - Components

    // Suede context follows the list-screen header pattern (top spacer 96,
    // left-aligned suedeTitle — same as Screen5_Intent etc.); the Settings
    // context keeps its centered top-56 header.
    private func flowHeader(title: String, subtitle: String) -> some View {
        VStack(alignment: onSuede ? .leading : .center, spacing: onSuede ? 9 : TitheSpacing.md) {
            Text(title)
                .font(onSuede ? TitheTypography.suedeTitle : TitheTypography.headlineMedium)
                .tracking(onSuede ? -0.7 : 0)
                .foregroundColor(titleColor)
                .multilineTextAlignment(onSuede ? .leading : .center)
            Text(subtitle)
                .font(onSuede ? TitheTypography.suedeSub : TitheTypography.bodySmall)
                .foregroundColor(secondaryColor)
                .multilineTextAlignment(onSuede ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: onSuede ? .leading : .center)
        .padding(.horizontal, onSuede ? 22 : 24)
        .padding(.top, onSuede ? 96 : 56)
        .padding(.bottom, TitheSpacing.lg)
    }

    // Suede context: group labels speak in the suede kicker register
    // (tracked uppercase, ink45) — the form-field label pattern of the
    // design system. Settings context keeps bodyLarge.
    private func questionGroup<Content: View>(_ question: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: TitheSpacing.md) {
            Text(question)
                .font(onSuede ? TitheTypography.suedeKicker : TitheTypography.bodyLarge)
                .tracking(onSuede ? 3.2 : 0)
                .textCase(onSuede ? .uppercase : nil)
                .foregroundColor(onSuede ? TitheColors.ink45 : titleColor)
                .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: TitheSpacing.sm) {
                content()
            }
        }
    }

    // Suede context adopts the shared SuedeRadioCard (custom 21pt ring,
    // selection haptic built in); Settings context keeps the hand-rolled
    // SF-symbol radio on the adaptive palette.
    @ViewBuilder
    private func optionRow(_ label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        if onSuede {
            SuedeRadioCard(isSelected: isSelected, action: action) {
                Text(label)
                    .font(Font.custom("Figtree-SemiBold", size: 16, relativeTo: .body))
                    .foregroundColor(TitheColors.espressoDeep)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            Button {
                TitheHaptics.selection()
                action()
            } label: {
                HStack {
                    Text(label)
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(titleColor)
                    Spacer()
                    Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                        .font(.system(size: 18))
                        .foregroundColor(isSelected ? radioSelected : radioUnselected)
                }
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                .background(surfaceColor)
                .overlay(
                    RoundedRectangle(cornerRadius: TitheRadius.md)
                        .strokeBorder(
                            isSelected ? TitheColors.accent : Color.clear,
                            lineWidth: isSelected ? 1.5 : 1
                        )
                )
                .cornerRadius(TitheRadius.md)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        }
    }

    private func blockRow(_ block: StartingScheduleBlock) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(dayName(block.dayOfWeek))
                    .font(onSuede ? TitheTypography.suedeSub : TitheTypography.bodySmall)
                    .foregroundColor(titleColor)
                Text(timeRange(block))
                    .font(onSuede ? TitheTypography.suedeMicro : TitheTypography.captionLarge)
                    .foregroundColor(secondaryColor)
            }
            Spacer()
            if let consequence = consequenceLabel(block) {
                Text(consequence)
                    .font(onSuede ? TitheTypography.suedeMicro : TitheTypography.captionLarge)
                    .foregroundColor(secondaryColor)
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .background(surfaceColor)
        .overlay(
            RoundedRectangle(cornerRadius: onSuede ? 16 : TitheRadius.md)
                .strokeBorder(onSuede ? TitheColors.inkLine : Color.clear, lineWidth: 1)
        )
        .cornerRadius(onSuede ? 16 : TitheRadius.md)
    }

    private func flowFooter<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: TitheSpacing.md) {
            content()
        }
        .padding(.horizontal, onSuede ? 22 : 24)
        .padding(.top, TitheSpacing.md)
        .padding(.bottom, onSuede ? 38 : TitheSpacing.xxl)
    }

    private func dismissLink(_ label: String) -> some View {
        Button(action: finish) {
            Text(label)
                .font(onSuede ? TitheTypography.suedeLink : TitheTypography.captionLarge)
                .foregroundColor(linkColor)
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
