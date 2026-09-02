import XCTest
import SwiftData
@testable import Tithe

// MARK: - AddHabitSheetTests
//
// Pins for Task 7 (habAdd — the library sheet, worthy-habits plan
// 2026-08-31). Locked here:
//
// 1. `CopyBank.HabitsAdd`'s node strings (§5.07, verbatim).
// 2. Source-scan: the shipped `AddHabitTab` enum / `tabPicker` / `selectedTab`
//    no longer exist in `AddHabitSheet.swift` — the tab switcher is REMOVED
//    per the node's single-scroll grammar.
// 3. `HabitsService.toggleLibraryMembership(_:)` — the Screen Interrogation
//    set the plan calls for: the add round-trip (sheet toggle → register
//    updated), the duplicate-add attempt (no second row for the same
//    curated habit), and dismiss-without-adding (no side effect when the
//    toggle is never called). Same in-memory `SchemaV5` harness
//    `HabitsServiceTests`/`HabitsViewTests` already use.
// 4. `test_writeYourOwnRoutesToOwnScreen` — originally a Task 7 WIRING-FLAG
//    pin (`XCTExpectFailure`-wrapped, since `HabitCustomView` did not exist
//    yet). Task 8 built the real screen and points the "Write your own"
//    `NavigationLink` at it, so this test now asserts the wiring for real —
//    the wrapper is removed in this same commit (Task 8's Step 5).
// 5. VoiceOver: source-scan confirming the sheet's interactive rows carry
//    explicit accessibility labels/values, the same technique this suite
//    (and `HabitsServiceTests`) already uses for structural properties no
//    unit test can observe directly — no ViewInspector dependency exists in
//    this project (verified: zero `import ViewInspector` anywhere in
//    TitheTests), so no live rendering/VoiceOver walk was performed here;
//    that walk is scoped to Task 11 (see `HabitsView.swift`'s own header
//    note making the same distinction for its screen).
@MainActor
final class AddHabitSheetTests: XCTestCase {

    private var container: ModelContainer!
    private var context: ModelContext!
    private var service: HabitsService!

