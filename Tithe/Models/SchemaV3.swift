import SwiftData
import Foundation

enum SchemaV3: VersionedSchema {
    static var versionIdentifier = Schema.Version(3, 0, 0)
    static var models: [any PersistentModel.Type] {
        SchemaV2.models + [
            WorthyHabit.self,
            HabitCompletion.self,
            HabitQuizResponse.self
        ]
    }
}

// MARK: - WorthyHabit

extension SchemaV3 {

    @Model
    final class WorthyHabit {
        @Attribute(.unique) var id: UUID
        var name: String
        var habitDescription: String?
        /// HabitCategory.rawValue -- stored as String for #Predicate query compatibility
        var categoryRawValue: String
        /// Stable ID from curated library, nil for custom habits
        var curatedID: String?
        var isCustom: Bool
        var isActive: Bool
        var createdAt: Date
        /// Optional URL scheme for app launching (stretch goal, initially nil)
        var appLaunchURL: String?
        @Relationship(deleteRule: .cascade, inverse: \HabitCompletion.habit)
        var completions: [HabitCompletion]

        /// Typed category accessor
        var category: HabitCategory {
            HabitCategory(rawValue: categoryRawValue) ?? .healthAndMovement
        }

        init(
            id: UUID = UUID(),
            name: String,
            categoryRawValue: String,
            habitDescription: String? = nil,
            curatedID: String? = nil,
            isCustom: Bool = false,
            isActive: Bool = true,
            createdAt: Date = Date(),
            appLaunchURL: String? = nil
        ) {
            self.id = id
            self.name = name
            self.categoryRawValue = categoryRawValue
            self.habitDescription = habitDescription
            self.curatedID = curatedID
            self.isCustom = isCustom
            self.isActive = isActive
            self.createdAt = createdAt
            self.appLaunchURL = appLaunchURL
            self.completions = []
        }

        /// Create from a curated library entry
        convenience init(from curated: CuratedHabit) {
            self.init(
                name: curated.name,
                categoryRawValue: curated.categoryRawValue,
                habitDescription: curated.description,
                curatedID: curated.id,
                isCustom: false
            )
        }
    }
}

// MARK: - WorthyHabit Computed Progress

extension SchemaV3.WorthyHabit {
    /// Count of distinct calendar days with at least one completion
    var daysActive: Int {
        let calendar = Calendar.current
        let uniqueDays = Set(completions.map { calendar.startOfDay(for: $0.completedAt) })
        return uniqueDays.count
    }

    /// Total number of completions (all time)
    var totalCompletions: Int {
        completions.count
    }

    /// Whether this habit has been completed today
    var isCompletedToday: Bool {
        let calendar = Calendar.current
        return completions.contains { calendar.isDateInToday($0.completedAt) }
    }
}

// MARK: - HabitCompletion

extension SchemaV3 {

    @Model
    final class HabitCompletion {
        @Attribute(.unique) var id: UUID
        var completedAt: Date
        var habit: WorthyHabit?

        init(id: UUID = UUID(), completedAt: Date = Date()) {
            self.id = id
            self.completedAt = completedAt
            self.habit = nil
        }
    }
}

// MARK: - HabitQuizResponse

extension SchemaV3 {

    @Model
    final class HabitQuizResponse {
        @Attribute(.unique) var id: UUID
        var completedAt: Date

        // Quiz answers
        /// Selected life area category rawValues (what matters most)
        var whatMattersValues: [String]
        /// Where stress comes from (selected options)
        var stressSources: [String]
        /// Preferred pace: "gentle", "moderate", or "ambitious"
        var pacePreference: String

        // Persona-signal fields (optional, derived from quiz answers by HabitRecommendationEngine)
        /// Detected persona signal: "anchor", "optimizer", "selective", "feedNative", or nil
        var personaSignal: String?
        /// Confidence of persona detection (0.0-1.0), nil if not computed
        var personaConfidence: Double?

        init(
            id: UUID = UUID(),
            completedAt: Date = Date(),
            whatMattersValues: [String] = [],
            stressSources: [String] = [],
            pacePreference: String = "moderate",
            personaSignal: String? = nil,
            personaConfidence: Double? = nil
        ) {
            self.id = id
            self.completedAt = completedAt
            self.whatMattersValues = whatMattersValues
            self.stressSources = stressSources
            self.pacePreference = pacePreference
            self.personaSignal = personaSignal
            self.personaConfidence = personaConfidence
        }
    }
}
