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
        // CHANGED 2026-09-20, U-10 (UX audit group 3): the guard gained a second condition,
        // `!isWorking`, so a pill in the working state also stays silent (the same "a dead CTA
        // never buzzes" rule, extended to "a working one doesn't either"). `enabled` is still the
        // first, unconditional half of the guard.
        XCTAssertTrue(tail.contains("guard enabled, !isWorking else { return }"),
                      "the enabled/isWorking guard still precedes the haptic — a gated or working CTA stays silent")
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
        XCTAssertTrue(commitFlow.contains("TithePillButton(Copy.primaryCTA, style: .glass, action: keepAction)"),
                      "CommitUnlockScreen's pill keeps the default .action")
        let exit = try code(Self.exitScreens)
        // 2026-09-30 DATED CORRECTION (step 3, Task 9, P-126): the label is path-aware ("Give and
        // step away" on a cause). The rule this pin holds, `haptic: .none`, is unchanged.
        // 2026-09-30 (step 3, Task 9 fix, E1 to E3 laid out as the board draws them): the pill is
        // the board's glass style; the `haptic: .none` rule is unchanged.
        XCTAssertTrue(exit.contains("TithePillButton(Copy.primaryLabel(for: act), style: .glass, haptic: .none, action: moveAction)"),
                      "the money gate's pill defers to RedesignExitChain's moneyConfirm()")
        let obligation = try code(Self.obligationScreens)
        // 2026-09-20 DATED CORRECTION (pre-release fixes Task 4, hunt #20): the label expression
        // gained the `ctaOverride` rung, because a `.cause` record draws "Give now" on this pill.
        // The RULE this pin holds is unchanged and is the `haptic: .none` — `RedesignFulfillFlow
        // .claim` still plays the only haptic on this tap, including on the arm that opens the
        // cause picker instead of the rail.
        // Step 2, Task 8b (DATED CORRECTION, 2026-09-29): her sheet's pill is glass, so the call
        // gained `style: .glass`; the rule held here, `haptic: .none`, is unchanged.
        XCTAssertTrue(obligation.contains("TithePillButton(ctaOverride ?? Copy.cta, style: .glass, haptic: .none, action: transferAction)"),
                      "FulfillScreen's pill defers to RedesignFulfillFlow.claim's own action()")
        // …and only that one. The H2 / H2b card's pill (was `ObLapsedScreen`'s, retired in step 2
        // Task 8) runs `RedesignHomeFlow`'s `completeTransfer`, which plays nothing, so it keeps
        // the default and stays acknowledged. Mutant: opt it out too — this fails.
        let home = try code("Tithe/Screens/Redesign/HomeScreen.swift")
        XCTAssertTrue(home.contains("TithePillButton(words.cta, style: .glass, action: completeTransfer)"),
                      "the transfer card's pill keeps the default .action")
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
        primitiveCalls(of: "TithePillButton", in: structBody)
    }

    /// Fix plan A, Task 2 (ruling R-A): the same join, parameterised, so the quiet links get the
    /// identical call-graph invariant the pill got in Task 1's fix round rather than a second,
    /// weaker scan written by hand.
    private static func primitiveCalls(of type: String, in structBody: String) -> [String] {
        let lines = structBody.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        var calls: [String] = []
        for (i, line) in lines.enumerated() where line.contains(type + "(") {
            let window = lines[i..<min(i + 8, lines.count)].joined(separator: " ")
            guard let start = window.range(of: type + "(") else { continue }
            // 2026-09-30 (step 3, Task 9 fix). The call ends at its own balanced `)`: an 8-line
            // window also swallowed the NEXT call's arguments, so E1's glass pill read as opted
            // out because its quiet-tone sibling three lines down passes `haptic: .none`.
            var depth = 0
            var call = ""
            for ch in window[start.lowerBound...] {
                call.append(ch)
                if ch == "(" { depth += 1 }
                if ch == ")" { depth -= 1; if depth == 0 { break } }
            }
            calls.append(call)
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
        // EXTENDED 2026-09-15 (fix round 1, ruling R-Y). `HomeView.swift` joins the supplier set.
        // It is not in `Integration/`, but it IS the supplier boundary for the whole Home surface:
        // it builds `RedesignHomeActions` (`:344`) and hands it to `RedesignHomeFlow`, which
        // spreads the members across the screens' parameters. Round 0's scan stopped at
        // `Integration/` and at one hop, so it could not see that `startReclaiming` is
        // `beginSetupFlow` — a function that plays `TitheHaptics.action()` — reaching three
        // pills. The review found that double by hand. A scan that has to be supplemented by
        // hand is not an invariant, so the scan now reaches the boundary instead.
        let integrationFiles = try Self.swiftFiles(under: root.appendingPathComponent("Tithe/Screens/Redesign/Integration"), recursive: false)
            + [root.appendingPathComponent("Tithe/Screens/Home/HomeView.swift")]
        let supplierSources = try integrationFiles.map { Self.codeOnly(try String(contentsOf: $0, encoding: .utf8)) }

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
                    // HOP 1: the argument is the firing expression itself, or a local func that
                    // fires. HOP 2 (fix round 1): the argument is `actions.foo` — a member of a
                    // SUPPLIER STRUCT constructed elsewhere in the scanned set. Resolve the
                    // member to what that construction passes, then ask again.
                    var fires = Self.fires(expression, in: source)
                    if !fires, let hop = Self.supplierMember(expression, sources: supplierSources) {
                        fires = Self.fires(hop.expression, in: hop.source)
                    }
                    guard fires else { continue }
                    let site = "\(consumer.type).\(consumer.param)"
                    if !detected.contains(site) { detected.append(site) }
                    XCTAssertTrue(consumer.optedOut,
                                  "\(url.lastPathComponent) plays a haptic into \(site), which a "
                                  + "TithePillButton consumes — that pill must pass haptic: .none")
                }
            }
        }

        XCTAssertEqual(Set(detected),
                       // 2026-09-30 (step 3, Task 9 fix): E1's "End now" is the board's quiet-tone
                       // PILL now, not a quiet link, so its opt-out moved from the quiet-link pin
                       // below to this one.
                       ["ShieldScreen.stayAction", "ExitConfirmScreen.moveAction", "FulfillScreen.transferAction",
                        "RedesignHomeScreen.startReclaiming", "HomeIdleScreen.startReclaiming",
                        "CommitUnlockScreen.endNowAction"],
                       "the call graph's own answer; a new one here needs a ruling, not a quiet opt-out")
        // ARITHMETIC. Opted-out pill CALL SITES are counted; `detected` counts (struct, parameter)
        // CONSUMERS, and one consumer can have several call sites. So (DATED CORRECTION 2026-09-30:
        // this read 5 and 8 after E1's "End now" joined as a pill; the assertion was right, the
        // comment was not):
        //   6 detected consumers
        // + 1 `StartingScheduleScreen.primaryAction`, two hops through a `ScheduleWriter` value
        //   rather than a struct member, so the resolver above cannot see it — named here
        // + 2 more `RedesignHomeScreen.startReclaiming` pills (`idleBlock`, `emptyBlock` and, since
        //   step 2 Task 11, `upcomingBlock` each draw one from the same parameter)
        // = 9.
        XCTAssertEqual(optedOutCount, detected.count + 3,
                       "opted-out pill sites == resolved consumers + the named two-hop "
                       + "StartingScheduleScreen.primaryAction + RedesignHomeScreen's two further startReclaiming pills")
    }

    /// Ruling R-Y's second hop. `RedesignHomeFlow` passes `actions.startReclaiming` into a
    /// screen's pill parameter; the closure itself is `HomeView`'s, written into
    /// `RedesignHomeActions(...)` one file away. Resolves `binding.member` to whatever that
    /// struct's construction passes for `member`, and returns the source it was found in so the
    /// caller can look the identifier up where it is actually defined.
    private static func supplierMember(_ expression: String, sources: [String]) -> (expression: String, source: String)? {
        let parts = expression.trimmingCharacters(in: .whitespacesAndNewlines).split(separator: ".")
        guard parts.count == 2, parts.allSatisfy({ $0.allSatisfy { $0.isLetter || $0.isNumber || $0 == "_" } }) else {
            return nil
        }
        let member = String(parts[1])
        for source in sources {
            for suffix in ["Actions("] {
                var searchFrom = source.startIndex
                while let hit = source.range(of: suffix, range: searchFrom..<source.endIndex) {
                    // Re-read the balanced argument list from this construction.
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
                    if let inner = argument(member, in: args) { return (inner, source) }
                    searchFrom = hit.upperBound
                }
            }
        }
        return nil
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

// MARK: - Fix plan A, Task 2 — Home tells the truth and acknowledges (rows A3 to A9)
//
// Same house shape as the class above: source scans over comment-stripped code, every pin
// carrying the named mutant that kills it. Kept in this file (not a new one) because Task 2's
// acknowledgement work is the same law Task 1 landed in the primitives, extended to the quiet
// links by ruling R-A.
extension RedesignFixPlanAPinTests {

    private static let homeView = "Tithe/Screens/Home/HomeView.swift"
    private static let homeScreen = "Tithe/Screens/Redesign/HomeScreen.swift"
    private static let ledgerScreen = "Tithe/Screens/Redesign/ObligationScreens.swift"
    private static let quietLink = "Tithe/Screens/Redesign/SessionExitScreens.swift"
    private static let quietTextButton = "Tithe/Components/Redesign/AuditContentBlocks.swift"

    /// A3 (ruling R-B). `applyObligationResult` writes `obligationNotice` for withdrawn /
    /// needsRelink / failed, and its only renderer sat in the `#else` arm — under the flag the
    /// member was never told their money did not move. The redesign surface passes it now.
    ///
    /// *** NAMED MUTANT (d) — drop `notice:` from the `RedesignHomeFlow` construction: dies. ***
    func test_theNoticeRendersOnTheRedesignSurface() throws {
        let src = try code(Self.homeView)
        guard let start = src.range(of: "private func redesignLiveSurface(") else {
            return XCTFail("redesignLiveSurface not found — the scan broke, not the code")
        }
        // Step 2, Task 8: the window widened 6_000 -> 7_000 (the function gained the hero rule and
        // P-108's source lines); the assertion is unchanged. 2026-09-29 (T addendum 40): 7_000 ->
        // 8_000, the function regained the U-12 window-label source; the assertion is unchanged.
        let body = String(src[start.lowerBound...].prefix(8_000))
        XCTAssertTrue(body.contains("notice: obligationNotice"),
                      "the live redesign surface must hand RedesignHomeFlow the obligation notice")
        XCTAssertTrue(src.contains("RedesignHomeFlow(") && src.contains("obligationNotice"),
                      "the flag route reads the same one-render notice the shipped route renders")
        let flow = try code("Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift")
        XCTAssertTrue(flow.contains("var notice: String?"), "the flow carries the notice through")
        XCTAssertTrue(flow.contains("notice: notice"), "the flow hands it to the screens that draw it")
        // EXTENDED 2026-09-15 (fix round 2, ruling R-AD). Round 1's loop held two files, so three
        // of the six redesign Home surfaces drew no caption at all and a withdrawn transfer that
        // landed on `.startingSoon`, `.justReclaimed` or `.transferPending` was silent. Every
        // Home surface that can host the notice is now in this loop, and the flow's pass-through
        // is asserted per screen below rather than by one `flow.contains("notice: notice")` that
        // a single surviving call site would satisfy.
        // CORRECTED 2026-09-15 (fix round 3, ruling R-AI). Round 2 asserted
        // `screen.contains("noticeLine")`, which the `private var noticeLine` DECLARATION
        // satisfies on its own — so deleting the CALL left the caption undrawn and this pin
        // green. The re-review proved it by applying round 2's own `ad-caption` mutant in memory,
        // and `fix2-mutant-ad-caption.log` confirms it: ONE error, naming only `ObPendingScreen`.
        // A declaration is not a drawing. What is asserted now is the INVOCATION — a line whose
        // whole content is `noticeLine` — or, for the screens that inline the caption instead of
        // extracting it, the `if !notice.isEmpty {` gate itself.
        for path in [Self.homeScreen,
                     "Tithe/Screens/Redesign/HomeIdleScreen.swift",
                     "Tithe/Screens/Redesign/HomeCommitFlowScreens.swift",
                     "Tithe/Screens/Redesign/ObPendingScreen.swift"] {
            let screen = try code(path)
            // The two shapes are asserted SEPARATELY, and which one applies is decided by the
            // file itself. An `||` across them is how round 3's first attempt let
            // `ad-caption-commit` survive a second time: the extracted `noticeLine`'s OWN body
            // contains `if !notice.isEmpty {`, so the inline-gate branch was satisfied by the
            // very declaration whose call had just been deleted. Measured, not reasoned — the
            // mutant survived, the pin was fixed, the mutant died.
            if screen.contains("private var noticeLine") {
                let invokes = screen.split(separator: "\n", omittingEmptySubsequences: false)
                    .contains { $0.trimmingCharacters(in: .whitespaces) == "noticeLine" }
                XCTAssertTrue(invokes,
                              "\(path) declares a notice caption and must CALL it — a `private var noticeLine` "
                              + "nothing invokes draws nothing (ruling R-AI)")
            } else {
                XCTAssertTrue(screen.contains("if !notice.isEmpty {"),
                              "\(path) draws the notice caption inline, gated on the notice itself")
            }
            XCTAssertTrue(screen.contains("TitheDark.ink62"),
                          "\(path) draws it in the one caption tone, not a tone of its own")
            XCTAssertFalse(screen.contains(".alert("), "\(path) must draw the notice as a caption, never a modal (ruling A-2)")
        }
        // Ruling R-AI's second half: `HomeSoonScreen` and `HomeReclaimedScreen` do not draw the
        // caption themselves — they hand the notice to `HomeCommitFlowLayout`, whose own
        // `notice` defaults to "". Round 2 pinned the flow's hop INTO those two screens and the
        // layout's drawing, and nothing in between, so either screen could have quietly dropped
        // the value on the floor and every assertion would still have passed.
        //
        // *** NAMED MUTANTS (ad-hop-soon) / (ad-hop-reclaimed) — delete either `notice: notice`:
        // dies, naming that screen. ***
        let commitFlow = try code("Tithe/Screens/Redesign/HomeCommitFlowScreens.swift")
        for screen in ["HomeSoonScreen", "HomeReclaimedScreen"] {
            guard let body = Self.structBlocks(in: commitFlow).first(where: { $0.name == screen })?.body else {
                return XCTFail("\(screen) not found — the scan broke, not the code")
            }
            guard let args = Self.constructionArguments(of: "HomeCommitFlowLayout", in: body).first else {
                return XCTFail("\(screen) no longer composes HomeCommitFlowLayout")
            }
            XCTAssertEqual(Self.argument("notice", in: args), "notice",
                           "\(screen) must hand its notice to HomeCommitFlowLayout — the layout's own default is "
                           + "\"\", so a dropped hop is a silent money failure, not a compile error")
        }
        // The flow's own pass-throughs, one per surface — the half a screen-side pin cannot see.
        //
        // *** NAMED MUTANTS (ad-soon) / (ad-reclaimed) / (ad-pending) — drop any one of the three
        // pass-throughs: dies, naming that screen. ***
        for (screen, construction) in [("HomeSoonScreen", "HomeSoonScreen("),
                                       ("HomeReclaimedScreen", "HomeReclaimedScreen("),
                                       ("ObPendingScreen", "ObPendingScreen(")] {
            guard let call = flow.range(of: construction) else {
                return XCTFail("the flow no longer constructs \(screen)")
            }
            XCTAssertTrue(String(flow[call.upperBound...].prefix(700)).contains("notice: notice ?? \"\""),
                          "the flow must hand \(screen) the notice — round 1 left it silent")
        }
        // Fix round 1 (ruling R-W) held that `obLapsed` must render the notice. Step 2, Task 8
        // (DATED CORRECTION, 2026-09-29): H2b is the standard screen now, which takes the notice
        // above, and draws it on `.actionOutstanding` as the board's solid module, once.
        //
        // *** NAMED MUTANT (n) — drop `outstandingNoticeModule` from `actionOutstandingBlock`: dies.
        let home = try code("Tithe/Screens/Redesign/HomeScreen.swift")
        guard let column = home.range(of: "private var actionOutstandingBlock: some View {"),
              let columnEnd = home.range(of: "private var sessionActiveBlock: some View {") else {
            return XCTFail("the .actionOutstanding column not found — the scan broke, not the code")
        }
        let columnBody = String(home[column.upperBound..<columnEnd.lowerBound])
        XCTAssertTrue(columnBody.contains("if !notice.isEmpty {") && columnBody.contains("outstandingNoticeModule"),
                      "H2 and H2b draw the notice, as a module, only when there is one")
        XCTAssertTrue(columnBody.contains(".onAppear(perform: onNoticeShown)"),
                      "the module reports its own appearance to the latch")
    }

    /// A3, second half (ruling R-V; ruling A-2's `notice -> noNotice`), REWRITTEN in the
    /// whole-plan fix wave (ruling W-1). Round 0 wrote the contract into two doc comments and no
    /// code. Round 1 wrote it as a REFRESH COUNT, and the final review found that count is not
    /// the member's render: `RedesignFulfillFlow.claim` calls `dismiss()` and then `onResult`, so
    /// `HomeView.applyObligationResult` writes the notice and refreshes (latch up) BEFORE the
    /// pop re-fires `HomeView.body`'s `.onAppear { refresh() }`, and that refresh retired the
    /// notice before a screen had drawn it. Row A3 was silent on the live route.
    ///
    /// What is pinned now is the RENDER latch, on `HomeView`'s side: `refresh()` retires only a
    /// notice the screens have reported, `setObligationNotice(_:)` lowers the latch on every
    /// write (so a new notice is never measured on its predecessor's render), and the live
    /// surface hands the flow the closure that raises it. The screens' half is
    /// `test_theSixNoticeCaptionsReportTheirOwnAppearance`.
    ///
    /// *** NAMED MUTANT (w1-refresh) — retire on `obligationNotice != nil` instead of on the
    /// latch (i.e. round 0's bare clear): dies. ***
    /// *** NAMED MUTANT (w1-setter) — drop the latch reset from `setObligationNotice`: dies. ***
    /// *** NAMED MUTANT (w1-closure) — hand the flow an empty `onNoticeShown`: dies. ***
    func test_theNoticeIsRetiredOnlyOnceItHasBeenDrawn() throws {
        let src = try code(Self.homeView)
        guard let start = src.range(of: "func refresh() {") else {
            return XCTFail("refresh() not found — the scan broke, not the code")
        }
        let body = String(src[start.upperBound...].prefix(1_200))
        guard let flag = body.range(of: "#if REDESIGN_ENABLED"),
              let elseArm = body.range(of: "#else"),
              let endif = body.range(of: "#endif") else {
            return XCTFail("the clear must sit inside #if REDESIGN_ENABLED / #else / #endif — Release behaviour is not this plan's to change")
        }
        let arm = String(body[flag.upperBound..<elseArm.lowerBound])
        XCTAssertTrue(arm.contains("if obligationNoticeHasRendered {"),
                      "the flag arm retires ONLY a notice the screens have reported drawing — "
                      + "retiring on the property alone is the bare clear ruling R-V rejected")
        XCTAssertTrue(arm.contains("obligationNotice = nil"), "and when it does retire one, it retires it")
        // The refresh must no longer RAISE the latch: that was round 1's refresh count, and it is
        // what let the fulfill pop's refresh retire an undrawn notice.
        XCTAssertFalse(arm.contains("obligationNoticeHasRendered = true"),
                       "only a screen may raise the latch (ruling W-1); a refresh that raises it "
                       + "is counting refreshes again")
        let releaseArm = String(body[elseArm.upperBound..<endif.lowerBound])
        XCTAssertFalse(releaseArm.contains("obligationNotice"), "Release keeps the behaviour it shipped with")

        // Every write goes through the setter, which lowers the latch — otherwise a notice
        // written while a previous one is on screen would be retired by the next refresh without
        // ever being drawn itself.
        guard let setter = src.range(of: "private func setObligationNotice(_ text: String) {") else {
            return XCTFail("setObligationNotice not found — the one write path is the latch's precondition")
        }
        let setterBody = String(src[setter.upperBound...].prefix(200))
        XCTAssertTrue(setterBody.contains("obligationNotice = text"), "the setter writes the string")
        XCTAssertTrue(setterBody.contains("obligationNoticeHasRendered = false"),
                      "and marks the NEW notice undrawn (ruling W-1)")
        guard let apply = src.range(of: "func applyObligationResult(") else {
            return XCTFail("applyObligationResult not found")
        }
        let applyBody = String(src[apply.upperBound...].prefix(1_500))
        for (result, constant) in [("withdrawn", "CopyBank.Obligation.withdrawnNotice"),
                                   ("needsRelink", "CopyBank.Obligation.linkInstruction"),
                                   ("failed", "CopyBank.Obligation.checkFailedNotice")] {
            XCTAssertTrue(applyBody.contains("setObligationNotice(\(constant))"),
                          "the .\(result) result writes through the setter, not past it")
        }
        XCTAssertTrue(applyBody.contains("refresh()"),
                      "the act still refreshes; that refresh must now find the latch DOWN and leave the notice alone")

        // The closure that raises the latch — the live surface's own hop into the flow.
        guard let construction = src.range(of: "return RedesignHomeFlow(") else {
            return XCTFail("the live surface no longer constructs RedesignHomeFlow")
        }
        XCTAssertTrue(String(src[construction.upperBound...].prefix(900))
            .contains("onNoticeShown: { obligationNoticeHasRendered = true }"),
                      "the live surface hands the flow the closure the captions call (ruling W-1); "
                      + "an empty closure is a notice that can never be retired")
    }

    /// A3, the render half (ruling W-1). The latch is only as good as the report that raises it,
    /// and a caption that draws without reporting leaves a notice standing for the life of the
    /// process. Pinned at the CALL SITES (R-3-F3): the modifier must sit INSIDE each caption's
    /// own `notice.isEmpty` gate — a file-level token would be satisfied by a stray mention, and
    /// a modifier outside the gate would report an appearance no member ever saw.
    ///
    /// *** NAMED MUTANTS (w1-cap-home) / (w1-cap-idle) / (w1-cap-commit) / (w1-cap-lapsed) /
    /// (w1-cap-pending) — delete the `.onAppear(perform: onNoticeShown)` in that one file: dies,
    /// naming that file. ***
    /// *** NAMED MUTANT (w1-hop-soon) — drop `HomeSoonScreen`'s hop into the layout: dies. ***
    func test_theSixNoticeCaptionsReportTheirOwnAppearance() throws {
        // Step 2, Task 8 (DATED CORRECTION, 2026-09-29): `ObLapsedScreen` (ObligationScreens.swift)
        // is retired; `RedesignHomeScreen` draws the notice twice over, as the caption on every
        // standard state but `.actionOutstanding`, and as the board's module on that one. Both
        // report from inside their own gate, checked below the loop.
        let captionFiles = ["Tithe/Screens/Redesign/HomeIdleScreen.swift",
                            "Tithe/Screens/Redesign/HomeCommitFlowScreens.swift",
                            "Tithe/Screens/Redesign/ObPendingScreen.swift"]
        let home = try code(Self.homeScreen)
        XCTAssertTrue(home.contains("var onNoticeShown: () -> Void = {}"))
        XCTAssertEqual(home.components(separatedBy: ".onAppear(perform: onNoticeShown)").count - 1, 2,
                       "HomeScreen.swift reports once per caption: the caption and the H2 module")
        if let caption = home.range(of: "if !notice.isEmpty && state != .actionOutstanding {") {
            XCTAssertTrue(String(home[caption.upperBound...].prefix(900)).contains(".onAppear(perform: onNoticeShown)"),
                          "the caption reports from inside its gate")
        } else {
            XCTFail("the caption's gate moved — the scan broke, not the code")
        }
        if let module = home.range(of: "private var outstandingNoticeModule: some View {") {
            XCTAssertTrue(String(home[module.upperBound...].prefix(900)).contains(".onAppear(perform: onNoticeShown)"),
                          "the module reports its own appearance; it is only built inside `if !notice.isEmpty`")
        } else {
            XCTFail("the H2 notice module moved — the scan broke, not the code")
        }
        for path in captionFiles {
            let screen = try code(path)
            XCTAssertTrue(screen.contains("var onNoticeShown: () -> Void = {}"),
                          "\(path) takes the report closure, no-op by default so every fixture capture is unmoved")
            guard let gate = screen.range(of: "if !notice.isEmpty {") else {
                return XCTFail("\(path) no longer gates its caption on the notice — the scan broke, not the code")
            }
            XCTAssertTrue(String(screen[gate.upperBound...].prefix(900)).contains(".onAppear(perform: onNoticeShown)"),
                          "\(path) must report the caption's appearance from INSIDE the gate (ruling W-1) — "
                          + "a caption that draws without reporting can never be retired")
            XCTAssertEqual(screen.components(separatedBy: ".onAppear(perform: onNoticeShown)").count - 1, 1,
                           "\(path) reports once per caption, not per screen")
        }
        // The two hops a screen-side pin cannot see: `HomeSoonScreen` and `HomeReclaimedScreen`
        // draw nothing themselves, they hand the layout the closure, whose own default is a
        // no-op — so a dropped hop is a silent failure, not a compile error (R-3-F3, R-AI).
        let commitFlow = try code("Tithe/Screens/Redesign/HomeCommitFlowScreens.swift")
        for screen in ["HomeSoonScreen", "HomeReclaimedScreen"] {
            guard let body = Self.structBlocks(in: commitFlow).first(where: { $0.name == screen })?.body else {
                return XCTFail("\(screen) not found — the scan broke, not the code")
            }
            guard let args = Self.constructionArguments(of: "HomeCommitFlowLayout", in: body).first else {
                return XCTFail("\(screen) no longer composes HomeCommitFlowLayout")
            }
            XCTAssertEqual(Self.argument("onNoticeShown", in: args), "onNoticeShown",
                           "\(screen) must hand its report closure to HomeCommitFlowLayout")
        }
        // And the flow's own six pass-throughs, one per surface.
        let flow = try code("Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift")
        XCTAssertTrue(flow.contains("var onNoticeShown: () -> Void = {}"), "the flow carries the closure through")
        // Step 2, Task 8 (DATED CORRECTION, 2026-09-29): five, `ObLapsedScreen` being retired
        // (H2b is `RedesignHomeScreen`'s card).
        XCTAssertEqual(flow.components(separatedBy: "onNoticeShown: onNoticeShown").count - 1, 5,
                       "all five redesign Home surfaces report: RedesignHomeScreen, HomeIdleScreen, "
                       + "HomeSoonScreen, HomeReclaimedScreen, ObPendingScreen")
    }

    /// A4 (rulings R-D, R-AA, R-AB). `standingCard`'s `.carried` arm was `EmptyView()` for days
    /// 0 to 6 while the shipped route drew the progress card — Home was silent for the whole
    /// earn-back.
    ///
    /// CORRECTED 2026-09-15 (fix round 1). Round 0 pinned the opposite of what this now pins: it
    /// asserted the Commit-Flow variant draws NO card and that a carried standing routes Home to
    /// the standard variant. The review found the routing solved nothing — the standard variant's
    /// own `.empty` capture clipped the card under the tab bar one state over — so ruling R-AA
    /// put the card back in the record sheet `05-home.md:44-46` specifies and made the sheet's
    /// live arm scroll. Both halves are pinned here, in their new direction.
    ///
    /// *** NAMED MUTANT (e) — put `EmptyView()` back on the `.carried` arm: dies. ***
    /// *** NAMED MUTANT (p) — drop the card from `HomeIdleScreen`'s column: dies. ***
    func test_theCarriedStandingIsNoLongerEmpty() throws {
        let src = try code(Self.homeScreen)
        guard let start = src.range(of: "private var standingCard") else {
            return XCTFail("standingCard not found — the scan broke, not the code")
        }
        let body = String(src[start.lowerBound...].prefix(9_000))
        guard let carriedArm = body.range(of: "case .carried:") else {
            return XCTFail(".carried must be its own arm, not folded back into the EmptyView() group")
        }
        let arm = String(body[carriedArm.upperBound...].prefix(3_500))
        XCTAssertTrue(arm.contains("HomeCarriedStandingCard("), "the carried arm draws the card")
        XCTAssertTrue(arm.contains("content.carriedProgressLabel"), "the carried arm draws the progress figure")
        XCTAssertTrue(arm.contains("content.carriedProgressFraction"), "the carried arm draws the 5pt track")
        XCTAssertTrue(arm.contains("content.carriedDaysRemainingLabel"), "the carried arm draws the days-remaining line")
        XCTAssertFalse(body.contains("case .none, .carried, .settled:"),
                       "`.carried` must no longer fall into the EmptyView() group")
        // Do-NOT #8: absent, not zeroed.
        XCTAssertTrue(src.contains("content.hasCarriedProgress"), "an absent carried standing draws no card at all")

        // Ruling R-AB: no member-facing literal is minted in a screen file. "delivered" and
        // "Carried" travel as data from `CopyBank.Home`.
        //
        // *** NAMED MUTANT (q) — re-mint "delivered" in HomeScreen.swift: dies. ***
        XCTAssertFalse(src.contains("\"delivered\""), "the caption is CopyBank.Home.deliveredCaption, passed in")
        XCTAssertFalse(src.contains("\"Carried\""), "the eyebrow is CopyBank.Home.carriedLabel, passed in")
        let mapping = try code("Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift")
        XCTAssertTrue(mapping.contains("CopyBank.Home.deliveredCaption"), "the mapping supplies the caption")
        XCTAssertTrue(mapping.contains("CopyBank.Home.carriedLabel"), "the mapping supplies the eyebrow")

        // Ruling R-AA. ONE drawing, in `HomeCarriedStandingCard`; the card sits in the record
        // section of BOTH variants, and the Commit-Flow variant's sheet scrolls on the live route
        // so the tab bar cannot cut it in half. Both halves are pinned so the rule cannot be
        // half-reverted into a member with a carried standing seeing nothing.
        XCTAssertTrue(src.contains("struct HomeCarriedStandingCard"), "the card is one type, not two transcriptions")
        let idle = try code("Tithe/Screens/Redesign/HomeIdleScreen.swift")
        XCTAssertTrue(idle.contains("HomeCarriedStandingCard("),
                      "05-home.md:44-46 puts the card in the record sheet — the Commit-Flow variant draws it")
        XCTAssertTrue(idle.contains("if hasCarriedStanding {"), "absent by default, so homeIdle does not move")
        // Step 2, Task 12 (DATED CORRECTION, 2026-09-29): H11 has no sheet any more. The whole
        // column scrolls on both routes, the card sits under the pill (the board's H11 Carried),
        // and the column ends the bar's height below its last module, so no tab bar can cut it.
        XCTAssertTrue(idle.contains("ScrollView(.vertical, showsIndicators: false) {"),
                      "H11's column scrolls, so the card is always reachable")
        XCTAssertTrue(idle.contains("Spacer().frame(height: TitheTabBar.Metrics.height(for: .standard) + Metrics.bottomClearance)"),
                      "the column reserves the floating bar's height")
        let flow = try code("Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift")
        XCTAssertTrue(flow.contains("if standing == .alert {"),
                      "a carried standing no longer diverts Home to the standard variant")
        XCTAssertTrue(flow.contains("carriedProgressLabel: content.carriedProgressLabel"),
                      "the flow hands the Commit-Flow variant its standing")
        // The standard variant's own half of R-AA: the shipped tab bar FLOATS over its column, so
        // without a bottom inset the last module can never be scrolled clear of it. Live route
        // only, so the fixture column's fixed frame and hard clip are untouched.
        //
        // *** NAMED MUTANT (y) — drop the live bottom inset: dies. ***
        XCTAssertTrue(src.contains("Spacer().frame(height: TitheTabBar.Metrics.height(for: .standard))"),
                      "the live column reserves the floating bar's height so its last module is reachable")
    }

    /// A5 (ruling R-C). A scheduled session more than an hour out fell through to `idleBlock`
    /// and was invisible.
    ///
    /// *** NAMED MUTANT (f) — put `.upcomingRelevant` back in the fallthrough list: dies. ***
    func test_upcomingRelevantHasItsOwnBlock() throws {
        let src = try code(Self.homeScreen)
        guard let start = src.range(of: "private var stateBlock") else {
            return XCTFail("stateBlock not found — the scan broke, not the code")
        }
        let body = String(src[start.lowerBound...].prefix(2_000))
        // The fallthrough arm is ONE line — read exactly that line, so a blank line left behind
        // by comment stripping cannot let the next case bleed into the window.
        guard let fallthroughLine = body.split(separator: "\n", omittingEmptySubsequences: false)
            .first(where: { $0.contains("case .startingSoon") }) else {
            return XCTFail("the bespoke-variant fallthrough arm not found")
        }
        XCTAssertFalse(fallthroughLine.contains(".upcomingRelevant"),
                       "`.upcomingRelevant` must no longer fall through to idleBlock")
        guard let ownArm = body.range(of: "case .upcomingRelevant:") else {
            return XCTFail("`.upcomingRelevant` must have its own arm")
        }
        XCTAssertTrue(String(body[ownArm.upperBound...].prefix(60)).contains("upcomingBlock"),
                      "`.upcomingRelevant` draws its own block")
        // Step 2, Task 12 (Task 11 review): the card's two lines are "Upcoming" and the slot; the
        // note line is deleted (`RedesignHomeMappingTests.test_theUpcomingCardHasNoNoteLine`).
        XCTAssertTrue(src.contains("content.upcomingTitle") && !src.contains("content.upcomingNote"),
                      "the cell draws the board's two lines")
        XCTAssertTrue(src.contains("content.hasUpcoming"), "no scheduled session, no cell")
        // Ruling R-AB: the chevron is decoration the Button's own label already names.
        //
        // *** NAMED MUTANT (r) — drop `.accessibilityHidden(true)`: dies. ***
        guard let chevron = src.range(of: "Image(systemName: \"chevron.right\")") else {
            return XCTFail("the upcoming cell's chevron not found — the scan broke, not the code")
        }
        XCTAssertTrue(String(src[chevron.upperBound...].prefix(400)).contains(".accessibilityHidden(true)"),
                      "the chevron is decoration; VoiceOver must not read a nameless image after the two lines")
        // Ruling R-AB: the title's type is a ladder rung, not a call-site constant.
        // Step 2, Task 11 (DATED CORRECTION, 2026-09-29): the card is the board's now, Medium 18
        // with no tracking (`Home Workbench.dc.html`, H8), so the rung is `labelMedium` in its
        // `homeStatusCellValue` box, not the retired 17pt -0.015em `bodyMedium`.
        XCTAssertTrue(src.contains(".font(TitheTypography.labelMedium)")
                      && src.contains(".titheLineBox(.homeStatusCellValue)"),
                      "the title's type comes from the ladder")
        XCTAssertFalse(src.contains("upcomingTitleTracking"), "and the call-site constant is gone, not shadowed")
    }

    /// A5, second half (ruling R-X). Round 0 took the cell's title from the SHIPPED
    /// `HomeView.upcomingTimeLine`, which renders a clock interval with NO DAY — on a relevance
    /// window that is a full 24 hours (`HomeView.upcomingRelevanceWindow`), so "8:00 PM" could
    /// mean tonight or tomorrow night and the member cannot tell which. R-C's fallback was
    /// written for exactly this and round 0 applied it inverted.
    ///
    /// *** NAMED MUTANT (s) — drop the weekday from the composed title: dies. ***
    func test_theUpcomingTitleCarriesItsDay() throws {
        let mapping = try code("Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift")
        XCTAssertTrue(mapping.contains("static func upcomingTitle(start: Date, end: Date"),
                      "the title is composed here, from the prototype's own shape")
        XCTAssertTrue(mapping.contains("setLocalizedDateFormatFromTemplate(\"EEEE\")"),
                      "the weekday is the prototype's first field and the fact the shipped line omits")
        XCTAssertTrue(mapping.contains("clock.timeStyle = .short"),
                      "the clock is the member's own locale short time — the prototype's 24h is a design-tool artefact")
        XCTAssertFalse(mapping.contains("upcomingTitle: s.upcoming.map { upcomingTimeLine("),
                      "the day-less shipped interval must no longer be the cell's title")
    }

    /// A6. The Day-7 alert card was a live `Button` whose only destination is flag-gated — a
    /// dead tap on today's Release build.
    ///
    /// *** NAMED MUTANT (g) — drop the `#else` arm: dies (Release loses the card entirely). ***
    func test_theDayTenCardIsInertOnRelease() throws {
        let src = try code(Self.homeView)
        guard let anchor = src.range(of: "if let alertCard {") else {
            return XCTFail("the alert-card site not found — the scan broke, not the code")
        }
        let block = String(src[anchor.upperBound...].prefix(900))
        guard let flag = block.range(of: "#if REDESIGN_ENABLED"),
              let elseArm = block.range(of: "#else"),
              let endif = block.range(of: "#endif") else {
            return XCTFail("the alert card must sit inside #if REDESIGN_ENABLED / #else / #endif")
        }
        let debugArm = String(block[flag.upperBound..<elseArm.lowerBound])
        let releaseArm = String(block[elseArm.upperBound..<endif.lowerBound])
        XCTAssertTrue(debugArm.contains("Button"), "the flag arm keeps the tappable card")
        XCTAssertTrue(debugArm.contains("isPresentingDebtSettle"), "the flag arm keeps its destination")
        XCTAssertFalse(releaseArm.contains("Button"), "Release must not carry a button with no destination")
        XCTAssertTrue(releaseArm.contains("HomeStandingCard(standing: alertCard)"),
                      "Release still SHOWS the card — it is simply not tappable")
    }

    /// A7 (ruling R-F). `lastStartRefusal` was set and read nowhere; `refusalNotice` had no call
    /// site. The flag route now says so.
    ///
    /// REVERSED 2026-09-16 (whole-plan fix wave, ruling W-2). Round 0 pinned the opposite: the
    /// observer OUTSIDE every `#if`, on both routes, reading Slice 5's contract as covering both.
    /// The final review found what that costs on Release. Nothing on the shipped route retires
    /// `obligationNotice` — the `#else` arm's own inline `Text` in `HomeView.homeSurface` says it
    /// clears on the next refresh and no code does — so a Release member refused once would carry
    /// that sentence on Home for the life of the process, including after the record it names was
    /// settled somewhere else, where the line is simply false. A notice that cannot be retired is
    /// worse than the silence it replaced, and changing Release is the founder's call, not this
    /// plan's. Release therefore goes back to the silence it shipped with; the flag route keeps
    /// the notice, under `refresh()`'s render latch.
    ///
    /// *** NAMED MUTANT (h) — delete the observer: dies. ***
    /// *** NAMED MUTANT (w2-observer) — take the observer back out of its `#if` (Release surfaces
    /// a notice it can never retire): dies here AND in the HomeView flag-site count pin. ***
    ///
    /// I5, fix round 1 (2026-09-20): the fixed-width windows this test used (600/400, then
    /// widened once to 1500) are a stale-by-construction guess — every time the arm gains
    /// another `.onChange`, the shipped string and the `#else` boundary move further away, and
    /// the next widening is just a bigger guess. Replaced with a slice from this observer to the
    /// NEXT `#endif` after it — the arm's own real boundary, which cannot go stale as the arm's
    /// CONTENTS grow (only a change to where the arm ITSELF closes would move it, and that is
    /// exactly what `RedesignFlagPinTests`/the opens-vs-closes check below still catches).
    func test_aRefusedStartIsSurfacedOnTheFlagRouteAndReleaseKeepsItsShippedSilence() throws {
        let src = try code(Self.homeView)
        guard let observer = src.range(of: ".onChange(of: sessionService.lastStartRefusal)") else {
            return XCTFail("the refusal observer is missing — a refused start is silent again")
        }
        let rest = src[observer.upperBound...]
        guard let endif = rest.range(of: "#endif") else {
            return XCTFail("no #endif follows the refusal observer — the arm never closes")
        }
        let slice = String(rest[rest.startIndex..<endif.lowerBound])
        XCTAssertFalse(slice.isEmpty, "the arm between the observer and its #endif must not be empty")
        XCTAssertEqual(slice.components(separatedBy: "#else").count - 1, 1,
                       "exactly one bare Release branch closes this arm")
        XCTAssertTrue(slice.contains("CopyBank.Obligation.refusalNotice"),
                      "the observer states the shipped refusal string")
        XCTAssertTrue(slice.contains("setObligationNotice("),
                      "and writes it through the one write path, so the render latch measures it (ruling W-1)")
        // The MODIFIER sits inside the flag arm, not a condition inside its closure: a condition
        // inside the closure still compiles an `.onChange` into Release (plan 5's final review,
        // Minor 5). So the arm's opening `#if` is the last one before the observer, and it is
        // still open when the observer is reached.
        let before = String(src[src.startIndex..<observer.lowerBound])
        let opens = before.components(separatedBy: "#if ").count - 1
        let closes = before.components(separatedBy: "#endif").count - 1
        XCTAssertEqual(opens, closes + 1,
                       "the refusal observer must sit INSIDE an open flag arm — on Release it writes a "
                       + "notice the shipped route can never retire (ruling W-2)")
        guard let openFlag = before.range(of: "#if REDESIGN_ENABLED", options: .backwards) else {
            return XCTFail("the open arm is not the REDESIGN_ENABLED one")
        }
        XCTAssertFalse(String(before[openFlag.upperBound...]).contains("#if "),
                       "and the arm it sits in is the REDESIGN_ENABLED one, not some nested fence")
        // The bare `#else` every flag site in this file carries (RedesignFlagPinTests), so
        // Release compiles no observer at all rather than an empty one.
        XCTAssertTrue(slice.contains("#else"), "the site carries its bare Release branch")
    }

    /// A8. Two `try?` fetches swallowed their error, so an unreadable store read as an empty one.
    ///
    /// *** NAMED MUTANT (i) — restore `try? modelContext.fetch`: dies. ***
    func test_homeViewSwallowsNoFetch() throws {
        let src = try code(Self.homeView)
        XCTAssertFalse(src.contains("try? modelContext.fetch"),
                       "a swallowed fetch makes unreadable read as empty — route it to the unreadable path")
        XCTAssertTrue(src.contains("} catch {"), "the fetches route their failure somewhere")
        XCTAssertTrue(src.contains("ledgerUnreadable = true"), "and that somewhere is the existing unreadable path")
    }

    /// A8, second half. The ledger's rows had no scroll (they clipped), and an empty ledger drew
    /// a bare headline with `CopyBank.Ledger.empty` unused on the redesign.
    ///
    /// *** NAMED MUTANT (j) — remove the ScrollView, or the empty branch: dies. ***
    func test_theLedgerScrolls() throws {
        let src = try code(Self.ledgerScreen)
        guard let start = src.range(of: "struct LedgerScreen") else {
            return XCTFail("LedgerScreen not found — the scan broke, not the code")
        }
        let body = String(src[start.lowerBound...].prefix(6_000))
        XCTAssertTrue(body.contains("ScrollView(.vertical"), "a long ledger must scroll rather than clip")
        XCTAssertTrue(body.contains(".scrollIndicators(.hidden)"), "no indicator on a redesign column")
        XCTAssertTrue(body.contains("rows.isEmpty"), "the empty ledger is its own branch")
        // Ruling R-U. The scroll is GATED ON OVERFLOW. A `ScrollView` hosts its content in its
        // own rasterised layer and text at a fractional y renders one sub-pixel differently
        // there — measured: with the scroll always present, `ledger` differed from its
        // pre-Task-2 capture in 3,786 px at max channel delta 207, with and without plan 8's
        // floor `Layout` inside it. `ViewThatFits` keeps a record that FITS on exactly the
        // shipped shape (byte-identical by `cmp`) and falls through to the scroll only when the
        // rows outgrow the column.
        //
        // *** NAMED MUTANT (t) — drop the ViewThatFits and scroll unconditionally: dies. ***
        XCTAssertTrue(body.contains("ViewThatFits(in: .vertical)"),
                      "a ledger that fits must not enter a scroll layer at all — byte-identity is the gate")
        XCTAssertTrue(body.contains("Spacer(minLength: Metrics.gap)"),
                      "the fitting arm keeps the shell's own flex:1 spacer, verbatim")
        XCTAssertTrue(body.contains("LedgerScrollFloor(regionHeight: proxy.size.height)"),
                      "the overflowing arm is plan 8's shape: GeometryReader -> ScrollView -> floor Layout")
        XCTAssertTrue(src.contains("struct LedgerScrollFloor: Layout"),
                      "a sibling of HabitsScrollFloor, not an import of it")
        // The floor measures against an UNBOUNDED height. Measured, in the 15-row diagnostic:
        // proposing `regionHeight` (the Habits floor's own form) compressed the column, and a
        // wrapping row label truncated to "$10 to American Red Cro…" inside the scroll where it
        // wrapped outside it.
        //
        // *** NAMED MUTANT (z) — measure against `regionHeight`: dies. ***
        XCTAssertTrue(src.contains(".sizeThatFits(ProposedViewSize(width: width, height: nil)).height"),
                      "the natural height is measured unbounded, or a wrapping row truncates in the scroll")
        // The screen file is router-only visual (`ObligationScreensPinTests` bans `CopyBank`
        // there), so the shipped string is supplied by the Integration flow and the screen draws
        // it as data. Both halves are pinned, or the branch could draw an empty string.
        XCTAssertTrue(body.contains("Text(emptyLine)"), "the branch draws the line it is handed")
        let flow = try code("Tithe/Screens/Redesign/Integration/RedesignLedgerFlow.swift")
        XCTAssertTrue(flow.contains("emptyLine: CopyBank.Ledger.empty"),
                      "and the flow hands it the shipped empty string")
    }

    /// A9 (ruling R-A). Home's acts were silent: zero `TitheHaptics` sites across the five Home
    /// files. The quiet link is the one quiet-affordance shape in the redesign, so it gets the
    /// tap the way the pill got the action — in the primitive, with the same opt-out.
    ///
    /// *** NAMED MUTANT (k) — delete `TitheHaptics.tap()` from either primitive: dies. ***
    func test_theQuietLinksFireTheTapHaptic() throws {
        for path in [Self.quietLink, Self.quietTextButton] {
            let src = try code(path)
            XCTAssertTrue(src.contains("TitheHaptics.tap()"), "\(path)'s quiet affordance must acknowledge its tap")
            XCTAssertTrue(src.contains("enum Haptic { case tap, none }"), "\(path) carries the pill's opt-out shape")
            XCTAssertTrue(src.contains("if haptic == .tap { TitheHaptics.tap() }"),
                          "\(path) fires only when it was not opted out")
        }
    }

    /// Home's own acts, at the three controls the standard screen owns.
    func test_homeAcknowledgesItsOwnActs() throws {
        let src = try code(Self.homeScreen)
        XCTAssertGreaterThanOrEqual(src.components(separatedBy: "TitheHaptics.tap()").count - 1, 3,
                                    "the alert card, the two active-session quiet links and the upcoming cell each acknowledge")
        XCTAssertTrue(src.contains("TitheAnimation.motion("), "the state block's 380ms rise respects Reduce Motion")
        XCTAssertTrue(src.contains("stateBlockRiseDuration"), "the rise is a named 380ms token, not a literal at the call site")
        // `RedesignHomeScreen.Metrics` is private, so the two numbers are read off the source the
        // way every other Metrics row in this corpus is.
        XCTAssertTrue(src.contains("static let stateBlockRiseDuration: Double = 0.38"),
                      "`05-home.md:30` names 380ms")
        XCTAssertTrue(src.contains("static let stateBlockRise: CGFloat = 10"),
                      "a screen entrance rises at most 10pt (CLAUDE.md, Animation Rules)")
        // The rise defaults OFF so the fixture route stays byte-identical (see the measured note
        // at its call site). That default is only honest if the LIVE route turns it on — without
        // this row, "off by default" would quietly mean "off everywhere".
        let flow = try code("Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift")
        XCTAssertTrue(flow.contains("entranceRise: true"), "the live route turns the rise on")
        XCTAssertFalse(src.contains("var entranceRise: Bool = true"), "and the fixture default stays off")
        // Do-NOT #7: acknowledgement is not celebration.
        XCTAssertFalse(src.contains("TitheHaptics.success()"), "Home never celebrates")
    }

    /// Ruling R-A's own invariant, the pill pin's twin: an Integration closure that already
    /// plays a haptic and lands on a quiet link must opt that link out, or this fails naming the
    /// site. Same one-hop reach, stated rather than hidden.
    ///
    /// *** NAMED MUTANT (l) — drop the `haptic: .none` at `CommitFlowSessionScreens.swift`'s
    /// `endNowAction` quiet link: dies with `CommitUnlockScreen.endNowAction` named. ***
    func testNoIntegrationHapticReachesAQuietLinkWithoutOptingOut() throws {
        let root = try Self.repoRoot()
        let screenFiles = try Self.swiftFiles(under: root.appendingPathComponent("Tithe/Screens/Redesign"), recursive: false)
            + Self.swiftFiles(under: root.appendingPathComponent("Tithe/Components/Redesign"), recursive: false)
        let integrationFiles = try Self.swiftFiles(under: root.appendingPathComponent("Tithe/Screens/Redesign/Integration"), recursive: false)

        var consumers: Set<PillConsumer> = []
        var optedOutCount = 0
        for url in screenFiles {
            let source = Self.codeOnly(try String(contentsOf: url, encoding: .utf8))
            for (name, body) in Self.structBlocks(in: source) {
                for primitive in ["TitheQuietLink", "TitheQuietTextButton"] {
                    for call in Self.primitiveCalls(of: primitive, in: body) {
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
        }
        XCTAssertGreaterThan(consumers.count, 10, "the consumer scan found nothing — the parser broke, not the code")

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
                                  + "quiet link consumes — that link must pass haptic: .none")
                }
            }
        }
        // 2026-09-30 (step 3, Task 9 fix): `CommitUnlockScreen.endNowAction` left this set; E1's
        // "End now" is a quiet-tone pill (the pill pin above holds its opt-out).
        XCTAssertEqual(Set(detected), ["FulfillScreen.attestAction"],
                       "the one-hop call graph's own answer for the quiet links")
        XCTAssertEqual(optedOutCount, detected.count,
                       "every opted-out quiet link is one the graph detected — no quiet opt-outs")
    }
}

