import XCTest
import SwiftData
@testable import Tithe

// MARK: - HabitCustomViewTests
//
// Pins for Task 8 (habCustom — the "Write your own" screen, worthy-habits
// plan 2026-08-31). Locked here:
//
// 1. `CopyBank.HabitsCustom`'s node strings (§5.08, verbatim).
// 2. The cap/counter/CTA-gate pure functions the plan's own interface block
//    specifies (`HabitsService.makeCustomRecord`, `HabitCustomView.canSubmit`,
//    `HabitCustomView.remainingCount`) — real functional tests, not
//    source-scans, so the 60-character cap and the whitespace-only CTA gate
//    are pinned by actual behavior.
// 3. Screen Interrogation: save round-trip, cancel (dismiss without saving),
//    empty-text save attempt, exact-60 boundary, 61-char rejection.
// 4. VoiceOver: source-scan confirming the field and the counter carry
//    explicit accessibility surfaces — same technique
//    `AddHabitSheetTests`/`HabitsIsolationTests` already use, for the same
//    reason (no ViewInspector dependency in this project; verified zero
//    `import ViewInspector` under `TitheTests`). This screen's own
//    predecessor (the Task 7 `HabitCustomAddPlaceholder` stub) carried NO
//    accessibility surface at all — Task 7's review flagged that as a LOW;
//    this suite is where it is closed.
@MainActor
final class HabitCustomViewTests: XCTestCase {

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

    // MARK: - Locked copy (§5.08, verbatim)

    func test_lockedCopy() {
        XCTAssertEqual(CopyBank.HabitsCustom.eyebrow, "Your own words")
        XCTAssertEqual(CopyBank.HabitsCustom.headline, "Write your own.")
        XCTAssertEqual(CopyBank.HabitsCustom.sub, "Small enough to do today. Worded however you'd say it.")
        XCTAssertEqual(CopyBank.HabitsCustom.fieldPlaceholder, "Take a 10-minute walk")
        XCTAssertEqual(CopyBank.HabitsCustom.holdFootnote, "Tithe can hold this, but never check it.")
        XCTAssertEqual(CopyBank.HabitsCustom.categoryEyebrow, "Where it belongs")
        XCTAssertEqual(CopyBank.HabitsCustom.ctaTitle, "Add to your habits")
    }

    // MARK: - 60-character cap (§5.08: "60 character maximum")
    //
    // Mutant: removing the `.prefix(customHabitCharacterLimit)` clamp in
    // `HabitsService.makeCustomRecord` makes this pin fail (habit?.name.count
    // would read 80, not 60) — verified by temporarily deleting that clamp
    // and re-running this test during implementation (RED), then restoring
    // it (GREEN).
    func test_sixtyCharacterCapEnforced() {
        let habit = HabitsService.makeCustomRecord(
            rawText: String(repeating: "a", count: 80), category: .lifeAdmin
        )
        XCTAssertEqual(habit?.name.count, 60)
    }

    func test_exactSixtyBoundaryAcceptedVerbatim() {
        let exact = String(repeating: "b", count: 60)
        let habit = HabitsService.makeCustomRecord(rawText: exact, category: .lifeAdmin)
        XCTAssertEqual(habit?.name.count, 60)
        XCTAssertEqual(habit?.name, exact, "exactly 60 characters must pass through unmodified, not be treated as over the cap")
    }

    func test_sixtyOneCharsClampedToSixty() {
        let overByOne = String(repeating: "c", count: 61)
        let habit = HabitsService.makeCustomRecord(rawText: overByOne, category: .lifeAdmin)
        XCTAssertEqual(habit?.name.count, 60, "61 characters must be clamped to 60, not rejected outright")
        XCTAssertEqual(habit?.name, String(repeating: "c", count: 60))
    }

    // MARK: - CTA gate (§5.08: "inert... until the field has non-whitespace content")

    func test_ctaInertOnWhitespaceOnly() {
        XCTAssertFalse(HabitCustomView.canSubmit(text: "   "))
        XCTAssertFalse(HabitCustomView.canSubmit(text: ""))
        XCTAssertFalse(HabitCustomView.canSubmit(text: "\n\t "))
        XCTAssertTrue(HabitCustomView.canSubmit(text: "Take a 10-minute walk"))
    }

    // MARK: - Honest counter (§5.08: live remaining count, tabular-nums)

