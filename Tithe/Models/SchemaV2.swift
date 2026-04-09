import SwiftData
import Foundation

enum SchemaV2: VersionedSchema {
    static var versionIdentifier = Schema.Version(2, 0, 0)
    static var models: [any PersistentModel.Type] {
        SchemaV1.models + [FocusSession.self]
    }
}

// MARK: - FocusSession

extension SchemaV2 {

    @Model
    final class FocusSession {
        @Attribute(.unique) var id: UUID
        var startedAt: Date
        var endedAt: Date
        var durationSeconds: Int
        var targetDurationSeconds: Int
        var selectedAppNames: [String]
        /// Stored as SessionOutcome.rawValue — SwiftData cannot store custom enums directly
        var outcome: String

        init(
            id: UUID = UUID(),
            startedAt: Date,
            endedAt: Date,
            durationSeconds: Int,
            targetDurationSeconds: Int,
            selectedAppNames: [String],
            outcome: String
        ) {
            self.id = id
            self.startedAt = startedAt
            self.endedAt = endedAt
            self.durationSeconds = durationSeconds
            self.targetDurationSeconds = targetDurationSeconds
            self.selectedAppNames = selectedAppNames
            self.outcome = outcome
        }

        /// Convenience initializer from the legacy FocusSession struct
        convenience init(from session: Tithe.FocusSession) {
            self.init(
                id: session.id,
                startedAt: session.startedAt,
                endedAt: session.endedAt,
                durationSeconds: session.durationSeconds,
                targetDurationSeconds: session.targetDurationSeconds,
                selectedAppNames: session.selectedAppNames,
                outcome: session.outcome.rawValue
            )
        }

        /// Typed accessor for the outcome — falls back to .interrupted on unknown values
        var sessionOutcome: SessionOutcome {
            SessionOutcome(rawValue: outcome) ?? .interrupted
        }
    }

}
