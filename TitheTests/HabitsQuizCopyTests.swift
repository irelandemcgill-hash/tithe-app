import XCTest
@testable import Tithe

// MARK: - HabitsQuizCopyTests
//
// Pins for Task 3 (habQuizValues + habQuizUnanswered + habQuizWeighs, worthy-habits
// plan 2026-08-31). Locked here:
//
// 1. `QuizViewModel.canProceedFromWhatMatters` loosens from the shipped 2-4
//    selection band to ANY nonzero selection, per WORTHY_HABITS.md §5.02/§5.10
//    ("Choose any. Your habits are drawn from these.") — design authority over
//    the shipped cap. The old band pins live on in `QuizViewModelTests.swift`,
//    retargeted (not deleted) to the new behavior.
// 2. The `habQuizValues`/`habQuizWeighs`/`habQuizUnanswered` node copy, verbatim
//    against WORTHY_HABITS.md §5.02/§5.03/§5.10.
// 3. `QuizViewModel.canProceedFromStressSources` never gates the CTA — controller
//    ruling, 2026-09-01, overruling the plan's own Task 3 text (which had said
//    "stays unchanged"). Design authority wins: `Tithe Habits.dc.html`'s prototype
//    logic (`const quizBlocked = isValues && !anySelected;`, line 459) is `false`
//    for `habQuizWeighs`/Q2 regardless of selection count, matching
//    WORTHY_HABITS.md §5.10's prose ("Questions 2 and 3 are not gated — a member
//    may legitimately have nothing weighing on them") read plainly. Also matches
//    the register's attestation ethos: the quiz asks and records, never coerces.
//    The prior shipped-band pin lives on in `QuizViewModelTests.swift`, retargeted.
final class HabitsQuizCopyTests: XCTestCase {

    func test_canProceedFromWhatMattersRequiresOnlyOne() {
        let vm = QuizViewModel()
        XCTAssertFalse(vm.canProceedFromWhatMatters)
        vm.selectedCategories = [.healthAndMovement]
        XCTAssertTrue(vm.canProceedFromWhatMatters)   // was: false, needed 2
        vm.selectedCategories = Set(HabitCategory.allCases)   // all 7
        XCTAssertTrue(vm.canProceedFromWhatMatters)   // was: false, capped at 4
    }

    func test_quizValuesHeadlineAndSub() {
        XCTAssertEqual(CopyBank.HabitsQuiz.valuesHeadline, "What matters to you.")
        XCTAssertEqual(CopyBank.HabitsQuiz.valuesSub, "Choose any. Your habits are drawn from these.")
        XCTAssertEqual(CopyBank.HabitsQuiz.unansweredFootnote, "Choose at least one to continue.")
        XCTAssertEqual(CopyBank.HabitsQuiz.weighsHeadline, "What weighs on you.")
        XCTAssertEqual(CopyBank.HabitsQuiz.weighsSub, "Name it plainly. It shapes what's proposed.")
    }

    // Controller ruling, 2026-09-01 (fix round, node authority over plan):
    // habQuizWeighs never gates, zero selections included.
    func test_canProceedFromStressSourcesNeverGates() {
        let vm = QuizViewModel()
        XCTAssertTrue(vm.canProceedFromStressSources)   // was: false at zero
        vm.selectedStressSources = [.work]
        XCTAssertTrue(vm.canProceedFromStressSources)
    }

    // MARK: - Task 4 (habQuizPace + habProposal, worthy-habits plan 2026-08-31/09-01)
    //
    // 1. `PacePreference.habitCount` regression pin — already true pre-Task-4
    //    (4/5/6), locked here so a later refactor can't silently drift it.
    // 2. `CopyBank.HabitsQuiz.proposalHeadline(count:)` — the habProposal
    //    headline follows the chosen pace, verbatim against
    //    WORTHY_HABITS.md §5.05 ("Headline count follows the chosen pace
    //    (four / five / six)").
    // 3. `QuizScreen4_Results.swap(current:)` stays within the swapped
    //    habit's own category and wraps to the first alternate after the
    //    last — `Tithe Habits.dc.html` line 526-530's own `propRows`/`swap`
    //    logic cycles per-row through `r.alts` (that row's category slice)
    //    with no cross-category or cross-row awareness; production mirrors
    //    it via `CuratedHabit.libraryByCategory[category]`. Verified mutant:
    //    replacing the category-scoped lookup with `CuratedHabit.library`
    //    (the whole 22-habit list) does NOT fail `test_swapStaysWithinCategory`
    //    — `CuratedHabit.library` happens to be grouped by category, so a
    //    category's FIRST entry still lands on a same-category neighbor by
    //    coincidence. It DOES fail `test_swapWrapsToFirstAfterLast`, which
    //    swaps a category's LAST entry and crosses the grouping boundary
    //    into the next category — confirmed by deliberately introducing
    //    the mutant and re-running both tests before landing this commit.

