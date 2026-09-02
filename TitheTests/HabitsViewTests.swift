import XCTest
import SwiftData
@testable import Tithe

// MARK: - HabitsViewTests
//
// Pins for Task 5 (habView core + habNone/habAll, worthy-habits plan
// 2026-08-31). Locked here:
//
// 1. The eight `CopyBank.HabitsView` node strings (§5.06, verbatim).
// 2. The count block's data derivation — total minus
//    `HabitsService.unmarkedTodayCount()` — for both edges: habNone (§5.06
//    "11": "0 of 5", every circle empty) and habAll (§5.06 "12": "5 of 5",
//    no celebration). habNone/habAll are the SAME screen fed a zero/all-
//    marked data state (see HabitsView.swift's own header note), so these
//    pins exercise real `HabitsService` + in-memory `ModelContainer` data,
//    not a hardcoded fixture — the plan's own named mutant ("habAll's
//    completion filter inverted → count block reads wrong") lives in
//    `HabitsService.unmarkedTodayCount()`'s filter, which this test reaches
//    through the real service.
// 3. `HabitsView.tenureText(days:)`'s singular/plural rendering.

@MainActor
final class HabitsViewTests: XCTestCase {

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

    // MARK: - Locked copy (§5.06, verbatim)

    func test_habViewCopyLocked() {
        XCTAssertEqual(CopyBank.HabitsView.title, "Your habits live here.")
        XCTAssertEqual(CopyBank.HabitsView.sub, "Small, repeatable actions that compound.")
        XCTAssertEqual(CopyBank.HabitsView.markedTodayCaption, "marked today")
        XCTAssertEqual(CopyBank.HabitsView.footnote, "Marked on your word. Never verified.")
        XCTAssertEqual(CopyBank.HabitsView.invitationTitle, "Put them in the terms")
        XCTAssertEqual(CopyBank.HabitsView.invitationSub, "Optional. The shield holds until they're marked.")
        XCTAssertEqual(CopyBank.HabitsView.addHabitCTA, "Add a habit")
        XCTAssertEqual(CopyBank.HabitsView.retakeQuizCTA, "Retake the values quiz")
    }

    // MARK: - habEmpty / habUnreadable locked copy (Task 6, §7, verbatim)
    //
    // Plan's Step 1 pin, run first as RED before Task 6's implementation
    // existed (CopyBank had no `empty*`/`unreadable*` members yet).
    func test_emptyAndUnreadableAreDistinctCopy() {
        XCTAssertEqual(CopyBank.HabitsView.emptyHeadline, "Nothing chosen yet.")
        XCTAssertEqual(CopyBank.HabitsView.emptySub, "The values quiz proposes a few. You keep what fits.")
        XCTAssertEqual(CopyBank.HabitsView.emptyCTA, "Take the values quiz")
        XCTAssertEqual(CopyBank.HabitsView.emptySecondary, "Choose from the library instead")
        XCTAssertEqual(CopyBank.HabitsView.unreadableHeadline, "We can't read your habits right now.")
        XCTAssertEqual(CopyBank.HabitsView.unreadableSub, "Nothing is lost. It just can't be shown yet.")
        XCTAssertEqual(CopyBank.HabitsView.unreadableRetryCTA, "Try again")
        XCTAssertNotEqual(CopyBank.HabitsView.emptyHeadline, CopyBank.HabitsView.unreadableHeadline)
    }

    // MARK: - Display state (Task 6, §7: "unreadable outranks empty")
    //
    // Exercises the VIEW branch directly, not just the copy — the plan's own
    // named mutant ("empty and unreadable branches collapsed to one
    // `if activeHabits.isEmpty` check") still passes
    // `test_emptyAndUnreadableAreDistinctCopy`'s `assertNotEqual` (the two
    // constants are still different strings) but dies here, because a
    // collapsed check can never route to `.unreadable` at all.
    func test_unreadableOutranksEmpty() {
        XCTAssertEqual(HabitsView.displayState(loadFailed: true, habitsCount: 0), .unreadable)
        XCTAssertEqual(HabitsView.displayState(loadFailed: true, habitsCount: 5), .unreadable)
        XCTAssertEqual(HabitsView.displayState(loadFailed: false, habitsCount: 0), .empty)
        XCTAssertEqual(HabitsView.displayState(loadFailed: false, habitsCount: 5), .content)
    }

    /// Named per the plan's Step 4: a store that is BOTH unreadable AND
    /// would decode to zero habits must render the unreadable branch, never
    /// the empty branch — this is the exact scenario a corrupted store
    /// produces (it decodes to `[]`, same as a genuinely empty register).
    func test_unreadableNeverRendersAsEmpty() {
        let state = HabitsView.displayState(loadFailed: true, habitsCount: 0)
        XCTAssertEqual(state, .unreadable)
        XCTAssertNotEqual(state, .empty)
    }

