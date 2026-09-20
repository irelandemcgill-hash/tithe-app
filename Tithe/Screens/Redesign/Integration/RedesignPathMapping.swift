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

    /// The kill-switch filter (founder ruling 2026-09-19, register §T addendum 11), in the
    /// redesign's vocabulary. This is the SHIPPED expression of `Screen6_Redirect.swift:35`
    /// — `$0 != .future || savingsEnabled` — over `RedesignOnboardingPath` instead of over
    /// that screen's `[PathCard]`. The two lists are different types, so this is a mirror
    /// rather than a shared helper; the shipped line is untouched and pinned by
    /// `KillSwitchPathFilterTests`.
    ///
    /// It lives HERE, not in either chooser, because both choosers need it and this enum is
    /// already "the only bridge" between the two path vocabularies. Charity and fitness are
    /// never gated. Order survives the filter: Future → Fitness → Philanthropy, and with
    /// savings dark, Fitness → Philanthropy — equal peers, no placeholder, no explanation
    /// line (an empty module disappears).
    ///
    /// The flag is passed in rather than read from `LaunchConfigService.shared` so this stays
    /// pure and so callers are forced to OBSERVE the config: in Release the seed is `false`
    /// until the once-per-launch fetch returns, and a body that read the singleton directly
    /// would never redraw when `true` arrives.
    static func offeredPaths(savingsEnabled: Bool) -> [RedesignOnboardingPath] {
        RedesignOnboardingPath.allCases.filter { $0 != .future || savingsEnabled }
    }
}
