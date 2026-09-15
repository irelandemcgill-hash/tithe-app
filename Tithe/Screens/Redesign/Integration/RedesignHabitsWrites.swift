import Foundation
import SwiftData

// MARK: - RedesignHabitsWrites
//
// Worthy Habits plan (2026-09-14), Task 1 (rulings H5, H7, H8, H9; R-9, R-10, R-12). The ONE
// place this plan writes a habit. `RedesignHabitsFlow` is a view and owns no persistence rule;
// every rule that decides what lands on file lives here, where it can be tested on a real
// in-memory container instead of driven through a screen.
//
// WHAT IT TOUCHES (and nothing else — pinned in `RedesignHabitsFlowPinTests`):
//   · `SchemaV3.WorthyHabit` and `SchemaV3.HabitCompletion`, through the context it is handed.
//   · `UserDefaults` for the rest day (R-9), which is a preference about a day and not a record.
//
// BOUNDARY, constraint 6: a habit's own words never leave the device. Nothing here logs a name,
// a label or the custom text — every `catch` logs a CONSTANT sentence — and neither `Firestore`
// nor any analytics symbol is named in this file. `HabitsService`'s Firestore sync stays the
// only network path in the feature, and it never writes a custom name (`HabitsService.swift`
// :127-138).
//
// BOUNDARY, money path: nothing here is named by the nine money-path files and nothing here
// reads or writes an amount, a schedule, a session or a shield.
@MainActor
enum RedesignHabitsWrites {

    // MARK: - The read (R-12)

    /// The member's own practice, oldest first. `createdAt` ascending rather than
    /// `HabitsService.activeHabits()`'s category order: the habits view draws the list a member
    /// built up over time, and re-sorting it by category would reshuffle the rows every time a
    /// habit is added.
    ///
    /// THROWS rather than returning `[]` on failure (H9 / Do-NOT #9): a store that cannot be
    /// read is the unreadable screen, and an empty practice is the empty screen. They are
    /// different screens with different copy and a `try?` here would collapse them.
    static func activeHabits(in context: ModelContext) throws -> [SchemaV3.WorthyHabit] {
        try context.fetch(
            FetchDescriptor<SchemaV3.WorthyHabit>(
                predicate: #Predicate { $0.isActive },
                sortBy: [SortDescriptor(\.createdAt)]
            )
        )
    }

    // MARK: - H5 · the mark

