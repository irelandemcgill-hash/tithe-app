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
        // Activation funnel timestamps (write-once; no-ops after the first).
        ActivationMilestones.record(.firstSessionRecorded)
        if session.outcome == .completed {
            ActivationMilestones.record(.firstSessionCompleted)
        }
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

    /// Deprecated. Use `sessionsLast30Days` instead.
    ///
    /// The consecutive-day streak counter was retired because Tithe's own
    /// Algorithm Audit critiques exactly this mechanic ("Snapchat counts your
    /// streak. Why?") — running it on the dashboard while telling users to
    /// notice it elsewhere was philosophically incoherent. Density over a
    /// rolling window is a less manipulable measure of intentional practice.
    /// Property retained because SchemaV1.UserStats.streakCount still writes
    /// it; remove in the next schema migration.
    var streak: Int {
        computeStreak()
    }

    /// Number of distinct days within the last 30 calendar days on which the
    /// user completed at least one focus session. Replaces `streak` as the
    /// dashboard's primary practice metric. The 30-day rolling window is
    /// resistant to single-day gaps (an off day does not zero out the
    /// number) and harder to game than a strict consecutive counter.
    ///
    /// Computed on-the-fly — no schema migration was required because
    /// SessionStore already iterates the session array for `streak`. The
    /// per-render cost is bounded by ~30 unique-day reduction over the
    /// recent slice of history.
    var sessionsLast30Days: Int {
        let now = Date()
        let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: now) ?? now
        let recentCompletedDays = sessions
            .filter { $0.outcome == .completed && $0.endedAt >= thirtyDaysAgo }
            .map { Calendar.current.startOfDay(for: $0.endedAt) }
        return Set(recentCompletedDays).count
    }

    // MARK: - Streak Logic (deprecated — see sessionsLast30Days)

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
