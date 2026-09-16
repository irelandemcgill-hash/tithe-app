import Foundation

// MARK: - RedesignHabitsContent / RedesignHabitsResolver / RedesignHabitsMapping
//
// Worthy Habits plan (2026-09-14), Task 0 (rulings H1-H8; R-1, R-2, R-3). Same shape as
// `RedesignClarityMapping` and `RedesignScheduleMapping`: `RedesignHabitsScreen` stays
// router-only visual, and this file is where its `HabitsFixture`/`Copy` shapes meet the
// member's own practice — the quiz answers, `CuratedHabit.library`, the pace and the
// per-row tenure. Nothing here imports or names a service: every function takes plain
// values, so the screen keeps naming no service and this file keeps holding no state.
//
// `RedesignHabitsContent.fixture` is built FROM the screen's own `HabitsFixture`/`Copy`
// field for field, so a screen handed no content draws exactly what it drew before.

// MARK: - Row / group content

/// One habit as a screen draws it — the habits view's row, the hold list's row and the
/// Clarity card's row are the same four facts.
///
/// R-1 (FD-57, copy P-16): `cue` is the habit's own one-line cue. EMPTY on every fixture
/// row, and an empty cue draws nothing at all — never a placeholder, never a blank line
/// (Do-NOT #8). Task 1 stores it in `habitDescription`.
struct RedesignHabitRowContent: Equatable, Identifiable {
    let id: String
    let label: String
    let cue: String
    /// "12 days" / "1 day" / "" — `RedesignHabitsMapping.tenure(daysActive:)`'s own output.
    /// Empty means the row draws NO tenure column at all.
    let tenure: String
    let marked: Bool

    init(id: String, label: String, cue: String = "", tenure: String = "", marked: Bool = false) {
        self.id = id
        self.label = label
        self.cue = cue
        self.tenure = tenure
        self.marked = marked
    }
}

struct RedesignPaceContent: Equatable {
    let name: String
    let sub: String
    let count: String
}

struct RedesignProposalContent: Equatable {
    let category: String
    let label: String
    /// Fix plan A Task 4b, Step 1(c) — the cue the member has already chosen for this
    /// proposal, drawn as the row's sub-line. `""` on every fixture row (the default below
    /// and `RedesignHabitsContent.fixture`'s own construction), so `habProposal` is unchanged.
    var cue: String = ""
}

struct RedesignLibraryGroupContent: Equatable {
    let name: String
    let rows: [String]
}

// MARK: - RedesignHabitsContent

struct RedesignHabitsContent: Equatable {
    var categories: [String]
    var selectedCategories: Set<Int>
    var weighs: [String]
    var selectedWeighs: Set<Int>
    var paces: [RedesignPaceContent]
    var selectedPace: Int
    var proposalHeadline: String
    var proposals: [RedesignProposalContent]
    /// R-2 / R-8 (FD-62, **P-18 founder-FINAL**): days practised across the whole practice,
    /// as a label — "" below one, "1 day practised", "N days practised". A DIFFERENT string
    /// from the per-row tenure, which stays "1 day" / "n days". ABSENT, never "0": while it
    /// is empty the habits view draws its count row exactly as it always has, and only a
    /// non-empty label promotes tenure to the hero with the count subordinate beneath it.
    ///
    /// ⚠️ CORRECTED 2026-09-15 (Task 1, ruling C-5): this comment described R-2's superseded
    /// shorthand ("1 day" / "n days") after `tenure(daysPractised:)` itself had already been
    /// corrected to P-18's strings in Task 0's fix round 1.
    var tenureLabel: String
    var habits: [RedesignHabitRowContent]
    var library: [RedesignLibraryGroupContent]
    var addedLibraryLabels: Set<String>
    var customText: String
    var customRemaining: String
    var customCategory: Int
    var customGated: Bool

    // ---------------------------------------------------------------------
    // Task 1 additions. Every one is ABSENT on the fixture (false / "" / nil), so none of
    // the twenty-two captures can move: a container that supplies live content is the only
    // thing that can turn any of them on.
    // ---------------------------------------------------------------------

