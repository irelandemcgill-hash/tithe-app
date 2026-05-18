# Phase 15, Plan 02: Values Quiz + HabitRecommendationEngine - Research

**Researched:** 2026-05-18
**Domain:** SwiftUI multi-screen quiz flow, recommendation engine, Settings integration
**Confidence:** HIGH

## Summary

Plan 15-02 builds a 4-screen values quiz (What Matters, Stress Sources, Pace/Capacity, Results) plus a HabitRecommendationEngine that takes quiz answers and returns 4-6 personalized habits from CuratedHabit.library. The quiz is accessed exclusively from Settings (not embedded in onboarding) with an entry point as a NavigationLink row in SettingsView.

The codebase already has two directly reusable interaction patterns for quiz screens: Screen5_Intent's multi-select pill pattern (for What Matters and Stress Sources screens) and Screen11_FitnessConfig's single-select pill pattern (for Pace/Capacity). The quiz flow should use a NavigationStack with a local path array -- not the OnboardingContainerView's flat switch/enum approach, which would require modifying global onboarding state. The quiz screens should be self-contained: their own NavigationStack presented as a `.sheet` or `.fullScreenCover` from Settings, with a local `@StateObject` ViewModel holding quiz state across screens.

The HabitRecommendationEngine is a pure function (no side effects, no persistence): it takes a HabitQuizResponse and returns a filtered, ranked array of CuratedHabit entries. The engine filters CuratedHabit.library by selected categories (whatMattersValues), adjusts quantity by pace preference (gentle=4, moderate=5, ambitious=6), and optionally derives a persona signal from the combination of stress sources + pace. Results are persisted as WorthyHabit @Model instances in SwiftData, and the HabitQuizResponse is stored as an append-only record.

**Primary recommendation:** Build the quiz as a standalone NavigationStack presented via `.fullScreenCover` from Settings. Use a QuizViewModel `@StateObject` to hold selections across screens. Reuse Screen5_Intent's pill pattern for multi-select screens and Screen11_FitnessConfig's pill pattern for single-select. Keep HabitRecommendationEngine as a pure struct with a single `recommend(from:)` method. Do NOT modify OnboardingState or OnboardingContainerView.

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| HABIT-01 | Personalized values quiz (what matters, stress sources, pace) that generates a tailored habit set. Introspective tone, not feature configuration. | Core deliverable. Research covers screen architecture, interaction patterns, copy tone, and recommendation algorithm. All 4 screens specified with exact UI patterns from existing codebase. |
| HABIT-02 | HabitQuizResponse persistence | Already implemented in SchemaV3 (Plan 15-01 COMPLETE). Quiz flow creates and saves HabitQuizResponse to SwiftData. |
| HABIT-07 | Add/remove habits from curated library | Results screen displays recommended habits from CuratedHabit.library and converts selected ones to WorthyHabit @Model instances. |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| SwiftUI | iOS 17+ | All quiz screens, navigation, animations | Already used for every screen in the app. |
| SwiftData | iOS 17+ | Persist HabitQuizResponse and WorthyHabit | SchemaV3 already defines these models (Plan 15-01 complete). |
| Foundation | iOS 17+ | UUID, Date, Calendar, Set operations | Standard library. |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| UIKit (UIImpactFeedbackGenerator) | iOS 17+ | Haptic feedback on pill selection | Every interactive pill tap, matching existing Screen5 and Screen11 patterns. |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| NavigationStack with path | TabView-based quiz | TabView would need gesture disabling and doesn't match the app's linear flow pattern. NavigationStack is simpler and matches how Settings already pushes views. |
| .fullScreenCover from Settings | .sheet presentation | fullScreenCover provides the immersive, dark-background feel matching onboarding screens. sheet would look like a settings form, not a values exercise. |
| Local QuizViewModel | Extending OnboardingState | OnboardingState is already large (330+ lines) and tightly coupled to the onboarding flow. Quiz state is independent and should be isolated. |
| Pure struct engine | Protocol-based engine | No polymorphism needed. A simple struct with a static or instance method is sufficient for V1. |

## Architecture Patterns

