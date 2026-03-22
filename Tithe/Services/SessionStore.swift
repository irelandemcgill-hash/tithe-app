import Foundation
import Combine

// MARK: - SessionStore

/// ObservableObject that holds the full session history and exposes computed stats.
/// Persists sessions as a JSON-encoded [FocusSession] array in App Group UserDefaults.
class SessionStore: ObservableObject {

    @Published private(set) var sessions: [FocusSession] = []

    init() {
        sessions = load()
    }

    // MARK: - Write

    func record(_ session: FocusSession) {
        sessions.append(session)
        save()
    }

    func clear() {
        sessions = []
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.sessionHistory)
    }

    // MARK: - Computed Stats

    var totalSessions: Int {
        sessions.count
    }

    var totalFocusMinutes: Int {
        sessions.reduce(0) { $0 + $1.durationSeconds } / 60
    }

    var focusHoursFormatted: String {
        let totalMinutes = totalFocusMinutes
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours == 0 && minutes == 0 { return "0m" }
        if hours == 0 { return "\(minutes)m" }
        if minutes == 0 { return "\(hours)h" }
        return "\(hours)h \(minutes)m"
    }

    var streak: Int {
        computeStreak()
    }

    // MARK: - Streak Logic

    private func computeStreak() -> Int {
        let completedDays = sessions
            .filter { $0.outcome == .completed }
            .map { Calendar.current.startOfDay(for: $0.endedAt) }
        let uniqueDays = Set(completedDays).sorted(by: >)  // newest first

        guard !uniqueDays.isEmpty else { return 0 }

        var streak = 0
        var checkDay = Calendar.current.startOfDay(for: Date())

        for day in uniqueDays {
            if day == checkDay {
                streak += 1
                checkDay = Calendar.current.date(byAdding: .day, value: -1, to: checkDay)!
            } else if day < checkDay {
                break  // gap found
            }
        }
        return streak
    }

    // MARK: - Persistence

    private func save() {
        guard let data = try? JSONEncoder().encode(sessions) else { return }
        AppGroup.defaults.set(data, forKey: AppGroup.Keys.sessionHistory)
    }

    private func load() -> [FocusSession] {
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.sessionHistory),
              let decoded = try? JSONDecoder().decode([FocusSession].self, from: data)
        else { return [] }
        return decoded
    }
}
