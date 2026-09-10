import XCTest
@testable import Tithe

/// Part 2 plan 2, Task 2 (G3, G4, ruling B1). Pins the amount node's flow-level routing (which
/// screen a `RedesignOnboardingPath` picks), the one-clamp property (`RedesignAmountPolicy.
/// clamped` calling through to `TitheAmountPolicy.clamp` for the tithe amount's own bounds),
/// the bounds source (`titheBounds` == `TitheAmountPolicy.floor`/`.cap`, read by
/// `AmountFutureScreen`/`AmountCauseScreen` instead of a `10`/`200` literal), and that the
/// Continue callback is forwarded straight through. House convention: no ViewInspector in this
/// project — pure logic is tested directly, wiring that a plain-value test cannot reach is
/// pinned by source scan (same approach `RedesignAppSelectionFlowTests`/
/// `RedesignOnboardingContainerPinTests` already use).
final class RedesignAmountFlowTests: XCTestCase {

    // MARK: - screen(for:)

    func test_pathPicksScreen() {
        XCTAssertEqual(RedesignAmountFlow.screen(for: .future), .future)
        XCTAssertEqual(RedesignAmountFlow.screen(for: .philanthropy), .cause)
    }

    /// `.fitness` never reaches `.amount` in the real container — `OnboardingState.nextScreen`'s
    /// `.appSelection` branch routes `selectedMethod == .wellbeing` (the path
    /// `RedesignPathMapping` maps to `.fitness`) to `.fitnessConfig` instead, before `.amount`
    /// is ever reached. `screen(for:)` still answers `.future` for `.fitness` so the switch
    /// stays total rather than partial or force-unwrapped; this pins that answer as a
    /// deliberate, visible default — not an accident of case order — per the brief's own
    /// instruction to pin it with a comment.
    func test_fitnessMapsToFutureAsAnUnreachableDefensiveDefault() {
        XCTAssertEqual(RedesignAmountFlow.screen(for: .fitness), .future)
    }

    /// Companion source pin: the container's `.amount` case is reached only from
    /// `OnboardingState.nextScreen`'s `.appSelection` branch, and that branch routes the
    /// Fitness path (`selectedMethod == .wellbeing`) to `.fitnessConfig`, never `.amount` — so
    /// `RedesignAmountFlow.screen(for: .fitness)` above is never actually asked for by a real
    /// walk through the app, only reachable by constructing the flow directly (as this test
    /// file's own test above does).
    func test_theContainerNeverReachesAmountOnTheFitnessPath() throws {
        let state = try Self.sourceFile("Tithe/OnboardingState.swift")
        guard let appSelectionRange = state.range(of: "case .appSelection:"),
              let amountRange = state.range(of: "case .amount:", range: appSelectionRange.upperBound..<state.endIndex)
        else {
            XCTFail("expected `case .appSelection:` followed by `case .amount:` in OnboardingState.nextScreen")
            return
        }
        let appSelectionBody = state[appSelectionRange.upperBound..<amountRange.lowerBound]
        XCTAssertTrue(appSelectionBody.contains(".fitnessConfig"),
                      "`.appSelection` must route the Fitness path to `.fitnessConfig`, never `.amount`")
    }

    // MARK: - RedesignAmountPolicy.clamped calls through to TitheAmountPolicy.clamp

    func test_clampedCallsThroughToTitheAmountPolicyForTheTitheBounds() {
        XCTAssertEqual(
            RedesignAmountPolicy.clamped(5, min: TitheAmountPolicy.floor, max: TitheAmountPolicy.cap),
            TitheAmountPolicy.clamp(5)
        )
        XCTAssertEqual(
            RedesignAmountPolicy.clamped(250, min: TitheAmountPolicy.floor, max: TitheAmountPolicy.cap),
            TitheAmountPolicy.clamp(250)
        )
        // Concrete values too, so this does not only ever match itself: floor $10, cap $200
        // (Decision #16 / founder ruling F2a).
        XCTAssertEqual(RedesignAmountPolicy.clamped(5, min: TitheAmountPolicy.floor, max: TitheAmountPolicy.cap), 10)
        XCTAssertEqual(RedesignAmountPolicy.clamped(250, min: TitheAmountPolicy.floor, max: TitheAmountPolicy.cap), 200)
    }

