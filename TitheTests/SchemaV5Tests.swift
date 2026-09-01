import XCTest
import SwiftData
@testable import Tithe

/// V5 — Worthy Habits binding state. The only structural change from V4:
/// `habitsBound` on `UserProfile`, default false. Every other model is shared
/// by reference from earlier versions (see `SchemaV5.swift`'s own header).
final class SchemaV5Tests: XCTestCase {

    private var container: ModelContainer!
    private var context: ModelContext!

    override func setUpWithError() throws {
        let schema = Schema(versionedSchema: SchemaV5.self)
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [config])
        context = ModelContext(container)
    }

    override func tearDown() {
        context = nil
        container = nil
    }

    /// The persisted preference the setup screen writes (Task 14 / habBind) —
    /// off by default, never sticky. SessionService reads it once at session
    /// start (Task 13) rather than mid-session.
    func test_userProfileDefaultsHabitsBoundFalse() throws {
        let profile = SchemaV5.UserProfile(firebaseUID: "test-uid", displayName: "Test", email: "test@example.com")
        context.insert(profile)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<SchemaV5.UserProfile>())

        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.habitsBound, false)
    }

    /// `habitsBound` is a real, settable attribute — not merely a default that
    /// can never change (Task 14's habBind screen flips it true).
    func test_userProfileHabitsBoundIsSettable() throws {
        let profile = SchemaV5.UserProfile(firebaseUID: "test-uid-2", displayName: "Test", email: "test@example.com")
        context.insert(profile)
        try context.save()

        profile.habitsBound = true
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<SchemaV5.UserProfile>())
        XCTAssertEqual(fetched.first?.habitsBound, true)
    }

    /// V4→V5 is a lightweight stage per `TitheMigrationPlan` — every model
    /// V5 declares is reachable from `SchemaV5.models`, matching the
    /// established V3/V4 header convention.
    func test_schemaV5ModelsIncludesHabitsModelsUnchanged() {
        let modelNames = SchemaV5.models.map { String(describing: $0) }
        XCTAssertTrue(modelNames.contains { $0.contains("WorthyHabit") })
        XCTAssertTrue(modelNames.contains { $0.contains("HabitCompletion") })
        XCTAssertTrue(modelNames.contains { $0.contains("HabitQuizResponse") })
        XCTAssertTrue(modelNames.contains { $0.contains("UserProfile") })
    }
}
