import SwiftUI
import SwiftData

// MARK: - QuizViewModel
// Holds all quiz selections across the 4 screens.
// Isolated from OnboardingState — quiz is Settings-only.

class QuizViewModel: ObservableObject {
    // Screen 1: What matters (any nonzero selection from HabitCategory)
    @Published var selectedCategories: Set<HabitCategory> = []

    // Screen 2: Stress sources
    @Published var selectedStressSources: Set<StressSource> = []

    // Screen 3: Pace preference
    @Published var pacePreference: PacePreference = .moderate

    // Screen 4: Generated recommendations
    @Published var recommendedHabits: [CuratedHabit] = []
    @Published var deselectedHabitIDs: Set<String> = []

    // MARK: - Validation

    // Loosened 2026-08-31 (worthy-habits Task 3): the shipped 2-4 selection
    // band was a recon conflict against WORTHY_HABITS.md §5.02/§5.10, which
    // is explicit — "Choose any. Your habits are drawn from these." — and
    // gates `habQuizUnanswered` only on "at least one," no upper cap. Design
    // authority wins over the shipped cap. Pinned by
    // `HabitsQuizCopyTests.test_canProceedFromWhatMattersRequiresOnlyOne`;
    // the retired band's coverage lives on, retargeted, in
    // `QuizViewModelTests.testCanProceedFromWhatMatters_requiresAtLeast1`/
    // `_noUpperCap`.
    var canProceedFromWhatMatters: Bool {
        !selectedCategories.isEmpty
    }

    var canProceedFromStressSources: Bool {
        !selectedStressSources.isEmpty
    }

    var confirmedHabits: [CuratedHabit] {
        recommendedHabits.filter { !deselectedHabitIDs.contains($0.id) }
    }

    // MARK: - Recommendation

    func generateRecommendations() {
        recommendedHabits = HabitRecommendationEngine.recommend(
            categories: Array(selectedCategories),
            stressSources: Array(selectedStressSources),
            pace: pacePreference
        )
        deselectedHabitIDs = []
    }

    // MARK: - Persistence

    func saveResults(context: ModelContext) {
        // 1. Fetch existing habits to handle retake
        let existingDescriptor = FetchDescriptor<SchemaV3.WorthyHabit>()
        let existingHabits = (try? context.fetch(existingDescriptor)) ?? []
        let existingCuratedIDs = Set(existingHabits.compactMap(\.curatedID))

        let newCuratedIDs = Set(confirmedHabits.map(\.id))

        // 2. Deactivate curated habits not in new recommendations (preserve history)
        for habit in existingHabits where habit.curatedID != nil {
            habit.isActive = newCuratedIDs.contains(habit.curatedID!)
        }

        // 3. Reactivate previously deactivated habits that are now recommended again
        for habit in existingHabits {
            if let cid = habit.curatedID, newCuratedIDs.contains(cid) {
                habit.isActive = true
            }
        }

        // 4. Insert only genuinely new habits (no existing curatedID match)
        for curated in confirmedHabits where !existingCuratedIDs.contains(curated.id) {
            let habit = SchemaV3.WorthyHabit(from: curated)
            context.insert(habit)
        }

        // 5. Save HabitQuizResponse (append-only — keep history)
        let response = SchemaV3.HabitQuizResponse(
            whatMattersValues: selectedCategories.map(\.rawValue),
            stressSources: selectedStressSources.map(\.rawValue),
            pacePreference: pacePreference.rawValue
        )

        // 6. Derive persona signal
        let persona = HabitRecommendationEngine.derivePersonaSignal(
            stressSources: Array(selectedStressSources),
            pace: pacePreference
        )
        response.personaSignal = persona?.signal
        response.personaConfidence = persona?.confidence

        context.insert(response)

        try? context.save()
    }
}