    func test_paceRowsCarryHabitCount() {
        XCTAssertEqual(PacePreference.gentle.habitCount, 4)
        XCTAssertEqual(PacePreference.moderate.habitCount, 5)
        XCTAssertEqual(PacePreference.ambitious.habitCount, 6)   // already true — regression pin
    }

    func test_proposalHeadlineFollowsPace() {
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalHeadline(count: 4), "Four habits, proposed.")
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalHeadline(count: 5), "Five habits, proposed.")
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalHeadline(count: 6), "Six habits, proposed.")
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalEyebrow, "From your answers")
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalSub, "Keep what fits. Swap what doesn't.")
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalFootnote, "Yours to change any time.")
    }

    func test_proposalCTAAndSwapLabelLocked() {
        XCTAssertEqual(CopyBank.HabitsQuiz.proposalCTA, "Keep these")
        XCTAssertEqual(CopyBank.HabitsQuiz.swapLabel, "Swap")
    }

    func test_swapStaysWithinCategory() {
        guard let first = CuratedHabit.libraryByCategory[.healthAndMovement]?.first else {
            return XCTFail("expected health & movement library entries")
        }
        let swapped = QuizScreen4_Results.swap(current: first)
        XCTAssertEqual(swapped.category, .healthAndMovement)
        XCTAssertNotEqual(swapped.id, first.id)   // health & movement has 4 entries — cycles to a different one
    }

    func test_swapWrapsToFirstAfterLast() {
        guard let alternates = CuratedHabit.libraryByCategory[.socialAndConnection],
              let last = alternates.last else {
            return XCTFail("expected social & connection library entries")
        }
        let swapped = QuizScreen4_Results.swap(current: last)
        XCTAssertEqual(swapped.id, alternates.first?.id)
    }

    // MARK: - Library copy fidelity (2026-09-02, plan: 2026-09-02-library-copy-fidelity)
    //
    // `CuratedHabit.library` predated the worthy-habits plan and shipped 22
    // habits whose names diverged from the brand-locked library. Authority:
    // `Tithe Habits.dc.html` `const LIB` (line 378, design drop 2026-08-31)
    // per WORTHY_HABITS.md §5.07 ("Library copy is brand-written and must
    // not be edited by anyone but the brand"). These pins hold the 22
    // verbatim, in the node's per-category order (`libraryByCategory` uses
    // order-preserving grouping, so array order IS habAdd display order).
    // Ids are pinned separately: `WorthyHabit.curatedID` persists them, so
    // a rename orphans existing members' rows. Descriptions are pinned nil:
    // the node LIB is label-only and §5.07's rows render label + pill only,
    // so any sub-copy here is invented, non-brand text.

    private static let nodeLIB: [(HabitCategory, [String])] = [
        (.healthAndMovement, ["Take a 10-minute walk", "Stretch for five minutes", "Take the stairs today", "Drink water before coffee"]),
        (.socialAndConnection, ["Text a friend you haven't talked to", "Call someone older than you", "Eat one meal with someone"]),
        (.learningAndGrowth, ["Read ten pages", "Learn one word in another language", "Watch nothing. Read instead."]),
        (.lifeAdmin, ["Clear one surface", "Answer the email you've been avoiding", "Make tomorrow's list"]),
        (.creativeExpression, ["Write something. Anything.", "Take one photograph, on purpose", "Hum, play, or sing something"]),
        (.financialWellness, ["Review one recurring expense", "Check your balance without flinching", "Move a little to savings"]),
        (.spiritualAndReflective, ["Sit in silence for 5 minutes", "Write down one thing you're grateful for", "Step outside before your phone"]),
    ]

    func test_libraryMatchesNodeLIBVerbatim() {
        for (category, nodeNames) in Self.nodeLIB {
            let shipped = (CuratedHabit.libraryByCategory[category] ?? []).map(\.name)
            XCTAssertEqual(
                shipped, nodeNames,
                "\(category.displayName) library copy diverges from the node LIB (Tithe Habits.dc.html line 378) — library copy is brand-locked per WORTHY_HABITS.md §5.07"
            )
        }
        XCTAssertEqual(CuratedHabit.library.count, 22)   // "22 habits, written small on purpose."
    }

    // MARK: - AX5 headline wrap (Task 11 gate walk finding, fix-before-gate
    // round). Source-scan pins — none of these three screens can be
    // rendered in an XCTest host, so the guarantee is "fixedSize is present
    // on the headline," same convention `HabitCustomViewTests` already uses
    // for its own AX5 pins. Mutant: removing any one `.fixedSize(horizontal:
    // false, vertical: true)` line from its screen's Text chain fails the
    // matching test below.

    func test_valuesHeadlineWrapsAtAX5() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Quiz/QuizScreen1_WhatMatters.swift")
        XCTAssertTrue(
            source.range(of: "Text\\(CopyBank\\.HabitsQuiz\\.valuesHeadline\\)[^\\n]*\\n(?:[^\\n]*\\n)*?[^\\n]*\\.fixedSize\\(horizontal: false, vertical: true\\)", options: .regularExpression) != nil,
            "habQuizValues's headline must carry fixedSize(horizontal: false, vertical: true) — without it the headline truncates to \"What matter…\" at accessibility-XXXL instead of wrapping"
        )
    }

    func test_weighsHeadlineWrapsAtAX5() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Quiz/QuizScreen2_StressSources.swift")
        XCTAssertTrue(
            source.range(of: "Text\\(CopyBank\\.HabitsQuiz\\.weighsHeadline\\)[^\\n]*\\n(?:[^\\n]*\\n)*?[^\\n]*\\.fixedSize\\(horizontal: false, vertical: true\\)", options: .regularExpression) != nil,
            "habQuizWeighs's headline must carry fixedSize(horizontal: false, vertical: true), same AX5 fix as habQuizValues"
        )
    }

    func test_paceHeadlineWrapsAtAX5() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Quiz/QuizScreen3_Pace.swift")
        XCTAssertTrue(
            source.range(of: "Text\\(CopyBank\\.HabitsQuiz\\.paceHeadline\\)[^\\n]*\\n(?:[^\\n]*\\n)*?[^\\n]*\\.fixedSize\\(horizontal: false, vertical: true\\)", options: .regularExpression) != nil,
            "habQuizPace's headline must carry fixedSize(horizontal: false, vertical: true), same AX5 fix as habQuizValues"
        )
    }

    // MARK: - Helpers (same pattern as HabitCustomViewTests/AddHabitSheetTests)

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

    func test_libraryIDsAreStableForPersistedCuratedID() {
        XCTAssertEqual(CuratedHabit.library.map(\.id), [
            "health-10min-walk", "health-stretch", "health-breathe", "health-water",
            "social-text-friend", "social-call", "social-compliment",
            "learn-read-10", "learn-podcast", "learn-journal",
            "admin-tidy-10", "admin-inbox", "admin-plan-tomorrow",
            "create-write", "create-sketch", "create-music",
            "finance-review", "finance-cancel", "finance-save",
            "spirit-silence", "spirit-gratitude", "spirit-meditate",
        ], "library ids are persisted as WorthyHabit.curatedID — renaming one orphans existing members' rows")
    }

    func test_libraryCarriesNoDescriptions() {
        for habit in CuratedHabit.library {
            XCTAssertNil(
                habit.description,
                "\(habit.id) carries a description — the node LIB is label-only and habAdd rows render label + pill only (§5.07), so sub-copy here is non-brand text"
            )
        }
    }
}