// MARK: - Fix plan A, Task 3 — the session loop's end and its acknowledgement (rows A10 to A13)
//
// Same house shape as the two sections above: source scans over comment-stripped code plus the
// one pure predicate this task adds, every pin carrying the named mutant that kills it. Rulings
// A-4 to A-6 and R-H to R-K. Kept in this file because A11 is the same acknowledgement law Task 1
// landed in the primitives and Task 2 extended to the quiet links, now carried to the terminals.
extension RedesignFixPlanAPinTests {

    private static let consequenceCover = "Tithe/Views/ConsequenceConfirmationView.swift"
    private static let titheApp = "Tithe/TitheApp.swift"
    private static let terminalFlow = "Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift"
    private static let shieldFlowFile = "Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift"
    private static let activeSessionView = "Tithe/Screens/ActiveSessionView.swift"
    private static let designSystem = "Tithe/Design/TitheDesignSystem.swift"
    private static let sessionCompleteView = "Tithe/Screens/SessionCompleteView.swift"

    /// The text between two anchors, so a pin reads the CALL SITE rather than a token the
    /// declaration also satisfies (ruling R-3-F3).
    private func between(_ source: String, _ from: String, _ to: String, file: StaticString = #filePath, line: UInt = #line) throws -> String {
        guard let start = source.range(of: from) else {
            XCTFail("anchor not found: \(from)", file: file, line: line)
            throw NSError(domain: "RedesignFixPlanAPinTests", code: 2)
        }
        let rest = source[start.upperBound...]
        guard let end = rest.range(of: to) else {
            XCTFail("closing anchor not found: \(to) after \(from)", file: file, line: line)
            throw NSError(domain: "RedesignFixPlanAPinTests", code: 3)
        }
        return String(rest[..<end.lowerBound])
    }