### Recommended Project Structure
```
Tithe/Screens/Quiz/
  ValuesQuizContainerView.swift   # NavigationStack + QuizViewModel
  QuizScreen1_WhatMatters.swift   # Multi-select categories (2-4)
  QuizScreen2_StressSources.swift # Multi-select stress points
  QuizScreen3_Pace.swift          # Single-select: gentle/moderate/ambitious
  QuizScreen4_Results.swift       # Shows recommended habits, confirm to save
Tithe/Services/
  HabitRecommendationEngine.swift # Pure function: quiz answers -> habits
```

### Pattern 1: NavigationStack with Enum Path (Quiz Flow)
**What:** A NavigationStack with a local `@State` path array driven by a QuizStep enum. Each quiz screen is a `.navigationDestination` case. The container view owns the path and the QuizViewModel.
**When to use:** Multi-step flows that are self-contained and don't need to integrate with the global OnboardingState navigation.
**Example:**
```swift
// Source: SwiftUI NavigationStack pattern, adapted for quiz flow
enum QuizStep: Hashable {
    case whatMatters
    case stressSources
    case pace
    case results
}

struct ValuesQuizContainerView: View {
    @StateObject private var viewModel = QuizViewModel()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var path: [QuizStep] = []

    var body: some View {
        NavigationStack(path: $path) {
            QuizScreen1_WhatMatters(viewModel: viewModel) {
                path.append(.stressSources)
            }
            .navigationDestination(for: QuizStep.self) { step in
                switch step {
                case .whatMatters:
                    QuizScreen1_WhatMatters(viewModel: viewModel) {
                        path.append(.stressSources)
                    }
                case .stressSources:
                    QuizScreen2_StressSources(viewModel: viewModel) {
                        path.append(.pace)
                    }
                case .pace:
                    QuizScreen3_Pace(viewModel: viewModel) {
                        path.append(.results)
                    }
                case .results:
                    QuizScreen4_Results(viewModel: viewModel) {
                        // Save to SwiftData and dismiss
                        viewModel.saveResults(context: modelContext)
                        dismiss()
                    }
                }
            }
        }
    }
}
```

### Pattern 2: QuizViewModel (Local State Object)
**What:** An ObservableObject that holds all quiz selections across screens. Separate from OnboardingState. Contains the save logic that creates HabitQuizResponse and WorthyHabit records.
**When to use:** For the quiz flow specifically. Never extend OnboardingState.
**Example:**
```swift
// Source: project pattern (OnboardingState is the precedent for @Published state objects)
class QuizViewModel: ObservableObject {
    // Screen 1: What matters (2-4 selections from HabitCategory)
    @Published var selectedCategories: Set<HabitCategory> = []

    // Screen 2: Stress sources
    @Published var selectedStressSources: Set<StressSource> = []

    // Screen 3: Pace preference
    @Published var pacePreference: PacePreference = .moderate

    // Screen 4: Generated recommendations (computed, not user-selected)
    @Published var recommendedHabits: [CuratedHabit] = []

    // Validation
    var canProceedFromWhatMatters: Bool {
        selectedCategories.count >= 2 && selectedCategories.count <= 4
    }

    var canProceedFromStressSources: Bool {
        !selectedStressSources.isEmpty
    }

    func generateRecommendations() {
        recommendedHabits = HabitRecommendationEngine.recommend(
            categories: Array(selectedCategories),
            stressSources: Array(selectedStressSources),
            pace: pacePreference
        )
    }

    func saveResults(context: ModelContext) {
        // 1. Create and save HabitQuizResponse
        let response = SchemaV3.HabitQuizResponse(
            whatMattersValues: selectedCategories.map(\.rawValue),
            stressSources: selectedStressSources.map(\.rawValue),
            pacePreference: pacePreference.rawValue
        )

        // 2. Optionally derive persona signal
        let persona = HabitRecommendationEngine.derivePersonaSignal(
            stressSources: Array(selectedStressSources),
            pace: pacePreference
        )
        response.personaSignal = persona?.signal
        response.personaConfidence = persona?.confidence

        context.insert(response)

        // 3. Convert recommended habits to WorthyHabit @Model instances
        for curated in recommendedHabits {
            let habit = SchemaV3.WorthyHabit(from: curated)
            context.insert(habit)
        }

        try? context.save()
    }
}
```

