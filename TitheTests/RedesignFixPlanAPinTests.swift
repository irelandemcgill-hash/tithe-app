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
    private static let commitFlowScreens = "Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"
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

    /// Ruling A-3's de-duplication rule. FOUR redesign pill sites are bound to a closure that
    /// already plays its own, richer haptic on the SAME tap; each opts out with `haptic: .none`
    /// so the member feels one thing, not two.
    ///
    ///  - `ShieldScreen`'s primary → `RedesignShieldFlow.swift:31`'s `{ TitheHaptics.tap() }`.
    ///  - `ExitConfirmScreen`'s primary → `RedesignExitChain.confirm`'s `moneyConfirm()`.
    ///  - `FulfillScreen`'s primary → `RedesignFulfillFlow.claim`'s `action()`.
    ///  - `StartingScheduleScreen`'s primary → the container's `ScheduleWriter`'s `commit()`.
    ///
    /// CORRECTION 2026-09-15 (fix round 1): this pin and its report said THREE. The fourth,
    /// `ShieldScreen`, was missed because the first audit resolved `stayAction` BY NAME and
    /// landed on `ShieldConfirmScreen`'s identically-named parameter
    /// (`ShieldPhaseScreens.swift:60`), which rides a quiet link — a different struct. Literals
    /// alone cannot catch that class of miss, so `testNoIntegrationHapticReachesAPillWithoutOptingOut`
    /// below re-derives the set from the call graph on every run.
    ///
    /// Mutant: drop `haptic: .none` from any one of the four — this fails.
    func testTheFourPillSitesWithTheirOwnHapticOptOut() throws {
        let commitFlow = try code(Self.commitFlowScreens)
        XCTAssertTrue(commitFlow.contains("TithePillButton(Copy.primaryCTA, haptic: .none, action: stayAction)"),
                      "ShieldScreen's pill defers to RedesignShieldFlow's own tap()")
        // …and only that one in this file: `CommitUnlockScreen.keepAction` is supplied by
        // `sessionService.keepReclaiming()`, which plays nothing.
        XCTAssertTrue(commitFlow.contains("TithePillButton(Copy.primaryCTA, action: keepAction)"),
                      "CommitUnlockScreen's pill keeps the default .action")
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

    // MARK: - 1b · The invariant, re-derived from the call graph on every run
    //
    // MECHANISM, stated so the pin's reach is not overclaimed. Over comment-stripped source:
    //
    //   1. Every `Tithe/Screens/Redesign/*.swift` and `Tithe/Components/Redesign/*.swift` file
    //      is split into top-level `struct` blocks. Inside each block, every `TithePillButton(`
    //      call (joined across up to 8 lines, since several are multi-line) whose `action:` is a
    //      bare identifier yields a CONSUMER pair `(structName, paramName)` plus whether that
    //      exact call carries `haptic: .none`.
    //   2. Every `Tithe/Screens/Redesign/Integration/*.swift` file is searched for constructions
    //      of those struct names. Inside the construction's balanced parentheses, the argument
    //      labelled `paramName` is taken up to its next top-level comma. It FIRES if the
    //      expression names `TitheHaptics`, or is a bare identifier resolving to a `func` in the
    //      same file whose body names `TitheHaptics`.
    //   3. Every firing pair must be an opted-out pill site.
    //
    // REACH: one hop. `StartingScheduleScreen.primaryAction`'s haptic is TWO hops away (the
    // screen's primary runs `RedesignStartingScheduleFlowModel.accept()`, which calls the
    // container's `ScheduleWriter.write`, which plays `commit()`), so the scan cannot see it and
    // it is pinned by name above. The count assertion states that gap as an explicit constant
    // rather than hiding it: opted-out pill sites == one-hop detections + the named two-hop one.

    private struct PillConsumer: Hashable {
        let type: String
        let param: String
        let optedOut: Bool
    }

    /// Joins a `TithePillButton(` call that may span several lines, then stops at its closing
    /// paren or trailing closure — enough to read `action:` and `haptic:` off one call.
    private static func pillCalls(in structBody: String) -> [String] {
        let lines = structBody.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        var calls: [String] = []
        for (i, line) in lines.enumerated() where line.contains("TithePillButton(") {
            let window = lines[i..<min(i + 8, lines.count)].joined(separator: " ")
            guard let start = window.range(of: "TithePillButton(") else { continue }
            calls.append(String(window[start.lowerBound...]))
        }
        return calls
    }

    private static func structBlocks(in source: String) -> [(name: String, body: String)] {
        var blocks: [(String, String)] = []
        var current: String?
        var body = ""
        for line in source.split(separator: "\n", omittingEmptySubsequences: false) {
            if line.hasPrefix("struct ") || line.hasPrefix("private struct ") {
                if let name = current { blocks.append((name, body)) }
                current = line.split(separator: " ").dropFirst(line.hasPrefix("private ") ? 2 : 1).first
                    .map { $0.prefix(while: { $0.isLetter || $0.isNumber || $0 == "_" }) }
                    .map(String.init)
                body = ""
            } else {
                body += line + "\n"
            }
        }
        if let name = current { blocks.append((name, body)) }
        return blocks
    }

    /// Takes the argument labelled `param` out of a balanced argument list, up to its next
    /// top-level comma.
    private static func argument(_ param: String, in args: String) -> String? {
        guard let labelRange = args.range(of: param + ":") else { return nil }
        var depth = 0
        var out = ""
        for ch in args[labelRange.upperBound...] {
            if "({[".contains(ch) { depth += 1 }
            if ")}]".contains(ch) { depth -= 1 }
            if ch == "," && depth == 0 { break }
            out.append(ch)
        }
        return out.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func constructionArguments(of type: String, in source: String) -> [String] {
        var out: [String] = []
        var searchFrom = source.startIndex
        while let hit = source.range(of: type + "(", range: searchFrom..<source.endIndex) {
            var depth = 1
            var args = ""
            var i = hit.upperBound
            while i < source.endIndex, depth > 0 {
                let ch = source[i]
                if ch == "(" { depth += 1 }
                if ch == ")" { depth -= 1 }
                if depth > 0 { args.append(ch) }
                i = source.index(after: i)
            }
            out.append(args)
            searchFrom = hit.upperBound
        }
        return out
    }

    private static func fires(_ expression: String, in source: String) -> Bool {
        if expression.contains("TitheHaptics") { return true }
        let ident = expression.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !ident.isEmpty, ident.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "_" }) else { return false }
        guard let funcRange = source.range(of: "func " + ident + "(") else { return false }
        guard let open = source.range(of: "{", range: funcRange.upperBound..<source.endIndex) else { return false }
        var depth = 1
        var body = ""
        var i = open.upperBound
        while i < source.endIndex, depth > 0 {
            let ch = source[i]
            if ch == "{" { depth += 1 }
            if ch == "}" { depth -= 1 }
            if depth > 0 { body.append(ch) }
            i = source.index(after: i)
        }
        return body.contains("TitheHaptics")
    }

    /// Ruling A-3's de-duplication rule as an INVARIANT rather than a list of literals. A new
    /// Integration closure that plays a haptic into a pill's action parameter fails this pin on
    /// the run it is written, which is exactly what did NOT happen for `ShieldScreen`.
    ///
    /// Mutant: revert the `haptic: .none` at `CommitFlowSessionScreens.swift:393` — this fails
    /// with `ShieldScreen.stayAction` named.
    func testNoIntegrationHapticReachesAPillWithoutOptingOut() throws {
        let root = try Self.repoRoot()
        let screenFiles = try Self.swiftFiles(under: root.appendingPathComponent("Tithe/Screens/Redesign"), recursive: false)
            + Self.swiftFiles(under: root.appendingPathComponent("Tithe/Components/Redesign"), recursive: false)
        let integrationFiles = try Self.swiftFiles(under: root.appendingPathComponent("Tithe/Screens/Redesign/Integration"), recursive: false)

        var consumers: Set<PillConsumer> = []
        var optedOutCount = 0
        for url in screenFiles {
            let source = Self.codeOnly(try String(contentsOf: url, encoding: .utf8))
            for (name, body) in Self.structBlocks(in: source) {
                for call in Self.pillCalls(in: body) {
                    let optedOut = call.contains("haptic: .none")
                    if optedOut { optedOutCount += 1 }
                    guard let actionRange = call.range(of: "action:") else { continue }
                    let ident = call[actionRange.upperBound...]
                        .drop(while: { $0 == " " })
                        .prefix(while: { $0.isLetter || $0.isNumber || $0 == "_" })
                    guard !ident.isEmpty else { continue }
                    consumers.insert(PillConsumer(type: name, param: String(ident), optedOut: optedOut))
                }
            }
        }
        XCTAssertGreaterThan(consumers.count, 30, "the consumer scan found nothing — the parser broke, not the code")

        var detected: [String] = []
        for url in integrationFiles {
            let source = Self.codeOnly(try String(contentsOf: url, encoding: .utf8))
            for consumer in consumers {
                for args in Self.constructionArguments(of: consumer.type, in: source) {
                    guard let expression = Self.argument(consumer.param, in: args) else { continue }
                    guard Self.fires(expression, in: source) else { continue }
                    let site = "\(consumer.type).\(consumer.param)"
                    if !detected.contains(site) { detected.append(site) }
                    XCTAssertTrue(consumer.optedOut,
                                  "\(url.lastPathComponent) plays a haptic into \(site), which a "
                                  + "TithePillButton consumes — that pill must pass haptic: .none")
                }
            }
        }

        XCTAssertEqual(Set(detected),
                       ["ShieldScreen.stayAction", "ExitConfirmScreen.moveAction", "FulfillScreen.transferAction"],
                       "the one-hop call graph's own answer; a new one here needs a ruling, not a quiet opt-out")
        // The stated gap: `StartingScheduleScreen.primaryAction` is two hops from its haptic, so
        // the scan cannot see it and it is counted here by name. Any FIFTH opt-out breaks this.
        XCTAssertEqual(optedOutCount, detected.count + 1,
                       "opted-out pill sites == one-hop detections + the named two-hop "
                       + "StartingScheduleScreen.primaryAction (ScheduleWriter -> commit())")
    }

    private static func repoRoot(from filePath: String = #filePath) throws -> URL {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return directory
            }
            directory = directory.deletingLastPathComponent()
        }
        throw NSError(domain: "RedesignFixPlanAPinTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "repo root not found"])
    }

    private static func swiftFiles(under directory: URL, recursive: Bool) -> [URL] {
        let contents = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        return contents.filter { $0.pathExtension == "swift" }.sorted { $0.path < $1.path }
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

    /// The shipped predicate, mirrored — and the mirror is LOAD-BEARING (fix round 1, Minor 2):
    /// every assertion below reads the shipped
    /// `PermissionsSequence.escapeLabel(for:recordedFailure:)`
    /// (`PermissionsSequenceView.swift:132-140`) rather than the redesign's own constants, so a
    /// drift on EITHER side fails here instead of two routes quietly disagreeing about when a
    /// member may leave the one requirement.
    ///
    /// Step 1 is pinned BOTH ways: `recordedFailure: nil` is the trap the C1 note reserves to
    /// the founder (B10, no skip before a failure), and a recorded `.restricted` — the grant
    /// that can never succeed — is the case the escape exists for. Mutant: draw the secondary
    /// unconditionally on step 1, or key it on `deniedLine` instead of the recorded failure —
    /// one of these two fails.
    func testTheSecondaryMatchesTheShippedPredicateOnEveryStep() {
        typealias Shipped = PermissionsSequence

        // Step 1, not yet denied: both routes offer nothing.
        XCTAssertNil(Shipped.escapeLabel(for: .screenTime, recordedFailure: nil))
        XCTAssertEqual(PermissionsScreenState(step: .screenTime).secondaryLabel,
                       Shipped.escapeLabel(for: .screenTime, recordedFailure: nil))

        // Step 1 after a recorded failure: both routes offer the same escape. `.restricted` is
        // the supervised/MDM device whose grant can never succeed; `.cancelled` is the member
        // who declined. The shipped predicate does not distinguish them and neither does this.
        for failure: FocusAuthorizationFailure in [.restricted, .cancelled, .accountOrNetwork, .generic] {
            XCTAssertEqual(PermissionsScreenState(step: .screenTime, screenTimeDenied: true).secondaryLabel,
                           Shipped.escapeLabel(for: .screenTime, recordedFailure: failure),
                           "step 1 after \(failure) must offer exactly what the shipped route offers")
        }

        // Steps 2 and 3: an unconditional Not now on both routes, same string.
        XCTAssertEqual(PermissionsScreenState(step: .notifications).secondaryLabel,
                       Shipped.escapeLabel(for: .notifications, recordedFailure: nil))
        XCTAssertEqual(PermissionsScreenState(step: .health).secondaryLabel,
                       Shipped.escapeLabel(for: .health, recordedFailure: nil))
        XCTAssertNotNil(PermissionsScreenState(step: .notifications).secondaryLabel,
                        "both sides nil would satisfy the equality above without a mirror")

        // Done has no shipped counterpart — `PermissionsSequence.Step` carries no `.done` — so
        // it is asserted directly: nothing to skip past, with or without a recorded denial.
        XCTAssertNil(PermissionsScreenState(step: .done).secondaryLabel)
        XCTAssertNil(PermissionsScreenState(step: .done, screenTimeDenied: true).secondaryLabel,
                     "a recorded denial never puts a skip on Done")
    }
}
