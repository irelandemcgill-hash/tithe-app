#if DEBUG
import Foundation
import SwiftData

// MARK: - HabitsSeed
//
// Worthy Habits plan (2026-09-14), Task 2 (rulings R-13, R-14, R-17). `-titheSeedHabits <node>`
// seeds INPUTS — the member's own habits, their marks and the history behind their tenure —
// and then lets the live container render the node because the facts are real. `TabSeed`'s
// discipline exactly, one flag along: a display fake would prove the screen can draw, which
// Task 0 already proved; a seed proves the SEAM.
//
// R-13: every row is written through `RedesignHabitsWrites`, the same entry point the flow
// itself writes through, so a seeded launch exercises the rules that decide what lands on file
// (H5's toggle, H7's reactivate-never-duplicate) rather than a second, untested writer.
//
// THE ONE RAW WRITE, and why. A seeded tenure needs PAST days, and `RedesignHabitsWrites` has
// no entry point for one: `toggleTodayMark` writes today and only today (H5), which is the
// whole reason an unmark can never decrement a past day. The back-dated history is therefore
// inserted here as the shipped `SchemaV3.HabitCompletion` — the same row
// `toggleTodayMark` inserts — with its date moved, and nothing else in this file mints a model.
//
// R-17: habits are SwiftData only, so nothing here touches the keychain and nothing here
// touches the app group. It DOES clear `RedesignHabitsWrites.restDayKey` on every seeded
// launch, because a rest day set by a previous walk survives `simctl uninstall` the way every
// `UserDefaults.standard` value does and would otherwise suppress the count line in a capture
// of a node that has nothing to do with resting.
//
// BOUNDARY, constraint 6: no habit's own words are logged here (the `catch` sentence is a
// constant), and no member-facing string is minted — the labels are `HabitsFixture`'s own,
// which is what makes a seeded shot comparable with a fixture shot in the first place.
//
// BOUNDARY, money path: none of the nine money-path files is named; nothing here reads or
// writes an amount, a schedule, a session or the shield.
enum HabitsSeed {

    /// The WIREABLE nodes — the ones a live container can reach. The other eight of the
    /// twenty-two are fixture-route only this phase (`habViewLight`'s paper mode, the four
    /// bound nodes behind `isBindingSchemaLive`, and the three shield-hold nodes, which belong
    /// to the session engine rather than to this flow).
    ///
    /// `habViewShort` is NOT one of the twenty-two and has no reference PNG: it is `habView`'s
    /// own screen with a practice small enough that the column FITS its region, added
    /// 2026-09-15 (fix plan A Task 4b, fix round 1, R-4b-6) because the overflowing and the
    /// fitting column resolve their spacers by opposite rules and only the first of the two had
    /// ever been captured. Every other seeded node is untouched by it.
    static let nodes: [String] = [
        "clarHabits", "clarHabitsUnset",
        "habQuizValues", "habQuizUnanswered", "habQuizWeighs", "habQuizPace",
        "habProposal", "habView", "habNone", "habAll", "habAdd", "habCustom",
        "habEmpty", "habUnreadable", "habViewShort",
    ]

    /// Pure parser: the node named after `-titheSeedHabits`, or nil when absent or
    /// unrecognized — `TabSeed.node(arguments:)`'s own "no crash on a bad seed" discipline.
    static func node(arguments: [String]) -> String? {
        guard let name = arguments.value(after: "-titheSeedHabits"), nodes.contains(name) else { return nil }
        return name
    }

    /// The two Clarity nodes ARE the card, drawn in the tab; every other node is the pushed
    /// flow, so the tab opens the push for them and the capture needs no tap.
    static func opensFlow(node: String) -> Bool {
        node != "clarHabits" && node != "clarHabitsUnset"
    }

    /// `clarHabits` / `clarHabitsUnset` are the Clarity surface SCROLLED TO the habits block —
    /// the fixture route passes `focus: .habits` (`DebugScreenRouter.swift:702-705`). Without
    /// the same start the pair diff would measure a scroll position instead of the rows.
    static func clarityFocus(arguments: [String]) -> RedesignClarityScreen.Focus {
        guard let node = node(arguments: arguments), !opensFlow(node: node) else { return .none }
        return .habits
    }

    /// Ruling R-13: true for `habUnreadable` and nothing else. A store that cannot be read is
    /// the one habits fact a well-formed write cannot produce — the same narrow second seam
    /// `TabSeed.forcesPermissionMissing` takes for `schedPerm` — and it must never reach
    /// `habEmpty`, which is a DIFFERENT screen with different copy (Do-NOT #9).
    static func forcesUnreadable(arguments: [String]) -> Bool {
        node(arguments: arguments) == "habUnreadable"
    }

