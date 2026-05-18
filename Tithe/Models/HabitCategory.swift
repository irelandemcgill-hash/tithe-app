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
        case .financialWellness: return "Financial Wellness"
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
    /// Habit names written in Tithe brand voice: direct, clear, no pressure.
    static let library: [CuratedHabit] = [
        // Health & Movement
        CuratedHabit(id: "health-10min-walk", name: "Take a 10-minute walk", categoryRawValue: "health_movement", description: "Step outside and move your body"),
        CuratedHabit(id: "health-stretch", name: "Stretch for 5 minutes", categoryRawValue: "health_movement", description: nil),
        CuratedHabit(id: "health-water", name: "Drink a full glass of water", categoryRawValue: "health_movement", description: nil),
        CuratedHabit(id: "health-breathe", name: "Do a breathing exercise", categoryRawValue: "health_movement", description: "4-7-8 or box breathing"),

        // Social & Connection
        CuratedHabit(id: "social-text-friend", name: "Text a friend you haven't talked to", categoryRawValue: "social_connection", description: nil),
        CuratedHabit(id: "social-call", name: "Call someone you care about", categoryRawValue: "social_connection", description: nil),
        CuratedHabit(id: "social-compliment", name: "Give someone a genuine compliment", categoryRawValue: "social_connection", description: nil),

        // Learning & Growth
        CuratedHabit(id: "learn-read-10", name: "Read for 10 minutes", categoryRawValue: "learning_growth", description: nil),
        CuratedHabit(id: "learn-podcast", name: "Listen to a podcast episode", categoryRawValue: "learning_growth", description: nil),
        CuratedHabit(id: "learn-journal", name: "Write in a journal", categoryRawValue: "learning_growth", description: nil),

        // Life Admin
        CuratedHabit(id: "admin-tidy-10", name: "Tidy one area for 10 minutes", categoryRawValue: "life_admin", description: nil),
        CuratedHabit(id: "admin-inbox", name: "Clear 5 emails", categoryRawValue: "life_admin", description: nil),
        CuratedHabit(id: "admin-plan-tomorrow", name: "Write tomorrow's top 3 priorities", categoryRawValue: "life_admin", description: nil),

        // Creative Expression
        CuratedHabit(id: "create-sketch", name: "Sketch or doodle for 10 minutes", categoryRawValue: "creative_expression", description: nil),
        CuratedHabit(id: "create-write", name: "Write something. Anything.", categoryRawValue: "creative_expression", description: "A poem, a paragraph, a thought"),
        CuratedHabit(id: "create-music", name: "Play or listen to music intentionally", categoryRawValue: "creative_expression", description: nil),

        // Financial Wellness
        CuratedHabit(id: "finance-review", name: "Review your spending today", categoryRawValue: "financial_wellness", description: nil),
        CuratedHabit(id: "finance-save", name: "Move a small amount to savings", categoryRawValue: "financial_wellness", description: nil),
        CuratedHabit(id: "finance-cancel", name: "Cancel one unused subscription", categoryRawValue: "financial_wellness", description: nil),

        // Spiritual & Reflective
        CuratedHabit(id: "spirit-meditate", name: "Meditate for 5 minutes", categoryRawValue: "spiritual_reflective", description: nil),
        CuratedHabit(id: "spirit-gratitude", name: "Write down 3 things you're grateful for", categoryRawValue: "spiritual_reflective", description: nil),
        CuratedHabit(id: "spirit-silence", name: "Sit in silence for 5 minutes", categoryRawValue: "spiritual_reflective", description: "No phone, no music, just be"),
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
