import XCTest
@testable import Tithe
import SwiftUI

// MARK: - WorthyHabitsPinTests
//
// Redesign Phase 9a — the FIRST ELEVEN of the twenty-two nodes in
// `_claude_code/screens/09-worthy-habits.md` (whose per-screen spec is the
// drop's own `WORTHY_HABITS.md`):
//
//   clarHabits · clarHabitsUnset · habQuizValues · habQuizWeighs · habQuizPace
//   habQuizUnanswered · habProposal · habView · habNone · habAdd · habCustom
//
// The other eleven — `habAll`, `habEmpty`, `habUnreadable`, `habViewLight`,
// `habBind`, `habViewBound`, `clarHabitsBound`, `homeActiveBound`, `habHold`,
// `habHoldClear`, `habLifted` — belong to the SECOND dispatch. Where a section
// acceptance line lands on one of those, the pin below says so by name and
// asserts only the half that exists (`§4` and `§5`), rather than passing
// quietly on a screen that has not been built.
//
// Ground truth is the markup, never the prose: `Tithe Habits.dc.html` for the
// nine habits nodes and `Tithe Tabs.dc.html:559-627` for the two Clarity ones
// (07-DECISIONS §1). Every string below was read off those files for this
// round, not copied from the screen file it pins.
//
// NAMED MUTANTS — every pin here has one; each was applied, run alone, seen to
// FAIL its own pin, and the file then restored diff-verified byte-identical.
// The full list with its batches is in `phase9a-report.md` §Tests.
final class WorthyHabitsPinTests: XCTestCase {

    // =====================================================================
    // MARK: - 1 · Copy, one pin per screen, byte-identical to the markup
    // =====================================================================
    //
    // Eleven pins, one per node. Each asserts only the strings ITS node draws,
    // so a failure names the screen rather than a bag of constants.

