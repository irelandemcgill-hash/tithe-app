import XCTest
@testable import Tithe

// MARK: - RedesignHabitsMappingTests
//
// Worthy Habits plan (2026-09-14), Task 0. Pins `RedesignHabitsContent.fixture` against the
// screen's own `HabitsFixture`/`Copy` field for field, the resolver's precedence, and every
// mapping function row by row. `WorthyHabitsPinTests` keeps asserting the screen's own
// `HabitsFixture`/`Copy` statics directly; this file is the new mapping layer they feed.
final class RedesignHabitsMappingTests: XCTestCase {

    // MARK: - 1 · The fixture equals the screen's own HabitsFixture/Copy, field for field

    func testFixtureContentMatchesTheScreensFixtureFieldForField() {
        let c = RedesignHabitsContent.fixture
        XCTAssertEqual(c.categories, HabitsFixture.categories)
        XCTAssertEqual(c.selectedCategories, HabitsFixture.selectedCategories)
        XCTAssertEqual(c.weighs, HabitsFixture.weighs)
        XCTAssertEqual(c.selectedWeighs, HabitsFixture.selectedWeighs)
        XCTAssertEqual(c.paces.map(\.name), HabitsFixture.paces.map(\.name))
        XCTAssertEqual(c.paces.map(\.sub), HabitsFixture.paces.map(\.sub))
        XCTAssertEqual(c.paces.map(\.count), HabitsFixture.paces.map(\.count))
        XCTAssertEqual(c.selectedPace, HabitsFixture.selectedPace)
        XCTAssertEqual(c.proposalHeadline, RedesignHabitsScreen.Copy.proposalHeadline)
        XCTAssertEqual(c.proposals.map(\.label), HabitsFixture.proposals.map(\.label))
        XCTAssertEqual(c.proposals.map(\.category), HabitsFixture.proposals.map(\.category))
        XCTAssertEqual(c.habits.map(\.id), HabitsFixture.habits.map(\.id))
        XCTAssertEqual(c.habits.map(\.label), HabitsFixture.habits.map(\.label))
        XCTAssertEqual(c.habits.map(\.tenure), HabitsFixture.habits.map(\.days))
        XCTAssertEqual(Set(c.habits.filter(\.marked).map(\.id)), HabitsFixture.markedHabits)
        XCTAssertEqual(c.library.map(\.name), HabitsFixture.library.map(\.name))
        XCTAssertEqual(c.library.map(\.rows), HabitsFixture.library.map(\.rows))
        XCTAssertEqual(c.addedLibraryLabels, HabitsFixture.addedLibraryLabels)
        XCTAssertEqual(c.customText, "")
        XCTAssertEqual(c.customRemaining, RedesignHabitsScreen.Copy.customRemaining)
        XCTAssertEqual(c.customCategory, 0)
        XCTAssertTrue(c.customGated)
    }

    /// R-1 (FD-57) and R-2 (FD-62) both land as ABSENCE on every fixture: an empty cue draws
    /// no sub-line and an empty tenure label draws no hero, which is why all twenty-two
    /// captures are unchanged by this task.
    ///
    /// Mutant (f): giving `cue` or `tenureLabel` a non-empty fixture default fails here and
    /// moves the captures.
    func testTheCueAndTheTenureHeroAreAbsentOnEveryFixtureRow() {
        XCTAssertEqual(RedesignHabitsContent.fixture.tenureLabel, "")
        XCTAssertTrue(RedesignHabitsContent.fixture.habits.allSatisfy { $0.cue.isEmpty })
        for screen in Self.everyFixtureScreen {
            let content = RedesignHabitsContent.fixture(for: screen)
            XCTAssertEqual(content.tenureLabel, "", "\(screen) invents a tenure hero")
            XCTAssertTrue(content.habits.allSatisfy { $0.cue.isEmpty }, "\(screen) invents a cue")
        }
    }