    /// Which step of the pushed flow the node's capture is. `clar*` never opens the flow at
    /// all (`opensFlow` above), so their value here is the root and is never spent.
    static func stepFor(node: String) -> RedesignHabitsFlow.Step {
        switch node {
        case "habQuizValues", "habQuizUnanswered": return .quizValues
        case "habQuizWeighs": return .quizWeighs
        case "habQuizPace": return .quizPace
        case "habProposal": return .proposal
        case "habAdd": return .library
        case "habCustom": return .custom
        default: return .habits
        }
    }

    // MARK: - The rows

    /// Applied once per process. Both the Clarity tab (which appears first, and is the whole
    /// of `clarHabits`) and the pushed flow call this; whichever gets there first writes, and
    /// the other is a no-op — so a node that is both a card and a push cannot seed twice.
    @MainActor private static var hasApplied = false

    /// Writes the real rows a node needs, through `RedesignHabitsWrites` (R-13).
    ///
    /// A no-op for every node that seeds nothing — `habEmpty` and `clarHabitsUnset` (the empty
    /// practice IS the node), `habUnreadable` (a forced input, not a row), and the four quiz
    /// nodes, whose state lives on the view model rather than on file (`seedQuiz` below).
    @MainActor
    static func apply(to context: ModelContext, node: String) {
        guard !hasApplied else { return }
        hasApplied = true
        // `clarHabits` / `clarHabitsUnset` are the CLARITY surface, and that surface resolves
        // `.empty` for a member with no sessions on file — the takeover, not the column the
        // card lives in. So the two card nodes seed the record first, through `TabSeed`'s own
        // `clarNormal` fixtures (the same sessions and audit result plan 7 captured that node
        // with), and the habits card below is then the only thing this plan changed.
        if !opensFlow(node: node) { TabSeed.apply(to: context, node: "clarNormal") }
        // R-17. Habits are SwiftData only; the rest day is the feature's one preference, and a
        // previous walk's rest day would silently suppress the count line in this capture.
        // (Comment moved here 2026-09-15, plan 8 Task 3, R-27 — Task 2's fix round moved the
        // clear below the `clarNormal` seed and left the comment orphaned above it.)
        UserDefaults.standard.removeObject(forKey: RedesignHabitsWrites.restDayKey)
        guard let marked = markedToday(for: node) else { return }
        do {
            for fixture in seededFixtures(for: node) {
                guard let curated = CuratedHabit.library.first(where: { $0.name == fixture.label }) else { continue }
                try RedesignHabitsWrites.addCurated(curated, in: context)
                guard let habit = try RedesignHabitsWrites.activeHabits(in: context)
                    .first(where: { $0.curatedID == curated.id }) else { continue }
                let isMarkedToday = marked.contains(fixture.id)
                if isMarkedToday {
                    try RedesignHabitsWrites.toggleTodayMark(habitID: habit.id, in: context)
                }
                // The fixture's own tenure ("12 days"), as a number of DISTINCT days —
                // `WorthyHabit.daysActive`'s own unit. Today is one of them when the row is
                // marked, so the history behind it is one day shorter.
                let days = fixtureDays(fixture)
                backdate(days: days - (isMarkedToday ? 1 : 0), on: habit, in: context)
                // R-13's cue clause (fix round 1): a seeded cue is written through `setCue`,
                // the same entry point the chooser writes through, so a capture of a habit
                // WITH a cue is a capture of the real field and not of a drawn placeholder.
                // One row on one node (§ `cuedFixtureID`), so `clarHabits`' card and the other
                // row-seeding nodes are unchanged.
                if fixture.id == cuedFixtureID(for: node), let cue = RedesignHabitsMapping.cueOption(0) {
                    try RedesignHabitsWrites.setCue(habitID: habit.id, cue: cue, in: context)
                }
            }
            try context.save()
        } catch {
            TitheLog.general.error("HabitsSeed: a seeded habit could not be written")
        }
    }

    /// R-4b-6. Which of the fixture's five rows a node writes. Everything but `habViewShort`
    /// writes all five, exactly as it always did; `habViewShort` writes the first two, which is
    /// what makes its column FIT the region instead of overflowing it.
    private static func seededFixtures(for node: String) -> [HabitsFixture.Habit] {
        node == "habViewShort" ? Array(HabitsFixture.habits.prefix(2)) : HabitsFixture.habits
    }

