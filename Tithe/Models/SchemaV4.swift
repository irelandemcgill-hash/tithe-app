import SwiftData
import Foundation

/// V4 — the July 2026 pre-launch schema (Fable task brief).
///
/// V4 is the first version that MODIFIES existing models rather than only adding
/// new ones, so the changed models — and every model reachable from them through
/// a relationship — are re-declared here as true V4 snapshots. The V1–V3
/// declarations are now frozen history: do not add fields to them.
///
/// Changed in V4:
///   - `UserProfile` gains the V2 community hook fields (`profileVisibility`,
///     `membershipTier`, `valuesFingerprintData`) and `communityOptIn` is
///     promoted from deprecated ballast to a live, documented hook.
///   - `FocusSession` gains `source` (SessionSource rawValue — scheduled /
///     adHoc / preset / calendar) and the per-redirect fitness deltas
///     (`fitnessAtRedirectStart` / `fitnessAtUnlock`) for the Attention Ledger.
///
/// Re-declared only because they share a relationship web with `UserProfile`:
/// `FocusSchedule`, `AlgorithmAudit`, `AuditResponse`, `AuditCommitment`.
/// Unchanged and self-contained models are shared from their original versions.
///
/// Migration: V3 → V4 is a lightweight stage — every new attribute is optional
/// or carries a default value, so existing TestFlight stores migrate in place.
enum SchemaV4: VersionedSchema {
    static var versionIdentifier = Schema.Version(4, 0, 0)
    static var models: [any PersistentModel.Type] {
        [
            UserProfile.self,
            FocusSchedule.self,
            AlgorithmAudit.self,
            AuditResponse.self,
            AuditCommitment.self,
            FocusSession.self,
            // Unchanged since their introducing version — shared class definitions.
            SchemaV1.PlatformAudit.self,
            SchemaV3.WorthyHabit.self,
            SchemaV3.HabitCompletion.self,
            SchemaV3.HabitQuizResponse.self
        ]
    }
}

// MARK: - UserProfile

extension SchemaV4 {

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

        // MARK: V2 community hooks (privacy hard rules apply)
        //
        // None of these fields are mirrored to Firestore unless
        // `communityOptIn == true`. Defaults are the private posture:
        // opt-in off, visibility private. Enforced at the write sites
        // (AuthService / CommunityService), asserted by tests.

        /// Live hook (was deprecated ballast in V1). False until the user
        /// explicitly opts into community features. Gates ALL community-field
        /// mirroring to Firestore.
        var communityOptIn: Bool

        /// "private" | "friends" | "public" — controls whether FocusPresence
        /// and profile fields are visible to other members. Default private.
        var profileVisibility: String = ProfileVisibility.private.rawValue

        /// Membership tier identifier, written by a future TierEvaluationService
        /// (Task 3 — not in this brief). Never shown to other users unless
        /// `communityOptIn == true`.
        var membershipTier: String = "member"

        /// JSON-encoded [String: String] — the user's derived values fingerprint:
        /// what they say they care about (audit) and what they actually redirect
        /// to (session history). Written by RedirectRecommendationEngine.
        /// Stored as Data because SwiftData cannot persist dictionaries directly.
        var valuesFingerprintData: Data?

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
            self.profileVisibility = ProfileVisibility.private.rawValue
            self.membershipTier = "member"
            self.valuesFingerprintData = nil
            self.accentColor = nil
            self.appearanceMode = 0
            self.schedules = []
            self.audits = []
        }
    }

}

// MARK: - UserProfile typed accessors

extension SchemaV4.UserProfile {

    /// Visibility levels for community surfaces. Raw values are frozen —
    /// they are written to Firestore once the user opts in.
    enum ProfileVisibility: String {
        case `private`
        case friends
        case `public`
    }

    /// Typed accessor — falls back to .private on unknown stored values.
    var visibility: ProfileVisibility {
        get { ProfileVisibility(rawValue: profileVisibility) ?? .private }
        set { profileVisibility = newValue.rawValue }
    }

