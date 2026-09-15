import XCTest
@testable import Tithe

// MARK: - RedesignFixPlanAPinTests
//
// Fix plan A (2026-09-15), Task 1 (gap-audit rows A1, A2; rulings A-1, A-3). Source-scan pins,
// house convention (no ViewInspector): the acknowledgement law (FD-67, ratified
// `research/2026-09-15-loved-products/law-amendments.md` §2 — "every act is acknowledged at once
// and quietly") is a property of the PRIMITIVES, not of any one screen, so what is worth pinning
// is that the primitives fire and that the call sites which already fire their own, richer haptic
// on the same tap do not fire twice.
//
// Every scan strips `//` comments first — a pin a doc comment can satisfy proves nothing.
final class RedesignFixPlanAPinTests: XCTestCase {

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw NSError(domain: "RedesignFixPlanAPinTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "repo root not found"])
    }

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    private func code(_ path: String) throws -> String {
        Self.codeOnly(try Self.sourceFile(path))
    }

    private static let pill = "Tithe/Components/Redesign/TithePillButton.swift"
    private static let exitChain = "Tithe/Screens/Redesign/Integration/RedesignExitChain.swift"
    private static let exitScreens = "Tithe/Screens/Redesign/SessionExitScreens.swift"
    private static let obligationScreens = "Tithe/Screens/Redesign/ObligationScreens.swift"
    private static let startingSchedule = "Tithe/Screens/Redesign/StartingScheduleScreen.swift"
    private static let onboardingBlocks = "Tithe/Components/Redesign/OnboardingContentBlocks.swift"
    private static let auditBlocks = "Tithe/Components/Redesign/AuditContentBlocks.swift"
    private static let habitsBlocks = "Tithe/Components/Redesign/HabitsContentBlocks.swift"
    private static let branchBlocks = "Tithe/Components/Redesign/BranchContentBlocks.swift"
    private static let habitsFlow = "Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift"

    // MARK: - 1 · The CTA's own acknowledgement

    /// Ruling A-3. The pill is the one CTA shape in the redesign; the haptic lands in its action
    /// wrapper so every CTA in the tree is covered once rather than at ~66 call sites.
    /// Mutant: delete the `TitheHaptics.action()` line in `handleTap()` — this fails.
    func testPillButtonFiresTheActionHapticInItsActionWrapper() throws {
        let source = try code(Self.pill)
        XCTAssertTrue(source.contains("TitheHaptics.action()"),
                      "TithePillButton must fire TitheHaptics.action() itself (ruling A-3)")
        XCTAssertTrue(source.contains("enum Haptic"), "TithePillButton carries the opt-out enum")
        XCTAssertTrue(source.contains("var haptic: Haptic = .action"),
                      "the default is .action — a call site opts OUT, never in")
        // The fire sits in the tap path, past the enabled guard: a dead CTA never buzzes.
        guard let tapRange = source.range(of: "private func handleTap()") else {
            return XCTFail("handleTap() not found in TithePillButton")
        }
        let tail = source[tapRange.lowerBound...]
        XCTAssertTrue(tail.contains("guard enabled else { return }"),
                      "the enabled guard still precedes the haptic — a gated CTA stays silent")
        XCTAssertTrue(tail.contains("TitheHaptics.action()"), "the haptic fires inside handleTap()")
    }

    /// Ruling A-3's de-duplication rule. Three redesign pill sites are bound to a closure that
    /// already plays its own, richer haptic on the SAME tap; each opts out with `haptic: .none`
    /// so the member feels one thing, not two.
    ///
    ///  - `ExitConfirmScreen`'s primary → `RedesignExitChain.confirm`'s `moneyConfirm()`.
    ///  - `FulfillScreen`'s primary → `RedesignFulfillFlow.claim`'s `action()`.
    ///  - `StartingScheduleScreen`'s primary → the container's `ScheduleWriter`'s `commit()`.
    ///
    /// Mutant: drop `haptic: .none` from any one of the three — this fails.
    func testTheThreePillSitesWithTheirOwnHapticOptOut() throws {
        let exit = try code(Self.exitScreens)
        XCTAssertTrue(exit.contains("TithePillButton(Copy.primaryCTA, haptic: .none, action: moveAction)"),
                      "the money gate's pill defers to RedesignExitChain's moneyConfirm()")
        let obligation = try code(Self.obligationScreens)
        XCTAssertTrue(obligation.contains("TithePillButton(Copy.cta, haptic: .none, action: transferAction)"),
                      "FulfillScreen's pill defers to RedesignFulfillFlow.claim's own action()")
        // …and only that one. `ObLapsedScreen` draws the same call shape but its
        // `transferAction` is `RedesignHomeFlow`'s `completeTransfer`, which plays nothing, so
        // it keeps the default and stays acknowledged. Mutant: opt it out too — this fails.
        XCTAssertTrue(obligation.contains("TithePillButton(Copy.cta, action: transferAction)"),
                      "ObLapsedScreen's pill keeps the default .action")
        let schedule = try code(Self.startingSchedule)
        XCTAssertTrue(schedule.contains("TithePillButton(Copy.cta, haptic: .none, action: primaryAction)"),
                      "the accept pill defers to the container's commit()")
    }

