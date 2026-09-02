import XCTest
import SwiftData
@testable import Tithe

// MARK: - DashboardHabitCardTests
//
// Pins for Task 9 (clarHabits + clarHabitsUnset, worthy-habits plan
// 2026-08-31). `DashboardHabitCard`'s SwiftUI `body` is not directly
// unit-testable (same limitation every other Habits screen has — Task 5/6's
// own tests exercise `HabitsView`'s pure static helpers and the real
// `HabitsService`, never `body` itself), so this file locks:
//
// 1. The six `CopyBank.ClarHabits` node strings (§5.01, verbatim).
// 2. `DashboardHabitCard.headerCountText` — the exact conditional that
//    decides whether the header shows a count at all. Mutant (plan Step 4):
//    dropping the `isUnset` guard renders "0 of 5 today"/"3 of 5 today"
//    instead of nothing for a brand-new member — caught below by asserting
//    `nil` even when non-zero `marked`/`total` are supplied to the unset
//    branch (a test that only checked the true zero-state would not catch
//    this mutant, since 0/0 "happens" to read as empty either way).
// 3. `DashboardHabitCard.isUnset` — the `clarHabitsUnset` gate
//    (`activeHabitsCount == 0 && !hasCompletedQuiz`), all four quadrants.
// 4. The quiz-existence half of that gate against a REAL `SwiftData` fetch
//    (not just the abstracted `Bool`) — `SchemaV3.HabitQuizResponse` is
//    genuinely absent, then genuinely present, same in-memory container
//    convention `HabitsServiceTests`/`HabitsViewTests` already use.

@MainActor
final class DashboardHabitCardTests: XCTestCase {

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

    // MARK: - Locked copy (§5.01, verbatim)

    func test_clarHabitsCopyLocked() {
        XCTAssertEqual(CopyBank.ClarHabits.title, "Worthy Habits")
        XCTAssertEqual(CopyBank.ClarHabits.countFormat, "%d of %d today")
        XCTAssertEqual(CopyBank.ClarHabits.footnote, "Marked on your word. Never verified.")
        XCTAssertEqual(CopyBank.ClarHabits.allHabitsLink, "All habits")
        XCTAssertEqual(CopyBank.ClarHabits.unsetBody, "Three questions, and Tithe proposes a few. You keep what fits.")
        XCTAssertEqual(CopyBank.ClarHabits.unsetLink, "Take the values quiz")
    }

    // MARK: - Header count conditional (§5.01: "no count at all... not '0'")

    /// Named mutant (plan Step 4): the unset header must render NO count,
    /// not "0 of 5" — verified even when non-zero `marked`/`total` values
    /// are handed to the unset branch, so a dropped `isUnset` guard cannot
    /// hide behind a coincidental "0 of 0" match.
    func test_unsetVariantHidesFootnoteAndCount() {
        XCTAssertNil(DashboardHabitCard.headerCountText(isUnset: true, marked: 0, total: 5))
        XCTAssertNil(DashboardHabitCard.headerCountText(isUnset: true, marked: 3, total: 5))
        XCTAssertNil(DashboardHabitCard.headerCountText(isUnset: true, marked: 0, total: 0))
    }

    func test_populatedVariantAlwaysFormatsCount() {
        XCTAssertEqual(DashboardHabitCard.headerCountText(isUnset: false, marked: 2, total: 5), "2 of 5 today")
        XCTAssertEqual(DashboardHabitCard.headerCountText(isUnset: false, marked: 0, total: 5), "0 of 5 today")
        XCTAssertEqual(DashboardHabitCard.headerCountText(isUnset: false, marked: 5, total: 5), "5 of 5 today")
    }

    // MARK: - clarHabitsUnset gate

    func test_isUnsetGateAllFourQuadrants() {
        XCTAssertTrue(DashboardHabitCard.isUnset(activeHabitsCount: 0, hasCompletedQuiz: false))
        XCTAssertFalse(DashboardHabitCard.isUnset(activeHabitsCount: 0, hasCompletedQuiz: true))
        XCTAssertFalse(DashboardHabitCard.isUnset(activeHabitsCount: 3, hasCompletedQuiz: false))
        XCTAssertFalse(DashboardHabitCard.isUnset(activeHabitsCount: 3, hasCompletedQuiz: true))
    }

