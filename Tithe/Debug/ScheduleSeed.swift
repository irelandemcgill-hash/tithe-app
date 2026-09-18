#if DEBUG
import Foundation
import FamilyControls
import SwiftData

/// Plan "scheduled blocks are sessions" (FD-119), Task 4: `-titheSeedScheduleBlockNow <minutesLeft>`
/// puts ONE enabled weekly block around this moment — started ten minutes ago, ending
/// `<minutesLeft>` from now — into the app's real store, so the shipping adoption chain
/// (`.onAppear` fetch → `ScheduleService.reRegisterAll` → `ingest` → `SessionService.startSession`)
/// can be watched doing its own work on a simulator.
///
/// What it deliberately does NOT do: start a session. It calls neither `startSession` nor `ingest`
/// nor any seed-only starter. The evidence this seed exists to produce is worthless if the seed is
/// what produced the session. It also never writes the block's `.consumedOn` mark and never clears
/// one: a fresh install has none, and a relaunch inside an already-adopted block must still find
/// the mark the real `ingest` wrote (that is the "not adopted twice" capture).
///
/// It writes the member's STANDING terms the way `SessionSeed.applyOnboarding` does — onboarding
/// complete, Future, $25 — because `startSession` refuses outright without onboarding
/// (`SessionService.swift`, the `loadIsOnboardingComplete` guard), and because the early-exit flow
/// reads the standing amount rather than anything a schedule carries. No money is moved, staged or
/// simulated: three preference writes, one SwiftData row.
///
/// The empty `FamilyActivitySelection`: `FamilyActivityPicker` yields no tokens on a simulator, so
/// `BlockedApps.requiresSomethingToShield` is `false` there
/// (`BlockedApps.defaultRequiresSomethingToShield`) and the engine's empty-selection refusal is
/// carved out for exactly this case. On a device it is not, and this seed cannot drive a real
/// adoption there — that walk needs a real picker selection.
///
/// `minutesLeft` below `ScheduleAdoption.minimumAdoptableMinutes` (15, ruling B-14) still seeds a
/// block — the window arithmetic below does not know about the adoption floor — but the real
/// `ingest` will not adopt it: the capture that results is a bare shield the block's own
/// `intervalDidEnd` lifts, not an adopted session. Not clamped here: a clamped `minutesLeft` would
/// silently show a different remainder than the one asked for.
///
/// DEBUG only; the whole file compiles out of Release.
enum ScheduleSeed {

    /// One stable id across launches, so the `.consumedOn` mark the real `ingest` writes still
    /// names the block the next launch seeds. A fresh UUID per launch would re-arm the block on
    /// every relaunch and quietly destroy the "not adopted twice" evidence.
    static let blockID = UUID(uuidString: "5CEDB10C-0000-4000-8000-000000000001")!

    /// Where the seeded block's two ends land. A value, so the arithmetic is testable without a
    /// store (`ScheduleSeedTests`).
    struct Window: Equatable {
        /// `Calendar.component(.weekday,…)` of `now` — `SchemaV4.FocusSchedule.dayOfWeek`'s vocabulary.
        let dayOfWeek: Int
        let start: Date
        let end: Date
    }

    /// How far back the block's start is placed. Ten minutes: far enough that the block is
    /// unambiguously IN PROGRESS rather than starting, close enough that the minutes the capture
    /// shows are the minutes the argument asked for.
    static let startedMinutesAgo = 10

    /// `now - 10m … now + minutesLeft`, or nil when that cannot be expressed as one day's block.
    ///
    /// `ScheduleInterval` is a same-day minute range (`startMinutes ..< endMinutes`,
    /// `ScheduleInterval.contains`), so a window that crosses midnight at either end is not
    /// representable and is REFUSED rather than clamped — a clamped window is still a block, and a
    /// block that is silently not the one asked for would be photographed as if it were.
    static func window(minutesLeft: Int, now: Date, calendar: Calendar) -> Window? {
        guard (1...1_440).contains(minutesLeft) else { return nil }
        let start = now.addingTimeInterval(TimeInterval(-startedMinutesAgo * 60))
        let end = now.addingTimeInterval(TimeInterval(minutesLeft * 60))
        let today = calendar.dateComponents([.year, .month, .day], from: now)
        guard calendar.dateComponents([.year, .month, .day], from: start) == today,
              calendar.dateComponents([.year, .month, .day], from: end) == today,
              let weekday = calendar.dateComponents([.weekday], from: now).weekday
        else { return nil }
        return Window(dayOfWeek: weekday, start: start, end: end)
    }

    /// The minutes named after the argument, or nil when the argument is absent or unreadable
    /// (the "no crash on a bad seed" discipline the other seeds keep).
    static func minutesLeft(arguments: [String]) -> Int? {
        guard let raw = arguments.value(after: "-titheSeedScheduleBlockNow"), let m = Int(raw) else { return nil }
        return m
    }

    /// Writes the standing terms and upserts the block. Called once, from `ModelContainerLoader`,
    /// the first moment a context exists and well before `TitheApp`'s `.onAppear` fetches the
    /// schedules it hands to `reRegisterAll` and `ingest`.
    static func apply(to context: ModelContext, arguments: [String],
                      now: Date = Date(), calendar: Calendar = .current) {
        guard let minutes = minutesLeft(arguments: arguments) else { return }
        guard let w = window(minutesLeft: minutes, now: now, calendar: calendar) else {
            TitheLog.schedule.error("-titheSeedScheduleBlockNow \(minutes): refused — the window would cross midnight or is out of range (1...1440). Nothing seeded.")
            return
        }

        // Standing terms. Without onboarding complete `startSession` refuses at its first guard,
        // and the capture would show idle Home for a reason that has nothing to do with adoption.
        let store = OnboardingStore()
        store.saveIsOnboardingComplete(true)
        store.saveSelectedMethod(.future)
        store.saveTitheAmount(25)

        let selection: Data
        do {
            selection = try JSONEncoder().encode(FamilyActivitySelection())
        } catch {
            TitheLog.schedule.error("-titheSeedScheduleBlockNow: the empty selection failed to encode; nothing seeded: \(error)")
            return
        }

        let id = blockID
        do {
            let existing = try context.fetch(FetchDescriptor<SchemaV4.FocusSchedule>(
                predicate: #Predicate { $0.id == id }))
            let row = existing.first ?? {
                let fresh = SchemaV4.FocusSchedule(id: id, dayOfWeek: w.dayOfWeek, startTime: w.start, endTime: w.end)
                context.insert(fresh)
                return fresh
            }()
            row.dayOfWeek = w.dayOfWeek
            row.startTime = w.start
            row.endTime = w.end
            row.appSelectionData = selection
            row.isEnabled = true
            try context.save()
            TitheLog.schedule.notice("-titheSeedScheduleBlockNow \(minutes): block \(id) seeded, weekday \(w.dayOfWeek), in progress, \(minutes)m left. No session started by the seed.")
        } catch {
            TitheLog.schedule.error("-titheSeedScheduleBlockNow: the seed's store write failed; nothing to adopt: \(error)")
        }
    }
}
#endif