    func test_remainingCounterCountsDown() {
        XCTAssertEqual(HabitCustomView.remainingCount(text: "Take a 10-minute walk"), 60 - 21)
    }

    func test_remainingCounterAtZeroText() {
        XCTAssertEqual(HabitCustomView.remainingCount(text: ""), 60)
    }

    func test_remainingCounterAtFullCap() {
        XCTAssertEqual(HabitCustomView.remainingCount(text: String(repeating: "a", count: 60)), 0)
    }

    // MARK: - Whitespace-only save attempt creates nothing

    func test_emptyTextSaveAttemptCreatesNothing() {
        XCTAssertNil(HabitsService.makeCustomRecord(rawText: "     ", category: .healthAndMovement))

        service.createCustomHabit(name: "     ", category: .healthAndMovement)
        XCTAssertTrue(service.activeHabits().isEmpty, "a whitespace-only submission must never reach the register")
    }

    // MARK: - Save round-trip (entry → save → register)

    func test_saveRoundTripAddsToRegisterAsCustom() throws {
        XCTAssertTrue(service.activeHabits().isEmpty)

        service.createCustomHabit(name: "Fold the laundry before it wrinkles", category: .lifeAdmin)

        let active = service.activeHabits()
        XCTAssertEqual(active.count, 1)
        let saved = try XCTUnwrap(active.first)
        XCTAssertEqual(saved.name, "Fold the laundry before it wrinkles")
        XCTAssertEqual(saved.category, .lifeAdmin)
        XCTAssertTrue(saved.isCustom)
        XCTAssertNil(saved.curatedID, "a custom habit must never carry a curatedID — that field distinguishes it from a library habit")
        XCTAssertTrue(saved.isActive)
    }

    func test_saveTrimsSurroundingWhitespaceBeforePersisting() {
        service.createCustomHabit(name: "  Take a walk  ", category: .healthAndMovement)
        XCTAssertEqual(service.activeHabits().first?.name, "Take a walk")
    }

    // MARK: - Cancel (dismiss without saving)
    //
    // Same technique `AddHabitSheetTests.test_dismissWithoutAddingLeavesRegisterUntouched`
    // uses: a functional assertion (register unchanged) plus a source-scan
    // proving `createCustomHabit` has exactly one call site — the CTA's own
    // tap action — so no lifecycle/dismiss path could be routing through it.
    func test_cancelLeavesRegisterUntouched() throws {
        let curated = CuratedHabit.library[0]
        context.insert(SchemaV3.WorthyHabit(from: curated))
        try context.save()
        let before = service.activeHabits().count

        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/HabitCustomView.swift")
        let callSiteCount = source.components(separatedBy: "habitsService.createCustomHabit(").count - 1
        XCTAssertEqual(
            callSiteCount, 1,
            "createCustomHabit must be called from exactly one place — the CTA's own tap action — never from a dismiss/lifecycle path"
        )

        // No CTA tap happened above — the register must read exactly as it
        // did before this test touched the screen at all.
        XCTAssertEqual(service.activeHabits().count, before)
        XCTAssertEqual(before, 1)
    }

    // MARK: - Single-select category (structural: `category` is a single
    // `HabitCategory`, not a `Set`, so multi-select is not representable)