    override func setUpWithError() throws {
        let schema = Schema(versionedSchema: SchemaV5.self)
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [config])
        context = ModelContext(container)
        service = HabitsService()
        service.configure(modelContext: context)
    }

    override func tearDown() {
        service = nil
        context = nil
        container = nil
    }

    // MARK: - Locked copy (§5.07, verbatim)

    func test_libraryHeaderCopy() {
        XCTAssertEqual(CopyBank.HabitsAdd.header, "The library")
        XCTAssertEqual(CopyBank.HabitsAdd.subheader, "22 habits, written small on purpose.")
        XCTAssertEqual(CopyBank.HabitsAdd.writeYourOwnTitle, "Write your own")
        XCTAssertEqual(CopyBank.HabitsAdd.writeYourOwnSub, "Nothing here says it the way you would.")
        XCTAssertEqual(CopyBank.HabitsAdd.doneCTA, "Done")
    }

    func test_pillLabelsLocked() {
        XCTAssertEqual(CopyBank.HabitsAdd.addPillLabel, "Add")
        XCTAssertEqual(CopyBank.HabitsAdd.addedPillLabel, "Added")
    }

    // MARK: - Tab switcher removed (structural change, plan Task 7)
    //
    // Scans for actual DECLARATION sites, not bare substring mentions — this
    // file's own header comment discusses the removed `AddHabitTab`/
    // `tabPicker`/`customForm` names by name (documenting what was removed
    // and why), so a naive `.contains("AddHabitTab")` check would trip on
    // its own prose. Mutant: reintroducing any of these four declarations
    // (e.g. restoring `AddHabitTab`/`tabPicker` to switch between
    // library/custom) makes this pin fail — the node has no tabs at all
    // inside this sheet.
    func test_noTabPickerRemains() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/AddHabitSheet.swift")
        XCTAssertFalse(
            source.contains("enum AddHabitTab"),
            "AddHabitSheet.swift still declares AddHabitTab — the tab switcher must be removed per the node's single-scroll grammar"
        )
        XCTAssertFalse(
            source.contains("var tabPicker"),
            "AddHabitSheet.swift still declares tabPicker — the tab switcher must be removed per the node's single-scroll grammar"
        )
        XCTAssertFalse(
            source.contains("var selectedTab"),
            "AddHabitSheet.swift still tracks selectedTab — no tab state should remain"
        )
        XCTAssertFalse(
            source.contains("var customForm"),
            "AddHabitSheet.swift still declares the inline customForm — Write your own must route to its own screen, not an inline tab"
        )
    }

    // MARK: - Add round-trip (sheet toggle → register updated)

    func test_addRoundTripUpdatesRegister() {
        let curated = CuratedHabit.library[0]
        XCTAssertTrue(service.activeHabits().isEmpty)

        service.toggleLibraryMembership(curated)

        let active = service.activeHabits()
        XCTAssertEqual(active.count, 1)
        XCTAssertEqual(active.first?.curatedID, curated.id)
        XCTAssertEqual(active.first?.name, curated.name)
    }

    // MARK: - Duplicate-add attempt (§5.07: "Tapping toggles membership immediately")

    /// Tapping "Add" then "Added" on the SAME row toggles off (removes),
    /// never inserting a second row for the same curated habit — the
    /// register stays at most one row per `curatedID` for its lifetime, and
    /// a re-add after a remove reactivates that same row rather than
    /// duplicating it. Mutant: dropping the existing-row guard in
    /// `toggleLibraryMembership` (always inserting a fresh row) leaves two
    /// active rows after the third call here — pin dies.
    func test_duplicateAddAttemptTogglesOffInsteadOfDuplicating() throws {
        let curated = CuratedHabit.library[0]

        service.toggleLibraryMembership(curated)   // "Add" tapped
        XCTAssertEqual(service.activeHabits().count, 1)

        service.toggleLibraryMembership(curated)   // "Added" tapped again — removes
        XCTAssertEqual(service.activeHabits().count, 0)

        service.toggleLibraryMembership(curated)   // re-add — reactivates the SAME row
        XCTAssertEqual(service.activeHabits().count, 1)

        let allDescriptor = FetchDescriptor<SchemaV3.WorthyHabit>()
        let totalRows = try context.fetch(allDescriptor).count
        XCTAssertEqual(totalRows, 1, "add/remove/re-add for the same curated habit must reuse ONE row, never insert a duplicate")
    }

    // MARK: - Dismiss without adding

    /// Opening the sheet and dismissing it without tapping any pill leaves
    /// the register untouched. Combines a functional assertion (the count
    /// before/after is identical) with a source-scan proving there is
    /// exactly ONE call site for the mutating API in the whole file — the
    /// pill's own tap action — so the Done button, the system swipe-to-
    /// dismiss gesture, and no lifecycle hook can be routing through it.
    func test_dismissWithoutAddingLeavesRegisterUntouched() throws {
        let curated = CuratedHabit.library[0]
        context.insert(SchemaV3.WorthyHabit(from: curated))
        try context.save()
        let before = service.activeHabits().count

        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/AddHabitSheet.swift")
        let callSiteCount = source.components(separatedBy: "habitsService.toggleLibraryMembership(").count - 1
        XCTAssertEqual(
            callSiteCount, 1,
            "toggleLibraryMembership must be called from exactly one place — the pill's own tap action — never from a dismiss/lifecycle path"
        )

        // No toggle was called above — the register must read exactly as it
        // did before this test touched the sheet at all.
        XCTAssertEqual(service.activeHabits().count, before)
        XCTAssertEqual(before, 1)
    }

    // MARK: - habCustom nav-destination (Task 8 wired this in)

    func test_writeYourOwnRoutesToOwnScreen() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/AddHabitSheet.swift")
        XCTAssertTrue(
            source.contains("HabitCustomView("),
            "the \"Write your own\" row must route to HabitCustomView, not the removed inline customForm tab or a permanent placeholder"
        )
    }

    // MARK: - AX5 sheet accommodation (Task 11 gate walk, second round).
    // Source-scan pin, same convention as the tests above — this sheet's
    // presentation can't be rendered in an XCTest host. Named mutant:
    // reverting `.presentationDetents` to `[.fraction(0.74)]` (the pre-fix
    // value) kills this pin — restore to `[.medium, .large]` and it passes
    // again. `[.medium, .large]` is the house convention this project
    // already uses for a sheet whose content can outgrow a fixed fraction
    // (`AuditCheckInView.swift:96`) — adopted here for consistency, not
    // invented fresh.

    func test_presentationDetentsAreAdaptiveForAX5Content() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/AddHabitSheet.swift")
        XCTAssertTrue(
            source.contains(".presentationDetents([.medium, .large])"),
            "a fixed .fraction detent doesn't grow for AX5 content — this sheet hosts HabitCustomView (pushed inside its own NavigationStack), whose full content can exceed a fixed fraction at accessibility-XXXL; [.medium, .large] matches the house convention AuditCheckInView already uses for the same problem"
        )
        XCTAssertFalse(
            source.contains(".presentationDetents([.fraction(0.74)])"),
            "the old fixed-fraction detent must be fully replaced, not left alongside the adaptive one"
        )
    }

    // MARK: - VoiceOver (Screen Interrogation: accessible names on every interactive control)

    func test_interactiveRowsCarryAccessibilityLabels() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/AddHabitSheet.swift")
        XCTAssertTrue(
            source.contains(".accessibilityLabel(curated.name)"),
            "each library row must announce the habit's own name, not just the pill's \"Add\"/\"Added\" text"
        )
        XCTAssertTrue(
            source.contains(".accessibilityValue("),
            "each library row must announce its added/not-added state as a VoiceOver value, not bury it in the label"
        )
        XCTAssertTrue(
            source.contains(".accessibilityElement(children: .combine)"),
            "the \"Write your own\" row must combine its title/sub into one VoiceOver stop"
        )
        XCTAssertTrue(
            source.contains(".accessibilityHidden(true)"),
            "the grab handle and category sub-eyebrows (purely decorative/redundant with row content) must be hidden from VoiceOver"
        )
    }

    // MARK: - Helpers (same pattern as HabitsServiceTests/HabitsIsolationTests)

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
}
