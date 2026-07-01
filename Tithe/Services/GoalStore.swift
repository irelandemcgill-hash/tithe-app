import Foundation

// MARK: - GoalStore

/// Append/edit/remove persistence for `Goal`, mirroring `ConsequenceStore`'s
/// shape exactly (injectable UserDefaults, JSON-encoded array). Bright
/// Studios brief, task #85 — not yet wired to any screen.
struct GoalStore {

    private static let key = "tithe.goals"

    private let defaults: UserDefaults

    /// - Parameter defaults: Defaults suite to use. Defaults to `AppGroup.defaults`.
    ///   Pass an isolated suite in unit tests.
    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
    }

    // MARK: - Read

    func loadAll() -> [Goal] {
        guard let data = defaults.data(forKey: Self.key),
              let decoded = try? JSONDecoder().decode([Goal].self, from: data)
        else { return [] }
        return decoded
    }

    // MARK: - Write

    /// Appends a new goal. Does not de-duplicate by name — the audit and a
    /// manual add could legitimately produce the same wording; de-dup is a
    /// display-layer concern for whichever screen lists these, not this store.
    func add(_ goal: Goal) {
        var goals = loadAll()
        goals.append(goal)
        save(goals)
    }

    /// Removes a goal by id. No-op if the id is not found.
    func remove(id: UUID) {
        var goals = loadAll()
        goals.removeAll { $0.id == id }
        save(goals)
    }

    func save(_ goals: [Goal]) {
        guard let data = try? JSONEncoder().encode(goals) else { return }
        defaults.set(data, forKey: Self.key)
    }

    // MARK: - Clear

    func clear() {
        defaults.removeObject(forKey: Self.key)
    }
}