    // MARK: - A10 · the fallback cover holds under the flag (ruling A-5 / R-H)

    /// `ConsequenceConfirmationView`'s `.task` auto-dismisses at 3.5 s (8 s under VoiceOver). That
    /// is the shipped contract and stays the default; what the flag route needs is the ability to
    /// turn it OFF, because under `REDESIGN_ENABLED` this cover is the LAST screen of the hardest
    /// exit (every `(method, outcome)` pair `RedesignExitChain.consequenceNodeApplies` refuses)
    /// and a screen that vanishes mid-read is gap-audit row A10.
    ///
    /// *** NAMED MUTANT (a) — delete the `guard autoDismisses` line: dies here. ***
    func test_theFallbackCoverCanBeToldNotToAutoDismiss() throws {
        let confirm = try code(Self.consequenceCover)
        XCTAssertTrue(confirm.contains("var autoDismisses: Bool = true"),
                      "the shipped route keeps the timer by DEFAULT (ruling R-H: the shipped route is untouched)")
        // The guard must sit BEFORE the sleep, or the cover still disappears — it would only
        // disappear after waiting, which is the same defect with a later clock.
        let head = try between(confirm, ".task {", "try? await Task.sleep")
        XCTAssertTrue(head.contains("guard autoDismisses else { return }"),
                      "the .task reads the flag before it sleeps")
    }

