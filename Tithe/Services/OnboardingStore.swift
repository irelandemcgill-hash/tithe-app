import Foundation

// MARK: - TitheAmountPolicy

/// The member's per-session amount range — floor $10 ("sends the right
/// message", Decision #16, 2026-07-15), cap $200 (founder ruling F2a,
/// re-ruled 2026-08-13). Both are product rules enforced at the choose
/// surface and on load.
///
/// NO SERVER SURFACE ENFORCES A CEILING TODAY. The prior comment here claimed
/// the backend enforced the same cap independently via `MAX_TRANSFER_AMOUNT`
/// in backend/functions/index.js. That symbol was deleted with the whole
/// Dwolla integration on 2026-08-06 (`7c93a00`), and no callable accepts an
/// amount as a parameter. Precisely: exactly ONE server surface reads an
/// amount at all — `onConsequenceRecord` (backend/functions/index.js:694-718),
/// a Firestore trigger that validates only POSITIVITY (`> 0`, no upper bound)
/// on a client-written value and feeds the community aggregate
/// `totalRedirectedAllTime`. It gates no money and refuses no stake.
///
/// So this cap is client-side only, and the drift in the comment it replaced
/// is what produced F2a's false premise — which is why this one states the
/// narrow truth rather than a comfortable absolute. The $200 ceiling lands
/// server-side as a requirement of the verified self-transfer rail plan (D1,
/// Decisions #23-#27); until that rail ships there is nothing to mirror.
enum TitheAmountPolicy {
    static let floor: Double = 10
    static let cap: Double = 200

    /// The one clamp for a member CHOOSING an amount: the onboarding dial's
    /// VoiceOver adjust, `OnboardingStore`'s save/load, and the schedule
    /// editor's typed field. The range lives in exactly one place, so the
    /// schedule editor's old `min(max(v, 1), 100)` literal — which is how a
    /// policy change could leave one surface silently truncating — cannot
    /// recur.
    ///
    /// It is deliberately NOT universal: `ScheduleEditorView`'s PREFILL path
    /// clamps the cap only, because raising the floor must not rewrite a stake
    /// a member stored under an older policy. See `clampPrefilledAmount`.
    static func clamp(_ amount: Double) -> Double {
        min(cap, max(floor, amount))
    }
}

// MARK: - FitnessGoalPolicy

/// Fitness earn-back goal ranges — founder ruling 2026-07-20: steps
/// 8,000–30,000, active minutes 30–180. Clamped both directions on save
/// AND load (TitheAmountPolicy pattern) so legacy stored goals ride into
/// range. The calories benchmark is untouched by this ruling.
enum FitnessGoalPolicy {
    static let stepsFloor = 8_000
    static let stepsCap = 30_000
    static let minutesFloor = 30
    static let minutesCap = 180
    // Build 24 (fitness editor) — recommended defaults, founder may veto:
    static let caloriesFloor = 100
    static let caloriesCap = 1_500
    static let workoutsFloor = 1
    static let workoutsCap = 5
}

// MARK: - MonthlyStandardPolicy

/// The member's own monthly reclaimed-hours bar — founder ruling R7
/// (2026-08-12). Clamped on save AND load, the `TitheAmountPolicy` /
/// `FitnessGoalPolicy` pattern, so no surface can render a standard outside
/// the band even if a future write path slips past the dial.
///
/// The bounds exist to exclude exactly two dishonest ends, and nothing else.
/// They are not a judgement about whether a member's bar is worthy — spec §2.2
/// forbids the product having an opinion about the person — so the band is as
/// wide as arithmetic allows:
///
/// **Floor, 1 hour.** Zero is the real hazard. The module divides reclaimed
/// time by the standard to produce its progress fraction and subtracts to
/// produce "18h remaining"; at zero the fraction is undefined and the member
/// is at 100% of nothing before the month begins. That is the fabricated
/// 60-hour bar's arithmetic wearing the opposite sign. One hour is the
/// smallest bar that is still a bar. A member who wants a modest standard is
/// entitled to one.
///
/// **Cap, 300 hours.** A calendar month holds 720 to 744 hours, of which
/// roughly 500 are waking. 300 hours is ten hours of shielded session every
/// single day of a thirty-day month — already the outer edge of reachable.
/// Past it the progress bar is a guaranteed shortfall and "412h remaining" is
/// a number the member can never move, which is a different way of putting an
/// untrue figure on the Home screen.
///
/// Whole hours only. The two rendered figures are whole-hour counts
/// ("42 / 60 hours", "18h remaining"), so a stored 60.5 would be a precision
/// the surface cannot show and the member cannot check.
enum MonthlyStandardPolicy {
    static let floorHours: Double = 1
    static let capHours: Double = 300

