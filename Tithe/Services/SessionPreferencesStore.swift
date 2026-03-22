import Foundation

// MARK: - SessionPreferencesStore

/// Struct that persists the user's last-used session preferences (duration + selected apps)
/// independently in App Group UserDefaults so they survive app restarts.
struct SessionPreferencesStore {

    // MARK: Duration

    func saveDuration(_ minutes: Int) {
        AppGroup.defaults.set(minutes, forKey: AppGroup.Keys.focusDurationMinutes)
    }

    /// Returns nil (not zero) when no duration has ever been saved.
    func loadDuration() -> Int? {
        guard AppGroup.defaults.object(forKey: AppGroup.Keys.focusDurationMinutes) != nil else { return nil }
        return AppGroup.defaults.integer(forKey: AppGroup.Keys.focusDurationMinutes)
    }

    // MARK: Selected Apps

    func saveSelectedApps(_ names: [String]) {
        guard let data = try? JSONEncoder().encode(names) else { return }
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.selectedAppNames)
    }

    /// Returns nil (not empty array) when no apps have ever been saved.
    func loadSelectedApps() -> [String]? {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.selectedAppNames),
              let names = try? JSONDecoder().decode([String].self, from: data)
        else { return nil }
        return names
    }

    // MARK: Clear

    func clear() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.focusDurationMinutes)
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.selectedAppNames)
    }
}
