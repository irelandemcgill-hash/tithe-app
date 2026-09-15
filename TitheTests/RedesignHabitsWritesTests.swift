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

    // =====================================================================
    // MARK: - Fix round 1
    // =====================================================================

    // MARK: Important 1 — a cue is attached to a row that is genuinely NEW

    /// The rule the container needs after `addCustom`: which row, if any, did that write
    /// actually add. A WRITE THAT THREW added nothing, and "nothing" must read as nil rather
    /// than as the newest existing row — otherwise a failed write hands the member's cue to a
    /// habit they already had.
    ///
    /// *** NAMED MUTANT (m) — `after.last` dies on the second and third cases. ***
    func testNewlyAddedIsTheIdThatWasNotThereBeforeAndNilWhenNothingWasAdded() {
        let a = UUID(), b = UUID(), c = UUID()
        XCTAssertEqual(RedesignHabitsMapping.newlyAdded(before: [a, b], after: [a, b, c]), c)
        XCTAssertNil(RedesignHabitsMapping.newlyAdded(before: [a, b], after: [a, b]),
                     "a write that threw added nothing, and nothing is not the newest existing row")
        XCTAssertNil(RedesignHabitsMapping.newlyAdded(before: [a, b], after: [b]),
                     "a row disappearing is not a row appearing")
        XCTAssertEqual(RedesignHabitsMapping.newlyAdded(before: [], after: [a]), a)
    }

    /// The whole point, stated as the thing that must not happen: an existing habit's cue is
    /// never touched by a custom-habit write that added nothing.
    func testAFailedCustomWriteLeavesTheExistingRowsCueAlone() throws {
        let ctx = try Self.context()
        let existing = SchemaV3.WorthyHabit(name: "Read ten pages", categoryRawValue: "learning_growth")
        ctx.insert(existing)
        try ctx.save()
        try RedesignHabitsWrites.setCue(habitID: existing.id, cue: "After coffee", in: ctx)

        let before = Set(try RedesignHabitsWrites.activeHabits(in: ctx).map(\.id))
        // The write that adds nothing: `addCustom` refuses an empty name (H8).
        try RedesignHabitsWrites.addCustom(name: "   ", category: .lifeAdmin, in: ctx)
        let after = try RedesignHabitsWrites.activeHabits(in: ctx).map(\.id)

        XCTAssertNil(RedesignHabitsMapping.newlyAdded(before: before, after: after))
        XCTAssertEqual(existing.habitDescription, "After coffee")
    }

    // MARK: Important 2 / FD-79 — a retake never deactivates the member's own habits

    /// The shipped `QuizViewModel.saveResults` deactivates every curated habit that is not in
    /// the new proposal (`QuizViewModel.swift:57-60`), so a member who added three habits from
    /// the library and then retook the quiz lost all three, silently. FD-79: under the flag a
    /// retake never deactivates. `QuizViewModel.swift` is NOT edited — the correction is made
    /// after it, through the writes.
    ///
    /// *** NAMED MUTANT (o) — dropping `habit.isActive = true` from `reactivate` dies here. ***
    func testARetakeNeverDeactivatesTheMembersOwnLibraryHabits() throws {
        let ctx = try Self.context()
        let added = [CuratedHabit.library[0], CuratedHabit.library[4], CuratedHabit.library[7]]
        for curated in added { try RedesignHabitsWrites.addCurated(curated, in: ctx) }
        let preserved = Set(try RedesignHabitsWrites.activeHabits(in: ctx).compactMap(\.curatedID))
        XCTAssertEqual(preserved.count, 3)

        // The retake: a proposal that omits every one of them.
        let viewModel = QuizViewModel()
        viewModel.recommendedHabits = [CuratedHabit.library[10]]
        viewModel.saveResults(context: ctx)
        XCTAssertEqual(try RedesignHabitsWrites.activeHabits(in: ctx).count, 1,
                       "the shipped save is what this rule exists to correct — if this ever reads 4, the shipped behaviour changed and FD-79 needs re-reading")

        try RedesignHabitsWrites.reactivate(curatedIDs: preserved, in: ctx)

        let active = Set(try RedesignHabitsWrites.activeHabits(in: ctx).compactMap(\.curatedID))
        for curated in added {
            XCTAssertTrue(active.contains(curated.id), "\(curated.id) was the member's and must survive a retake")
        }
        XCTAssertTrue(active.contains(CuratedHabit.library[10].id), "the newly proposed habit stays too")
    }

    /// Reactivation is not a blanket undo: a habit the member REMOVED with the library's Added
    /// control before the retake stays removed, because it was not active when the snapshot was
    /// taken. Removal stays the library's control (FD-79).
    func testReactivationOnlyRestoresWhatWasActiveWhenTheSnapshotWasTaken() throws {
        let ctx = try Self.context()
        let kept = CuratedHabit.library[0]
        let removed = CuratedHabit.library[4]
        try RedesignHabitsWrites.addCurated(kept, in: ctx)
        try RedesignHabitsWrites.addCurated(removed, in: ctx)
        try RedesignHabitsWrites.deactivate(curatedID: removed.id, in: ctx)

        let preserved = Set(try RedesignHabitsWrites.activeHabits(in: ctx).compactMap(\.curatedID))
        XCTAssertEqual(preserved, [kept.id])

        let viewModel = QuizViewModel()
        viewModel.recommendedHabits = [CuratedHabit.library[10]]
        viewModel.saveResults(context: ctx)
        try RedesignHabitsWrites.reactivate(curatedIDs: preserved, in: ctx)

        let active = Set(try RedesignHabitsWrites.activeHabits(in: ctx).compactMap(\.curatedID))
        XCTAssertTrue(active.contains(kept.id))
        XCTAssertFalse(active.contains(removed.id), "the library's Added control is still how a habit is removed")
    }

    // =====================================================================
    // MARK: - Final review fix wave (2026-09-15)
    // =====================================================================

    // MARK: Minor 1 — a proposal cue belongs to a habit, not to a row

    /// The literal case the review names: a cue chosen on the SECOND proposal row survives a
    /// swap of the FIRST, and lands on the habit it was chosen for once the save has put the
    /// rows on file. `RedesignHabitsFlow` holds the cue in exactly this shape — a map keyed by
    /// `curatedID`, spent after `saveResults` — and this is that shape's behaviour, on a real
    /// container rather than inferred from the view.
    /// Driven through the two real symbols the container spends — `RedesignHabitsMapping
    /// .swapped` for the swap and `.cueWrites` for the pairing — on a real container, so this
    /// is the rule end to end rather than a model of it.
    func testAProposalCueSurvivesASwapOfAnotherRowAndLandsOnItsOwnHabit() throws {
        let ctx = try Self.context()
        var proposals = Array(CuratedHabit.library.prefix(3))
        let chosenFor = proposals[1]                      // "Stretch for five minutes"
        var cues: [String: String] = [chosenFor.id: "After coffee"]

        // The member swaps row 0. The row it replaced takes its own cue with it (there is none
        // here); the cue on row 1 is not addressed by a row at all and cannot be disturbed.
        let replaced = proposals[0].id
        proposals = RedesignHabitsMapping.swapped(proposals: proposals, at: 0)
        XCTAssertNotEqual(proposals[0].id, replaced, "the swap actually replaced row 0")
        cues[replaced] = nil

        for curated in proposals { try RedesignHabitsWrites.addCurated(curated, in: ctx) }
        let all = try RedesignHabitsWrites.activeHabits(in: ctx)
        let onFile = Dictionary(uniqueKeysWithValues: all.compactMap { h in h.curatedID.map { (h.id, $0) } })
        for write in RedesignHabitsMapping.cueWrites(cues, onFile: onFile) {
            try RedesignHabitsWrites.setCue(habitID: write.habitID, cue: write.cue, in: ctx)
        }

        let cued = all.filter { $0.habitDescription != nil }
        XCTAssertEqual(cued.count, 1, "one cue was chosen, so one habit carries one")
        XCTAssertEqual(cued.first?.curatedID, chosenFor.id,
                       "the cue is on the habit the member chose it for")
        XCTAssertEqual(cued.first?.habitDescription, "After coffee")
    }

    /// And the case a row index cannot survive at all. `QuizViewModel.confirmedHabits` is
    /// `recommendedHabits` FILTERED (`QuizViewModel.swift:32-34`), so a habit leaving the
    /// proposal shifts every index behind it: key 1 resolved through the confirmed list would
    /// hand the member's cue to the habit that moved up into that slot. Keyed by the habit,
    /// the shift cannot reach it.
    func testAProposalCueFollowsItsHabitWhenARowLeavesTheProposal() throws {
        let ctx = try Self.context()
        let viewModel = QuizViewModel()
        viewModel.recommendedHabits = Array(CuratedHabit.library.prefix(3))
        let chosenFor = viewModel.recommendedHabits[1]    // "Stretch for five minutes", row 1
        let cues: [String: String] = [chosenFor.id: "After coffee"]

        // A habit leaves the proposal between the choice and the save.
        viewModel.deselectedHabitIDs = [viewModel.recommendedHabits[0].id]
        let confirmed = viewModel.confirmedHabits
        XCTAssertEqual(confirmed.count, 2)
        XCTAssertNotEqual(confirmed[1].id, chosenFor.id,
                          "row 1 no longer names the habit the cue was chosen for — that is the bug")

        viewModel.saveResults(context: ctx)
        let all = try RedesignHabitsWrites.activeHabits(in: ctx)
        let onFile = Dictionary(uniqueKeysWithValues: all.compactMap { h in h.curatedID.map { (h.id, $0) } })
        for write in RedesignHabitsMapping.cueWrites(cues, onFile: onFile) {
            try RedesignHabitsWrites.setCue(habitID: write.habitID, cue: write.cue, in: ctx)
        }

        let cued = all.filter { $0.habitDescription != nil }
        XCTAssertEqual(cued.count, 1)
        XCTAssertEqual(cued.first?.curatedID, chosenFor.id)
        XCTAssertEqual(cued.first?.name, chosenFor.name)
    }

    // MARK: Minor 5 (ii) — an unmark clears the whole day

    /// A day can hold more than one completion: `DashboardHabitCard` only ever inserts
    /// (`DashboardHabitCard.swift:87-89`), so a member who marks a habit on the shipped card
    /// and again on the redesign row has two rows for today. The unmark must clear the DAY, or
    /// the row would need two taps to come off and the second tap would look like a bug.
    ///
    /// *** NAMED MUTANT (z5) — `today.first.map(context.delete)` instead of
    /// `today.forEach(context.delete)` dies here: the row stays marked. ***
    func testUnmarkingClearsEveryOneOfTodaysCompletionsAndNothingOlder() throws {
        let ctx = try Self.context()
        let habit = SchemaV3.WorthyHabit(name: "Read ten pages", categoryRawValue: "learning_growth")
        ctx.insert(habit)
        for _ in 0..<2 {
            let today = SchemaV3.HabitCompletion()
            today.habit = habit
            ctx.insert(today)
        }
        let yesterday = SchemaV3.HabitCompletion(
            completedAt: Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        )
        yesterday.habit = habit
        ctx.insert(yesterday)
        try ctx.save()
        XCTAssertEqual(habit.completions.count, 3)
        XCTAssertTrue(habit.isCompletedToday)

        try RedesignHabitsWrites.toggleTodayMark(habitID: habit.id, in: ctx)

        XCTAssertFalse(habit.isCompletedToday, "one tap clears the day, not one row of it")
        XCTAssertEqual(habit.completions.count, 1, "and yesterday is history, never deleted")
        XCTAssertEqual(habit.daysActive, 1)
    }
}