    /// The adjuster's increment at a given value. Same idea as
    /// `FitnessGoalPolicy`'s per-metric step (500 for steps, 5 for minutes,
    /// 1 for workouts) one level in: the step matches the scale of the number.
    /// A member picking three hours gets hour resolution; a member picking
    /// sixty is not asked for sixty taps.
    static func step(at hours: Int) -> Int { hours < 24 ? 1 : 5 }

    /// One step up, clamped to the cap. Pure, so the dial's arithmetic is
    /// testable without a view.
    static func increment(_ hours: Int) -> Int {
        min(Int(capHours), hours + step(at: hours))
    }

    /// One step down, clamped to the floor. The step is measured just BELOW
    /// the current value so the lattice is symmetric: 24 steps down to 23
    /// (hour resolution under 24), 29 steps down to 24.
    static func decrement(_ hours: Int) -> Int {
        max(Int(floorHours), hours - step(at: hours - 1))
    }

    /// Where the editor's dial starts for a member who has never set a
    /// standard. This is an EDITOR STARTING POSITION, never a stored or read
    /// default: nothing persists until the member taps Save, and
    /// `loadMonthlyStandardHours()` returns nil for an absent key regardless
    /// of this value. Do not read it anywhere outside the editor.
    /// BOTH adjust buttons enter the range at this value — minus included, so
    /// a first tap on minus lands the dial at 20 rather than below it — which
    /// is harmless for the same reason: nothing persists without Save.
    static let editorStartHours = 20
}

// MARK: - OnboardingStore

/// Persists extension-relevant onboarding state to the App Group shared container.
/// Accessible from the main app. Extensions read raw values via AppGroup.Keys directly.
///
/// Follows the same save/load/clear shape as LinkedAccountStore.
struct OnboardingStore {

    // MARK: - isOnboardingComplete

    func saveIsOnboardingComplete(_ value: Bool) {
        AppGroup.defaults.set(value, forKey: AppGroup.Keys.isOnboardingComplete)
    }

    func loadIsOnboardingComplete() -> Bool {
        AppGroup.defaults.bool(forKey: AppGroup.Keys.isOnboardingComplete)
    }

    // MARK: - selectedMethod

    func saveSelectedMethod(_ method: TitheMethod?) {
        if let method {
            AppGroup.defaults.set(method.rawValue, forKey: AppGroup.Keys.selectedMethod)
        } else {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
        }
    }