    /// Mutant (a): `fixture(for: .habits(marked: .none))` returning the `.some` rows fails this.
    func testFixtureForAScreenBakesTheDoneSetAndTheSelectionIn() {
        XCTAssertTrue(RedesignHabitsContent.fixture(for: .habits(marked: .none)).habits.allSatisfy { !$0.marked })
        XCTAssertTrue(RedesignHabitsContent.fixture(for: .habits(marked: .all)).habits.allSatisfy(\.marked))
        XCTAssertEqual(Set(RedesignHabitsContent.fixture(for: .habits(marked: .some)).habits.filter(\.marked).map(\.id)),
                       HabitsFixture.markedHabits)
        XCTAssertTrue(RedesignHabitsContent.fixture(for: .hold(marked: .none)).habits.allSatisfy { !$0.marked })
        XCTAssertTrue(RedesignHabitsContent.fixture(for: .hold(marked: .all)).habits.allSatisfy(\.marked))
        XCTAssertEqual(RedesignHabitsContent.fixture(for: .quizValues(selection: .none)).selectedCategories, [])
        XCTAssertEqual(RedesignHabitsContent.fixture(for: .quizValues(selection: .some)).selectedCategories, [0, 4])
        // Every other node is the fixture untouched — `habAdd` keeps the habits column it
        // mounts the sheet over, which is what `:449` does.
        XCTAssertEqual(RedesignHabitsContent.fixture(for: .addLibrary), RedesignHabitsContent.fixture)
        XCTAssertEqual(RedesignHabitsContent.fixture(for: .custom), RedesignHabitsContent.fixture)
    }

    // MARK: - 2 · The resolver

    func testTheResolverNeverCollapsesUnreadableIntoEmpty() {
        XCTAssertEqual(RedesignHabitsResolver.resolve(isUnreadable: true, activeCount: 0), .unreadable)
        XCTAssertEqual(RedesignHabitsResolver.resolve(isUnreadable: true, activeCount: 3), .unreadable)
        XCTAssertEqual(RedesignHabitsResolver.resolve(isUnreadable: false, activeCount: 0), .empty)
        XCTAssertEqual(RedesignHabitsResolver.resolve(isUnreadable: false, activeCount: 1), .habits(marked: .some))
    }

    // MARK: - 3 · The mapping functions

    /// Ruling H3 / FD-54: one chip is enough. Mutant (b): `selected.count < 2` fails the second line.
    func testTheValuesGateIsAtLeastOneNotTwoToFour() {
        XCTAssertTrue(RedesignHabitsMapping.valuesGated(selected: []))
        XCTAssertFalse(RedesignHabitsMapping.valuesGated(selected: [3]))
        XCTAssertFalse(RedesignHabitsMapping.valuesGated(selected: [0, 1, 2, 3, 4]))
    }

    func testTheEnumsAreInTheFixturesOrderSoIndexMappingIsSafe() {
        XCTAssertEqual(HabitCategory.allCases.map(\.displayName), HabitsFixture.categories)
        XCTAssertEqual(StressSource.allCases.map(\.rawValue),
                       ["work", "relationships", "health", "money", "time", "sleep", "purpose"])
        XCTAssertEqual(PacePreference.allCases.map(\.subtitle), HabitsFixture.paces.map(\.sub))
        XCTAssertEqual(PacePreference.allCases.map { "\($0.habitCount) habits" }, HabitsFixture.paces.map(\.count))
    }

    func testTheProposalHeadlineFollowsThePace() {   // P-14
        XCTAssertEqual(RedesignHabitsMapping.proposalHeadline(count: 4), "Four habits, proposed.")
        XCTAssertEqual(RedesignHabitsMapping.proposalHeadline(count: 5), RedesignHabitsScreen.Copy.proposalHeadline)
        XCTAssertEqual(RedesignHabitsMapping.proposalHeadline(count: 6), "Six habits, proposed.")
    }

