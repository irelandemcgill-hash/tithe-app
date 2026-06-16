import Foundation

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

    func saveTitheAmount(_ amount: Double) {
        AppGroup.defaults.set(amount, forKey: AppGroup.Keys.titheAmount)
    }

    /// Returns nil if never set — callers should supply a default (e.g. 5.0).
    func loadTitheAmount() -> Double? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.titheAmount) != nil else { return nil }
        return AppGroup.defaults.double(forKey: AppGroup.Keys.titheAmount)
    }

    // MARK: - stepsBenchmark

    func saveStepsBenchmark(_ steps: Int) {
        AppGroup.defaults.set(steps, forKey: AppGroup.Keys.stepsBenchmark)
    }

    /// Returns nil if never set — callers should supply a default (e.g. 5000).
    func loadStepsBenchmark() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.stepsBenchmark) != nil else { return nil }
        return AppGroup.defaults.integer(forKey: AppGroup.Keys.stepsBenchmark)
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
        AppGroup.defaults.set(minutes, forKey: AppGroup.Keys.activeMinutesBenchmark)
    }

    /// Returns nil if never set — callers should supply a default (e.g. 30).
    func loadActiveMinutesBenchmark() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.activeMinutesBenchmark) != nil else { return nil }
        return AppGroup.defaults.integer(forKey: AppGroup.Keys.activeMinutesBenchmark)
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
    }
}
