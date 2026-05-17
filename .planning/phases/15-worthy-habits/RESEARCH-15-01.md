# Phase 15, Plan 01: SwiftData SchemaV3 - Research

**Researched:** 2026-05-17
**Domain:** SwiftData schema design, versioned migration, habit data modeling
**Confidence:** HIGH

## Summary

Plan 15-01 adds three new SwiftData `@Model` classes (WorthyHabit, HabitCompletion, HabitQuizResponse), a `HabitCategory` enum, a curated habit library, and a V2-to-V3 lightweight migration. The migration is the simplest possible type: adding new models with zero changes to existing ones. The project already has a clean V1-to-V2 lightweight migration precedent to follow exactly.

The key design decision is completion tracking architecture. A separate `HabitCompletion` `@Model` (one record per completion event) is the correct approach over storing completions as properties on WorthyHabit. This enables "days active" counting via date-based queries, preserves full completion history for future analytics, and keeps WorthyHabit's schema stable. The curated habit library should follow the existing `Charity.curated` pattern: a static array of plain Swift structs, not SwiftData models.

**Primary recommendation:** Follow the established V1-to-V2 pattern exactly. Create SchemaV3 extending SchemaV2.models with three new @Model classes. Use a separate HabitCompletion model for per-event tracking. Store HabitCategory as a String rawValue property for query compatibility. Use a static Swift array for the curated library, matching the Charity.curated pattern.

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| HABIT-02 | SwiftData SchemaV3 with WorthyHabit model, HabitCategory enum, quiz response persistence, and optional persona-signal fields | Core deliverable of this plan. Research covers exact model design, enum storage strategy, migration pattern, and relationship architecture. |
| HABIT-06 | Progress tracking per habit -- "days active" and total completions, no streaks | Addressed by HabitCompletion separate model design: enables date-distinct counting via FetchDescriptor predicate, total count via fetchCount. |
| HABIT-07 | Add/remove habits from curated library or create custom habits | Addressed by curated library design (static Swift array) and WorthyHabit.isCustom + isActive fields. |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| SwiftData | iOS 17+ (framework) | Persistence layer for all habit models | Already in use (SchemaV1/V2). Native Apple framework, no dependency. |
| Foundation | iOS 17+ (framework) | UUID, Date, Calendar for completion tracking | Standard library, already imported everywhere. |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| SwiftUI | iOS 17+ (framework) | Views will query these models via @Query | Not needed in this plan (data layer only), but models must be @Query-compatible. |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| SwiftData @Model for curated library | JSON file in bundle | Adds file I/O complexity; static array is simpler and matches existing Charity.curated pattern. |
| Separate HabitCompletion @Model | Embedded [Date] array on WorthyHabit | Loses per-event metadata, makes "days active" queries harder, bloats model on high-completion habits. |
| String rawValue for enum storage | Direct Codable enum property | Direct enum works but cannot be used in #Predicate queries (iOS 17-18 limitation). rawValue approach is the project's established pattern (see SchemaV2.FocusSession.outcome). |

## Architecture Patterns

### Recommended Project Structure
```
Tithe/Models/
  SchemaV1.swift          # existing - unchanged
  SchemaV2.swift          # existing - unchanged
  SchemaV3.swift          # NEW - WorthyHabit, HabitCompletion, HabitQuizResponse
  TitheMigrationPlan.swift # MODIFIED - add V2->V3 stage
  HabitCategory.swift     # NEW - enum + curated library
```

### Pattern 1: VersionedSchema Inheritance (Project-Established)
**What:** SchemaV3 references all previous models via `SchemaV2.models + [newModels]`, avoiding re-declaration of unchanged models.
**When to use:** Every schema version bump in this project.
**Example:**
```swift
// Source: existing SchemaV2.swift pattern in this project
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
```

**Note:** Some sources recommend re-declaring all models in each schema version. However, this project already successfully uses the additive pattern (`SchemaV1.models + [FocusSession.self]`), and it works. Follow the established project convention.

