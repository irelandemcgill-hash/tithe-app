import Foundation

// MARK: - HabitCategory

enum HabitCategory: String, Codable, CaseIterable {
    case healthAndMovement = "health_movement"
    case socialAndConnection = "social_connection"
    case learningAndGrowth = "learning_growth"
    case lifeAdmin = "life_admin"
    case creativeExpression = "creative_expression"
    case financialWellness = "financial_wellness"
    case spiritualAndReflective = "spiritual_reflective"

    var displayName: String {
        switch self {
        case .healthAndMovement: return "Health & Movement"
        case .socialAndConnection: return "Social & Connection"
        case .learningAndGrowth: return "Learning & Growth"
        case .lifeAdmin: return "Life Admin"
        case .creativeExpression: return "Creative Expression"
        case .financialWellness: return "Finances"
        case .spiritualAndReflective: return "Spiritual & Reflective"
        }
    }

    var systemImage: String {
        switch self {
        case .healthAndMovement: return "figure.walk"
        case .socialAndConnection: return "person.2"
        case .learningAndGrowth: return "book"
        case .lifeAdmin: return "checklist"
        case .creativeExpression: return "paintbrush"
        case .financialWellness: return "banknote"
        case .spiritualAndReflective: return "leaf"
        }
    }
}

// MARK: - CuratedHabit (plain struct, NOT a SwiftData model)

struct CuratedHabit: Identifiable {
    let id: String
    let name: String
    let categoryRawValue: String
    let description: String?

    var category: HabitCategory {
        HabitCategory(rawValue: categoryRawValue) ?? .healthAndMovement
    }
}

extension CuratedHabit {
    /// Built-in habit library. Follows Charity.curated pattern.
    ///
    /// Copy is brand-locked: names come VERBATIM from the design authority's
    /// `const LIB` (`Tithe Habits.dc.html` line 378, design drop 2026-08-31)
    /// per WORTHY_HABITS.md §5.07 — "Library copy is brand-written and must
    /// not be edited by anyone but the brand." Descriptions are nil because
    /// the LIB is label-only. Array order within a category is the node's
    /// display order (`libraryByCategory` preserves it). Ids are STABLE and
    /// predate the 2026-09-02 copy correction: `WorthyHabit.curatedID`
    /// persists them, so an id may read oddly against its corrected name
    /// (e.g. `health-breathe` → "Take the stairs today") but must never be
    /// renamed — pinned in `HabitsQuizCopyTests`.
    static let library: [CuratedHabit] = [
        // Health & Movement
        CuratedHabit(id: "health-10min-walk", name: "Take a 10-minute walk", categoryRawValue: "health_movement", description: nil),
        CuratedHabit(id: "health-stretch", name: "Stretch for five minutes", categoryRawValue: "health_movement", description: nil),
        CuratedHabit(id: "health-breathe", name: "Take the stairs today", categoryRawValue: "health_movement", description: nil),
        CuratedHabit(id: "health-water", name: "Drink water before coffee", categoryRawValue: "health_movement", description: nil),

        // Social & Connection
        CuratedHabit(id: "social-text-friend", name: "Text a friend you haven't talked to", categoryRawValue: "social_connection", description: nil),
        CuratedHabit(id: "social-call", name: "Call someone older than you", categoryRawValue: "social_connection", description: nil),
        CuratedHabit(id: "social-compliment", name: "Eat one meal with someone", categoryRawValue: "social_connection", description: nil),

        // Learning & Growth
        CuratedHabit(id: "learn-read-10", name: "Read ten pages", categoryRawValue: "learning_growth", description: nil),
        CuratedHabit(id: "learn-podcast", name: "Learn one word in another language", categoryRawValue: "learning_growth", description: nil),
        CuratedHabit(id: "learn-journal", name: "Watch nothing. Read instead.", categoryRawValue: "learning_growth", description: nil),

        // Life Admin
        CuratedHabit(id: "admin-tidy-10", name: "Clear one surface", categoryRawValue: "life_admin", description: nil),
        CuratedHabit(id: "admin-inbox", name: "Answer the email you've been avoiding", categoryRawValue: "life_admin", description: nil),
        CuratedHabit(id: "admin-plan-tomorrow", name: "Make tomorrow's list", categoryRawValue: "life_admin", description: nil),

        // Creative Expression
        CuratedHabit(id: "create-write", name: "Write something. Anything.", categoryRawValue: "creative_expression", description: nil),
        CuratedHabit(id: "create-sketch", name: "Take one photograph, on purpose", categoryRawValue: "creative_expression", description: nil),
        CuratedHabit(id: "create-music", name: "Hum, play, or sing something", categoryRawValue: "creative_expression", description: nil),

        // Finances
        CuratedHabit(id: "finance-review", name: "Review one recurring expense", categoryRawValue: "financial_wellness", description: nil),
        CuratedHabit(id: "finance-cancel", name: "Check your balance without flinching", categoryRawValue: "financial_wellness", description: nil),
        CuratedHabit(id: "finance-save", name: "Move a little to savings", categoryRawValue: "financial_wellness", description: nil),

        // Spiritual & Reflective
        CuratedHabit(id: "spirit-silence", name: "Sit in silence for 5 minutes", categoryRawValue: "spiritual_reflective", description: nil),
        CuratedHabit(id: "spirit-gratitude", name: "Write down one thing you're grateful for", categoryRawValue: "spiritual_reflective", description: nil),
        CuratedHabit(id: "spirit-meditate", name: "Step outside before your phone", categoryRawValue: "spiritual_reflective", description: nil),
    ]

    /// Library grouped by category for the category grid UI
    static var libraryByCategory: [HabitCategory: [CuratedHabit]] {
        Dictionary(grouping: library, by: \.category)
    }
}

// MARK: - StressSource

enum StressSource: String, CaseIterable, Identifiable {
    case work = "work"
    case relationships = "relationships"
    case health = "health"
    case money = "money"
    case time = "time"
    case sleep = "sleep"
    case purpose = "purpose"

    var id: String { rawValue }

    var displayLabel: String {
        switch self {
        case .work: return "Work."
        case .relationships: return "Relationships."
        case .health: return "Health."
        case .money: return "Money."
        case .time: return "Time."
        case .sleep: return "Sleep."
        case .purpose: return "Purpose."
        }
    }
}

// MARK: - PacePreference

enum PacePreference: String, CaseIterable, Identifiable {
    case gentle = "gentle"
    case moderate = "moderate"
    case ambitious = "ambitious"

    var id: String { rawValue }

    var displayLabel: String {
        switch self {
        case .gentle: return "Gentle"
        case .moderate: return "Moderate"
        case .ambitious: return "Ambitious"
        }
    }

    var subtitle: String {
        switch self {
        case .gentle: return "A few small things."
        case .moderate: return "A steady rhythm."
        case .ambitious: return "A full practice."
        }
    }

    var habitCount: Int {
        switch self {
        case .gentle: return 4
        case .moderate: return 5
        case .ambitious: return 6
        }
    }
}