    /// `habQuizValues` — `Tithe Habits.dc.html:54`, `:61`, `:63`, `:502`,
    /// `:510`, and `:341-349`'s `CATS` table, which is the chip row.
    func testHabQuizValuesCopyIsByteIdenticalToTheMarkup() {
        XCTAssertEqual(RedesignHabitsScreen.Copy.quizEyebrow, "The values quiz")
        XCTAssertEqual(RedesignHabitsScreen.Copy.stepOne, "1 of 3")
        XCTAssertEqual(RedesignHabitsScreen.Copy.valuesHeadline, "What matters to you.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.valuesSub,
                       "Choose any. Your habits are drawn from these.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.continueCta, "Continue")
        XCTAssertEqual(HabitsFixture.categories, [
            "Health & Movement", "Social & Connection", "Learning & Growth", "Life Admin",
            "Creative Expression", "Finances", "Spiritual & Reflective",
        ])
    }

    /// `habQuizWeighs` — `:73`, `:75`, `:502`, and `:351-354`'s `WEIGHS`.
    func testHabQuizWeighsCopyIsByteIdenticalToTheMarkup() {
        XCTAssertEqual(RedesignHabitsScreen.Copy.stepTwo, "2 of 3")
        XCTAssertEqual(RedesignHabitsScreen.Copy.weighsHeadline, "What weighs on you.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.weighsSub,
                       "Name it plainly. It shapes what's proposed.")
        XCTAssertEqual(HabitsFixture.weighs,
                       ["Work", "Relationships", "Health", "Money", "Time", "Sleep", "Purpose"])
    }

    /// `habQuizPace` — `:85`, `:502`, and `:356-360`'s `PACES`.
    ///
    /// COPY TEST, 2026-09-16 (FD-85's three-question test; `habits.md` row `paceSub`).
    /// `:87`'s sub — "How much practice you want to hold." — was CUT. It defined "pace"
    /// directly above three rows that define it in the member's own terms, which the second
    /// half of this pin still asserts by value. The equality that named the sub is RE-CITED
    /// as an absence rather than deleted: the constant is gone from the code and so is its
    /// sentence, and neither may come back without the founder's word.
    ///
    /// *** NAMED MUTANT (t1-pace-sub) — putting the sentence back into `pace` as a literal
    /// (`HabitsSub(text: "How much practice you want to hold.", …)`): dies here. ***
    func testHabQuizPaceCopyIsByteIdenticalToTheMarkup() throws {
        XCTAssertEqual(RedesignHabitsScreen.Copy.stepThree, "3 of 3")
        XCTAssertEqual(RedesignHabitsScreen.Copy.paceHeadline, "Your pace.")
        let code = try Self.habitsScreenCode()
        XCTAssertFalse(code.contains("paceSub"),
                       "the pace sub was cut by the copy test; the constant does not come back")
        XCTAssertFalse(code.contains("How much practice you want to hold."),
                       "and neither does its sentence, by any other name")
        XCTAssertEqual(HabitsFixture.paces.map(\.name), ["Gentle", "Moderate", "Ambitious"])
        XCTAssertEqual(HabitsFixture.paces.map(\.sub),
                       ["A few small things.", "A steady rhythm.", "A full practice."])
        XCTAssertEqual(HabitsFixture.paces.map(\.count), ["4 habits", "5 habits", "6 habits"])
    }

    /// `habQuizUnanswered` — the same screen as `habQuizValues` plus `:512`'s
    /// blocked-quiz footnote, which is the ONLY string the state adds.
    func testHabQuizUnansweredAddsOnlyTheFootnoteToTheValuesCopy() {
        XCTAssertEqual(RedesignHabitsScreen.Copy.gatedFootnote,
                       "Choose at least one to continue.")
        // Same headline and sub as `habQuizValues`: the state does not rewrite
        // the question, it only declines to advance.
        XCTAssertEqual(RedesignHabitsScreen.Copy.valuesHeadline, "What matters to you.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.valuesSub,
                       "Choose any. Your habits are drawn from these.")
    }

    /// `habProposal` — `:103`, `:105`, `:107`, `:116`, `:510`, `:512`, and
    /// `:362-368`'s `PROPOSED` (first alternate of each row, `:413`).
    ///
    /// COPY TEST, 2026-09-16 (`habits.md` row `proposalSub`). `:107`'s sub — "Keep what fits.
    /// Swap what doesn't." — was CUT: it captioned the two controls this pin asserts on
    /// either side of it, the row-level "Swap" and the CTA "Keep these". The footnote
    /// ("Yours to change any time.") is the one thing the controls do not say and stays,
    /// asserted below. Re-cited as an absence, not deleted.
    ///
    /// *** NAMED MUTANT (t1-proposal-sub) — putting the sentence back into `proposal` as a
    /// literal: dies here. ***
    func testHabProposalCopyIsByteIdenticalToTheMarkup() throws {
        XCTAssertEqual(RedesignHabitsScreen.Copy.proposalEyebrow, "From your answers")
        XCTAssertEqual(RedesignHabitsScreen.Copy.proposalHeadline, "Five habits, proposed.")
        let code = try Self.habitsScreenCode()
        XCTAssertFalse(code.contains("proposalSub"),
                       "the proposal sub was cut by the copy test; the constant does not come back")
        XCTAssertFalse(code.contains("Keep what fits. Swap what doesn't."),
                       "and neither does its sentence, by any other name")
        XCTAssertEqual(RedesignHabitsScreen.Copy.proposalCta, "Keep these")
        XCTAssertEqual(RedesignHabitsScreen.Copy.proposalFootnote, "Yours to change any time.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.swap, "Swap")
        XCTAssertEqual(HabitsFixture.proposals.map(\.category), [
            "Health & Movement", "Creative Expression", "Finances",
            "Social & Connection", "Spiritual & Reflective",
        ])
        XCTAssertEqual(HabitsFixture.proposals.map(\.label), [
            "Take a 10-minute walk", "Write something. Anything.",
            "Review one recurring expense", "Text a friend you haven't talked to",
            "Sit in silence for 5 minutes",
        ])
    }

    /// `habView` — `:123`, `:125`, `:129`, `:157-158`, `:164`, `:166`, `:167`,
    /// and `:370-376`'s `HABITS`.
    ///
    /// COPY TEST, 2026-09-16 — **FD-85 (a)**, the founder's own ruling. `:125`'s sub —
    /// "Small, repeatable actions that compound." — was CUT: a definition, read by a member
    /// who has just chosen five. Re-cited as an absence, not deleted. The head block's two
    /// rungs collapsed to one with it; that half is pinned in
    /// `RedesignHabitsFlowPinTests.test_theTenureHeroCarriesItsOwnBreathingRoomAndTheFixtureBranchDoesNot`.
    ///
    /// The legacy `Tithe/Screens/Habits/HabitsView.swift:68` still draws the same sentence
    /// (plus a second one) on the PRE-redesign habits screen. Different screen, different
    /// finding, untouched here — named so a later reader does not read this pin as covering it.
    ///
    /// *** NAMED MUTANT (t1-habits-sub) — putting the sentence back into `habitsColumn` as a
    /// literal: dies here. ***
    func testHabViewCopyIsByteIdenticalToTheMarkup() throws {
        XCTAssertEqual(RedesignHabitsScreen.Copy.habitsTitle, "Your habits live here.")
        let code = try Self.habitsScreenCode()
        XCTAssertFalse(code.contains("habitsSub"),
                       "FD-85 (a) cut the habits sub; the constant does not come back")
        XCTAssertFalse(code.contains("Small, repeatable actions that compound."),
                       "and neither does its sentence, by any other name")
        XCTAssertEqual(RedesignHabitsScreen.Copy.markedToday, "marked today")
        XCTAssertEqual(RedesignHabitsScreen.Copy.inviteTitle, "Put them in the terms")
        XCTAssertEqual(RedesignHabitsScreen.Copy.inviteLine,
                       "Optional. The shield holds until they're marked.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.habitsFootnote,
                       "Marked on your word. Never verified.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.addHabit, "Add a habit")
        XCTAssertEqual(RedesignHabitsScreen.Copy.retake, "Retake the values quiz")
        XCTAssertEqual(HabitsFixture.habits.map(\.label), [
            "Take a 10-minute walk", "Write something. Anything.",
            "Review one recurring expense", "Text a friend you haven't talked to",
            "Sit in silence for 5 minutes",
        ])
        XCTAssertEqual(HabitsFixture.habits.map(\.days),
                       ["12 days", "26 days", "3 days", "5 days", "8 days"])
    }

    /// `habNone` — the SAME strings as `habView`. `:451-454`'s `marked` prop
    /// changes the done map and nothing else: no extra sentence appears, no
    /// prompt, no empty-state copy. Asserted as an identity so a future "you
    /// haven't marked anything yet" line fails here.
    func testHabNoneIntroducesNoCopyOfItsOwn() {
        XCTAssertTrue(RedesignHabitsScreen.doneSet(.none).isEmpty)
        XCTAssertEqual(RedesignHabitsScreen.doneSet(.some), ["walk", "write"])
        XCTAssertEqual(RedesignHabitsScreen.doneSet(.all).count, HabitsFixture.habits.count)
        // The count row is built from the done set and the habit table; the
        // caption beside it never changes with the count.
        XCTAssertEqual(RedesignHabitsScreen.Copy.markedToday, "marked today")
        XCTAssertEqual(RedesignHabitsScreen.Copy.habitsFootnote,
                       "Marked on your word. Never verified.")
    }

    /// `habAdd` — `:308`, `:310`, `:315`, `:316`, `:326`, `:333`, and
    /// `:378-386`'s `LIB` (22 rows in seven groups, the number the header
    /// sentence states).
    ///
    /// COPY TEST, 2026-09-16 (`habits.md` rows `librarySub`, `writeYourOwnLine`).
    ///
    /// `librarySub` was TRUNCATED to its first clause: "22 habits, written small on purpose."
    /// -> "22 habits." The count is scope for a sheet that scrolls and stays; the rationale
    /// explained smallness to a member already reading twenty-two visibly small habits. No
    /// word was minted, so this is still the prototype's own string, shortened — the pin
    /// asserts the new value AND the absence of the cut clause, so a revert fails either way.
    /// The two `== 22` count pins do NOT move: the sentence still claims 22 and the table
    /// still holds 22, asserted below and in `HabitsQuizCopyTests`.
    ///
    /// `writeYourOwnLine` was graded and KEPT UNCHANGED — the one line that tells a member a
    /// habit may be worded arbitrarily, at the top of a list that would otherwise read as
    /// closed. Its equality below is the record of that, not an oversight.
    ///
    /// *** NAMED MUTANT (t1-library-sub) — restoring the rationale clause
    /// (`librarySub = "22 habits, written small on purpose."`): dies here. ***
    func testHabAddCopyIsByteIdenticalToTheMarkup() throws {
        XCTAssertEqual(RedesignHabitsScreen.Copy.libraryTitle, "The library")
        XCTAssertEqual(RedesignHabitsScreen.Copy.librarySub, "22 habits.")
        XCTAssertFalse(try Self.habitsScreenCode().contains("written small on purpose"),
                       "the rationale clause was cut; it does not come back anywhere in the file")
        XCTAssertEqual(RedesignHabitsScreen.Copy.writeYourOwn, "Write your own")
        XCTAssertEqual(RedesignHabitsScreen.Copy.writeYourOwnLine,
                       "Nothing here says it the way you would.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.add, "Add")
        XCTAssertEqual(RedesignHabitsScreen.Copy.added, "Added")
        XCTAssertEqual(RedesignHabitsScreen.Copy.done, "Done")
        XCTAssertEqual(HabitsFixture.library.map(\.name), [
            "Health & Movement", "Social & Connection", "Learning & Growth", "Life Admin",
            "Creative Expression", "Finances", "Spiritual & Reflective",
        ])
        // The sentence says 22; the table must actually hold 22.
        XCTAssertEqual(HabitsFixture.libraryRowCount, 22,
                       "\"22 habits.\" is a claim about this table")
        XCTAssertEqual(HabitsFixture.library[2].rows,
                       ["Read ten pages", "Learn one word in another language",
                        "Watch nothing. Read instead."])
        // `:388`/`:416` — `libAdded` starts as the five CHOSEN labels.
        XCTAssertEqual(HabitsFixture.addedLibraryLabels, Set(HabitsFixture.habits.map(\.label)))
    }

    /// `habCustom` — `:246`, `:248`, `:250`, `:252`, `:255`, `:259`, `:267`,
    /// `:488`.
    ///
    /// COPY TEST, 2026-09-16 (`habits.md` rows `customEyebrow`, `customSub`). This screen
    /// said "in your own words" three times before the member reached the field.
    ///
    /// `:246`'s eyebrow ("Your own words") was CUT — the headline beneath it said the same
    /// fact, smaller. Re-cited as an absence, and the eyebrow-to-headline rung went with it.
    ///
    /// `customSub` was TRUNCATED to its first clause: clause 1 is a real constraint a member
    /// cannot infer and stays; clause 2 was the third statement of "your own words" on one
    /// screen. No word minted. The pin asserts the new value and the absence of the cut
    /// clause, so a revert fails either way.
    ///
    /// *** NAMED MUTANT (t1-custom-eyebrow) — restoring the eyebrow row into `custom` as a
    /// literal (`HabitsEyebrowRow(eyebrow: "Your own words")`): dies here. ***
    /// *** NAMED MUTANT (t1-custom-sub) — restoring the sub's second clause
    /// (`customSub = "Small enough to do today. Worded however you'd say it."`): dies here.
    /// The two cuts on this screen get a mutant each, so a pass on one cannot stand in for
    /// the other. ***
    func testHabCustomCopyIsByteIdenticalToTheMarkup() throws {
        let code = try Self.habitsScreenCode()
        XCTAssertFalse(code.contains("customEyebrow"),
                       "the custom eyebrow was cut by the copy test; the constant does not come back")
        XCTAssertFalse(code.contains("Your own words"),
                       "and neither does its phrase, by any other name")
        XCTAssertEqual(RedesignHabitsScreen.Copy.customHeadline, "Write your own.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.customSub, "Small enough to do today.")
        XCTAssertFalse(code.contains("Worded however you'd say it."),
                       "the third restatement was cut; it does not come back")
        XCTAssertEqual(RedesignHabitsScreen.Copy.customPlaceholder, "Take a 10-minute walk")
        XCTAssertEqual(RedesignHabitsScreen.Copy.customNote,
                       "Tithe can hold this, but never check it.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.customRemaining, "60 left")
        XCTAssertEqual(RedesignHabitsScreen.Copy.whereItBelongs, "Where it belongs")
        XCTAssertEqual(RedesignHabitsScreen.Copy.customCta, "Add to your habits")
        // `:488` derives the counter from the limit; the two cannot drift.
        XCTAssertEqual("\(RedesignHabitsScreen.Copy.customCharacterLimit) left",
                       RedesignHabitsScreen.Copy.customRemaining)
    }

    /// `clarHabits` — the Clarity card in its CHOSEN state,
    /// `Tithe Tabs.dc.html:562`, `:586`, `:1503`, `:1508`, plus the record
    /// tail (`:595`, `:604`, `:605`, `:617`, `:1520-1529`) these two nodes are
    /// the first to render.
    func testClarHabitsCopyIsByteIdenticalToTheMarkup() {
        XCTAssertEqual(RedesignClarityScreen.Copy.habitsTitle, "Worthy Habits")
        XCTAssertEqual(RedesignClarityScreen.Copy.habitsCount, "2 of 5 today")
        XCTAssertEqual(RedesignClarityScreen.Copy.habitsFootnote,
                       "Marked on your word. Never verified.")
        XCTAssertEqual(RedesignClarityScreen.Copy.habitsLink, "All habits")
        XCTAssertEqual(RedesignClarityScreen.Copy.auditTitle, "The Audit")
        XCTAssertEqual(RedesignClarityScreen.Copy.auditRetake, "Retake")
        XCTAssertEqual(RedesignClarityScreen.Copy.auditTaken, "Taken 12 July")
        XCTAssertEqual(RedesignClarityScreen.Fixture.insights.map(\.line), [
            "Your attention is clearest before noon.",
            "Instagram takes the most from your evenings.",
            "Your mornings stay yours more often than your evenings.",
        ])
        XCTAssertEqual(RedesignClarityScreen.Fixture.insights.map(\.sub), [
            "18h 34m reclaimed before noon this month.",
            "11 of 14 evening sessions shield it.",
            "9 of 10 mornings ran to the end.",
        ])
        XCTAssertEqual(RedesignClarityScreen.Fixture.auditRows.map(\.key),
                       ["Most vulnerable", "Where it goes", "What matters"])
        XCTAssertEqual(RedesignClarityScreen.Fixture.auditRows.map(\.value),
                       ["Evenings, after 9", "Instagram, TikTok", "Writing, the early hours"])
        // `:1508` derives the count from the same two tables the rows use.
        XCTAssertEqual(
            "\(HabitsFixture.markedHabits.count) of \(HabitsFixture.habits.count) today",
            RedesignClarityScreen.Copy.habitsCount)
    }

    /// `clarHabitsUnset` — `Tithe Tabs.dc.html:567`, `:568`, and `:1507`'s
    /// EMPTY count string. The unset card carries no number and no footnote.
    func testClarHabitsUnsetCopyIsByteIdenticalToTheMarkupAndCarriesNoCount() {
        XCTAssertEqual(RedesignClarityScreen.Copy.habitsUnsetLine,
                       "Three questions, and Tithe proposes a few. You keep what fits.")
        XCTAssertEqual(RedesignClarityScreen.Copy.habitsUnsetLink, "Take the values quiz")
        // 03-PRIMITIVES §5 applied to a header: `:1507` computes '' for the
        // count when unset. Never "0", never "Not set up".
        XCTAssertFalse(RedesignClarityScreen.showsHabitsCount(.unset),
                       "the unset card renders no trailing count at all")
        XCTAssertTrue(RedesignClarityScreen.showsHabitsCount(.chosen))
        XCTAssertFalse(RedesignClarityScreen.showsHabitsFootnote(.unset),
                       "and no footnote — that sentence belongs to a card with habits in it")
        XCTAssertTrue(RedesignClarityScreen.showsHabitsFootnote(.chosen))
    }

    /// The house copy law over every Phase 9a string at once. Banned words,
    /// "window", em dash, exclamation point, middle dot, emoji.
    func testEveryPhaseNineAStringObeysTheCopyLaw() {
        let banned = ["failure", "punishment", "fine", "streak", "discipline", "guilt", "owed", "window"]
        for raw in Self.allStrings {
            let text = raw.replacingOccurrences(of: "\n", with: " ")
            for word in banned {
                XCTAssertFalse(text.lowercased().contains(word),
                               "\"\(text)\" carries a banned word: \(word)")
            }
            XCTAssertFalse(text.contains("—"), "no em dash: \(text)")
            XCTAssertFalse(text.contains("!"), "no exclamation point: \(text)")
            XCTAssertFalse(text.contains("·"), "no middle-dot separator: \(text)")
            XCTAssertFalse(text.unicodeScalars.contains { $0.properties.isEmoji && $0.value > 0x238C },
                           "no emoji: \(text)")
        }
        XCTAssertGreaterThan(Self.allStrings.count, 70,
                             "a sweep that scans almost nothing passes for the wrong reason")
    }

    // =====================================================================
    // MARK: - 2 · The DEBUG router
    // =====================================================================

    /// Every one of the eleven resolves to its own arm, and the nodes that
    /// still belong to a LATER dispatch resolve to `.notYetRebuilt` — so this
    /// pin fails both if an arm is deleted and if a half-built screen is wired
    /// up ahead of its round.
    ///
    /// ⚠️ 2026-09-07 (Phase 9b, first dispatch). `secondHalfNodes` was eleven
    /// when this pin was written and is now four: the seven view-state and
    /// bound nodes are BUILT, and `WorthyHabitsPhase9bPinTests` holds them.
    /// The list shrinking is the intended change; this pin still fails if any
    /// of the four remaining is wired ahead of its round.
    func testTheElevenPhaseNineANodesResolveAndTheOtherElevenDoNotYet() {
        let built: [String: DebugScreenRouter.Resolution] = [
            "clarHabits": .clarHabits,
            "clarHabitsUnset": .clarHabitsUnset,
            "habQuizValues": .habQuizValues,
            "habQuizWeighs": .habQuizWeighs,
            "habQuizPace": .habQuizPace,
            "habQuizUnanswered": .habQuizUnanswered,
            "habProposal": .habProposal,
            "habView": .habView,
            "habNone": .habNone,
            "habAdd": .habAdd,
            "habCustom": .habCustom,
        ]
        XCTAssertEqual(built.count, 11)
        for (node, expected) in built {
            XCTAssertEqual(DebugScreenRouter.resolve(node), expected,
                           "\(node) must resolve to its own arm")
        }
        for node in Self.secondHalfNodes {
            XCTAssertEqual(DebugScreenRouter.resolve(node), .notYetRebuilt(nodeId: node),
                           "\(node) is the second dispatch and must not be silently wired")
        }
        XCTAssertEqual(built.count + Self.phase9bBuiltNodes.count
                        + Self.sessionEndNodes.count + Self.secondHalfNodes.count, 22,
                       "09-worthy-habits.md names twenty-two nodes")
    }

    /// The fixture each node is rendered with, as `Tithe Prototype.dc.html
    /// :799-806` sets it. The router chooses the fixture; this pin is what
    /// stops the choice drifting while every string above still passes.
    func testEachHabitsNodeCarriesTheFixtureTheMarkupShows() {
        // `:806` — `habQuizUnanswered` is `quiz values` with `selection:'none'`.
        XCTAssertNotEqual(RedesignHabitsScreen.Screen.quizValues(selection: .some),
                          RedesignHabitsScreen.Screen.quizValues(selection: .none))
        // `:410-411` — the initial `sel` is health + creative (0 and 4), and
        // the initial `weighs` is money + time (3 and 4).
        XCTAssertEqual(HabitsFixture.selectedCategories, [0, 4])
        XCTAssertEqual(HabitsFixture.selectedWeighs, [3, 4])
        // `:412` — the initial pace is `moderate`, the middle row.
        XCTAssertEqual(HabitsFixture.selectedPace, 1)
        XCTAssertEqual(HabitsFixture.paces[HabitsFixture.selectedPace].name, "Moderate")
        // `:415` — the initial `done` map is walk + write, which is what makes
        // `habView` read "2 of 5" and `habNone` "0 of 5".
        XCTAssertEqual(HabitsFixture.markedHabits, ["walk", "write"])
        XCTAssertEqual(RedesignHabitsScreen.doneSet(.some).count, 2)
        // `:503` — the quiz rail is 33 / 66 / 100 percent and is absent off the
        // quiz entirely.
        XCTAssertEqual(RedesignHabitsScreen.quizProgress(for: .quizValues(selection: .some)), 0.33)
        XCTAssertEqual(RedesignHabitsScreen.quizProgress(for: .quizWeighs), 0.66)
        XCTAssertEqual(RedesignHabitsScreen.quizProgress(for: .quizPace), 1.00)
        XCTAssertNil(RedesignHabitsScreen.quizProgress(for: .proposal))
        XCTAssertNil(RedesignHabitsScreen.quizProgress(for: .habits(marked: .some)))
        // `:1309-1310` — both Clarity nodes carry `clarityFocus:'habits'`, and
        // `:1093`'s scroll is `offsetTop - 18`.
        XCTAssertEqual(RedesignClarityScreen.habitsFocusInset, 18)
    }

    // =====================================================================
    // MARK: - 3 · Section acceptance (`09-worthy-habits.md`)
    // =====================================================================

    /// ACCEPTANCE 1 — "All 22 nodes reachable through the DEBUG router and
    /// diffed against their reference PNGs."
    ///
    /// HALF-SATISFIED, and pinned as a half: this round reaches eleven. The
    /// router half is `testTheElevenPhaseNineANodesResolveAndTheOtherElevenDoNotYet`;
    /// the diff half is a picture and lives in `phase9a-report.md`, which
    /// records eleven numbers, nine of them inside their gate. What this pin
    /// holds is that the eleven are ONE ROUTER ENUM AWAY from reachable and
    /// that the node ids are spelled the way the section spells them — the
    /// failure mode a screenshot cannot catch.
    func testAcceptanceOneTheElevenNodeIdsAreSpelledTheWayTheSectionSpellsThem() {
        for node in Self.phase9aNodes {
            XCTAssertNotNil(DebugScreenRouter.ScreenNode(rawValue: node),
                            "\(node) is not a router node id")
        }
        XCTAssertEqual(Self.phase9aNodes.count, 11)
        XCTAssertEqual(Set(Self.phase9aNodes).count, 11, "no duplicate node ids")
    }

    /// ACCEPTANCE 2 — "Primary CTAs at 58pt; the copy in every screen
    /// byte-identical to `WORTHY_HABITS.md`."
    ///
    /// The 58 is the Sept 2026 CTA normalization the section's own
    /// reconciliation §1 says GOVERNS over `WORTHY_HABITS.md`'s 56/48, and the
    /// markup agrees (`Tithe Habits.dc.html:166`, `:267`, `:333` all
    /// `height:58px`). The copy half is §1 above, eleven pins.
    func testAcceptanceTwoEveryPrimaryPillIsFiftyEightPointsIncludingTheInertOne() {
        XCTAssertEqual(TithePillButton.Metrics.height, 58)
        XCTAssertEqual(TitheLayout.ctaHeight, 58)
        // The inert CTA is a STYLE, not a shorter button: `.gated` must not
        // change the pill's geometry, only its fill and its ink.
        XCTAssertEqual(TithePillButton.Metrics.borderWidth(for: .gated), 0)
        XCTAssertEqual(TithePillButton.Metrics.borderWidth(for: .primary), 0)
        // `:167` — the quiet "Retake" secondary is 48 on THIS screen, which is
        // the file's own value and is what the reference shows. Reported: the
        // section's reconciliation §1 says quiet secondaries are 44 elsewhere.
        XCTAssertEqual(RedesignHabitsScreen.Metrics.quietButtonHeight, 48)
    }

    /// ACCEPTANCE 3 — "`habEmpty` and `habUnreadable` read differently and
    /// neither shows a zero-filled count."
    ///
    /// ⚠️ 2026-09-07 (Phase 9b). Both screens are now BUILT, so the half this
    /// pin used to hold ("still unbuilt") is gone and the acceptance line
    /// itself is testable. It is held in full by
    /// `WorthyHabitsPhase9bPinTests.testAcceptanceThreeEmptyAndUnreadableAreDifferentScreens`;
    /// what stays here is the half that always belonged to this round — that
    /// `habNone`'s zero count is rendered in the ordinary treatment and that
    /// the unset Clarity card renders no count at all.
    func testAcceptanceThreeHabEmptyAndHabUnreadableBelongToTheSecondDispatch() {
        XCTAssertEqual(DebugScreenRouter.resolve("habEmpty"), .habEmpty)
        XCTAssertEqual(DebugScreenRouter.resolve("habUnreadable"), .habUnreadable)
        // The zero-filled-count half IS testable now, on the node that has a
        // zero count: `habNone` reads "0 of 5" in the ordinary treatment and
        // adds nothing. `clarHabitsUnset` renders no count at all.
        XCTAssertTrue(RedesignHabitsScreen.doneSet(.none).isEmpty)
        XCTAssertFalse(RedesignClarityScreen.showsHabitsCount(.unset))
    }

    /// ACCEPTANCE 4 — "`habQuizUnanswered` has an inert CTA plus the footnote,
    /// and cannot be advanced."
    ///
    /// `Tithe Habits.dc.html:499-501` — a blocked quiz CTA is `cellBgAlt` /
    /// `inkQuiet` / `cursor:default`, and `:511-512` puts the footnote under
    /// it. Inert is its own STYLE here, not `enabled:false` on the primary.
    ///
    /// RE-POINTED 2026-09-20 (U-9 CORRECTION, same-day coordinator redraw): this used to assert
    /// `.gated`'s fill was NEVER a disabled `.primary`'s fill ("a different picture"), because
    /// the primitive's disabled path used to dim the skye fill instead. That first U-9 drawing
    /// computed to ~2.4-2.7:1 (dark ink over its own dimmed fill), short of AA, and was
    /// withdrawn — a disabled `.primary`/`.cream` pill now takes `.gated`'s own look exactly
    /// (`TithePillButton.swift`), so the two ARE now the same picture, on purpose. Flipped to
    /// `XCTAssertEqual`, not silently dropped.
    func testAcceptanceFourTheUnansweredQuizHasAnInertCtaAndCannotAdvance() {
        XCTAssertTrue(RedesignHabitsScreen.isGated(.quizValues(selection: .none)),
                      "no chip chosen means the CTA is inert")
        XCTAssertFalse(RedesignHabitsScreen.isGated(.quizValues(selection: .some)))
        XCTAssertEqual(RedesignHabitsScreen.footnote(for: .quizValues(selection: .none)),
                       "Choose at least one to continue.")
        XCTAssertNil(RedesignHabitsScreen.footnote(for: .quizValues(selection: .some)),
                     "the answered quiz carries no footnote at all")
        // `:499-500` — the inert pill's own fill and ink rungs.
        XCTAssertEqual(TitheDark.inkQuietAlpha, 0.55, accuracy: 0.0001)
        XCTAssertEqual(TithePillButton.Metrics.fill(for: .gated, enabled: false),
                       TitheDark.habitCellAlt,
                       "an inert CTA is cellBgAlt (ink @ 0.10), never a dimmed skye")
        XCTAssertEqual(TithePillButton.Metrics.fill(for: .gated, enabled: false),
                       TithePillButton.Metrics.fill(for: .primary, enabled: false),
                       "U-9 correction: a disabled primary pill now takes .gated's own fill — one disabled look, not two")
    }

    /// ACCEPTANCE 5 — "`habCustom` accepts 60 characters, files under one of
    /// the seven categories, and its CTA stays inert until something is
    /// written."
    func testAcceptanceFiveTheCustomFieldTakesSixtyCharsFilesUnderACategoryAndGatesItsCta() {
        XCTAssertEqual(RedesignHabitsScreen.Copy.customCharacterLimit, 60)
        XCTAssertEqual(HabitsFixture.categories.count, 7,
                       "\"Where it belongs\" offers exactly the seven CATS rows")
        // `:489` — `customCatChosen` defaults to the first category, so the
        // screen is never filed under nothing.
        XCTAssertEqual(HabitsFixture.categories.first, "Health & Movement")
        // `:494-497` — inert while the field is empty, which on this node it is.
        XCTAssertTrue(RedesignHabitsScreen.isGated(.custom))
        XCTAssertEqual(RedesignHabitsScreen.Copy.customPlaceholder, "Take a 10-minute walk")
        XCTAssertTrue(RedesignHabitsScreen.Copy.customPlaceholder.count
                        <= RedesignHabitsScreen.Copy.customCharacterLimit,
                      "the placeholder must itself be an admissible entry")
    }

    /// ACCEPTANCE 6 — "No streak, badge, celebration, or notification nag
    /// anywhere in the feature." Held as a SOURCE SCAN over the two Phase 9a
    /// files plus the Clarity card, because the failure it guards against is a
    /// word or a colour appearing later, not a value changing.
    func testAcceptanceSixNoStreakBadgeCelebrationOrNagInTheHabitsSource() throws {
        let sources = try Self.phase9aSources()
        XCTAssertEqual(sources.count, 3, "three Phase 9a source files, all found")
        let forbidden = ["streak", "badge", "confetti", "celebrat", "congrat", "great job",
                         "well done", "nice work", "keep it up", "don't break", "reminder",
                         "nag", "trophy", "achievement"]
        for (path, text) in sources {
            let lower = text.lowercased()
            for word in forbidden {
                XCTAssertFalse(lower.contains(word),
                               "\(path) mentions \"\(word)\" — acceptance 6 forbids it")
            }
        }
    }

    /// ACCEPTANCE 7 — "Bound sessions hold the shield only past the scheduled
    /// end, and 'End now instead' runs the ordinary early-exit chain."
    ///
    /// SECOND HALF, SKIPPED BY NAME: every node it describes (`habBind`,
    /// `habViewBound`, `clarHabitsBound`, `homeActiveBound`, `habHold`,
    /// `habHoldClear`, `habLifted`) is in the second dispatch. Pinned only as
    /// "not built, and not half-built": nothing in this round's source binds a
    /// habit to a session or offers to end one.
    ///
    /// ⚠️ 2026-09-07 (Phase 9b, both dispatches). Every node this pin used to
    /// list as unbuilt IS built, so `secondHalfNodes` is empty and the loop
    /// below is vacuous by design — the acceptance line itself is now held by
    /// `WorthyHabitsSessionEndPinTests`. What survives here, and is the half
    /// that never depended on the round, is the BOUNDARY scan under it.
    func testAcceptanceSevenTheBoundFlowIsNotBuiltAndNothingHereTouchesTheSessionEngine() throws {
        for node in Self.secondHalfNodes {
            XCTAssertEqual(DebugScreenRouter.resolve(node), .notYetRebuilt(nodeId: node),
                           "\(node) is the session-ending half and belongs to the next dispatch")
        }
        // The invitation row exists and is exactly that — an invitation.
        XCTAssertEqual(RedesignHabitsScreen.Copy.inviteTitle, "Put them in the terms")
        XCTAssertEqual(RedesignHabitsScreen.Copy.inviteLine,
                       "Optional. The shield holds until they're marked.")
        // BOUNDARY. `09-worthy-habits.md`'s third law and the house money-path
        // gate: nothing in this round reads a service or an engine.
        let engines = ["HabitsService", "SessionEngine", "ShieldService", "Firestore",
                       "Dwolla", "Plaid", "StoreKit", "@EnvironmentObject", "@StateObject"]
        for (path, text) in try Self.phase9aSources() {
            for symbol in engines {
                XCTAssertFalse(text.contains(symbol),
                               "\(path) references \(symbol) — Phase 9a is router-only visual")
            }
        }
    }

    /// ACCEPTANCE 8 — "Engineering brings a real number for the shield-hold
    /// ceiling (`WORTHY_HABITS.md §8`) before the bound flow ships."
    ///
    /// ⚠️ 2026-09-07 (Phase 9b). This pin used to assert that NO file carried
    /// the ceiling, because the hold screen did not exist. It does now, and
    /// FD-5's line is on it, so the assertion that survives is the one that was
    /// always the point: the ceiling is a COPY constant with FD-5's own number,
    /// minted nowhere else and computed by nothing. The full statement of it is
    /// `WorthyHabitsSessionEndPinTests.testFDFiveTheCeilingLineIsStatedOnceAndOnlyWhileTheShieldHolds`.
    func testAcceptanceEightTheHoldCeilingIsSettledAtTenMinutesAndNotMintedHere() throws {
        XCTAssertEqual(RedesignHabitsScreen.Copy.holdCeilingLine,
                       "The shield lifts in 10 minutes either way.")
        for (path, text) in try Self.phase9aSources() {
            XCTAssertFalse(text.contains("holdCeiling ="),
                           "\(path) mints a hold ceiling constant; 07-DECISIONS §5 owns that number")
        }
        XCTAssertEqual(DebugScreenRouter.resolve("habHold"), .habHold)
    }

    // =====================================================================
    // MARK: - 4 · `HabitsFlexColumn` and the `caption13` line box
    // =====================================================================

    /// The mechanism this section turns on. A fixed-height column that is
    /// SHORTER than its content gives the space back out of the tagged spacers
    /// and NEVER out of the content — which is what CSS does to a
    /// `flex-shrink:1` empty div beside `min-height:auto` text, and what
    /// `reference/habView.png` shows (five spacers 86pt -> ≈21.5, habit-row
    /// pitch unchanged at 68pt).
    func testAFixedHeightColumnShrinksItsSpacersAndNeverItsContent() {
        let roles: [HabitsFlexRole] = [
            .content, .spacer(10), .content, .spacer(26), .content, .spacer(20), .content, .auto,
        ]
        let natural: [CGFloat] = [40, 10, 22, 26, 300, 20, 60, 0]   // content 422, spacers 56
        XCTAssertEqual(natural.reduce(0, +), 478)

        // 1 · Overflow by 28pt: the spacers give back 28 of their 56, halving
        // them, and every content row keeps its own height exactly.
        let tight = HabitsFlexColumn.resolvedHeights(roles: roles, natural: natural,
                                                     containerHeight: 450)
        XCTAssertEqual(tight[0], 40); XCTAssertEqual(tight[2], 22)
        XCTAssertEqual(tight[4], 300); XCTAssertEqual(tight[6], 60)
        XCTAssertEqual(tight[1], 5, accuracy: 0.0001)
        XCTAssertEqual(tight[3], 13, accuracy: 0.0001)
        XCTAssertEqual(tight[5], 10, accuracy: 0.0001)
        XCTAssertEqual(tight.reduce(0, +), 450, accuracy: 0.0001)

        // 2 · Overflow deeper than the spacers can absorb: they floor at 0 and
        // the content still does not shrink. A column can overflow; it may not
        // clip its own words to fit.
        let crushed = HabitsFlexColumn.resolvedHeights(roles: roles, natural: natural,
                                                       containerHeight: 300)
        XCTAssertEqual(crushed[1], 0); XCTAssertEqual(crushed[3], 0); XCTAssertEqual(crushed[5], 0)
        XCTAssertEqual(crushed[4], 300, "the tallest content block is untouched")
        XCTAssertEqual(crushed.reduce(0, +), 422, accuracy: 0.0001)

        // 3 · Free space: spacers keep their DECLARED value and the whole slack
        // goes to the `margin-top:auto` item — `VStack { … Spacer() }`.
        let loose = HabitsFlexColumn.resolvedHeights(roles: roles, natural: natural,
                                                     containerHeight: 600)
        XCTAssertEqual(loose[1], 10); XCTAssertEqual(loose[3], 26); XCTAssertEqual(loose[5], 20)
        XCTAssertEqual(loose[7], 122, accuracy: 0.0001)
        XCTAssertEqual(loose.reduce(0, +), 600, accuracy: 0.0001)

        // 4 · The `auto` item takes NOTHING when the column overflows — CSS
        // gives `margin-top:auto` no negative free space.
        XCTAssertEqual(tight[7], 0)
        XCTAssertEqual(crushed[7], 0)
    }

    /// `Tithe Habits.dc.html:149` (`font-size:13px;line-height:1.4`) and
    /// `:326` (the Add/Added pill, same rung at Medium). 02-TOKENS §3 has no
    /// 13pt row at all — a reported table gap. Pinned on the numbers because
    /// sharing `subtitleSmall`'s 14 would make every one of those boxes 1.4pt
    /// too tall, which is the kind of error that only shows up as a diff
    /// percentage three screens later.
    func testTheCaptionThirteenLineBoxIsThirteenTimesOnePointFour() {
        XCTAssertEqual(TitheTypography.LineBox.caption13.size, 13)
        XCTAssertEqual(TitheTypography.LineBox.caption13.lineHeight, 1.40, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.LineBox.caption13.face, TitheTypography.Face.roman)
        // Distinct from the rung it would otherwise have been rounded into.
        XCTAssertEqual(TitheTypography.LineBox.subtitleSmall.size, 14)
        XCTAssertEqual(TitheTypography.LineBox.subtitleSmall.lineHeight, 1.40, accuracy: 0.0001)
        XCTAssertNotEqual(TitheTypography.LineBox.caption13.size,
                          TitheTypography.LineBox.subtitleSmall.size)
    }

    // =====================================================================
    // MARK: - 5 · The three laws
    // =====================================================================

    /// LAW 1 — "Attested, never verified." The sentence is present verbatim on
    /// both surfaces that list habits, and no habit count is anywhere near a
    /// reclaimed-time or redirect figure: the Clarity card's own figure
    /// ("186h 40m reclaimed all time") is computed from the record, and the
    /// habit count is a different string on a different row.
    func testLawOneHabitsAreAttestedAndNeverFoldIntoAVerifiedFigure() {
        XCTAssertEqual(RedesignHabitsScreen.Copy.habitsFootnote,
                       "Marked on your word. Never verified.")
        XCTAssertEqual(RedesignClarityScreen.Copy.habitsFootnote,
                       RedesignHabitsScreen.Copy.habitsFootnote,
                       "one sentence, both surfaces")
        // The reclaimed figure and the habit count share no derivation.
        XCTAssertEqual(RedesignClarityScreen.Copy.figure, "186h 40m")
        XCTAssertEqual(RedesignClarityScreen.Copy.figureCaption, "reclaimed all time")
        XCTAssertFalse(RedesignClarityScreen.Copy.habitsCount.contains("h "),
                       "the habit count is a count, never a duration")
        XCTAssertFalse(RedesignClarityScreen.Copy.habitsCount.contains("$"))
        for stat in RedesignClarityScreen.Fixture.stats {
            XCTAssertFalse(stat.label.lowercased().contains("habit"),
                           "no stat tile is fed by habit marks")
        }
        for insight in RedesignClarityScreen.Fixture.insights {
            XCTAssertFalse(insight.sub.lowercased().contains("habit"),
                           "no insight figure is fed by habit marks")
        }
    }

    /// LAW 2 — "No streaks, badges, celebration, or nagging. `habAll`
    /// ('5 of 5') is QUIETER than `habNone` ('0 of 5'), not louder. There is no
    /// success state and no negative state — no red on an unmarked habit,
    /// ever."
    ///
    /// Held two ways. Structurally: all three marked-states are ONE view under
    /// one prop, so no state can gain a treatment the others lack. Chromatically:
    /// a source scan of the Phase 9a files for the whole warning/success
    /// palette — the rule is about a colour that has not been added yet.
    func testLawTwoTheCountStatesAreOneViewAndCarryNoRedNoGreenAndNoTint() throws {
        // One view, three counts. `marked` changes the done set and nothing else.
        XCTAssertEqual(RedesignHabitsScreen.Screen.habits(marked: .none),
                       RedesignHabitsScreen.Screen.habits(marked: .none))
        XCTAssertNotEqual(RedesignHabitsScreen.Screen.habits(marked: .none),
                          RedesignHabitsScreen.Screen.habits(marked: .all))
        XCTAssertEqual(RedesignHabitsScreen.doneSet(.all).count, 5)
        XCTAssertEqual(RedesignHabitsScreen.doneSet(.none).count, 0)

        // A MARKED row RECEDES (`:148`, ink 0.62) instead of lighting up: the
        // completed state is dimmer than the outstanding one, which is the
        // whole of "quieter, not louder" expressed in a number.
        XCTAssertLessThan(TitheDark.inkFaintestAlpha, 1.0)
        XCTAssertEqual(TitheDark.inkFaintestAlpha, 0.62, accuracy: 0.0001)

        let forbidden = ["rouge", "TitheColors.red", "Color.red", "Color.green",
                         "success", "danger", "warning", "alert", ".orange", ".yellow"]
        for (path, text) in try Self.phase9aSources() {
            for token in forbidden {
                XCTAssertFalse(text.contains(token),
                               "\(path) uses \(token) — law 2 forbids a success or failure tint")
            }
        }
    }

    /// LAW 3 — "Binding changes only when the shield lifts. Not the amount, not
    /// the path, not the app list, not the schedule."
    ///
    /// A source scan for the four things this half must not offer to change,
    /// plus the ordering law the package carries everywhere else: if a path
    /// list ever appears on a Habits surface it is Future -> Fitness ->
    /// Philanthropy, and right now none appears at all.
    func testLawThreeNothingHereChangesAnAmountAPathAnAppListOrASchedule() throws {
        // ⚠️ 2026-09-07 (Phase 9b). "End now instead" was on this list, which
        // was right while the bound flow was unbuilt: nothing in Phase 9a had
        // any business offering to end a session. It is now the SANCTIONED
        // escape hatch on `habHold` — `09-worthy-habits.md`'s third law names
        // it as the escape hatch, and `WORTHY_HABITS.md §6.20` says ending
        // that way "is not a failure and costs nothing beyond the terms the
        // member already set". It moved from forbidden to REQUIRED, and
        // `WorthyHabitsSessionEndPinTests` is where it is required.
        let forbidden = ["Change the amount", "Change your amount", "Edit the terms",
                         "Change the path", "Choose a path", "Edit apps", "Change apps",
                         "Edit the schedule", "Change the schedule"]
        for (path, text) in try Self.phase9aSources() {
            for phrase in forbidden {
                XCTAssertFalse(text.contains(phrase),
                               "\(path) offers \"\(phrase)\" — law 3 forbids it outside a lift")
            }
        }
        // The path list DOES appear on the two Clarity nodes — it is Phase 8's
        // "Where it went" split row, which `clarHabits` scrolls past rather
        // than removes. So the pin is the ORDERING law, not absence:
        // Future -> Fitness -> Philanthropy, equal peers, never reordered.
        XCTAssertEqual(RedesignClarityScreen.Fixture.splits.map(\.label),
                       ["Future", "Fitness", "Philanthropy"])
        // The one thing this half DOES say about the terms is an invitation
        // whose own sentence states the bound behaviour and nothing else.
        XCTAssertTrue(RedesignHabitsScreen.Copy.inviteLine.hasPrefix("Optional."),
                      "the terms row leads with Optional, never with a change")
    }

    // =====================================================================
    // MARK: - Sources for the scans, and the string census
    // =====================================================================

    /// The three files this round adds or extends, read off disk. Resolved
    /// upward from this test file's own path so the scan cannot silently find
    /// nothing (`XCTAssertEqual(sources.count, 3)` at every call site is the
    /// guard, and a missing file throws rather than returning empty).
    ///
    /// COMMENTS ARE STRIPPED. These files document the very laws the scans
    /// enforce — `HabitsScreens.swift`'s header names "streaks", "celebration"
    /// and `HabitsService` in the sentences that say it does not use them — so
    /// a raw-text scan would fail on its own explanation. What the pins hold is
    /// that no such symbol appears in the CODE.
    private static func phase9aSources() throws -> [(String, String)] {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()      // TitheTests
            .deletingLastPathComponent()      // repo root
        let relative = [
            "Tithe/Screens/Redesign/HabitsScreens.swift",
            "Tithe/Components/Redesign/HabitsContentBlocks.swift",
            "Tithe/Screens/Redesign/ClarityScreen.swift",
        ]
        return try relative.map { path in
            let raw = try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
            return (path, Self.strippingComments(raw))
        }
    }

    /// `HabitsScreens.swift`'s CODE, comments stripped — the one source the copy test's
    /// absence pins read (2026-09-16, FD-85). A string this file no longer carries cannot be
    /// asserted through its symbol, because the symbol is gone and the test would not
    /// compile; the pin that named it is re-cited here as "neither the constant nor its
    /// sentence is in the code", which is the same pin pointed the other way.
    ///
    /// Comments are stripped for the reason the other scans strip them: the cuts are
    /// documented at their old sites, in prose that quotes the cut sentence verbatim, and a
    /// raw scan would fail on the explanation of its own finding.
    static func habitsScreenCode() throws -> String {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()      // TitheTests
            .deletingLastPathComponent()      // repo root
        let path = root.appendingPathComponent("Tithe/Screens/Redesign/HabitsScreens.swift")
        let code = Self.strippingComments(try String(contentsOf: path, encoding: .utf8))
        // A stripper that ate the file would pass every absence pin below for the wrong
        // reason. `testTheCommentStripperKeepsCodeAndDropsProse` pins the stripper itself;
        // this is the floor at the call site.
        XCTAssertGreaterThan(code.count, 20_000, "HabitsScreens.swift stripped implausibly small")
        XCTAssertTrue(code.contains("private var habitsColumn: some View {"),
                      "the scan is reading the screen file it thinks it is")
        return code
    }

    /// Drops `//` line comments and `/* … */` blocks, leaving string literals
    /// intact — a `//` inside a quoted string is not a comment. Deliberately
    /// simple: these three files contain no regex literal and no escaped quote,
    /// which `testTheCommentStripperKeepsCodeAndDropsProse` checks by example.
    static func strippingComments(_ source: String) -> String {
        var out = "", inString = false, inLine = false, inBlock = false
        var i = source.startIndex
        while i < source.endIndex {
            let c = source[i]
            let next = source.index(after: i) < source.endIndex ? source[source.index(after: i)] : nil
            if inLine {
                if c == "\n" { inLine = false; out.append(c) }
            } else if inBlock {
                if c == "*", next == "/" { inBlock = false; i = source.index(after: i) }
            } else if inString {
                out.append(c)
                if c == "\\", next != nil { out.append(next!); i = source.index(after: i) }
                else if c == "\"" { inString = false }
            } else if c == "/", next == "/" {
                inLine = true; i = source.index(after: i)
            } else if c == "/", next == "*" {
                inBlock = true; i = source.index(after: i)
            } else {
                out.append(c)
                if c == "\"" { inString = true }
            }
            i = source.index(after: i)
        }
        return out
    }

    /// The stripper is load-bearing for four scans, so it gets its own pin: a
    /// scan that quietly stripped everything would pass all four for the wrong
    /// reason.
    func testTheCommentStripperKeepsCodeAndDropsProse() throws {
        let sample = """
        // streak in a line comment
        let kept = "streak in a string"
        /* streak in a block */
        let also = 1 // trailing streak
        let url = "https://example.test/path" + kept
        """
        let stripped = Self.strippingComments(sample)
        XCTAssertTrue(stripped.contains("let kept = \"streak in a string\""))
        XCTAssertTrue(stripped.contains("let also = 1"))
        XCTAssertEqual(stripped.components(separatedBy: "streak").count - 1, 1,
                       "exactly the one occurrence inside the string literal survives")
        // A `//` INSIDE a string literal is not a comment. This line is the one
        // the M28 mutant found: a stripper that never enters string mode passes
        // every assertion above and silently eats the rest of this line, so the
        // pin was strengthened rather than the mutant swapped.
        XCTAssertTrue(stripped.contains("\"https://example.test/path\" + kept"),
                      "a URL in a string literal must survive intact")
        // And it does not eat the file: the real sources keep their symbols.
        for (path, text) in try Self.phase9aSources() {
            XCTAssertTrue(text.contains("struct ") || text.contains("enum "),
                          "\(path) was stripped to nothing — the scans would pass vacuously")
            XCTAssertGreaterThan(text.count, 2_000, "\(path) stripped implausibly small")
        }
    }

    private static let phase9aNodes = [
        "clarHabits", "clarHabitsUnset", "habQuizValues", "habQuizWeighs", "habQuizPace",
        "habQuizUnanswered", "habProposal", "habView", "habNone", "habAdd", "habCustom",
    ]

    /// Phase 9b's first dispatch — built 2026-09-07, pinned by
    /// `WorthyHabitsPhase9bPinTests`.
    static let phase9bBuiltNodes = [
        "habAll", "habEmpty", "habUnreadable", "habViewLight",
        "habBind", "habViewBound", "clarHabitsBound",
    ]

    /// What is still unbuilt. EMPTY after Phase 9b's second dispatch — all
    /// twenty-two of `09-worthy-habits.md`'s nodes are on the router. Kept as
    /// a constant rather than deleted so the pins below still read as the
    /// arithmetic they are, and so a node added to the section without a
    /// screen has somewhere to be listed.
    static let secondHalfNodes: [String] = []

    /// Phase 9b's second dispatch — the session-ending half, pinned by
    /// `WorthyHabitsSessionEndPinTests`.
    static let sessionEndNodes = [
        "homeActiveBound", "habHold", "habHoldClear", "habLifted",
    ]

    private static let allStrings: [String] = {
        typealias H = RedesignHabitsScreen.Copy
        typealias C = RedesignClarityScreen.Copy
        var out: [String] = [
            H.quizEyebrow, H.stepOne, H.stepTwo, H.stepThree,
            H.valuesHeadline, H.valuesSub, H.weighsHeadline, H.weighsSub,
            H.paceHeadline, H.continueCta, H.gatedFootnote,
            H.proposalEyebrow, H.proposalHeadline, H.proposalCta,
            H.proposalFootnote, H.swap,
            H.habitsTitle, H.markedToday, H.habitsFootnote,
            H.addHabit, H.retake, H.inviteTitle, H.inviteLine,
            H.libraryTitle, H.librarySub, H.writeYourOwn, H.writeYourOwnLine,
            H.done, H.add, H.added,
            H.customHeadline, H.customSub, H.customPlaceholder,
            H.customNote, H.customRemaining, H.whereItBelongs, H.customCta,
            C.habitsTitle, C.habitsCount, C.habitsFootnote, C.habitsLink,
            C.habitsUnsetLine, C.habitsUnsetLink,
            C.auditTitle, C.auditRetake, C.auditTaken,
        ]
        out += HabitsFixture.categories
        out += HabitsFixture.weighs
        out += HabitsFixture.paces.flatMap { [$0.name, $0.sub, $0.count] }
        out += HabitsFixture.proposals.map(\.label)
        out += HabitsFixture.habits.flatMap { [$0.label, $0.days] }
        out += HabitsFixture.library.flatMap { [$0.name] + $0.rows }
        out += RedesignClarityScreen.Fixture.insights.flatMap { [$0.line, $0.sub] }
        out += RedesignClarityScreen.Fixture.auditRows.flatMap { [$0.key, $0.value] }
        return out
    }()
}

// MARK: - WorthyHabitsPhase9bPinTests
//
// Redesign Phase 9b — the ELEVEN remaining nodes of
// `_claude_code/screens/09-worthy-habits.md`, in two dispatches.
//
//   first  (2026-09-07): habAll · habEmpty · habUnreadable · habViewLight
//                        habBind · habViewBound · clarHabitsBound
//   second (2026-09-07): homeActiveBound · habHold · habHoldClear · habLifted
//
// NOT ONE OF THESE IS A NEW SCREEN. Every one is a PROP on a view that already
// existed — `marked`, `mode`, `bound`, `habitsState`, `habitsBound` — which is
// how `09-worthy-habits.md` files them (its table has a Flow row, a States row
// and an "In the terms" row, and only the Flow row is screens). The pins below
// are written to hold that: several assert that two nodes are the SAME view,
// because the failure mode here is a fork, not a missing screen.
//
// Ground truth is the markup: `Tithe Habits.dc.html` for the habits nodes and
// `Tithe Tabs.dc.html` for `clarHabitsBound` / `homeActiveBound`. The ONE
// string that is not in the markup is FD-5's ceiling line, which
// `_claude_code/07-DECISIONS.md §5` settles and which carries its own pin and
// its own divergence note.
//
// NAMED MUTANTS — every pin here has one; each was applied, run, seen to FAIL
// its own pin, and the file restored diff-verified byte-identical. The list is
// in `phase9b-report.md` §Tests.
final class WorthyHabitsPhase9bPinTests: XCTestCase {

    private typealias H = RedesignHabitsScreen
    private typealias C = RedesignClarityScreen

    // =====================================================================
    // MARK: - 1 · The router
    // =====================================================================

    /// The seven first-dispatch nodes resolve to their own arms. Written as a
    /// map rather than a loop over ids so a deleted arm names itself.
    func testTheFirstDispatchNodesResolveToTheirOwnArms() {
        let built: [String: DebugScreenRouter.Resolution] = [
            "habAll": .habAll,
            "habEmpty": .habEmpty,
            "habUnreadable": .habUnreadable,
            "habViewLight": .habViewLight,
            "habBind": .habBind,
            "habViewBound": .habViewBound,
            "clarHabitsBound": .clarHabitsBound,
        ]
        XCTAssertEqual(built.count, 7)
        for (node, expected) in built {
            XCTAssertEqual(DebugScreenRouter.resolve(node), expected, "\(node) must resolve to its own arm")
        }
        XCTAssertEqual(Set(WorthyHabitsPinTests.phase9bBuiltNodes), Set(built.keys),
                       "the two lists of what this dispatch built must agree")
    }

    // =====================================================================
    // MARK: - 2 · Copy, byte-identical to the markup
    // =====================================================================

    /// `habAll` — `Tithe Prototype.dc.html:802` gives it `marked: 'all'` and
    /// NOTHING else. Asserted as an identity: `habAll` introduces no string of
    /// its own, which is the section's second law in its strongest form. There
    /// is no "all done" sentence, no badge and no celebration to assert,
    /// because there is none to write.
    func testHabAllIntroducesNoCopyOfItsOwn() {
        XCTAssertEqual(H.doneSet(.all).count, HabitsFixture.habits.count)
        XCTAssertEqual(H.doneSet(.all), Set(HabitsFixture.habits.map(\.id)))
        // Same screen, same strings, same treatment as `habNone` and `habView`.
        XCTAssertEqual(H.Copy.habitsTitle, "Your habits live here.")
        XCTAssertEqual(H.Copy.markedToday, "marked today")
        XCTAssertEqual(H.Copy.habitsFootnote, "Marked on your word. Never verified.")
        // `habAll` is NOT bound, so it still carries the invitation.
        XCTAssertTrue(H.showsInviteRow(bound: false))
    }

    /// `habEmpty` — `Tithe Habits.dc.html:273-278`.
    func testHabEmptyCopyIsByteIdenticalToTheMarkup() {
        XCTAssertEqual(H.Copy.emptyHeadline, "Nothing chosen yet.")
        XCTAssertEqual(H.Copy.emptySub, "The values quiz proposes a few. You keep what fits.")
        XCTAssertEqual(H.Copy.emptyCta, "Take the values quiz")
        XCTAssertEqual(H.Copy.emptyQuiet, "Choose from the library instead")
    }

    /// `habUnreadable` — `:284-288`.
    func testHabUnreadableCopyIsByteIdenticalToTheMarkup() {
        XCTAssertEqual(H.Copy.unreadableHeadline, "We can't read your habits right now.")
        XCTAssertEqual(H.Copy.unreadableSub, "Nothing is lost. It just can't be shown yet.")
        XCTAssertEqual(H.Copy.unreadableCta, "Try again")
    }

    /// `habBind` — `:172-200`, plus `:468-473`'s derived labels.
    func testHabBindCopyIsByteIdenticalToTheMarkup() {
        XCTAssertEqual(H.Copy.bindEyebrow, "Optional")
        XCTAssertEqual(H.Copy.bindHeadline, "Put your habits in the terms.")
        XCTAssertEqual(H.Copy.bindSub,
                       "The shield holds past the time until you've marked them. "
                       + "Your Tithe stays exactly as you set it.")
        XCTAssertEqual(H.Copy.bindToggleTitle, "Habits in the terms")
        XCTAssertEqual(H.Copy.bindHowItReads, "How it reads")
        XCTAssertEqual(H.Copy.bindStateOn, "On. Five habits, every session.")
        XCTAssertEqual(H.Copy.bindStateOff, "Off. Your Tithe holds the terms alone.")
        XCTAssertEqual(H.Copy.bindCtaOn, "Keep it on")
        XCTAssertEqual(H.Copy.bindCtaOff, "Leave it off")
    }

    /// `:474-479`, and the two embedded breaks. Asserted BOTH ways — the words
    /// with the break removed, and the literal with it in place — which is the
    /// treatment `problem` established and Phase 8 repeated. A break moved or
    /// dropped fails the second assertion; a WORD changed fails the first.
    ///
    /// COPY TEST, 2026-09-16 (`habits.md` row `bindFootnote`, a DEDUPE). `:200`'s footnote —
    /// "You can end a session early at any time. The terms you\nset still apply." — was CUT.
    /// It was the same sentence as `bindFacts[2]`, which this pin asserts by value about
    /// sixty points above where the footnote stood, so the member read one statement twice in
    /// one scroll. The fact row is the more precise of the two and is the survivor; the pin
    /// that named the footnote is re-cited here as an absence, in the same function as the
    /// row that replaced it, so the two can never drift apart.
    ///
    /// *** NAMED MUTANT (t1-bind-footnote) — putting the sentence back under the CTA in
    /// `bindColumn` as a literal: dies here. ***
    func testTheBindFactsAreTheFourRowsInTheMarkupsOrderWithTheReferencesOwnWraps() throws {
        let code = try WorthyHabitsPinTests.habitsScreenCode()
        XCTAssertFalse(code.contains("bindFootnote"),
                       "the bind footnote was deduped away; the constant does not come back")
        XCTAssertFalse(code.contains("You can end a session early at any time."),
                       "and neither does its sentence, by any other name")
        XCTAssertTrue(code.contains("\"The terms you set apply, the same as any early exit.\""),
                      "the survivor of the dedupe is the FACT ROW, and it is still drawn")
        let flat = H.Copy.bindFacts.map {
            ($0.key.replacingOccurrences(of: "\n", with: " "),
             $0.value.replacingOccurrences(of: "\n", with: " "))
        }
        XCTAssertEqual(flat.map(\.0),
                       ["During a session", "When the time ends", "If you end now", "What Tithe sees"])
        XCTAssertEqual(flat.map(\.1), [
            "Nothing changes. The apps you chose stay shielded.",
            "The shield holds until you've marked all five.",
            "The terms you set apply, the same as any early exit.",
            "Only that you marked them. It never checks the act.",
        ])
        XCTAssertEqual(H.Copy.bindFacts[0].value, "Nothing changes. The apps\nyou chose stay shielded.")
        XCTAssertEqual(H.Copy.bindFacts[1].key, "When the time\nends")
    }

    /// `:455` / `:468-473` — the opt-in screen renders in the OFF state, and
    /// every label on it follows the switch rather than being written twice.
    /// `WORTHY_HABITS.md §7` makes `habitsBound` default false, so OFF is what
    /// the member arrives to.
    func testTheBindSwitchIsOffOnThisNodeAndEveryLabelFollowsIt() {
        XCTAssertEqual(H.Copy.bindStateLabel(bound: false), H.Copy.bindStateOff)
        XCTAssertEqual(H.Copy.bindStateLabel(bound: true), H.Copy.bindStateOn)
        XCTAssertEqual(H.Copy.bindCta, H.Copy.bindCtaOff,
                       "the node the router renders is the OFF state")
        XCTAssertNotEqual(H.Copy.bindCtaOn, H.Copy.bindCtaOff)
    }

    /// The house copy law over every string this dispatch adds. Same sweep as
    /// Phase 9a's, over a different census.
    func testEveryPhaseNineBStringObeysTheCopyLaw() {
        let banned = ["failure", "punishment", "fine", "streak", "discipline", "guilt", "owed", "window"]
        for raw in Self.allStrings {
            let text = raw.replacingOccurrences(of: "\n", with: " ")
            for word in banned {
                XCTAssertFalse(text.lowercased().contains(word), "\"\(text)\" carries a banned word: \(word)")
            }
            XCTAssertFalse(text.contains("—"), "no em dash: \(text)")
            XCTAssertFalse(text.contains("!"), "no exclamation point: \(text)")
            XCTAssertFalse(text.contains("·"), "no middle-dot separator: \(text)")
            XCTAssertFalse(text.unicodeScalars.contains { $0.properties.isEmoji && $0.value > 0x238C },
                           "no emoji: \(text)")
        }
        // The feature's OWN voice constraints (`WORTHY_HABITS.md §6`), which
        // are narrower than the house list and are the ones a bound-session
        // screen is most likely to break.
        let neverSaid = ["incomplete", "failed", "you still owe", "requirement", "locked out", "you must"]
        for raw in Self.allStrings {
            for phrase in neverSaid {
                XCTAssertFalse(raw.lowercased().contains(phrase),
                               "\"\(raw)\" says \"\(phrase)\", which this feature never says")
            }
        }
        XCTAssertGreaterThan(Self.allStrings.count, 20,
                             "a sweep that scans almost nothing passes for the wrong reason")
    }

    // =====================================================================
    // MARK: - 3 · The states are states, not forks
    // =====================================================================

    /// ACCEPTANCE 3 — "`habEmpty` and `habUnreadable` read differently and
    /// neither shows a zero-filled count." Held in full now that both exist.
    func testAcceptanceThreeEmptyAndUnreadableAreDifferentScreens() {
        XCTAssertNotEqual(H.Screen.empty, H.Screen.unreadable)
        XCTAssertNotEqual(DebugScreenRouter.resolve("habEmpty"), DebugScreenRouter.resolve("habUnreadable"))
        // No string is shared between them — not the headline, not the sub,
        // not the CTA. `WORTHY_HABITS.md §7`: they "must never collapse into
        // one another".
        let empty: Set<String> = [H.Copy.emptyHeadline, H.Copy.emptySub, H.Copy.emptyCta, H.Copy.emptyQuiet]
        let unread: Set<String> = [H.Copy.unreadableHeadline, H.Copy.unreadableSub, H.Copy.unreadableCta]
        XCTAssertTrue(empty.isDisjoint(with: unread), "the two states share no sentence")
        // Neither is zero-filled: neither carries a count at all, and neither
        // mentions a number.
        for text in empty.union(unread) {
            XCTAssertFalse(text.contains("0"), "\"\(text)\" zero-fills a count")
        }
        // And there is no permission-denied state here — §7 says habits need
        // no system permission and one must not be invented.
        XCTAssertEqual(DebugScreenRouter.resolve("habPermission"),
                       .notYetRebuilt(nodeId: "habPermission"))
    }

    /// `habViewLight` is `habView` with `mode: .paper` (`Tithe Prototype.dc
    /// .html:800-801`) — the SAME `Screen` value, so the router cannot fork it
    /// by accident.
    ///
    /// 2026-09-07 DATED CORRECTION (M-6, whole-branch review). The first
    /// assertion here was
    /// `XCTAssertEqual(H.Screen.habits(marked: .some), H.Screen.habits(marked: .some))`
    /// — a TAUTOLOGY. `Screen` is an `Equatable` enum, so `case(a) == case(a)`
    /// is true by synthesis and no mutant can fail it: repointing
    /// `DebugScreenRouter`'s `habViewLight` arm to `.habits(marked: .all)`
    /// would draw five ticks instead of two and the pin stayed GREEN. The
    /// claim in the doc comment above is about the two ROUTER resolutions, so
    /// it is now held against them, in the falsifiable form
    /// `NodePairIdentityPinTests` already uses for its three pairs.
    func testHabViewLightIsHabViewOnThePaperThemeAndNotASecondScreen() throws {
        let router = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Debug/DebugScreenRouter.swift"))
        XCTAssertTrue(router.contains("RedesignHabitsScreen(screen: .habits(marked: .some))"),
                      "habView no longer resolves to .habits(marked: .some)")
        XCTAssertTrue(router.contains("RedesignHabitsScreen(screen: .habits(marked: .some), mode: .paper)"),
                      "habViewLight must be the SAME screen value as habView with mode: .paper — "
                      + "a different `marked:` here forks the node and draws the wrong tick count")
        XCTAssertEqual(router.components(separatedBy: "mode: .paper").count - 1, 1,
                       "exactly one node passes mode: .paper")
        XCTAssertEqual(H.Mode.paper.theme, HabitsTheme.paper)
        XCTAssertEqual(H.Mode.espresso.theme, HabitsTheme.espresso)
        XCTAssertNotEqual(HabitsTheme.paper, HabitsTheme.espresso)
        XCTAssertTrue(HabitsTheme.paper.isPaper)
        XCTAssertFalse(HabitsTheme.espresso.isPaper)
    }

    /// `:389-406`'s two theme blocks, rung by rung. The two grounds are NOT
    /// one ladder at two brightnesses: `inkFaint` is 0.70 / 0.68, `rail` is
    /// 0.30 / 0.28, `hair` 0 / 0.14 (espresso hairlines removed by the handoff, 2026-09-27) and `cellBg` 0.07 / 0.06, while
    /// `inkFaintest`, `inkQuiet` and `cellBgAlt` agree exactly. Pinned as the
    /// exact set that differs, so a later "tidy-up" cannot regularise them.
    func testTheTwoGroundsDifferExactlyWhereTheMarkupSaysTheyDo() {
        let e = HabitsTheme.espresso, p = HabitsTheme.paper
        // Shared by construction (`WORTHY_HABITS.md §4`: the accent and its
        // ink "are the same in both grounds").
        XCTAssertEqual(e.accent, p.accent)
        XCTAssertEqual(e.inkOnAccent, p.inkOnAccent)
        XCTAssertEqual(e.accent, TitheDark.blue)
        // The rungs that agree numerically across the two blocks.
        XCTAssertEqual(TitheDark.inkFaintestAlpha, 0.62, accuracy: 0.0001)
        XCTAssertEqual(TitheDark.inkQuietAlpha, 0.55, accuracy: 0.0001)
        XCTAssertEqual(e.inkFaintest, TitheDark.ink.opacity(TitheDark.inkFaintestAlpha))
        XCTAssertEqual(p.inkFaintest, TitheDark.paperInk.opacity(TitheDark.inkFaintestAlpha))
        // The rungs that do NOT.
        XCTAssertEqual(e.inkFaint, TitheDark.ink.opacity(0.70))
        XCTAssertEqual(p.inkFaint, TitheDark.paperInk.opacity(0.68))
        XCTAssertEqual(e.rail, TitheDark.ink.opacity(0.30))
        XCTAssertEqual(p.rail, TitheDark.paperInk.opacity(0.28))
        XCTAssertEqual(e.hair, TitheDark.ink.opacity(0))   // no hairlines on the dark ground (handoff, 2026-09-27, addendum 27; was 0.15)
        XCTAssertEqual(p.hair, TitheDark.paperInk.opacity(0.14))
        XCTAssertEqual(e.cellBg, TitheDark.ink.opacity(0.07))
        XCTAssertEqual(p.cellBg, TitheDark.paperInk.opacity(0.06))
        XCTAssertEqual(e.cellBgAlt, TitheDark.ink.opacity(0.10))
        XCTAssertEqual(p.cellBgAlt, TitheDark.paperInk.opacity(0.10))
        // The two grounds themselves.
        XCTAssertEqual(e.ground, TitheDark.ground)
        XCTAssertEqual(p.ground, TitheDark.paperGround)
        XCTAssertEqual(e.ink, TitheDark.ink)
        XCTAssertEqual(p.ink, TitheDark.paperInk)
    }

    /// `:166` draws the outline pill's border as `rail`, which is 0.30 on
    /// espresso and 0.28 on paper. `.outlineDark` — what this pill used before
    /// Phase 9b — is `TitheOpacity.light` (0.15) with a permanently CREAM ink,
    /// which rendered "Add a habit" INVISIBLE on the paper ground. This pin is
    /// that bug's tripwire.
    func testTheHabitsOutlinePillDrawsTheRailRungAndTheGroundsOwnInk() {
        XCTAssertEqual(HabitsTheme.espresso.outlinePill, .outlineHabits)
        XCTAssertEqual(HabitsTheme.paper.outlinePill, .outlineHabitsPaper)
        XCTAssertEqual(TithePillButton.Metrics.borderOpacity(for: .outlineHabits), 0.30, accuracy: 0.0001)
        XCTAssertEqual(TithePillButton.Metrics.borderOpacity(for: .outlineHabitsPaper), 0.28, accuracy: 0.0001)
        XCTAssertEqual(TithePillButton.Metrics.borderWidth(for: .outlineHabits), 1)
        XCTAssertEqual(TithePillButton.Metrics.borderWidth(for: .outlineHabitsPaper), 1)
        // `.opacity(1)` is applied by `ink(for:enabled:)` itself, so the
        // expected side carries it too — `Color` equality is structural.
        XCTAssertEqual(TithePillButton.Metrics.ink(for: .outlineHabits, enabled: true),
                       TitheDark.ink.opacity(1))
        XCTAssertEqual(TithePillButton.Metrics.ink(for: .outlineHabitsPaper, enabled: true),
                       TitheDark.paperInk.opacity(1))
        // The rung it is NOT, and the reason.
        XCTAssertNotEqual(TithePillButton.Metrics.borderOpacity(for: .outlineHabits),
                          TithePillButton.Metrics.borderOpacity(for: .outlineDark))
        XCTAssertNotEqual(TithePillButton.Metrics.ink(for: .outlineHabitsPaper, enabled: true),
                          TithePillButton.Metrics.ink(for: .outlineDark, enabled: true))
    }

    /// `:464-465` — `isBound` and `notBound` are both `&& screen === 'habits'`,
    /// so exactly one of the status cell and the invitation is on screen. A
    /// bound view never offers to opt in and an unbound one never claims the
    /// terms; the failure this guards is BOTH appearing, which a diff on a
    /// screen this dense would not obviously catch.
    func testHabViewBoundReplacesTheInvitationRatherThanAddingToIt() {
        XCTAssertTrue(H.showsStatusCell(bound: true))
        XCTAssertFalse(H.showsInviteRow(bound: true))
        XCTAssertFalse(H.showsStatusCell(bound: false))
        XCTAssertTrue(H.showsInviteRow(bound: false))
        XCTAssertNotEqual(H.showsStatusCell(bound: true), H.showsInviteRow(bound: true))
        XCTAssertNotEqual(H.showsStatusCell(bound: false), H.showsInviteRow(bound: false))
        // `:135-136` — the status cell's own two strings.
        XCTAssertEqual(H.Copy.statusTitle, "In the terms")
        XCTAssertEqual(H.Copy.statusLine, "The shield holds past the time until all five are marked.")
        XCTAssertEqual(H.Copy.statusChange, "Change")
    }

    /// U-8 (2026-09-20 UX heuristic audit, evaluator A finding 2, severity 3, controller-
    /// verified): the invitation row is the entry point to a switch that cannot do anything
    /// (`HabitsService.isBindingSchemaLive == false`) — `showsInviteRow(bound:)` itself is
    /// unchanged (still pinned above, still `true` for `bound: false`), so every existing
    /// fixture/reference node renders exactly as before; a SECOND gate at the render site,
    /// `isBindingAvailable`, defaults `true` (same reasoning) and is what `RedesignHabitsFlow`'s
    /// live route sets to the real (currently `false`) flag.
    /// *** NAMED MUTANT (u8-render-gate-gone) — drop `&& isBindingAvailable` from the `if`
    ///     around `HabitsBorderedRow`: dies on the first assertion. ***
    /// *** NAMED MUTANT (u8-flow-not-wired) — drop `isBindingAvailable:` from
    ///     `RedesignHabitsFlow`'s `RedesignHabitsScreen(...)` call: dies on the second. ***
    func testInviteRowEntryPointIsGatedOnBindingAvailability() throws {
        let screen = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/HabitsScreens.swift")
        )
        XCTAssertTrue(screen.contains("var isBindingAvailable: Bool = true"),
                      "defaulted true so every existing call site is unaffected")
        XCTAssertTrue(screen.contains("Self.showsInviteRow(bound: bound) && isBindingAvailable"),
                      "the render site must AND the live availability onto the pure rule")
        let flow = RedesignSourceScan.codeOnly(
            try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift")
        )
        XCTAssertTrue(flow.contains("isBindingAvailable: habitsService.isBindingAvailable"),
                      "the live route must pass the real flag, not the default")
    }

    /// `Tithe Tabs.dc.html:1502-1504` — binding swaps the Clarity card's
    /// FOOTNOTE and nothing else. Not the count, not the rows, not the link.
    /// The section's third law on the one tab surface habits reach.
    func testClarHabitsBoundSwapsTheFootnoteAndNothingElse() {
        XCTAssertEqual(C.habitsFootnote(.bound),
                       "In the terms. The shield holds past the time until all five are marked.")
        XCTAssertEqual(C.habitsFootnote(.chosen), "Marked on your word. Never verified.")
        XCTAssertNotEqual(C.habitsFootnote(.bound), C.habitsFootnote(.chosen))
        // The count and the rows are the chosen card's, unchanged.
        XCTAssertTrue(C.showsHabitsCount(.bound))
        XCTAssertTrue(C.showsHabitsFootnote(.bound))
        XCTAssertEqual(C.Copy.habitsCount, "2 of 5 today")
        XCTAssertEqual(C.Copy.habitsLink, "All habits")
        // And the unset card still renders neither, which is the pin the
        // bound state must not have loosened.
        XCTAssertFalse(C.showsHabitsCount(.unset))
        XCTAssertFalse(C.showsHabitsFootnote(.unset))
    }

    // =====================================================================
    // MARK: - 4 · Laws and boundary
    // =====================================================================

    /// LAW 3 — "Binding changes only when the shield lifts. Not the amount,
    /// not the path, not the app list, not the schedule." The bind screen is
    /// where that promise is made, so it is where the words are pinned: all
    /// four facts describe the SHIELD, and the sub says the Tithe is untouched.
    func testLawThreeBindingChangesWhenTheShieldLiftsAndNothingElse() throws {
        XCTAssertTrue(H.Copy.bindSub.contains("Your Tithe stays exactly as you set it."))
        let values = H.Copy.bindFacts.map { $0.value.replacingOccurrences(of: "\n", with: " ") }
        XCTAssertTrue(values[1].contains("The shield holds"))
        XCTAssertTrue(values[2].contains("the same as any early exit"),
                      "ending early applies the terms already set, never a new penalty")
        let forbidden = ["Change the amount", "Change your amount", "Edit the terms",
                         "Change the path", "Choose a path", "Edit apps", "Change apps",
                         "Edit the schedule", "Change the schedule"]
        for (path, text) in try Self.sources() {
            for phrase in forbidden {
                XCTAssertFalse(text.contains(phrase), "\(path) offers \"\(phrase)\" — law 3 forbids it")
            }
        }
    }

    /// LAW 2 over the code this dispatch adds — the same chromatic scan Phase
    /// 9a runs, re-run because the bound surfaces are exactly where a "you
    /// still have three left" warning tint would be reached for.
    ///
    /// Two lists, deliberately. The COLOUR tokens are scanned over all four
    /// files; the WORD tokens only over the three Habits files, because
    /// `HomeScreen.swift` legitimately carries `RedesignFitnessStanding.alert`
    /// — a Phase 5 STATE name, not a tint, and nothing this dispatch added.
    /// Widening the word list to that file would have failed on a symbol the
    /// law has nothing to say about, which is a scan lying about its subject.
    func testLawTwoNothingInThisDispatchAddsARedAGreenOrAWarningTint() throws {
        let tints = ["rouge", "TitheColors.red", "Color.red", "Color.green", ".orange", ".yellow"]
        let words = ["success", "danger", "warning", "celebrat", "congrat", "badge", "streak"]
        let sources = try Self.sources()
        for (path, text) in sources {
            for token in tints {
                XCTAssertFalse(text.contains(token),
                               "\(path) uses \(token) — law 2 forbids a success or failure tint")
            }
        }
        for (path, text) in sources where path != "Tithe/Screens/Redesign/HomeScreen.swift" {
            let lower = text.lowercased()
            for word in words {
                XCTAssertFalse(lower.contains(word), "\(path) mentions \"\(word)\" — law 2 forbids it")
            }
        }
        XCTAssertEqual(sources.count, 4)
    }

    /// BOUNDARY. Router-only visual, same scan and same list as Phase 9a's,
    /// extended to the two tab-surface files this dispatch touches.
    func testNothingInThisDispatchReadsAServiceAnEngineOrAPersistedHabit() throws {
        let engines = ["HabitsService", "SessionEngine", "ShieldService", "Firestore",
                       "Dwolla", "Plaid", "StoreKit", "@EnvironmentObject", "@StateObject"]
        let sources = try Self.sources()
        XCTAssertEqual(sources.count, 4, "four Phase 9b source files, all found")
        for (path, text) in sources {
            for symbol in engines {
                XCTAssertFalse(text.contains(symbol), "\(path) references \(symbol) — this is router-only visual")
            }
            XCTAssertGreaterThan(text.count, 2_000, "\(path) stripped implausibly small")
        }
    }

    // =====================================================================
    // MARK: - Sources and the string census
    // =====================================================================

    /// The files this dispatch adds to, comment-stripped by Phase 9a's own
    /// stripper (which has its own pin), so a scan cannot fail on the sentences
    /// that document the very laws it enforces.
    private static func sources() throws -> [(String, String)] {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let relative = [
            "Tithe/Screens/Redesign/HabitsScreens.swift",
            "Tithe/Components/Redesign/HabitsContentBlocks.swift",
            "Tithe/Screens/Redesign/ClarityScreen.swift",
            "Tithe/Screens/Redesign/HomeScreen.swift",
        ]
        return try relative.map { path in
            let raw = try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
            return (path, WorthyHabitsPinTests.strippingComments(raw))
        }
    }

    private static let allStrings: [String] = {
        var out: [String] = [
            H.Copy.statusTitle, H.Copy.statusLine, H.Copy.statusChange,
            H.Copy.bindEyebrow, H.Copy.bindHeadline, H.Copy.bindSub,
            H.Copy.bindToggleTitle, H.Copy.bindStateOn, H.Copy.bindStateOff,
            H.Copy.bindHowItReads, H.Copy.bindCtaOn, H.Copy.bindCtaOff,
            H.Copy.emptyHeadline, H.Copy.emptySub, H.Copy.emptyCta, H.Copy.emptyQuiet,
            H.Copy.unreadableHeadline, H.Copy.unreadableSub, H.Copy.unreadableCta,
            C.Copy.habitsBoundFootnote,
        ]
        out += H.Copy.bindFacts.flatMap { [$0.key, $0.value] }
        return out
    }()
}

// MARK: - WorthyHabitsSessionEndPinTests
//
// Phase 9b, SECOND dispatch — `homeActiveBound`, `habHold`, `habHoldClear`,
// `habLifted`. The section's twenty-two nodes are complete at this class.
//
// This is the half `09-worthy-habits.md` files under "In the terms", and it is
// the half where the section's laws are easiest to break: a screen that says a
// shield is holding is one word away from saying the member failed. Every pin
// that could be written as a value is written as a value; the rest are source
// scans for words that must never appear.
//
// FD-5 (`_claude_code/07-DECISIONS.md §5`) settles the hold at TEN MINUTES and
// gives the copy. Its ceiling line is the one string in this section that is
// not in `Tithe Habits.dc.html` — the markup and `reference/habHold.png` both
// predate the ruling. It ships, because a dated founder decision outranks an
// older capture, and the cost is measured and reported rather than hidden:
// `habHold` is 3.68% with the line and 1.42% without it, against a reference
// that has yet to be regenerated.
//
// NAMED MUTANTS — every pin here has one; the list is in `phase9b-report.md`.
final class WorthyHabitsSessionEndPinTests: XCTestCase {

    private typealias H = RedesignHabitsScreen

    /// The last four nodes resolve, and the section is complete: every one of
    /// `09-worthy-habits.md`'s twenty-two is reachable.
    func testTheSecondDispatchCompletesTheTwentyTwoNodes() {
        XCTAssertEqual(DebugScreenRouter.resolve("homeActiveBound"), .homeActiveBound)
        XCTAssertEqual(DebugScreenRouter.resolve("habHold"), .habHold)
        XCTAssertEqual(DebugScreenRouter.resolve("habHoldClear"), .habHoldClear)
        XCTAssertEqual(DebugScreenRouter.resolve("habLifted"), .habLifted)
        XCTAssertTrue(WorthyHabitsPinTests.secondHalfNodes.isEmpty,
                      "nothing in this section is unbuilt any more")
        for node in Self.allTwentyTwo {
            XCTAssertNotEqual(DebugScreenRouter.resolve(node), .notYetRebuilt(nodeId: node),
                              "\(node) must be reachable")
        }
        XCTAssertEqual(Self.allTwentyTwo.count, 22)
        XCTAssertEqual(Set(Self.allTwentyTwo).count, 22, "no duplicate node ids")
    }

    /// `Tithe Habits.dc.html:205`, `:224`, `:226`, `:227`, `:487-488`.
    func testHabHoldCopyIsByteIdenticalToTheMarkup() {
        XCTAssertEqual(H.Copy.holdEyebrow, "Shield holding")
        XCTAssertEqual(H.Copy.holdCaptionMany, "habits left to mark")
        XCTAssertEqual(H.Copy.holdCaptionOne, "habit left to mark")
        XCTAssertEqual(H.Copy.holdLineOutstanding,
                       "The time is done. Your habits are still in the terms.")
        XCTAssertEqual(H.Copy.holdLineClear, "All five marked. The shield can lift.")
        XCTAssertEqual(H.Copy.holdFootnote, "Marked on your word. Tithe never checks.")
        XCTAssertEqual(H.Copy.holdCta, "Lift the shield")
        XCTAssertEqual(H.Copy.endNow, "End now instead")
    }

    /// `:459-460`, `:487-488` — everything on the hold screen is a function of
    /// the outstanding count, so the two nodes are ONE view with two done maps.
    /// The singular caption is reachable only through the Int overload, which
    /// is why that overload exists.
    func testTheHoldScreenIsDerivedEntirelyFromTheOutstandingCount() {
        XCTAssertEqual(H.holdOutstanding(.none), 5)
        XCTAssertEqual(H.holdOutstanding(.all), 0)
        XCTAssertEqual(H.holdOutstanding(.some), 3)
        XCTAssertEqual(H.holdCaption(.none), "habits left to mark")
        XCTAssertEqual(H.holdCaption(outstanding: 1), "habit left to mark")
        XCTAssertEqual(H.holdCaption(outstanding: 0), "habits left to mark")
        XCTAssertEqual(H.holdCaption(outstanding: 2), "habits left to mark")
        XCTAssertEqual(H.holdLine(.none), H.Copy.holdLineOutstanding)
        XCTAssertEqual(H.holdLine(.all), H.Copy.holdLineClear)
        // `habHoldClear` is `habHold` with a different done map — one case,
        // two nodes, and the pin says so.
        XCTAssertNotEqual(H.Screen.hold(marked: .none), H.Screen.hold(marked: .all))
        // M-6 (2026-09-07): the line that stood here,
        // `XCTAssertEqual(H.Screen.hold(marked: .all), H.Screen.hold(marked: .all))`,
        // was a tautology on a synthesised `Equatable` and carried no load —
        // the assertion above it is what holds this pin. Deleted rather than
        // left as decoration.
    }

    /// `:463` / `:489-491` — the CTA is inert until the count reaches zero, in
    /// the SAME inert style the blocked quiz uses (`cellBgAlt` / `inkQuiet`),
    /// never a red one.
    ///
    /// RE-POINTED 2026-09-20 (U-9 CORRECTION, same-day coordinator redraw, same reason as
    /// `testAcceptanceFourTheUnansweredQuizHasAnInertCtaAndCannotAdvance` above): a disabled
    /// `.primary` pill now takes `.gated`'s own fill exactly (the withdrawn first U-9 drawing
    /// computed short of AA; see `TithePillButton.swift`), so "never a dimmed primary" no longer
    /// holds — flipped to `XCTAssertEqual`.
    func testTheLiftCtaIsInertUntilZeroAndUsesTheSameInertStyleAsTheBlockedQuiz() {
        XCTAssertTrue(H.holdCtaIsGated(.none))
        XCTAssertTrue(H.holdCtaIsGated(.some))
        XCTAssertFalse(H.holdCtaIsGated(.all))
        XCTAssertEqual(TithePillButton.Metrics.fill(for: .gated, enabled: false),
                       TitheDark.habitCellAlt)
        XCTAssertEqual(TithePillButton.Metrics.ink(for: .gated, enabled: false), TitheDark.ink55)
        XCTAssertEqual(TithePillButton.Metrics.fill(for: .gated, enabled: false),
                       TithePillButton.Metrics.fill(for: .primary, enabled: false),
                       "U-9 correction: a disabled primary pill now takes .gated's own fill — one disabled look, not two")
        XCTAssertEqual(TithePillButton.Metrics.height, 58)
    }

    /// ACCEPTANCE 7 — "Bound sessions hold the shield only past the scheduled
    /// end, and 'End now instead' runs the ordinary early-exit chain." The
    /// escape hatch is ALWAYS on screen: it is not gated by the count, it is
    /// not styled as destructive, and `Tithe Prototype.dc.html:805` routes it
    /// to `exitConfirm` — the existing chain, never a new penalty.
    func testAcceptanceSevenEndNowInsteadIsAlwaysAvailableAndIsTheOrdinaryExit() throws {
        XCTAssertEqual(H.Copy.endNow, "End now instead")
        XCTAssertEqual(H.Metrics.quietButtonHeight, 48)
        for (path, text) in try Self.sources() {
            XCTAssertFalse(text.contains("destructive"),
                           "\(path) styles an exit as destructive — ending early is not a failure")
        }
        // The bind screen states the same promise in words, and the two must
        // not drift apart.
        let ifYouEndNow = H.Copy.bindFacts[2].value.replacingOccurrences(of: "\n", with: " ")
        XCTAssertEqual(ifYouEndNow, "The terms you set apply, the same as any early exit.")
    }

    /// FD-5, `07-DECISIONS.md §5`. The bound is stated ONCE and only while the
    /// shield is actually holding: at zero outstanding the line beside it
    /// already says the shield can lift, and a ceiling sentence there would
    /// contradict it.
    ///
    /// This pin is also the record of a DIVERGENCE. The string is not in
    /// `Tithe Habits.dc.html` and not in `reference/habHold.png`; both predate
    /// the ruling. Measured cost, so nobody has to guess: `habHold` is 3.68%
    /// with the line and 1.42% without it.
    func testFDFiveTheCeilingLineIsStatedOnceAndOnlyWhileTheShieldHolds() {
        XCTAssertEqual(H.Copy.holdCeilingLine, "The shield lifts in 10 minutes either way.")
        XCTAssertTrue(H.showsHoldCeilingLine(.none))
        XCTAssertTrue(H.showsHoldCeilingLine(.some))
        XCTAssertFalse(H.showsHoldCeilingLine(.all),
                       "at zero the line beside it already says the shield can lift")
        // Stated once: it appears in exactly one Copy constant, and the number
        // in it is FD-5's ten.
        XCTAssertTrue(H.Copy.holdCeilingLine.contains("10 minutes"))
        XCTAssertFalse(H.Copy.holdLineOutstanding.contains("10 minutes"))
        XCTAssertFalse(H.Copy.holdLineClear.contains("10 minutes"))
        XCTAssertFalse(H.Copy.holdFootnote.contains("10 minutes"))
    }

    /// ACCEPTANCE 8 — "Engineering brings a real number for the shield-hold
    /// ceiling before the bound flow ships." It did: FD-5 is ten minutes, and
    /// reaching it "is not a failure and creates no obligation". So the ceiling
    /// is a COPY constant and nothing else — no timer, no countdown, no
    /// duration arithmetic anywhere in this section.
    func testAcceptanceEightTheCeilingIsFDFivesNumberAndNothingComputesIt() throws {
        for (path, text) in try Self.sources() {
            for symbol in ["Timer", "TimeInterval", "DispatchQueue", "Date()", "holdDeadline"] {
                XCTAssertFalse(text.contains(symbol),
                               "\(path) computes a hold; 07-DECISIONS §5 owns that number")
            }
        }
    }

    /// `:233-239` — `habLifted`.
    func testHabLiftedCopyIsByteIdenticalToTheMarkup() {
        XCTAssertEqual(H.Copy.liftedFigure, "2h 30m")
        XCTAssertEqual(H.Copy.liftedCaption, "reclaimed")
        XCTAssertEqual(H.Copy.liftedHeadline, "The shield lifts.")
        XCTAssertEqual(H.Copy.liftedSub, "Five habits marked, on your word. Nothing redirected.")
        XCTAssertEqual(H.Copy.liftedCta, "Done")
    }

    /// "The gain is the hero; the habits are the supporting line, never the
    /// trophy" (`WORTHY_HABITS.md §6.22`). Held structurally: the figure is the
    /// reclaimed DURATION, and the habits appear only in a 16pt sub.
    ///
    /// `07-DECISIONS §5` also names a second sub for the ceiling route —
    /// "Three of five marked, on your word." — which has NO node of its own in
    /// the twenty-two. Recorded here as a reported gap rather than invented:
    /// `habLifted` is the all-marked node and keeps the markup's sentence.
    func testNothingOnTheLiftedScreenCelebrates() {
        XCTAssertTrue(H.Copy.liftedFigure.contains("h "), "the hero is a duration, not a count")
        XCTAssertEqual(H.Copy.liftedCaption, "reclaimed")
        XCTAssertFalse(H.Copy.liftedHeadline.lowercased().contains("congrat"))
        XCTAssertFalse(H.Copy.liftedSub.lowercased().contains("well done"))
        XCTAssertFalse(H.Copy.liftedSub.contains("!"))
        // The sub reports and stops. It says what was marked and what was not
        // taken, and nothing about the member.
        XCTAssertTrue(H.Copy.liftedSub.hasSuffix("Nothing redirected."))
        XCTAssertFalse(H.Copy.liftedCta.lowercased().contains("celebrate"))
        XCTAssertEqual(H.Copy.liftedCta, "Done")
    }

    /// `:214-220` — the hold list is the habits list WITHOUT the tenure
    /// column. The parameter already existed on the row; this pin is what
    /// stops a later edit re-adding "12 days" beside a habit the member is
    /// being asked to mark right now.
    func testTheHoldListCarriesNoTenureColumn() throws {
        let source = try Self.sources().first { $0.0.hasSuffix("HabitsScreens.swift") }?.1
        let text = try XCTUnwrap(source)
        XCTAssertTrue(text.contains("showsTenure: false"),
                      "the hold list must opt out of the tenure column")
        // And the habits view still HAS it, so the parameter is doing work.
        //
        // Re-cited 2026-09-15 (plan 8 Task 3). This second assertion is a GUARD on the first —
        // `showsTenure: false` on the hold list only means something while some other arm still
        // passes it `true`. Its anchor used to be the habits view's old row construction,
        // `marked: done.contains(habit.id))`, which moved at `078dab0` when Task 0 put the rows
        // behind `RedesignHabitsContent`; the literal stopped matching and this test went red
        // while its SUBJECT — the hold list opting out, `HabitsScreens.swift:876` — never
        // changed. Re-anchored to the habits row's live form (`:500`), which is the stronger
        // citation anyway: it pins the column as CONDITIONAL on real tenure, so neither a
        // hard-coded `true` nor a "0 days" placeholder can creep back (P-15, Do-NOT #8).
        XCTAssertTrue(text.contains("showsTenure: !row.tenure.isEmpty"))
    }

    /// `Tithe Tabs.dc.html:98-104` — `homeActiveBound` ADDS a third cell and
    /// moves nothing. "View terms" and "End early" stay exactly where they
    /// are, both existing terms cells keep their strings, and the count is a
    /// count: no colour, no warning, nothing that reads as owed.
    func testHomeActiveBoundAddsACellAndMovesNothing() throws {
        XCTAssertEqual(ScreenFixtures.homeActiveBoundHabitsLeft, "3")
        XCTAssertEqual(ScreenFixtures.homeActiveAppCount, 4)
        XCTAssertEqual(ScreenFixtures.homeActiveRemainingLabel, "2h 52m")
        let home = try Self.sources().first { $0.0.hasSuffix("HomeScreen.swift") }?.1
        let text = try XCTUnwrap(home)
        XCTAssertTrue(text.contains("habits to mark before the shield lifts"))
        XCTAssertTrue(text.contains("if habitsBound {"),
                      "the cell is conditional; the unbound Home is untouched")
        // The bound cell is the ONLY thing gated on `habitsBound` — if a
        // second `if habitsBound` appears, this state has started forking the
        // screen instead of adding to it.
        XCTAssertEqual(text.components(separatedBy: "if habitsBound {").count - 1, 1)
    }

    /// The copy law over the strings this dispatch adds, including the
    /// feature's own narrower list.
    func testEverySessionEndStringObeysTheCopyLaw() {
        let banned = ["failure", "punishment", "fine", "streak", "discipline", "guilt", "owed", "window"]
        let neverSaid = ["incomplete", "failed", "you still owe", "requirement", "locked out", "you must",
                         "you didn't finish"]
        for text in Self.allStrings {
            for word in banned {
                XCTAssertFalse(text.lowercased().contains(word), "\"\(text)\" carries a banned word: \(word)")
            }
            for phrase in neverSaid {
                XCTAssertFalse(text.lowercased().contains(phrase),
                               "\"\(text)\" says \"\(phrase)\", which this feature never says")
            }
            XCTAssertFalse(text.contains("—"), "no em dash: \(text)")
            XCTAssertFalse(text.contains("!"), "no exclamation point: \(text)")
            XCTAssertFalse(text.contains("·"), "no middle-dot separator: \(text)")
            XCTAssertFalse(text.unicodeScalars.contains { $0.properties.isEmoji && $0.value > 0x238C },
                           "no emoji: \(text)")
        }
        XCTAssertGreaterThan(Self.allStrings.count, 12)
    }

    // MARK: - Sources and census

    private static func sources() throws -> [(String, String)] {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let relative = [
            "Tithe/Screens/Redesign/HabitsScreens.swift",
            "Tithe/Components/Redesign/HabitsContentBlocks.swift",
            "Tithe/Screens/Redesign/HomeScreen.swift",
        ]
        return try relative.map { path in
            let raw = try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
            return (path, WorthyHabitsPinTests.strippingComments(raw))
        }
    }

    private static let allStrings: [String] = [
        H.Copy.holdEyebrow, H.Copy.holdCaptionMany, H.Copy.holdCaptionOne,
        H.Copy.holdLineOutstanding, H.Copy.holdLineClear, H.Copy.holdCeilingLine,
        H.Copy.holdFootnote, H.Copy.holdCta, H.Copy.endNow,
        H.Copy.liftedFigure, H.Copy.liftedCaption, H.Copy.liftedHeadline,
        H.Copy.liftedSub, H.Copy.liftedCta,
    ]

    private static let allTwentyTwo = [
        "clarHabits", "habQuizValues", "habQuizWeighs", "habQuizPace", "habProposal",
        "habView", "habAdd", "habCustom",
        "clarHabitsUnset", "habQuizUnanswered", "habNone", "habAll", "habEmpty",
        "habUnreadable", "habViewLight",
        "habBind", "habViewBound", "clarHabitsBound", "homeActiveBound",
        "habHold", "habHoldClear", "habLifted",
    ]
}
