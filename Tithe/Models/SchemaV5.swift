import SwiftData
import Foundation

/// V5 — Worthy Habits binding state. The only field-level change: `habitsBound`
/// on `UserProfile`. `FocusSchedule`, `AlgorithmAudit`, `AuditResponse`, and
/// `AuditCommitment` carry no field changes of their own but are re-declared
/// here too, because they are reachable from `UserProfile` through a
/// relationship — the same rule `SchemaV4.swift`'s own header states and this
/// file follows for the identical reason. `FocusSession`, `PlatformAudit`, and
/// the three Habits models are unrelated to `UserProfile`'s relationship graph
/// and are shared by reference from their introducing version, unchanged.
///
/// PLAN CORRECTION, 2026-08-31 (Task 2, empirically verified): the worthy-habits
/// plan's own Task 2 code block listed `SchemaV4.FocusSchedule.self` /
/// `SchemaV4.AlgorithmAudit.self` / `SchemaV4.AuditResponse.self` /
/// `SchemaV4.AuditCommitment.self` as unchanged, shared-by-reference members of
/// `SchemaV5.models`, with `UserProfile`'s relationship properties left
/// unspecified ("// ... every SchemaV4.UserProfile field, unchanged, PLUS:").
/// Filling that in the way the plan's own snippet implies — `SchemaV5.UserProfile
/// .schedules: [SchemaV4.FocusSchedule]` with `inverse: \SchemaV4.FocusSchedule
/// .userProfile` — compiles, but **crashes at `ModelContext.save()`** the first
/// time a `SchemaV5.UserProfile` is inserted: SwiftData will not reconcile an
/// inverse relationship whose keyPath resolves to a DIFFERENT Swift model type
/// than the one declaring the forward relationship, even when both share an
/// entity name. Verified directly: `HabitsServiceTests.test_isBoundDefaultsFalse`
/// / `test_setBoundPersists` / `test_setBoundCanClear` and `SchemaV5Tests
/// .test_userProfileDefaultsHabitsBoundFalse` / `test_userProfileHabitsBoundIsSettable`
/// — every test that inserts and saves a `SchemaV5.UserProfile` — crashed with
/// this construction (xcresult: 5/5 reported as "Crash: Tithe at ..."). The fix
/// mirrors `SchemaV4.swift`'s own precedent exactly: re-declare every model
/// reachable from the changed model through a relationship, in the SAME
/// version's namespace, so every relationship's two ends agree on their owning
/// Swift type. Code is truth; the plan's snippet is corrected here, visibly,
/// per this repo's engineering method.
///
/// NOT wired into `ModelContainerLoader.swift`'s live container yet — see
/// that file's own note, added alongside this one. `habitsBound` is exercised
/// here (and by `HabitsServiceTests`) only through dedicated in-memory
/// containers built directly against `SchemaV5`, matching the established
/// `SchemaV3Tests`/`SchemaV4`-era test convention. Wiring the real app
/// container to open at V5 requires migrating every other production call
/// site that still fetches/inserts `SchemaV4.UserProfile` (`AuthService`,
/// `AuditService`, `CommunityService`, `RedirectRecommendationEngine`,
/// `SwiftDataMigrationService`) in the same lockstep commit — exactly how
/// `SchemaV4`'s own introduction (commit 8281263) touched every consumer of
/// the models it changed. That migration is out of Task 2's declared file
/// scope and touches files outside Habits ownership; see the Task 2 report
/// for the recommendation to schedule it explicitly.
///
/// Ownership: HABITS (register S5, 2026-08-31) — this lane identified the
/// need for a V5 schema first; TABS-SURFACES must not create a second schema
/// file and routes any schema need through the controller as a Ruling.
/// Coordination check performed 2026-08-31 (Task 2, Step 1):
/// `git log --all --oneline -- Tithe/Models/SchemaV5.swift` on the merge base
/// returned no history on any branch — no prior `SchemaV5.swift` existed to
/// extend, so this file is a fresh creation, not a fork of an existing one.
enum SchemaV5: VersionedSchema {
    static var versionIdentifier = Schema.Version(5, 0, 0)
    static var models: [any PersistentModel.Type] {
        [
            UserProfile.self,
            FocusSchedule.self,
            AlgorithmAudit.self,
            AuditResponse.self,
            AuditCommitment.self,
            // Unchanged since their introducing version, and unreachable from
            // UserProfile's relationship graph — shared by reference.
            SchemaV4.FocusSession.self,
            SchemaV1.PlatformAudit.self,
            SchemaV3.WorthyHabit.self,
            SchemaV3.HabitCompletion.self,
            SchemaV3.HabitQuizResponse.self
        ]
    }
}

// MARK: - UserProfile

extension SchemaV5 {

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

        // MARK: V2 community hooks (privacy hard rules apply) — unchanged from V4.

        var communityOptIn: Bool
        var profileVisibility: String = ProfileVisibility.private.rawValue
        var membershipTier: String = "member"
        var valuesFingerprintData: Data?

        var accentColor: String?
        var appearanceMode: Int
        @Relationship(deleteRule: .cascade, inverse: \FocusSchedule.userProfile)
        var schedules: [FocusSchedule]
        @Relationship(deleteRule: .cascade, inverse: \AlgorithmAudit.userProfile)
        var audits: [AlgorithmAudit]

        /// Whether the member has put their habits in the terms (spec §4/§6).
        /// Default false — off by default, chosen per-session at setup, never
        /// sticky. This field is the PERSISTED PREFERENCE the setup screen
        /// writes; SessionService reads it once at session start and does not
        /// re-read it mid-session (Task 13).
        var habitsBound: Bool = false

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
            self.habitsBound = false
        }
    }

}

// MARK: - UserProfile typed accessors (unchanged from V4)

extension SchemaV5.UserProfile {

    enum ProfileVisibility: String {
        case `private`
        case friends
        case `public`
    }

    var visibility: ProfileVisibility {
        get { ProfileVisibility(rawValue: profileVisibility) ?? .private }
        set { profileVisibility = newValue.rawValue }
    }

    var valuesFingerprint: [String: String] {
        get {
            guard let data = valuesFingerprintData else { return [:] }
            return (try? JSONDecoder().decode([String: String].self, from: data)) ?? [:]
        }
        set {
            valuesFingerprintData = try? JSONEncoder().encode(newValue)
        }
    }

    enum ValuesFingerprintKey {
        static let preferredRedirect = "preferredRedirect"
        static let primaryMotivation = "primaryMotivation"
        static let topTrigger = "topTrigger"
        static let attentionStyle = "attentionStyle"
        static let topCause = "topCause"
    }
}

// MARK: - FocusSchedule (unchanged fields — re-declared for the V5 relationship web)

extension SchemaV5 {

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

// MARK: - AlgorithmAudit (unchanged fields — re-declared for the V5 relationship web)

extension SchemaV5 {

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

// MARK: - AuditResponse (unchanged fields — re-declared for the V5 relationship web)

extension SchemaV5 {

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

// MARK: - AuditCommitment (unchanged fields — re-declared for the V5 relationship web)

extension SchemaV5 {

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
