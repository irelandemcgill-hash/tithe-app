import Foundation

// MARK: - HabitRecommendationEngine
// Pure function: quiz answers -> recommended habits from CuratedHabit.library.
// No persistence, no side effects. Called by QuizViewModel.

struct HabitRecommendationEngine {

    /// Takes quiz answers and returns a filtered, ranked array of CuratedHabit entries.
    ///
    /// Algorithm:
    /// 1. Filter library to only selected categories
    /// 2. Ensure at least 1 habit per selected category (diversity guarantee)
    /// 3. Fill remaining slots with stress-relevant picks
    /// 4. Trim to pace-determined count (gentle=4, moderate=5, ambitious=6)
    static func recommend(
        categories: [HabitCategory],
        stressSources: [StressSource],
        pace: PacePreference
    ) -> [CuratedHabit] {
        let targetCount = pace.habitCount

        // Step 1: Filter to selected categories
        let candidatesByCategory = categories.compactMap { category -> (HabitCategory, [CuratedHabit])? in
            guard let habits = CuratedHabit.libraryByCategory[category], !habits.isEmpty else { return nil }
            return (category, habits)
        }

        guard !candidatesByCategory.isEmpty else { return [] }

        // Step 2: Ensure at least 1 per category (diversity guarantee)
        var selected: [CuratedHabit] = []
        for (_, habits) in candidatesByCategory {
            if let first = habits.first {
                selected.append(first)
            }
        }

        // Step 3: Fill remaining slots with stress-relevant picks
        let remaining = targetCount - selected.count
        if remaining > 0 {
            let alreadySelectedIDs = Set(selected.map(\.id))
            let extras = candidatesByCategory
                .flatMap(\.1)
                .filter { !alreadySelectedIDs.contains($0.id) }

            let boosted = extras.sorted { a, b in
                let aRelevance = stressRelevance(category: a.category, stressSources: stressSources)
                let bRelevance = stressRelevance(category: b.category, stressSources: stressSources)
                return aRelevance > bRelevance
            }

            selected.append(contentsOf: boosted.prefix(remaining))
        }

        return Array(selected.prefix(targetCount))
    }

    /// Maps stress sources to categories for relevance boosting.
    private static func stressRelevance(category: HabitCategory, stressSources: [StressSource]) -> Int {
        var score = 0
        let sources = Set(stressSources)

        switch category {
        case .healthAndMovement:
            if sources.contains(.health) { score += 2 }
            if sources.contains(.sleep) { score += 1 }
        case .socialAndConnection:
            if sources.contains(.relationships) { score += 2 }
            if sources.contains(.purpose) { score += 1 }
        case .learningAndGrowth:
            if sources.contains(.work) { score += 1 }
            if sources.contains(.purpose) { score += 2 }
        case .lifeAdmin:
            if sources.contains(.time) { score += 2 }
            if sources.contains(.money) { score += 1 }
        case .creativeExpression:
            if sources.contains(.purpose) { score += 2 }
            if sources.contains(.work) { score += 1 }
        case .financialWellness:
            if sources.contains(.money) { score += 2 }
        case .spiritualAndReflective:
            if sources.contains(.purpose) { score += 2 }
            if sources.contains(.sleep) { score += 1 }
        }

        return score
    }

    // MARK: - Persona Signal Derivation

    struct PersonaSignal {
        let signal: String
        let confidence: Double
    }

    /// Derives optional persona signal from quiz answers.
    /// Heuristic mapping from NVA Brand Identity personas:
    /// - Anchor: purpose-driven, health-focused, gentle-moderate pace
    /// - Optimizer: work/time stressed, ambitious pace, learning-oriented
    /// - Selective: relationship/time stressed, moderate pace, values balance
    /// - Feed Native: work/sleep stressed, any pace, needs clear boundaries
    static func derivePersonaSignal(
        stressSources: [StressSource],
        pace: PacePreference
    ) -> PersonaSignal? {
        let sources = Set(stressSources)
        var scores: [String: Double] = [
            "anchor": 0, "optimizer": 0, "selective": 0, "feedNative": 0
        ]

        // Stress source signals. Default-subscript instead of force-unwrap:
        // the keys are seeded just above, but a future key rename on one side
        // without the other would trap at runtime with no compiler signal.
        if sources.contains(.purpose) { scores["anchor", default: 0] += 2.0 }
        if sources.contains(.work) { scores["optimizer", default: 0] += 1.5; scores["feedNative", default: 0] += 1.0 }
        if sources.contains(.time) { scores["optimizer", default: 0] += 1.0; scores["selective", default: 0] += 1.5 }
        if sources.contains(.relationships) { scores["selective", default: 0] += 2.0 }
        if sources.contains(.sleep) { scores["feedNative", default: 0] += 1.5 }
        if sources.contains(.health) { scores["anchor", default: 0] += 1.0 }
        if sources.contains(.money) { scores["optimizer", default: 0] += 0.5 }

        // Pace signals
        switch pace {
        case .gentle: scores["anchor", default: 0] += 1.0
        case .moderate: scores["selective", default: 0] += 1.0
        case .ambitious: scores["optimizer", default: 0] += 1.5
        }

        guard let (signal, maxScore) = scores.max(by: { $0.value < $1.value }),
              maxScore > 0 else { return nil }

        let totalScore = scores.values.reduce(0, +)
        let confidence = totalScore > 0 ? maxScore / totalScore : 0

        // Only return if confidence is meaningful
        guard confidence > 0.3 else { return nil }

        return PersonaSignal(signal: signal, confidence: min(confidence, 1.0))
    }
}
