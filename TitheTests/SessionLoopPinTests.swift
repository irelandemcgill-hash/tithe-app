import XCTest
import SwiftUI
import FamilyControls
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
        // 2026-09-30 (picture fixes T5, R2): under 2 whole minutes (1m × 52 = 52m rounds to 0 h)
        // the projection rounds to 0 h, so the tiles and the P-157 line are drawn only when the
        // mapping supplies them (no zero-value cell).
        XCTAssertTrue(body.contains("if let monthLabel, let yearLabel {"), "the tiles are optional")
        XCTAssertTrue(body.contains("if let yearHoursLabel {"), "the P-157 line is optional")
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
        // Step 3, Task 3 (dated 2026-09-30): S5 has no pill at all ("Stay focused" removed by the
        // board), so the 272 exception still has no use here; the board's gutter is 28.
        // DATED CORRECTION 2026-10-01 (step 3, U2, the board's U2 frame): the one pill in
        // `ShieldScreen` is U2's full-width glass "Open Settings"; S5 itself still draws none.
        XCTAssertEqual(shield.components(separatedBy: "TithePillButton(").count - 1, 1, "U2's Open Settings only")
        XCTAssertTrue(shield.contains("TithePillButton(Copy.openSettings, style: .glass, action: openSettingsAction)"))
        XCTAssertFalse(
            shield.contains("shieldCTAWidth"),
            "the Commit Flow panel's CTA is full width; using the 272 exception here would contradict the reference"
        )
        XCTAssertEqual(ShieldScreen.Metrics.gutter, 28)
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
        // Step 3, Task 4 (DATED CORRECTION, 2026-09-30): P-154 replaces the sub on S6.
        XCTAssertEqual(SessionCompleteScreen.Copy.sub, "Finished on its own. Nothing moves.")
        XCTAssertFalse(
            headline.contains("Nothing moves"),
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
        // DATED CORRECTION 2026-10-01 (her handoff): E8c draws one figure per goal still short.
        XCTAssertTrue(consequences.contains("ForEach(Array(rows.enumerated()), id: \\.offset) { index, row in"), "E8c draws only goals still short, never an empty line")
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
        // 2026-09-30 (step 3, Task 14): P-159 is E8's footnote.
        XCTAssertEqual(ConsequenceCarriedScreen.Copy.footnote,
                       "Tithe reads this from Apple Health. Nothing is settled until the target is reached.")
        // DATED CORRECTION 2026-10-01 (her handoff): E8c's P-155 first sentence moved into the hero; its second sentence stands alone.
        XCTAssertEqual(ConsequenceCarriedScreen.Copy.onRecordLine, "It stays on the record.")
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

        // Step 3, Task 5 (dated 2026-09-30): the headline is P-158, composed per length
        // (`test_s3HeadlineIsP158SentenceCaseAndLeftAligned`).
        XCTAssertEqual(CommitReviewScreen.Copy.note, "Nothing moves unless you end early.")

        // Step 3, Task 3 (dated 2026-09-30): S5 draws the board; its words are pinned in
        // `test_s5DrawsTheBoardsWordsAndNotTheRetiredShieldPanel`.
        XCTAssertEqual(ShieldScreen.Copy.timeLeftCaption, "left to reclaim")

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

// MARK: - Step 3, setup branch (plan 2026-09-30-step3-session-loop, Tasks 1, 3, 4)

extension SessionLoopPinTests {

    /// Task 1. The Session Loop board's photographs (`user-map.json` slots s2a, s2b, s2c, s5, s6)
    /// import as `sessionPhoto-<slot>` through `scripts/import-handoff-photos.py`; each imageset
    /// names its handoff source and measured size, and the app bundle loads it.
    /// DATED CORRECTION 2026-09-30 (step 3 merge): the exits branch's E7 slot (`e7`) joined the
    /// same list, so the pinned list is the union.
    ///
    /// *** NAMED MUTANT `t1-slot-missing` (drop "s6" from the script's `SESSION_SLOTS` and delete
    /// the imageset): dies on the s6 row. ***
    func test_step3SessionPhotographsAreImportedWithTheirSourceAndSize() throws {
        let script = try Self.sourceFile("scripts/import-handoff-photos.py")
        XCTAssertTrue(script.contains(#"SESSION_SLOTS = ["s2a", "s2b", "s2c", "s5", "s6", "e7"]"#))
        for slot in ["s2a", "s2b", "s2c", "s5", "s6", "e7"] {
            let name = "sessionPhoto-\(slot)"
            let note = try Self.sourceFile("Tithe/Assets.xcassets/\(name).imageset/SOURCE.md")
            XCTAssertTrue(note.contains("boards/assets/photos/user-\(slot).webp"), "\(slot) names its source")
            XCTAssertNotNil(note.range(of: #"\d+x\d+"#, options: .regularExpression), "\(slot) records its size")
            XCTAssertNotNil(UIImage(named: name), "\(name) is in the app's catalog")
        }
    }

    // MARK: Task 3, S5 Shield (`S5 Shield.png`, the board's S5 frame)

    /// The stake cell per path. Her rules: the stake names the member's CURRENT path's destination
    /// (`DestinationNaming.destination`, never "Future" or "your savings"); a Fitness member reads
    /// the goal in native units (`movementPhrase`), never money and never a zero; no zero-value
    /// cells, so no amount or no goal draws no cell.
    ///
    /// *** NAMED MUTANTS `t3-fitness-money` (the `.wellbeing` arm returns dollars) dies on the
    /// Fitness row; `t3-zero-cell` (drop the `amount > 0` guard) dies on the zero row. ***
    func test_s5StakeCellNamesTheCurrentDestinationAndAFitnessGoalInItsUnits() {
        typealias M = RedesignSessionLoopMapping
        XCTAssertEqual(M.shieldStake(method: .future, amount: 40, fitnessTarget: 0, goalType: nil, destination: "Chase Savings"),
                       .init(value: "$40", destinationLine: "to Chase Savings"))
        XCTAssertEqual(M.shieldStake(method: .cause, amount: 25, fitnessTarget: 0, goalType: nil, destination: "American Red Cross"),
                       .init(value: "$25", destinationLine: "to American Red Cross"))
        XCTAssertEqual(M.shieldStake(method: nil, amount: 40, fitnessTarget: 0, goalType: nil, destination: "your financial future"),
                       .init(value: "$40", destinationLine: "to your financial future"))
        XCTAssertEqual(M.shieldStake(method: .wellbeing, amount: 40, fitnessTarget: 8_000, goalType: .steps, destination: "Chase Savings"),
                       .init(value: "8,000 steps", destinationLine: nil), "Fitness states the goal, not money")
        XCTAssertNil(M.shieldStake(method: .future, amount: 0, fitnessTarget: 0, goalType: nil, destination: "Chase Savings"),
                     "no amount, no cell")
        XCTAssertNil(M.shieldStake(method: .wellbeing, amount: 40, fitnessTarget: 0, goalType: .steps, destination: "x"),
                     "no goal, no cell")
        XCTAssertNil(M.shieldStake(method: .wellbeing, amount: 40, fitnessTarget: 8_000, goalType: nil, destination: "x"),
                     "an unknown unit is not a goal (never \"8,000 goal\")")
        XCTAssertEqual(M.shieldedCellValue(count: 14), "14 apps")
        XCTAssertEqual(M.shieldedCellValue(count: 1), "1 app")
        XCTAssertNil(M.shieldedCellValue(count: 0), "no zero-value cell")
        XCTAssertNil(M.shieldedCellValue(count: nil))
    }

    /// The words: the board's, her FINAL P-125 ("If ended early"), P-79 ("End early"), the P-97
    /// form ("to %@") and the shield's existing caption ("left to reclaim"). The dial, the
    /// monogram, the path line ("Redirecting to Future") and "Stay focused" are gone.
    ///
    /// *** NAMED MUTANT `t3-stay-focused-back` (the "Stay focused" pill restored): dies on the
    /// source assertion. ***
    func test_s5DrawsTheBoardsWordsAndNotTheRetiredShieldPanel() throws {
        XCTAssertEqual(ShieldScreen.Copy.timeLeftCaption, "left to reclaim")
        XCTAssertEqual(ShieldScreen.Copy.shieldedKey, "Shielded")
        XCTAssertEqual(ShieldScreen.Copy.ifEndedEarlyKey, "If ended early")
        XCTAssertEqual(ShieldScreen.Copy.endEarly, "End early")
        XCTAssertEqual(ShieldScreen.Copy.destinationLine("Chase Savings"), "to Chase Savings")
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        let shield = try XCTUnwrap(code.range(of: "struct ShieldScreen").flatMap { start in
            code.range(of: "struct CommitUnlockScreen").map { String(code[start.lowerBound..<$0.lowerBound]) }
        })
        for retired in ["Stay focused", "Unlock options", "Redirecting", "TitheShieldDial", "Monogram(",
                        "Future", "your savings"] {
            XCTAssertFalse(shield.contains(retired), "S5 draws no \(retired)")
        }
        // DATED CORRECTION 2026-10-01 (step 3, U2): `TithePillButton(` left the retired list; the one
        // pill in `ShieldScreen` is U2's "Open Settings", so a restored "Stay focused" pill still dies here.
        XCTAssertEqual(shield.components(separatedBy: "TithePillButton(").count - 1, 1, "S5 draws no pill; U2 draws Open Settings")
        XCTAssertFalse(ShieldScreen.Copy.timeLeftCaption.contains(":"))
    }

    /// The board's S5 geometry: the photograph slot `height:430px` under the board's gradient
    /// (`HomeBoardPhoto`), the column `margin-top:-56px; padding:0 28px 28px; gap:22px`, the cells
    /// `grid 1fr 1fr gap:12px`, `border-radius:18px; padding:18px; gap:6px`, and the 3pt red edge
    /// on the shielded cell only (her rule: the edge marks the shield and its schedule).
    ///
    /// *** NAMED MUTANT `t3-edge-on-stake` (the stake cell passes `marksShield: true`): dies on
    /// the edge count. ***
    func test_s5LayoutFollowsTheBoardAndTheRedEdgeMarksOnlyTheShieldedCell() throws {
        typealias Metrics = ShieldScreen.Metrics
        XCTAssertEqual(Metrics.photoAsset, "sessionPhoto-s5")
        XCTAssertEqual(Metrics.photoHeight, 430)
        // 2026-09-30 (step 3 picture fixes, T1, addendum 48): the column's top follows the
        // photograph, which gives way on a short phone; at the iPhone 17's 874 it is the board's.
        XCTAssertEqual(Metrics.contentTop(forScreenHeight: 874), 430 - 56)
        XCTAssertEqual(Metrics.gutter, 28)
        XCTAssertEqual(Metrics.columnGap, 22)
        XCTAssertEqual(Metrics.cellGap, 12)
        XCTAssertEqual(Metrics.cellRadius, 18)
        XCTAssertEqual(Metrics.cellPadding, 18)
        XCTAssertEqual(Metrics.cellLineGap, 6)
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        let shield = try XCTUnwrap(code.range(of: "struct ShieldScreen").flatMap { start in
            code.range(of: "struct CommitUnlockScreen").map { String(code[start.lowerBound..<$0.lowerBound]) }
        })
        // 2026-09-30 (T1, addendum 48): the slot is the board's 430 at most, read from the screen's height.
        XCTAssertTrue(shield.contains("HomeBoardPhoto(assetName: photoAssetName, height: Metrics.photoHeight(forScreenHeight: proxy.size.height))"))
        // Controller ruling 2026-09-30: the time left at the S5 frame's 112, -0.045em.
        // *** NAMED MUTANT `a2-figure-84` (the figure back on `homeActiveFigure`): dies here. ***
        // DATED CORRECTION 2026-10-01 (her U2 handoff, addendum 56): `timeLeftGroup` takes its figure,
        // so S5's call passes the 112 and U2's passes `exitGateFigureLarge` (pinned in
        // `RedesignSessionLoopFlowPinTests.test_u2FollowsHerHandoff`).
        XCTAssertTrue(shield.contains("timeLeftGroup(caption: Copy.timeLeftCaption, figure: TitheTypography.shieldTimeLeftFigure,"))
        XCTAssertTrue(shield.contains("tracking: TitheTypography.RedesignTracking.shieldTimeLeftFigure)"))
        XCTAssertEqual(TitheTypography.RedesignTracking.shieldTimeLeftFigure, 112 * -0.045, accuracy: 0.0001)
        XCTAssertEqual(TitheTypography.shieldTimeLeftFigure, Font.custom(TitheTypography.Face.bold, size: 112, relativeTo: .largeTitle))
        XCTAssertEqual(shield.components(separatedBy: "HomeShieldEdge()").count - 1, 1, "one red edge")
        XCTAssertEqual(shield.components(separatedBy: "marksShield: true").count - 1, 1, "on the shielded cell")
        XCTAssertTrue(shield.contains("cell(key: Copy.shieldedKey, value: shieldedLabel, line: nil, marksShield: true)"))
        XCTAssertTrue(shield.contains("HomeQuietLink(title: Copy.endEarly, action: endEarlyAction)"))
    }

    /// The live cover. Time left is a duration rounded up (`dialLabel`, "1h 27m", never "1:27");
    /// the stake's destination is `DestinationNaming.destination` over the member's CURRENT
    /// method; "End early" is the shield's existing route, `requestUnlockOptions()`.
    ///
    /// *** NAMED MUTANTS `t3-record-destination` (`method: nil` in the resolver call) and
    /// `t3-end-early-skips-e1` (`requestEarlyExit()`): each dies on its own assertion. ***
    func test_s5CoverReadsTheCurrentDestinationAndEndsEarlyThroughE1() throws {
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift"))
        XCTAssertTrue(flow.contains("timeLeft: Self.dialLabel(remainingSeconds: remaining)"))
        XCTAssertTrue(flow.contains("DestinationNaming.destination(method: onboardingState.selectedMethod,"))
        XCTAssertTrue(flow.contains("endEarlyAction: { sessionService.requestUnlockOptions() }"))
        XCTAssertFalse(flow.contains("requestEarlyExit()"))
        for literal in ["\"Future\"", "your savings", "pathLine"] {
            XCTAssertFalse(flow.contains(literal), "the shield names no \(literal)")
        }
        let home = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Home/HomeView.swift"))
        XCTAssertTrue(home.contains("RedesignShieldFlow(linkedAccountName: cachedLinkedDestinationLabel,"),
                      "the cover takes Home's cached destination names, read by refresh()")
    }

    /// M4 wiring (register section T addendum 45): the restore resumes the poller through
    /// `resumeGoalPolling`, not `trigger`; the fitness observer reads its initial value, so a restore
    /// that ended before the first view (the BG refresh task reconciles first) still moves the phase.
    ///
    /// *** NAMED MUTANTS `m4-unwired` (delete the closure) and `m4-no-initial` (drop `initial: true`): each dies. ***
    func test_m4ResumeIsWiredAndTheFitnessObserverReadsItsInitialValue() throws {
        let app = Self.codeOnly(try Self.sourceFile("Tithe/TitheApp.swift"))
        XCTAssertTrue(app.contains("sessionSvc.resumeFitnessEarnBack = { [weak fitnessConsequenceSvc] goal, scheduledEnd in"))
        XCTAssertTrue(app.contains("await fitnessConsequenceSvc?.resumeGoalPolling(goal: goal, scheduledEnd: scheduledEnd, method: .wellbeing)"))
        XCTAssertTrue(app.contains(".onChange(of: fitnessConsequenceService.fitnessState, initial: true) { _, newState in"))
    }

    /// Her handoff (addendum 56, P-176): the restore's resume sets the wait before it starts the
    /// resume; the poller's published progress clears it; the phase leaving earn back clears it.
    /// The gated service is read, never edited.
    ///
    /// *** NAMED MUTANTS `efr-not-begun` (delete `restoreBegan()`), `efr-unobserved` (delete the
    /// observe line) and `efr-unreset` (delete the phase line): each dies. ***
    func test_e7FirstReadIsWiredInTheApp() throws {
        let app = Self.codeOnly(try Self.sourceFile("Tithe/TitheApp.swift"))
        XCTAssertTrue(app.contains("EarnBackFirstRead.shared.observe(reads: fitnessConsequenceSvc.$currentProgress)"))
        let closure = try XCTUnwrap(app.range(of: "sessionSvc.resumeFitnessEarnBack = { [weak fitnessConsequenceSvc] goal, scheduledEnd in"))
        let begun = try XCTUnwrap(app.range(of: "EarnBackFirstRead.shared.restoreBegan()", range: closure.upperBound..<app.endIndex))
        let task = try XCTUnwrap(app.range(of: "Task { @MainActor in", range: closure.upperBound..<app.endIndex))
        XCTAssertLessThan(begun.lowerBound, task.lowerBound, "the wait is set before the resume starts")
        XCTAssertTrue(app.contains(".onChange(of: sessionService.phase) { _, newPhase in EarnBackFirstRead.shared.phaseChanged(to: newPhase) }"))
    }

    /// T3b, P1-B (register addendum 53): the resume held while Health was unreadable runs when the
    /// scene becomes active, inside the scene-phase handler's `.active` branch.
    ///
    /// 2026-10-01 (M4F-3, T3b re-read P3-1): the slice ends at the background branch, not the next
    /// `.onChange(of:`, so a call moved into the background branch no longer passes.
    ///
    /// *** NAMED MUTANTS `m4-deferred-unwired` (delete the call) and `m4f-call-in-background` (the
    /// call moved into the `if newPhase == .background {` branch): each dies. ***
    func test_m4DeferredResumeRunsWhenTheSceneBecomesActive() throws {
        let app = Self.codeOnly(try Self.sourceFile("Tithe/TitheApp.swift"))
        let start = try XCTUnwrap(app.range(of: ".onChange(of: scenePhase) { _, newPhase in"))
        let active = try XCTUnwrap(app.range(of: "if newPhase == .active {", range: start.upperBound..<app.endIndex))
        let next = try XCTUnwrap(app.range(of: "if newPhase == .background {", range: active.upperBound..<app.endIndex))
        let handler = String(app[active.upperBound..<next.lowerBound])
        XCTAssertTrue(handler.contains("Task { await fitnessConsequenceService.resumeDeferredIfNeeded() }"))
    }

    /// M4F-1 (2026-10-01, P2-1 of the T3b re-read): a background-launched process's first
    /// foreground may deliver no scene-phase change, so the root `.onAppear` also runs the held
    /// resume, straight after its `sessionService.reconcile()`. Single-mint safe:
    /// `resumeGoalPolling` clears `deferredResume` before its first await.
    ///
    /// *** NAMED MUTANT `m4f-no-onappear` (delete the call from `.onAppear`): dies. ***
    func test_m4DeferredResumeRunsOnTheRootAppear() throws {
        let app = Self.codeOnly(try Self.sourceFile("Tithe/TitheApp.swift"))
        let anchor = try XCTUnwrap(app.range(of: "await subscriptionService.setup()"))
        let appear = try XCTUnwrap(app.range(of: ".onAppear {", range: anchor.upperBound..<app.endIndex))
        let end = try XCTUnwrap(app.range(of: ".alert(", range: appear.upperBound..<app.endIndex))
        let body = String(app[appear.upperBound..<end.lowerBound])
        let reconcile = try XCTUnwrap(body.range(of: "sessionService.reconcile()"))
        let resume = try XCTUnwrap(body.range(of: "Task { await fitnessConsequenceService.resumeDeferredIfNeeded() }"),
                                   "the root .onAppear runs the held resume")
        XCTAssertLessThan(reconcile.lowerBound, resume.lowerBound, "the held resume runs after reconcile()")
    }

    /// M6 and R-U2-3 wiring in `TitheApp`: the dual-write reads `SessionMirrorPolicy`, and a grant
    /// during a running hour calls the engine's own restore (called, not edited).
    ///
    /// *** NAMED MUTANTS `m6-mirror-inline` (the old `if newPhase.isTerminal {` back) and
    /// `u2-no-resume` (delete the `reapplyShields()` call): each dies. ***
    func test_theAppMirrorsEndNowAndResumesTheShieldOnAGrant() throws {
        let app = Self.codeOnly(try Self.sourceFile("Tithe/TitheApp.swift"))
        XCTAssertTrue(app.contains("if SessionMirrorPolicy.mirrorsLatestSession(from: oldPhase, to: newPhase) {"))
        XCTAssertFalse(app.contains("if newPhase.isTerminal {"))
        XCTAssertTrue(app.contains(".onChange(of: focusAuthService.isAuthorized) { wasAuthorized, isAuthorized in"))
        XCTAssertTrue(app.contains("sessionService.reapplyShields()"))
    }

    /// U2F, I3 (2026-10-01, U2 review): access coming back on resumes the shield only through
    /// `ShieldPause.resumesShield` (a grant, during a running hour). The handler's own body is
    /// read, so a `reapplyShields()` elsewhere in the file cannot satisfy it.
    ///
    /// *** NAMED MUTANT `u2-resume-unguarded` (the `if ShieldPause.resumesShield(...)` dropped, the
    /// call made on every change): dies. ***
    func test_accessBackOnResumesTheShieldOnlyThroughTheGuard() throws {
        let app = Self.codeOnly(try Self.sourceFile("Tithe/TitheApp.swift"))
        let start = try XCTUnwrap(app.range(of: ".onChange(of: focusAuthService.isAuthorized) { wasAuthorized, isAuthorized in"))
        let next = try XCTUnwrap(app.range(of: ".onChange(of:", range: start.upperBound..<app.endIndex))
        let body = String(app[start.upperBound..<next.lowerBound])
        let guardCall = try XCTUnwrap(body.range(of: "if ShieldPause.resumesShield(wasAuthorized:"), "the grant is guarded")
        let resume = try XCTUnwrap(body.range(of: "reapplyShields()"))
        XCTAssertLessThan(guardCall.lowerBound, resume.lowerBound, "the restore runs inside the guard")
        XCTAssertEqual(body.components(separatedBy: "reapplyShields()").count - 1, 1)
    }

    /// U2F, I1 (2026-10-01): End now's move to `.idle` refreshes the ledger widget from the app
    /// side, inside the phase handler, after the mirror.
    ///
    /// *** NAMED MUTANT `i1-no-refresh` (delete the call): dies. ***
    func test_endNowRefreshesTheLedgerWidgetFromTheApp() throws {
        let app = Self.codeOnly(try Self.sourceFile("Tithe/TitheApp.swift"))
        let mirror = try XCTUnwrap(app.range(of: "if SessionMirrorPolicy.mirrorsLatestSession(from: oldPhase, to: newPhase) {"))
        let refresh = try XCTUnwrap(app.range(of: "if SessionMirrorPolicy.refreshesLedgerSnapshot(from: oldPhase, to: newPhase) {"))
        XCTAssertLessThan(mirror.lowerBound, refresh.lowerBound, "the widget reads the record after the mirror")
        let rest = String(app[refresh.upperBound...].prefix(160))
        XCTAssertTrue(rest.contains("SessionLiveActivityController.refreshLedgerSnapshot(force: true)"))
    }

    /// Q6, her ruling through the approved plan (review item 7): "only a swipe down steps the cover
    /// aside" to Home; covers have no tab bar. The mechanism is the staged FD-35 change's
    /// (`782ec43e`): an in-view `dismiss()`, which `HomeView.activeCoverBinding`'s setter records as
    /// `sessionCoverHidden`, so the session, the shields and the timer run on and "View terms"
    /// brings the cover back. VoiceOver's escape gesture takes the same step.
    ///
    /// A1 review (Important, 2026-09-30): only from the TOP of the column. On a 667pt phone the
    /// column scrolls at default text, and a scroll back up (a long downward drag that began
    /// mid-column) must not close the cover. The screen reads where the drag began from the
    /// column's measured top at touch-down (`minimumDistance: 0`).
    ///
    /// *** NAMED MUTANTS `t3-swipe-threshold` (`stepsAside` answers true for any downward drag)
    /// dies on the short-drag row; `t3-swipe-no-dismiss` (`dismiss()` removed from the
    /// `stepAsideAction`) dies on the source assertion; `a2-swipe-mid-column` (the `beganAtTop &&`
    /// dropped) dies on the scroll-back row; `a2-top-read-late` (`minimumDistance: 24`) dies on
    /// the gesture assertion. ***
    func test_s5SwipeDownStepsTheCoverAsideToHome() throws {
        typealias S = ShieldScreen
        XCTAssertTrue(S.stepsAside(translation: CGSize(width: 0, height: 140), beganAtTop: true))
        XCTAssertTrue(S.stepsAside(translation: CGSize(width: 30, height: S.Metrics.stepAsideDistance), beganAtTop: true))
        XCTAssertFalse(S.stepsAside(translation: CGSize(width: 0, height: 60), beganAtTop: true), "a short drag is not a swipe")
        XCTAssertFalse(S.stepsAside(translation: CGSize(width: 0, height: -200), beganAtTop: true), "upward does nothing")
        XCTAssertFalse(S.stepsAside(translation: CGSize(width: 220, height: 130), beganAtTop: true), "a sideways drag does nothing")
        XCTAssertFalse(S.stepsAside(translation: CGSize(width: 0, height: 400), beganAtTop: false),
                       "a scroll back up from mid-column never closes the cover")
        XCTAssertTrue(S.isAtTop(columnTop: 0), "unscrolled")
        XCTAssertTrue(S.isAtTop(columnTop: 30), "pulled down past the top")
        XCTAssertTrue(S.isAtTop(columnTop: -0.5), "rounding")
        XCTAssertFalse(S.isAtTop(columnTop: -40), "scrolled")
        let screen = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        XCTAssertTrue(screen.contains(".simultaneousGesture(stepAsideGesture, including: stepAsideAction == nil ? .subviews : .all)"))
        let gesture = try XCTUnwrap(screen.range(of: "private var stepAsideGesture: some Gesture {").map { String(screen[$0.upperBound...].prefix(600)) })
        XCTAssertTrue(gesture.contains("DragGesture(minimumDistance: 0)"), "the top is read at touch-down")
        XCTAssertTrue(gesture.contains("dragBeganAtTop = Self.beganAtTop(previous: dragBeganAtTop, translation: value.translation,"))
        XCTAssertTrue(gesture.contains("if Self.stepsAside(translation: value.translation, beganAtTop: beganAtTop) { stepAsideAction?() }"))
        XCTAssertTrue(screen.contains("proxy.frame(in: .named(Metrics.space)).minY"), "the column's top is measured")
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift"))
        XCTAssertTrue(flow.contains("@Environment(\\.dismiss) private var dismiss"))
        // DATED CORRECTION 2026-10-01 (step 3, U2, R-U2-1): no stepping aside while the hour is
        // paused, because Home's H1 has no way back to the cover; otherwise as before.
        XCTAssertTrue(flow.contains("stepAsideAction: paused ? nil : { dismiss() }"))
        // DATED CORRECTION 2026-10-01 (U2F, a11y d): the escape moved into ShieldScreen, registered
        // by a conditional modifier only while S5 is drawn; it takes the same `stepAsideAction`.
        XCTAssertFalse(flow.contains(".accessibilityAction(.escape)"))
        XCTAssertTrue(screen.contains(".modifier(OptionalEscapeAction(action: Self.escapeAction(pause: pause, stepAside: stepAsideAction)))"))
        let home = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Home/HomeView.swift"))
        XCTAssertTrue(home.contains("if !shown && sessionService.phase.isActive { sessionCoverHidden = true }"),
                      "the binding records the step aside; the session runs on")
    }

    // MARK: Task 4, S6 Reclaimed (`S6 Reclaimed.png`, the board's S6 frame)

    /// Her words: the headline "%@ reclaimed." (existing), P-154 "Finished on its own. Nothing
    /// moves." (replaces "Finished on its own. Nothing is due."), and "Done".
    ///
    /// *** NAMED MUTANT `t4-old-sub` (the sub reverted to "Nothing is due."): dies here. ***
    func test_s6CarriesP154AndTheExistingHeadlineAndDone() {
        XCTAssertEqual(SessionCompleteScreen.Copy.headline(duration: "2h"), "2h reclaimed.")
        XCTAssertEqual(SessionCompleteScreen.Copy.sub, "Finished on its own. Nothing moves.")
        XCTAssertEqual(SessionCompleteScreen.Copy.cta, "Done")
    }

    /// The board's S6: `sessionPhoto-s6` in a `height:480px` slot under the board's gradient, the
    /// column `margin-top:-56px; padding:0 28px 28px`, the cream mark (44 x 28 at 0.9) 24pt above
    /// the headline (Bold 52, -0.03em), the sub 24pt under it (Roman 19 at 75%), flexible space,
    /// and the quiet-tone "Done" ("Outline Done: completion is a state, not a victory"). The
    /// statement template and its tennis-court ground are gone.
    ///
    /// *** NAMED MUTANTS `t4-no-mark` (the `Monogram` removed) and `t4-glass-done` (the pill's
    /// style `.glass`): each dies on its own assertion. ***
    func test_s6LayoutFollowsTheBoardWithTheMarkAboveTheHeadlineAndAQuietDone() throws {
        typealias Metrics = SessionCompleteScreen.Metrics
        XCTAssertEqual(Metrics.photoAsset, "sessionPhoto-s6")
        XCTAssertEqual(Metrics.photoHeight, 480)
        XCTAssertEqual(Metrics.contentTop, 480 - 56)
        XCTAssertEqual(Metrics.gutter, 28)
        XCTAssertEqual(Metrics.contentBottom, 28)
        XCTAssertEqual(Metrics.headGap, 24)
        XCTAssertEqual(Metrics.markOpacity, 0.9)
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/SessionExitScreens.swift"))
        let screen = try XCTUnwrap(code.range(of: "struct SessionCompleteScreen").flatMap { start in
            code.range(of: "struct FitnessExitScreen").map { String(code[start.lowerBound..<$0.lowerBound]) }
        })
        XCTAssertTrue(screen.contains("HomeBoardPhoto(assetName: photoAssetName, height: Metrics.photoHeight)"))
        let mark = try XCTUnwrap(screen.range(of: "Monogram(color: TitheDark.ink.opacity(Metrics.markOpacity), height: Metrics.markHeight)"),
                                 "the cream mark")
        let headline = try XCTUnwrap(screen.range(of: "Text(Copy.headline(duration: durationLabel))"))
        XCTAssertLessThan(mark.lowerBound, headline.lowerBound, "the mark sits above the headline")
        XCTAssertTrue(screen.contains(".titheMarkAccessibility()"))
        XCTAssertTrue(screen.contains("TithePillButton(Copy.cta, style: .quietTone, action: doneAction)"))
        for retired in ["TitheStatementScreen", "sessionCompleteGround", "TitheSessionChrome"] {
            XCTAssertFalse(screen.contains(retired), "S6 no longer draws \(retired)")
        }
    }

    // MARK: Task 5, S3 Review (`S3 Review.png`, the board's S3 frame)

    private static func reviewScreenSource() throws -> String {
        let code = codeOnly(try sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        guard let start = code.range(of: "struct CommitReviewScreen"),
              let end = code.range(of: "struct ShieldScreen") else { throw SourceScanError.rootNotFound("CommitReviewScreen") }
        return String(code[start.lowerBound..<end.lowerBound])
    }

    /// P-158 "%@. Reclaim them." with the length from `fmtDur`, drawn sentence case and
    /// left-aligned (the board: "Headline drawn in sentence case; code uppercases it").
    ///
    /// *** NAMED MUTANT `t5-uppercase` (`.textCase(.uppercase)` back on the headline): dies here. ***
    func test_s3HeadlineIsP158SentenceCaseAndLeftAligned() throws {
        XCTAssertEqual(RedesignSessionLoopMapping.reviewHeadline(durationMinutes: 150), "2h 30m. Reclaim them.")
        XCTAssertEqual(RedesignSessionLoopMapping.Copy.reviewHeadlineFormat, "%@. Reclaim them.")
        let screen = try Self.reviewScreenSource()
        XCTAssertTrue(screen.contains(".font(TitheTypography.sessionReviewHeadline)"))
        XCTAssertFalse(screen.contains(".textCase(.uppercase)"), "sentence case")
        XCTAssertFalse(screen.contains(".multilineTextAlignment(.center)"), "left-aligned")
        XCTAssertEqual(TitheTypography.RedesignTracking.sessionReviewHeadline, 48 * -0.03, accuracy: 0.0001)
    }

    /// The 2x2: "Time / 9:00 AM to 11:30 AM" (12-hour), "Shielded / N apps" (the red edge, and
    /// only there), P-122 "Your Tithe / $N", P-123 "To / destination" from the resolver. Fitness:
    /// the goal in native units and "To / Apple Health"; never money, never a zero cell.
    ///
    /// *** NAMED MUTANTS `t5-path-name` (the "To" value back to `redirectLabel(method:)`) dies on
    /// the money row; `t5-24-hour` (`"HH:mm"`) dies on the time row; `t5-zero-cell` (the amount
    /// guard dropped) dies on the zero row. ***
    func test_s3CellsAreTheBoardsWithTheResolversDestination() {
        var calendar = Calendar(identifier: .gregorian); calendar.timeZone = TimeZone(identifier: "UTC")!
        let nine = calendar.date(from: DateComponents(year: 2026, month: 9, day: 30, hour: 9))!
        let utc = TimeZone(identifier: "UTC")!
        let money = RedesignSessionLoopMapping.reviewCells(start: nine, durationMinutes: 150, shieldedCount: 3, method: .future,
                                                           amount: 40, fitnessTarget: 0, goalType: nil,
                                                           destination: "Chase Savings", timeZone: utc)
        XCTAssertEqual(money.map(\.key), ["Time", "Shielded", "Your Tithe", "To"])
        XCTAssertEqual(money.map(\.value), ["9:00 AM to 11:30 AM", "3 apps", "$40", "Chase Savings"])
        XCTAssertEqual(money.map(\.marksShield), [false, true, false, false], "the red edge marks the shield only")
        XCTAssertEqual(money.map(\.isFigure), [false, true, true, false])
        let fitness = RedesignSessionLoopMapping.reviewCells(start: nine, durationMinutes: 150, shieldedCount: 3, method: .wellbeing,
                                                             amount: 40, fitnessTarget: 8_000, goalType: .steps,
                                                             destination: "Chase Savings", timeZone: utc)
        XCTAssertEqual(fitness.map(\.value), ["9:00 AM to 11:30 AM", "3 apps", "8,000 steps", "Apple Health"])
        let zero = RedesignSessionLoopMapping.reviewCells(start: nine, durationMinutes: 150, shieldedCount: 0, method: .future,
                                                          amount: 0, fitnessTarget: 0, goalType: nil,
                                                          destination: "Chase Savings", timeZone: utc)
        XCTAssertEqual(zero.map(\.key), ["Time"], "no count and no amount draw no cells")
        XCTAssertEqual(CommitReviewScreen.rows(of: money).map { $0.map(\.key) }, [["Time", "Shielded"], ["Your Tithe", "To"]])
    }

    /// The exits branch's review (2026-09-30): "To" takes the destination from
    /// `DestinationNaming.destination`, never the path name `redirectLabel` yields ("Future").
    func test_s3DestinationNeverComesFromThePathName() throws {
        let screen = try Self.reviewScreenSource()
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        let reviewCells = try XCTUnwrap(flow.range(of: "private var reviewCells: [TermsCell] {").map { String(flow[$0.upperBound...].prefix(1_200)) })
        XCTAssertTrue(reviewCells.contains("destination: DestinationNaming.destination(method: onboardingState.selectedMethod,"))
        let mapping = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift"))
        let mappingCells = try XCTUnwrap(mapping.range(of: "static func reviewCells(").flatMap { start in
            mapping.range(of: "static func startRefusalNotice(", range: start.upperBound..<mapping.endIndex).map { String(mapping[start.lowerBound..<$0.lowerBound]) }
        })
        for source in [screen, reviewCells, mappingCells] {
            XCTAssertFalse(source.contains("redirectLabel"), "a path name is not a destination")
            XCTAssertFalse(source.contains("RedesignPathMapping.path("), "a path name is not a destination")
        }
    }

    /// Q5: the engine's answer decides. A refused start keeps the cover up and draws one line above
    /// the slider, per `lastStartRefusal` reason (P-124 a–c, FINAL by addendum 51).
    ///
    /// *** NAMED MUTANTS `t5-dismiss-anyway` (`dismiss()` called whatever `started` says) dies on
    /// the flow assertion; `t5-notice-on-success` (`startRefusalNotice` answers for a start that
    /// went ahead) dies on the first row. ***
    func test_s3RefusedStartKeepsTheCoverAndStatesWhy() throws {
        typealias M = RedesignSessionLoopMapping
        XCTAssertNil(M.startRefusalNotice(started: true, refusal: nil))
        XCTAssertNil(M.startRefusalNotice(started: true, refusal: .obligationOutstanding), "a stale reason after a start says nothing")
        // 2026-09-30 (step 3 picture fixes, T3, addendum 48): S3's own P-124a, no longer Home's "due" line.
        XCTAssertEqual(M.startRefusalNotice(started: false, refusal: .obligationOutstanding), M.Copy.startRefusalOutstanding)
        XCTAssertEqual(M.startRefusalNotice(started: false, refusal: .lifecycleInProgress),
                       "You are already reclaiming. This can start once that time ends.")
        XCTAssertEqual(M.startRefusalNotice(started: false, refusal: nil),
                       "This could not start. Nothing is shielded and nothing moves.")
        for line in [M.Copy.startRefusalOutstanding, M.Copy.refusalLifecycleInProgress, M.Copy.refusalUnspecified] {
            for banned in ["session", "window", "owed", "unlock", "failure", "\u{2014}", "!"] {
                XCTAssertFalse(line.lowercased().contains(banned), "\(line) carries \(banned)")
            }
        }
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        let begin = try XCTUnwrap(flow.range(of: "case .begin:").map { String(flow[$0.upperBound...].prefix(1_100)) })
        XCTAssertTrue(begin.contains("let started = SetupFlowView.commitAndStartSession(sessionService: sessionService)"))
        XCTAssertTrue(begin.contains("refusalNotice = RedesignSessionLoopMapping.startRefusalNotice(started: started, refusal: refusal)"))
        XCTAssertTrue(begin.contains("published: sessionService.lastStartRefusal,\n                storedMethodMayStart: LaunchAvailability.storedMethodMayStartAnHour()"),
                      "the flow hands the backstop's own question to the mapping")
        XCTAssertTrue(begin.contains("if started {\n                dismiss()\n            }"), "only a start that went ahead closes the cover")
        XCTAssertEqual(begin.components(separatedBy: "dismiss()").count - 1, 1)
        let screen = try Self.reviewScreenSource()
        let notice = try XCTUnwrap(screen.range(of: "if let refusalNotice {"))
        let slider = try XCTUnwrap(screen.range(of: "TitheSlideToCommit(style: .glass, onCompleted: commitAction)"))
        XCTAssertLessThan(notice.lowerBound, slider.lowerBound, "the line sits above the slider")
        let setup = Self.codeOnly(try Self.sourceFile("Tithe/Screens/SetupFlowView.swift"))
        XCTAssertTrue(setup.contains("return sessionService.startSession(durationMinutes: duration, activitySelection: activitySelection)"))
    }

    /// Register section T addendum 55, fix round (2026-10-02). When the `SetupFlowView` backstop
    /// refuses a stored coming-soon path it returns before `startSession`, so
    /// `lastStartRefusal` keeps whatever an EARLIER refused start published (it clears only on a
    /// successful start). S3 must not state that stale reason: it states P-124c.
    ///
    /// *** NAMED MUTANT `stale-refusal` (`commitRefusal` returns `published` whatever the stored
    /// method says): dies on the first row. ***
    func test_s3BackstopRefusalNeverStatesAStaleReason() throws {
        typealias M = RedesignSessionLoopMapping
        XCTAssertNil(M.commitRefusal(published: .obligationOutstanding, storedMethodMayStart: false))
        XCTAssertNil(M.commitRefusal(published: .lifecycleInProgress, storedMethodMayStart: false))
        XCTAssertEqual(M.commitRefusal(published: .obligationOutstanding, storedMethodMayStart: true), .obligationOutstanding,
                       "the engine's own refusal still reads through when the backstop did not refuse")
        XCTAssertEqual(M.startRefusalNotice(started: false, refusal: M.commitRefusal(published: .obligationOutstanding, storedMethodMayStart: false)),
                       M.Copy.refusalUnspecified, "S3 shows the existing P-124c line")
    }

    /// The board's S3 geometry: flat ground (no photograph, no grain), `padding:110px 28px 28px;
    /// gap:20px`, the cells `gap:12px; border-radius:18px; padding:18px`, the back control at
    /// 22 / 52 (40pt), and the glass slide (64pt, the 52pt cream knob).
    ///
    /// *** NAMED MUTANT `t5-commit-flow-slide` (the slide back to the default style): dies here. ***
    func test_s3LayoutFollowsTheBoard() throws {
        typealias Metrics = CommitReviewScreen.Metrics
        XCTAssertEqual(Metrics.contentTop, 110)
        XCTAssertEqual(Metrics.gutter, 28)
        XCTAssertEqual(Metrics.contentBottom, 28)
        XCTAssertEqual(Metrics.columnGap, 20)
        XCTAssertEqual(Metrics.cellGap, 12)
        XCTAssertEqual(Metrics.cellRadius, 18)
        XCTAssertEqual(Metrics.cellPadding, 18)
        XCTAssertEqual(Metrics.backLeading, 22)
        XCTAssertEqual(Metrics.backTop, 52)
        XCTAssertEqual(Metrics.backTapTarget, 40)
        XCTAssertEqual(TitheSlideToCommit.Metrics.glassHeight, 64)
        XCTAssertEqual(TitheSlideToCommit.Metrics.glassKnobSize, 52)
        XCTAssertEqual(TitheSlideToCommit.Metrics.glassKnobInset, 6)
        let screen = try Self.reviewScreenSource()
        XCTAssertTrue(screen.contains("TitheSlideToCommit(style: .glass, onCompleted: commitAction)"))
        for retired in ["TitheRadialGround", "GrainLayer", "TitheCoverPhoto", "maskedPhoto", "TitheTermsRowCell"] {
            XCTAssertFalse(screen.contains(retired), "S3 draws no \(retired)")
        }
        XCTAssertEqual(screen.components(separatedBy: "HomeShieldEdge()").count - 1, 1)
        XCTAssertTrue(screen.contains("if cell.marksShield { HomeShieldEdge() }"))
        XCTAssertEqual(TitheSlideToCommit().style, .commitFlow, "the Commit Flow node keeps its slide")
    }

    // MARK: Task 6, S2 Where it redirects (`S2 Where it redirects.png`, the board's S2 frame)

    private static func pathsScreenSource() throws -> String {
        let code = codeOnly(try sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        guard let start = code.range(of: "struct CommitPathsScreen"),
              let end = code.range(of: "struct CommitReviewScreen") else { throw SourceScanError.rootNotFound("CommitPathsScreen") }
        return String(code[start.lowerBound..<end.lowerBound])
    }

    /// The board's photographs (s2a, s2b, s2c) in the fixed order, P-121 on the Fitness panel, the
    /// glass border on the current path only, sentence-case names, no grain.
    ///
    /// *** NAMED MUTANTS `t6-old-photos` (Future back on `commitPathFuture-default`) and
    /// `t6-p121` (the Fitness line back to the bare phrase): each dies on its own assertion. ***
    func test_s2DrawsTheBoardsPhotographsAndP121() throws {
        typealias M = CommitPathsScreen.Metrics
        XCTAssertEqual(RedesignOnboardingPath.allCases.map(M.photoAsset(for:)),
                       ["sessionPhoto-s2a", "sessionPhoto-s2b", "sessionPhoto-s2c"])
        XCTAssertEqual(RedesignSessionLoopMapping.fitnessPanelLine(goalType: .steps, target: 8_000), "8,000 steps, Apple Health")
        let d = RedesignSessionLoopMapping.pathDestinations(linkedDestinationName: "Chase Savings", memberDestinationName: nil,
                                                            goalType: .steps, goalTarget: 8_000, charityName: "Feeding America")
        XCTAssertEqual(d[.future], "Chase Savings")
        XCTAssertEqual(d[.fitness], "8,000 steps, Apple Health")
        XCTAssertEqual(d[.philanthropy], "Feeding America")
        XCTAssertEqual(M.contentTop, 104)
        XCTAssertEqual(M.gutter, 28)
        XCTAssertEqual(M.columnGap, 16)
        XCTAssertEqual(M.panelGap, 12)
        XCTAssertEqual(TithePathPanel.Metrics.radius, 22)
        XCTAssertEqual(TithePathPanel.Metrics.borderWidth, 1.5)
        let screen = try Self.pathsScreenSource()
        XCTAssertFalse(screen.contains("GrainLayer"))
        let panel = Self.codeOnly(try Self.sourceFile("Tithe/Components/Redesign/SessionLoopContentBlocks.swift"))
        let panelBody = try XCTUnwrap(panel.range(of: "struct TithePathPanel").map { String(panel[$0.lowerBound...]) })
        XCTAssertFalse(panelBody.contains(".textCase(.uppercase)"), "sentence-case names")
        XCTAssertTrue(panelBody.contains("if isSelected {"), "the border marks the current path only")
    }

    /// Q4: S2 is reached only from S1's destination line; S3 follows S1 directly; a tap on S2
    /// selects and returns. The redesign flow's chain skips `.paths` both ways.
    ///
    /// *** NAMED MUTANTS `t6-continue-to-s2` (`onContinue: { flow.advance() }`) dies on the flow
    /// assertion; `t6-pick-advances` (the pick calls `flow.advance()`) dies on the pick assertion;
    /// `t6-model-lands-on-paths` (`advanceSkippingPaths` sets `.paths`) dies on the model row. ***
    func test_s2IsReachedFromS1AndATapSelectsAndReturns() throws {
        let model = SetupFlowModel()
        model.advanceSkippingPaths()
        XCTAssertEqual(model.step, .review, "S3 follows S1 directly")
        model.goBackSkippingPaths()
        XCTAssertEqual(model.step, .setup, "back from S3 is S1")
        model.advance()
        XCTAssertEqual(model.step, .paths, "the shipped chain is unchanged")
        model.goBackSkippingPaths()
        XCTAssertEqual(model.step, .setup, "a pick on S2 returns to S1")
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        // A2 fix round, item 3 (dated 2026-09-30): "Start reclaiming" goes through
        // `continueFromTerms`, which skips S2 unless savings is off and the path is Future.
        XCTAssertTrue(flow.contains("SessionSetupView(onContinue: { continueFromTerms() },"))
        let terms = try XCTUnwrap(flow.range(of: "private func continueFromTerms() {").map { String(flow[$0.upperBound...].prefix(500)) })
        XCTAssertTrue(terms.contains("} else {\n            flow.advanceSkippingPaths()\n        }"))
        let pick = try XCTUnwrap(flow.range(of: "pickAction: { path in").map { String(flow[$0.upperBound...].prefix(900)) })
        XCTAssertTrue(pick.contains("} else {\n                            flow.goBackSkippingPaths()\n                        }"),
                      "a pick from S1's line returns to S1")
        let setupView = Self.codeOnly(try Self.sourceFile("Tithe/Screens/SessionSetupView.swift"))
        XCTAssertTrue(setupView.contains("showPathChooser = false"), "S1's own door closes on the pick")
    }

    /// The plan's REVISION, item 23: S2 and the onboarding fork hide Future by the SAME rule,
    /// `RedesignPathMapping.offeredPaths(savingsEnabled: launchConfig.savingsEnabled)`, over the same
    /// observed `LaunchConfigService.shared` (verified already true at `924fa1b9`; this holds it).
    ///
    /// *** NAMED MUTANT `t6-fork-drifts` (the fork iterates `RedesignOnboardingPath.allCases`): dies here. ***
    func test_s2AndTheForkHideFutureByTheSameRule() throws {
        let rule = "RedesignPathMapping.offeredPaths(savingsEnabled: launchConfig.savingsEnabled)"
        let observed = "@ObservedObject private var launchConfig = LaunchConfigService.shared"
        let paths = try Self.pathsScreenSource()
        let fork = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/ForkScreen.swift"))
        for (name, source) in [("S2", paths), ("the fork", fork)] {
            XCTAssertTrue(source.contains("ForEach(\(rule)"), "\(name) draws its panels from the shared rule")
            XCTAssertTrue(source.contains(observed), "\(name) observes the same switch")
            XCTAssertFalse(source.contains("ForEach(RedesignOnboardingPath.allCases"), "\(name) draws an unfiltered list")
        }
        XCTAssertEqual(RedesignPathMapping.offeredPaths(savingsEnabled: false), [.fitness, .philanthropy])
        XCTAssertEqual(RedesignPathMapping.offeredPaths(savingsEnabled: true), [.future, .fitness, .philanthropy])
    }

    // MARK: Task 7, S1 Terms (`S1 Terms.png`, the board's S1 frame)

    private static func termsScreenSource() throws -> String {
        let code = codeOnly(try sourceFile("Tithe/Screens/Redesign/SessionSetupScreen.swift"))
        guard let start = code.range(of: "struct SetupTermsScreen") else { throw SourceScanError.rootNotFound("SetupTermsScreen") }
        return String(code[start.lowerBound...])
    }

    private static func boardContentSource() throws -> String {
        let code = codeOnly(try sourceFile("Tithe/Screens/SessionSetupView.swift"))
        guard let start = code.range(of: "private var boardContent: SetupTermsScreen.Content {"),
              let end = code.range(of: "private func loadStateOnAppear() {", range: start.upperBound..<code.endIndex)
        else { throw SourceScanError.rootNotFound("boardContent") }
        return String(code[start.lowerBound..<end.lowerBound])
    }

    /// Her words: "To %@" (P-123's word) with the resolver's destination, P-118 "End early and %@
    /// moves to %@, by you." on money, P-161 "End early and %@ steps are yours to deliver." on
    /// Fitness, and "Now" for Starts (Q1).
    ///
    /// *** NAMED MUTANT `t7-p118-savings` (the destination argument dropped for "your savings"):
    /// dies on the P-118 row. ***
    func test_s1WordsAreP118P161AndTheResolversDestination() throws {
        typealias M = RedesignSessionLoopMapping
        XCTAssertEqual(M.setupDestinationLine("Chase Savings"), "To Chase Savings")
        XCTAssertEqual(M.setupMoneyConsequence(amount: "$40", destination: "Chase Savings"),
                       "End early and $40 moves to Chase Savings, by you.")
        XCTAssertEqual(M.setupFitnessConsequence(goalType: .steps, target: 8_000),
                       "End early and 8,000 steps are yours to deliver.")
        XCTAssertEqual(M.Copy.setupStartsNow, "Now")
        let content = try Self.boardContentSource()
        XCTAssertTrue(content.contains("DestinationNaming.destination(method: method, causeName: onboardingState.selectedCharity?.name,"))
        XCTAssertTrue(content.contains("? RedesignSessionLoopMapping.Copy.fitnessDestinationFallback"), "Fitness goes to Apple Health")
        XCTAssertFalse(content.contains("redirectLabel"), "a path name is not a destination")
        XCTAssertFalse(content.contains("pathShortLabel"), "a path name is not a destination")
        for line in [M.Copy.setupMoneyConsequenceFormat, M.Copy.setupFitnessConsequenceFormat] {
            XCTAssertFalse(line.lowercased().contains("savings"))
            XCTAssertFalse(line.lowercased().contains("session"))
        }
    }

    /// The board's S1, with her rulings: Starts "Now" and not tappable (Q1), Ends tappable (the
    /// length), Length derived with no chevron; no calendar card or toggle (REVISION item 21) and
    /// no "Recurring"; a Fitness member's hero is the goal and there is no slider (Q3); the red
    /// edge on the app row only; the X top-right; the glass "Start reclaiming" pinned.
    ///
    /// *** NAMED MUTANTS `t7-starts-tappable` (Starts takes `endsAction`) and `t7-fitness-slider`
    /// (`showsSlider: true`): each dies on its own assertion. ***
    func test_s1LayoutFollowsTheBoardAndHerRulings() throws {
        let screen = try Self.termsScreenSource()
        XCTAssertTrue(screen.contains("row(label: content.startsLabel, value: content.startsValue, action: nil)"), "Starts takes no tap")
        XCTAssertTrue(screen.contains("row(label: content.endsLabel, value: content.endsValue, action: endsAction)"))
        XCTAssertTrue(screen.contains("row(label: content.lengthLabel, value: content.lengthValue, action: nil, isDerived: true)"))
        for retired in ["alendar", "Recurring", "recurring", "Repeats"] {
            XCTAssertFalse(screen.contains(retired), "S1 draws no \(retired)")
        }
        XCTAssertEqual(screen.components(separatedBy: "HomeShieldEdge()").count - 1, 1, "the edge marks the app row only")
        XCTAssertTrue(screen.contains("TithePillButton(content.ctaLabel, style: .glass, action: startAction)"))
        XCTAssertTrue(screen.contains(".frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)"), "the X top-right")
        XCTAssertTrue(screen.contains("if content.showsSlider {"))
        let content = try Self.boardContentSource()
        XCTAssertTrue(content.contains("showsSlider: !isFitness,"), "Q3: no slider on Fitness")
        XCTAssertTrue(content.contains("heroUnit: isFitness ? fitnessUnitNoun(fitnessUnit) : nil,"))
        XCTAssertTrue(content.contains("lengthValue: TitheType.fmtDur(durationMinutes * 60),"))
        typealias Metrics = SetupTermsScreen.Metrics
        XCTAssertEqual(Metrics.headerTop, 100)
        XCTAssertEqual(Metrics.gutter, 28)
        XCTAssertEqual(Metrics.rowMinHeight, 56)
        XCTAssertEqual(Metrics.rowRadius, 16)
        XCTAssertEqual(Metrics.rowGap, 6)
        XCTAssertEqual(Metrics.tileSize, 26)
        XCTAssertEqual(Metrics.closeTop, 52)
        XCTAssertEqual(Metrics.closeTrailing, 24)
        XCTAssertEqual(Metrics.ctaBottom, 34)
        XCTAssertEqual(TitheTypography.RedesignTracking.setupStakeFigure, 80 * -0.04, accuracy: 0.0001)
        // Only the redesign flow draws the board; the shipped flow is unchanged.
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        XCTAssertTrue(flow.contains("boardLayout: true,"))
        let shipped = Self.codeOnly(try Self.sourceFile("Tithe/Screens/SetupFlowView.swift"))
        XCTAssertFalse(shipped.contains("boardLayout"))
    }

    /// Q2: the setup screen keeps the member's last app selection under a NEW key
    /// (`setupLastAppSelection`), written beside `blockedAppsData` and read back when the end of an
    /// hour has cleared it. `blockedAppsData` keeps its meaning and `SessionService` is not touched.
    ///
    /// *** NAMED MUTANTS `t7-q2-no-restore` (the fallback read dropped) dies on the restore row;
    /// `t7-q2-no-write` (the board's write dropped) dies on the source assertion. ***
    func test_s1KeepsTheLastAppSelectionUnderItsOwnKey() throws {
        let suite = UserDefaults(suiteName: "test.s1.lastSelection.\(UUID().uuidString)")!
        let live = Data("live".utf8), last = Data("last".utf8)
        XCTAssertNil(SessionSetupView.selectionData(keepsLastSelection: true, defaults: suite))
        suite.set(last, forKey: AppGroup.Keys.setupLastAppSelection)
        XCTAssertEqual(SessionSetupView.selectionData(keepsLastSelection: true, defaults: suite), last,
                       "after an hour cleared the live key, the board opens on the member's last choice")
        XCTAssertNil(SessionSetupView.selectionData(keepsLastSelection: false, defaults: suite), "the shipped layout is unchanged")
        suite.set(live, forKey: AppGroup.Keys.blockedAppsData)
        XCTAssertEqual(SessionSetupView.selectionData(keepsLastSelection: true, defaults: suite), live, "the live key wins")
        XCTAssertNotEqual(AppGroup.Keys.setupLastAppSelection, AppGroup.Keys.blockedAppsData)
        let setup = Self.codeOnly(try Self.sourceFile("Tithe/Screens/SessionSetupView.swift"))
        XCTAssertTrue(setup.contains("Self.persist(selection, keepsLastSelection: boardLayout)"))
        XCTAssertTrue(setup.contains("if let data = Self.selectionData(keepsLastSelection: boardLayout),"))
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        XCTAssertTrue(flow.contains("SessionSetupView.persist(newSelection, keepsLastSelection: true)"))
        for engine in ["Tithe/Services/SessionService.swift", "Tithe/Services/ShieldEnforcementService.swift"] {
            XCTAssertFalse(try Self.sourceFile(engine).contains("setupLastAppSelection"), "\(engine) never reads the setup's key")
        }
    }

    /// Final fix wave (review, Minor): ONE writer of the kept selection. S1's `persistSelection`
    /// and the review picker's `onChange` both go through `SessionSetupView.persist`; neither file
    /// writes either key by hand.
    ///
    /// *** NAMED MUTANT `ff4-keep-dropped` (the helper's last-choice write removed): dies on the
    /// keeps row. ***
    func test_finalFix_oneWriterForTheKeptSelection() throws {
        // The encoding's byte order is not stable across calls, so the rows compare the two keys
        // one call wrote, not a second encoding.
        let selection = FamilyActivitySelection()
        let keeps = UserDefaults(suiteName: "test.ff4.keeps.\(UUID().uuidString)")!
        SessionSetupView.persist(selection, keepsLastSelection: true, defaults: keeps)
        let live = try XCTUnwrap(keeps.data(forKey: AppGroup.Keys.blockedAppsData))
        XCTAssertEqual(keeps.data(forKey: AppGroup.Keys.setupLastAppSelection), live, "the board keeps the last choice")
        let shipped = UserDefaults(suiteName: "test.ff4.shipped.\(UUID().uuidString)")!
        SessionSetupView.persist(selection, keepsLastSelection: false, defaults: shipped)
        XCTAssertNotNil(shipped.data(forKey: AppGroup.Keys.blockedAppsData))
        XCTAssertNil(shipped.data(forKey: AppGroup.Keys.setupLastAppSelection), "the shipped layout keeps nothing")
        for path in ["Tithe/Screens/SessionSetupView.swift", "Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"] {
            let code = Self.codeOnly(try Self.sourceFile(path))
            let helper = path.hasSuffix("SessionSetupView.swift") ? 1 : 0
            for key in ["AppGroup.Keys.setupLastAppSelection", "AppGroup.Keys.blockedAppsData"] {
                XCTAssertEqual(code.components(separatedBy: ".set(encoded, forKey: \(key))").count - 1, helper,
                               "\(path): \(key) is written once, in the helper, and nowhere else")
            }
        }
    }

    // MARK: Task 8, S1h Health (`S1h Health.png`, the board's S1h frame)

    /// P-119 and P-120, the glass "Connect Apple Health" (the existing words), the quiet "Not now",
    /// the existing denied line; no device mock. A parameter, so onboarding's Health step and every
    /// fixture route draw exactly what they drew.
    ///
    /// *** NAMED MUTANTS `t8-onboarding-leak` (the variant drawn whenever the step is Health) dies on
    /// the condition assertion; `t8-old-headline` (S1h draws `step3Headline`) dies on the headline
    /// assertion. ***
    func test_s1hIsTheSessionVariantOfTheHealthStep() throws {
        XCTAssertEqual(PermissionsScreen.Copy.sessionHealthHeadline, "Fitness reads from Apple Health.")
        XCTAssertEqual(PermissionsScreen.Copy.sessionHealthSub,
                       "Only needed when your time goes to Fitness. Future and Philanthropy work without it.")
        XCTAssertEqual(PermissionsScreen.Copy.step3Headline, "Earn the unlock through movement.", "onboarding's words are unchanged")
        let code = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/PermissionsScreen.swift"))
        XCTAssertTrue(code.contains("var sessionVariant: Bool = false"))
        XCTAssertTrue(code.contains("if sessionVariant && step == .health {"))
        let variant = try XCTUnwrap(code.range(of: "private var sessionHealthBody: some View {").flatMap { start in
            code.range(of: "enum SessionHealthMetrics", range: start.upperBound..<code.endIndex).map { String(code[start.upperBound..<$0.lowerBound]) }
        })
        XCTAssertTrue(variant.contains("Text(Copy.sessionHealthHeadline)"))
        XCTAssertTrue(variant.contains("Text(Copy.sessionHealthSub)"))
        XCTAssertTrue(variant.contains("if let deniedLine = state.deniedLine {"), "the existing denied line")
        XCTAssertTrue(variant.contains("TithePillButton(Copy.step3CTA, style: .glass,"))
        XCTAssertTrue(variant.contains("style: .quietTone"))
        XCTAssertFalse(variant.contains("deviceMock"), "no device mock")
        XCTAssertFalse(variant.contains("step3Headline"))
        XCTAssertEqual(PermissionsScreen.SessionHealthMetrics.contentTop, 150)
        XCTAssertEqual(PermissionsScreen.SessionHealthMetrics.gutter, 28)
        // Only the two setup gates ask for it.
        let setup = Self.codeOnly(try Self.sourceFile("Tithe/Screens/SessionSetupView.swift"))
        XCTAssertTrue(setup.contains("sessionVariant: boardLayout"))
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        XCTAssertTrue(flow.contains("sessionVariant: true"))
        for untouched in ["Tithe/Screens/SetupFlowView.swift", "Tithe/Screens/Redesign/Integration/RedesignPermissionsFlow.swift",
                          "Tithe/Debug/DebugScreenRouter.swift"] {
            XCTAssertFalse(try Self.sourceFile(untouched).contains("sessionVariant"), "\(untouched) draws onboarding's step")
        }
    }

    // MARK: A2 fix round (review at 92f41438)

    /// Item 1 (Important): opening S1 writes nothing. The restore fills `activitySelection` and is
    /// marked, so its `onChange` echo persists nothing; `blockedAppsData` is written by a real
    /// picker change or at "Start reclaiming", before `onContinue()` (S3's commit reads it).
    ///
    /// *** NAMED MUTANT `f1-restore-persists` (the echo guard removed, so the restore's echo
    /// persists): dies on the source assertion. ***
    func test_a2fix_openingS1WritesNoSelection() throws {
        XCTAssertTrue(SessionSetupView.isRestoreEcho(FamilyActivitySelection(), restored: FamilyActivitySelection()))
        XCTAssertFalse(SessionSetupView.isRestoreEcho(FamilyActivitySelection(), restored: nil), "a picker change persists")
        let setup = Self.codeOnly(try Self.sourceFile("Tithe/Screens/SessionSetupView.swift"))
        let change = try XCTUnwrap(setup.range(of: ".onChange(of: activitySelection) { _, newSelection in").map { String(setup[$0.upperBound...].prefix(300)) })
        XCTAssertTrue(change.contains("if Self.isRestoreEcho(newSelection, restored: restoredSelection) {\n                restoredSelection = nil\n                return\n            }"))
        XCTAssertTrue(setup.contains("restoredSelection = saved\n            activitySelection = saved"), "marked before it is set")
        let start = try XCTUnwrap(setup.range(of: "if let onContinue {").map { String(setup[$0.upperBound...].prefix(400)) })
        let persist = try XCTUnwrap(start.range(of: "if boardLayout { persistSelection(activitySelection) }"))
        let proceed = try XCTUnwrap(start.range(of: "onContinue()"))
        XCTAssertLessThan(persist.lowerBound, proceed.lowerBound, "written before S3 reads it")
        XCTAssertEqual(setup.components(separatedBy: "persistSelection(").count - 1, 3,
                       "the declaration, the picker change and the start; nothing else writes the selection")
    }

    /// Item 2 (Important): a cancelled drag (no `onEnded`) cannot leave a stale "began at top".
    ///
    /// *** NAMED MUTANT `f2-stale-top` (the zero-translation re-read dropped): dies on the first row. ***
    func test_a2fix_theSwipeReReadsTheTopAtEveryTouchDown() {
        XCTAssertFalse(ShieldScreen.beganAtTop(previous: true, translation: .zero, isAtTopNow: false),
                       "a new drag after a cancelled one reads the top afresh")
        XCTAssertTrue(ShieldScreen.beganAtTop(previous: false, translation: .zero, isAtTopNow: true))
        XCTAssertTrue(ShieldScreen.beganAtTop(previous: true, translation: CGSize(width: 0, height: 80), isAtTopNow: false),
                      "mid-drag the answer holds")
        XCTAssertFalse(ShieldScreen.beganAtTop(previous: false, translation: CGSize(width: 0, height: 80), isAtTopNow: true))
        XCTAssertTrue(ShieldScreen.beganAtTop(previous: nil, translation: CGSize(width: 0, height: 5), isAtTopNow: true))
    }

    /// Item 3 (Important, controller ruling): with savings off, a member whose path is Future (or
    /// not yet chosen) goes through S2 before S3, and S2 offers no Future panel, so none is marked
    /// current until one is picked.
    ///
    /// *** NAMED MUTANT `f3-skips-chooser` (`mustChoosePathFirst` ignores `savingsEnabled`): dies here. ***
    @MainActor
    func test_a2fix_savingsOffFutureRoutesThroughS2() throws {
        XCTAssertTrue(RedesignSetupFlow.mustChoosePathFirst(method: .future, savingsEnabled: false))
        XCTAssertTrue(RedesignSetupFlow.mustChoosePathFirst(method: nil, savingsEnabled: false), "nil is drawn as Future")
        XCTAssertFalse(RedesignSetupFlow.mustChoosePathFirst(method: .future, savingsEnabled: true))
        XCTAssertFalse(RedesignSetupFlow.mustChoosePathFirst(method: .wellbeing, savingsEnabled: false))
        // DATED CORRECTION 2026-10-01 (register section T addendum 55): `.cause` is exempt from the
        // savings rule only while Philanthropy is on; `test_storedCauseRoutesThroughS2WhilePhilanthropyIsComingSoon`
        // holds the coming-soon rule.
        XCTAssertFalse(RedesignSetupFlow.mustChoosePathFirst(method: .cause, savingsEnabled: false, philanthropyAvailable: true))
        XCTAssertFalse(RedesignPathMapping.offeredPaths(savingsEnabled: false).contains(.future),
                       "S2 draws no Future panel, so no panel is current")
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        let terms = try XCTUnwrap(flow.range(of: "private func continueFromTerms() {").map { String(flow[$0.upperBound...].prefix(500)) })
        XCTAssertTrue(terms.contains("savingsEnabled: LaunchConfigService.shared.savingsEnabled"))
        XCTAssertTrue(terms.contains("choosingPathBeforeReview = true\n            flow.advance()"))
        let pick = try XCTUnwrap(flow.range(of: "pickAction: { path in").map { String(flow[$0.upperBound...].prefix(900)) })
        XCTAssertTrue(pick.contains("if choosingPathBeforeReview {\n                            choosingPathBeforeReview = false\n                            flow.advance()"),
                      "reached from Start, a pick goes on to S3")
    }

    /// Register section T addendum 55. A member who still holds `.cause` goes through S2 before S3,
    /// where Philanthropy is Coming soon and nothing is marked current; a pick writes a live path.
    ///
    /// *** NAMED MUTANT `s1-cause-skips-s2` (`mustChoosePathFirst` ignores Philanthropy): dies here. ***
    @MainActor
    func test_storedCauseRoutesThroughS2WhilePhilanthropyIsComingSoon() throws {
        XCTAssertTrue(RedesignSetupFlow.mustChoosePathFirst(method: .cause, savingsEnabled: true))
        XCTAssertTrue(RedesignSetupFlow.mustChoosePathFirst(method: .cause, savingsEnabled: false))
        XCTAssertFalse(RedesignSetupFlow.mustChoosePathFirst(method: .cause, savingsEnabled: true, philanthropyAvailable: true))
        XCTAssertFalse(RedesignSetupFlow.mustChoosePathFirst(method: .wellbeing, savingsEnabled: true))
        XCTAssertFalse(RedesignSetupFlow.mustChoosePathFirst(method: .future, savingsEnabled: true))
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        XCTAssertTrue(flow.contains("|| LaunchAvailability.isComingSoon(method, philanthropyAvailable: philanthropyAvailable)"))
    }

    /// Item 4: S2's Future line is the resolver's (the linked account, else the member's own name,
    /// else "your financial future"), not "Savings account".
    ///
    /// *** NAMED MUTANT `f4-s3-fallback` (the Future line back to a fixed "Savings account"): dies here. ***
    func test_a2fix_s2FutureLineIsTheResolvers() {
        typealias M = RedesignSessionLoopMapping
        XCTAssertEqual(M.pathDestinations(linkedDestinationName: nil, memberDestinationName: nil, goalType: nil, goalTarget: 0,
                                          charityName: nil)[.future], "your financial future")
        XCTAssertEqual(M.pathDestinations(linkedDestinationName: nil, memberDestinationName: "My brokerage", goalType: nil,
                                          goalTarget: 0, charityName: nil)[.future], "My brokerage")
        XCTAssertEqual(M.pathDestinations(linkedDestinationName: "Chase Savings", memberDestinationName: "My brokerage",
                                          goalType: nil, goalTarget: 0, charityName: nil)[.future], "Chase Savings")
    }

    /// Items 5, 6 and 7 (Minor): the fixture route's mask leaves the column working; a refusal line
    /// clears on any step change; S1 and S3 state one count, apps + categories (what
    /// `ShieldEnforcementService` shields; web domains are not).
    ///
    /// *** NAMED MUTANTS `f6-notice-sticks` (the step-change clear removed) and `f7-web-domains`
    /// (S3's count adds web domains again): each dies on its own assertion. ***
    @MainActor
    func test_a2fix_maskNoticeAndOneCount() throws {
        let screen = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        XCTAssertFalse(screen.contains("stepAsideAction == nil ? .none"), "`.none` disables the column's own gestures")
        let flow = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        XCTAssertTrue(flow.contains(".onChange(of: flow.step) { _, _ in refusalNotice = nil }"))
        XCTAssertTrue(flow.contains("return BlockedApps.shieldedCount(saved)"))
        XCTAssertFalse(flow.contains("webDomainTokens"))
        let peripherals = Self.codeOnly(try Self.sourceFile("Tithe/Screens/SessionSetupPeripherals.swift"))
        XCTAssertTrue(peripherals.contains("let count = BlockedApps.shieldedCount(activitySelection)"))
        let suite = UserDefaults(suiteName: "test.a2fix.count.\(UUID().uuidString)")!
        let selection = FamilyActivitySelection()
        suite.set(try JSONEncoder().encode(selection), forKey: AppGroup.Keys.blockedAppsData)
        XCTAssertEqual(RedesignSetupFlow.shieldedCount(defaults: suite), BlockedApps.shieldedCount(selection),
                       "the same selection reads the same count on S1 and S3")
    }

    /// Step 3 final fix wave (review, Important): S5 (and H3) state the same count S1 and S3 do.
    /// `HomeView.activeAppCount` feeds both, and read `applicationTokens` alone.
    ///
    /// *** NAMED MUTANT `ff2-apps-only` (`activeAppCount` back to `selection.applicationTokens.count`):
    /// dies here. ***
    func test_finalFix_s5CountsWhatS1AndS3Count() throws {
        let home = Self.codeOnly(try Self.sourceFile("Tithe/Screens/Home/HomeView.swift"))
        let body = try XCTUnwrap(home.range(of: "private var activeAppCount: Int? {").map { String(home[$0.upperBound...].prefix(300)) })
        XCTAssertTrue(body.contains("let count = BlockedApps.shieldedCount(selection)"), "apps + categories, the one count")
        XCTAssertFalse(body.contains("applicationTokens"), "apps alone undercounts a category pick")
        XCTAssertTrue(home.contains("return activeAppCount"), "S5's cover count reads activeAppCount")
    }
}
