import Foundation

/// Part 2 plan 1, Task 2. The shipped onboarding stores `TitheMethod` (`OnboardingState.swift:52`);
/// the redesign screens speak `RedesignOnboardingPath` (`OnboardingContentBlocks.swift:25`).
/// Order is load-bearing on both sides (Future → Fitness → Philanthropy); this is the only bridge.
enum RedesignPathMapping {
    static func path(for method: TitheMethod) -> RedesignOnboardingPath {
        switch method {
        case .future: return .future
        case .wellbeing: return .fitness
        case .cause: return .philanthropy
        }
    }
    static func method(for path: RedesignOnboardingPath) -> TitheMethod {
        switch path {
        case .future: return .future
        case .fitness: return .wellbeing
        case .philanthropy: return .cause
        }
    }
}
