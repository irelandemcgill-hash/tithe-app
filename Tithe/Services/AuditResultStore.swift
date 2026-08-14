import Foundation

// MARK: - AuditResultStore

/// The one door between `AuditResult` and disk. Mirrors `PresetStore`: App
/// Group defaults, JSON, no observation. Injectable defaults so tests never
/// touch the real suite.
struct AuditResultStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
    }

    func save(_ result: AuditResult) {
        guard let data = try? JSONEncoder().encode(result) else { return }
        defaults.set(data, forKey: AppGroup.Keys.auditResult)
    }

    /// nil when nothing was ever saved, and nil when the blob cannot be
    /// decoded — a corrupt audit is no audit, never a half-restored one.
    func load() -> AuditResult? {
        guard let data = defaults.data(forKey: AppGroup.Keys.auditResult) else { return nil }
        return try? JSONDecoder().decode(AuditResult.self, from: data)
    }

    func clear() {
        defaults.removeObject(forKey: AppGroup.Keys.auditResult)
    }
}
