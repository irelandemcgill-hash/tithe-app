import Foundation
import Combine

// MARK: - SessionStore

/// ObservableObject that holds the full session history and exposes computed stats.
/// Persists sessions as a JSON-encoded [FocusSession] array in App Group UserDefaults.
class SessionStore: ObservableObject {

    @Published private(set) var sessions: [FocusSession] = []

    /// Set when load() found persisted data that failed to decode. While true,
    /// save() refuses to write — otherwise the empty in-memory array would
    /// overwrite the blob and permanently erase the user's session history.
    /// Cleared only by an explicit clear() (the user intentionally discarding it).
    private var loadFailed = false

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
        // The (possibly undecodable) blob is intentionally gone — writing is safe again.
        loadFailed = false
    }

    // MARK: - Readability

    /// True when the persisted session history exists but failed to decode.
    /// Distinct from "no sessions" — mirrors `ConsequenceStore.isUnreadable`
    /// (same corrupt-blob-vs-empty distinction, same reason: a two-state
    /// screen that only knows "empty" tells a member with real history that
    /// they have none). Added for Task 13 (Clarity) — the Clarity tab is the
    /// first consumer that needs this store's readability as a screen-level
    /// signal rather than a private load-time detail.
    var isUnreadable: Bool { loadFailed }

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
        guard !loadFailed else {
            TitheLog.session.error("SessionStore.save skipped — earlier decode failure; refusing to overwrite persisted session history")
            return
        }
        do {
            let data = try JSONEncoder().encode(sessions)
            AppGroup.defaults.set(data, forKey: AppGroup.Keys.sessionHistory)
        } catch {
            TitheLog.session.error("SessionStore.save failed to encode \(self.sessions.count) sessions — latest session NOT persisted: \(error)")
        }
    }

    private func load() -> [FocusSession] {
        // No data at all is the normal first-launch case — distinct from a
        // blob that exists but cannot be decoded.
        guard let data = AppGroup.defaults.data(forKey: AppGroup.Keys.sessionHistory) else {
            return []
        }
        do {
            return try JSONDecoder().decode([FocusSession].self, from: data)
        } catch {
            loadFailed = true
            TitheLog.session.error("SessionStore.load failed to decode session history (\(data.count) bytes) — running with empty in-memory history; persisted blob preserved: \(error)")
            return []
        }
    }
}