    /// R-10 (FD-57, copy P-16) — whether the drawn "When?" affordances appear. The habits
    /// row's own cue gesture is a long press and costs no pixels, so it is always available;
    /// the proposal row's and `habCustom`'s are DRAWN controls and appear only here.
    var offersCue: Bool = false
    /// The cue screen's chosen option, an index into `RedesignHabitsScreen.Copy.cueOptions`.
    var cueSelected: Int? = nil
    /// The cue screen's "In my own words" field, capped by the container (C-2).
    var cueOwnWords: String = ""
    /// The cue already chosen for whatever the chooser was opened on, drawn as the value on
    /// `habCustom`'s cue row. Empty draws nothing (Do-NOT #8).
    var cueChosen: String = ""
    /// R-9 (FD-63, copy P-18) — today is a rest day: the count line is OMITTED (never "0 of
    /// N") and the rest-day line takes its place. The rows still toggle and the tenure tally
    /// is unaffected.
    var isRestDay: Bool = false
    /// Whether the habits view offers the rest-day control at all. False on the fixture, so
    /// `habView` / `habNone` / `habAll` / `habViewLight` / `habViewBound` are unchanged.
    var showsRestDayControl: Bool = false

    /// Exactly `HabitsFixture`'s (and `RedesignHabitsScreen.Copy`'s) own values, transcribed
    /// field for field. `HabitsFixture`/`Copy` stay untouched (pins read them); this is built
    /// FROM them, which is why a screen handed `nil` content is byte-identical to the screen
    /// before this task.
    static let fixture = RedesignHabitsContent(
        categories: HabitsFixture.categories,
        selectedCategories: HabitsFixture.selectedCategories,
        weighs: HabitsFixture.weighs,
        selectedWeighs: HabitsFixture.selectedWeighs,
        paces: HabitsFixture.paces.map { RedesignPaceContent(name: $0.name, sub: $0.sub, count: $0.count) },
        selectedPace: HabitsFixture.selectedPace,
        proposalHeadline: RedesignHabitsScreen.Copy.proposalHeadline,
        proposals: HabitsFixture.proposals.map { RedesignProposalContent(category: $0.category, label: $0.label) },
        tenureLabel: "",
        habits: HabitsFixture.habits.map {
            RedesignHabitRowContent(id: $0.id, label: $0.label, cue: "", tenure: $0.days,
                                    marked: HabitsFixture.markedHabits.contains($0.id))
        },
        library: HabitsFixture.library.map { RedesignLibraryGroupContent(name: $0.name, rows: $0.rows) },
        addedLibraryLabels: HabitsFixture.addedLibraryLabels,
        customText: "",
        customRemaining: RedesignHabitsScreen.Copy.customRemaining,
        customCategory: 0,
        customGated: true
    )

    /// The fixture a given node is drawn with — the two props that make a node a distinct
    /// picture (`marked`, `selection`) baked into the content instead of read off the enum
    /// at render time. Ruling H1: this is what a `nil` content resolves to, so every one of
    /// the twenty-two captures is unchanged by construction.
    static func fixture(for screen: RedesignHabitsScreen.Screen) -> RedesignHabitsContent {
        var content = fixture
        switch screen {
        case .quizValues(let selection):
            content.selectedCategories = selection == .none ? [] : HabitsFixture.selectedCategories
        case .habits(let marked), .hold(let marked):
            let done = RedesignHabitsScreen.doneSet(marked)
            content.habits = HabitsFixture.habits.map {
                RedesignHabitRowContent(id: $0.id, label: $0.label, cue: "", tenure: $0.days,
                                        marked: done.contains($0.id))
            }
        default:
            break
        }
        return content
    }
}

// MARK: - RedesignHabitsResolver

/// `WORTHY_HABITS.md §7`: unreadable (the store cannot be read) beats empty (nothing chosen
/// yet) beats the habits view — the two degraded states are DIFFERENT screens and "must
/// never collapse into one another", so the unreadable arm is checked first and the active
/// count can never reach it.
enum RedesignHabitsResolver {
    static func resolve(isUnreadable: Bool, activeCount: Int) -> RedesignHabitsScreen.Screen {
        if isUnreadable { return .unreadable }
        if activeCount == 0 { return .empty }
        return .habits(marked: .some)
    }

    /// R-9 (FD-63) — the day's count line, or NOTHING on a rest day.
    ///
    /// DIVERGENCE FROM R-9, recorded: the ruling asks `resolve` itself to gain `isRestDay`.
    /// A rest day cannot change which of the three screens resolves — an unreadable store is
    /// still unreadable and an empty practice is still empty on a rest day, and a member who
    /// rests still sees the habits view — so that parameter would be dead on arrival. The
    /// rest day's ACTUAL decision is this one, and it lives on the same type: the count line
    /// is omitted rather than zero-filled (Do-NOT #8), which is the whole of what a rest day
    /// changes about what is drawn.
    static func countLine(isRestDay: Bool, marked: Int, total: Int) -> String? {
        guard !isRestDay else { return nil }
        return RedesignHabitsMapping.countLabel(marked: marked, total: total)
    }
}

