import SwiftUI

// MARK: - FitnessExitDecisionView

/// Presented when a fitness (wellbeing) user confirms early exit via Gate 2.
/// Two paths forward:
///   A. Donate to charity — redirects the break into a charitable contribution.
///   B. Carry forward — spreads the remaining fitness deficit over FitnessDebt.carryForwardDays
///      as an elevated daily goal.
///
/// If the user has broken a fitness session before this week, shows repeat-break messaging.

struct FitnessExitDecisionView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var consequenceService: ConsequenceService
    @EnvironmentObject var onboardingState: OnboardingState

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - Local State

    @State private var selectedOption: FitnessExitOption?

    // MARK: - Computed

    private var isRepeatBreak: Bool {
        sessionService.activeFitnessDebt != nil || weeklyBreakCount > 0
    }

    private var weeklyBreakCount: Int {
        FitnessDebtManager.currentWeeklyBreakCount()
    }

    private var remainingDeficit: Double {
        let target = AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget)
        let current = AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent)
        return max(0, target - current)
    }

    private func unitLabel(for goalType: String?) -> String {
        switch goalType {
        case "activeCalories": return "calories"
        case "exerciseMinutes": return "minutes"
        default: return "steps"
        }
    }

    private var goalTypeLabel: String {
        unitLabel(for: AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalType))
    }

    /// Preview of the daily bar the member is agreeing to. Must stay identical to
    /// `FitnessDebt.elevatedDailyGoal`, which is what actually gets persisted — the
    /// divisor is taken from `FitnessDebt.carryForwardDays` rather than restated here
    /// so the number shown and the number enforced cannot drift.
    private var elevatedDailyGoal: Double {
        let target = AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget)
        return target + (remainingDeficit / Double(FitnessDebt.carryForwardDays))
    }

    // MARK: - Optional Secondary Metric

    /// The secondary goal's unit label, or nil when the session is single-goal.
    private var secondaryGoalTypeLabel: String? {
        guard let raw = AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalSecondaryType) else { return nil }
        return unitLabel(for: raw)
    }

    private var secondaryRemainingDeficit: Double {
        let target = AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryTarget)
        let current = AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)
        return max(0, target - current)
    }

    private var secondaryElevatedDailyGoal: Double {
        let target = AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryTarget)
        return target + (secondaryRemainingDeficit / Double(FitnessDebt.carryForwardDays))
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheColors.immersiveBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    Spacer().frame(height: 60)

                    headerSection

                    Spacer().frame(height: 40)

                    optionCards

                    Spacer().frame(height: 40)

                    confirmButton

                    Spacer().frame(height: 24)

                    goBackButton

                    Spacer().frame(height: 60)
                }
                .padding(.horizontal, TitheSpacing.xxxl)
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 16) {
            Text("Your session ended early.")
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.immersiveText)
                .multilineTextAlignment(.center)

            if isRepeatBreak {
                Text("This is the second break this week. The pattern is on the record.")
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.destructive)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
            } else {
                Text("Three ways forward.")
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.immersiveSubtle)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
            }
        }
    }

    // MARK: - Option Cards

    private var optionCards: some View {
        VStack(spacing: 16) {
            optionCard(
                option: .earnBack,
                // "Return to yourself" — 2026-07-06 founder ruling retired the
                // "earn it back" frame app-wide (see CopyBank.Redesign.UnlockFlow).
                // Internal identifiers (.earnBack etc.) deliberately unchanged.
                title: "Return to yourself now",
                subtitle: earnBackSubtitle,
                icon: "figure.walk"
            )

            optionCard(
                option: .charity,
                title: "Redirect to a worthy cause",
                subtitle: charitySubtitle,
                icon: "heart"
            )

            optionCard(
                option: .carryForward,
                title: "Carry the weight forward",
                subtitle: carryForwardSubtitle,
                icon: "arrow.forward.circle"
            )
        }
    }

    private var earnBackSubtitle: String {
        // The apps stay locked until the goal(s) are met. Name both metrics when
        // the session is compound so the user knows exactly what unlocks the block.
        if let secondaryLabel = secondaryGoalTypeLabel {
            let steps = Int(AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget))
            let secondary = Int(AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryTarget))
            return "Apps stay blocked until you hit \(steps.formatted()) \(goalTypeLabel) and \(secondary) \(secondaryLabel)."
        }
        let target = Int(AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget))
        return "Apps stay blocked until you hit \(target.formatted()) \(goalTypeLabel)."
    }

    private var charitySubtitle: String {
        let amount = String(format: "$%.0f", onboardingState.titheAmount)
        return "\(amount) goes to charity."
    }

    private var carryForwardSubtitle: String {
        let primary = "\(Int(elevatedDailyGoal).formatted()) \(goalTypeLabel)"
        // Name both metrics when the session carries a secondary goal.
        if let secondaryLabel = secondaryGoalTypeLabel {
            let secondary = "\(Int(secondaryElevatedDailyGoal)) \(secondaryLabel)"
            return "\(primary) + \(secondary) per day for the next \(FitnessDebt.carryForwardDays) days."
        }
        return "\(primary) per day for the next \(FitnessDebt.carryForwardDays) days."
    }

    private func optionCard(option: FitnessExitOption, title: String, subtitle: String, icon: String) -> some View {
        Button {
            withAnimation(TitheAnimation.motion(TitheAnimation.default, reduceMotion: reduceMotion)) {
                selectedOption = option
            }
        } label: {
            HStack(alignment: .top, spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(selectedOption == option ? TitheColors.interactive : TitheColors.immersiveSubtle)
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(TitheTypography.labelLarge)
                        .foregroundColor(TitheColors.immersiveText)

                    Text(subtitle)
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.immersiveSubtle)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                    .fill(TitheColors.immersiveSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                            .stroke(
                                selectedOption == option ? TitheColors.interactive : Color.clear,
                                lineWidth: 1.5
                            )
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selectedOption == option ? .isSelected : [])
        .accessibilityHint("Double tap to select this option")
    }

    // MARK: - Confirm Button

    private var confirmButton: some View {
        Button {
            guard let option = selectedOption else { return }
            TitheHaptics.action()
            switch option {
            case .earnBack:
                sessionService.chooseFitnessEarnBack()
            case .charity:
                sessionService.chooseFitnessCharity()
            case .carryForward:
                sessionService.chooseFitnessDebt()
            }
        } label: {
            Text(confirmButtonLabel)
                .font(TitheTypography.ctaMedium)
                .foregroundColor(selectedOption != nil ? TitheColors.espressoDeep : TitheColors.immersiveSubtle)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                        .fill(selectedOption != nil ? TitheColors.cream : TitheColors.immersiveSurface)
                )
        }
        .disabled(selectedOption == nil)
    }

    private var confirmButtonLabel: String {
        guard let option = selectedOption else { return "Select an option" }
        switch option {
        case .earnBack: return "Return to yourself"
        case .charity: return "Redirect to charity"
        case .carryForward: return "Carry it forward"
        }
    }

    // MARK: - Go Back

    private var goBackButton: some View {
        Button {
            sessionService.reapplyShields()
        } label: {
            Text("Continue session")
                .font(TitheTypography.labelMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
                // Safety escape from the fitness consequence flow — same
                // 44×44pt minimum target requirement as the standard
                // EarlyExitDecisionView counterpart.
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Continue session")
        .accessibilityHint("Returns to your focus session without starting the fitness earn-back")
    }
}

// MARK: - FitnessExitOption

enum FitnessExitOption: Equatable {
    /// Re-block the apps and earn the unlock now by meeting the goal(s).
    case earnBack
    case charity
    case carryForward
}

// MARK: - FitnessDebtManager

/// Manages weekly break count tracking for fitness debt repeat-break detection.
enum FitnessDebtManager {

    /// Returns the current week's break count, resetting if the week has rolled over.
    static func currentWeeklyBreakCount() -> Int {
        let defaults = AppGroup.defaults
        let calendar = Calendar.current

        // Check if we need to reset (new week)
        let resetInterval = defaults.double(forKey: AppGroup.Keys.weeklyBreakCountResetDate)
        if resetInterval > 0 {
            let resetDate = Date(timeIntervalSince1970: resetInterval)
            let currentWeekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
            let resetWeekStart = calendar.dateInterval(of: .weekOfYear, for: resetDate)?.start ?? Date()
            if currentWeekStart > resetWeekStart {
                // New week — reset
                defaults.set(0, forKey: AppGroup.Keys.weeklyFitnessBreakCount)
                defaults.set(currentWeekStart.timeIntervalSince1970, forKey: AppGroup.Keys.weeklyBreakCountResetDate)
                return 0
            }
        } else {
            // First time — set the sentinel
            let currentWeekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
            defaults.set(currentWeekStart.timeIntervalSince1970, forKey: AppGroup.Keys.weeklyBreakCountResetDate)
        }

        return defaults.integer(forKey: AppGroup.Keys.weeklyFitnessBreakCount)
    }

    /// Increments the weekly break count by 1.
    static func incrementBreakCount() {
        let defaults = AppGroup.defaults
        let current = currentWeeklyBreakCount()
        defaults.set(current + 1, forKey: AppGroup.Keys.weeklyFitnessBreakCount)
    }

    /// Loads the active FitnessDebt from App Group, if one exists and is still active.
    static func loadActiveDebt() -> FitnessDebt? {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.activeFitnessDebt),
              let debt = try? JSONDecoder().decode(FitnessDebt.self, from: data) else {
            return nil
        }
        return debt.isActive ? debt : nil
    }

    /// Saves a FitnessDebt to App Group.
    static func saveDebt(_ debt: FitnessDebt) {
        if let data = try? JSONEncoder().encode(debt) {
            AppGroup.defaults.set(data, forKey: AppGroup.Keys.activeFitnessDebt)
        }
    }

}

// MARK: - Preview

#Preview {
    FitnessExitDecisionView()
        .environmentObject(SessionService())
        .environmentObject(ConsequenceService())
        .environmentObject(OnboardingState())
        .preferredColorScheme(.dark)
}