### Pattern 3: Multi-Select Pill (Reuse Screen5_Intent Pattern)
**What:** Vertical stack of tappable pills with Set-based selection tracking. Selected state uses chartreuse/skye fill; unselected uses border-only. Haptic on tap.
**When to use:** Quiz screens 1 (What Matters) and 2 (Stress Sources).
**Example:**
```swift
// Source: Screen5_Intent.swift (existing codebase) -- adapted for categories
private func categoryPill(_ category: HabitCategory) -> some View {
    let isSelected = viewModel.selectedCategories.contains(category)

    return Button {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        if isSelected {
            viewModel.selectedCategories.remove(category)
        } else if viewModel.selectedCategories.count < 4 {
            viewModel.selectedCategories.insert(category)
        }
    } label: {
        Text(category.displayName)
            .font(TitheTypography.bodySmall)
            .foregroundColor(isSelected ? TitheColors.onboardingDark : TitheColors.cream.opacity(0.7))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(isSelected ? TitheColors.chartreuse : .clear)
            .overlay(
                RoundedRectangle(cornerRadius: 0)
                    .strokeBorder(
                        isSelected ? TitheColors.chartreuse : TitheColors.cream.opacity(0.25),
                        lineWidth: 1
                    )
            )
    }
    .animation(.easeInOut(duration: 0.15), value: isSelected)
}
```

### Pattern 4: Single-Select Pill (Reuse Screen11_FitnessConfig Pattern)
**What:** Horizontal row of 3 tappable pills, single-selection. Used for Pace/Capacity screen.
**When to use:** Quiz screen 3 (Pace selection: gentle / moderate / ambitious).
**Example:**
```swift
// Source: Screen11_FitnessConfig.swift threshold pills -- adapted for pace
HStack(spacing: 12) {
    ForEach(PacePreference.allCases, id: \.self) { pace in
        pacePill(pace)
    }
}
.padding(.horizontal, 32)
```

### Pattern 5: Settings Entry Point (NavigationLink Row)
**What:** A NavigationLink or Button row in SettingsView that presents the quiz. Follows existing `settingsNavRow` pattern.
**When to use:** Adding the "Retake Values Quiz" row in SettingsView.
**Example:**
```swift
// In SettingsView -- new section between titheSection and sessionSection
private var habitsSection: some View {
    settingsGroup(title: "WORTHY HABITS") {
        VStack(spacing: 0) {
            Button {
                showValuesQuiz = true
            } label: {
                settingsNavRow(label: hasCompletedQuiz ? "Retake Values Quiz" : "Take Values Quiz")
            }
        }
    }
}
// Present as fullScreenCover:
.fullScreenCover(isPresented: $showValuesQuiz) {
    ValuesQuizContainerView()
}
```

### Anti-Patterns to Avoid
- **Modifying OnboardingState or OnboardingScreen enum:** The quiz is not part of onboarding. Adding quiz cases to OnboardingScreen would require touching 14+ existing screens' navigation logic. Keep quiz state isolated.
- **Using .sheet for quiz presentation:** A .sheet from Settings produces a card-style modal that looks like a form. The quiz should feel immersive (full dark background, same aesthetic as onboarding). Use .fullScreenCover.
- **Storing quiz state in UserDefaults or @AppStorage:** Quiz responses persist in SwiftData (SchemaV3.HabitQuizResponse). Don't duplicate state.
- **Auto-advancing on selection:** The existing onboarding screens require explicit "Continue" tap. The quiz should follow this pattern -- intentional friction matches brand voice ("We do not convince... we let people decide").
- **Using motivational copy:** Per brand guidelines, the quiz should use direct, reflective copy. "What matters to you?" not "Let's discover your passions!" No exclamation marks. No cheerleading.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Multi-select toggle UI | Custom toggle component | Screen5_Intent pill pattern (copy-paste, adapt) | Proven pattern, matches brand aesthetic, includes haptics |
| Single-select UI | Custom radio button | Screen11_FitnessConfig pill pattern (copy-paste, adapt) | Same reasons |
| Category-to-habit mapping | Complex filtering logic | `CuratedHabit.libraryByCategory[category]` | Already exists. Simple dictionary lookup. |
| Quiz navigation | Custom page controller | NavigationStack with enum path | Native SwiftUI, handles back navigation automatically |
| Haptic feedback | Custom haptic manager | UIImpactFeedbackGenerator(style: .light) | Already used identically in 5+ screens |
| Progress bar for quiz | Custom progress view | Adapt OnboardingProgressBar from OnboardingContainerView | Already built, 15 lines of code |
| Settings section styling | Custom section container | `settingsGroup(title:content:)` from SettingsView | Already built, defines the exact card style |

