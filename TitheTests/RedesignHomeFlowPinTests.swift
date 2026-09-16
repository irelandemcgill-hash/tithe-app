import XCTest
@testable import Tithe

/// Part 2 plan 4, Task 2 (rulings H1, H2, H6). Source-scan pins, house convention (no
/// ViewInspector): the flow's switch names every redesign state and has no default; the shipped
/// `HomeView` carries exactly the flag sites the plan allows, each with a Release branch; the
/// flow reads no service.
final class RedesignHomeFlowPinTests: XCTestCase {

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        throw NSError(domain: "RedesignHomeFlowPinTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "repo root not found"])
    }

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> Substring in
                if let range = line.range(of: "//") { return line[line.startIndex..<range.lowerBound] }
                return line
            }
            .joined(separator: "\n")
    }

    /// *** NAMED MUTANT — a `default:` arm, or a dropped case, dies here. ***
    func test_flowSwitchNamesEveryStateAndHasNoDefault() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift"))
        for name in ["shieldFailure", "actionOutstanding", "sessionActive", "startingSoon", "justReclaimed",
                     "transferPending", "transferSettled", "upcomingRelevant", "idle", "empty", "unreadable"] {
            XCTAssertTrue(code.contains(".\(name)"), "the flow must name .\(name)")
        }
        XCTAssertFalse(code.contains("default:"), "the switch over RedesignHomeState must stay exhaustive with no default")
    }

    /// D-1 (copy test, Task 3; FD-85, 2026-09-16). The half a screen-side pin cannot see: the
    /// flow constructed `HomeReclaimedScreen` with NO `subLine` argument at all, so the
    /// parameter's own fixture default ("Finished at 21:22.") was what every member read after
    /// finishing a session. Both halves are pinned — the call site passes a value, and the value
    /// is composed from the record's real end stamp rather than from a literal.
    ///
    /// *** NAMED MUTANT `t3-reclaimed-callsite` — drop `subLine:` from the HomeReclaimedScreen
    /// construction: dies here, naming the screen. ***
    func test_theReclaimedSubLineCarriesTheRecordsRealEndTime() throws {
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift"))
        guard let call = flow.range(of: "HomeReclaimedScreen(") else {
            return XCTFail("the flow no longer constructs HomeReclaimedScreen")
        }
        let arguments = String(flow[call.upperBound...].prefix(700))
        XCTAssertTrue(arguments.contains("subLine: variants.reclaimedSubLine ?? \"\""),
                      "the flow must hand HomeReclaimedScreen a sub line — a dropped argument is "
                      + "not a compile error here, it silently restores the screen's own default")
        XCTAssertTrue(flow.contains("var reclaimedSubLine: String?"),
                      "the variant must stay OPTIONAL: nil is how 'there is no stamp' travels, "
                      + "and an empty sub line draws no line")
        XCTAssertTrue(flow.contains("lhs.reclaimedSubLine == rhs.reclaimedSubLine"),
                      "RedesignHomeVariants hand-writes ==; a field left out of it makes the "
                      + "screen stop updating when only the finish time changed")

        // The other half: the shipped orchestrator composes it from the recorded sessions it
        // already reads, not from a literal.
        let homeView = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Home/HomeView.swift"))
        XCTAssertTrue(homeView.contains("variants.reclaimedSubLine = RedesignHomeMapping.reclaimedSubLine("),
                      "HomeView must compose the reclaimed sub line through the mapping")
        XCTAssertTrue(homeView.contains("redesignSessionStamps.map(\\.endedAt).max()"),
                      "the stamp must come from the recorded sessions HomeView already reads for "
                      + "ruling H8's outstanding figure — not from the clock, and not from a "
                      + "fixture")
        XCTAssertFalse(homeView.contains("Finished at"),
                       "the orchestrator must never carry the sentence; it carries the stamp")
    }

    func test_flowReadsNoServiceAndNoShippedHomeType() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignHomeFlow.swift"))
        for token in ["@EnvironmentObject", "SessionService", "SettlementService", "ConsequenceStore", "HomeStateResolver", "HomeView", "ScreenFixtures.", "OnboardingSeed."] {
            XCTAssertFalse(code.contains(token), "RedesignHomeFlow must receive data and closures only; found \(token)")
        }
    }

    /// Ruling H1: the shipped orchestrator carries the flag sites the plan allows, each with a
    /// Release branch, so Release stays byte-identical in behaviour.
    func test_homeViewFlagSitesEachCarryAReleaseBranch() throws {
        let source = try Self.sourceFile("Tithe/Screens/Home/HomeView.swift")
        let sites = source.components(separatedBy: "#if REDESIGN_ENABLED").count - 1
        // Plan 4: the surface, the refresh read, the habits seam (3). Plan 5 (rulings L1, L9): the
        // setup cover, its DEBUG-seeded builder, the active cover, the terminal cover, the terminal
        // binding, the phase handler's auto-return (6). Fix plan 17/19: the consequence-service
        // environment object and its observer (2). Plan 6 (obligation Task 2): the ledger
        // destinations (one site for both), the fulfill destination, the debt-settle destination,
        // completeTransfer's push, the lapsed-variant flag, and the carried-window-label site (6).
        // Plan 7 (Other tabs, Task 2; rulings T5 / R-a): the cross-tab start intent consumer on
        // appear — the Clarity tab's "Start reclaiming" writes the key and moves to Home, and
        // this is where Home spends it (1).
        // Fix plan A, Task 2 (gap-audit row A6; ruling R-E): the Day-7 alert card's `Button`,
        // whose only destination is itself flag-gated, so on Release the card draws through the
        // `#else` as a plain `HomeStandingCard` instead of a tap that goes nowhere (1).
        // Fix plan A, Task 2, FIX ROUND 1 (ruling R-V): `refresh()`'s retirement of the
        // one-render obligation notice. Ruling A-2's `notice -> noNotice` contract was asserted
        // in two doc comments and written nowhere; it is written now, and flag-gated because
        // Release behaviour is not this plan's to change — the shipped route's identical claim
        // at `:975-985` is a shipped defect carried to the founder, not fixed here (1).
        // Fix plan A, the whole-plan FIX WAVE (ruling W-2, 2026-09-16): the refused-start
        // observer's `.onChange(of: sessionService.lastStartRefusal)`. Task 2 put it outside
        // every `#if`, reading Slice 5's contract as covering both routes; the final review
        // found the cost on Release, where nothing retires `obligationNotice` at all, so a
        // refused member would carry that sentence until the process died — including after the
        // record it names was settled elsewhere, where the line is false. Release goes back to
        // the silence it shipped with (the founder's call to change), the flag route keeps the
        // notice under `refresh()`'s render latch, and the `#if` wraps the MODIFIER so Release
        // compiles no observer at all (1).
        // ARITHMETIC: 3 + 6 + 2 + 6 + 1 + 1 + 1 + 1 = 21, each with a bare #else (RedesignFlagPinTests).
        //
        // *** NAMED MUTANT (w2-observer) — take the refusal observer back out of its `#if`: dies here. ***
        XCTAssertEqual(sites, 21, "HomeView carries exactly twenty-one flag sites: plan 4's three, plan 5's six, fix plan 17/19's two, plan 6's six, plan 7's one, fix plan A Task 2's one, its fix round 1's one, its fix wave's one")
        let elses = source.components(separatedBy: "#else").count - 1
        XCTAssertGreaterThanOrEqual(elses, 1, "the surface site keeps the shipped ZStack under #else")
        XCTAssertTrue(source.contains("RedesignHomeFlow("), "the surface site renders RedesignHomeFlow")
    }
}
