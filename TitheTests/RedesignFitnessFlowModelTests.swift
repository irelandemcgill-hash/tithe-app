import XCTest
@testable import Tithe

/// Part 2 plan 2, Task 3 (G12, G13, G14, G19; ruling B3). Pins the fitGoal/fitTarget flow model:
/// the policy-floor default, that the dial band always comes from `FitnessGoalPolicy`, that
/// Continue writes through the single-unit save exactly, and the two distinct Back behaviours
/// (step-back without saving vs leaving the section).
final class RedesignFitnessFlowModelTests: XCTestCase {
    var store: OnboardingStore!

    override func setUp() {
        super.setUp()
        store = OnboardingStore()
        store.clear()
    }

    override func tearDown() {
        store.clear()
        store = nil
        super.tearDown()
    }

    @MainActor
    private func makeModel(
        unit: RedesignFitnessUnit = .steps,
        initialTarget: Double? = nil,
        dialOverride: RedesignFitnessFlowModel.DialOverride? = nil,
        save: @escaping (FitnessGoalType, Int) -> Void = { _, _ in },
        onComplete: @escaping () -> Void = {},
        onBack: @escaping () -> Void = {}
    ) -> RedesignFitnessFlowModel {
        RedesignFitnessFlowModel(initialUnit: unit, initialTarget: initialTarget, dialOverride: dialOverride,
                                 save: save, onComplete: onComplete, onBack: onBack)
    }

    // MARK: - target defaults to the policy floor

    @MainActor
    func test_targetDefaultsToPolicyFloor() {
        let steps = makeModel(unit: .steps)
        steps.chooseUnit(.steps)
        steps.continueFromGoal()
        XCTAssertEqual(steps.state.target, 8_000)

        let workouts = makeModel(unit: .workouts)
        workouts.chooseUnit(.workouts)
        workouts.continueFromGoal()
        XCTAssertEqual(workouts.state.target, 1)
    }

    /// A saved benchmark for the chosen unit wins over the policy floor.
    @MainActor
    func test_continueFromGoalPrefersASavedBenchmarkOverThePolicyFloor() {
        store.saveStepsBenchmark(12_000)
        let model = makeModel(unit: .steps)
        model.chooseUnit(.steps)
        model.continueFromGoal()
        XCTAssertEqual(model.state.target, 12_000)
    }

    // MARK: - dial bounds are policy

    @MainActor
    func test_dialBoundsArePolicy() {
        let steps = makeModel(unit: .steps)
        steps.chooseUnit(.steps)
        steps.continueFromGoal()
        XCTAssertEqual(steps.state.bounds, 8_000...30_000)
        XCTAssertEqual(steps.state.stepSize, 500)
        XCTAssertTrue(steps.state.isPolicyDriven)

        let calories = makeModel(unit: .calories)
        calories.chooseUnit(.calories)
        calories.continueFromGoal()
        XCTAssertEqual(calories.state.bounds, 100...1_500)
        XCTAssertEqual(calories.state.stepSize, 50)
    }

    // MARK: - Continue saves the single unit

    @MainActor
    func test_continueSavesSingleUnit() {
        var recorded: (FitnessGoalType, Int)?
        let model = makeModel(unit: .minutes, save: { recorded = ($0, $1) })
        model.chooseUnit(.minutes)
        model.continueFromGoal()
        model.setTarget(45)
        model.continueFromTarget()
        XCTAssertEqual(recorded?.0, .exerciseMinutes)
        XCTAssertEqual(recorded?.1, 45)
    }

    // MARK: - Back

    @MainActor
    func test_backFromTargetReturnsToGoalWithoutSaving() {
        var saveCalled = false
        let model = makeModel(unit: .steps, save: { _, _ in saveCalled = true })
        model.continueFromGoal()
        XCTAssertEqual(model.state.step, .fitTarget)
        model.back()
        XCTAssertEqual(model.state.step, .fitGoal)
        XCTAssertFalse(saveCalled)
    }

    @MainActor
    func test_backFromGoalLeavesTheSection() {
        var backCalled = false
        let model = makeModel(unit: .steps, onBack: { backCalled = true })
        XCTAssertEqual(model.state.step, .fitGoal)
        model.back()
        XCTAssertTrue(backCalled)
    }

    // MARK: - a DEBUG dial override lands directly on fitTarget

    @MainActor
    func test_dialOverrideLandsOnFitTargetWithItsOwnValues() {
        let override = RedesignFitnessFlowModel.DialOverride(bounds: 500...5_000, step: 250, value: 1_500)
        let model = makeModel(unit: .steps, dialOverride: override)
        XCTAssertEqual(model.state.step, .fitTarget)
        XCTAssertEqual(model.state.target, 1_500)
        XCTAssertEqual(model.state.bounds, 500...5_000)
        XCTAssertEqual(model.state.stepSize, 250)
        // The override reproduces the fixture route's `.prototype` fill formula, not `.policy`'s;
        // see `FitnessFlowState.isPolicyDriven`'s own doc comment.
        XCTAssertFalse(model.state.isPolicyDriven)
    }

    // MARK: - the override type exists only under #if DEBUG (source-scan pin)

    func test_dialOverrideOnlyInDebug() throws {
        let source = try Self.sourceFile("Tithe/Screens/Redesign/Integration/RedesignFitnessFlowModel.swift")
        let lines = source.components(separatedBy: "\n")
        var debugDepth = 0
        var sawInsideDebug = false
        var sawOutsideDebug = false
        for raw in lines {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("#if DEBUG") { debugDepth += 1; continue }
            if line.hasPrefix("#endif") {
                if debugDepth > 0 { debugDepth -= 1 }
                continue
            }
            if line.hasPrefix("//") { continue }
            if line.contains("struct DialOverride") {
                if debugDepth > 0 { sawInsideDebug = true } else { sawOutsideDebug = true }
            }
        }
        XCTAssertTrue(sawInsideDebug, "DialOverride must be declared inside a #if DEBUG region")
        XCTAssertFalse(sawOutsideDebug, "DialOverride must not be declared outside a #if DEBUG region")
    }

    // MARK: - source helper (mirrors RedesignAmountFlowTests' own copy; no shared
    // test-utilities target in this project)

    private static func sourceFile(_ relativePath: String, from filePath: String = #filePath) throws -> String {
        var directory = URL(fileURLWithPath: filePath).deletingLastPathComponent()
        while directory.path != "/" {
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("Tithe.xcodeproj").path) {
                return try String(contentsOf: directory.appendingPathComponent(relativePath), encoding: .utf8)
            }
            directory = directory.deletingLastPathComponent()
        }
        struct RootNotFound: Error {}
        throw RootNotFound()
    }
}