    func test_categoryStateIsSingleSelectByType() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/HabitCustomView.swift")
        XCTAssertTrue(
            source.contains("@State private var category: HabitCategory ="),
            "category selection must be a single HabitCategory, not a Set — the node's chips are single-select"
        )
    }

    // MARK: - Entry cap enforced at the field itself (defense in depth, on top
    // of the service-level clamp pinned above)

    func test_fieldClampsAtEntry() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/HabitCustomView.swift")
        XCTAssertTrue(
            source.contains("newValue.prefix(Self.characterLimit)"),
            "the field's onChange handler must clamp typed text to the 60-char cap at entry, not just at submit"
        )
    }

    // MARK: - VoiceOver (Screen Interrogation: field + counter carry explicit surfaces)

    func test_fieldAndCounterCarryAccessibilitySurfaces() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/HabitCustomView.swift")
        XCTAssertTrue(
            source.contains(".accessibilityLabel(CopyBank.HabitsCustom.fieldAccessibilityLabel)"),
            "the entry field must carry an explicit VoiceOver label — its only visible text is a placeholder, which VoiceOver does not reliably announce as a label"
        )
        XCTAssertTrue(
            source.contains(".accessibilityHint(CopyBank.HabitsCustom.fieldAccessibilityHint)"),
            "the entry field must carry a hint stating the character limit"
        )
        XCTAssertTrue(
            source.contains("remainingAccessibilityLabel"),
            "the live counter must announce a VoiceOver-friendly sentence, not just visually read \"N left\""
        )
        XCTAssertTrue(
            source.contains(".accessibilityLabel(CopyBank.HabitsCustom.ctaTitle)"),
            "the CTA must announce its own title explicitly"
        )
    }

    // MARK: - AX5 layout fixes (Task 11 gate walk findings, fix-before-gate
    // round). Source-scan pins, same convention as the tests above — this
    // screen's layout can't be rendered in an XCTest host, so the guarantee
    // is "the modifier is present in the file," matching
    // `test_fieldClampsAtEntry`/`test_categoryStateIsSingleSelectByType`.

    func test_counterRowTopAlignsAtAX5() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/HabitCustomView.swift")
        XCTAssertTrue(
            source.contains("HStack(alignment: .top, spacing: 16) {"),
            "counterRow must top-align (not center) so the counter doesn't float mid-paragraph against the wrapped footnote at AX5 — matches the node's own align-items:stretch default (Tithe Habits.dc.html:254-256)"
        )
    }

    func test_fieldGrowsVerticallyAtAX5() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/HabitCustomView.swift")
        XCTAssertTrue(
            source.contains("axis: .vertical"),
            "the entry field must use axis: .vertical so it wraps instead of horizontally scrolling at AX5 — a plain single-line TextField hides the start of long typed input behind the cursor"
        )
    }

    /// Regression pin (fix-round self-correction, same day): a bare
    /// `axis: .vertical` on this specific `TextField(_:text:prompt:axis:)`
    /// overload — an empty `text` binding plus a styled `Text` prompt —
    /// collapsed the field to zero visible height at EVERY content size,
    /// not just AX5 (caught manually on-device: the placeholder disappeared
    /// entirely, field unreachable, even at Standard). `.lineLimit(1...4)`
    /// is required alongside `axis: .vertical` to keep the prompt/field
    /// rendering. Without this pin, a future edit could drop lineLimit and
    /// reintroduce a field nobody can see or type into.
    func test_fieldHasLineLimitAlongsideVerticalAxis() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/HabitCustomView.swift")
        XCTAssertTrue(
            source.contains(".lineLimit(1...4)"),
            "axis: .vertical alone collapses this field's prompt to zero height at every content size — .lineLimit(1...4) must ride alongside it"
        )
    }

    /// AX5 sheet accommodation (Task 11 gate walk, second round). Even with
    /// the field/counter fixes above and the presenting sheet's adaptive
    /// `[.medium, .large]` detents (`AddHabitSheetTests
    /// .test_presentationDetentsAreAdaptiveForAX5Content`), this screen's
    /// OWN body still needs to scroll — at AX5 its full content can exceed
    /// even the `.large` detent. Named mutant: removing the `ScrollView(`
    /// wrap (reverting to the plain top-anchored `VStack` this screen
    /// shipped with) kills this pin — restore it and the pin passes again.
    func test_bodyScrollsForAX5Content() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/HabitCustomView.swift")
        XCTAssertTrue(
            source.contains("ScrollView(showsIndicators: false) {"),
            "the body must scroll (not clip) when AX5 content exceeds the presenting sheet's height — a plain VStack neither scrolls nor shrinks to compensate, the same failure class ExitGateBody's own header comment documents"
        )
    }

    /// The pinned `ctaButton` footer sits immediately outside the
    /// `ScrollView` with no shared layout guide — confirmed on-device at
    /// AX5 that a small bottom pad left the last category chip crowded
    /// against the footer's own top edge even at maximum scroll. Named
    /// mutant: reverting to `.padding(.bottom, 20)` kills this pin.
    func test_scrollContentClearsThePinnedFooterAtMaxScroll() throws {
        let source = try Self.readSource(relativePath: "Tithe/Screens/Habits/HabitCustomView.swift")
        XCTAssertTrue(
            source.contains(".padding(.bottom, 100)"),
            "the scrollable content needs bottom padding at least the footer's own height so the last category chip fully clears the pinned CTA at maximum scroll, not just at Standard content size"
        )
    }

    // MARK: - Helpers (same pattern as AddHabitSheetTests/HabitsServiceTests)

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