    func testProposalsCarryTheCategorysDisplayNameAndTheHabitsOwnName() {
        let rows = RedesignHabitsMapping.proposals([CuratedHabit.library[0], CuratedHabit.library[16]])
        XCTAssertEqual(rows.map(\.category), ["Health & Movement", "Finances"])
        XCTAssertEqual(rows.map(\.label), ["Take a 10-minute walk", "Review one recurring expense"])
    }

    /// Ruling H4. Mutant (c): returning the same list fails the first assertion.
    func testSwapCyclesThroughTheCategorysUnproposedLibraryEntriesInOrder() {
        let health = CuratedHabit.libraryByCategory[.healthAndMovement]!   // 4 entries
        var proposals = [health[0]]
        proposals = RedesignHabitsMapping.swapped(proposals: proposals, at: 0)
        XCTAssertEqual(proposals[0].id, health[1].id)
        proposals = RedesignHabitsMapping.swapped(proposals: proposals, at: 0)
        XCTAssertEqual(proposals[0].id, health[2].id)
        proposals = RedesignHabitsMapping.swapped(proposals: RedesignHabitsMapping.swapped(proposals: proposals, at: 0), at: 0)
        XCTAssertEqual(proposals[0].id, health[0].id, "wraps")
        let all = [health[0], health[1], health[2], health[3]]
        XCTAssertEqual(RedesignHabitsMapping.swapped(proposals: all, at: 1).map(\.id), all.map(\.id),
                       "no unproposed alternate: unchanged")
        XCTAssertEqual(RedesignHabitsMapping.swapped(proposals: all, at: 9).map(\.id), all.map(\.id),
                       "an index off the end is not a crash and not a swap")
    }

    func testTenureIsAbsentAtZeroSingularAtOneAndPluralAbove() {   // P-15, Do-NOT #8
        XCTAssertEqual(RedesignHabitsMapping.tenure(daysActive: 0), "")
        XCTAssertEqual(RedesignHabitsMapping.tenure(daysActive: 1), "1 day")
        XCTAssertEqual(RedesignHabitsMapping.tenure(daysActive: 12), "12 days")
    }

    /// **P-18, founder-FINAL 2026-09-15** (`.planning/FOUNDER-OPEN-DECISIONS.md`, the P-18
    /// row): habits hero "<N> days practised" with "<marked> of <total> today" beneath.
    /// Founder-final copy outranks a controller ruling, and R-2's shorthand had the hero
    /// returning the PER-ROW string — corrected in fix round 1.
    ///
    /// *** NAMED MUTANT (i) — return `tenure(daysActive:)` from `tenure(daysPractised:)`
    /// (the shipped first-round behaviour) and this dies. ***
    func testTheTenureHeroIsPEighteensOwnStringAndNotThePerRowOne() {
        XCTAssertEqual(RedesignHabitsMapping.tenure(daysPractised: 0), "",
                       "absent below one — never \"0 days practised\"")
        XCTAssertEqual(RedesignHabitsMapping.tenure(daysPractised: 1), "1 day practised")
        XCTAssertEqual(RedesignHabitsMapping.tenure(daysPractised: 40), "40 days practised")
        // The two strings are DIFFERENT roles and must not collapse into one.
        XCTAssertNotEqual(RedesignHabitsMapping.tenure(daysPractised: 12),
                          RedesignHabitsMapping.tenure(daysActive: 12))
        XCTAssertEqual(RedesignHabitsMapping.tenure(daysActive: 12), "12 days",
                       "the per-row tenure is unchanged by P-18")
    }