    /// The other half: the flag arm of `TitheApp`'s consequence cover passes `false`, the Release
    /// arm passes nothing at all. Read as the two arms of the ONE existing `#if REDESIGN_ENABLED`
    /// site (ruling R-T's first branch — the site count stays 8, `RedesignTabsFlowPinTests`).
    ///
    /// *** NAMED MUTANT (b) — drop `autoDismisses: false` at the flag arm: dies here. ***
    func test_theFlagRouteMountsTheCoverWithoutTheTimer() throws {
        let app = try code(Self.titheApp)
        let flagArm = try between(app, "RedesignExitChain.consequenceConfirm(", "#else")
        let releaseArm = try between(app, "RedesignExitChain.consequenceConfirm(", "#endif")
        XCTAssertTrue(flagArm.contains("ConsequenceConfirmationView(autoDismisses: false)"),
                      "the flag route's fallback cover holds until Continue (row A10)")
        let release = releaseArm.replacingOccurrences(of: flagArm, with: "")
        XCTAssertTrue(release.contains("ConsequenceConfirmationView()"),
                      "the shipped route keeps the bare construction — no Release behaviour change")
        XCTAssertFalse(release.contains("autoDismisses"),
                       "and never names the flag, so Release keeps the 3.5 s timer")
    }

    // MARK: - A11 · the terminals play the acknowledgment cue (ruling A-4 / R-I)