    /// `fitTarget`'s own bounds (500...5000) are NOT the tithe amount's — `clamped` must keep
    /// the plain arithmetic for them rather than routing through `TitheAmountPolicy`, which
    /// would silently reclamp into [10, 200] and break the fitness dial.
    func test_clampedKeepsLocalArithmeticForNonTitheBounds() {
        XCTAssertEqual(RedesignAmountPolicy.clamped(100, min: 500, max: 5000), 500)
        XCTAssertEqual(RedesignAmountPolicy.clamped(6000, min: 500, max: 5000), 5000)
        XCTAssertEqual(RedesignAmountPolicy.clamped(2000, min: 500, max: 5000), 2000)
    }

    // MARK: - bounds source

    func test_boundsEqualPolicy() {
        XCTAssertEqual(RedesignAmountPolicy.titheBounds.min, TitheAmountPolicy.floor)
        XCTAssertEqual(RedesignAmountPolicy.titheBounds.max, TitheAmountPolicy.cap)
        XCTAssertEqual(RedesignAmountPolicy.titheBounds.min, 10)
        XCTAssertEqual(RedesignAmountPolicy.titheBounds.max, 200)
    }

    /// Source pin: `AmountFutureScreen`/`AmountCauseScreen` must read the policy's bounds, not
    /// write `10`/`200` literals a second time — the ship-check guard only catches a
    /// `min(max(` literal, not a bare numeric bound, so this closes that specific gap.
    func test_amountScreensReadBoundsFromThePolicyNotLiterals() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/AmountFutureScreen.swift")
        XCTAssertFalse(source.contains("min: 10, max: 200"),
                       "AmountFutureScreen.swift must not hardcode the tithe amount bounds")
        XCTAssertEqual(source.components(separatedBy: "RedesignAmountPolicy.titheBounds.min").count - 1, 2,
                       "both AmountFutureScreen and AmountCauseScreen must read titheBounds.min")
        XCTAssertEqual(source.components(separatedBy: "RedesignAmountPolicy.titheBounds.max").count - 1, 2,
                       "both AmountFutureScreen and AmountCauseScreen must read titheBounds.max")
    }

    // MARK: - Continue writes through to the callback

    /// `RedesignAmountFlow` stores `onContinue` as a plain closure property and `body` wires it
    /// straight to whichever screen's `primaryAction` (see the source pin below) — so calling
    /// it directly with a value already put through `RedesignAmountPolicy.clamped` (the ONLY
    /// shape of value `AmountPickerScreen`'s stepper ever produces) exercises exactly what a
    /// real Continue tap hands the container.
    func test_continueWritesThroughTheCallback() {
        var received: [Double] = []
        let flow = RedesignAmountFlow(
            path: .future,
            initialValue: 25,
            onContinue: { received.append($0) },
            onBack: {}
        )
        let clamped = RedesignAmountPolicy.clamped(250, min: TitheAmountPolicy.floor, max: TitheAmountPolicy.cap)
        flow.onContinue(clamped)
        XCTAssertEqual(received, [200])
    }

    /// Source pin: `body` must wire the picked screen's `primaryAction`/`backAction` straight
    /// through to `onContinue`/`onBack` for BOTH screens — no local wrapping that could drop or
    /// alter the value the runtime test above exercises directly.
    func test_bodyForwardsCallbacksStraightThroughForBothScreens() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignAmountFlow.swift")
        XCTAssertEqual(source.components(separatedBy: "primaryAction: onContinue, backAction: onBack").count - 1, 2,
                       "both AmountFutureScreen and AmountCauseScreen call sites must forward onContinue/onBack directly")
    }

    // MARK: - source helper (mirrors RedesignAppSelectionFlowTests' own copy — no shared
    // test-utilities target in this project)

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
}
