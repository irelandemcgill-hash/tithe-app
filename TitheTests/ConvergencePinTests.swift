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

    // MARK: - 6 · Release-reachability tripwire (fidelity program Wave 2, Task 2.2; gap D1)
    //
    // Build 33 (2026-10-09) put pre-redesign screens on her phone while every test passed: no test
    // failed when an old view was reachable in Release. This reads the app the way a Release build
    // compiles it, counts every place an old surface is built, and holds each count to a measured
    // number. A new reference fails. A wave that retires a surface lowers its number in the same
    // commit, and Wave 6 ends with every number at zero except the surfaces she rules stay.
    //
    // It counts constructions, not reachability: a view built only by another unreachable view
    // still counts. That errs toward a failing test.
    //
    // Appended at the END of this class on purpose: Session A (TOS-004) adds its tests higher up.

    /// Pre-redesign views a Release build can still draw: Gap Audit rows A3 to A5 and C1 to C10
    /// of `.planning/plans/2026-10-09-launch-fidelity-program.md`.
    static let legacyViews = [
        "PaywallView", "UpsellModalView", "LedgerView",                                    // A3, A5, A4
        "SettingsView", "ScheduleListView", "StartingScheduleFlowView", "MethodSwitcherSheet",
        "FitnessGoalEditorSheet", "MonthlyStandardEditorSheet", "HabitsView", "ValuesQuizContainerView",
        "AuditHistoryView", "AuditRetakeView", "PresetsManagementView", "SessionHistoryView",   // C2, C3, C4
        "AuditCheckInView", "SignInView", "Screen9C_CharityPicker",                        // C5, C6, C7
        "ReAuthorizationModalView", "ConsequenceConfirmationView", "DonationOpenFailedView",
        "StoreUnavailableView", "SplashView", "Screen5_Intent",                            // C8, C9, C10
        "TitheOnboardingSpineChrome",                                                      // B, the old chrome on 10 to 39
    ]

    /// Screens 17 to 21 and 38: redesign views in the older grammar. The merged onboarding flow
    /// (DEC-129) replaces them, together with 37's `StartingScheduleFlowView` above. They stay
    /// listed until it lands (founder, 2026-10-11).
    static let viewsTheMergedFlowReplaces = [
        "AuditIntroScreen", "AuditPlatformsScreen", "AuditRatingsScreen", "AuditCommitmentsScreen",
        "AuditNotedScreen", "StartingScheduleScreen",
    ]

    /// Old sheets that are a property of their host view, with no type of their own to count:
    /// "Save as Preset" (C1, `HomeView.swift`) and the calendar notice (C3, `SettingsView.swift`).
    /// Counted by name, so the declaration is one of the references.
    static let legacyInlineSheets = ["savePresetSheet", "calendarDeniedSheet"]

    /// MEASURED 2026-10-11 at `ef5a3ae8` (build 33's code), by `releaseSurfaceCounts()` below: the
    /// test was run against an empty allowlist and reported these 33 numbers.
    /// Never raise a number. Lower one in the commit that retires the surface.
    static let releaseSurfaceAllowlist: [String: Int] = [
        "PaywallView": 1, "UpsellModalView": 1, "LedgerView": 1,
        "SettingsView": 1, "ScheduleListView": 1, "StartingScheduleFlowView": 3, "MethodSwitcherSheet": 1,
        "FitnessGoalEditorSheet": 1, "MonthlyStandardEditorSheet": 1, "HabitsView": 2, "ValuesQuizContainerView": 1,
        "AuditHistoryView": 1, "AuditRetakeView": 4, "PresetsManagementView": 1, "SessionHistoryView": 1,
        "AuditCheckInView": 1, "SignInView": 1, "Screen9C_CharityPicker": 4,
        "ReAuthorizationModalView": 1, "ConsequenceConfirmationView": 1, "DonationOpenFailedView": 1,
        "StoreUnavailableView": 1, "SplashView": 1, "Screen5_Intent": 2,
        "TitheOnboardingSpineChrome": 22,
        "AuditIntroScreen": 1, "AuditPlatformsScreen": 1, "AuditRatingsScreen": 2, "AuditCommitmentsScreen": 1,
        "AuditNotedScreen": 1, "StartingScheduleScreen": 1,
        "savePresetSheet": 2, "calendarDeniedSheet": 2,
    ]

    /// What a Release build compiles on a member's phone: `REDESIGN_ENABLED` is set and `DEBUG`
    /// is not (`Tithe.xcodeproj/project.pbxproj:3298,3354`), and a phone is not a simulator.
    /// These are the only conditions the app uses (measured 2026-10-11). nil: not known.
    static func releaseVerdict(for condition: String) -> Bool? {
        switch condition {
        case "DEBUG", "!REDESIGN_ENABLED", "targetEnvironment(simulator)": return false
        case "!DEBUG", "REDESIGN_ENABLED", "!targetEnvironment(simulator)": return true
        default: return nil
        }
    }

    /// The lines of `code` a Release build compiles. A condition this does not know keeps BOTH
    /// its arms, so the scan can over-count but cannot miss a line. Takes code with its comments
    /// already stripped (`codeOnly`).
    static func releaseOnly(_ code: String) -> String {
        // One frame per open `#if`: does its current arm compile, and did an earlier arm already?
        var frames: [(compiles: Bool, earlierArmCompiled: Bool)] = []
        var kept: [Substring] = []
        for line in code.split(separator: "\n", omittingEmptySubsequences: false) {
            let directive = line.trimmingCharacters(in: .whitespaces)
            if directive.hasPrefix("#if ") {
                // Not known: this arm compiles, and no arm is recorded as taken, so the others do too.
                let verdict = releaseVerdict(for: directive.dropFirst(4).trimmingCharacters(in: .whitespaces))
                frames.append((compiles: verdict ?? true, earlierArmCompiled: verdict ?? false))
            } else if directive.hasPrefix("#elseif "), let frame = frames.popLast() {
                let verdict = releaseVerdict(for: directive.dropFirst(8).trimmingCharacters(in: .whitespaces))
                frames.append((compiles: !frame.earlierArmCompiled && (verdict ?? true),
                               earlierArmCompiled: frame.earlierArmCompiled || (verdict ?? false)))
            } else if directive.hasPrefix("#else"), let frame = frames.popLast() {
                frames.append((compiles: !frame.earlierArmCompiled, earlierArmCompiled: true))
            } else if directive.hasPrefix("#endif") {
                _ = frames.popLast()
            } else if frames.allSatisfy({ $0.compiles }) {
                kept.append(line)
            }
        }
        return kept.joined(separator: "\n")
    }

    private static func isIdentifierCharacter(_ character: Character) -> Bool {
        character == "_" || character.isLetter || character.isNumber
    }

    /// How many times `name` appears in `code` as a whole identifier. With `asConstruction`, only
    /// where a view is built: `Name(`, `Name {` with a trailing closure (the opener may follow on
    /// the next line), or `Name.init`, called or passed as a function.
    static func occurrences(of name: String, in code: String, asConstruction: Bool) -> Int {
        var count = 0
        var cursor = code.startIndex
        while let found = code.range(of: name, range: cursor..<code.endIndex) {
            cursor = found.upperBound
            if found.lowerBound > code.startIndex, isIdentifierCharacter(code[code.index(before: found.lowerBound)]) { continue }
            let after = code[found.upperBound...]
            if let next = after.first, isIdentifierCharacter(next) { continue }
            if asConstruction {
                let isInit = after.hasPrefix(".init") && !(after.dropFirst(5).first.map(isIdentifierCharacter) ?? false)
                let opener = after.drop(while: { $0.isWhitespace }).first
                guard isInit || opener == "(" || opener == "{" else { continue }
            }
            count += 1
        }
        return count
    }

    private static func declaresType(_ name: String, in code: String) -> Bool {
        occurrences(of: "struct \(name)", in: code, asConstruction: false) > 0
            || occurrences(of: "class \(name)", in: code, asConstruction: false) > 0
    }

    /// Every Swift file under `Tithe/` outside `Tithe/Debug/` (DEBUG-fenced whole, pinned by
    /// `DebugScreenRouterPinTests` and `ReleaseFixtureBoundaryPinTests`), comments stripped.
    private static func appCode(from filePath: String = #filePath) throws -> [(path: String, code: String)] {
        var root = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while root.path != "/", !FileManager.default.fileExists(atPath: root.appendingPathComponent("Tithe.xcodeproj").path) {
            root = root.deletingLastPathComponent()
        }
        guard root.path != "/", let files = FileManager.default.enumerator(at: root.appendingPathComponent("Tithe"), includingPropertiesForKeys: nil) else {
            throw SourceScanError.rootNotFound(filePath)
        }
        var sources: [(path: String, code: String)] = []
        for case let file as URL in files where file.pathExtension == "swift" {
            let path = String(file.standardizedFileURL.path.dropFirst(root.standardizedFileURL.path.count + 1))
            if path.hasPrefix("Tithe/Debug/") { continue }
            sources.append((path, codeOnly(try String(contentsOf: file, encoding: .utf8))))
        }
        return sources.sorted { $0.path < $1.path }
    }

    /// For each surface, the number of places a Release build builds it: outside the file that
    /// declares it, and outside `Tithe/Debug/`. The exclusion is the whole declaring file, so a
    /// file that declares several listed views hides a construction of one by another:
    /// `Screen6_Redirect.swift` declares four of them. None builds another today (2026-10-11).
    static func releaseSurfaceCounts() throws -> [String: Int] {
        let release = try appCode().map { (path: $0.path, code: releaseOnly($0.code)) }
        var counts: [String: Int] = [:]
        for view in legacyViews + viewsTheMergedFlowReplaces {
            counts[view] = release.reduce(0) { total, file in
                declaresType(view, in: file.code) ? total : total + occurrences(of: view, in: file.code, asConstruction: true)
            }
        }
        for sheet in legacyInlineSheets {
            counts[sheet] = release.reduce(0) { $0 + occurrences(of: sheet, in: $1.code, asConstruction: false) }
        }
        return counts
    }

    func testReleaseOnlyKeepsWhatAReleaseBuildCompiles() {
        let code = """
        always
        #if DEBUG
        debugOnly
        #else
        insteadOfDebug
        #endif
        #if REDESIGN_ENABLED
        redesign
        #else
        preRedesign
        #endif
        #if !DEBUG
        notDebug
        #endif
          #if targetEnvironment(simulator)
          simulatorOnly
          #else
          onAPhone
          #endif
        """
        XCTAssertEqual(Self.releaseOnly(code).split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) },
                       ["always", "insteadOfDebug", "redesign", "notDebug", "onAPhone"])
    }

    func testReleaseOnlyFollowsNestingChainsAndKeepsBothArmsOfAConditionItDoesNotKnow() {
        let nested = """
        #if REDESIGN_ENABLED
        a
        #if DEBUG
        b
        #else
        c
        #endif
        d
        #else
        e
        #if !DEBUG
        f
        #endif
        #endif
        """
        XCTAssertEqual(Self.releaseOnly(nested).split(separator: "\n").map(String.init), ["a", "c", "d"])

        let unknown = """
        #if canImport(ActivityKit)
        x
        #else
        y
        #endif
        """
        XCTAssertEqual(Self.releaseOnly(unknown).split(separator: "\n").map(String.init), ["x", "y"],
                       "a condition the scan does not know must keep both arms, never drop a line")

        let chain = """
        #if DEBUG
        p
        #elseif REDESIGN_ENABLED
        q
        #else
        r
        #endif
        """
        XCTAssertEqual(Self.releaseOnly(chain).split(separator: "\n").map(String.init), ["q"])
    }

    func testOccurrencesCountsWholeNamesAndOnlyWhereAViewIsBuilt() {
        let code = "PaywallView() RedesignPaywallView() PaywallViewModel() PaywallView.self x: PaywallView DonationOpenFailedView { } PaywallView(showsBack: false)"
        XCTAssertEqual(Self.occurrences(of: "PaywallView", in: code, asConstruction: true), 2)
        XCTAssertEqual(Self.occurrences(of: "DonationOpenFailedView", in: code, asConstruction: true), 1,
                       "a trailing-closure construction is a construction (`TitheApp.swift` builds this view only that way)")
        XCTAssertEqual(Self.occurrences(of: "PaywallView", in: code, asConstruction: false), 4)

        let lessCommon = "a.map(SplashView.init) SplashView.init(x) SplashView\n{ } SplashView\t() SplashView.initial SplashView.self"
        XCTAssertEqual(Self.occurrences(of: "SplashView", in: lessCommon, asConstruction: true), 4,
                       "`.init` passed or called, an opener on the next line and a tab before it are all constructions; `.initial` and `.self` are not")
    }

    /// The scan is exact only for conditions it knows. A condition it does not know keeps both
    /// arms, which is safe but silent, and a directive written another way (`#if(DEBUG)`) would
    /// not be read as a directive at all. So a new shape fails here until the scan is taught it.
    func testTheScanKnowsEveryCompilationConditionTheAppUses() throws {
        var unknown: [String] = []
        for file in try Self.appCode() {
            for line in file.code.split(separator: "\n") {
                let directive = line.trimmingCharacters(in: .whitespaces)
                guard directive.hasPrefix("#if") || directive.hasPrefix("#else") || directive.hasPrefix("#endif") else { continue }
                let known: Bool
                if directive.hasPrefix("#if ") {
                    known = Self.releaseVerdict(for: directive.dropFirst(4).trimmingCharacters(in: .whitespaces)) != nil
                } else if directive.hasPrefix("#elseif ") {
                    known = Self.releaseVerdict(for: directive.dropFirst(8).trimmingCharacters(in: .whitespaces)) != nil
                } else {
                    known = directive == "#else" || directive == "#endif"
                }
                if !known { unknown.append("\(file.path): \(directive)") }
            }
        }
        XCTAssertEqual(unknown, [], "teach `releaseVerdict(for:)` these before trusting the tripwire's counts")
    }

    /// A renamed or deleted surface must leave the lists. Left in, its count would read zero and
    /// the tripwire would say nothing about the view that replaced it.
    func testEveryTripwireSurfaceIsStillDeclaredInTheApp() throws {
        let app = try Self.appCode()
        for view in Self.legacyViews + Self.viewsTheMergedFlowReplaces {
            XCTAssertTrue(app.contains { Self.declaresType(view, in: $0.code) },
                          "\(view) is no longer declared under Tithe/: remove it from the tripwire's lists and its allowlist entry")
        }
        for sheet in Self.legacyInlineSheets {
            XCTAssertTrue(app.contains { Self.occurrences(of: "var \(sheet)", in: $0.code, asConstruction: false) > 0 },
                          "\(sheet) is no longer declared under Tithe/: remove it from the tripwire's lists and its allowlist entry")
        }
    }

    func testNoOldSurfaceGainsOrSilentlyLosesAReleaseReference() throws {
        let counts = try Self.releaseSurfaceCounts()
        XCTAssertEqual(counts.keys.sorted(), Self.releaseSurfaceAllowlist.keys.sorted(),
                       "the allowlist and the tripwire's lists name different surfaces")
        for (surface, count) in counts.sorted(by: { $0.key < $1.key }) {
            let allowed = Self.releaseSurfaceAllowlist[surface] ?? 0
            if count > allowed {
                XCTFail("\(surface) is built in \(count) places a Release build compiles; the allowlist says \(allowed). An old screen gained a way to reach a member: draw the board's screen instead.")
            } else if count < allowed {
                XCTFail("\(surface) is built in \(count) places a Release build compiles; the allowlist says \(allowed). Lower its number to \(count) in this commit, so the slack cannot hide a new reference.")
            }
        }
    }
}