    /// The founder's Ceremony Parity ruling lives in `SessionCompleteView.playArrivalCue()`'s
    /// `.acknowledgment` arm; the redesign terminals replaced that screen and dropped the cue.
    /// `RedesignTerminalFlow.playArrivalCue()` reproduces the same two calls, and every arm the
    /// flow RENDERS fires it on appear — pinned per arm, so a cue can be lost from one terminal
    /// without being lost from all four.
    ///
    /// *** NAMED MUTANT (c) — delete the `.onAppear` from the `.completed` arm: dies here. ***
    func test_everyRedesignTerminalPlaysTheAcknowledgmentCue() throws {
        let terminal = try code(Self.terminalFlow)
        let cue = try between(terminal, "static func playArrivalCue() {", "}")
        XCTAssertTrue(cue.contains("TitheHaptics.tap()"), "the haptic half of the shipped .acknowledgment cue")
        XCTAssertTrue(cue.contains("AudioService.shared.playConsequenceAcknowledged()"),
                      "the audio half (AudioService reads the member's own audio setting at the call)")
        XCTAssertFalse(cue.contains("TitheHaptics.success()"), "Do-NOT #7: a terminal is acknowledged, never celebrated")
        XCTAssertFalse(cue.contains("playSessionComplete()"), "the celebration tone is the arm Ceremony Parity retired")

        let arms: [(name: String, from: String, to: String)] = [
            (".completed", "case .completed:", "case .earlyExit:"),
            (".earlyExit (the carried terminal)", "case .earlyExit:", "case .fitnessConsequenceCompleted:"),
            (".fitnessConsequenceCompleted", "case .fitnessConsequenceCompleted:", "case .fitnessConsequenceExpired:"),
            (".fitnessConsequenceExpired", "case .fitnessConsequenceExpired:", "case .idle,"),
        ]
        for arm in arms where arm.from != "case .earlyExit:" {
            let body = try between(terminal, arm.from, arm.to)
            XCTAssertTrue(body.contains(".onAppear(perform: Self.playArrivalCue)"),
                          "RedesignTerminalFlow's \(arm.name) arm must play the arrival cue (ruling A-4)")
        }
        // 2026-09-30 (step 3, plan REVISION item 11): the Fitness `.earlyExit` arm draws one of
        // three terminals (E9, E8, E8b) from `wellbeingEarlyExit`; each plays the cue there.
        let fitnessExit = try between(terminal, "private var wellbeingEarlyExit: some View {", "private struct Figures")
        for arm in ["case .shieldRestoreFailed:", "case .carried:", "case .settled(let showsFigure):"] {
            let next = fitnessExit.range(of: arm).map { String(fitnessExit[$0.upperBound...]) } ?? ""
            let armBody = next.components(separatedBy: "case .").first ?? ""
            XCTAssertTrue(armBody.contains(".onAppear(perform: Self.playArrivalCue)"),
                          "the Fitness early exit's \(arm) terminal must play the arrival cue (ruling A-4)")
        }
        XCTAssertEqual(terminal.components(separatedBy: ".onAppear(perform: Self.playArrivalCue)").count - 1, 6,
                       "six cues: three phase arms, and the Fitness .earlyExit's three terminals — the "
                       + "non-wellbeing .earlyExit arm is "
                       + "unreachable under the flag by RedesignTerminalFlow.autoReturnsToIdle, so no "
                       + "cue is owed there; ReceiptView plays none of its own either (corrected 2026-09-15)")
    }

