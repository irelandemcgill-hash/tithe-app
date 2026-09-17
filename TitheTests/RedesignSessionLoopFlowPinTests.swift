import XCTest
import SwiftUI
@testable import Tithe

/// Part 2 plan 5, Task 2. Pins on the seams: the money gate is a pass-through of the shipped
/// call (ruling L2), the redesign flow files name no money symbol, the terminal switches are
/// exhaustive, ruling L9's two predicates, the fitness and confirmation variant rules (L8, L11),
/// the extracted shipped bodies, and every seed node resolving to a phase the seam knows.
final class RedesignSessionLoopFlowPinTests: XCTestCase {

    private static func repositoryFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while !FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
            let parent = directory.deletingLastPathComponent()
            guard parent.path != directory.path else { throw NSError(domain: "pin", code: 1) }
            directory = parent
        }
        return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
    }

    private static func codeOnly(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false).map { line -> String in
            let s = String(line)
            if let r = s.range(of: "//") { return String(s[s.startIndex..<r.lowerBound]) }
            return s
        }.joined(separator: "\n")
    }

    private static let flowFiles = [
        "Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift",
        "Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift",
        "Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift",
        "Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift",
        "Tithe/Screens/Redesign/Integration/RedesignExitChain.swift",
        "Tithe/Debug/SessionSeed.swift",
    ]

    // MARK: - Ruling L2: the money gate is a pass-through

    func test_theMoneyGateMoveActionMakesExactlyTheShippedCallAndNothingElse() throws {
        let code = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignExitChain.swift"))
        XCTAssertEqual(code.components(separatedBy: "confirmTitheAndExit()").count - 1, 1,
                       "one call, inside `moveAction`, the same call `ExitConfirmView.swift:125` makes")
        guard let move = code.range(of: "moveAction: {"), let goBack = code.range(of: "goBackAction:", range: move.upperBound..<code.endIndex) else {
            return XCTFail("moveAction / goBackAction not found")
        }
        let body = String(code[move.upperBound..<goBack.lowerBound])
        let serviceCalls = body.components(separatedBy: "sessionService.").dropFirst().map { $0.prefix { $0.isLetter || $0 == "_" } }
        XCTAssertEqual(serviceCalls.map(String.init), ["confirmTitheAndExit"], "no second engine call rides on the money gate")
        XCTAssertFalse(body.contains("consequenceService"), "the redesign gate never reaches the consequence service directly")
        XCTAssertTrue(code.contains("goBackAction: { sessionService.reapplyShields() }"), "Go back is the shipped resume (`ExitConfirmView.swift:138`)")
    }

    func test_theFlowFilesNameNoMoneyPathSymbolBeyondTheShippedEntryPoints() throws {
        let banned = ["Dwolla", "Plaid", "StoreKit", "SettlementService", "DonationService", "consequenceService.trigger",
                      "triggerSavings", "triggerCharity", "settle(", "donateURL"]
        for file in Self.flowFiles {
            let code = Self.codeOnly(try Self.repositoryFile(file))
            for symbol in banned {
                XCTAssertFalse(code.contains(symbol), "\(file) names \(symbol)")
            }
        }
        // The only consequence-service lines on the lane are the shipped acknowledgment and the
        // outcome the cover already publishes.
        let chain = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignExitChain.swift"))
        let consequenceUses = chain.components(separatedBy: "consequenceService").count - 1
        XCTAssertLessThanOrEqual(consequenceUses, 3, "parameter, pass-through to `acknowledge`, nothing more")
        XCTAssertTrue(chain.contains("ConsequenceConfirmationView.acknowledge(consequenceService: consequenceService, sessionService: sessionService)"))
    }

    func test_sessionServiceMentionsTheSeedOnlyInsideItsDebugBlock() throws {
        let lines = try Self.repositoryFile("Tithe/Services/SessionService.swift").components(separatedBy: "\n")
        var depth: [Bool] = []   // true = a `#if DEBUG` frame
        var offenders: [Int] = []
        for (i, raw) in lines.enumerated() {
            let l = raw.trimmingCharacters(in: .whitespaces)
            if l.hasPrefix("#if ") { depth.append(l.contains("DEBUG")) }
            else if l.hasPrefix("#endif") { _ = depth.popLast() }
            else if l.contains("SessionSeed"), !depth.contains(true) { offenders.append(i + 1) }
        }
        XCTAssertEqual(offenders, [], "SessionSeed reached outside #if DEBUG at lines \(offenders)")
        XCTAssertGreaterThan(lines.filter { $0.contains("SessionSeed") }.count, 0, "sweep guard: the seam reads the seed")
    }

    // MARK: - Exhaustive switches (a `default:` would hide a new phase)

    func test_theTerminalFlowAndTheFlaggedExitChainSwitchExhaustively() throws {
        let terminal = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift"))
        let shield = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift"))
        XCTAssertFalse(terminal.contains("default:"))
        XCTAssertFalse(shield.contains("default:"))
        let phases = ["idle", "setup", "active", "earlyExitUnlock", "earlyExitPending", "earlyExitConfirm", "earlyExit",
                      "fitnessExitDecision", "completed", "fitnessConsequenceActive", "fitnessConsequenceCompleted", "fitnessConsequenceExpired"]
        for phase in phases {
            XCTAssertTrue(terminal.contains(".\(phase)"), "RedesignTerminalFlow names .\(phase)")
            XCTAssertTrue(shield.contains(".\(phase)"), "RedesignShieldFlow names .\(phase)")
        }
        let app = Self.codeOnly(try Self.repositoryFile("Tithe/TitheApp.swift"))
        guard let flagged = app.range(of: "RedesignExitChain.unlock(sessionService: sessionService)") else { return XCTFail("flagged exit chain missing") }
        let window = String(app[flagged.lowerBound..<app.index(flagged.upperBound, offsetBy: 900)])
        XCTAssertFalse(window.contains("default:"))
    }

    // MARK: - Ruling L9

    func test_aMoneyEarlyExitPresentsNoCoverAndReturnsToIdleWhileEveryOtherTerminalPresents() {
        for method in [TitheMethod.future, .cause] {
            XCTAssertTrue(RedesignTerminalFlow.autoReturnsToIdle(phase: .earlyExit, method: method), "\(method)")
            XCTAssertFalse(RedesignTerminalFlow.presentsCover(phase: .earlyExit, method: method), "\(method)")
        }
        XCTAssertTrue(RedesignTerminalFlow.autoReturnsToIdle(phase: .earlyExit, method: nil), "a nil method is a money member, as the shipped receipt guard treats it")
        XCTAssertFalse(RedesignTerminalFlow.autoReturnsToIdle(phase: .earlyExit, method: .wellbeing))
        XCTAssertTrue(RedesignTerminalFlow.presentsCover(phase: .earlyExit, method: .wellbeing))
        for phase in [SessionPhase.completed, .fitnessConsequenceCompleted, .fitnessConsequenceExpired] {
            XCTAssertTrue(RedesignTerminalFlow.presentsCover(phase: phase, method: .future), "\(phase)")
            XCTAssertFalse(RedesignTerminalFlow.autoReturnsToIdle(phase: phase, method: .future), "\(phase)")
        }
        for phase in [SessionPhase.idle, .setup, .active(scheduledEnd: Date()), .earlyExitUnlock, .earlyExitPending, .earlyExitConfirm,
                      .fitnessExitDecision, .fitnessConsequenceActive(scheduledEnd: Date())] {
            XCTAssertFalse(RedesignTerminalFlow.presentsCover(phase: phase, method: .future), "\(phase)")
            XCTAssertFalse(RedesignTerminalFlow.autoReturnsToIdle(phase: phase, method: .future), "\(phase)")
        }
    }

    // MARK: - Must-fix 17: the L9 refresh race — Home refreshes when the consequence is confirmed

    func test_homeRefreshesExactlyWhenTheConsequenceIsConfirmed() {
        XCTAssertTrue(RedesignTerminalFlow.refreshesHome(consequencePhase: .confirmed(.owed)))
        XCTAssertTrue(RedesignTerminalFlow.refreshesHome(consequencePhase: .confirmed(.completed)))
        XCTAssertFalse(RedesignTerminalFlow.refreshesHome(consequencePhase: .idle))
        XCTAssertFalse(RedesignTerminalFlow.refreshesHome(consequencePhase: .executing))
        XCTAssertFalse(RedesignTerminalFlow.refreshesHome(consequencePhase: .awaitingDonation))
        XCTAssertFalse(RedesignTerminalFlow.refreshesHome(consequencePhase: .confirmingSavings))
    }

    func test_homeObservesTheConsequencePhaseUnderTheFlagOnly() throws {
        let source = try RedesignSourceScan.sourceFile("Tithe/Screens/Home/HomeView.swift")
        let code = RedesignSourceScan.codeOnly(source)
        XCTAssertTrue(code.contains(".onChange(of: consequenceService.consequencePhase)"), "Home observes the published phase")
        XCTAssertTrue(code.contains("RedesignTerminalFlow.refreshesHome(consequencePhase:"), "the decision is the predicate, not an inline case")
        // Both sites live inside a flag block: the declaration and the observer each sit between an
        // `#if REDESIGN_ENABLED` and its `#else`.
        for needle in ["@EnvironmentObject var consequenceService: ConsequenceService", ".onChange(of: consequenceService.consequencePhase)"] {
            guard let idx = code.range(of: needle)?.lowerBound else {
                XCTFail("missing: \(needle)")
                return
            }
            let before = code[..<idx]
            guard let lastIf = before.range(of: "#if REDESIGN_ENABLED", options: .backwards)?.lowerBound else {
                XCTFail("missing: #if REDESIGN_ENABLED before \(needle)")
                return
            }
            let lastEnd = before.range(of: "#endif", options: .backwards)?.lowerBound ?? before.startIndex
            XCTAssertTrue(lastIf > lastEnd, "\(needle) sits inside a REDESIGN_ENABLED block")
        }
    }

    // MARK: - Rulings L6, L8, L11: which variants keep the shipped view

    func test_theShieldFlowKeepsTheShippedViewOnlyForTheEarnBackLock() {
        XCTAssertTrue(RedesignShieldFlow.keepsShippedView(phase: .fitnessConsequenceActive(scheduledEnd: Date())))
        XCTAssertFalse(RedesignShieldFlow.keepsShippedView(phase: .active(scheduledEnd: Date())))
        XCTAssertFalse(RedesignShieldFlow.keepsShippedView(phase: .earlyExitUnlock))
    }

    func test_theFitnessNodeShowsForAFirstBreakOnly() {
        XCTAssertTrue(RedesignExitChain.showsFitnessNode(isRepeatBreak: false, isDischarged: false))
        XCTAssertFalse(RedesignExitChain.showsFitnessNode(isRepeatBreak: true, isDischarged: false))
        XCTAssertFalse(RedesignExitChain.showsFitnessNode(isRepeatBreak: false, isDischarged: true))
        XCTAssertFalse(RedesignExitChain.showsFitnessNode(isRepeatBreak: true, isDischarged: true))
    }

    func test_theConfirmationNodeAppliesToAFutureOwedAndACauseCompletedOnly() {
        XCTAssertTrue(RedesignExitChain.consequenceNodeApplies(method: .future, outcome: .owed))
        XCTAssertTrue(RedesignExitChain.consequenceNodeApplies(method: .cause, outcome: .completed))
        XCTAssertFalse(RedesignExitChain.consequenceNodeApplies(method: .cause, outcome: .owed))
        XCTAssertFalse(RedesignExitChain.consequenceNodeApplies(method: .future, outcome: .completed))
        XCTAssertFalse(RedesignExitChain.consequenceNodeApplies(method: .wellbeing, outcome: .completed))
        XCTAssertFalse(RedesignExitChain.consequenceNodeApplies(method: nil, outcome: .owed))
        for outcome in [ConsequenceOutcome.expired, .pending] {
            XCTAssertFalse(RedesignExitChain.consequenceNodeApplies(method: .future, outcome: outcome))
            XCTAssertFalse(RedesignExitChain.consequenceNodeApplies(method: .cause, outcome: outcome))
        }
    }

    // MARK: - The two extractions keep their shipped bodies

    func test_theExtractedShippedBodiesAreUnchanged() throws {
        let setup = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/SetupFlowView.swift"))
        XCTAssertTrue(setup.contains("static func commitAndStartSession(sessionService: SessionService)"))
        XCTAssertTrue(setup.contains("let duration = SessionPreferencesStore().loadDuration() ?? sessionService.durationMinutes"))
        XCTAssertTrue(setup.contains("AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData)"))
        XCTAssertEqual(setup.components(separatedBy: "sessionService.startSession(durationMinutes: duration, activitySelection: activitySelection)").count - 1, 1)
        let confirm = Self.codeOnly(try Self.repositoryFile("Tithe/Views/ConsequenceConfirmationView.swift"))
        XCTAssertTrue(confirm.contains("static func acknowledge(consequenceService: ConsequenceService, sessionService: SessionService)"))
        XCTAssertTrue(confirm.contains("guard case .confirmed = consequenceService.consequencePhase else { return }"))
        XCTAssertEqual(confirm.components(separatedBy: "consequenceService.resetForNewSession()").count - 1, 1)
        XCTAssertEqual(confirm.components(separatedBy: "sessionService.returnToIdle()").count - 1, 1)
    }

    // MARK: - F-20 / FD-107: the review states the goal the member just chose

    /// The build-29 device pass: every FIRST Fitness review said "0 goal". `reviewCells` read
    /// `AppGroup.Keys.fitnessGoalType` and `fitnessGoalTarget`, which `ConsequenceRecord.persist`
    /// writes at session START — one step AFTER the review — so before a first session the keys
    /// are empty (nil type, 0 target) and on every later one they hold the PREVIOUS session's
    /// goal. The writer is correct and untouched; the review's SOURCE is the defect.
    func test_theReviewStatesTheGoalTheMemberJustChoseAndFallsBackToTheAppGroupOnlyWithoutOne() throws {
        let defaults = UserDefaults(suiteName: "tithe.tests.reviewGoal.\(UUID().uuidString)")!

        // Empty App Group, a goal chosen on the terms step: the review names it.
        let chosen = RedesignSetupFlow.reviewGoal(method: .wellbeing, chosenGoal: (.steps, 5_000), defaults: defaults)
        XCTAssertEqual(chosen.type, .steps)
        XCTAssertEqual(chosen.target, 5_000)
        XCTAssertEqual(Self.titheCell(method: .wellbeing, goal: chosen), "5,000 steps")
        // What the same empty defaults produced at BASE, and what F-20 reported on the device.
        XCTAssertEqual(LedgerNarrative.movementPhrase(goalType: nil, amount: 0), "0 goal")

        // No chosen goal — a review reached without the terms step — still reads the App Group.
        defaults.set("exerciseMinutes", forKey: AppGroup.Keys.fitnessGoalType)
        defaults.set(45.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        let fallback = RedesignSetupFlow.reviewGoal(method: .wellbeing, chosenGoal: nil, defaults: defaults)
        XCTAssertEqual(fallback.type, .exerciseMinutes)
        XCTAssertEqual(fallback.target, 45)
        XCTAssertEqual(Self.titheCell(method: .wellbeing, goal: fallback), "45 min")

        // Call sites (R-3-F3): the terms step hands the goal forward, the review reads the model,
        // and the flow file makes exactly one App Group goal read — `reviewGoal`'s fallback.
        let flow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        XCTAssertTrue(flow.contains("onGoalChosen: { flow.chosenGoal = ($0, $1) }"), "the terms step hands its choice to the model")
        XCTAssertTrue(flow.contains("chosenGoal: flow.chosenGoal"), "the review reads the model, not the App Group")
        XCTAssertEqual(flow.components(separatedBy: "AppGroup.Keys.fitnessGoalType").count - 1, 1,
                       "one App Group goal read on the flow, inside `reviewGoal`'s fallback")

        // The shipped route is unchanged: the hand-off sits BEFORE the `onContinue` branch, and
        // that branch still starts the session itself.
        let setup = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/SessionSetupView.swift"))
        XCTAssertTrue(setup.contains(Self.beginSessionTail), "beginSession's tail is the shipped branch with the hand-off ahead of it")
    }

    /// Gap Audit item 5: a goal chosen, then the path changed on the way to the review. Neither
    /// the stale choice nor the App Group reaches a money review — it states the dollar amount.
    func test_theReviewReadsAFitnessGoalOnlyOnTheFitnessPath() {
        let defaults = UserDefaults(suiteName: "tithe.tests.reviewGoal.method.\(UUID().uuidString)")!
        defaults.set("steps", forKey: AppGroup.Keys.fitnessGoalType)
        defaults.set(1_500.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        for method in [TitheMethod.future, .cause] {
            let goal = RedesignSetupFlow.reviewGoal(method: method, chosenGoal: (.steps, 5_000), defaults: defaults)
            XCTAssertNil(goal.type, "\(method)")
            XCTAssertEqual(goal.target, 0, "\(method)")
            XCTAssertEqual(Self.titheCell(method: method, goal: goal), "$25", "\(method)")
        }
        let unset = RedesignSetupFlow.reviewGoal(method: nil, chosenGoal: (.steps, 5_000), defaults: defaults)
        XCTAssertNil(unset.type)
        XCTAssertEqual(unset.target, 0)
        XCTAssertEqual(Self.titheCell(method: nil, goal: unset), "$25")
    }

    /// The TITHE row as the review draws it, through the shipped mapping.
    private static func titheCell(method: TitheMethod?, goal: (type: FitnessGoalType?, target: Double)) -> String? {
        RedesignSessionLoopMapping.reviewCells(
            start: Date(), durationMinutes: 120, shieldedCount: 1, method: method, amount: 25,
            fitnessTarget: goal.target, goalType: goal.type
        ).first { $0.key == RedesignSessionLoopMapping.Copy.reviewKeyTithe }?.value
    }

    private static let beginSessionTail = """
        if isFitness {
            onGoalChosen?(fitnessUnit, currentFitnessTarget(for: fitnessUnit))
        }

        if let onContinue {
            onContinue()
        } else {
            sessionService.startSession(durationMinutes: durationMinutes, activitySelection: activitySelection)
            dismiss()
        }
"""

    // MARK: - Seeds (ruling L12)

    func test_everySeedNodeResolvesToAPhaseTheSeamKnowsAndTheThreeSetupSteps() throws {
        let known = ["setup", "active", "earlyExitUnlock", "earlyExitPending", "earlyExitConfirm", "earlyExit", "sessionComplete",
                     "fitnessExitDecision", "fitnessConsequenceActive", "fitnessConsequenceCompleted", "fitnessConsequenceExpired", "idle"]
        XCTAssertEqual(SessionSeed.nodes.count, 13, "the fourteen in-app nodes less sessionSetupDark, which has no route")
        let seam = Self.codeOnly(try Self.repositoryFile("Tithe/Services/SessionService.swift"))
        for node in SessionSeed.nodes {
            let values = SessionSeed.values(for: node)
            XCTAssertTrue(known.contains(values.phase), "\(node) -> \(values.phase)")
            XCTAssertTrue(values.phase == "setup" || values.phase == "idle" || seam.contains("case \"\(values.phase)\":"), "\(node): the seam handles \(values.phase)")
            XCTAssertNotNil(SessionSeed.node(arguments: ["-titheSeedSession", node]))
        }
        XCTAssertNil(SessionSeed.node(arguments: ["-titheSeedSession", "sessionSetupDark"]))
        XCTAssertEqual(SessionSeed.setupStep(for: "sessionSetup"), 0)
        XCTAssertEqual(SessionSeed.setupStep(for: "commitPaths"), 1)
        XCTAssertEqual(SessionSeed.setupStep(for: "commitReview"), 2)
        XCTAssertEqual(SessionSeed.shieldedCount(arguments: ["-titheSeedSessionShieldedCount", "14"]), 14)
        XCTAssertNil(SessionSeed.shieldedCount(arguments: ["-titheSeedSessionShieldedCount", "x"]))
        XCTAssertTrue(SessionSeed.forcesConsequenceConfirm(arguments: ["-titheSeedSession", "conseqConfirm"]))
        XCTAssertFalse(SessionSeed.forcesConsequenceConfirm(arguments: ["-titheSeedSession", "exitConfirm"]))
    }

    func test_theSeededShieldValuesReproduceTheFixtureClockAndTheMarkupProgress() {
        let v = SessionSeed.values(for: "sessionActive")
        XCTAssertEqual(RedesignSessionLoopMapping.clockLabel(remainingSeconds: v.remainingSeconds), ScreenFixtures.shieldClockLabel)
        XCTAssertEqual(RedesignSessionLoopMapping.progress(elapsedSeconds: v.elapsedSeconds, totalSeconds: v.durationMinutes * 60),
                       TitheShieldDial<EmptyView>.Metrics.defaultProgress, accuracy: 0.0001)
        let u = SessionSeed.values(for: "commitUnlock")
        XCTAssertEqual(RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: u.elapsedSeconds, durationMinutes: u.durationMinutes),
                       .init(reclaimed: ScreenFixtures.commitUnlockReclaimedLabel, month: ScreenFixtures.commitUnlockMonthLabel, year: ScreenFixtures.commitUnlockYearLabel))
        XCTAssertEqual(RedesignSessionLoopMapping.reviewHeadline(durationMinutes: SessionSeed.values(for: "commitReview").durationMinutes), CommitReviewScreen.Copy.headline)
    }
}
