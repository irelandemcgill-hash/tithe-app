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

    /// Register section T addendum 55. The paths a member may CHOOSE: what is drawn
    /// (`offeredPaths`), less what is coming soon. Order survives the filter.
    static func selectablePaths(savingsEnabled: Bool,
                                philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> [RedesignOnboardingPath] {
        offeredPaths(savingsEnabled: savingsEnabled).filter { !isComingSoon($0, philanthropyAvailable: philanthropyAvailable) }
    }

    static func isComingSoon(_ path: RedesignOnboardingPath,
                             philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> Bool {
        LaunchAvailability.isComingSoon(method(for: path), philanthropyAvailable: philanthropyAvailable)
    }

    /// One drawn option, as every chooser draws it: a coming-soon option reads P-183 in place of
    /// its line, is never marked current, and is not a button.
    struct OptionState: Equatable {
        let line: String
        let isSelected: Bool
        let isAvailable: Bool
    }

    static func optionState(_ path: RedesignOnboardingPath, availableLine: String, selected: RedesignOnboardingPath?,
                            philanthropyAvailable: Bool = LaunchAvailability.philanthropy) -> OptionState {
        let comingSoon = isComingSoon(path, philanthropyAvailable: philanthropyAvailable)
        return OptionState(line: comingSoon ? CopyBank.Redesign.Onboarding.pathComingSoon : availableLine,
                           isSelected: !comingSoon && path == selected,
                           isAvailable: !comingSoon)
    }
}