    /// P-18's caption is "<marked> of <total> today" — the SAME string the Clarity card's
    /// header already produces, so the habits view and the card cannot word one fact two
    /// ways. Pinned on the producer, not on a literal, because a literal in two files is
    /// exactly the drift this guards.
    ///
    /// *** NAMED MUTANT (j) — compose the caption as
    /// `"\(countLabel(...)) \(Copy.markedToday)"` (the shipped first-round behaviour) and
    /// this dies. ***
    func testThePEighteenCaptionIsTheClarityCardsOwnCountString() throws {
        XCTAssertEqual(RedesignClarityMapping.habitsCount(total: 5, unmarkedToday: 3), "2 of 5 today")
        XCTAssertEqual(RedesignClarityMapping.habitsCount(total: 5, unmarkedToday: 3),
                       RedesignClarityScreen.Copy.habitsCount,
                       "the card's own fixture string is what this producer yields")
        let source = Self.strippingComments(try Self.habitsScreenSource())
        let body = try XCTUnwrap(Self.memberBody(named: "countRow", in: source))
        XCTAssertTrue(body.contains("RedesignClarityMapping.habitsCount(total:"),
                      "the tenure hero's caption must come from the Clarity card's own producer")
        XCTAssertFalse(body.contains("\\(count) \\(Copy.markedToday)"),
                       "the caption must not be composed a second way")
    }

    func testTheCountLabelIsTheFixturesOwnGrammar() {
        XCTAssertEqual(RedesignHabitsMapping.countLabel(marked: 2, total: 5), "2 of 5")
        XCTAssertEqual(RedesignHabitsMapping.countLabel(marked: 0, total: 5), "0 of 5")
        XCTAssertEqual(RedesignHabitsMapping.countLabel(marked: 5, total: 5), "5 of 5")
    }

    func testTheLibraryGroupsAreTheSevenCategoriesWithTheirLabels() {
        let groups = RedesignHabitsMapping.libraryGroups()
        XCTAssertEqual(groups.map(\.name), HabitsFixture.library.map(\.name))
        XCTAssertEqual(groups.map(\.rows), HabitsFixture.library.map(\.rows))   // byte-identical library
        XCTAssertEqual(RedesignHabitsMapping.addedLabels(activeCuratedIDs: ["health-10min-walk"]),
                       ["Take a 10-minute walk"])
        XCTAssertEqual(RedesignHabitsMapping.addedLabels(activeCuratedIDs: []), [])
    }

    /// Ruling H8. Mutant (d): dropping `.prefix(60)` fails the first line.
    func testTheCustomFieldIsCappedCountedAndGated() {
        let long = String(repeating: "a", count: 70)
        XCTAssertEqual(RedesignHabitsMapping.customCapped(long).count, 60)
        XCTAssertEqual(RedesignHabitsMapping.customRemaining(""), "60 left")
        XCTAssertEqual(RedesignHabitsMapping.customRemaining("Take a 10-minute walk"), "39 left")
        XCTAssertTrue(RedesignHabitsMapping.customGated("   "))
        XCTAssertFalse(RedesignHabitsMapping.customGated(" walk "))
    }

    // MARK: - 4 · FD-54 (c) — deterministic order, and the top-up from the unchosen values

    /// Ecosystem pass 1 (S8) (i): a `Set` has no order, and the engine walks its input in
    /// order, so the same answers must be sorted before they reach it.
    func testTheChosenCategoriesAreOrderedByTheEnumsOwnOrder() {
        XCTAssertEqual(RedesignHabitsMapping.orderedCategories([.spiritualAndReflective, .healthAndMovement]),
                       [.healthAndMovement, .spiritualAndReflective])
        XCTAssertEqual(RedesignHabitsMapping.orderedCategories(Set(HabitCategory.allCases)),
                       HabitCategory.allCases)
        XCTAssertEqual(RedesignHabitsMapping.orderedCategories([]), [])
    }

