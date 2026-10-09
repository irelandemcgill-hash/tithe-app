import XCTest
import SwiftUI
import FamilyControls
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

    /// The text between a needle's own opening delimiter and the one that closes it.
    ///
    /// Fix wave, item 3 (whole-plan review, minor): the two `pickAction` pins read
    /// `prefix(700)` / `prefix(500)` of the file after the needle — a BYTE budget, not a scope,
    /// so a comment added inside the closure pushed a pinned line out of the window and failed
    /// the pin for nothing. The needle must contain exactly one `open` (the pin's needles do:
    /// `pickAction: { path in`, `CommitPathsScreen(`), so the scan starts at depth 1. Comments
    /// are already stripped by `codeOnly`, which is what keeps a brace in a comment out of the
    /// count; a brace inside a string literal would still miscount, and none of the pinned
    /// bodies carries one.
    private static func balanced(_ source: String, from needle: String,
                                 open: Character = "{", close: Character = "}") -> String? {
        guard let start = source.range(of: needle) else { return nil }
        var depth = 1
        var index = start.upperBound
        while index < source.endIndex {
            switch source[index] {
            case open: depth += 1
            case close:
                depth -= 1
                if depth == 0 { return String(source[start.upperBound..<index]) }
            default: break
            }
            index = source.index(after: index)
        }
        return nil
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

    // MARK: - Step 3, Task 2: the exit chain names the destination (addendum 36)

    /// Her rule: "Never hard-code 'Future' or 'your savings'." No string literal in the exit
    /// chain's three Integration files carries either (word boundary, literals only; comments may
    /// quote the board), the Future path's name is never a fallback there, and the chain reads
    /// the stored names ONCE (a `@StateObject` holder), never a store in a body the per-second
    /// session publish re-runs.
    ///
    /// *** NAMED MUTANT `s3t2-literal`: restore a "your savings" literal in the mapping; dies. ***
    /// *** NAMED MUTANT `s3t2-body-read`: read `OnboardingStore().loadDestinationName()` in the E3 mount's body; dies. ***
    func test_theExitChainFilesCarryNoFutureOrYourSavingsLiteral() throws {
        let files = [
            "Tithe/Screens/Redesign/Integration/RedesignExitChain.swift",
            "Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift",
            "Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift",
        ]
        let literal = try NSRegularExpression(pattern: #""(?:[^"\\\n]|\\.)*""#)
        let banned = try NSRegularExpression(pattern: #"\bFuture\b|\b[Yy]our savings\b"#)
        var scanned = 0
        for file in files {
            let code = Self.codeOnly(try Self.repositoryFile(file))
            let ns = code as NSString
            for match in literal.matches(in: code, range: NSRange(location: 0, length: ns.length)) {
                let text = ns.substring(with: match.range)
                scanned += 1
                XCTAssertEqual(banned.numberOfMatches(in: text, range: NSRange(location: 0, length: (text as NSString).length)), 0,
                               "\(file) hard-codes \(text); destinations come from DestinationNaming.destination")
            }
            XCTAssertFalse(code.contains("RedesignOnboardingPath.future.name"), "\(file) falls back to the Future path's name")
        }
        XCTAssertGreaterThan(scanned, 20, "sweep guard: the literals were read")
        let chain = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignExitChain.swift"))
        XCTAssertEqual(chain.components(separatedBy: "RedesignSessionLoopMapping.confirmDestination(").count - 1, 2,
                       "E3's line and E4's headline both resolve through the one resolver")
        XCTAssertEqual(chain.components(separatedBy: "@StateObject private var storedNames = RedesignFulfillFlow.StoredNamesHolder()").count - 1, 2,
                       "E3 and E4 each read the stored names once, when mounted")
        for store in ["OnboardingStore()", "LinkedAccountStore()", "loadDestinationName", "loadDestination("] {
            XCTAssertFalse(chain.contains(store), "the exit chain reads \(store) in a view body")
        }
    }

    /// Step 3, Task 9. The live gates pass what the board draws: E1 the year tile in hours, E3
    /// the path's verb. The engine calls are unchanged (the money-gate pin above holds E3's).
    ///
    /// *** NAMED MUTANT `s3t9-live-act`: the live E3 omits `act:` (every path reads "Move it"); dies. ***
    func test_theLiveGatesPassTheHoursAndTheVerb() throws {
        let chain = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignExitChain.swift"))
        XCTAssertTrue(chain.contains("yearHoursLabel: labels.yearHours"))
        XCTAssertTrue(chain.contains("act: RedesignSessionLoopMapping.exitConfirmAct(method: method)"))
        for call in ["sessionService.keepReclaiming()", "sessionService.endNow()", "sessionService.reapplyShields()",
                     "sessionService.confirmEarlyExit()", "sessionService.confirmTitheAndExit()"] {
            XCTAssertTrue(chain.contains(call), "the exit chain still calls \(call)")
        }
    }

    // MARK: - Step 3, plan REVISION item 11 (spec F3): what a Fitness early exit draws

    /// One row per case. A debt is checked before any settled arm, so "Settled. Nothing is
    /// carried." never shows while a debt exists.
    ///
    /// *** NAMED MUTANT `f3-settled-first`: the settled arm checked before the debt; dies. ***
    /// *** NAMED MUTANT `f3-no-e9`: the restore flag ignored; dies. ***
    /// *** NAMED MUTANT `f3-figure`: the figure shown whenever a goal exists; dies. ***
    ///
    /// 2026-09-30 (step 3 picture fixes, T2, her review, addendum 48): Health unverified with a
    /// goal on record is E9 in its Health form, no longer E8b's settled line.
    /// *** NAMED MUTANT `fixa-no-health-arm` (the Health arm deleted): dies on the first Health
    /// row. `fixa-health-without-goal` (`target > 0` dropped from the Health arm): dies on the
    /// no-goal Health row. ***
    func test_aFitnessEarlyExitDrawsWhatActuallyHappened() {
        typealias T = RedesignTerminalFlow
        // The shield did not come back (reapplyShields' flag) → E9.
        XCTAssertEqual(T.fitnessExitTerminal(shieldRestoreFailed: true, hasStoredDebt: false, healthUnverified: false,
                                             target: 8_000, isDischarged: false),
                       .shieldRestoreFailed)
        XCTAssertEqual(T.fitnessExitTerminal(shieldRestoreFailed: true, hasStoredDebt: false, healthUnverified: true,
                                             target: 8_000, isDischarged: false),
                       .shieldRestoreFailed, "the shield's own failure outranks the Health form")
        // A debt was minted (or stands) → E8, even when the goal also reads met.
        XCTAssertEqual(T.fitnessExitTerminal(shieldRestoreFailed: false, hasStoredDebt: true, healthUnverified: false,
                                             target: 8_000, isDischarged: false), .carried)
        XCTAssertEqual(T.fitnessExitTerminal(shieldRestoreFailed: false, hasStoredDebt: true, healthUnverified: false,
                                             target: 8_000, isDischarged: true), .carried)
        XCTAssertEqual(T.fitnessExitTerminal(shieldRestoreFailed: false, hasStoredDebt: true, healthUnverified: true,
                                             target: 8_000, isDischarged: false), .carried, "a stored debt is still E8")
        // Discharged (every goal met before the break) → E8b with the figure.
        XCTAssertEqual(T.fitnessExitTerminal(shieldRestoreFailed: false, hasStoredDebt: false, healthUnverified: false,
                                             target: 8_000, isDischarged: true),
                       .settled(showsFigure: true))
        // No goal on record → E8b's settled line alone.
        XCTAssertEqual(T.fitnessExitTerminal(shieldRestoreFailed: false, hasStoredDebt: false, healthUnverified: false,
                                             target: 0, isDischarged: false),
                       .settled(showsFigure: false))
        // Health unverified with a goal on record → E9's Health form (P-163, P-164).
        XCTAssertEqual(T.fitnessExitTerminal(shieldRestoreFailed: false, hasStoredDebt: false, healthUnverified: true,
                                             target: 8_000, isDischarged: false),
                       .healthUnverified)
        // Health unverified but no goal on record → not a Health matter: the settled line alone.
        XCTAssertEqual(T.fitnessExitTerminal(shieldRestoreFailed: false, hasStoredDebt: false, healthUnverified: true,
                                             target: 0, isDischarged: false),
                       .settled(showsFigure: false))
        // A goal, not met, no debt, Health not flagged → the settled line alone, no delivery claimed.
        XCTAssertEqual(T.fitnessExitTerminal(shieldRestoreFailed: false, hasStoredDebt: false, healthUnverified: false,
                                             target: 8_000, isDischarged: false),
                       .settled(showsFigure: false))
    }

    /// The seams: the flow switches on the predicate for a Fitness `.earlyExit`, and `TitheApp`
    /// does not present E9's sheet while Home's terminal cover is up (that cover draws E9).
    /// T2 (addendum 48): the flow reads the Health verdict as `SessionService` does (an explicit
    /// `false` only), and the Health arm draws E9's card with P-163 / P-164 and returns to idle.
    func test_theFitnessEarlyExitArmAndTheSheetGuardAreWired() throws {
        let flow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift"))
        XCTAssertTrue(flow.contains("wellbeingEarlyExit"))
        XCTAssertTrue(flow.contains("let terminal = Self.fitnessExitTerminal("))
        XCTAssertTrue(flow.contains("hasStoredDebt: FitnessDebtManager.loadStoredDebt() != nil"))
        XCTAssertTrue(flow.contains("shieldRestoreFailed: AppGroup.defaults.bool(forKey: AppGroup.Keys.shieldRestoreFailed)"))
        // 2026-09-30 (fix-b, T2b, batch A review): the flow's input is the engine's own expression,
        // the stored verdict, else the live service, else readable.
        for needle in ["healthUnverified: Self.healthReadsUnverified(",
                       "stored: AppGroup.defaults.object(forKey: AppGroup.Keys.healthReadsVerified) as? Bool,",
                       "serviceVerified: sessionService.healthKitService?.hasVerifiedReadAccess)"] {
            XCTAssertTrue(flow.contains(needle), "the flow reads the verdict as the engine does: \(needle)")
        }
        XCTAssertFalse(flow.contains("as? Bool == false"), "never only an explicit stored false")
        let health = try XCTUnwrap(flow.range(of: "case .healthUnverified:").map { String(flow[$0.upperBound...]) }?
            .components(separatedBy: "case .").first)
        XCTAssertTrue(health.contains("ShieldRestoreFailedSheet(onGround: true,"))
        XCTAssertTrue(health.contains("title: ShieldRestoreFailedSheet.Copy.healthUnverifiedTitle,"))
        XCTAssertTrue(health.contains("message: ShieldRestoreFailedSheet.Copy.healthUnverifiedBody,"))
        XCTAssertTrue(health.contains("continueAction: { sessionService.returnToIdle() }"))
        XCTAssertFalse(health.contains("removeObject"), "the Health verdict is the member's, never cleared here")
        let app = Self.codeOnly(try Self.repositoryFile("Tithe/TitheApp.swift"))
        XCTAssertTrue(app.contains("!RedesignTerminalFlow.presentsCover(phase: newPhase, method: onboardingState.selectedMethod)"))
    }

    /// Fix-b, T2b (batch A review). The flow decides "Health unverified" with the engine's own
    /// expression, `!(probed ?? (healthKitService?.hasVerifiedReadAccess ?? true))`
    /// (`SessionService.chooseFitnessEarnBack`, read only), so an absent stored verdict with a live
    /// service that cannot read draws E9's Health form, as the engine cleared out. The engine reads
    /// it at the tap; the flow reads it at render, after the clear-out.
    ///
    /// *** NAMED MUTANT `fixb-t2b-stored-only`: `!(stored ?? true)`; dies on (nil, false). ***
    func test_theFlowReadsHealthAsTheEngineDoes() throws {
        typealias F = RedesignTerminalFlow
        XCTAssertTrue(F.healthReadsUnverified(stored: false, serviceVerified: true))
        XCTAssertTrue(F.healthReadsUnverified(stored: false, serviceVerified: nil))
        XCTAssertFalse(F.healthReadsUnverified(stored: true, serviceVerified: false), "a stored verdict wins")
        XCTAssertTrue(F.healthReadsUnverified(stored: nil, serviceVerified: false), "absent: the live service decides")
        XCTAssertFalse(F.healthReadsUnverified(stored: nil, serviceVerified: true))
        XCTAssertFalse(F.healthReadsUnverified(stored: nil, serviceVerified: nil), "no service: readable, as the engine")
        let engine = Self.codeOnly(try Self.repositoryFile("Tithe/Services/SessionService.swift"))
        XCTAssertTrue(engine.contains("probed ?? (healthKitService?.hasVerifiedReadAccess ?? true)"),
                      "the engine's expression this mirrors is unchanged; if it moves, move the mirror")
    }

    /// T2: E9's Health form (P-163, P-164, FINAL by addendum 51). The shield form keeps its FINAL words.
    func test_e9HealthFormSaysWhatHappenedAndNothingIsCarried() {
        typealias C = ShieldRestoreFailedSheet.Copy
        XCTAssertEqual(C.healthUnverifiedTitle, "Apple Health couldn't be read.")                               // P-163
        XCTAssertEqual(C.healthUnverifiedBody,
                       "Tithe could not confirm your movement, so your apps are open again. Nothing is carried.") // P-164
        XCTAssertEqual(C.title, "The shield didn't come back.")
        for line in [C.healthUnverifiedTitle, C.healthUnverifiedBody] {
            for banned in ["session", "window", "owed", "unlock", "streak", "discipline", "failure", "punishment", "\u{2014}", "!"] {
                XCTAssertFalse(line.lowercased().contains(banned), "\(line) carries \(banned)")
            }
        }
    }

    // MARK: - Step 3, Tasks 10 and 11: E4's claim, U7, E5's gift

    /// U7 (her ruling 2): offline, E4 Future draws P-153 and no claim; "Later" stays. No queue.
    ///
    /// *** NAMED MUTANT `u7-claim-offline`: `drawsClaim` answers true offline; dies. ***
    func test_offlineE4HidesTheClaimAndSaysTheOfflineLine() throws {
        XCTAssertFalse(ConsequenceConfirmScreen.drawsClaim(isOnline: false))
        XCTAssertTrue(ConsequenceConfirmScreen.drawsClaim(isOnline: true))
        XCTAssertEqual(ConsequenceConfirmScreen.Copy.line(variant: .claim, isOnline: false),
                       "Your Tithe is set. Tithe checks for your transfer when you're back online.")   // P-153
        XCTAssertEqual(ConsequenceConfirmScreen.Copy.later, "Later")                                   // P-129
        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        XCTAssertTrue(screens.contains("if Self.drawsClaim(isOnline: isOnline) {"))
        XCTAssertTrue(screens.contains("TithePillButton(Copy.later, style: .quietTone, action: laterAction)"),
                      "Later is drawn outside the online gate")
        XCTAssertTrue(ReachabilityMonitor.isOnline(status: .satisfied))
        XCTAssertFalse(ReachabilityMonitor.isOnline(status: .unsatisfied))
        XCTAssertFalse(ReachabilityMonitor.isOnline(status: .requiresConnection))
        XCTAssertEqual(ReachabilityMonitor.debugOverride(arguments: ["-titheSeedReachability", "offline"]), false)
        XCTAssertNil(ReachabilityMonitor.debugOverride(arguments: []))
        let monitor = Self.codeOnly(try Self.repositoryFile("Tithe/Services/ReachabilityMonitor.swift"))
        for queued in ["settle(", "retry", "enqueue", "UserDefaults"] {
            XCTAssertFalse(monitor.contains(queued), "the reader reads; nothing is queued (\(queued))")
        }
    }

    /// U3 (step 3, Task 18; her ruling Q9): while an hour runs and the phone is offline, S5 draws
    /// P-152 at the foot of the column, where the board draws it (after the flexible space, above
    /// "End early"; controller ruling 2026-09-30), the board's second sentence dropped; online it
    /// draws nothing. The
    /// cover reads `ReachabilityMonitor.shared` (no polling of its own); nothing else on S5 changes,
    /// and "End early" is drawn outside the gate.
    ///
    /// *** NAMED MUTANTS `u3-notice-online` (`offlineNotice` answers the line online),
    /// `u3-flow-unwired` (the cover passes `isOnline: true`) and `u3-under-cells` (the notice
    /// moved back above the flexible space): each dies on its own assertion. ***
    func test_offlineS5SaysTheShieldHoldsAndOnlineSaysNothing() throws {
        XCTAssertEqual(ShieldScreen.offlineNotice(isOnline: false),
                       "No connection. The shield holds on this phone.")                              // P-152
        XCTAssertNil(ShieldScreen.offlineNotice(isOnline: true))
        XCTAssertEqual(ShieldScreen.Copy.offlineNotice, "No connection. The shield holds on this phone.")
        XCTAssertFalse(ShieldScreen.Copy.offlineNotice.contains("record"), "Q9 drops the board's second sentence")
        let screen = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        let column = try XCTUnwrap(screen.range(of: "struct ShieldScreen: View {").map { String(screen[$0.upperBound...]) })
        let cells = try XCTUnwrap(column.range(of: "cell(key: Copy.ifEndedEarlyKey"), "S5's stake cell")
        let flex = try XCTUnwrap(column.range(of: "Spacer(minLength: Metrics.columnGap)", range: cells.upperBound..<column.endIndex),
                                 "the column's flexible space after the cells")
        // 2026-09-30 (fix-c): at 100% text the notice is the foot's; the needle names the foot's arm.
        let notice = try XCTUnwrap(column.range(of: "if noticeInFoot, let notice = Self.offlineNotice(isOnline: isOnline) {"))
        let endEarly = try XCTUnwrap(column.range(of: "HomeQuietLink(title: Copy.endEarly, action: endEarlyAction)"),
                                     "End early stays, drawn outside the offline gate")
        XCTAssertTrue(flex.upperBound <= notice.lowerBound, "the notice sits at the foot, after the flexible space")
        XCTAssertTrue(notice.upperBound <= endEarly.lowerBound, "End early stays under the notice")
        let flow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift"))
        XCTAssertTrue(flow.contains("@ObservedObject private var reachability = ReachabilityMonitor.shared"))
        XCTAssertTrue(flow.contains("isOnline: reachability.isOnline,"))
        for polled in ["NWPathMonitor", "Timer.", "by: 1)"] {
            XCTAssertFalse(flow.contains(polled), "the cover reads the shared monitor; it polls nothing (\(polled))")
        }
    }

    /// U2 (R-U2-3; P-151): access coming back on while an hour runs resumes the shield; nothing
    /// else does.
    ///
    /// *** NAMED MUTANT `u2-resume-any-phase` (drop the running-hour check): the `.idle` row dies. ***
    func test_accessBackOnResumesTheShieldOnlyDuringARunningHour() {
        let end = Date().addingTimeInterval(600)
        XCTAssertTrue(ShieldPause.resumesShield(wasAuthorized: false, isAuthorized: true, phase: .active(scheduledEnd: end)))
        XCTAssertFalse(ShieldPause.resumesShield(wasAuthorized: true, isAuthorized: true, phase: .active(scheduledEnd: end)))
        XCTAssertFalse(ShieldPause.resumesShield(wasAuthorized: true, isAuthorized: false, phase: .active(scheduledEnd: end)))
        XCTAssertFalse(ShieldPause.resumesShield(wasAuthorized: false, isAuthorized: true, phase: .idle))
        XCTAssertFalse(ShieldPause.resumesShield(wasAuthorized: false, isAuthorized: true, phase: .fitnessConsequenceActive(scheduledEnd: end)))
    }

    // MARK: - U2 (step 3, Task 19; register section T addenda 45, 47, 51)

    /// *** NAMED MUTANTS `u2-any-active` (`isActive` for `isRunningFocusSession`) and
    /// `u2-ignores-access` (drop `!isAuthorized`): each dies. ***
    func test_u2PausesOnlyARunningHourWithAccessOff() {
        let end = Date().addingTimeInterval(600)
        XCTAssertTrue(ShieldPause.isPaused(phase: .active(scheduledEnd: end), isAuthorized: false))
        XCTAssertFalse(ShieldPause.isPaused(phase: .active(scheduledEnd: end), isAuthorized: true))
        XCTAssertFalse(ShieldPause.isPaused(phase: .earlyExitUnlock, isAuthorized: false), "E1 is its own cover")
        XCTAssertFalse(ShieldPause.isPaused(phase: .fitnessConsequenceActive(scheduledEnd: end), isAuthorized: false), "earn back draws E7")
        XCTAssertFalse(ShieldPause.isPaused(phase: .idle, isAuthorized: false))
    }

    /// FR, M-1 (2026-10-01, whole-branch review). "End now" moves the phase to `.idle` while the
    /// cover is still leaving; with `isPaused` alone the leaving cover redrew S5 for a moment and
    /// `announcesSwitch` posted `ScreenChanged` onto S5's eyebrow. The cover draws `drawsPaused`,
    /// which holds U2 at `.idle` while access is still off, so nothing switches. `isPaused` (Home's
    /// cover getter) keeps `.idle` false.
    ///
    /// *** NAMED MUTANT `m1-flash` (drop the `.idle` clause from `drawsPaused`): the leaving row dies. ***
    func test_u2HoldsWhileTheCoverLeavesAfterEndNow() {
        let end = Date().addingTimeInterval(600)
        XCTAssertTrue(ShieldPause.drawsPaused(phase: .idle, isAuthorized: false), "the cover leaving after End now keeps U2")
        XCTAssertTrue(ShieldPause.drawsPaused(phase: .active(scheduledEnd: end), isAuthorized: false))
        XCTAssertFalse(ShieldPause.drawsPaused(phase: .active(scheduledEnd: end), isAuthorized: true))
        XCTAssertFalse(ShieldPause.drawsPaused(phase: .idle, isAuthorized: true), "access on: S5 as it was")
        XCTAssertFalse(ShieldPause.drawsPaused(phase: .earlyExitUnlock, isAuthorized: false), "E1 is its own cover")
        XCTAssertFalse(ShieldPause.drawsPaused(phase: .fitnessConsequenceActive(scheduledEnd: end), isAuthorized: false), "earn back draws E7")
        XCTAssertFalse(ShieldPause.isPaused(phase: .idle, isAuthorized: false), "Home's getter is unchanged")
    }

    /// DATED CORRECTION 2026-10-01 (her handoff, register addendum 56): P-171 is withdrawn (P-175
    /// replaces it, built behind the R-H2 switch in T2); one app reads P-172 meanwhile. P-149 is
    /// retired on U2, so its assertion goes; P-173 and P-174 are pinned in `test_u2FollowsHerHandoff`.
    ///
    /// *** NAMED MUTANTS `u2-one-app-plural` ("the 1 apps": the guard back to `> 0`) and
    /// `u2-no-count-blank` (P-150 with "0"): each dies. ***
    func test_u2OpenLineNamesTheAppCount() {
        XCTAssertEqual(ShieldScreen.pausedOpenLine(appCount: 14),
                       "Screen Time access was turned off, so the 14 apps are open.")   // P-150
        XCTAssertEqual(ShieldScreen.pausedOpenLine(appCount: 1),
                       "Screen Time access was turned off, so your apps are open.")     // P-172 until R-H2's go
        XCTAssertEqual(ShieldScreen.pausedOpenLine(appCount: nil),
                       "Screen Time access was turned off, so your apps are open.")     // P-172
        XCTAssertEqual(ShieldScreen.pausedOpenLine(appCount: 0), ShieldScreen.pausedOpenLine(appCount: nil))
        XCTAssertEqual(ShieldScreen.Copy.pausedResumeLine, "Turn access back on and the shield resumes.")   // P-151
        XCTAssertEqual(ShieldScreen.Copy.openSettings, "Open Settings")                 // R-H1: not P-180
        XCTAssertEqual(ShieldScreen.Copy.endNow, "End now")
    }

    /// The board's U2: S5 with the photo dropped and the cells replaced by the plain fact; the foot
    /// is "Open Settings" and the quiet "End now"; no "End early", no U3 line (R-U2-4).
    ///
    /// *** NAMED MUTANTS `u2-photo` (the photograph drawn while paused), `u2-end-early` ("End early"
    /// in the paused foot) and `u2-body-type` (the lines on `bodySmall`): each dies. ***
    func test_u2DrawsTheBoardsFrame() throws {
        let code = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        let shield = try XCTUnwrap(code.range(of: "struct ShieldScreen: View {").flatMap { start in
            code.range(of: "struct CommitUnlockScreen").map { String(code[start.upperBound..<$0.lowerBound]) }
        })
        let body = try XCTUnwrap(Self.balanced(shield, from: "var body: some View {"))
        let s5 = try XCTUnwrap(Self.balanced(body, from: "if pause == nil {"))
        XCTAssertTrue(s5.contains("HomeBoardPhoto("), "the photograph is S5's only")
        XCTAssertTrue(body.contains("if let pause {"))
        let layout = try XCTUnwrap(Self.balanced(shield, from: "private func pausedLayout(_ pause: Pause) -> some View {"))
        let column = try XCTUnwrap(Self.balanced(shield, from: "private func pausedColumn(_ pause: Pause) -> some View {"))
        let foot = try XCTUnwrap(Self.balanced(shield, from: "private var pausedFoot: some View {"))
        for part in [layout, column, foot] {
            XCTAssertFalse(part.contains("HomeBoardPhoto"))
            XCTAssertFalse(part.contains("cell("))
            XCTAssertFalse(part.contains("offlineNotice"))
            XCTAssertFalse(part.contains("Copy.endEarly"))
        }
        // DATED CORRECTION 2026-10-01 (her handoff, addendum 56): no eyebrow, three lines at her
        // sizes, 8 apart; pinned in `test_u2FollowsHerHandoff`.
        XCTAssertFalse(column.contains("Copy.pausedEyebrow"))
        XCTAssertTrue(column.contains("timeLeftGroup"))
        XCTAssertTrue(column.contains("pausedOpenLineView(pause)"))
        XCTAssertTrue(column.contains("pausedInstruction(Copy.pausedResumeLine)"))
        XCTAssertTrue(column.contains("pausedLine(Copy.pausedEndLine)"))
        XCTAssertTrue(foot.contains("TithePillButton(Copy.openSettings, style: .glass, action: openSettingsAction)"))
        XCTAssertTrue(foot.contains("HomeQuietLink(title: Copy.endNow, action: endNowAction)"))
        XCTAssertTrue(layout.contains(".safeAreaInset(edge: .bottom, spacing: 0) { pausedFoot }"), "ending is always on screen")
        XCTAssertEqual(ShieldScreen.Metrics.pausedContentTop, 150)
        XCTAssertEqual(ShieldScreen.Metrics.pausedEndNowHeight, 44)
    }

    /// The container: U2 from the live access state, "End now" to the engine's M6 method (never
    /// E1), no stepping aside while paused (R-U2-1); Home returns the cover while paused (R-U2-2).
    ///
    /// *** NAMED MUTANTS `u2-end-now-via-e1` (`requestUnlockOptions()` for "End now"),
    /// `u2-swipe-while-paused` (`stepAsideAction: { dismiss() }` unconditionally) and
    /// `u2-cover-stays-hidden` (Home's getter without `ShieldPause`): each dies. ***
    func test_u2CoverEndsThroughM6AndHoldsTheCover() throws {
        let flow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift"))
        XCTAssertTrue(flow.contains("@EnvironmentObject var focusAuthService: FocusAuthorizationService"))
        // DATED CORRECTION 2026-10-01 (FR, M-1): the flow reads `drawsPaused`, which is `isPaused`
        // plus the cover leaving after End now (`test_u2HoldsWhileTheCoverLeavesAfterEndNow`).
        XCTAssertTrue(flow.contains("let paused = ShieldPause.drawsPaused(phase: sessionService.phase, isAuthorized: isShieldAuthorized)"))
        XCTAssertTrue(flow.contains("endNowAction: { sessionService.endHourAccessRevoked() }"))
        XCTAssertTrue(flow.contains("stepAsideAction: paused ? nil : { dismiss() }"))
        // DATED CORRECTION 2026-10-01 (U2F, a11y d): the flow's always-registered escape (a no-op
        // while paused) is gone; ShieldScreen registers it only when not paused
        // (`test_u2EscapeIsRegisteredOnlyWhenNotPaused`).
        XCTAssertFalse(flow.contains(".accessibilityAction(.escape)"))
        XCTAssertTrue(flow.contains("pause: paused ? ShieldScreen.Pause(openLine: ShieldScreen.pausedOpenLine(appCount: shieldedCount)) : nil"))
        let home = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Home/HomeView.swift"))
        XCTAssertTrue(home.contains("ShieldPause.isPaused(phase: sessionService.phase, isAuthorized: focusAuthService.isAuthorized)"))
        let cover = try XCTUnwrap(Self.balanced(home, from: "var activeCover: some View {"))
        XCTAssertTrue(cover.contains(".environmentObject(focusAuthService)"))
    }

    /// U2F, M1 (2026-10-01, U2 review): S5's own foot has no pill. U2's "Open Settings" is the one
    /// `TithePillButton(` in the file, and the count pins elsewhere would not notice it moving
    /// into S5's foot; this reads the foot itself.
    ///
    /// *** NAMED MUTANT `m1-pill-in-foot` (a `TithePillButton(` added to `foot`): dies. ***
    func test_s5FootHasNoPill() throws {
        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        let start = try XCTUnwrap(screens.range(of: "private var foot: some View {"))
        let end = try XCTUnwrap(screens.range(of: "private func pausedLayout(", range: start.upperBound..<screens.endIndex))
        let foot = String(screens[start.upperBound..<end.lowerBound])
        XCTAssertTrue(foot.contains("HomeQuietLink(title: Copy.endEarly, action: endEarlyAction)"), "the foot was found")
        XCTAssertFalse(foot.contains("TithePillButton("), "S5's foot keeps only the quiet End early")
    }

    /// U2F, M2 (2026-10-01, U2 review): Home's active cover shows during an active phase unless it
    /// was stepped aside, and a paused hour brings it back (R-U2-2). The getter reads this.
    ///
    /// *** NAMED MUTANT `m2-and` (`||` changed to `&&`): the unhidden, unpaused row dies. ***
    func test_activeCoverShownTable() throws {
        typealias H = HomeView
        XCTAssertTrue(H.activeCoverShown(isActive: true, hidden: false, paused: false), "a running hour shows its cover")
        XCTAssertTrue(H.activeCoverShown(isActive: true, hidden: false, paused: true))
        XCTAssertFalse(H.activeCoverShown(isActive: true, hidden: true, paused: false), "stepped aside stays aside")
        XCTAssertTrue(H.activeCoverShown(isActive: true, hidden: true, paused: true), "a paused hour brings it back")
        for hidden in [false, true] {
            for paused in [false, true] {
                XCTAssertFalse(H.activeCoverShown(isActive: false, hidden: hidden, paused: paused), "no cover outside an active phase")
            }
        }
        let home = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Home/HomeView.swift"))
        let binding = try XCTUnwrap(Self.balanced(home, from: "var activeCoverBinding: Binding<Bool> {"))
        XCTAssertTrue(binding.contains("get: { Self.activeCoverShown(isActive: sessionService.phase.isActive,"), "the getter reads the table")
    }

    /// U2F, a11y (a) (2026-10-01, accessibility review): the switch between S5 and U2 is
    /// announced both ways, and on first appear when already paused: VoiceOver lands on the
    /// eyebrow ("Shield paused", or S5's name) after a screen change.
    ///
    /// *** NAMED MUTANTS `u2a-one-way` (`announcesSwitch` only on the way into U2) and
    /// `u2a-no-post` (the `ScreenChanged` post deleted): each dies. ***
    func test_u2PausedSwitchIsAnnouncedBothWays() throws {
        typealias S = ShieldScreen
        XCTAssertTrue(S.announcesSwitch(wasPaused: false, isPaused: true), "into U2")
        XCTAssertTrue(S.announcesSwitch(wasPaused: true, isPaused: false), "back to S5")
        XCTAssertFalse(S.announcesSwitch(wasPaused: false, isPaused: false))
        XCTAssertFalse(S.announcesSwitch(wasPaused: true, isPaused: true))
        XCTAssertTrue(S.announcesOnAppear(isPaused: true), "a cover that opens paused says so")
        XCTAssertFalse(S.announcesOnAppear(isPaused: false), "S5's own presentation is the cover's")

        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        let start = try XCTUnwrap(screens.range(of: "struct ShieldScreen: View {"))
        let end = try XCTUnwrap(screens.range(of: "struct CommitUnlockScreen: View {", range: start.upperBound..<screens.endIndex))
        let shield = String(screens[start.upperBound..<end.lowerBound])
        XCTAssertTrue(shield.contains("@AccessibilityFocusState private var leadFocused: Bool"))
        // DATED NOTE 2026-10-01 (her handoff, R-U2-5): U2's landing is its time group, not an eyebrow.
        // DATED NOTE 2026-10-02 (fix round 3): `eyebrowFocused` is renamed `leadFocused` (S5's eyebrow
        // and U2's time group are each the lead of their own frame); the pins below read the new name.
        XCTAssertEqual(shield.components(separatedBy: ".accessibilityFocused($leadFocused)").count - 1, 2,
                       "S5's eyebrow and U2's time group")
        XCTAssertTrue(shield.contains(".onChange(of: pause != nil) { wasPaused, isPaused in"))
        XCTAssertTrue(shield.contains("if Self.announcesSwitch(wasPaused: wasPaused, isPaused: isPaused) { announceSwitch() }"))
        XCTAssertTrue(shield.contains("if Self.announcesOnAppear(isPaused: pause != nil) { announceSwitch() }"))
        let announce = try XCTUnwrap(Self.balanced(shield, from: "private func announceSwitch() {"))
        XCTAssertTrue(announce.contains("AccessibilityNotification.ScreenChanged().post()"))
        XCTAssertTrue(announce.contains("leadFocused = true"))
    }

    /// U2F, a11y (b) (2026-10-01): the figure group speaks its duration in words, with the
    /// existing caption ("1 hour, 27 minutes, left to reclaim"), not "1h 27m".
    ///
    /// *** NAMED MUTANT `u2b-unlabelled` (the group's `.accessibilityLabel` deleted): dies. ***
    func test_u2TimeLeftIsSpokenInWords() throws {
        // DATED CORRECTION 2026-10-01 (her handoff): the group takes its caption, so U2 is spoken
        // "1 hour, 27 minutes, paused" and S5 as before.
        XCTAssertEqual(ShieldScreen.timeLeftAccessibilityLabel(spoken: "1 hour, 27 minutes", caption: ShieldScreen.Copy.timeLeftCaption),
                       "1 hour, 27 minutes, left to reclaim")
        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        let group = try XCTUnwrap(Self.balanced(screens, from: "private func timeLeftGroup(caption: String, figure: Font, tracking: CGFloat) -> some View {"))
        XCTAssertTrue(group.contains(".accessibilityElement(children: .combine)"))
        XCTAssertTrue(group.contains(".accessibilityLabel(Self.timeLeftAccessibilityLabel(spoken: timeLeftSpoken ?? timeLeft, caption: caption))"))
        // T1 review follow-up (2026-10-01): the group draws the figure and tracking it is GIVEN, so S5
        // and U2 keep their own sizes.
        //
        // *** NAMED MUTANT `u2-group-hardcodes-figure` (`.font(TitheTypography.shieldTimeLeftFigure)`
        // inside the group): dies. ***
        XCTAssertTrue(group.contains(".font(figure)"), "the group takes its figure")
        XCTAssertTrue(group.contains(".tracking(tracking)"), "the group takes its tracking")
        let flow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift"))
        XCTAssertTrue(flow.contains("timeLeftSpoken: RedesignSessionLoopMapping.spokenDuration(seconds: remaining)"))
    }

    /// U2F, a11y (d) (2026-10-01): VoiceOver's escape (the swipe aside's twin) is registered only
    /// when S5 is drawn and a step aside exists, by a conditional modifier, so U2 offers none
    /// (R-U2-1) rather than one that does nothing.
    ///
    /// *** NAMED MUTANT `u2d-escape-while-paused` (`escapeAction` returns the step aside whatever
    /// the pause): dies. ***
    func test_u2EscapeIsRegisteredOnlyWhenNotPaused() throws {
        var stepped = 0
        let stepAside = { stepped += 1 }
        let paused = ShieldScreen.Pause(openLine: ShieldScreen.pausedOpenLine(appCount: 14))
        XCTAssertNil(ShieldScreen.escapeAction(pause: paused, stepAside: stepAside), "no escape while paused")
        XCTAssertNil(ShieldScreen.escapeAction(pause: nil, stepAside: nil), "no escape without a step aside")
        let escape = try XCTUnwrap(ShieldScreen.escapeAction(pause: nil, stepAside: stepAside))
        escape()
        XCTAssertEqual(stepped, 1, "S5's escape is the step aside")

        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        XCTAssertTrue(screens.contains(".modifier(OptionalEscapeAction(action: Self.escapeAction(pause: pause, stepAside: stepAsideAction)))"))
        let modifier = try XCTUnwrap(Self.balanced(screens, from: "private struct OptionalEscapeAction: ViewModifier {"))
        XCTAssertTrue(modifier.contains("if let action {"))
        XCTAssertTrue(modifier.contains("content.accessibilityAction(.escape, action)"))
    }

    /// U2F, a11y (c) and (e) (2026-10-01): E7's eyebrow is a header; S5 and U2 swap by the house
    /// dissolve (opacity only, so it stays a cross-fade under Reduce Motion).
    func test_e7EyebrowIsAHeaderAndTheU2SwapDissolves() throws {
        let consequence = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        // DATED CORRECTION 2026-10-01 (fix round 1, I1, VoiceOver review): with E7's reading and no-goal
        // frames the header is the frame's own headline ("Reading your steps.", "Nothing is lost."),
        // not the time-of-day eyebrow, so the eyebrow is a plain label again.
        //
        // *** NAMED MUTANTS `i1-eyebrow-header` (the trait back on the eyebrow) and `i1-headline-plain`
        // (the trait off a frame headline): each dies. ***
        let eyebrow = try XCTUnwrap(consequence.range(of: "TitheMicroLabel(eyebrow, variant: .value, tone: .flat, ink: TitheDark.ink85)"))
        XCTAssertFalse(consequence[eyebrow.upperBound...].hasPrefix("\n                        .accessibilityAddTraits(.isHeader)"))
        let e7 = try XCTUnwrap(Self.balanced(consequence, from: "struct EarnBackScreen: View {"))
        let reading = try XCTUnwrap(Self.balanced(e7, from: "private var readingColumn: some View {"))
        let noGoal = try XCTUnwrap(Self.balanced(e7, from: "private var noGoalColumn: some View {"))
        XCTAssertEqual(reading.components(separatedBy: ".accessibilityAddTraits(.isHeader)").count - 1, 1, "P-176 is the reading frame's header")
        XCTAssertEqual(noGoal.components(separatedBy: ".accessibilityAddTraits(.isHeader)").count - 1, 1, "the headline is the no-goal frame's header")
        // DATED CORRECTION 2026-10-01 (fix round 2, N1): the counting frame's lead (the figure group) is
        // its header too, so each of the three frames has exactly one and E7 has three.
        // DATED CORRECTION 2026-10-02 (fix round 3): with every goal met the figure group is absent and the
        // counting lead is the until-line, a header by `.accessibilityAddTraits(figure == nil ? .isHeader : [])`,
        // so the counting frame has one header whichever lead is drawn (the two are exclusive) and E7 has
        // three unconditional headers plus that one conditional.
        //
        // *** NAMED MUTANT `n3-no-figureless-header` (the conditional trait deleted): dies. ***
        // *** NAMED MUTANT `n1-no-count-header` (the trait off the figure group): dies. ***
        let counting = try XCTUnwrap(Self.balanced(e7, from: "private var countingColumn: some View {"))
        XCTAssertEqual(counting.components(separatedBy: ".accessibilityAddTraits(.isHeader)").count - 1, 1, "the figure group is the counting frame's header")
        XCTAssertTrue(counting.contains("TitheExitGateFigure(value: figure, label: figureLabel, scale: .large)\n                .accessibilityAddTraits(.isHeader)"))
        XCTAssertEqual(e7.components(separatedBy: ".accessibilityAddTraits(.isHeader)").count - 1, 3, "one header per frame, no other")
        XCTAssertEqual(counting.components(separatedBy: ".accessibilityAddTraits(figure == nil ? .isHeader : [])").count - 1, 1,
                       "with every goal met the until-line is the counting frame's header")
        XCTAssertEqual(e7.components(separatedBy: "isHeader").count - 1, 4, "three frame headers and the one conditional, no other")
        XCTAssertEqual(TitheAnimation.durationSlow, 0.4)
        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        XCTAssertTrue(screens.contains(".animation(reduceMotion ? TitheAnimation.dissolve : TitheAnimation.dissolve, value: pause == nil)"),
                      "a cross-fade with or without Reduce Motion")
        let start = try XCTUnwrap(screens.range(of: "struct ShieldScreen: View {"))
        let end = try XCTUnwrap(screens.range(of: "struct CommitUnlockScreen: View {", range: start.upperBound..<screens.endIndex))
        XCTAssertEqual(String(screens[start.upperBound..<end.lowerBound]).components(separatedBy: ".transition(.opacity)").count - 1, 2,
                       "S5 and U2 each fade")
    }

    /// The capture aid is DEBUG only.
    func test_u2SeedIsDebugOnly() throws {
        XCTAssertTrue(SessionSeed.seedsShieldPaused(arguments: ["-titheSeedShieldPaused"]))
        XCTAssertFalse(SessionSeed.seedsShieldPaused(arguments: []))
        let flow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift"))
        let seed = try XCTUnwrap(flow.range(of: "SessionSeed.seedsShieldPaused("))
        let fence = try XCTUnwrap(flow.range(of: "#if DEBUG", options: .backwards, range: flow.startIndex..<seed.lowerBound))
        let close = try XCTUnwrap(flow.range(of: "#endif", range: fence.upperBound..<flow.endIndex))
        XCTAssertLessThan(seed.lowerBound, close.lowerBound, "the seed read sits inside its DEBUG fence")
    }

    // MARK: - Her U2 handoff (register section T addendum 56)

    /// Her U2: no eyebrow; the time at 96 over P-173 "paused"; three lines, 8 apart: line 1 at 17
    /// and 75%, the instruction at 19 in full cream, P-174 at 17 and 75%.
    ///
    /// *** NAMED MUTANTS `u2h-eyebrow-back` (a `Text(` before the time group in `pausedColumn`),
    /// `u2h-112` (the paused figure on `shieldTimeLeftFigure`), `u2h-instruction-75` (P-151 at
    /// `TitheDark.ink75`), `u2h-no-end-line` (P-174 not drawn) and `u2h-gap-12`: each dies. ***
    func test_u2FollowsHerHandoff() throws {
        let code = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        let shield = try XCTUnwrap(code.range(of: "struct ShieldScreen: View {").flatMap { start in
            code.range(of: "struct CommitUnlockScreen").map { String(code[start.upperBound..<$0.lowerBound]) }
        })
        let column = try XCTUnwrap(Self.balanced(shield, from: "private func pausedColumn(_ pause: Pause) -> some View {"))
        let group = try XCTUnwrap(column.range(of: "timeLeftGroup(caption: Copy.pausedCaption, figure: TitheTypography.exitGateFigureLarge,"))
        XCTAssertFalse(column[column.startIndex..<group.lowerBound].contains("Text("), "no eyebrow above the time")
        let open = try XCTUnwrap(column.range(of: "pausedOpenLineView(pause)"))
        let instruction = try XCTUnwrap(column.range(of: "pausedInstruction(Copy.pausedResumeLine)"))
        let end = try XCTUnwrap(column.range(of: "pausedLine(Copy.pausedEndLine)"))
        XCTAssertLessThan(group.lowerBound, open.lowerBound)
        XCTAssertLessThan(open.lowerBound, instruction.lowerBound)
        XCTAssertLessThan(instruction.lowerBound, end.lowerBound)
        let line = try XCTUnwrap(Self.balanced(shield, from: "private func pausedLine(_ text: String) -> some View {"))
        XCTAssertTrue(line.contains(".font(TitheTypography.bodyMedium)"))
        XCTAssertTrue(line.contains(".foregroundStyle(TitheDark.ink75)"))
        let lead = try XCTUnwrap(Self.balanced(shield, from: "private func pausedInstruction(_ text: String) -> some View {"))
        XCTAssertTrue(lead.contains(".font(TitheTypography.subLarge)"))
        XCTAssertTrue(lead.contains(".foregroundStyle(TitheDark.ink)"))
        XCTAssertFalse(lead.contains("TitheDark.ink75"), "the instruction is full cream")
        XCTAssertEqual(ShieldScreen.Metrics.pausedLineGap, 8)
        XCTAssertEqual(ShieldScreen.Copy.pausedCaption, "paused")                              // P-173, FINAL, her handoff, addendum 57
        XCTAssertEqual(ShieldScreen.Copy.pausedEndLine, "If you end now, nothing moves.")      // P-174, FINAL, her handoff, addendum 57
        XCTAssertFalse(code.contains("Shield paused"), "P-149 is retired on U2")
        XCTAssertEqual(ShieldScreen.timeLeftAccessibilityLabel(spoken: "1 hour, 27 minutes", caption: ShieldScreen.Copy.pausedCaption),
                       "1 hour, 27 minutes, paused")
    }

    // MARK: - R-H2 spike, the inline app name (P-175; register addendum 56)

    /// The sentence wraps like text: greedy lines, a word wider than the line alone on its line.
    ///
    /// *** NAMED MUTANTS `rh2-no-wrap` (every word on one line) and `rh2-break-late` (`>` to `>=`
    /// reversed, a word that exactly fits pushed down): each dies. ***
    func test_sentenceFlowBreaksLikeText() {
        XCTAssertEqual(TitheSentenceFlow.lines(widths: [40, 40, 40], maxWidth: 100), [[0, 1], [2]])
        XCTAssertEqual(TitheSentenceFlow.lines(widths: [50, 50], maxWidth: 100), [[0, 1]], "an exact fit stays")
        XCTAssertEqual(TitheSentenceFlow.lines(widths: [150, 20], maxWidth: 100), [[0], [1]], "too wide: alone")
        XCTAssertEqual(TitheSentenceFlow.lines(widths: [], maxWidth: 100), [])
    }

    /// P-175's words around the name, each carrying its trailing space but the last.
    ///
    /// *** NAMED MUTANT `rh2-no-space` (words without their trailing space): dies. ***
    func test_namedLineSplitsP175AroundTheName() {
        let words = ShieldScreen.namedLineWords()
        XCTAssertEqual(words.lead, ["Screen ", "Time ", "access ", "was ", "turned ", "off, ", "so "])
        XCTAssertEqual(words.tail, ["is ", "open."])
        XCTAssertEqual(ShieldScreen.Copy.pausedOpenNamedFormat, "Screen Time access was turned off, so %@ is open.")   // P-175
    }

    /// The one app: exactly one app token and no category; a category is never named as an app.
    /// The switch is off until her phone's GO (G1 to G4).
    ///
    /// *** NAMED MUTANTS `rh2-category-named` (drop `categoryCount == 0`), `rh2-ignores-switch`
    /// (`usesNamedLine` without `enabled`) and `rh2-on-early` (`namesTheOneApp = true`): each dies. ***
    func test_onlyOneAppIsNamedAndOnlyAfterTheGo() throws {
        XCTAssertEqual(ShieldScreen.soleApp(applications: Set([7]), categoryCount: 0), 7)
        XCTAssertNil(ShieldScreen.soleApp(applications: Set([7]), categoryCount: 1))
        XCTAssertNil(ShieldScreen.soleApp(applications: Set([7, 8]), categoryCount: 0))
        XCTAssertNil(ShieldScreen.soleApp(applications: Set<Int>(), categoryCount: 1))
        XCTAssertTrue(ShieldScreen.usesNamedLine(hasSoleApp: true, enabled: true))
        XCTAssertFalse(ShieldScreen.usesNamedLine(hasSoleApp: true, enabled: false))
        XCTAssertFalse(ShieldScreen.usesNamedLine(hasSoleApp: false, enabled: true))
        XCTAssertFalse(ShieldScreen.namesTheOneApp, "off until her phone says go (R-H2)")
        let flow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift"))
        XCTAssertTrue(flow.contains("pausedNamedLine: Self.namedLine(token: soleAppToken, enabled: namesTheOneApp)"))
        let named = try XCTUnwrap(Self.balanced(flow, from: "struct ShieldPausedNamedLine: View {"))
        XCTAssertTrue(named.contains("Label(token)"))
        XCTAssertTrue(named.contains(".labelStyle(.titleOnly)"))
        XCTAssertTrue(named.contains(".font(TitheTypography.bodyMedium)"))
        let seed = try XCTUnwrap(flow.range(of: "SessionSeed.seedsInlineAppName("))
        let fence = try XCTUnwrap(flow.range(of: "#if DEBUG", options: .backwards, range: flow.startIndex..<seed.lowerBound))
        let close = try XCTUnwrap(flow.range(of: "#endif", range: fence.upperBound..<flow.endIndex))
        XCTAssertLessThan(seed.lowerBound, close.lowerBound, "the spike's capture aid is DEBUG only")
        let home = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Home/HomeView.swift"))
        XCTAssertTrue(home.contains("soleAppToken: activeSoleAppToken"))
        // 2026-10-02 (fix round 3): Home reads the persisted selection for the sole app only when the
        // switch or the DEBUG aid is on; with the switch off the cover's token costs nothing per render.
        //
        // *** NAMED MUTANT `h7-always-reads` (the switch dropped from the guard): dies. ***
        let sole = try XCTUnwrap(Self.balanced(home, from: "private var activeSoleAppToken: ApplicationToken? {"))
        XCTAssertTrue(sole.contains("var namesTheApp = ShieldScreen.namesTheOneApp"))
        XCTAssertTrue(sole.contains("guard namesTheApp, let selection = BlockedApps.persistedSelection else { return nil }"))
        let soleSeed = try XCTUnwrap(sole.range(of: "SessionSeed.seedsInlineAppName("))
        let soleFence = try XCTUnwrap(sole.range(of: "#if DEBUG", options: .backwards, range: sole.startIndex..<soleSeed.lowerBound))
        XCTAssertLessThan(soleSeed.lowerBound, try XCTUnwrap(sole.range(of: "#endif", range: soleFence.upperBound..<sole.endIndex)).lowerBound,
                          "the seed read is DEBUG only")
    }

    /// B4's routing on E4 (B3 fix round, controller rulings): a failed check stays with P-98; a
    /// withdrawn match stays with Home's withdrawn notice; everything else closes and is stated by
    /// Home through the relay (`.needsRelink` as H2's link instruction, `.pendingWitness` as H6's
    /// capability).
    ///
    /// *** NAMED MUTANT `e4-failed-closes`: `.failed` routes to `.close`; dies. ***
    /// *** NAMED MUTANT `e4-relink-loops`: `.needsRelink` stays on E4; dies. ***
    /// *** NAMED MUTANT `e4-withdrawn-closes`: `.withdrawn` routes to `.close`; dies. ***
    func test_theE4ClaimRoutesItsResultAsB4Does() throws {
        typealias F = RedesignConsequenceClaimFlow
        XCTAssertEqual(F.route(after: .failed("x")), .stay(notice: CopyBank.Obligation.checkFailedNotice))
        XCTAssertEqual(F.route(after: .withdrawn), .stay(notice: CopyBank.Obligation.withdrawnNotice))
        for closes in [SettlementService.SettleResult.needsRelink, .pendingWitness, .awaitingDonation, .notEligible] {
            XCTAssertEqual(F.route(after: closes), .close, "\(closes)")
        }
        let flow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignConsequenceClaimFlow.swift"))
        let close = try XCTUnwrap(flow.range(of: "case .close:"))
        let tail = String(flow[close.upperBound...].prefix(200))
        XCTAssertTrue(tail.contains("Relay.shared.report(result)"), "a closing result is handed to Home")
        let home = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Home/HomeView.swift"))
        XCTAssertTrue(home.contains(".titheReceivesConsequenceResults { result in applyObligationResult(result) }"),
                      "Home states the DELIVERED result through the path B4's results reach")
    }

    /// B3 fix re-review (Important): through REAL SwiftUI delivery. A hosted view with the
    /// receiver Home uses gets the result it was given, once, at once; and because the relay stores
    /// nothing, a view that subscribes later is never handed an old result.
    ///
    /// *** NAMED MUTANT `relay-reread`: the receiver ignores the delivered value and re-reads
    /// stored state (the pre-fix shape; with nothing stored, it applies nothing); dies. ***
    @MainActor
    func test_theRelayDeliversTheValueItWasGivenOnceThroughSwiftUI() throws {
        final class Box { var applied: [SettlementService.SettleResult] = [] }
        let first = Box()
        let window = try Self.hostingWindow(Color.clear.titheReceivesConsequenceResults { first.applied.append($0) })
        RunLoop.main.run(until: Date().addingTimeInterval(0.2))

        RedesignConsequenceClaimFlow.Relay.shared.report(.pendingWitness)
        RunLoop.main.run(until: Date().addingTimeInterval(0.2))
        XCTAssertEqual(first.applied, [.pendingWitness], "delivered at once, once")

        let second = Box()
        let later = try Self.hostingWindow(Color.clear.titheReceivesConsequenceResults { second.applied.append($0) })
        RunLoop.main.run(until: Date().addingTimeInterval(0.2))
        XCTAssertEqual(second.applied, [], "nothing is left in the relay to surface on a later subscriber")
        XCTAssertEqual(first.applied, [.pendingWitness], "and nothing is delivered twice")
        window.isHidden = true
        later.isHidden = true
    }

    /// A view hosted in a real window so SwiftUI installs its `.onReceive` subscription.
    @MainActor
    private static func hostingWindow<V: View>(_ view: V) throws -> UIWindow {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first,
                                  "the test host has a window scene")
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: 100, height: 100)
        window.rootViewController = UIHostingController(rootView: view)
        window.isHidden = false
        window.layoutIfNeeded()
        return window
    }

    /// A queued gift is dropped, never started, unless it is still the open gift in the store, and
    /// a new cover presentation starts with none queued.
    @MainActor
    func test_aQueuedGiftStartsOnlyIfStillOpenAndANewCoverClearsIt() throws {
        let now = Date()
        let gift = ConsequenceRecord(id: UUID(), triggeredAt: now.addingTimeInterval(-60), method: .cause, amountOrGoal: 25, goalType: nil, outcome: .owed)
        let other = ConsequenceRecord(id: UUID(), triggeredAt: now.addingTimeInterval(-30), method: .cause, amountOrGoal: 25, goalType: nil, outcome: .owed)
        XCTAssertTrue(RedesignConsequenceClaimFlow.giftStillOpen(gift, records: [gift], now: now))
        XCTAssertFalse(RedesignConsequenceClaimFlow.giftStillOpen(gift, records: [], now: now), "gone from the store")
        XCTAssertFalse(RedesignConsequenceClaimFlow.giftStillOpen(gift, records: [gift, other], now: now), "not the open gift now")
        let relay = RedesignConsequenceClaimFlow.Relay.shared
        relay.requestGift(gift)
        relay.clearPendingGift()
        XCTAssertNil(relay.takePendingGift())
        let chain = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignExitChain.swift"))
        XCTAssertTrue(chain.contains(".onAppear { RedesignConsequenceClaimFlow.Relay.shared.clearPendingGift() }"))
    }

    /// B3 fix round (minor): each node draws the amount of the record it acts on.
    @MainActor
    func test_eachConsequenceNodeDrawsItsOwnRecordsAmount() {
        let now = Date()
        let open = ConsequenceRecord(id: UUID(), triggeredAt: now.addingTimeInterval(-60), method: .future, amountOrGoal: 40, goalType: nil, outcome: .owed)
        let gift = ConsequenceRecord(id: UUID(), triggeredAt: now.addingTimeInterval(-30), method: .cause, amountOrGoal: 15, goalType: nil, outcome: .owed)
        XCTAssertEqual(RedesignExitChain.drawnRecord(node: .claim, records: [open, gift], now: now)?.amountOrGoal, 40)
        XCTAssertEqual(RedesignExitChain.drawnRecord(node: .giftIncomplete, records: [open, gift], now: now)?.amountOrGoal, 15)
        XCTAssertEqual(RedesignExitChain.drawnRecord(node: .given, records: [open, gift], now: now)?.amountOrGoal, 15)
        let chain = Self.codeOnly(try! Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignExitChain.swift"))
        XCTAssertTrue(chain.contains("amountLabel(amount: record?.amountOrGoal ?? onboardingState.titheAmount)"))
    }

    /// The record acted on is the newest open one of the method.
    ///
    /// *** NAMED MUTANT `e4-oldest`: `.min` in place of `.max`; dies. ***
    func test_theClaimActsOnTheNewestOpenRecordOfItsMethod() {
        let now = Date()
        let old = ConsequenceRecord(id: UUID(), triggeredAt: now.addingTimeInterval(-3_600), method: .future, amountOrGoal: 10, goalType: nil, outcome: .owed)
        let new = ConsequenceRecord(id: UUID(), triggeredAt: now.addingTimeInterval(-60), method: .future, amountOrGoal: 40, goalType: nil, outcome: .owed)
        let gift = ConsequenceRecord(id: UUID(), triggeredAt: now.addingTimeInterval(-30), method: .cause, amountOrGoal: 25, goalType: nil, outcome: .owed)
        XCTAssertEqual(RedesignConsequenceClaimFlow.actionableRecord(records: [old, new, gift], method: .future, now: now)?.id, new.id)
        XCTAssertEqual(RedesignConsequenceClaimFlow.actionableRecord(records: [old, new, gift], method: .cause, now: now)?.id, gift.id)
        XCTAssertNil(RedesignConsequenceClaimFlow.actionableRecord(records: [gift], method: .future, now: now))
    }

    /// The claim flow reaches the rail through ONE call, B4's entry point, and nothing else; the
    /// cover injects the two services it reads.
    func test_theClaimFlowMakesExactlyTheShippedCall() throws {
        let flow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignConsequenceClaimFlow.swift"))
        XCTAssertEqual(flow.components(separatedBy: ".settle(record:").count - 1, 1)
        for banned in ["Dwolla", "Plaid", "StoreKit", "consequenceService.trigger", "attestWithLiveCapability",
                       "ObligationPolicy.claim", "ObligationPolicy.attest", ".append(", ".save(", "DonationService("] {
            XCTAssertFalse(flow.contains(banned), banned)
        }
        let app = Self.codeOnly(try Self.repositoryFile("Tithe/TitheApp.swift"))
        guard let node = app.range(of: "if let node = RedesignExitChain.consequenceConfirm(") else { return XCTFail("node arm") }
        let arm = String(app[node.lowerBound...].prefix(900))
        XCTAssertTrue(arm.contains(".environmentObject(settlementService)"))
        XCTAssertTrue(arm.contains(".environmentObject(authService)"))
    }

    /// Step 3, Task 11 and the B3 fix round (controller ruling): "Give now" records the gift and
    /// closes the cover; the gift starts in the cover's `onDismiss`, once the cover is gone, and a
    /// failed open reaches Home's notice. Ordered by independent offsets, not a literal pair.
    ///
    /// *** NAMED MUTANT `e5-settle-in-give`: `give()` calls `Self.settle(` itself; dies. ***
    /// *** NAMED MUTANT `e5-no-ondismiss`: TitheApp's cover drops the `startPendingGift` call; dies. ***
    func test_e5GivesThroughTheSameCallAfterTheCoverCloses() throws {
        XCTAssertEqual(RedesignExitChain.consequenceNode(method: .cause, outcome: .owed), .giftIncomplete)
        let flow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignConsequenceClaimFlow.swift"))
        let give = try XCTUnwrap(Self.balanced(flow, from: "private func give() {"))
        let request = try XCTUnwrap(give.range(of: "Relay.shared.requestGift(record)"))
        let finish = try XCTUnwrap(give.range(of: "finish()", options: .backwards))
        XCTAssertLessThan(request.lowerBound, finish.lowerBound, "the gift is recorded before the cover closes")
        XCTAssertFalse(give.contains("settle("), "give() never opens the gift while its cover is up")
        XCTAssertTrue(give.contains("RedesignFulfillFlow.needsCauseBeforeGiving("), "no cause set: the picker, as B4")
        let start = try XCTUnwrap(Self.balanced(flow, from: "static func startPendingGift(service: SettlementService, userId: String) {"))
        let take = try XCTUnwrap(start.range(of: "Relay.shared.takePendingGift()"))
        let open = try XCTUnwrap(start.range(of: "settle(record"))
        XCTAssertLessThan(take.lowerBound, open.lowerBound)
        XCTAssertTrue(start.contains("if case .failed = result { Relay.shared.report(result) }"), "a failed open reaches Home")
        XCTAssertEqual(flow.components(separatedBy: ".settle(record:").count - 1, 1, "one call into the rail")
        let app = Self.codeOnly(try Self.repositoryFile("Tithe/TitheApp.swift"))
        let cover = try XCTUnwrap(app.range(of: "get: { isConsequenceConfirmed || seededConsequenceConfirm },"))
        let onDismiss = try XCTUnwrap(app.range(of: "), onDismiss: {", range: cover.upperBound..<app.endIndex))
        let startCall = try XCTUnwrap(app.range(of: "RedesignConsequenceClaimFlow.startPendingGift(service: settlementService,", range: onDismiss.upperBound..<app.endIndex))
        let content = try XCTUnwrap(app.range(of: "RedesignExitChain.consequenceConfirm(", range: cover.upperBound..<app.endIndex))
        XCTAssertLessThan(startCall.lowerBound, content.lowerBound, "the gift starts in this cover's onDismiss")
        XCTAssertTrue(String(app[cover.upperBound..<onDismiss.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines) == "set: { _ in }", "onDismiss belongs to this cover")
        let flagged = String(app[content.lowerBound...].prefix(1400))
        XCTAssertTrue(flagged.contains("ConsequenceConfirmationView(autoDismisses: false)"),
                      "the shipped view stays the fallback for every pair the redesign does not draw")
    }

    /// B1 review minor (2026-09-30, after M8): the DEBUG obligation seed writes the destination
    /// role the linked check now reads, and "unlinked" clears both roles.
    func test_theObligationSeedWritesAndClearsTheDestinationRole() throws {
        let state = Self.codeOnly(try Self.repositoryFile("Tithe/OnboardingState.swift"))
        XCTAssertTrue(state.contains("_ = LinkedAccountStore().save(seeded, role: .destination)"))
        XCTAssertTrue(state.contains("LinkedAccountStore().clear(role: .destination)"))
        XCTAssertTrue(state.contains("LinkedAccountStore().clear(role: .source)"))
    }

    /// Step 3, Task 13: the earn-back phase draws E7; it refreshes on the poller's 30-second cadence
    /// from the App Group keys (never a store, never per second); its "Carry it forward instead"
    /// is M2's `chooseFitnessDebt()`.
    ///
    /// *** NAMED MUTANT `e7-per-second`: the E7 timeline ticks every second; dies. ***
    @MainActor
    func test_theEarnBackPhaseDrawsE7OnThePollersCadence() throws {
        XCTAssertEqual(RedesignExitChain.earnBackRefreshSeconds, 30)
        let chain = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignExitChain.swift"))
        let mount = try XCTUnwrap(Self.balanced(chain, from: "struct EarnBackMount: View {"))
        // DATED CORRECTION 2026-10-01 (her handoff, addendum 56): the timeline starts where the wait
        // began, so its second tick is 60 s.
        XCTAssertTrue(mount.contains("TimelineView(.periodic(from: readingSince, by: RedesignExitChain.earnBackRefreshSeconds))"))
        XCTAssertTrue(mount.contains("carryForwardAction: { sessionService.chooseFitnessDebt() }"))
        for store in ["ConsequenceStore", "loadStoredDebt", "loadAll("] {
            XCTAssertFalse(mount.contains(store), "E7 reads the App Group keys, not \(store)")
        }
        let shield = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift"))
        XCTAssertTrue(shield.contains("if case .fitnessConsequenceActive(let end) = sessionService.phase {\n                RedesignExitChain.EarnBackMount(sessionService: sessionService, scheduledEnd: end)"))
        // The M2 baseline floors the current (F2), as the mint's own read does.
        let defaults = UserDefaults(suiteName: "e7-baseline-\(UUID().uuidString)")!
        defaults.set(8_000.0, forKey: AppGroup.Keys.fitnessGoalTarget)
        defaults.set(0.0, forKey: AppGroup.Keys.fitnessGoalCurrent)
        defaults.set(FitnessGoalType.steps.rawValue, forKey: AppGroup.Keys.fitnessGoalType)
        defaults.set(3_200.0, forKey: AppGroup.Keys.fitnessEarnBackBaselineCurrent)
        XCTAssertEqual(RedesignExitChain.earnBackComponents(defaults: defaults).first?.current, 3_200)
    }

    /// Step 3 picture fixes, T6 (her review, addendum 48): on a compound E7 each track sits under
    /// its own goal. One `ForEach` over the goals draws a goal's line and then its track, so no
    /// track can drift away from the goal it measures.
    ///
    /// *** NAMED MUTANT `fixb-t6-tracks-after-lines`: all lines, then all tracks (two loops); dies. ***
    func test_e7PairsEachTrackWithItsGoal() throws {
        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        let e7 = try XCTUnwrap(Self.balanced(screens, from: "struct EarnBackScreen: View {"))
        // DATED CORRECTION 2026-10-01 (her handoff, addendum 56): the board's E7 is the `.counting`
        // frame's column; the until-line is drawn once, by `untilLineView`, for counting and reading.
        let body = try XCTUnwrap(Self.balanced(e7, from: "private var countingColumn: some View {"))
        XCTAssertEqual(body.components(separatedBy: "ForEach(").count - 1, 1, "one loop draws every goal")
        let loop = try XCTUnwrap(Self.balanced(body, from: "ForEach(Array(goals.enumerated()), id: \\.offset) { _, goal in"))
        let line = try XCTUnwrap(loop.range(of: "if let line = goal.line {"))
        let track = try XCTUnwrap(loop.range(of: "Track(fraction: goal.fraction)"))
        XCTAssertLessThan(line.lowerBound, track.lowerBound, "a goal's line, then its track")
        // 2026-09-30 (fix-c, batch B review): the loop's track is the only one the body draws.
        //
        // *** NAMED MUTANT `fixc-extra-track` (a second `Track(fraction:)` after the loop): dies. ***
        XCTAssertEqual(body.components(separatedBy: "Track(").count - 1, 1, "one track, inside the loop")
        let figure = try XCTUnwrap(body.range(of: "TitheExitGateFigure("))
        let loopStart = try XCTUnwrap(body.range(of: "ForEach("))
        let until = try XCTUnwrap(body.range(of: "untilLineView"))
        XCTAssertLessThan(figure.lowerBound, loopStart.lowerBound, "the figure, then the goals")
        XCTAssertLessThan(loopStart.lowerBound, until.lowerBound, "the goals, then the until-line")
        for retired in ["otherGoals", "fractions"] {
            XCTAssertFalse(e7.contains(retired), "E7 no longer splits lines from tracks (\(retired))")
        }
    }

    /// Her E7 frames (addendum 56). Reading: P-176 in the hero's place, no figure and no track,
    /// P-137 and "Carry it forward instead" kept. No goal: her headline and line (the FINAL
    /// unreadable sub, split), P-163, P-182, the settings action; no carry link. The mount reads
    /// the first-read signal and its own clock.
    ///
    /// *** NAMED MUTANTS `e7r-figure-while-reading` (`TitheExitGateFigure(` in `readingColumn`),
    /// `e7r-track-while-reading` (`Track(` in `readingColumn`), `e7n-carry` (the carry link in
    /// `noGoalColumn`), `e7n-no-settings` (the settings link deleted) and `e7m-unread` (the mount
    /// passes `isAwaitingFirstRead: false`): each dies. ***
    func test_e7FramesFollowHerHandoff() throws {
        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        let e7 = try XCTUnwrap(Self.balanced(screens, from: "struct EarnBackScreen: View {"))
        let body = try XCTUnwrap(Self.balanced(e7, from: "var body: some View {"))
        XCTAssertTrue(body.contains("case .counting: countingColumn"))
        XCTAssertTrue(body.contains("case .reading: readingColumn"))
        XCTAssertTrue(body.contains("case .noGoal: noGoalColumn"))
        let reading = try XCTUnwrap(Self.balanced(e7, from: "private var readingColumn: some View {"))
        XCTAssertTrue(reading.contains("Text(readingLine)"))
        // P-184 (addendum 65): the mount passes the mapping's line. *** NAMED MUTANT `p184-unwired`
        // (the mount omits `readingLine:`): dies. ***
        let p184Mount = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignExitChain.swift"))
        XCTAssertTrue(p184Mount.contains("readingLine: RedesignSessionLoopMapping.readingLine(for: components)"))
        XCTAssertTrue(reading.contains(".font(TitheTypography.displayHeadline)"))
        XCTAssertFalse(reading.contains("TitheExitGateFigure("))
        XCTAssertFalse(reading.contains("Track("))
        XCTAssertTrue(reading.contains("untilLineView"))
        XCTAssertTrue(reading.contains("carryForwardLink"))
        let noGoal = try XCTUnwrap(Self.balanced(e7, from: "private var noGoalColumn: some View {"))
        for needle in ["Text(Copy.unreadableHeadline)", "Text(Copy.unreadableLine)", "bodyLine(Copy.healthUnreadable)",
                       "if let endTimeLine { bodyLine(endTimeLine) }",
                       "TitheQuietLink(Copy.settingsAction, font: TitheTypography.linkMedium16, action: openSettingsAction)"] {
            XCTAssertTrue(noGoal.contains(needle), needle)
        }
        // DATED CORRECTION 2026-10-01 (fix round 1, payments review; controller ruling): the no-goal
        // frame also draws on the 60 s timeout while earn back is still deciding, when a goal IS on
        // record and its gap is real, so the carry link is drawn whenever a goal is on record and
        // omitted only when none is (her "no readable gap to carry").
        //
        // *** NAMED MUTANT `pay-no-carry-with-goal` (the link deleted from `noGoalColumn`): dies. ***
        XCTAssertTrue(noGoal.contains("if !goals.isEmpty { carryForwardLink }"), "a goal on record: its gap can be carried")
        // DATED CORRECTION 2026-10-02 (fix round 3, controller ruling): the old pin that the no-goal
        // frame never draws `untilLineView` is retired. On the 60 s timeout a goal IS on record, and the
        // true line is P-137 (the goal and the end), not P-182 (FINAL, addendum 65), which names no
        // goal and so would drop it. P-182 is drawn only with no goal on record.
        //
        // *** NAMED MUTANT `p182-with-goal` (P-182 drawn whatever is on record): dies. ***
        XCTAssertTrue(noGoal.contains("if goals.isEmpty {\n                if let endTimeLine { bodyLine(endTimeLine) }\n            } else {\n                untilLineView\n            }"),
                      "P-182 only with no goal on record; with one, P-137")
        XCTAssertEqual(noGoal.components(separatedBy: "untilLineView").count - 1, 1, "P-137 drawn once, in the goal-on-record branch")
        XCTAssertEqual(EarnBackScreen.Metrics.lineGap, 8)
        let chain = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignExitChain.swift"))
        let mount = try XCTUnwrap(Self.balanced(chain, from: "struct EarnBackMount: View {"))
        XCTAssertTrue(mount.contains("@ObservedObject private var firstRead = EarnBackFirstRead.shared"))
        // DATED CORRECTION 2026-10-01 (fix round 1, I4): the mount's frame is drawn by one helper,
        // and the wait restarts on `.active` only if the frame as left was still reading (R-E7-2 kept
        // for the wait; once the no-goal frame has been reached it is not wound back).
        //
        // *** NAMED MUTANT `i4-reset-always` (`restartsReadingWait` ignores the frame): dies. ***
        XCTAssertTrue(mount.contains("isAwaitingFirstRead: firstRead.isAwaitingFirstRead"))
        XCTAssertTrue(mount.contains("readingSince: readingSince, now: now"))
        XCTAssertTrue(mount.contains("frame: frame(hasGoal: !labels.goals.isEmpty, now: context.date)"))
        // DATED CORRECTION 2026-10-01 (fix round 2, N2): the transition rule is the pure
        // `readingWaitStep`, so the inactive step back cannot overwrite the frame as left.
        //
        // *** NAMED MUTANT `n2-record-on-inactive` (see `test_theReadingWaitSurvivesTheInactiveStepBackAfterALongAbsence`). ***
        XCTAssertTrue(mount.contains(".onChange(of: scenePhase) { old, new in"))
        XCTAssertTrue(mount.contains("wasActive: old == .active, isActive: new == .active, frameWhenLeft: frameWhenLeft,"))
        XCTAssertTrue(mount.contains("frameNow: frame(hasGoal: hasGoalNow, now: Date()))"))
        XCTAssertTrue(mount.contains("if step.restartsWait { readingSince = Date() }"), "R-E7-2")
        XCTAssertTrue(mount.contains("openSettingsAction: { RedesignShieldFlow.openSettings() }"))
    }

    /// Her E7 words, each from its one source: P-176; the FINAL unreadable sub split in her two
    /// places; P-163 by reference; P-182 FINAL (addendum 65); R-H3's label "Open Settings" until her phone
    /// finds Health on Tithe's page, then P-181.
    ///
    /// *** NAMED MUTANTS `e7c-retyped` (the halves typed out in `ConsequenceScreens.swift`) and
    /// `e7c-p181-early` (`tithePageListsHealth = true`): each dies. ***
    func test_e7WordsComeFromTheirSources() throws {
        XCTAssertEqual(EarnBackScreen.Copy.readingSteps, "Reading your steps.")              // P-176
        XCTAssertEqual(EarnBackScreen.Copy.unreadableHeadline, "Nothing is lost.")
        XCTAssertEqual(EarnBackScreen.Copy.unreadableLine, "It just can't be shown yet.")
        XCTAssertEqual(EarnBackScreen.Copy.healthUnreadable, "Apple Health couldn't be read.")  // P-163
        XCTAssertEqual(EarnBackScreen.Copy.untilTimeFormat, "Apps stay shielded until %@.")   // P-182 FINAL, addendum 65
        XCTAssertEqual(EarnBackScreen.Copy.openHealthSettings, "Open Health settings")        // P-181
        XCTAssertFalse(EarnBackScreen.Copy.tithePageListsHealth, "off until her phone check (R-H3)")
        XCTAssertEqual(EarnBackScreen.Copy.settingsAction, "Open Settings")
        let raw = try Self.repositoryFile("Tithe/Screens/Redesign/ConsequenceScreens.swift")
        // 2026-10-02 (fix round 3): the line is everything after the first sentence, not `[1]` (which
        // traps on a one-sentence source).
        //
        // *** NAMED MUTANT `e7c-index-1` (`[1]` back): dies. ***
        XCTAssertTrue(raw.contains(".dropFirst().joined(separator: \" \")"))
        XCTAssertFalse(raw.contains("unreadableSub)[1]"))
        XCTAssertFalse(raw.contains("\"Nothing is lost.\""))
        XCTAssertFalse(raw.contains("It just can't be shown yet."))
        XCTAssertEqual(raw.components(separatedBy: "Apple Health couldn't be read.").count - 1, 1, "P-163 typed once, in E9's sheet")
        XCTAssertEqual(TitheQuietLink.Metrics.height, 44, "every quiet action has a 44 pt hit area")
    }

    /// Her E8c (addendum 56): the delivered figure at 96 over "of 8,000 steps delivered", a 6pt bar
    /// at cream 45% on cream 15% (never red or green), then P-139, P-155's second sentence and P-177
    /// at 19, 8 apart, and "Done". R-E8c-1: a further goal still short is a line over its own bar.
    /// The bar's 45% fill is her explicit cream (the 55% floor governs text, not this bar).
    ///
    /// *** NAMED MUTANTS `e8c-red-bar` (the fill on `TitheDark.red`), `e8c-headline-44` (P-139 on
    /// `displayHeadline`), `e8c-no-apps-open` (P-177 not drawn) and `e8c-no-hero` (the hero on
    /// `.standard`): each dies. ***
    func test_e8cFollowsHerHandoff() throws {
        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        let carried = try XCTUnwrap(Self.balanced(screens, from: "struct ConsequenceCarriedScreen: View {"))
        let passed = try XCTUnwrap(Self.balanced(carried, from: "private var passed: some View {"))
        XCTAssertTrue(passed.contains("TitheExitGateFigure(value: row.delivered, label: Copy.passedCaption(row), scale: .large)"))
        XCTAssertTrue(passed.contains("PassedBar(fraction: row.fraction)"))
        let lines = try XCTUnwrap(Self.balanced(passed, from: "VStack(alignment: .leading, spacing: Metrics.passedLineGap) {"))
        let p139 = try XCTUnwrap(lines.range(of: "passedSentence(Copy.headline(for: .expired))"))
        let record = try XCTUnwrap(lines.range(of: "passedSentence(Copy.onRecordLine)"))
        let open = try XCTUnwrap(lines.range(of: "passedSentence(Copy.appsOpenLine)"))
        XCTAssertLessThan(p139.lowerBound, record.lowerBound)
        XCTAssertLessThan(record.lowerBound, open.lowerBound)
        XCTAssertFalse(passed.contains("displayHeadline"), "P-139 is a body line now")
        let bar = try XCTUnwrap(Self.balanced(carried, from: "private struct PassedBar: View {"))
        XCTAssertTrue(bar.contains("Capsule().fill(TitheDark.passedFill)"))
        XCTAssertTrue(bar.contains("Capsule().fill(TitheDark.ink.opacity(TitheOpacity.light))"))
        XCTAssertFalse(bar.contains(".red") || bar.contains("green") || bar.contains("skye"))
        let sentence = try XCTUnwrap(Self.balanced(carried, from: "private func passedSentence(_ text: String) -> some View {"))
        XCTAssertTrue(sentence.contains(".font(TitheTypography.subLarge)"))
        XCTAssertTrue(sentence.contains(".titheLineBox(.labelLarge)"))
        XCTAssertEqual(ConsequenceCarriedScreen.Metrics.passedLineGap, 8)
        XCTAssertEqual(ConsequenceCarriedScreen.Metrics.passedTrackHeight, 6)
        XCTAssertEqual(ConsequenceCarriedScreen.Copy.appsOpenLine, "Your apps are open.")          // P-177
        XCTAssertEqual(ConsequenceCarriedScreen.Copy.onRecordLine, "It stays on the record.")      // P-155, second sentence
        let row = ConsequenceCarriedScreen.Row(delivered: "4,500", target: "8,000", deliveredLabel: "steps delivered", fraction: 0.56)
        XCTAssertEqual(ConsequenceCarriedScreen.Copy.passedCaption(row), "of 8,000 steps delivered")
        XCTAssertEqual(ConsequenceCarriedScreen.Copy.passedFurtherLine(row), "4,500 of 8,000 steps delivered")
        let design = Self.codeOnly(try Self.repositoryFile("Tithe/Design/TitheDesignSystem.swift"))
        XCTAssertTrue(design.contains("static let passedFill = ink.opacity(0.45)"))
    }

    /// E8c's VoiceOver shape (carried from E7's review): the hero group is the screen's one header
    /// and the focus lead on appear (with no figure, the three-line group is the lead and header);
    /// the three body lines are one group; P-139 is not a second header; "Done" is the quiet-tone
    /// pill (E8's own, 44 pt or more).
    ///
    /// *** NAMED MUTANTS `e8c-no-header` (the hero's header trait removed), `e8c-no-focus` (the
    /// lead never focused) and `e8c-lines-apart` (the three lines not combined): each dies. ***
    func test_e8cReadsAsOneHeaderAndOneBodyGroup() throws {
        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        let carried = try XCTUnwrap(Self.balanced(screens, from: "struct ConsequenceCarriedScreen: View {"))
        let passed = try XCTUnwrap(Self.balanced(carried, from: "private var passed: some View {"))
        let hero = try XCTUnwrap(Self.balanced(passed, from: "if index == 0 {"))
        XCTAssertTrue(hero.contains(".accessibilityAddTraits(.isHeader)"), "the hero group is the header")
        XCTAssertTrue(hero.contains(".accessibilityFocused($lead, equals: .hero)"), "and the focus lead")
        let lines = try XCTUnwrap(Self.balanced(passed, from: "VStack(alignment: .leading, spacing: Metrics.passedLineGap) {"))
        XCTAssertFalse(lines.contains(".accessibilityAddTraits"), "P-139 is not a second header")
        XCTAssertTrue(passed.contains(".accessibilityElement(children: .combine)"), "the three lines read as one group")
        XCTAssertTrue(passed.contains(".accessibilityAddTraits(rows.isEmpty ? .isHeader : [])"), "with no figure the group is the header")
        XCTAssertTrue(passed.contains(".accessibilityFocused($lead, equals: .lines)"), "and the lead")
        XCTAssertTrue(carried.contains("lead = rows.isEmpty ? .lines : .hero"), "focus lands on appear")
        XCTAssertTrue(passed.contains("TithePillButton(Copy.cta, style: .quietTone, action: doneAction)"))
        XCTAssertGreaterThanOrEqual(TithePillButton.Metrics.height(for: .quietTone), 44, "Done keeps a 44 pt target")
    }

    /// Fix round 1, C1 (VoiceOver review): a frame change is heard. A frame change posts a screen
    /// change and moves focus to the new lead.
    ///
    /// DATED CORRECTION 2026-10-02 (fix round 3): a cover that opens now focuses its lead in every
    /// frame, the way U2 and E8c do, and the reading-only `Announcement` is gone (focus on the P-176
    /// header speaks it), so `announcesOnAppear` is retired.
    ///
    /// *** NAMED MUTANTS `c1-silent` (the frame change handler deleted, or `movesFocus` returning
    /// false) and `e7-no-appear-focus` (the appear focus deleted): each dies. ***
    func test_e7FrameChangesAreAnnouncedToVoiceOver() throws {
        typealias E = EarnBackScreen
        XCTAssertTrue(E.movesFocus(from: .reading, to: .noGoal))
        XCTAssertTrue(E.movesFocus(from: .reading, to: .counting))
        XCTAssertFalse(E.movesFocus(from: .counting, to: .counting))
        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        let e7 = try XCTUnwrap(Self.balanced(screens, from: "struct EarnBackScreen: View {"))
        XCTAssertTrue(e7.contains("@AccessibilityFocusState private var leadFocused: Bool"))
        let appear = try XCTUnwrap(Self.balanced(e7, from: ".onAppear {"))
        XCTAssertTrue(appear.contains("DispatchQueue.main.async { leadFocused = true }"), "every frame's lead is focused on appear")
        XCTAssertFalse(appear.contains("Announcement"), "the focus move speaks the lead; an announcement would say it twice")
        XCTAssertFalse(e7.contains("announcesOnAppear"))
        let change = try XCTUnwrap(Self.balanced(e7, from: ".onChange(of: frame) { old, new in"))
        XCTAssertTrue(change.contains("if Self.movesFocus(from: old, to: new) {"))
        XCTAssertTrue(change.contains("AccessibilityNotification.ScreenChanged().post()"))
        XCTAssertTrue(change.contains("DispatchQueue.main.async { leadFocused = true }"))
        XCTAssertFalse(change.contains("Announcement"), "the focus move speaks the lead")
        let counting = try XCTUnwrap(Self.balanced(e7, from: "private var countingColumn: some View {"))
        let reading = try XCTUnwrap(Self.balanced(e7, from: "private var readingColumn: some View {"))
        let noGoal = try XCTUnwrap(Self.balanced(e7, from: "private var noGoalColumn: some View {"))
        // DATED CORRECTION 2026-10-02 (fix round 3): the figureless counting lead is ONE `untilLineView`
        // (a single identity) whose header trait and focus binding follow `figure == nil`, not an
        // if/else of two copies. The binding is `leadFocused` only when it leads.
        //
        // *** NAMED MUTANT `n3-no-figureless-lead` (the until-line's `leadFocused` binding deleted):
        // dies; `n3-two-identities` (the if/else of two untilLineView copies back): dies. ***
        XCTAssertTrue(counting.contains("untilLineView\n            .accessibilityAddTraits(figure == nil ? .isHeader : [])\n            .accessibilityFocused(figure == nil ? $leadFocused : $notLeadFocused)"))
        XCTAssertEqual(counting.components(separatedBy: "untilLineView").count - 1, 1, "one until-line, one identity")
        XCTAssertFalse(counting.contains("if figure == nil { untilLineView"))
        for (name, column) in [("counting", counting), ("reading", reading), ("noGoal", noGoal)] {
            XCTAssertEqual(column.components(separatedBy: ".accessibilityFocused($leadFocused)").count - 1, 1, "\(name) has one lead")
        }
        XCTAssertEqual(counting.components(separatedBy: "$leadFocused").count - 1, 2, "the figure's, and the figureless until-line's")
    }

    /// Fix round 1, I2 (house law: screen changes dissolve): E7's frames cross-fade, opacity only,
    /// and keep the cross-fade under Reduce Motion (a cross-fade is what Reduce Motion substitutes
    /// for movement), by the U2 swap's own `reduceMotion ? dissolve : dissolve` form, which the
    /// Reduce Motion sweep reads. `TitheAnimation.motion` would cut. `dissolve` is
    /// `easeInOut(durationSlow)`, 0.4 s.
    ///
    /// *** NAMED MUTANTS `i2-no-transition` (a column's `.transition(.opacity)` deleted) and
    /// `i2-cuts-under-reduce-motion` (`reduceMotion ? nil : dissolve`): each dies. ***
    func test_e7FramesDissolve() throws {
        XCTAssertEqual(TitheAnimation.durationSlow, 0.4)
        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        let e7 = try XCTUnwrap(Self.balanced(screens, from: "struct EarnBackScreen: View {"))
        let body = try XCTUnwrap(Self.balanced(e7, from: "var body: some View {"))
        for column in ["countingColumn", "readingColumn", "noGoalColumn"] {
            XCTAssertTrue(body.contains("\(column).transition(.opacity)"), "\(column) fades")
        }
        XCTAssertTrue(body.contains(".animation(reduceMotion ? TitheAnimation.dissolve : TitheAnimation.dissolve, value: frame)"))
        XCTAssertTrue(e7.contains("@Environment(\\.accessibilityReduceMotion) private var reduceMotion"))
        XCTAssertFalse(e7.contains("TitheAnimation.motion("), "motion() cuts under Reduce Motion; E7 cross-fades")
    }

    /// Fix round 1, M1 (VoiceOver review): the no-goal frame is read as two sentences, not four
    /// fragments: the headline with its line, and P-163 with P-182, each one combined element. The
    /// headline and line keep the column's 22 between them.
    ///
    /// *** NAMED MUTANTS `m1-headline-ungrouped` and `m1-body-ungrouped` (a `.combine` deleted): each dies. ***
    func test_e7NoGoalLinesAreGroupedForVoiceOver() throws {
        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        let e7 = try XCTUnwrap(Self.balanced(screens, from: "struct EarnBackScreen: View {"))
        let noGoal = try XCTUnwrap(Self.balanced(e7, from: "private var noGoalColumn: some View {"))
        XCTAssertEqual(noGoal.components(separatedBy: ".accessibilityElement(children: .combine)").count - 1, 2)
        let head = try XCTUnwrap(Self.balanced(noGoal, from: "VStack(alignment: .leading, spacing: Metrics.gap) {"))
        XCTAssertTrue(head.contains("Text(Copy.unreadableHeadline)"))
        XCTAssertTrue(head.contains("Text(Copy.unreadableLine)"))
        XCTAssertTrue(head.contains(".accessibilityAddTraits(.isHeader)"))
        let afterHead = try XCTUnwrap(noGoal.range(of: "Text(Copy.unreadableLine)"))
        XCTAssertTrue(noGoal[afterHead.upperBound...].contains(".accessibilityElement(children: .combine)\n        .accessibilityFocused($leadFocused)"),
                      "the headline group is the lead")
        let body = try XCTUnwrap(Self.balanced(noGoal, from: "VStack(alignment: .leading, spacing: Metrics.lineGap) {"))
        XCTAssertTrue(body.contains("bodyLine(Copy.healthUnreadable)"))
        XCTAssertTrue(body.contains("if let endTimeLine { bodyLine(endTimeLine) }"))
        // DATED CORRECTION 2026-10-02 (fix round 3): the group now ends with the `else { untilLineView }`
        // branch (P-137 with a goal on record), so the combined element closes after it.
        let afterBody = try XCTUnwrap(noGoal.range(of: "untilLineView\n            }"))
        XCTAssertTrue(noGoal[afterBody.upperBound...].hasPrefix("\n        }\n        .accessibilityElement(children: .combine)"))
    }

    /// Fix round 1, tidy-ups: every place that names P-182 states its status (FINAL by addendum 65,
    /// her word 2026-10-08; it was PROPOSED, addendum 57), and E7's
    /// comments describe the code as it is now (the quiet link's 66%, the restore's first read).
    ///
    /// *** NAMED MUTANTS `t8-p182-uncited` (a P-182 comment without "FINAL, addendum 65") and
    /// `t8-stale-comment` (the old zero-current sentence or the old 70%): each dies. ***
    func test_e7CommentsCiteTheirStatusAndMatchTheCode() throws {
        var named = 0
        for path in ["Tithe/Screens/Redesign/ConsequenceScreens.swift",
                     "Tithe/Screens/Redesign/Integration/RedesignExitChain.swift",
                     "Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift",
                     "Tithe/Debug/DebugScreenRouter.swift"] {
            for (index, line) in try Self.repositoryFile(path).components(separatedBy: "\n").enumerated() where line.contains("P-182") {
                named += 1
                XCTAssertTrue(line.contains("FINAL, addendum 65"), "\(path):\(index + 1) names P-182 without its status")
            }
        }
        XCTAssertGreaterThanOrEqual(named, 5, "the sweep found the P-182 sites")
        let screens = try Self.repositoryFile("Tithe/Screens/Redesign/ConsequenceScreens.swift")
        XCTAssertFalse(screens.contains("Carry it forward instead\" (Medium 16 at 70%"))
        XCTAssertFalse(screens.contains("(Medium 16 at 70%, centred)"))
        XCTAssertTrue(screens.contains("(Medium 16 at 66%, `TitheOpacity.soft`, centred)"))
        XCTAssertEqual(TitheOpacity.soft, 0.66)
        let chain = try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignExitChain.swift")
        XCTAssertFalse(chain.contains("the current reads zero"))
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

    /// REWRITTEN 2026-09-30 (step 3, M1, founder conversion, register section T addendum 45). Was
    /// `test_theFitnessNodeShowsForAFirstBreakOnly` over `showsFitnessNode`, which is gone: the
    /// redesign E6 draws every fitness break, and `FitnessExitDecisionView` is built only on the
    /// release route. M1 test (a).
    ///
    /// *** NAMED MUTANT `m1-if-let`: restore the `if let node … else FitnessExitDecisionView()`; dies. ***
    func test_theFitnessCoverDrawsE6ForEveryBreakUnderTheFlag() throws {
        let app = Self.codeOnly(try Self.repositoryFile("Tithe/TitheApp.swift"))
        guard let cover = app.range(of: "get: { sessionService.phase == .fitnessExitDecision }"),
              let flag = app.range(of: "#if REDESIGN_ENABLED", range: cover.upperBound..<app.endIndex),
              let elseArm = app.range(of: "#else", range: flag.upperBound..<app.endIndex),
              let end = app.range(of: "#endif", range: elseArm.upperBound..<app.endIndex) else {
            return XCTFail("the fitness cover's flag arms were not found")
        }
        let flagged = String(app[flag.upperBound..<elseArm.lowerBound])
        XCTAssertFalse(flagged.contains("FitnessExitDecisionView()"), "the shipped view is off the live route")
        XCTAssertTrue(flagged.contains("RedesignExitChain.fitnessExit(sessionService: sessionService)"))
        XCTAssertFalse(flagged.contains("if let"), "E6 is unconditional")
        XCTAssertTrue(String(app[elseArm.upperBound..<end.lowerBound]).contains("FitnessExitDecisionView()"),
                      "the release route keeps the shipped view")
        let chain = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignExitChain.swift"))
        XCTAssertFalse(chain.contains("showsFitnessNode"))
        XCTAssertFalse(chain.contains("currentWeeklyBreakCount"), "no count read decides the screen")
        for call in ["case .earnBack: sessionService.chooseFitnessEarnBack()",
                     "case .carryForward: sessionService.chooseFitnessDebt()",
                     "case .keepReclaiming: sessionService.reapplyShields()",
                     "dischargedAction: { sessionService.chooseFitnessDebt() }"] {
            XCTAssertTrue(chain.contains(call), call)
        }
    }

    /// DATED CORRECTION 2026-09-30 (step 3, Task 11): a gift that did not complete (`.cause`,
    /// `.owed`) now draws E5 instead of the shipped fallback.
    func test_theConfirmationNodeAppliesToAFutureOwedAndACauseCompletedOnly() {
        XCTAssertEqual(RedesignExitChain.consequenceNode(method: .future, outcome: .owed), .claim)
        XCTAssertEqual(RedesignExitChain.consequenceNode(method: .cause, outcome: .completed), .given)
        XCTAssertEqual(RedesignExitChain.consequenceNode(method: .cause, outcome: .owed), .giftIncomplete)
        XCTAssertTrue(RedesignExitChain.consequenceNodeApplies(method: .future, outcome: .owed))
        XCTAssertTrue(RedesignExitChain.consequenceNodeApplies(method: .cause, outcome: .completed))
        XCTAssertTrue(RedesignExitChain.consequenceNodeApplies(method: .cause, outcome: .owed))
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

        // The fallback is the member's own durable goal, not the session record.
        let source = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        XCTAssertTrue(source.contains("return Self.storedGoal()"), "the fallback is the member's own store")
    }

    /// Fix wave, item 6 (whole-plan review I-1; ruling S-10). The review's fallback and the
    /// SESSION must state the same obligation. One tap after this screen,
    /// `SessionService.swift:1788` arms the session from `CompoundFitnessGoal.fromOnboarding()`,
    /// which defaults an ABSENT benchmark key to the policy floor (8,000 steps) and applies
    /// `FitnessGoalMigration` on the way. The old `storedGoal()` read the raw key instead and
    /// answered (nil, 0) for that member, so the review said "0 goal" while the session they
    /// were about to start was an 8,000-step obligation. It composes from the same factory the
    /// two shipped siblings already read (`CommitReviewView.swift:160`,
    /// `CommitPathsView.swift:229`) — a READ of a money-path type, never an edit of one.
    ///
    /// *** NAMED MUTANT (fw-stored-nil) — `storedGoal()` answers (nil, 0) unconditionally: dies here. ***
    func test_theStoredGoalAgreesWithTheGoalTheSessionWillArm() throws {
        // (a) a member with their own benchmark.
        Self.seedGoalSources(self, storedType: .steps, storedBenchmark: 9_000,
                             recordType: "exerciseMinutes", recordTarget: 45)
        var armed = try XCTUnwrap(CompoundFitnessGoal.fromOnboarding(), "the session's own goal")
        var stored = RedesignSetupFlow.storedGoal()
        XCTAssertEqual(stored.type, armed.primary.type, "the unit the session will arm")
        XCTAssertEqual(stored.target, armed.primary.target, "and that unit's target")
        XCTAssertEqual(stored.target, 9_000)

        // (b) a member who has never set one: the factory answers the policy FLOOR, so the
        // review states the floor too. "0 goal" would be a statement about a session that does
        // not exist — the member is one tap from an 8,000-step obligation.
        AppGroup.defaults.removeObject(forKey: AppGroup.Keys.stepsBenchmark)
        armed = try XCTUnwrap(CompoundFitnessGoal.fromOnboarding())
        stored = RedesignSetupFlow.storedGoal()
        XCTAssertEqual(stored.type, armed.primary.type)
        XCTAssertEqual(stored.target, armed.primary.target)
        XCTAssertEqual(stored.target, Double(FitnessGoalPolicy.stepsFloor), "the policy floor, 8,000")

        // And that is what the review RENDERS: the floor in native units, never "0 goal".
        let none = RedesignSetupFlow.reviewGoal(method: .wellbeing, chosenGoal: nil)
        XCTAssertEqual(Self.titheCell(method: .wellbeing, goal: none), "8,000 steps")
        XCTAssertNotEqual(Self.titheCell(method: .wellbeing, goal: none),
                          LedgerNarrative.movementPhrase(goalType: nil, amount: 0),
                          "F-20's '0 goal' is gone from this route, and no string was minted to replace it")
        // Still not the session record: it says 45 minutes and neither figure is that.
        XCTAssertNotEqual(Self.titheCell(method: .wellbeing, goal: none), "45 min",
                          "the App Group session-record keys are not read")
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
            if boardLayout { persistSelection(activitySelection) }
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
            memberDestinationName: nil,
            goalType: .steps,
            goalTarget: 11_627,
            charityName: "American Red Cross"
        )
        XCTAssertEqual(mine[.future], "Ally savings 4021", "the linked account the member actually linked")
        // Step 3, Task 6 (DATED CORRECTION, 2026-09-30): P-121, "%@ steps, Apple Health".
        XCTAssertEqual(mine[.fitness], "11,627 steps, Apple Health", "the goal in native units, then P-121's source")
        XCTAssertEqual(mine[.fitness], LedgerNarrative.movementPhrase(goalType: .steps, amount: 11_627) + ", Apple Health")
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
            memberDestinationName: nil,
            goalType: nil,
            goalTarget: 0,
            charityName: nil
        )
        // A2 fix round, item 4 (DATED CORRECTION 2026-09-30): Future's fallback is the resolver's
        // "your financial future" (addendum 36, FINAL), not the destination type's account label.
        XCTAssertEqual(empty[.future], DestinationNaming.noAccountFallback)
        XCTAssertEqual(empty[.fitness], "Apple Health", "the shipped fitness fallback")
        XCTAssertNotEqual(empty[.fitness], LedgerNarrative.movementPhrase(goalType: nil, amount: 0),
                          "no goal is not a zero goal (ruling S-6)")
        // Final fix wave (DATED CORRECTION 2026-09-30): the resolver's one cause fallback, not
        // "your chosen cause". *** NAMED MUTANT `ff3-own-fallback` (the panel back to its own
        // literal): dies here. ***
        XCTAssertEqual(empty[.philanthropy], DestinationNaming.noCauseFallback, "the resolver's cause fallback")
        XCTAssertEqual(empty[.philanthropy], "your cause")
        let blank = RedesignSessionLoopMapping.pathDestinations(linkedDestinationName: nil, memberDestinationName: nil,
                                                                goalType: nil, goalTarget: 0, charityName: "  ")
        XCTAssertEqual(blank[.philanthropy], "your cause", "a blank name is no name (the resolver's sanitize)")
        // The member's own name for the destination comes before the fallback (the resolver's order).
        let named = RedesignSessionLoopMapping.pathDestinations(
            linkedDestinationName: nil, memberDestinationName: "My brokerage",
            goalType: nil, goalTarget: 0, charityName: nil
        )
        XCTAssertEqual(named[.future], "My brokerage")
        // The fitness fallback is the terms screen's own literal, not a second copy of it.
        XCTAssertEqual(RedesignSessionLoopMapping.Copy.fitnessDestinationFallback, "Apple Health")
    }

    /// Call site (R-3-F3): the LIVE `.paths` mount passes the mapping; the fixture route does not,
    /// so the router keeps drawing the node. Ruling S-6: the Fitness line is composed from the
    /// review's own goal chain, so the chooser and the review can never name different goals.
    func test_theLivePathsMountPassesTheMembersOwnDestinationsAndTheFixtureRouteDoesNot() throws {
        let flow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift"))
        XCTAssertTrue(flow.contains("destinations: pathDestinations"), "the live mount passes the member's own destinations")
        XCTAssertTrue(flow.contains("RedesignSessionLoopMapping.pathDestinations("), "through the mapping, not an inline switch")
        XCTAssertTrue(flow.contains("linkedDestinationName: linkedAccountName ?? onboardingState.linkedDestinationAccount?.displayName"))
        XCTAssertTrue(flow.contains("memberDestinationName: memberName ?? OnboardingStore().loadDestinationName()"))
        XCTAssertTrue(flow.contains("charityName: onboardingState.selectedCharity?.name"))
        // Ruling S-6, the one goal chain: chosen on the terms step, else the member's own store.
        // AMENDED BY TASK 3 (F-16). Task 2 wrote that chain inline here and a second time in
        // `reviewGoal`; F-16 needed it from the terms screen too, so rather than a third copy
        // both fold onto `chosenElseStoredGoal`. Same rule, one expression of it.
        XCTAssertTrue(flow.contains("Self.pathDestinations(onboardingState: onboardingState, chosenGoal: flow.chosenGoal,"),
                      "the panels read the review's own source chain")
        XCTAssertTrue(flow.contains("if let chosen { return (chosen.type, chosen.target) }\n        return Self.storedGoal()"),
                      "the chain itself: the chosen goal, else the member's own store")
        XCTAssertEqual(flow.components(separatedBy: "Self.storedGoal()").count - 1, 1,
                       "ONE goal chain in the file — the panels and the review both compose through it")
        XCTAssertTrue(flow.contains("return Self.chosenElseStoredGoal(chosenGoal)"), "the review composes through it too")
        XCTAssertEqual(RedesignSetupFlow.chosenElseStoredGoal((.steps, 11_627)).target, 11_627)
        XCTAssertEqual(RedesignSetupFlow.chosenElseStoredGoal((.steps, 11_627)).type, .steps)
        // DATED CORRECTION 2026-09-30 (step 3, Task 6): the fixture route draws the board's S2, so
        // it passes the board's three lines through the live mapping
        // (`ScreenFixtures.commitPathsDestinations`), not the Commit Flow node's `pathData`.
        let router = Self.codeOnly(try Self.repositoryFile("Tithe/Debug/DebugScreenRouter.swift"))
        let fixtureMount = try XCTUnwrap(Self.balanced(router, from: "CommitPathsScreen(", open: "(", close: ")"),
                                         "no CommitPathsScreen construction in the router")
        XCTAssertTrue(fixtureMount.contains("destinations: ScreenFixtures.commitPathsDestinations"),
                      "the fixture mount passes the board's lines through the mapping")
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

    // MARK: - F-16: the terms screen's path pill opens the chooser it always implied

    /// The build-29 device pass: the pill in the terms header draws the path name and a
    /// `chevron.down`, which reads as a dropdown — and was static. `SessionSetupView.swift:329-333`
    /// said so itself ("The chevron is DECORATIVE only this task"), so a member who wanted a
    /// different path had to leave setup entirely. It is a `Button` now, presenting the same
    /// `commitPaths` chooser the `.paths` step presents, under the flag only: the shipped route
    /// keeps the static pill until plan 9 retires the Settings switcher.
    ///
    /// *** NAMED MUTANT (t3-no-cover) — bind the cover to a constant instead of the state: dies here. ***
    func test_theTermsScreenPathPillOpensTheChooserUnderTheFlagOnly() throws {
        let setup = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/SessionSetupView.swift"))

        XCTAssertTrue(setup.contains("Button(action: { showPathChooser = true })"),
                      "the pill is a button, not a static row with a decorative chevron")
        XCTAssertTrue(setup.contains(".fullScreenCover(isPresented: $showPathChooser)"),
                      "its action presents the chooser")
        XCTAssertTrue(setup.contains("CommitPathsScreen("), "the chooser is the shipped redesign node, not a second one")
        XCTAssertTrue(setup.contains("selected: RedesignPathMapping.path(for: onboardingState.selectedMethod ?? .future)"),
                      "it opens on the member's current path, the same read the `.paths` mount makes")
        XCTAssertTrue(setup.contains("destinations: RedesignSetupFlow.pathDestinations("),
                      "F-12 holds here too: the panels name the member's own destinations, through Task 2's mapping")
        XCTAssertTrue(setup.contains("backAction: { showPathChooser = false }"), "back closes the cover")

        // Ruling S-3: no string is minted, not even an accessibility one. The label is the one
        // the NODE version of this same screen already ships for this same control, so the two
        // copies of the terms screen announce the pill identically.
        let node = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/SessionSetupScreen.swift"))
        XCTAssertTrue(node.contains("accessibilityLabel(\"\\(Copy.pathName), change path\")"),
                      "the shipped source of this label is the node's own pill")
        XCTAssertTrue(setup.contains(".accessibilityLabel(\"\\(pathShortLabel), change path\")"),
                      "the live screen says the same thing, with its own live path name")
        XCTAssertEqual(setup.components(separatedBy: ".accessibilityHint(").count - 1, 1,
                       "no hint is added: the only hint on this screen is still the length row's shipped one")

        // Both new sites sit inside `#if REDESIGN_ENABLED`, so Release compiles the static pill.
        for needle in ["@State private var showPathChooser", "Button(action: { showPathChooser = true })"] {
            guard let idx = setup.range(of: needle)?.lowerBound else { return XCTFail("missing: \(needle)") }
            let before = setup[..<idx]
            guard let lastIf = before.range(of: "#if REDESIGN_ENABLED", options: .backwards)?.lowerBound else {
                return XCTFail("missing: #if REDESIGN_ENABLED before \(needle)")
            }
            let lastEnd = before.range(of: "#endif", options: .backwards)?.lowerBound ?? before.startIndex
            XCTAssertTrue(lastIf > lastEnd, "\(needle) sits inside a REDESIGN_ENABLED block")
        }
        // ARITHMETIC: this screen carried ZERO flag sites. F-16 adds two — the state the cover is
        // bound to, and the pill itself with its cover — and fix round 1 (ruling S-8) adds the
        // third: the hero figure's `allowsHitTesting`, which protects the pill's grown target and
        // therefore has no work to do on Release. 0 + 2 + 1 = 3, each with a bare `#else`
        // (RedesignFlagPinTests).
        XCTAssertEqual(setup.components(separatedBy: "#if REDESIGN_ENABLED").count - 1, 3,
                       "SessionSetupView carries exactly three flag sites: the chooser's state, the pill, and the hero figure's hit-testing")
        // Fix wave, item 4 (whole-plan review, minor): the verbatim copy of the Release block
        // that stood here pinned the shipped route's WHITESPACE, which no rule of this plan is
        // about — the rules are "three flag sites" (above) and "every one has a bare `#else`"
        // (`RedesignFlagPinTests`), and both are pinned where they belong.
    }

    /// The pick is the same write the `.paths` step makes (`RedesignSetupFlow.swift:49`), plus the
    /// re-seed the path change forces: the stake slider's curve is per-path — $10-$200 for money,
    /// that unit's floor and cap for a Fitness unit — so a path swapped underneath a fraction
    /// seeded on the OTHER curve leaves the hero stating a figure the member never chose.
    /// `loadStateOnAppear` seeds it on first render; dismissing a cover does not re-run `onAppear`.
    /// WHEN it re-seeds is the sibling pin's concern (ruling S-9,
    /// `test_thePathPickReSeedsTheStakeOnlyWhenTheMethodActuallyChanged`).
    ///
    /// *** NAMED MUTANT (t3-pick-no-write) — drop the method write from the pick: dies here. ***
    func test_thePathPickWritesTheMembersMethodAndReSeedsTheStake() throws {
        let setup = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/SessionSetupView.swift"))
        // DATED CORRECTION 2026-09-30 (step 3, Task 7): the pick's body is `applyPathPick`, shared
        // by the two doors onto the chooser (the path pill and the board layout's destination
        // line, Q4); each door calls it and closes its own cover.
        let body = try XCTUnwrap(Self.balanced(setup, from: "private func applyPathPick(_ path: RedesignOnboardingPath) {"),
                                 "no applyPathPick")
        XCTAssertEqual(setup.components(separatedBy: "applyPathPick(path)").count - 1, 2, "both doors pick through it")
        XCTAssertTrue(setup.contains("applyPathPick(path)\n                            showPathChooser = false"))
        XCTAssertTrue(setup.contains("applyPathPick(path)\n                    boardPathChooserShown = false"))

        XCTAssertTrue(body.contains("let picked = RedesignPathMapping.method(for: path)"))
        XCTAssertTrue(body.contains("onboardingState.selectedMethod = picked"),
                      "the pick writes the member's method, the same write the `.paths` step makes")
        XCTAssertTrue(body.contains("TitheHaptics.selection()"), "the act is acknowledged, quietly")
        XCTAssertTrue(body.contains("seedStakeForCurrentPath()"), "and the stake is re-seeded onto the new path's curve")
        XCTAssertFalse(body.contains("sessionService."), "a path change starts nothing and settles nothing")

        // The re-seed is the SAME two lines `loadStateOnAppear` already ran, folded onto one
        // helper rather than copied — the shipped first render still goes through it.
        XCTAssertTrue(setup.contains("private func seedStakeForCurrentPath()"))
        XCTAssertEqual(setup.components(separatedBy: "stakeFraction = initialStakeFraction()").count - 1, 1,
                       "one seed of the fraction in the file, not a second copy")
        XCTAssertEqual(setup.components(separatedBy: "seedStakeForCurrentPath()").count - 1, 3,
                       "the declaration, `loadStateOnAppear`'s call, and the pick's")

        // The write itself: the three paths map to the three shipped methods, no fourth.
        XCTAssertEqual(RedesignPathMapping.method(for: .future), .future)
        XCTAssertEqual(RedesignPathMapping.method(for: .fitness), .wellbeing)
        XCTAssertEqual(RedesignPathMapping.method(for: .philanthropy), .cause)
    }

    /// Ruling S-9, fix round 1. The re-seed exists because the stake curve is per-path; it has no
    /// business running when the path did not change. A member who drags $25 to $120, opens the
    /// pill to look, and picks the path they are ALREADY on would otherwise land back on the
    /// terms screen with $25 — an uncommitted value they chose, thrown away by a no-op.
    ///
    /// The guard is on the METHOD, not the path argument, because that is the value the curve
    /// reads. Future -> Fitness -> Future still re-seeds twice and still loses the drag; that one
    /// is a real path change and re-seeding is the correct answer to it.
    ///
    /// Fix wave, item 5 (whole-plan review, minor: S-9 was pinned by source text only). The rule
    /// is now a function, so the pin is an exhaustive statement of it rather than a quotation of
    /// the line that happens to implement it.
    ///
    /// *** NAMED MUTANT (fw-reseed-always) — the helper answers true for every pair: dies here. ***
    func test_thePathPickReSeedsTheStakeOnlyWhenTheMethodActuallyChanged() {
        for displayed in TitheMethod.allCases {
            for picked in TitheMethod.allCases {
                XCTAssertEqual(SessionSetupView.shouldReSeedStake(from: displayed, to: picked),
                               displayed != picked,
                               "\(displayed) -> \(picked): the re-seed answers a CHANGE of curve and nothing else")
            }
        }
    }

    /// Fix wave, item 1 (whole-plan review, minor). The chooser opens on
    /// `onboardingState.selectedMethod ?? .future`, so a member whose method is still nil sees
    /// FUTURE highlighted. The guard compared against the raw optional, so that member picking
    /// the panel they were shown as current counted as a change: the re-seed fired and an
    /// uncommitted slider drag went with it. The comparison is against what the chooser
    /// DISPLAYED, which is the only value the member can have been answering.
    ///
    /// *** NAMED MUTANT (fw-wason-raw) — the pick defaults to a path the chooser never showed as
    /// current, which is the same defect the raw optional had: dies here. ***
    func test_thePathPickComparesAgainstThePathTheChooserDisplayed() throws {
        let setup = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/SessionSetupView.swift"))
        // DATED CORRECTION 2026-09-30 (step 3, Task 7): the pick's body is `applyPathPick`.
        let body = try XCTUnwrap(Self.balanced(setup, from: "private func applyPathPick(_ path: RedesignOnboardingPath) {"),
                                 "no applyPathPick")

        XCTAssertTrue(body.contains("let displayed = onboardingState.selectedMethod ?? .future"),
                      "captured BEFORE the write, and defaulted the way the chooser's `selected:` defaults")
        XCTAssertTrue(setup.contains("selected: RedesignPathMapping.path(for: onboardingState.selectedMethod ?? .future)"),
                      "which is what the chooser draws as current")
        XCTAssertTrue(body.contains("if Self.shouldReSeedStake(from: displayed, to: picked) { seedStakeForCurrentPath() }"),
                      "and the rule itself is the helper, not a comparison written out again here")
        // Order: capture the displayed path, write, acknowledge, guarded re-seed, close.
        let capture = try XCTUnwrap(body.range(of: "let displayed = onboardingState.selectedMethod ?? .future"))
        let write = try XCTUnwrap(body.range(of: "onboardingState.selectedMethod = picked"))
        let guarded = try XCTUnwrap(body.range(of: "if Self.shouldReSeedStake("))
        XCTAssertTrue(capture.lowerBound < write.lowerBound, "captured before the write")
        XCTAssertTrue(write.lowerBound < guarded.lowerBound, "compared after the write")
        // Still ONE seed of the fraction in the file, and still three uses of the one helper.
        XCTAssertEqual(setup.components(separatedBy: "stakeFraction = initialStakeFraction()").count - 1, 1)
        XCTAssertEqual(setup.components(separatedBy: "seedStakeForCurrentPath()").count - 1, 3,
                       "the declaration, `loadStateOnAppear`'s call, and the pick's guarded one")
        // The rule the guard encodes, through the shipped mapping: same panel, same method.
        for path in RedesignOnboardingPath.allCases {
            XCTAssertEqual(RedesignPathMapping.method(for: path),
                           RedesignPathMapping.method(for: RedesignPathMapping.path(for: RedesignPathMapping.method(for: path))),
                           "\(path): re-picking the path the member is on cannot change the method")
        }
    }

    /// The other half of what the founder hit on hardware: the pill sat too close to the exit
    /// icon to tap. The drawn row is the measurement below — well under the 44pt minimum — and
    /// the exit control's own 44pt frame ends exactly where the pill row begins (the header
    /// `VStack` has `spacing: 0`), so there is no room above. The growth is therefore DOWNWARD
    /// only: Close keeps every one of its 44 points, and the pill gains a real target.
    ///
    /// *** NAMED MUTANT (t3-hit-growth) — take the growth back to 0: dies here. ***
    func test_thePathPillsTapTargetClearsFortyFourPointsWithoutReachingTheExitControl() throws {
        // The real row, measured — not a number quoted from the node.
        let host = UIHostingController(rootView: SessionSetupView.pathPillRow(label: "Philanthropy"))
        let drawn = host.sizeThatFits(in: CGSize(width: 354, height: 400))
        print("F-16 pill row measured: \(drawn.width) x \(drawn.height)pt")
        XCTAssertGreaterThan(drawn.height, 0, "sweep guard: the row measured at nothing")
        XCTAssertLessThan(drawn.height, 44, "sweep guard: if the drawn row already cleared 44pt there would be nothing to grow")
        XCTAssertGreaterThanOrEqual(drawn.height + SessionSetupView.pathPillHitGrowth, 44,
                                    "the pill's tap target clears the 44pt minimum")

        let setup = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/SessionSetupView.swift"))
        // The growth is REAL padding the content shape reads — SwiftUI clips hit testing to the
        // layout frame, so a shape drawn outside it buys nothing (measured on the simulator:
        // `padding(g) -> contentShape -> padding(-g)` left a tap 34pt below the pill dead).
        XCTAssertTrue(setup.contains("""
                        .padding(.bottom, Self.pathPillHitGrowth)
                        .contentShape(Rectangle())
"""), "the growth is a real bottom padding the content shape reads")
        XCTAssertFalse(setup.contains(".padding(.bottom, -Self.pathPillHitGrowth)"),
                       "and is NOT handed straight back, which would clip the hit area away again")
        XCTAssertFalse(setup.contains(".padding(.top, Self.pathPillHitGrowth)"), "nothing grows upward, into Close")
        XCTAssertFalse(setup.contains(".padding(.vertical, Self.pathPillHitGrowth)"), "nothing grows upward, into Close")
        // Nothing MOVES, either: the destination line beside the pill takes the same padding (so
        // the row's centring is unchanged), and the hero takes it straight back off its top inset
        // (so the row is 32pt taller and every glyph below it is where it was).
        XCTAssertTrue(setup.contains("""
                pathDestinationLine
                    .padding(.bottom, Self.pathPillHitGrowth)
"""), "the destination line grows by the same amount, so the row's centring does not shift")
        XCTAssertTrue(setup.contains("heroSection.padding(.top, 14 - Self.pathPillHitGrowth)"),
                      "and the hero gives the 32pt straight back, so nothing below the pill moves")
        // Giving it back means the two frames OVERLAP, and the hero is drawn on top. The figure
        // takes no taps, so it declines them and the pill keeps its full target. Without this
        // the bottom third of the target is dead — measured, not reasoned: before it, a tap at
        // y=150pt opened nothing and one at y=135pt opened the chooser.
        guard let hero = setup.range(of: "private var heroSection: some View {"),
              let slider = setup.range(of: "stakeSliderTrack.padding(.top, 10)", range: hero.upperBound..<setup.endIndex) else {
            return XCTFail("heroSection not found")
        }
        XCTAssertTrue(setup[hero.upperBound..<slider.lowerBound].contains(".allowsHitTesting(false)"),
                      "and it is the FIGURE row that declines them — never the slider, which must keep its drag")
        // Ruling S-8: on the Release route the pill does not grow, so there is no overlap to
        // protect and nothing to change. The modifier is flag-gated like the rest of F-16.
        guard let declines = setup.range(of: ".allowsHitTesting(false)", range: hero.upperBound..<slider.lowerBound) else {
            return XCTFail("unreachable")
        }
        let before = setup[..<declines.lowerBound]
        guard let lastIf = before.range(of: "#if REDESIGN_ENABLED", options: .backwards)?.lowerBound else {
            return XCTFail("missing: #if REDESIGN_ENABLED before the hero figure's allowsHitTesting")
        }
        let lastEnd = before.range(of: "#endif", options: .backwards)?.lowerBound ?? before.startIndex
        XCTAssertTrue(lastIf > lastEnd, "the hero figure's allowsHitTesting sits inside a REDESIGN_ENABLED block")
        // The exit control is untouched: its own 44pt frame, its own 12pt lead, above the pill.
        XCTAssertTrue(setup.contains(".frame(width: 44, height: 44)\n                        .contentShape(Rectangle())"),
                      "Close keeps its 44pt frame")
        XCTAssertTrue(setup.contains(".padding(.leading, 12)"), "and its shipped lead-in")
    }

    /// D14 / B-23 (UX audit 2026-09-20): the back button on `CommitPathsScreen`,
    /// `CommitReviewScreen`, `CommitUnlockScreen` (`CommitFlowSessionScreens.swift`) and
    /// `ShieldConfirmScreen` (`ShieldPhaseScreens.swift`) each pin `Metrics.backTapTarget` (34
    /// on `CommitPathsScreen`, 42 on the other three) as BOTH the drawn frame AND the tap
    /// target — under 44 on every one. Fixed with the same net-zero idiom
    /// `AuditContentBlocks.ratingPill` and U-3's "View terms"/"End early" fix already use: a
    /// uniform `.padding(N)` / `.contentShape` pair that cancels before layout, so the 20pt
    /// glyph — centred inside the ORIGINAL frame whether the button sits in an `HStack`
    /// (`CommitPathsScreen`) or is placed by `.frame(alignment: .topLeading)` (the other
    /// three) — never moves.
    ///
    /// *** NAMED MUTANT (D14-back-tap-targets) — drop the padding/contentShape/negative-padding
    ///     triple from `CommitReviewScreen`'s back button (one of the 42pt sites): dies here. ***
    func test_fourBackButtonsReachFortyFourPointTapTargetsWithoutMovingTheirGlyph() throws {
        let commitFlow = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        let shieldPhases = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/ShieldPhaseScreens.swift"))
        let frameNeedle = ".frame(width: Metrics.backTapTarget, height: Metrics.backTapTarget)"

        // The three `CommitFlowSessionScreens.swift` sites, in source order: CommitPathsScreen
        // (base 40), CommitReviewScreen (base 40), CommitUnlockScreen (base 40).
        var commitFlowGrowths: [Double] = []
        var searchFrom = commitFlow.startIndex
        while let frameRange = commitFlow.range(of: frameNeedle, range: searchFrom..<commitFlow.endIndex) {
            let tail = String(commitFlow[frameRange.upperBound...].prefix(400))
            if let g = Self.paddingGrowth(afterFrame: tail) { commitFlowGrowths.append(g) }
            searchFrom = frameRange.upperBound
        }
        XCTAssertEqual(commitFlowGrowths.count, 3,
                       "expected all 3 CommitFlowSessionScreens.swift back-button sites to carry the enlargement idiom, found \(commitFlowGrowths.count)")
        // Step 3, Task 5 (DATED CORRECTION, 2026-09-30): S3's back control is the board's 40pt.
        // Step 3, Task 6: S2's back control is the board's 40pt too. Step 3, Task 9 fix (exits
        // branch, merged 2026-09-30): E1's back box is the board's 40pt (`width:40px`) as well.
        let commitFlowBases: [Double] = [40, 40, 40]
        for (i, g) in commitFlowGrowths.enumerated() {
            XCTAssertGreaterThanOrEqual(commitFlowBases[i] + 2 * g, 44, "site \(i) does not reach 44pt")
        }

        // The one `ShieldPhaseScreens.swift` site (ShieldConfirmScreen, base 42).
        let shieldFrameRange = try XCTUnwrap(shieldPhases.range(of: frameNeedle))
        let shieldTail = String(shieldPhases[shieldFrameRange.upperBound...].prefix(400))
        let shieldGrowth = try XCTUnwrap(Self.paddingGrowth(afterFrame: shieldTail),
                                         "ShieldConfirmScreen's back button must carry the enlargement idiom")
        XCTAssertGreaterThanOrEqual(42 + 2 * shieldGrowth, 44)
    }

    /// Parses a uniform `.padding(N) ... .contentShape(...) ... .padding(-N)` triple
    /// immediately following a frame call (any number of lines/modifiers with a
    /// `contentShape` between the two paddings), returning N when the positive and negative
    /// magnitudes match. Mirrors `RedesignSourceScan`'s axis-specific version, but for the
    /// UNIFORM (no `.vertical`/`.horizontal`) form these two files use, since their frame pins
    /// both dimensions at once.
    private static func paddingGrowth(afterFrame tail: String) -> Double? {
        guard let positiveRange = tail.range(of: #"\.padding\((\d+(?:\.\d+)?)\)"#, options: .regularExpression) else { return nil }
        guard let contentShapeRange = tail.range(of: ".contentShape(", range: positiveRange.upperBound..<tail.endIndex) else { return nil }
        guard let negativeRange = tail.range(of: #"\.padding\(-(\d+(?:\.\d+)?)\)"#, options: .regularExpression,
                                             range: contentShapeRange.upperBound..<tail.endIndex) else { return nil }
        let posDigits = tail[positiveRange].dropFirst(".padding(".count).dropLast()
        let negDigits = tail[negativeRange].dropFirst(".padding(-".count).dropLast()
        guard let pos = Double(posDigits), let neg = Double(negDigits), abs(pos - neg) < 0.0001 else { return nil }
        return pos
    }

    // MARK: - Seeds (ruling L12)

    func test_everySeedNodeResolvesToAPhaseTheSeamKnowsAndTheThreeSetupSteps() throws {
        let known = ["setup", "active", "earlyExitUnlock", "earlyExitPending", "earlyExitConfirm", "earlyExit", "sessionComplete",
                     "fitnessExitDecision", "fitnessConsequenceActive", "fitnessConsequenceCompleted", "fitnessConsequenceExpired", "idle"]
        // Step 3, Task 3 (DATED CORRECTION, 2026-09-30): fourteen. `sessionActiveFitness` is S5 for a
        // Fitness member, a capture route with no fixture twin.
        // A1 review (2026-09-30): sixteen, with S5's two duration captures; seventeen with S3's
        // Fitness capture (step 3, Task 5).
        // Eighteen with S1's Fitness capture (step 3, Task 7).
        // Nineteen with E1's first-minute capture (2026-09-30, picture fixes T5, R2).
        XCTAssertEqual(SessionSeed.nodes.count, 19,
                       "the fourteen in-app nodes less sessionSetupDark, plus sessionActiveFitness, sessionActiveBoard, sessionActiveLong, commitReviewFitness, sessionSetupFitness, commitUnlockFirstMinute")
        let firstMinute = SessionSeed.values(for: "commitUnlockFirstMinute")
        XCTAssertEqual(firstMinute.phase, "earlyExitUnlock")
        XCTAssertNil(RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: firstMinute.elapsedSeconds).yearHours,
                     "the first-minute seed draws E1 without tiles or line")
        XCTAssertEqual(firstMinute.elapsedSeconds + firstMinute.remainingSeconds, firstMinute.durationMinutes * 60)
        XCTAssertEqual(SessionSeed.setupStep(for: "sessionSetupFitness"), 0)
        XCTAssertEqual(SessionSeed.setupStep(for: "commitReviewFitness"), 2)
        XCTAssertEqual(SessionSeed.method(for: "commitReviewFitness"), .wellbeing)
        // 2026-09-30 (step 3 picture fixes, T3, addendum 48): S3's own P-124a, not Home's "due" line.
        XCTAssertEqual(SessionSeed.refusalNotice(arguments: ["-titheSeedStartRefusal", "obligationOutstanding"]),
                       RedesignSessionLoopMapping.Copy.startRefusalOutstanding)
        XCTAssertNil(SessionSeed.refusalNotice(arguments: []))
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: SessionSeed.values(for: "sessionActiveBoard").remainingSeconds), "1h 27m")
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: SessionSeed.values(for: "sessionActiveLong").remainingSeconds), "12h 30m")
        XCTAssertEqual(SessionSeed.values(for: "sessionActiveFitness"), SessionSeed.values(for: "sessionActive"))
        XCTAssertEqual(SessionSeed.method(for: "sessionActiveFitness"), .wellbeing)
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

    /// Step 3 picture fixes, T8 (her review, addendum 48): the seeds tell the truth a member would see.
    /// - E2 at 38 minutes into a 2-hour hour: elapsed plus remaining is the length, so "still yours"
    ///   is 1h 22m, never the whole 3h of a seed with nothing elapsed.
    /// - S2's Philanthropy panel and S3's destination name the seed's charity, never "your cause".
    /// - S3's time range starts on the clock S1's "Ends" reads (`SessionSetupView.endsTimeText`,
    ///   `Date()` plus the length), so S3's end is S1's "Ends" (R3), not a fixed 20:00.
    ///
    /// *** NAMED MUTANT `fixb-t8-pending-unelapsed`: exitPending back to 0 elapsed / 3h remaining; dies. ***
    /// *** NAMED MUTANT `fixb-t8-no-charity`: commitPaths seeds no charity; dies. ***
    /// *** NAMED MUTANT `fixb-t8-fixed-anchor`: reviewStart back to today at 20:00; dies. ***
    func test_theSeedsTellTheTruthAMemberWouldSee() {
        let pending = SessionSeed.values(for: "exitPending")
        XCTAssertEqual(pending.elapsedSeconds, 38 * 60)
        XCTAssertEqual(pending.elapsedSeconds + pending.remainingSeconds, pending.durationMinutes * 60)
        XCTAssertEqual(RedesignExitChain.remainingLabel(seconds: pending.remainingSeconds), "1h 22m")
        for node in ["commitPaths", "commitReview", "conseqConfirm"] {
            XCTAssertEqual(SessionSeed.charity(for: node)?.name, SessionSeed.charityName, node)
        }
        XCTAssertNil(SessionSeed.charity(for: "sessionActive"), "only the setup and Philanthropy seeds name a charity")
        let now = Date(timeIntervalSince1970: 1_790_000_123)
        XCTAssertEqual(SessionSeed.reviewStart(now: now), now, "S3 starts where S1 does: now")
    }

    /// Final fix wave (2026-09-30): the markup-progress row went with `progress` (S5 draws no dial).
    func test_theSeededShieldValuesReproduceTheFixtureClock() {
        let v = SessionSeed.values(for: "sessionActive")
        XCTAssertEqual(RedesignShieldFlow.dialLabel(remainingSeconds: v.remainingSeconds), ScreenFixtures.shieldClockLabel)
        let u = SessionSeed.values(for: "commitUnlock")
        // 2026-09-30 (picture fixes T5, addendum 48): the tiles project the elapsed figure, so the
        // seed's 38 minutes reproduce "38m" / "2h 32m" / "32h 56m" / "32".
        XCTAssertEqual(RedesignSessionLoopMapping.unlockLabels(elapsedSeconds: u.elapsedSeconds),
                       .init(reclaimed: ScreenFixtures.commitUnlockReclaimedLabel, month: ScreenFixtures.commitUnlockMonthLabel, year: ScreenFixtures.commitUnlockYearLabel,
                             yearHours: ScreenFixtures.commitUnlockYearHoursLabel))
        XCTAssertEqual(RedesignSessionLoopMapping.reviewHeadline(durationMinutes: SessionSeed.values(for: "commitReview").durationMinutes), ScreenFixtures.commitReviewHeadline)
    }

    // MARK: - FD-103 / FD-108 — what a "Start reclaiming" tap resolves to
    //
    // The whole gate as one pure function, so the three preconditions are tested rather than
    // described. Before this, the apps precondition lived in `canStart` behind
    // `#if targetEnvironment(simulator)` — a device-only branch that no simulator pass could
    // reach, which is exactly why the founder was the first person to see it (F-18).

    /// Fix round 1, I2: every needle below reads through `RedesignSourceScan.codeOnly` — never
    /// raw `String(contentsOf:)` — so a doc comment describing a call can never satisfy a check
    /// meant for the call itself. Two of the original needles were comment-satisfiable
    /// (`testTheHealthArmPresentsTheShippedPermissionsStepAndStartsNothing`'s `"step: .health"`,
    /// `testTheHealthGateMintsNoString`'s `"PermissionsSequence.deniedLine(for: .health)"`); this
    /// sweeps every needle added in this file, not only those two.
    private static func codeOnlySource(_ relativePath: String) throws -> String {
        RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(relativePath))
    }

    func testAnUnauthorizedScreenTimeAlwaysWinsTheGate() {
        for hasApps in [true, false] {
            for isFitness in [true, false] {
                for verified in [true, false] {
                    XCTAssertEqual(
                        SessionSetupView.startTapAction(screenTimeAuthorized: false, hasApps: hasApps,
                                                        isFitness: isFitness, healthVerified: verified,
                                                        isSimulator: false),
                        .screenTimeGate,
                        "Screen Time is the one requirement and is asked first, always")
                }
            }
        }
    }

    /// *** NAMED MUTANT (fd103-apps-gate-drops) — delete the `!hasApps` clause: dies here. ***
    func testNoAppsSendsTheTapToThePickerRatherThanDisablingTheButton() {
        XCTAssertEqual(
            SessionSetupView.startTapAction(screenTimeAuthorized: true, hasApps: false,
                                            isFitness: false, healthVerified: true, isSimulator: false),
            .chooseApps,
            "FD-103: the tap is answered by the act that supplies what is missing, not by silence")
    }

    /// *** NAMED MUTANT (fd103-simulator-arm-inverted) — swap the `isSimulator` sense: dies here. ***
    func testTheSimulatorSkipsTheAppsGateBecauseItsPickerCanNeverReturnASelection() {
        XCTAssertEqual(
            SessionSetupView.startTapAction(screenTimeAuthorized: true, hasApps: false,
                                            isFitness: false, healthVerified: true, isSimulator: true),
            .begin)
    }

    /// *** NAMED MUTANT (fd108-health-gate-drops) — delete the `isFitness && !healthVerified`
    /// clause: dies here. ***
    func testAFitnessStartWithoutAVerifiedHealthReadAsksForHealth() {
        XCTAssertEqual(
            SessionSetupView.startTapAction(screenTimeAuthorized: true, hasApps: true,
                                            isFitness: true, healthVerified: false, isSimulator: false),
            .connectHealth,
            "FD-108: never start a Fitness session the app cannot measure")
    }

    /// *** NAMED MUTANT (fd108-health-gate-widened) — drop the `isFitness` clause so money
    /// members are gated too: dies here. ***
    func testAMoneyStartIsNeverAskedForHealth() {
        XCTAssertEqual(
            SessionSetupView.startTapAction(screenTimeAuthorized: true, hasApps: true,
                                            isFitness: false, healthVerified: false, isSimulator: false),
            .begin,
            "Health is asked only of the path that needs it — PermissionsSequence.steps(includesFitness:)")
    }

    /// *** NAMED MUTANT (fd108-health-gate-order) — put the health clause ahead of the apps
    /// clause: dies here. ***
    func testAppsAreAskedBeforeHealthSoTheMemberIsNeverHandedTwoSystemSheetsInARow() {
        XCTAssertEqual(
            SessionSetupView.startTapAction(screenTimeAuthorized: true, hasApps: false,
                                            isFitness: true, healthVerified: false, isSimulator: false),
            .chooseApps)
    }

    func testEverythingSatisfiedBegins() {
        XCTAssertEqual(
            SessionSetupView.startTapAction(screenTimeAuthorized: true, hasApps: true,
                                            isFitness: true, healthVerified: true, isSimulator: false),
            .begin)
    }

    /// The gate's inputs are facts, never a stored answer: a source read that drifts is the shape
    /// of every defect in this plan. Reads the view's source so a future edit that reintroduces a
    /// `#if targetEnvironment(simulator)` INSIDE `canStart` turns this red.
    /// *** NAMED MUTANT (fd103-canstart-regains-the-device-arm) — restore the old `canStart`
    /// body: dies here. ***
    func testCanStartNoLongerCarriesADeviceOnlyArm() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SessionSetupView.swift")
        let canStart = try XCTUnwrap(source.range(of: "private var canStart: Bool {"))
        let body = source[canStart.lowerBound...].prefix(200)
        XCTAssertFalse(body.contains("targetEnvironment(simulator)"),
                       "F-18: a device-only branch with no device pass is an untested branch")
    }

    /// FD-103, the wiring half: the CTA's action must consult the gate, not `canStart`.
    /// *** NAMED MUTANT (fd103-begin-ignores-the-gate) — restore a bare `beginSession` body
    /// that starts unconditionally: dies here. ***
    func testTheCTAsActionRoutesThroughTheGate() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SessionSetupView.swift")
        XCTAssertTrue(source.contains("switch Self.startTapAction("),
                      "beginSession must dispatch on the pure decision, not re-derive it")
        XCTAssertTrue(source.contains("case .chooseApps: presentAppPicker()"))
    }

    /// A4: the picker needs the Screen Time grant, so both of its triggers go through one
    /// guarded function. Before this, the "Select apps" row presented an empty picker to a
    /// member who had declined.
    /// *** NAMED MUTANT (fd103-apps-row-bypasses-the-guard) — set `showPicker = true` directly
    /// in `shieldedSection`: dies here. ***
    func testBothAppPickerTriggersGoThroughTheSameAuthorizationGuard() throws {
        let view = try Self.codeOnlySource("Tithe/Screens/SessionSetupView.swift")
        let peripherals = try Self.codeOnlySource("Tithe/Screens/SessionSetupPeripherals.swift")
        XCTAssertTrue(view.contains("func presentAppPicker()"))
        XCTAssertFalse(peripherals.contains("showPicker = true"),
                       "the row presents through presentAppPicker(), which guards authorization")
        XCTAssertTrue(peripherals.contains("presentAppPicker()"))
    }

    // MARK: - U-6 (UX audit 2026-09-20) — FD-103(a): the review step's own commit gate
    //
    // `RedesignSetupFlow.attemptCommit()` and `SetupFlowView.attemptCommit()` are the SECOND
    // call site of the same gate `SessionSetupView.beginSession()` answers above — reached from
    // Review, after the method can have changed on the `.paths` step in between (see either
    // file's own `attemptCommit()` doc comment). Their `.chooseApps` arm only logged; the slide
    // gesture completed with no consequence and no picker. Both now open the picker directly —
    // FD-103's own answer, applied at this SECOND gate the same way — through a container-local
    // `FamilyActivityPicker`, since the first step's own (`SessionSetupView`'s) picker state is
    // gone by the time Review is on screen.

    /// *** NAMED MUTANT (u6-chooseapps-still-silent) — restore the log-only `.chooseApps` arm in
    ///     either file (drop `isPickerPresented = true`): dies here. ***
    func testReviewsCommitGateOpensThePickerOnAnEmptySelectionInBothFlows() throws {
        for path in [
            "Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift",
            "Tithe/Screens/SetupFlowView.swift",
        ] {
            let source = try Self.codeOnlySource(path)
            guard let attemptCommit = source.range(of: "private func attemptCommit() {"),
                  let chooseApps = source.range(of: "case .chooseApps:", range: attemptCommit.upperBound..<source.endIndex) else {
                return XCTFail("\(path): attemptCommit()/.chooseApps not found")
            }
            let armEnd = source.range(of: "\n        }", range: chooseApps.upperBound..<source.endIndex)?.lowerBound ?? source.endIndex
            let arm = source[chooseApps.upperBound..<armEnd]
            XCTAssertTrue(arm.contains("isPickerPresented = true"), "\(path): the .chooseApps arm must open the picker")
            XCTAssertTrue(source.contains(".familyActivityPicker(isPresented: $isPickerPresented, selection: $activitySelection)"),
                          "\(path): must carry its own FamilyActivityPicker — Review has no access to setup's")
        }
    }

    /// A picked selection must reach the SAME durable key `SessionSetupView.hasPersistedApps`
    /// (and therefore `attemptCommit()`'s own next call) reads — otherwise the picker opens but
    /// a re-tap of the slide gesture reads the same stale (empty) selection and refuses again.
    /// *** NAMED MUTANT (u6-picker-choice-not-persisted) — drop either file's
    ///     `.onChange(of: activitySelection)` write: dies here. ***
    ///
    /// DATED CORRECTION 2026-09-30 (step 3 final fix wave): the redesign flow writes through S1's
    /// one writer, `SessionSetupView.persist`, whose `blockedAppsData` write
    /// `SessionLoopPinTests.test_finalFix_oneWriterForTheKeptSelection` pins by behaviour.
    func testAPickedSelectionPersistsToTheSameKeyTheGateReadsInBothFlows() throws {
        for (path, write) in [
            ("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift",
             "SessionSetupView.persist(newSelection, keepsLastSelection: true)"),
            ("Tithe/Screens/SetupFlowView.swift",
             "AppGroup.defaults.set(encoded, forKey: AppGroup.Keys.blockedAppsData)"),
        ] {
            let source = try Self.codeOnlySource(path)
            guard let onChange = source.range(of: ".onChange(of: activitySelection)") else {
                return XCTFail("\(path): .onChange(of: activitySelection) not found")
            }
            let after = String(source[onChange.upperBound...].prefix(220))
            XCTAssertTrue(after.contains(write),
                          "\(path): a picked selection must persist to the same key hasPersistedApps(defaults:) reads")
        }
    }

    // MARK: - FD-108 — Health is asked at the one choke point, and a decline starts nothing

    /// FD-108: the gate's Health arm is wired, and its refusal does not start a session.
    /// *** NAMED MUTANT (fd108-decline-starts-anyway) — make the `.connectHealth` case fall
    /// through to `startSession`: dies here. ***
    func testTheHealthArmPresentsTheShippedPermissionsStepAndStartsNothing() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SessionSetupView.swift")
        XCTAssertTrue(source.contains("case .connectHealth: healthGateShown = true; return"),
                      "FD-108, founder verbatim: never start a Fitness session unverifiable")
        XCTAssertTrue(source.contains("PermissionsScreen(state: healthGateState"))
        // I2 fix: the original needle here was `"step: .health"`, satisfied by this same file's
        // own doc comment (`` `PermissionsScreen`, `step: .health`) ``) describing the gate in
        // prose. `codeOnlySource` alone does not save a needle this short and this generic —
        // widened to the one place it actually appears in code, the `@State` declaration.
        XCTAssertTrue(source.contains("PermissionsScreenState(step: .health, includesHealth: true)"))
    }

    /// No string is minted (ruling S-3). The gate's denial line is the settled one, reached
    /// through the same function the onboarding route uses.
    /// *** NAMED MUTANT (fd108-mints-a-denial-line) — replace the call with a literal: dies here. ***
    func testTheHealthGateMintsNoString() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SessionSetupView.swift")
        // I2 fix: the original needle, `"PermissionsSequence.deniedLine(for: .health)"`, exists
        // in this file ONLY inside a doc comment tracing where the line comes from
        // (`RedesignPermissionsBridge.healthOutcome`) — there is no such call in this file's
        // code, by design (ruling S-3's whole point). The mutant this test exists to catch
        // (replacing `healthGateState.deniedLine = line` with a minted literal) is caught by
        // asserting the REAL assignment and its enclosing case are present instead.
        XCTAssertTrue(source.contains("case .denied(let line):"))
        XCTAssertTrue(source.contains("healthGateState.deniedLine = line"))
        // The screen supplies every other word. Nothing on this gate is spelled out here.
        XCTAssertFalse(source.contains("\"Connect Apple Health\""))
        XCTAssertFalse(source.contains("\"Not now\""))
    }

    /// The outcome mapping is the shipped pure one, not a second opinion about what a silent
    /// `requestAuthorization` means (audit P0-4's exact shape).
    /// *** NAMED MUTANT (fd108-trusts-the-request) — treat the request's return as a grant:
    /// dies here. ***
    func testTheGateReadsTheServicesOwnFactThroughTheShippedMapping() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SessionSetupView.swift")
        // Deviation from the original staging (recorded in the staged report): the first
        // needle here, `"RedesignPermissionsBridge.healthOutcome(isAuthorized:"`, also matched
        // this file's own doc comment describing the call (`isAuthorized:)`, no argument) — a
        // mutant that guts the real call site to a hardcoded `.granted` left that comment
        // standing and the test still passed even before `codeOnlySource` existed. The needle
        // now includes the argument name, which only the executable call site can satisfy.
        XCTAssertTrue(source.contains("RedesignPermissionsBridge.healthOutcome(isAuthorized: healthKitService.isAuthorized)"))
    }

    /// The absent-verdict direction, stated as a test because it is the one judgement call in
    /// this plan and the obvious "fix" is to invert it.
    /// *** NAMED MUTANT (fd108-absent-verdict-optimistic) — `probed ?? true`: dies here. ***
    func testAnAbsentHealthVerdictGatesRatherThanStarts() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SessionSetupView.swift")
        XCTAssertTrue(source.contains("return probed ?? healthKitService.hasVerifiedReadAccess"),
                      "absent means unproven; SessionService.swift:1757 can never settle a debt without proof")
    }

    /// A1: the cover must actually receive the service, or `@EnvironmentObject` traps at runtime.
    /// *** NAMED MUTANT (fd108-env-not-injected) — drop either injection: dies here. ***
    func testTheSetupCoverInjectsTheHealthServiceOnBothArms() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/Home/HomeView.swift")
        let cover = try XCTUnwrap(source.range(of: "var setupCover: some View {"))
        let body = String(source[cover.lowerBound...].prefix(1400))
        XCTAssertEqual(body.components(separatedBy: ".environmentObject(healthKit)").count - 1, 2,
                       "both the redesign arm and the shipped arm mount SessionSetupView")
    }

    // MARK: - C1 (controller ruling, fix round 1) — the path is chosen AFTER the terms gate

    // MARK: - F4 (fix round 2) — behavioural coverage for what C1 actually added

    /// F4(b): `hasPersistedApps` is a new gate-path function with an injectable `defaults:`
    /// parameter and had no behavioural test — the review found a mutant to `return true` passed
    /// the whole suite.
    ///
    /// G4 correction (fix round 3): a test that only ever asserts `false` cannot ALSO catch the
    /// mirror mutant, `return false` unconditionally — no amount of `false`-producing input
    /// changes that. And there genuinely is no way around it from a unit test: a real non-empty
    /// `FamilyActivitySelection` cannot be minted here (its `ApplicationToken`/
    /// `ActivityCategoryToken` values are opaque and produced only by `FamilyActivityPicker`
    /// itself), and the one OTHER token type a selection carries, `webDomainTokens`, is equally
    /// unbuildable and — moot anyway, since `BlockedApps.hasSomethingToShield` does not even
    /// count it. **The `true` branch is DEVICE-ONLY, stated plainly rather than routed around.**
    /// What runtime testing CAN do: three different paths through the same `guard` that all
    /// produce `false` (no persisted data at all; present but explicitly empty; present but
    /// UNDECODABLE — a third path the original test never touched). What closes the `return
    /// false` gap those three cannot: a source-scan pin that the function actually DELEGATES to
    /// `BlockedApps.hasSomethingToShield` rather than hardcoding an answer either way.
    /// *** NAMED MUTANT (f4b-hasPersistedApps-return-true) — body replaced with `return true`:
    /// dies on all three runtime assertions AND the source-scan pin. ***
    /// *** NAMED MUTANT (g4-hasPersistedApps-return-false) — body replaced with `return false`:
    /// dies on the source-scan pin only, which is exactly why that pin exists. ***
    func testHasPersistedAppsReadsTheInjectedDefaultsNotAppGroupDefaults() throws {
        let suiteName = "fr2.hasPersistedApps.\(UUID().uuidString)"
        let suite = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { suite.removePersistentDomain(forName: suiteName) }

        XCTAssertFalse(SessionSetupView.hasPersistedApps(defaults: suite),
                       "an empty suite (no persisted selection at all) has no apps")

        let empty = FamilyActivitySelection()
        suite.set(try JSONEncoder().encode(empty), forKey: AppGroup.Keys.blockedAppsData)
        XCTAssertFalse(SessionSetupView.hasPersistedApps(defaults: suite),
                       "an explicitly empty persisted selection still has no apps")

        suite.set(Data("not a FamilyActivitySelection".utf8), forKey: AppGroup.Keys.blockedAppsData)
        XCTAssertFalse(SessionSetupView.hasPersistedApps(defaults: suite),
                       "undecodable data must not crash, and must read as no apps — a third path through the same guard")

        let source = try Self.codeOnlySource("Tithe/Screens/SessionSetupView.swift")
        XCTAssertTrue(source.contains("return BlockedApps.hasSomethingToShield(saved)"),
                      "the function must delegate to the shared definition, not hardcode either answer")
    }

    /// F4(a): replaces this fix round's original C1 behavioural test, which called only the
    /// pre-existing `startTapAction` with two literal argument sets — reverting the ENTIRE C1 fix
    /// (removing `startTapActionFromPersistedState` and both commit-site guards) left that test
    /// green, since it pinned nothing C1 actually added (conceded in the staged report as "no
    /// dedicated mutant"). This one calls `startTapActionFromPersistedState` itself, through live
    /// `FocusAuthorizationService`/`OnboardingState`/`HealthKitService` instances and an injected
    /// `UserDefaults` suite (F4(b)'s other ask) — removing C1's function makes this fail TO
    /// COMPILE, stronger than a runtime failure.
    ///
    /// `isSimulator` is `#if targetEnvironment(simulator)`, true for this test binary too (it
    /// runs on the iOS Simulator destination in this project's own verification standard), so
    /// `startTapAction`'s apps clause never gates here — which is what lets this test reach
    /// `.connectHealth` and `.begin` without a real `FamilyActivitySelection`.
    ///
    /// G4 note (fix round 3, left as-is rather than skipped): `startTapActionFromPersistedState`
    /// takes no `isSimulator:` parameter of its own — it reads the static `isSimulator` directly,
    /// same as `startTapAction`'s own callers do — so this test cannot inject a device-like value
    /// the way it injects `defaults:`. On a DEVICE destination this test would resolve
    /// `.chooseApps` at the second assertion and fail for a reason unrelated to what it pins.
    /// `XCTSkipUnless(SessionSetupView.isSimulator)` was considered and rejected: a skip is a
    /// green lie on a device run, silently reporting nothing rather than reporting the truth.
    /// Left to fail loudly there instead — this project's own verification standard runs the
    /// full suite on the iPhone 17 Pro Simulator destination specifically (never a device
    /// destination for this class), so the condition this note names does not arise in practice.
    @MainActor
    func testStartTapActionFromPersistedStateGatesHealthEvenWhenTheMethodChangesAfterAnEarlierPassingGate() throws {
        let suiteName = "fr2.startTapActionFromPersistedState.\(UUID().uuidString)"
        let suite = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { suite.removePersistentDomain(forName: suiteName) }

        let onboarding = OnboardingState()
        let health = HealthKitService()

        // Screen Time not authorized: gates first, whatever this suite otherwise holds.
        let focusUnauthorized = FocusAuthorizationService(defaults: suite)
        onboarding.selectedMethod = .future
        XCTAssertEqual(
            SessionSetupView.startTapActionFromPersistedState(
                focusAuthService: focusUnauthorized, onboardingState: onboarding,
                healthKitService: health, defaults: suite),
            .screenTimeGate)

        // Screen Time authorized (the DEBUG simulator-grant bypass,
        // `FocusAuthorizationService.simulatorGrantKey`, seeded through this SAME suite —
        // `FocusAuthorizationService(defaults:)` reads it at init) + still Future: the
        // terms-screen gate, as a money member, passes.
        suite.set(true, forKey: FocusAuthorizationService.simulatorGrantKey)
        let focusAuthorized = FocusAuthorizationService(defaults: suite)
        XCTAssertTrue(focusAuthorized.isAuthorized, "the simulator-grant seed must have taken")
        XCTAssertEqual(
            SessionSetupView.startTapActionFromPersistedState(
                focusAuthService: focusAuthorized, onboardingState: onboarding,
                healthKitService: health, defaults: suite),
            .begin, "the terms-screen gate, as a money member, passes")

        // C1's exact scenario: the SAME `OnboardingState` instance is mutated the way
        // `RedesignSetupFlow`'s `pickAction` and `CommitPathsView.select` both do
        // (`onboardingState.selectedMethod = …`) — the member picks Fitness on `.paths`, between
        // the terms gate above and Review's commit. Re-evaluated with an unverified Health
        // service, the same other facts, now gates.
        onboarding.selectedMethod = .wellbeing
        XCTAssertEqual(
            SessionSetupView.startTapActionFromPersistedState(
                focusAuthService: focusAuthorized, onboardingState: onboarding,
                healthKitService: health, defaults: suite),
            .connectHealth, "C1: re-evaluated with the method now Fitness, the same facts gate on Health")

        // The injected suite, not `AppGroup.defaults`, is what settles it — writing the verdict
        // directly into THIS suite (mirroring `HealthKitService.applyReadVerification`'s own
        // write point) flips the answer without touching the live `health` object at all.
        suite.set(true, forKey: AppGroup.Keys.healthReadsVerified)
        XCTAssertEqual(
            SessionSetupView.startTapActionFromPersistedState(
                focusAuthService: focusAuthorized, onboardingState: onboarding,
                healthKitService: health, defaults: suite),
            .begin)
    }

    /// C1's wiring half, first call site: Review's own commit in the redesign arm re-reads the
    /// gate rather than trusting the terms-screen check — the needle pins the actual guarded
    /// wiring, not just the presence of the pure function's name somewhere in the file.
    /// *** NAMED MUTANT (c1-redesign-commit-site-unguarded) — `commitAction: { attemptCommit() }`
    /// reverted to a bare `commitAction: { SetupFlowView.commitAndStartSession(sessionService:
    /// sessionService); dismiss() }`: dies here. ***
    func testRedesignReviewCommitConsultsTheGateBeforeStartingASession() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift")
        XCTAssertTrue(source.contains("commitAction: { attemptCommit() }"),
                      "the review screen's commit must route through the re-evaluated gate")
        XCTAssertTrue(source.contains("private func attemptCommit() {"))
        XCTAssertTrue(source.contains("SessionSetupView.startTapActionFromPersistedState("),
                      "the same pure function, not a second opinion about the method")
        XCTAssertTrue(source.contains("case .connectHealth:\n            healthGateShown = true"))
    }

    /// C1's wiring half, second call site: the shipped (`#else`) arm's own commit.
    /// *** NAMED MUTANT (c1-shipped-commit-site-unguarded) — `commitAndStartSession()` reverted
    /// to call `Self.commitAndStartSession(sessionService:)` directly: dies here. ***
    func testShippedReviewCommitConsultsTheGateBeforeStartingASession() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SetupFlowView.swift")
        XCTAssertTrue(source.contains("private func commitAndStartSession() {\n        attemptCommit()\n    }"),
                      "the instance commit must delegate to the re-evaluated gate, not call the static starter directly")
        XCTAssertTrue(source.contains("private func attemptCommit() {"))
        XCTAssertTrue(source.contains("SessionSetupView.startTapActionFromPersistedState("))
        XCTAssertTrue(source.contains("case .connectHealth:\n            healthGateShown = true"))
    }

    // MARK: - I3 (fix round 1) / F1 (fix round 2, Critical) — the re-probe is unconditional

    /// F1 (fix round 2, Critical) replaces this fix round's original test, which pinned the
    /// re-probe with a whitespace-exact needle proving only that it existed SOMEWHERE, wrapped
    /// in `if isFitness`. That gate missed C1's own scenario (a member who is NOT Fitness at
    /// this appear, then picks Fitness later at `.paths`, with no re-appear) and the review
    /// found five OTHER `if isFitness {` blocks in this file, none of which the old needle could
    /// tell apart from the right one. Scoped to `loadStateOnAppear`'s own brace-matched body
    /// (`balanced(_:from:)`, not a byte window), then checked unconditional by counting braces
    /// before the call — an unmatched `{` (e.g. a re-added `if isFitness {`) would make the
    /// counts disagree.
    /// *** NAMED MUTANT (f1-reprobe-regated-on-fitness) — re-wrap the call in
    /// `if isFitness { … }`: dies here (unmatched `{` before the call). ***
    /// *** NAMED MUTANT (f1-reprobe-moved-to-another-if-isFitness-block) — delete the call from
    /// `loadStateOnAppear` and place it inside a DIFFERENT existing `if isFitness` block in this
    /// file (e.g. `heroSection`): dies here (the call is no longer inside the scoped body at
    /// all, so `XCTUnwrap` fails). ***
    func testTheSetupScreenReprobesHealthUnconditionallyInsideLoadStateOnAppear() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SessionSetupView.swift")
        let body = try XCTUnwrap(
            Self.balanced(source, from: "private func loadStateOnAppear() {"),
            "loadStateOnAppear must exist, and this needs its brace-matched body, not a byte window")
        let call = "Task { _ = await healthKitService.reverifyReadAccess() }"
        let callRange = try XCTUnwrap(body.range(of: call),
                                      "F1: the re-probe must sit inside loadStateOnAppear itself")
        let before = body[body.startIndex..<callRange.lowerBound]
        XCTAssertEqual(before.filter { $0 == "{" }.count, before.filter { $0 == "}" }.count,
                       "F1: the call must be unconditional — an unmatched `{` before it means " +
                       "some conditional (e.g. a re-added `if isFitness`) still wraps it")
    }

    // MARK: - I5 (fix round 1) — grant → cover dismiss → start is not two transactions at once

    /// *** NAMED MUTANT (i5-yield-removed) — delete the `await Task.yield()` between dismissing
    /// the Health cover and calling `beginSession()`: dies here. ***
    ///
    /// Checked by ORDER, not adjacency: a doc comment sits between the two statements in the
    /// real file (explaining why the yield exists), so a contiguous-substring needle spanning
    /// both would itself be fragile to that comment's own wording — exactly the class of needle
    /// I2 exists to rule out. `range(of:)` on the comment-stripped source finds each statement
    /// wherever it actually sits in the executable code and compares positions instead.
    func testGrantYieldsBeforeReenteringBeginSession() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SessionSetupView.swift")
        // Scoped to the `.granted` branch specifically — `healthGateShown = false` and
        // `beginSession()` both have other, earlier, irrelevant mentions in this file (the
        // `@State` declaration and the function's own name), so the search starts after the
        // case label that owns the sequence this mutant targets.
        let grantedCase = try XCTUnwrap(source.range(of: "case .granted:"))
        let window = grantedCase.upperBound..<source.endIndex
        let dismissCover = try XCTUnwrap(source.range(of: "healthGateShown = false", range: window),
                                         "the grant branch must dismiss the Health cover")
        let yield = try XCTUnwrap(source.range(of: "await Task.yield()", range: dismissCover.upperBound..<source.endIndex),
                                  "the yield must exist, after the cover dismiss")
        let reenter = try XCTUnwrap(source.range(of: "beginSession()", range: yield.upperBound..<source.endIndex),
                                    "beginSession() must be called after the yield, not before it")
        XCTAssertTrue(dismissCover.upperBound < yield.lowerBound && yield.upperBound < reenter.lowerBound,
                      "cover dismiss, then a yield, then beginSession() — in that order")
    }

    // MARK: - G1/G2 (fix round 3, Critical) — a superseded request touches NEITHER outcome branch

    /// The pure decision itself, stated behaviourally since the function is small enough to be
    /// one.
    /// *** NAMED MUTANT (g-requestIsCurrent-always-true) — body replaced with `true`: dies on
    /// the `false` assertion below. ***
    func testRequestIsCurrentIsExactlyWhetherTheEpochStillMatches() {
        XCTAssertTrue(SessionSetupView.requestIsCurrent(captured: 3, current: 3))
        XCTAssertFalse(SessionSetupView.requestIsCurrent(captured: 3, current: 4),
                       "G1/G2: a request whose epoch has moved on must not touch state")
    }

    /// G1/G2, wiring site 1 of 3. Replaces fix round 2's `shouldProceedAfterGrant` wiring pin,
    /// which covered only `.granted` (G1: an orphaned `.denied` still wrote a line the member
    /// never saw) and could not tell "dismissed" apart from "dismissed, then re-opened and
    /// re-tapped" (G2: resetting `isRequesting` on dismiss let a second request start while the
    /// first was still in flight). The epoch is captured BEFORE the `await`, and the check sits
    /// AFTER it but ABOVE both the `isRequesting` reset and the `switch` — so a superseded
    /// request touches neither outcome branch. Checked entirely by ORDER (the four landmarks
    /// must each be found strictly after the previous one), which is what catches the guard
    /// being moved to below the switch just as surely as it being deleted outright: if the guard
    /// text now sits AFTER the switch in the file, the search for the isRequesting reset — which
    /// starts only after the guard's (now later) position — can no longer find text that
    /// actually comes BEFORE it, and the `XCTUnwrap` fails.
    /// *** NAMED MUTANT (g-sessionsetupview-guard-removed) — delete the guard line: dies here
    /// (`XCTUnwrap` for `guardLine` fails). ***
    /// *** NAMED MUTANT (g-sessionsetupview-guard-moved-below-switch) — guard moved inside
    /// `case .granted:`'s own body, after the switch already opened: dies here (`XCTUnwrap` for
    /// `isRequestingReset` fails, per the reasoning above). ***
    func testSessionSetupViewSupersededRequestTouchesNeitherOutcomeBranch() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SessionSetupView.swift")
        let capture = try XCTUnwrap(source.range(of: "let epoch = healthGateEpoch"))
        let awaitCall = try XCTUnwrap(
            source.range(of: "await healthKitService.requestAuthorization()", range: capture.upperBound..<source.endIndex))
        let guardLine = try XCTUnwrap(
            source.range(of: "guard Self.requestIsCurrent(captured: epoch, current: healthGateEpoch) else { return }",
                         range: awaitCall.upperBound..<source.endIndex),
            "G1/G2: a superseded request must bail before touching anything, in either outcome")
        let isRequestingReset = try XCTUnwrap(
            source.range(of: "healthGateState.isRequesting = false", range: guardLine.upperBound..<source.endIndex))
        let switchLine = try XCTUnwrap(
            source.range(of: "switch RedesignPermissionsBridge.healthOutcome", range: isRequestingReset.upperBound..<source.endIndex))
        XCTAssertTrue(capture.upperBound < awaitCall.lowerBound
                      && awaitCall.upperBound < guardLine.lowerBound
                      && guardLine.upperBound < isRequestingReset.lowerBound
                      && isRequestingReset.upperBound < switchLine.lowerBound,
                      "capture epoch, await, guard, THEN reset isRequesting, THEN the switch — in that order")
    }

    /// G1/G2, wiring site 2 of 3 — the redesign arm's commit.
    /// *** NAMED MUTANT (g-redesign-guard-removed) — delete the guard line: dies here. ***
    /// *** NAMED MUTANT (g-redesign-guard-moved-below-switch) — guard moved inside
    /// `case .granted:`'s own body: dies here. ***
    func testRedesignReviewCommitSupersededRequestTouchesNeitherOutcomeBranch() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift")
        let capture = try XCTUnwrap(source.range(of: "let epoch = healthGateEpoch"))
        let awaitCall = try XCTUnwrap(
            source.range(of: "await healthKitService.requestAuthorization()", range: capture.upperBound..<source.endIndex))
        let guardLine = try XCTUnwrap(
            source.range(of: "guard SessionSetupView.requestIsCurrent(captured: epoch, current: healthGateEpoch) else { return }",
                         range: awaitCall.upperBound..<source.endIndex),
            "G1/G2: a superseded request must bail before touching anything, in either outcome")
        let isRequestingReset = try XCTUnwrap(
            source.range(of: "healthGateState.isRequesting = false", range: guardLine.upperBound..<source.endIndex))
        let switchLine = try XCTUnwrap(
            source.range(of: "switch RedesignPermissionsBridge.healthOutcome", range: isRequestingReset.upperBound..<source.endIndex))
        XCTAssertTrue(capture.upperBound < awaitCall.lowerBound
                      && awaitCall.upperBound < guardLine.lowerBound
                      && guardLine.upperBound < isRequestingReset.lowerBound
                      && isRequestingReset.upperBound < switchLine.lowerBound,
                      "capture epoch, await, guard, THEN reset isRequesting, THEN the switch — in that order")
    }

    /// G1/G2, wiring site 3 of 3 — the shipped (`#else`) arm's commit.
    /// *** NAMED MUTANT (g-shipped-guard-removed) — delete the guard line: dies here. ***
    /// *** NAMED MUTANT (g-shipped-guard-moved-below-switch) — guard moved inside
    /// `case .granted:`'s own body: dies here. ***
    func testShippedReviewCommitSupersededRequestTouchesNeitherOutcomeBranch() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SetupFlowView.swift")
        let capture = try XCTUnwrap(source.range(of: "let epoch = healthGateEpoch"))
        let awaitCall = try XCTUnwrap(
            source.range(of: "await healthKitService.requestAuthorization()", range: capture.upperBound..<source.endIndex))
        let guardLine = try XCTUnwrap(
            source.range(of: "guard SessionSetupView.requestIsCurrent(captured: epoch, current: healthGateEpoch) else { return }",
                         range: awaitCall.upperBound..<source.endIndex),
            "G1/G2: a superseded request must bail before touching anything, in either outcome")
        let isRequestingReset = try XCTUnwrap(
            source.range(of: "healthGateState.isRequesting = false", range: guardLine.upperBound..<source.endIndex))
        let switchLine = try XCTUnwrap(
            source.range(of: "switch RedesignPermissionsBridge.healthOutcome", range: isRequestingReset.upperBound..<source.endIndex))
        XCTAssertTrue(capture.upperBound < awaitCall.lowerBound
                      && awaitCall.upperBound < guardLine.lowerBound
                      && guardLine.upperBound < isRequestingReset.lowerBound
                      && isRequestingReset.upperBound < switchLine.lowerBound,
                      "capture epoch, await, guard, THEN reset isRequesting, THEN the switch — in that order")
    }

    // MARK: - G3 (fix round 3) — the two containers re-probe Health on every step change

    /// `.onAppear` does not re-fire on scene reactivation and neither container observes
    /// `scenePhase`, so a member who backgrounds the app mid-flow and revokes Health in Settings
    /// would otherwise carry the appear-time verdict all the way to commit. `.task(id: flow.step)`
    /// re-probes on every step transition, so the commit gate reads a verdict at most one screen
    /// old. Two concurrent probes (this one and `SessionSetupView.loadStateOnAppear`'s) both
    /// funnel through `HealthKitService.applyReadVerification`, the single write point — harmless.
    /// *** NAMED MUTANT (g3-redesign-reprobe-removed) — delete the `.task(id:)` modifier: dies
    /// here. ***
    func testRedesignSetupFlowReprobesHealthOnEveryStepChange() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift")
        XCTAssertTrue(source.contains(".task(id: flow.step) { _ = await healthKitService.reverifyReadAccess() }"),
                      "G3: a stale verdict must not survive backgrounding mid-flow")
    }

    /// The shipped (`#else`) arm's own copy.
    /// *** NAMED MUTANT (g3-shipped-reprobe-removed) — delete the `.task(id:)` modifier: dies
    /// here. ***
    func testShippedSetupFlowReprobesHealthOnEveryStepChange() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SetupFlowView.swift")
        XCTAssertTrue(source.contains(".task(id: flow.step) { _ = await healthKitService.reverifyReadAccess() }"),
                      "G3: a stale verdict must not survive backgrounding mid-flow")
    }

    // MARK: - F3 (fix round 2) — the two commit sites log which precondition failed

    /// F3: `.screenTimeGate`/`.chooseApps` at the commit sites are not actually unreachable
    /// (Screen Time is revocable in Settings while the flow is open) — a silent `break` made
    /// that tap a dead button with no trace. No UI is added (parked as a founder decision); the
    /// refusal is at least no longer silent to us.
    /// *** NAMED MUTANT (f3-redesign-screenTimeGate-log-removed) — delete that log line: dies on
    /// the first assertion. ***
    /// *** NAMED MUTANT (f3-redesign-chooseApps-log-removed) — delete that log line: dies on the
    /// second assertion. ***
    func testRedesignCommitLogsWhichPreconditionFailedRatherThanSilentlyRefusing() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift")
        XCTAssertTrue(source.contains(
            #"TitheLog.session.error("commit gate refused: Screen Time authorization missing at commit time")"#))
        XCTAssertTrue(source.contains(
            #"TitheLog.session.error("commit gate refused: no apps selected at commit time")"#))
    }

    /// F3, the shipped (`#else`) arm's own commit.
    /// *** NAMED MUTANT (f3-shipped-screenTimeGate-log-removed) — delete that log line: dies on
    /// the first assertion. ***
    /// *** NAMED MUTANT (f3-shipped-chooseApps-log-removed) — delete that log line: dies on the
    /// second assertion. ***
    func testShippedCommitLogsWhichPreconditionFailedRatherThanSilentlyRefusing() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SetupFlowView.swift")
        XCTAssertTrue(source.contains(
            #"TitheLog.session.error("commit gate refused: Screen Time authorization missing at commit time")"#))
        XCTAssertTrue(source.contains(
            #"TitheLog.session.error("commit gate refused: no apps selected at commit time")"#))
    }

    // MARK: - F4(c) (fix round 2) — the two commit-site copies of isRequesting/yield were unpinned

    /// Scoped to `requestHealthThenCommit()`'s own brace-matched body so a copy elsewhere in the
    /// file (there is none, but the point of scoping stands) could not satisfy it.
    /// *** NAMED MUTANT (f4c-redesign-isRequesting-guard-removed) — delete
    /// `guard !healthGateState.isRequesting else { return }`: dies on the first assertion. ***
    /// *** NAMED MUTANT (f4c-redesign-yield-removed) — delete `await Task.yield()`: dies on the
    /// `XCTUnwrap` for `yield`. ***
    func testRedesignRequestHealthThenCommitGuardsReentrancyAndYieldsBeforeReentering() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift")
        let body = try XCTUnwrap(Self.balanced(source, from: "private func requestHealthThenCommit() async {"))
        XCTAssertTrue(body.contains("guard !healthGateState.isRequesting else { return }"),
                      "a second tap while a request is already in flight must be a no-op")
        let grantedCase = try XCTUnwrap(body.range(of: "case .granted:"))
        let window = grantedCase.upperBound..<body.endIndex
        let dismissCover = try XCTUnwrap(body.range(of: "healthGateShown = false", range: window))
        let yield = try XCTUnwrap(body.range(of: "await Task.yield()", range: dismissCover.upperBound..<body.endIndex))
        let reenter = try XCTUnwrap(body.range(of: "attemptCommit()", range: yield.upperBound..<body.endIndex))
        XCTAssertTrue(dismissCover.upperBound < yield.lowerBound && yield.upperBound < reenter.lowerBound,
                      "cover dismiss, then a yield, then attemptCommit() — in that order")
    }

    /// The shipped (`#else`) arm's own copy.
    /// *** NAMED MUTANT (f4c-shipped-isRequesting-guard-removed) — delete the guard: dies on the
    /// first assertion. ***
    /// *** NAMED MUTANT (f4c-shipped-yield-removed) — delete `await Task.yield()`: dies on the
    /// `XCTUnwrap` for `yield`. ***
    func testShippedRequestHealthThenCommitGuardsReentrancyAndYieldsBeforeReentering() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SetupFlowView.swift")
        let body = try XCTUnwrap(Self.balanced(source, from: "private func requestHealthThenCommit() async {"))
        XCTAssertTrue(body.contains("guard !healthGateState.isRequesting else { return }"),
                      "a second tap while a request is already in flight must be a no-op")
        let grantedCase = try XCTUnwrap(body.range(of: "case .granted:"))
        let window = grantedCase.upperBound..<body.endIndex
        let dismissCover = try XCTUnwrap(body.range(of: "healthGateShown = false", range: window))
        let yield = try XCTUnwrap(body.range(of: "await Task.yield()", range: dismissCover.upperBound..<body.endIndex))
        let reenter = try XCTUnwrap(body.range(of: "attemptCommit()", range: yield.upperBound..<body.endIndex))
        XCTAssertTrue(dismissCover.upperBound < yield.lowerBound && yield.upperBound < reenter.lowerBound,
                      "cover dismiss, then a yield, then attemptCommit() — in that order")
    }

    // MARK: - F5 (fix round 2) — the Health gate resets on dismiss, at all three sites

    /// F5: nothing cleared `deniedLine` or `isRequesting` on dismiss before this — a member who
    /// saw a denial, backed out, and tapped Commit again would see the cover reopen already
    /// showing the OLD denial; a hung request would leave Connect disabled forever.
    /// *** NAMED MUTANT (f5-sessionsetupview-reset-narrowed) — `dismissHealthGate()` body
    /// reduced to only `healthGateShown = false`: dies on the `healthGateState.*`/epoch assertions. ***
    /// *** NAMED MUTANT (f5-sessionsetupview-not-wired) — `secondaryAction`/`backAction` reverted
    /// to `{ healthGateShown = false }`: dies on the two `components(separatedBy:)` assertions. ***
    /// *** NAMED MUTANT (g-sessionsetupview-epoch-not-incremented) — `healthGateEpoch += 1`
    /// deleted from `dismissHealthGate()`: dies on the epoch assertion below. ***
    func testSessionSetupViewResetsTheHealthGateOnDismiss() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SessionSetupView.swift")
        let body = try XCTUnwrap(Self.balanced(source, from: "private func dismissHealthGate() {"))
        XCTAssertTrue(body.contains("healthGateShown = false"))
        XCTAssertTrue(body.contains("healthGateEpoch += 1"),
                      "G1/G2: every dismiss must supersede any request already in flight")
        XCTAssertTrue(body.contains("healthGateState.isRequesting = false"))
        XCTAssertTrue(body.contains("healthGateState.deniedLine = nil"))
        XCTAssertEqual(source.components(separatedBy: "secondaryAction: { dismissHealthGate() }").count - 1, 1,
                       "the secondary control must reset through dismissHealthGate()")
        XCTAssertEqual(source.components(separatedBy: "backAction: { dismissHealthGate() }").count - 1, 1,
                       "the back action must reset through dismissHealthGate()")
    }

    /// F5, the redesign arm's own copy.
    /// *** NAMED MUTANT (f5-redesign-reset-narrowed) — body reduced to only
    /// `healthGateShown = false`: dies on the `healthGateState.*`/epoch assertions. ***
    /// *** NAMED MUTANT (f5-redesign-not-wired) — reverted to `{ healthGateShown = false }`:
    /// dies on the two `components(separatedBy:)` assertions. ***
    /// *** NAMED MUTANT (g-redesign-epoch-not-incremented) — `healthGateEpoch += 1` deleted:
    /// dies on the epoch assertion below. ***
    func testRedesignSetupFlowResetsTheHealthGateOnDismiss() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift")
        let body = try XCTUnwrap(Self.balanced(source, from: "private func dismissHealthGate() {"))
        XCTAssertTrue(body.contains("healthGateShown = false"))
        XCTAssertTrue(body.contains("healthGateEpoch += 1"),
                      "G1/G2: every dismiss must supersede any request already in flight")
        XCTAssertTrue(body.contains("healthGateState.isRequesting = false"))
        XCTAssertTrue(body.contains("healthGateState.deniedLine = nil"))
        XCTAssertEqual(source.components(separatedBy: "secondaryAction: { dismissHealthGate() }").count - 1, 1,
                       "the secondary control must reset through dismissHealthGate()")
        XCTAssertEqual(source.components(separatedBy: "backAction: { dismissHealthGate() }").count - 1, 1,
                       "the back action must reset through dismissHealthGate()")
    }

    /// F5, the shipped (`#else`) arm's own copy.
    /// *** NAMED MUTANT (f5-shipped-reset-narrowed) — body reduced to only
    /// `healthGateShown = false`: dies on the `healthGateState.*`/epoch assertions. ***
    /// *** NAMED MUTANT (f5-shipped-not-wired) — reverted to `{ healthGateShown = false }`:
    /// dies on the two `components(separatedBy:)` assertions. ***
    /// *** NAMED MUTANT (g-shipped-epoch-not-incremented) — `healthGateEpoch += 1` deleted:
    /// dies on the epoch assertion below. ***
    func testShippedSetupFlowResetsTheHealthGateOnDismiss() throws {
        let source = try Self.codeOnlySource("Tithe/Screens/SetupFlowView.swift")
        let body = try XCTUnwrap(Self.balanced(source, from: "private func dismissHealthGate() {"))
        XCTAssertTrue(body.contains("healthGateShown = false"))
        XCTAssertTrue(body.contains("healthGateEpoch += 1"),
                      "G1/G2: every dismiss must supersede any request already in flight")
        XCTAssertTrue(body.contains("healthGateState.isRequesting = false"))
        XCTAssertTrue(body.contains("healthGateState.deniedLine = nil"))
        XCTAssertEqual(source.components(separatedBy: "secondaryAction: { dismissHealthGate() }").count - 1, 1,
                       "the secondary control must reset through dismissHealthGate()")
        XCTAssertEqual(source.components(separatedBy: "backAction: { dismissHealthGate() }").count - 1, 1,
                       "the back action must reset through dismissHealthGate()")
    }

    // MARK: - Step 3 picture fixes, T1 (her review, addendum 48): S5 keeps "End early" on every phone

    /// Her review of the S5 pictures: on the iPhone SE (667pt) "End early" and the stake's
    /// destination sat below the fold, because the photograph's slot was the board's fixed 430 and
    /// the column fell back to scrolling. The photograph now gives way on a short phone,
    /// `min(430, max(220, H - 384))`, and the column's top follows it (56 above the photograph's
    /// foot, the board's `margin-top:-56px`).
    ///
    /// *** NAMED MUTANT `fixa-photo-fixed` (`photoHeight(forScreenHeight:)` answers the board's
    /// 430 for every height): dies on the SE row. ***
    func test_shieldPhotoGivesWayOnShortPhones() {
        XCTAssertEqual(ShieldScreen.Metrics.photoHeight(forScreenHeight: 874), 430)   // iPhone 17
        XCTAssertEqual(ShieldScreen.Metrics.photoHeight(forScreenHeight: 667), 283)   // iPhone SE
        XCTAssertEqual(ShieldScreen.Metrics.photoHeight(forScreenHeight: 500), 220)   // floor
        XCTAssertEqual(ShieldScreen.Metrics.contentTop(forScreenHeight: 874), 430 - 56)
        XCTAssertEqual(ShieldScreen.Metrics.contentTop(forScreenHeight: 667), 283 - 56)
    }

    /// 2026-10-02 (fix round 3, the SE capture): E7's 60 s timeout frame, with a goal on record, draws
    /// the headline, two lines, P-137, the carry link and "Open Settings"; on the iPhone SE (667pt)
    /// with the board's fixed 400 photograph "Open Settings" fell below the fold. E7's photograph now
    /// gives way as S5's does, and the iPhone 17 keeps the board's 400.
    ///
    /// *** NAMED MUTANT `e7-photo-fixed` (`photoHeight(forScreenHeight:)` answers 400 for every
    /// height): dies on the SE row. ***
    func test_e7PhotoGivesWayOnShortPhones() throws {
        typealias M = EarnBackScreen.Metrics
        XCTAssertEqual(M.photoHeight(forScreenHeight: 874), 400)   // iPhone 17: the board's
        XCTAssertEqual(M.photoHeight(forScreenHeight: 667), 667 - M.belowPhoto)   // iPhone SE
        XCTAssertLessThan(M.photoHeight(forScreenHeight: 667), 400)
        XCTAssertEqual(M.photoHeight(forScreenHeight: 500), 220)   // floor
        let screens = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/ConsequenceScreens.swift"))
        let e7 = try XCTUnwrap(Self.balanced(screens, from: "struct EarnBackScreen: View {"))
        let body = try XCTUnwrap(Self.balanced(e7, from: "var body: some View {"))
        XCTAssertTrue(body.contains("GeometryReader { proxy in"))
        XCTAssertTrue(body.contains(".frame(height: Metrics.photoHeight(forScreenHeight: proxy.size.height))"))
    }

    /// The foot (U3's offline notice and "End early") is drawn in `.safeAreaInset(edge: .bottom)`,
    /// outside the `ViewThatFits` and so outside its `ScrollView` fallback: ending is on screen
    /// whatever the column does. The column still carries the Q6 swipe's top measurement
    /// (`ShieldColumnTopKey`), so the swipe reads the column's top as before.
    ///
    /// *** NAMED MUTANT `fixa-end-early-in-column` ("End early" drawn back inside the column):
    /// dies on the column and foot assertions. ***
    func test_shieldFootIsPinnedOutsideTheScrollFallback() throws {
        let code = Self.codeOnly(try Self.repositoryFile("Tithe/Screens/Redesign/CommitFlowSessionScreens.swift"))
        let shield = try XCTUnwrap(code.range(of: "struct ShieldScreen: View {").flatMap { start in
            code.range(of: "struct CommitUnlockScreen").map { String(code[start.upperBound..<$0.lowerBound]) }
        })
        let body = try XCTUnwrap(Self.balanced(shield, from: "var body: some View {"))
        XCTAssertTrue(body.contains("GeometryReader { proxy in"), "the screen reads its own height")
        XCTAssertTrue(body.contains("HomeBoardPhoto(assetName: photoAssetName, height: Metrics.photoHeight(forScreenHeight: proxy.size.height))"))
        XCTAssertTrue(body.contains(".safeAreaInset(edge: .bottom, spacing: 0) { foot }"), "the foot is pinned to the bottom")
        let fits = try XCTUnwrap(Self.balanced(body, from: "ViewThatFits(in: .vertical) {"))
        XCTAssertTrue(fits.contains("ScrollView(.vertical, showsIndicators: false)"), "the column keeps its scroll fallback")
        XCTAssertFalse(fits.contains("foot"), "the foot is outside the scroll fallback")
        let column = try XCTUnwrap(Self.balanced(shield, from: "private func column(contentTop: CGFloat) -> some View {"))
        XCTAssertFalse(column.contains("HomeQuietLink"), "End early is not in the column")
        // 2026-09-30 (fix-c, batch B review): the U3 notice may sit in the column ONLY under the
        // accessibility branch (`!noticeInFoot`), at the column's end so it scrolls; at 100% text it
        // stays in the foot. The column names it in that one guarded arm and nowhere else.
        let columnArm = "if !noticeInFoot, let notice = Self.offlineNotice(isOnline: isOnline) {"
        XCTAssertEqual(column.components(separatedBy: "Self.offlineNotice(").count - 1, 1, "the column reads the notice once")
        XCTAssertTrue(column.contains(columnArm), "the U3 notice is in the column only under the accessibility branch")
        let flex = try XCTUnwrap(column.range(of: "Spacer(minLength: Metrics.columnGap)"))
        let arm = try XCTUnwrap(column.range(of: columnArm))
        XCTAssertLessThan(flex.lowerBound, arm.lowerBound, "the column's notice is its last element, after the cells")
        XCTAssertTrue(column.contains("Color.clear.preference(key: ShieldColumnTopKey.self, value: proxy.frame(in: .named(Metrics.space)).minY)"),
                      "Q6: the column's top is still measured")
        let foot = try XCTUnwrap(Self.balanced(shield, from: "private var foot: some View {"))
        XCTAssertTrue(foot.contains("if noticeInFoot, let notice = Self.offlineNotice(isOnline: isOnline) {"))
        let inFootRule = try XCTUnwrap(Self.balanced(shield, from: "private var noticeInFoot: Bool {"))
        XCTAssertTrue(inFootRule.contains("Self.offlineNoticeInFoot(isAccessibilitySize: dynamicTypeSize.isAccessibilitySize)"))
        XCTAssertTrue(shield.contains("@Environment(\\.dynamicTypeSize) private var dynamicTypeSize"))
        XCTAssertTrue(foot.contains("HomeQuietLink(title: Copy.endEarly, action: endEarlyAction)"))
        // 2026-09-30 (fix-b, batch A review): the foot sits on the ground, so a column scrolled
        // under it at an accessibility size never shows through "End early" or the U3 notice.
        //
        // *** NAMED MUTANT `fixb-foot-no-ground`: the foot's `.background(TitheDark.ground)` removed; dies. ***
        XCTAssertTrue(foot.hasSuffix(".background(TitheDark.ground)\n    "), "the foot's last modifier is the ground")
        XCTAssertEqual(foot.components(separatedBy: ".background(TitheDark.ground)").count - 1, 1)
    }

    /// 2026-09-30 (fix-c, batch B review): on an iPhone SE at AX5 the U3 notice in the pinned foot
    /// took about 265pt and cut "left to reclaim" mid-glyph. At an accessibility size the notice
    /// ends the scrolling column instead, and the foot keeps only "End early"; at every other size
    /// it stays in the foot exactly as before.
    ///
    /// *** NAMED MUTANT `fixc-notice-always-in-foot` (`offlineNoticeInFoot` answers true): dies on
    /// the accessibility rows. ***
    func test_shieldOfflineNoticeLeavesTheFootAtAccessibilitySizes() {
        let rows: [(size: DynamicTypeSize, inFoot: Bool)] = [
            (.xSmall, true), (.large, true), (.xxxLarge, true),
            (.accessibility1, false), (.accessibility3, false), (.accessibility5, false),
        ]
        for row in rows {
            XCTAssertEqual(ShieldScreen.offlineNoticeInFoot(isAccessibilitySize: row.size.isAccessibilitySize), row.inFoot, "\(row.size)")
        }
    }

    // MARK: - Step 3 picture fixes, T2: the DEBUG seed that draws E9's Health form

    /// `-titheSeedTerminal healthUnverified` answers only on the `conseqActive` node, and writes the
    /// engine's Health clear-out: the verdict `false`, nothing delivered, no debt, and nothing else.
    func test_theHealthUnverifiedSeedWritesTheEnginesClearOut() throws {
        XCTAssertTrue(SessionSeed.seedsHealthUnverified(arguments: ["-titheSeedSession", "conseqActive", "-titheSeedTerminal", "healthUnverified"]))
        XCTAssertFalse(SessionSeed.seedsHealthUnverified(arguments: ["-titheSeedSession", "conseqActive"]))
        XCTAssertFalse(SessionSeed.seedsHealthUnverified(arguments: ["-titheSeedSession", "conseqCompleted", "-titheSeedTerminal", "healthUnverified"]))
        XCTAssertFalse(SessionSeed.seedsHealthUnverified(arguments: ["-titheSeedTerminal", "healthUnverified"]))
        let seed = Self.codeOnly(try Self.repositoryFile("Tithe/Debug/SessionSeed.swift"))
        XCTAssertTrue(seed.hasPrefix("#if DEBUG"), "the seed never compiles into Release")
        let arm = try XCTUnwrap(Self.balanced(seed, from: "if seedsHealthUnverified(arguments: arguments) {"))
        XCTAssertTrue(arm.contains("defaults.set(false, forKey: AppGroup.Keys.healthReadsVerified)"))
        XCTAssertTrue(arm.contains("FitnessDebtManager.clearDebt()"))
        XCTAssertFalse(arm.contains("saveDebt"), "the Health clear-out mints nothing")
    }

    // MARK: - Step 3 picture fixes, T4 (R1, her ruling 4): sentence lines at 16

    /// One step 3 screen's code, from its `struct` line to the next top-level `struct` (or the
    /// file's end), comments stripped.
    private static func screenSlice(_ file: String, _ name: String) throws -> String {
        let code = codeOnly(try repositoryFile(file))
        let start = try XCTUnwrap(code.range(of: "struct \(name)"), "\(name) in \(file)")
        let rest = code[start.upperBound...]
        let end = rest.range(of: "\nstruct ")?.lowerBound ?? rest.endIndex
        return String(code[start.lowerBound..<end])
    }

    /// The modifiers a `Text` carries: from its needle to the next `Text(` (or 400 characters).
    private static func styling(of needle: String, in slice: String) throws -> String {
        let start = try XCTUnwrap(slice.range(of: needle), "the line \(needle)")
        let rest = slice[start.upperBound...]
        let end = rest.range(of: "Text(")?.lowerBound ?? rest.endIndex
        return String(rest[rest.startIndex..<end].prefix(400))
    }

    /// R1 (rulings taken on her behalf, reversible): every sentence-length line on the step 3
    /// screens draws at `bodySmall` 16 in the `.bodySmall` line box: the S1 destination line
    /// (a one-line button label, no line box), the S5 stake destination and U3 notice, the E4
    /// P-98 notice, the E6 card line, the E8 delivered, days and footnote lines, the B7 note, the
    /// S3 refusal, and B4's days-left and footnote.
    ///
    /// *** NAMED MUTANT `fixa-b4-footnote-14` (B4's footnote back on `subtitleSmall`): dies on the
    /// B4 footnote row here and on the label allowlist below. ***
    func test_stepThreeSentenceLinesDrawAtSixteen() throws {
        let redesign = "Tithe/Screens/Redesign/"
        let sites: [(file: String, screen: String, needle: String, lineBox: Bool)] = [
            ("CommitFlowSessionScreens.swift", "CommitReviewScreen", "Text(refusalNotice)", true),          // S3
            ("CommitFlowSessionScreens.swift", "ShieldScreen", "Text(line)", true),                         // S5 stake
            ("CommitFlowSessionScreens.swift", "ShieldScreen", "Text(notice)", true),                       // U3
            ("ConsequenceScreens.swift", "ConsequenceConfirmScreen", "Text(notice)", true),                 // E4 P-98
            ("SessionExitScreens.swift", "FitnessExitScreen", "Text(card == .moveNow ? moveNowLine : carryLine)", true), // E6
            ("ConsequenceScreens.swift", "ConsequenceCarriedScreen", "Text(row.deliveredLabel)", true),     // E8 delivered
            ("ConsequenceScreens.swift", "ConsequenceCarriedScreen", "Text(windowLabel ?? Copy.windowLine(for: .open))", true), // E8 days
            ("ConsequenceScreens.swift", "ConsequenceCarriedScreen", "Text(Copy.footnote)", true),          // E8 footnote
            ("ObligationScreens.swift", "LedgerScreen", "Text(row.note)", true),                            // B7 note
            ("ObligationScreens.swift", "FulfillScreen", "Text(windowLabel)", true),                        // B4 days left
            ("ObligationScreens.swift", "FulfillScreen", "Text(footnoteOverride ?? Copy.footnote)", true),  // B4 footnote
        ]
        // 2026-09-30 (fix-b, batch A review): S1's destination line is Medium 16, as the board draws
        // it (`linkMedium16`), not Roman. It is a tappable line with a chevron and no line box.
        //
        // *** NAMED MUTANT `fixb-s1-roman`: S1's destination line back on `bodySmall`; dies. ***
        let s1 = try Self.styling(of: "Text(content.destinationLine)",
                                  in: try Self.screenSlice(redesign + "SessionSetupScreen.swift", "SetupTermsScreen"))
        XCTAssertTrue(s1.contains(".font(TitheTypography.linkMedium16)"), "S1's destination line is Medium 16")
        XCTAssertEqual(s1.components(separatedBy: ".font(TitheTypography.").count - 1, 1, "S1: one type token")
        for site in sites {
            let slice = try Self.screenSlice(redesign + site.file, site.screen)
            let style = try Self.styling(of: site.needle, in: slice)
            XCTAssertTrue(style.contains(".font(TitheTypography.bodySmall)"), "\(site.screen) \(site.needle) draws at 16")
            XCTAssertEqual(style.components(separatedBy: ".font(TitheTypography.").count - 1, 1, "\(site.screen) \(site.needle): one type token")
            if site.lineBox {
                XCTAssertTrue(style.contains(".titheLineBox(.bodySmall)"), "\(site.screen) \(site.needle): the line box matches")
            }
        }
    }

    /// Every fixed type token under 16 declared in `block` (`static let x = Font.…(size: N)`),
    /// named as a call site names it: `owner`, then the enums it sits in (`TitheTypography.Handoff.body`).
    private static func smallTypeTokens(owner: String, in block: String) throws -> Set<String> {
        let font = try NSRegularExpression(pattern: #"^\s*static (?:let|var) (\w+)\s*(?::\s*Font)?\s*=\s*Font\.\w+\(.*\bsize:\s*([\d.]+)"#)
        let scope = try NSRegularExpression(pattern: #"^\s*enum (\w+)\b"#)
        // 2026-09-30 (fix-c, batch B review): scopes are a stack keyed by brace depth. An enum is
        // pushed at the depth its brace opens from and popped when the depth falls back to it, so
        // a scope ends on its own closing brace (it used to last until the next `enum` line).
        var tokens = Set<String>(), scopes: [(name: String, depth: Int)] = [], depth = 0
        for raw in block.components(separatedBy: "\n") {
            let line = raw.components(separatedBy: "//")[0]   // braces in comments are not code
            let range = NSRange(line.startIndex..., in: line)
            if let m = font.firstMatch(in: line, range: range),
               let name = Range(m.range(at: 1), in: line), let size = Range(m.range(at: 2), in: line),
               let points = Double(line[size]), points < 16 {
                tokens.insert((["\(owner)"] + scopes.map(\.name) + [String(line[name])]).joined(separator: "."))
            }
            if let m = scope.firstMatch(in: line, range: range), let r = Range(m.range(at: 1), in: line) {
                scopes.append((String(line[r]), depth))
            }
            for character in line where character == "{" || character == "}" {
                depth += character == "{" ? 1 : -1
                while let last = scopes.last, depth <= last.depth { scopes.removeLast() }
            }
        }
        return tokens
    }

    /// 2026-09-30 (fix-c, batch B review): the under-16 parse scopes a token by the enums it is
    /// really inside. A scope ends on its own closing brace, so a token after a nested enum keeps
    /// its outer enum, and a token after an enum closes is no longer qualified by it.
    func test_smallTypeParseScopesTokensByBraceDepth() throws {
        let block = """
            static let a = Font.custom(face, size: 12)
            enum Handoff {
                static let b = Font.custom(face, size: 13) // a { brace in a comment is not code
                enum Track {
                    static let c: CGFloat = 1
                }
                enum Pair { static let e: CGFloat = 2 }
                static let d = Font.custom(face, size: 14)
                static let f = Font.custom(face, size: 18)
            }
            enum Focus {
                static func body(_ size: CGFloat) -> Font {
                    .custom(face, size: size)
                }
            }
            static let g = Font.custom(face, size: 15)
            static let h = Font.custom(face, size: 16)
            """
        XCTAssertEqual(try Self.smallTypeTokens(owner: "T", in: block),
                       ["T.a", "T.Handoff.b", "T.Handoff.d", "T.g"])
    }

    /// The other half of R1: on the step 3 screens, type under 16 is left only on LABELS at the
    /// board's scale. 2026-09-30 (fix-b, batch A review): widened from three tokens to EVERY token
    /// under 16 in `TitheTypography` (Handoff and Focus included) and `TitheType`, read from
    /// `TitheDesignSystem.swift` itself so a new small token is covered without editing this
    /// test; and over `CommitPathsScreen` and the shared `SessionLoopContentBlocks` components the
    /// step 3 screens draw. Each slice names the labels it may carry and how many:
    /// - the Futura eyebrows (`microValue` 12): S1's section eyebrows, S2's "Where it redirects",
    ///   S5's session name;
    /// - the cell keys (`subtitleSmall` 14): S3's and S5's terms cells, E1's stat tile label;
    /// - the slider range (`subtitleSmall13`): S1;
    /// - S2's panel destination (`Handoff.body` 15) in `TithePathPanel`, an allowed exception.
    /// Anything else under 16 on these screens fails.
    ///
    /// *** NAMED MUTANT `fixb-small-type-sentence` (E4's P-98 notice on `TitheType.fineprint14`): dies. ***
    func test_stepThreeScreensKeepSmallTypeForLabelsOnly() throws {
        let design = try Self.repositoryFile("Tithe/Design/TitheDesignSystem.swift")
        func smallTokens(_ owner: String, from: String, to: String) throws -> Set<String> {
            let start = try XCTUnwrap(design.range(of: from)), rest = design[start.upperBound...]
            return try Self.smallTypeTokens(owner: owner, in: String(rest[..<(rest.range(of: to)?.lowerBound ?? rest.endIndex)]))
        }
        let small = try smallTokens("TitheTypography", from: "struct TitheTypography {", to: "\nenum TitheDark {")
            .union(try smallTokens("TitheType", from: "\nenum TitheType {", to: "\nextension View"))
        // Sweep guard: the parse found the tokens the review named, in both systems.
        for known in ["TitheTypography.subtitleSmall", "TitheTypography.subtitleSmall13", "TitheTypography.labelSmall",
                      "TitheTypography.bodyXSmall", "TitheTypography.labelXSmall", "TitheTypography.noticeMedium15",
                      "TitheTypography.microValue", "TitheTypography.Handoff.body", "TitheTypography.Handoff.bodySmall",
                      "TitheType.fineprint14", "TitheType.small15"] {
            XCTAssertTrue(small.contains(known), "the under-16 set holds \(known)")
        }
        XCTAssertFalse(small.contains("TitheTypography.bodySmall"), "16 is not under 16")
        XCTAssertGreaterThan(small.count, 30)

        let redesign = "Tithe/Screens/Redesign/", blocks = "Tithe/Components/Redesign/SessionLoopContentBlocks.swift"
        let eyebrow = "TitheTypography.microValue", key = "TitheTypography.subtitleSmall"
        let screens: [(file: String, screen: String, labels: [String: Int])] = [
            (redesign + "SessionSetupScreen.swift", "SetupTermsScreen",            // S1
             [eyebrow: 1, "TitheTypography.subtitleSmall13": 1]),                   // section eyebrow; slider range
            (redesign + "CommitFlowSessionScreens.swift", "CommitPathsScreen", [eyebrow: 1]),   // S2 "Where it redirects"
            (redesign + "CommitFlowSessionScreens.swift", "CommitReviewScreen", [key: 1]),      // S3 cell key
            // DATED CORRECTION 2026-10-01 (step 3, U2): a second eyebrow, U2's P-149 "Shield paused".
            (redesign + "CommitFlowSessionScreens.swift", "ShieldScreen", [eyebrow: 1, key: 1]), // S5 session name; cell key. DATED CORRECTION 2026-10-01 (her handoff): U2's P-149 eyebrow is retired
            (redesign + "CommitFlowSessionScreens.swift", "CommitUnlockScreen", [:]),
            (redesign + "ConsequenceScreens.swift", "ConsequenceCarriedScreen", [:]),
            (redesign + "ConsequenceScreens.swift", "ConsequenceCompletedScreen", [:]),
            (redesign + "ConsequenceScreens.swift", "EarnBackScreen", [:]),
            (redesign + "ConsequenceScreens.swift", "ShieldRestoreFailedSheet", [:]),
            (redesign + "ConsequenceScreens.swift", "ConsequenceConfirmScreen", [:]),
            (redesign + "ConsequenceScreens.swift", "GiftIncompleteScreen", [:]),
            (redesign + "SessionExitScreens.swift", "ExitPendingScreen", [:]),
            (redesign + "SessionExitScreens.swift", "ExitConfirmScreen", [:]),
            (redesign + "SessionExitScreens.swift", "SessionCompleteScreen", [:]),
            (redesign + "SessionExitScreens.swift", "FitnessExitScreen", [:]),
            (redesign + "ObligationScreens.swift", "FulfillScreen", [:]),
            (redesign + "ObligationScreens.swift", "LedgerScreen", [:]),
            (blocks, "TitheStatTile", [key: 1]),                                    // E1's tile label
            (blocks, "TitheExitGateFrame", [:]),
            (blocks, "TitheExitGateFigure", [:]),
            (blocks, "TitheCoverPhoto", [:]),
            // S2 panel destination: a name, not a sentence; her word pending (R1 reach).
            (blocks, "TithePathPanel", ["TitheTypography.Handoff.body": 1]),
        ]
        let reference = try NSRegularExpression(pattern: #"TitheTypography\.(?:[A-Z]\w*\.)*\w+|TitheType\.(?:[A-Z]\w*\.)*\w+"#)
        // 2026-09-30 (fix-c, batch B review): the parametric Focus ramp names its size at the call
        // site, so a Focus call is read by its argument: under 16, or not a literal, it counts.
        //
        // *** NAMED MUTANT `fixc-focus-14` (E4's P-98 notice on `TitheTypography.Focus.body(14)`): dies. ***
        let focus = try NSRegularExpression(pattern: #"TitheTypography\.Focus\.(\w+)\(([^)]*)\)"#)
        for screen in screens {
            let slice = try Self.screenSlice(screen.file, screen.screen)
            let whole = NSRange(slice.startIndex..., in: slice)
            var found: [String: Int] = [:]
            for m in reference.matches(in: slice, range: whole) {
                guard let r = Range(m.range, in: slice), small.contains(String(slice[r])) else { continue }
                found[String(slice[r]), default: 0] += 1
            }
            for m in focus.matches(in: slice, range: whole) {
                guard let r = Range(m.range, in: slice), let arg = Range(m.range(at: 2), in: slice) else { continue }
                let points = Double(slice[arg].trimmingCharacters(in: .whitespaces))
                if (points ?? 0) < 16 { found[String(slice[r]), default: 0] += 1 }
            }
            XCTAssertEqual(found, screen.labels, "\(screen.screen): type under 16 only on its named labels")
        }
    }

    // MARK: - T11 (2026-09-30, fix round C): covers and sheets obey the 100% text cap

    /// Every Swift file under `Tithe/` except `Tithe/Debug/`, as (repository-relative path, code
    /// with `//` comments stripped).
    private static func appSourceFiles(from filePath: String = #filePath) throws -> [(path: String, code: String)] {
        var root = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while !FileManager.default.fileExists(atPath: root.appendingPathComponent("Tithe.xcodeproj").path) {
            let parent = root.deletingLastPathComponent()
            guard parent.path != root.path else { throw NSError(domain: "pin", code: 1) }
            root = parent
        }
        let app = root.appendingPathComponent("Tithe")
        guard let walker = FileManager.default.enumerator(at: app, includingPropertiesForKeys: nil) else {
            throw NSError(domain: "pin", code: 2)
        }
        var files: [(path: String, code: String)] = []
        for case let url as URL in walker where url.pathExtension == "swift" {
            let relative = String(url.standardizedFileURL.path.dropFirst(root.standardizedFileURL.path.count + 1))
            if relative.hasPrefix("Tithe/Debug/") { continue }
            files.append((relative, codeOnly(try String(contentsOf: url, encoding: .utf8))))
        }
        return files.sorted { $0.path < $1.path }
    }

    private static func occurrences(of needle: String, in code: String) -> Int {
        code.components(separatedBy: needle).count - 1
    }

    /// The founder's cap ("i want to cap text at 100%", 2026-09-19) is set at the root, and
    /// presented content does not inherit it: the fix-b capture drew the S5 cover at AX5. So every
    /// `.fullScreenCover(` and `.sheet(` presenter applies `.titheTypeCeiling()` to its content.
    ///
    /// *** NAMED MUTANT `fixd-s5-uncapped` (the ceiling removed from HomeView's `activeCover`): dies. ***
    func test_everyPresenterAppliesTheTypeCeiling() throws {
        let files = try Self.appSourceFiles()
        var short: [String: String] = [:]
        var presenters = 0
        for file in files {
            let count = Self.occurrences(of: ".fullScreenCover(", in: file.code)
                + Self.occurrences(of: ".sheet(", in: file.code)
            presenters += count
            let ceilings = Self.occurrences(of: ".titheTypeCeiling()", in: file.code)
            if ceilings < count { short[file.path] = "\(ceilings) ceilings for \(count) presenters" }
        }
        XCTAssertGreaterThanOrEqual(presenters, 54, "the scan reads the app's presenters")
        XCTAssertEqual(short, [:], "every presenter caps its content's text size")
    }

    /// The root keeps the ceiling, through the one modifier, and the modifier caps at `.large`.
    func test_rootKeepsTheTypeCeiling() throws {
        let app = Self.codeOnly(try Self.repositoryFile("Tithe/TitheApp.swift"))
            .split(separator: "\n").filter { !$0.allSatisfy(\.isWhitespace) }.joined(separator: "\n")
        XCTAssertTrue(app.contains(".preferredColorScheme(.dark)\n            .titheTypeCeiling()"),
                      "the WindowGroup's root content applies the ceiling")
        XCTAssertFalse(app.contains("DynamicTypeSize.large"), "the root cap is the shared modifier, not its own literal")
        let tokens = Self.codeOnly(try Self.repositoryFile("Tithe/Design/TitheDesignSystem.swift"))
        XCTAssertTrue(tokens.contains("func titheTypeCeiling() -> some View { dynamicTypeSize(...DynamicTypeSize.large) }"))
    }
}