    // MARK: - Count block (§5.06 "11" habNone / "12" habAll)

    /// habNone: 0 marked, every circle empty — no color change, no nudge
    /// (§5.06).
    func test_countBlockReadsZeroOfFiveForHabNone() throws {
        _ = makeHabits(count: 5)
        // No completions inserted — nothing marked today.

        let total = service.activeHabits().count
        let marked = total - service.unmarkedTodayCount()

        XCTAssertEqual(total, 5)
        XCTAssertEqual(marked, 0)
        XCTAssertEqual(HabitsView.todayCountText(marked: marked, total: total), "0 of 5")
    }

    /// habAll: every habit marked today — "5 of 5", no celebration (§5.06:
    /// "There is no celebration state: completion is not celebrated over
    /// carrying"). Mutant: inverting the completed/unmarked filter behind
    /// `HabitsService.unmarkedTodayCount()` flips this to "0 of 5" — pin
    /// dies.
    func test_countBlockReadsFiveOfFiveForHabAll() throws {
        let habits = makeHabits(count: 5)
        for habit in habits {
            let completion = SchemaV3.HabitCompletion()
            completion.habit = habit
            context.insert(completion)
        }
        try context.save()

        let total = service.activeHabits().count
        let marked = total - service.unmarkedTodayCount()

        XCTAssertEqual(total, 5)
        XCTAssertEqual(marked, 5)
        XCTAssertEqual(HabitsView.todayCountText(marked: marked, total: total), "5 of 5")
    }

    /// The "some marked" middle state — not a named node, but guards the
    /// same subtraction from silently only working at the two edges.
    func test_countBlockReadsPartialMarkedCount() throws {
        let habits = makeHabits(count: 5)
        let completion = SchemaV3.HabitCompletion()
        completion.habit = habits[0]
        context.insert(completion)
        try context.save()

        let total = service.activeHabits().count
        let marked = total - service.unmarkedTodayCount()

        XCTAssertEqual(HabitsView.todayCountText(marked: marked, total: total), "1 of 5")
    }

    // MARK: - Row tenure text (§5.06: "12 days")

    func test_tenureTextSingularAndPlural() {
        XCTAssertEqual(HabitsView.tenureText(days: 0), "0 days")
        XCTAssertEqual(HabitsView.tenureText(days: 1), "1 day")
        XCTAssertEqual(HabitsView.tenureText(days: 12), "12 days")
    }

    // MARK: - Settings row seam (Task 10, §9 gated)
    //
    // SettingsView.swift:960-964's "Manage habits" row is the ONE
    // HABITS-owned line in a TABS-owned file (hard border, see
    // .planning/specs/2026-08-31-worthy-habits-design.md §8). Task 10 makes
    // NO functional change to it — recon confirmed the row already routes
    // `NavigationLink(destination: HabitsView())` and the "Retake values
    // quiz" row already opens `showValuesQuiz`. This pin documents the
    // Phase 1 floor the seam relies on: `settingsNavRow(label:)` takes a
    // plain `String` with no value-suffix parameter, and
    // `HabitsService.isBound()` returns false unconditionally while
    // `isBindingSchemaLive` is false (HabitsService.swift:258,264-265) — so
    // the row cannot render "N chosen, in the terms" yet even in principle.
    // Phase 2 (Task 14+, gated on R-H1 + Task 12b's lockstep migration)
    // adds the value suffix per WORTHY_HABITS.md §9. Once
    // `isBindingSchemaLive` flips true, this pin's expectation must be
    // revisited alongside the row's Phase 2 implementation.
    func test_manageHabitsRowValueReflectsBinding() {
        // Phase 1: habitsBound is always false — row reads "Manage habits"
        // with no value suffix (unchanged from shipped). Phase 2 (Task 14+)
        // will add the "5 chosen, in the terms" value per
        // WORTHY_HABITS.md §9 — NOT built here, gated.
        XCTAssertFalse(
            service.isBound(),
            "Phase 1: isBound() must stay false until Task 12b's lockstep migration flips isBindingSchemaLive"
        )
    }

    // MARK: - Helpers

    private func makeHabits(count: Int) -> [SchemaV3.WorthyHabit] {
        let categories = ["health_movement", "life_admin", "learning_growth"]
        let habits = (0..<count).map { i in
            SchemaV3.WorthyHabit(name: "Habit \(i)", categoryRawValue: categories[i % categories.count])
        }
        habits.forEach { context.insert($0) }
        return habits
    }
}