// MARK: - RedesignHabitsMapping

enum RedesignHabitsMapping {

    /// Ruling H3 / FD-54: ONE chip is enough to continue. The gate is emptiness, never a
    /// two-to-four range.
    static func valuesGated(selected: Set<Int>) -> Bool { selected.isEmpty }

    /// P-14 — the headline follows the pace's own count rather than stating five for
    /// everyone. `Copy.proposalHeadline` is the five-string and stays the default, so the
    /// `habProposal` capture is unchanged.
    static func proposalHeadline(count: Int) -> String {
        switch count {
        case 4: return "Four habits, proposed."
        case 6: return "Six habits, proposed."
        default: return RedesignHabitsScreen.Copy.proposalHeadline
        }
    }

    /// `cues` is the flow's `proposalCues`, keyed by the habit's own `curatedID` — the same
    /// key the map itself is keyed by, so a row that moves takes its cue with it and a row
    /// that is swapped out has none. Capped by `customCapped` on the way out: `setCue` stores
    /// at most sixty characters (`RedesignHabitsWrites.setCue`), and a row that DREW more than
    /// the write keeps would promise the member a cue they will not get back.
    static func proposals(_ habits: [CuratedHabit],
                          cues: [String: String] = [:]) -> [RedesignProposalContent] {
        habits.map {
            RedesignProposalContent(category: $0.category.displayName, label: $0.name,
                                    cue: customCapped(cues[$0.id] ?? ""))
        }
    }

    /// Ruling H4 — Swap cycles through the row's OWN category, in the library's order,
    /// skipping anything already proposed and wrapping at the end. A category whose every
    /// entry is already on screen has no alternate, and the row is returned unchanged
    /// rather than swapped for a habit from somewhere else.
    static func swapped(proposals: [CuratedHabit], at index: Int,
                        library: [CuratedHabit] = CuratedHabit.library) -> [CuratedHabit] {
        guard proposals.indices.contains(index) else { return proposals }
        let current = proposals[index]
        let proposedIDs = Set(proposals.map(\.id))
        let sameCategory = library.filter { $0.categoryRawValue == current.categoryRawValue }
        guard let position = sameCategory.firstIndex(where: { $0.id == current.id }) else { return proposals }
        let rotated = sameCategory[(position + 1)...] + sameCategory[..<position]
        guard let next = rotated.first(where: { !proposedIDs.contains($0.id) }) else { return proposals }
        var out = proposals
        out[index] = next
        return out
    }

    /// P-15, Do-NOT #8 — a habit with no days behind it shows NO tenure at all, never "0
    /// days"; one day is singular.
    static func tenure(daysActive: Int) -> String {
        guard daysActive >= 1 else { return "" }
        return daysActive == 1 ? "1 day" : "\(daysActive) days"
    }

    /// FD-62 / **P-18, founder-FINAL 2026-09-15** — the practice's own tenure, which is a
    /// DIFFERENT string from the per-row one above: P-18 sets the hero as
    /// "<N> days practised". Absent (empty) below one, so a member on day zero sees no hero
    /// at all rather than "0 days practised" (Do-NOT #8).
    ///
    /// ⚠️ CORRECTED in fix round 1: the first build returned the per-row string
    /// ("12 days"), following ruling R-2's shorthand. P-18 is founder-final copy and
    /// outranks the ruling (`.planning/FOUNDER-OPEN-DECISIONS.md`, the P-18 row).
    static func tenure(daysPractised: Int) -> String {
        guard daysPractised >= 1 else { return "" }
        return daysPractised == 1 ? "1 day practised" : "\(daysPractised) days practised"
    }

    static func countLabel(marked: Int, total: Int) -> String {
        "\(marked) of \(total)"
    }