    /// The fixture ids marked TODAY, or nil when the node writes no rows at all.
    ///
    ///   · `habView` / `clarHabits` / `habAdd` / `habCustom` — the component's own initial
    ///     `done` map, `{walk, write}` (`HabitsFixture.markedHabits`).
    ///   · `habNone` — the five rows with nothing marked today; the history behind them stays,
    ///     which is what makes "0 of 5" a day's count rather than an empty practice.
    ///   · `habAll` — every row marked.
    private static func markedToday(for node: String) -> Set<String>? {
        switch node {
        case "habView", "clarHabits", "habAdd", "habCustom", "habViewShort":
            return HabitsFixture.markedHabits
        case "habNone": return []
        case "habAll": return Set(HabitsFixture.habits.map(\.id))
        default: return nil
        }
    }

    /// R-13's cue clause. The fixture row that carries a seeded cue, on `habView` and nowhere
    /// else: the cue is a DRAWN sub-line, so putting one on `clarHabits` would move the Clarity
    /// card away from the reference it is measured against, and putting one on `habNone` /
    /// `habAll` would change what those two nodes are about (the day's count) for no gain. One
    /// node, one row, one real `setCue` write.
    static func cuedFixtureID(for node: String) -> String? {
        node == "habView" ? HabitsFixture.habits.first?.id : nil
    }

    /// "12 days" → 12. Read off the fixture rather than transcribed, so a fixture edit moves
    /// the seed with it instead of leaving the two disagreeing by a number nobody re-checks.
    private static func fixtureDays(_ habit: HabitsFixture.Habit) -> Int {
        Int(habit.days.prefix(while: \.isNumber)) ?? 0
    }

    /// The history behind a tenure: one completion per day, at noon, on each of the `days`
    /// days before today. Noon rather than midnight so a device timezone change cannot slide a
    /// completion into the neighbouring day and shorten the tenure by one.
    @MainActor
    private static func backdate(days: Int, on habit: SchemaV3.WorthyHabit, in context: ModelContext) {
        guard days > 0 else { return }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        for offset in stride(from: 1, through: days, by: 1) {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today),
                  let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) else { continue }
            let completion = SchemaV3.HabitCompletion()   // the shipped row, RedesignHabitsWrites.swift:59
            completion.completedAt = noon
            completion.habit = habit
            context.insert(completion)
        }
    }

    // MARK: - The quiz

    /// The three quiz answers the nodes are drawn with, on the SHIPPED view model — the same
    /// model the flow reads, so the seeded quiz screens render through the live path.
    ///
    /// `habProposal` is the one node whose picture the engine cannot reproduce: the engine's
    /// real answer for categories 0 and 4 is not the markup's five rows, so the list is
    /// OVERRIDDEN by name with the fixture's own five after `generateRecommendations()` has
    /// run (which is what clears `deselectedHabitIDs`). The pair diff for that node is
    /// therefore about LAYOUT, not about which habits the engine chose — stated in the report,
    /// and the `-live` capture (R-16) shows the engine's own answer instead.
    @MainActor
    static func seedQuiz(viewModel: QuizViewModel, node: String) {
        switch node {
        case "habQuizValues", "habQuizWeighs", "habQuizPace", "habProposal":
            viewModel.selectedCategories = Set(HabitsFixture.selectedCategories.compactMap { index in
                HabitCategory.allCases.indices.contains(index) ? HabitCategory.allCases[index] : nil
            })
            viewModel.selectedStressSources = Set(HabitsFixture.selectedWeighs.compactMap { index in
                StressSource.allCases.indices.contains(index) ? StressSource.allCases[index] : nil
            })
            if PacePreference.allCases.indices.contains(HabitsFixture.selectedPace) {
                viewModel.pacePreference = PacePreference.allCases[HabitsFixture.selectedPace]
            }
        case "habQuizUnanswered":
            // `Tithe Prototype.dc.html:806` — the same screen with `selection: 'none'`. The
            // seed leaves the selection EMPTY rather than clearing a selection it just made.
            viewModel.selectedCategories = []
            viewModel.selectedStressSources = []
        default:
            return
        }
        guard node == "habProposal" else { return }
        viewModel.generateRecommendations()
        viewModel.recommendedHabits = HabitsFixture.proposals.compactMap { proposal in
            CuratedHabit.library.first { $0.name == proposal.label }
        }
    }
}
#endif
