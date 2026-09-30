import XCTest
import SwiftUI
@testable import Tithe

// MARK: - SessionLoopPinTests
//
// Redesign Phase 6 (`_claude_code/screens/06-session-loop.md`). One pin per
// line of that section's own "Section acceptance" list, plus the router-only
// boundary pins every prior phase carries. Source scans use the
// comment-stripping technique `HomeScreensPinTests`/`ConvergencePinTests`
// established (ViewInspector is not a dependency of this project), so a pin
// can never pass on the strength of a doc comment quoting the thing it bans.

final class SessionLoopPinTests: XCTestCase {

    // MARK: - Source-scan helpers (same shape as HomeScreensPinTests)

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
        while !FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
            let parent = directory.deletingLastPathComponent()
            guard parent.path != directory.path else { throw SourceScanError.rootNotFound(filePath) }
            directory = parent
        }
        return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
    }

    private static func codeOnly(_ source: String) -> String {
        var result = ""
        var inBlockComment = false
        for line in source.split(separator: "\n", omittingEmptySubsequences: false) {
            if inBlockComment {
                if let range = line.range(of: "*/") {
                    result += line[range.upperBound...] + "\n"
                    inBlockComment = false
                }
                continue
            }
            var working = String(line)
            if let blockStart = working.range(of: "/*") {
                if let blockEnd = working.range(of: "*/", range: blockStart.upperBound..<working.endIndex) {
                    working.removeSubrange(blockStart.lowerBound..<blockEnd.upperBound)
                } else {
                    working = String(working[working.startIndex..<blockStart.lowerBound])
                    inBlockComment = true
                }
            }
            if let commentRange = working.range(of: "//") {
                working = String(working[working.startIndex..<commentRange.lowerBound])
            }
            result += working + "\n"
        }
        return result
    }

    /// Every double-quoted literal in comment-stripped source — the closest
    /// thing to "what a member can read" a source scan can produce.
    private static func stringLiterals(in code: String) -> [String] {
        var out: [String] = []
        var current: String?
        var escaped = false
        for character in code {
            if var literal = current {
                if escaped {
                    literal.append(character)
                    current = literal
                    escaped = false
                    continue
                }
                if character == "\\" { escaped = true; current = literal; continue }
                if character == "\"" { out.append(literal); current = nil; continue }
                if character == "\n" { current = nil; continue }
                literal.append(character)
                current = literal
            } else if character == "\"" {
                current = ""
            }
        }
        return out
    }

    /// The eight files this phase added or wired, plus the two primitives it
    /// extended. Named once so every scan below covers the same surface and a
    /// new screen cannot quietly escape the copy and boundary pins.
    private static let phase6ScreenFiles = [
        "Tithe/Screens/Redesign/SessionExitScreens.swift",
        "Tithe/Screens/Redesign/ConsequenceScreens.swift",
        "Tithe/Screens/Redesign/CommitFlowSessionScreens.swift",
        "Tithe/Screens/Redesign/ShieldPhaseScreens.swift",
        "Tithe/Screens/Redesign/SessionSetupScreen.swift",
    ]

    private static let phase6ComponentFiles = [
        "Tithe/Components/Redesign/SessionLoopControls.swift",
        "Tithe/Components/Redesign/SessionLoopContentBlocks.swift",
    ]

    // MARK: - Acceptance 1 — "Commit requires the slide gesture; a tap does nothing."

    /// Structural, not a guard clause: `TitheSlideToCommit` has no tap path at
    /// all. Named mutant: add an `.onTapGesture { onCompleted() }`, or drop the
    /// `fraction > commitThreshold` test in `onEnded`.
    func testCommitRequiresTheSlideGestureAndATapDoesNothing() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Components/Redesign/SessionLoopControls.swift"))
        // Isolate the control so a tap gesture elsewhere in the file cannot
        // mask the check.
        guard let start = code.range(of: "struct TitheSlideToCommit"),
              let end = code.range(of: "struct TitheKnobConfirm") else {
            return XCTFail("could not isolate TitheSlideToCommit in the source")
        }
        let slide = String(code[start.lowerBound..<end.lowerBound])

        XCTAssertFalse(slide.contains("onTapGesture"), "a tap must not commit")
        XCTAssertFalse(slide.contains("Button("), "a tap must not commit")
        XCTAssertTrue(slide.contains("DragGesture"), "the slide is the only path")
        XCTAssertTrue(
            slide.contains("let completed = fraction > Metrics.commitThreshold"),
            "completion must be gated on the drag's own end position"
        )
        XCTAssertTrue(slide.contains("if completed { onCompleted() }"))
        XCTAssertEqual(TitheSlideToCommit.Metrics.commitThreshold, 0.72)
        XCTAssertEqual(TitheSlideToCommit.Copy.idle, "Slide to commit")
        XCTAssertEqual(TitheSlideToCommit.Copy.armed, "Release to commit")
    }

    // MARK: - Acceptance 2 — the money gate's ordering

    /// "`commitUnlock` shows no amount; `exitConfirm` is the first screen that
    /// does." Checked across the whole exit chain, on string literals AND on
    /// the fixture identifiers a screen could pull an amount through. Named
    /// mutant: add the amount to `CommitUnlockScreen` or `ExitPendingScreen`.
    func testTheAmountFirstAppearsOnExitConfirmAndNowhereEarlierInTheChain() throws {
        let unlock = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        guard let unlockStart = unlock.range(of: "struct CommitUnlockScreen") else {
            return XCTFail("could not isolate CommitUnlockScreen")
        }
        let unlockBody = String(unlock[unlockStart.lowerBound...])

        for banned in ["futureAmountLabel", "amountLabel", "$25", "stakeLabel"] {
            XCTAssertFalse(
                unlockBody.contains(banned),
                "commitUnlock must show no amount — found \(banned). The cost appears on the NEXT screen, after the decision."
            )
        }

        let exits = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/SessionExitScreens.swift"))
        guard let pendingStart = exits.range(of: "struct ExitPendingScreen"),
              let confirmStart = exits.range(of: "struct ExitConfirmScreen"),
              let completeStart = exits.range(of: "struct SessionCompleteScreen") else {
            return XCTFail("could not isolate the exit-chain screens")
        }
        let pendingBody = String(exits[pendingStart.lowerBound..<confirmStart.lowerBound])
        let confirmBody = String(exits[confirmStart.lowerBound..<completeStart.lowerBound])

        for banned in ["futureAmountLabel", "amountLabel", "$25"] {
            XCTAssertFalse(pendingBody.contains(banned), "exitPending must show no amount — found \(banned)")
        }
        XCTAssertTrue(
            confirmBody.contains("amountLabel"),
            "exitConfirm IS the money gate — it must show the amount"
        )
        // Step 3, Task 9 (P-122, "Your Tithe" with the capital, addendum 45): "due" reads as a bill.
        XCTAssertEqual(ExitConfirmScreen.Copy.figureLabel, "Your Tithe")
    }

    /// Step 3, Task 9 (Q10). E1 draws no headline: the figure, the two tiles, the line.
    ///
    /// *** NAMED MUTANT `s3t9-headline`: put `Text(Copy.headline)` back on `CommitUnlockScreen`; dies. ***
    func testCommitUnlockDrawsNoHeadline() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        guard let start = code.range(of: "struct CommitUnlockScreen") else { return XCTFail("could not isolate CommitUnlockScreen") }
        let body = String(code[start.lowerBound...])
        XCTAssertFalse(body.contains("Copy.headline"), "E1 has no headline")
        XCTAssertFalse(body.contains("This is what keeping"), "the retired headline is gone")
        XCTAssertTrue(body.contains("Copy.consistencyLine(hours: yearHoursLabel)"), "the line quotes the year tile in hours")
    }

    /// Step 3, Task 9 fix (controller ruling: E1 to E3 are "to the board", layout included). Each
    /// gate is the board's left-aligned frame with no mark, the glass primary over the quiet-tone
    /// secondary (E2's secondary is the hold on the quiet-tone track), and nothing below 55%.
    ///
    /// *** NAMED MUTANT `s3t9f-quiet-link`: E3's "Go back" back to `TitheQuietLink`; dies. ***
    /// *** NAMED MUTANT `s3t9f-centred`: `.multilineTextAlignment(.center)` on E2's headline; dies. ***
    func testTheExitGatesAreLaidOutAsTheBoardDrawsThem() throws {
        XCTAssertEqual(TitheExitGateMetrics.unlockTop, 110)
        XCTAssertEqual(TitheExitGateMetrics.unlockGap, 22)
        XCTAssertEqual(TitheExitGateMetrics.gateTop, 130)
        XCTAssertEqual(TitheExitGateMetrics.gateGap, 24)
        XCTAssertEqual(TitheExitGateMetrics.gutter, 28)
        XCTAssertEqual(TitheExitGateMetrics.bottom, 28)
        XCTAssertEqual(CommitUnlockScreen.Metrics.backLeading, 22)
        XCTAssertEqual(CommitUnlockScreen.Metrics.backTop, 52)
        XCTAssertEqual(TitheStatTile.Metrics.radius, 18)

        let unlock = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        let exits = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/SessionExitScreens.swift"))
        guard let u = unlock.range(of: "struct CommitUnlockScreen"),
              let p = exits.range(of: "struct ExitPendingScreen"),
              let c = exits.range(of: "struct ExitConfirmScreen"),
              let done = exits.range(of: "struct SessionCompleteScreen") else { return XCTFail("could not isolate the gates") }
        let bodies = [
            ("E1", String(unlock[u.lowerBound...])),
            ("E2", String(exits[p.lowerBound..<c.lowerBound])),
            ("E3", String(exits[c.lowerBound..<done.lowerBound])),
        ]
        for (id, body) in bodies {
            XCTAssertTrue(body.contains("TitheExitGateFrame("), "\(id) is the board's frame")
            XCTAssertTrue(body.contains("style: .glass"), "\(id)'s primary is glass")
            XCTAssertFalse(body.contains(".multilineTextAlignment(.center)"), "\(id) is left-aligned")
            XCTAssertFalse(body.contains("TitheSessionChrome"), "\(id) draws no mark")
            XCTAssertFalse(body.contains("TitheQuietLink"), "\(id)'s secondary is a pill")
            XCTAssertFalse(body.contains("TitheMicroLabel"), "\(id)'s labels are sentence case")
        }
        XCTAssertTrue(bodies[0].1.contains("TithePillButton(Copy.secondaryCTA, style: .quietTone, haptic: .none, action: endNowAction)"))
        XCTAssertTrue(bodies[1].1.contains("baseFill: TitheDark.quietTone"), "E2's hold runs on the quiet-tone track")
        XCTAssertTrue(bodies[2].1.contains("TithePillButton(Copy.secondaryCTA, style: .quietTone, action: goBackAction)"))
        // Nothing below 55%: E1's label was 0.52 (fix); every ink in the three gates is a rung at or above 0.55.
        for (id, body) in bodies {
            XCTAssertNil(body.range(of: #"opacity\(0\.[0-4]"#, options: .regularExpression), "\(id) draws ink below 55%")
            XCTAssertNil(body.range(of: #"opacity\(0\.5[0-4]"#, options: .regularExpression), "\(id) draws ink below 55%")
        }
    }

    /// Step 3, Task 14. E8, E8b and E8c are covers: no back chevron, the quiet-tone "Done". E8c
    /// draws no days-remaining line. E9 is an in-app sheet, not the system alert.
    ///
    /// *** NAMED MUTANT `s3t14-chevron`: `TitheSessionChrome(backAction:)` back on E8b; dies. ***
    /// *** NAMED MUTANT `s3t14-alert`: TitheApp back on `.alert(CopyBank.ShieldRestore.failedTitle`; dies. ***
    func testTheCarriedFamilyIsCoversAndE9IsASheet() throws {
        let source = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        guard let carried = source.range(of: "struct ConsequenceCarriedScreen"),
              let confirm = source.range(of: "// MARK: - E9's presentation") ?? source.range(of: "extension View") else {
            return XCTFail("the carried family was not found")
        }
        let family = String(source[carried.lowerBound..<confirm.lowerBound])
        XCTAssertFalse(family.contains("TitheSessionChrome"), "E8, E8b, E8c draw no chrome")
        XCTAssertFalse(family.contains("backAction"), "E8, E8b, E8c have no back")
        XCTAssertEqual(family.components(separatedBy: "TithePillButton(Copy.cta, style: .quietTone, action: doneAction)").count - 1, 3)
        guard let passedStart = family.range(of: "private var passed: some View {") else { return XCTFail("E8c body") }
        let passed = String(family[passedStart.lowerBound..<(family.range(of: "enum Copy", range: passedStart.upperBound..<family.endIndex)?.lowerBound ?? family.endIndex)])
        XCTAssertFalse(passed.contains("windowLabel"), "E8c draws no days line")
        XCTAssertFalse(passed.contains("windowLine"), "E8c draws no days line")

        let app = Self.codeOnly(try Self.sourceFile("Tithe/TitheApp.swift"))
        XCTAssertFalse(app.contains("CopyBank.ShieldRestore"), "the system alert is gone")
        XCTAssertTrue(app.contains(".titheShieldRestoreFailedSheet(isPresented: $showShieldRestoreFailedNotice)"))
        XCTAssertTrue(source.contains(".presentationDetents([.large])"))
        XCTAssertTrue(source.contains(".presentationBackground(TitheDark.tile)"))
        XCTAssertEqual(ShieldRestoreFailedSheet.Metrics.radius, 28)
    }

    // MARK: - Acceptance 3 — the 900ms hold

    /// "Hold-to-step-away runs 900ms and cancels cleanly on early release."
    /// The duration is pinned on the primitive; the cancel behaviour is pinned
    /// on its pure state machine, which is why that machine was extracted.
    /// Named mutant: 0.9 -> 0.5, or make `complete()` fire more than once.
    func testHoldToStepAwayRunsNineHundredMillisecondsAndCancelsOnEarlyRelease() throws {
        XCTAssertEqual(TitheHoldButton.Metrics.holdDuration, 0.9)
        XCTAssertEqual(TitheHoldButton.Metrics.releaseDrainDuration, 0.2)

        var state = TitheHoldButton.HoldState()
        state.begin()
        XCTAssertTrue(state.isHolding)
        // Early release: no completion, and a later spurious fire is refused.
        state.release()
        XCTAssertFalse(state.isHolding)
        XCTAssertFalse(state.complete(), "a released hold must not complete")

        // A full hold completes exactly once.
        state.begin()
        XCTAssertTrue(state.complete())
        XCTAssertFalse(state.complete(), "completion fires once per hold")

        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/SessionExitScreens.swift"))
        XCTAssertTrue(
            code.contains("TitheHoldButton("),
            "exitPending's step-away must be the hold primitive, not a plain button"
        )
    }

    // MARK: - Acceptance 4 — the dial

    /// "the dial is 296pt with 60 ticks." Every tick property is checked, not
    /// just the count: 6 degrees apart, every fifth 13pt and the rest 8pt,
    /// elapsed 0.66 and remaining 0.16 either side of the 0.42 progress.
    /// Named mutant: 60 -> 12, or collapse the tall/short heights.
    func testShieldDialIsTwoNinetySixWithSixtyTicks() {
        XCTAssertEqual(TitheLayout.shieldDialSize, 296)
        XCTAssertEqual(TitheLayout.shieldDialTickCount, 60)
        typealias Dial = TitheShieldDial<EmptyView>.Metrics
        XCTAssertEqual(Dial.size, 296)
        XCTAssertEqual(Dial.radius, 148)
        XCTAssertEqual(Dial.tickCount, 60)
        XCTAssertEqual(Dial.tickWidth, 1.6)
        XCTAssertEqual(Dial.tickAngle(at: 1) - Dial.tickAngle(at: 0), 6, accuracy: 0.0001)
        XCTAssertEqual(Dial.tickAngle(at: 59), 354, accuracy: 0.0001)
        XCTAssertEqual(Dial.tickHeight(at: 0), 13)
        XCTAssertEqual(Dial.tickHeight(at: 5), 13)
        XCTAssertEqual(Dial.tickHeight(at: 1), 8)
        XCTAssertNotEqual(Dial.tickHeight(at: 0), Dial.tickHeight(at: 1))
        XCTAssertEqual(Dial.defaultProgress, 0.42)
        // 0.42 x 60 = 25.2, so tick 25 is elapsed and tick 26 is not.
        XCTAssertEqual(Dial.tickOpacity(at: 25, progress: 0.42), 0.66)
        XCTAssertEqual(Dial.tickOpacity(at: 26, progress: 0.42), 0.16)
    }

    /// The OTHER half of that acceptance line is a REPORTED DIVERGENCE, pinned
    /// so the report and the code cannot drift apart. The line says "the shield
    /// CTA is 272pt wide — the one exception". `TitheLayout.shieldCTAWidth`
    /// (272) is `Tithe Shield.dc.html:73`'s own shield phase. The NODE `shield`
    /// renders the COMMIT FLOW panel, whose CTA is `width:100%` inside a 32pt
    /// gutter (`Tithe Commit Flow.dc.html:228`) = 338pt, and
    /// `reference/shield.png` shows a pill of ~337pt. So `ShieldScreen` must
    /// NOT pass a width, and the 272 token must survive untouched for the
    /// standalone component.
    func testShieldScreenUsesTheFullWidthCommitFlowPillNotTheTwoSeventyTwoException() throws {
        XCTAssertEqual(TitheLayout.shieldCTAWidth, 272, "the token stays; it is simply not this node's value")
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        guard let start = code.range(of: "struct ShieldScreen"),
              let end = code.range(of: "struct CommitUnlockScreen") else {
            return XCTFail("could not isolate ShieldScreen")
        }
        let shield = String(code[start.lowerBound..<end.lowerBound])
        XCTAssertTrue(shield.contains("TithePillButton(Copy.primaryCTA"))
        XCTAssertFalse(
            shield.contains("shieldCTAWidth"),
            "the Commit Flow panel's CTA is full width; using the 272 exception here would contradict the reference"
        )
        XCTAssertEqual(ShieldScreen.Metrics.gutter, 32)
    }

    // MARK: - Acceptance 5 — the elapsed-count headline (REPORTED, not shipped)

    /// "Elapsed-count headlines are tracked caps and pluralise correctly at one
    /// minute." That headline belongs to `06-session-loop.md`'s own
    /// `sessionActive` description — a `clock`-block screen with a
    /// "38 MINUTES IN." headline. The prototype does not ship it:
    /// `Tithe Prototype.dc.html:517` routes `sessionActive` to
    /// `Tithe Commit Flow` with `commitScreen: 'shield'`, so the node renders
    /// the shield panel and the `clock`-block definition at `:1320-1341` is
    /// dead code. `reference/sessionActive.png` and `reference/shield.png` are
    /// the same picture.
    ///
    /// This pin records that routing fact so the divergence in the report is
    /// checkable, and so a later batch cannot silently "restore" the elapsed
    /// headline without the founder reconciling the prototype first.
    func testSessionActiveAndShieldAreTheSameSurface() {
        XCTAssertEqual(
            DebugScreenRouter.resolve("sessionActive"),
            DebugScreenRouter.Resolution.sessionActive
        )
        XCTAssertEqual(
            DebugScreenRouter.resolve("shield"),
            DebugScreenRouter.Resolution.shield
        )
        let code = try? Self.codeOnly(Self.sourceFile("Tithe/Debug/DebugScreenRouter.swift"))
        XCTAssertEqual(
            code?.contains("case .sessionActive, .shield:"), true,
            "both node ids must render one ShieldScreen — the markup's own mapping"
        )
        XCTAssertNil(
            code?.range(of: "MINUTES IN"),
            "the elapsed-count headline is not in any Phase 6 reference; building it would diverge from ground truth"
        )
    }

    // MARK: - Acceptance 6 — sessionComplete leads with the duration

    /// Named mutant: swap `headline`/`sub` so the screen opens with "Nothing
    /// is due."
    func testSessionCompleteLeadsWithTheReclaimedDuration() {
        let headline = SessionCompleteScreen.Copy.headline(duration: "3h")
        XCTAssertEqual(headline, "3h reclaimed.")
        XCTAssertTrue(headline.hasPrefix("3h"), "the duration is the hero, not the reassurance")
        XCTAssertEqual(SessionCompleteScreen.Copy.sub, "Finished on its own. Nothing is due.")
        XCTAssertFalse(
            headline.contains("Nothing is due"),
            "the headline must not lead with the reassurance"
        )
    }

    // MARK: - Acceptance 7 — exactly two Fitness cards, in native units

    /// REWRITTEN 2026-09-30 (step 3, M1 / Task 12): the board's E6. Two cards, "Move now" and
    /// "Carry it forward", "Keep reclaiming" a quiet pill beneath; no dollar and no "Give instead"
    /// (that belongs to the ten-day settle). Named mutant: add a third card, or a dollar figure.
    func testFitnessExitOffersExactlyTwoCardsInNativeUnits() throws {
        XCTAssertEqual(FitnessExitScreen.Card.allCases.map(FitnessExitScreen.Copy.title(for:)), ["Move now", "Carry it forward"])
        XCTAssertEqual(FitnessExitScreen.Choice.allCases, [.moveNow, .carryForward, .keepReclaiming])
        let labels = try XCTUnwrap(RedesignSessionLoopMapping.fitnessExitLabels(target: 8_000, current: 3_200, goalType: .steps))
        for line in [labels.delivered, labels.moveNow, labels.carry] {
            XCTAssertFalse(line.contains("$"), "a Fitness obligation is never shown in dollars")
        }
        XCTAssertTrue(labels.moveNow.contains("steps"), "native units")
        XCTAssertFalse(FitnessExitScreen.Card.allCases.map(FitnessExitScreen.Copy.title(for:)).contains("Give instead"))
        // B2 review minor (2026-09-30): the discharged variant draws no empty delivered row.
        // *** NAMED MUTANT `e6-empty-row`: drop the guard; dies. ***
        let exits = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/SessionExitScreens.swift"))
        XCTAssertTrue(exits.contains("if !deliveredLine.isEmpty {\n                Text(deliveredLine)"))
        let consequences = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        XCTAssertTrue(consequences.contains("if !passedLine.isEmpty {"), "E8c draws no empty line either")
    }

    // MARK: - Acceptance 8 — no red in the session loop

    /// Step 3, Task 9 (Q11; her 29 September rule: red marks the shield and its schedule only).
    /// E2's hold fill is the board's outline treatment, cream at 15%, so no Phase 6 file carries
    /// red at all.
    ///
    /// *** NAMED MUTANT `s3t9-rouge`: the hold fill back to `TitheColors.rouge`; dies. ***
    func testNoRedAnywhereAndTheHoldFillIsCreamAtFifteenPercent() throws {
        for path in Self.phase6ScreenFiles + Self.phase6ComponentFiles {
            let code = Self.codeOnly(try Self.sourceFile(path))
            XCTAssertEqual(code.components(separatedBy: "rouge").count - 1, 0, "\(path) must carry no red")
        }
        let exits = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/SessionExitScreens.swift"))
        XCTAssertTrue(exits.contains("fillColor: TitheColors.statementInk"), "E2's hold fill is the board's cream")
        XCTAssertEqual(ExitPendingScreen.Metrics.holdFillOpacity, TitheOpacity.light)
        XCTAssertEqual(ExitPendingScreen.Metrics.holdFillOpacity, 0.15)
    }

    // MARK: - Acceptance 9 — the countdown is an ENGINE property (deferred)

    /// "Countdown derives from persisted `startedAt`; a stale session resolves
    /// before first paint." That is a property of the shipped session engine,
    /// not of a router-only visual screen — every clock in this phase is a
    /// fixture string. This pin holds the boundary that makes the deferral
    /// honest: no Phase 6 file may reach for the engine, the resolver, the
    /// exit-chain services, or a persisted `startedAt`.
    func testPhase6NeverTouchesTheShippedSessionEngineOrTheMoneyPath() throws {
        let banned = [
            "SessionService", "SessionPhase", "HomeStateResolver", "startedAt",
            "Dwolla", "Plaid", "StoreKit", "SettlementService", "ConsequenceService",
            "CopyBank",
        ]
        for path in Self.phase6ScreenFiles + Self.phase6ComponentFiles {
            let code = Self.codeOnly(try Self.sourceFile(path))
            for symbol in banned {
                XCTAssertFalse(
                    code.contains(symbol),
                    "\(path) must not reference \(symbol) — this phase is router-only visual"
                )
            }
        }
    }

    // MARK: - Router coverage

    /// All seventeen node ids resolve to a real screen, none to the honest
    /// placeholder. Named mutant: delete one `case` from `resolve`.
    func testEverySessionLoopNodeResolvesToARealScreen() {
        let nodes = [
            "sessionSetup", "commitPaths", "commitReview", "sessionSetupDark",
            "sessionActive", "shield", "shieldConfirm", "shieldEnded", "commitUnlock",
            "exitPending", "exitConfirm", "sessionComplete", "fitnessExit",
            "conseqActive", "conseqCompleted", "conseqExpired", "conseqConfirm",
        ]
        XCTAssertEqual(nodes.count, 17)
        for node in nodes {
            let resolution = DebugScreenRouter.resolve(node)
            XCTAssertNotEqual(
                resolution,
                DebugScreenRouter.Resolution.notYetRebuilt(nodeId: node),
                "\(node) must resolve to a built screen"
            )
        }
    }

    /// `06-SCREEN-INDEX.md`'s "Cross-section variants": `sessionSetupDark` is a
    /// STATE of `sessionSetup`, not a fork. Named mutant: give the dark node
    /// its own view type.
    func testSessionSetupDarkIsAStateOfSessionSetupNotAFork() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Debug/DebugScreenRouter.swift"))
        // The trailing comma is load-bearing: `amountLabel` became a REQUIRED
        // parameter when the Release-compile boundary work (integration plan
        // Part 1, Task 1) removed its `ScreenFixtures` default, so the router
        // now passes it at both sites. The claim this pin holds is unchanged —
        // both nodes construct the SAME view type and differ only in `variant:`.
        XCTAssertTrue(code.contains("SessionSetupScreen(variant: .hostedInCommitFlow,"))
        XCTAssertTrue(code.contains("SessionSetupScreen(variant: .standalone,"))
        XCTAssertEqual(code.components(separatedBy: "SessionSetupScreen(").count - 1, 2,
                       "exactly two SessionSetupScreen constructions, one per node")
        XCTAssertEqual(SessionSetupScreen.Variant.allCases.count, 2)
        // Both states carry the same CTA label — the source's own default and
        // the Commit Flow host's explicit prop are the same string.
        XCTAssertEqual(
            SessionSetupScreen.Variant.hostedInCommitFlow.ctaLabel,
            SessionSetupScreen.Variant.standalone.ctaLabel
        )
        XCTAssertEqual(SessionSetupScreen.Variant.standalone.ctaLabel, "Start reclaiming")

        let screens = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/SessionSetupScreen.swift"))
        XCTAssertEqual(
            screens.components(separatedBy: "struct SessionSetupScreen").count - 1, 1,
            "one view, two states"
        )
    }

    // MARK: - Copy and voice

    /// Byte-identical member-facing copy, no banned word, no "window", no em
    /// dash, no exclamation, no emoji. Scans string literals in
    /// comment-stripped source so a doc comment quoting a banned word cannot
    /// trip or mask it.
    func testPhase6CopyCarriesNoBannedWordAndNoRetiredVocabulary() throws {
        // "owed" is banned; "due" is the prototype's own word on exitConfirm
        // and stands. `fine` is checked word-boundary-wise so "defined" and
        // "confine" do not false-positive.
        let banned = ["failure", "punishment", "streak", "discipline", "guilt", "owed"]
        for path in Self.phase6ScreenFiles + Self.phase6ComponentFiles {
            let literals = Self.stringLiterals(in: Self.codeOnly(try Self.sourceFile(path)))
            for literal in literals {
                let lower = literal.lowercased()
                for word in banned {
                    XCTAssertFalse(lower.contains(word), "\(path): banned word '\(word)' in \"\(literal)\"")
                }
                XCTAssertFalse(
                    lower.split(whereSeparator: { !$0.isLetter }).contains("fine"),
                    "\(path): banned word 'fine' in \"\(literal)\""
                )
                XCTAssertFalse(
                    lower.split(whereSeparator: { !$0.isLetter }).contains("window"),
                    "\(path): 'window' is retired from member-facing copy — \"\(literal)\""
                )
                XCTAssertFalse(literal.contains("\u{2014}"), "\(path): no em dashes in UI copy — \"\(literal)\"")
                XCTAssertFalse(literal.contains("!"), "\(path): no exclamation points — \"\(literal)\"")
                XCTAssertFalse(
                    literal.unicodeScalars.contains { $0.properties.isEmoji && $0.value > 0x238C },
                    "\(path): no emoji — \"\(literal)\""
                )
            }
        }
    }

    /// The strings this section's own spec quotes, byte for byte. Named
    /// mutant: change any one character.
    func testMemberFacingStringsAreByteIdenticalToThePrototype() {
        XCTAssertEqual(ExitPendingScreen.Copy.headline, "What will you spend it on?")
        XCTAssertEqual(ExitPendingScreen.Copy.keepGoing, "Keep going")
        XCTAssertEqual(ExitPendingScreen.Copy.holdToStepAway, "Hold to step away")
        XCTAssertEqual(ExitPendingScreen.Copy.figureLabel, "still yours")

        XCTAssertEqual(ExitConfirmScreen.Copy.primaryCTA, "Move it and step away")
        XCTAssertEqual(ExitConfirmScreen.Copy.givePrimaryCTA, "Give and step away")   // P-126
        XCTAssertEqual(ExitConfirmScreen.Copy.primaryLabel(for: .move), "Move it and step away")
        XCTAssertEqual(ExitConfirmScreen.Copy.primaryLabel(for: .give), "Give and step away")
        XCTAssertEqual(ExitConfirmScreen.Copy.secondaryCTA, "Go back")

        // REWRITTEN 2026-09-30 (step 3, M1 / Task 12): the board's E6 strings.
        XCTAssertEqual(FitnessExitScreen.Copy.headline, "Ended early.")
        XCTAssertEqual(FitnessExitScreen.Copy.deliveredFormat, "%@ of %@ steps delivered.")            // P-132
        XCTAssertEqual(FitnessExitScreen.Copy.moveNow, "Move now")                                       // P-133
        XCTAssertEqual(FitnessExitScreen.Copy.moveNowLineFormat, "Apps stay shielded until %@ steps.")   // P-134
        XCTAssertEqual(FitnessExitScreen.Copy.carryForward, "Carry it forward")
        XCTAssertEqual(FitnessExitScreen.Copy.carryLineFormat, "%@ a day for the next %@ days.")         // P-135
        XCTAssertEqual(FitnessExitScreen.Copy.keepReclaiming, "Keep reclaiming")                         // P-77
        XCTAssertEqual(FitnessExitScreen.Copy.dischargedLine, "Settled. Nothing is carried.")
        XCTAssertEqual(FitnessExitScreen.Copy.continueCTA, "Continue")

        XCTAssertEqual(ConsequenceCarriedScreen.Copy.eyebrow, "Carried")
        XCTAssertEqual(ConsequenceCarriedScreen.Copy.headline(for: .open), "The movement is open.")
        // 2026-09-30 (step 3, Task 14): P-139 replaces "The two days passed."
        XCTAssertEqual(ConsequenceCarriedScreen.Copy.headline(for: .expired), "The time passed.")
        XCTAssertEqual(ConsequenceCarriedScreen.Copy.windowLine(for: .open), "2 days remaining")
        XCTAssertEqual(ConsequenceCarriedScreen.Copy.windowLine(for: .expired), "Closed")
        // 2026-09-30 (step 3, Task 14): P-159 is E8's footnote; E8c's line is P-155 (the shortfall
        // sentence retired).
        XCTAssertEqual(ConsequenceCarriedScreen.Copy.footnote,
                       "Tithe reads this from Apple Health. Nothing is settled until the target is reached.")
        XCTAssertEqual(ConsequenceCarriedScreen.Copy.passedFormat, "%@ of %@ steps delivered. It stays on the record.")
        XCTAssertEqual(ShieldRestoreFailedSheet.Copy.title, "The shield didn't come back.")
        XCTAssertEqual(ShieldRestoreFailedSheet.Copy.body,
                       "Your apps could not be shielded again, so the time ended. Nothing moved and nothing is carried. Start again whenever you like.")   // P-140
        XCTAssertEqual(ShieldRestoreFailedSheet.Copy.continueCTA, "Continue")
        XCTAssertEqual(ConsequenceCompletedScreen.Copy.headline(target: "1,500 steps"), "1,500 steps delivered.")
        XCTAssertEqual(ConsequenceCompletedScreen.Copy.sub, "Settled. Nothing is carried.")

        // 2026-09-30 (step 3, Tasks 10 and 11): E4 and E5. "Transfer pending" and "Tithe is watching
        // for it." are retired from E4.
        XCTAssertEqual(ConsequenceConfirmScreen.Copy.claimLine,
                       "Yours to move. Tithe checks once you say it's done, until seven days from now.")   // P-128
        XCTAssertEqual(ConsequenceConfirmScreen.Copy.offlineLine,
                       "Your Tithe is set. Tithe checks for your transfer when you're back online.")       // P-153
        XCTAssertEqual(ConsequenceConfirmScreen.Copy.givenLine, "Given, on your word.")                      // P-162
        XCTAssertEqual(ConsequenceConfirmScreen.Copy.claimCTA, "I've made the transfer")
        XCTAssertEqual(ConsequenceConfirmScreen.Copy.later, "Later")                                         // P-129
        XCTAssertEqual(GiftIncompleteScreen.Copy.headline, "The gift didn't complete.")                      // P-130
        XCTAssertEqual(GiftIncompleteScreen.Copy.line, "It stays open in your record. Give when you're ready.") // P-131
        XCTAssertEqual(GiftIncompleteScreen.Copy.giveCTA, "Give now")

        XCTAssertEqual(CommitReviewScreen.Copy.headline, "Two hours. Reclaim them.")
        XCTAssertEqual(CommitReviewScreen.Copy.note, "Nothing moves unless you end early.")

        XCTAssertEqual(ShieldScreen.Copy.primaryCTA, "Stay focused")
        XCTAssertEqual(ShieldScreen.Copy.secondaryCTA, "Unlock options")
        XCTAssertEqual(ShieldScreen.Copy.clockCaption, "left to reclaim")

        XCTAssertEqual(ShieldConfirmScreen.Copy.headline, "Two hours. Reclaim them.")
        // FOUNDER WORDING 2026-09-21 (register section T addendum 20): "Take My Tithe". The prototype
        // (`Tithe Shield.dc.html:121`) reads "Take my Tithe"; this one string is no longer byte-identical
        // to it, deliberately.
        XCTAssertEqual(ShieldConfirmScreen.Copy.confirmLabel, "Take My Tithe")
        XCTAssertEqual(ShieldConfirmScreen.Copy.quietCTA, "Stay in session")

        XCTAssertEqual(ShieldEndedScreen.Copy.headline, "Ended early.")
        XCTAssertEqual(
            ShieldEndedScreen.Copy.note,
            "Shields are down. The transfer shows on Home once it is pending."
        )
        XCTAssertEqual(ShieldEndedScreen.Copy.quietCTA, "Back to shield")

        // Embedded break — a LAYOUT instruction at the reference's own
        // measured wrap point, not a copy change. The words, their order and
        // their punctuation are byte-identical once the break is removed.
        // Step 3, Task 9 fix (the board's E1): sentence case, as the board draws it.
        XCTAssertEqual(CommitUnlockScreen.Copy.figureLabel, "reclaimed so far")
        XCTAssertEqual(CommitUnlockScreen.Copy.primaryCTA, "Keep reclaiming")
        XCTAssertEqual(CommitUnlockScreen.Copy.secondaryCTA, "End now")
        // Step 3, Task 9 (P-157): the year tile in whole hours, as the board's "28 hours".
        XCTAssertEqual(
            CommitUnlockScreen.Copy.consistencyLine(hours: "28"),
            "28 hours a year is a language begun, an instrument learnt, a body retrained. One evening a week does that."
        )

        XCTAssertEqual(CommitPathsScreen.Copy.eyebrow, "Where it redirects")
        XCTAssertEqual(CommitPathsScreen.Copy.destination(for: .future), "Vanguard brokerage")
        XCTAssertEqual(CommitPathsScreen.Copy.destination(for: .fitness), "10,000 steps")
        XCTAssertEqual(CommitPathsScreen.Copy.destination(for: .philanthropy), "Direct Relief")

        XCTAssertEqual(SessionSetupScreen.Copy.consequence, "End early and $25 redirects to your Future.")
        XCTAssertEqual(SessionSetupScreen.Copy.pathDestination, "Chase savings 4021")
        XCTAssertEqual(SessionSetupScreen.Copy.amountNote, "What\u{2019}s your attention worth?")
    }

    /// The terms builder's CTA is CREAM, not skye.
    /// `SetTermsADark.dc.html:388-389` computes `btnBg = bgIsDark ? '#F5F1EA'
    /// : '#1E1515'`, and both reference PNGs show a cream pill with espresso
    /// ink. Shipping `.primary` (skye) on iteration 1 put 56% of that screen's
    /// whole diff in the bottom tenth. Named mutant: revert to `.primary`.
    func testSessionSetupCTAIsTheCreamFillNotSkye() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/SessionSetupScreen.swift"))
        XCTAssertTrue(code.contains("TithePillButton(variant.ctaLabel, style: .cream, action: beginAction)"))
        XCTAssertFalse(code.contains("style: .primary"))
        XCTAssertEqual(
            TithePillButton.Metrics.fill(for: .cream, enabled: true),
            TitheColors.statementInk
        )
        XCTAssertEqual(
            TithePillButton.Metrics.ink(for: .cream, enabled: true),
            TitheColors.espressoDeep.opacity(1)
        )
        XCTAssertNotEqual(
            TithePillButton.Metrics.fill(for: .cream, enabled: true),
            TithePillButton.Metrics.fill(for: .primary, enabled: true)
        )
        // The new style changes fill/ink only — geometry is the shared one.
        XCTAssertEqual(TithePillButton.Metrics.borderWidth(for: .cream), 0)
        XCTAssertEqual(TithePillButton.Metrics.height, TitheLayout.ctaHeight)
    }

    /// Paths are ordered Future -> Fitness -> Philanthropy on `commitPaths`,
    /// and the order comes from `RedesignOnboardingPath.allCases`, not from a
    /// hand-written array a reorder could slip past. Named mutant: reorder
    /// the enum.
    func testPathsAreOrderedFutureFitnessPhilanthropy() {
        XCTAssertEqual(RedesignOnboardingPath.allCases, [.future, .fitness, .philanthropy])
    }

    /// U-7 (UX audit 2026-09-20): `TithePathPanel`'s `.accessibilityLabel("\(name),
    /// \(destination)")` names the path and its destination but never says which one is
    /// CURRENTLY selected — VoiceOver reads the three cells identically regardless of
    /// `isSelected`. Fixed with `.isSelected`, the standard trait VoiceOver already
    /// announces ("selected") on every other selectable control in this tree — no new string,
    /// so the visible micro-label the audit also floats stays out of this plan.
    ///
    /// Named mutant: drop the `.accessibilityAddTraits` line — dies here.
    func testPathPanelTellsVoiceOverWhichPathIsSelected() throws {
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Components/Redesign/SessionLoopContentBlocks.swift"))
        guard let structRange = code.range(of: "struct TithePathPanel") else {
            return XCTFail("TithePathPanel not found")
        }
        let nextStructStart = code.range(of: "\nstruct ", range: structRange.upperBound..<code.endIndex)?.lowerBound ?? code.endIndex
        let body = code[structRange.upperBound..<nextStructStart]
        XCTAssertTrue(body.contains(#".accessibilityLabel("\(name), \(destination)")"#),
                      "the existing label must be unchanged — this pin adds a trait, not a new string")
        XCTAssertTrue(body.contains(".accessibilityAddTraits(isSelected ? .isSelected : [])"),
                      "VoiceOver must be told which path is currently selected")
    }
}
