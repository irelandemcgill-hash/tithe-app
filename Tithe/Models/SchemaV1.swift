import SwiftData
import Foundation

enum SchemaV1: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] {
        [
            UserProfile.self,
            FocusSchedule.self,
            AlgorithmAudit.self,
            PlatformAudit.self,
            AuditResponse.self,
            AuditCommitment.self
        ]
    }
}

// MARK: - UserProfile

extension SchemaV1 {

    @Model
    final class UserProfile {
        var firebaseUID: String
        var displayName: String
        var email: String
        var joinDate: Date
        var titheMethod: String?
        var titheAmount: Double
        var stepsBenchmark: Int
        var caloriesBenchmark: Int
        var isOnboardingComplete: Bool
        var streakCount: Int
        var totalSessions: Int
        var totalFocusMinutes: Int
        // DEPRECATED: communityOptIn is a SwiftData schema field and must remain here to
        // prevent migration failures. It is never read, toggled, or surfaced in the UI.
        // Do not remove — removing a @Model property without a migration plan will crash
        // the store on next launch. Schedule removal as a SchemaV2 migration if needed.
        var communityOptIn: Bool
        var accentColor: String?
        var appearanceMode: Int
        @Relationship(deleteRule: .cascade, inverse: \FocusSchedule.userProfile)
        var schedules: [FocusSchedule]
        @Relationship(deleteRule: .cascade, inverse: \AlgorithmAudit.userProfile)
        var audits: [AlgorithmAudit]

        init(firebaseUID: String, displayName: String, email: String) {
            self.firebaseUID = firebaseUID
            self.displayName = displayName
            self.email = email
            self.joinDate = Date()
            self.titheMethod = nil
            self.titheAmount = 0
            self.stepsBenchmark = 0
            self.caloriesBenchmark = 0
            self.isOnboardingComplete = false
            self.streakCount = 0
            self.totalSessions = 0
            self.totalFocusMinutes = 0
            self.communityOptIn = false
            self.accentColor = nil
            self.appearanceMode = 0
            self.schedules = []
            self.audits = []
        }
    }

}

// MARK: - FocusSchedule

extension SchemaV1 {

    @Model
    final class FocusSchedule {
        var id: UUID
        var dayOfWeek: Int
        var startTime: Date
        var endTime: Date
        var appSelectionData: Data?
        var redirectMethod: String?
        var redirectAmount: Double
        var isEnabled: Bool
        var userProfile: UserProfile?

        init(id: UUID = UUID(), dayOfWeek: Int, startTime: Date, endTime: Date) {
            self.id = id
            self.dayOfWeek = dayOfWeek
            self.startTime = startTime
            self.endTime = endTime
            self.appSelectionData = nil
            self.redirectMethod = nil
            self.redirectAmount = 0
            self.isEnabled = true
            self.userProfile = nil
        }
    }

}

// MARK: - AlgorithmAudit

extension SchemaV1 {

    @Model
    final class AlgorithmAudit {
        var id: UUID
        var completedAt: Date
        @Relationship(deleteRule: .cascade, inverse: \AuditResponse.audit)
        var responses: [AuditResponse]
        @Relationship(deleteRule: .cascade, inverse: \AuditCommitment.audit)
        var commitments: [AuditCommitment]
        var userProfile: UserProfile?

        init(id: UUID = UUID(), completedAt: Date = Date()) {
            self.id = id
            self.completedAt = completedAt
            self.responses = []
            self.commitments = []
            self.userProfile = nil
        }
    }

}

// MARK: - PlatformAudit

extension SchemaV1 {

    @Model
    final class PlatformAudit {
        var id: UUID
        var platform: String
        var auditedAt: Date

        init(id: UUID = UUID(), platform: String, auditedAt: Date = Date()) {
            self.id = id
            self.platform = platform
            self.auditedAt = auditedAt
        }
    }

}

// MARK: - AuditResponse

extension SchemaV1 {

    @Model
    final class AuditResponse {
        var id: UUID
        var questionText: String
        var responseText: String
        var recordedAt: Date
        var audit: AlgorithmAudit?

        init(id: UUID = UUID(), questionText: String, responseText: String, recordedAt: Date = Date()) {
            self.id = id
            self.questionText = questionText
            self.responseText = responseText
            self.recordedAt = recordedAt
            self.audit = nil
        }
    }

}

// MARK: - AuditCommitment

extension SchemaV1 {

    @Model
    final class AuditCommitment {
        var id: UUID
        var platform: String
        var actionDescription: String
        var isCompleted: Bool
        var createdAt: Date
        var completedAt: Date?
        var audit: AlgorithmAudit?

        init(id: UUID = UUID(), platform: String, actionDescription: String, createdAt: Date = Date()) {
            self.id = id
            self.platform = platform
            self.actionDescription = actionDescription
            self.isCompleted = false
            self.createdAt = createdAt
            self.completedAt = nil
            self.audit = nil
        }
    }

}