    // MARK: - Unreadable boundary (tracing Task 6's `HabitsView.displayState`)

    /// Named mutant: dropping the `isUnreadable` check first (falling
    /// through to `isUnset` instead) renders `.unset` for an unreadable
    /// register whenever the quiz was never taken — a member with real,
    /// unreadable habits would be told they never engaged. Verified by hand
    /// (guard temporarily removed, this test failed, reverted, GREEN again)
    /// during Task 9 implementation.
    func test_unreadableOutranksUnset() {
        XCTAssertEqual(
            DashboardHabitCard.renderState(isUnreadable: true, activeHabitsCount: 0, hasCompletedQuiz: false),
            .hidden
        )
        XCTAssertEqual(
            DashboardHabitCard.renderState(isUnreadable: true, activeHabitsCount: 5, hasCompletedQuiz: true),
            .hidden
        )
    }

    func test_renderStateAllBranches() {
        // Unset: nothing chosen, quiz never taken.
        XCTAssertEqual(
            DashboardHabitCard.renderState(isUnreadable: false, activeHabitsCount: 0, hasCompletedQuiz: false),
            .unset
        )
        // Populated: real habits exist.
        XCTAssertEqual(
            DashboardHabitCard.renderState(isUnreadable: false, activeHabitsCount: 3, hasCompletedQuiz: false),
            .populated
        )
        // Hidden: register genuinely empty but quiz was already taken —
        // neither documented node variant applies (§5.01 defines only
        // populated/unset); the card disappears rather than fabricate a
        // third variant (README.md: "Empty modules disappear").
        XCTAssertEqual(
            DashboardHabitCard.renderState(isUnreadable: false, activeHabitsCount: 0, hasCompletedQuiz: true),
            .hidden
        )
    }

    /// The quiz-existence half of the gate against a real `SwiftData` fetch,
    /// not just the abstracted `Bool` — `!HabitQuizResponse exists` is what
    /// the plan's Step 3 literally names.
    func test_hasCompletedQuizReflectsRealFetch() throws {
        var responses = try context.fetch(FetchDescriptor<SchemaV3.HabitQuizResponse>())
        XCTAssertTrue(responses.isEmpty)
        XCTAssertTrue(DashboardHabitCard.isUnset(activeHabitsCount: 0, hasCompletedQuiz: !responses.isEmpty))

        context.insert(SchemaV3.HabitQuizResponse())
        try context.save()

        responses = try context.fetch(FetchDescriptor<SchemaV3.HabitQuizResponse>())
        XCTAssertFalse(responses.isEmpty)
        XCTAssertFalse(DashboardHabitCard.isUnset(activeHabitsCount: 0, hasCompletedQuiz: !responses.isEmpty))
    }

    // MARK: - Populated data path (real HabitsService, attestation-only)

    /// The count fed to `headerCountText`/`isUnset` in `body` comes from
    /// `habitsService.activeHabits()`/`isCompletedToday(_:)` — the same
    /// attestation-only reads `HabitsView` uses, zero measurement.
    func test_markedCountDerivesFromRealAttestations() throws {
        let habit = SchemaV3.WorthyHabit(name: "Walk", categoryRawValue: "health_movement")
        context.insert(habit)
        try context.save()

        XCTAssertFalse(DashboardHabitCard.isUnset(activeHabitsCount: service.activeHabits().count, hasCompletedQuiz: false))
        XCTAssertEqual(DashboardHabitCard.headerCountText(isUnset: false, marked: 0, total: service.activeHabits().count), "0 of 1 today")

        service.toggleCompletionToday(habit.id)

        let marked = service.activeHabits().filter { service.isCompletedToday($0.id) }.count
        XCTAssertEqual(DashboardHabitCard.headerCountText(isUnset: false, marked: marked, total: service.activeHabits().count), "1 of 1 today")
    }
}
