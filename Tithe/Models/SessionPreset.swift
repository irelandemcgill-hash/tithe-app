import Foundation

// MARK: - SessionPreset

/// A user-saved combination of duration and blocked apps for one-tap repeat.
struct SessionPreset: Codable, Identifiable {
    let id: UUID
    var name: String               // user-typed, e.g. "Deep Work"
    var durationMinutes: Int
    var selectedAppNames: [String]
    var lastUsedAt: Date?          // for ordering "most recent 3" in Dashboard pills
}
