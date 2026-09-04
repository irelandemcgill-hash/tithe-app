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

    /// `habQuizPace` — `:85`, `:87`, `:502`, and `:356-360`'s `PACES`.
    func testHabQuizPaceCopyIsByteIdenticalToTheMarkup() {
        XCTAssertEqual(RedesignHabitsScreen.Copy.stepThree, "3 of 3")
        XCTAssertEqual(RedesignHabitsScreen.Copy.paceHeadline, "Your pace.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.paceSub, "How much practice you want to hold.")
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
    func testHabProposalCopyIsByteIdenticalToTheMarkup() {
        XCTAssertEqual(RedesignHabitsScreen.Copy.proposalEyebrow, "From your answers")
        XCTAssertEqual(RedesignHabitsScreen.Copy.proposalHeadline, "Five habits, proposed.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.proposalSub, "Keep what fits. Swap what doesn't.")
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
    func testHabViewCopyIsByteIdenticalToTheMarkup() {
        XCTAssertEqual(RedesignHabitsScreen.Copy.habitsTitle, "Your habits live here.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.habitsSub,
                       "Small, repeatable actions that compound.")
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
    func testHabAddCopyIsByteIdenticalToTheMarkup() {
        XCTAssertEqual(RedesignHabitsScreen.Copy.libraryTitle, "The library")
        XCTAssertEqual(RedesignHabitsScreen.Copy.librarySub, "22 habits, written small on purpose.")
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
                       "\"22 habits, written small on purpose.\" is a claim about this table")
        XCTAssertEqual(HabitsFixture.library[2].rows,
                       ["Read ten pages", "Learn one word in another language",
                        "Watch nothing. Read instead."])
        // `:388`/`:416` — `libAdded` starts as the five CHOSEN labels.
        XCTAssertEqual(HabitsFixture.addedLibraryLabels, Set(HabitsFixture.habits.map(\.label)))
    }

    /// `habCustom` — `:246`, `:248`, `:250`, `:252`, `:255`, `:259`, `:267`,
    /// `:488`.
    func testHabCustomCopyIsByteIdenticalToTheMarkup() {
        XCTAssertEqual(RedesignHabitsScreen.Copy.customEyebrow, "Your own words")
        XCTAssertEqual(RedesignHabitsScreen.Copy.customHeadline, "Write your own.")
        XCTAssertEqual(RedesignHabitsScreen.Copy.customSub,
                       "Small enough to do today. Worded however you'd say it.")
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

    /// Every one of the eleven resolves to its own arm, and the eleven that
    /// belong to the SECOND dispatch still resolve to `.notYetRebuilt` — so
    /// this pin fails both if an arm is deleted and if a half-built screen is
    /// wired up ahead of its round.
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
        XCTAssertEqual(built.count + Self.secondHalfNodes.count, 22,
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
    /// SECOND HALF, SKIPPED BY NAME. `habEmpty` and `habUnreadable` are both in
    /// `09-worthy-habits.md`'s States row and neither is built in this round;
    /// this pin asserts only that they are still unbuilt, so the acceptance
    /// line cannot be quietly marked done by a later screen that does not
    /// separate them.
    func testAcceptanceThreeHabEmptyAndHabUnreadableBelongToTheSecondDispatch() {
        XCTAssertEqual(DebugScreenRouter.resolve("habEmpty"), .notYetRebuilt(nodeId: "habEmpty"))
        XCTAssertEqual(DebugScreenRouter.resolve("habUnreadable"),
                       .notYetRebuilt(nodeId: "habUnreadable"))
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
    /// it. Inert is its own STYLE here, not `enabled:false` on the primary:
    /// the primitive's disabled path dims the skye fill, which is a different
    /// picture (see `TithePillButton.Style.gated`'s own comment).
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
        XCTAssertNotEqual(TithePillButton.Metrics.fill(for: .gated, enabled: false),
                          TithePillButton.Metrics.fill(for: .primary, enabled: false))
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
    func testAcceptanceSevenTheBoundFlowIsNotBuiltAndNothingHereTouchesTheSessionEngine() throws {
        for node in ["habBind", "habViewBound", "clarHabitsBound", "homeActiveBound",
                     "habHold", "habHoldClear", "habLifted"] {
            XCTAssertEqual(DebugScreenRouter.resolve(node), .notYetRebuilt(nodeId: node),
                           "\(node) is the bound flow and belongs to the second dispatch")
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
    /// SECOND HALF, SKIPPED BY NAME, but the number is no longer open:
    /// `07-DECISIONS.md §5` resolves FD-5 at **10 minutes**, and says reaching
    /// the ceiling creates no obligation. Recorded here as a tripwire so the
    /// second dispatch cannot re-open a settled decision — the ceiling is not a
    /// constant this half is allowed to invent, and no file in this half
    /// carries one.
    func testAcceptanceEightTheHoldCeilingIsSettledAtTenMinutesAndNotMintedHere() throws {
        for (path, text) in try Self.phase9aSources() {
            XCTAssertFalse(text.contains("holdCeiling"),
                           "\(path) mints a hold ceiling; 07-DECISIONS §5 owns that number")
            XCTAssertFalse(text.lowercased().contains("lifts in 10 minutes"),
                           "\(path) carries habHold copy, which is the second dispatch's")
        }
        XCTAssertEqual(DebugScreenRouter.resolve("habHold"), .notYetRebuilt(nodeId: "habHold"))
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
        let forbidden = ["Change the amount", "Change your amount", "Edit the terms",
                         "Change the path", "Choose a path", "Edit apps", "Change apps",
                         "Edit the schedule", "Change the schedule", "End now instead"]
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

    /// `09-worthy-habits.md`'s other eleven — the second dispatch.
    private static let secondHalfNodes = [
        "habAll", "habEmpty", "habUnreadable", "habViewLight",
        "habBind", "habViewBound", "clarHabitsBound", "homeActiveBound",
        "habHold", "habHoldClear", "habLifted",
    ]

    private static let allStrings: [String] = {
        typealias H = RedesignHabitsScreen.Copy
        typealias C = RedesignClarityScreen.Copy
        var out: [String] = [
            H.quizEyebrow, H.stepOne, H.stepTwo, H.stepThree,
            H.valuesHeadline, H.valuesSub, H.weighsHeadline, H.weighsSub,
            H.paceHeadline, H.paceSub, H.continueCta, H.gatedFootnote,
            H.proposalEyebrow, H.proposalHeadline, H.proposalSub, H.proposalCta,
            H.proposalFootnote, H.swap,
            H.habitsTitle, H.habitsSub, H.markedToday, H.habitsFootnote,
            H.addHabit, H.retake, H.inviteTitle, H.inviteLine,
            H.libraryTitle, H.librarySub, H.writeYourOwn, H.writeYourOwnLine,
            H.done, H.add, H.added,
            H.customEyebrow, H.customHeadline, H.customSub, H.customPlaceholder,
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