    /// FD-54 (c), stated directly on the pure function rather than through the engine.
    ///
    /// MEASURED, and the reason this test exists: the engine can only under-fill when the
    /// chosen categories are ALREADY exhausted, so through the engine the `!proposedIDs`
    /// filter alone reproduces the right answer and mutant (g) — dropping the
    /// `!chosenSet.contains` filter — SURVIVED the engine-driven test below. The rule the
    /// ruling states is "from categories NOT in `chosen`", which is only observable when a
    /// chosen category still has entries left, so the pin has to construct that case.
    ///
    /// *** NAMED MUTANT (g) — drop `!chosenSet.contains($0.element.category)` and this dies. ***
    func testTheTopUpComesFromTheUNCHOSENCategoriesEvenWhenAChosenOneHasEntriesLeft() {
        let health = CuratedHabit.libraryByCategory[.healthAndMovement]!
        let topped = RedesignHabitsMapping.toppedUp(
            proposals: [health[0]], chosen: [.healthAndMovement], stress: [], pace: .gentle)
        XCTAssertEqual(topped.count, 4)
        XCTAssertEqual(topped[0].id, health[0].id, "the proposal itself is never reordered")
        for extra in topped.dropFirst() {
            XCTAssertNotEqual(extra.category, .healthAndMovement,
                              "the top-up reached back into the CHOSEN category — FD-54 (c) says "
                              + "it comes from the values the member did not choose")
        }
        // Every relevance is zero with no stress named, so the order is the library's own —
        // which is the determinism half of the same rule.
        XCTAssertEqual(topped.dropFirst().map(\.id),
                       ["social-text-friend", "social-call", "social-compliment"])
    }

    /// FD-54 (c) through the shipped engine — the arithmetic half.
    func testOneCategoryAtAmbitiousIsToppedUpToSixFromTheUnchosenValues() {
        let chosen: [HabitCategory] = [.healthAndMovement]
        let proposals = HabitRecommendationEngine.recommend(
            categories: chosen, stressSources: [.money], pace: .ambitious)
        XCTAssertEqual(proposals.count, 4, "the chosen category only holds four habits")
        let topped = RedesignHabitsMapping.toppedUp(
            proposals: proposals, chosen: chosen, stress: [.money], pace: .ambitious)
        XCTAssertEqual(topped.count, 6)
        XCTAssertEqual(topped.first?.category, .healthAndMovement,
                       "the chosen category still leads the proposal")
        XCTAssertEqual(Set(topped.prefix(4).map(\.id)), Set(proposals.map(\.id)),
                       "the engine's own rows are kept, in place")
        for extra in topped.dropFirst(4) {
            XCTAssertNotEqual(extra.category, .healthAndMovement,
                              "the top-up comes from the categories the member did NOT choose")
        }
        // Money weighs, so Finances (relevance 2) outranks every zero-scored category.
        XCTAssertEqual(topped[4].category, .financialWellness)
        XCTAssertEqual(Set(topped.map(\.id)).count, 6, "no duplicate habit")
    }

    func testSevenCategoriesAtGentleStaysAtFourAndIsNotToppedUp() {
        let chosen = HabitCategory.allCases
        let proposals = HabitRecommendationEngine.recommend(
            categories: chosen, stressSources: [.time], pace: .gentle)
        XCTAssertEqual(proposals.count, 4)
        let topped = RedesignHabitsMapping.toppedUp(
            proposals: proposals, chosen: chosen, stress: [.time], pace: .gentle)
        XCTAssertEqual(topped.count, 4)
        XCTAssertEqual(topped.map(\.id), proposals.map(\.id), "already at the pace: untouched")
        // Over-length is impossible through the engine and is still handled.
        XCTAssertEqual(RedesignHabitsMapping.toppedUp(proposals: Array(CuratedHabit.library.prefix(9)),
                                                      chosen: chosen, stress: [.time], pace: .gentle).count, 4)
    }

    /// Ecosystem pass 1 (S8) (i): equal answers, equal proposal — every launch.
    func testEqualInputsReturnAnEqualProposalAcrossTenCalls() {
        let chosen = RedesignHabitsMapping.orderedCategories([.creativeExpression, .lifeAdmin])
        let first = RedesignHabitsMapping.toppedUp(
            proposals: HabitRecommendationEngine.recommend(
                categories: chosen, stressSources: [.purpose, .sleep], pace: .ambitious),
            chosen: chosen, stress: [.purpose, .sleep], pace: .ambitious)
        XCTAssertEqual(first.count, 6)
        for _ in 0..<10 {
            let again = RedesignHabitsMapping.toppedUp(
                proposals: HabitRecommendationEngine.recommend(
                    categories: chosen, stressSources: [.purpose, .sleep], pace: .ambitious),
                chosen: chosen, stress: [.purpose, .sleep], pace: .ambitious)
            XCTAssertEqual(again.map(\.id), first.map(\.id))
        }
    }

