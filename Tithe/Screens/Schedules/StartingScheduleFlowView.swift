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
// Two contexts (flag `onSuede`, kept for call-site stability):
//   - Settings re-run (adaptive app theme): onSuede = false.
//   - End-of-onboarding final beat: onSuede = true — now the UI 2.0 "Paper"
//     fixed-light system (mist ground, AppColor/AppFont/Space tokens, SolidPill),
//     and onFinish advances the onboarding flow.
//
// Intake question/option wording is a CMO involvement point — those strings live in
// CopyBank.StartingSchedule and are PLACEHOLDERS. The reveal copy is now the
// Onboarding Redesign's node grammar (OB-1, Task 11 — see CopyBank.swift's
// StartingSchedule.revealHeadline doc comment for the three-way reconciliation):
// fact rows (the existing per-block day/time/consequence rows already carry this
// grammar) plus the node's own two CTAs, "Looks right" (accept — writes the
// draft) and "Start from nothing" (skip — same forward advance, no draft
// written; celebration's dynamic hour line is omitted on this path).

struct StartingScheduleFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var scheduleService: ScheduleService
    @EnvironmentObject private var state: OnboardingState
    @EnvironmentObject private var auditService: AuditService

    /// UI 2.0 fixed-light system for the onboarding context; adaptive app theme
    /// for Settings. (Name retained for call-site stability — see header.)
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
                AuditMistGround()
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
    // Onboarding context uses the UI 2.0 fixed-light tokens (AppColor); Settings
    // context keeps the adaptive app palette.

    private var titleColor: Color { onSuede ? AppColor.ink : TitheColors.primaryText }
    private var secondaryColor: Color { onSuede ? AppColor.ink62 : TitheColors.secondaryText }
    private var surfaceColor: Color { onSuede ? Color.clear : TitheColors.surface }
    private var radioSelected: Color { onSuede ? AppColor.oxblood : TitheColors.accent }
    private var radioUnselected: Color { onSuede ? AppColor.ink.opacity(0.30) : TitheColors.secondaryText }
    private var linkColor: Color { onSuede ? AppColor.ink40 : TitheColors.secondaryText }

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
                .padding(.horizontal, onSuede ? Space.xl : 24)
                .padding(.vertical, TitheSpacing.lg)
            }

            flowFooter {
                if onSuede {
                    SolidPill(
                        title: CopyBank.StartingSchedule.intakeContinue,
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
                            .font(onSuede ? AppFont.body : TitheTypography.bodySmall)
                            .foregroundColor(secondaryColor)
                            .multilineTextAlignment(.center)
                            .padding(.top, TitheSpacing.xl)
                    } else {
                        ForEach(draft) { block in
                            blockRow(block)
                        }
                    }
                }
                .padding(.horizontal, onSuede ? Space.xl : 24)
                .padding(.vertical, TitheSpacing.lg)
            }

            flowFooter {
                if onSuede {
                    SolidPill(
                        title: CopyBank.StartingSchedule.revealAccept,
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

                dismissLink(CopyBank.StartingSchedule.revealSecondary)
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
            let schedule = SchemaV4.FocusSchedule(dayOfWeek: block.dayOfWeek, startTime: start, endTime: end)
            schedule.redirectMethod = block.redirectMethod
            schedule.redirectAmount = block.redirectAmount
            schedule.appSelectionData = block.appSelectionData
            modelContext.insert(schedule)
            scheduleService.register(schedule)
        }
        // Task 11 (OB-1): hand the accepted draft's earliest block off to
        // OnboardingState so Screen14_Celebration can build its dynamic
        // "You start reclaiming tomorrow at {hour}." line. Only set on
        // acceptance — "Start from nothing" (the dismissLink below) never
        // touches this, so celebration's fallback (the sub line dropped
        // entirely) applies on that path.
        state.startingScheduleEarliestHour = StartingScheduleBuilder.earliestStartHour(in: draft)
        // Onboarding context: SolidPill has no built-in commit haptic (unlike the
        // old TitheSuedeCTA), so fire one in both contexts now.
        TitheHaptics.commit()
        finish()
    }

    private func finish() {
        onFinish()
        dismiss()
    }

    // MARK: - Components

    // Onboarding context follows the UI 2.0 Paper setup header (top inset, left-
    // aligned Archivo display title); the Settings context keeps its centered
    // top-56 header on the adaptive palette.
    private func flowHeader(title: String, subtitle: String) -> some View {
        VStack(alignment: onSuede ? .leading : .center, spacing: onSuede ? Space.sm : TitheSpacing.md) {
            if onSuede {
                AppText.displayTitle(title)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(title)
                    .font(TitheTypography.headlineMedium)
                    .foregroundColor(titleColor)
                    .multilineTextAlignment(.center)
            }
            Text(subtitle)
                .font(onSuede ? AppFont.body : TitheTypography.bodySmall)
                .foregroundColor(secondaryColor)
                .multilineTextAlignment(onSuede ? .leading : .center)
                .lineSpacing(onSuede ? 5 : 0)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: onSuede ? .leading : .center)
        .padding(.horizontal, onSuede ? Space.xl : 24)
        .padding(.top, onSuede ? Space.top : 56)
        .padding(.bottom, TitheSpacing.lg)
    }

    // Onboarding context: group labels speak in the UI 2.0 eyebrow register
    // (tracked uppercase, ink40). Settings context keeps bodyLarge.
    private func questionGroup<Content: View>(_ question: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: TitheSpacing.md) {
            if onSuede {
                AppText.eyebrow(question)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(question)
                    .font(TitheTypography.bodyLarge)
                    .foregroundColor(titleColor)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: TitheSpacing.sm) {
                content()
            }
        }
    }

    // Onboarding context: a UI 2.0 Paper radio row (oxblood ring + fill when
    // selected, hairline border). Settings context keeps the hand-rolled
    // SF-symbol radio on the adaptive palette.
    @ViewBuilder
    private func optionRow(_ label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        if onSuede {
            Button {
                TitheHaptics.selection()
                action()
            } label: {
                HStack(spacing: 14) {
                    Text(label)
                        .font(AppFont.labelStrong)
                        .foregroundColor(AppColor.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 12)
                    paperRadio(isSelected: isSelected)
                }
                .padding(Space.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.panel, style: .continuous)
                        .strokeBorder(isSelected ? AppColor.oxblood : AppColor.hair,
                                      lineWidth: isSelected ? 1.5 : 1)
                )
                .contentShape(RoundedRectangle(cornerRadius: Radius.panel, style: .continuous))
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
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

    private func paperRadio(isSelected: Bool) -> some View {
        ZStack {
            Circle()
                .strokeBorder(isSelected ? AppColor.oxblood : AppColor.ink.opacity(0.30), lineWidth: 1.5)
                .frame(width: 22, height: 22)
            if isSelected {
                Circle().fill(AppColor.oxblood).frame(width: 11, height: 11)
            }
        }
        // Through the house gate (a11y batch item 17): quick token in place of
        // the raw 0.12 curve — this file's established gate is TitheAnimation
        // — collapsing to instant under Reduce Motion.
        .animation(TitheAnimation.motion(TitheAnimation.quick, reduceMotion: reduceMotion), value: isSelected)
    }

    private func blockRow(_ block: StartingScheduleBlock) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(dayName(block.dayOfWeek))
                    .font(onSuede ? AppFont.labelStrong : TitheTypography.bodySmall)
                    .foregroundColor(titleColor)
                Text(timeRange(block))
                    .font(onSuede ? AppFont.bodySmall : TitheTypography.captionLarge)
                    .foregroundColor(secondaryColor)
            }
            Spacer()
            if let consequence = consequenceLabel(block) {
                Text(consequence)
                    .font(onSuede ? AppFont.bodySmall : TitheTypography.captionLarge)
                    .foregroundColor(secondaryColor)
            }
        }
        .padding(onSuede ? Space.md : 16)
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .background(surfaceColor)
        .overlay(
            RoundedRectangle(cornerRadius: onSuede ? Radius.panel : TitheRadius.md, style: .continuous)
                .strokeBorder(onSuede ? AppColor.hair : Color.clear, lineWidth: 1)
        )
        .cornerRadius(onSuede ? Radius.panel : TitheRadius.md)
        // Day, time range, and consequence read as one VoiceOver element.
        .accessibilityElement(children: .combine)
    }

    private func flowFooter<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: TitheSpacing.md) {
            content()
        }
        .padding(.horizontal, onSuede ? Space.xl : 24)
        .padding(.top, TitheSpacing.md)
        .padding(.bottom, onSuede ? Space.xxl : TitheSpacing.xxl)
    }

    private func dismissLink(_ label: String) -> some View {
        if onSuede {
            return AnyView(
                QuietAction(title: label) { finish() }
                    .frame(maxWidth: .infinity)
            )
        }
        return AnyView(
            Button(action: finish) {
                Text(label)
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(linkColor)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.plain)
        )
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
        return start.formattedTimeRange(to: end)
    }

    private func consequenceLabel(_ block: StartingScheduleBlock) -> String? {
        if block.redirectMethod == "wellbeing" { return "a workout" }
        return block.redirectAmount > 0 ? "$\(Int(block.redirectAmount))" : nil
    }
}
