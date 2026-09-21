import SwiftUI

/// Part 2 plan 2, Task 3 (G12, G13, G14, G19; ruling B3). Thin renderer over
/// `RedesignFitnessFlowModel`: wires the model's published `state` and its intents to
/// `FitGoalScreen`/`FitTargetScreen`. This is the `.fitnessConfig` case body
/// (`RedesignOnboardingContainerView.swift`), replacing the shipped `Screen11_FitnessConfig()`.
///
/// `store` is passed in rather than constructed here so the container owns the single
/// `OnboardingStore()` instance, mirroring the "Container:" line in the task brief.
struct RedesignFitnessFlow: View {
    var onComplete: () -> Void
    @StateObject private var model: RedesignFitnessFlowModel

    init(onComplete: @escaping () -> Void, onBack: @escaping () -> Void, store: OnboardingStore) {
        self.onComplete = onComplete
        // `seed` (M3 fix) lives inside the DEBUG branch below: the `#else` branch never reads
        // it, so binding it above the `#if` produced an unused-value warning on a Release build.
        #if DEBUG
        let seed = Self.seed()
        _model = StateObject(wrappedValue: RedesignFitnessFlowModel(
            initialUnit: seed?.unit ?? .steps,
            initialTarget: Self.initialTarget(seed: seed),
            dialOverride: Self.dialOverride(seed: seed),
            save: store.saveSingleUnitFitnessGoal(type:target:),
            loadBenchmark: Self.loadBenchmark(from: store),
            onComplete: onComplete,
            onBack: onBack))
        #else
        _model = StateObject(wrappedValue: RedesignFitnessFlowModel(
            initialUnit: .steps,
            initialTarget: nil,
            save: store.saveSingleUnitFitnessGoal(type:target:),
            loadBenchmark: Self.loadBenchmark(from: store),
            onComplete: onComplete,
            onBack: onBack))
        #endif
    }

    var body: some View {
        // The `Group` exists only to give the step switch one container to hang the VoiceOver
        // announcement on (G8; STAGED, not granted); it draws nothing and lays out nothing.
        Group {
            switch model.state.step {
            case .fitGoal:
                FitGoalScreen(
                    initialSelection: model.state.unit,
                    primaryAction: { unit in
                        guard let unit else { return }
                        model.chooseUnit(unit)
                        model.continueFromGoal()
                    },
                    backAction: { model.back() }
                )
            case .fitTarget:
                FitTargetScreen(
                    initialValue: model.state.target,
                    unit: model.state.unit,
                    bounds: model.state.bounds,
                    step: model.state.stepSize,
                    // `.policy` on every real state; `.prototype` only for the one DEBUG capture
                    // state a `DialOverride` produces, so that seeded shot matches the fixture
                    // route's own fill formula exactly (`FitnessFlowState.isPolicyDriven`'s own doc
                    // comment).
                    fillMode: model.state.isPolicyDriven ? .policy : .prototype,
                    primaryAction: { value in
                        model.setTarget(value)
                        model.continueFromTarget()
                    },
                    backAction: { model.back() }
                )
            }
        }
        .titheAnnouncesScreenChange(on: model.state.step)
    }

    // MARK: DEBUG state seed
    //
    // `-titheSeedFitness <fitGoal|fitTarget> [-titheSeedFitnessUnit steps|calories|minutes|
    // workouts] [-titheSeedFitnessDial min,max,step,value]` (`OnboardingSeed.fitness(arguments:)`).
    // Lets the diff loop capture either step of the real route. `-titheSeedFitnessDial` (ruling
    // B3) overrides the live dial's bounds/step/starting value so a seeded `fitTarget` capture
    // can match the fixture route's illustrative 500...5,000/250/1,500 numbers exactly, instead
    // of the founder-ruled `FitnessGoalPolicy` band the live route otherwise always reads.
    //
    // `seed()` returns nil unconditionally in Release, so `initialTarget`/`dialOverride` below
    // always take their nil branch there; the seed-only helper (`dialOverride`) stays
    // `#if DEBUG`-fenced so Release never names `RedesignFitnessFlowModel.DialOverride` at all.
    typealias Seed = (step: RedesignFitnessStep, unit: RedesignFitnessUnit,
                      dial: (min: Double, max: Double, step: Double, value: Double)?)

    private static func seed() -> Seed? {
        #if DEBUG
        return OnboardingSeed.fitness(arguments: ProcessInfo.processInfo.arguments)
        #else
        return nil
        #endif
    }

    /// nil when no seed, or when the seed lands on `fitGoal` (nothing to show on `fitTarget`
    /// yet). Otherwise the dial's explicit value if one was seeded, or the chosen unit's policy
    /// default target.
    private static func initialTarget(seed: Seed?) -> Double? {
        guard let seed, seed.step == .fitTarget else { return nil }
        if let dial = seed.dial { return dial.value }
        return FitnessGoalPolicy.defaultTarget(for: RedesignFitnessMapping.goalType(for: seed.unit))
    }

    #if DEBUG
    private static func dialOverride(seed: Seed?) -> RedesignFitnessFlowModel.DialOverride? {
        guard let seed, seed.step == .fitTarget, let dial = seed.dial else { return nil }
        return .init(bounds: dial.min...dial.max, step: dial.step, value: dial.value)
    }
    #endif

    // MARK: - benchmark read (M2 fix)
    //
    // `RedesignFitnessFlowModel.continueFromGoal()` used to construct its own `OnboardingStore()`
    // to read a saved per-unit benchmark, an unmocked dependency on the App Group defaults. The
    // container already owns the single `OnboardingStore()` instance passed into this view's own
    // `init` (see the type doc comment above); this closure reads through that same instance, one
    // load call per unit's own key, mirroring `Screen11_FitnessConfig.hydrateFromStore()`'s own
    // read (`Screen11_FitnessConfig.swift:82-88`).
    /// Private again 2026-09-18 (setup-flow truth fixes, final fix wave, ruling S-10). It was
    /// de-privatised on 2026-09-17 for `RedesignSetupFlow.storedGoal`'s fallback; that fallback
    /// now composes from `CompoundFitnessGoal.fromOnboarding()` — the goal the SESSION arms —
    /// so this file is its only caller again.
    private static func loadBenchmark(from store: OnboardingStore) -> (FitnessGoalType) -> Int? {
        { type in
            switch type {
            case .steps:           return store.loadStepsBenchmark()
            case .activeCalories:  return store.loadCaloriesBenchmark()
            case .exerciseMinutes: return store.loadActiveMinutesBenchmark()
            case .specificWorkout: return store.loadWorkoutsBenchmark()
            }
        }
    }
}
