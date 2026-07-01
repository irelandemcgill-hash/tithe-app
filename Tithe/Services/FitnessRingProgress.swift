import Foundation

// MARK: - FitnessRingProgress

/// Computes ring-fill fractions for the fitness unlock screen's live progress
/// ring (Bright Studios brief, task #88 — the brief calls this "the most
/// complex screen in the app" and asks for a working prototype before visual
/// design commits). A pure function over already-fetched progress/target
/// values — no HealthKit or polling logic lives here; that already exists
/// and works (`FitnessConsequenceService`, 30s Combine timer, App Group
/// writes, auto-unlock on goal met). This only turns raw numbers into a
/// normalized [0, 1] fraction for a ring to render.
///
/// Scope note: the brief describes a single ring for a single fitness
/// metric. This app's existing fitness consequence flow supports an
/// optional COMPOUND second metric (e.g. steps + active minutes, both
/// required) that the brief doesn't address at all — a real gap between the
/// two documents. Both fractions are exposed here; how two simultaneous
/// goals render as "a" ring (two concentric rings? one ring showing the
/// lagging metric?) is a visual decision for Daniel, not resolved by this
/// engine.
struct FitnessRingProgress: Equatable {

    let primaryFraction: Double
    let secondaryFraction: Double?

    /// True only when every configured goal (primary, and secondary if
    /// present) is fully met — matches `HealthKitService.hasFulfilledFitnessGoal`'s
    /// compound-AND semantics, so the ring's "full" state agrees with the
    /// state that actually clears the shields.
    var isFullyMet: Bool {
        primaryFraction >= 1.0 && (secondaryFraction.map { $0 >= 1.0 } ?? true)
    }

    init(currentPrimary: Double, targetPrimary: Double, currentSecondary: Double? = nil, targetSecondary: Double? = nil) {
        primaryFraction = Self.fraction(current: currentPrimary, target: targetPrimary)
        if let currentSecondary, let targetSecondary {
            secondaryFraction = Self.fraction(current: currentSecondary, target: targetSecondary)
        } else {
            secondaryFraction = nil
        }
    }

    /// Builds directly from `FitnessConsequenceService`'s published state.
    /// `targetSecondaryGoal == 0` means no secondary metric is configured
    /// this session (the service's own convention — see its doc comment).
    /// `@MainActor` because the service's properties are actor-isolated;
    /// every real call site (a View's body, an `@MainActor`-annotated test)
    /// already satisfies this — the base struct itself stays plain and
    /// freely testable with raw doubles.
    @MainActor
    init(service: FitnessConsequenceService) {
        self.init(
            currentPrimary: service.currentProgress,
            targetPrimary: service.targetGoal,
            currentSecondary: service.targetSecondaryGoal > 0 ? service.currentSecondaryProgress : nil,
            targetSecondary: service.targetSecondaryGoal > 0 ? service.targetSecondaryGoal : nil
        )
    }

    /// A target ≤ 0 is a degenerate/misconfigured goal — treated as
    /// vacuously met (fraction 1.0), matching the existing `current >= target`
    /// semantics elsewhere (e.g. `HealthKitService.hasFulfilledFitnessGoal`),
    /// where any non-negative current value already satisfies a zero target.
    private static func fraction(current: Double, target: Double) -> Double {
        guard target > 0 else { return 1.0 }
        return min(max(current / target, 0), 1)
    }
}