**Key insight:** Nearly every UI component needed for the quiz already exists in the codebase. The quiz screens are compositionally identical to Screen5_Intent (multi-select) and Screen11_FitnessConfig (single-select) -- same dark background, same pill pattern, same button style, same animation timing.

## Common Pitfalls

### Pitfall 1: Exceeding the 2-4 Category Selection Limit
**What goes wrong:** User selects 5+ categories, quiz generates too many habits (dilutes personalization), or user selects 0-1 categories, quiz generates too few.
**Why it happens:** No enforcement on Set<HabitCategory> size.
**How to avoid:** Disable pill taps when selectedCategories.count >= 4 (stop adding). Disable Continue button when count < 2. Show subtle counter: "Select 2-4" with live count.
**Warning signs:** Results screen showing 10+ habits or only 1-2.

### Pitfall 2: Duplicate WorthyHabits on Quiz Retake
**What goes wrong:** User retakes quiz, engine recommends some of the same habits, duplicate WorthyHabit records appear.
**Why it happens:** Each quiz run creates new WorthyHabit instances without checking for existing curatedID matches.
**How to avoid:** Before inserting, fetch existing WorthyHabits by curatedID. If a match exists, reactivate it (isActive = true) instead of inserting a duplicate. Deactivate habits from categories no longer selected (isActive = false, don't delete -- preserve completion history).
**Warning signs:** Duplicate habits in the Habits View, completion history lost on retake.

### Pitfall 3: Quiz Dismissal Without Saving (Data Loss)
**What goes wrong:** User completes all 4 screens but swipes down or hits back without explicitly confirming, losing all selections.
**Why it happens:** .fullScreenCover can be dismissed by system gesture unless `interactiveDismissDisabled()` is set.
**How to avoid:** Add `.interactiveDismissDisabled()` to the fullScreenCover. Provide an explicit "Close" / "X" button on screen 1 with confirmation if selections exist. Only dismiss after explicit save on Results screen or explicit cancel.
**Warning signs:** Users reporting quiz progress vanishing.

### Pitfall 4: Not Persisting Quiz Results Before Dismiss
**What goes wrong:** viewModel.saveResults() is called but dismiss() fires before SwiftData save completes, resulting in no persisted data.
**Why it happens:** SwiftData context.save() is synchronous but the dismiss() animation might race.
**How to avoid:** Call `try? context.save()` explicitly before calling `dismiss()`. Use a small completion delay if needed, though in practice SwiftData's synchronous save should be fine.
**Warning signs:** Quiz shows as completed in UI but no habits appear on Dashboard.

### Pitfall 5: Forgetting to Handle "No Previous Quiz" State in Settings
**What goes wrong:** Settings shows "Retake Values Quiz" even for users who have never taken it. Or worse, crashes when trying to load non-existent quiz data.
**Why it happens:** Label logic doesn't check for existing HabitQuizResponse records.
**How to avoid:** Query for HabitQuizResponse count. If 0, show "Take Values Quiz". If >= 1, show "Retake Values Quiz". Both should lead to the same flow.
**Warning signs:** Confusing Settings label for first-time users.

### Pitfall 6: Inconsistent Quiz Copy Tone
**What goes wrong:** Quiz screens use motivational, app-setup, or gamified language that contradicts the brand identity.
**Why it happens:** Default developer instinct is to write setup-wizard copy ("Select your categories!", "Great choice!").
**How to avoid:** Follow CopyBank voice patterns. Study existing copy: "What are you reclaiming?" (Screen5), "Your attention redirects." (Screen6). Quiz copy should be: "What matters to you?" not "Select your categories." See Code Examples section for full copy recommendations.
**Warning signs:** Any exclamation marks, "Great!", "Awesome!", "Let's go!", or instructional tone.

## Code Examples

### StressSource Enum (New)
```swift
// File: Tithe/Models/HabitCategory.swift (or a new QuizTypes.swift)
enum StressSource: String, CaseIterable, Identifiable {
    case work = "work"
    case relationships = "relationships"
    case health = "health"
    case money = "money"
    case time = "time"
    case sleep = "sleep"
    case purpose = "purpose"

    var id: String { rawValue }

    var displayLabel: String {
        switch self {
        case .work: return "Work."
        case .relationships: return "Relationships."
        case .health: return "Health."
        case .money: return "Money."
        case .time: return "Time."
        case .sleep: return "Sleep."
        case .purpose: return "Purpose."
        }
    }
}
```

### PacePreference Enum (New)
```swift
enum PacePreference: String, CaseIterable, Identifiable {
    case gentle = "gentle"
    case moderate = "moderate"
    case ambitious = "ambitious"

    var id: String { rawValue }

    var displayLabel: String {
        switch self {
        case .gentle: return "Gentle"
        case .moderate: return "Moderate"
        case .ambitious: return "Ambitious"
        }
    }

    var subtitle: String {
        switch self {
        case .gentle: return "A few small things."
        case .moderate: return "A steady rhythm."
        case .ambitious: return "A full practice."
        }
    }

    var habitCount: Int {
        switch self {
        case .gentle: return 4
        case .moderate: return 5
        case .ambitious: return 6
        }
    }
}
```

### HabitRecommendationEngine (New)
```swift
// File: Tithe/Services/HabitRecommendationEngine.swift
import Foundation

struct HabitRecommendationEngine {

    /// Pure function: quiz answers -> recommended habits from CuratedHabit.library
    ///
    /// Algorithm:
    /// 1. Filter library to only selected categories
    /// 2. Rank habits by stress-source relevance (optional boosting)
    /// 3. Trim to pace-determined count (gentle=4, moderate=5, ambitious=6)
    /// 4. Ensure category diversity (at least 1 per selected category)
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

        // Step 3: Fill remaining slots with stress-relevant or round-robin picks
        let remaining = targetCount - selected.count
        if remaining > 0 {
            let alreadySelectedIDs = Set(selected.map(\.id))
            let extras = candidatesByCategory
                .flatMap(\.1)
                .filter { !alreadySelectedIDs.contains($0.id) }

            // Take up to `remaining` more, preferring stress-relevant categories
            let boosted = extras.sorted { a, b in
                let aRelevance = stressRelevance(category: a.category, stressSources: stressSources)
                let bRelevance = stressRelevance(category: b.category, stressSources: stressSources)
                return aRelevance > bRelevance
            }

            selected.append(contentsOf: boosted.prefix(remaining))
        }

        return Array(selected.prefix(targetCount))
    }

    /// Maps stress sources to categories for relevance boosting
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

    // MARK: - Persona Signal Derivation (Optional)

    struct PersonaSignal {
        let signal: String    // "anchor", "optimizer", "selective", "feedNative"
        let confidence: Double // 0.0-1.0
    }

    /// Derives optional persona signal from quiz answers.
    /// This is a heuristic, not a classification algorithm. Confidence reflects certainty.
    ///
    /// Mapping logic (from NVA Brand Identity):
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

        // Stress source signals
        if sources.contains(.purpose) { scores["anchor"]! += 2.0 }
        if sources.contains(.work) { scores["optimizer"]! += 1.5; scores["feedNative"]! += 1.0 }
        if sources.contains(.time) { scores["optimizer"]! += 1.0; scores["selective"]! += 1.5 }
        if sources.contains(.relationships) { scores["selective"]! += 2.0 }
        if sources.contains(.sleep) { scores["feedNative"]! += 1.5 }
        if sources.contains(.health) { scores["anchor"]! += 1.0 }
        if sources.contains(.money) { scores["optimizer"]! += 0.5 }

        // Pace signals
        switch pace {
        case .gentle: scores["anchor"]! += 1.0
        case .moderate: scores["selective"]! += 1.0
        case .ambitious: scores["optimizer"]! += 1.5
        }

        // Find highest score
        guard let (signal, maxScore) = scores.max(by: { $0.value < $1.value }),
              maxScore > 0 else { return nil }

        // Confidence = how much the top score dominates
        let totalScore = scores.values.reduce(0, +)
        let confidence = totalScore > 0 ? maxScore / totalScore : 0

        // Only return if confidence is meaningful (>0.3)
        guard confidence > 0.3 else { return nil }

        return PersonaSignal(signal: signal, confidence: min(confidence, 1.0))
    }
}
```

### Quiz Screen Copy (Brand Voice Aligned)
```swift
// Quiz copy following CopyBank voice: Higher Self -- composed, unhurried, direct.
// Pattern references: Screen5_Intent ("What are you reclaiming?"),
//                     Screen6_Redirect ("Your attention redirects.")

// Screen 1: What Matters
// Headline: "What matters to you?"
// Subtitle: "Choose 2 to 4."
// (No instruction text like "Select your categories" -- let the options speak)

// Screen 2: Stress Sources
// Headline: "Where does the weight land?"
// Subtitle: "Select all that apply."

// Screen 3: Pace
// Headline: "What pace feels right?"
// Subtitle: "You can always change this."

// Screen 4: Results
// Headline: "Your habits."
// Subtitle: "Based on what you told us. Add more anytime from the library."
// CTA: "Start" (not "Let's go!" or "Begin your journey!")
// Secondary: "Retake quiz" (subtle, bottom)
```

### Settings Entry Point
```swift
// In SettingsView.swift -- add between titheSection and sessionSection
@State private var showValuesQuiz = false

// Add to body VStack (between titheSection and sessionSection):
habitsSection

private var habitsSection: some View {
    settingsGroup(title: "WORTHY HABITS") {
        VStack(spacing: 0) {
            Button {
                showValuesQuiz = true
            } label: {
                HStack {
                    Text(hasCompletedQuiz ? "Retake Values Quiz" : "Take Values Quiz")
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.primaryText)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(TitheColors.secondaryText)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
        }
    }
}
// Note: hasCompletedQuiz requires a @Query or fetch for HabitQuizResponse count.
// Since SettingsView uses @EnvironmentObject (not @Query), pass this as a binding
// or compute in .onAppear from modelContext.

// Present quiz:
.fullScreenCover(isPresented: $showValuesQuiz) {
    ValuesQuizContainerView()
        .interactiveDismissDisabled()
}
```

### Quiz Retake: Deactivate Old Habits, Avoid Duplicates
```swift
// When saving retake results, handle existing habits:
func saveResults(context: ModelContext) {
    // 1. Fetch all existing WorthyHabits
    let existingDescriptor = FetchDescriptor<SchemaV3.WorthyHabit>()
    let existingHabits = (try? context.fetch(existingDescriptor)) ?? []
    let existingCuratedIDs = Set(existingHabits.compactMap(\.curatedID))

    // 2. Deactivate habits NOT in new recommendations (preserve history)
    let newCuratedIDs = Set(recommendedHabits.map(\.id))
    for habit in existingHabits where habit.curatedID != nil {
        habit.isActive = newCuratedIDs.contains(habit.curatedID!)
    }

    // 3. Insert only genuinely new habits (no curatedID match)
    for curated in recommendedHabits where !existingCuratedIDs.contains(curated.id) {
        let habit = SchemaV3.WorthyHabit(from: curated)
        context.insert(habit)
    }

    // 4. Reactivate previously deactivated habits that are now recommended again
    for habit in existingHabits {
        if let cid = habit.curatedID, newCuratedIDs.contains(cid) {
            habit.isActive = true
        }
    }

    // 5. Save HabitQuizResponse (append-only)
    let response = SchemaV3.HabitQuizResponse(
        whatMattersValues: selectedCategories.map(\.rawValue),
        stressSources: selectedStressSources.map(\.rawValue),
        pacePreference: pacePreference.rawValue
    )
    context.insert(response)

    try? context.save()
}
```

## Quiz Placement Decision

**Recommendation: Settings-only initially. Do NOT embed in onboarding.**

Evidence:
1. **Onboarding is already 14 screens** (15 with celebration). Adding 4 quiz screens = 18-19 screens. Discovery explicitly flagged this risk: "The onboarding flow is already 15 screens. Adding 4 more could cause drop-off."
2. **The quiz requires SchemaV3 models** but onboarding runs before the user has fully configured their tithe method, linked accounts, etc. Quiz completion creates WorthyHabit records -- this should happen after the user has committed to the app.
3. **OnboardingContainerView uses a flat switch/enum** with conditional routing (OnboardingState.nextScreen). Inserting quiz screens would require modifying the OnboardingScreen enum, adding conditional routing for quiz screens, and touching navigation logic that affects all 14 other screens. High risk, low reward.
4. **Settings already has the exact UI pattern needed** -- NavigationLink rows with chevrons (settingsNavRow), sectioned groups (settingsGroup), and sheet/cover presentation.
5. **The quiz can be surfaced later in onboarding** (Phase 15-05 or a future phase) once the Settings-only flow is validated and quiz completion rate is measured.

The Discovery document also recommends this: "Consider Settings-only entry initially" (Open Question #1).

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| NavigationView with NavigationLink(isActive:) | NavigationStack with path array | iOS 16+ (WWDC 2022) | Project already uses NavigationStack in TitheApp.swift TabView. Quiz should use same pattern. |
| Sheet for overlays | fullScreenCover for immersive flows | iOS 14+ | Project uses fullScreenCover for session screens, exit decisions, consequence screens. Quiz should match. |
| @ObservedObject for view models | @StateObject for owned VMs | iOS 14+ | QuizViewModel is owned by the container -- must be @StateObject, not @ObservedObject. |

**Deprecated/outdated:**
- NavigationView: Deprecated since iOS 16. Do not use.
- NavigationLink(destination:isActive:): Deprecated. Use NavigationStack with path.

## Open Questions

1. **Quiz progress bar style**
   - What we know: OnboardingContainerView has an OnboardingProgressBar (thin chartreuse line). The quiz could reuse this.
   - What's unclear: Should the quiz show a 4-step progress indicator (dots or bar)?
   - Recommendation: Reuse OnboardingProgressBar with progress = currentStep / 4. Simple, proven, matches brand.

2. **Results screen interaction model**
   - What we know: Engine recommends 4-6 habits. User sees them on Results screen.
   - What's unclear: Should the user be able to deselect individual recommended habits before confirming? Or just see the list and tap "Start"?
   - Recommendation: Show all recommendations as a list. All are selected by default. User can toggle individual habits off before confirming. This respects "we let people decide" -- the user sees the recommendation but has final say. Keep it simple: a checkmark toggle per habit row.

3. **Animation/transition style between quiz screens**
   - What we know: Onboarding uses .opacity transition with 0.4s easeInOut. NavigationStack default is .slide.
   - What's unclear: Should quiz screens match onboarding's fade or use NavigationStack's native slide?
   - Recommendation: Use NavigationStack's native slide push animation. It's the iOS standard for forward/back navigation and provides the built-in back button/swipe-back gesture. The onboarding uses fade because it has custom navigation (no NavigationStack). The quiz uses NavigationStack, so its native animations are correct.

4. **Where to put new enums (StressSource, PacePreference)**
   - What we know: HabitCategory already lives in HabitCategory.swift.
   - What's unclear: Should StressSource and PacePreference go in the same file or a new file?
   - Recommendation: Add them to HabitCategory.swift (rename file to HabitTypes.swift or keep as-is). They're all quiz-related enums and keeping them together reduces file count. Alternatively, create a QuizTypes.swift in the Models folder.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | XCTest (Xcode built-in) |
| Config file | Tithe.xcodeproj (test target: TitheTests) |
| Quick run command | `xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:TitheTests/HabitRecommendationEngineTests` |
| Full suite command | `xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16'` |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| HABIT-01 | Engine returns 4 habits for gentle pace | unit | `xcodebuild test ... -only-testing:TitheTests/HabitRecommendationEngineTests/test_gentlePaceReturns4Habits` | No -- Wave 0 |
| HABIT-01 | Engine returns 5 habits for moderate pace | unit | `xcodebuild test ... -only-testing:TitheTests/HabitRecommendationEngineTests/test_moderatePaceReturns5Habits` | No -- Wave 0 |
| HABIT-01 | Engine returns 6 habits for ambitious pace | unit | `xcodebuild test ... -only-testing:TitheTests/HabitRecommendationEngineTests/test_ambitiousPaceReturns6Habits` | No -- Wave 0 |
| HABIT-01 | Engine ensures at least 1 habit per selected category | unit | `xcodebuild test ... -only-testing:TitheTests/HabitRecommendationEngineTests/test_categoryDiversityGuarantee` | No -- Wave 0 |
| HABIT-01 | Engine returns empty for no categories | unit | `xcodebuild test ... -only-testing:TitheTests/HabitRecommendationEngineTests/test_noCategoriesReturnsEmpty` | No -- Wave 0 |
| HABIT-01 | Engine boosts stress-relevant categories | unit | `xcodebuild test ... -only-testing:TitheTests/HabitRecommendationEngineTests/test_stressRelevanceBoosting` | No -- Wave 0 |
| HABIT-01 | Persona derivation returns nil for low confidence | unit | `xcodebuild test ... -only-testing:TitheTests/HabitRecommendationEngineTests/test_personaLowConfidenceReturnsNil` | No -- Wave 0 |
| HABIT-01 | QuizViewModel validates 2-4 category selection | unit | `xcodebuild test ... -only-testing:TitheTests/QuizViewModelTests/test_canProceedRequires2to4Categories` | No -- Wave 0 |
| HABIT-01 | QuizViewModel.saveResults persists HabitQuizResponse | unit (SwiftData) | `xcodebuild test ... -only-testing:TitheTests/QuizViewModelTests/test_saveResultsPersistsQuizResponse` | No -- Wave 0 |
| HABIT-01 | Quiz retake deactivates old habits, avoids duplicates | unit (SwiftData) | `xcodebuild test ... -only-testing:TitheTests/QuizViewModelTests/test_retakeDeactivatesOldHabitsNoDuplicates` | No -- Wave 0 |
| HABIT-01 | Quiz screens render without crash | smoke | Manual -- run preview in Xcode Canvas | No -- manual |

### Sampling Rate
- **Per task commit:** `xcodebuild test ... -only-testing:TitheTests/HabitRecommendationEngineTests`
- **Per wave merge:** Full test suite
- **Phase gate:** Full suite green before /gsd:verify-work

### Wave 0 Gaps
- [ ] `TitheTests/HabitRecommendationEngineTests.swift` -- covers HABIT-01 engine logic (6 tests)
- [ ] `TitheTests/QuizViewModelTests.swift` -- covers HABIT-01 view model + persistence (3 tests)
- [ ] In-memory ModelContainer setup for QuizViewModelTests (reuse pattern from SchemaV3Tests.swift)

## Sources

### Primary (HIGH confidence)
- Project source code: OnboardingContainerView.swift, OnboardingState.swift -- onboarding architecture, navigation pattern, screen enum
- Project source code: Screen5_Intent.swift -- multi-select pill pattern, haptic feedback, CTA disabling
- Project source code: Screen6_Redirect.swift -- single-select card pattern, indicator dot, animation timing
- Project source code: Screen11_FitnessConfig.swift -- single-select pill row, threshold pattern
- Project source code: SettingsView.swift -- settingsGroup/settingsNavRow patterns, section structure, fullScreenCover usage
- Project source code: TitheDesignSystem.swift -- TitheColors (skye, cream, onboardingDark, chartreuse), TitheTypography (all tokens), TitheSpacing
- Project source code: CopyBank.swift -- voice patterns ("Higher Self -- composed, unhurried, direct")
- Project source code: Theme.swift -- TitheContinueButton component, Color hex init
- Project source code: SchemaV3.swift -- HabitQuizResponse model, WorthyHabit model, HabitCompletion model
- Project source code: HabitCategory.swift -- HabitCategory enum, CuratedHabit struct, CuratedHabit.library (22 habits, 7 categories)
- Project source code: TitheApp.swift -- ModelContainer setup (SchemaV3), environment object injection, gate architecture

### Secondary (MEDIUM confidence)
- Phase 15 GOAL.md -- HABIT-01 requirements, design principles, brand voice constraints
- Phase 15 DISCOVERY.md -- quiz placement recommendation, persona derivation concept, competitive landscape
- Phase 15 RESEARCH-15-01.md -- SchemaV3 architecture, model patterns, enum storage strategy

### Tertiary (LOW confidence)
- None. All findings derived from project source code or phase documentation.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all libraries are already in use in the project
- Architecture: HIGH -- quiz screens are compositionally identical to existing onboarding screens; all patterns copy-paste from project source
- Pitfalls: HIGH -- pitfalls derived from studying the existing data layer (SchemaV3 retake logic) and UI patterns (dismiss behavior, copy tone)
- Recommendation engine: HIGH -- algorithm is straightforward filtering + sorting against a fixed 22-item library; no ML, no external API
- Quiz placement: HIGH -- strong evidence from codebase (14 screens, flat enum routing) and Discovery doc recommendation

**Research date:** 2026-05-18
**Valid until:** 2026-06-18 (stable -- SwiftUI NavigationStack API is mature, project patterns are established)