### Pattern 2: Enum-as-RawValue Storage (Project-Established)
**What:** Store enum values as their String rawValue in a stored property; expose the typed enum via a computed property.
**When to use:** Any enum that may be used in `#Predicate` queries or `FetchDescriptor` sorting.
**Example:**
```swift
// Source: existing SchemaV2.FocusSession.outcome pattern
@Model
final class WorthyHabit {
    /// Stored as HabitCategory.rawValue for query compatibility
    var categoryRawValue: String
    
    /// Typed accessor
    var category: HabitCategory {
        HabitCategory(rawValue: categoryRawValue) ?? .healthAndMovement
    }
}
```

### Pattern 3: One-to-Many Completion Events
**What:** Each habit completion is a separate @Model record linked via @Relationship, rather than embedding completion data on the habit itself.
**When to use:** When you need to query completions by date, count distinct days, or add per-completion metadata later.
**Example:**
```swift
@Model
final class HabitCompletion {
    @Attribute(.unique) var id: UUID
    var completedAt: Date
    var habit: WorthyHabit?
    
    init(id: UUID = UUID(), completedAt: Date = Date()) {
        self.id = id
        self.completedAt = completedAt
    }
}

// On WorthyHabit:
@Relationship(deleteRule: .cascade, inverse: \HabitCompletion.habit)
var completions: [HabitCompletion]
```

**Why this over embedded arrays:**
- "Days active" = count of distinct Calendar days in completions (simple date logic on fetch)
- "Total completions" = completions.count
- Future-proof: can add location, duration, notes per completion
- Avoids bloating the WorthyHabit record with an ever-growing array
- Follows project precedent: SchemaV1.AlgorithmAudit uses the same one-to-many pattern with AuditResponse

### Pattern 4: Curated Library as Static Array (Project-Established)
**What:** Hardcoded Swift array of plain structs, not SwiftData models.
**When to use:** For built-in reference data that ships with the app and never changes at runtime.
**Example:**
```swift
// Source: existing Charity.curated pattern in this project
struct CuratedHabit: Identifiable {
    let id: String           // stable identifier, e.g. "health-morning-walk"
    let name: String
    let categoryRawValue: String
    let description: String?
    
    var category: HabitCategory {
        HabitCategory(rawValue: categoryRawValue) ?? .healthAndMovement
    }
}

enum HabitCategory: String, Codable, CaseIterable {
    case healthAndMovement = "health_movement"
    case socialAndConnection = "social_connection"
    case learningAndGrowth = "learning_growth"
    case lifeAdmin = "life_admin"
    case creativeExpression = "creative_expression"
    case financialWellness = "financial_wellness"
    case spiritualAndReflective = "spiritual_reflective"
}

extension CuratedHabit {
    static let library: [CuratedHabit] = [
        // Health & Movement
        CuratedHabit(id: "health-morning-walk", name: "Take a 10-minute walk", categoryRawValue: "health_movement", description: nil),
        // ... more habits per category
    ]
}
```

### Anti-Patterns to Avoid
- **Storing the curated library in SwiftData:** Creates unnecessary migration complexity when habits are added/renamed. The library is read-only reference data -- keep it in code.
- **Using direct enum properties for queryable fields:** SwiftData does not support enum types in `#Predicate` as of iOS 18. Always use rawValue storage.
- **Streak counters on WorthyHabit:** Violates GOAL.md design principle #2 ("Quiet progress, not gamified celebration") and brand identity. Only store `daysActive` (computed from completions) and `totalCompletions` (completions.count). These are derived, not stored fields.
- **Storing completions as `[Date]` on WorthyHabit:** Loses extensibility, makes date-based queries awkward, and the array grows unbounded. Use a separate model.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| "Days active" counting | Custom streak/day counter stored on the model | Compute from HabitCompletion dates using Calendar.current.isDate(_:inSameDayAs:) | Derived data stays consistent; no sync bugs between counter and actual completions |
| Schema migration | Manual SQLite manipulation or custom migration code | SwiftData MigrationStage.lightweight | Adding new models with no existing model changes is the textbook lightweight case |
| Unique habit identification | Auto-increment IDs or name-based matching | UUID for SwiftData models; stable string IDs for curated library items | UUIDs for persistence, stable strings for library-to-model mapping |
| Category grouping in UI | Manual dictionary grouping | Dictionary(grouping: habits, by: \.categoryRawValue) | Standard library, no custom code needed |

