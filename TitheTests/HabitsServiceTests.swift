import XCTest
import SwiftData
@testable import Tithe

@MainActor
final class HabitsServiceTests: XCTestCase {

    private var container: ModelContainer!
    private var context: ModelContext!
    private var service: HabitsService!

    override func setUpWithError() throws {
        let schema = Schema(versionedSchema: SchemaV5.self)
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [config])
        context = ModelContext(container)
        service = HabitsService()
        service.configure(modelContext: context)
    }

    override func tearDown() {
        service = nil
        context = nil
        container = nil
    }

    // MARK: - unmarkedTodayCount

    /// The exact predicate the (gated) binding hook needs: unmarked = active
    /// minus completed-today.
    func test_unmarkedTodayCountExcludesCompleted() throws {
        let habits = [
            SchemaV3.WorthyHabit(name: "Walk", categoryRawValue: "health_movement"),
            SchemaV3.WorthyHabit(name: "Read", categoryRawValue: "mind"),
            SchemaV3.WorthyHabit(name: "Journal", categoryRawValue: "mind"),
        ]
        habits.forEach { context.insert($0) }

        let completion = SchemaV3.HabitCompletion()
        completion.habit = habits[0]
        context.insert(completion)
        try context.save()

        XCTAssertEqual(service.unmarkedTodayCount(), 2)
    }

    func test_unmarkedTodayCountIsZeroWhenAllCompleted() throws {
        let habit = SchemaV3.WorthyHabit(name: "Walk", categoryRawValue: "health_movement")
        context.insert(habit)
        let completion = SchemaV3.HabitCompletion()
        completion.habit = habit
        context.insert(completion)
        try context.save()

        XCTAssertEqual(service.unmarkedTodayCount(), 0)
    }

    // MARK: - loadFailed (Task 6, habUnreadable)
    //
    // Genuine, if rare, failure trigger: `activeHabits()`'s SwiftData fetch
    // throwing (e.g. a corrupted persistent store) — not exercisable through
    // the in-memory `ModelContainer` this suite uses, so these pins hold the
    // NON-failure shape: the flag defaults false and stays false through
    // both an empty and a populated successful fetch. The failure branch
    // itself is guarded by the type system (a `do/catch` around a throwing
    // `fetch` call) and by `HabitsViewTests.test_unreadableOutranksEmpty`'s
    // coverage of the VIEW's routing once the flag IS true.
    func test_loadFailedDefaultsFalse() {
        XCTAssertFalse(service.loadFailed)
    }

    func test_loadFailedStaysFalseAfterASuccessfulEmptyFetch() throws {
        XCTAssertTrue(service.activeHabits().isEmpty)
        XCTAssertFalse(service.loadFailed)
    }

    func test_loadFailedStaysFalseAfterASuccessfulNonEmptyFetch() throws {
        let habit = SchemaV3.WorthyHabit(name: "Walk", categoryRawValue: "health_movement")
        context.insert(habit)
        try context.save()

        XCTAssertFalse(service.activeHabits().isEmpty)
        XCTAssertFalse(service.loadFailed)
    }

    /// Regression pin, Task 6 fix round 1 (review HIGH): `loadFailed` must
    /// stay a plain property, never `@Published`. `HabitsView.body` calls
    /// `activeHabits()` — which reassigns `loadFailed` — unconditionally on
    /// every render; a `@Published` reassignment there republishes on every
    /// single render (SwiftUI's "publishing changes from within view
    /// updates" hazard, self-re-arming for as long as the view is on
    /// screen). No unit test can observe that runtime hazard directly (it
    /// prints a console warning and forces extra render passes rather than
    /// failing an assertion — the exact reason the review's own root-cause
    /// analysis gives for why the original 25-test green run didn't catch
    /// it), so this is a source-scan pin instead, same technique
    /// `test_noVerificationAPISurface` already uses for its own banned
    /// terms. Mutant: reintroducing `@Published` before `loadFailed` →
    /// this pin dies.
    func test_loadFailedIsNeverPublished() throws {
        let source = try Self.readSource(relativePath: "Tithe/Services/HabitsService.swift")
        XCTAssertNil(
            source.range(of: "@Published private(set) var loadFailed"),
            "HabitsService.swift declares loadFailed as @Published — this republishes on every HabitsView.body render (activeHabits() reassigns it unconditionally), the exact SwiftUI publish-during-view-update hazard Task 6's fix round 1 removed"
        )
    }

    // MARK: - activeHabits

    func test_activeHabitsExcludesInactive() throws {
        let active = SchemaV3.WorthyHabit(name: "Walk", categoryRawValue: "health_movement")
        let inactive = SchemaV3.WorthyHabit(name: "Old", categoryRawValue: "mind", isActive: false)
        context.insert(active)
        context.insert(inactive)
        try context.save()

        let result = service.activeHabits()
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.name, "Walk")
    }

    func test_activeHabitsMapsEveryField() throws {
        let habit = SchemaV3.WorthyHabit(
            name: "Walk",
            categoryRawValue: "health_movement",
            curatedID: "curated-walk",
            isCustom: false
        )
        context.insert(habit)
        try context.save()

        let record = try XCTUnwrap(service.activeHabits().first)
        XCTAssertEqual(record.id, habit.id)
        XCTAssertEqual(record.name, "Walk")
        XCTAssertEqual(record.categoryRawValue, "health_movement")
        XCTAssertEqual(record.curatedID, "curated-walk")
        XCTAssertEqual(record.isCustom, false)
        XCTAssertEqual(record.isActive, true)
        XCTAssertEqual(record.createdAt, habit.createdAt)
        XCTAssertEqual(record.category, .healthAndMovement)
    }

    // MARK: - isCompletedToday

    func test_isCompletedTodayReflectsCompletion() throws {
        let habit = SchemaV3.WorthyHabit(name: "Walk", categoryRawValue: "health_movement")
        context.insert(habit)
        try context.save()

        XCTAssertFalse(service.isCompletedToday(habit.id))

        let completion = SchemaV3.HabitCompletion()
        completion.habit = habit
        context.insert(completion)
        try context.save()

        XCTAssertTrue(service.isCompletedToday(habit.id))
    }

    // MARK: - Binding preference (Task 2 wires the surface; PHYSICALLY inert
    // until Task 12b's lockstep schema migration lands — review HIGH, fix
    // round 1: `isBindingSchemaLive` gates both accessors before either
    // touches `modelContext`, so the hazardous SchemaV5 fetch is unreachable
    // through the public API while it is `false`. See HabitsService.swift's
    // doc comment on the flag for the full crash mechanism.)

    /// Even with a real, correctly-shaped `SchemaV5.UserProfile` present,
    /// `isBound()` returns the safe default while the schema guard is off —
    /// it never even reaches the fetch.
    func test_isBoundDefaultsFalse() throws {
        let profile = SchemaV5.UserProfile(firebaseUID: "uid", displayName: "Test", email: "t@example.com")
        context.insert(profile)
        try context.save()

        XCTAssertFalse(service.isBound())
    }

    /// `setBound(true)` must not mutate the store while the schema guard is
    /// off — asserted by re-fetching the profile directly (bypassing
    /// `HabitsService`) rather than trusting `isBound()` alone, so this test
    /// cannot pass by two wrongs (a no-op write AND a no-op read) canceling
    /// out silently.
    func test_setBoundDoesNotMutateStoreWhileSchemaGuardIsOff() throws {
        let profile = SchemaV5.UserProfile(firebaseUID: "uid", displayName: "Test", email: "t@example.com")
        context.insert(profile)
        try context.save()

        service.setBound(true)

        let refetched = try context.fetch(FetchDescriptor<SchemaV5.UserProfile>()).first
        XCTAssertEqual(refetched?.habitsBound, false, "setBound must no-op, not silently write, while isBindingSchemaLive is false")
        XCTAssertFalse(service.isBound())
    }

    /// Same no-op contract when a profile was already `habitsBound == true`
    /// by some other path — `setBound(false)` must not touch it either;
    /// "inert" means neither direction reaches the store.
    func test_setBoundDoesNotClearAnExistingTrueValueWhileSchemaGuardIsOff() throws {
        let profile = SchemaV5.UserProfile(firebaseUID: "uid", displayName: "Test", email: "t@example.com")
        profile.habitsBound = true
        context.insert(profile)
        try context.save()

        service.setBound(false)

        let refetched = try context.fetch(FetchDescriptor<SchemaV5.UserProfile>()).first
        XCTAssertEqual(refetched?.habitsBound, true, "setBound must no-op in either direction while isBindingSchemaLive is false")
    }

    /// THE regression pin (review HIGH, fix round 1): the exact scenario that
    /// previously crashed. `TitheApp.swift` hands `HabitsService` the real
    /// app container's `mainContext`, and that container is opened at
    /// `SchemaV4` (`ModelContainerLoader.swift`, unmigrated until Task 12b).
    /// Builds a container shaped exactly like the real one — `Schema
    /// (versionedSchema: SchemaV4.self)`, a real `SchemaV4.UserProfile`
    /// inserted — and calls BOTH `isBound()` and `setBound(_:)` against it.
    /// Before this fix, `isBound()` alone crashed with an uncatchable
    /// `fatalError` ("Failed to cast model Tithe.SchemaV4.UserProfile...to
    /// UserProfile") the moment it ran `FetchDescriptor<SchemaV5.UserProfile>`
    /// against this exact container shape — empirically reproduced during
    /// Task 2's original implementation. This test proves the physical guard
    /// makes that fetch unreachable: no crash, and both accessors report the
    /// safe/no-op behavior.
    func test_bindingAccessorsAreSafeAgainstARealContainerShapedSchemaV4Context() throws {
        let v4Schema = Schema(versionedSchema: SchemaV4.self)
        let v4Config = ModelConfiguration(isStoredInMemoryOnly: true)
        let v4Container = try ModelContainer(for: v4Schema, configurations: [v4Config])
        let v4Context = ModelContext(v4Container)

        let v4Profile = SchemaV4.UserProfile(firebaseUID: "real-uid", displayName: "Real", email: "real@example.com")
        v4Context.insert(v4Profile)
        try v4Context.save()

        let hazardService = HabitsService()
        hazardService.configure(modelContext: v4Context)

        // The crash, if the guard were absent, would happen inside these two
        // calls — reaching the assertions below at all is part of the proof.
        XCTAssertFalse(hazardService.isBound())
        hazardService.setBound(true) // must not crash, must not throw

        XCTAssertFalse(hazardService.isBound(), "still false — setBound must not have reached the SchemaV4 store either")
    }

    // MARK: - Unconfigured safety

    /// No screen calls `configure(modelContext:)` before `TitheApp.init()` in
    /// production, but a service that traps on a nil context turns any
    /// ordering mistake into a launch crash instead of an empty state.
    func test_unconfiguredServiceReturnsSafeDefaults() {
        let unconfigured = HabitsService()
        XCTAssertEqual(unconfigured.activeHabits(), [])
        XCTAssertEqual(unconfigured.unmarkedTodayCount(), 0)
        XCTAssertFalse(unconfigured.isCompletedToday(UUID()))
        XCTAssertFalse(unconfigured.isBound())
        unconfigured.setBound(true) // must not crash; silently no-ops
    }

    // MARK: - Attestation-only invariant (Global Constraints, binding)
    //
    // HabitsService is a value-type register, not a verification surface —
    // no HealthKit call, no network verification call, no streak computation
    // anywhere in the type. Mutant: reintroduce any of the banned identifiers
    // → this pin dies.

    func test_noVerificationAPISurface() throws {
        let source = try Self.readSource(relativePath: "Tithe/Services/HabitsService.swift")
        let banned = ["HKHealthStore", "streak", "verify", "score"]
        for term in banned {
            XCTAssertNil(
                source.range(of: term, options: .caseInsensitive),
                "HabitsService.swift contains \"\(term)\" — the attestation-only invariant forbids any verification/measurement/scoring surface"
            )
        }
    }

    // MARK: - sessionBinding naming guard (Global Constraints §4, binding)
    //
    // Every architectural name (service, model, enum case, method, property)
    // introduced by this task uses `sessionBinding`/`habitsBound`/`bindingHold`
    // vocabulary — never `terms` as an identifier. Scoped to this task's own
    // new files; widen the file list as later tasks introduce new
    // architectural names. Mutant: rename `habitsBound` to `termsBound` →
    // this pin dies (empirically verified 2026-08-31: renaming it across
    // SchemaV5.swift, HabitsService.swift, and both test files leaves every
    // other test green and fails exactly this one, on SchemaV5.swift).

    func test_noTermsIdentifierInNewArchitecturalDeclarations() throws {
        for relativePath in ["Tithe/Services/HabitsService.swift", "Tithe/Models/SchemaV5.swift"] {
            let source = try Self.readSource(relativePath: relativePath)
            let offenders = Self.declaredIdentifiers(in: source).filter { $0.lowercased().contains("terms") }
            XCTAssertTrue(
                offenders.isEmpty,
                "\(relativePath) declares \(offenders) — the sessionBinding naming guard forbids `terms` in any new type/case/method/property name"
            )
        }
    }

    /// The guard's own mutation evidence.
    func test_declaredIdentifiersExtraction_findsTypesFuncsCasesAndProperties() {
        let source = """
        final class Foo {
            var habitsBound: Bool = false
            func configure(modelContext: ModelContext) {}
        }
        enum Bar {
            case one
        }
        """
        let names = Set(Self.declaredIdentifiers(in: source))
        XCTAssertTrue(names.isSuperset(of: ["Foo", "habitsBound", "configure", "Bar", "one"]))
    }

    func test_namingGuardWouldCatchTheTermsBoundMutant() {
        let mutated = "extension SchemaV5 { @Model final class UserProfile { var termsBound: Bool = false } }"
        let offenders = Self.declaredIdentifiers(in: mutated).filter { $0.lowercased().contains("terms") }
        XCTAssertEqual(offenders, ["termsBound"])
    }

    // MARK: - Source-scan helpers

    private static func declaredIdentifiers(in source: String) -> [String] {
        let patterns = [
            #"\b(?:final\s+class|class|struct|enum|protocol)\s+(\w+)"#,
            #"\bfunc\s+(\w+)"#,
            #"\bcase\s+(\w+)"#,
            #"\b(?:var|let)\s+(\w+)\s*:"#,
        ]
        var names: [String] = []
        let nsSource = source as NSString
        for pattern in patterns {
            let regex = try! NSRegularExpression(pattern: pattern)
            let matches = regex.matches(in: source, range: NSRange(location: 0, length: nsSource.length))
            for match in matches where match.numberOfRanges > 1 {
                names.append(nsSource.substring(with: match.range(at: 1)))
            }
        }
        return names
    }

    private static func readSource(relativePath: String) throws -> String {
        let root = try repositoryRoot()
        return try String(contentsOf: root.appendingPathComponent(relativePath), encoding: .utf8)
    }

    private enum SweepError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from):
                return "could not locate Tithe.xcodeproj walking up from \(from) — the source scan cannot verify a tree it cannot find"
            }
        }
    }

    private static func repositoryRoot(from filePath: String = #filePath) throws -> URL {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return directory
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SweepError.rootNotFound(filePath)
    }
}