    /// Parity, stated as a pin rather than as a comment: if the shipped `.acknowledgment` arm ever
    /// changes shape, this fails and the redesign copy is re-derived rather than silently drifting.
    func test_theRedesignCueIsTheShippedAcknowledgmentCue() throws {
        let shipped = try code(Self.sessionCompleteView)
        let acknowledgment = try between(shipped, "case .acknowledgment:", "case .celebration:")
        XCTAssertTrue(acknowledgment.contains("TitheHaptics.tap()"))
        XCTAssertTrue(acknowledgment.contains("AudioService.shared.playConsequenceAcknowledged()"))
    }

    /// Fix round 1, ruling R-3-2. The redesign `conseqConfirm` node is the FIFTH consequence
    /// terminal the flag route renders — `RedesignExitChain.consequenceConfirm` builds it, and
    /// `TitheApp`'s cover mounts it whenever `consequenceNodeApplies` claims the pair. Round 0
    /// read R-I's "four arms" literally and left it silent while its own fallback played the cue,
    /// an asymmetry inside one cover. Pinned at the CALL SITE (R-3-F3): the `if let node` arm
    /// itself, not the presence of the symbol somewhere in the file.
    ///
    /// *** NAMED MUTANT (j) — delete the node arm's `.onAppear`: dies here. ***
    func test_theRedesignConsequenceNodePlaysTheArrivalCue() throws {
        let app = try code(Self.titheApp)
        let nodeArm = try between(app, "if let node = RedesignExitChain.consequenceConfirm(", "} else {")
        XCTAssertTrue(nodeArm.contains(".onAppear(perform: RedesignTerminalFlow.playArrivalCue)"),
                      "the redesign conseqConfirm node plays the arrival cue on appear (ruling R-3-2)")
        XCTAssertEqual(app.components(separatedBy: ".onAppear(perform: RedesignTerminalFlow.playArrivalCue)").count - 1, 1,
                       "once per appearance, at the one mount — not repeated onto the fallback arm, "
                       + "which supplies only the haptic half (the shipped view plays the audio half itself)")
        // CORRECTED in the whole-plan fix wave (ruling R-3-5 / W-5, 2026-09-16). This read
        // `between(app, "#else", "#endif")`, which slices the FIRST `#else` in `TitheApp.swift`
        // — `seededConsequenceConfirm`'s, hundreds of lines above this cover — so "the shipped
        // route is untouched" was vacuous: it asserted the absence of a symbol from an arm that
        // was never going to carry it. The code fact was verified by hand and is true; the
        // tripwire was not. The slice now starts at the NODE ARM's own anchor and takes the
        // cover site's own `#else`, so a `playArrivalCue` added to the shipped arm is caught.
        // Both anchors are CODE (`code(_:)` strips comments, so a comment anchor would not exist).
        //
        // *** NAMED MUTANT (w5-release-cue) — give the cover's `#else` arm a cue in a form the
        // count above does not see (`.onAppear { RedesignTerminalFlow.playArrivalCue() }`):
        // dies here, and survived the old slice. ***
        let coverSite = try between(app, "if let node = RedesignExitChain.consequenceConfirm(", ".sheet(isPresented: $showAuditCheckIn)")
        let releaseArm = try between(coverSite, "#else", "#endif")
        XCTAssertFalse(releaseArm.contains("playArrivalCue"), "the shipped route is untouched")
    }