## Common Pitfalls

### Pitfall 1: Forgetting to Update TitheMigrationPlan
**What goes wrong:** New models defined in SchemaV3 but TitheMigrationPlan still only references SchemaV1 and SchemaV2. App crashes on launch with migration error.
**Why it happens:** SchemaV3 is created but the migration plan is not updated to include the V2->V3 stage.
**How to avoid:** Update TitheMigrationPlan.schemas to include SchemaV3.self and add the lightweight migration stage.
**Warning signs:** `fatalError("SwiftData: Failed to initialize ModelContainer")` in TitheApp.init().

### Pitfall 2: Forgetting to Update ModelContainer Schema
**What goes wrong:** TitheApp.swift still creates ModelContainer with `Schema(versionedSchema: SchemaV2.self)`. New models are invisible.
**Why it happens:** The container must reference the latest schema version.
**How to avoid:** Change TitheApp.swift line 46 from `SchemaV2.self` to `SchemaV3.self`.
**Warning signs:** Queries for WorthyHabit return empty results; inserts silently fail.

### Pitfall 3: Enum rawValue Changes Break Migration
**What goes wrong:** Changing a HabitCategory case's rawValue after users have data causes orphaned records.
**Why it happens:** SwiftData stores the string rawValue. If "health_movement" changes to "health-movement", existing records won't match.
**How to avoid:** Lock rawValue strings at design time. Use snake_case consistently. Never rename after shipping.
**Warning signs:** Habits appear in wrong categories or disappear from views.

### Pitfall 4: Computing "Days Active" Expensively
**What goes wrong:** Fetching ALL completions to count distinct days on every Dashboard render causes UI jank.
**Why it happens:** Naive implementation loads all HabitCompletion records into memory.
**How to avoid:** Use FetchDescriptor with a date predicate to limit scope (e.g., last 30 days), or cache the computed count and update on new completions.
**Warning signs:** Dashboard scroll stutters, especially for users with many completions.

### Pitfall 5: Missing @Attribute(.unique) on id Fields
**What goes wrong:** Duplicate records after re-adding a habit from the library.
**Why it happens:** Without uniqueness constraint, inserting a habit with the same conceptual identity creates a duplicate.
**How to avoid:** Use `@Attribute(.unique) var id: UUID` on all @Model classes (already the pattern in SchemaV2.FocusSession).
**Warning signs:** Duplicate habits appearing in the UI.

### Pitfall 6: Cascade Delete Not Set on Completions Relationship
**What goes wrong:** Deleting a WorthyHabit leaves orphaned HabitCompletion records in the database.
**Why it happens:** Default SwiftData delete rule is .nullify, not .cascade.
**How to avoid:** Use `@Relationship(deleteRule: .cascade, inverse: \HabitCompletion.habit)` on WorthyHabit.completions.
**Warning signs:** Database grows unboundedly; stale data in queries.

## Code Examples

### SchemaV3 Definition
```swift
// File: Tithe/Models/SchemaV3.swift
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
        /// HabitCategory.rawValue -- stored as String for query compatibility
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
        
        // Quiz answers (stored as JSON-encoded arrays or comma-separated strings)
        /// What matters most: selected category rawValues
        var whatMattersValues: [String]
        /// Where stress comes from: free-form or selection
        var stressSources: [String]
        /// Preferred pace: e.g. "gentle", "moderate", "ambitious"
        var pacePreference: String
        
        // Persona-signal fields (optional, derived from quiz answers)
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
```

