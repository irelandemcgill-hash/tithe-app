#if DEBUG
import Foundation

/// Part 2 plan 1. `-titheSeedOnboarding <OnboardingScreen case name>` puts the shipped state
/// machine on that screen (and `-titheSeedMethod future|wellbeing|cause` sets the path) so the
/// diff loop can capture a node THROUGH THE REAL ROUTE instead of the fixture router. This is a
/// second DEBUG seed seam alongside the existing `TITHE_START_SCREEN`/`TITHE_START_METHOD`
/// environment-variable override in `OnboardingState.applyDebugStartOverridesIfNeeded()`
/// (`OnboardingState.swift`); this one runs after it, so a launch that sets both wins with this
/// seed's value.
enum OnboardingSeed {
    static func screen(named name: String) -> OnboardingScreen? {
        OnboardingScreen.allCases.first { "\($0)" == name }
    }
    static func method(named name: String) -> TitheMethod? {
        switch name { case "future": return .future; case "wellbeing": return .wellbeing; case "cause": return .cause; default: return nil }
    }
    /// Returns true when a seed was applied.
    @discardableResult
    static func apply(to state: OnboardingState, arguments: [String]) -> Bool {
        guard let name = arguments.value(after: "-titheSeedOnboarding"), let screen = screen(named: name) else { return false }
        state.isOnboardingComplete = false
        if let m = arguments.value(after: "-titheSeedMethod").flatMap(method(named:)) { state.selectedMethod = m }
        state.currentScreen = screen
        return true
    }
}
#endif
