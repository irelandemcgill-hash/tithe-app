import Foundation

// MARK: - RedesignFitnessStep / FitnessFlowState
//
// Part 2 plan 2, Task 3 (G12, G13, G14, G19; ruling B3). The fitGoal/fitTarget node's own two
// internally-managed steps, mirroring `Screen11_FitnessConfig.Step` in shape (neither step is an
// `OnboardingScreen` case, per the same R-T10-2 reasoning that screen's own header documents),
// but named separately since that type is `private` inside a file this plan does not touch.

enum RedesignFitnessStep { case fitGoal, fitTarget }

/// `bounds`/`stepSize` always come from `FitnessGoalPolicy.range(for:)`/`.step(for:)` for the
/// chosen unit (ruling B3: the live dial never reads the prototype's illustrative
/// 500...5,000/250 numbers), except in a DEBUG capture where `RedesignFitnessFlowModel
/// .DialOverride` substitutes them so a seeded shot can match the fixture route exactly.
struct FitnessFlowState {
    var step: RedesignFitnessStep
    var unit: RedesignFitnessUnit
    var target: Double
    var bounds: ClosedRange<Double>
    var stepSize: Double
    /// True for every real state (`continueFromGoal`'s policy-computed bounds, or a seeded
    /// `initialTarget` landing with no dial override); `RedesignFitnessFlow` renders
    /// `FitTargetScreen`'s `.policy` fill mode (`fillMin: bounds.lowerBound`, "empty at the
    /// floor" per the state matrix) whenever this is true. False only for the very first state
    /// when a DEBUG `DialOverride` supplied its own illustrative bounds/step/value (ruling B3),
    /// so the flow renders the SAME `.prototype` fill formula (`fillMin: 0`) the fixture route
    /// uses. The override exists precisely to reproduce that route byte-for-byte, and the two
    /// fill formulas disagree at a non-zero floor (`(1500-500)/(5000-500)` vs `1500/5000`).
    var isPolicyDriven: Bool
}

/// Drives `FitGoalScreen`/`FitTargetScreen` from the shipped fitness model: `RedesignFitnessFlow`
/// owns one of these, publishes `state`, and renders whichever screen `state.step` names.
///
/// On `continueFromGoal`, the target starts at a saved benchmark for the chosen unit when one
/// exists, read through `OnboardingStore` the same way `Screen11_FitnessConfig.hydrateFromStore()`
/// reads the primary type's benchmark (`Screen11_FitnessConfig.swift:82-88`), one load call per
/// unit's own key (`loadStepsBenchmark`/`loadCaloriesBenchmark`/`loadActiveMinutesBenchmark`/
/// `loadWorkoutsBenchmark`), never a mismatched one, or `FitnessGoalPolicy.defaultTarget(for:)`
/// (the range floor) otherwise.
@MainActor
final class RedesignFitnessFlowModel: ObservableObject {
    @Published private(set) var state: FitnessFlowState

    private let save: (FitnessGoalType, Int) -> Void
    private let onComplete: () -> Void
    private let onBack: () -> Void

    #if DEBUG
    /// DEBUG-only override for the live dial's bounds/step/starting value (ruling B3): lets a
    /// seeded `fitTarget` capture match the fixture route's illustrative 500...5,000/250/1,500
    /// numbers exactly instead of the founder-ruled policy band the live route otherwise always
    /// reads. Declared inside this `#if DEBUG` region only:
    /// `RedesignFitnessFlowModelTests.test_dialOverrideOnlyInDebug` pins that by source scan, and
    /// `ReleaseFixtureBoundaryPinTests`-style reasoning is why it never leaks into a production
    /// code path, a member's live dial always reads policy, never a capture override.
    struct DialOverride {
        let bounds: ClosedRange<Double>
        let step: Double
        let value: Double
    }

    init(initialUnit: RedesignFitnessUnit,
         initialTarget: Double? = nil,
         dialOverride: DialOverride? = nil,
         save: @escaping (FitnessGoalType, Int) -> Void,
         onComplete: @escaping () -> Void,
         onBack: @escaping () -> Void) {
        self.save = save
        self.onComplete = onComplete
        self.onBack = onBack
        state = Self.initialState(unit: initialUnit, initialTarget: initialTarget, dialOverride: dialOverride)
    }
    #else
    init(initialUnit: RedesignFitnessUnit,
         initialTarget: Double? = nil,
         save: @escaping (FitnessGoalType, Int) -> Void,
         onComplete: @escaping () -> Void,
         onBack: @escaping () -> Void) {
        self.save = save
        self.onComplete = onComplete
        self.onBack = onBack
        state = Self.initialState(unit: initialUnit, initialTarget: initialTarget)
    }
    #endif