### Updated TitheMigrationPlan
```swift
// File: Tithe/Models/TitheMigrationPlan.swift
import SwiftData

enum TitheMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SchemaV1.self, SchemaV2.self, SchemaV3.self]
    }
    static var stages: [MigrationStage] {
        [
            MigrationStage.lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV2.self),
            // Lightweight: adds WorthyHabit, HabitCompletion, HabitQuizResponse -- no existing model changes
            MigrationStage.lightweight(fromVersion: SchemaV2.self, toVersion: SchemaV3.self)
        ]
    }
}
```

### Updated TitheApp ModelContainer
```swift
// In TitheApp.swift init(), change:
let schema = Schema(versionedSchema: SchemaV3.self)  // was SchemaV2.self
container = try ModelContainer(
    for: schema,
    migrationPlan: TitheMigrationPlan.self
)
```

### HabitCategory Enum + Curated Library
```swift
// File: Tithe/Models/HabitCategory.swift
import Foundation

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
        CuratedHabit(id: "admin-clean-10", name: "Tidy one area for 10 minutes", categoryRawValue: "life_admin", description: nil),
        CuratedHabit(id: "admin-inbox", name: "Clear 5 emails", categoryRawValue: "life_admin", description: nil),
        CuratedHabit(id: "admin-plan-tomorrow", name: "Write tomorrow's top 3 priorities", categoryRawValue: "life_admin", description: nil),
        
        // Creative Expression
        CuratedHabit(id: "create-sketch", name: "Sketch or doodle for 10 minutes", categoryRawValue: "creative_expression", description: nil),
        CuratedHabit(id: "create-write", name: "Write something -- anything", categoryRawValue: "creative_expression", description: "A poem, a paragraph, a thought"),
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
    
    /// Library grouped by category for category grid UI
    static var libraryByCategory: [HabitCategory: [CuratedHabit]] {
        Dictionary(grouping: library, by: \.category)
    }
}
```

### Computing "Days Active" from Completions
```swift
// Derived computation -- NOT stored on the model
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
```

### Adding a Habit from the Curated Library
```swift
// Convert a CuratedHabit to a SwiftData WorthyHabit
extension SchemaV3.WorthyHabit {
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
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Core Data NSManagedObject | SwiftData @Model | WWDC 2023 (iOS 17) | Project already on SwiftData. No migration from Core Data needed. |
| Manual NSPersistentContainer setup | ModelContainer with VersionedSchema | WWDC 2023 | Project uses this pattern. SchemaV3 follows the same approach. |
| Enum predicates not supported | Still not supported in #Predicate | iOS 17-18 | Use rawValue string storage + computed property pattern. Unchanged as of iOS 18. |

**Deprecated/outdated:**
- Core Data: Not used in this project. No concern.
- SwiftData `@Attribute(.spotlight)`: Irrelevant for habit models.

## Open Questions

1. **Exact curated habit content**
   - What we know: 7 categories, 3-4 habits each, ~22 total habits in library
   - What's unclear: Final habit names and descriptions need brand voice review (Plan 15-05 scope)
   - Recommendation: Ship with placeholder content in 15-01; refine copy in 15-05 visual QA pass

2. **Persona-signal derivation logic**
   - What we know: HabitQuizResponse stores raw quiz answers + optional persona signal fields
   - What's unclear: The algorithm for deriving persona signal from quiz answers (Plan 15-02 scope)
   - Recommendation: 15-01 defines the fields only. 15-02 implements the derivation in HabitRecommendationEngine.

3. **HabitQuizResponse cardinality**
   - What we know: Users can retake the quiz from Settings
   - What's unclear: Should we keep all past quiz responses or only the latest?
   - Recommendation: Keep all (append-only). Latest quiz response drives recommendations; history enables future analytics. Query with `SortDescriptor(\.completedAt, order: .reverse)` and take first.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | XCTest (Xcode built-in) |
| Config file | Tithe.xcodeproj (test target: TitheTests) |
| Quick run command | `xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:TitheTests/SchemaV3Tests` |
| Full suite command | `xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16'` |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| HABIT-02 | SchemaV3 models can be inserted and fetched | unit | `xcodebuild test ... -only-testing:TitheTests/SchemaV3Tests/test_canInsertAndFetchWorthyHabit` | No -- Wave 0 |
| HABIT-02 | V2->V3 migration succeeds (ModelContainer initializes) | unit | `xcodebuild test ... -only-testing:TitheTests/SchemaV3Tests/test_migrationV2toV3` | No -- Wave 0 |
| HABIT-06 | daysActive computed correctly from completions | unit | `xcodebuild test ... -only-testing:TitheTests/SchemaV3Tests/test_daysActiveComputation` | No -- Wave 0 |
| HABIT-06 | isCompletedToday returns correct value | unit | `xcodebuild test ... -only-testing:TitheTests/SchemaV3Tests/test_isCompletedToday` | No -- Wave 0 |
| HABIT-07 | CuratedHabit.library contains all 7 categories | unit | `xcodebuild test ... -only-testing:TitheTests/SchemaV3Tests/test_curatedLibraryCoversAllCategories` | No -- Wave 0 |
| HABIT-07 | WorthyHabit convenience init from CuratedHabit maps fields | unit | `xcodebuild test ... -only-testing:TitheTests/SchemaV3Tests/test_worthyHabitFromCurated` | No -- Wave 0 |