    /// Fix round 1, Important 1. Which row, if any, a write actually ADDED — the id present
    /// after and absent before.
    ///
    /// `nil` is the load-bearing answer: a write that threw added nothing, and "nothing" must
    /// not degrade into "the newest row I can see". The first version of `addCustomHabit`
    /// attached the member's cue to `records.last` unconditionally, so a failed write handed
    /// that cue to whichever habit they already had. Pure and separate so the rule is tested on
    /// values rather than inferred from a container.
    static func newlyAdded(before: Set<UUID>, after: [UUID]) -> UUID? {
        after.first { !before.contains($0) }
    }

    /// **Final review 2026-09-15, Minor 1.** Which habit on file each proposal cue belongs to.
    ///
    /// A cue chosen on the proposal screen is addressed to the HABIT — its `curatedID` — and
    /// never to the row it was chosen on. `QuizViewModel.confirmedHabits` is
    /// `recommendedHabits` FILTERED (`QuizViewModel.swift:32-34`), so a habit leaving the
    /// proposal between the choice and the save shifts every row behind it, and a row index
    /// resolved after the save hands the member's cue to the habit that moved up into the slot.
    ///
    /// A cue whose habit is not on file is DROPPED rather than guessed at — the same rule
    /// `newlyAdded` above keeps: nothing is not the nearest thing to hand.
    ///
    /// - Parameters:
    ///   - cues: the member's cues, keyed by the habit's `curatedID`.
    ///   - onFile: every habit on file, as habit id → `curatedID`.
    /// - Returns: one write per matched cue, ordered by `curatedID` so a dictionary's own
    ///   order can never change what the container does.
    static func cueWrites(_ cues: [String: String],
                          onFile: [UUID: String]) -> [(habitID: UUID, cue: String)] {
        cues.sorted { $0.key < $1.key }.compactMap { curatedID, cue in
            guard let habitID = onFile.first(where: { $0.value == curatedID })?.key else { return nil }
            return (habitID: habitID, cue: cue)
        }
    }

    /// R-8 (FD-62 as amended) — the practice's tenure is the number of DISTINCT calendar days
    /// on which any active habit was marked, a read-only tally over every active habit's
    /// completions. It is not a streak: a gap does not reset it, and it cannot be broken.
    ///
    /// An unmark of today deletes only today's completions (`RedesignHabitsWrites
    /// .toggleTodayMark`), so a past day is never removed from this set and the tally never
    /// decrements for anything but today.
    static func daysPractised(completionDates: [Date], calendar: Calendar = .current) -> Int {
        Set(completionDates.map { calendar.startOfDay(for: $0) }).count
    }

    static func libraryGroups(_ library: [CuratedHabit] = CuratedHabit.library) -> [RedesignLibraryGroupContent] {
        HabitCategory.allCases.map { category in
            RedesignLibraryGroupContent(
                name: category.displayName,
                rows: library.filter { $0.category == category }.map(\.name)
            )
        }
    }

    static func addedLabels(activeCuratedIDs: Set<String>,
                            library: [CuratedHabit] = CuratedHabit.library) -> Set<String> {
        Set(library.filter { activeCuratedIDs.contains($0.id) }.map(\.name))
    }

    /// Ruling H8 — `:252`'s own `maxLength`, applied to the value rather than trusted to the
    /// keyboard.
    static func customCapped(_ text: String) -> String {
        String(text.prefix(RedesignHabitsScreen.Copy.customCharacterLimit))
    }

    /// **Task 2 fix round 1 (R-13's cue clause).** P-16's option at `index`, by symbol — the one
    /// way a non-screen file can name a cue without restating founder-final copy. Nil for an
    /// index P-16 does not have, and never the "In my own words" row, which is an affordance
    /// rather than an answer. Same boundary `customCapped` above already crosses.
    static func cueOption(_ index: Int) -> String? {
        let options = RedesignHabitsScreen.Copy.cueOptions
        guard options.indices.contains(index),
              index != RedesignHabitsScreen.Copy.cueOwnWordsIndex else { return nil }
        return options[index]
    }

    static func customRemaining(_ text: String) -> String {
        "\(RedesignHabitsScreen.Copy.customCharacterLimit - text.count) left"
    }

