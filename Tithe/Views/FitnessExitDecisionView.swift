import SwiftUI

// MARK: - FitnessExitDecisionView

/// Presented when a fitness (wellbeing) user confirms early exit via Gate 2.
/// TWO paths forward (charity removed by founder ruling, build-23 walk,
/// 2026-08-03 — fitness exits stay fitness):
///   A. Move to unlock now — apps stay locked until the goal is met.
///   B. Carry forward — the GAP between goal and progress, split evenly across
///      FitnessDebt.carryForwardDays (spec §4.1, 2026-08-07). No surcharge, and
///      not the whole original goal repeated either.
/// Repeat breaks this week get the pattern line.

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

    /// Ordinal word for the break count. Pure and static so the copy is testable
    /// without a view. Falls back to a numeric ordinal past "fifth" — a member with
    /// nine breaks in a week should read "9th", not a word that sounds like a
    /// milestone.
    static func breakOrdinal(_ n: Int) -> String {
        switch n {
        case ..<2: return "first"
        case 2:    return "second"
        case 3:    return "third"
        case 4:    return "fourth"
        case 5:    return "fifth"
        default:   return "\(n)th"
        }
    }

    private func unitLabel(for goalType: String?) -> String {
        switch goalType {
        case "activeCalories": return "calories"
        case "exerciseMinutes": return "minutes"
        case "specificWorkout": return "workouts"
        default: return "steps"
        }
    }

    private var goalTypeLabel: String {
        unitLabel(for: AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalType))
    }

    /// Preview of what accepting the carry costs per day.
    ///
    /// This screen runs BEFORE a `FitnessDebt` exists, so it reads the member's
    /// target and progress from the App Group — but the rule itself comes from
    /// `FitnessDebt.carriedDailyGap`, the same function the persisted debt uses.
    /// This used to be a second implementation returning the whole target, marked
    /// only by a comment claiming it "mirrors" the model; it did not, and the
    /// preview promised a figure the dashboard would then contradict.
    ///
    /// Deliberately not `private`: `CarriedGapDefinitionSeamTests` reads it to prove
    /// the preview and the persisted debt still produce the same number. A seam that
    /// nothing can observe is how the first duplicate survived.
    var carriedDailyGap: Double {
        FitnessDebt.carriedDailyGap(
            target: AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget),
            current: AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalCurrent)
        )
    }

    // MARK: - Optional Secondary Metric

    /// The secondary goal's unit label, or nil when the session is single-goal.
    private var secondaryGoalTypeLabel: String? {
        guard let raw = AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalSecondaryType) else { return nil }
        return unitLabel(for: raw)
    }

    /// Same rule, applied to the second metric. Also via `FitnessDebt`.
    /// Non-private for the same reason as the primary.
    var secondaryCarriedDailyGap: Double {
        FitnessDebt.carriedDailyGap(
            target: AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryTarget),
            current: AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)
        )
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
                // Ordinal derived from the real count. This hardcoded "second" for
                // every repeat break, so a fifth break in a week still read "This is
                // the second break this week" — on the one screen whose entire job is
                // being factual about the member's pattern. (audit P1)
                Text("This is the \(FitnessExitDecisionView.breakOrdinal(weeklyBreakCount + 1)) break this week. The pattern is on the record.")
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.immersiveDestructive)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
            } else {
                Text("Two ways forward.")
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
                // Retitled 2026-08-03 (build-24 walk cascade): "Return to yourself
                // now" read as RESUME — members tapped it expecting their session
                // back and got the earn-back lock instead. The title now names the
                // mechanic. CMO pass flagged (inline, dual-track policy).
                title: "Move to unlock now",
                subtitle: earnBackSubtitle,
                icon: "figure.walk"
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

    private var carryForwardSubtitle: String {
        let primary = "\(Int(carriedDailyGap).formatted()) \(goalTypeLabel)"
        // Name both metrics when the session carries a secondary goal.
        if let secondaryLabel = secondaryGoalTypeLabel {
            let secondary = "\(Int(secondaryCarriedDailyGap)) \(secondaryLabel)"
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
                    .foregroundColor(selectedOption == option ? TitheColors.immersiveInteractive : TitheColors.immersiveSubtle)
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
                                selectedOption == option ? TitheColors.immersiveInteractive : Color.clear,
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
        guard let debt = loadStoredDebt() else { return nil }
        return debt.isActive ? debt : nil
    }

    /// The persisted debt WITHOUT the `isActive` filter.
    ///
    /// Expiry needs this: `loadActiveDebt` returns nil once a debt's window closes,
    /// so any caller trying to detect an expired debt through it sees nothing to
    /// expire. That made `expireStaleFitnessDebtIfNeeded` unsatisfiable — a non-nil
    /// debt always had `now < endDate` — and stale debts were never removed. They
    /// then survived method switches, sitting in the App Group indefinitely. (audit P1)
    static func loadStoredDebt(defaults: UserDefaults = AppGroup.defaults) -> FitnessDebt? {
        guard let data = defaults.data(forKey: AppGroup.Keys.activeFitnessDebt),
              let debt = try? JSONDecoder().decode(FitnessDebt.self, from: data) else {
            return nil
        }
        return debt
    }

    /// Saves a FitnessDebt to App Group, never silently destroying an open one.
    ///
    /// There is one storage slot and neither writer read it first, so a second break
    /// while a debt was still open ERASED the first — its window reset to two fresh
    /// days and its outstanding deficit vanished — while `SessionCompleteView` told
    /// the member "the window closed. the debt extends." The app was forgiving debts
    /// it had promised to carry.
    ///
    /// This keeps whichever obligation is larger and whichever window ends later. It
    /// deliberately does NOT sum the two deficits: what "extends" should mean
    /// arithmetically is a founder ruling on consequence severity, not an
    /// engineering default, and summing would silently make the product harsher.
    /// Non-destructive now; the real rule is flagged for a ruling. (audit P1)
    ///
    /// WHAT "LARGER" MEANS CHANGED, without this line being edited. The comparison
    /// below reads `carriedDailyGap`, which until the §4.1 correction returned
    /// `originalGoal` — so it compared the two debts' ORIGINAL TARGETS, and a member
    /// who broke a 10,000-step session at 9,500 (gap 500) outranked one who broke a
    /// 4,000-step session at 0 (gap 4,000). It now compares outstanding gaps, which
    /// is what the paragraph above always claimed it did. Believed to be a
    /// correction rather than a policy change, but it is a real behavior change on
    /// the consequence path and is flagged for the same ruling.
    ///
    /// Still unresolved and NOT decided here: the comparison looks only at the
    /// primary metric, so a compound debt can lose to a larger single-metric one and
    /// take its secondary gap with it.
    static func saveDebt(_ debt: FitnessDebt, defaults: UserDefaults = AppGroup.defaults) {
        if let existing = loadStoredDebt(defaults: defaults), Date() < existing.endDate {
            let keepsLargerGoal = existing.carriedDailyGap > debt.carriedDailyGap
            let merged = keepsLargerGoal ? existing : debt
            TitheLog.session.info("carry-forward debt already open — keeping the larger obligation rather than overwriting")
            // Preserve the later end date regardless of which shape won.
            if existing.endDate > debt.endDate, !keepsLargerGoal {
                // The new debt is larger but the old window runs longer: store the
                // new debt, then let the old window stand by keeping the earlier
                // startDate, which is what produces the longer window.
                let extended = FitnessDebt(
                    goalType: debt.goalType,
                    originalGoal: debt.originalGoal,
                    completedProgress: debt.completedProgress,
                    secondaryGoalType: debt.secondaryGoalType,
                    secondaryOriginalGoal: debt.secondaryOriginalGoal,
                    secondaryCompletedProgress: debt.secondaryCompletedProgress,
                    startDate: existing.startDate,
                    weeklyBreakCount: debt.weeklyBreakCount
                )
                persist(extended, defaults: defaults)
                return
            }
            persist(merged, defaults: defaults)
            return
        }
        persist(debt, defaults: defaults)
    }

    private static func persist(_ debt: FitnessDebt, defaults: UserDefaults) {
        if let data = try? JSONEncoder().encode(debt) {
            defaults.set(data, forKey: AppGroup.Keys.activeFitnessDebt)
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