    func loadSelectedMethod() -> TitheMethod? {
        guard let raw = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod) else { return nil }
        return TitheMethod(rawValue: raw)
    }

    // MARK: - titheAmount

    /// Clamped to policy range on write AND read (build-16 sweep, security
    /// P1): the pair guarantees no surface can display or dispatch an
    /// out-of-range amount even if a future write path slips past the dial.
    func saveTitheAmount(_ amount: Double) {
        AppGroup.defaults.set(TitheAmountPolicy.clamp(amount), forKey: AppGroup.Keys.titheAmount)
    }

    /// Returns nil if never set — callers should supply
    /// `TitheAmountPolicy.floor` as the default. Stored out-of-range values
    /// clamp on read: Decision #16 raised the floor $1 → $10 after installs
    /// existed with lower saved amounts. The cap guard mirrors nothing on the
    /// server (see `TitheAmountPolicy` — there is no server ceiling today);
    /// it is the client's own last line before an amount reaches a surface.
    func loadTitheAmount() -> Double? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.titheAmount) != nil else { return nil }
        let stored = AppGroup.defaults.double(forKey: AppGroup.Keys.titheAmount)
        return TitheAmountPolicy.clamp(stored)
    }

    // MARK: - stepsBenchmark

    func saveStepsBenchmark(_ steps: Int) {
        let clamped = min(FitnessGoalPolicy.stepsCap, max(FitnessGoalPolicy.stepsFloor, steps))
        AppGroup.defaults.set(clamped, forKey: AppGroup.Keys.stepsBenchmark)
    }

    /// Returns nil if never set — callers should supply a default (the policy
    /// floor). Stored values clamp into policy range on the way out too, so
    /// legacy goals saved under the old 2,000–15,000 range ride up.
    func loadStepsBenchmark() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.stepsBenchmark) != nil else { return nil }
        let stored = AppGroup.defaults.integer(forKey: AppGroup.Keys.stepsBenchmark)
        return min(FitnessGoalPolicy.stepsCap, max(FitnessGoalPolicy.stepsFloor, stored))
    }

    // MARK: - caloriesBenchmark

    func saveCaloriesBenchmark(_ calories: Int) {
        AppGroup.defaults.set(calories, forKey: AppGroup.Keys.caloriesBenchmark)
    }

    /// Returns nil if never set — callers should supply a default (e.g. 200).
    func loadCaloriesBenchmark() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.caloriesBenchmark) != nil else { return nil }
        return AppGroup.defaults.integer(forKey: AppGroup.Keys.caloriesBenchmark)
    }

    // MARK: - activeMinutesBenchmark (optional secondary fitness goal)

    func saveActiveMinutesBenchmark(_ minutes: Int) {
        let clamped = min(FitnessGoalPolicy.minutesCap, max(FitnessGoalPolicy.minutesFloor, minutes))
        AppGroup.defaults.set(clamped, forKey: AppGroup.Keys.activeMinutesBenchmark)
    }

    /// Returns nil if never set — callers should supply a default (the policy
    /// floor). Clamps stored values into policy range on load (legacy 10–90).
    func loadActiveMinutesBenchmark() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.activeMinutesBenchmark) != nil else { return nil }
        let stored = AppGroup.defaults.integer(forKey: AppGroup.Keys.activeMinutesBenchmark)
        return min(FitnessGoalPolicy.minutesCap, max(FitnessGoalPolicy.minutesFloor, stored))
    }

    /// Build 24 — member-selectable primary metric. Unknown/absent → .steps.
    func savePrimaryGoalType(_ type: FitnessGoalType) {
        AppGroup.defaults.set(type.rawValue, forKey: AppGroup.Keys.fitnessPrimaryType)
    }

    func loadPrimaryGoalType() -> FitnessGoalType {
        FitnessGoalType(rawValue: AppGroup.defaults.string(forKey: AppGroup.Keys.fitnessPrimaryType) ?? "") ?? .steps
    }

    func saveWorkoutsBenchmark(_ workouts: Int) {
        AppGroup.defaults.set(min(max(workouts, FitnessGoalPolicy.workoutsFloor), FitnessGoalPolicy.workoutsCap),
                              forKey: AppGroup.Keys.workoutsBenchmark)
    }

    func loadWorkoutsBenchmark() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.workoutsBenchmark) != nil else { return nil }
        return min(max(AppGroup.defaults.integer(forKey: AppGroup.Keys.workoutsBenchmark),
                       FitnessGoalPolicy.workoutsFloor), FitnessGoalPolicy.workoutsCap)
    }

    func saveActiveMinutesEnabled(_ enabled: Bool) {
        AppGroup.defaults.set(enabled, forKey: AppGroup.Keys.activeMinutesEnabled)
    }

    /// Defaults to false (off) when never set.
    func loadActiveMinutesEnabled() -> Bool {
        AppGroup.defaults.bool(forKey: AppGroup.Keys.activeMinutesEnabled)
    }

    // MARK: - destinationType

    func saveDestinationType(_ type: DestinationType) {
        AppGroup.defaults.set(type.rawValue, forKey: AppGroup.Keys.destinationType)
    }

    /// Returns nil if never set — callers should supply a default (e.g. .savings).
    func loadDestinationType() -> DestinationType? {
        guard let raw = AppGroup.defaults.string(forKey: AppGroup.Keys.destinationType) else { return nil }
        return DestinationType(rawValue: raw)
    }

    // MARK: - destinationName (STAGED — C2, no live wiring)

    /// The member's own name for where the money goes ("the house").
    /// Behavioral grounding (CONSUMER-BEHAVIOR.md): labeled earmarking
    /// measurably hardens the mental account — the strongest sting-preserver
    /// available within brand law for the me-to-me consequence. Stored
    /// sanitized; nil/empty writes clear the key.
    func saveDestinationName(_ name: String?) {
        if let cleaned = DestinationNaming.sanitize(name) {
            AppGroup.defaults.set(cleaned, forKey: AppGroup.Keys.destinationName)
        } else {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.destinationName)
        }
    }

    /// Returns nil if the member never named the destination.
    func loadDestinationName() -> String? {
        AppGroup.defaults.string(forKey: AppGroup.Keys.destinationName)
    }

    // MARK: - monthlyStandardHours (founder ruling R7)

    /// Saves the member's monthly reclaimed-hours bar, rounded to whole hours
    /// and clamped into `MonthlyStandardPolicy`'s band.
    ///
    /// Passing nil CLEARS the key, which is what "remove my standard" means:
    /// the member returns to unset, and the Home module returns to absent.
    /// Clearing is a first-class outcome here, not an error path — a member
    /// who no longer wants a bar must be able to have no bar, rather than the
    /// smallest one the dial can express.
    func saveMonthlyStandardHours(_ hours: Double?) {
        guard let hours else {
            AppGroup.defaults.removeObject(forKey: AppGroup.Keys.monthlyStandardHours)
            return
        }
        let clamped = min(MonthlyStandardPolicy.capHours,
                          max(MonthlyStandardPolicy.floorHours, hours.rounded()))
        AppGroup.defaults.set(clamped, forKey: AppGroup.Keys.monthlyStandardHours)
    }

    /// Returns nil when the member has never set a standard. There is NO
    /// caller-supplied default for this one, unlike every load above it: the
    /// absence is the product behaviour, not a gap for a caller to fill.
    ///
    /// The `object(forKey:)` guard is load-bearing rather than stylistic.
    /// `double(forKey:)` returns 0 for an absent key, and a 0-hour standard
    /// puts every member permanently at 100% of a bar nobody set — the
    /// fabricated 60-hour progress bar this feature exists to replace,
    /// reintroduced by a silent zero.
    func loadMonthlyStandardHours() -> Double? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.monthlyStandardHours) != nil else { return nil }
        let stored = AppGroup.defaults.double(forKey: AppGroup.Keys.monthlyStandardHours)
        return min(MonthlyStandardPolicy.capHours,
                   max(MonthlyStandardPolicy.floorHours, stored.rounded()))
    }

    // MARK: - clear

    /// Removes all onboarding fields from the App Group container.
    func clear() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.isOnboardingComplete)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedMethod)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.titheAmount)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.stepsBenchmark)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.caloriesBenchmark)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeMinutesBenchmark)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.activeMinutesEnabled)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.destinationType)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.destinationName)
        // MEMBER DATA — deletion inventory, task #42 (Delete Account blast
        // radius). The monthly standard is a figure the member typed; it goes
        // out with the account. The live deletion path is
        // `OnboardingState.reset()`, which removes the same key via
        // `saveMonthlyStandardHours(nil)`; both must stay listed.
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.monthlyStandardHours)

        // MEMBER DATA — deletion inventory, task #42 (Delete Account blast
        // radius). The saved algorithm audit (founder ruling G2). THIS
        // METHOD HAS ZERO PRODUCTION CALLERS — the live deletion path is
        // `OnboardingState.reset()`, which purges the same data via
        // `AuditResultStore().clear()`. Kept here anyway so this store's own
        // inventory stays complete for its own test suite (this file's
        // setUp/tearDown rely on `clear()` leaving a genuinely clean suite).
        AuditResultStore().clear()

        // MEMBER DATA — deletion inventory, task #42 (Delete Account blast
        // radius). Clarity Slice 1: the member's standing intention and the
        // record of what happened to their committed windows. THIS METHOD HAS
        // ZERO PRODUCTION CALLERS — the live deletion path is
        // `OnboardingState.reset()`, which purges the same data via
        // `IntentionStore().clear()` and `ScheduledOccurrenceStore().clear()`.
        // Kept here anyway so this store's own inventory stays complete for
        // its own test suite.
        IntentionStore().clear()
        ScheduledOccurrenceStore().clear()
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.clarityOccurrenceWatermark)
    }
}