    static func customGated(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // =====================================================================
    // MARK: - FD-54 (c) — the proposal tops up from the UNCHOSEN values
    // =====================================================================

    /// Ecosystem pass 1 (S8): the chosen categories are ordered DETERMINISTICALLY before the
    /// engine sees them, so the same answers return the same proposal on every launch. A
    /// `Set<HabitCategory>` has no order of its own and `HabitRecommendationEngine.recommend`
    /// walks its input in order, so an unsorted set is a proposal that changes with the hash
    /// seed.
    static func orderedCategories(_ set: Set<HabitCategory>) -> [HabitCategory] {
        HabitCategory.allCases.filter { set.contains($0) }
    }

    /// Ecosystem S8 (i) — the engine, called with an ORDERED category list. The one place in
    /// the redesign that names `HabitRecommendationEngine`, so the container never does and
    /// the engine itself — the shipped quiz's, never edited by a redesign task — is called
    /// exactly as it ships.
    ///
    /// Why the container cannot simply keep `QuizViewModel.generateRecommendations()`'s
    /// answer: that method hands the engine `Array(selectedCategories)`, and `recommend`
    /// WALKS its input in order (its diversity guarantee appends `habits.first` per category
    /// in the given order, and its step-3 `sorted(by:)` is not a stable sort), so the same
    /// answers produce a DIFFERENT proposal from one launch to the next as the Set's hash
    /// seed changes. Ordering before the engine is the only place that can be fixed without
    /// editing the engine or the shipped view model.
    static func recommended(categories: [HabitCategory],
                            stress: [StressSource],
                            pace: PacePreference) -> [CuratedHabit] {
        HabitRecommendationEngine.recommend(categories: categories, stressSources: stress, pace: pace)
    }

    /// FD-54 (c) — a pace the chosen categories cannot fill is topped up from the categories
    /// the member did NOT choose, in the same stress-relevance order the engine itself uses,
    /// as a PURE step AFTER the engine. `HabitRecommendationEngine` is untouched (it is the
    /// shipped quiz's own engine and this is a redesign surface), which is why the relevance
    /// table below is reimplemented here rather than reached for.
    ///
    /// Over-length is impossible today — the engine's own `prefix(targetCount)` truncates —
    /// and is handled anyway rather than left as an unreachable branch.
    static func toppedUp(proposals: [CuratedHabit],
                         chosen: [HabitCategory],
                         stress: [StressSource],
                         pace: PacePreference,
                         library: [CuratedHabit] = CuratedHabit.library) -> [CuratedHabit] {
        let target = pace.habitCount
        if proposals.count > target { return Array(proposals.prefix(target)) }
        guard proposals.count < target else { return proposals }

        let chosenSet = Set(chosen)
        var proposedIDs = Set(proposals.map(\.id))
        let candidates = library.enumerated()
            .filter { !chosenSet.contains($0.element.category) && !proposedIDs.contains($0.element.id) }
            // Relevance first, then the library's OWN index — a total order, so ten calls
            // with equal inputs return an equal list. `sorted(by:)` is not a stable sort in
            // Swift, so the index tie-break is the determinism, not a nicety.
            .sorted { left, right in
                let leftScore = stressRelevance(category: left.element.category, stress: stress)
                let rightScore = stressRelevance(category: right.element.category, stress: stress)
                if leftScore != rightScore { return leftScore > rightScore }
                return left.offset < right.offset
            }
            .map(\.element)

        var out = proposals
        for candidate in candidates where out.count < target {
            guard proposedIDs.insert(candidate.id).inserted else { continue }
            out.append(candidate)
        }
        return out
    }

    /// `HabitRecommendationEngine.stressRelevance`'s table, transcribed. Pure and private:
    /// the engine is the shipped quiz's and is not edited by a redesign task, so the two
    /// copies are pinned equal rather than shared.
    private static func stressRelevance(category: HabitCategory, stress: [StressSource]) -> Int {
        var score = 0
        let sources = Set(stress)
        switch category {
        case .healthAndMovement:
            if sources.contains(.health) { score += 2 }
            if sources.contains(.sleep) { score += 1 }
        case .socialAndConnection:
            if sources.contains(.relationships) { score += 2 }
            if sources.contains(.purpose) { score += 1 }
        case .learningAndGrowth:
            if sources.contains(.work) { score += 1 }
            if sources.contains(.purpose) { score += 2 }
        case .lifeAdmin:
            if sources.contains(.time) { score += 2 }
            if sources.contains(.money) { score += 1 }
        case .creativeExpression:
            if sources.contains(.purpose) { score += 2 }
            if sources.contains(.work) { score += 1 }
        case .financialWellness:
            if sources.contains(.money) { score += 2 }
        case .spiritualAndReflective:
            if sources.contains(.purpose) { score += 2 }
            if sources.contains(.sleep) { score += 1 }
        }
        return score
    }
}