    /// R-I's fifth site: the fallback cover's own mount. `ConsequenceConfirmationView.body`
    /// already plays `playConsequenceAcknowledged()` in its `.onAppear` — the SHIPPED half of the
    /// cue — so the flag arm adds the missing HAPTIC half and nothing else; playing the whole cue
    /// here would sound system 1033 twice on one appearance.
    ///
    /// *** NAMED MUTANT (d) — delete the flag arm's `.onAppear { TitheHaptics.tap() }`: dies. ***
    func test_theFallbackCoverMountAddsTheHapticHalfOfTheCue() throws {
        let confirm = try code(Self.consequenceCover)
        XCTAssertTrue(confirm.contains("AudioService.shared.playConsequenceAcknowledged()"),
                      "the cover itself already carries the audio half")
        XCTAssertFalse(confirm.contains("TitheHaptics."),
                       "and no haptic, which is why the flag arm supplies one (Release stays as shipped)")
        let app = try code(Self.titheApp)
        let flagArm = try between(app, "RedesignExitChain.consequenceConfirm(", "#else")
        XCTAssertTrue(flagArm.contains(".onAppear { TitheHaptics.tap() }"),
                      "the flag route's fallback cover is acknowledged on arrival (ruling A-4)")
        let releaseArm = try between(app, "#else", "#endif")
        XCTAssertFalse(releaseArm.contains("TitheHaptics"), "the Release arm gains nothing")
    }

