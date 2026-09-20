import SwiftUI

// MARK: - FitnessExitDecisionView

/// Presented when a fitness (wellbeing) user confirms early exit via Gate 2.
///
/// TWO STATES, chosen by whether anything is actually owed (founder ruling R1,
/// 2026-08-09):
///
///   • DISCHARGED — every configured goal is already met. One acknowledgment and
///     one continue action. No option cards: both of them resolve to the same
///     clear-out for this member, so offering a choice between them is theatre.
///   • DECISION — something is outstanding. The two paths forward (charity removed
///     by founder ruling, build-23 walk, 2026-08-03 — fitness exits stay fitness):
///       A. Move to unlock now — apps stay locked until the goal is met.
///       B. Carry the gap forward — the GAP between goal and progress, split evenly
///          across FitnessDebt.carryForwardDays (spec §4.1, 2026-08-07). No
///          surcharge, and not the whole original goal repeated either.
///
/// Both states lead with the member's real progress against their target (spec
/// §4.4's own worked example: *"You've hit 6,400 of 10,000 steps."*). This screen is
/// a DECISION surface, so §4.4 permits its unlock framing; the reflective surfaces
/// do not get it.
///
/// A repeat early exit this week is stated as a fact below the fold, not narrated
/// above the decision — see `breakLine`.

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

    /// The repeat-break sentence. Spec §4.6 — *"let an accumulating record carry the
    /// weight instead of words."*
    ///
    /// This used to read "This is the third break this week. The pattern is on the
    /// record.", set in `immersiveDestructive` (the only saturated color on the
    /// screen) and placed ABOVE the options. Three things were wrong with that and
    /// only one of them was the wording: the color made a fact look like an alarm,
    /// the position framed the decision underneath it as a reprimand, and the second
    /// sentence narrated the surveillance rather than stating the fact.
    ///
    /// The COUNT stays. It is the same category of statement as "You've hit 6,400 of
    /// 10,000 steps" — the record, said plainly — and §4.6's other half is that the
    /// app notices. What went is the verdict attached to it.
    ///
    /// `.capitalized` is deliberately not used: it would render the numeric fallback
    /// "9th" as "9Th".
    ///
    /// The NOUN changed with UI spec §11.1 (2026-08-11): "break" → "early exit",
    /// the name the spec gives this event everywhere it names it. The ordinal
    /// builder is untouched and needs no change — it produces the word, never the
    /// phrase — so "9th early exit this week." falls out of the same branch that
    /// produced "9th break this week."
    static func breakLine(count: Int) -> String {
        let ordinal = breakOrdinal(count)
        return "\(ordinal.prefix(1).uppercased())\(ordinal.dropFirst()) early exit this week."
    }

    /// Static so the copy builders below stay pure. Same mapping as before.
    static func unitLabel(for goalType: String?) -> String {
        switch goalType {
        case "activeCalories": return "calories"
        case "exerciseMinutes": return "minutes"
        case "specificWorkout": return "workouts"
        default: return "steps"
        }
    }

    private var goalTypeLabel: String {
        Self.unitLabel(for: AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessGoalType))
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
        return Self.unitLabel(for: raw)
    }

    /// Same rule, applied to the second metric. Also via `FitnessDebt`.
    /// Non-private for the same reason as the primary.
    var secondaryCarriedDailyGap: Double {
        FitnessDebt.carriedDailyGap(
            target: AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryTarget),
            current: AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalSecondaryCurrent)
        )
    }

    // MARK: - R1 — which screen the member gets

    /// The two shapes this screen takes. Founder ruling R1 (2026-08-09).
    enum ExitState: Equatable {
        /// Something is outstanding — two option cards and a confirm.
        case decision
        /// Every configured goal is already met — acknowledgment and one action.
        case discharged
    }

    /// The state, decided by the SAME predicate the two branches behind the buttons
    /// use. Pure and static so the mapping is testable without hosting a view.
    ///
    /// It deliberately does not own a rule of its own. If `SessionService` decides a
    /// member has nothing to discharge, both `chooseFitnessDebt` and
    /// `chooseFitnessEarnBack` clear them out — so a screen that used its own
    /// arithmetic to decide what to render could offer two cards leading to one
    /// outcome, or hide a decision that was still real. That divergence is the exact
    /// shape the carried-gap duplicate took, one file over.
    static func exitState(
        target: Double,
        current: Double,
        secondaryTarget: Double?,
        secondaryCurrent: Double?
    ) -> ExitState {
        SessionService.fitnessObligationIsDischarged(
            target: target,
            current: current,
            secondaryTarget: secondaryTarget,
            secondaryCurrent: secondaryCurrent
        ) ? .discharged : .decision
    }

    /// The four App Group figures, read in the shape `SessionService` reads them.
    ///
    /// Re-read on every body evaluation on purpose. `refreshFitnessProgressForDecision`
    /// (spec §4.2) writes this pair while the screen is already up and bumps
    /// `fitnessProgressRevision`, which republishes `sessionService` and re-runs this.
    private var progress: (target: Double, current: Double, secondaryTarget: Double?, secondaryCurrent: Double?) {
        SessionService.fitnessProgressSnapshot(AppGroup.defaults)
    }

    /// Which screen to draw.
    ///
    /// THIS CAN FLIP WHILE THE MEMBER IS LOOKING AT IT, and that is correct rather
    /// than a defect: the §4.2 refresh is in flight when the screen appears, so a
    /// member who had already met their goal by the time they broke the session may
    /// be shown the decision for a beat before the true state lands. Two things
    /// follow, both deliberate:
    ///
    ///   • It is NOT suppressed or delayed. Holding the stale screen so the flip
    ///     cannot be seen would mean showing a member a carry figure they do not owe.
    ///   • It is NOT animated. The transition carries no `withAnimation`, so the swap
    ///     is instantaneous — a correction arriving, not a reward being revealed. A
    ///     spring or a fade here would read as the app congratulating them for having
    ///     already walked, which §4.6 forbids in the same breath as shaming.
    ///
    /// It cannot flip the other way inside one decision: day totals only climb, and
    /// the refresh writes only the two `current` keys.
    private var exitState: ExitState {
        let p = progress
        return Self.exitState(
            target: p.target,
            current: p.current,
            secondaryTarget: p.secondaryTarget,
            secondaryCurrent: p.secondaryCurrent
        )
    }

    // MARK: - Progress copy (pure)

    /// "6,400 of 10,000 steps", or "6,400 of 10,000 steps and 12 of 30 minutes" when
    /// the session is compound. Spec §4.4's worked example uses exactly this shape,
    /// and both states of this screen lead with it.
    ///
    /// The member's REAL current value is shown, including when it exceeds the
    /// target. "12,000 of 10,000" is odd-looking and true; clamping it to the target
    /// would be tidy-looking and invented, and this screen's whole job is being
    /// factual about the member's own figures.
    static func progressPhrase(
        current: Double,
        target: Double,
        unit: String,
        secondaryCurrent: Double?,
        secondaryTarget: Double?,
        secondaryUnit: String?
    ) -> String {
        let primary = "\(Int(current).formatted()) of \(Int(target).formatted()) \(unit)"
        guard let secondaryCurrent, let secondaryTarget, let secondaryUnit else { return primary }
        return "\(primary) and \(Int(secondaryCurrent).formatted()) of \(Int(secondaryTarget).formatted()) \(secondaryUnit)"
    }

    /// The discharged acknowledgment.
    ///
    /// Founder ruling R1 gives the register as *"You've already hit 10,000 of 10,000
    /// today — nothing owed."* This builder emits the same sentence with two
    /// departures, both deliberate: the unit is named ("10,000 of 10,000 steps",
    /// since the metric is configurable and a bare number is ambiguous), and the em
    /// dash becomes a full stop with a capital — "Nothing owed." stands on its own,
    /// the way "Carried." and "Cleared." do at the terminal. What this function
    /// actually produces is asserted verbatim in `FitnessExitDecisionCopyTests`; read
    /// that, not this paraphrase, for the shipped string.
    static func dischargedAcknowledgment(progressPhrase: String) -> String {
        "You've already hit \(progressPhrase) today. Nothing owed."
    }

    /// The decision screen's progress line.
    static func decisionProgressLine(progressPhrase: String) -> String {
        "You've hit \(progressPhrase)."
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

                    switch exitState {
                    case .discharged:
                        // R1: no option cards. Both of them discharge for this
                        // member, so a choice between them decides nothing.
                        continueButton
                    case .decision:
                        optionCards

                        Spacer().frame(height: 40)

                        confirmButton
                    }

                    Spacer().frame(height: 24)

                    goBackButton

                    // §4.6 — the count sits BELOW the way forward, in the same
                    // subdued color as everything else on the screen. Above the
                    // options and in the one saturated color, it framed the decision
                    // as a reprimand.
                    if isRepeatBreak {
                        Spacer().frame(height: 32)
                        breakRecordLine
                    }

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

            Text(subheadText)
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)
        }
    }

    /// Both states lead with the member's real figures (spec §4.4). The decision
    /// state's old subhead was "Two ways forward." — true, and it spent the one line
    /// above the fold on the screen's own structure instead of on the member's
    /// progress, which is what §4.4's worked example puts there.
    private var subheadText: String {
        let p = progress
        let phrase = Self.progressPhrase(
            current: p.current,
            target: p.target,
            unit: goalTypeLabel,
            secondaryCurrent: p.secondaryCurrent,
            secondaryTarget: p.secondaryTarget,
            secondaryUnit: secondaryGoalTypeLabel
        )
        switch exitState {
        case .discharged: return Self.dischargedAcknowledgment(progressPhrase: phrase)
        case .decision:   return Self.decisionProgressLine(progressPhrase: phrase)
        }
    }

    // MARK: - Repeat-Break Record Line

    private var breakRecordLine: some View {
        // `weeklyBreakCount` already counts THIS exit (`FitnessDebtManager.
        // incrementBreakCount()` runs in `confirmEarlyExit`, before this screen is
        // ever built) — the `+ 1` here double-counted it, so a genuine first break
        // (count 1) read "Second early exit this week." and a genuine second read
        // "Third". `breakOrdinal`'s own `case ..<2: return "first"` was written
        // assuming the count it would be handed did NOT yet include the current
        // exit; it never actually was handed that. This does not change WHETHER the
        // line renders (still gated by `isRepeatBreak`, unchanged, elsewhere on this
        // screen) — only the number it states. (words-only alternative to
        // 2026-09-20-fitness-first-break-is-not-a-repeat-pinned-file.patch, which
        // is NOT converted alongside this one — see that proposal's doc)
        Text(Self.breakLine(count: weeklyBreakCount))
            .font(TitheTypography.bodySmall)
            .foregroundColor(TitheColors.immersiveSubtle)
            .multilineTextAlignment(.center)
            .frame(maxWidth: 300)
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
                // Was "Carry the weight forward". "Weight" is punishment vocabulary —
                // it names a burden rather than the thing that actually moves, and
                // the arithmetic under the title has been the GAP since §4.1. The
                // title now names what the number below it is.
                title: "Carry the gap forward",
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
            // `.formatted()` on the secondary too: it was the one figure on this
            // screen printing ungrouped, so a 1,200-calorie compound target rendered
            // "1200 calories" beside "10,000 steps" in the same sentence. Same defect
            // `LedgerView.goalDescription` was hoisted static to prevent. (task #36
            // minor, free in a file already open)
            return "Apps stay blocked until you hit \(steps.formatted()) \(goalTypeLabel) and \(secondary.formatted()) \(secondaryLabel)."
        }
        let target = Int(AppGroup.defaults.double(forKey: AppGroup.Keys.fitnessGoalTarget))
        return "Apps stay blocked until you hit \(target.formatted()) \(goalTypeLabel)."
    }

    private var carryForwardSubtitle: String {
        Self.carriedGapSubtitle(
            primaryGap: carriedDailyGap,
            primaryUnit: goalTypeLabel,
            secondaryGap: secondaryGoalTypeLabel == nil ? nil : secondaryCarriedDailyGap,
            secondaryUnit: secondaryGoalTypeLabel,
            days: FitnessDebt.carryForwardDays
        )
    }

    /// What the carry costs per day, naming only the metrics that actually carry.
    ///
    /// A compound member who met their steps but not their minutes has a zero primary
    /// gap and a real secondary one, and this read "0 steps + 10 minutes per day" —
    /// a component that is not an obligation, stated as one, next to the one that is.
    /// Zero components are skipped.
    ///
    /// Both components zero is not the discharged case (that has its own screen and
    /// never reaches here): it is a member whose target key is absent, whom
    /// `chooseFitnessDebt` clears out through its own `target > 0` guard. The string
    /// below is what they see for the beat before they tap, and it is true.
    static func carriedGapSubtitle(
        primaryGap: Double,
        primaryUnit: String,
        secondaryGap: Double?,
        secondaryUnit: String?,
        days: Int
    ) -> String {
        guard let phrase = carriedGapPhrase(
            primaryGap: primaryGap, primaryUnit: primaryUnit,
            secondaryGap: secondaryGap, secondaryUnit: secondaryUnit
        ) else { return "Nothing carries forward." }
        return "\(phrase) per day for the next \(days) days."
    }

    /// Just the metrics that carry, named — "1,500 steps", "1,500 steps and 10
    /// minutes" — or nil when none of them do.
    ///
    /// Split out from the subtitle because `SessionCompleteView` states the same
    /// figures in a different sentence at the expiry terminal, and the zero-skipping
    /// rule must not exist twice. One rule, two sentences.
    static func carriedGapPhrase(
        primaryGap: Double,
        primaryUnit: String,
        secondaryGap: Double?,
        secondaryUnit: String?
    ) -> String? {
        var parts: [String] = []
        if primaryGap > 0 {
            parts.append("\(Int(primaryGap).formatted()) \(primaryUnit)")
        }
        if let secondaryGap, let secondaryUnit, secondaryGap > 0 {
            parts.append("\(Int(secondaryGap).formatted()) \(secondaryUnit)")
        }
        return parts.isEmpty ? nil : parts.joined(separator: " and ")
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

    // MARK: - Discharged Continue Button (R1)

    /// The single action on the discharged screen.
    ///
    /// WHY `chooseFitnessDebt` AND NOT `chooseFitnessEarnBack`. Both discharge — they
    /// share one predicate and one clear-out (`clearShields` → `clearActiveSession` →
    /// `.earlyExit`), so either would leave the member in the right state. They differ
    /// in what they check FIRST. `chooseFitnessEarnBack` runs
    /// `CompoundFitnessGoal.fromOnboarding()` and the HealthKit read-verification
    /// guard ahead of the discharge check, and either of those can produce the same
    /// clear-out for a completely different reason — so a discharged member with an
    /// unverified Health permission would exit correctly while the log recorded
    /// "health reads unverified". `chooseFitnessDebt`'s only gate ahead of the
    /// discharge check is `target > 0`, which a discharged member necessarily passes
    /// (the predicate returns false for a zero target). It is the branch whose reason
    /// for clearing out is the reason the member is seeing this screen.
    ///
    /// The label uses unlock framing, which §4.4 permits here: this is a decision
    /// surface, and unlocking is what the tap does. (Alternative considered and not
    /// shipped: "Return to yourself", the existing earn-back CTA — rejected because
    /// it is bound to the other branch's label and reads as "resume the session".)
    private var continueButton: some View {
        Button {
            TitheHaptics.action()
            sessionService.chooseFitnessDebt()
        } label: {
            Text("Unlock my apps")
                .font(TitheTypography.ctaMedium)
                .foregroundColor(TitheColors.espressoDeep)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                        .fill(TitheColors.cream)
                )
        }
        .accessibilityHint("Ends the session. Nothing is owed — your apps unlock now.")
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
            Text(CopyBank.FitnessExit.goBackLabel)
                .font(TitheTypography.labelMedium)
                .foregroundColor(TitheColors.immersiveSubtle)
                // Safety escape from the fitness consequence flow — same
                // 44×44pt minimum target requirement as the standard
                // EarlyExitDecisionView counterpart.
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(CopyBank.FitnessExit.goBackLabel)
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
    /// 2026-09-10 amendment (founder ruling 2 / 7 / 14, R5/R6/R7): whenever a
    /// stored debt exists, at any age, this keeps whichever obligation is
    /// larger (comparing `carriedDailyGap`, the outstanding gap, not the
    /// original target), ALWAYS keeps the original `startDate` (R1: the
    /// clock never resets), and sets `latestBreakDate` to the new break's
    /// date (R6: reopening the 48-hour window on the stored, larger
    /// commitment, Reading A). `weeklyBreakCount` carries from the new
    /// debt. Debts never add together (R7): the previous "extend the
    /// window" branch, which kept a longer-running smaller debt over a
    /// larger, shorter one, is gone; there is one merge rule now, not two.
    ///
    /// Still unresolved and NOT decided here: the comparison looks only at
    /// the primary daily figure (`carriedDailyGap`), so a compound debt can
    /// lose to a larger single-metric one and drop its secondary gap along
    /// with it. Carried in the register, not fixed by this amendment.
    static func saveDebt(_ debt: FitnessDebt, defaults: UserDefaults = AppGroup.defaults) {
        guard let existing = loadStoredDebt(defaults: defaults) else {
            persist(debt, defaults: defaults)
            return
        }
        let keepsExistingFigures = existing.carriedDailyGap > debt.carriedDailyGap
        let winner = keepsExistingFigures ? existing : debt
        TitheLog.session.info("carry-forward debt already open, keeping the larger obligation, the original start date, and reopening the earn-back window on the new break")
        let merged = FitnessDebt(
            goalType: winner.goalType,
            originalGoal: winner.originalGoal,
            completedProgress: winner.completedProgress,
            secondaryGoalType: winner.secondaryGoalType,
            secondaryOriginalGoal: winner.secondaryOriginalGoal,
            secondaryCompletedProgress: winner.secondaryCompletedProgress,
            startDate: existing.startDate,
            weeklyBreakCount: debt.weeklyBreakCount,
            latestBreakDate: debt.latestBreakDate
        )
        persist(merged, defaults: defaults)
    }

    private static func persist(_ debt: FitnessDebt, defaults: UserDefaults) {
        if let data = try? JSONEncoder().encode(debt) {
            defaults.set(data, forKey: AppGroup.Keys.activeFitnessDebt)
        }
    }

    /// Reads the closed-debt history: every debt this manager has ever
    /// closed, settled or lapsed, most recent appended last.
    static func loadHistory(defaults: UserDefaults = AppGroup.defaults) -> [FitnessDebtHistoryEntry] {
        guard let data = defaults.data(forKey: AppGroup.Keys.fitnessDebtHistory),
              let history = try? JSONDecoder().decode([FitnessDebtHistoryEntry].self, from: data) else {
            return []
        }
        return history
    }

    /// The ONE way a carried fitness debt is ever removed: append a history
    /// entry recording how it closed, then remove the active key. Settlement
    /// callers, the Debt Settle deck's "Give instead" and Community's own
    /// settlement surface, pass `.settled`. The day-14 ceiling sweep
    /// (`SessionService.expireStaleFitnessDebtIfNeeded`) passes `.lapsed`.
    /// "Carry it forward" is deliberately NOT a caller: it does nothing but
    /// dismiss, and the debt stays open with the same `startDate` (R8).
    static func closeDebt(outcome: FitnessDebtOutcome, defaults: UserDefaults = AppGroup.defaults) {
        guard let debt = loadStoredDebt(defaults: defaults) else { return }
        var history = loadHistory(defaults: defaults)
        history.append(FitnessDebtHistoryEntry(debt: debt, outcome: outcome, closedAt: Date()))
        // If the history write fails, the debt must stay active rather than
        // vanish unrecorded: a failed write here leaves it in the App Group
        // for the next sweep to try again, which is the only outcome R4 allows.
        guard let data = try? JSONEncoder().encode(history) else {
            TitheLog.session.error("failed to encode fitness debt history; leaving the active debt in place for the next sweep")
            return
        }
        defaults.set(data, forKey: AppGroup.Keys.fitnessDebtHistory)
        defaults.removeObject(forKey: AppGroup.Keys.activeFitnessDebt)
    }

    /// Thin wrapper over `closeDebt(outcome: .settled)` so every existing
    /// "Give instead" / community-settlement caller needs no rename (R9).
    static func clearDebt(defaults: UserDefaults = AppGroup.defaults) {
        closeDebt(outcome: .settled, defaults: defaults)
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