    // MARK: - 4b · Final review fix wave (2026-09-15), Minor 1 — a cue belongs to a habit

    /// The pairing `applyProposalCues` spends. A cue is addressed by `curatedID`, so a row
    /// leaving the proposal between the choice and the save cannot move it onto its neighbour;
    /// a cue whose habit never landed is dropped rather than given to whatever is nearest.
    ///
    /// *** NAMED MUTANT (z4) — pairing POSITIONALLY (zipping the sorted cues against the
    /// sorted habits, i.e. the row-index rule this replaced) dies here: the unmatched cue is
    /// handed to a habit it was never chosen for. ***
    func testCueWritesPairEachCueWithItsOwnHabitAndDropTheUnmatched() {
        let stretch = UUID(), breathe = UUID()
        let onFile: [UUID: String] = [stretch: "health-stretch", breathe: "health-breathe"]

        let one = RedesignHabitsMapping.cueWrites(["health-stretch": "After coffee"], onFile: onFile)
        XCTAssertEqual(one.count, 1)
        XCTAssertEqual(one.first?.habitID, stretch, "the cue is on the habit it was chosen for")
        XCTAssertEqual(one.first?.cue, "After coffee")

        XCTAssertTrue(RedesignHabitsMapping.cueWrites(["spirit-silence": "Before bed"], onFile: onFile).isEmpty,
                      "a cue whose habit is not on file is dropped, never handed to the nearest one")

        // Ordered by curatedID, so the dictionary's own order can never change what is written.
        let two = RedesignHabitsMapping.cueWrites(["health-stretch": "a", "health-breathe": "b"],
                                                  onFile: onFile)
        XCTAssertEqual(two.map(\.cue), ["b", "a"])
        XCTAssertEqual(two.map(\.habitID), [breathe, stretch])

        XCTAssertTrue(RedesignHabitsMapping.cueWrites([:], onFile: onFile).isEmpty)
        XCTAssertTrue(RedesignHabitsMapping.cueWrites(["health-stretch": "x"], onFile: [:]).isEmpty)
    }

    // MARK: - 5 · The Clarity card's rows

    func testTheClarityCardRowsComeFromTheRecords() {
        let rows = RedesignClarityMapping.habitRows(
            records: [(id: "A", name: "Take a 10-minute walk", isCompletedToday: true),
                      (id: "B", name: "Read ten pages", isCompletedToday: false)])
        XCTAssertEqual(rows.map(\.id), ["A", "B"])
        XCTAssertEqual(rows.map(\.label), ["Take a 10-minute walk", "Read ten pages"])
        XCTAssertEqual(rows.map(\.marked), [true, false])
        XCTAssertTrue(rows.allSatisfy { $0.cue.isEmpty }, "no cue supplied is no cue drawn")
        XCTAssertEqual(RedesignClarityContent.fixture.habitRows.map(\.id), HabitsFixture.habits.map(\.id))
        XCTAssertEqual(Set(RedesignClarityContent.fixture.habitRows.filter(\.marked).map(\.id)),
                       HabitsFixture.markedHabits)
    }

    /// R-1: the cue reaches the card by id, so a record with no cue is a row with no
    /// sub-line rather than a row with an empty one.
    func testTheClarityCardRowsCarryTheCueWhenOneIsSupplied() {
        let rows = RedesignClarityMapping.habitRows(
            records: [(id: "A", name: "Take a 10-minute walk", isCompletedToday: true),
                      (id: "B", name: "Read ten pages", isCompletedToday: false)],
            cues: ["A": "After the first coffee"])
        XCTAssertEqual(rows.map(\.cue), ["After the first coffee", ""])
    }

