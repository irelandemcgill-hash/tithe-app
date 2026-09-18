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
    func test_theReviewStatesTheGoalTheMemberJustChose() throws {
        // A goal chosen on the terms step: the review names it.
        let chosen = RedesignSetupFlow.reviewGoal(method: .wellbeing, chosenGoal: (.steps, 5_000))
        XCTAssertEqual(chosen.type, .steps)
        XCTAssertEqual(chosen.target, 5_000)
        XCTAssertEqual(Self.titheCell(method: .wellbeing, goal: chosen), "5,000 steps")
        // What an unset goal produced at BASE, and what F-20 reported on the device.
        XCTAssertEqual(LedgerNarrative.movementPhrase(goalType: nil, amount: 0), "0 goal")

        // Call sites (R-3-F3): the terms step hands the goal forward, the review reads the model,
        // and the flow names the session-record keys NOWHERE (ruling S-4).
        let flow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        XCTAssertTrue(flow.contains("onGoalChosen: { flow.chosenGoal = ($0, $1) }"), "the terms step hands its choice to the model")
        XCTAssertTrue(flow.contains("chosenGoal: flow.chosenGoal"), "the review reads the model, not a store")
        XCTAssertFalse(flow.contains("AppGroup.Keys.fitnessGoalType"), "the review never reads the session record's goal type")
        XCTAssertFalse(flow.contains("fitnessProgressSnapshot"), "the review never reads the session record's target")

        // The shipped route is unchanged: the hand-off sits BEFORE the `onContinue` branch, and
        // that branch still starts the session itself.
        let setup = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/SessionSetupView.swift"))
        XCTAssertTrue(setup.contains(Self.beginSessionTail), "beginSession's tail is the shipped branch with the hand-off ahead of it")
    }

    /// Gap Audit item 5: a goal chosen, then the path changed on the way to the review. Neither
    /// the stale choice nor the App Group reaches a money review — it states the dollar amount.
    func test_theReviewReadsAFitnessGoalOnlyOnTheFitnessPath() {
        Self.seedGoalSources(self, storedType: .steps, storedBenchmark: 9_000,
                             recordType: "steps", recordTarget: 1_500)
        for method in [TitheMethod.future, .cause] {
            let goal = RedesignSetupFlow.reviewGoal(method: method, chosenGoal: (.steps, 5_000))
            XCTAssertNil(goal.type, "\(method)")
            XCTAssertEqual(goal.target, 0, "\(method)")
            XCTAssertEqual(Self.titheCell(method: method, goal: goal), "$25", "\(method)")
        }
        let unset = RedesignSetupFlow.reviewGoal(method: nil, chosenGoal: (.steps, 5_000))
        XCTAssertNil(unset.type)
        XCTAssertEqual(unset.target, 0)
        XCTAssertEqual(Self.titheCell(method: nil, goal: unset), "$25")
    }

    /// Ruling S-4, the route the review of Task 1 found live: the member is on Future at the
    /// terms step, so nothing is handed forward (`chosenGoal == nil`), then picks FITNESS on the
    /// `.paths` chooser, which writes `onboardingState.selectedMethod`
    /// (`RedesignSetupFlow.swift:41-50`). The review is reached with `.wellbeing` and no chosen
    /// goal — the fallback. It must state the member's OWN durable goal, never the session
    /// record's, which is either empty (F-20's "0 goal") or the previous session's.
    func test_theReviewFallsBackToTheMembersOwnStoredGoalAndNeverToTheSessionRecord() throws {
        // The member's stored goal says 9,000 steps. The session record says 45 minutes — a
        // DIFFERENT unit and a different figure, so neither half can pass by coincidence.
        Self.seedGoalSources(self, storedType: .steps, storedBenchmark: 9_000,
                             recordType: "exerciseMinutes", recordTarget: 45)

        let fallback = RedesignSetupFlow.reviewGoal(method: .wellbeing, chosenGoal: nil)
        XCTAssertEqual(fallback.type, .steps, "the member's own primary unit")
        XCTAssertEqual(fallback.target, 9_000, "that unit's own benchmark")
        XCTAssertEqual(Self.titheCell(method: .wellbeing, goal: fallback), "9,000 steps")
        XCTAssertNotEqual(Self.titheCell(method: .wellbeing, goal: fallback), "45 min",
                          "the session record is not read")
        XCTAssertEqual(RedesignSetupFlow.storedGoal().type, .steps)

        // A member who has never set a Fitness goal: nothing to state, and nothing minted for it.
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.stepsBenchmark)
        let none = RedesignSetupFlow.reviewGoal(method: .wellbeing, chosenGoal: nil)
        XCTAssertNil(none.type)
        XCTAssertEqual(none.target, 0)
        XCTAssertEqual(Self.titheCell(method: .wellbeing, goal: none),
                       LedgerNarrative.movementPhrase(goalType: nil, amount: 0),
                       "the shipped phrase for an unset goal, not a new string")

        // The fallback reads the same store pair the terms screen reads and writes.
        let source = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        XCTAssertTrue(source.contains("return Self.storedGoal()"), "the fallback is the member's own store")
        XCTAssertTrue(source.contains("store.loadPrimaryGoalType()"))
        XCTAssertTrue(source.contains("RedesignFitnessFlow.loadBenchmark(from: store)(type)"),
                      "through the lane's one unit -> benchmark-key mapping, not a fourth copy")
    }

    /// Seeds BOTH goal sources in the App Group the app actually uses and restores every key it
    /// touched when the test ends — `OnboardingStore` reads `AppGroup.defaults` directly, so
    /// there is no suite to inject (`Tithe/Services/OnboardingStore.swift:181`, `:231-279`).
    private static func seedGoalSources(_ test: XCTestCase, storedType: FitnessGoalType, storedBenchmark: Int,
                                        recordType: String, recordTarget: Double) {
        let defaults = AppGroup.defaults
        let keys = [AppGroup.Keys.fitnessPrimaryType, AppGroup.Keys.stepsBenchmark,
                    AppGroup.Keys.fitnessGoalType, AppGroup.Keys.fitnessGoalTarget]
        let saved = keys.map { ($0, defaults.object(forKey: $0)) }
        test.addTeardownBlock {
            for (key, value) in saved {
                if let value { defaults.set(value, forKey: key) } else { defaults.removeObject(forKey: key) }
            }
        }
        let store = OnboardingStore()
        store.savePrimaryGoalType(storedType)
        store.saveStepsBenchmark(storedBenchmark)
        defaults.set(recordType, forKey: AppGroup.Keys.fitnessGoalType)
        defaults.set(recordTarget, forKey: AppGroup.Keys.fitnessGoalTarget)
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

    // MARK: - F-12: the panels name the member's own destinations

    /// The build-29 device pass: the `.paths` chooser drew the prototype's own `pathData` lines
    /// ("Vanguard brokerage" / "10,000 steps" / "Direct Relief") to every member, whoever they
    /// were. The panels now name the member's OWN destinations, out of the same shipped sources
    /// the terms screen's destination line already reads (`SessionSetupView.swift:141-147`).
    func test_thePathPanelsNameTheMembersOwnDestinations() {
        let mine = RedesignSessionLoopMapping.pathDestinations(
            linkedDestinationName: "Ally savings 4021",
            destinationLabel: "Savings account",
            goalType: .steps,
            goalTarget: 11_627,
            charityName: "American Red Cross"
        )
        XCTAssertEqual(mine[.future], "Ally savings 4021", "the linked account the member actually linked")
        XCTAssertEqual(mine[.fitness], "11,627 steps", "the goal in native units, through the shipped phrase")
        XCTAssertEqual(mine[.fitness], LedgerNarrative.movementPhrase(goalType: .steps, amount: 11_627))
        XCTAssertEqual(mine[.philanthropy], "American Red Cross", "the cause the member chose")
        XCTAssertEqual(Set(mine.keys), Set(RedesignOnboardingPath.allCases), "all three panels, no fourth")
        for path in RedesignOnboardingPath.allCases {
            XCTAssertNotEqual(mine[path], CommitPathsScreen.Copy.destination(for: path),
                              "\(path) still draws the prototype's line")
        }
    }

    /// Ruling S-3: no string is minted. Every fallback is one the shipped terms screen already
    /// draws — the destination type's account label (`SessionSetupView.swift:148`), "Apple Health"
    /// (`:146`), "your chosen cause" (`:144`). Ruling S-6: a nil goal type is NO goal, so the
    /// Fitness panel takes the fallback rather than `movementPhrase(nil, 0)`'s "0 goal".
    func test_thePathDestinationsFallBackOnlyToTheShippedFallbacks() {
        let empty = RedesignSessionLoopMapping.pathDestinations(
            linkedDestinationName: nil,
            destinationLabel: "Savings account",
            goalType: nil,
            goalTarget: 0,
            charityName: nil
        )
        XCTAssertEqual(empty[.future], "Savings account", "the shipped account label, not a new string")
        XCTAssertEqual(empty[.fitness], "Apple Health", "the shipped fitness fallback")
        XCTAssertNotEqual(empty[.fitness], LedgerNarrative.movementPhrase(goalType: nil, amount: 0),
                          "no goal is not a zero goal (ruling S-6)")
        XCTAssertEqual(empty[.philanthropy], "your chosen cause", "the shipped cause fallback")
        // An investment member gets that label instead; both are `DestinationType.accountLabel`.
        let investments = RedesignSessionLoopMapping.pathDestinations(
            linkedDestinationName: nil, destinationLabel: DestinationType.investments.accountLabel,
            goalType: nil, goalTarget: 0, charityName: nil
        )
        XCTAssertEqual(investments[.future], "Investment account")
        // The two fallbacks are the terms screen's own literals, not a second copy of them.
        XCTAssertEqual(RedesignSessionLoopMapping.Copy.fitnessDestinationFallback, "Apple Health")
        XCTAssertEqual(RedesignSessionLoopMapping.Copy.causeDestinationFallback, "your chosen cause")
    }

    /// Call site (R-3-F3): the LIVE `.paths` mount passes the mapping; the fixture route does not,
    /// so the router keeps drawing the node. Ruling S-6: the Fitness line is composed from the
    /// review's own goal chain, so the chooser and the review can never name different goals.
    func test_theLivePathsMountPassesTheMembersOwnDestinationsAndTheFixtureRouteDoesNot() throws {
        let flow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        XCTAssertTrue(flow.contains("destinations: pathDestinations"), "the live mount passes the member's own destinations")
        XCTAssertTrue(flow.contains("RedesignSessionLoopMapping.pathDestinations("), "through the mapping, not an inline switch")
        XCTAssertTrue(flow.contains("linkedDestinationName: onboardingState.linkedDestinationAccount?.displayName"))
        XCTAssertTrue(flow.contains("destinationLabel: onboardingState.destinationType.accountLabel"))
        XCTAssertTrue(flow.contains("charityName: onboardingState.selectedCharity?.name"))
        // Ruling S-6, the one goal chain: chosen on the terms step, else the member's own store.
        XCTAssertTrue(flow.contains("if let chosen = flow.chosenGoal { goal = (chosen.type, chosen.target) } else { goal = Self.storedGoal() }"),
                      "the panels read the review's own source chain")
        // The debug router's fixture route passes nothing: the node keeps `pathData`.
        let router = Self.codeOnly(try Self.repositoryFile("Tithe/Debug/DebugScreenRouter.swift"))
        XCTAssertTrue(router.contains("CommitPathsScreen(selected: ScreenFixtures.redesignPath)"), "the fixture mount is unchanged")
        XCTAssertFalse(router.contains("destinations:"), "no fixture route passes destinations")
    }

    /// The screen never draws a `Copy.destination` literal for a path the live mount named.
    func test_theChooserDrawsTheNodeLiteralOnlyWhereTheMemberHasNoDestination() {
        let live = CommitPathsScreen(selected: .future,
                                     destinations: [.future: "Ally savings 4021",
                                                    .fitness: "11,627 steps",
                                                    .philanthropy: "American Red Cross"])
        XCTAssertEqual(live.destination(for: .future), "Ally savings 4021")
        XCTAssertEqual(live.destination(for: .fitness), "11,627 steps")
        XCTAssertEqual(live.destination(for: .philanthropy), "American Red Cross")
        for path in RedesignOnboardingPath.allCases {
            XCTAssertNotEqual(live.destination(for: path), CommitPathsScreen.Copy.destination(for: path), "\(path)")
        }
        // The fixture route passes nothing: every panel keeps the node's own line, so the
        // `commitPaths` capture is byte-unchanged.
        let fixture = CommitPathsScreen(selected: ScreenFixtures.redesignPath)
        for path in RedesignOnboardingPath.allCases {
            XCTAssertEqual(fixture.destination(for: path), CommitPathsScreen.Copy.destination(for: path), "\(path)")
        }
        XCTAssertEqual(fixture.destination(for: .future), "Vanguard brokerage")
    }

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