    /// The two own-haptic sites in the exit chain named by the plan still stand. `gateCross()`
    /// rides a `TitheQuietLink` (no pill involved, nothing to suppress); `moneyConfirm()` rides
    /// the pill suppressed above.
    func testTheExitChainKeepsItsTwoOwnHaptics() throws {
        let chain = try code(Self.exitChain)
        XCTAssertTrue(chain.contains("TitheHaptics.gateCross()"))
        XCTAssertTrue(chain.contains("TitheHaptics.moneyConfirm()"))
    }

    // MARK: - 2 · The selection primitives

    /// Ruling A-3. Every selection in the redesign runs through one of these four; each plays
    /// `selection()` in its own tap handler. Mutant: delete the call in any one — this fails.
    func testTheFourSelectionPrimitivesFireTheSelectionHaptic() throws {
        let onboarding = try code(Self.onboardingBlocks)
        XCTAssertTrue(onboarding.contains("TitheHaptics.selection()"), "TithePathCell (fork)")

        let audit = try code(Self.auditBlocks)
        XCTAssertEqual(audit.components(separatedBy: "TitheHaptics.selection()").count - 1, 3,
                       "TitheChoiceList, TitheSingleChoiceList and TitheRateRows each fire once")

        let habits = try code(Self.habitsBlocks)
        XCTAssertTrue(habits.contains("TitheHaptics.selection()"), "HabitsChip")
    }

    /// Plan 8's habits rows keep PC-9's own `tap()` on a mark; the chips' duplicate
    /// `selection()` in `toggleChip` is gone now the chip itself fires, so a quiz chip is
    /// acknowledged once. Mutant: restore the call in `toggleChip` — this fails.
    func testTheHabitsFlowDoesNotDoubleTheChipHaptic() throws {
        let flow = try code(Self.habitsFlow)
        guard let start = flow.range(of: "private func toggleChip("),
              let end = flow.range(of: "private func selectPace(") else {
            return XCTFail("toggleChip / selectPace not found in RedesignHabitsFlow")
        }
        let body = flow[start.lowerBound..<end.lowerBound]
        XCTAssertFalse(body.contains("TitheHaptics"),
                       "HabitsChip fires the chip's haptic now; toggleChip must not fire a second")
        XCTAssertTrue(flow.contains("TitheHaptics.play(.tap)"), "PC-9's mark haptic is untouched")
    }

    // MARK: - 3 · The dials

    /// Ruling A-3, the dials: the shipped `StakeDial` ticks on a VALUE CHANGE
    /// (`Screen9_Amount.swift:90-95`), so the redesign's amount / fitness block does the same —
    /// at the clamp's floor and ceiling nothing moves and nothing is felt.
    /// Mutant: drop the `guard next != currentValue` — a dead press buzzes; this fails.
    func testTheAmountAndFitnessDialsTickOnAValueChange() throws {
        let blocks = try code(Self.branchBlocks)
        XCTAssertTrue(blocks.contains("TitheHaptics.tap()"), "TitheAmountBlock ticks")
        XCTAssertTrue(blocks.contains("guard next != currentValue else { return }"),
                      "no tick where the clamp refuses to move")
    }

    // MARK: - 4 · The permission hatch (A1)

    /// Ruling A-1. The secondary's string is the shipped one — no new member-facing string
    /// (global constraint 4), and the redesign step-1 hatch and the shipped step-1 hatch read
    /// the same constant.
    func testTheHatchUsesTheShippedString() {
        XCTAssertEqual(CopyBank.Permissions.ScreenTime.deniedNotNow, "Not now")
        XCTAssertEqual(PermissionsScreenState(step: .screenTime, screenTimeDenied: true).secondaryLabel,
                       CopyBank.Permissions.ScreenTime.deniedNotNow)
        XCTAssertNil(PermissionsScreenState(step: .screenTime).secondaryLabel,
                     "no hatch before a denial — Screen Time is the one requirement (comp + B10)")
    }

    /// The shipped predicate, mirrored: steps 2 and 3 always carry their Not now, Done carries
    /// none, step 1 carries one only after a recorded denial
    /// (`PermissionsSequence.escapeLabel(for:recordedFailure:)`).
    func testTheSecondaryMatchesTheShippedPredicateOnEveryStep() {
        XCTAssertEqual(PermissionsScreenState(step: .notifications).secondaryLabel,
                       PermissionsScreen.Copy.step2Secondary)
        XCTAssertEqual(PermissionsScreenState(step: .health).secondaryLabel,
                       PermissionsScreen.Copy.step3Secondary)
        XCTAssertNil(PermissionsScreenState(step: .done).secondaryLabel)
        XCTAssertNil(PermissionsScreenState(step: .done, screenTimeDenied: true).secondaryLabel,
                     "a recorded denial never puts a skip on Done")
    }
}
