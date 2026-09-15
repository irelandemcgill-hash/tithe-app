import XCTest
import SwiftData
@testable import Tithe

// MARK: - RedesignHabitsWritesTests
//
// Worthy Habits plan (2026-09-14), Task 1. `RedesignHabitsWrites` is the ONLY place this plan
// writes a habit, so its rules are behaviour tests on a real in-memory container rather than
// source pins — `HabitsServiceTests`' own precedent, narrowed to the three SchemaV3 models the
// writes touch.
//
// The four rules, each with the mutant that kills it named on the assertion:
//   H5  a marked row toggles OFF (deleting today's completions and nothing older)
//   H7  adding a curated habit that is already on file REACTIVATES it, never duplicates it
//   H8  a custom habit is trimmed, capped and filed under the chosen category
//   R-10 the cue is `habitDescription`, reactivation never rewrites it, and the library
//        leaves the field free
@MainActor
final class RedesignHabitsWritesTests: XCTestCase {

    private static func context() throws -> ModelContext {
        let container = try ModelContainer(
            for: SchemaV3.WorthyHabit.self, SchemaV3.HabitCompletion.self,
            SchemaV3.HabitQuizResponse.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        return ModelContext(container)
    }

    // MARK: - H5 · the mark toggles

    func testToggleMarksThenUnmarksToday() throws {
        let ctx = try Self.context()
        let habit = SchemaV3.WorthyHabit(name: "Read ten pages", categoryRawValue: "learning_growth")
        ctx.insert(habit)
        try ctx.save()

        try RedesignHabitsWrites.toggleTodayMark(habitID: habit.id, in: ctx)
        XCTAssertTrue(habit.isCompletedToday)

        // *** NAMED MUTANT (a) — a toggle that no-ops on an already-marked row dies here. ***
        try RedesignHabitsWrites.toggleTodayMark(habitID: habit.id, in: ctx)
        XCTAssertFalse(habit.isCompletedToday)
        XCTAssertEqual(habit.completions.count, 0)
    }

    /// R-8's other half: an unmark of TODAY must never reach a past day, or the tenure tally
    /// (days practised) would decrement and the practice would read as shrinking.
    func testUnmarkingTodayLeavesEveryPastDayOnFile() throws {
        let ctx = try Self.context()
        let habit = SchemaV3.WorthyHabit(name: "Stretch for five minutes", categoryRawValue: "health_movement")
        ctx.insert(habit)
        let yesterday = SchemaV3.HabitCompletion(
            completedAt: Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        )
        yesterday.habit = habit
        ctx.insert(yesterday)
        try ctx.save()

        try RedesignHabitsWrites.toggleTodayMark(habitID: habit.id, in: ctx)   // marks today
        try RedesignHabitsWrites.toggleTodayMark(habitID: habit.id, in: ctx)   // unmarks today
        XCTAssertFalse(habit.isCompletedToday)
        XCTAssertEqual(habit.completions.count, 1, "yesterday is history and is never deleted")
        XCTAssertEqual(habit.daysActive, 1)
    }

    // MARK: - H7 · the library add

    func testAddCuratedReactivatesInsteadOfDuplicating() throws {
        let ctx = try Self.context()
        let walk = CuratedHabit.library[0]
        try RedesignHabitsWrites.addCurated(walk, in: ctx)
        try RedesignHabitsWrites.deactivate(curatedID: walk.id, in: ctx)
        XCTAssertTrue(try RedesignHabitsWrites.activeHabits(in: ctx).isEmpty)

        try RedesignHabitsWrites.addCurated(walk, in: ctx)
        let all = try ctx.fetch(FetchDescriptor<SchemaV3.WorthyHabit>())
        // *** NAMED MUTANT (b) — inserting again instead of reactivating dies here. ***
        XCTAssertEqual(all.count, 1, "Mutant (b): inserting again fails this")
        XCTAssertTrue(all[0].isActive)
    }

    func testActiveHabitsIsCreatedAtAscendingAndExcludesTheDeactivated() throws {
        let ctx = try Self.context()
        let older = SchemaV3.WorthyHabit(name: "Clear one surface", categoryRawValue: "life_admin",
                                         createdAt: Date(timeIntervalSince1970: 1_000))
        let newer = SchemaV3.WorthyHabit(name: "Make tomorrow's list", categoryRawValue: "life_admin",
                                         createdAt: Date(timeIntervalSince1970: 2_000))
        let gone = SchemaV3.WorthyHabit(name: "Answer the email you've been avoiding",
                                        categoryRawValue: "life_admin",
                                        isActive: false,
                                        createdAt: Date(timeIntervalSince1970: 1_500))
        [newer, gone, older].forEach(ctx.insert)
        try ctx.save()

        let active = try RedesignHabitsWrites.activeHabits(in: ctx)
        XCTAssertEqual(active.map(\.name), ["Clear one surface", "Make tomorrow's list"])
    }

    // MARK: - H8 · the custom habit

    func testAddCustomTrimsCapsAndFilesUnderTheCategory() throws {
        let ctx = try Self.context()
        try RedesignHabitsWrites.addCustom(name: "  " + String(repeating: "x", count: 70),
                                           category: .financialWellness, in: ctx)
        let h = try XCTUnwrap(try RedesignHabitsWrites.activeHabits(in: ctx).first)
        XCTAssertEqual(h.name.count, 60)
        XCTAssertTrue(h.isCustom)
        XCTAssertEqual(h.category, .financialWellness)
        XCTAssertNil(h.curatedID)
    }

    func testAddCustomRefusesAnEmptyName() throws {
        let ctx = try Self.context()
        try RedesignHabitsWrites.addCustom(name: "   ", category: .lifeAdmin, in: ctx)
        XCTAssertTrue(try RedesignHabitsWrites.activeHabits(in: ctx).isEmpty)
    }

    // MARK: - R-10 · the cue lives in `habitDescription`

    /// The field is FREE: every curated entry carries `description: nil`, and
    /// `SchemaV3.WorthyHabit(from:)` (`SchemaV3.swift:69`) copies that into `habitDescription`.
    /// If the library ever starts carrying descriptions, the cue would be overwriting brand
    /// copy — this is the tripwire for that.
    func testEveryCuratedLibraryEntryLeavesTheDescriptionFieldFree() {
        for curated in CuratedHabit.library {
            XCTAssertNil(curated.description, "\(curated.id) carries a description; the cue field is not free")
        }
    }

    func testSetCueWritesTheHabitDescriptionAndClearsOnEmpty() throws {
        let ctx = try Self.context()
        let habit = SchemaV3.WorthyHabit(name: "Sit in silence for 5 minutes",
                                         categoryRawValue: "spiritual_reflective")
        ctx.insert(habit)
        try ctx.save()

        try RedesignHabitsWrites.setCue(habitID: habit.id, cue: "After coffee", in: ctx)
        XCTAssertEqual(habit.habitDescription, "After coffee")

        try RedesignHabitsWrites.setCue(habitID: habit.id, cue: "   ", in: ctx)
        XCTAssertNil(habit.habitDescription, "a blank cue clears the field rather than storing whitespace")
    }

    /// *** NAMED MUTANT (e) — `addCurated` rewriting `habitDescription` on the reactivation
    /// arm dies here: the member's own cue would be silently thrown away by re-adding a habit
    /// they had removed. ***
    func testAddCuratedOnADeactivatedHabitNeverRewritesTheCue() throws {
        let ctx = try Self.context()
        let walk = CuratedHabit.library[0]
        try RedesignHabitsWrites.addCurated(walk, in: ctx)
        let habit = try XCTUnwrap(try RedesignHabitsWrites.activeHabits(in: ctx).first)
        try RedesignHabitsWrites.setCue(habitID: habit.id, cue: "Before bed", in: ctx)
        try RedesignHabitsWrites.deactivate(curatedID: walk.id, in: ctx)

        try RedesignHabitsWrites.addCurated(walk, in: ctx)
        XCTAssertEqual(habit.habitDescription, "Before bed")
    }

    func testSetCueIsCappedAtTheCustomFieldsOwnLimit() throws {
        let ctx = try Self.context()
        let habit = SchemaV3.WorthyHabit(name: "Write something. Anything.",
                                         categoryRawValue: "creative_expression")
        ctx.insert(habit)
        try ctx.save()
        try RedesignHabitsWrites.setCue(habitID: habit.id,
                                        cue: String(repeating: "y", count: 90), in: ctx)
        XCTAssertEqual(habit.habitDescription?.count, 60)
    }

    // MARK: - R-9 · the rest day

    func testTheRestDayIsTodayOnlyAndTogglesOff() {
        let defaults = UserDefaults(suiteName: "RedesignHabitsWritesTests.restDay")!
        defaults.removePersistentDomain(forName: "RedesignHabitsWritesTests.restDay")

        XCTAssertFalse(RedesignHabitsWrites.isRestDay(defaults: defaults))
        RedesignHabitsWrites.setRestDay(true, defaults: defaults)
        XCTAssertTrue(RedesignHabitsWrites.isRestDay(defaults: defaults))
        RedesignHabitsWrites.setRestDay(false, defaults: defaults)
        XCTAssertFalse(RedesignHabitsWrites.isRestDay(defaults: defaults))
    }

    /// *** NAMED MUTANT (f) — storing a bare `true` instead of the DAY it was set for dies
    /// here: a rest day chosen once would suppress the count for ever. ***
    func testYesterdaysRestDayDoesNotSuppressTodaysCount() {
        let name = "RedesignHabitsWritesTests.restDayStale"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        defaults.set(Calendar.current.startOfDay(for: yesterday),
                     forKey: RedesignHabitsWrites.restDayKey)
        XCTAssertFalse(RedesignHabitsWrites.isRestDay(defaults: defaults))
    }
}