    // MARK: - 6 · The screens read the content, not the fixture

    /// Mutant (e): passing `HabitsFixture.habits` instead of `resolved.habits` in
    /// `habitsColumn` leaves every seeded capture in Task 2 frozen on the fixture while the
    /// build still compiles and every copy pin still passes. A source scan is the only pin
    /// that catches it before a picture does.
    ///
    /// Scoped to the three members that DRAW the list rather than to the whole file: the two
    /// sanctioned survivors, `doneSet` and `holdOutstanding`, are the fixture's own pure
    /// derivations (`WorthyHabitsPinTests` and `WorthyHabitsSessionEndPinTests` assert them
    /// by name, and `RedesignHabitsContent.fixture(for:)` is itself built on `doneSet`).
    func testTheHabitsColumnsDrawFromTheContentAndNeverFromTheFixture() throws {
        let source = Self.strippingComments(try Self.habitsScreenSource())
        let drawers = ["habitsColumn", "countRow", "holdColumn", "pace", "paceRow",
                       "proposal", "proposalRow", "library", "libraryGroup", "custom", "quiz"]
        for member in drawers {
            let body = try XCTUnwrap(Self.memberBody(named: member, in: source),
                                     "\(member) not found — the scan covers nothing")
            XCTAssertFalse(body.contains("HabitsFixture"),
                           "\(member) reads HabitsFixture directly — the content is the source of truth")
        }
        // And the two survivors are exactly the two named above, so a third cannot appear
        // unnoticed.
        let sanctioned = ["doneSet", "holdOutstanding"]
        var accounted = 0
        for member in sanctioned {
            let body = try XCTUnwrap(Self.memberBody(named: member, in: source), "\(member) not found")
            accounted += body.components(separatedBy: "HabitsFixture").count - 1
        }
        let total = source.components(separatedBy: "HabitsFixture").count - 1
        XCTAssertEqual(total, accounted,
                       "HabitsScreens.swift reads HabitsFixture outside doneSet/holdOutstanding")
    }

    // MARK: - Helpers

    private static let everyFixtureScreen: [RedesignHabitsScreen.Screen] = [
        .quizValues(selection: .some), .quizValues(selection: .none), .quizWeighs, .quizPace,
        .proposal, .habits(marked: .some), .habits(marked: .none), .habits(marked: .all),
        .addLibrary, .custom, .bind, .hold(marked: .none), .hold(marked: .all), .lifted,
        .empty, .unreadable,
    ]

    private static func habitsScreenSource() throws -> String {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()      // TitheTests
            .deletingLastPathComponent()      // repo root
        return try String(contentsOf: root.appendingPathComponent("Tithe/Screens/Redesign/HabitsScreens.swift"),
                          encoding: .utf8)
    }

    /// `WorthyHabitsPinTests.strippingComments`, reused so the scan cannot fail on the
    /// sentences that document the rule it enforces.
    private static func strippingComments(_ source: String) -> String {
        WorthyHabitsPinTests.strippingComments(source)
    }

    /// Brace-matched body of a `func` OR a computed `var`, starting at its `{` through the
    /// matching `}`. Not string aware; none of the members scanned here contains a brace in
    /// a string literal.
    static func memberBody(named name: String, in source: String) -> String? {
        // `\b` on BOTH sides, or `func feed` matches `func feedCell` and the scan reads the
        // wrong body while still looking like it found something.
        let pattern = "\\b(?:func|var)\\s+\(NSRegularExpression.escapedPattern(for: name))\\b"
        guard let signatureRange = source.range(of: pattern, options: .regularExpression) else { return nil }
        guard let openBrace = source[signatureRange.upperBound...].firstIndex(of: "{") else { return nil }
        var depth = 0
        var index = openBrace
        while index < source.endIndex {
            if source[index] == "{" { depth += 1 }
            if source[index] == "}" {
                depth -= 1
                if depth == 0 { return String(source[openBrace...index]) }
            }
            index = source.index(after: index)
        }
        return nil
    }
}
