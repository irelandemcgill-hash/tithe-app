import XCTest
@testable import Tithe

// MARK: - RedesignHabitsFlowPinTests
//
// Worthy Habits plan (2026-09-14), Task 1. Source-scan pins, house convention (no
// ViewInspector) — `RedesignTabsFlowPinTests`' own shape, with its `codeOnly` and
// `functionBody` helpers copied rather than shared (the two files pin different plans and a
// shared helper would couple their lifetimes).
//
// What is worth pinning here is the SEAM: the pushed flow is the only place this plan reads or
// writes a habit, so what it is ALLOWED to reach — and what it must never collapse — is the
// thing a future edit can silently break. Every scan strips `//` comments first: a pin a doc
// comment can satisfy proves nothing.
final class RedesignHabitsFlowPinTests: XCTestCase {

    // MARK: - Helpers (copied from RedesignTabsFlowPinTests:24-31, :219-227)

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw NSError(domain: "RedesignHabitsFlowPinTests", code: 1,
                      userInfo: [NSLocalizedDescriptionKey: "repo root not found"])
    }

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    private static func functionBody(_ code: String, _ signature: String) throws -> String {
        guard let start = code.range(of: signature) else {
            throw NSError(domain: "RedesignHabitsFlowPinTests", code: 2,
                          userInfo: [NSLocalizedDescriptionKey: "no \(signature)"])
        }
        let rest = code[start.upperBound...]
        guard let end = rest.range(of: "\n    }") else { return String(rest) }
        return String(rest[..<end.lowerBound])
    }

    private static let flowPath = "Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift"
    private static let writesPath = "Tithe/Screens/Redesign/Integration/RedesignHabitsWrites.swift"
    private static let clarityTabPath = "Tithe/Screens/Redesign/Integration/RedesignClarityTab.swift"
    private static let claritySccreenPath = "Tithe/Screens/Redesign/ClarityScreen.swift"

    // MARK: - 1 · The push

    func test_theFlowIsPushedFromTheClarityTabWithTheSharedChrome() throws {
        let tab = Self.codeOnly(try Self.sourceFile(Self.clarityTabPath))
        XCTAssertTrue(tab.contains("navigationDestination(item: $habitsEntry)"))
        XCTAssertTrue(tab.contains("RedesignHabitsFlow(entry:"))
        let destination = try Self.functionBody(tab, "private func habitsDestination(")
        XCTAssertTrue(destination.contains(".titheRedesignPush()"))
        XCTAssertTrue(destination.contains(".onDisappear { reload() }"), "H14")
    }

    // MARK: - 2 · Unreadable is never empty (H9)

    /// *** NAMED MUTANT (c) — `try? RedesignHabitsWrites.activeHabits(in:) ?? []` dies here:
    /// a store that cannot be read would tell a member with a full practice that they have
    /// chosen no habits (Do-NOT #9). ***
    func test_theFlowResolvesAThrownFetchAsUnreadableNeverEmpty() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertFalse(flow.contains("try? RedesignHabitsWrites.activeHabits"))
        XCTAssertTrue(try Self.functionBody(flow, "private func reload(").contains("isUnreadable = true"))
        XCTAssertTrue(flow.contains("RedesignHabitsResolver.resolve(isUnreadable:"))
    }

    // MARK: - 3 · The quiz gate (FD-54)

    /// *** NAMED MUTANT (d) — using the shipped `canProceedFromWhatMatters` (2-to-4) dies
    /// here: the node's own gate is emptiness, and one chip is enough. ***
    func test_theQuizGateIsTheNodesAndNotTheShippedTwoToFour() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertFalse(flow.contains("canProceedFromWhatMatters"))
        XCTAssertTrue(flow.contains("RedesignHabitsMapping.valuesGated(selected:"))
        XCTAssertTrue(flow.contains("viewModel.generateRecommendations()"))
        XCTAssertTrue(flow.contains("viewModel.saveResults(context: modelContext)"))
    }

    /// C-3 / FD-54 (c): the answers are ORDERED before the engine and the proposal is TOPPED
    /// UP after it, both in the pure mapping. The engine itself is the shipped quiz's and is
    /// never edited by a redesign task.
    ///
    /// *** NAMED MUTANT (g) — calling `HabitRecommendationEngine.recommend` directly from the
    /// container, or dropping either pure step, dies here. ***
    func test_theProposalIsOrderedBeforeTheEngineAndToppedUpAfterIt() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertTrue(flow.contains("RedesignHabitsMapping.orderedCategories("),
                      "the chosen categories are sorted deterministically before the engine")
        XCTAssertTrue(flow.contains("RedesignHabitsMapping.toppedUp("),
                      "the under-filled proposal is topped up from the UNCHOSEN values, after the engine")
        XCTAssertFalse(flow.contains("HabitRecommendationEngine."),
                       "the container never reaches the engine directly; the view model owns it")
    }

    // MARK: - 4 · Constraint 6 — a habit's own words never leave the device

    func test_nothingInTheFlowLogsOrExportsAHabitName() throws {
        for path in [Self.flowPath, Self.writesPath] {
            let code = Self.codeOnly(try Self.sourceFile(path))
            for line in code.split(separator: "\n") where line.contains("TitheLog.") {
                XCTAssertFalse(line.contains("name") || line.contains("label") || line.contains("customText"),
                               "\(path): \(line)")
            }
            XCTAssertFalse(code.contains("Firestore"), path)
            XCTAssertFalse(code.contains("Analytics"), path)
        }
    }

    // MARK: - 5 · The engine / service boundary

    func test_theFlowTouchesNoEngineAndNoServiceAccessorBeyondTheAllowlist() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        for banned in ["SessionService", "ShieldEnforcementService", "setBound(", "ManagedSettingsStore"] {
            XCTAssertFalse(flow.contains(banned), banned)
        }
        XCTAssertTrue(flow.contains("habitsService.isBound()"),
                      "H10: the bound family reads the gate, dead by design")
    }

    /// Constraint 5, this plan's own copy of the Phase 9 scan: the three screen files stay
    /// router-only visual. A container is the only thing allowed to know a service exists.
    func test_theScreenFilesStayRouterOnly() throws {
        for path in ["Tithe/Screens/Redesign/HabitsScreens.swift",
                     "Tithe/Components/Redesign/HabitsContentBlocks.swift",
                     "Tithe/Screens/Redesign/ClarityScreen.swift"] {
            let code = Self.codeOnly(try Self.sourceFile(path))
            for banned in ["HabitsService", "@EnvironmentObject", "@StateObject", "modelContext"] {
                XCTAssertFalse(code.contains(banned), "\(path) \(banned)")
            }
        }
    }

    // MARK: - 6 · The Clarity card

    func test_theClarityCardRowsAreLiveAndTheLinksAreButtons() throws {
        let tab = Self.codeOnly(try Self.sourceFile(Self.clarityTabPath))
        XCTAssertTrue(tab.contains("habitRows: RedesignClarityMapping.habitRows("))
        XCTAssertTrue(tab.contains("markHabitAction: toggleMark"))
        let screen = Self.codeOnly(try Self.sourceFile(Self.claritySccreenPath))
        XCTAssertTrue(try Self.functionBody(screen, "private func habitsLink(").contains("Button(action:"))
        XCTAssertFalse(screen.contains("HabitsFixture.markedHabits"))
    }

    // MARK: - 7 · R-11 — an unreadable register is not an empty one, in the service too

    /// Amendment vi (S10 F3). `HabitsService`'s two fetches were `try?`, which reads a store
    /// that cannot be opened as a member with nothing on file. The Clarity tab's habits card
    /// is the surface that would lie, so the tab's own unreadable takes the service's fact in.
    ///
    /// *** NAMED MUTANT (h) — restoring either `try?` dies here. ***
    func test_theHabitsServiceSurfacesUnreadableRatherThanCollapsingItToEmpty() throws {
        let service = Self.codeOnly(try Self.sourceFile("Tithe/Services/HabitsService.swift"))
        // Scoped to the TWO REGISTER fetches. `isBound`/`setBound` keep their `try?`: those
        // read `SchemaV5.UserProfile` behind `isBindingSchemaLive` and are physically
        // unreachable today (`HabitsService.swift:72-93`), and widening this pin to the whole
        // file would make it a pin about the binding guard instead.
        for signature in ["func activeHabits() -> [HabitRecord] {",
                          "func isCompletedToday(_ habitId: UUID) -> Bool {"] {
            let body = try Self.functionBody(service, signature)
            XCTAssertFalse(body.contains("try?"),
                           "\(signature): the register's fetch is do/catch; `try?` collapses unreadable into empty")
            XCTAssertTrue(body.contains("isReadable"), "\(signature): the read failure is surfaced, not swallowed")
        }
        XCTAssertTrue(service.contains("private(set) var isReadable"))
        let tab = Self.codeOnly(try Self.sourceFile(Self.clarityTabPath))
        XCTAssertTrue(tab.contains("!habitsService.isReadable"),
                      "the habits card's unreadable is the tab's unreadable — no new screen")
    }

    // MARK: - 8 · R-8 — the tenure hero is a tally, computed in the container

    func test_theTenureHeroIsATallyOverEveryActiveHabitsCompletionDays() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertTrue(flow.contains("RedesignHabitsMapping.daysPractised("),
                      "the tally is the pure mapping's, over completion dates")
        XCTAssertTrue(flow.contains("daysPractised: RedesignHabitsMapping.daysPractised("),
                      "P-18's own string, never the per-row one")
        // *** NAMED MUTANT (k) — feeding the hero one habit's own `daysActive` dies here:
        // the hero is the PRACTICE's tally, and the per-row tenure is a different string. ***
        XCTAssertTrue(flow.contains("completionDates: records.flatMap(\\.completions)"),
                      "the tally runs over every active habit's completions, not one row's")
    }

    /// The tally itself, as a pure function: distinct calendar days across the practice, and an
    /// unmark of today can never decrement a past day because a past day is a different date.
    func testDaysPractisedCountsDistinctCalendarDaysAcrossThePractice() {
        let calendar = Calendar.current
        let today = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let dates = [today, today.addingTimeInterval(60), yesterday, yesterday.addingTimeInterval(3_600)]
        XCTAssertEqual(RedesignHabitsMapping.daysPractised(completionDates: dates), 2)
        XCTAssertEqual(RedesignHabitsMapping.daysPractised(completionDates: []), 0)
        XCTAssertEqual(RedesignHabitsMapping.tenure(daysPractised: 0), "")
        XCTAssertEqual(RedesignHabitsMapping.tenure(daysPractised: 1), "1 day practised")
    }

    // MARK: - 9 · R-9 — the rest day omits the count, never zeroes it

    /// *** NAMED MUTANT (i) — returning "0 of N" on a rest day, instead of nil, dies here:
    /// Do-NOT #8 says an absent module disappears rather than zero-filling. ***
    func testARestDayOmitsTheCountLineRatherThanZeroingIt() {
        XCTAssertNil(RedesignHabitsResolver.countLine(isRestDay: true, marked: 0, total: 5))
        XCTAssertEqual(RedesignHabitsResolver.countLine(isRestDay: false, marked: 2, total: 5), "2 of 5")
    }

    func test_theRestDayIsAContainerDecisionAndTheScreenOnlyDrawsIt() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertTrue(flow.contains("RedesignHabitsWrites.setRestDay("))
        XCTAssertTrue(flow.contains("RedesignHabitsWrites.isRestDay("))
        let screen = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HabitsScreens.swift"))
        XCTAssertFalse(screen.contains("UserDefaults"), "the screen never reaches the store")
    }

    // MARK: - 10 · R-10 — the cue

    func test_theCueIsWrittenOnlyThroughTheWritesAndReachedFromEverySiteTheRulingNames() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertTrue(flow.contains("RedesignHabitsWrites.setCue("))
        // The four sites: the proposal row, the library add, habCustom, and the habits row.
        for target in ["case proposal(", "case habit(", "case custom"] {
            XCTAssertTrue(flow.contains(target), "the cue's target enum names \(target)")
        }
        let screen = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HabitsScreens.swift"))
        XCTAssertTrue(screen.contains("cueProposal("), "the proposal row offers the cue")
        XCTAssertTrue(screen.contains("Button(action: cueCustom)"), "habCustom offers the cue above its CTA")
        let blocks = Self.codeOnly(try Self.sourceFile("Tithe/Components/Redesign/HabitsContentBlocks.swift"))
        XCTAssertTrue(blocks.contains("onLongPressGesture"),
                      "the habits row offers the cue through the gesture the row already affords")
    }

    /// P-16 verbatim, and the affordance with it. A copy change is a founder decision, so the
    /// five options are pinned as literal strings rather than described.
    func testTheCueCopyIsPSixteenVerbatim() {
        XCTAssertEqual(RedesignHabitsScreen.Copy.cuePrompt, "When?")
        XCTAssertEqual(RedesignHabitsScreen.Copy.cueOptions,
                       ["After coffee", "After lunch", "After the session ends", "Before bed",
                        "In my own words"])
        XCTAssertEqual(RedesignHabitsScreen.Copy.restDayTitle, "Rest day")
        XCTAssertEqual(RedesignHabitsScreen.Copy.restDayLine, "Today is not counted.")
    }

    /// Every string this task adds, through the same sweep `WorthyHabitsPinTests` runs on the
    /// twenty-two nodes' copy.
    func testEveryStringThisTaskAddsObeysTheCopyLaw() {
        let strings = [RedesignHabitsScreen.Copy.cuePrompt,
                       RedesignHabitsScreen.Copy.restDayTitle,
                       RedesignHabitsScreen.Copy.restDayLine] + RedesignHabitsScreen.Copy.cueOptions
        let banned = ["failure", "punishment", "fine", "streak", "discipline", "guilt", "owed", "window"]
        for text in strings {
            for word in banned {
                XCTAssertFalse(text.lowercased().contains(word), "\"\(text)\" carries a banned word: \(word)")
            }
            XCTAssertFalse(text.contains("—"), "no em dash: \(text)")
            XCTAssertFalse(text.contains("!"), "no exclamation point: \(text)")
            XCTAssertFalse(text.contains("·"), "no middle-dot separator: \(text)")
        }
    }

    // MARK: - 11 · C-1 — the cue is announced, not only drawn

    /// Task 0's concern 1: `.accessibilityLabel(label)` overrides the children, so a cue drawn
    /// as a sub-line was invisible to VoiceOver the moment Task 1 supplied one. Both habit
    /// surfaces now announce the cue with the habit; the VALUE stays the shipped card's.
    ///
    /// *** NAMED MUTANT (j) — restoring `.accessibilityLabel(label)` on either site dies here. ***
    func test_bothHabitSurfacesAnnounceTheCueWithTheHabit() throws {
        let blocks = Self.codeOnly(try Self.sourceFile("Tithe/Components/Redesign/HabitsContentBlocks.swift"))
        XCTAssertTrue(blocks.contains("Self.announcement(label: label, cue: cue)"))
        let screen = Self.codeOnly(try Self.sourceFile(Self.claritySccreenPath))
        XCTAssertTrue(screen.contains("HabitsHabitRow.announcement(label: row.label, cue: row.cue)"))
        XCTAssertTrue(screen.contains("\"Completed\" : \"Not completed\""),
                      "the value strings stay the shipped card's")
        XCTAssertEqual(HabitsHabitRow.announcement(label: "Read ten pages", cue: ""), "Read ten pages")
        XCTAssertEqual(HabitsHabitRow.announcement(label: "Read ten pages", cue: "After coffee"),
                       "Read ten pages, After coffee")
    }

    // MARK: - 12 · The chip indexes ARE the enums' own order

    /// The container turns a chip index straight into `HabitCategory.allCases[index]` /
    /// `StressSource.allCases[index]` / `PacePreference.allCases[index]`, because the drawn
    /// lists are transcriptions of those enums in the enums' own order. Nothing in the type
    /// system holds that: reordering either list silently files a member's answers under the
    /// wrong value, and the proposal would still look plausible.
    ///
    /// *** NAMED MUTANT (l) — swapping two entries of `HabitsFixture.categories` dies here. ***
    func testTheChipIndexesAreTheEnumsOwnOrderOnEveryQuizStep() {
        XCTAssertEqual(RedesignHabitsContent.fixture.categories,
                       HabitCategory.allCases.map(\.displayName))
        XCTAssertEqual(RedesignHabitsContent.fixture.weighs,
                       StressSource.allCases.map { String($0.displayLabel.dropLast()) })
        XCTAssertEqual(RedesignHabitsContent.fixture.paces.map(\.name),
                       PacePreference.allCases.map { $0.rawValue.capitalized })
    }

    // MARK: - 13 · Fix round 1, Important 1 — the cue goes to a row that is genuinely new

    /// The defect this replaces: `addCustomHabit` wrote the cue to `records.last` whatever
    /// happened, so a THROWN `addCustom` handed the member's cue to whichever existing habit
    /// happened to be newest. The row is now identified by difference against a snapshot taken
    /// before the write, and a write that added nothing writes no cue at all.
    ///
    /// *** NAMED MUTANT (n) — restoring `records.last` dies here. ***
    func test_aCustomHabitsCueIsAttachedOnlyToTheRowThatWriteActuallyAdded() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        let body = try Self.functionBody(flow, "private func addCustomHabit(")
        XCTAssertFalse(body.contains("records.last"),
                       "the newest EXISTING row is not the row the write added")
        XCTAssertTrue(body.contains("let before = Set(records.map(\\.id))"),
                      "the snapshot is taken before the write")
        XCTAssertTrue(body.contains("RedesignHabitsMapping.newlyAdded(before: before"),
                      "the row is identified by difference, and nil when nothing was added")
        XCTAssertTrue(body.contains("HabitCategory.allCases.indices.contains(customCategory)"),
                      "minor: the category index is bounds-checked, as `toggleChip` already does")
    }

    // MARK: - 14 · Fix round 1, Important 2 (FD-79) — a retake never deactivates

    /// The shipped `saveResults` deactivates every curated habit not re-proposed, so a member's
    /// library-added habits vanished on a retake without a word. Under the flag the container
    /// snapshots what was active BEFORE the save and puts it back after. `QuizViewModel.swift`
    /// is not edited.
    ///
    /// *** NAMED MUTANT (p) — deleting the reactivation call from the `.proposal` arm dies
    /// here. ***
    func test_aRetakePutsBackEveryHabitTheShippedSaveWouldHaveDeactivated() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertTrue(flow.contains("let preservedCuratedIDs = Set(records.compactMap(\\.curatedID))"),
                      "the snapshot is taken before `saveResults`")
        XCTAssertTrue(flow.contains("reactivateAfterRetake(curatedIDs: preservedCuratedIDs)"),
                      "and it is spent after it")
        XCTAssertTrue(flow.contains("RedesignHabitsWrites.reactivate(curatedIDs:"),
                      "through the writes, which is the only place this plan changes a habit")
        // The order is the whole rule: a snapshot taken AFTER the save records the damage.
        guard let snapshot = flow.range(of: "let preservedCuratedIDs = Set(records"),
              let save = flow.range(of: "viewModel.saveResults(context: modelContext)"),
              let restore = flow.range(of: "reactivateAfterRetake(curatedIDs:") else {
            return XCTFail("the retake's three steps are not all present")
        }
        XCTAssertTrue(snapshot.lowerBound < save.lowerBound, "snapshot before save")
        XCTAssertTrue(save.lowerBound < restore.lowerBound, "restore after save")
    }

    /// Minor: a second `onAppear` (a push re-entering, a scene change) must not throw away a
    /// quiz the member is halfway through.
    func test_theQuizEntryStartsTheQuizOnceAndNotOnEveryAppearance() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertTrue(flow.contains("let isFirstAppearance = step == .loading"))
        XCTAssertTrue(flow.contains("if entry == .quiz && isFirstAppearance { startQuiz() }"))
    }

    // MARK: - 15 · C-2 — the cap is ONE rule, named by symbol on both sides of the seam

    /// ⚠️ **CORRECTED 2026-09-15 (fix plan A Task 4b, Step 0).** This pin was
    /// `test_theContainerCapsTheCustomTextRatherThanTheField` and asserted that
    /// `HabitsScreens.swift` never names `customCapped(` AT ALL — "the screen's field writes
    /// raw text; the container caps it". That reading of C-2 is what kept the display bug
    /// alive: SwiftUI pushes a value into an editing buffer only when the BOUND value CHANGES,
    /// so a cap applied anywhere except the buffer itself left the field drawing characters
    /// the save discarded (measured twice, 71 rendered and 60 saved). The screen now caps its
    /// OWN buffer.
    ///
    /// What C-2 was actually protecting survives intact and is pinned where it belongs: the
    /// flow's setter stores what the field handed it and `content` caps on the way out
    /// (`test_theCustomFieldStoresRawTextAndTheContentIsWhatCapsIt`). What this pin protects
    /// now is that there is still exactly ONE cap RULE — the shared symbol — rather than a
    /// second `prefix` transcribed into the screen, which is how the two would drift.
    func test_theCapIsOneRuleNamedBySymbolOnBothSidesOfTheSeam() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertTrue(flow.contains("RedesignHabitsMapping.customCapped("))
        let screen = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/HabitsScreens.swift"))
        XCTAssertTrue(screen.contains("RedesignHabitsMapping.customCapped("),
                      "the buffer is capped by the ONE rule, never by a local limit")
        XCTAssertFalse(screen.contains("prefix(Copy.customCharacterLimit)"),
                       "and never by a second transcription of it")
    }

    // =====================================================================
    // MARK: - 16 · Task 2 — the seeds (R-13, R-14, R-17)
    // =====================================================================

    private static let seedPath = "Tithe/Debug/HabitsSeed.swift"

    /// The fifteen wireable nodes, in the brief's own order. Named here so the behavioural pin
    /// below and the capture script cannot drift apart silently.
    /// ("fourteen" until 2026-09-16, fix wave ruling R-4b-9(ii): the count was left behind when
    /// `habViewShort` joined the list the day before, in the line immediately below.)
    /// `habViewShort` joined the list 2026-09-15 (fix plan A Task 4b, fix round 1, R-4b-6):
    /// `habView`'s own screen with a two-row practice, which is the only way to capture a live
    /// column that FITS its region. It is not one of the twenty-two and has no reference PNG.
    private static let wireableNodes = [
        "clarHabits", "clarHabitsUnset",
        "habQuizValues", "habQuizUnanswered", "habQuizWeighs", "habQuizPace",
        "habProposal", "habView", "habNone", "habAll", "habAdd", "habCustom",
        "habEmpty", "habUnreadable", "habViewShort",
    ]

    /// R-13 — a seed writes the member's REAL rows through the same entry points the flow
    /// writes through, and forces exactly one input: `habUnreadable`'s.
    ///
    /// *** NAMED MUTANT (q) — `forcesUnreadable` true for `habEmpty` dies here: the empty
    /// practice and the unreadable store are different screens with different copy (Do-NOT #9),
    /// and a seed that collapses them would make the `habEmpty` capture a lie. ***
    /// *** NAMED MUTANT (r) — `apply` inserting `SchemaV3.WorthyHabit(from:)` itself instead of
    /// calling `RedesignHabitsWrites.addCurated` dies here (R-13). ***
    func test_habitsSeedsWriteRealRowsAndForceOnlyTheUnreadableInput() throws {
        let source = try Self.sourceFile(Self.seedPath)
        let trimmed = source.trimmingCharacters(in: .whitespacesAndNewlines)
        XCTAssertTrue(trimmed.hasPrefix("#if DEBUG"), "the seed file is wholly DEBUG")
        XCTAssertTrue(trimmed.hasSuffix("#endif"), "the seed file is wholly DEBUG")

        XCTAssertEqual(HabitsSeed.nodes, Self.wireableNodes, "the fifteen wireable names")

        for node in Self.wireableNodes {
            let forced = HabitsSeed.forcesUnreadable(arguments: ["-titheSeedHabits", node])
            XCTAssertEqual(forced, node == "habUnreadable", "\(node) forces the resolver input")
        }
        XCTAssertFalse(HabitsSeed.forcesUnreadable(arguments: []), "no seed forces nothing")
        XCTAssertNil(HabitsSeed.node(arguments: ["-titheSeedHabits", "habNonsense"]),
                     "an unrecognized name is refused, never crashed on")

        let code = Self.codeOnly(source)
        let apply = try Self.functionBody(code, "static func apply(")
        // R-13: the rows go through the writes, which is where every rule that decides what
        // lands on file lives. A raw insert here would be a second, untested writer.
        XCTAssertTrue(apply.contains("RedesignHabitsWrites.addCurated("),
                      "R-13: a seeded habit is written through the flow's own entry point")
        XCTAssertFalse(code.contains("SchemaV3.WorthyHabit(from:"),
                       "R-13: the seed never mints a habit of its own")
        // The one thing `RedesignHabitsWrites` has no entry point for: a PAST day. The mark
        // entry point writes today and only today (H5), so the history behind a seeded tenure
        // is the one raw write in this file, and it is the shipped completion type.
        XCTAssertTrue(apply.contains("backdate(days:"),
                      "the tenure's history is written from apply")
        XCTAssertTrue(code.contains("SchemaV3.HabitCompletion()"),
                      "the back-dated history is the shipped completion row")
        XCTAssertFalse(code.contains("Copy."),
                       "a seed writes facts, never copy")
        // R-17: a prior walk's rest day cannot leak into a capture.
        XCTAssertTrue(apply.contains("RedesignHabitsWrites.restDayKey"),
                      "R-17: every seeded launch clears the rest day")
    }

    /// The step map: every wireable node lands on the screen its capture is named for.
    ///
    /// *** NAMED MUTANT (s) — `habAdd` mapping to `.habits` instead of `.library` dies here. ***
    func test_everySeededNodeOpensOnItsOwnStep() {
        let expected: [String: RedesignHabitsFlow.Step] = [
            "clarHabits": .habits, "clarHabitsUnset": .habits,
            "habQuizValues": .quizValues, "habQuizUnanswered": .quizValues,
            "habQuizWeighs": .quizWeighs, "habQuizPace": .quizPace,
            "habProposal": .proposal,
            "habView": .habits, "habNone": .habits, "habAll": .habits,
            "habAdd": .library, "habCustom": .custom,
            "habEmpty": .habits, "habUnreadable": .habits,
            "habViewShort": .habits,
        ]
        for node in Self.wireableNodes {
            XCTAssertEqual(HabitsSeed.stepFor(node: node), expected[node], node)
        }
        // The two Clarity nodes are the CARD, so they never open the push; every other node does.
        for node in Self.wireableNodes {
            XCTAssertEqual(HabitsSeed.opensFlow(node: node),
                           node != "clarHabits" && node != "clarHabitsUnset", node)
        }
    }

    /// The flow's seed arm, and the tab's. Both sit inside a `#if DEBUG`, and neither adds a
    /// `#if REDESIGN_ENABLED` site.
    ///
    /// *** NAMED MUTANT (t) — dropping `isUnreadable = true` from the flow's seed arm dies
    /// here: `habUnreadable` would seed an EMPTY practice and capture the wrong screen. ***
    func test_theSeedArmsAreDebugOnlyAndForceTheUnreadableInputAfterTheRead() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertTrue(flow.contains("ProcessInfo.processInfo.arguments"),
                      "the seed is read off the launch arguments, nowhere else")
        XCTAssertTrue(flow.contains("HabitsSeed.node(arguments:"))
        XCTAssertTrue(flow.contains("HabitsSeed.stepFor(node:"))
        XCTAssertTrue(flow.contains("HabitsSeed.seedQuiz(viewModel:"))
        XCTAssertFalse(flow.contains("#if REDESIGN_ENABLED"), "no new flag site")
        let seed = try Self.functionBody(flow, "private func applySeedIfNeeded(")
        XCTAssertTrue(seed.contains("isUnreadable = true"),
                      "habUnreadable forces the resolver input, after the read that would clear it")
        // The forced arm has to run AFTER the reload it overrides, or the successful fetch
        // clears it again and the node captures `.empty`.
        guard let reload = seed.range(of: "reload()"),
              let forced = seed.range(of: "HabitsSeed.forcesUnreadable(") else {
            return XCTFail("the seed arm does not both read and force")
        }
        XCTAssertTrue(reload.lowerBound < forced.lowerBound, "the force is applied after the read")

        let tab = Self.codeOnly(try Self.sourceFile(Self.clarityTabPath))
        XCTAssertTrue(tab.contains("HabitsSeed.opensFlow(node:"),
                      "the tab opens the push for every habits node but the two card nodes")
        XCTAssertTrue(tab.contains("habitsEntry = .habits"))
        XCTAssertFalse(tab.contains("#if REDESIGN_ENABLED"), "no new flag site")
    }

    // =====================================================================
    // MARK: - 17 · Fix round 1 — the two columns that could not be reached
    // =====================================================================

    private static let blocksPath = "Tithe/Components/Redesign/HabitsContentBlocks.swift"
    private static let screensPath = "Tithe/Screens/Redesign/HabitsScreens.swift"

    /// C1, half one. `HabitsFlexColumn` must grow past the proposal when its content overflows,
    /// or inside the new scroll view it claims the viewport and overflows again — the same
    /// unreachable controls, now with a scroll view that has nothing to scroll.
    ///
    /// *** NAMED MUTANT (v) — restoring `proposal.height ?? total` dies here. ***
    func test_theFlexColumnGrowsPastTheProposalWhenItsContentOverflows() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.blocksPath))
        // Scoped to `HabitsFlexColumn`: `HabitsFlowLayout` earlier in the same file has a
        // `sizeThatFits` of its own, and an unscoped search reads that one instead.
        guard let column = code.range(of: "struct HabitsFlexColumn: Layout {") else {
            return XCTFail("HabitsFlexColumn not found")
        }
        let body = try Self.functionBody(String(code[column.upperBound...]),
                                         "func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {")
        XCTAssertTrue(body.contains("max(proposal.height ?? total, contentFloor(subviews, width: width))"),
                      "a column that cannot shrink any further must report its own floor")
        XCTAssertFalse(body.contains("height: proposal.height ?? total)"),
                       "the old form claims the viewport and overflows inside the scroll view")
        // The floor is the CONTENT, not the natural total: `max(..., total)` springs every
        // spacer back to full size and moved ten of the twenty-two captures when it was tried.
        let floor = try Self.functionBody(String(code[column.upperBound...]),
                                          "private func contentFloor(_ subviews: Subviews, width: CGFloat) -> CGFloat {")
        XCTAssertTrue(floor.contains("if case .content = view[HabitsFlexRoleKey.self]"),
                      "spacers and auto floor at 0; content never shrinks")
    }

    /// C1, half two. The overflowing arms sit in a scroll view whose column is floored at the
    /// REGION height, which is what keeps a column that fits resolving exactly as before.
    ///
    /// *** NAMED MUTANT (w) — dropping `HabitsScrollFloor(regionHeight: proxy.size.height)`
    /// (or replacing it with the rejected `.frame(minHeight:)` shape, which floors without
    /// PROPOSING) dies here: the spacers would resolve against the content's own height and
    /// every capture would move. *** (Comment corrected 2026-09-15, plan 8 Task 3, R-27 — it
    /// named the rejected `minHeight` shape; the assertions below always pinned the landed one.)
    func test_theOverflowingHabitsArmsScrollAgainstTheRegionHeight() throws {
        let blocks = Self.codeOnly(try Self.sourceFile(Self.blocksPath))
        let shell = try Self.functionBody(blocks, "struct TitheHabitsShell<Content: View>: View {")
        XCTAssertTrue(shell.contains("GeometryReader { proxy in"), "the region's real height")
        XCTAssertTrue(shell.contains("ScrollView(.vertical)"))
        XCTAssertTrue(shell.contains("HabitsScrollFloor(regionHeight: proxy.size.height) { content() }"),
                      "a column that FITS must still be PROPOSED the region height, not merely floored at it")
        let floorHost = try Self.functionBody(blocks, "struct HabitsScrollFloor: Layout {")
        XCTAssertTrue(floorHost.contains("ProposedViewSize(width: width, height: regionHeight)"),
                      "the region height is proposed to the column, which is what a ScrollView does not do")
        XCTAssertTrue(floorHost.contains("max(natural, regionHeight)"),
                      "and the taller of the two is what the scroll view scrolls through")
        XCTAssertTrue(shell.contains("if scrolls {"), "off by default, so the loading shell is untouched")

        let screen = Self.codeOnly(try Self.sourceFile(Self.screensPath))
        XCTAssertTrue(screen.contains("scrolls: Self.scrolls(for: screen, isLive: isLive)"),
                      "the screen decides per arm")
        XCTAssertTrue(screen.contains("private var isLive: Bool { content != nil }"),
                      "and, for the two arms a fixture cannot overflow, per route")
        // The column the reference was captured from already overflows and relies on the
        // shrink, so those two arms scroll on BOTH routes and are byte-identical either way.
        for arm in [RedesignHabitsScreen.Screen.habits(marked: .some), .addLibrary] {
            XCTAssertTrue(RedesignHabitsScreen.scrolls(for: arm, isLive: false), "\(arm) always")
            XCTAssertTrue(RedesignHabitsScreen.scrolls(for: arm, isLive: true), "\(arm) always")
        }
        // These three can only overflow once a member's own practice is on screen.
        // (`.cue` joined them 2026-09-15, fix plan A Task 4b — it was in the fixed group below,
        // and `test_theCueArmScrollsLikeTheOtherTwoLiveGatedArms` is why it is here now.)
        for arm in [RedesignHabitsScreen.Screen.proposal, .custom, .cue] {
            XCTAssertFalse(RedesignHabitsScreen.scrolls(for: arm, isLive: false), "\(arm) fixture fits")
            XCTAssertTrue(RedesignHabitsScreen.scrolls(for: arm, isLive: true), "\(arm) live can overflow")
        }
        for arm in [RedesignHabitsScreen.Screen.quizValues(selection: .some), .quizWeighs, .quizPace,
                    .bind, .lifted, .empty, .unreadable] {
            XCTAssertFalse(RedesignHabitsScreen.scrolls(for: arm, isLive: true),
                           "\(arm) cannot grow with a practice")
        }
    }

    /// I1. The library sheet's list is `overflow:auto`, not `overflow:hidden`: 18 of the 22
    /// habits were unreachable, and so was the only control that removes one.
    ///
    /// *** NAMED MUTANT (x) — restoring `.clipped()` on the list dies here. ***
    func test_theLibrarySheetsListScrollsRatherThanClipping() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.screensPath))
        let library = try Self.functionBody(code, "private var library: some View {")
        XCTAssertTrue(library.contains("ScrollView(.vertical) { libraryList }"),
                      "`:312` is overflow:auto — every group must be reachable")
        XCTAssertTrue(library.contains("if isLive {"),
                      "the fixture arm draws the view it always drew, so habAdd cannot move")
        XCTAssertTrue(library.contains("TithePillButton(Copy.done"),
                      "and Done stays pinned below the scrolling region")
        // The list itself is unchanged: same padding, so the content at offset 0 is the same
        // pixels in both arms.
        let list = try Self.functionBody(code, "private var libraryList: some View {")
        XCTAssertTrue(list.contains("Metrics.libraryScrollTop"))
        XCTAssertTrue(list.contains("Metrics.libraryScrollBottom"))
    }

    /// R-13's cue clause: a seeded cue is a real `setCue` write, on one row of one node.
    ///
    /// *** NAMED MUTANT (y) — writing `habit.habitDescription` directly in the seed dies here. ***
    func test_aSeededCueIsWrittenThroughTheSameEntryPointTheChooserUses() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.seedPath))
        XCTAssertTrue(code.contains("RedesignHabitsWrites.setCue(habitID:"),
                      "R-13: through the writes, never onto the field")
        XCTAssertFalse(code.contains("habitDescription"),
                       "the seed never touches the field itself")
        XCTAssertTrue(code.contains("RedesignHabitsMapping.cueOption(0)"),
                      "P-16 by symbol — a seed restates no founder copy")
        XCTAssertFalse(code.contains("Copy."), "and still names no copy at all")
        XCTAssertEqual(HabitsSeed.cuedFixtureID(for: "habView"), HabitsFixture.habits.first?.id,
                       "the first row of habView carries it")
        for node in Self.wireableNodes where node != "habView" {
            XCTAssertNil(HabitsSeed.cuedFixtureID(for: node),
                         "\(node) is unchanged — the Clarity card stays on its reference")
        }
        XCTAssertEqual(RedesignHabitsMapping.cueOption(0), RedesignHabitsScreen.Copy.cueOptions[0])
        XCTAssertNil(RedesignHabitsMapping.cueOption(RedesignHabitsScreen.Copy.cueOwnWordsIndex),
                     "the own-words row is an affordance, not an answer")
        XCTAssertNil(RedesignHabitsMapping.cueOption(99))
    }

    // =====================================================================
    // MARK: - 20 · Final review fix wave (2026-09-15)
    // =====================================================================

    /// **Important 1** — C-2's cap belongs at PRESENTATION, and there is exactly one of it.
    ///
    /// The setter stores the field's raw text; `content` caps once, and everything the screen
    /// is told — the drawn value, the counter, the CTA gate — derives from that one capped
    /// string, so the counter cannot read negative and the three cannot disagree.
    ///
    /// ⚠️ **This does not make the field truncate itself, and no assertion here says it does.**
    /// Measured after the change (`fix-wave-logs/habcustom-fixed.png`): 71 characters rendered
    /// in the field, 60 saved. The field is
    /// `TextField(text: Binding(get: { resolved.customText }, set: …))`
    /// (`HabitsScreens.swift:1208-1209`) and SwiftUI pushes into an editing buffer only when
    /// the BOUND value changes — past the cap it is constant wherever the cap is applied.
    /// Closing the display finding needs the screen; it is §8 item 9 of the plan 8 report.
    ///
    /// *** NAMED MUTANT (z1) — capping in the setter again (`customText =
    /// RedesignHabitsMapping.customCapped($0)`) dies here. ***
    func test_theCustomFieldStoresRawTextAndTheContentIsWhatCapsIt() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertTrue(flow.contains("customTextChanged: { customText = $0 }"),
                      "the setter stores what was typed; a cap here freezes the binding")
        XCTAssertTrue(flow.contains("cueOwnWordsChanged: { cueOwnWords = $0 }"),
                      "and the same for the cue chooser's own-words twin")
        XCTAssertFalse(flow.contains("customText = RedesignHabitsMapping.customCapped($0)"))
        XCTAssertFalse(flow.contains("cueOwnWords = RedesignHabitsMapping.customCapped($0)"))

        let content = try Self.functionBody(flow, "private var content: RedesignHabitsContent {")
        XCTAssertTrue(content.contains("c.customText = RedesignHabitsMapping.customCapped(customText)"),
                      "the cap is applied on the way out, where the field reads its value")
        XCTAssertTrue(content.contains("c.customRemaining = RedesignHabitsMapping.customRemaining(c.customText)"),
                      "and the counter counts the CAPPED value, so it can never read negative")
        XCTAssertTrue(content.contains("c.cueOwnWords = RedesignHabitsMapping.customCapped(cueOwnWords)"))
    }

    /// The value half of the same rule, pure: seventy characters typed leave sixty stored and
    /// sixty presented, and the counter reads none left rather than "-10 left".
    func test_seventyCharactersTypedPresentSixtyAndNoneLeft() {
        let typed = String(repeating: "x", count: 70)
        let presented = RedesignHabitsMapping.customCapped(typed)
        XCTAssertEqual(presented.count, 60)
        XCTAssertEqual(RedesignHabitsMapping.customRemaining(presented), "0 left")
        XCTAssertEqual(RedesignHabitsMapping.customCapped(presented), presented,
                       "the cap is idempotent, so re-presenting a capped value never moves it")
        XCTAssertFalse(RedesignHabitsMapping.customGated(presented))
    }

    /// **Minor 1** — a proposal cue is keyed by the habit it was chosen for, never by its row.
    /// The behavioural half lives in `RedesignHabitsWritesTests`; this is the seam pin.
    ///
    /// *** NAMED MUTANT (z2) — keying `proposalCues` by `Int` and resolving through
    /// `confirmedHabits.indices` again dies here. ***
    func test_proposalCuesAreKeyedByTheHabitNotByTheRow() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertTrue(flow.contains("@State private var proposalCues: [String: String] = [:]"),
                      "the key is the habit's own curatedID")
        XCTAssertFalse(flow.contains("proposalCues: [Int: String]"))
        let apply = try Self.functionBody(flow, "private func applyProposalCues(")
        XCTAssertTrue(apply.contains("RedesignHabitsMapping.cueWrites(proposalCues, onFile:"),
                      "the pairing is a pure rule, tested on values in RedesignHabitsMappingTests")
        XCTAssertFalse(apply.contains("confirmedHabits"),
                       "a FILTERED list is the very thing an index cannot be resolved through")
        XCTAssertFalse(apply.contains("indices.contains(index)"))
        XCTAssertTrue(flow.contains("private func proposalCuratedID(at index: Int) -> String?"),
                      "the row-to-habit lookup is one named place")
    }

    /// **Minor 5 (i)** — every habit write lands through one `save`, and a `save` that throws
    /// rolls the context back before it rethrows. Without the rollback a failed multi-object
    /// write leaves the context holding changes the store never took, and the next successful
    /// save commits them.
    ///
    /// *** NAMED MUTANT (z3) — deleting `context.rollback()` from `save(_:)` dies here. ***
    func test_aThrownHabitSaveRollsTheContextBackAndRethrows() throws {
        let writes = Self.codeOnly(try Self.sourceFile(Self.writesPath))
        let save = try Self.functionBody(writes, "private static func save(")
        XCTAssertTrue(save.contains("context.rollback()"),
                      "a partial write must not survive the failure that stopped it")
        XCTAssertTrue(save.contains("throw error"),
                      "and the failure is rethrown, for the container to resolve as unreadable")
        guard let rollback = save.range(of: "context.rollback()"),
              let rethrow = save.range(of: "throw error") else {
            return XCTFail("the rollback and the rethrow are not both present")
        }
        XCTAssertTrue(rollback.lowerBound < rethrow.lowerBound, "roll back, then rethrow")
        XCTAssertEqual(writes.components(separatedBy: "context.save()").count - 1, 1,
                       "exactly one `context.save()` in the file: no write can bypass the rollback")
    }
    // =====================================================================
    // MARK: - 21 · Fix plan A Task 4b (2026-09-15)
    // =====================================================================

    /// **Step 0.** The field TRUNCATES ITSELF at the cap. Plan 8's wave applied the cap at
    /// presentation and measured the field still drawing past it (71 rendered, 60 saved):
    /// SwiftUI pushes into an editing buffer only when the BOUND value CHANGES, and a capped
    /// bound value is constant past the cap. The buffer is therefore the field's own `@State`
    /// and the truncation happens on change of THAT.
    ///
    /// The assertions read the two call sites, not the declaration: a `@State` that nothing
    /// binds would satisfy a token scan and draw exactly the bug this closes (R-3-F3).
    ///
    /// *** NAMED MUTANT (4b-a) — dropping the custom field's `.onChange` truncation dies
    /// here. ***
    func test_theCustomAndCueFieldsTruncateTheirOwnBuffersAtTheCap() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.screensPath))

        let custom = try Self.functionBody(code, "private var custom: some View {")
        XCTAssertTrue(custom.contains("TextField(\"\", text: $customFieldText)"),
                      "the field binds its OWN buffer; a get/set binding cannot be pushed into")
        XCTAssertTrue(custom.contains(".onChange(of: customFieldText) { _, typed in"),
                      "and the buffer is what the cap is applied to")
        XCTAssertTrue(custom.contains("let capped = RedesignHabitsMapping.customCapped(typed)"),
                      "one cap rule, by symbol — never a second prefix")
        XCTAssertTrue(custom.contains("if capped != typed { customFieldText = capped }"),
                      "the sixty-first character does not survive being typed")
        XCTAssertTrue(custom.contains("customTextChanged(capped)"),
                      "and what leaves for the container is the capped value")
        XCTAssertTrue(custom.contains(".onAppear { customFieldText = resolved.customText }"),
                      "the buffer opens on what the content carries")
        XCTAssertFalse(custom.contains("Binding(get: { resolved.customText }"),
                       "the old binding is the bug, not a fallback")

        let cue = try Self.functionBody(code, "private var cueColumn: some View {")
        XCTAssertTrue(cue.contains("TextField(\"\", text: $cueFieldText)"))
        XCTAssertTrue(cue.contains(".onChange(of: cueFieldText) { _, typed in"))
        XCTAssertTrue(cue.contains("let capped = RedesignHabitsMapping.customCapped(typed)"))
        XCTAssertTrue(cue.contains("if capped != typed { cueFieldText = capped }"))
        XCTAssertTrue(cue.contains("cueOwnWordsChanged(capped)"))
        XCTAssertTrue(cue.contains(".onAppear { cueFieldText = resolved.cueOwnWords }"),
                      "a cue already on file opens the chooser with its own words in the field")
        XCTAssertFalse(cue.contains("Binding(get: { resolved.cueOwnWords }"))
    }

    /// **Step 0, the second half.** No DRAWN cue exceeds what `setCue` stores. The write caps
    /// at sixty (`RedesignHabitsWrites.setCue`), so a row drawing more would promise the member
    /// a cue they will not get back.
    ///
    /// *** NAMED MUTANT (4b-b) — `c.cueChosen = customCue` (the uncapped form) dies here. ***
    func test_noDrawnCueExceedsWhatTheWriteStores() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        let content = try Self.functionBody(flow, "private var content: RedesignHabitsContent {")
        XCTAssertTrue(content.contains("c.cueChosen = RedesignHabitsMapping.customCapped(customCue)"),
                      "habCustom's drawn cue is capped where it is drawn")
        XCTAssertFalse(content.contains("c.cueChosen = customCue"))
        // And the value half, pure: the proposal mapping caps every cue it hands out.
        let long = String(repeating: "x", count: 70)
        let capped = RedesignHabitsMapping.customCapped(long)
        XCTAssertEqual(capped.count, RedesignHabitsScreen.Copy.customCharacterLimit)
        XCTAssertEqual(RedesignHabitsMapping.customCapped(capped), capped, "idempotent")
    }

    /// **Step 1(a).** A rest day is chosen for A DAY. `onAppear` fires once, so an app left
    /// open across midnight kept suppressing the count line into a day the member never
    /// rested. The scene coming back to `.active` re-asks the same question.
    ///
    /// *** NAMED MUTANT (4b-c) — dropping the `scenePhase` `.onChange` dies here. ***
    func test_theRestDayIsReReadWhenTheSceneBecomesActive() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertTrue(flow.contains("@Environment(\\.scenePhase) private var scenePhase"))
        let body = try Self.functionBody(flow, "var body: some View {")
        XCTAssertTrue(body.contains(".onChange(of: scenePhase) { _, phase in"),
                      "the seam is the CALL on the body, not the property")
        XCTAssertTrue(body.contains("if phase == .active { refreshRestDay() }"),
                      "and only coming back to the foreground re-reads")
        XCTAssertEqual(body.components(separatedBy: "refreshRestDay()").count - 1, 2,
                       "both the first appearance and the foreground read through one named place")
        XCTAssertFalse(body.contains("isRestDay = RedesignHabitsWrites.isRestDay()"),
                       "and never through a second inline read beside it")
        let refresh = try Self.functionBody(flow, "private func refreshRestDay() {")
        XCTAssertTrue(refresh.contains("isRestDay = RedesignHabitsWrites.isRestDay()"),
                      "R-12: through the writes, and nowhere else")
    }

    /// **Step 1(b).** The cue chooser grows: "In my own words" mounts a 22pt field and its rail
    /// under five option rows, and a field the keyboard is up for must be reachable. Live-gated
    /// like `.proposal` and `.custom`; `.cue` is not one of the twenty-two and no fixture route
    /// reaches it, so no capture can move either way.
    ///
    /// *** NAMED MUTANT (4b-d) — dropping `.cue` from the live-gated arms dies here. ***
    func test_theCueArmScrollsLikeTheOtherTwoLiveGatedArms() throws {
        XCTAssertTrue(RedesignHabitsScreen.scrolls(for: .cue, isLive: true),
                      "the own-words field must be reachable under the options")
        XCTAssertFalse(RedesignHabitsScreen.scrolls(for: .cue, isLive: false),
                       "and the fixture route is inert, exactly as the other two are")
        let code = Self.codeOnly(try Self.sourceFile(Self.screensPath))
        let scrolls = try Self.functionBody(code, "static func scrolls(for screen: Screen, isLive: Bool) -> Bool {")
        XCTAssertTrue(scrolls.contains("case .proposal, .custom, .cue: return isLive"),
                      "one arm list, three live-gated arms")
        XCTAssertTrue(scrolls.contains("case .habits, .addLibrary: return true"),
                      "and the two the reference was captured from are unconditional")
    }

    /// **Step 1(c).** A cue chosen for a PROPOSAL is drawn on its row, before "Keep these"
    /// writes it. Until now it lived only in the flow's `proposalCues` and a member who set one
    /// had no way to see they had.
    ///
    /// *** NAMED MUTANT (4b-e) — passing `cues: [:]` at the call site dies here. ***
    func test_aChosenProposalCueIsDrawnOnItsRowBeforeKeepThese() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        let content = try Self.functionBody(flow, "private var content: RedesignHabitsContent {")
        let call = content.replacingOccurrences(of: "\n", with: " ")
            .split(separator: " ").joined(separator: " ")
        XCTAssertTrue(call.contains("RedesignHabitsMapping.proposals(viewModel.recommendedHabits, cues: proposalCues)"),
                      "the CALL carries the cues — a mapping that can take them proves nothing")

        let code = Self.codeOnly(try Self.sourceFile(Self.screensPath))
        let row = try Self.functionBody(code, "private func proposalRow(_ row: RedesignProposalContent, index: Int) -> some View {")
        XCTAssertTrue(row.contains("if !row.cue.isEmpty {"), "Do-NOT #8: empty draws nothing")
        XCTAssertTrue(row.contains("Text(row.cue)"))
        XCTAssertTrue(row.contains("HabitsMetrics.romanCue135"),
                      "the habits row's own cue treatment, so one habit reads the same on both")

        // The value half, pure. The cue follows the HABIT, is capped, and a fixture row has none.
        let walk = CuratedHabit.library[0]
        let long = String(repeating: "y", count: 70)
        let drawn = RedesignHabitsMapping.proposals([walk], cues: [walk.id: long])
        XCTAssertEqual(drawn.first?.cue.count, RedesignHabitsScreen.Copy.customCharacterLimit,
                       "a drawn cue never exceeds what setCue stores")
        XCTAssertEqual(RedesignHabitsMapping.proposals([walk]).first?.cue, "",
                       "no cues, no sub-line")
        XCTAssertTrue(RedesignHabitsContent.fixture.proposals.allSatisfy { $0.cue.isEmpty },
                      "so habProposal is byte-identical")
    }

    /// **Step 0b (FD-81, the founder's own words).** "the spacing between the top 3 lines of
    /// text on these screens is quite cramped - ensure you incorporate a bit of breathing room
    /// for optimal user experience."
    ///
    /// The room is drawn INSIDE `countRow`, which is one `.content` item of
    /// `HabitsFlexColumn` — measured, not chosen: on the seeded `habView` capture the column
    /// overflows and all five of its `HabitsFlexSpacer`s resolve to ZERO, so a sixth would
    /// have resolved to zero beside them. Content never shrinks, which is what makes this room
    /// real (`hab-walk-a1-hero-spacing-before.png` → `hab-walk-a1-hero-spacing.png`: the
    /// sub-to-hero ink gap 8.33 → 34.33 pt, the hero-to-count gap 14.33 → 16.33 pt).
    ///
    /// ⚠️ **CORRECTED 2026-09-15 (fix round 1, R-4b-6 and R-4b-7).** Round 0 pinned the
    /// helper's DECLARATION and nothing else, so a build that declared `tenureHero` and drew it
    /// nowhere satisfied it (R-3-F3); and it said nothing about the flex rungs the fixed ones
    /// were supposed to REPLACE, which is how the 52 pt double gap on a short live column got
    /// past it.
    ///
    /// *** NAMED MUTANT (4b-f) — dropping the spacer BELOW the hero dies here. ***
    /// *** NAMED MUTANT (4b-g) — deleting the rest-day branch's `tenureHero` CALL dies here. ***
    /// *** NAMED MUTANT (4b-h) — leaving the flex rung above `countRow` at its full size on the
    /// live arm (`HabitsFlexSpacer(Metrics.habitsCountGap)`) dies here: that is the 52 pt
    /// stack. ***
    func test_theTenureHeroCarriesItsOwnBreathingRoomAndTheFixtureBranchDoesNot() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.screensPath))
        let hero = try Self.functionBody(code, "private var tenureHero: some View {")
        XCTAssertTrue(hero.contains("Color.clear.frame(height: Metrics.heroBreathAbove)"),
                      "room between the sub-line and the hero")
        XCTAssertTrue(hero.contains("Color.clear.frame(height: Metrics.heroBreathBelow)"),
                      "and between the hero and the count line")
        XCTAssertTrue(hero.contains("Text(resolved.tenureLabel)"), "with the figure between them")

        // R-4b-7 — the two CALL SITES, which is what actually draws it. Both live arms of
        // `countRow`: the rest-day one (where the hero survives a rest day) and the one with
        // the count caption under it.
        let drawn = try Self.functionBody(code, "private func countRow(rows: [RedesignHabitRowContent]) -> some View {")
        XCTAssertTrue(drawn.contains("if !resolved.tenureLabel.isEmpty { tenureHero }"),
                      "the rest-day arm draws the hero when there is one")
        XCTAssertEqual(drawn.components(separatedBy: "tenureHero").count - 1, 2,
                       "both live arms draw it — a declaration nothing calls is not a hero")

        // R-4b-6 — the fixed rungs REPLACE the flex ones on this arm rather than stacking on
        // them. A short live column does not overflow, so a flex rung left at full size beside
        // a fixed one of the same size reads as two rungs.
        let column = try Self.functionBody(code, "private var habitsColumn: some View {")
        XCTAssertTrue(column.contains("HabitsFlexSpacer(usesFixedHeadRoom ? 0 : Metrics.habitsCountGap)"),
                      "the head-to-count flex rung stands down when the fixed one stands in")
        XCTAssertFalse(column.contains("HabitsFlexSpacer(Metrics.habitsCountGap)"),
                       "the unconditional form is the 52 pt stack")
        // ⚠️ **CORRECTED 2026-09-16 (copy test / FD-85 (a)).** Until today this block asserted
        // TWO flex rungs in the head block and a `headlineBreath` padding on the sub between
        // them. The copy test cut that sub ("Small, repeatable actions that compound."), which
        // left the two rungs adjacent with nothing between them to separate — the cut plan's
        // Gap Audit item 1. They were collapsed to ONE, and it is the head-to-count rung
        // asserted above, whose fixed twin `heroBreathAbove` is the same number. Measured on
        // the live seeded `habView` before and after (`inkbands.mjs`, content column):
        // headline -> 23.00 -> sub -> 34.33 -> hero became headline -> 36.33 -> hero; on the
        // fixture arm headline -> 28.33 -> count became headline -> 22.67 -> count.
        //
        // The two rung constants went with the sub rather than being left declared and undrawn
        // (R-4b-8's rule, the one that retired `tenureHeroGap`), so THIS is the pin that holds
        // the collapse: one rung in the column, and neither retired metric anywhere in the file.
        //
        // The named mutant (w5-head-breath) that guarded `headlineBreath`'s call site is
        // retired with the rung it guarded and replaced by (t1-head-rung) below.
        //
        // *** NAMED MUTANT (t1-head-rung) — restoring the second head-block rung
        // (`HabitsFlexSpacer(usesFixedHeadRoom ? 0 : Metrics.habitsCountGap)` ->
        // `HabitsFlexSpacer(usesFixedHeadRoom ? 0 : 10)\n            HabitsFlexSpacer(usesFixedHeadRoom ? 0 : Metrics.habitsCountGap)`):
        // dies here, on the rung count. ***
        XCTAssertEqual(column.components(separatedBy: "HabitsFlexSpacer(usesFixedHeadRoom").count - 1, 1,
                       "the head block is ONE rung: the sub the other one separated is gone")
        XCTAssertFalse(code.contains("habitsHeadGap"),
                       "the headline-to-sub rung is retired, not left for a later reader")
        XCTAssertFalse(code.contains("headlineBreath"),
                       "and so is its fixed twin on the live arm")
        XCTAssertTrue(code.contains("private var usesFixedHeadRoom: Bool { !resolved.tenureLabel.isEmpty }"),
                      "one predicate, and it is the hero's own arm")

        // The fixture branch — `tenureLabel.isEmpty`, which is every one of the twenty-two — is
        // the count row it always was, and carries neither.
        let countRow = try Self.functionBody(code, "private func countRow(rows: [RedesignHabitRowContent]) -> some View {")
        guard let fixtureArm = countRow.range(of: "} else if resolved.tenureLabel.isEmpty {"),
              let heroArm = countRow.range(of: "        } else {\n") else {
            return XCTFail("the count row's three arms are not where the pin reads them")
        }
        let fixtureBranch = String(countRow[fixtureArm.upperBound..<heroArm.lowerBound])
        XCTAssertTrue(fixtureBranch.contains("HStack(alignment: .firstTextBaseline, spacing: Metrics.countGap)"),
                      "the fixture arm is the baseline-aligned count row, untouched")
        XCTAssertFalse(fixtureBranch.contains("heroBreath"),
                       "no fixture capture can reach the new room")
        XCTAssertFalse(fixtureBranch.contains("tenureHero"))
        XCTAssertTrue(RedesignHabitsContent.fixture.tenureLabel.isEmpty,
                      "and the fixture carries no tenure at all, which is what routes it there")

        // Both values are the screen's own rungs, not new numbers, and below stays the smaller:
        // the count line is the hero's caption, not a third equal fact.
        XCTAssertEqual(RedesignHabitsScreen.Metrics.heroBreathAbove,
                       RedesignHabitsScreen.Metrics.habitsCountGap)
        XCTAssertEqual(RedesignHabitsScreen.Metrics.heroBreathBelow, HabitsMetrics.headGap)
        XCTAssertLessThan(RedesignHabitsScreen.Metrics.heroBreathBelow,
                          RedesignHabitsScreen.Metrics.heroBreathAbove)
        // R-4b-8: the rung the hero branches used before FD-81 is gone, not left behind for a
        // later reader to reach for.
        XCTAssertFalse(Self.codeOnly(try Self.sourceFile(Self.screensPath)).contains("tenureHeroGap"),
                       "a metric nothing draws is a metric that will be drawn by mistake")
    }

    // =====================================================================
    // MARK: - 22 · Silent-failure hunt #16 (2026-09-20)
    // =====================================================================

    /// Hunt #16 (2026-09-20). Six catch arms logged and nothing else (`RedesignHabitsFlow.swift`
    /// — `markHabit`, `toggleLibrary`, `addCustomHabit`, `reactivateAfterRetake`,
    /// `applyProposalCues`, `writeCue`): the row did not move, no haptic fired, and
    /// `addCustomHabit` cleared `customText`/`customCue` UNCONDITIONALLY, so a failed write ate
    /// what the member had typed. The flow already owns the state that says so (`isUnreadable`,
    /// `:66`, drawn since the habits plan).
    /// *** NAMED MUTANT (habits-failure-is-a-log-line) — restore a bare `TitheLog…error` catch
    ///     with no `isUnreadable = true`: dies on the first assertion. ***
    /// *** NAMED MUTANT (habits-eats-your-typing) — move `customText = ""` back above the
    ///     guard: dies on the second. ***
    func test_aFailedHabitWriteIsSeenAndKeepsWhatTheMemberTyped() throws {
        let code = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        // Scoped from `setUnreadable()`'s own declaration onward: `reload()`'s catch (above it,
        // stripped of the `// MARK: - The writes` comment `codeOnly` removes) ALSO names
        // "RedesignHabitsFlow:" and already raises unreadable inline (H9's own pin,
        // `test_theFlowResolvesAThrownFetchAsUnreadableNeverEmpty`, requires the literal
        // `isUnreadable = true` inside `reload()`'s own body) — it is the read failure this fix
        // follows, not one of the six write arms it corrects.
        guard let writesSection = code.range(of: "private func setUnreadable() {") else {
            return XCTFail("setUnreadable() moved or was renamed")
        }
        let writesCode = String(code[writesSection.upperBound...])
        // every catch that follows a RedesignHabitsWrites call raises the unreadable state
        let catches = writesCode.components(separatedBy: "} catch {").dropFirst()
        var scanned = 0
        for (i, arm) in catches.enumerated() where arm.contains("RedesignHabitsFlow:") {
            scanned += 1
            XCTAssertTrue(arm.prefix(400).contains("setUnreadable()"),
                          "catch arm \(i) still only logs")
        }
        XCTAssertEqual(scanned, 6, "hunt #16 found six logging-only arms; this must scan all six")
        XCTAssertTrue(code.contains("private func setUnreadable()"), "one named place, not six copies")
        // Whitespace-independent: a raw `"""`-literal substring check is blind to indentation
        // (a real closing brace is never at column 0), so this walks TRIMMED lines instead —
        // the shape of the old bug is a bare `}` immediately followed by the unconditional
        // clear, wherever either is indented.
        let trimmedLines = code.split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }
        for (i, line) in trimmedLines.enumerated() where line == "}" {
            XCTAssertFalse(i + 1 < trimmedLines.count && trimmedLines[i + 1] == "customText = \"\"",
                           "the field is cleared right after a catch's closing brace, unconditionally")
        }
        XCTAssertTrue(code.contains("guard wroteSuccessfully else { return }"),
                      "a failed add keeps the member's text on screen")
    }

    // =====================================================================
    // MARK: - 23 · Hunt #16, fix round 1 (2026-09-20) — T5-1
    // =====================================================================

    /// T5-1 (controller ruling). Round 0 raised `isUnreadable` in six catches but left an
    /// unconditional `reload()` running right after four of them in the SAME call — `markHabit`,
    /// `toggleLibrary`'s catch, the `.proposal` step (which wraps `reactivateAfterRetake` and
    /// `applyProposalCues`), and `commitCue`'s `.habit` arm. `reload()` re-reads the store and,
    /// if that read still succeeds (the write-only failure the four arms exist for), sets
    /// `isUnreadable = false` again before any frame renders — so a failed mark is silent again:
    /// no haptic, the row does not move, nothing on screen. This is a NO-VIEWINSPECTOR file
    /// (house convention, see this file's header), so `markHabit` etc. are `private` on a
    /// `View` struct and cannot be invoked from XCTest even with `@testable import` (`private`
    /// is file-scoped, not upgraded by `@testable`) — there is no live-fake seam to inject a
    /// throwing write. This pin instead proves the CONTROL-FLOW SHAPE that makes the bug
    /// structurally impossible: every `reload()` that follows a possibly-failing write is either
    /// inside the `do` block (unreachable once `catch` runs) or gated on the same `isUnreadable`
    /// the catch just set — never a bare, unconditional statement after the failure branch.
    ///
    /// *** NAMED MUTANT (habits-reload-after-failure) — restore `markHabit`'s trailing
    ///     unconditional `reload()` after the `do`/`catch` (the pre-round-1 shape): dies on the
    ///     "nothing follows the catch" assertion. ***
    func test_aFailedWriteEndsTheCallUnreadableAndDoesNotReloadInTheSameCall() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))

        func trimmed(_ body: String) -> [String] {
            body.split(separator: "\n", omittingEmptySubsequences: false)
                .map { $0.trimmingCharacters(in: .whitespaces) }
        }

        // Arm 1 — markHabit: `reload()` is the do-block's own last statement (only reached on
        // success); the catch never reloads; and nothing at all follows the catch's closing
        // brace — the exact shape the named mutant restores.
        let markBody = try Self.functionBody(flow, "private func markHabit(")
        let markLines = trimmed(markBody).filter { !$0.isEmpty }
        guard let markCatch = markLines.firstIndex(of: "} catch {") else {
            return XCTFail("markHabit's catch not found")
        }
        XCTAssertEqual(markLines[markCatch - 1], "reload()",
                       "the mark's reload is the do-block's own last statement, on the success path only")
        XCTAssertFalse(markLines[markCatch...].contains("reload()"),
                       "a failed mark must not reload — that would overwrite the unreadable state")
        XCTAssertEqual(markLines.last, "}",
                       "nothing follows the catch: mutant (habits-reload-after-failure) restores a trailing reload() here")

        // Arm 2 — toggleLibrary: the do-block's two reloads are naturally skipped by `catch`
        // (Swift do/catch semantics); the catch itself must not reload a second time.
        let libraryBody = try Self.functionBody(flow, "private func toggleLibrary(")
        let libraryLines = trimmed(libraryBody).filter { !$0.isEmpty }
        guard let libraryCatch = libraryLines.firstIndex(of: "} catch {") else {
            return XCTFail("toggleLibrary's catch not found")
        }
        XCTAssertFalse(libraryLines[libraryCatch...].contains("reload()"),
                       "a failed library change must not reload — that would overwrite the unreadable state")

        // Arm 3 — the `.proposal` step wraps `reactivateAfterRetake` and `applyProposalCues`,
        // either of which can have already raised `isUnreadable`; the shared `reload()` after
        // both is gated on that SAME existing state (no new state added).
        let primaryBody = try Self.functionBody(flow, "private func primary(")
        guard let proposalStart = primaryBody.range(of: "case .proposal:"),
              let libraryStart = primaryBody.range(of: "case .library:") else {
            return XCTFail("primary()'s .proposal/.library cases not found")
        }
        let proposalCase = String(primaryBody[proposalStart.upperBound..<libraryStart.lowerBound])
        XCTAssertTrue(proposalCase.contains("if !isUnreadable { reload() }"),
                      "a retake or cue-apply failure already set isUnreadable; the shared reload is gated on it")
        XCTAssertFalse(trimmed(proposalCase).contains("reload()"),
                       "no bare, ungated reload() left beside the gated one")

        // Arm 4 — commitCue's `.habit` arm: `writeCue` may have raised `isUnreadable`; the
        // reload that shows the write is gated the same way.
        let commitBody = try Self.functionBody(flow, "private func commitCue(")
        guard let habitStart = commitBody.range(of: "case .habit(let id):"),
              let proposalCaseStart = commitBody.range(of: "case .proposal(let index):") else {
            return XCTFail("commitCue's .habit/.proposal cases not found")
        }
        let habitCase = String(commitBody[habitStart.upperBound..<proposalCaseStart.lowerBound])
        XCTAssertTrue(habitCase.contains("if !isUnreadable { reload() }"),
                      "a cue write failure already set isUnreadable; this reload is gated on it")
        XCTAssertFalse(trimmed(habitCase).contains("reload()"),
                       "no bare, ungated reload() left beside the gated one")
    }

    /// The "Try again" control on the unreadable screen itself: `primary()`'s `.habits` case,
    /// reached only when `screen == .unreadable`. This one stays UNCONDITIONAL — it is the
    /// member's deliberate retry, and a successful re-read is exactly what should clear the
    /// unreadable state.
    func test_theUnreadableScreensTryAgainReloadsUnconditionally() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        let primaryBody = try Self.functionBody(flow, "private func primary(")
        guard let habitsStart = primaryBody.range(of: "case .habits:"),
              let quizValuesStart = primaryBody.range(of: "case .quizValues:") else {
            return XCTFail("primary()'s .habits/.quizValues cases not found")
        }
        let habitsCase = String(primaryBody[habitsStart.upperBound..<quizValuesStart.lowerBound])
        XCTAssertTrue(habitsCase.contains("if screen == .unreadable { reload() }"),
                      "RedesignHabitsFlow.swift — primary()'s .habits arm: Try again's own reload")
    }

    // =====================================================================
    // MARK: - 24 · Hunt #16, fix round 2 (2026-09-20) — T5-2
    // =====================================================================

    /// T5-2 (controller ruling). Round 1's pin (`test_aFailedWriteEndsTheCallUnreadableAnd…`)
    /// inspected four named functions and missed a fifth site of the identical bug:
    /// `primary()`'s `.library` case (Done) reloads unconditionally, and the library sheet draws
    /// no unreadable state of its own while open, so a `toggleLibrary` failure inside it looks
    /// fine right up until Done's reload silently re-reads the (still healthy) store and clears
    /// the flag before a frame shows it. Re-auditing every `reload()` call site in the file (by
    /// content, per the standing rule) found a SECOND, un-named instance of the same shape:
    /// `addCustomHabit`'s reload after `writeCue(cue, to: added)` — a failed cue write there is
    /// equally unprotected.
    ///
    /// This widens the pin to ALL eleven `reload()` call sites in the file. Every one is exactly
    /// one of:
    ///   (a) inside a `do` block's SUCCESS path — Swift's own do/catch semantics skip it once
    ///       `catch` runs, so no `isUnreadable` check is needed;
    ///   (b) the literal guard `if !isUnreadable { reload() }`; or
    ///   (c) a named, one-line-justified exception to (a)/(b) — the initial load, the DEBUG
    ///       seed helper, "Try again", and `addCustomHabit`'s FIRST reload (already unreachable
    ///       on failure through an earlier `guard wroteSuccessfully else { return }`, not an
    ///       `isUnreadable` check at the call site itself).
    /// The total count is pinned so a twelfth, unaudited site fails loudly instead of silently.
    ///
    /// *** NAMED MUTANT (habits-library-done-clears-failure) — remove the `.library` gate
    ///     (restore a bare `reload()`): dies on the `.library` case assertion below. ***
    func test_everyReloadCallSiteInTheFlowIsSafeGatedOrNamed() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))

        func trimmedNonEmpty(_ body: String) -> [String] {
            body.split(separator: "\n", omittingEmptySubsequences: false)
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
        }

        // The count anchor: every line that CALLS `reload()` (never the declaration itself).
        // 3 (a) + 4 (b) + 4 (c) = 11, checked individually below.
        let allLines = trimmedNonEmpty(flow)
        let callSites = allLines.filter { $0.contains("reload()") && !$0.hasPrefix("private func reload()") }
        XCTAssertEqual(callSites.count, 11,
                       "a reload() call site was added or removed without updating this audit")

        // (c) 1/4 — the flow's very first read, in `onAppear`. Nothing has run yet to raise
        // `isUnreadable`, so there is nothing to protect against.
        let bodyProp = try Self.functionBody(flow, "var body: some View {")
        let bodyLines = trimmedNonEmpty(bodyProp)
        guard let refreshIdx = bodyLines.firstIndex(of: "refreshRestDay()") else {
            return XCTFail("onAppear's refreshRestDay() not found")
        }
        XCTAssertEqual(bodyLines[refreshIdx + 1], "reload()",
                       "(c) initial load: the flow's first read, before anything could have set isUnreadable")

        // (c) 2/4 — the DEBUG-only seed helper. Not a member write-failure path; its own forced
        // arm runs AFTER this reload deliberately (documented on `applySeedIfNeeded` itself).
        let seedBody = try Self.functionBody(flow, "private func applySeedIfNeeded() {")
        let seedLines = trimmedNonEmpty(seedBody)
        guard let seedQuizIdx = seedLines.firstIndex(where: { $0.hasPrefix("HabitsSeed.seedQuiz(viewModel:") }) else {
            return XCTFail("applySeedIfNeeded's HabitsSeed.seedQuiz( call not found")
        }
        XCTAssertEqual(seedLines[seedQuizIdx + 1], "reload()",
                       "(c) DEBUG-only seed helper, not a member write-failure path")

        // (c) 3/4 — "Try again": the member's deliberate retry. A successful re-read is exactly
        // what should clear the unreadable state. (Also its own dedicated pin, above.)
        XCTAssertTrue(flow.contains("if screen == .unreadable { reload() }"),
                      "(c) Try again: the deliberate retry this whole screen exists for")

        let primaryBody = try Self.functionBody(flow, "private func primary(")
        // CORRECTED 2026-09-20 (whole-plan review F7): `throw XCTSkip(...)` reported this test
        // GREEN (as a skip) when a case marker went missing — reordering or renaming `primary()`'s
        // cases silently dropped the four strongest assertions below. `XCTFail` reports the failure
        // for real; the function still throws so callers keep compiling with `try`.
        func primaryCase(_ start: String, upTo end: String) throws -> String {
            guard let s = primaryBody.range(of: start), let e = primaryBody.range(of: end) else {
                XCTFail("primary() case \(start) or \(end) not found")
                throw NSError(domain: "RedesignHabitsFlowPinTests", code: 1, userInfo: [
                    NSLocalizedDescriptionKey: "primary() case \(start) or \(end) not found"
                ])
            }
            return String(primaryBody[s.upperBound..<e.lowerBound])
        }

        // (b) 1/4 — `.proposal`: a retake or cue-apply failure already raised isUnreadable.
        let proposalCase = try primaryCase("case .proposal:", upTo: "case .library:")
        XCTAssertTrue(proposalCase.contains("if !isUnreadable { reload() }"), "(b) .proposal")

        // (b) 2/4 — `.library` (Done): THE site this round exists to fix. The sheet shows no
        // unreadable state of its own while open, so Done's reload must not be what silently
        // clears a failure that happened inside it.
        let libraryCase = try primaryCase("case .library:", upTo: "case .custom:")
        XCTAssertTrue(libraryCase.contains("if !isUnreadable { reload() }"),
                      "(b) .library / Done: a toggleLibrary failure inside the sheet must survive Done")
        XCTAssertFalse(trimmedNonEmpty(libraryCase).contains("reload()") &&
                       !libraryCase.contains("if !isUnreadable { reload() }"),
                       "no bare, ungated reload() left in .library")

        // (a) 1/4+2/4 — `markHabit`: reload is the do-block's own last statement (round 1's own
        // pin re-verifies the exact shape); counted here for the total.
        let markBody = try Self.functionBody(flow, "private func markHabit(")
        XCTAssertEqual(trimmedNonEmpty(markBody).filter { $0 == "reload()" }.count, 1,
                       "(a) markHabit: exactly one reload(), inside the do block")

        // (a) 3/4+4/4 — `toggleLibrary`: BOTH branches' reloads sit inside the `do` block, ahead
        // of the write's own `try` succeeding; Swift's do/catch skips them on throw.
        let toggleLibraryBody = try Self.functionBody(flow, "private func toggleLibrary(")
        guard let toggleCatch = toggleLibraryBody.range(of: "} catch {") else {
            return XCTFail("toggleLibrary's catch not found")
        }
        let toggleDoBlock = String(toggleLibraryBody[..<toggleCatch.lowerBound])
        XCTAssertEqual(trimmedNonEmpty(toggleDoBlock).filter { $0 == "reload()" }.count, 2,
                       "(a) toggleLibrary: both reloads sit in the do block, before its own catch")

        // (c) 4/4 — `addCustomHabit`'s FIRST reload: unreachable on failure through the earlier
        // `guard wroteSuccessfully else { return }`, not a call-site `isUnreadable` check.
        let addCustomBody = try Self.functionBody(flow, "private func addCustomHabit() {")
        guard let wroteGuard = addCustomBody.range(of: "guard wroteSuccessfully else { return }") else {
            return XCTFail("addCustomHabit's wroteSuccessfully guard not found")
        }
        let afterGuard = String(addCustomBody[wroteGuard.upperBound...])
        let afterGuardLines = trimmedNonEmpty(afterGuard)
        guard let firstReloadIdx = afterGuardLines.firstIndex(of: "reload()") else {
            return XCTFail("addCustomHabit's first reload() not found after its wroteSuccessfully guard")
        }
        XCTAssertEqual(afterGuardLines[..<firstReloadIdx].filter { $0 == "reload()" }.count, 0,
                       "(c) addCustomHabit's first reload is the first statement after the early-return guard")

        // (b) 3/4 — `addCustomHabit`'s SECOND reload, after `writeCue(cue, to: added)`. Found by
        // this round's audit, not named by the controller: `writeCue` can fail here too, and an
        // unconditional reload would silently clear the flag it just set.
        guard let writeCueCall = afterGuard.range(of: "writeCue(cue, to: added)") else {
            return XCTFail("addCustomHabit's writeCue(cue, to: added) call not found")
        }
        let afterWriteCue = String(afterGuard[writeCueCall.upperBound...])
        XCTAssertTrue(afterWriteCue.contains("if !isUnreadable { reload() }"),
                      "(b) addCustomHabit's second reload (the cue write) is gated the same way")

        // (b) 4/4 — `commitCue`'s `.habit` arm (round 1's own pin re-verifies the exact shape);
        // counted here for the total.
        let commitBody = try Self.functionBody(flow, "private func commitCue(")
        XCTAssertTrue(commitBody.contains("if !isUnreadable { reload() }"), "(b) commitCue .habit")
    }

    /// D18 (UX audit 2026-09-20): the step cross-fade was a bare `.animation(.easeOut(duration:
    /// 0.24), value: step)` — the one transition in this tree that never checked Reduce Motion.
    /// Fixed the same way every other screen in this file's own directory already does
    /// (`RedesignSetupFlow.swift`'s own `.animation(TitheAnimation.motion(...), value:)`): the
    /// base animation and duration are unchanged, wrapped so Reduce Motion turns it into `nil`.
    ///
    /// Named mutant: unwrap back to the bare `.easeOut(duration: 0.24)` — dies here.
    func test_theStepCrossFadeHonoursReduceMotion() throws {
        let flow = Self.codeOnly(try Self.sourceFile(Self.flowPath))
        XCTAssertTrue(flow.contains("@Environment(\\.accessibilityReduceMotion) private var reduceMotion"),
                      "the flow must read Reduce Motion")
        XCTAssertTrue(flow.contains(".animation(TitheAnimation.motion(.easeOut(duration: 0.24), reduceMotion: reduceMotion), value: step)"),
                      "the step cross-fade must be wrapped in TitheAnimation.motion(_:reduceMotion:)")
        XCTAssertFalse(flow.contains(".animation(.easeOut(duration: 0.24), value: step)"),
                       "the old unwrapped call must be gone, not merely duplicated")
    }
}
