import Foundation

// MARK: - TitheAmountPolicy

/// The member's per-session amount range — Decision #16 (2026-07-15): floor
/// $10 ("sends the right message"), cap $100. The server enforces the same
/// cap independently (`MAX_TRANSFER_AMOUNT` in backend/functions/index.js);
/// the floor is a product rule enforced at the choose surface and on load.
enum TitheAmountPolicy {
    static let floor: Double = 10
    static let cap: Double = 100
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
        let clamped = min(TitheAmountPolicy.cap, max(TitheAmountPolicy.floor, amount))
        AppGroup.defaults.set(clamped, forKey: AppGroup.Keys.titheAmount)
    }

    /// Returns nil if never set — callers should supply
    /// `TitheAmountPolicy.floor` as the default. Stored out-of-range values
    /// clamp on read: Decision #16 raised the floor $1 → $10 after installs
    /// existed with lower saved amounts, and the cap guard mirrors the
    /// server's independent MAX_TRANSFER_AMOUNT check.
    func loadTitheAmount() -> Double? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.titheAmount) != nil else { return nil }
        let stored = AppGroup.defaults.double(forKey: AppGroup.Keys.titheAmount)
        return min(TitheAmountPolicy.cap, max(TitheAmountPolicy.floor, stored))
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
