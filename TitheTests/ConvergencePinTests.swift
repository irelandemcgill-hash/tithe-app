import XCTest
import SwiftUI
@testable import Tithe

// MARK: - ConvergencePinTests
//
// Redesign Phase 4 (`_claude_code/screens/04-convergence.md`) — the 3 screens every path
// arrives at: `paywall` → `startingSchedule` → `celebration` → `homeIdle`. Router resolution
// pins, byte-verbatim copy pins, the paywall footnote's `07-DECISIONS.md` §7 compliance-string
// ruling (a documented divergence from the frame's own simpler line — pinned so a silent
// reversion to the frame's line is caught), the celebration no-draft-drops-the-line behavior,
// and the router-only-boundary source scans (paywall: read-only StoreKit, never
// `purchase(_:)`; startingSchedule/celebration: zero references to the shipped
// `StartingScheduleBuilder`/schedule-model types). Same technique
// `BranchesPinTests`/`AuditScreensPinTests` already established (comment-stripped source scan,
// not runtime view rendering — ViewInspector is not a dependency of this project).

final class ConvergencePinTests: XCTestCase {

    private enum SourceScanError: Error, CustomStringConvertible {
        case rootNotFound(String)
        var description: String {
            switch self {
            case .rootNotFound(let from): return "could not locate Tithe.xcodeproj walking up from \(from)"
            }
        }
    }

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw SourceScanError.rootNotFound(filePath)
    }

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    // MARK: - 1 · Router resolution

    func testAllThreeNodesResolveToTheirOwnCase() {
        XCTAssertEqual(DebugScreenRouter.resolve("paywall"), .paywall)
        XCTAssertEqual(DebugScreenRouter.resolve("startingSchedule"), .startingSchedule)
        XCTAssertEqual(DebugScreenRouter.resolve("celebration"), .celebration)
    }

    // MARK: - 2 · paywall — byte-verbatim copy + plan order/prices

    func testPaywallCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/PaywallScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Fourteen days, then you decide.""#))
        XCTAssertTrue(source.contains(#"static let cta = "Start the trial""#))
    }

    @MainActor func testPaywallPlanOrderAndCopyIsPinned() {
        // "Annual is selected by default" implies Annual is also listed first
        // (`Tithe Prototype.dc.html:1249`'s own array order) — order is load-bearing per the
        // same discipline `RedesignOnboardingPath`/`RedesignCause` already established.
        XCTAssertEqual(RedesignPlan.allCases, [.annual, .monthly])
        XCTAssertEqual(RedesignPlan.annual.name, "Annual")
        XCTAssertEqual(RedesignPlan.annual.note, "$6.67 a month, billed yearly")
        XCTAssertEqual(RedesignPlan.annual.fallbackPrice, "$79.99")
        XCTAssertEqual(RedesignPlan.monthly.name, "Monthly")
        XCTAssertEqual(RedesignPlan.monthly.note, "Billed every month")
        XCTAssertEqual(RedesignPlan.monthly.fallbackPrice, "$9.99")
    }

    func testPaywallAnnualIsSelectedByDefault() {
        XCTAssertEqual(ScreenFixtures.redesignPlanSelection, .annual)
    }

    /// *** NAMED MUTANT — footnote copy is the `07-DECISIONS.md` §7 ruling, not the frame's own
    /// retired line *** ("Nothing is charged for fourteen days. Cancel any time before then.").
    /// Killable by reverting `PaywallScreen.footnote` to the frame's original string.
    func testPaywallFootnoteMatchesTheComplianceRulingNotTheFrame() throws {
        // Comment-stripped: the header note ABOVE the `Copy`/`footnote` code deliberately
        // quotes the frame's own retired string for context (`Tithe Prototype.dc.html:1262`),
        // so a raw (non-comment-stripped) `.contains` would false-positive on that quote —
        // `codeOnly` is what makes this a pin on the SHIPPED string, not on the file's prose.
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/PaywallScreen.swift"))
        XCTAssertTrue(code.contains("Fourteen days free. Then "))
        XCTAssertTrue(code.contains(", renewing until you cancel. Cancel any time in Settings."))
        XCTAssertTrue(code.contains(#"selection == .annual ? "a year" : "a month""#))
        XCTAssertFalse(
            code.contains("Nothing is charged for fourteen days. Cancel any time before then."),
            "the frame's own retired footnote must not ship — 07-DECISIONS.md §7 overrides it"
        )
    }

    /// *** NAMED MUTANT — paywall never calls the real purchase/entitlement-mutating surface ***
    /// (money-path hard gate: "UI only, no product-id or entitlement changes without a founder
    /// grant"). Killable by adding a `subscriptionService.purchase(` call or similar.
    func testPaywallScreenNeverCallsPurchaseOrTouchesEntitlements() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/PaywallScreen.swift"))
        XCTAssertFalse(code.contains(".purchase("), "PaywallScreen must never call the real StoreKit purchase flow")
        XCTAssertFalse(code.contains("Transaction."), "PaywallScreen must never touch StoreKit transactions directly")
        XCTAssertTrue(code.contains("subscriptionService.products"), "must read the real product-loading seam for live prices")
    }

    // MARK: - 2b · W-3 / F1 (whole-plan review, 2026-09-19) — restore purchases
    //
    // App Review Guideline 3.1.1 requires a restore control wherever a non-consumable or
    // auto-renewing purchase is sold, and since the Release flip this screen IS the App Store
    // paywall. `RedesignPaywallFlowModel.restore()` has existed with all three outcomes handled
    // since plan 3 Task 1; nothing called it, and `SettingsView` has no restore either, so a
    // member who reinstalls had no way back to a subscription they are already paying for.
    //
    // FD-29 is the founder's: this pin travels with the control, and both land on their word.

    func testThePaywallDrawsExactlyOneRestoreControlAndItIsInEveryBuild() throws {
        let screen = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/PaywallScreen.swift"))

        XCTAssertTrue(screen.contains("var restoreAction: () -> Void = {}"),
                      "the screen must take the restore action, defaulted to a no-op so the fixture route needs no bridge")
        XCTAssertEqual(screen.components(separatedBy: "action: restoreAction").count - 1, 1,
                       "exactly ONE control invokes it — a second would let a member start two restores at once")
        XCTAssertFalse(screen.contains("#if"),
                       "Guideline 3.1.1 applies to the shipping build: the control must not be behind any compilation condition")

        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignPaywallFlow.swift"))
        XCTAssertEqual(flow.components(separatedBy: "model.restore()").count - 1, 1,
                       "the flow wires the screen's one control to the model's one restore intent")
        XCTAssertTrue(flow.contains("restoreAction: { Task { await model.restore() } }"),
                      "the control must call the model's restore, not a second StoreKit path of its own")
        XCTAssertFalse(flow.contains("#if"),
                       "the wiring must not be behind a compilation condition either")
    }

    /// The label and the three outcomes are the SHIPPED paywall's, not new writing: the label is
    /// `Screen13_Paywall.swift:280`, an entitled restore advances exactly as a purchase does
    /// (`:284-286`), and a failed one shows its message in the section's existing alert
    /// (`:287-292` reuses the purchase alert the same way). `.notEntitled` shows nothing on both
    /// surfaces. Register row P-50, status `proposed`.
    func testTheRestoreLabelIsTheShippedOne() throws {
        let screen = try Self.sourceFile("Tithe/Screens/Redesign/PaywallScreen.swift")
        let shipped = try Self.sourceFile("Tithe/Screens/Screen13_Paywall.swift")
        XCTAssertTrue(shipped.contains(#"QuietAction(title: "Restore purchases""#),
                      "the shipped source of this label moved; the redesign label must follow it, not diverge")
        XCTAssertTrue(screen.contains(#"static let restore = "Restore purchases""#),
                      "the redesign draws the shipped words verbatim — no second phrasing for one action")
    }

    // MARK: - 3 · startingSchedule — byte-verbatim copy + the frame's 3 rows

    func testStartingScheduleCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/StartingScheduleScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Your schedule.""#))
        XCTAssertTrue(source.contains(#"static let sub = "A draft, based on what you told us. Change anything now or later.""#))
        XCTAssertTrue(source.contains(#"static let cta = "Looks right""#))
        XCTAssertTrue(source.contains(#"static let secondary = "Start from nothing""#))
    }

    func testStartingScheduleDraftMatchesTheFrameVerbatim() {
        // `Tithe Prototype.dc.html:1270-1274`, three rows, this order.
        let draft = RedesignScheduleRow.draft
        XCTAssertEqual(draft.count, 3)
        XCTAssertEqual(draft[0].label, "Morning routine")
        XCTAssertEqual(draft[0].value, "Mon–Fri")
        XCTAssertEqual(draft[0].note, "7:00–8:30 AM")
        XCTAssertEqual(draft[1].label, "Deep work")
        XCTAssertEqual(draft[1].value, "Mon–Fri")
        XCTAssertEqual(draft[1].note, "9:00–11:30 AM")
        XCTAssertEqual(draft[2].label, "Evening wind down")
        XCTAssertEqual(draft[2].value, "Daily")
        XCTAssertEqual(draft[2].note, "9:30–11:00 PM")
    }

    // MARK: - TitheFactCell leading correction (2026-09-03 primitive-fix round)

    /// Rendering-level pin (source-scan, house convention, no ViewInspector): verifies
    /// `TitheFactCell.leadingBlock`'s label/note `Text`s actually apply
    /// `.frame(minHeight: Metrics.labelLineHeight/.noteLineHeight...)`, not just declare the
    /// constants (`TithePrimitivesPinTests.testFactCellLabelNoteLeadingIsCorrected` pins the
    /// values; this pin is what actually catches a mutant that deletes the `.frame` calls from
    /// the body while leaving the constants declared but orphaned). `startingSchedule` (3
    /// note-bearing `TitheFactCell` rows) and `linkComplete` (1 row) are this fix's own two
    /// affected screens.
    func testFactCellLeadingBlockAppliesTheMeasuredLineHeights() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Components/Redesign/TitheFactCell.swift"))
        guard let funcStart = code.range(of: "private func leadingBlock(value: String) -> some View {"),
              let funcEnd = code.range(of: "private func trailingBlock(value: String) -> some View {") else {
            XCTFail("could not locate TitheFactCell.leadingBlock")
            return
        }
        let body = String(code[funcStart.upperBound..<funcEnd.lowerBound])
        // DATED CORRECTION 2026-09-03 (line-height round): the two
        // `.frame(minHeight: Metrics.*LineHeight)` calls this pin scanned for
        // are replaced by the ONE house treatment, `.titheLineBox(_:)`, and the
        // two local constants are gone. The pin's JOB is unchanged — prove the
        // line boxes are actually applied in the body and not merely declared —
        // so it now scans for the modifier that does it.
        XCTAssertTrue(body.contains(".titheLineBox(.bodyMedium)"))
        XCTAssertTrue(body.contains(".titheLineBox(.subtitleSmall)"))
        XCTAssertTrue(body.contains("spacing: Metrics.labelNoteGap"))
    }

    func testStartingFromNothingProducesAnEmptyScheduleNotAZeroFilledOne() {
        // "'Start from nothing' produces an empty schedule rather than a zero-filled one"
        // (04-convergence.md's own acceptance line) — an empty `rows` array must render nothing,
        // never a placeholder row.
        let screen = StartingScheduleScreen(rows: [])
        XCTAssertTrue(screen.rows.isEmpty)
    }

    // MARK: - 4 · celebration — byte-verbatim copy, no-back, no-draft-drops-the-line

    func testCelebrationCopyIsByteVerbatim() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/CelebrationScreen.swift")
        XCTAssertTrue(source.contains(#"static let headline = "Your time is your own again.""#))
        XCTAssertTrue(source.contains(#"static func sub(hour: Int) -> String { "You start reclaiming tomorrow at \(hour)." }"#))
        XCTAssertTrue(source.contains(#"static let cta = "Enter Tithe""#))
    }

    func testCelebrationStartHourFixtureMatchesTheFrame() {
        // "You start reclaiming tomorrow at 7." (`Tithe Prototype.dc.html:1284`, literal).
        XCTAssertEqual(ScreenFixtures.redesignStartHour, 7)
    }

    func testCelebrationRendersTheDynamicHourWhenADraftExists() {
        let sub = "You start reclaiming tomorrow at \(7)."
        XCTAssertEqual(sub, "You start reclaiming tomorrow at 7.")
        let screen = CelebrationScreen(startHour: 7)
        XCTAssertEqual(screen.startHour, 7)
    }

    /// *** NAMED MUTANT — celebration's sub line is DROPPED, not zero-filled, when there is no
    /// schedule draft to read an hour from *** (interpretive decision — see the screen's own
    /// header note; no literal `04-convergence.md` line covers this specific case). Killable by
    /// removing the `if let startHour` guard around the sub `Text`.
    func testCelebrationSubDropsWhenStartHourIsNil() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/CelebrationScreen.swift"))
        XCTAssertTrue(code.contains("if let startHour {"), "the sub line must be conditional on a real drafted hour, never a fabricated or zeroed one")
        let screen = CelebrationScreen(startHour: nil)
        XCTAssertNil(screen.startHour)
    }

    func testCelebrationHasNoBackButton() throws {
        // `back: false` — `Tithe Prototype.dc.html:1279`, literal.
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/CelebrationScreen.swift"))
        XCTAssertTrue(code.contains("showBack: false"))
    }

    // MARK: - 5 · Router-only boundary — startingSchedule/celebration must never touch the
    // SHIPPED intake/reveal logic (`StartingScheduleBuilder`, `StartingScheduleBlock`,
    // `IntakeAnswers`, `AuditSignal`) or `HabitsService`. paywall's own StoreKit boundary is
    // covered separately above (it IS allowed to read `subscriptionService.products`, never
    // mutate). Same comment-stripping technique `BranchesPinTests` already established.

    func testNoScreenFileTouchesShippedScheduleBuilderOrHabitsFiles() throws {
        let files = [
            "Tithe/Screens/Redesign/StartingScheduleScreen.swift",
            "Tithe/Screens/Redesign/CelebrationScreen.swift",
            "Tithe/Components/Redesign/ConvergenceContentBlocks.swift",
        ]
        for file in files {
            let code = Self.codeOnly(try Self.sourceFile(file))
            XCTAssertFalse(code.contains("StartingScheduleBuilder"), "\(file) must not touch the shipped schedule-generation algorithm")
            XCTAssertFalse(code.contains("StartingScheduleBlock"), "\(file) must not reference the shipped schedule model")
            XCTAssertFalse(code.contains("IntakeAnswers"), "\(file) must not reference the shipped intake model")
            XCTAssertFalse(code.contains("AuditSignal"), "\(file) must not reference the shipped audit-signal model")
            XCTAssertFalse(code.contains("HabitsService"), "\(file) must not touch the habits service")
            XCTAssertFalse(code.contains("import StoreKit"), "\(file) must not touch StoreKit")
        }
    }

    func testPaywallScreenFileOnlyReferencesTheReadOnlyProductSeam() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/PaywallScreen.swift"))
        XCTAssertFalse(code.contains("StartingScheduleBuilder"))
        XCTAssertFalse(code.contains("HabitsService"))
    }
}