### Sampling Rate
- **Per task commit:** `xcodebuild test ... -only-testing:TitheTests/SchemaV3Tests`
- **Per wave merge:** Full test suite
- **Phase gate:** Full suite green before /gsd:verify-work

### Wave 0 Gaps
- [ ] `TitheTests/SchemaV3Tests.swift` -- covers HABIT-02, HABIT-06, HABIT-07
- [ ] In-memory ModelContainer setup for tests (pattern: `ModelConfiguration(isStoredInMemoryOnly: true)`)

## Sources

### Primary (HIGH confidence)
- Project source code: SchemaV1.swift, SchemaV2.swift, TitheMigrationPlan.swift, TitheApp.swift -- direct inspection of established patterns
- Project source code: Charity.swift -- curated library pattern
- Project source code: SwiftDataMigrationService.swift -- migration service pattern
- [Apple: Defining data relationships with enumerations and model classes](https://developer.apple.com/documentation/swiftdata/defining-data-relationships-with-enumerations-and-model-classes) -- enum and relationship patterns

### Secondary (MEDIUM confidence)
- [Donny Wals: A Deep Dive into SwiftData migrations](https://www.donnywals.com/a-deep-dive-into-swiftdata-migrations/) -- verified: re-declaration requirement does NOT apply when using the additive `SchemaVN.models + [...]` pattern (project already uses this)
- [Fatbobman: Considerations for Using Codable and Enums in SwiftData Models](https://fatbobman.com/en/posts/considerations-for-using-codable-and-enums-in-swiftdata-models/) -- verified: enum predicate limitation confirmed for iOS 17-18; rawValue workaround documented
- [Atomic Robot: An Unauthorized Guide to SwiftData Migrations](https://atomicrobot.com/blog/an-unauthorized-guide-to-swiftdata-migrations/) -- lightweight migration for adding new models confirmed
- [Hacking with Swift: Working with relationships](https://www.hackingwithswift.com/quick-start/swiftdata/working-with-relationships) -- one-to-many @Relationship patterns

### Tertiary (LOW confidence)
- None. All findings verified against project source code or official documentation.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- SwiftData is already in use; SchemaV3 follows identical patterns to SchemaV2
- Architecture: HIGH -- all patterns derive from existing project code (SchemaV2, Charity.curated, FocusSession.outcome rawValue)
- Pitfalls: HIGH -- pitfalls 1-3 are the standard SwiftData migration gotchas verified across multiple sources; pitfalls 4-6 are SwiftData relationship fundamentals
- Migration feasibility: HIGH -- adding new models with zero changes to existing models is the simplest lightweight migration case, and the project already has a working V1->V2 precedent

**Research date:** 2026-05-17
**Valid until:** 2026-06-17 (stable -- SwiftData API is mature and unlikely to change before iOS 19)
