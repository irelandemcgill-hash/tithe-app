import Foundation

// MARK: - PresetStore

/// Struct that persists a [SessionPreset] array to App Group UserDefaults via JSON.
struct PresetStore {

    func save(_ presets: [SessionPreset]) {
        guard let data = try? JSONEncoder().encode(presets) else { return }
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.presets)
    }

    func load() -> [SessionPreset] {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.presets),
              let decoded = try? JSONDecoder().decode([SessionPreset].self, from: data)
        else { return [] }
        return decoded
    }

    func clear() {
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.presets)
    }
}