// MARK: - DestinationNaming (STAGED layer — C2)

/// Pure sanitation + display composition for the member-named savings
/// destination. STAGED: no live surface consumes this yet (no greenlight
/// note in .planning as of 2026-07-06 — see NORTH-STAR-SYNTHESIS §4).
/// When wired, the fork, the Live Activity, and settlement copy compose
/// their consequence lines through `consequenceLine` so the member's own
/// words appear everywhere the stake is spoken.
enum DestinationNaming {

    /// Trim + collapse inner whitespace runs + hard cap. 24 characters keeps
    /// the possessive line renderable at the fork's display size (the fork's
    /// amount line is the most important line in the app; a name that wraps
    /// it is a name that broke it).
    static let maxLength = 24

    static func sanitize(_ raw: String?) -> String? {
        guard let raw else { return nil }
        let collapsed = raw
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        guard !collapsed.isEmpty else { return nil }
        return String(collapsed.prefix(maxLength))
    }

    /// "$5 to the house if you break early" — the Dashboard's shipped
    /// consequence wording with the member's words in place of the generic
    /// label. Falls back to the exact shipped line when no name is set, so
    /// wiring this in changes nothing for members who never name.
    static func consequenceLine(amount: Int, fallbackLabel: String, customName: String?) -> String {
        let destination = sanitize(customName) ?? fallbackLabel
        return "$\(amount) to \(destination) if you break early"
    }
}
