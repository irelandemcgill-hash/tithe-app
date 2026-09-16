import XCTest
@testable import Tithe

// MARK: - HabitsQuizCopyTests (narrowed for Part 1 port, 2026-09-07)
//
// This file is a NARROWED port of worthy-habits lane commit `0f78232`
// (fix(habits): CuratedHabit.library copy matches the brand-locked node LIB).
// The upstream file paired 9 (in fact 11 — see discrepancy note below) test
// methods together; only the 3 library-copy-fidelity pins that exercise
// `HabitCategory.swift` / `CuratedHabit.library` are ported here. Everything
// else in the upstream file depends on production code and copy from LATER,
// unported worthy-habits lane tasks (Task 3: the quiz-gating rework; Task 4:
// the habProposal/swap rework) that this port does not carry.
//
// DISCREPANCY NOTE (2026-09-07, fix round 2): the controlling ruling for this
// task, based on the round-1 report, described the upstream file as having
// 9 test methods (3 kept, 6 deleted). Direct inspection of
// `git show 0f78232:TitheTests/HabitsQuizCopyTests.swift` shows it actually
// has 11 test methods. Round 1's report omitted `test_paceRowsCarryHabitCount`
// entirely from its accounting, and undercounted the CopyBank/swap-dependent
// group as 6 when it is actually 7 (their own bullet list names 7). This
// comment corrects the record per CLAUDE.md's "code is truth, documents are
// claims" rule rather than silently keeping the miscount.
//
// Eight methods were deferred to Part 2 (Worthy Habits wiring), not six —
// named here verbatim, each with why it cannot pass on mainline today:
//
// 1. test_canProceedFromWhatMattersRequiresOnlyOne — requires
//    `QuizViewModel.canProceedFromWhatMatters` to accept any nonzero
//    selection. Mainline's actual implementation
//    (`Tithe/Screens/Quiz/QuizViewModel.swift:25`) still gates on
//    `selectedCategories.count >= 2 && <= 4` (the pre-existing Phase-15 band
//    the lane's Task 3 was written to loosen). Would fail.
// 2. test_canProceedFromStressSourcesNeverGates — requires
//    `QuizViewModel.canProceedFromStressSources` to be true even at zero
//    selections. Mainline's actual implementation
//    (`Tithe/Screens/Quiz/QuizViewModel.swift:29`) is
//    `!selectedStressSources.isEmpty` — the exact "was: false at zero"
//    behavior this pin exists to overturn. Would fail. (Same QuizViewModel
//    class as #1, different method — grouped with it because both pin
//    unported quiz-gating behavior from Task 3.)
// 3. test_quizValuesHeadlineAndSub — references `CopyBank.HabitsQuiz.*`, a
//    namespace that does not exist anywhere in `Tithe/Utilities/CopyBank.swift`
//    on mainline. Would fail to compile.
// 4. test_proposalHeadlineFollowsPace — references `CopyBank.HabitsQuiz.*`.
//    Would fail to compile, same reason as #3.
// 5. test_proposalCTAAndSwapLabelLocked — references `CopyBank.HabitsQuiz.*`.
//    Would fail to compile, same reason as #3.
// 6. test_swapStaysWithinCategory — calls `QuizScreen4_Results.swap(current:)`,
//    a static function that does not exist in mainline's actual
//    `Tithe/Screens/Quiz/QuizScreen4_Results.swift` (predates the lane's
//    Task 4 rework). Would fail to compile.
// 7. test_swapWrapsToFirstAfterLast — calls `QuizScreen4_Results.swap(current:)`.
//    Would fail to compile, same reason as #6.
// 8. test_paceRowsCarryHabitCount — asserts `PacePreference.habitCount`
//    (4/5/6). This one is NOT broken on mainline today — `PacePreference`
//    already carries `habitCount` returning 4/5/6
//    (`Tithe/Models/HabitCategory.swift:160`) and the test would pass as-is.
//    It is deferred anyway because it is a numeric regression pin unrelated
//    to library COPY (the scope this narrowed file is authorized to carry:
//    "keep ONLY the test methods that pin HabitCategory / CuratedHabit.library
//    strings"), and because its own upstream doc comment frames it as
//    Task-4-scoped ("MARK: - Task 4 (habQuizPace + habProposal...)"). Revisit
//    in Part 2 alongside the other Task 4 pins rather than splitting Task 4's
//    doc-comment grouping across two files.
//
// Re-enable condition for all eight: land them in the same commit(s) that
// port worthy-habits Tasks 3 and 4 (the quiz-gating rework, the
// `CopyBank.HabitsQuiz` namespace, and the `QuizScreen4_Results.swap` rework)
// to this branch — Part 2 (Worthy Habits wiring). The `CopyBank.HabitsQuiz`
// strings additionally need founder sign-off before landing, per this repo's
// "copy is a founder decision" rule (CLAUDE.md).
//
// The 3 pins kept below still exercise the real thing this commit changed:
// `Tithe/Models/HabitCategory.swift`'s `CuratedHabit.library`, now brand-locked
// to the node LIB (`Tithe Habits.dc.html` line 378, design drop 2026-08-31)
// per WORTHY_HABITS.md §5.07.

final class HabitsQuizCopyTests: XCTestCase {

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
        // The number the sheet's sub states. RE-CITED 2026-09-16 (copy test / FD-85): the
        // sub was truncated from "22 habits, written small on purpose." to "22 habits.", so
        // the sentence quoted here changed. The ARITHMETIC did not — the count is exactly the
        // clause that survived, which is why this pin holds at 22 across that cut.
        XCTAssertEqual(CuratedHabit.library.count, 22)   // "22 habits."
        XCTAssertEqual(RedesignHabitsScreen.Copy.librarySub, "22 habits.",
                       "the claim and the table are pinned in one place, so they cannot drift")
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