    /// Ruling H5 — a marked row toggles OFF. The shipped card only ever marks
    /// (`DashboardHabitCard.swift:87-89` inserts a completion), which leaves a mis-tap with no
    /// way back; the redesign's row is a toggle.
    ///
    /// Today's completions are deleted and NOTHING older is (R-8): the tenure tally is days
    /// practised across the practice, and an unmark of today must never decrement a past day.
    static func toggleTodayMark(habitID: UUID, in context: ModelContext) throws {
        let all = try context.fetch(FetchDescriptor<SchemaV3.WorthyHabit>(predicate: #Predicate { $0.id == habitID }))
        guard let habit = all.first else { return }
        let calendar = Calendar.current
        let today = habit.completions.filter { calendar.isDateInToday($0.completedAt) }
        if today.isEmpty {
            let completion = SchemaV3.HabitCompletion()   // the shipped write, DashboardHabitCard.swift:87-89
            completion.habit = habit
            context.insert(completion)
        } else {
            today.forEach(context.delete)
        }
        try save(context)
    }

    // MARK: - H7 · the library

    /// Ruling H7 — a curated habit that is already on file is REACTIVATED, never inserted a
    /// second time. `QuizViewModel.saveResults` already deactivates rather than deletes
    /// (`QuizViewModel.swift:57-67`), so the library's "Add" on a habit a member removed last
    /// month must find that row rather than mint a duplicate beside it.
    ///
    /// R-10: `habitDescription` is the member's cue and is NEVER rewritten on the reactivation
    /// arm. Only the fresh insert carries the library's own (nil) description, through
    /// `SchemaV3.WorthyHabit(from:)` (`SchemaV3.swift:63-71`).
    static func addCurated(_ curated: CuratedHabit, in context: ModelContext) throws {
        let curatedID = curated.id
        let existing = try context.fetch(
            FetchDescriptor<SchemaV3.WorthyHabit>(predicate: #Predicate { $0.curatedID == curatedID })
        )
        if let habit = existing.first {
            habit.isActive = true
        } else {
            context.insert(SchemaV3.WorthyHabit(from: curated))
        }
        try save(context)
    }

    /// **FD-79 (fix round 1, Important 2)** — put back every curated habit that was active
    /// before a retake and is not active now.
    ///
    /// The shipped `QuizViewModel.saveResults` deactivates every curated habit that is not in
    /// the new proposal (`QuizViewModel.swift:57-60`). That is the shipped quiz's own rule and
    /// a redesign task does not edit it — but under the flag it means a member who added three
    /// habits from the library and then retook the values quiz lost all three, silently, with
    /// no screen saying so. FD-79 settles it: **a retake never deactivates.** Removal stays the
    /// library's own Added control, which is the one place a member asks for it.
    ///
    /// Only ids that were active when the caller took its snapshot are restored, so a habit the
    /// member had already removed stays removed. The whole-table fetch is deliberate: the set
    /// is at most the library's 22 and `#Predicate` over an optional-String membership test is
    /// the kind of clever that fails at runtime rather than at compile time.
    static func reactivate(curatedIDs: Set<String>, in context: ModelContext) throws {
        guard !curatedIDs.isEmpty else { return }
        let all = try context.fetch(FetchDescriptor<SchemaV3.WorthyHabit>())
        var changed = false
        for habit in all {
            guard let id = habit.curatedID, curatedIDs.contains(id), !habit.isActive else { continue }
            habit.isActive = true
            changed = true
        }
        guard changed else { return }
        try save(context)
    }

    /// Removing a habit deactivates it — the completions behind it are history and a member's
    /// record of what they did is never deleted to tidy a list.
    static func deactivate(curatedID: String, in context: ModelContext) throws {
        let id = curatedID
        let existing = try context.fetch(
            FetchDescriptor<SchemaV3.WorthyHabit>(predicate: #Predicate { $0.curatedID == id })
        )
        for habit in existing { habit.isActive = false }
        try save(context)
    }

    // MARK: - H8 · the member's own words

    /// Ruling H8 — trimmed, capped at the field's own maximum and filed under the chosen
    /// category. An empty (or all-whitespace) name is refused silently rather than written as a
    /// blank row: the CTA that calls this is already inert on an empty field
    /// (`RedesignHabitsMapping.customGated`), so reaching here with nothing is a bug upstream
    /// and the right answer is to write nothing, not to scold.
    static func addCustom(name: String, category: HabitCategory, in context: ModelContext) throws {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        context.insert(
            SchemaV3.WorthyHabit(name: RedesignHabitsMapping.customCapped(trimmed),
                                 categoryRawValue: category.rawValue,
                                 isCustom: true)
        )
        try save(context)
    }

    // MARK: - R-10 · the cue (FD-57, copy P-16)

    /// The cue is a property of the habit, stored in `SchemaV3.WorthyHabit.habitDescription` —
    /// the field the library leaves free (every `CuratedHabit` carries `description: nil`,
    /// pinned in `RedesignHabitsWritesTests`). No schema change, which is why FD-57 could land
    /// inside this plan at all.
    ///
    /// A blank cue CLEARS the field rather than storing whitespace: an empty cue draws nothing
    /// (Do-NOT #8), and `nil` and `"  "` must not be two ways of saying the same thing.
    static func setCue(habitID: UUID, cue: String, in context: ModelContext) throws {
        let all = try context.fetch(FetchDescriptor<SchemaV3.WorthyHabit>(predicate: #Predicate { $0.id == habitID }))
        guard let habit = all.first else { return }
        let trimmed = cue.trimmingCharacters(in: .whitespacesAndNewlines)
        habit.habitDescription = trimmed.isEmpty ? nil : RedesignHabitsMapping.customCapped(trimmed)
        try save(context)
    }

    // MARK: - R-9 · the rest day (FD-63, copy P-18)

    /// Chosen IN ADVANCE for a day, never a repair after a miss — so what is stored is the DAY
    /// it was set for, not a bare flag. A flag would suppress the count for ever; a date makes
    /// yesterday's rest day expire on its own at midnight, with nothing to clear and no timer.
    static let restDayKey = "tithe.habits.restDay"

    static func isRestDay(defaults: UserDefaults = .standard, now: Date = Date()) -> Bool {
        guard let stored = defaults.object(forKey: restDayKey) as? Date else { return false }
        return Calendar.current.isDate(stored, inSameDayAs: now)
    }

    static func setRestDay(_ on: Bool, defaults: UserDefaults = .standard, now: Date = Date()) {
        if on {
            defaults.set(Calendar.current.startOfDay(for: now), forKey: restDayKey)
        } else {
            defaults.removeObject(forKey: restDayKey)
        }
    }

    // MARK: - The save

    /// One place, so a partial write can never survive a failure: the context is rolled back to
    /// its last saved state and the error is rethrown for the container to resolve as unreadable.
    /// The message is a CONSTANT — constraint 6 forbids a habit's own words reaching the log,
    /// and `error.localizedDescription` on a SwiftData failure can carry the row it choked on.
    private static func save(_ context: ModelContext) throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            TitheLog.general.error("RedesignHabitsWrites: a habit write failed and was rolled back")
            throw error
        }
    }
}
