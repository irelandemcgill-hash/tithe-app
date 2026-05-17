import XCTest
import SwiftData
@testable import Tithe

final class SchemaV3Tests: XCTestCase {

    private var container: ModelContainer!
    private var context: ModelContext!

    override func setUpWithError() throws {
        let schema = Schema(versionedSchema: SchemaV3.self)
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [config])
        context = ModelContext(container)
    }

    override func tearDown() {
        context = nil
        container = nil
    }

    // MARK: - HABIT-02: Model Insert & Fetch

    func test_canInsertAndFetchWorthyHabit() throws {
        let habit = SchemaV3.WorthyHabit(
            name: "Take a walk",
            categoryRawValue: "health_movement"
        )
        context.insert(habit)
        try context.save()

        let descriptor = FetchDescriptor<SchemaV3.WorthyHabit>()
        let fetched = try context.fetch(descriptor)

        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.name, "Take a walk")
        XCTAssertEqual(fetched.first?.categoryRawValue, "health_movement")
        XCTAssertEqual(fetched.first?.isActive, true)
        XCTAssertEqual(fetched.first?.isCustom, false)
    }

    func test_canInsertAndFetchHabitQuizResponse() throws {
        let response = SchemaV3.HabitQuizResponse(
            whatMattersValues: ["health_movement", "learning_growth"],
            stressSources: ["work", "sleep"],
            pacePreference: "gentle"
        )
        context.insert(response)
        try context.save()

        let descriptor = FetchDescriptor<SchemaV3.HabitQuizResponse>()
        let fetched = try context.fetch(descriptor)

        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.whatMattersValues, ["health_movement", "learning_growth"])
        XCTAssertEqual(fetched.first?.pacePreference, "gentle")
        XCTAssertNil(fetched.first?.personaSignal)
    }

    // MARK: - HABIT-06: Progress Tracking (No Streaks)

    func test_daysActiveComputation() throws {
        let habit = SchemaV3.WorthyHabit(name: "Read", categoryRawValue: "learning_growth")
        context.insert(habit)

        // Add completions across 3 different days
        let calendar = Calendar.current
        let today = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: today)!

        let c1 = SchemaV3.HabitCompletion(completedAt: today)
        let c2 = SchemaV3.HabitCompletion(completedAt: today) // same day — should not double-count
        let c3 = SchemaV3.HabitCompletion(completedAt: yesterday)
        let c4 = SchemaV3.HabitCompletion(completedAt: twoDaysAgo)

        c1.habit = habit
        c2.habit = habit
        c3.habit = habit
        c4.habit = habit

        context.insert(c1)
        context.insert(c2)
        context.insert(c3)
        context.insert(c4)
        try context.save()

        XCTAssertEqual(habit.daysActive, 3, "Should count 3 distinct days despite 4 completions")
        XCTAssertEqual(habit.totalCompletions, 4, "Should count all 4 completions")
    }

    func test_isCompletedToday() throws {
        let habit = SchemaV3.WorthyHabit(name: "Meditate", categoryRawValue: "spiritual_reflective")
        context.insert(habit)

        XCTAssertFalse(habit.isCompletedToday, "No completions yet")

        let completion = SchemaV3.HabitCompletion(completedAt: Date())
        completion.habit = habit
        context.insert(completion)
        try context.save()

        XCTAssertTrue(habit.isCompletedToday, "Should be true after today's completion")
    }

    func test_isCompletedToday_yesterdayDoesNotCount() throws {
        let habit = SchemaV3.WorthyHabit(name: "Journal", categoryRawValue: "learning_growth")
        context.insert(habit)

        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        let completion = SchemaV3.HabitCompletion(completedAt: yesterday)
        completion.habit = habit
        context.insert(completion)
        try context.save()

        XCTAssertFalse(habit.isCompletedToday, "Yesterday's completion should not count as today")
    }

    // MARK: - HABIT-07: Curated Library

    func test_curatedLibraryCoversAllCategories() {
        let categoriesInLibrary = Set(CuratedHabit.library.map(\.category))
        let allCategories = Set(HabitCategory.allCases)

        XCTAssertEqual(categoriesInLibrary, allCategories, "Library should have at least one habit per category")
    }

    func test_curatedLibraryHasUniqueIDs() {
        let ids = CuratedHabit.library.map(\.id)
        let uniqueIDs = Set(ids)
        XCTAssertEqual(ids.count, uniqueIDs.count, "All curated habit IDs should be unique")
    }

    func test_curatedLibraryGroupedByCategory() {
        let grouped = CuratedHabit.libraryByCategory
        XCTAssertEqual(grouped.count, HabitCategory.allCases.count)

        for category in HabitCategory.allCases {
            XCTAssertNotNil(grouped[category], "\(category.displayName) should have habits")
            XCTAssertGreaterThan(grouped[category]?.count ?? 0, 0)
        }
    }

    func test_worthyHabitFromCurated() throws {
        let curated = CuratedHabit.library.first!
        let habit = SchemaV3.WorthyHabit(from: curated)

        XCTAssertEqual(habit.name, curated.name)
        XCTAssertEqual(habit.categoryRawValue, curated.categoryRawValue)
        XCTAssertEqual(habit.curatedID, curated.id)
        XCTAssertEqual(habit.habitDescription, curated.description)
        XCTAssertFalse(habit.isCustom)
        XCTAssertTrue(habit.isActive)
        XCTAssertTrue(habit.completions.isEmpty)
    }

    // MARK: - Cascade Delete

    func test_deletingHabitCascadesCompletions() throws {
        let habit = SchemaV3.WorthyHabit(name: "Walk", categoryRawValue: "health_movement")
        context.insert(habit)

        let c1 = SchemaV3.HabitCompletion(completedAt: Date())
        c1.habit = habit
        context.insert(c1)
        try context.save()

        // Verify completion exists
        let beforeCount = try context.fetchCount(FetchDescriptor<SchemaV3.HabitCompletion>())
        XCTAssertEqual(beforeCount, 1)

        // Delete the habit
        context.delete(habit)
        try context.save()

        // Completions should be cascade-deleted
        let afterCount = try context.fetchCount(FetchDescriptor<SchemaV3.HabitCompletion>())
        XCTAssertEqual(afterCount, 0, "Completions should be cascade-deleted with habit")
    }

    // MARK: - Category Enum

    func test_habitCategoryDisplayNames() {
        XCTAssertEqual(HabitCategory.healthAndMovement.displayName, "Health & Movement")
        XCTAssertEqual(HabitCategory.lifeAdmin.displayName, "Life Admin")
        XCTAssertEqual(HabitCategory.spiritualAndReflective.displayName, "Spiritual & Reflective")
    }

    func test_habitCategorySystemImages() {
        for category in HabitCategory.allCases {
            XCTAssertFalse(category.systemImage.isEmpty, "\(category) should have a system image")
        }
    }

    func test_habitCategoryRawValueRoundTrip() {
        for category in HabitCategory.allCases {
            let roundTripped = HabitCategory(rawValue: category.rawValue)
            XCTAssertEqual(roundTripped, category, "\(category) should survive rawValue round-trip")
        }
    }
}