    // MARK: - initial state

    /// Forward entry (no `initialTarget`): starts at `fitGoal` with the chosen unit's policy
    /// default target held ready (unused until `continueFromGoal` recomputes it, this is just a
    /// sane placeholder, never shown, since `fitGoal` renders no target). A seeded landing
    /// straight on `fitTarget` (`initialTarget` present) starts there instead, with that target
    /// and the chosen unit's policy bounds/step.
    private static func initialState(unit: RedesignFitnessUnit, initialTarget: Double?) -> FitnessFlowState {
        let mapped = RedesignFitnessMapping.goalType(for: unit)
        let bounds = FitnessGoalPolicy.range(for: mapped)
        let step = FitnessGoalPolicy.step(for: mapped)
        if let initialTarget {
            return FitnessFlowState(step: .fitTarget, unit: unit, target: initialTarget, bounds: bounds, stepSize: step, isPolicyDriven: true)
        }
        return FitnessFlowState(step: .fitGoal, unit: unit, target: FitnessGoalPolicy.defaultTarget(for: mapped),
                                bounds: bounds, stepSize: step, isPolicyDriven: true)
    }

    #if DEBUG
    /// A `dialOverride` always lands on `fitTarget` with the override's own bounds/step/value
    /// and `isPolicyDriven: false` (ruling B3): it exists precisely to capture that step
    /// matching the fixture route's `.prototype` fill exactly, so there is no meaningful
    /// `fitGoal`-landing case for it.
    private static func initialState(unit: RedesignFitnessUnit, initialTarget: Double?, dialOverride: DialOverride?) -> FitnessFlowState {
        guard let dialOverride else { return initialState(unit: unit, initialTarget: initialTarget) }
        return FitnessFlowState(step: .fitTarget, unit: unit, target: dialOverride.value,
                                bounds: dialOverride.bounds, stepSize: dialOverride.step, isPolicyDriven: false)
    }
    #endif

    // MARK: - intents

    /// `fitGoal`'s single-select choice: updates only the chosen unit; the target/bounds/step
    /// recompute happens in `continueFromGoal`, matching `Screen11_FitnessConfig`'s own
    /// `goalOptionRow` (picking a unit resets the target for THAT unit's own scale, not a stale
    /// carry-over from a different one).
    func chooseUnit(_ unit: RedesignFitnessUnit) {
        state.unit = unit
    }

    func continueFromGoal() {
        let mapped = RedesignFitnessMapping.goalType(for: state.unit)
        let saved = Self.savedBenchmark(for: mapped)
        state.target = saved.map(Double.init) ?? FitnessGoalPolicy.defaultTarget(for: mapped)
        state.bounds = FitnessGoalPolicy.range(for: mapped)
        state.stepSize = FitnessGoalPolicy.step(for: mapped)
        state.step = .fitTarget
        state.isPolicyDriven = true
    }

    func setTarget(_ value: Double) {
        state.target = value
    }

    /// Writes through `OnboardingStore.saveSingleUnitFitnessGoal(type:target:)` (G13), the same
    /// single-unit path `Screen11_FitnessConfig`'s own `fitTargetView` Continue button calls
    /// (`Screen11_FitnessConfig.swift:268`), which also clears `activeMinutesEnabled`.
    func continueFromTarget() {
        let mapped = RedesignFitnessMapping.goalType(for: state.unit)
        save(mapped, Int(state.target))
        onComplete()
    }

    /// `fitTarget` steps back to `fitGoal` without saving; `fitGoal` leaves the section entirely
    /// (mermaid `fitGoal --> appSelection : Back`, plan section 2.2).
    func back() {
        switch state.step {
        case .fitTarget: state.step = .fitGoal
        case .fitGoal: onBack()
        }
    }

    /// Per-unit saved benchmark, one load call per unit's own key, mirroring
    /// `Screen11_FitnessConfig.hydrateFromStore()`'s own read but keyed to whichever unit was
    /// just chosen on `fitGoal`, not only the store's current primary type.
    private static func savedBenchmark(for type: FitnessGoalType) -> Int? {
        let store = OnboardingStore()
        switch type {
        case .steps:           return store.loadStepsBenchmark()
        case .activeCalories:  return store.loadCaloriesBenchmark()
        case .exerciseMinutes: return store.loadActiveMinutesBenchmark()
        case .specificWorkout: return store.loadWorkoutsBenchmark()
        }
    }
}