    /// Decoded values fingerprint. Keys are defined in `ValuesFingerprintKey`.
    /// Not persisted directly — see `valuesFingerprintData`.
    var valuesFingerprint: [String: String] {
        get {
            guard let data = valuesFingerprintData else { return [:] }
            return (try? JSONDecoder().decode([String: String].self, from: data)) ?? [:]
        }
        set {
            valuesFingerprintData = try? JSONEncoder().encode(newValue)
        }
    }

    /// Frozen key names for the values fingerprint. Shared vocabulary between
    /// the audit flow (what the user says) and the RedirectRecommendationEngine
    /// (what the user does). Mirrored to Firestore only when communityOptIn.
    enum ValuesFingerprintKey {
        static let preferredRedirect = "preferredRedirect"
        static let primaryMotivation = "primaryMotivation"
        static let topTrigger = "topTrigger"
        static let attentionStyle = "attentionStyle"
        static let topCause = "topCause"
    }
}

// MARK: - FocusSchedule (unchanged fields — re-declared for the V4 relationship web)

extension SchemaV4 {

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

// MARK: - AlgorithmAudit (unchanged fields — re-declared for the V4 relationship web)

extension SchemaV4 {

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

// MARK: - AuditResponse (unchanged fields — re-declared for the V4 relationship web)

extension SchemaV4 {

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

// MARK: - AuditCommitment (unchanged fields — re-declared for the V4 relationship web)

extension SchemaV4 {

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

// MARK: - FocusSession

extension SchemaV4 {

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

        /// Stored as SessionSource.rawValue — how this session was initiated
        /// (adHoc / preset / scheduled / calendar). Decision Log §4B: stored on
        /// every session so calendar-triggered sessions are queryable for
        /// analytics and distinguishable in history. Default "adHoc" covers
        /// pre-V4 records migrated in place.
        var source: String = "adHoc"

        /// Fitness metric value (user's selected metric — steps, calories, or
        /// active minutes) at the moment a redirect-earned unlock window began.
        /// Paired with `fitnessAtUnlock` to compute the per-redirect fitness
        /// delta for the Attention Ledger. Nil for non-fitness sessions and
        /// pre-V4 records.
        var fitnessAtRedirectStart: Double?

        /// Fitness metric value when the unlock was earned (goal met). See
        /// `fitnessAtRedirectStart`.
        var fitnessAtUnlock: Double?

        init(
            id: UUID = UUID(),
            startedAt: Date,
            endedAt: Date,
            durationSeconds: Int,
            targetDurationSeconds: Int,
            selectedAppNames: [String],
            outcome: String,
            source: String = SessionSource.adHoc.rawValue,
            fitnessAtRedirectStart: Double? = nil,
            fitnessAtUnlock: Double? = nil
        ) {
            self.id = id
            self.startedAt = startedAt
            self.endedAt = endedAt
            self.durationSeconds = durationSeconds
            self.targetDurationSeconds = targetDurationSeconds
            self.selectedAppNames = selectedAppNames
            self.outcome = outcome
            self.source = source
            self.fitnessAtRedirectStart = fitnessAtRedirectStart
            self.fitnessAtUnlock = fitnessAtUnlock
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
                outcome: session.outcome.rawValue,
                source: session.source ?? SessionSource.adHoc.rawValue,
                fitnessAtRedirectStart: session.fitnessAtRedirectStart,
                fitnessAtUnlock: session.fitnessAtUnlock
            )
        }

        /// Typed accessor for the outcome — falls back to .interrupted on unknown values
        var sessionOutcome: SessionOutcome {
            SessionOutcome(rawValue: outcome) ?? .interrupted
        }

        /// Typed accessor for the source — falls back to .adHoc on unknown values
        var sessionSource: SessionSource {
            SessionSource(rawValue: source) ?? .adHoc
        }
    }

}