    // MARK: - A12 · the debug thirds grid is opt-in (ruling A-6 / R-K)

    /// `showThirds()` was applied unconditionally on eight session views, so every DEBUG build —
    /// including every redesign build, since the flag and DEBUG share a configuration — drew two
    /// `Color.red.opacity(0.7)` rules across the shipped terms builder the flag route still uses
    /// (`RedesignSetupFlow.body`'s `.setup` arm). The overlay stays; it now waits to be asked for.
    ///
    /// *** NAMED MUTANT (e) — drop the argument check from the modifier: dies here. ***
    func test_theThirdsGridIsOptIn() throws {
        let system = try code(Self.designSystem)
        let body = try between(system, "func showThirds() -> some View {", "\n    }")
        XCTAssertTrue(body.contains("ProcessInfo.processInfo.arguments.contains(\"-titheShowThirds\")"),
                      "the grid draws only when the launch asks for it (ruling A-6)")
        XCTAssertTrue(body.contains("#if DEBUG"), "still DEBUG-fenced by construction")
        XCTAssertTrue(body.contains("#else"), "with the bare Release branch (global constraint: every fence carries one)")

        // The eight call sites stay (ruling R-K) — the fix is the modifier's, not a deletion
        // campaign across the session views.
        let callSites = ["Tithe/Screens/CommitUnlockView.swift", "Tithe/Screens/CommitReviewView.swift",
                         "Tithe/Screens/SessionSetupView.swift", "Tithe/Screens/SessionCompleteView.swift",
                         "Tithe/Screens/CommitPathsView.swift", "Tithe/Screens/ActiveSessionView.swift",
                         "Tithe/Views/EarlyExitDecisionView.swift", "Tithe/Views/ExitConfirmView.swift"]
        for path in callSites {
            XCTAssertTrue(try code(path).contains(".showThirds()"), "\(path) keeps its call site")
        }
    }

    // MARK: - A13 · "Unlock options" during .fitnessConsequenceActive (ruling R-J)

    /// `requestUnlockOptions()` guards on `phase.isRunningFocusSession`, which is false for
    /// `.fitnessConsequenceActive` (`SessionPhase.isRunningFocusSession`), so the control the
    /// earn-back lock draws does nothing at all. The phase is reachable under the flag: a REPEAT
    /// fitness break falls outside `RedesignExitChain.showsFitnessNode`, keeps
    /// `FitnessExitDecisionView`, whose earn-back choice sets the phase, and
    /// `RedesignShieldFlow.keepsShippedView` then draws `ActiveSessionView` — which is the active
    /// screen for that phase, and so the screen this ruling hides the secondary on.
    ///
    /// *** NAMED MUTANT (f) — make the flow pass `showsSecondary: true`: dies here. ***
    func test_theActiveScreenHidesUnlockOptionsDuringAFitnessConsequence() throws {
        XCTAssertTrue(RedesignShieldFlow.hidesUnlockOptions(phase: .fitnessConsequenceActive(scheduledEnd: Date())),
                      "the one phase where the control cannot act")
        for phase in [SessionPhase.idle, .setup, .active(scheduledEnd: Date()), .earlyExitUnlock, .earlyExitPending,
                      .earlyExitConfirm, .earlyExit, .fitnessExitDecision, .completed,
                      .fitnessConsequenceCompleted, .fitnessConsequenceExpired] {
            XCTAssertFalse(RedesignShieldFlow.hidesUnlockOptions(phase: phase), "\(phase) keeps the escape")
        }
        // DATED CORRECTION 2026-09-30 (step 3, Task 13): the earn-back lock is the redesign E7 now,
        // which draws no "Unlock options" at all; the shipped view is no longer drawn here.
        let flow = try code(Self.shieldFlowFile)
        XCTAssertTrue(flow.contains("RedesignExitChain.EarnBackMount(sessionService: sessionService, scheduledEnd: end)"),
                      "the earn-back phase draws E7")
        XCTAssertFalse(flow.contains("ActiveSessionView("), "the shipped active view is gone from the flag route")
    }

    /// The other end of the hop: the screen actually honours the Bool, and its default keeps the
    /// shipped route (`HomeView.activeCover`'s `#else` arm, the preview) exactly as it was.
    ///
    /// *** NAMED MUTANT (g) — drop the `if showsSecondary` gate: dies here. ***
    func test_theActiveScreenHonoursTheFlagAndDefaultsToShowing() throws {
        let view = try code(Self.activeSessionView)
        XCTAssertTrue(view.contains("var showsSecondary: Bool = true"),
                      "default true — the shipped route is byte-identical in behaviour")
        let controls = try between(view, "private var controls: some View {", "private var hideButton: some View {")
        XCTAssertTrue(controls.contains("if showsSecondary {"), "the secondary is gated at its own call site")
        XCTAssertTrue(controls.contains("CopyBank.Shield.unlockOptions"), "and it is the secondary that is gated")
        XCTAssertTrue(controls.contains("CopyBank.Shield.stayFocused"), "the primary is never gated")
        let home = try code("Tithe/Screens/Home/HomeView.swift")
        XCTAssertTrue(home.contains("ActiveSessionView()"), "the Release cover keeps the bare construction")
    }
}
